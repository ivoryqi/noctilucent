import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Clock & Date"
    subtitle: "How time is shown on the island."
    iconPath: "M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0 M12 7v5l3 3"

    SettingsSectionLabel { text: "Format" }

    SettingsCard {
        width: parent.width

        ConfigChoiceRow {
            width: parent.width
            title: "Clock format"
            description: "12-hour or 24-hour time"
            keyName: "clockFormat"
            fallbackValue: "12"
            options: [
                { value: "12", label: "12 hour" },
                { value: "24", label: "24 hour" }
            ]
        }
    }

    SettingsSectionLabel { text: "Font" }

    SettingsCard {
        width: parent.width

        ConfigFieldRow {
            width: parent.width
            title: "Time font"
            description: "Clock and time display"
            keyName: "timeFontFamily"
            fallbackText: "SF Pro Display"
        }
    }
}
