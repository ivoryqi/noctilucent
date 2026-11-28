import QtQuick
import IslandBackend

// Workspace indicator: the active workspace is a wide accent pill, the
// others are small dots. Click a dot to switch.
Row {
    id: root

    property int currentWs: 1
    property int minCount: 5
    property real dotSize: 7
    property real activeWidth: 20
    readonly property int count: Math.min(10, Math.max(minCount, currentWs))

    signal workspaceRequested(int workspaceId)

    spacing: 6

    Repeater {
        model: root.count

        delegate: Rectangle {
            required property int index
            readonly property int workspaceId: index + 1
            readonly property bool active: workspaceId === root.currentWs

            anchors.verticalCenter: parent.verticalCenter
            width: active ? root.activeWidth : root.dotSize
            height: root.dotSize
            radius: height / 2
            color: active ? StyleTokens.accent : Qt.alpha(StyleTokens.textPrimary, dotArea.containsMouse ? 0.55 : 0.3)

            Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 140 } }

            MouseArea {
                id: dotArea
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.workspaceRequested(parent.workspaceId)
            }
        }
    }
}
