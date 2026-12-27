"""Install a separate Plasma look and feel and per-user application integration."""
import hashlib, json, os, platform, re, shutil, subprocess, sys, tempfile
from pathlib import Path

src = Path(__file__).resolve().parent
data = Path(os.getenv('XDG_DATA_HOME') or Path.home()/'.local/share')
base = 'com.marvinnation.orbitaglass.desktop'
full = 'com.marvinnation.orbitaglass.apps.desktop'
name = 'Órbita Glass Dark — Apps'
theme = Path('plasma/look-and-feel')/full
style = Path('union/styles/orbitaglassapps')
root = Path('orbita-glass-apps')
manifest = data/root/'files.json'
entries = ['org.kde.dolphin.desktop','systemsettings.desktop','kdesystemsettings.desktop']

def check(ok, message):
    if not ok:
        raise SystemExit(message)

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

defaults = Path(os.getenv('XDG_CONFIG_HOME') or Path.home()/'.config')/'kdedefaults/kdeglobals'
def union(file='kdeglobals'):
    return subprocess.check_output(['kreadconfig6','--file',file,'--group','KDE','--key','unionStyle'],text=True).strip()

def clear_default():
    if (data/root/'owns-default').exists() and union(defaults)==style.name:
        subprocess.run(['kwriteconfig6','--file',defaults,'--group','KDE','--key','unionStyle','--delete'],check=True)

def refresh():
    subprocess.run(['kbuildsycoca6','--noincremental'],check=True)

def uninstall():
    check(manifest.is_file(), 'No Apps installation found.')
    for group,key,value in [('KDE','LookAndFeelPackage',full),('KDE','unionStyle',style.name)]:
        current = subprocess.check_output(['kreadconfig6','--file','kdeglobals','--group',group,'--key',key], text=True).strip()
        if key=='unionStyle' and current==value:
            widget=subprocess.check_output(['kreadconfig6','--file','kdeglobals','--group','KDE','--key','widgetStyle'],text=True).strip()
            if widget.lower()!='union':
                continue
        check(current!=value, 'Switch to Breeze Dark first, then retry.')
    files = json.loads(manifest.read_text())
    for rel,sha in files.items():
        p = data/rel
        check(not Path(rel).is_absolute() and '..' not in Path(rel).parts and
              (any(Path(rel).is_relative_to(d) for d in (root,theme,style)) or
               Path(rel) in [Path('applications')/e for e in entries]), 'Invalid manifest')
        check(not p.is_symlink() and (not p.exists() or digest(p)==sha), f'Changed file preserved. Review before removal: {p}')
    clear_default()
    for rel in files:
        (data/rel).unlink(missing_ok=True)
    manifest.unlink()
    for folder in (root,theme,style):
        if (data/folder).exists():
            for path,_,_ in os.walk(data/folder,topdown=False):
                try: Path(path).rmdir()
                except OSError: pass
    refresh()
    print('Apps removed. The Store theme and your layout are unchanged.')

