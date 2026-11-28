import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import IslandBackend
import "../common"
import "../island"

// Floating dock for the "dock" bar style: a pill at the bottom centre with
// the workspace dots and the pinned apps from the application launcher
// (favoriteIds in ~/.config/tide-island/application-launcher.json).
// One window per screen, shown only while the dock style is selected.
// Colors come from StyleTokens; the background honors General > Background
// Transparency and blur like the island.
PanelWindow {
    id: root

    property int workspaceId: 1
    property string textFontFamily: ""

    readonly property string barStyle: styleStore.styleId
    readonly property bool compositorIsNiri: CompositorBackend.compositor === "niri"
    readonly property int bgOpacity: UserConfig.islandBackgroundOpacity
    property var favoriteIds: []

    BarStyleStore { id: styleStore }

    visible: barStyle === "dock"
    color: StyleTokens.transparent
    WlrLayershell.namespace: "tide-island-dock"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    anchors { bottom: true }
    margins { bottom: 10 }
    implicitWidth: pill.width
    implicitHeight: pill.height

    BackgroundEffect.blurRegion: UserConfig.islandBlurEnabled ? dockBlur : null

    readonly property Region dockBlurRegion: Region {
        id: dockBlur

        InsetBlurRegion {
            surface: pill
            active: root.visible && root.bgOpacity > 0 && root.bgOpacity < 100
            surfaceRadius: pill.radius
        }
    }

    // Pinned apps, resolved against the installed desktop entries.
    function pinnedEntries() {
        const available = DesktopEntries.applications.values;
        const wanted = root.favoriteIds;
        const result = [];
        for (let i = 0; i < wanted.length; ++i) {
            for (let j = 0; j < available.length; ++j) {
                if (available[j] && String(available[j].id) === String(wanted[i])) {
                    result.push(available[j]);
                    break;
                }
            }
        }
        return result;
    }

    function switchWorkspace(id) {
        if (root.compositorIsNiri)
            Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(id)]);
        else
            Quickshell.execDetached(["hyprctl", "dispatch", "workspace", String(id)]);
    }

    FileView {
        id: favoritesFile
        path: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
            + "/tide-island/application-launcher.json"
        preload: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loadFavorites()
    }

    function loadFavorites() {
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
        root.favoriteIds = stored;
    }

    Rectangle {
        id: pill

        height: 56
        width: dockRow.implicitWidth + 32
        radius: height / 2
        color: Qt.rgba(StyleTokens.panel.r, StyleTokens.panel.g, StyleTokens.panel.b,
            root.bgOpacity / 100.0)
        border.width: 1
        border.color: Qt.alpha(StyleTokens.textPrimary, 0.08)

        Row {
            id: dockRow
            anchors.centerIn: parent
            spacing: 14

            WorkspaceDots {
                anchors.verticalCenter: parent.verticalCenter
                currentWs: root.workspaceId
                onWorkspaceRequested: id => root.switchWorkspace(id)
            }

            Rectangle {
                visible: appRepeater.count > 0
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 24
                color: Qt.alpha(StyleTokens.textPrimary, 0.12)
            }

            Repeater {
                id: appRepeater
                model: root.pinnedEntries()

                delegate: Item {
                    id: appItem
                    required property var modelData

                    anchors.verticalCenter: parent.verticalCenter
                    width: 36
                    height: 36
                    scale: appArea.pressed ? 0.92 : (appArea.containsMouse ? 1.12 : 1.0)

                    Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

                    IconImage {
                        anchors.fill: parent
                        source: Quickshell.iconPath(appItem.modelData.icon, true)
                        asynchronous: true
                    }

                    MouseArea {
                        id: appArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: appItem.modelData.execute()
                    }
                }
            }
        }
    }
}
