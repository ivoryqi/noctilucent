import QtQuick
import TideIsland 1.0

// Optional corner radius. Stored as -1 (or absent) = use the built-in radius.
Item {
    id: row
    property string title: ""
    property string keyName: "cornerRadius"
    property int defaultValue: 28
    property int maximum: 60
    property string unit: "px"

    height: 52

    readonly property real stored: {
        const v = Number(ConfigStore.value(keyName, -1))
        return isNaN(v) ? -1 : v
    }
    readonly property bool custom: stored >= 0
    readonly property real shared: {
        if (keyName.indexOf("cornerRadius_") !== 0 || keyName === "cornerRadius_island") return -1
        const v = Number(ConfigStore.value("cornerRadius", -1))
        return isNaN(v) ? -1 : v
    }

    SettingsSlider {
        anchors.fill: parent
        label: row.title + (row.custom ? "" : (row.shared >= 0 ? "  (shared)" : "  (default)"))
        unit: row.unit
        from: 0
        to: row.maximum
        value: row.custom ? row.stored : (row.shared >= 0 ? row.shared : row.defaultValue)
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
