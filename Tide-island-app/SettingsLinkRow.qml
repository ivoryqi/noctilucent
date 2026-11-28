import QtQuick
import QtQuick.Shapes
import TideIsland 1.0

// Label on the left, value and chevron on the right.
Item {
    id: row
    property string title: ""
    property string value: ""
    signal clicked()

    height: 36

    Text {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: row.title
        color: Theme.textColor
        font.family: Theme.textFontFamily
        font.pixelSize: 14
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: row.value
            color: Theme.secondaryTextColor
            font.family: Theme.textFontFamily
            font.pixelSize: 13
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 14

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: Theme.secondaryTextColor
                    strokeWidth: 1.6
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M2 2l6 5-6 5" }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: row.clicked()
    }
}
