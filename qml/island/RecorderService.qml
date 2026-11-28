import QtCore
import QtQuick
import Quickshell
import Quickshell.Io

// Screen recorder state and control. Wraps scripts/recorder.sh, which runs
// gpu-screen-recorder as a detached process. One instance lives in shell.qml so
// the timer and state survive the panel closing. Options come from
// ~/.config/noctil/userconfig.json (recorder* keys, see RecorderSettings).
Item {
    id: root

    visible: false
    width: 0
    height: 0

    // shell.qml, for showNotificationAll. Lets a keybind report what happened.
    property var controller: null
    function notify(title, body) {
        if (root.controller && root.controller.showNotificationAll)
            root.controller.showNotificationAll("Noctilucent", title, body);
    }

    property bool recording: false
    property bool paused: false
    property real startedAtMs: 0
    property string outputPath: ""
    property string statusText: ""
    property string errorText: ""
    property bool busy: false
    property int elapsedSeconds: 0
    property var recent: []

    // Defaults match RecorderSettings.
    property var cfg: ({})
    function opt(key, fallback) {
        const v = cfg[key];
        return v === undefined || v === null || v === "" ? fallback : v;
    }

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string folder: {
        let f = String(opt("recorderFolder", "~/Videos/Recordings"));
        if (f === "~")
            f = home;
        else if (f.startsWith("~/"))
            f = home + f.substring(1);
        return f;
    }

    readonly property string scriptPath: {
        const candidate = Qt.resolvedUrl("../../scripts/recorder.sh").toString();
        return candidate.startsWith("file://")
            ? decodeURIComponent(candidate.substring(7))
            : "/usr/share/noctil/scripts/recorder.sh";
    }

    readonly property string elapsedText: {
        const s = root.elapsedSeconds;
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const sec = s % 60;
        const two = n => (n < 10 ? "0" : "") + n;
        return (h > 0 ? h + ":" + two(m) : m) + ":" + two(sec);
    }

    function gsrArgs() {
        const container = String(opt("recorderContainer", "mp4"));
        const codec = String(opt("recorderCodec", "auto"));
        const args = [
            "-c", container,
            "-f", String(Math.round(Number(opt("recorderFps", 60)))),
            "-q", String(opt("recorderQuality", "very_high")),
            "-cursor", opt("recorderCursor", true) === false || opt("recorderCursor", true) === "false" ? "no" : "yes"
        ];
        // "auto" is gpu-screen-recorder's default codec and some builds reject the
        // word: their usage line lists codec names only. Omit the flag in that case.
        if (codec !== "" && codec !== "auto")
            args.push("-k", codec);
        const audio = String(opt("recorderAudio", "system"));
        if (audio !== "none") {
            const sources = audio === "both" ? "default_output|default_input"
                : audio === "mic" ? "default_input" : "default_output";
            args.push("-a", sources, "-ac", container === "webm" ? "opus" : "aac");
        }
        return args;
    }

    function start() {
        console.log("recorder: start");
        if (root.recording || root.busy)
            return;
        const container = String(opt("recorderContainer", "mp4"));
        // Built by hand so no locale (12 hour clock, AM/PM, spaces) can leak into the file name.
        const now = new Date();
        const p2 = n => (n < 10 ? "0" : "") + n;
        const stamp = now.getFullYear() + "-" + p2(now.getMonth() + 1) + "-" + p2(now.getDate())
            + "_" + p2(now.getHours()) + "-" + p2(now.getMinutes()) + "-" + p2(now.getSeconds());
        const out = root.folder + "/Noctilucent_" + stamp + "." + container;
        root.errorText = "";
        root.busy = true;
        root.statusText = String(opt("recorderTarget", "screen")) === "region" ? "Select a region" : "Starting";
        startProc.command = ["bash", root.scriptPath, "start", out, String(opt("recorderTarget", "screen"))].concat(gsrArgs());
        startProc.running = true;
    }

    function stop() {
        if (!root.recording || root.busy)
            return;
        root.busy = true;
        root.statusText = "Saving";
        stopProc.running = true;
    }

    function toggleRecording() {
        if (root.recording)
            stop();
        else
            start();
    }

    function togglePause() {
        if (!root.recording)
            return;
        pauseProc.running = true;
        root.paused = !root.paused;
    }

    function refresh() {
        statusProc.running = true;
        listProc.command = ["bash", root.scriptPath, "list", root.folder, "4"];
        listProc.running = true;
    }

    function applyStatus(text) {
        const line = text.trim();
        if (line.startsWith("recording ")) {
            const parts = line.split(" ");
            root.recording = true;
            root.startedAtMs = Number(parts[1]) * 1000;
            root.outputPath = parts.slice(2).join(" ");
            root.statusText = root.paused ? "Paused" : "Recording";
        } else {
            root.recording = false;
            root.paused = false;
            root.elapsedSeconds = 0;
            root.statusText = "";
        }
        root.updateElapsed();
    }

    function updateElapsed() {
        if (root.recording && root.startedAtMs > 0)
            root.elapsedSeconds = Math.max(0, Math.floor((Date.now() - root.startedAtMs) / 1000));
    }

    Component.onCompleted: refresh()

    Process {
        id: startProc
        running: false
        stderr: StdioCollector {
            id: startErr
        }
        property int exitCode: 0
        // Read stderr a moment after exit so the collector has finished.
        onExited: (code, status) => {
            startProc.exitCode = code;
            startDone.restart();
        }
    }

    Timer {
        id: startDone
        interval: 200
        onTriggered: {
            const code = startProc.exitCode;
            console.log("recorder: start exited " + code + " " + startErr.text.trim());
            root.busy = false;
            if (code === 0) {
                root.notify("Recording started", "Run the bind again to stop");
                root.paused = false;
                statusProcRefresh.restart();
            } else {
                root.statusText = "";
                root.errorText = code === 127 ? "gpu-screen-recorder or slurp is not installed"
                    : code === 3 ? "Region selection cancelled"
                    : (startErr.text.trim() || "Recorder failed to start");
                if (code !== 3)
                    root.notify("Recording failed", root.errorText);
            }
        }
    }

    Process {
        id: stopProc
        command: ["bash", root.scriptPath, "stop"]
        running: false
        onExited: (code, status) => {
            console.log("recorder: stop exited " + code);
            if (code === 0)
                root.notify("Recording saved", root.outputPath.substring(root.outputPath.lastIndexOf("/") + 1));
            else
                root.notify("Recording not saved", "The recorder did not finish cleanly. Check the log with: journalctl --user -f");
            root.busy = false;
            if (code === 0) {
                root.recording = false;
                root.paused = false;
                root.elapsedSeconds = 0;
                root.statusText = "";
            }
            root.refresh();
        }
    }

    Process {
        id: pauseProc
        command: ["bash", root.scriptPath, "pause"]
        running: false
    }

    Process {
        id: statusProc
        command: ["bash", root.scriptPath, "status"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: root.applyStatus(this.text)
        }
    }

    Process {
        id: listProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const items = [];
                const lines = this.text.split("\n").filter(l => l.length > 0);
                for (let i = 0; i < lines.length; i++) {
                    const cols = lines[i].split("\t");
                    if (cols.length < 3)
                        continue;
                    const path = cols.slice(2).join("\t");
                    items.push({
                        path: path,
                        name: path.substring(path.lastIndexOf("/") + 1),
                        sizeMb: Math.round(Number(cols[1]) / 1048576 * 10) / 10,
                        when: Qt.formatDateTime(new Date(Number(cols[0].split(".")[0]) * 1000), "MMM d, HH:mm")
                    });
                }
                root.recent = items;
            }
        }
    }

    // Opens a file or the folder with the desktop default handler.
    function openPath(path) {
        openProc.command = ["xdg-open", path];
        openProc.running = true;
    }

    Process {
        id: openProc
        running: false
    }

    Timer {
        id: statusProcRefresh
        interval: 400
        onTriggered: statusProc.running = true
    }

    // Ticks the clock, and notices when the recorder exits on its own.
    Timer {
        interval: 1000
        repeat: true
        running: root.recording
        property int ticks: 0
        onTriggered: {
            root.updateElapsed();
            ticks += 1;
            if (ticks % 5 === 0)
                statusProc.running = true;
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
