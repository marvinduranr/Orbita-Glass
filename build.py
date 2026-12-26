from pathlib import Path
import xml.etree.ElementTree as ET
import json
base=Path(__file__).resolve().parent/'OrbitaGlassDark'
def write(name,s):
 p=base/name
 p.parent.mkdir(parents=True,exist_ok=True)
 if name.endswith('.svg'):
  ids=[x.get('id') for x in ET.fromstring(s).iter() if x.get('id')]
  assert len(ids)==len(set(ids))
 p.write_text(s)
write('metadata.json',json.dumps({"KPackageStructure":"Plasma/Theme","KPlugin":{"Id":base.name,"Name":"Órbita Glass Dark","Description":"Midnight glass for Plasma panels and menus","Version":"0.3","Authors":[{"Name":"MarvinNation"}]},"X-Plasma-API":"5.0"},indent=2))
write('plasmarc','[Settings]\nFallbackTheme=default\n[AdaptiveTransparency]\nenabled=true\n[BlurBehindEffect]\nenabled=true\n[ContrastEffect]\nenabled=false\n')
colors=''
for k,b in dict(Window='27,32,57',Button='52,57,88',View='30,35,61',Selection='87,77,139',Tooltip='29,32,56',Header='33,39,67',Complementary='27,32,57').items():
 colors+=f"""[Colors:{k}]
BackgroundNormal={b}
BackgroundAlternate=48,53,85
ForegroundNormal=248,247,255
ForegroundInactive=188,192,216
ForegroundLink=153,199,255
ForegroundActive=201,184,255
ForegroundPositive=117,224,208
ForegroundNegative=255,146,145
ForegroundNeutral=255,178,139
DecorationFocus=192,169,255
DecorationHover=126,221,214

"""
write('colors',colors.rstrip()+chr(10))
def frame(pre,r,m,c,a,b=None):
 w=100
 s=''
 if b:
  s=f'<defs><linearGradient id="{pre}g"><stop stop-color="{c}"/><stop offset=".54" stop-color="#202342"/><stop offset="1" stop-color="{b}"/></linearGradient></defs>'
 if b:
  s+=f'<rect id="{pre}hint-stretch-borders" width="1" height="1" x="165" y="2"/>'
 mid=f'url(#{pre}g)' if b else c
 def shape(name,d,col):
  fill=f'<path fill="{col}" fill-opacity="{a}" d="{d}"/>'
  strength=.26 if b and r==22 else {'selected-':.53,'selected+hover-':.69,'hover-':.32,'pressed-':.5,'base-':.25,'focus-':.65}.get(pre,0) if r==11 else 0
  if not strength or name=='center':
   return f'<g id="{pre}{name}">{fill}</g>'
  end=w+2*r
  # Filled strips keep each nine-slice tile inside its exact bounds.
  edge={'top':f'M{r} 0h{w}v1h{-w}Z','bottom':f'M{r} {end}h{w}v-1h{-w}Z',
        'left':f'M0 {r}v{w}h1v{-w}Z','right':f'M{end} {r}v{w}h-1v{-w}Z'}
  if name not in edge:
   x,dx=(0,1) if name.endswith('left') else (end,-1)
   y,dy=(0,1) if name.startswith('top') else (end,-1)
   x1,y1=x+dx*r,y+dy*r
   edge[name]=(f'M{x} {y1} Q{x} {y} {x1} {y} L{x1} {y+dy} '
               f'Q{x+dx} {y+dy} {x+dx} {y1}Z')
  return f'<g id="{pre}{name}">{fill}<path d="{edge[name]}" fill="#d4c5ff" fill-opacity="{strength}"/></g>'
 s+=shape('center',f'M{r} {r}h100v100h-100Z',mid)
 s+=shape('top',f'M{r} 0h100v{r}h-100Z',mid)
 s+=shape('bottom',f'M{r} {w+r}h100v{r}h-100Z',mid)
 for side,x,col,dx in [('left',0,c,1),('right',w+2*r,b or c,-1)]:
  s+=shape(side,f'M{x} {r}h{dx*r}v100h{-dx*r}Z',col)
  for edge,y,dy in [('top',0,1),('bottom',w+2*r,-1)]:
   u,v=dx*r,dy*r
   s+=shape(edge+side,f'M{x} {y+v}q0 {-v} {u} {-v}v{v}Z',col)
 for side in ('left','right','top','bottom'):
  s+=f'<rect id="{pre}hint-{side}-margin" width="{m}" height="{m}" x="155" y="2"/>'
 return s
def svg(name,*parts):
 write(name+'.svg','<svg xmlns="http://www.w3.org/2000/svg" width="180" height="1600">'+''.join(f'<g transform="translate(0 {i*160})">{p}</g>' for i,p in enumerate(parts))+'</svg>')
for folder,a in [('',.69),('translucent/',.59),('opaque/',1),('solid/',1)]:
 for panel in [True,False]:
  r,m=(16,6) if panel else (22,18)
  alpha=a if panel or a==1 else (.75 if folder else .8)
  parts=[frame(p,r,m,'#173544' if panel else '#192939',alpha,'#362858') for p in (['','thick-'] if panel else [''])]
  svg(folder+('widgets/panel-background' if panel else 'dialogs/background'),*parts,frame('mask-',r,m,'#000000',1))
