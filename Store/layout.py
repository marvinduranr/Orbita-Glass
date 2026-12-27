"""Optional layout backup and recovery for Plasma 6. Never run by a theme."""
import argparse, json, os, shutil, subprocess, tempfile
from pathlib import Path

config = Path(os.getenv('XDG_CONFIG_HOME') or Path.home()/'.config')
state = Path(os.getenv('XDG_STATE_HOME') or Path.home()/'.local/state')/'orbita-glass'
files = ('plasma-org.kde.plasma.desktop-appletsrc','plasmashellrc')
orbita = 'com.marvinnation.orbitaglass.desktop'

def active():
    theme = subprocess.check_output(['kreadconfig6','--file','kdeglobals','--group','KDE','--key','LookAndFeelPackage'],text=True).strip()
    default = config/'kdedefaults/package'
    return theme or (default.read_text().strip() if default.exists() else '')

def backup(dest):
    if not (config/files[0]).is_file():
        raise SystemExit('No standard Plasma desktop layout found.')
    dest.mkdir(mode=0o700,parents=True,exist_ok=False)
    for name in files:
        if (config/name).is_file():
            shutil.copyfile(config/name,dest/name)
    (dest/'theme.json').write_text(json.dumps({'theme':active()}))
    print('Saved layout:',dest)

def restore(src,offline):
    theme=json.loads((src/'theme.json').read_text())['theme']
    if theme == orbita:
        raise SystemExit('Select a backup from before applying Órbita.')
    if not (src/files[0]).is_file() or '[Containments]' not in (src/files[0]).read_text():
        raise SystemExit('Invalid Plasma layout.')
    if active() == orbita:
        raise SystemExit('Apply your previous theme (appearance only) before restoring.')
    if theme and active()!=theme:
        raise SystemExit('Apply the saved theme first: '+theme)
    if any((config/n).is_symlink() or (src/n).is_symlink() for n in files):
        raise SystemExit('Refusing to replace symlinks.')
    unit = ['systemctl','--user']
    service = 'plasma-plasmashell.service'
    if not offline:
        subprocess.run(unit+['stop',service],check=True)
    try:
        if 'org.kde.plasmashell' in subprocess.check_output(['qdbus-qt6' if shutil.which('qdbus-qt6') else 'qdbus6'],text=True).split():
            raise SystemExit('Stop Plasma Shell before restoring.')
        state.mkdir(parents=True,exist_ok=True)
        safety=Path(tempfile.mkdtemp(dir=state,prefix='rollback-'))/'layout'
        backup(safety)
        for name in files:
            if (src/name).is_file():
                with tempfile.NamedTemporaryFile(dir=config,delete=False) as tmp:
                    tmp.write((src/name).read_bytes())
                os.replace(tmp.name,config/name)
            elif name == 'plasmashellrc':
                (config/name).unlink(missing_ok=True)
    finally:
        if not offline:
            subprocess.run(unit+['start',service],check=True)

if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('action',choices=['backup','restore'])
    parser.add_argument('directory',type=Path)
    parser.add_argument('--offline',action='store_true',help='Plasma Shell is already stopped')
    args=parser.parse_args()
    os.umask(0o077)
    if args.action=='backup':
        backup(args.directory)
    else:
        restore(args.directory,args.offline)
