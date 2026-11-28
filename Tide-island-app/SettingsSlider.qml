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
    property string unit: ""
    property int maxTrackWidth: 360
    signal moved(real value)
    signal committed()

    readonly property real fraction: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0

    height: 52

    Text {
        anchors.left: parent.left
        anchors.top: parent.top
        text: slider.label
        color: Theme.textColor
        font.family: Theme.textFontFamily
        font.pixelSize: 14
    }

    Text {
        anchors.right: parent.right
        anchors.top: parent.top
        text: Math.round(slider.value) + (slider.unit.length ? " " + slider.unit : "")
        color: Theme.secondaryTextColor
        font.family: Theme.textFontFamily
        font.pixelSize: 13
    }

    Item {
        id: track
        anchors.left: parent.left
        anchors.bottom: parent.bottom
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
            }
            onPressed: (m) => update(m.x)
            onReleased: slider.committed()
            onPositionChanged: (m) => { if (pressed) update(m.x) }
        }
    }
}
