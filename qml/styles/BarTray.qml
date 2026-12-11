import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import IslandBackend

// System tray for the minimal bar, straight from Quickshell's tray service.
//
// - Collapses to nothing while the tray is empty, so the capsule keeps its
//   shape when no application is running one.
// - Shows up to `maxVisible` icons; past that a +N chip expands the row to the
//   full list (and back again). No popup window, so nothing can get stuck
//   offscreen.
// - Icons use the same size as every other module in the bar.
//
// Left click is the item's primary action, right click opens its menu when it
// has one, the wheel is passed through to items that use it (mixers, mostly).
BarModule {
    id: root

    property int maxVisible: 5
    property bool expanded: false

    readonly property var trayItems: SystemTray.items
    readonly property int count: trayItems && trayItems.values ? trayItems.values.length : 0
    readonly property int shown: expanded ? count : Math.min(count, maxVisible)
    readonly property int hiddenCount: Math.max(0, count - shown)

    visible: count > 0
    interactive: count > 0

    function openMenu(item, sourceItem) {
        if (!item || !item.hasMenu || !sourceItem)
            return;
        const point = sourceItem.mapToItem(null, sourceItem.width / 2, sourceItem.height);
        item.display(root.window, Math.round(point.x), Math.round(point.y));
    }

    Row {
        spacing: 6

        Repeater {
            model: SystemTray.items

            Item {
                id: trayEntry

                required property int index
                required property var modelData
                readonly property var trayItem: modelData

                visible: index < root.shown
                width: root.iconSize
                height: root.iconSize

                IconImage {
                    anchors.fill: parent
                    source: trayEntry.trayItem && trayEntry.trayItem.icon ? trayEntry.trayItem.icon : ""
                    asynchronous: true
                    mipmap: true
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor

                    onEntered: root.hovered = true
                    onExited: root.hovered = false
                    onWheel: function(wheel) {
                        if (trayEntry.trayItem)
                            trayEntry.trayItem.scroll(wheel.angleDelta.y > 0 ? 1 : -1, false);
                    }
                    onClicked: function(mouse) {
                        if (!trayEntry.trayItem)
                            return;
                        if (mouse.button === Qt.RightButton) {
                            root.openMenu(trayEntry.trayItem, trayEntry);
                        } else if (mouse.button === Qt.MiddleButton) {
                            trayEntry.trayItem.secondaryActivate();
                        } else if (trayEntry.trayItem.onlyMenu) {
                            root.openMenu(trayEntry.trayItem, trayEntry);
                        } else {
                            trayEntry.trayItem.activate();
                        }
                    }
                }
            }
        }

        // Overflow chip: +N opens the rest, − folds them back.
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.count > root.maxVisible
            text: root.expanded ? "−" : "+" + root.hiddenCount
            color: StyleTokens.textSecondary
            font.pixelSize: 11
            font.weight: Font.Medium
            font.family: root.textFontFamily

            MouseArea {
                anchors.fill: parent
                anchors.margins: -3
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onEntered: root.hovered = true
                onExited: root.hovered = false
                onClicked: root.expanded = !root.expanded
            }
        }
    }
}
