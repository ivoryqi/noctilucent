import QtQuick
import IslandBackend
import "../island"

// Extra capsules for the alternative bar styles, drawn in the island window
// next to the island's own pill (which stays the real bar). It fills the island
// window and draws up to three capsules (leftCap, rightCap, mediaCap). Which ones show, and where, depends on barStyle:
//   music    artist capsule left of the pill, cava dots capsule right,
//            both only while music plays
//   minimal  workspaces left, cava dots + battery right, always shown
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
    // General > Background Transparency (0-100), same as the island capsule.
    property int bgOpacity: 100
    property real currentVolume: -1
    property bool isMuted: false
    property bool wifiConnected: false
    property bool musicPlaying: false
    property string artistText: ""
    property var cavaLevels: []

    readonly property bool musicOn: barStyle === "music"
    readonly property bool minimalOn: barStyle === "minimal"
    // The window turns the cava feed on only while it is needed.
    readonly property bool cavaWanted: (musicOn || minimalOn) && musicPlaying && restingState
    readonly property real gap: 6
    readonly property color capColor: Qt.rgba(StyleTokens.panel.r, StyleTokens.panel.g,
        StyleTokens.panel.b, bgOpacity / 100.0)
    // minimal: workspaces and status capsules are always shown beside the pill.
    readonly property bool sidesShown: minimalOn && restingState && islandShown > 0.5

    // Exposed for the input mask.
    readonly property alias leftCapItem: leftCap
    readonly property alias rightCapItem: rightCap
    readonly property alias mediaCapItem: mediaCap
    readonly property alias artistCapItem: artistCap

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

    // ── Left capsule: workspaces ────────────────────────────────────────
    Rectangle {
        id: leftCap

        readonly property bool wanted: root.sidesShown

        height: root.barHeight
        width: leftRow.implicitWidth + 28
        radius: height / 2
        y: root.topMargin
        x: root.mainX - root.gap - width
        color: root.capColor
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

    // ── Right capsule: status (split) / media and battery (minimal) ─────
    Rectangle {
        id: rightCap

        readonly property bool wanted: root.sidesShown

        height: root.barHeight
        width: rightRow.implicitWidth + 28
        radius: height / 2
        y: root.topMargin
        x: root.mainX + root.mainWidth + root.gap
        color: root.capColor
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

    // ── Artist capsule (music style): left of the clock pill ────────────
    Rectangle {
        id: artistCap

        readonly property bool wanted: root.musicOn && root.musicPlaying
            && root.restingState && root.islandShown > 0.5 && root.artistText !== ""
        readonly property real textW: Math.min(190, Math.ceil(artistMetrics.advanceWidth))

        height: root.barHeight
        width: wanted ? textW + 32 : 0
        radius: height / 2
        y: root.topMargin
        x: root.mainX - root.gap - width
        color: root.capColor
        border.width: 1
        border.color: Qt.alpha(StyleTokens.textPrimary, 0.08)
        opacity: wanted ? 1 : 0
        visible: width > 1 && opacity > 0.01
        clip: true

        Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }

        TextMetrics {
            id: artistMetrics
            font.pixelSize: 12
            font.weight: Font.Medium
            font.family: root.textFontFamily
            text: root.artistText
        }

        Text {
            anchors.centerIn: parent
            width: artistCap.textW
            text: root.artistText
            color: StyleTokens.textPrimaryBright
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 12
            font.weight: Font.Medium
            font.family: root.textFontFamily
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.mediaClicked()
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
        color: root.capColor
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
