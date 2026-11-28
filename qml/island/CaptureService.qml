import QtCore
import QtQuick
import Quickshell
import Quickshell.Io

// Minimal screenshot and color picker. No panel: each action runs
// scripts/capture.sh, copies the result to the clipboard and reports through the
// island notification. Options come from ~/.config/noctil/userconfig.json
// (captureEnabled, captureFolder, captureFormat, captureCopy, pickerEnabled,
// pickerFormat).
Item {
    id: root

    visible: false
    width: 0
    height: 0

    // shell.qml, for showNotificationAll.
    property var controller: null
    property bool busy: false

    property var cfg: ({})
    function opt(key, fallback) {
        const v = cfg[key];
        return v === undefined || v === null || v === "" ? fallback : v;
    }
    function flag(key, fallback) {
        const v = opt(key, fallback);
        return v === true || v === "true";
    }

    readonly property string folder: {
        let f = String(opt("captureFolder", "~/Pictures/Screenshots"));
        const home = Quickshell.env("HOME") || "";
        if (f === "~")
            f = home;
        else if (f.startsWith("~/"))
            f = home + f.substring(1);
        return f;
    }

    readonly property string scriptPath: {
        const candidate = Qt.resolvedUrl("../../scripts/capture.sh").toString();
        return candidate.startsWith("file://")
            ? decodeURIComponent(candidate.substring(7))
            : "/usr/share/noctil/scripts/capture.sh";
    }

    function notify(title, body) {
        if (root.controller && root.controller.showNotificationAll)
            root.controller.showNotificationAll("Noctilucent", title, body);
    }

    function shot(mode) {
        console.log("capture: shot " + mode);
        if (!flag("captureEnabled", true)) {
            root.notify("Screenshots are off", "Turn them on in Settings > Tools");
            return;
        }
        if (busy) {
            root.notify("Screenshot already running", "Finish or cancel the current one first");
            return;
        }
        const fmt = String(opt("captureFormat", "png")) === "jpeg" ? "jpeg" : "png";
        const stamp = Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss");
        const out = root.folder + "/Noctilucent_" + stamp + "." + (fmt === "jpeg" ? "jpg" : "png");
        root.busy = true;
        shotProc.command = ["bash", root.scriptPath, "shot", mode, out, fmt, flag("captureCopy", true) ? "1" : "0"];
        shotProc.running = true;
    }

    function pick() {
        console.log("capture: pick");
        if (!flag("pickerEnabled", true)) {
            root.notify("Color picker is off", "Turn it on in Settings > Tools");
            return;
        }
        if (busy)
            return;
        root.busy = true;
        pickProc.running = true;
    }

    function formatColor(hex, format) {
        const r = parseInt(hex.substring(1, 3), 16);
        const g = parseInt(hex.substring(3, 5), 16);
        const b = parseInt(hex.substring(5, 7), 16);
        if (format === "rgb")
            return "rgb(" + r + ", " + g + ", " + b + ")";
        if (format === "hsl") {
            const rn = r / 255, gn = g / 255, bn = b / 255;
            const max = Math.max(rn, gn, bn), min = Math.min(rn, gn, bn);
            const l = (max + min) / 2;
            let h = 0, s = 0;
            if (max !== min) {
                const d = max - min;
                s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
                if (max === rn)
                    h = (gn - bn) / d + (gn < bn ? 6 : 0);
                else if (max === gn)
                    h = (bn - rn) / d + 2;
                else
                    h = (rn - gn) / d + 4;
                h *= 60;
            }
            return "hsl(" + Math.round(h) + ", " + Math.round(s * 100) + "%, " + Math.round(l * 100) + "%)";
        }
        return hex.toUpperCase();
    }

    Process {
        id: shotProc
        running: false
        stdout: StdioCollector { id: shotOut }
        stderr: StdioCollector { id: shotErr }
        property int exitCode: 0
        onExited: (code, status) => {
            shotProc.exitCode = code;
            shotDone.restart();
        }
    }

    // Output is read a moment after exit so the collectors have finished.
    Timer {
        id: shotDone
        interval: 200
        onTriggered: {
            const code = shotProc.exitCode;
            console.log("capture: shot exited " + code + " " + shotErr.text.trim());
            root.busy = false;
            if (code === 0) {
                const path = shotOut.text.trim();
                root.notify("Screenshot saved", path.substring(path.lastIndexOf("/") + 1) + " in " + root.folder
                    + (root.flag("captureCopy", true) ? " (copied)" : ""));
            } else if (code === 127) {
                root.notify("Screenshot failed", shotErr.text.trim() || "A required tool is missing");
            } else if (code !== 3) {
                root.notify("Screenshot failed", shotErr.text.trim() || "grim failed");
            }
        }
    }

    Process {
        id: pickProc
        command: ["bash", root.scriptPath, "pick"]
        running: false
        stdout: StdioCollector { id: pickOut }
        stderr: StdioCollector { id: pickErr }
        property int exitCode: 0
        onExited: (code, status) => {
            pickProc.exitCode = code;
            pickDone.restart();
        }
    }

    Timer {
        id: pickDone
        interval: 200
        onTriggered: {
            const code = pickProc.exitCode;
            console.log("capture: pick exited " + code + " " + pickErr.text.trim());
            root.busy = false;
            if (code === 0) {
                const text = root.formatColor(pickOut.text.trim(), String(root.opt("pickerFormat", "hex")));
                copyProc.command = ["wl-copy", text];
                copyProc.running = true;
                root.notify("Color copied", text);
            } else if (code === 127) {
                root.notify("Color picker failed", pickErr.text.trim() || "hyprpicker is not installed");
            } else if (code !== 3) {
                root.notify("Color picker failed", pickErr.text.trim() || "hyprpicker exited with an error");
            }
        }
    }

    Process {
        id: copyProc
        running: false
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
