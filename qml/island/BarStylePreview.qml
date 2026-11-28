import QtQuick
import Quickshell.Widgets
import IslandBackend

// Small mock-up of a bar style, drawn with palette colors.
ClippingRectangle {
    id: root

    property string styleId: "tide"
    property string textFontFamily: ""
    // File name inside assets/previews (shipped next to the QML folder).
    // Empty means "<styleId>.png". When the file is missing the native
    // mock-up below is shown instead.
    property string previewFile: ""
    readonly property url previewUrl: Qt.resolvedUrl(
        "../../assets/previews/" + (previewFile !== "" ? previewFile : styleId + ".png"))

    radius: 10
    color: StyleTokens.module
    antialiasing: true

    // Wallpaper stand-in.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.alpha(StyleTokens.accent, 0.55) }
            GradientStop { position: 1.0; color: Qt.alpha(StyleTokens.accent, 0.12) }
        }
    }

    // Window stand-ins.
    Rectangle {
        x: parent.width * 0.12
        y: parent.height * 0.52
        width: parent.width * 0.34
        height: parent.height * 0.34
        radius: 5
        color: Qt.alpha(StyleTokens.panel, 0.45)
    }

    Rectangle {
        x: parent.width * 0.52
        y: parent.height * 0.40
        width: parent.width * 0.34
        height: parent.height * 0.46
        radius: 5
        color: Qt.alpha(StyleTokens.panel, 0.32)
    }

    // Style "tide": black pill at the top centre with the clock.
    Rectangle {
        visible: root.styleId === "tide"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 7
        width: Math.round(parent.width * 0.42)
        height: 17
        radius: 8.5
        color: StyleTokens.panel

        Text {
            anchors.centerIn: parent
            text: "13:32"
            color: StyleTokens.textPrimaryBright
            font.pixelSize: 9
            font.weight: Font.Bold
            font.family: root.textFontFamily
        }
    }

    // Style "split": three floating capsules along the top.
    Rectangle {
        visible: root.styleId === "split"
        x: 6
        y: 7
        width: Math.round(parent.width * 0.26)
        height: 15
        radius: 7.5
        color: StyleTokens.panel

        Row {
            anchors.centerIn: parent
            spacing: 3
            Rectangle { width: 10; height: 4; radius: 2; color: StyleTokens.accent; anchors.verticalCenter: parent.verticalCenter }
            Rectangle { width: 4; height: 4; radius: 2; color: Qt.alpha(StyleTokens.textPrimary, 0.4); anchors.verticalCenter: parent.verticalCenter }
            Rectangle { width: 4; height: 4; radius: 2; color: Qt.alpha(StyleTokens.textPrimary, 0.4); anchors.verticalCenter: parent.verticalCenter }
        }
    }

    Rectangle {
        visible: root.styleId === "split"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 7
        width: Math.round(parent.width * 0.26)
        height: 15
        radius: 7.5
        color: StyleTokens.panel

        Text {
            anchors.centerIn: parent
            text: "13:32"
            color: StyleTokens.textPrimaryBright
            font.pixelSize: 8
            font.weight: Font.Bold
            font.family: root.textFontFamily
        }
    }

    Rectangle {
        visible: root.styleId === "split"
        anchors.right: parent.right
        anchors.rightMargin: 6
        y: 7
        width: Math.round(parent.width * 0.26)
        height: 15
        radius: 7.5
        color: StyleTokens.panel

        Row {
            anchors.centerIn: parent
            spacing: 4
            Rectangle { width: 6; height: 6; radius: 3; color: StyleTokens.textPrimaryBright; anchors.verticalCenter: parent.verticalCenter }
            Rectangle { width: 6; height: 6; radius: 3; color: StyleTokens.textPrimaryBright; anchors.verticalCenter: parent.verticalCenter }
            Rectangle { width: 10; height: 5; radius: 1.5; color: StyleTokens.textPrimaryBright; anchors.verticalCenter: parent.verticalCenter }
        }
    }

    // Style "music": clock pill with a small cava capsule beside it.
    Rectangle {
        visible: root.styleId === "music"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -Math.round(parent.width * 0.1)
        y: 7
        width: Math.round(parent.width * 0.34)
        height: 17
        radius: 8.5
        color: StyleTokens.panel

        Text {
            anchors.centerIn: parent
            text: "13:32"
            color: StyleTokens.textPrimaryBright
            font.pixelSize: 9
            font.weight: Font.Bold
            font.family: root.textFontFamily
        }
    }

    Rectangle {
        visible: root.styleId === "music"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: Math.round(parent.width * 0.21)
        y: 7
        width: Math.round(parent.width * 0.16)
        height: 17
        radius: 8.5
        color: StyleTokens.panel

        Row {
            anchors.centerIn: parent
            spacing: 2
            Repeater {
                model: [4, 8, 5, 9, 4]
                Rectangle {
                    required property int modelData
                    width: 3
                    height: modelData
                    radius: 1.5
                    color: StyleTokens.accent
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    // Style "minimal": only the clock pill, faint hints where hover extras appear.
    Rectangle {
        visible: root.styleId === "minimal"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 7
        width: Math.round(parent.width * 0.3)
        height: 15
        radius: 7.5
        color: StyleTokens.panel

        Text {
            anchors.centerIn: parent
            text: "13:32"
            color: StyleTokens.textPrimaryBright
            font.pixelSize: 8
            font.weight: Font.Bold
            font.family: root.textFontFamily
        }
    }

    Rectangle {
        visible: root.styleId === "minimal"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -Math.round(parent.width * 0.26)
        y: 7
        width: Math.round(parent.width * 0.16)
        height: 15
        radius: 7.5
        color: Qt.alpha(StyleTokens.panel, 0.4)
    }

    Rectangle {
        visible: root.styleId === "minimal"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: Math.round(parent.width * 0.26)
        y: 7
        width: Math.round(parent.width * 0.16)
        height: 15
        radius: 7.5
        color: Qt.alpha(StyleTokens.panel, 0.4)
    }

    // Screenshot of the full bar. Covers the mock-up when the file loads.
    Image {
        id: shot
        anchors.fill: parent
        z: 10
        source: root.previewUrl
        visible: status === Image.Ready
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        smooth: true
        mipmap: true
    }
}
