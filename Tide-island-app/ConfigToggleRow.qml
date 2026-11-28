import QtQuick
import TideIsland 1.0

Item {
    id: row
    property string title: ""
    property string description: ""
    property string keyName: ""
    property bool fallbackValue: false

    height: Math.max(52, 6 + rowTitle.implicitHeight + 3 + rowDesc.implicitHeight + 10)

    property bool checked: {
        const v = ConfigStore.value(keyName, fallbackValue)
        return v === true || v === "true"
    }

    Text {
        id: rowTitle
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: 6
        text: row.title
        font.family: Theme.textFontFamily
        font.pixelSize: 15
        color: Theme.textColor
    }

    Text {
        id: rowDesc
        anchors.left: parent.left
        anchors.right: sw.left
        anchors.rightMargin: 16
        anchors.top: rowTitle.bottom
        anchors.topMargin: 3
        text: row.description
        wrapMode: Text.WordWrap
        font.family: Theme.textFontFamily
        font.pixelSize: 12
        color: Theme.subtleTextColor
    }

    SettingsSwitch {
        id: sw
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        checked: row.checked
        onToggled: (v) => {
            row.checked = v
            ConfigStore.setValue(row.keyName, v)
            ConfigStore.save()
        }
    }
}
