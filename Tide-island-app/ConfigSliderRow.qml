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

    // The slider lays out title, description and track itself, so the row is
    // exactly as tall as its content.
    height: sliderItem.height

    property real current: {
        const v = Number(ConfigStore.value(keyName, fallbackValue))
        return isNaN(v) ? fallbackValue : v
    }

    SettingsSlider {
        id: sliderItem
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        label: row.title
        description: row.description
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
