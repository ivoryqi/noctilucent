import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Control Center"
    subtitle: "Power profiles and the weather chip."
    iconPath: "M4 21v-7 M4 10V3 M12 21v-9 M12 8V3 M20 21v-5 M20 12V3 M1 14h6 M9 8h6 M17 16h6"

    SettingsSectionLabel { text: "Power profiles" }

    TlpSettings {
        width: parent.width
        height: implicitHeight
    }

    SettingsSectionLabel { text: "Weather" }

    WeatherSettings {
        width: parent.width
        height: implicitHeight
    }
}
