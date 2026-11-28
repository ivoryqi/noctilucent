pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import IslandBackend
import "../common/BarStyles.js" as BarStyles

// Bar style switcher: search field, list of styles, selected row expanded
// with a preview.
FocusScope {
    id: root

    signal closeRequested
    signal styleChosen(string styleId)

    property bool showCondition: false
    property string iconFontFamily: ""
    property string textFontFamily: ""
    property string activeStyleId: ""
    property string query: ""
    property var filteredStyles: []
    property int selectedIndex: 0

    readonly property real rowH: 44
    readonly property real expandedH: 76
    readonly property real rowSpacing: 2
    readonly property real chromeH: 16 + 40 + 8 + 1 + 8 + 12
    // Height the island should give this panel.
    readonly property real preferredHeight: {
        const n = filteredStyles.length;
        const list = n > 0 ? (n - 1) * (rowH + rowSpacing) + expandedH : 56;
        return Math.min(420, chromeH + list);
    }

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

    function swatchColor(spec) {
        let base = StyleTokens.accent;
        switch (spec[0]) {
        case "textPrimaryBright": base = StyleTokens.textPrimaryBright; break;
        case "textPrimary": base = StyleTokens.textPrimary; break;
        case "textMuted": base = StyleTokens.textMuted; break;
        default: base = StyleTokens.accent;
        }
        return Qt.alpha(base, spec[1]);
    }

    function rebuild() {
        const next = BarStyles.filter(root.query);
        root.filteredStyles = next;
        let index = 0;
        for (let i = 0; i < next.length; ++i) {
            if (next[i].id === root.activeStyleId) {
                index = i;
                break;
            }
        }
        root.selectedIndex = next.length > 0 ? index : -1;
        if (root.selectedIndex >= 0)
            styleList.positionViewAtIndex(root.selectedIndex, ListView.Contain);
    }

    function grabKeyboardFocus() {
        root.forceActiveFocus();
        searchInput.forceActiveFocus();
    }

    function smoothScrollTo(index) {
        const from = styleList.contentY;
        styleList.positionViewAtIndex(index, ListView.Contain);
        const to = styleList.contentY;
        scrollAnim.stop();
        if (Math.abs(to - from) < 1) {
            styleList.contentY = to;
            return;
        }
        styleList.contentY = from;
        scrollAnim.from = from;
        scrollAnim.to = to;
        scrollAnim.start();
    }

    function moveSelection(offset) {
        const count = root.filteredStyles.length;
        if (count <= 0)
            return;
        root.selectedIndex = (root.selectedIndex + offset + count) % count;
        root.smoothScrollTo(root.selectedIndex);
    }

    function applySelected() {
        if (root.selectedIndex < 0 || root.selectedIndex >= root.filteredStyles.length)
            return;
        root.styleChosen(root.filteredStyles[root.selectedIndex].id);
    }

    onActiveStyleIdChanged: rebuild()

    onShowConditionChanged: {
        if (showCondition) {
            searchInput.text = "";
            query = "";
            rebuild();
            focusTimer.restart();
        }
    }

    Component.onCompleted: rebuild()

    Timer {
        id: focusTimer
        interval: 0
        repeat: false
        onTriggered: root.grabKeyboardFocus()
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            root.closeRequested();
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

        // Search row.
        Item {
            width: parent.width
            height: 40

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
                anchors.right: countText.left
                anchors.rightMargin: 10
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
                    text: "Search bar styles..."
                    color: Qt.alpha(StyleTokens.textPrimary, 0.5)
                    font: searchInput.font
                }

                onTextChanged: {
                    if (root.query !== text)
                        root.query = text;
                    root.rebuild();
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        root.closeRequested();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) {
                        root.moveSelection(1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) {
                        root.moveSelection(-1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        root.applySelected();
                        event.accepted = true;
                    }
                }
            }

            Text {
                id: countText
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: root.filteredStyles.length > 0
                text: (root.selectedIndex + 1) + "/" + root.filteredStyles.length
                color: StyleTokens.textMuted
                font.family: root.textFontFamily
                font.pixelSize: 11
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

        Item {
            width: parent.width
            height: parent.height - y

            Text {
                anchors.centerIn: parent
                visible: root.filteredStyles.length === 0
                text: "No bar styles match"
                color: Qt.alpha(StyleTokens.textPrimary, 0.3)
                font.family: root.textFontFamily
                font.pixelSize: 12
            }

            ListView {
                id: styleList
                anchors.fill: parent
                anchors.topMargin: 4
                model: root.filteredStyles
                spacing: root.rowSpacing
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                keyNavigationEnabled: false

                NumberAnimation {
                    id: scrollAnim
                    target: styleList
                    property: "contentY"
                    duration: 150
                    easing.type: Easing.OutCubic
                }

                onMovementStarted: scrollAnim.stop()

                delegate: Item {
                    id: rowItem
                    required property var modelData
                    required property int index

                    readonly property bool selected: index === root.selectedIndex
                    readonly property bool applied: modelData.id === root.activeStyleId

                    width: styleList.width
                    height: selected ? root.expandedH : root.rowH

                    Behavior on height {
                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                    }

                    Rectangle {
                        id: card
                        anchors.fill: parent
                        radius: 12
                        clip: true
                        color: rowItem.selected
                            ? Qt.alpha(StyleTokens.accent, 0.14)
                            : (rowArea.containsMouse
                                ? Qt.alpha(StyleTokens.textPrimary, 0.06) : "transparent")
                        scale: rowArea.pressed ? 0.985 : 1

                        Behavior on color { ColorAnimation { duration: 110 } }
                        Behavior on scale {
                            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                        }

                        // Collapsed row: tile, name, swatches.
                        Rectangle {
                            id: tile
                            visible: !rowItem.selected
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: 28
                            height: 28
                            radius: 8
                            color: Qt.alpha(StyleTokens.textPrimary, 0.1)

                            Rectangle {
                                anchors.centerIn: parent
                                width: 10
                                height: 10
                                radius: 5
                                color: rowItem.applied
                                    ? StyleTokens.accent : Qt.alpha(StyleTokens.textPrimary, 0.4)
                            }
                        }

                        Text {
                            visible: !rowItem.selected
                            anchors.left: tile.right
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: rowItem.modelData.name
                            color: StyleTokens.textPrimaryBright
                            font.family: root.textFontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }

                        Row {
                            visible: !rowItem.selected
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 5

                            Repeater {
                                model: rowItem.modelData.swatches

                                delegate: Rectangle {
                                    required property var modelData
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: root.swatchColor(modelData)
                                }
                            }
                        }

                        // Expanded row: name, swatches, preview.
                        Item {
                            visible: rowItem.selected
                            anchors.fill: parent

                            Rectangle {
                                id: selDot
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                anchors.top: parent.top
                                anchors.topMargin: 22
                                width: 7
                                height: 7
                                radius: 3.5
                                color: StyleTokens.accent
                            }

                            Text {
                                id: selName
                                anchors.left: selDot.right
                                anchors.leftMargin: 8
                                anchors.verticalCenter: selDot.verticalCenter
                                text: rowItem.modelData.name
                                color: StyleTokens.textPrimaryBright
                                font.family: root.textFontFamily
                                font.pixelSize: 17
                                font.weight: Font.Bold
                            }

                            Text {
                                anchors.left: selName.right
                                anchors.leftMargin: 8
                                anchors.verticalCenter: selDot.verticalCenter
                                visible: rowItem.applied
                                text: "Active"
                                color: StyleTokens.accent
                                font.family: root.textFontFamily
                                font.pixelSize: 11
                                font.weight: Font.Medium
                            }

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                anchors.top: parent.top
                                anchors.topMargin: 46
                                spacing: 6

                                Repeater {
                                    model: rowItem.modelData.swatches

                                    delegate: Rectangle {
                                        required property var modelData
                                        width: 10
                                        height: 10
                                        radius: 5
                                        color: root.swatchColor(modelData)
                                    }
                                }
                            }

                            BarStylePreview {
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.top: parent.top
                                anchors.topMargin: 8
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 8
                                width: 150
                                styleId: rowItem.modelData.id
                                previewFile: rowItem.modelData.preview || ""
                                textFontFamily: root.textFontFamily
                            }
                        }

                        MouseArea {
                            id: rowArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (rowItem.selected) {
                                    root.styleChosen(rowItem.modelData.id);
                                } else {
                                    root.selectedIndex = rowItem.index;
                                    root.smoothScrollTo(rowItem.index);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
