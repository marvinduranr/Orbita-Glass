import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
PlasmoidItem {
 id: root
 Layout.minimumWidth: 23
 Layout.maximumWidth: 23
 Layout.preferredWidth: 23
 preferredRepresentation: fullRepresentation
 fullRepresentation: Item {
  Rectangle {
   anchors.centerIn: parent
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
  if (!taskList) return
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
  if (!root.Window.window) return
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
  if (logo) {
   logo.roundToIconSize = false
   logo.scale = Qt.binding(function() { return Math.min(1.5, 48 / Math.max(1, this.width)) })
  }
  if (avatar) avatar.scale = Qt.binding(function() { return 42 / Math.max(1, this.width) })
 }
 Connections {
  target: root.launcher
  ignoreUnknownSignals: true
  function onExpandedChanged() { Qt.callLater(root.refresh) }
 }
 Timer {
  interval: 1200
  running: true
  repeat: true
  property int attempts: 0
  onTriggered: {
   root.refresh()
   if (++attempts >= 6 || (root.avatar && root.logo)) stop()
  }
 }
}
