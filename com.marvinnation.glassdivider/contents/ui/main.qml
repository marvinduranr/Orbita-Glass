import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
PlasmoidItem {
 id: root
 readonly property bool active: Plasmoid.configuration.glassEnabled
 readonly property bool primary: active && Plasmoid.configuration.primaryDivider
 Plasmoid.status: active ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
 onPrimaryChanged: {
  if (primary) { retry.attempts=0; retry.restart(); Qt.callLater(root.refresh) }
  else {
   for (let item of highlights) if(item) item.destroy()
   highlights=[]
   taskList=null
  }
 }
 Layout.minimumWidth: active ? 23 : 0
 Layout.maximumWidth: active ? 23 : 0
 Layout.preferredWidth: active ? 23 : 0
 preferredRepresentation: fullRepresentation
 fullRepresentation: Item {
  Rectangle {
   anchors.centerIn: parent
   visible: root.active
   width: 1
   height: parent.height * 0.62
   color: "#80c8c1ff"
  }
 }
 // Kickoff internals vary between Plasma releases. Only adjust known items.
 property Item launcher
 property Item logo
 property Item avatar
 property Item taskList
 property var highlights: []
 Component {
  id: highlight
  Rectangle {
   objectName: "orbitaTaskHover"
   anchors.fill: parent
   anchors.margins: 3
   anchors.bottomMargin: 6
   radius: 10
   color: "#20c4b5ff"
   border.color: "#70d4c5ff"
   z: 5
   opacity: parent && parent.containsMouse ? 1 : 0
   Behavior on opacity { NumberAnimation { duration: 100 } }
  }
 }
 function syncTasks() {
  if (!primary || !taskList) return
  let next = highlights.filter(item => item != null)
  for (let task of taskList.children) {
   if (!/^Task_/.test(String(task)) || typeof task.containsMouse !== "boolean") continue
   if (task.children.some(child => child.objectName === "orbitaTaskHover")) continue
   let item = highlight.createObject(task)
   if (item) next.push(item)
  }
  highlights = next
 }
 Connections {
  target: root.taskList
  function onChildrenChanged() { Qt.callLater(root.syncTasks) }
 }
 Component.onDestruction: {
  for (let item of highlights) if (item && typeof item.destroy === "function") item.destroy()
 }
 function find(item, match, depth) {
  if (!item || depth < 0) return null
  if (match(item)) return item
  for (let child of item.children) {
   let found = find(child, match, depth - 1)
   if (found) return found
  }
  return null
 }
 function refresh() {
  if (!primary || !root.Window.window) return
  if (!taskList) {
   let manager = find(root.Window.window.contentItem, a => a.plasmoid && a.plasmoid.pluginName === "org.kde.plasma.icontasks", 18)
   taskList = find(manager, a => /^TaskList_/.test(String(a)), 12)
  }
  syncTasks()
  if (!launcher) launcher = find(root.Window.window.contentItem,
   a => a.plasmoid && a.plasmoid.pluginName === "org.kde.plasma.kickoff", 18)
  if (!launcher) return
  logo = find(launcher.compactRepresentationItem,
   a => /^Icon\(/.test(String(a)) && a.visible && a.width > 0 && String(a.source).includes("distributor-logo-steamdeck"), 5)
  avatar = find(launcher.fullRepresentationItem,
   a => /^Avatar_/.test(String(a)), 12)
 }
 Binding {
  target: root.logo
  property: "roundToIconSize"
  value: false
  when: root.primary && !!root.logo
 }
 Binding {
  target: root.logo
  property: "scale"
  value: root.logo ? Math.min(1.5,48/Math.max(1,root.logo.width)) : 1
  when: root.primary && !!root.logo
 }
 Binding {
  target: root.avatar
  property: "scale"
  value: root.avatar ? 42/Math.max(1,root.avatar.width) : 1
  when: root.primary && !!root.avatar
 }
 Connections {
  target: root.launcher
  ignoreUnknownSignals: true
  function onExpandedChanged() { Qt.callLater(root.refresh) }
 }
 Timer {
  id: retry
  interval: 900
  running: root.primary
  repeat: true
  property int attempts: 0
  onTriggered: {
   root.refresh()
   if (++attempts >= 6 || (root.avatar && root.logo)) stop()
  }
 }
}
