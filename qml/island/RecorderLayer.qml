import QtQuick
import QtQuick.Layouts
import IslandBackend

// Recorder panel: start/stop, pause, live timer, the current options and the
// latest recordings. State lives in RecorderService (shell.qml); this layer
// only shows it.
FocusScope {
    id: root

    property var recorder: null
    property bool showCondition: false
    property string iconFontFamily: ""
    property string textFontFamily: ""

    signal closeRequested()

    readonly property bool isRecording: recorder ? recorder.recording : false
    readonly property bool isPaused: recorder ? recorder.paused : false
    readonly property bool isBusy: recorder ? recorder.busy : false

    readonly property string summaryText: {
        if (!recorder)
            return "";
        const target = String(recorder.opt("recorderTarget", "screen"));
        const names = { screen: "Screen", region: "Region", portal: "Portal pick" };
        const audio = String(recorder.opt("recorderAudio", "system"));
        const audioNames = { none: "No audio", system: "System audio", mic: "Mic", both: "System + mic" };
        return (names[target] || target) + "  \u00b7  " + recorder.opt("recorderFps", 60) + " fps  \u00b7  "
            + String(recorder.opt("recorderContainer", "mp4")).toUpperCase() + "  \u00b7  " + (audioNames[audio] || audio);
    }

    focus: showCondition
    activeFocusOnTab: true
    anchors.fill: parent
    clip: true
    opacity: showCondition ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: root.showCondition ? StyleTokens.durationStandard : StyleTokens.durationFast
            easing.type: Easing.InOutQuad
        }
    }

    Keys.onEscapePressed: function(event) {
        root.closeRequested();
        event.accepted = true;
    }

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            if (root.recorder)
                root.recorder.toggleRecording();
            event.accepted = true;
        } else if (event.key === Qt.Key_P) {
            if (root.recorder)
                root.recorder.togglePause();
            event.accepted = true;
        }
    }

    onShowConditionChanged: {
        if (showCondition) {
            forceActiveFocus();
            if (recorder)
                recorder.refresh();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            // Record dot, drawn natively. Becomes a square while recording.
            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                radius: 22
                color: Qt.alpha(root.isRecording ? StyleTokens.danger : StyleTokens.textPrimary, 0.14)

                Rectangle {
                    anchors.centerIn: parent
                    width: root.isRecording ? 16 : 20
                    height: width
                    radius: root.isRecording ? 4 : width / 2
                    color: StyleTokens.danger
                    opacity: root.isPaused ? 0.45 : 1

                    Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    Behavior on radius { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: root.isRecording ? (root.isPaused ? "Paused" : "Recording") : "Recorder"
                    color: StyleTokens.textPrimaryBright
                    font.family: root.textFontFamily
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    text: root.summaryText
                    elide: Text.ElideRight
                    color: StyleTokens.textMuted
                    font.family: root.textFontFamily
                    font.pixelSize: 12
                }
            }

            Text {
                visible: root.isRecording
                text: root.recorder ? root.recorder.elapsedText : ""
                color: root.isPaused ? StyleTokens.textMuted : StyleTokens.textPrimaryBright
                font.family: root.textFontFamily
                font.pixelSize: 26
                font.weight: Font.Medium
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                radius: 21
                color: root.isRecording
                    ? Qt.alpha(StyleTokens.danger, startArea.containsMouse ? 0.32 : 0.22)
                    : (startArea.containsMouse ? StyleTokens.accent : Qt.alpha(StyleTokens.accent, 0.88))
                opacity: root.isBusy ? 0.6 : 1

                Behavior on color { ColorAnimation { duration: 100 } }

                Text {
                    anchors.centerIn: parent
                    text: root.isBusy ? (root.recorder ? root.recorder.statusText : "")
                        : (root.isRecording ? "Stop and save" : "Start recording")
                    color: root.isRecording ? StyleTokens.textPrimaryBright : StyleTokens.black
                    font.family: root.textFontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: startArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.recorder) root.recorder.toggleRecording()
                }
            }

            Rectangle {
                visible: root.isRecording
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                radius: 21
                color: Qt.alpha(StyleTokens.textPrimary, pauseArea.containsMouse ? 0.16 : 0.09)

                Behavior on color { ColorAnimation { duration: 100 } }

                // Pause bars, or a play triangle while paused.
                Row {
                    visible: !root.isPaused
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: 2
                        Rectangle {
                            width: 4
                            height: 14
                            radius: 2
                            color: StyleTokens.textPrimaryBright
                        }
                    }
                }

                Canvas {
                    visible: root.isPaused
                    anchors.centerIn: parent
                    width: 14
                    height: 16
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        ctx.fillStyle = StyleTokens.textPrimaryBright;
                        ctx.beginPath();
                        ctx.moveTo(1, 0);
                        ctx.lineTo(14, 8);
                        ctx.lineTo(1, 16);
                        ctx.closePath();
                        ctx.fill();
                    }
                }

                MouseArea {
                    id: pauseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.recorder) root.recorder.togglePause()
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: !!root.recorder && root.recorder.errorText.length > 0
            text: root.recorder ? root.recorder.errorText : ""
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            color: StyleTokens.danger
            font.family: root.textFontFamily
            font.pixelSize: 12
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Qt.alpha(StyleTokens.textPrimary, 0.08)
        }

        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: "Recent recordings"
                color: StyleTokens.textMuted
                font.family: root.textFontFamily
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                text: "Open folder"
                color: folderArea.containsMouse ? StyleTokens.accent : StyleTokens.textDim
                font.family: root.textFontFamily
                font.pixelSize: 12

                MouseArea {
                    id: folderArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.recorder) root.recorder.openPath(root.recorder.folder)
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: !root.recorder || root.recorder.recent.length === 0
            text: "Nothing recorded in " + (root.recorder ? root.recorder.folder : "")
            elide: Text.ElideMiddle
            color: StyleTokens.textDim
            font.family: root.textFontFamily
            font.pixelSize: 12
        }

        Repeater {
            model: root.recorder ? root.recorder.recent : []

            delegate: Rectangle {
                id: item
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredHeight: 34
                radius: 12
                color: itemArea.containsMouse ? Qt.alpha(StyleTokens.textPrimary, 0.08) : StyleTokens.transparent

                Behavior on color { ColorAnimation { duration: 100 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 10

                    Text {
                        Layout.fillWidth: true
                        text: item.modelData.name
                        elide: Text.ElideMiddle
                        color: StyleTokens.textPrimary
                        font.family: root.textFontFamily
                        font.pixelSize: 13
                    }

                    Text {
                        text: item.modelData.sizeMb + " MB  \u00b7  " + item.modelData.when
                        color: StyleTokens.textDim
                        font.family: root.textFontFamily
                        font.pixelSize: 11
                    }
                }

                MouseArea {
                    id: itemArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.recorder) root.recorder.openPath(item.modelData.path)
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
