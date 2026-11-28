import QtQuick

// Small status glyphs drawn natively (no icon font): wifi, volume, muted,
// battery and bolt. `level` (0..1) fills the battery.
Canvas {
    id: root

    property string kind: "wifi"
    property color color: "white"
    property real level: 1.0

    implicitWidth: kind === "battery" ? 22 : 16
    implicitHeight: 14
    width: implicitWidth
    height: implicitHeight

    onColorChanged: requestPaint()
    onKindChanged: requestPaint()
    onLevelChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function css(alphaScale) {
        return "rgba(" + Math.round(root.color.r * 255) + "," + Math.round(root.color.g * 255) + ","
            + Math.round(root.color.b * 255) + "," + (root.color.a * alphaScale) + ")";
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        ctx.strokeStyle = css(1);
        ctx.fillStyle = css(1);
        ctx.lineWidth = 1.6;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";

        if (kind === "wifi") {
            const cx = width / 2;
            const cy = height - 2;
            for (let i = 1; i <= 3; ++i) {
                ctx.beginPath();
                ctx.arc(cx, cy, i * 4, Math.PI * 1.25, Math.PI * 1.75);
                ctx.stroke();
            }
            ctx.beginPath();
            ctx.arc(cx, cy, 1.3, 0, Math.PI * 2);
            ctx.fill();
        } else if (kind === "volume" || kind === "muted") {
            const mid = height / 2;
            ctx.beginPath();
            ctx.moveTo(1, mid - 2.5);
            ctx.lineTo(4.5, mid - 2.5);
            ctx.lineTo(8, mid - 5.5);
            ctx.lineTo(8, mid + 5.5);
            ctx.lineTo(4.5, mid + 2.5);
            ctx.lineTo(1, mid + 2.5);
            ctx.closePath();
            ctx.fill();
            if (kind === "volume") {
                ctx.beginPath();
                ctx.arc(8, mid, 3.5, -0.9, 0.9);
                ctx.stroke();
                ctx.beginPath();
                ctx.arc(8, mid, 6.2, -0.9, 0.9);
                ctx.stroke();
            } else {
                ctx.beginPath();
                ctx.moveTo(10.5, mid - 3);
                ctx.lineTo(15, mid + 3);
                ctx.moveTo(15, mid - 3);
                ctx.lineTo(10.5, mid + 3);
                ctx.stroke();
            }
        } else if (kind === "battery") {
            const bw = width - 3;
            const bh = height - 3;
            const top = 1.5;
            ctx.lineWidth = 1.3;
            ctx.beginPath();
            ctx.roundedRect(0.65, top, bw, bh, 3, 3);
            ctx.stroke();
            ctx.fillStyle = css(1);
            const inner = Math.max(0, Math.min(1, level)) * (bw - 4);
            if (inner > 0.5) {
                ctx.beginPath();
                ctx.roundedRect(2.65, top + 2, inner, bh - 4, 1.5, 1.5);
                ctx.fill();
            }
            ctx.fillStyle = css(0.6);
            ctx.beginPath();
            ctx.roundedRect(width - 1.8, height / 2 - 2, 1.8, 4, 0.9, 0.9);
            ctx.fill();
        } else if (kind === "bolt") {
            ctx.beginPath();
            ctx.moveTo(width / 2 + 1.5, 1);
            ctx.lineTo(width / 2 - 3, height / 2 + 1);
            ctx.lineTo(width / 2, height / 2 + 1);
            ctx.lineTo(width / 2 - 1.5, height - 1);
            ctx.lineTo(width / 2 + 3, height / 2 - 1);
            ctx.lineTo(width / 2, height / 2 - 1);
            ctx.closePath();
            ctx.fill();
        }
    }
}