def prepare(stage):
    check(platform.machine()=='x86_64' and Path('/lib64/ld-linux-x86-64.so.2').exists(),'Requires x86-64 Linux with glibc.')
    check(not re.search(r'[\s:"%$\\`]',str(data)), 'Unsupported characters in the data path.')
    original=data/theme.parent/base
    check((original/'contents/defaults').is_file(),'Install the Órbita Glass Dark Global Theme for your user first.')
    check(Path('/usr/lib64/qt6/plugins/styles/UnionWidgetsStyle.so').is_file(),'Requires KDE Union for Qt 6.')
    check((src/'live.so').is_file(),'Missing live.so. Use the release archive, not the GitHub source ZIP.')
    check('not found' not in subprocess.check_output(['ldd',src/'live.so'],text=True,env=dict(os.environ,LC_ALL='C')), 'Missing runtime libraries.')
    for d in (root,theme,style):
        check(not os.path.lexists(data/d),f'Existing installation preserved: {data/d}')
    (stage/root/'dolphin').mkdir(parents=True)
    for f in ('launch','live.so'):
        shutil.copy2(src/f,stage/root/f)
    shutil.copy2(src/'glass.qss',stage/root/'dolphin')
    shutil.copy2(src/'MIT.txt',stage/root)
    shutil.copytree('/usr/share/union/styles/breeze',stage/style)
    shutil.copy2('/usr/share/licenses/plasma-union/BSD-2-Clause.txt',stage/style)
    meta=stage/style/'metadata.json'
    info=json.loads(meta.read_text())
    info.update(name=name,authors=['MarvinNation',*info['authors']],description='Órbita controls based on KDE Breeze for Union.')
    meta.write_text(json.dumps(info,ensure_ascii=False,indent=2))
    css=stage/style/'contents/css'
    shutil.copy2(src/'glass.css',css)
    with (css/'style.css').open('a') as f:
        f.write('\n@import "glass.css";\n')
    shutil.copytree(original,stage/theme)
    meta=stage/theme/'metadata.json'
    info=json.loads(meta.read_text())
    info['KPlugin'].update(Id=full,Name=name,Description='Union controls and glass in Dolphin and System Settings')
    info.pop('X-KPackage-Dependencies',None)
    meta.write_text(json.dumps(info,ensure_ascii=False,indent=2))
    defaults=stage/theme/'contents/defaults'
    text=defaults.read_text()
    check('widgetStyle=Breeze' in text,'Expected the Store edition with Breeze controls.')
    defaults.write_text(text.replace('widgetStyle=Breeze','widgetStyle=Union\nunionStyle='+style.name))
    (stage/'applications').mkdir()
    for entry in entries:
        original=Path('/usr/share/applications')/entry
        if entry=='kdesystemsettings.desktop' and not original.exists(): continue
        check(not os.path.lexists(data/'applications'/entry),f'Custom launcher preserved: {entry}. Remove earlier Live integration first.')
        text,n=re.subn(r'^Exec=(dolphin|systemsettings)(?= |$)',lambda m:f'Exec="{data/root}/launch" {m[1]}',original.read_text(),flags=re.M)
        check(n and 'DBusActivatable=true' not in text, f'Unsupported launcher: {entry}')
        (stage/'applications'/entry).write_text(text)
    if not union() and not union(defaults):
        (stage/root/'owns-default').touch()
    files={str(p.relative_to(stage)):digest(p) for p in stage.rglob('*') if p.is_file()}
    (stage/root/'files.json').write_text(json.dumps(files,indent=2))
    return list((stage/'applications').glob('*.desktop'))

def install(dry):
    data.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=data) as tmp:
        stage=Path(tmp)
        apps=prepare(stage)
        if dry:
            print('Compatibility checks passed. No components installed.')
            return
        installed=[]
        try:
            for rel in [root,style,theme,*[p.relative_to(stage) for p in apps]]:
                dest=data/rel
                dest.parent.mkdir(parents=True,exist_ok=True)
                check(not os.path.lexists(dest),f'Already exists: {dest}')
                (stage/rel).rename(dest)
                installed.append(rel)
            if (data/root/'owns-default').exists():
                defaults.parent.mkdir(parents=True,exist_ok=True)
                subprocess.run(['kwriteconfig6','--file',defaults,'--group','KDE','--key','unionStyle',style.name],check=True)
            refresh()
        except BaseException:
            if root in installed:
                clear_default()
            for rel in reversed(installed):
                (data/rel).rename(stage/rel)
            raise
    if union()!=style.name:
        print('Your existing Union preference was preserved. Also select Órbita Glass Dark — Apps in Application Style.')
    print('Select Órbita Glass Dark — Apps in Global Theme. Use Appearance settings only. Sign out and back in once.')

check(os.geteuid()!=0,'Run as your desktop user without sudo.')
check(sys.argv[1:] in (['install'],['check'],['uninstall']),'Usage: python3 setup.py check|install|uninstall')
if sys.argv[1]=='uninstall': uninstall()
else: install(sys.argv[1]=='check')
