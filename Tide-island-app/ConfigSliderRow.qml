import QtQuick
import TideIsland 1.0

// ConfigStore-backed slider row with the label above and the value on the right.
Item {
    id: row
    property string title: ""
    property string description: ""
    property string keyName: ""
    property real fallbackValue: 0
    property real from: 0
    property real to: 100
    property string unit: ""
    property int steps: 0

    height: description.length > 0 ? 70 : 52

    property real current: {
        const v = Number(ConfigStore.value(keyName, fallbackValue))
        return isNaN(v) ? fallbackValue : v
    }

    Text {
        visible: row.description.length > 0
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: 20
        text: row.description
        color: Theme.subtleTextColor
        font.family: Theme.textFontFamily
        font.pixelSize: 12
    }

    SettingsSlider {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 52
        anchors.topMargin: row.description.length > 0 ? 18 : 0
        label: row.title
        unit: row.unit
        from: row.from
        to: row.to
        steps: row.steps
        value: row.current
        onMoved: (v) => {
            row.current = v
            ConfigStore.setValue(row.keyName, Math.round(v))
        }
        onCommitted: ConfigStore.save()
    }
}
