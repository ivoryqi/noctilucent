import QtQuick
import TideIsland 1.0

// Rounded group card. Children go in a column; add SettingsDivider between rows.
Rectangle {
    id: card
    default property alias rows: column.data
    property int padding: 16

    color: Theme.cardBgColor
    // Optional user override (Appearance > Corners); unset keeps 18.
    radius: {
        const own = Number(ConfigStore.value("cornerRadius_settingsCards", -1))
        if (!isNaN(own) && own >= 0) return own
        const all = Number(ConfigStore.value("cornerRadius", -1))
        return !isNaN(all) && all >= 0 ? all : 18
    }
    border.width: 1
    border.color: Theme.splitLineColor
    implicitHeight: column.implicitHeight + padding * 2

    Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: card.padding
        // Optional row spacing (Appearance > Layout); unset keeps 12.
        spacing: {
            const v = Number(ConfigStore.value("settingsSpacing", -1))
            return !isNaN(v) && v >= 0 ? Math.min(v, 28) : 12
        }
    }
}
