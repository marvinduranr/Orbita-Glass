import QtQuick

Rectangle {
    radius: 30
    border.width: 1
    border.color: "#58d5c6ff"
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#c2183347" }
        GradientStop { position: 0.52; color: "#dc1e2342" }
        GradientStop { position: 1; color: "#c4382957" }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 14
        width: 44
        height: 3
        radius: 1.5
        color: "#7be4d5"
    }
}
