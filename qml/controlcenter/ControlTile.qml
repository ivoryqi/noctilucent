import QtQuick
import IslandBackend

// Rounded tile used by the control center: a round icon button on the left
// (toggles) and a title with a one-line status next to it. With showChevron
// the rest of the tile opens a detail panel instead of toggling.
Rectangle {
    id: root

    signal toggled()
    signal opened()

    property string title: ""
    property string subtitle: ""
    property string glyph: ""
    property string iconFontFamily: ""
    property string textFontFamily: ""
    property bool active: false
    property bool toggleEnabled: true
    property bool showChevron: false
    property bool detailOpen: false

    radius: 24
    color: StyleTokens.clearBlack
    clip: true
    scale: bodyMouse.pressed ? 0.98 : 1

    Behavior on scale {
        NumberAnimation { duration: StyleTokens.durationFast; easing.type: Easing.OutCubic }
    }

    MatteSurface {
        anchors.fill: parent
        radius: root.radius
        hovered: bodyMouse.containsMouse || iconMouse.containsMouse || root.detailOpen
        pressed: bodyMouse.pressed
    }

    MouseArea {
        id: bodyMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.showChevron)
                root.opened();
            else if (root.toggleEnabled)
                root.toggled();
        }
    }

    Rectangle {
        id: iconCircle
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        height: 40
        radius: 20
        color: root.active ? StyleTokens.accent : StyleTokens.cardFillActive

        Behavior on color {
            ColorAnimation { duration: StyleTokens.durationFast }
        }

        Text {
            anchors.centerIn: parent
            text: root.glyph
            color: root.active ? "#0b0c10" : StyleTokens.textSecondary
            font.pixelSize: 18
            font.family: root.iconFontFamily
        }

        MouseArea {
            id: iconMouse
            anchors.fill: parent
            enabled: root.toggleEnabled
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled()
        }
    }

    Column {
        anchors.left: iconCircle.right
        anchors.leftMargin: 12
        anchors.right: chevron.visible ? chevron.left : parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            width: parent.width
            text: root.title
            color: StyleTokens.textPrimary
            font.pixelSize: 13
            font.family: root.textFontFamily
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: root.subtitle
            color: StyleTokens.textMuted
            font.pixelSize: 10
            font.family: root.textFontFamily
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }

    Text {
        id: chevron
        visible: root.showChevron
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: "\u203a"
        color: root.detailOpen ? "#c7c9cf" : StyleTokens.textSubtle
        font.pixelSize: 17
        font.family: root.textFontFamily
        font.weight: Font.DemiBold
    }
}
