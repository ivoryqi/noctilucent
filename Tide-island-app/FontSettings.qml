import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Fonts"
    subtitle: "Typefaces and base sizes used across the island."
    iconPath: "M4 7V4h16v3 M9 20h6 M12 4v16"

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
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Time font"
            description: "Clock and time display"
            keyName: "timeFontFamily"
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
