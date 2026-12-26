"""Build a local Plasma shell from the installed desktop, keeping native session controls."""
from pathlib import Path
import json, shutil, sys, tempfile

source = Path('/usr/share/plasma/shells/org.kde.plasma.desktop')
name = 'com.marvinnation.orbitaglass.session'
dest = Path(sys.argv[1]) / name
dest.parent.mkdir(parents=True, exist_ok=True)
if dest.exists():
    raise SystemExit(f'Please choose a clean build directory: {dest}')

def inject(path, anchor, addition):
    text = path.read_text()
    if text.count(anchor) != 1:
        raise ValueError(f'Unsupported Plasma layout in {path.name}: {anchor}')
    path.write_text(text.replace(anchor, addition + '\n' + anchor))

with tempfile.TemporaryDirectory(dir=dest.parent) as temp:
    root = Path(temp) / name
    shutil.copytree(source, root)
    meta = root / 'metadata.json'
    data = json.loads(meta.read_text())
    plugin = data['KPlugin']
    for k in list(plugin):
        if k.startswith(('Name[', 'Description[')):
            del plugin[k]
    plugin.update(Id=name, Name='Órbita Glass Dark Session', Description='Local Plasma session preview')
    meta.write_text(json.dumps(data, indent=2))
    lock = root / 'contents/lockscreen'
    logout = root / 'contents/logout'
    for folder in (lock, logout):
        shutil.copy2(Path(__file__).with_name('OrbitaSurface.qml'), folder)

    inject(lock / 'LockScreenUi.qml', '        DropShadow {', """
        Rectangle {
            anchors.fill: parent
            color: "#121830"
            opacity: lockScreenRoot.uiVisible ? 0.42 : 0.14
            Behavior on opacity { NumberAnimation { duration: 240 } }
        }
        Rectangle {
            anchors.centerIn: clock
            width: Math.min(parent.width - 16, clock.width + 72)
            height: clock.height + 36
            radius: 26
            color: "#70182039"
            border.color: "#40c0afff"
            visible: clock.visible && clock.y > 18 && (!lockScreenRoot.uiVisible || y + height + 8 < mainStack.y + mainBlock.userList.y - 36)
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 7
                width: 40
                height: 3
                radius: 1.5
                color: "#78e6d6"
            }
        }
        OrbitaSurface {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(parent.width - 32, Kirigami.Units.gridUnit * 28)
            y: Math.max(8, mainStack.y + mainBlock.userList.y - 36)
            height: Math.min(parent.height - y - 12, mainStack.y + mainStack.height / 2 - y + Kirigami.Units.gridUnit * 12)
            visible: mainStack.currentItem === mainBlock && mainBlock.showUserList && height > 100
            opacity: mainStack.opacity
        }
""")
    bg = logout / 'Logout.qml'
    text = bg.read_text()
    start = text.index('        // Intentionally hardcoded')
    end = text.index('    }', text.index('        opacity: 0.85', start))
    bg.write_text(text[:start] + """        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#ec0e2332" }
            GradientStop { position: 0.5; color: "#f0111429" }
            GradientStop { position: 1; color: "#ec271b3c" }
        }
""" + text[end:])
    inject(logout / 'LogoutControls.qml', '    Item {\n        width: Kirigami.Units.gridUnit * 8', """
    OrbitaSurface {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width - 24, Math.max(column.width + 80, Kirigami.Units.gridUnit * 27))
        y: Math.max(8, parent.height / 2 - Kirigami.Units.gridUnit * 9 - 38)
        height: Math.min(parent.height - y - 8, column.y + column.height - y + 24)
    }
""")
    inject(logout / 'LogoutButton.qml', '    font.underline:', """
    Kirigami.Theme.textColor: activeFocus || hovered ? "#83e6d4" : "#e0d8ff"
""")
    root.rename(dest)
