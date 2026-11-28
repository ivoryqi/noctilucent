import QtQuick
import IslandBackend
import "../island"

// Extra bar elements for the alternative bar styles. It fills the island
// window and draws up to four capsules (leftCap, centerCap, rightCap,
// mediaCap). Which ones show, and where, depends on barStyle:
//   split    workspaces left, clock centre, status right (island hidden)
//   music    media capsule with cava dots beside the clock pill
//   minimal  workspaces / battery / media appear beside the pill on hover
// The island window adds the caps to its input mask.
Item {
    id: root

    property string barStyle: "tide"
    property string textFontFamily: ""
    property real barHeight: 36
    property real topMargin: 8
    // Geometry of the island's own capsule (window coordinates).
    property real mainX: 0
    property real mainWidth: 0
    // 1 while the island's own capsule is shown, 0 when it is hidden.
    property real islandShown: 1
    property bool restingState: true
    property string timeText: ""
    property string dateText: ""
    property int currentWs: 1
    property int batteryCapacity: 0
    property bool isCharging: false
    property real currentVolume: -1
    property bool isMuted: false
    property bool wifiConnected: false
    property bool musicPlaying: false
    property var cavaLevels: []

    readonly property bool splitOn: barStyle === "split"
    readonly property bool musicOn: barStyle === "music"
    readonly property bool minimalOn: barStyle === "minimal"
    // The window turns the cava feed on only while it is needed.
    readonly property bool cavaWanted: (musicOn || minimalOn) && musicPlaying && restingState
    readonly property bool hovered: hoverArea.containsMouse
        || leftCap.hovered || rightCap.hovered
    readonly property real gap: 8
    readonly property real hoverReveal: minimalOn && restingState && islandShown > 0.5 && hovered ? 1 : 0

    // Exposed for the input mask.
    readonly property alias leftCapItem: leftCap
    readonly property alias centerCapItem: centerCap
    readonly property alias rightCapItem: rightCap
    readonly property alias mediaCapItem: mediaCap
    readonly property alias hoverZoneItem: hoverArea

    signal clockClicked()
    signal statusClicked()
    signal mediaClicked()
    signal workspaceRequested(int workspaceId)

    // Cava feed capped at about 30 fps.
    property var shownLevels: []
    Timer {
        interval: 33
        repeat: true
        running: root.cavaWanted
        onTriggered: root.shownLevels = root.cavaLevels
    }
    onCavaWantedChanged: if (!cavaWanted) shownLevels = []

    function volumeKind() {
        return root.isMuted || root.currentVolume === 0 ? "muted" : "volume";
    }

    // ── Hover zone (minimal style): the strip around the pill. ──────────
    MouseArea {
        id: hoverArea
        visible: root.minimalOn && root.restingState
        x: Math.max(0, root.mainX - 190)
        y: 0
        width: root.mainWidth + 380
        height: root.topMargin + root.barHeight + 8
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }

    // ── Left capsule: workspaces ────────────────────────────────────────
    Rectangle {
        id: leftCap

        readonly property bool wanted: root.splitOn
            ? root.islandShown < 0.5
            : root.hoverReveal > 0.5
        readonly property bool hovered: capArea.containsMouse

        height: root.barHeight
        width: leftRow.implicitWidth + 28
        radius: height / 2
        y: root.topMargin
        x: root.splitOn ? 16 : root.mainX - root.gap - width
        color: StyleTokens.panel
        border.width: 1
        border.color: Qt.alpha(StyleTokens.textPrimary, 0.08)
        opacity: wanted ? 1 : 0
        visible: opacity > 0.01
        scale: 0.94 + 0.06 * opacity

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        MouseArea {
            id: capArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }

        WorkspaceDots {
            id: leftRow
            anchors.centerIn: parent
            currentWs: root.currentWs
            onWorkspaceRequested: id => root.workspaceRequested(id)
        }
    }

    // ── Centre capsule (split): clock ───────────────────────────────────
    Rectangle {
        id: centerCap

        height: root.barHeight
        width: clockRow.implicitWidth + 32
        radius: height / 2
        y: root.topMargin
        x: Math.round((root.width - width) / 2)
        color: StyleTokens.panel
        border.width: 1
        border.color: Qt.alpha(StyleTokens.textPrimary, 0.08)
        opacity: root.splitOn && root.islandShown < 0.5 ? 1 : 0
        visible: opacity > 0.01
        scale: (0.94 + 0.06 * opacity) * (clockArea.pressed ? 0.97 : 1)

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 100 } }

        Row {
            id: clockRow
            anchors.centerIn: parent
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.timeText
                color: StyleTokens.textPrimaryBright
                font.pixelSize: 15
                font.weight: Font.Bold
                font.family: root.textFontFamily
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.dateText
                color: StyleTokens.textMuted
                font.pixelSize: 11
                font.family: root.textFontFamily
            }
        }

        MouseArea {
            id: clockArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clockClicked()
        }
    }

    // ── Right capsule: status (split) / media and battery (minimal) ─────
    Rectangle {
        id: rightCap

        readonly property bool wanted: root.splitOn
            ? root.islandShown < 0.5
            : root.hoverReveal > 0.5
        readonly property bool hovered: rightArea.containsMouse

        height: root.barHeight
        width: rightRow.implicitWidth + 28
        radius: height / 2
        y: root.topMargin
        x: root.splitOn ? root.width - 16 - width : root.mainX + root.mainWidth + root.gap
        color: StyleTokens.panel
        border.width: 1
        border.color: Qt.alpha(StyleTokens.textPrimary, 0.08)
        opacity: wanted ? 1 : 0
        visible: opacity > 0.01
        scale: (0.94 + 0.06 * opacity) * (rightArea.pressed ? 0.97 : 1)

        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 100 } }

        Row {
            id: rightRow
            anchors.centerIn: parent
            spacing: 12

            // Cava dots, minimal style only, while music plays.
            SwipeCavaBars {
                visible: root.minimalOn && root.musicPlaying
                anchors.verticalCenter: parent.verticalCenter
                levels: root.shownLevels
                barCount: 5
                barWidth: 3
                barSpacing: 3
                minimumBarHeight: 3
                height: 14
                barColor: StyleTokens.accent
            }

            BarGlyph {
                visible: root.splitOn
                anchors.verticalCenter: parent.verticalCenter
                kind: "wifi"
                color: root.wifiConnected ? StyleTokens.textPrimaryBright : Qt.alpha(StyleTokens.textPrimary, 0.35)
            }

            BarGlyph {
                visible: root.splitOn
                anchors.verticalCenter: parent.verticalCenter
                kind: root.volumeKind()
                color: root.isMuted ? Qt.alpha(StyleTokens.textPrimary, 0.35) : StyleTokens.textPrimaryBright
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                BarGlyph {
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "battery"
                    level: root.batteryCapacity / 100
                    color: root.batteryCapacity <= 15 && !root.isCharging
                        ? StyleTokens.danger : StyleTokens.textPrimaryBright
                }

                BarGlyph {
                    visible: root.isCharging
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "bolt"
                    color: StyleTokens.accent
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.batteryCapacity + "%"
                    color: StyleTokens.textPrimaryBright
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    font.family: root.textFontFamily
                }
            }
        }

        MouseArea {
            id: rightArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.statusClicked()
        }
    }

    // ── Media capsule (music style): cava dots beside the clock pill ────
    Rectangle {
        id: mediaCap

        readonly property bool wanted: root.musicOn && root.musicPlaying
            && root.restingState && root.islandShown > 0.5
        readonly property real fullWidth: mediaBars.implicitWidth + 28

        height: root.barHeight
        width: wanted ? fullWidth : 0
        radius: height / 2
        y: root.topMargin
        x: root.mainX + root.mainWidth + root.gap
        color: StyleTokens.panel
        border.width: 1
        border.color: Qt.alpha(StyleTokens.textPrimary, 0.08)
        opacity: wanted ? 1 : 0
        visible: width > 1 && opacity > 0.01
        clip: true

        Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }

        SwipeCavaBars {
            id: mediaBars
            anchors.centerIn: parent
            levels: root.shownLevels
            barCount: 8
            barWidth: 4
            barSpacing: 3
            minimumBarHeight: 4
            height: 18
            barColor: StyleTokens.accent
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.mediaClicked()
        }
    }
}
