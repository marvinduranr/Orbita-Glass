"""Use the original KDE desktop IDs for both native and Glass launches."""
from pathlib import Path
import os,re,shutil,subprocess
base=Path(os.environ.get('XDG_DATA_HOME') or Path.home()/'.local/share')
apps=base/'applications'
root=base/'orbita-glass'
apps.mkdir(parents=True,exist_ok=True)
root.mkdir(parents=True,exist_ok=True)
marker='X-Orbita-Managed=true'
entries=['org.kde.dolphin.desktop','systemsettings.desktop','kdesystemsettings.desktop']
for entry in entries:
    dest=apps/entry
    if dest.exists() and marker not in dest.read_text().splitlines():
        raise SystemExit(f'Existing custom launcher left untouched: {dest}')
for file in ['live.so','dolphin/glass.qss']:
    if not (root/file).is_file():
        raise SystemExit(f'Missing Live component: {file}')
shutil.copy2(Path(__file__).with_name('launch'),root/'launch')
for entry in entries:
    src=Path('/usr/share/applications')/entry
    if not src.is_file():
        continue
    text=src.read_text()
    text=text.replace('[Desktop Entry]','[Desktop Entry]\n'+marker,1)
    text=re.sub(r'^Exec=(dolphin|systemsettings)(?= |$)',lambda m:f'Exec="{root}/launch" {m[1]}',text,flags=re.M)
    dest=apps/entry
    dest.write_text(text)
for app in ['Dolphin','Settings']:
    dest=apps/f'com.marvinnation.Orbita{app}.desktop'
    if dest.exists() and 'NoDisplay=true' not in dest.read_text():
        dest.write_text(dest.read_text().rstrip()+'\nNoDisplay=true\n')
subprocess.run(['kbuildsycoca6','--noincremental'],check=True)
