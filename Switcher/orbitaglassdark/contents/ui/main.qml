import QtQuick
import org.kde.kwin as KWin
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

KWin.TabBoxSwitcher {
    id: switcher
    Instantiator {
        active: switcher.visible
        delegate: PlasmaCore.Dialog {
            location: PlasmaCore.Types.Floating
            flags: Qt.ToolTip | Qt.X11BypassWindowManagerHint
            visible: true
            x: switcher.screenGeometry.x + (switcher.screenGeometry.width - width) / 2
            y: switcher.screenGeometry.y + (switcher.screenGeometry.height - height) / 2

            mainItem: GridView {
                id: grid
                model: switcher.model
                currentIndex: switcher.currentIndex
                onCurrentIndexChanged: if (currentIndex >= 0) switcher.currentIndex = currentIndex
                focus: true
                keyNavigationWraps: true
                highlightMoveDuration: 0
                clip: true
                readonly property int columns: Math.max(1, Math.min(count, 5,
                    Math.floor(switcher.screenGeometry.width * 0.85 / cellWidth)))
                cellWidth: Math.min(252, Math.floor(switcher.screenGeometry.width * 0.8))
                cellHeight: Math.min(184, Math.floor(switcher.screenGeometry.height * 0.7))
                width: columns * cellWidth
                height: Math.max(1, Math.min(Math.ceil(count / columns),
                    Math.floor(switcher.screenGeometry.height * 0.8 / cellHeight))) * cellHeight
                delegate: MouseArea {
                    id: tile
                    width: grid.cellWidth
                    height: grid.cellHeight
                    hoverEnabled: true
                    readonly property bool selected: GridView.isCurrentItem
                    Accessible.name: model.caption
                    Accessible.role: Accessible.ListItem
                    onClicked: switcher.model.activate(index)
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 5
                        radius: 14
                        color: tile.selected ? "#514975" : tile.containsMouse ? "#383956" : "#de1c213b"
                        border.color: tile.selected ? "#c1acff" : "#30c1acff"
                        KWin.WindowThumbnail {
                            anchors.fill: parent
                            anchors.margins: 12
                            anchors.bottomMargin: 49
                            wId: model.windowId
                        }
                        Kirigami.Icon {
                            id: icon
                            anchors.left: parent.left
                            anchors.leftMargin: 13
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 11
                            width: 26
                            height: 26
                            source: model.icon
                        }
                        Text {
                            anchors.left: icon.right
                            anchors.leftMargin: 9
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: icon.verticalCenter
                            color: "#f8f7ff"
                            text: model.caption
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            font.weight: Font.Medium
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            width: 40
                            height: 3
                            radius: 1.5
                            visible: tile.selected
                            color: "#78e6d6"
                        }
                    }
                }
            }
        }
    }
}
