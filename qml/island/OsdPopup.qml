import QtCore
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import IslandBackend
import "../common"

// Optional stand-alone volume and brightness OSD: a slider pill at a screen edge.
// Off by default. When it is on, the island's own volume/brightness pill is
// skipped (DynamicIslandWindow checks `active`). Options live in
// ~/.config/noctil/userconfig.json: osdEnabled, osdPosition, osdTimeout.
Scope {
    id: root

    // Set by shell.qml so the pill lands on the focused monitor.
    property var controller: null

    property var cfg: ({})
    function opt(key, fallback) {
        const v = cfg[key];
        return v === undefined || v === null || v === "" ? fallback : v;
    }

    readonly property bool active: opt("osdEnabled", false) === true || opt("osdEnabled", false) === "true"
    readonly property string position: String(opt("osdPosition", "bottom"))
    readonly property int timeoutMs: Math.max(500, Math.min(6000, Number(opt("osdTimeout", 1500))))

    readonly property var panelSizes: UserConfig.panelSizes
    readonly property var cornerRadii: UserConfig.cornerRadii
    readonly property real radiusPx: cornerRadii["osd"] !== undefined ? cornerRadii["osd"]
        : (cornerRadii.global !== undefined ? cornerRadii.global : 28)
    readonly property real opacityPercent: panelSizes["osd_o"] !== undefined ? panelSizes["osd_o"]
        : UserConfig.islandBackgroundOpacity
    readonly property real borderPx: panelSizes["osd_b"] !== undefined ? panelSizes["osd_b"] : 1
    readonly property bool blurOn: UserConfig.islandBlurEnabled && panelSizes["osd_blur"] !== false
        && opacityPercent > 0 && opacityPercent < 100

    property string kind: "volume"
    property real level: 0
    property bool muted: false
    property bool shown: false
    property bool ready: false
    property real lastVolume: -1
    property real lastBrightness: -1

    function display(nextKind, nextLevel, nextMuted) {
        if (!root.active || !root.ready)
            return;
        root.kind = nextKind;
        root.level = Math.max(0, Math.min(1, nextLevel));
        root.muted = nextMuted;
        if (!root.shown && root.controller && root.controller.focusedScreen) {
            const target = root.controller.focusedScreen();
            if (target)
                win.screen = target;
        }
        root.shown = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: root.timeoutMs
        onTriggered: root.shown = false
    }

    // SysBackend may report the current state right after start; ignore that.
    Timer {
        interval: 3000
        running: true
        onTriggered: root.ready = true
    }

    Connections {
        target: SysBackend

        function onVolumeChanged(volPercentage, isMuted) {
            const value = volPercentage / 100.0;
            if (Math.abs(value - root.lastVolume) < 0.001 && isMuted === root.muted && root.kind === "volume")
                return;
            root.lastVolume = value;
            root.display("volume", value, isMuted);
        }

        function onBrightnessChanged(value) {
            if (Math.abs(value - root.lastBrightness) < 0.001)
                return;
            root.lastBrightness = value;
            root.display("brightness", value, false);
        }
    }

    PanelWindow {
        id: win

        visible: root.active && (root.shown || pill.opacity > 0.01)
        color: StyleTokens.transparent
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        implicitWidth: 300
        implicitHeight: 64
        WlrLayershell.namespace: "noctil-osd"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        anchors {
            top: root.position === "top"
            bottom: root.position === "bottom"
            left: root.position === "left"
            right: root.position === "right"
        }
        margins {
            top: 48
            bottom: 48
            left: 48
            right: 48
        }

        BackgroundEffect.blurRegion: root.blurOn ? osdBlur : null

        readonly property Region osdBlurRegion: Region {
            id: osdBlur

            InsetBlurRegion {
                surface: pill
                active: pill.opacity > 0.01 && root.blurOn
                surfaceRadius: pill.radius
            }
        }

        Rectangle {
            id: pill

            anchors.centerIn: parent
            width: 280
            height: 52
            radius: Math.min(root.radiusPx, height / 2)
            color: Qt.rgba(StyleTokens.panel.r, StyleTokens.panel.g, StyleTokens.panel.b, root.opacityPercent / 100.0)
            border.color: StyleTokens.surfaceBorder
            border.width: root.borderPx
            opacity: root.shown ? 1 : 0
            scale: root.shown ? 1 : 0.94

            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

            // Icon, drawn natively: speaker with waves (or a cross when muted), or a sun.
            Canvas {
                id: icon

                anchors.left: parent.left
                anchors.leftMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                width: 24
                height: 24

                property string kind: root.kind
                property bool muted: root.muted
                property real level: root.level
                onKindChanged: requestPaint()
                onMutedChanged: requestPaint()
                onLevelChanged: requestPaint()

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.strokeStyle = StyleTokens.textPrimaryBright;
                    ctx.fillStyle = StyleTokens.textPrimaryBright;
                    ctx.lineWidth = 2;
                    ctx.lineCap = "round";
                    if (kind === "brightness") {
                        ctx.beginPath();
                        ctx.arc(12, 12, 4.5, 0, Math.PI * 2);
                        ctx.fill();
                        for (let i = 0; i < 8; i++) {
                            const a = i * Math.PI / 4;
                            ctx.beginPath();
                            ctx.moveTo(12 + Math.cos(a) * 8, 12 + Math.sin(a) * 8);
                            ctx.lineTo(12 + Math.cos(a) * 10.5, 12 + Math.sin(a) * 10.5);
                            ctx.stroke();
                        }
                        return;
                    }
                    ctx.beginPath();
                    ctx.moveTo(3, 9);
                    ctx.lineTo(8, 9);
                    ctx.lineTo(13, 4);
                    ctx.lineTo(13, 20);
                    ctx.lineTo(8, 15);
                    ctx.lineTo(3, 15);
                    ctx.closePath();
                    ctx.fill();
                    if (muted) {
                        ctx.beginPath();
                        ctx.moveTo(16.5, 9);
                        ctx.lineTo(22, 15);
                        ctx.moveTo(22, 9);
                        ctx.lineTo(16.5, 15);
                        ctx.stroke();
                    } else {
                        ctx.beginPath();
                        ctx.arc(13, 12, 5, -0.9, 0.9);
                        ctx.stroke();
                        if (level > 0.5) {
                            ctx.beginPath();
                            ctx.arc(13, 12, 9, -0.9, 0.9);
                            ctx.stroke();
                        }
                    }
                }
            }

            // Slider track with a pill handle.
            Item {
                id: track

                anchors.left: icon.right
                anchors.leftMargin: 14
                anchors.right: valueText.left
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 18

                readonly property real shownLevel: root.muted ? 0 : root.level

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 8
                    radius: 4
                    color: Qt.alpha(StyleTokens.textPrimary, 0.16)
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(8, handle.x + handle.width / 2)
                    height: 8
                    radius: 4
                    color: StyleTokens.accent

                    Behavior on width { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                }

                Rectangle {
                    id: handle

                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 18
                    radius: 4
                    x: track.shownLevel * (track.width - width)
                    color: StyleTokens.textPrimaryBright

                    Behavior on x { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                }
            }

            Text {
                id: valueText

                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                horizontalAlignment: Text.AlignRight
                text: root.muted ? "Mute" : Math.round(root.level * 100) + "%"
                color: StyleTokens.textPrimaryBright
                font.family: UserConfig.textFontFamily
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
        }
    }

    FileView {
        id: configFile
        path: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
            + "/noctil/userconfig.json"
        preload: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.cfg = JSON.parse(configFile.text()) || {};
            } catch (e) {
                root.cfg = {};
            }
        }
    }
}
