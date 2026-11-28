import QtQuick
import Quickshell.Widgets
import IslandBackend

// Small mock-up of a bar style, drawn with palette colors.
ClippingRectangle {
    id: root

    property string styleId: "tide"
    property string textFontFamily: ""

    radius: 10
    color: StyleTokens.module
    antialiasing: true

    // Wallpaper stand-in.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.alpha(StyleTokens.accent, 0.55) }
            GradientStop { position: 1.0; color: Qt.alpha(StyleTokens.accent, 0.12) }
        }
    }

    // Window stand-ins.
    Rectangle {
        x: parent.width * 0.12
        y: parent.height * 0.52
        width: parent.width * 0.34
        height: parent.height * 0.34
        radius: 5
        color: Qt.alpha(StyleTokens.panel, 0.45)
    }

    Rectangle {
        x: parent.width * 0.52
        y: parent.height * 0.40
        width: parent.width * 0.34
        height: parent.height * 0.46
        radius: 5
        color: Qt.alpha(StyleTokens.panel, 0.32)
    }

    // Style "tide": black pill at the top centre with the clock.
    Rectangle {
        visible: root.styleId === "tide"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 7
        width: Math.round(parent.width * 0.42)
        height: 17
        radius: 8.5
        color: StyleTokens.panel

        Text {
            anchors.centerIn: parent
            text: "13:32"
            color: StyleTokens.textPrimaryBright
            font.pixelSize: 9
            font.weight: Font.Bold
            font.family: root.textFontFamily
        }
    }
}
