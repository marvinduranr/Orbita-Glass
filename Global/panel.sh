#!/bin/bash
set -eu
source "$(dirname "$0")/dbus.sh"
enabled=false
if [[ $(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage) == com.marvinnation.orbitaglass.desktop ]]; then enabled=true; fi
"$q" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
var list=panels(), enabled=$enabled;
for(var n=0;n<list.length;n++){
 var p=list[n], primary=true, items=p.widgets();
 if(!items.some(function(w){ return w.type==='com.marvinnation.glassdivider'; })) continue;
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
