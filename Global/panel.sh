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
 }
}"
