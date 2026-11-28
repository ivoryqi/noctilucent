import QtQuick
import QtQuick.Shapes
import TideIsland 1.0

// Rounded header card: round icon, title, subtitle.
Rectangle {
    id: header
    property string title: ""
    property string subtitle: ""
    property string iconPath: ""

    color: Theme.cardBgColor
    radius: 22
    height: 150
    border.width: 1
    border.color: Theme.splitLineColor

    Column {
        anchors.centerIn: parent
        spacing: 8

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 52
            height: 52
            radius: 26
            color: Qt.alpha(Theme.textColor, 0.08)

            Item {
                anchors.centerIn: parent
                width: 24
                height: 24
                visible: header.iconPath.length > 0

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Theme.textColor
                        strokeWidth: 2
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: header.iconPath }
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: header.title
            color: Theme.textColor
            font.family: Theme.textFontFamily
            font.pixelSize: 22
            font.weight: Font.DemiBold
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: header.subtitle
            color: Theme.secondaryTextColor
            font.family: Theme.textFontFamily
            font.pixelSize: 13
        }
    }
}
