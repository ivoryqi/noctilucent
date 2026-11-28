pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../common/ApplicationSearch.js" as ApplicationSearch
import IslandBackend

FocusScope {
    id: root

    signal closeRequested

    property bool showCondition: false
    property string iconFontFamily: ""
    property string textFontFamily: ""
    property string query: ""
    property var filteredApplications: []
    property var favoriteIds: []
    property var sortFavoriteIds: []
    property bool favoritesHydrated: false
    property int selectedIndex: -1
    property bool favoriteDragActive: false
    property string favoriteDragSourceId: ""
    property int favoriteDragSourceIndex: -1
    property int favoriteDragTargetIndex: -1
    property real favoriteDragStartContentY: 0
    property real favoriteDragTranslationY: 0
    property real favoriteDragPointerY: 0
    property string suppressedLaunchId: ""

    readonly property int visibleApplicationCount: filteredApplications.length

    focus: showCondition
    activeFocusOnTab: true
    anchors.fill: parent
    opacity: showCondition ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: root.showCondition ? 220 : 120
            easing.type: Easing.InOutQuad
        }
    }

    function isFavorite(entry) {
        return !!entry && root.favoriteIds.indexOf(String(entry.id)) >= 0;
    }

    function isSortFavorite(entry) {
        return !!entry && root.sortFavoriteIds.indexOf(String(entry.id)) >= 0;
    }

    function favoriteSortIndex(entry) {
        if (!entry)
            return -1;
        return root.sortFavoriteIds.indexOf(String(entry.id));
    }

    function visibleSortableFavoriteIds() {
        const visibleIds = [];
        for (let index = 0; index < root.filteredApplications.length; ++index) {
            const entry = root.filteredApplications[index];
            if (root.isFavorite(entry) && root.isSortFavorite(entry))
                visibleIds.push(String(entry.id));
        }
        return visibleIds;
    }

    function canDragFavorite(entry, index) {
        if (root.query !== "" || !root.isFavorite(entry) || !root.isSortFavorite(entry))
            return false;

        const visibleIds = root.visibleSortableFavoriteIds();
        return index >= 0 && index < visibleIds.length
            && visibleIds[index] === String(entry.id);
    }

    function beginFavoriteDrag(entry, index) {
        if (!root.canDragFavorite(entry, index))
            return;

        root.favoriteDragActive = true;
        root.favoriteDragSourceId = String(entry.id);
        root.favoriteDragSourceIndex = index;
        root.favoriteDragTargetIndex = index;
        root.favoriteDragStartContentY = appGrid.contentY;
        root.favoriteDragTranslationY = 0;
        root.favoriteDragPointerY = 0;
        root.suppressedLaunchId = root.favoriteDragSourceId;
    }

    function updateFavoriteDrag(translationY, pointerY) {
        if (!root.favoriteDragActive)
            return;

        root.favoriteDragTranslationY = translationY;
        root.favoriteDragPointerY = pointerY;
        root.refreshFavoriteDragTarget();
    }

    function refreshFavoriteDragTarget() {
        if (!root.favoriteDragActive)
            return;

        const favoriteCount = root.visibleSortableFavoriteIds().length;
        if (favoriteCount <= 0)
            return;

        const contentDelta = appGrid.contentY - root.favoriteDragStartContentY;
        const columnDelta = Math.round(
            (root.favoriteDragTranslationY + contentDelta) / appGrid.cellHeight);
        root.favoriteDragTargetIndex = Math.max(0, Math.min(
            favoriteCount - 1, root.favoriteDragSourceIndex + columnDelta));
    }

    function favoriteShiftForIndex(index) {
        if (!root.favoriteDragActive || index === root.favoriteDragSourceIndex)
            return 0;

        if (root.favoriteDragSourceIndex < root.favoriteDragTargetIndex
                && index > root.favoriteDragSourceIndex
                && index <= root.favoriteDragTargetIndex)
            return -appGrid.cellHeight;

        if (root.favoriteDragSourceIndex > root.favoriteDragTargetIndex
                && index >= root.favoriteDragTargetIndex
                && index < root.favoriteDragSourceIndex)
            return appGrid.cellHeight;

        return 0;
    }

    function favoriteDragVisualOffset() {
        if (!root.favoriteDragActive)
            return 0;
        return root.favoriteDragTranslationY
            + appGrid.contentY - root.favoriteDragStartContentY;
    }

    function finishFavoriteDrag() {
        if (!root.favoriteDragActive)
            return;

        const sourceId = root.favoriteDragSourceId;
        const sourceIndex = root.favoriteDragSourceIndex;
        const targetIndex = root.favoriteDragTargetIndex;
        const targetEntry = targetIndex >= 0 && targetIndex < root.filteredApplications.length
            ? root.filteredApplications[targetIndex] : null;
        const targetId = targetEntry ? String(targetEntry.id) : "";

        root.favoriteDragActive = false;
        root.favoriteDragSourceId = "";
        root.favoriteDragSourceIndex = -1;
        root.favoriteDragTargetIndex = -1;

        if (sourceId !== "" && targetId !== "" && sourceIndex !== targetIndex) {
            const nextFavorites = root.favoriteIds.slice();
            const storedSourceIndex = nextFavorites.indexOf(sourceId);
            if (storedSourceIndex >= 0)
                nextFavorites.splice(storedSourceIndex, 1);

            let storedTargetIndex = nextFavorites.indexOf(targetId);
            if (storedSourceIndex >= 0 && storedTargetIndex >= 0) {
                if (targetIndex > sourceIndex)
                    ++storedTargetIndex;
                nextFavorites.splice(storedTargetIndex, 0, sourceId);

                root.favoriteIds = nextFavorites;
                root.sortFavoriteIds = nextFavorites.slice();
                favoriteStore.favoriteIds = nextFavorites;
                favoritesFile.writeAdapter();
                root.rebuildApplications();
            }
        }

        suppressLaunchReset.restart();
    }

    function favoriteShortcutNumber(entry) {
        if (!entry)
            return 0;

        const entryId = String(entry.id);
        let shortcutNumber = 0;
        for (let index = 0; index < root.filteredApplications.length; ++index) {
            const candidate = root.filteredApplications[index];
            if (!root.isFavorite(candidate))
                continue;

            ++shortcutNumber;
            if (String(candidate.id) === entryId)
                return shortcutNumber;
        }
        return 0;
    }

    function shortcutNumberForKeyEvent(event) {
        const blockedModifiers = Qt.ControlModifier | Qt.AltModifier
            | Qt.MetaModifier | Qt.ShiftModifier;
        if (event.isAutoRepeat || (event.modifiers & blockedModifiers) !== 0)
            return 0;
        if (event.key < Qt.Key_1 || event.key > Qt.Key_9)
            return 0;
        return event.key - Qt.Key_0;
    }

    function launchFavoriteShortcut(event) {
        if (root.query !== "")
            return false;

        const requestedNumber = root.shortcutNumberForKeyEvent(event);
        if (requestedNumber === 0)
            return false;

        let shortcutNumber = 0;
        for (let index = 0; index < root.filteredApplications.length; ++index) {
            const entry = root.filteredApplications[index];
            if (!root.isFavorite(entry))
                continue;

            ++shortcutNumber;
            if (shortcutNumber === requestedNumber) {
                root.launchApplication(entry);
                return true;
            }
        }
        return false;
    }

    function applyFavorites(stored, adoptSortOrder) {
        const nextFavorites = [];
        const seen = ({});

        if (Array.isArray(stored)) {
            for (let index = 0; index < stored.length; ++index) {
                const entryId = String(stored[index] || "").trim();
                if (entryId === "" || seen[entryId])
                    continue;
                seen[entryId] = true;
                nextFavorites.push(entryId);
            }
        }

        root.favoriteIds = nextFavorites;
        if (adoptSortOrder && !root.favoritesHydrated)
            root.sortFavoriteIds = nextFavorites.slice();
        root.favoritesHydrated = true;
        root.rebuildApplications();
    }

    function loadFavoritesFromDisk(adoptSortOrder) {
        let stored = [];
        try {
            const contents = favoritesFile.text();
            if (contents.trim() !== "") {
                const parsed = JSON.parse(contents);
                stored = parsed && Array.isArray(parsed.favoriteIds) ? parsed.favoriteIds : [];
            }
        } catch (error) {
            stored = [];
        }
        root.applyFavorites(stored, adoptSortOrder);
    }

    function toggleFavorite(entry) {
        if (!entry)
            return;

        if (!root.favoritesHydrated) {
            favoritesFile.waitForJob();
            root.loadFavoritesFromDisk(true);
        }

        const entryId = String(entry.id);
        const nextFavorites = root.favoriteIds.slice();
        const existingIndex = nextFavorites.indexOf(entryId);
        if (existingIndex >= 0)
            nextFavorites.splice(existingIndex, 1);
        else
            nextFavorites.push(entryId);

        root.favoriteIds = nextFavorites;
        favoriteStore.favoriteIds = nextFavorites;
        favoritesFile.writeAdapter();
    }

    function rebuildApplications() {
        const hasQuery = ApplicationSearch.normalize(root.query) !== "";
        const available = DesktopEntries.applications.values;
        const rankedApplications = [];

        for (let index = 0; index < available.length; ++index) {
            const entry = available[index];
            if (!entry || entry.noDisplay || String(entry.name).trim() === "")
                continue;

            const score = hasQuery ? ApplicationSearch.applicationScore(entry, root.query) : 0;
            if (score < 0)
                continue;
            rankedApplications.push({
                entry: entry,
                score: score + (hasQuery && root.isFavorite(entry) ? 45 : 0)
            });
        }

        rankedApplications.sort((left, right) => {
            if (hasQuery && left.score !== right.score)
                return right.score - left.score;

            const leftFavorite = root.isSortFavorite(left.entry);
            const rightFavorite = root.isSortFavorite(right.entry);
            if (!hasQuery && leftFavorite !== rightFavorite)
                return leftFavorite ? -1 : 1;
            if (!hasQuery && leftFavorite && rightFavorite) {
                const favoriteOrder = root.favoriteSortIndex(left.entry)
                    - root.favoriteSortIndex(right.entry);
                if (favoriteOrder !== 0)
                    return favoriteOrder;
            }

            const nameOrder = String(left.entry.name).localeCompare(String(right.entry.name));
            if (nameOrder !== 0)
                return nameOrder;
            return String(left.entry.id).localeCompare(String(right.entry.id));
        });
        const nextApplications = rankedApplications.map(candidate => candidate.entry);
        root.filteredApplications = nextApplications;
        root.selectedIndex = nextApplications.length > 0 ? 0 : -1;
        if (!appGrid)
            return;
        appGrid.currentIndex = root.selectedIndex;
        if (root.selectedIndex >= 0)
            appGrid.positionViewAtIndex(root.selectedIndex, ListView.Beginning);
    }

    function grabKeyboardFocus() {
        root.forceActiveFocus();
        searchInput.forceActiveFocus();
    }

    function moveSelection(offset) {
        const count = root.visibleApplicationCount;
        if (count <= 0)
            return;

        root.selectedIndex = (root.selectedIndex + offset + count) % count;
        appGrid.currentIndex = root.selectedIndex;
        root.smoothScrollTo(appGrid, appScrollAnim, root.selectedIndex);
    }

    function smoothScrollTo(view, anim, index) {
        // Animate to the position positionViewAtIndex would jump to.
        const from = view.contentY;
        view.positionViewAtIndex(index, ListView.Contain);
        const to = view.contentY;
        anim.stop();
        if (Math.abs(to - from) < 1) {
            view.contentY = to;
            return;
        }
        view.contentY = from;
        anim.from = from;
        anim.to = to;
        anim.start();
    }

    function launchApplication(entry) {
        if (!entry)
            return;

        const desktopCommand = [];
        for (let index = 0; index < entry.command.length; ++index)
            desktopCommand.push(String(entry.command[index]));

        if (desktopCommand.length === 0) {
            entry.execute();
        } else {
            const scopedCommand = [
                "systemd-run",
                "--user",
                "--scope",
                "--quiet",
                "--collect",
                "--slice=app.slice",
                "--expand-environment=no"
            ];
            const workingDirectory = String(entry.workingDirectory || "");
            if (workingDirectory !== "")
                scopedCommand.push("--working-directory=" + workingDirectory);
            scopedCommand.push("--");
            for (let index = 0; index < desktopCommand.length; ++index)
                scopedCommand.push(desktopCommand[index]);

            // Keep launched applications outside tide-island.service so a
            // service restart cannot kill their child process trees.
            Quickshell.execDetached(scopedCommand);
        }
        root.closeRequested();
    }

    function launchSelected() {
        if (root.selectedIndex < 0 || root.selectedIndex >= root.visibleApplicationCount)
            return;
        root.launchApplication(root.filteredApplications[root.selectedIndex]);
    }

    onShowConditionChanged: {
        if (showCondition) {
            sortFavoriteIds = favoriteIds.slice();
            searchInput.text = "";
            query = "";
            rebuildApplications();
            focusTimer.restart();
        }
    }

    Component.onCompleted: rebuildApplications()

    Connections {
        target: DesktopEntries

        function onApplicationsChanged() {
            root.rebuildApplications();
        }
    }

    FileView {
        id: favoritesFile
        path: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
            + "/tide-island/application-launcher.json"
        preload: true
        watchChanges: true
        atomicWrites: true
        printErrors: false

        JsonAdapter {
            id: favoriteStore
            property var favoriteIds: []
        }

        onLoaded: root.loadFavoritesFromDisk(true)
    }

    Timer {
        id: focusTimer
        interval: 0
        repeat: false
        onTriggered: root.grabKeyboardFocus()
    }

    Timer {
        id: suppressLaunchReset
        interval: 0
        repeat: false
        onTriggered: root.suppressedLaunchId = ""
    }

    Timer {
        interval: 16
        repeat: true
        running: root.favoriteDragActive

        onTriggered: {
            const edgeSize = 48;
            const minimumContentY = appGrid.originY;
            const maximumContentY = minimumContentY
                + Math.max(0, appGrid.contentHeight - appGrid.height);
            let nextContentY = appGrid.contentY;

            if (root.favoriteDragPointerY < edgeSize)
                nextContentY = Math.max(minimumContentY, nextContentY - 10);
            else if (root.favoriteDragPointerY > appGrid.height - edgeSize)
                nextContentY = Math.min(maximumContentY, nextContentY + 10);

            if (nextContentY !== appGrid.contentY) {
                appGrid.contentY = nextContentY;
                root.refreshFavoriteDragTarget();
            }
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            root.closeRequested();
            event.accepted = true;
        } else if (root.launchFavoriteShortcut(event)) {
            event.accepted = true;
        }
    }

    Column {
        anchors.fill: parent
        anchors.topMargin: 16
        anchors.bottomMargin: 12
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 8

        // Search row (same surface as the clipboard search field).
        Rectangle {
            id: searchField
            width: parent.width
            height: 40
            radius: 12
            color: Qt.alpha(StyleTokens.textPrimary, searchInput.activeFocus ? 0.09 : 0.06)
            border.width: searchInput.activeFocus ? 1 : 0
            border.color: Qt.alpha(StyleTokens.textPrimary, 0.16)

            Behavior on color { ColorAnimation { duration: 140 } }
            Behavior on border.color { ColorAnimation { duration: 140 } }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "\uf002"
                color: Qt.alpha(StyleTokens.textPrimary, searchInput.activeFocus ? 0.65 : 0.38)
                font.family: root.iconFontFamily
                font.pixelSize: 14
            }

            TextInput {
                id: searchInput
                anchors.left: parent.left
                anchors.leftMargin: 40
                anchors.right: parent.right
                anchors.rightMargin: root.query === "" ? 14 : 40
                anchors.verticalCenter: parent.verticalCenter
                color: StyleTokens.textPrimaryBright
                selectionColor: StyleTokens.accent
                selectedTextColor: StyleTokens.textPrimaryBright
                font.family: root.textFontFamily
                font.pixelSize: 14
                clip: true
                selectByMouse: true
                text: ""

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: searchInput.text === ""
                    text: "Search..."
                    color: Qt.alpha(StyleTokens.textPrimary, 0.38)
                    font: searchInput.font
                }

                onTextChanged: {
                    if (root.query !== text)
                        root.query = text;
                    root.rebuildApplications();
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        root.closeRequested();
                        event.accepted = true;
                    } else if (root.launchFavoriteShortcut(event)) {
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) {
                        root.moveSelection(1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) {
                        root.moveSelection(-1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        root.launchSelected();
                        event.accepted = true;
                    }
                }
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                visible: root.query !== ""
                width: 22
                height: 22
                radius: 11
                color: clearSearchArea.containsMouse
                    ? Qt.alpha(StyleTokens.textPrimary, 0.12) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "\uf00d"
                    color: StyleTokens.textMuted
                    font.family: root.iconFontFamily
                    font.pixelSize: 10
                }

                MouseArea {
                    id: clearSearchArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        searchInput.text = "";
                        searchInput.forceActiveFocus();
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                z: -1
                onClicked: searchInput.forceActiveFocus()
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Qt.alpha(StyleTokens.textPrimary, 0.08)
        }

        ListView {
            id: appGrid
            width: parent.width
            height: parent.height - y
            model: root.filteredApplications
            spacing: 2
            clip: true
            interactive: !root.favoriteDragActive
            boundsBehavior: Flickable.StopAtBounds
            flickDeceleration: 1800
            keyNavigationEnabled: false

            // Row height plus spacing, used by the favorite drag-to-reorder maths.
            readonly property real cellHeight: 58

            NumberAnimation {
                id: appScrollAnim
                target: appGrid
                property: "contentY"
                duration: 150
                easing.type: Easing.OutCubic
            }

            onMovementStarted: appScrollAnim.stop()

            delegate: Item {
                id: appDelegate
                required property var modelData
                required property int index

                readonly property var entry: modelData
                readonly property bool selected: index === root.selectedIndex
                readonly property bool favorite: root.isFavorite(entry)
                readonly property int favoriteNumber: root.favoriteShortcutNumber(entry)
                readonly property bool favoriteDraggable: root.canDragFavorite(entry, index)
                readonly property string subtitle: String(entry.genericName || entry.comment || "")

                width: appGrid.width
                height: 56
                z: root.favoriteDragActive
                    && root.favoriteDragSourceId === String(entry.id) ? 10 : 0

                Rectangle {
                    id: appCard
                    z: 2
                    anchors.fill: parent
                    radius: 12
                    scale: favoriteDrag.active ? 1.03 : (appArea.pressed ? 0.985 : 1)
                    color: appDelegate.selected
                        ? Qt.alpha(StyleTokens.textPrimary, 0.11)
                        : (appArea.containsMouse
                            ? Qt.alpha(StyleTokens.textPrimary, 0.06) : "transparent")
                    border.width: appDelegate.selected ? 1 : 0
                    border.color: Qt.alpha(StyleTokens.textPrimary, 0.12)

                    Behavior on color { ColorAnimation { duration: 110 } }
                    Behavior on scale {
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                    }

                    transform: [
                        Translate {
                            y: root.favoriteDragActive
                                && root.favoriteDragSourceId === String(appDelegate.entry.id)
                                ? root.favoriteDragVisualOffset() : 0
                        },
                        Translate {
                            y: root.favoriteShiftForIndex(appDelegate.index)

                            Behavior on y {
                                NumberAnimation {
                                    duration: 150
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    ]

                    // Left accent bar on the selected row.
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 3
                        height: 22
                        radius: 1.5
                        color: StyleTokens.accent
                        opacity: appDelegate.selected ? 1 : 0

                        Behavior on opacity { NumberAnimation { duration: 110 } }
                    }

                    Rectangle {
                        id: iconArea
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 40
                        radius: 10
                        color: Qt.alpha(StyleTokens.textPrimary, 0.07)

                        IconImage {
                            id: appIcon
                            anchors.centerIn: parent
                            width: 28
                            height: 28
                            source: Quickshell.iconPath(appDelegate.entry.icon, true)
                            asynchronous: true
                            mipmap: true
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: appIcon.source.toString() === ""
                            text: String(appDelegate.entry.name).charAt(0).toLocaleUpperCase()
                            color: StyleTokens.textPrimaryBright
                            font.family: root.textFontFamily
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                        }
                    }

                    Column {
                        anchors.left: iconArea.right
                        anchors.leftMargin: 12
                        anchors.right: rightInfo.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1

                        Text {
                            width: parent.width
                            text: appDelegate.entry.name
                            color: appDelegate.selected
                                ? StyleTokens.textPrimaryBright : StyleTokens.textPrimary
                            elide: Text.ElideRight
                            font.family: root.textFontFamily
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }

                        Text {
                            width: parent.width
                            visible: appDelegate.subtitle !== ""
                            text: appDelegate.subtitle
                            color: StyleTokens.textMuted
                            elide: Text.ElideRight
                            font.family: root.textFontFamily
                            font.pixelSize: 11
                        }
                    }

                    Row {
                        id: rightInfo
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: appDelegate.favoriteNumber > 0
                            text: appDelegate.favoriteNumber
                            color: StyleTokens.textDim
                            font.family: root.textFontFamily
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }

                        FavoriteStar {
                            anchors.verticalCenter: parent.verticalCenter
                            active: appDelegate.favorite
                            hovered: delegateHover.hovered
                            onToggleRequested: root.toggleFavorite(appDelegate.entry)
                        }
                    }
                }

                MouseArea {
                    id: appArea
                    z: 1
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    hoverEnabled: true
                    cursorShape: favoriteDrag.active ? Qt.ClosedHandCursor
                        : appDelegate.favoriteDraggable ? Qt.OpenHandCursor
                        : Qt.PointingHandCursor
                    onEntered: {
                        root.selectedIndex = appDelegate.index;
                        appGrid.currentIndex = appDelegate.index;
                    }
                    onClicked: mouse => {
                        if (root.suppressedLaunchId === String(appDelegate.entry.id))
                            return;
                        if (mouse.button === Qt.RightButton)
                            root.toggleFavorite(appDelegate.entry);
                        else
                            root.launchApplication(appDelegate.entry);
                    }
                }

                HoverHandler {
                    id: delegateHover
                }

                DragHandler {
                    id: favoriteDrag

                    enabled: appDelegate.favoriteDraggable
                    target: null
                    acceptedButtons: Qt.LeftButton
                    xAxis.enabled: false
                    yAxis.enabled: true

                    onActiveChanged: {
                        if (active) {
                            root.beginFavoriteDrag(appDelegate.entry, appDelegate.index);
                            const point = appDelegate.mapToItem(
                                appGrid, centroid.position.x, centroid.position.y);
                            root.updateFavoriteDrag(activeTranslation.y, point.y);
                        } else if (root.favoriteDragSourceId === String(appDelegate.entry.id)) {
                            root.finishFavoriteDrag();
                        }
                    }
                    onActiveTranslationChanged: {
                        if (!active)
                            return;
                        const point = appDelegate.mapToItem(
                            appGrid, centroid.position.x, centroid.position.y);
                        root.updateFavoriteDrag(activeTranslation.y, point.y);
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root.visibleApplicationCount === 0
                text: root.query === "" ? "没有找到可启动的应用" : "没有找到“" + root.query + "”"
                color: StyleTokens.textTertiary
                font.family: root.textFontFamily
                font.pixelSize: 13
            }
        }
    }
}
