import QtCore
import QtQuick
import TideIsland 1.0

SettingsPage {
    id: root
    title: "Launcher"
    subtitle: "Search apps and keep your favorites."
    iconPath: "M3 11a8 8 0 1 0 16 0a8 8 0 1 0 -16 0 M21 21l-4.3-4.3"

    property var favorites: []
    property string statusText: ""
    property bool statusIsError: false

    function refreshFavorites() {
        favorites = backend.applicationLauncherFavoriteEntries()
        statusText = ""
        statusIsError = false
    }

    function favoriteIdsExcept(removedId) {
        const ids = []
        for (let i = 0; i < favorites.length; ++i) {
            if (favorites[i].id !== removedId)
                ids.push(favorites[i].id)
        }
        return ids
    }

    function saveFavorites(ids, successMessage) {
        if (backend.saveApplicationLauncherFavorites(ids)) {
            favorites = backend.applicationLauncherFavoriteEntries()
            statusText = successMessage
            statusIsError = false
        } else {
            statusText = backend.errorString
            statusIsError = true
        }
    }

    function displayPath(path) {
        const home = StandardPaths.writableLocation(StandardPaths.HomeLocation)
        return path.indexOf(home) === 0 ? "~" + path.slice(home.length) : path
    }

    onVisibleChanged: {
        if (visible)
            refreshFavorites()
    }

    Component.onCompleted: refreshFavorites()

    SettingsSectionLabel { text: "Launcher" }

    SettingsCard {
        width: parent.width

        Item {
            width: parent.width
            height: 72

            Column {
                anchors.left: parent.left
                anchors.right: openLauncherButton.left
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Text {
                    width: parent.width
                    text: "Open with Super + /"
                    color: Theme.textColor
                    font.family: Theme.textFontFamily
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Search installed apps, then hover an app and click its star, or right-click it, to add a favorite. Drag favorites in the launcher to reorder them; number shortcuts follow the same order."
                    color: Theme.subtleTextColor
                    wrapMode: Text.WordWrap
                    font.family: Theme.textFontFamily
                    font.pixelSize: 12
                }
            }

            ActionButton {
                id: openLauncherButton

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 124
                text: "Open Launcher"
                onTriggered: {
                    if (!backend.toggleApplicationLauncher()) {
                        root.statusText = backend.errorString
                        root.statusIsError = true
                    }
                }
            }
        }
    }

    Item {
        width: parent.width
        height: 34

        SettingsSectionLabel {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.favorites.length === 0
                ? "Favorites"
                : "Favorites (" + root.favorites.length + ")"
        }

        ActionButton {
            id: clearButton

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 92
            text: "Clear All"
            muted: true
            actionEnabled: root.favorites.length > 0
            onTriggered: root.saveFavorites([], "All favorites removed")
        }

        ActionButton {
            anchors.right: clearButton.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 88
            text: "Refresh"
            muted: true
            onTriggered: root.refreshFavorites()
        }
    }

    SettingsCard {
        width: parent.width

        Text {
            visible: root.favorites.length === 0
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "No favorite apps yet. Your starred apps will appear here."
            color: Theme.subtleTextColor
            font.family: Theme.textFontFamily
            font.pixelSize: 13
            topPadding: 8
            bottomPadding: 8
        }

        Repeater {
            model: root.favorites

            Item {
                id: favoriteRow

                required property var modelData
                required property int index

                width: parent.width
                height: 50

                Text {
                    anchors.left: parent.left
                    anchors.right: removeButton.left
                    anchors.rightMargin: 18
                    anchors.top: parent.top
                    anchors.topMargin: 4
                    text: favoriteRow.modelData.name
                    color: Theme.textColor
                    elide: Text.ElideRight
                    font.family: Theme.textFontFamily
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                Text {
                    anchors.left: parent.left
                    anchors.right: removeButton.left
                    anchors.rightMargin: 18
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 4
                    text: favoriteRow.modelData.id
                    color: Theme.subtleTextColor
                    elide: Text.ElideMiddle
                    font.family: Theme.textFontFamily
                    font.pixelSize: 12
                }

                ActionButton {
                    id: removeButton

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 84
                    text: "Remove"
                    muted: true
                    onTriggered: root.saveFavorites(
                        root.favoriteIdsExcept(favoriteRow.modelData.id),
                        "Removed " + favoriteRow.modelData.name)
                }
            }
        }
    }

    Text {
        width: parent.width
        leftPadding: 6
        text: "Stored in " + root.displayPath(backend.applicationLauncherFavoritesPath())
        color: Theme.subtleTextColor
        elide: Text.ElideMiddle
        font.family: Theme.textFontFamily
        font.pixelSize: 12
    }

    Text {
        width: parent.width
        leftPadding: 6
        visible: root.statusText.length > 0
        text: root.statusText
        color: root.statusIsError ? Theme.errorTextColor : Theme.selectedColor
        wrapMode: Text.WordWrap
        font.family: Theme.textFontFamily
        font.pixelSize: 13
    }

    component ActionButton: Rectangle {
        id: button

        property string text: ""
        property bool muted: false
        property bool actionEnabled: true
        signal triggered()

        height: 34
        radius: 17
        opacity: actionEnabled ? 1 : 0.45
        color: muted
            ? (buttonMouse.pressed && actionEnabled ? Theme.controlPressedColor
                                                    : buttonMouse.containsMouse && actionEnabled ? Theme.mutedButtonHoverColor
                                                                                               : Theme.mutedButtonColor)
            : (buttonMouse.pressed && actionEnabled ? Theme.buttonPressedColor
                                                    : buttonMouse.containsMouse && actionEnabled ? Theme.buttonHoverColor
                                                                                               : Theme.buttonColor)
        border.width: 1
        border.color: muted ? Theme.inputBorderColor : color

        Behavior on color { ColorAnimation { duration: Theme.animationDuration } }
        Behavior on border.color { ColorAnimation { duration: Theme.animationDuration } }

        Text {
            anchors.centerIn: parent
            text: button.text
            color: button.muted ? Theme.mutedButtonTextColor : Theme.buttonTextColor
            font.family: Theme.textFontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        MouseArea {
            id: buttonMouse

            anchors.fill: parent
            enabled: button.actionEnabled
            hoverEnabled: true
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: button.triggered()
        }
    }
}