for name,states in [('viewitem',['normal','hover','selected','selected+hover','section']),('listitem',['normal','hover','pressed','section'])]:
 svg('widgets/'+name,*[frame(k+'-',11,4,{'attention':'#ffac83','focus':'#73dcd0','progress':'#90c8ff'}.get(k,'#c1acff'),dict(normal=0.001,section=.04,minimized=.04,hover=.17,focus=.23).get(k,.32)) for k in states])

svg('widgets/lineedit',frame('base-',11,7,'#292e4c',.88),frame('hover-',11,7,'#c1acff',.06),frame('focus-',11,7,'#c1acff',.09))

# Stretch one marker across the middle tile, never repeat it.
def task(state,color,opacity,length,alpha):
 pre=state+'-'
 tile=frame(pre,9,4,color,opacity)
 if not length:
  return tile
 h=3 if state in ('focus','attention') else 2
 marker=f'<rect x="{59-length/2}" y="{116-h}" width="{length}" height="{h}" rx="{h/2}" fill="{color}" fill-opacity="{alpha}"/>'
 start=tile.index(f'id="{pre}bottom"')
 end=tile.index('</g>',start)
 return tile[:end]+marker+tile[end:]

svg('widgets/tasks','<rect id="hint-stretch-borders" width="1" height="1"/>',
    task('normal','#c4b5ff',.035,30,.9),
    task('minimized','#c4b5ff',.01,18,.68),
    task('focus','#78e6d6',.15,65,1),
    task('attention','#ffb083',.19,65,1),
    task('hover','#c4b5ff',.001,0,0),
    task('progress','#90c8ff',.32,0,0))

def thumb(prefix,color,alpha,pad):
 # Keep transparent padding inside the SVG bounds for both orientations.
 parts=[]
 for row,y in enumerate(('top','','bottom')):
  for col,x in enumerate(('left','','right')):
   name=y+x or 'center'
   a,b=col*4,row*4
   parts.append(f'<g id="{prefix}{name}"><rect x="{a}" y="{b}" width="4" height="4" fill-opacity="0"/>'
                f'<rect x="{a+(pad if col==0 else 0)}" y="{b+(pad if row==0 else 0)}" '
                f'width="{4 if col==1 else 4-pad}" height="{4 if row==1 else 4-pad}" '
                f'rx="{4-pad if col!=1 and row!=1 else 0}" fill="{color}" fill-opacity="{alpha}"/></g>')
 return ''.join(parts)

svg('widgets/scrollbar','<rect id="hint-scrollbar-size" width="10" height="10"/>',
    thumb('slider-','#c6baff',.42,3),
    thumb('mouseover-slider-','#d4c8ff',.8,2),
    thumb('sunken-slider-','#78e6d6',1,2),
    frame('background-vertical-',2,2,'#c6baff',.025),
    frame('background-horizontal-',2,2,'#c6baff',.025))

# Shared popup controls for the calendar, system tray and notifications.
svg('widgets/plasmoidheading',
    frame('header-',6,6,'#111933',0),
    frame('footer-',6,6,'#111933',0))
svg('widgets/line',
    '<rect id="horizontal-line" width="32" height="1" fill="#cec4ff" fill-opacity=".22"/>',
    '<rect id="vertical-line" width="1" height="32" fill="#cec4ff" fill-opacity=".22"/>')
svg('widgets/tabbar',*[frame(side+'-active-tab-',8,4,'#beaaff',.22)
                       for side in ('north','south','west','east')])
svg('widgets/calendar','<circle id="event" cx="8" cy="8" r="6" fill="#78e6d6"/>')
for folder in ('','translucent/','opaque/','solid/'):
 svg(folder+'widgets/tooltip',
     frame('',12,9,'#192939',1 if folder in ('opaque/','solid/') else .91,'#362858'),
     frame('mask-',12,9,'#000000',1))

# Plasma progress indicators and horizontal / vertical sliders.
for axis in ('horizontal','vertical'):
 svg('widgets/bar_meter_'+axis,
     '<rect id="hint-bar-size" width="8" height="8"/>',
     frame('bar-inactive-',3,3,'#c7bdff',.24),
     frame('bar-active-',3,3,'#78e6d6',1))

def slider_handle(axis):
 return ''.join(
     f'<circle id="{axis}-slider-{state}" cx="12" cy="12" r="{r}" fill="{color}" fill-opacity="{alpha}"/>'
     for state,r,color,alpha in [('shadow',9,'#101630',.62),('handle',8,'#c5b6ff',1),
                                 ('hover',10,'#abfff2',.35),('focus',11,'#96bfff',.38)])

svg('widgets/slider','<rect id="hint-handle-size" width="22" height="22"/>',
    frame('groove-',3,3,'#c7bdff',.26),
    frame('groove-highlight-',3,3,'#78e6d6',1),
    slider_handle('horizontal'),slider_handle('vertical'))
