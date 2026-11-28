import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Recorder"
    subtitle: "Screen recording with gpu-screen-recorder."
    iconPath: "M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0 M9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0"

    SettingsSectionLabel { text: "Capture" }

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

    SettingsSectionLabel { text: "Quality" }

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

    SettingsSectionLabel { text: "Output" }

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

    SettingsSectionLabel { text: "Panel" }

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
