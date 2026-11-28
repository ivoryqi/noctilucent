import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Tools"
    subtitle: "Screenshots, color picker, recorder and the volume and brightness pill."
    iconPath: "M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.4-.6-.6-2.4z"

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

    SettingsSectionLabel { text: "Volume and brightness pill" }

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

    SettingsSectionLabel { text: "Volume and brightness pill: look" }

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

    SettingsSectionLabel { text: "Recorder: capture" }

    SettingsCard {
        width: parent.width

        ConfigChoiceRow {
            width: parent.width
            title: "Target"
            description: "Screen, a region you draw with slurp, or the portal picker"
            keyName: "recorderTarget"
            fallbackValue: "screen"
            options: [
                { value: "screen", label: "Screen" },
                { value: "region", label: "Region" },
                { value: "portal", label: "Portal" }
            ]
        }
        SettingsDivider { width: parent.width }
        ConfigChoiceRow {
            width: parent.width
            title: "Audio"
            description: "Default output and input devices"
            keyName: "recorderAudio"
            fallbackValue: "system"
            options: [
                { value: "none", label: "None" },
                { value: "system", label: "System" },
                { value: "mic", label: "Mic" },
                { value: "both", label: "Both" }
            ]
        }
        SettingsDivider { width: parent.width }
        ConfigToggleRow {
            width: parent.width
            title: "Record cursor"
            description: "Draw the mouse cursor in the video"
            keyName: "recorderCursor"
            fallbackValue: true
        }
    }

    SettingsSectionLabel { text: "Recorder: quality" }

    SettingsCard {
        width: parent.width

        ConfigSliderRow {
            width: parent.width
            title: "Frame rate"
            description: "Frames per second"
            keyName: "recorderFps"
            fallbackValue: 60
            from: 15
            to: 144
            unit: " fps"
        }
        SettingsDivider { width: parent.width }
        ConfigChoiceRow {
            width: parent.width
            title: "Quality"
            description: "Encoder quality preset"
            keyName: "recorderQuality"
            fallbackValue: "very_high"
            options: [
                { value: "medium", label: "Medium" },
                { value: "high", label: "High" },
                { value: "very_high", label: "Very high" },
                { value: "ultra", label: "Ultra" }
            ]
        }
        SettingsDivider { width: parent.width }
        ConfigChoiceRow {
            width: parent.width
            title: "Codec"
            description: "Auto lets gpu-screen-recorder pick for your GPU"
            keyName: "recorderCodec"
            fallbackValue: "auto"
            options: [
                { value: "auto", label: "Auto" },
                { value: "h264", label: "H.264" },
                { value: "hevc", label: "HEVC" },
                { value: "av1", label: "AV1" }
            ]
        }
        SettingsDivider { width: parent.width }
        ConfigChoiceRow {
            width: parent.width
            title: "Container"
            description: "File format"
            keyName: "recorderContainer"
            fallbackValue: "mp4"
            options: [
                { value: "mp4", label: "MP4" },
                { value: "mkv", label: "MKV" },
                { value: "webm", label: "WebM" }
            ]
        }
    }

    SettingsSectionLabel { text: "Recorder: output" }

    SettingsCard {
        width: parent.width

        ConfigFieldRow {
            width: parent.width
            title: "Save folder"
            description: "Files are named Noctilucent_date_time"
            keyName: "recorderFolder"
            fallbackText: "~/Videos/Recordings"
        }
    }

    SettingsSectionLabel { text: "Recorder: panel" }

    SettingsCard {
        width: parent.width

        SizeRow {
            width: parent.width
            title: "Recorder width"
            keyName: "panelWidth_recorder"
            defaultValue: 440
        }
        SettingsDivider { width: parent.width }
        SizeRow {
            width: parent.width
            title: "Recorder height"
            keyName: "panelHeight_recorder"
            defaultValue: 420
        }
        SettingsDivider { width: parent.width }
        RadiusRow {
            width: parent.width
            title: "Recorder corners"
            keyName: "cornerRadius_recorder"
            defaultValue: 28
        }
        SettingsDivider { width: parent.width }
        OpacityRow {
            width: parent.width
            title: "Recorder"
            keyName: "panelOpacity_recorder"
        }
        Text {
            width: parent.width
            text: "Bind the recorder in Hyprland: noctil IPC target recorder, functions toggleRecording and toggle."
            color: Theme.subtleTextColor
            wrapMode: Text.WordWrap
            font.family: Theme.textFontFamily
            font.pixelSize: 12
        }
    }
}
