import QtQuick
import IslandBackend

// One drawn icon set for every OSD the shell raises, so the volume, brightness,
// microphone, lock-key and media feedback all look like the same family and
// nothing depends on a patched font. Sizes from `size`, colours from the
// palette (StyleTokens), so it follows the wallpaper like the rest of the shell.
Canvas {
    id: root

    property string kind: "volume"
    // 0..1, used by volume for the wave count and by the microphone for the
    // level ring. Ignored by the rest.
    property real level: 0.5
    property color color: StyleTokens.textPrimaryBright
    property real size: 24

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size
    antialiasing: true

    onKindChanged: requestPaint()
    onLevelChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function paintVolume(ctx, muted) {
        const s = width / 24;
        ctx.beginPath();
        ctx.moveTo(3 * s, 9 * s);
        ctx.lineTo(8 * s, 9 * s);
        ctx.lineTo(13 * s, 4 * s);
        ctx.lineTo(13 * s, 20 * s);
        ctx.lineTo(8 * s, 15 * s);
        ctx.lineTo(3 * s, 15 * s);
        ctx.closePath();
        ctx.fill();

        if (muted) {
            ctx.beginPath();
            ctx.moveTo(16.5 * s, 9 * s);
            ctx.lineTo(22 * s, 15 * s);
            ctx.moveTo(22 * s, 9 * s);
            ctx.lineTo(16.5 * s, 15 * s);
            ctx.stroke();
            return;
        }
        ctx.beginPath();
        ctx.arc(13 * s, 12 * s, 5 * s, -0.9, 0.9);
        ctx.stroke();
        if (level > 0.5) {
            ctx.beginPath();
            ctx.arc(13 * s, 12 * s, 9 * s, -0.9, 0.9);
            ctx.stroke();
        }
    }

    function paintSun(ctx) {
        const s = width / 24;
        ctx.beginPath();
        ctx.arc(12 * s, 12 * s, 4.5 * s, 0, Math.PI * 2);
        ctx.fill();
        for (let i = 0; i < 8; i++) {
            const a = i * Math.PI / 4;
            ctx.beginPath();
            ctx.moveTo(12 * s + Math.cos(a) * 8 * s, 12 * s + Math.sin(a) * 8 * s);
            ctx.lineTo(12 * s + Math.cos(a) * 10.5 * s, 12 * s + Math.sin(a) * 10.5 * s);
            ctx.stroke();
        }
    }

    function paintMic(ctx, muted) {
        const s = width / 24;
        // Capsule
        ctx.beginPath();
        ctx.roundedRect(9 * s, 3 * s, 6 * s, 11 * s, 3 * s, 3 * s);
        ctx.fill();
        // Stand
        ctx.beginPath();
        ctx.moveTo(6 * s, 11 * s);
        ctx.arc(12 * s, 11 * s, 6 * s, Math.PI, 0, true);
        ctx.stroke();
        ctx.beginPath();
        ctx.moveTo(12 * s, 17 * s);
        ctx.lineTo(12 * s, 21 * s);
        ctx.moveTo(8.5 * s, 21 * s);
        ctx.lineTo(15.5 * s, 21 * s);
        ctx.stroke();
        if (muted) {
            ctx.beginPath();
            ctx.moveTo(4 * s, 4 * s);
            ctx.lineTo(20 * s, 20 * s);
            ctx.stroke();
        }
    }

    function paintCaps(ctx) {
        const s = width / 24;
        // Up arrow over a bar: the lock-key reading, without a font.
        ctx.beginPath();
        ctx.moveTo(12 * s, 4 * s);
        ctx.lineTo(19 * s, 12 * s);
        ctx.lineTo(15 * s, 12 * s);
        ctx.lineTo(15 * s, 17 * s);
        ctx.lineTo(9 * s, 17 * s);
        ctx.lineTo(9 * s, 12 * s);
        ctx.lineTo(5 * s, 12 * s);
        ctx.closePath();
        ctx.fill();
        ctx.beginPath();
        ctx.moveTo(8 * s, 21 * s);
        ctx.lineTo(16 * s, 21 * s);
        ctx.stroke();
    }

    function paintNum(ctx) {
        const s = width / 24;
        // A numpad grid, which reads the same in every language.
        for (let row = 0; row < 3; row++) {
            for (let col = 0; col < 3; col++) {
                ctx.beginPath();
                ctx.arc((8 + col * 4) * s, (8 + row * 4) * s, 1.4 * s, 0, Math.PI * 2);
                ctx.fill();
            }
        }
    }

    function paintMedia(ctx) {
        const s = width / 24;
        ctx.beginPath();
        ctx.moveTo(9 * s, 5 * s);
        ctx.lineTo(19 * s, 12 * s);
        ctx.lineTo(9 * s, 19 * s);
        ctx.closePath();
        ctx.fill();
    }

    function paintBluetooth(ctx) {
        const s = width / 24;
        ctx.beginPath();
        ctx.moveTo(12 * s, 2 * s);
        ctx.lineTo(18 * s, 8 * s);
        ctx.lineTo(6 * s, 16 * s);
        ctx.moveTo(12 * s, 22 * s);
        ctx.lineTo(18 * s, 16 * s);
        ctx.lineTo(6 * s, 8 * s);
        ctx.stroke();
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        ctx.strokeStyle = root.color;
        ctx.fillStyle = root.color;
        ctx.lineWidth = Math.max(1.4, 2 * (width / 24));
        ctx.lineCap = "round";
        ctx.lineJoin = "round";

        switch (kind) {
        case "brightness":
            paintSun(ctx);
            break;
        case "muted":
            paintVolume(ctx, true);
            break;
        case "mic":
            paintMic(ctx, false);
            break;
        case "micMuted":
            paintMic(ctx, true);
            break;
        case "caps":
            paintCaps(ctx);
            break;
        case "num":
            paintNum(ctx);
            break;
        case "media":
            paintMedia(ctx);
            break;
        case "bluetooth":
            paintBluetooth(ctx);
            break;
        default:
            paintVolume(ctx, false);
            break;
        }
    }
}
