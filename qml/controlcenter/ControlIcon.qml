import QtQuick
import QtQuick.Shapes

// Native vector icons for the control center, so they do not depend on a
// Nerd Font. Paths use a 24x24 view box in the style of the Lucide icon set
// (ISC licence). Pick the icon with `kind`.
Item {
    id: root

    property string kind: ""
    property color color: "white"
    property real size: 20
    property real strokeWidth: 2

    width: size
    height: size

    Item {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft

        // Wi-Fi
        Shape {
            anchors.fill: parent
            visible: root.kind === "wifi"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.color
                strokeWidth: root.strokeWidth
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M5 12.55a11 11 0 0 1 14.08 0 M1.42 9a16 16 0 0 1 21.16 0 M8.53 16.11a6 6 0 0 1 6.95 0 M12 20h.01" }
            }
        }

        // Bluetooth
        Shape {
            anchors.fill: parent
            visible: root.kind === "bluetooth"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.color
                strokeWidth: root.strokeWidth
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M7 7 L17 17 L12 22 L12 2 L17 7 L7 17" }
            }
        }

        // Moon (Focus)
        Shape {
            anchors.fill: parent
            visible: root.kind === "moon"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.color
                strokeWidth: root.strokeWidth
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9z" }
            }
        }

        // Sun (Night Light, Display)
        Shape {
            anchors.fill: parent
            visible: root.kind === "sun"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.color
                strokeWidth: root.strokeWidth
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M8 12a4 4 0 1 0 8 0a4 4 0 1 0 -8 0 M12 2v2 M12 20v2 M4.93 4.93l1.41 1.41 M17.66 17.66l1.41 1.41 M2 12h2 M20 12h2 M6.34 17.66l-1.41 1.41 M19.07 4.93l-1.41 1.41" }
            }
        }

        // Speaker (Sound)
        Shape {
            anchors.fill: parent
            visible: root.kind === "speaker"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "transparent"
                strokeColor: root.color
                strokeWidth: root.strokeWidth
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M11 5L6 9H2v6h4l5 4z M15.54 8.46a5 5 0 0 1 0 7.07 M19.07 4.93a10 10 0 0 1 0 14.14" }
            }
        }

        // Charging bolt (filled)
        Shape {
            anchors.fill: parent
            visible: root.kind === "bolt"
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: root.color
                strokeColor: root.color
                strokeWidth: 1
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M13 2L4 14h7l-1 8 9-12h-7z" }
            }
        }
    }
}
