import QtQuick
import TideIsland 1.0

// Rounded group card. Children go in a column; add SettingsDivider between rows.
Rectangle {
    id: card
    default property alias rows: column.data
    property int padding: 16

    color: Theme.cardBgColor
    radius: 18
    border.width: 1
    border.color: Theme.splitLineColor
    implicitHeight: column.implicitHeight + padding * 2

    Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: card.padding
        spacing: 12
    }
}
