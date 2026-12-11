import QtQuick
import Quickshell
import Quickshell.Widgets
import IslandBackend

// Now playing, for the minimal bar: one line of "artist · title" beside a
// play/pause icon, held to a fixed width.
//
// The text only scrolls while it is actually wider than the space it is given
// and something is playing; a title that fits sits still. Nothing about the
// module changes size on hover, so the capsule keeps its width.
BarModule {
    id: root

    property string title: ""
    property string artist: ""
    property bool playing: false
    property real maxTextWidth: 150

    readonly property string label: artist !== "" ? artist + " · " + title : title
    readonly property bool overflowing: labelText.implicitWidth > viewport.width + 1

    visible: label !== ""
    interactive: true

    function restartScroll() {
        labelText.x = 0;
        marquee.restart();
    }

    onLabelChanged: restartScroll()
    onPlayingChanged: restartScroll()
    onOverflowingChanged: restartScroll()

    Row {
        spacing: 6

        IconImage {
            anchors.verticalCenter: parent.verticalCenter
            width: root.iconSize
            height: root.iconSize
            source: Quickshell.iconPath(root.playing ? "media-playback-start-symbolic"
                                                     : "media-playback-pause-symbolic", true)
            asynchronous: true
            mipmap: true
        }

        Item {
            id: viewport

            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(labelText.implicitWidth, root.maxTextWidth)
            height: labelText.implicitHeight
            clip: true

            Text {
                id: labelText

                text: root.label
                color: StyleTokens.textPrimaryBright
                font.pixelSize: 12
                font.weight: Font.Medium
                font.family: root.textFontFamily
                x: 0
            }
        }
    }

    // Hold, scroll to the end, hold, snap back. Runs only when needed.
    SequentialAnimation {
        id: marquee

        running: root.playing && root.overflowing
        loops: Animation.Infinite

        PauseAnimation { duration: 2400 }
        NumberAnimation {
            target: labelText
            property: "x"
            to: viewport.width - labelText.implicitWidth
            duration: Math.max(1800, Math.round((labelText.implicitWidth - viewport.width) * 24))
            easing.type: Easing.Linear
        }
        PauseAnimation { duration: 1400 }
        NumberAnimation {
            target: labelText
            property: "x"
            to: 0
            duration: 240
            easing.type: Easing.OutCubic
        }
    }
}
