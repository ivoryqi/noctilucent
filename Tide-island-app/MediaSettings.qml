import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Media"
    subtitle: "Music capsule and player behavior."
    iconPath: "M9 18V5l12-2v13 M3 18a3 3 0 1 0 6 0a3 3 0 1 0 -6 0 M15 16a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"

    SettingsSectionLabel { text: "Bar styles" }

    SettingsCard {
        width: parent.width

        ConfigToggleRow {
            width: parent.width
            title: "Audio-reactive dots"
            description: "Cava dots beside the island while music plays"
            keyName: "mediaCavaDotsEnabled"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        Text {
            width: parent.width
            text: "Switch between the Tide, Music and Minimal bar styles with the bar style switcher."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }
}
