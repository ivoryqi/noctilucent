import QtQuick
import TideIsland 1.0

// Accent toggle. Set `checked`; listen to `toggled(bool)`.
Item {
    id: sw
    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 46
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: sw.checked ? Theme.selectedColor : Qt.alpha(Theme.textColor, 0.14)
        Behavior on color { ColorAnimation { duration: Theme.animationDuration } }
    }

    Rectangle {
        width: 20
        height: 20
        radius: 10
        y: 3
        x: sw.checked ? parent.width - width - 3 : 3
        color: sw.checked ? Theme.buttonTextColor : Theme.textColor
        Behavior on x { NumberAnimation { duration: Theme.animationDuration; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.toggled(!sw.checked)
    }
}
