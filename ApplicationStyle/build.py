from pathlib import Path
import shutil,json,re,sys
base=Path(__file__).resolve().parent
out=base/'stage'
if len(sys.argv)==3 and sys.argv[1]=='--colors-only':
 out=Path(sys.argv[2])
else:
 style=out/'union/styles/orbitaglassdark'
 shutil.copytree('/usr/share/union/styles/breeze',style,dirs_exist_ok=True)
 meta=style/'metadata.json'
 data=json.loads(meta.read_text())
 data.update(name='Órbita Glass Dark',description='Midnight blue controls with lavender selections and mint progress bars. Based on KDE Breeze for Union.',version='0.1',url='https://github.com/marvinduranr/Orbita-Glass',authors=['MarvinNation',*data['authors']])
 meta.write_text(json.dumps(data,indent=4,ensure_ascii=False))
 css=style/'contents/css'
 shutil.copy2(base/'glass.css',css)
 with (css/'style.css').open('a') as f:f.write('\n@import "glass.css";\n')
 shutil.copy2('/usr/share/licenses/plasma-union/BSD-2-Clause.txt',style)
s=Path('/usr/share/color-schemes/BreezeDark.colors').read_text()
s=re.sub(r'^Name\[.*$\n','',s,flags=re.M).replace('Name=Breeze Dark','Name=Órbita Glass Dark')
s=s.replace('ColorScheme=BreezeDark','ColorScheme=OrbitaGlassDark').replace('29,31,34','32,38,62')
for a,b in [('41,44,48','49,54,84'),('32,35,38','31,36,59'),('20,22,24','24,29,49'),('61,174,233','189,171,255'),('252,252,252','245,243,255'),('39,44,49','33,38,63'),('32,36,40','28,32,52'),('29,32,35','37,42,66')]:s=s.replace('='+a+'\n','='+b+'\n')
s=s.replace("ForegroundPositive=39,174,96\n","ForegroundPositive=113,227,208\n")
s=re.sub(r'(\[Colors:Selection\][^\[]*?ForegroundNormal=).*',r'\g<1>25,24,46',s)
(out/'color-schemes').mkdir(exist_ok=True)
(out/'color-schemes/OrbitaGlassDark.colors').write_text(s)
