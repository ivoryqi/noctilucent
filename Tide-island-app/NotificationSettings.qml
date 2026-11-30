import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Notifications"
    subtitle: "Popups shown in the island."
    iconPath: "M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9 M13.7 21a2 2 0 0 1-3.4 0"

    SettingsSectionLabel { text: "Popups" }

    SettingsCard {
        width: parent.width

        ConfigToggleRow {
            width: parent.width
            title: "Show popups"
            description: "Off keeps notifications in the history without the popup"
            keyName: "notificationPopups"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        ConfigSliderRow {
            width: parent.width
            title: "Popup timeout"
            description: "How long a popup stays in the island"
            keyName: "notificationTimeout"
            fallbackValue: 4200
            from: 1000
            to: 30000
            unit: " ms"
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Per-event icons"
            description: "A fitting glyph per kind of popup instead of the same bell"
            keyName: "notificationIcons"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Accent colours"
            description: "Tint the icon to match the event, red while recording for example"
            keyName: "notificationAccents"
            fallbackValue: true
        }
        SettingsDivider { width: parent.width }
        Text {
            width: parent.width
            text: "Popups appear in the island, so their position follows the island position (Bar & Island > Position). Do not disturb is the Focus toggle in the Control Center. Size, corners, opacity and border of the notification panel are under Appearance."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }
}
