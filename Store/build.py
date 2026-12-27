"""Build KNewStuff components and a Plasma 6 global theme."""
import argparse, gzip, hashlib, json, shutil, subprocess, sys, tarfile, tempfile, zipfile
from pathlib import Path

here = Path(__file__).resolve().parent
root = here.parent
theme = 'com.marvinnation.orbitaglass.desktop'
parts = {
    'plasma-themes': 'OrbitaGlassDark',
    'colorschemes': 'OrbitaGlassDark.colors',
    'aurorae': 'KWin/OrbitaGlassDark',
    'kwinswitcher': 'Switcher/orbitaglassdark',
    'plasmoids': 'com.marvinnation.glassdivider',
    'wallpaper': 'Wallpapers/OrbitaGlassMarea',
}
def archive(source, output):
    def normalize(info):
        info.uid = info.gid = info.mtime = 0
        info.uname = info.gname = ''
        info.mode = 0o755 if info.isdir() else 0o644
        return info

    with output.open('wb') as raw, gzip.GzipFile(filename='', fileobj=raw, mode='wb', mtime=0) as stream, tarfile.open(fileobj=stream, mode='w') as tar:
        for item in [source, *sorted(source.rglob('*'))]:
            if item.is_symlink() or not (item.is_dir() or item.is_file()):
                raise ValueError(item)
            if not item.is_relative_to(source.parent) or item.name.startswith('.'):
                raise ValueError(item)
            tar.add(item, arcname=item.relative_to(source.parent), recursive=False, filter=normalize)

def build(out, mode, catalog):
    ids = json.loads(catalog.read_text())
    if set(ids) != {'icons', *parts} or ids['icons'] != 2384935:
        raise SystemExit('Check product keys and the public Órbita Libre ID.')
    if mode in ('release', 'rc'):
        missing = [k for k,v in ids.items() if k != 'plasmoids' and (type(v) is not int or v <= 0)]
        if missing:
            raise SystemExit('Missing KDE Store IDs: '+', '.join(missing))
        if len(set(ids.values())) != len(ids):
            raise SystemExit('Use separate product IDs for each component.')
    out.mkdir(parents=True, exist_ok=False)
    with tempfile.TemporaryDirectory() as temp:
        tmp = Path(temp)
        # Generate the color scheme independently of the optional Union engine.
        subprocess.run([sys.executable,root/'ApplicationStyle/build.py','--colors-only',tmp],check=True)
        for provider, path in parts.items():
            src = tmp/'color-schemes'/path if provider == 'colorschemes' else root/path
            notices = here/'branding'
            if provider == 'colorschemes':
                scheme = src.read_text()
                if '# SPDX-License-Identifier: LGPL-2.0-or-later' not in scheme:
                    raise ValueError('Review upstream Breeze Dark licensing')
                license_text = (notices/'LGPL-2.0-or-later.txt').read_text()
                src.write_text('# Modified by MarvinNation in 2026 from KDE Breeze Dark. AI-assisted development.\n'
                               '# https://github.com/marvinduranr/Orbita-Glass\n' + scheme
                               + '\n' + ''.join('# ' + line + '\n' for line in license_text.splitlines()))
            else:
                if any(f.is_symlink() for f in src.rglob('*')):
                    raise ValueError(src)
                src = Path(shutil.copytree(src, tmp/provider/src.name))
                license_id = 'MIT' if provider in ('kwinswitcher', 'plasmoids') else 'CC-BY-4.0'
                meta = src/'metadata.json'
                data = json.loads(meta.read_text())
                data['KPlugin'].update(License=license_id, Authors=[{'Name':'MarvinNation'}])
                meta.write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n')
                shutil.copyfile(notices/(license_id+'.txt'), src/'LICENSE.txt')
                (src/'AUTHORS.txt').write_text(data['KPlugin']['Name']+' by MarvinNation. AI-assisted development.\nhttps://github.com/marvinduranr/Orbita-Glass\n')
            archive(src,out/(provider+'.tar.gz'))
            if provider == 'plasmoids':
                # KPackage reads metadata.json directly at the ZIP root.
                target = out/('Orbita-Glass-Divider-'+data['KPlugin']['Version']+'.plasmoid')
                with zipfile.ZipFile(target, 'w') as bundle:
                    for file in sorted(src.rglob('*')):
                        if file.is_file():
                            item = zipfile.ZipInfo(file.relative_to(src).as_posix())
                            item.external_attr = 0o100644 << 16
                            bundle.writestr(item, file.read_bytes(), compress_type=zipfile.ZIP_DEFLATED)
        if mode == 'components':
            return
        if mode == 'test':
            ids.update({name:900000000+i for i,name in enumerate(parts)})
        staged = tmp/theme
        shutil.copytree(root/'Global'/theme,staged)
        for doc in ('CREDITS.md', 'INSTALL.md'):
            text = (here/doc).read_text()
            if mode == 'release':
                text = text.replace('1.0.0 RC2', '1.0.0').replace('1.0.0-rc.2', '1.0.0')
            (staged/doc).write_text(text)
        (staged/'LICENSES').mkdir()
        for notice in ('MIT.txt', 'CC-BY-4.0.txt', 'GPL-3.0-only.txt', 'Aurora-CREDITS.md'):
            shutil.copy2(here/'branding'/notice, staged/'LICENSES'/notice)
        meta = staged/'metadata.json'
        data = json.loads(meta.read_text())
        data['X-KPackage-Dependencies'] = [f'kns://{k}.knsrc/api.kde-look.org/{v}' for k,v in ids.items() if k != 'plasmoids']
        version = '1.0.0-rc.2' if mode in ('rc', 'test') else '1.0.0'
        data['KPlugin']['Version'] = version
        data['KPlugin']['Website'] = 'https://github.com/marvinduranr/Orbita-Glass'
        meta.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
        defaults = staged/'contents/defaults'
        text = defaults.read_text()
        old = 'widgetStyle=Union\nunionStyle=orbitaglassdark'
        if old not in text:
            raise ValueError('Unexpected global defaults')
        defaults.write_text(text.replace(old,'widgetStyle=Breeze'))
        package = out/('TEST-ONLY.tar.gz' if mode=='test' else f'Orbita-Glass-Dark-{version}.tar.gz')
        archive(staged, package)
        if mode != 'test':
            checksum = hashlib.sha256(package.read_bytes()).hexdigest()
            (out/(package.name+'.sha256')).write_text(f'{checksum}  {package.name}\n')

if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('mode',choices=['components','test','rc','release'])
    parser.add_argument('output',type=Path)
    args=parser.parse_args()
    build(args.output,args.mode,here/'products.json')
