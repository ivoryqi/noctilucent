import QtQuick
import TideIsland 1.0

// Segmented choice stored as a string in ConfigStore.
// options: [{ value: "12", label: "12 hour" }, ...]
Item {
    id: row
    property string title: ""
    property string description: ""
    property string keyName: ""
    property string fallbackValue: ""
    property var options: []

    height: Math.max(52, 6 + rowTitle.implicitHeight + 3 + rowDesc.implicitHeight + 10)

    property string current: String(ConfigStore.value(keyName, fallbackValue))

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
        anchors.top: rowTitle.bottom
        anchors.topMargin: 3
        anchors.right: choiceRow.left
        anchors.rightMargin: 16
        text: row.description
        wrapMode: Text.WordWrap
        font.family: Theme.textFontFamily
        font.pixelSize: 12
        color: Theme.subtleTextColor
    }

    Row {
        id: choiceRow
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Repeater {
            model: row.options
            delegate: Rectangle {
                id: chip
                required property var modelData
                readonly property bool selected: row.current === modelData.value
                width: chipText.implicitWidth + 28
                height: 32
                radius: 16
                color: selected ? Theme.selectedColor : Qt.alpha(Theme.textColor, chipArea.containsMouse ? 0.12 : 0.08)
                Behavior on color { ColorAnimation { duration: Theme.animationDuration } }

                Text {
                    id: chipText
                    anchors.centerIn: parent
                    text: chip.modelData.label
                    color: chip.selected ? Theme.buttonTextColor : Theme.textColor
                    font.family: Theme.textFontFamily
                    font.pixelSize: 13
                    font.weight: chip.selected ? Font.DemiBold : Font.Normal
                }

                MouseArea {
                    id: chipArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        row.current = chip.modelData.value
                        ConfigStore.setValue(row.keyName, chip.modelData.value)
                        ConfigStore.save()
                    }
                }
            }
        }
    }
}
