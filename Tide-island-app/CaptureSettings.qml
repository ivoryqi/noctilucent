import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Capture"
    subtitle: "Screenshots and the color picker."
    iconPath: "M4 8V5a1 1 0 0 1 1-1h3 M16 4h3a1 1 0 0 1 1 1v3 M20 16v3a1 1 0 0 1-1 1h-3 M8 20H5a1 1 0 0 1-1-1v-3 M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"

    SettingsSectionLabel { text: "Screenshot" }

    SettingsCard {
        width: parent.width

        ConfigToggleRow {
            width: parent.width
            title: "Enable screenshots"
            description: "Needs grim, plus slurp for regions"
            keyName: "captureEnabled"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        ConfigFieldRow {
            width: parent.width
            title: "Save folder"
            description: "Files are named Noctilucent_date_time"
            keyName: "captureFolder"
            fallbackText: "~/Pictures/Screenshots"
        }
        SettingsDivider { width: parent.width }
        ConfigChoiceRow {
            width: parent.width
            title: "Format"
            keyName: "captureFormat"
            fallbackValue: "png"
            options: [
                { value: "png", label: "PNG" },
                { value: "jpeg", label: "JPEG" }
            ]
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Copy to clipboard"
            description: "Also copy each screenshot"
            keyName: "captureCopy"
            fallbackValue: true
        }
    }

    SettingsSectionLabel { text: "Color picker" }

    SettingsCard {
        width: parent.width

        ConfigToggleRow {
            width: parent.width
            title: "Enable color picker"
            description: "Needs hyprpicker and wl-copy"
            keyName: "pickerEnabled"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        ConfigChoiceRow {
            width: parent.width
            title: "Color format"
            description: "What gets copied"
            keyName: "pickerFormat"
            fallbackValue: "hex"
            options: [
                { value: "hex", label: "Hex" },
                { value: "rgb", label: "RGB" },
                { value: "hsl", label: "HSL" }
            ]
        }
        SettingsDivider { width: parent.width }
        Text {
            width: parent.width
            text: "Bind capture region, screen, window and pick (IPC target capture) in Hyprland."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }
}
