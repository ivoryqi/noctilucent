import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Appearance"
    subtitle: "Wallpaper, fonts and type sizes."
    iconPath: "M12 3a9 9 0 1 0 0 18c1.1 0 2-.9 2-2 0-.5-.2-1-.5-1.3-.3-.4-.5-.8-.5-1.3 0-1.1.9-2 2-2h2.4a3.6 3.6 0 0 0 3.6-3.6C21 6.6 17 3 12 3z"

    SettingsSectionLabel { text: "Wallpaper" }

    Wallpaper {
        width: parent.width
        height: implicitHeight
    }

    SettingsSectionLabel { text: "Families" }

    SettingsCard {
        width: parent.width

        ConfigFieldRow {
            width: parent.width
            title: "Icon font"
            description: "Font used for island icon glyphs"
            keyName: "iconFontFamily"
            fallbackText: "JetBrainsMono Nerd Font"
        }
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Text font"
            description: "Body and paragraph text"
            keyName: "textFontFamily"
            fallbackText: "Sans Serif"
        }
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Hero font"
            description: "Headings and hero text"
            keyName: "heroFontFamily"
            fallbackText: "Sans Serif"
        }
    }

    SettingsSectionLabel { text: "Sizes" }

    SettingsCard {
        width: parent.width

        ConfigFieldRow {
            width: parent.width
            title: "Body size"
            description: "Base pixel size for body text"
            keyName: "bodyFontSize"
            fallbackText: "16"
            numeric: true
            maximumValue: 200
        }
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Title size"
            description: "Base pixel size for headings and hero text"
            keyName: "titleFontSize"
            fallbackText: "20"
            numeric: true
            maximumValue: 200
        }
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Icon size"
            description: "Base pixel size for icon glyphs"
            keyName: "iconFontSize"
            fallbackText: "18"
            numeric: true
            maximumValue: 200
        }
    }
}
