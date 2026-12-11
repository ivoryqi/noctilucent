import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Appearance"
    subtitle: "Wallpaper, corners, panel sizes, fonts and type sizes."
    iconPath: "M12 3a9 9 0 1 0 0 18c1.1 0 2-.9 2-2 0-.5-.2-1-.5-1.3-.3-.4-.5-.8-.5-1.3 0-1.1.9-2 2-2h2.4a3.6 3.6 0 0 0 3.6-3.6C21 6.6 17 3 12 3z"

    SettingsSectionLabel { text: "Wallpaper" }

    Wallpaper {
        width: parent.width
        height: implicitHeight
    }

    SettingsSectionLabel { text: "Corners" }

    SettingsCard {
        width: parent.width

        RadiusRow {
            width: parent.width
            title: "Corner radius"
            keyName: "cornerRadius"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Island (resting)"
            keyName: "cornerRadius_island"
            defaultValue: 19
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Control Center"
            keyName: "cornerRadius_controlCenter"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Launcher"
            keyName: "cornerRadius_launcher"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Wallpaper switcher"
            keyName: "cornerRadius_wallpaper"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Clipboard"
            keyName: "cornerRadius_clipboard"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Calendar and weather"
            keyName: "cornerRadius_calendar"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Music player"
            keyName: "cornerRadius_player"
            defaultValue: 32
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Notification panel"
            keyName: "cornerRadius_notification"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Settings cards"
            keyName: "cornerRadius_settingsCards"
            defaultValue: 18
        }
        Text {
            width: parent.width
            text: "Corner radius sets one radius for every panel and the settings cards. Fine-tune a single panel below; its value wins. Reset returns it to the shared value. The resting island pill keeps its own radius."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }

    SettingsSectionLabel { text: "Panels" }

    SettingsCard {
        width: parent.width

        ScaleRow {
            width: parent.width
            title: "Panel size"
            keyName: "panelScale"
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Control Center width"
            keyName: "panelWidth_controlCenter"
            defaultValue: 420
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Music player width"
            keyName: "panelWidth_player"
            defaultValue: 460
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Music player height"
            keyName: "panelHeight_player"
            defaultValue: 150
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Launcher width"
            keyName: "panelWidth_launcher"
            defaultValue: 520
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Launcher height"
            keyName: "panelHeight_launcher"
            defaultValue: 420
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Wallpaper switcher width"
            keyName: "panelWidth_wallpaper"
            defaultValue: 900
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Wallpaper switcher height"
            keyName: "panelHeight_wallpaper"
            defaultValue: 216
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Clipboard width"
            keyName: "panelWidth_clipboard"
            defaultValue: 520
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Clipboard height"
            keyName: "panelHeight_clipboard"
            defaultValue: 350
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Calendar width"
            keyName: "panelWidth_calendar"
            defaultValue: 420
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Calendar height"
            keyName: "panelHeight_calendar"
            defaultValue: 310
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Weather width"
            keyName: "panelWidth_weather"
            defaultValue: 460
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Weather height"
            keyName: "panelHeight_weather"
            defaultValue: 340
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Bar switcher width"
            keyName: "panelWidth_barSwitcher"
            defaultValue: 520
        }
        Text {
            width: parent.width
            text: "Panel size scales every panel together. A single panel's value wins over it, within 70% to 160% of its built-in size. Reset returns it to the style."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }

    SettingsSectionLabel { text: "Panel opacity" }

    SettingsCard {
        width: parent.width

        OpacityRow {
            width: parent.width
            title: "Control Center"
            keyName: "panelOpacity_controlCenter"
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Music player"
            keyName: "panelOpacity_player"
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Launcher"
            keyName: "panelOpacity_launcher"
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Wallpaper switcher"
            keyName: "panelOpacity_wallpaper"
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Clipboard"
            keyName: "panelOpacity_clipboard"
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Calendar"
            keyName: "panelOpacity_calendar"
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Weather"
            keyName: "panelOpacity_weather"
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Notification panel"
            keyName: "panelOpacity_notification"
        }
        Text {
            width: parent.width
            text: "Untouched panels follow General > Background Transparency. Move a slider to give one panel its own opacity; Reset returns it."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }

    SettingsSectionLabel { text: "Layout" }

    SettingsCard {
        width: parent.width

        RadiusRow {
            width: parent.width
            title: "Settings row spacing"
            keyName: "settingsSpacing"
            defaultValue: 12
            maximum: 28
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Launcher row spacing"
            keyName: "launcherRowSpacing"
            defaultValue: 2
            maximum: 24
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Clipboard row spacing"
            keyName: "clipboardRowSpacing"
            defaultValue: 6
            maximum: 24
        }
    }

    SettingsSectionLabel { text: "Borders and blur" }

    SettingsCard {
        width: parent.width

        RadiusRow {
            width: parent.width
            title: "Island (resting) border"
            keyName: "panelBorder_island"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Island (resting) blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_island"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Control Center border"
            keyName: "panelBorder_controlCenter"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Control Center blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_controlCenter"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Music player border"
            keyName: "panelBorder_player"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Music player blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_player"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Launcher border"
            keyName: "panelBorder_launcher"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Launcher blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_launcher"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Wallpaper switcher border"
            keyName: "panelBorder_wallpaper"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Wallpaper switcher blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_wallpaper"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Clipboard border"
            keyName: "panelBorder_clipboard"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Clipboard blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_clipboard"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Calendar border"
            keyName: "panelBorder_calendar"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Calendar blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_calendar"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Weather border"
            keyName: "panelBorder_weather"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Weather blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_weather"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Notification panel border"
            keyName: "panelBorder_notification"
            defaultValue: 1
            maximum: 4
        }
        ConfigToggleRow {
            width: parent.width
            title: "Notification panel blur"
            description: "Blur behind this panel (needs Background blur on)"
            keyName: "panelBlur_notification"
            fallbackValue: true
        }
        Text {
            width: parent.width
            text: "Border 0 hides the outline. Panels follow the island's built-in 1 px border until you move a slider."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }

    SettingsSectionLabel { text: "Minimal bar" }

    SettingsCard {
        width: parent.width

        ConfigToggleRow {
            width: parent.width
            title: "System tray"
            description: "Tray icons from Quickshell's tray service; hidden while the tray is empty"
            keyName: "barTrayEnabled"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Now playing"
            description: "Artist and title beside a play icon; the text only scrolls when it does not fit"
            keyName: "barNowPlayingEnabled"
            fallbackValue: false
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Network speed"
            description: "Down and up rates, hidden again a few seconds after traffic stops"
            keyName: "barNetworkEnabled"
            fallbackValue: false
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Recording dot"
            description: "Red dot in the bar while a recording is running"
            keyName: "barRecordingEnabled"
            fallbackValue: true
        }
    }

    SettingsSectionLabel { text: "Accent" }

    SettingsCard {
        width: parent.width

        ConfigChoiceRow {
            width: parent.width
            title: "Accent source"
            description: "Which palette colour the accent uses"
            keyName: "accentSource"
            fallbackValue: "primary"
            options: [
                { value: "primary", label: "Primary" },
                { value: "soft", label: "Soft" },
                { value: "text", label: "Text" }
            ]
        }
    }

    SettingsSectionLabel { text: "Families" }

    SettingsCard {
        width: parent.width

        ConfigFieldRow {
            width: parent.width
            title: "Icon font"
            description: "Icon glyphs only, kept separate from the text fonts"
            keyName: "iconFontFamily"
            fallbackText: "JetBrainsMono Nerd Font"
        }
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Text font"
            description: "Body text. Default SF Pro Text if installed, else Inter, else the system sans"
            keyName: "textFontFamily"
            fallbackText: "SF Pro Text"
        }
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Hero font"
            description: "Headings and hero text. Default SF Pro Display, same fallbacks"
            keyName: "heroFontFamily"
            fallbackText: "SF Pro Display"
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
