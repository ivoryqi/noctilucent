import QtQuick
import IslandBackend

Item {
    id: root

    property real radius: 20
    property bool hovered: false
    property bool pressed: false

    // Neutral overlays are derived from palette tokens, so they follow matugen.
    function withAlpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.pressed ? root.withAlpha(StyleTokens.black, 0.06) : root.hovered ? root.withAlpha(StyleTokens.textPrimary, 0.12) : root.withAlpha(StyleTokens.textPrimary, 0.075)
        border.width: 1
        border.color: root.hovered ? root.withAlpha(StyleTokens.textPrimary, 0.165) : StyleTokens.surfaceHighlight

        Behavior on color {
            ColorAnimation { duration: StyleTokens.durationFast }
        }
    }
}
