import QtQuick
import IslandBackend

// One module in the bar capsules beside the island pill.
//
// Everything drawn in the capsules goes through this so the icon size, the
// baseline, the internal spacing and the hover/press treatment stay identical
// from one module to the next. Modules put their content inside it:
//
//   BarModule { Row { ... } }
//
// The click area sits underneath the content, so a module whose content has its
// own hit areas (tray icons, the overflow chip) keeps them, and everything else
// in the module still reports a click here.
Item {
    id: root

    default property alias content: contentRow.data

    // Turns on the hover pill and the click area.
    property bool interactive: false
    // A module that is switched on (tray icon present, recording running).
    property bool active: false
    // One icon size for the whole bar.
    property real iconSize: 15
    property real horizontalPadding: 3
    // Modules inherit the bar's text font so the numbers match the pill.
    property string textFontFamily: ""

    property bool hovered: false

    signal clicked()

    implicitWidth: contentRow.implicitWidth + horizontalPadding * 2
    implicitHeight: Math.max(iconSize, contentRow.implicitHeight)
    height: implicitHeight
    width: implicitWidth

    Rectangle {
        id: hoverPill

        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(StyleTokens.textPrimary, root.active ? 0.12 : 0.08)
        opacity: root.interactive && root.hovered ? 1 : 0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation { duration: StyleTokens.durationFast }
        }
    }

    MouseArea {
        id: hitArea

        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: root.interactive
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.clicked()
    }

    Row {
        id: contentRow

        anchors.centerIn: parent
        spacing: 6
    }
}
