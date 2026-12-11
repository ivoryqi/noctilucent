import QtCore
import QtQuick
import Quickshell.Io
import Quickshell.Widgets
import IslandBackend

FocusScope {
    id: root

    signal closeRequested
    signal wallpaperApplied(string filePath)
    signal wallpaperApplySucceeded(string filePath)

    property bool showCondition: false
    property string iconFontFamily: ""
    property string textFontFamily: ""
    readonly property var userConfig: UserConfig

    property bool pywalEnabled: userConfig.wallpaperPywalEnabled
    // Optional colour pipeline, run after awww accepts the new image.
    property bool matugenEnabled: userConfig.wallpaperMatugenEnabled !== false
    property bool hellwalEnabled: userConfig.wallpaperHellwalEnabled !== false
    property string colorMode: String(userConfig.wallpaperMatugenMode || "dark") === "light" ? "light" : "dark"
    // Which colour matugen takes from the image (0 most dominant, 1 second).
    // Passing it at all is what keeps matugen from asking on a terminal.
    property int matugenSourceColorIndex: {
        const index = Number(userConfig.wallpaperMatugenSourceColorIndex);
        return isFinite(index) ? Math.max(0, Math.min(3, Math.round(index))) : 1;
    }
    property bool customCommandEnabled: userConfig.wallpaperCustomCommandEnabled === true
    property string customCommand: userConfig.wallpaperCustomCommand === undefined || userConfig.wallpaperCustomCommand === null ? "" : String(userConfig.wallpaperCustomCommand)
    property int transitionFps: boundedInt(userConfig.wallpaperTransitionFps, 60, 1, 240)
    property int transitionStep: boundedInt(userConfig.wallpaperTransitionStep, 5, 1, 255)
    property real transitionDuration: boundedReal(userConfig.wallpaperTransitionDuration, 3.0, 0, 120)
    property int transitionAngle: boundedInt(userConfig.wallpaperTransitionAngle, 45, 0, 360)
    property string transitionPosition: nonEmptyString(userConfig.wallpaperTransitionPosition, "center")
    property string transitionBezier: nonEmptyString(userConfig.wallpaperTransitionBezier, ".54,0,.34,.99")
    property string transitionWave: nonEmptyString(userConfig.wallpaperTransitionWave, "20,20")
    property bool transitionInvertY: userConfig.wallpaperTransitionInvertY
    property string wallpaperDir: userConfig.wallpaperLibraryPath
    property string targetWallpaperPath: userConfig.wallpaperPath
    property int thumbnailWidth: 640
    property int thumbnailHeight: 360
    property int thumbnailQuality: 80

    property bool wallpapersLoaded: false
    property string activeWallpaper: ""
    property string latestAppliedWallpaper: ""
    property bool acceptingScanResults: false
    property bool closeAfterApply: false
    property bool releasingResources: false
    property var wallpaperIndexByPath: ({})

    property string searchQuery: ""
    property var filteredIndexByPath: ({})

    ListModel {
        id: filteredWallpapers
    }

    function matchesSearch(fileName) {
        if (root.searchQuery === "")
            return true;
        return fileName.toLowerCase().indexOf(root.searchQuery.toLowerCase()) >= 0;
    }

    function rebuildFilteredWallpapers() {
        filteredWallpapers.clear();
        filteredIndexByPath = ({});
        for (let i = 0; i < allWallpapers.count; i++) {
            const item = allWallpapers.get(i);
            if (matchesSearch(item.fileName)) {
                filteredIndexByPath[item.filePath] = filteredWallpapers.count;
                filteredWallpapers.append(item);
            }
        }
        syncCurrentIndex();
    }

    function syncFilteredEntry(filePath) {
        const sourceIndex = wallpaperIndexByPath[filePath];
        if (sourceIndex === undefined)
            return;
        const item = allWallpapers.get(sourceIndex);
        const matches = matchesSearch(item.fileName);
        const existingIndex = filteredIndexByPath[filePath];

        if (matches) {
            if (existingIndex === undefined) {
                filteredIndexByPath[filePath] = filteredWallpapers.count;
                filteredWallpapers.append(item);
            } else {
                filteredWallpapers.set(existingIndex, item);
            }
        } else if (existingIndex !== undefined) {
            filteredWallpapers.remove(existingIndex);
            delete filteredIndexByPath[filePath];
            for (const path in filteredIndexByPath) {
                if (filteredIndexByPath[path] > existingIndex)
                    filteredIndexByPath[path]--;
            }
        }
    }

    onSearchQueryChanged: rebuildFilteredWallpapers()
    property var pendingThumbnails: []
    property var pendingThumbnailKeys: ({})
    property bool thumbnailInFlight: false
    property string inFlightThumbnailSourcePath: ""
    property string inFlightThumbnailCachePath: ""

    readonly property string effectiveActiveWallpaper: latestAppliedWallpaper !== "" ? latestAppliedWallpaper : activeWallpaper
    readonly property string cacheRoot: localPath(StandardPaths.writableLocation(StandardPaths.GenericCacheLocation))
        + "/quickshell/dynamic_island/wallpaper-picker"
    readonly property string scanScript: "import hashlib,json,os,sys\n"
        + "cache_dir=sys.argv[1]\n"
        + "wallpaper_dir=os.path.expanduser(sys.argv[2])\n"
        + "tw,th,quality=sys.argv[3],sys.argv[4],sys.argv[5]\n"
        + "exts={'.jpg','.jpeg','.png','.webp','.gif','.avif','.tiff','.bmp'}\n"
        + "index_path=os.path.join(cache_dir,'wallpapers.json')\n"
        + "os.makedirs(cache_dir,exist_ok=True)\n"
        + "def thumb_path(path,st):\n"
        + "    key='{}|{}|{}|{}x{}|q{}'.format(path,st.st_mtime_ns,st.st_size,tw,th,quality)\n"
        + "    return os.path.join(cache_dir,'wallpaper-'+hashlib.sha1(key.encode('utf-8','surrogateescape')).hexdigest()[:24]+'.jpg')\n"
        + "def record(path):\n"
        + "    st=os.stat(path)\n"
        + "    cache_path=thumb_path(path,st)\n"
        + "    return {'filePath':path,'fileName':os.path.basename(path),'cachePath':cache_path,'cacheAvailable':os.path.isfile(cache_path),'mtime':st.st_mtime_ns,'size':st.st_size}\n"
        + "def emit(phase,records):\n"
        + "    for rec in records:\n"
        + "        rec=dict(rec)\n"
        + "        rec['phase']=phase\n"
        + "        print(json.dumps(rec,separators=(',',':')),flush=True)\n"
        + "def valid_path(path):\n"
        + "    return os.path.splitext(path)[1].lower() in exts and os.path.isfile(path)\n"
        + "cached=[]\n"
        + "try:\n"
        + "    with open(index_path,'r',encoding='utf-8') as f:\n"
        + "        for item in json.load(f):\n"
        + "            path=item.get('filePath','')\n"
        + "            if valid_path(path):\n"
        + "                cached.append(record(path))\n"
        + "except Exception:\n"
        + "    pass\n"
        + "emit('index',cached)\n"
        + "fresh=[]\n"
        + "if os.path.isdir(wallpaper_dir):\n"
        + "    for entry in sorted(os.scandir(wallpaper_dir),key=lambda e:e.name.lower()):\n"
        + "        if entry.is_file() and os.path.splitext(entry.name)[1].lower() in exts:\n"
        + "            try:\n"
        + "                fresh.append(record(entry.path))\n"
        + "            except OSError:\n"
        + "                pass\n"
        + "emit('scan',fresh)\n"
        + "try:\n"
        + "    tmp=index_path+'.tmp'\n"
        + "    with open(tmp,'w',encoding='utf-8') as f:\n"
        + "        json.dump(fresh,f,separators=(',',':'))\n"
        + "    os.replace(tmp,index_path)\n"
        + "except Exception:\n"
        + "    pass\n"
    // Colour helper; see scripts/wallpaper-colors.py.
    readonly property string colorsScript: {
        const candidate = Qt.resolvedUrl("../../scripts/wallpaper-colors.py").toString();
        return candidate.startsWith("file://")
            ? decodeURIComponent(candidate.substring(7))
            : "/usr/share/noctil/scripts/wallpaper-colors.py";
    }

    readonly property string applyScript: "import os,shutil,subprocess,sys\n"
        + "source,target,transition,step,duration,fps,angle,pos,bezier,wave,invert_y,pywal_enabled,colors_script,matugen_enabled,hellwal_enabled,color_mode,matugen_index=sys.argv[1:18]\n"
        + "if not source:\n"
        + "    sys.exit(2)\n"
        + "applied=source\n"
        + "if target:\n"
        + "    target=os.path.expanduser(target)\n"
        + "    if os.path.realpath(source) != os.path.realpath(target):\n"
        + "        os.makedirs(os.path.dirname(target) or '.',exist_ok=True)\n"
        + "        shutil.copy2(source,target)\n"
        + "    applied=target\n"
        + "cmd=['awww','img',applied,'--transition-type',transition,'--transition-step',step,'--transition-duration',duration,'--transition-fps',fps,'--transition-angle',angle,'--transition-pos',pos,'--transition-bezier',bezier,'--transition-wave',wave]\n"
        + "if invert_y == 'true':\n"
        + "    cmd.append('--invert-y')\n"
        + "result=subprocess.run(cmd,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)\n"
        + "if result.returncode == 0 and colors_script and (matugen_enabled == 'true' or hellwal_enabled == 'true'):\n"
        + "    color_cmd=[sys.executable or 'python3',colors_script,source]\n"
        + "    if matugen_enabled != 'true':\n"
        + "        color_cmd.append('--no-matugen')\n"
        + "    if hellwal_enabled != 'true':\n"
        + "        color_cmd.append('--no-hellwal')\n"
        + "    if color_mode == 'light':\n"
        + "        color_cmd.extend(['--mode','light'])\n"
        + "    if matugen_enabled == 'true':\n"
        + "        color_cmd.extend(['--source-color-index',matugen_index])\n"
        + "    colors=subprocess.run(color_cmd)\n"
        + "    if colors.returncode != 0:\n"
        + "        print('colours: the wallpaper colour step exited %d' % colors.returncode,file=sys.stderr)\n"
        + "if result.returncode == 0 and pywal_enabled == 'true':\n"
        + "    if not shutil.which('wal'):\n"
        + "        print(\"Pywal is enabled, but the 'wal' command was not found in PATH.\",file=sys.stderr)\n"
        + "        sys.exit(127)\n"
        + "    result=subprocess.run(['wal','-n','-q','-i',source])\n"
        + "sys.exit(result.returncode)\n"

    readonly property var transitionTypes: ["none", "simple", "fade", "left", "right", "top", "bottom", "wipe", "wave", "grow", "center", "any", "outer", "random"]
    readonly property string configuredTransitionType: validTransitionType(userConfig.wallpaperTransitionType)

    focus: showCondition
    activeFocusOnTab: true
    anchors.fill: parent
    opacity: showCondition ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: showCondition ? 240 : 120
            easing.type: Easing.InOutQuad
        }
    }

    onShowConditionChanged: {
        if (showCondition) {
            if (!wallpapersLoaded)
                startScan();
            else
                syncCurrentIndex();
            root.grabKeyboardFocus();
        } else {
            releaseResources();
        }
    }

    Component.onDestruction: releaseResources()

    function startScan() {
        releasingResources = false;
        acceptingScanResults = true;
        wallpapersLoaded = false;
        wallpaperIndexByPath = ({});
        pendingThumbnails = [];
        pendingThumbnailKeys = ({});
        thumbnailInFlight = false;
        inFlightThumbnailSourcePath = "";
        inFlightThumbnailCachePath = "";
        allWallpapers.clear();
        filteredWallpapers.clear();
        filteredIndexByPath = ({});
        if (scanProcess.running)
            scanProcess.running = false;
        scanProcess.running = true;
    }

    function releaseResources() {
        if (releasingResources)
            return;
        releasingResources = true;
        acceptingScanResults = false;
        closeAfterApply = false;
        if (scanProcess.running)
            scanProcess.running = false;
        if (applyProcess.running)
            applyProcess.running = false;
        if (customApplyProcess.running)
            customApplyProcess.running = false;
        pendingThumbnails = [];
        pendingThumbnailKeys = ({});
        thumbnailInFlight = false;
        inFlightThumbnailSourcePath = "";
        inFlightThumbnailCachePath = "";
        wallpapersLoaded = false;
        wallpaperIndexByPath = ({});
        allWallpapers.clear();
        filteredWallpapers.clear();
        filteredIndexByPath = ({});
        releasingResources = false;
    }

    function localPath(value) {
        if (value === undefined || value === null)
            return "";
        if (value.toLocalFile)
            return value.toLocalFile();

        const text = String(value);
        return text.startsWith("file://") ? text.substring(7) : text;
    }

    function toFileUrl(localFile) {
        return localFile === "" ? "" : ("file://" + encodeURI(localFile));
    }

    function thumbnailUrl(cachePath, revision) {
        return cachePath === "" ? "" : (toFileUrl(cachePath) + "?v=" + revision);
    }

    function displayPath(path) {
        return path === "" ? "wallpaperLibraryPath" : path;
    }

    function boundedInt(value, fallback, minimumValue, maximumValue) {
        const number = Number(value);
        if (!isFinite(number))
            return fallback;
        return Math.max(minimumValue, Math.min(maximumValue, Math.round(number)));
    }

    function boundedReal(value, fallback, minimumValue, maximumValue) {
        const number = Number(value);
        if (!isFinite(number))
            return fallback;
        return Math.max(minimumValue, Math.min(maximumValue, number));
    }

    function nonEmptyString(value, fallback) {
        const text = String(value === undefined || value === null ? "" : value).trim();
        return text.length > 0 ? text : fallback;
    }

    function validTransitionType(value) {
        const text = nonEmptyString(value, "center");
        return transitionTypes.indexOf(text) >= 0 ? text : "center";
    }

    function enqueueThumbnail(sourcePath, cachePath) {
        if (!root.showCondition || sourcePath === "" || cachePath === "")
            return;
        if (cachePath === inFlightThumbnailCachePath)
            return;
        if (pendingThumbnailKeys[cachePath])
            return;
        pendingThumbnailKeys[cachePath] = true;
        pendingThumbnails.push({
            sourcePath: sourcePath,
            cachePath: cachePath
        });
        startNextThumbnail();
    }

    function startNextThumbnail() {
        if (!root.showCondition || thumbnailInFlight || pendingThumbnails.length === 0)
            return;

        const next = pendingThumbnails.shift();
        inFlightThumbnailSourcePath = next.sourcePath;
        inFlightThumbnailCachePath = next.cachePath;
        delete pendingThumbnailKeys[next.cachePath];
        thumbnailInFlight = true;
        SystemServices.generateWallpaperThumbnail(
            next.sourcePath,
            next.cachePath,
            root.cacheRoot,
            root.thumbnailWidth,
            root.thumbnailHeight,
            root.thumbnailQuality
        );
    }

    function upsertWallpaper(record) {
        if (!record || !record.filePath)
            return;

        const filePath = String(record.filePath);
        const cachePath = String(record.cachePath || "");
        const cacheRevision = Number(record.mtime || 0);
        const cacheAvailable = !!record.cacheAvailable;
        const existingIndex = wallpaperIndexByPath[filePath];
        const modelItem = {
            filePath: filePath,
            fileName: String(record.fileName || filePath),
            cachePath: cachePath,
            thumbnailSource: cacheAvailable ? thumbnailUrl(cachePath, cacheRevision) : "",
            thumbnailReady: cacheAvailable,
            thumbnailRequested: cacheAvailable,
            cacheRevision: cacheRevision
        };

        if (existingIndex === undefined) {
            wallpaperIndexByPath[filePath] = allWallpapers.count;
            allWallpapers.append(modelItem);
        } else {
            allWallpapers.set(existingIndex, modelItem);
        }

        if (!cacheAvailable)
            enqueueThumbnail(filePath, cachePath);

        syncFilteredEntry(filePath);
    }

    function syncCurrentIndex() {
        if (root.effectiveActiveWallpaper === "")
            return;
        for (let i = 0; i < filteredWallpapers.count; i++) {
            if (filteredWallpapers.get(i).filePath === root.effectiveActiveWallpaper) {
                pathView.currentIndex = i;
                return;
            }
        }
    }

    function grabKeyboardFocus() {
        root.focus = true;
        root.forceActiveFocus();
    }

    function focusSearch() {
        searchInput.forceActiveFocus();
    }

    function moveNext() {
        pathView.incrementCurrentIndex();
    }

    function movePrevious() {
        pathView.decrementCurrentIndex();
    }

    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_Escape:
            root.closeRequested();
            event.accepted = true;
            break;
        case Qt.Key_Slash:
            root.focusSearch();
            event.accepted = true;
            break;
        case Qt.Key_Right:
        case Qt.Key_L:
        case Qt.Key_Tab:
            root.moveNext();
            event.accepted = true;
            break;
        case Qt.Key_Left:
        case Qt.Key_H:
        case Qt.Key_Backtab:
            root.movePrevious();
            event.accepted = true;
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (filteredWallpapers.count > 0)
                root.applyWallpaper(filteredWallpapers.get(pathView.currentIndex).filePath);
            event.accepted = true;
            break;
        }
    }

    ListModel {
        id: allWallpapers
    }

    function applyWallpaper(filePath) {
        const targetPath = root.targetWallpaperPath;
        const commandText = root.customCommand.trim();
        const useCustomCommand = root.customCommandEnabled && commandText.length > 0;
        if (filePath === "")
            return;
        latestAppliedWallpaper = filePath;
        wallpaperApplied(filePath);
        closeAfterApply = true;
        if (applyProcess.running)
            applyProcess.running = false;
        if (customApplyProcess.running)
            customApplyProcess.running = false;
        if (useCustomCommand) {
            customApplyProcess.wallpaperPath = filePath;
            customApplyProcess.targetPath = targetPath;
            customApplyProcess.commandText = root.customCommand;
            customApplyProcess.running = true;
            return;
        }
        applyProcess.wallpaperPath = filePath;
        applyProcess.targetPath = targetPath;
        applyProcess.transitionType = configuredTransitionType;
        applyProcess.running = true;
    }

    Process {
        id: scanProcess
        command: ["python3", "-c", root.scanScript, root.cacheRoot, root.wallpaperDir, String(root.thumbnailWidth), String(root.thumbnailHeight), String(root.thumbnailQuality)]
        stdout: SplitParser {
            onRead: data => {
                if (!root.acceptingScanResults)
                    return;
                try {
                    root.upsertWallpaper(JSON.parse(data));
                } catch (error) {
                }
            }
        }
        onExited: {
            if (!root.acceptingScanResults)
                return;
            root.acceptingScanResults = false;
            root.wallpapersLoaded = true;
            root.syncCurrentIndex();
            root.startNextThumbnail();
        }
    }

    Connections {
        target: SystemServices

        function onWallpaperThumbnailFinished(sourcePath, finishedCachePath, cacheAvailable, updated, errorString) {
            if (sourcePath !== root.inFlightThumbnailSourcePath || finishedCachePath !== root.inFlightThumbnailCachePath)
                return;

            root.thumbnailInFlight = false;
            root.inFlightThumbnailSourcePath = "";
            root.inFlightThumbnailCachePath = "";

            if (root.showCondition && cacheAvailable && errorString === "") {
                const modelIndex = root.wallpaperIndexByPath[sourcePath];
                if (modelIndex !== undefined && modelIndex >= 0 && modelIndex < allWallpapers.count) {
                    const revision = Date.now();
                    allWallpapers.setProperty(modelIndex, "thumbnailReady", true);
                    allWallpapers.setProperty(modelIndex, "thumbnailRequested", true);
                    allWallpapers.setProperty(modelIndex, "thumbnailSource", root.thumbnailUrl(finishedCachePath, revision));
                    allWallpapers.setProperty(modelIndex, "cacheRevision", revision);

                    const filteredIdx = root.filteredIndexByPath[sourcePath];
                    if (filteredIdx !== undefined) {
                        filteredWallpapers.setProperty(filteredIdx, "thumbnailReady", true);
                        filteredWallpapers.setProperty(filteredIdx, "thumbnailRequested", true);
                        filteredWallpapers.setProperty(filteredIdx, "thumbnailSource", root.thumbnailUrl(finishedCachePath, revision));
                        filteredWallpapers.setProperty(filteredIdx, "cacheRevision", revision);
                    }
                }
            }

            root.startNextThumbnail();
        }
    }

    Process {
        id: applyProcess
        property string wallpaperPath: ""
        property string targetPath: ""
        property string transitionType: "center"
        command: [
            "python3", "-c", root.applyScript,
            wallpaperPath,
            targetPath,
            transitionType,
            String(root.transitionStep),
            String(root.transitionDuration),
            String(root.transitionFps),
            String(root.transitionAngle),
            root.transitionPosition,
            root.transitionBezier,
            root.transitionWave,
            root.transitionInvertY ? "true" : "false",
            root.pywalEnabled ? "true" : "false",
            root.colorsScript,
            root.matugenEnabled ? "true" : "false",
            root.hellwalEnabled ? "true" : "false",
            root.colorMode,
            String(root.matugenSourceColorIndex)
        ]
        onExited: function(exitCode) {
            running = false;
            if (exitCode === 0)
                root.wallpaperApplySucceeded(wallpaperPath);
            if (root.closeAfterApply) {
                root.closeAfterApply = false;
                root.closeRequested();
            }
        }
    }

    Process {
        id: customApplyProcess
        property string wallpaperPath: ""
        property string targetPath: ""
        property string commandText: ""
        command: [
            "bash", "-c", commandText,
            "noctil-wallpaper",
            wallpaperPath,
            targetPath
        ]
        onExited: function(exitCode) {
            running = false;
            if (exitCode === 0)
                root.wallpaperApplySucceeded(wallpaperPath);
            if (root.closeAfterApply) {
                root.closeAfterApply = false;
                root.closeRequested();
            }
        }
    }

    readonly property real topPad: 10
    readonly property real botPad: 6
    readonly property real hPad: 16
    readonly property real headerH: 28
    readonly property real headerGap: 0
    readonly property real footerH: 16
    readonly property real labelH: 0
    readonly property real labelGap: 0

    // Card geometry. The selected card is cardW wide. Cards further from the
    // selection shrink by the factors in scaleTable (index = distance in
    // slots) and are pushed out so the gap between neighbours stays cardGap.
    readonly property real cardGap: 12
    readonly property real cardW: 220
    readonly property real cardH: Math.round(cardW / 1.62)
    readonly property var scaleTable: [1.0, 0.64, 0.50, 0.38, 0.30, 0.24]
    // Distance between PathView slots. Real positions are remapped below.
    readonly property real pathU: 100

    function scaleAt(d) {
        const t = scaleTable;
        const c = Math.max(0, Math.min(t.length - 1.001, d));
        const i = Math.floor(c);
        return t[i] + (t[i + 1] - t[i]) * (c - i);
    }

    // Centre offset of a card at distance d slots from the selected one.
    function offsetAt(d) {
        const t = scaleTable;
        const c = Math.max(0, Math.min(t.length - 1.001, d));
        let x = 0;
        for (let i = 0; i < Math.floor(c); i++)
            x += cardW * (t[i] + t[i + 1]) / 2 + cardGap;
        const j = Math.floor(c);
        x += (cardW * (t[j] + t[j + 1]) / 2 + cardGap) * (c - j);
        return x;
    }

    readonly property real cardAreaH: height - topPad - headerH - headerGap - footerH - botPad
    readonly property real cardPathY: cardAreaH / 2

    // ── UI ────────────────────────────────────────────────────────────────────
    Column {
        anchors.fill: parent
        anchors.topMargin: root.topPad
        anchors.leftMargin: root.hPad
        anchors.rightMargin: root.hPad
        anchors.bottomMargin: root.botPad
        spacing: root.headerGap

        // ── Search row ────────────── ──────────────────────────────────────
        Item {
            id: searchBar
            readonly property bool expanded: true

            width: parent.width
            height: root.headerH

            Rectangle {
                id: searchBg
                width: parent.width
                height: parent.height
                anchors.right: parent.right
                radius: 10
                color: "transparent"

                Behavior on width {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }
            }

            Rectangle {
                id: iconButton
                width: 28
                height: parent.height
                anchors.left: parent.left
                color: "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "\uf002"
                    font.family: root.iconFontFamily
                    font.pixelSize: 12
                    color: Qt.alpha(StyleTokens.textPrimary, searchBar.expanded ? 0.55 : 0.35)
                }

                MouseArea {
                    id: iconMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !searchBar.expanded
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.focusSearch()
                }
            }

            TextInput {
                id: searchInput
                visible: searchBar.expanded
                anchors.left: iconButton.right
                anchors.right: clearButton.visible ? clearButton.left : parent.right
                anchors.leftMargin: 2
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                color: StyleTokens.textPrimaryBright
                font.pixelSize: 12
                font.family: root.textFontFamily
                clip: true
                selectByMouse: true
                onTextChanged: root.searchQuery = text

                Keys.onEscapePressed: {
                    if (text !== "")
                        text = "";
                }
            }

            Text {
                visible: searchBar.expanded && searchInput.text === ""
                text: "Search wallpapers..."
                font.pixelSize: 12
                font.family: root.textFontFamily
                color: Qt.alpha(StyleTokens.textPrimary, 0.5)
                anchors.left: searchInput.left
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                id: clearButton
                visible: searchBar.expanded && searchInput.text !== ""
                width: 20
                height: 20
                radius: 10
                color: clearMouse.containsMouse ? Qt.alpha(StyleTokens.textPrimary, 0.12) : "transparent"
                anchors.right: parent.right
                anchors.rightMargin: 0
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "\uf00d"
                    font.family: root.iconFontFamily
                    font.pixelSize: 10
                    color: Qt.alpha(StyleTokens.textPrimary, 0.5)
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: searchInput.text = ""
                }
            }
        }

        // ── Carousel ───────────────────────────────────────────────────────
        Item {
            width: parent.width
            height: root.cardAreaH

            // Empty state
            Column {
                anchors.centerIn: parent
                spacing: 8
                visible: !root.wallpapersLoaded || filteredWallpapers.count === 0

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: !root.wallpapersLoaded ? "Scanning…" : "\uf03e"
                    font.pixelSize: !root.wallpapersLoaded ? 12 : 26
                    font.family: !root.wallpapersLoaded ? root.textFontFamily : root.iconFontFamily
                    color: Qt.alpha(StyleTokens.textPrimary, 0.22)
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.wallpapersLoaded && filteredWallpapers.count === 0
                    text: allWallpapers.count === 0 ? ("No wallpapers found\nin " + root.displayPath(root.wallpaperDir)) : ("No wallpapers match \"" + root.searchQuery + "\"")
                    horizontalAlignment: Text.AlignHCenter
                    color: Qt.alpha(StyleTokens.textPrimary, 0.22)
                    font.pixelSize: 11
                    font.family: root.textFontFamily
                    lineHeight: 1.5
                }
            }

            PathView {
                id: pathView
                anchors.fill: parent
                model: root.showCondition ? filteredWallpapers : null
                visible: filteredWallpapers.count > 0
                clip: true
                // Reach past the panel padding so edge cards are cut off at
                // the panel edge, like a fading strip.
                anchors.leftMargin: -root.hPad
                anchors.rightMargin: -root.hPad

                pathItemCount: Math.min(filteredWallpapers.count, 9)
                cacheItemCount: 4
                snapMode: PathView.SnapToItem
                preferredHighlightBegin: 0.5
                preferredHighlightEnd: 0.5
                highlightRangeMode: PathView.StrictlyEnforceRange
                highlightMoveDuration: 200

                path: Path {
                    startX: pathView.width / 2 - root.pathU * pathView.pathItemCount / 2
                    startY: root.cardPathY
                    PathLine {
                        x: pathView.width / 2 + root.pathU * pathView.pathItemCount / 2
                        y: root.cardPathY
                    }
                }

                delegate: Item {
                    id: del
                    readonly property bool isCurrent: PathView.isCurrentItem
                    readonly property bool onPath: PathView.onPath

                    width: root.cardW
                    height: root.cardH + root.labelGap + root.labelH
                    // Signed distance from the selected card, in slots.
                    readonly property real k: (x + width / 2 - pathView.width / 2) / root.pathU
                    readonly property real dist: Math.abs(k)
                    z: 10 - Math.round(dist)

                    readonly property real sc: root.scaleAt(dist)
                    // 0 on the selected card, 0.3 on its neighbours, up to 0.5 further out.
                    readonly property real dim: Math.min(dist, 1) * 0.3 + Math.max(0, Math.min(dist - 1, 2)) * 0.1
                    // Only the far wrap-around cards fade out.
                    readonly property real op: onPath || isCurrent ? Math.max(0, Math.min(1, (4.6 - dist) / 0.8)) : 0.0

                    Item {
                        id: inner
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.horizontalCenterOffset: (del.k < 0 ? -1 : 1) * root.offsetAt(del.dist) - del.k * root.pathU
                        anchors.top: parent.top
                        width: root.cardW
                        height: root.cardH + root.labelGap + root.labelH
                        scale: del.sc
                        opacity: del.op
                        transformOrigin: Item.Center

                        // Clipped image
                        ClippingRectangle {
                            id: thumb
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: root.cardW
                            height: root.cardH
                            radius: 14
                            color: StyleTokens.module
                            antialiasing: true

                            Image {
                                anchors.fill: parent
                                source: root.showCondition && model.thumbnailSource ? model.thumbnailSource : ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                                smooth: true
                                mipmap: false
                                sourceSize: Qt.size(root.cardW * 2, root.cardH * 2)

                                // Dim the unselected cards so the selected one stands out.
                                Rectangle {
                                    anchors.fill: parent
                                    color: Qt.alpha(StyleTokens.panel, del.dim)
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    color: StyleTokens.moduleHover
                                    opacity: parent.status === Image.Ready ? 0 : 1
                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: 200
                                        }
                                    }
                                }
                            }
                        }

                        // Marker for the wallpaper that is currently applied.
                        Rectangle {
                            visible: model.filePath === root.effectiveActiveWallpaper
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.topMargin: 8
                            anchors.rightMargin: 8
                            width: 7
                            height: 7
                            radius: 3.5
                            color: StyleTokens.accent
                        }

                        // Click area
                        MouseArea {
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: root.cardW
                            height: root.cardH
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (del.isCurrent)
                                    root.applyWallpaper(model.filePath);
                                else
                                    pathView.currentIndex = index;
                            }
                        }
                    }
                }
            }
        }

        // ── Footer: selected file name and position ─────────────────────
        Item {
            width: parent.width
            height: root.footerH
            visible: filteredWallpapers.count > 0

            readonly property var currentEntry: pathView.currentIndex >= 0
                && pathView.currentIndex < filteredWallpapers.count
                ? filteredWallpapers.get(pathView.currentIndex) : null

            Text {
                anchors.left: parent.left
                anchors.right: countLabel.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: parent.currentEntry ? parent.currentEntry.fileName : ""
                color: StyleTokens.textMuted
                elide: Text.ElideMiddle
                font.pixelSize: 10
                font.family: root.textFontFamily
            }

            Text {
                id: countLabel
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: (pathView.currentIndex + 1) + "/" + filteredWallpapers.count
                color: StyleTokens.textMuted
                font.pixelSize: 10
                font.family: root.textFontFamily
            }
        }
    }
}
