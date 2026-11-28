import QtQuick
import TideIsland 1.0

// Shared panel size in percent. Stored as -1 (or absent) = 100%.
Item {
    id: row
    property string title: ""
    property string keyName: "panelScale"
    property int defaultValue: 100
    property int minimum: 80
    property int maximum: 130

    height: 52

    readonly property real stored: {
        const v = Number(ConfigStore.value(keyName, -1))
        return isNaN(v) ? -1 : v
    }
    readonly property bool custom: stored >= 0

    SettingsSlider {
        anchors.fill: parent
        label: row.title + (row.custom ? "" : "  (default)")
        unit: "%"
        from: row.minimum
        to: row.maximum
        value: row.custom ? row.stored : row.defaultValue
        onMoved: (v) => ConfigStore.setValue(row.keyName, Math.round(v))
        onCommitted: ConfigStore.save()
    }

    Text {
        visible: row.custom
        anchors.right: parent.right
        anchors.rightMargin: 60
        anchors.top: parent.top
        text: "Reset"
        color: Theme.selectedColor
        font.family: Theme.textFontFamily
        font.pixelSize: 13

        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                ConfigStore.setValue(row.keyName, -1)
                ConfigStore.save()
            }
        }
    }
}
