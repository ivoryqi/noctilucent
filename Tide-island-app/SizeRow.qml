import QtQuick
import TideIsland 1.0

// Optional panel width or height in pixels. Stored as -1 (or absent) = built-in size.
// The slider range is 70% to 160% of the default; the shell applies the same clamp.
Item {
    id: row
    property string title: ""
    property string keyName: ""
    property int defaultValue: 400

    height: 52

    readonly property real stored: {
        const v = Number(ConfigStore.value(keyName, -1))
        return isNaN(v) ? -1 : v
    }
    readonly property bool custom: stored >= 0
    readonly property real panelPercent: {
        const v = Number(ConfigStore.value("panelScale", -1))
        return isNaN(v) || v < 0 ? 100 : Math.max(80, Math.min(130, v))
    }
    readonly property real shown: Math.round(defaultValue * panelPercent / 100)

    SettingsSlider {
        anchors.fill: parent
        label: row.title + (row.custom ? "" : (row.panelPercent !== 100 ? "  (shared)" : "  (default)"))
        unit: "px"
        from: Math.round(row.defaultValue * 0.7)
        to: Math.round(row.defaultValue * 1.6)
        value: row.custom ? row.stored : row.shown
        onMoved: (v) => ConfigStore.setValue(row.keyName, Math.round(v))
        onCommitted: ConfigStore.save()
    }

    Text {
        visible: row.custom
        anchors.right: parent.right
        anchors.rightMargin: 70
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
