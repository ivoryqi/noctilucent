import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "On-screen display"
    subtitle: "Volume and brightness slider pill."
    iconPath: "M3 5h18v14H3z M7 12h10 M13 9v6"

    SettingsSectionLabel { text: "Slider pill" }

    SettingsCard {
        width: parent.width

        ConfigToggleRow {
            width: parent.width
            title: "Use slider pill"
            description: "Show volume and brightness as a slider at a screen edge instead of in the island"
            keyName: "osdEnabled"
            fallbackValue: false
        }
        SettingsDivider { width: parent.width }
        ConfigChoiceRow {
            width: parent.width
            title: "Position"
            description: "Screen edge, centered"
            keyName: "osdPosition"
            fallbackValue: "bottom"
            options: [
                { value: "bottom", label: "Bottom" },
                { value: "top", label: "Top" },
                { value: "left", label: "Left" },
                { value: "right", label: "Right" }
            ]
        }
        SettingsDivider { width: parent.width }
        ConfigSliderRow {
            width: parent.width
            title: "Timeout"
            description: "How long the pill stays visible"
            keyName: "osdTimeout"
            fallbackValue: 1500
            from: 500
            to: 6000
            unit: " ms"
        }
    }

    SettingsSectionLabel { text: "Look" }

    SettingsCard {
        width: parent.width

        RadiusRow {
            width: parent.width
            title: "Pill corners"
            keyName: "cornerRadius_osd"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Pill"
            keyName: "panelOpacity_osd"
        }
        SettingsDivider { width: parent.width }
        Text {
            width: parent.width
            text: "With the slider pill off, the island keeps showing volume and brightness as before."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }
}
