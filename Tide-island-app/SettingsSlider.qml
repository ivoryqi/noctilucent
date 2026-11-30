import QtQuick
import TideIsland 1.0

// Thick accent-filled track with a small pill handle. With `steps` > 0 it
// snaps to that many stops and draws tick dots. Width is capped.
Item {
    id: slider
    property real from: 0
    property real to: 100
    property real value: 0
    property int steps: 0
    property string label: ""
    property string description: ""
    property string unit: ""
    property int maxTrackWidth: 360
    signal moved(real value)
    signal committed()

    // A drag can end outside the window, and then the release never reaches the
    // MouseArea: the value would move but never save. Commit shortly after the
    // last move as well, so the setting always lands.
    Timer {
        id: commitTimer
        interval: 140
        onTriggered: slider.committed()
    }

    readonly property real fraction: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0

    // Same rhythm as ConfigToggleRow/ConfigFieldRow: title at 6, description 3
    // below it, then the track. Sizes itself so a wrapped description is never
    // drawn over the title.
    implicitHeight: titleText.implicitHeight
        + (slider.description.length > 0 ? 3 + descText.implicitHeight : 0)
        + 8 + track.height
    height: implicitHeight

    Text {
        id: titleText
        anchors.left: parent.left
        anchors.right: valueText.left
        anchors.rightMargin: 12
        anchors.top: parent.top
        anchors.topMargin: 6
        text: slider.label
        elide: Text.ElideRight
        color: Theme.textColor
        font.family: Theme.textFontFamily
        font.pixelSize: 15
    }

    Text {
        id: valueText
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 6
        text: Math.round(slider.value) + (slider.unit.length ? " " + slider.unit : "")
        color: Theme.secondaryTextColor
        font.family: Theme.textFontFamily
        font.pixelSize: 13
    }

    Text {
        id: descText
        visible: slider.description.length > 0
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: titleText.bottom
        anchors.topMargin: 3
        text: slider.description
        wrapMode: Text.WordWrap
        color: Theme.subtleTextColor
        font.family: Theme.textFontFamily
        font.pixelSize: 12
    }

    Item {
        id: track
        anchors.left: parent.left
        anchors.top: descText.visible ? descText.bottom : titleText.bottom
        anchors.topMargin: 8
        width: Math.min(parent.width, slider.maxTrackWidth)
        height: 22

        Rectangle {
            id: bar
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 18
            radius: 9
            color: Qt.alpha(Theme.textColor, 0.1)
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            height: bar.height
            radius: 9
            width: Math.max(height, slider.fraction * (track.width - handle.width) + handle.width)
            color: Qt.alpha(Theme.selectedColor, 0.55)
        }

        Repeater {
            model: slider.steps > 1 ? slider.steps + 1 : 0
            delegate: Rectangle {
                required property int index
                width: 4
                height: 4
                radius: 2
                anchors.verticalCenter: parent.verticalCenter
                x: handle.width / 2 + index / slider.steps * (track.width - handle.width) - 2
                color: Qt.alpha(Theme.textColor, index / slider.steps <= slider.fraction ? 0.0 : 0.4)
            }
        }

        Rectangle {
            id: handle
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 22
            radius: 5
            x: slider.fraction * (track.width - width)
            color: Theme.selectedColor
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function update(mouseX) {
                let f = Math.max(0, Math.min(1, (mouseX - handle.width / 2) / (track.width - handle.width)))
                if (slider.steps > 0)
                    f = Math.round(f * slider.steps) / slider.steps
                const v = slider.from + f * (slider.to - slider.from)
                slider.moved(slider.steps > 0 ? v : Math.round(v))
                commitTimer.restart()
            }
            onPressed: (m) => update(m.x)
            onReleased: {
                commitTimer.stop();
                slider.committed();
            }
            onPositionChanged: (m) => { if (pressed) update(m.x) }
        }
    }
}
