import QtQuick
import Quickshell
import Quickshell.Widgets
import IslandBackend

// Battery for the minimal bar: the level bar reads at a glance, the number is
// there for detail, and the charging state is carried by the icon and colour.
//
// The icon comes from the user's icon theme (battery-level-N-symbolic, with the
// -charging variant while charging) so nothing depends on a patched font. On a
// system without those icons the drawn glyph in BarGlyph is used instead, so
// the module still shows something sensible.
BarModule {
    id: root

    property int level: 0
    property bool charging: false
    property int segments: 4

    readonly property int boundedLevel: Math.max(0, Math.min(100, level))
    readonly property bool low: boundedLevel <= 15 && !charging
    readonly property color tint: charging
        ? StyleTokens.accent
        : (low ? StyleTokens.danger : StyleTokens.textPrimaryBright)
    readonly property int iconStep: Math.round(boundedLevel / 10) * 10
    readonly property string themedIcon: charging
        ? "battery-level-" + iconStep + "-charging-symbolic"
        : "battery-level-" + iconStep + "-symbolic"
    readonly property string themedIconPath: Quickshell.iconPath(themedIcon, true)
    readonly property real segmentHeight: 9

    Row {
        spacing: 5

        // Theme icon first; the drawn glyph is the fallback.
        IconImage {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.themedIconPath !== ""
            width: root.iconSize
            height: root.iconSize
            source: root.themedIconPath
            asynchronous: true
            mipmap: true
        }

        BarGlyph {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.themedIconPath === ""
            kind: "battery"
            level: root.boundedLevel / 100
            color: root.tint
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Repeater {
                model: root.segments

                Rectangle {
                    required property int index
                    readonly property bool filled: root.boundedLevel > (index * 100) / root.segments

                    width: 3
                    height: root.segmentHeight
                    radius: 1.5
                    color: filled ? root.tint : Qt.alpha(StyleTokens.textPrimary, 0.18)

                    Behavior on color {
                        ColorAnimation { duration: StyleTokens.durationControl }
                    }
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.boundedLevel
            color: root.tint
            font.pixelSize: 12
            font.weight: Font.Medium
            font.family: root.textFontFamily
        }
    }
}
