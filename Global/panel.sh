#!/bin/bash
set -eu
q=/usr/lib64/qt6/bin/qdbus
id=$(kreadconfig6 --file orbitaglassrc --group Panel --key Id || :)
[[ $id =~ ^[1-9][0-9]*$ ]] || exit 0
enabled=false
if [[ $(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) == com.marvinnation.orbitaglass.desktop ]]; then enabled=true; fi
"$q" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
var p=panelById($id), enabled=$enabled, primary=true;
if(p) {
 var items=p.widgets();
 for(var i=0;i<items.length;i++){
  var item=items[i];
  if(item.type==='com.marvinnation.glassdivider'){
   item.currentConfigGroup=['General'];
   item.writeConfig('primaryDivider',primary);
   item.writeConfig('glassEnabled',enabled);
   primary=false;
  }
  if(item.type==='org.kde.plasma.digitalclock'){
   item.currentConfigGroup=['Appearance'];
   var saved=new ConfigFile('orbitaglassrc','Clock'+item.id);
   var managed=String(saved.readEntry('Managed','no'))==='yes';
   if(enabled && !managed){
    saved.writeEntry('Auto',String(item.readConfig('autoFontAndSize',true)));
    saved.writeEntry('Size',String(item.readConfig('fontSize',13)));
    saved.writeEntry('Managed','yes');
    item.writeConfig('fontSize',13);
    item.writeConfig('autoFontAndSize',false);
   } else if(!enabled && managed) {
    item.writeConfig('fontSize',Number(saved.readEntry('Size',13)));
    item.writeConfig('autoFontAndSize',String(saved.readEntry('Auto','true'))==='true');
    saved.writeEntry('Managed','no');
   }
  }
 }
}"
