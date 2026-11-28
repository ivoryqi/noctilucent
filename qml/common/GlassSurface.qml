import QtQuick
import IslandBackend

// Opaque panel material. The compositor still blurs what is behind the
// window, but the surface itself stays solid black so panels read as a flat
// sheet instead of glass.
Rectangle {
    id: root

    property real materialOpacity: 1.0
    property color tint: StyleTokens.panel

    radius: StyleTokens.radiusPanel
    color: Qt.rgba(tint.r, tint.g, tint.b, materialOpacity)
    border.width: 1
    border.color: StyleTokens.surfaceBorder
    antialiasing: true

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, root.radius - 1)
        gradient: Gradient {
            GradientStop { position: 0; color: StyleTokens.transparent }
            GradientStop { position: 0.45; color: StyleTokens.transparent }
            GradientStop { position: 1; color: StyleTokens.transparent }
        }
    }
}
