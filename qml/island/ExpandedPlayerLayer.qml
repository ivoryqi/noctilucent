import QtQuick
import IslandBackend
import Quickshell.Services.Mpris
import Quickshell.Widgets
import "../controlcenter"
import "../common/SpotifyTrack.js" as SpotifyTrack

Item {
    id: root

    signal controlPressed()
    signal backgroundClicked()
    signal closeRequested()
    signal keyboardFocusRequested()
    signal keyboardFocusReleased()
    signal previousRequested()

    readonly property var userConfig: UserConfig

    property bool showCondition: false
    property string currentArtUrl: ""
    property string timeText: ""
    property string dateText: ""
    property string currentTrack: ""
    property string currentArtist: ""
    property string timePlayed: "0:00"
    property string timeTotal: "0:00"
    property real trackProgress: 0
    property var activePlayer: null
    property var spotifyFavorites: null
    readonly property bool spotifyPlayer: SpotifyTrack.isSpotifyPlayer(activePlayer)
    readonly property string spotifyTrackUri: SpotifyTrack.currentUri(activePlayer)
    readonly property bool favoriteAvailable: spotifyFavorites && spotifyPlayer
        && spotifyTrackUri !== "" && spotifyFavorites.connected
        && spotifyFavorites.stateKnown && spotifyFavorites.trackUri === spotifyTrackUri
    readonly property bool favoriteLiked: favoriteAvailable && spotifyFavorites.liked
    readonly property bool favoriteBusy: spotifyFavorites && spotifyFavorites.busy
    property string iconFontFamily: userConfig.iconFontFamily
    property string textFontFamily: userConfig.textFontFamily
    property real visualizerPhase: 0
    property int currentPage: 0
    property int pendingPage: -1
    readonly property int pageCount: 1
    property real pageProgress: 0
    readonly property real clampedPageProgress: Math.max(0, Math.min(1, pageProgress))
    readonly property real pageSlideDistance: Math.max(1, viewport.width + 24)

    readonly property bool isPlaying: activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing

    function visualizerLevel(index) {
        const phase = visualizerPhase + index * 0.78;
        const primary = (Math.sin(phase) + 1) * 0.5;
        const secondary = (Math.sin(phase * 2 + index * 0.95) + 1) * 0.5;
        return 0.22 + primary * 0.42 + secondary * 0.24;
    }

    function pausedVisualizerLevel(index) {
        const levels = [0.34, 0.58, 0.82, 0.58, 0.34];
        return levels[index] || 0.4;
    }

    function togglePlayback() {
        if (!activePlayer || !activePlayer.canControl) return;

        if (activePlayer.canTogglePlaying) {
            activePlayer.togglePlaying();
            return;
        }

        if (activePlayer.playbackState === MprisPlaybackState.Playing) {
            if (activePlayer.canPause) activePlayer.pause();
            return;
        }

        if (activePlayer.canPlay) activePlayer.play();
    }

    function showPage(page) {
        settlePage(page);
    }

    function settlePage(page) {
        const targetPage = Math.max(0, Math.min(pageCount - 1, page));
        pendingPage = -1;
        pageSettleAnimation.stop();
        pageStrip.interactive = false;
        pendingPage = targetPage;
        pageSettleAnimation.startProgress = clampedPageProgress;
        pageSettleAnimation.endProgress = targetPage;

        if (Math.abs(clampedPageProgress - targetPage) < 0.001) {
            pageProgress = targetPage;
            finishPageSettle();
            return;
        }

        pageSettleAnimation.restart();
    }

    function finishPageSettle() {
        if (pendingPage < 0)
            return;

        currentPage = pendingPage;
        pendingPage = -1;
        pageProgress = currentPage;
        updateKeyboardFocusForPage();
    }

    function updateKeyboardFocusForPage() {
        if (showCondition)
            keyboardFocusRequested();
        else
            keyboardFocusReleased();
    }

    function grabKeyboardFocus() {
        root.focus = true;
        root.forceActiveFocus();
    }

    anchors.fill: parent
    focus: showCondition
    opacity: showCondition ? 1 : 0

    Keys.onEscapePressed: event => {
        root.closeRequested();
        event.accepted = true;
    }

    onShowConditionChanged: {
        if (!showCondition) {
            pendingPage = -1;
            pageSettleAnimation.stop();
            currentPage = 0;
            pageProgress = 0;
        }
        updateKeyboardFocusForPage();
    }

    Behavior on opacity {
        NumberAnimation {
            duration: showCondition ? 300 : 100
            easing.type: Easing.InOutQuad
        }
    }

    SequentialAnimation {
        id: pageSettleAnimation

        property real startProgress: 0
        property real endProgress: 0

        NumberAnimation {
            target: root
            property: "pageProgress"
            from: pageSettleAnimation.startProgress
            to: pageSettleAnimation.endProgress
            duration: 220
            easing.type: Easing.OutCubic
        }

        ScriptAction {
            script: root.finishPageSettle()
        }
    }

    Timer {
        interval: 64
        repeat: true
        running: showCondition && isPlaying
        onTriggered: {
            visualizerPhase += 0.18;
            if (visualizerPhase > Math.PI * 2) visualizerPhase -= Math.PI * 2;
        }
    }

    Item {
        id: viewport

        anchors.fill: parent
        clip: true

        MouseArea {
            id: pageSwipeArea

            anchors.fill: parent
            z: 0
            acceptedButtons: Qt.LeftButton
            onPressed: mouse => mouse.accepted = true
            onClicked: root.backgroundClicked()
        }

        Item {
            id: pageStrip

            z: 1
            property bool interactive: false

            width: viewport.width
            height: viewport.height
            x: 0

            onWidthChanged: {
                if (!interactive && !pageSettleAnimation.running)
                    root.pageProgress = root.currentPage;
            }

            Item {
                id: musicPage

                width: viewport.width
                height: viewport.height
                x: root.clampedPageProgress * root.pageSlideDistance
                opacity: 1 - root.clampedPageProgress
                enabled: opacity > 0.001

                // Clock + now-playing card: big time and date on the left,
                // track, artist and art on the right, a progress line and
                // page dots underneath.
                Item {
                    anchors.fill: parent
                    anchors.leftMargin: 26
                    anchors.rightMargin: 22
                    anchors.topMargin: 18
                    anchors.bottomMargin: 14

                    Column {
                        id: clockBlock
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.topMargin: 8
                        spacing: 6

                        Text {
                            text: root.timeText
                            color: StyleTokens.textPrimaryBright
                            font.pixelSize: 38
                            font.family: userConfig.heroFontFamily
                            font.weight: Font.Bold
                            font.letterSpacing: -0.6
                        }

                        Text {
                            text: root.dateText
                            color: StyleTokens.textMuted
                            font.pixelSize: 12
                            font.family: textFontFamily
                            font.weight: Font.Medium
                        }
                    }

                    Item {
                        id: nowPlaying
                        anchors.left: clockBlock.right
                        anchors.leftMargin: 20
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.topMargin: 4
                        height: 40

                        ClippingRectangle {
                            id: artTile
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: 38
                            height: 38
                            radius: 9
                            color: StyleTokens.cardFillActive
                            antialiasing: true
                            scale: artArea.pressed ? 0.92 : 1

                            Behavior on scale { NumberAnimation { duration: 100 } }

                            Image {
                                anchors.fill: parent
                                source: currentArtUrl
                                fillMode: Image.PreserveAspectCrop
                                visible: source.toString() !== ""
                                sourceSize: Qt.size(96, 96)
                                smooth: true
                            }

                            MouseArea {
                                id: artArea
                                anchors.fill: parent
                                preventStealing: true
                                cursorShape: Qt.PointingHandCursor
                                onPressed: mouse => {
                                    root.controlPressed();
                                    mouse.accepted = true;
                                }
                                onClicked: root.togglePlayback()
                            }
                        }

                        Column {
                            anchors.left: parent.left
                            anchors.right: artTile.left
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignRight
                                text: currentTrack
                                color: StyleTokens.textPrimaryBright
                                elide: Text.ElideRight
                                font.pixelSize: 12
                                font.family: textFontFamily
                                font.weight: Font.Bold
                                font.capitalization: Font.AllUppercase
                            }

                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignRight
                                text: currentArtist
                                color: StyleTokens.textMuted
                                elide: Text.ElideRight
                                font.pixelSize: 10
                                font.family: textFontFamily
                                font.weight: Font.Medium
                            }
                        }
                    }

                    // Progress line.
                    Rectangle {
                        id: progressLine
                        anchors.left: clockBlock.right
                        anchors.leftMargin: 20
                        anchors.right: parent.right
                        anchors.top: nowPlaying.bottom
                        anchors.topMargin: 12
                        height: 2
                        radius: 1
                        color: Qt.alpha(StyleTokens.textPrimary, 0.16)

                        Rectangle {
                            height: parent.height
                            radius: 1
                            color: StyleTokens.textPrimary
                            width: parent.width * Math.max(0, Math.min(1, root.trackProgress))

                            Behavior on width {
                                NumberAnimation { duration: 500; easing.type: Easing.OutCubic }
                            }
                        }
                    }

                }
            }

        }
    }

    component TimerInput: Item {
        id: inputRoot

        signal editingFinished()
        signal keyboardFocusRequested()

        property alias text: input.text
        property string label: ""
        property string textFontFamily: ""
        property int focusAttempts: 0

        function grabKeyboardFocus() {
            inputRoot.keyboardFocusRequested();
            focusAttempts = 4;
            input.forceActiveFocus();
            input.selectAll();
            focusRetryTimer.restart();
        }

        Timer {
            id: focusRetryTimer

            interval: 16
            repeat: true
            onTriggered: {
                input.forceActiveFocus();
                input.selectAll();
                inputRoot.focusAttempts -= 1;
                if (inputRoot.focusAttempts <= 0)
                    stop();
            }
        }

        Item {
            anchors.fill: parent

            MatteSurface {
                anchors.fill: parent
                radius: 10
                hovered: input.activeFocus || inputMouseArea.containsMouse
                pressed: inputMouseArea.pressed
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 9
                color: StyleTokens.transparent
                border.width: 1
                border.color: input.activeFocus ? StyleTokens.warning : StyleTokens.cardFillActive
            }

            MouseArea {
                id: inputMouseArea

                anchors.fill: parent
                z: 2
                acceptedButtons: Qt.LeftButton
                hoverEnabled: true
                preventStealing: true
                onPressed: (mouse) => {
                    inputRoot.grabKeyboardFocus();
                    mouse.accepted = true;
                }
                onClicked: (mouse) => {
                    mouse.accepted = true;
                }
            }

            Row {
                z: 1
                anchors.centerIn: parent
                spacing: 4

                TextInput {
                    id: input

                    width: 42
                    property bool sanitizing: false
                    color: StyleTokens.textPrimary
                    selectionColor: StyleTokens.warning
                    selectedTextColor: StyleTokens.panel
                    font.pixelSize: UserConfig.bodyFontSize + 2
                    font.family: inputRoot.textFontFamily
                    font.weight: Font.DemiBold
                    horizontalAlignment: TextInput.AlignRight
                    validator: IntValidator {
                        bottom: 0
                        top: 99
                    }
                    inputMethodHints: Qt.ImhDigitsOnly
                    cursorVisible: activeFocus
                    onActiveFocusChanged: if (activeFocus) inputRoot.keyboardFocusRequested()
                    onTextChanged: {
                        if (sanitizing)
                            return;

                        const digits = text.replace(/[^0-9]/g, "").slice(0, 2);
                        if (digits !== text) {
                            sanitizing = true;
                            text = digits;
                            sanitizing = false;
                        }
                    }
                    onEditingFinished: inputRoot.editingFinished()
                    Keys.onReturnPressed: inputRoot.editingFinished()
                    Keys.onEnterPressed: inputRoot.editingFinished()
                }

                Text {
                    text: inputRoot.label
                    color: StyleTokens.textMuted
                    font.pixelSize: UserConfig.bodyFontSize - 3
                    font.family: inputRoot.textFontFamily
                    font.weight: Font.Medium
                }
            }
        }
    }

    component TimerButton: Item {
        id: buttonRoot

        signal pressed()
        signal clicked()

        property string label: ""
        property bool accent: false
        property string textFontFamily: ""

        opacity: enabled ? 1.0 : 0.45
        scale: buttonArea.pressed ? 0.96 : 1.0

        Behavior on scale {
            NumberAnimation {
                duration: 90
                easing.type: Easing.OutCubic
            }
        }

        Item {
            anchors.fill: parent

            MatteSurface {
                anchors.fill: parent
                radius: 10
                hovered: buttonArea.containsMouse
                pressed: buttonArea.pressed
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 9
                color: buttonRoot.accent
                    ? (buttonArea.pressed ? "#d98500" : StyleTokens.warning)
                    : StyleTokens.transparent
                border.width: 1
                border.color: buttonRoot.accent ? StyleTokens.warning : StyleTokens.cardFillActive
            }
        }

        Text {
            anchors.centerIn: parent
            text: buttonRoot.label
            color: buttonRoot.accent ? StyleTokens.panel : StyleTokens.textPrimary
            font.pixelSize: UserConfig.bodyFontSize - 2
            font.family: buttonRoot.textFontFamily
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: buttonArea

            anchors.fill: parent
            enabled: buttonRoot.enabled
            hoverEnabled: true
            preventStealing: true
            onPressed: (mouse) => {
                buttonRoot.pressed();
                mouse.accepted = true;
            }
            onClicked: buttonRoot.clicked()
        }
    }
}
