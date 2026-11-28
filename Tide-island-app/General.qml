import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Bar & Island"
    subtitle: "Shape, size and position of the island."
    iconPath: "M3 5h18a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z"

    SettingsSectionLabel { text: "Size" }

    SettingsCard {
        width: parent.width

        ConfigSliderRow {
            width: parent.width
            title: "Island width"
            description: "Width of the island in clock mode"
            keyName: "islandWidth"
            fallbackValue: 100
            from: 60
            to: 400
            unit: "px"
        }
        SettingsDivider { width: parent.width }
        ConfigSliderRow {
            width: parent.width
            title: "Island height"
            description: "Height of the island in clock mode"
            keyName: "islandHeight"
            fallbackValue: 38
            from: 20
            to: 100
            unit: "px"
        }
    }

    SettingsSectionLabel { text: "Surface" }

    SettingsCard {
        width: parent.width

        ConfigSliderRow {
            width: parent.width
            title: "Background transparency"
            description: "0 is fully transparent, 100 is solid"
            keyName: "islandBackgroundOpacity"
            fallbackValue: 60
            from: 0
            to: 100
            unit: "%"
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Background blur"
            description: "Blur behind the island and all detail panels"
            keyName: "islandBlurEnabled"
            fallbackValue: true
        }
    }

    SettingsSectionLabel { text: "Position" }

    SettingsCard {
        width: parent.width

        ConfigSliderRow {
            width: parent.width
            title: "Gap from screen edge"
            description: "Distance between the island and the top of the screen"
            keyName: "islandTopMargin"
            fallbackValue: 4
            from: 0
            to: 60
            unit: "px"
        }
        SettingsDivider { width: parent.width }
        ConfigSliderRow {
            width: parent.width
            title: "Horizontal position"
            description: "0 is the left edge, 100 the right edge"
            keyName: "islandPositionX"
            fallbackValue: 50
            from: 0
            to: 100
            unit: "%"
        }
        SettingsDivider { width: parent.width }
        ConfigSliderRow {
            width: parent.width
            title: "Reserved top space"
            description: "Screen space kept free for the island (exclusive zone)"
            keyName: "islandExclusiveZone"
            fallbackValue: 45
            from: 0
            to: 150
            unit: "px"
        }
    }

    SettingsSectionLabel { text: "Clock" }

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

    SettingsSectionLabel { text: "Custom page" }

    CustomPage {
        width: parent.width
        height: implicitHeight
    }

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
