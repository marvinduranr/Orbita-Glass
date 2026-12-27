"""Generate six independent submission folders. Requires PyGObject, librsvg and pycairo."""
from pathlib import Path
import sys, tempfile, shutil, subprocess, cairo, gi
gi.require_version('Rsvg','2.0')
from gi.repository import Rsvg
here=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve()
out.mkdir(exist_ok=False)
shutil.copy(here/'Orbita.png',out)
source='https://github.com/marvinduranr/Orbita-Glass'
items=[
('plasma-themes','Plasma Style','panel','Panels and menus','Midnight panels and translucent menus with lavender highlights. Select in Plasma Style. Background blur depends on KWin.','<rect x="-75" y="-48" width="150" height="96" rx="16"/><path d="M-72 14H72M-48 31h8m20 0h8m20 0h8"/>'),
('colorschemes','Color Scheme','colors','Midnight and lavender','A dark palette adapted from KDE Breeze Dark with lavender selection and mint positive feedback. Select in Colors.',''.join(f'<circle cx="{x}" cy="{y}" r="27" stroke="none" fill="{c}"/>' for x,y,c in [(-34,-34,'#b6a4ff'),(34,-34,'#78e6d6'),(-34,34,'#90c8ff'),(34,34,'#ffab83')])),
('aurorae','Window Decoration','aurorae','Title bars and controls','Midnight title bars and pastel window controls for KWin. Requires Aurorae. Select in Window Decorations.','<rect x="-76" y="-51" width="152" height="102" rx="16"/><path d="M-74 -12H74M8 -31h1m21 0h1m21 0h1"/>'),
('kwinswitcher','Task Switcher','alt-tab','Window previews','Browse open windows with Alt+Tab. Lavender selection and mint indicators identify the active preview. Select in Task Switcher.','<path d="M-70 20h-20v-60h20M70 20h20v-60H70M-17 58h34"/><rect x="-46" y="-49" width="92" height="85" rx="10"/>'),
('plasmoids','Glass Divider','widget','Panel separator','Separate launchers, running apps and the system tray on a horizontal panel. Add the Glass Divider widget once per gap.','<path d="M0 -60V60"/><rect x="-79" y="-23" width="46" height="46" rx="10"/><rect x="33" y="-23" width="46" height="46" rx="10"/>'),
('wallpaper','Marea','wallpaper','4K desktop wallpaper','Marea is the desktop wallpaper for Órbita Glass Dark. Includes a 3840 × 2160 PNG. Choose Marea in Wallpaper settings.','<path d="M-82 0Q-41 -48 0 0T82 0M-82 36Q-41 -12 0 36T82 36M-82 -36Q-41 -84 0 -36T82 -36"/>')]
def render(path,w,h,body):
    svg=f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}">
    <defs><radialGradient id="bg" cx="76%" cy="42%" r="72%"><stop stop-color="#343162"/><stop offset="1" stop-color="#0b1125"/></radialGradient>
    <linearGradient id="ring" x2="1" y2="1"><stop stop-color="#eeeaff"/><stop offset=".48" stop-color="#9583f5"/><stop offset="1" stop-color="#e0caff"/></linearGradient></defs>
    <rect width="100%" height="100%" fill="url(#bg)"/>{body}</svg>'''
    surface=cairo.ImageSurface(cairo.FORMAT_ARGB32,w,h)
    Rsvg.Handle.new_from_data(svg.encode()).render_cairo(cairo.Context(surface))
    surface.write_to_png(str(path))
    assert path.stat().st_size<2000000
with tempfile.TemporaryDirectory() as tmp:
    pkg=Path(tmp)/'packages'
    subprocess.run([sys.executable,here.parent/'build.py','components',pkg],check=True)
    for i,(key,title,tag,subtitle,desc,icon) in enumerate(items,1):
        d=out/key
        d.mkdir()
        shutil.copy(pkg/(key+'.tar.gz'),d)
        license_id='MIT' if i in (4,5) else 'LGPL-2.0-or-later' if i==2 else 'CC-BY-4.0'
        shutil.copy(here/(license_id+'.txt'),d)
        credit='By MarvinNation. AI-assisted development.'
        if i==2:
            credit='KDE Breeze Dark contributors. Adapted by MarvinNation with AI assistance. LGPL-2.0-or-later.'
            desc+=' Original authors include Andrew Lake, Marco Martin, Nate Graham, Noah Davis, Neal Gompa, David Redondo and Thomas Duckworth.'
        (d/'listing.txt').write_text(f'''Product name
Orbita Glass Dark - {title}

Category
{title if i!=5 and i!=6 else "Plasma 6 Widget" if i==5 else "Wallpaper"}

Description
{desc}

This standalone component works without the full Órbita Glass Dark theme.

Credits
{credit}

License
{license_id}

Tags
kde, plasma6, dark, orbita, {tag}

Source
{source}

File description
{subtitle} for KDE Plasma 6
''')
        mark=f'''<g fill="none" stroke-linecap="round" stroke-width="12"><ellipse rx="200" ry="108" transform="rotate(-19)" stroke="url(#ring)" stroke-width="15"/><circle cx="147" cy="-111" r="22" fill="#78e6d6"/><g stroke="#f1edff">{icon}</g></g>'''
        render(d/'logo.png',720,720,f'<g transform="translate(360 360) scale(1.29)">{mark}</g>')
        render(d/'cover.png',1600,900,f'''<g transform="translate(1210 450) scale(1.55)">{mark}</g>
        <g font-family="DejaVu Sans" fill="#f7f6ff"><text x="102" y="250" font-size="38" fill="#78e6d6">Órbita Glass Dark</text>
        <text x="96" y="458" font-size="{69 if i==3 else 82}" font-weight="bold">{title}</text>
        <text x="102" y="536" font-size="38" fill="#bcbfdb">{subtitle}</text>
        <text x="102" y="762" font-size="26" fill="#bfafff">KDE PLASMA 6     /     0{i}</text></g>''')
