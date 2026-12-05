import QtQuick
import QtQuick.Shapes
// round gauge: value 0..100
Item {
    id: g
    property string label: ""
    property real value: 0
    property string sub: ""
    implicitWidth: 120; implicitHeight: 120
    readonly property real d: Math.min(width, height)
    property real shown: Math.max(0, Math.min(100, value))
    Behavior on shown { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "#30ffffff"; strokeWidth: g.d > 100 ? 7 : 5; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: g.width / 2; centerY: g.height / 2; radiusX: g.d / 2 - 5; radiusY: g.d / 2 - 5; startAngle: 135; sweepAngle: 270 }
        }
        ShapePath {
            strokeColor: g.shown > 85 ? "#ff9db5" : Theme.text; strokeWidth: g.d > 100 ? 7 : 5; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: g.width / 2; centerY: g.height / 2; radiusX: g.d / 2 - 5; radiusY: g.d / 2 - 5; startAngle: 135; sweepAngle: Math.max(1, 2.7 * g.shown) }
        }
    }
    Column {
        anchors.centerIn: parent
        T { anchors.horizontalCenter: parent.horizontalCenter; text: g.label; color: Theme.c("#ecd8c8"); font.pixelSize: g.d > 100 ? Math.round(g.d / 10.5) : 8 }
        T { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(g.value) + "%"; font.pixelSize: Math.round(g.d / 4.9); font.bold: true }
        T { anchors.horizontalCenter: parent.horizontalCenter; text: g.sub; color: Theme.c("#ecd8c8"); font.pixelSize: g.d > 100 ? Math.round(g.d / 10.5) : 8 }
    }
}
