"""Expose only a generated desktop package while the matching global theme is active."""
import os, subprocess, sys, tempfile, hashlib, shutil
from pathlib import Path

here = Path(__file__).resolve().parent
data = Path(os.getenv("XDG_DATA_HOME") or Path.home()/".local/share")
stock = "org.kde.plasma.desktop"
source = Path("/usr/share/plasma/shells") / stock
link = data/"plasma/shells"/stock
cache = data/"orbita-glass/session-packages"
def setting(file, group, key):
    return subprocess.check_output(["kreadconfig6","--file",file,"--group",group,"--key",key],text=True).strip()

def managed():
    return link.is_symlink() and link.readlink().parent == cache and link.readlink().name.startswith("shell-")

def detach():
    if managed():
        link.unlink()

if "--disable" in sys.argv or setting("kdeglobals","KDE","LookAndFeelPackage") != "com.marvinnation.orbitaglass.desktop" or setting("plasmashellrc","Shell","ShellPackage") not in ("",stock):
    detach()
    sys.exit()
if os.path.lexists(link) and not managed():
    sys.exit("Keeping existing local Plasma shell untouched.")
cache.mkdir(parents=True, exist_ok=True)
link.parent.mkdir(parents=True, exist_ok=True)
try:
    digest = hashlib.sha256()
    for f in [here/"build.py",here/"OrbitaSurface.qml",here/"sync.py",*sorted(source.rglob("*"))]:
        if f.is_file():
            digest.update(str(f).encode())
            digest.update(f.read_bytes())
    target = cache/("shell-"+digest.hexdigest()[:24])
    if not target.exists():
        with tempfile.TemporaryDirectory(dir=cache) as tmp:
            subprocess.run([sys.executable,here/"build.py",tmp],check=True)
            built = Path(tmp)/"com.marvinnation.orbitaglass.session"
            shutil.copy2(source/"metadata.json",built/"metadata.json")
            # Do not replay layout migration scripts under a different pathname.
            if (built/"contents/updates").is_dir():
                shutil.rmtree(built/"contents/updates")
            built.rename(target)
    if not managed():
        link.symlink_to(target)
    elif link.readlink() != target:
        with tempfile.TemporaryDirectory(dir=link.parent) as tmp:
            alias = Path(tmp)/"next"
            alias.symlink_to(target)
            alias.replace(link)
except Exception:
    detach()
    raise
