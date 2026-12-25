import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
PlasmoidItem {
 id: root
 Layout.minimumWidth: 15
 Layout.maximumWidth: 15
 Layout.preferredWidth: 15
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
