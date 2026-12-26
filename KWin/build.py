import json, pathlib, xml.etree.ElementTree as ET
name='OrbitaGlassDark'
d=pathlib.Path(__file__).resolve().parent/name
d.mkdir(exist_ok=True)
def save(file,s):
 if file.endswith('.svg'): ET.fromstring(s)
 (d/file).write_text(s)
save('metadata.desktop',f'''[Desktop Entry]
Name=Órbita Glass Dark
Comment=Midnight window frames with pastel controls
X-KDE-PluginInfo-Name={name}
X-KDE-PluginInfo-Author=MarvinNation
X-KDE-PluginInfo-Version=0.1
X-KDE-PluginInfo-EnabledByDefault=true
''')
save('metadata.json',json.dumps(dict(KPackageStructure='aurorae',KPlugin=dict(Id=name,Name='Órbita Glass Dark',Description='Midnight window frames with pastel controls',Authors=[dict(Name='MarvinNation')],Version='0.1',ServiceTypes=['aurorae'])),indent=2))
save(name+'rc','''[General]
ActiveTextColor=246,245,255
InactiveTextColor=185,190,216
TitleAlignment=Center
TitleVerticalAlignment=Center
UseTextShadow=false
Animation=120
[Layout]
BorderLeft=1
BorderRight=1
BorderBottom=1
ButtonHeight=24
ButtonWidth=24
ButtonSpacing=6
ButtonMarginTop=0
TitleBorderLeft=8
TitleBorderRight=8
TitleEdgeLeft=11
TitleEdgeRight=11
TitleEdgeTop=6
TitleEdgeBottom=6
TitleEdgeTopMaximized=5
TitleEdgeBottomMaximized=5
TitleEdgeLeftMaximized=6
TitleEdgeRightMaximized=6
TitleHeight=24
''')
def svg(file,body):
 save(file+'.svg','<svg xmlns="http://www.w3.org/2000/svg" width="180" height="600">'+body+'</svg>')
out='<rect id="hint-stretch-borders" width="1" height="1"/>'
for i,p in enumerate(['decoration','decoration-inactive','decoration-maximized','decoration-maximized-inactive','mask']):
 c='#202640' if i%2==0 else '#1b2135'
 r=0 if i in (2,3) else 16
 out+=f'<g transform="translate(0 {i*110})">'
 for y,sy,h in [('top',0,36),('',36,40),('bottom',76,16)]:
  for x,sx,w in [('left',0,16),('',16,80),('right',96,16)]:
   key=y+x or 'center'
   if x and y:
    dx=1 if x=='left' else -1
    dy=1 if y=='top' else -1
    path=f'M{sx if dx==1 else sx+w} {sy if dy==1 else sy+h} m0 {dy*r} q0 {-dy*r} {dx*r} {-dy*r} h{dx*(w-r)} v{dy*h} h{-dx*w}Z'
   else: path=f'M{sx} {sy}h{w}v{h}h{-w}Z'
   out+=f'<path id="{p}-{key}" fill="{c}" d="{path}"/>'
 out+='</g>'
svg('decoration',out)
icons={'close':'M8 8L16 16M16 8L8 16','maximize':'M8 8H16V16H8Z','minimize':'M7 14H17','restore':'M7 10H14V17H7ZM10 8V7H17V14H16','alldesktops':'M8 8H16L15 12L17 14H7L9 12ZM12 14V18','keepabove':'M7 14L12 9L17 14','keepbelow':'M7 10L12 15L17 10','shade':'M7 8H17M8 15L12 11L16 15','help':'M9 9Q12 5 15 9Q16 11 12 13V14M12 17v.1','applicationmenu':'M7 8H17M7 12H17M7 16H17'}
for key,path in icons.items():
 body=''
 for i,state in enumerate(['active','inactive','hover','hover-inactive','pressed','pressed-inactive','deactivated','deactivated-inactive']):
  hot=2<=i<=5
  bg=({'close':'#ffad91','minimize':'#78dfd3'}.get(key,'#c1afff') if hot else '#414766' if i==0 else '#323852')
  fg='#172138' if hot else '#f2efff' if i==0 else '#bcc1dc'
  body+=f'<g transform="translate(0 {i*30})"><g id="{state}-center"><circle cx="12" cy="12" r="12" fill="{bg}"/><path d="{path}" stroke="{fg}" fill="none" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></g></g>'
 svg(key,body)
