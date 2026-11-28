import QtQuick
import TideIsland 1.0

// Page shell: scrolling content with a rounded header card (icon, title,
// subtitle) followed by the page's cards and section labels.
PagePanel {
    id: root

    property string title: ""
    property string subtitle: ""
    property string iconPath: ""
    default property alias body: bodyColumn.data

    Flickable {
        id: scroller
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: content.height
        boundsBehavior: Flickable.StopAtBounds
        boundsMovement: Flickable.StopAtBounds
        interactive: false

        WheelHandler {
            target: null
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

            onWheel: function(event) {
                const rawDelta = event.pixelDelta.y !== 0 ? event.pixelDelta.y : event.angleDelta.y / 120 * 80
                const maxY = Math.max(0, scroller.contentHeight - scroller.height)
                scroller.contentY = Math.max(0, Math.min(maxY, scroller.contentY - rawDelta))
                event.accepted = true
            }
        }

        Item {
            id: content
            width: scroller.width
            height: bodyColumn.y + bodyColumn.height + 40

            Column {
                id: bodyColumn
                y: 56
                anchors.left: parent.left
                anchors.leftMargin: 24
                anchors.right: parent.right
                anchors.rightMargin: 24
                spacing: 14

                SettingsPageHeader {
                    width: parent.width
                    title: root.title
                    subtitle: root.subtitle
                    iconPath: root.iconPath
                }
            }
        }
    }
}
