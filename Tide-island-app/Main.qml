import QtQuick
import QtQuick.Controls
import QtQuick.Shapes
import TideIsland 1.0

ApplicationWindow {
    id: window
    visible: true
    width: 1000
    height: 600
    minimumWidth: 860
    minimumHeight: 600
    title: "Noctilucent Settings"
    color: Theme.totalBgColor
    palette.window: Theme.totalBgColor
    palette.windowText: Theme.textColor
    palette.base: Theme.inputBgColor
    palette.alternateBase: Theme.componentBgColor
    palette.text: Theme.textColor
    palette.button: Theme.mutedButtonColor
    palette.buttonText: Theme.mutedButtonTextColor
    palette.highlight: Theme.selectedColor
    palette.highlightedText: Theme.buttonTextColor
    palette.placeholderText: Theme.subtleTextColor

    property int currentPage: 1
    property var pageHistory: [1]
    property int historyPos: 0
    property bool historyNavigating: false

    Behavior on color {
        ColorAnimation { duration: Theme.animationDuration }
    }

    function pageForIndex(index) {
        switch (index) {
        case 1:
            return generalPage
        case 2:
            return clockPage
        case 3:
            return appearancePage
        case 4:
            return interactionPage
        case 5:
            return launcherPage
        case 6:
            return controlCenterPage
        case 7:
            return lockScreenPage
        case 8:
            return shortcutPage
        case 9:
            return mediaPage
        case 10:
            return recorderPage
        case 11:
            return osdPage
        case 12:
            return capturePage
        default:
            return null
        }
    }

    function stepHistory(delta) {
        const target = historyPos + delta
        if (target < 0 || target >= pageHistory.length)
            return
        historyNavigating = true
        historyPos = target
        selectPage(pageHistory[target])
        historyNavigating = false
    }

    function selectPage(index) {
        if (index === currentPage) {
            return
        }

        const nextPage = pageForIndex(index)
        if (!nextPage) {
            return
        }

        const previousPage = pageForIndex(currentPage)
        currentPage = index
        if (!historyNavigating) {
            const trimmed = pageHistory.slice(0, historyPos + 1)
            trimmed.push(index)
            pageHistory = trimmed
            historyPos = trimmed.length - 1
        }

        if (previousPage) {
            previousPage.hidePage()
        }

        if (nextPage) {
            nextPage.showPage()
        }
    }

    Rectangle{// main split line
        id:mainSplitLine
        height: parent.height - 60
        width:2
        color: Theme.splitLineColor
        x: 180
        y: 30

        DragHandler {
            target: parent
            xAxis.enabled: true
            yAxis.enabled: false
            xAxis.minimum: 50
            xAxis.maximum: 250
        }

        MouseArea{
            anchors.fill:parent
            acceptedButtons: Qt.NoButton
            cursorShape: Qt.SizeHorCursor
        }
    }

    Item {
        id: outline
        width: mainSplitLine.x
        height: window.height

        readonly property bool compact: width < 130
        property string navQuery: ""
        readonly property var navItems: [
            { page: 1, label: "Bar & Island", path: "M3 5h18a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z" },
            { page: 9, label: "Media", path: "M9 18V5l12-2v13 M3 18a3 3 0 1 0 6 0a3 3 0 1 0 -6 0 M15 16a3 3 0 1 0 6 0a3 3 0 1 0 -6 0" },
            { page: 10, label: "Recorder", path: "M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0 M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0" },
            { page: 11, label: "On-screen display", path: "M3 5h18v14H3z M7 12h10 M13 9v6" },
            { page: 12, label: "Capture", path: "M4 8V5a1 1 0 0 1 1-1h3 M16 4h3a1 1 0 0 1 1 1v3 M20 16v3a1 1 0 0 1-1 1h-3 M8 20H5a1 1 0 0 1-1-1v-3 M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0" },
            { page: 2, label: "Clock & Date", path: "M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0 M12 7v5l3 3" },
            { page: 3, label: "Appearance", path: "M12 3a9 9 0 1 0 0 18c1.1 0 2-.9 2-2 0-.5-.2-1-.5-1.3-.3-.4-.5-.8-.5-1.3 0-1.1.9-2 2-2h2.4a3.6 3.6 0 0 0 3.6-3.6C21 6.6 17 3 12 3z" },
            { page: 4, label: "Motion", path: "M4 4l7 17 2.5-7.5L21 11z" },
            { page: 5, label: "Launcher", path: "M3 11a8 8 0 1 0 16 0a8 8 0 1 0 -16 0 M21 21l-4.3-4.3" },
            { page: 6, label: "Control Center", path: "M4 21v-7 M4 10V3 M12 21v-9 M12 8V3 M20 21v-5 M20 12V3 M1 14h6 M9 8h6 M17 16h6" },
            { page: 7, label: "Lock Screen", path: "M5 11h14v10H5z M8 11V7a4 4 0 0 1 8 0v4" },
            { page: 8, label: "System", path: "M2 6h20v12H2z M6 10h.01 M10 10h.01 M14 10h.01 M18 10h.01 M7 14h10" }
        ]

        Text {
            id: title
            anchors.horizontalCenter: parent.horizontalCenter
            y: 34
            color: Theme.textColor
            text: outline.compact ? "N" : "Noctilucent"
            font.pixelSize: 20
            font.family: Theme.titleFontFamily

            Behavior on color { ColorAnimation { duration: Theme.animationDuration } }

            MouseArea {
                hoverEnabled: true
                anchors.fill: parent
                onEntered: title.color = Theme.selectedColor
                onExited: title.color = Theme.textColor
                onClicked: Qt.openUrlExternally("https://github.com/enhaoswen/Tide-island")
            }
        }

        Rectangle {
            id: navSearch
            visible: !outline.compact
            anchors.top: parent.top
            anchors.topMargin: 78
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            height: 34
            radius: 12
            color: Qt.alpha(Theme.textColor, navSearchInput.activeFocus ? 0.09 : 0.06)

            Behavior on color { ColorAnimation { duration: Theme.animationDuration } }

            Item {
                id: searchGlyph
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14

                Item {
                    width: 24
                    height: 24
                    scale: 14 / 24
                    transformOrigin: Item.TopLeft

                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            fillColor: "transparent"
                            strokeColor: Qt.alpha(Theme.textColor, 0.5)
                            strokeWidth: 2
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M3 11a8 8 0 1 0 16 0a8 8 0 1 0 -16 0 M21 21l-4.3-4.3" }
                        }
                    }
                }
            }

            TextInput {
                id: navSearchInput
                anchors.left: searchGlyph.right
                anchors.leftMargin: 8
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.textColor
                selectionColor: Theme.selectedColor
                font.family: Theme.textFontFamily
                font.pixelSize: 13
                clip: true
                selectByMouse: true
                onTextChanged: outline.navQuery = text.trim().toLowerCase()

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: navSearchInput.text === ""
                    text: "Search Settings"
                    color: Qt.alpha(Theme.textColor, 0.4)
                    font: navSearchInput.font
                }
            }
        }

        Column {
            anchors.top: parent.top
            anchors.topMargin: outline.compact ? 90 : 124
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 4

            Repeater {
                model: outline.navItems.filter(item =>
                    outline.navQuery === "" || item.label.toLowerCase().indexOf(outline.navQuery) >= 0)

                delegate: Rectangle {
                    id: navRow
                    required property var modelData
                    readonly property bool picked: window.currentPage === modelData.page

                    width: parent.width
                    height: 40
                    radius: 12
                    color: picked ? Qt.alpha(Theme.textColor, 0.09)
                                  : (navMouse.containsMouse ? Qt.alpha(Theme.textColor, 0.05) : "transparent")

                    Behavior on color { ColorAnimation { duration: Theme.animationDuration } }

                    Rectangle {
                        id: navDot
                        anchors.left: parent.left
                        anchors.leftMargin: outline.compact ? (parent.width - width) / 2 : 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 26
                        height: 26
                        radius: 13
                        color: navRow.picked ? Theme.selectedColor : Qt.alpha(Theme.textColor, 0.08)

                        Behavior on color { ColorAnimation { duration: Theme.animationDuration } }

                        Item {
                            anchors.centerIn: parent
                            width: 14
                            height: 14

                            Item {
                                width: 24
                                height: 24
                                scale: 14 / 24
                                transformOrigin: Item.TopLeft

                                Shape {
                                    anchors.fill: parent
                                    preferredRendererType: Shape.CurveRenderer

                                    ShapePath {
                                        fillColor: "transparent"
                                        strokeColor: navRow.picked ? Theme.buttonTextColor : Theme.textColor
                                        strokeWidth: 2
                                        capStyle: ShapePath.RoundCap
                                        joinStyle: ShapePath.RoundJoin
                                        PathSvg { path: navRow.modelData.path }
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        visible: !outline.compact
                        anchors.left: navDot.right
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: navRow.modelData.label
                        color: Theme.textColor
                        elide: Text.ElideRight
                        font.family: Theme.textFontFamily
                        font.pixelSize: 14
                        font.weight: navRow.picked ? Font.DemiBold : Font.Normal
                    }

                    MouseArea {
                        id: navMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: window.selectPage(navRow.modelData.page)
                    }
                }
            }
        }

        Rectangle {
            id: appearanceButton
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 36
            height: 40
            radius: 12
            color: appearanceMouse.containsMouse ? Qt.alpha(Theme.textColor, 0.05) : "transparent"

            Rectangle {
                id: modeDot
                anchors.left: parent.left
                anchors.leftMargin: outline.compact ? (parent.width - width) / 2 : 8
                anchors.verticalCenter: parent.verticalCenter
                width: 26
                height: 26
                radius: 13
                color: Qt.alpha(Theme.textColor, 0.08)

                Item {
                    anchors.centerIn: parent
                    width: 14
                    height: 14

                    Item {
                        width: 24
                        height: 24
                        scale: 14 / 24
                        transformOrigin: Item.TopLeft

                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer

                            ShapePath {
                                fillColor: "transparent"
                                strokeColor: Theme.textColor
                                strokeWidth: 2
                                capStyle: ShapePath.RoundCap
                                joinStyle: ShapePath.RoundJoin
                                PathSvg {
                                    path: Theme.darkMode
                                        ? "M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9z"
                                        : "M8 12a4 4 0 1 0 8 0a4 4 0 1 0 -8 0 M12 2v2 M12 20v2 M4.93 4.93l1.41 1.41 M17.66 17.66l1.41 1.41 M2 12h2 M20 12h2 M6.34 17.66l-1.41 1.41 M19.07 4.93l-1.41 1.41"
                                }
                            }
                        }
                    }
                }
            }

            Text {
                visible: !outline.compact
                anchors.left: modeDot.right
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: Theme.darkMode ? "Dark" : "Light"
                color: Theme.textColor
                font.family: Theme.textFontFamily
                font.pixelSize: 14
            }

            MouseArea {
                id: appearanceMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: backend.setColorScheme(Theme.darkMode ? "light" : "dark")
            }
        }
    }

    Item{
        id: page
        anchors.left: mainSplitLine.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        Row {
            id: historyButtons
            x: 24
            y: 12
            spacing: 8
            z: 10

            Repeater {
                model: [
                    { delta: -1, path: "M10 3L5 8l5 5" },
                    { delta: 1, path: "M6 3l5 5-5 5" }
                ]
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool enabledNav: modelData.delta < 0
                        ? window.historyPos > 0
                        : window.historyPos < window.pageHistory.length - 1
                    width: 30
                    height: 30
                    radius: 15
                    color: Qt.alpha(Theme.textColor, navArea.containsMouse && enabledNav ? 0.14 : 0.08)
                    opacity: enabledNav ? 1 : 0.4

                    Shape {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            fillColor: "transparent"
                            strokeColor: Theme.textColor
                            strokeWidth: 1.8
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: modelData.path }
                        }
                    }

                    MouseArea {
                        id: navArea
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: parent.enabledNav
                        cursorShape: Qt.PointingHandCursor
                        onClicked: window.stepHistory(modelData.delta)
                    }
                }
            }
        }

        General{
            id: generalPage
            anchors.fill:parent
            visible: true
            opacity: 1
        }

        MediaSettings {
            id: mediaPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        RecorderSettings {
            id: recorderPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        OsdSettings {
            id: osdPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        CaptureSettings {
            id: capturePage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        ClockSettings {
            id: clockPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        AppearanceSettings {
            id: appearancePage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        Interaction {
            id: interactionPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        ApplicationLauncherSettings {
            id: launcherPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        ControlCenterSettings {
            id: controlCenterPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        LockScreenSettings {
            id: lockScreenPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

        Shortcut {
            id: shortcutPage
            anchors.fill: parent
            visible: false
            opacity: 0
        }

    }

    Rectangle {
        id: configErrorBanner

        readonly property bool hasError: ConfigStore.errorString.length > 0

        z: 20
        visible: hasError
        opacity: hasError ? 1 : 0
        anchors.left: mainSplitLine.right
        anchors.leftMargin: 24
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 18
        height: Math.max(48, errorText.implicitHeight + 20)
        radius: 8
        color: Theme.errorBgColor
        border.width: 1
        border.color: Theme.errorBorderColor

        Behavior on opacity { NumberAnimation { duration: Theme.animationDuration } }

        Text {
            id: errorText

            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: rewriteButton.left
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: "Config file error: " + ConfigStore.errorString
            color: Theme.errorTextColor
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.family: Theme.textFontFamily
            font.pixelSize: 13
        }

        Rectangle {
            id: rewriteButton

            width: 112
            height: 32
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            radius: 6
            color: rewriteMouse.pressed ? Theme.buttonPressedColor
                                        : rewriteMouse.containsMouse ? Theme.buttonHoverColor
                                                                    : Theme.buttonColor

            Behavior on color { ColorAnimation { duration: Theme.animationDuration } }

            Text {
                anchors.centerIn: parent
                text: "Rewrite"
                color: Theme.buttonTextColor
                font.family: Theme.textFontFamily
                font.pixelSize: 13
            }

            MouseArea {
                id: rewriteMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ConfigStore.save()
            }
        }
    }
}
