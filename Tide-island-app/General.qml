import TideIsland 1.0
import QtQuick.Controls
import QtQuick
import QtQuick.Shapes

PagePanel {
    id: root

    function intValue(key, fallback) {
        return String(ConfigStore.value(key, fallback))
    }

    function saveInt(key, value, fallback, minimumValue, maximumValue) {
        if (String(value).trim().length === 0) {
            return fallback
        }

        const parsedValue = Number(value)
        if (isNaN(parsedValue)) {
            return fallback
        }

        const roundedValue = Math.min(maximumValue, Math.max(minimumValue, Math.round(parsedValue)))
        ConfigStore.setValue(key, roundedValue)
        ConfigStore.save()
        return roundedValue
    }

    Flickable {
        id: scroller
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: content.height
        boundsBehavior: Flickable.StopAtBounds
        boundsMovement: Flickable.StopAtBounds
        interactive: false

        WheelHandler {
            target: null
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

            onWheel: function(event) {
                const rawDelta = event.pixelDelta.y !== 0 ? event.pixelDelta.y : event.angleDelta.y / 120 * 80
                const maxY = Math.max(0, scroller.contentHeight - scroller.height)
                scroller.contentY = Math.max(0, Math.min(maxY, scroller.contentY - rawDelta))
                event.accepted = true
            }
        }

        Item {
            id: content
            width: scroller.width
            height: weatherPanel.y + weatherPanel.height + 40

            Item {
                id: title
                x: 0
                y: 36
                width: content.width
                height: 150

                Rectangle {
                    id: headerIcon
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    width: 56
                    height: 56
                    radius: 28
                    color: Qt.alpha(Theme.textColor, 0.1)

                    Item {
                        anchors.centerIn: parent
                        width: 24
                        height: 24

                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer

                            ShapePath {
                                fillColor: "transparent"
                                strokeColor: Theme.textColor
                                strokeWidth: 2
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                PathSvg { path: "M4 21v-7 M4 10V3 M12 21v-9 M12 8V3 M20 21v-5 M20 12V3 M1 14h6 M9 8h6 M17 16h6" }
                            }
                        }
                    }
                }

                Text {
                    id: headerTitle
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: headerIcon.bottom
                    anchors.topMargin: 14
                    text: "General"
                    color: Theme.textColor
                    font.family: Theme.titleFontFamily
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: headerTitle.bottom
                    anchors.topMargin: 6
                    text: "Shape, size and behavior of the island."
                    color: Theme.subtleTextColor
                    font.family: Theme.textFontFamily
                    font.pixelSize: 14
                }
            }

            Text {
                id: apperanceTitle
                text: "Island apperance"
                anchors.top: title.bottom
                anchors.topMargin: 10
                anchors.left: parent.left
                anchors.leftMargin: 32
                anchors.right: parent.right
                anchors.rightMargin: 40
                font.family: Theme.titleFontFamily
                font.pixelSize: 23
                color: Theme.textColor
            }

            Rectangle {
                id: apperance
                color: Theme.cardBgColor
                radius: 16
                border.width: 1
                border.color: Theme.splitLineColor

                anchors.top: apperanceTitle.bottom
                anchors.topMargin: 15
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.right: parent.right
                anchors.rightMargin: 40
                height: apperanceColumn.implicitHeight + 36

                Column {
                    id: apperanceColumn

                    anchors.top: parent.top
                    anchors.topMargin: 18
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    spacing: 16

                    ConfigRow {
                        title: "Island Width"
                        description: "Width of island in clock mode"
                        keyName: "islandWidth"
                        useSlider: true
                        sliderMin: 40
                        sliderMax: 400
                        unit: "px"
                        fallbackText: "100"
                        numeric: true
                        width: parent.width
                    }

                    SplitLine { width: parent.width }

                    ConfigRow {
                        title: "Island Height"
                        description: "Height of island in clock mode"
                        keyName: "islandHeight"
                        useSlider: true
                        sliderMin: 20
                        sliderMax: 100
                        unit: "px"
                        fallbackText: "38"
                        numeric: true
                        width: parent.width
                    }

                    SplitLine { width: parent.width }

                    ConfigRow {
                        title: "Background Transparency"
                        description: "Opacity of the island background (0 = fully transparent, 100 = solid)"
                        keyName: "islandBackgroundOpacity"
                        useSlider: true
                        sliderMin: 0
                        sliderMax: 100
                        unit: "%"
                        fallbackText: "60"
                        numeric: true
                        minimumValue: 0
                        maximumValue: 100
                        width: parent.width
                    }

                    SplitLine { width: parent.width }

                    Item {
                        width: parent.width
                        height: Math.max(49, blurLabels.implicitHeight)

                        Column {
                            id: blurLabels
                            anchors.left: parent.left
                            anchors.right: blurSwitch.left
                            anchors.rightMargin: 18
                            anchors.top: parent.top
                            spacing: 5

                            Text {
                                text: "Background Blur"
                                font.family: Theme.textFontFamily
                                font.pixelSize: 18
                                color: Theme.textColor
                            }
                            Text {
                                width: parent.width
                                text: "Blur behind the island and all detail panels"
                                font.family: Theme.textFontFamily
                                font.pixelSize: 14
                                color: Theme.subtleTextColor
                                wrapMode: Text.Wrap
                            }
                        }

                        Switch {
                            id: blurSwitch
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: 40
                            height: 28
                            padding: 0
                            checked: {
                                const value = ConfigStore.value("islandBlurEnabled", true)
                                return typeof value === "boolean" ? value : true
                            }
                            Accessible.name: "Background Blur"
                            onToggled: {
                                ConfigStore.setValue("islandBlurEnabled", checked)
                                ConfigStore.save()
                            }

                            indicator: Rectangle {
                                width: 36
                                height: 22
                                y: (blurSwitch.height - height) / 2
                                radius: 11
                                color: blurSwitch.checked ? Theme.accentColor : Theme.controlPressedColor
                                border.width: blurSwitch.visualFocus ? 2 : 0
                                border.color: Theme.focusBorderColor

                                Rectangle {
                                    x: blurSwitch.checked ? 16 : 2
                                    y: 2
                                    width: 18
                                    height: 18
                                    radius: 9
                                    color: StyleTokens.textPrimaryBright
                                    Behavior on x {
                                        NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
                                    }
                                }
                            }
                        }
                    }

                    SplitLine { width: parent.width }

                    ClockFormatRow { width: parent.width }

                    SplitLine { width: parent.width }

                    ConfigRow {
                        title: "Reserved Top Space"
                        description: "Screen space reserved for the island (exclusive zone)"
                        keyName: "islandExclusiveZone"
                        useSlider: true
                        sliderMin: 0
                        sliderMax: 120
                        unit: "px"
                        fallbackText: "45"
                        numeric: true
                        minimumValue: 0
                        width: parent.width
                    }

                    SplitLine { width: parent.width }

                    ConfigRow {
                        title: "Top Margin"
                        description: "Distance between the island and the top of the screen"
                        keyName: "islandTopMargin"
                        useSlider: true
                        sliderMin: 0
                        sliderMax: 60
                        unit: "px"
                        fallbackText: "4"
                        numeric: true
                        minimumValue: 0
                        width: parent.width
                    }

                    SplitLine { width: parent.width }

                    ConfigRow {
                        title: "Island Position"
                        description: "X position of island"
                        keyName: "islandPositionX"
                        useSlider: true
                        sliderMin: 0
                        sliderMax: 100
                        unit: "%"
                        fallbackText: "50"
                        numeric: true
                        minimumValue: 0
                        maximumValue: 100
                        width: parent.width
                    }
                }
            }

            Text {
                id: customPageTitle
                text: "Custom Page"
                anchors.top: apperance.bottom
                anchors.topMargin: 34
                anchors.left: parent.left
                anchors.leftMargin: 32
                anchors.right: parent.right
                anchors.rightMargin: 40
                font.family: Theme.titleFontFamily
                font.pixelSize: 23
                color: Theme.textColor
            }

            CustomPage {
                id: customPagePanel
                anchors.top: customPageTitle.bottom
                anchors.topMargin: 15
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.right: parent.right
                anchors.rightMargin: 40
                height: implicitHeight
            }

            Text {
                id: tlpTitle
                text: "Power Profiles"
                anchors.top: customPagePanel.bottom
                anchors.topMargin: 34
                anchors.left: parent.left
                anchors.leftMargin: 32
                anchors.right: parent.right
                anchors.rightMargin: 40
                font.family: Theme.titleFontFamily
                font.pixelSize: 23
                color: Theme.textColor
            }

            TlpSettings {
                id: tlpPanel
                anchors.top: tlpTitle.bottom
                anchors.topMargin: 15
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.right: parent.right
                anchors.rightMargin: 40
                height: implicitHeight
            }

            Text {
                id: weatherTitle
                text: "Weather"
                anchors.top: tlpPanel.bottom
                anchors.topMargin: 34
                anchors.left: parent.left
                anchors.leftMargin: 32
                anchors.right: parent.right
                anchors.rightMargin: 40
                font.family: Theme.titleFontFamily
                font.pixelSize: 23
                color: Theme.textColor
            }

            WeatherSettings {
                id: weatherPanel
                anchors.top: weatherTitle.bottom
                anchors.topMargin: 15
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.right: parent.right
                anchors.rightMargin: 40
                height: implicitHeight
            }

        }
    }

    component SplitLine: Rectangle {
        height: 1
        color: Theme.splitLineColor
    }

    component ConfigRow: Item {
        id: row

        property string title: ""
        property string description: ""
        property string keyName: ""
        property string fallbackText: ""
        property bool numeric: false
        property int minimumValue: 1
        property int maximumValue: 1000
        property bool useSlider: false
        property int sliderMin: 0
        property int sliderMax: 100
        property string unit: "px"
        property int shownValue: Number(root.intValue(keyName, Number(fallbackText)))

        height: useSlider ? 84 : 49

        Text {
            id: rowTitle
            text: row.title
            font.family: Theme.textFontFamily
            font.pixelSize: 18
            color: Theme.textColor
            anchors.top: parent.top
            anchors.left: parent.left
        }

        Text {
            text: row.description
            font.family: Theme.textFontFamily
            font.pixelSize: 14
            anchors.top: rowTitle.bottom
            anchors.topMargin: 5
            anchors.left: rowTitle.left
            color: Theme.subtleTextColor
        }

        Text {
            visible: row.useSlider
            anchors.right: parent.right
            anchors.top: parent.top
            text: row.shownValue + " " + row.unit
            color: Theme.subtleTextColor
            font.family: Theme.textFontFamily
            font.pixelSize: 14
        }

        Slider {
            id: valueSlider
            visible: row.useSlider
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 22
            padding: 0
            from: row.sliderMin
            to: Math.max(row.sliderMax, row.shownValue)
            stepSize: 1
            snapMode: Slider.SnapAlways
            value: row.shownValue
            Accessible.name: row.title

            onMoved: row.shownValue = Math.round(value)
            onPressedChanged: {
                if (!pressed)
                    row.shownValue = root.saveInt(row.keyName, Math.round(value), Number(row.fallbackText),
                                                  row.minimumValue, row.maximumValue)
            }

            background: Rectangle {
                x: valueSlider.leftPadding
                y: valueSlider.topPadding + (valueSlider.availableHeight - height) / 2
                width: valueSlider.availableWidth
                height: 8
                radius: 4
                color: Qt.alpha(Theme.textColor, 0.12)

                Rectangle {
                    width: Math.max(8, valueSlider.visualPosition * parent.width)
                    height: parent.height
                    radius: 4
                    color: Theme.accentColor
                }
            }

            handle: Rectangle {
                x: valueSlider.leftPadding + valueSlider.visualPosition * (valueSlider.availableWidth - width)
                y: valueSlider.topPadding + (valueSlider.availableHeight - height) / 2
                width: 6
                height: 18
                radius: 3
                color: StyleTokens.textPrimaryBright
                visible: false
            }
        }

        ConfigTextField {
            id: field
            visible: !row.useSlider
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: row.numeric ? 100 : 230
            height: 36
            placeholderText: row.fallbackText
            inputMethodHints: row.numeric ? Qt.ImhDigitsOnly : Qt.ImhNone
            validator: row.numeric ? intValidator : null

            Component.onCompleted: {
                text = root.intValue(row.keyName, Number(row.fallbackText))
            }

            onAccepted: row.commit()
            onEditingFinished: row.commit()
        }

        IntValidator {
            id: intValidator
            bottom: row.minimumValue
            top: row.maximumValue
        }

        function commit() {
            if (numeric) {
                field.text = String(root.saveInt(row.keyName, field.text, Number(row.fallbackText), row.minimumValue, row.maximumValue))
            }
        }
    }

    component ClockFormatRow: Item {
        id: clockRow

        property string selectedFormat: String(ConfigStore.value("clockFormat", "12")) === "24" ? "24" : "12"

        height: 49

        Text {
            id: clockTitle
            text: "Clock Format"
            font.family: Theme.textFontFamily
            font.pixelSize: 18
            color: Theme.textColor
            anchors.top: parent.top
            anchors.left: parent.left
        }

        Text {
            text: "Choose 12-hour or 24-hour time"
            font.family: Theme.textFontFamily
            font.pixelSize: 14
            anchors.top: clockTitle.bottom
            anchors.topMargin: 5
            anchors.left: clockTitle.left
            color: Theme.subtleTextColor
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Repeater {
                model: ["12", "24"]

                Rectangle {
                    id: formatButton
                    readonly property bool selected: clockRow.selectedFormat === modelData

                    width: 82
                    height: 36
                    radius: 7
                    color: selected ? Theme.cardBgColor
                                    : formatMouse.pressed ? Theme.controlPressedColor
                                                          : Theme.componentBgColor
                    border.width: 1
                    border.color: Theme.inputBorderColor

                    Behavior on color { ColorAnimation { duration: Theme.animationDuration } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animationDuration } }

                    Text {
                        anchors.centerIn: parent
                        text: modelData + " hour"
                        color: formatButton.selected ? Theme.textColor : Theme.secondaryTextColor
                        font.family: Theme.textFontFamily
                        font.pixelSize: 14
                        font.weight: formatButton.selected ? Font.DemiBold : Font.Normal
                    }

                    MouseArea {
                        id: formatMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            clockRow.selectedFormat = modelData
                            ConfigStore.setValue("clockFormat", modelData)
                            ConfigStore.save()
                        }
                    }
                }
            }
        }
    }
}
