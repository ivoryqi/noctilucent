import QtQuick
import Quickshell.Io
import IslandBackend

// Network throughput for the minimal bar, read straight from /proc/net/dev.
//
// Down and up are sampled once a second and shown in the smallest readable
// form (K, M). The module hides itself when nothing is moving, and stays up for
// a few seconds after traffic stops so it does not flicker between polls.
BarModule {
    id: root

    property int updateInterval: 1000
    property real idleThreshold: 1024
    property int holdAfterTrafficMs: 4000
    property string sampleText: ""

    property real rxRate: 0
    property real txRate: 0
    property real lastRxTotal: -1
    property real lastTxTotal: -1
    property real lastSampleMs: 0
    property real lastTrafficMs: 0
    property bool busy: false

    visible: busy

    function formatRate(bytesPerSecond) {
        if (!(bytesPerSecond > 0))
            return "0";
        if (bytesPerSecond < 1024)
            return Math.round(bytesPerSecond) + "B";
        if (bytesPerSecond < 1024 * 1024)
            return Math.round(bytesPerSecond / 1024) + "K";
        return (bytesPerSecond / (1024 * 1024)).toFixed(1) + "M";
    }

    function sample() {
        const text = netFile.text();
        const now = Date.now();
        if (!text || text.length === 0)
            return;

        let rxTotal = 0;
        let txTotal = 0;
        const lines = text.split("\n");
        for (let i = 2; i < lines.length; ++i) {
            const line = lines[i];
            const colon = line.indexOf(":");
            if (colon < 0)
                continue;
            const name = line.substring(0, colon).trim();
            // Loopback is the shell talking to itself; leave it out.
            if (name === "" || name === "lo")
                continue;
            const fields = line.substring(colon + 1).trim().split(/\s+/);
            if (fields.length < 9)
                continue;
            rxTotal += Number(fields[0]) || 0;
            txTotal += Number(fields[8]) || 0;
        }

        if (lastRxTotal >= 0 && now > lastSampleMs) {
            const seconds = (now - lastSampleMs) / 1000;
            rxRate = Math.max(0, (rxTotal - lastRxTotal) / seconds);
            txRate = Math.max(0, (txTotal - lastTxTotal) / seconds);
        }

        lastRxTotal = rxTotal;
        lastTxTotal = txTotal;
        lastSampleMs = now;

        if (rxRate > idleThreshold || txRate > idleThreshold)
            lastTrafficMs = now;

        busy = now - lastTrafficMs < holdAfterTrafficMs;
    }

    Timer {
        interval: root.updateInterval
        repeat: true
        running: true

        onTriggered: {
            netFile.reload();
            root.sample();
        }
    }

    FileView {
        id: netFile

        path: "/proc/net/dev"
        blockLoading: true
        printErrors: false
    }

    Row {
        spacing: 4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "↓ " + root.formatRate(root.rxRate)
            color: StyleTokens.textSecondary
            font.pixelSize: 11
            font.weight: Font.Medium
            font.family: root.textFontFamily
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "↑ " + root.formatRate(root.txRate)
            color: StyleTokens.textSecondary
            font.pixelSize: 11
            font.weight: Font.Medium
            font.family: root.textFontFamily
        }
    }
}
