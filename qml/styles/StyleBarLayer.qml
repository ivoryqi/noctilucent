import QtQuick
import Quickshell.Services.Mpris
import IslandBackend
import "../island"

// Extra capsules for the alternative bar styles, drawn in the island window
// next to the island's own pill (which stays the real bar). It fills the island
// window and draws up to three capsules (leftCap, rightCap, mediaCap). Which ones show, and where, depends on barStyle:
//   music    workspaces capsule left of the pill (always), cava dots
//            capsule right while music plays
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
    // User option (Media settings): hide the audio-reactive dots capsule entirely.
    property bool cavaDotsEnabled: true
    property var cavaLevels: []
    // Minimal bar modules. The tray and the recording dot are on, the two
    // optional readouts are off, so the bar looks the way it did until they
    // are switched on in Settings > Appearance > Minimal bar.
    property bool trayEnabled: UserConfig.barTrayEnabled !== false
    property int trayMaxVisible: Number(UserConfig.barTrayMaxVisible) > 0
        ? Number(UserConfig.barTrayMaxVisible) : 5
    property bool nowPlayingEnabled: UserConfig.barNowPlayingEnabled === true
    property bool networkEnabled: UserConfig.barNetworkEnabled === true
    property bool recordingEnabled: UserConfig.barRecordingEnabled !== false
    property bool recordingActive: SystemServices.screenRecordingActive === true
    readonly property var playingPlayer: {
        const players = Mpris.players && Mpris.players.values !== undefined
            ? Mpris.players.values : Mpris.players;
        if (!players)
            return null;
        for (let i = 0; i < players.length; ++i) {
            const player = players[i];
            if (player && player.playbackState === MprisPlaybackState.Playing && player.trackTitle)
                return player;
        }
        return null;
    }
    property string mediaTitle: playingPlayer ? String(playingPlayer.trackTitle || "") : ""
    property string mediaArtist: playingPlayer ? String(playingPlayer.trackArtist || "") : ""

    readonly property bool musicOn: barStyle === "music"
    readonly property bool minimalOn: barStyle === "minimal"
    // The window turns the cava feed on only while it is needed.
    readonly property bool cavaWanted: cavaDotsEnabled && (musicOn || minimalOn) && musicPlaying && restingState
    readonly property real gap: 6
    readonly property color capColor: Qt.rgba(StyleTokens.panel.r, StyleTokens.panel.g,
        StyleTokens.panel.b, bgOpacity / 100.0)
    // minimal and music: the workspaces capsule is always shown left of the pill
    // (minimal also shows the status capsule on the right).
    readonly property bool sidesShown: (minimalOn || musicOn) && restingState && islandShown > 0.5

    // Exposed for the input mask.
    readonly property alias leftCapItem: leftCap
    readonly property alias rightCapItem: rightCap
    readonly property alias mediaCapItem: mediaCap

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

        readonly property bool wanted: root.minimalOn && root.sidesShown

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

        // The capsule's own click area sits under the modules, so a tray icon
        // or the now-playing text gets the click first and everything else
        // still opens the control center.
        MouseArea {
            id: rightArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.statusClicked()
        }

        Row {
            id: rightRow
            anchors.centerIn: parent
            // Modules carry their own padding, so 8 here reads as a consistent
            // gap between them and keeps the capsule from looking cramped.
            spacing: 8

            // Cava dots, minimal style only, while music plays.
            SwipeCavaBars {
                visible: root.cavaDotsEnabled && root.minimalOn && root.musicPlaying
                anchors.verticalCenter: parent.verticalCenter
                levels: root.shownLevels
                barCount: 5
                barWidth: 3
                barSpacing: 3
                minimumBarHeight: 3
                height: 14
                barColor: StyleTokens.accent
            }

            BarRecording {
                anchors.verticalCenter: parent.verticalCenter
                active: root.recordingEnabled && root.recordingActive
            }

            Loader {
                anchors.verticalCenter: parent.verticalCenter
                active: root.trayEnabled
                sourceComponent: BarTray {
                    textFontFamily: root.textFontFamily
                    maxVisible: root.trayMaxVisible
                }
            }

            Loader {
                anchors.verticalCenter: parent.verticalCenter
                active: root.nowPlayingEnabled
                sourceComponent: BarMedia {
                    textFontFamily: root.textFontFamily
                    title: root.mediaTitle
                    artist: root.mediaArtist
                    playing: root.musicPlaying
                    onClicked: root.mediaClicked()
                }
            }

            Loader {
                anchors.verticalCenter: parent.verticalCenter
                active: root.networkEnabled
                sourceComponent: BarNetwork {
                    textFontFamily: root.textFontFamily
                }
            }

            BarBattery {
                anchors.verticalCenter: parent.verticalCenter
                textFontFamily: root.textFontFamily
                level: root.batteryCapacity
                charging: root.isCharging
            }
        }

    }

    // ── Media capsule (music style): cava dots beside the clock pill ────
    Rectangle {
        id: mediaCap

        readonly property bool wanted: root.cavaDotsEnabled && root.musicOn && root.musicPlaying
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
