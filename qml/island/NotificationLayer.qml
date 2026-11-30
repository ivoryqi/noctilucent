import QtQuick
import IslandBackend

Item {
    id: root

    readonly property var userConfig: UserConfig

    property bool showCondition: false
    property string appName: ""
    property string summary: ""
    property string body: ""
    property string iconText: ""
    property bool expanded: false
    property int toggleButton: Qt.LeftButton
    property var configSource: null
    readonly property var activeConfig: configSource || userConfig
    property string iconFontFamily: activeConfig.iconFontFamily
    property string textFontFamily: activeConfig.textFontFamily
    property string heroFontFamily: activeConfig.heroFontFamily

    signal expansionToggleRequested()

    // Per-event icon and accent, derived from the text so every caller gets a
    // fitting glyph without passing anything extra. Both are switches in
    // Settings > Notifications (default on).
    readonly property bool showEventIcon: activeConfig.panelSizes.notify_icons !== false
    readonly property bool showEventAccent: activeConfig.panelSizes.notify_accents !== false
    readonly property string eventCategory: {
        const text = (appName + " " + summary + " " + body).toLowerCase();
        if (text.indexOf("record") >= 0) return "record";
        if (text.indexOf("screenshot") >= 0) return "capture";
        if (text.indexOf("colour") >= 0 || text.indexOf("color") >= 0) return "color";
        if (text.indexOf("clipboard") >= 0 || text.indexOf("copied") >= 0) return "clipboard";
        if (text.indexOf("lock") >= 0) return "lock";
        if (text.indexOf("wallpaper") >= 0) return "wallpaper";
        if (text.indexOf("bluetooth") >= 0) return "bluetooth";
        if (text.indexOf("wi-fi") >= 0 || text.indexOf("wifi") >= 0 || text.indexOf("network") >= 0) return "network";
        if (text.indexOf("volume") >= 0 || text.indexOf("mute") >= 0) return "volume";
        if (text.indexOf("battery") >= 0 || text.indexOf("charg") >= 0) return "battery";
        if (text.indexOf("calendar") >= 0 || text.indexOf("meeting") >= 0) return "calendar";
        if (text.indexOf("weather") >= 0 || text.indexOf("rain") >= 0) return "weather";
        if (text.indexOf("player") >= 0 || text.indexOf("track") >= 0 || text.indexOf("spotify") >= 0) return "media";
        return "generic";
    }
    readonly property string eventIcon: {
        switch (eventCategory) {
        case "record": return "\uf03d";
        case "capture": return "\uf03e";
        case "color": return "\uf1fb";
        case "clipboard": return "\uf0ea";
        case "lock": return "\uf023";
        case "wallpaper": return "\uf108";
        case "bluetooth": return "\uf293";
        case "network": return "\uf1eb";
        case "volume": return "\uf028";
        case "battery": return "\uf240";
        case "calendar": return "\uf073";
        case "weather": return "\uf0c2";
        case "media": return "\uf001";
        default: return iconText;
        }
    }
    readonly property color eventAccent: {
        switch (eventCategory) {
        case "record": return StyleTokens.danger;
        case "capture": return StyleTokens.accent;
        case "color": return StyleTokens.success;
        case "clipboard": return StyleTokens.textSecondary;
        case "lock": return StyleTokens.textPrimary;
        case "wallpaper": return StyleTokens.accentSoft;
        case "bluetooth": return "#5b9dd9";
        case "network": return StyleTokens.accent;
        case "volume": return StyleTokens.success;
        case "battery": return StyleTokens.warning;
        case "calendar": return StyleTokens.accent;
        case "weather": return "#7fb3d5";
        case "media": return StyleTokens.accentSoft;
        default: return StyleTokens.textPrimary;
        }
    }

    readonly property string contentText: {
        if (summary !== "" && body !== "" && body !== summary) return summary + "  " + body;
        if (summary !== "") return summary;
        if (body !== "") return body;
        return "New notification";
    }
    readonly property real minimumWidth: 272
    readonly property real compactMaximumWidth: 400
    readonly property real expandedMaximumWidth: 520
    readonly property real maximumWidth: expanded && hasOverflowContent ? expandedMaximumWidth : compactMaximumWidth
    readonly property real iconSlotWidth: 18
    readonly property real contentSpacing: 13
    readonly property real horizontalPadding: 16
    readonly property real compactVerticalPadding: 7
    readonly property real expandedVerticalPadding: 13
    readonly property real verticalPadding: expanded && hasOverflowContent ? expandedVerticalPadding : compactVerticalPadding
    readonly property real compactMaximumContentHeight: 68 - compactVerticalPadding * 2
    readonly property real expandedMaximumContentHeight: 240 - expandedVerticalPadding * 2
    readonly property real textBlockWidthAtMaximum: compactMaximumWidth - horizontalPadding * 2 - iconSlotWidth - contentSpacing
    readonly property real expandedTextBlockWidthAtMaximum: expandedMaximumWidth - horizontalPadding * 2 - iconSlotWidth - contentSpacing
    readonly property real availableWidth: Math.max(0, width - horizontalPadding * 2 - iconSlotWidth - contentSpacing)
    readonly property bool prefersWrappedContent: contentMetrics.advanceWidth > textBlockWidthAtMaximum
    readonly property bool hasOverflowContent: compactContentProbe.lineCount > 2
        || contentMetrics.advanceWidth > textBlockWidthAtMaximum * 2
        || (contentMetrics.advanceWidth > textBlockWidthAtMaximum && compactContentProbe.lineCount <= 1)
    readonly property real compactPreferredWidth: prefersWrappedContent
        ? maximumWidth
        : Math.max(minimumWidth, Math.min(maximumWidth, contentMetrics.advanceWidth + iconSlotWidth + contentSpacing + horizontalPadding * 2))
    readonly property real compactPreferredHeight: prefersWrappedContent ? compactMaximumContentHeight + compactVerticalPadding * 2 : 56
    readonly property real expandedPreferredWidth: expandedMaximumWidth
    readonly property real expandedPreferredHeight: Math.max(
        84,
        Math.min(240, Math.min(expandedMaximumContentHeight, expandedContentProbe.implicitHeight) + expandedVerticalPadding * 2)
    )
    readonly property real preferredWidth: expanded && hasOverflowContent ? expandedPreferredWidth : compactPreferredWidth
    readonly property real preferredHeight: expanded && hasOverflowContent ? expandedPreferredHeight : compactPreferredHeight

    anchors.fill: parent
    anchors.margins: 0
    opacity: showCondition ? 1 : 0

    // Small lift-in so a popup reads as arriving rather than switching on.
    transform: Translate {
        y: root.showCondition ? 0 : 6
        Behavior on y {
            NumberAnimation {
                duration: root.showCondition ? 220 : 110
                easing.type: Easing.OutCubic
            }
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: showCondition ? 280 : 140
            easing.type: Easing.InOutQuad
        }
    }

    TextMetrics {
        id: contentMetrics
        font.family: textFontFamily
        font.pixelSize: userConfig.bodyFontSize
        font.weight: Font.DemiBold
        font.letterSpacing: -0.15
        text: contentText
    }

    Text {
        id: compactContentProbe
        x: -10000
        y: -10000
        height: 0
        opacity: 0
        width: textBlockWidthAtMaximum
        text: contentText
        font.pixelSize: userConfig.bodyFontSize
        font.family: textFontFamily
        font.weight: Font.DemiBold
        font.letterSpacing: -0.15
        wrapMode: Text.WordWrap
        lineHeight: 0.95
    }

    Text {
        id: expandedContentProbe
        x: -10000
        y: -10000
        height: 0
        opacity: 0
        width: expandedTextBlockWidthAtMaximum
        text: contentText
        font.pixelSize: userConfig.bodyFontSize
        font.family: textFontFamily
        font.weight: Font.DemiBold
        font.letterSpacing: -0.15
        wrapMode: Text.WordWrap
        lineHeight: 1.05
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: horizontalPadding
        anchors.rightMargin: horizontalPadding
        anchors.topMargin: verticalPadding
        anchors.bottomMargin: verticalPadding
        spacing: contentSpacing
        anchors.verticalCenter: parent.verticalCenter

        Text {
            width: iconSlotWidth
            anchors.verticalCenter: parent.verticalCenter
            text: root.showEventIcon ? root.eventIcon : root.iconText
            color: root.showEventAccent ? root.eventAccent : StyleTokens.textPrimary
            font.pixelSize: userConfig.iconFontSize
            font.family: iconFontFamily
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Item {
            width: parent.width - iconSlotWidth - contentSpacing
            height: parent.height

            Text {
                visible: !(root.expanded && root.hasOverflowContent)
                anchors.verticalCenter: parent.verticalCenter
                text: contentText
                color: StyleTokens.textPrimaryBright
                font.pixelSize: userConfig.bodyFontSize
                font.family: textFontFamily
                font.weight: Font.DemiBold
                font.letterSpacing: -0.15
                width: parent.width
                wrapMode: prefersWrappedContent ? Text.WordWrap : Text.NoWrap
                maximumLineCount: prefersWrappedContent ? 2 : 1
                elide: Text.ElideRight
                lineHeight: 0.95
            }

            Flickable {
                id: expandedFlickable
                visible: root.expanded && root.hasOverflowContent
                anchors.fill: parent
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: width
                contentHeight: expandedContentText.implicitHeight
                interactive: contentHeight > height

                Text {
                    id: expandedContentText
                    width: expandedFlickable.width
                    text: contentText
                    color: StyleTokens.textPrimaryBright
                    font.pixelSize: userConfig.bodyFontSize
                    font.family: textFontFamily
                    font.weight: Font.DemiBold
                    font.letterSpacing: -0.15
                    wrapMode: Text.WordWrap
                    elide: Text.ElideNone
                    lineHeight: 1.05
                }
            }
        }
    }

    TapHandler {
        enabled: root.hasOverflowContent
        acceptedButtons: root.toggleButton
        onTapped: root.expansionToggleRequested()
    }
}
