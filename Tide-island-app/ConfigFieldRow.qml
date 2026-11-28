import QtQuick
import TideIsland 1.0

// One setting stored in ConfigStore: title and description on the left, a dark
// rounded field on the right. Numeric rows clamp to [minimumValue, maximumValue].
Item {
    id: row

    property string title: ""
    property string description: ""
    property string keyName: ""
    property string fallbackText: ""
    property bool numeric: false
    property int minimumValue: 1
    property int maximumValue: 1000

    height: Math.max(52, 6 + rowTitle.implicitHeight + 3 + rowDesc.implicitHeight + 10)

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
        anchors.right: field.left
        anchors.rightMargin: 16
        text: row.description
        wrapMode: Text.WordWrap
        font.family: Theme.textFontFamily
        font.pixelSize: 12
        color: Theme.subtleTextColor
    }

    ConfigTextField {
        id: field
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: row.numeric ? 90 : 220
        height: 34
        placeholderText: row.fallbackText
        inputMethodHints: row.numeric ? Qt.ImhDigitsOnly : Qt.ImhNone
        validator: row.numeric ? intValidator : null

        Component.onCompleted: text = String(ConfigStore.value(row.keyName,
            row.numeric ? Number(row.fallbackText) : row.fallbackText))

        onAccepted: row.commit()
        onEditingFinished: row.commit()
    }

    IntValidator {
        id: intValidator
        bottom: row.minimumValue
        top: row.maximumValue
    }

    function commit() {
        if (!numeric) {
            ConfigStore.setValue(keyName, field.text)
            ConfigStore.save()
            return
        }
        const fallback = Number(fallbackText)
        let next = fallback
        if (String(field.text).trim().length > 0) {
            const parsed = Number(field.text)
            if (!isNaN(parsed))
                next = Math.min(maximumValue, Math.max(minimumValue, Math.round(parsed)))
        } else {
            field.text = String(fallback)
            return
        }
        ConfigStore.setValue(keyName, next)
        ConfigStore.save()
        field.text = String(next)
    }
}
