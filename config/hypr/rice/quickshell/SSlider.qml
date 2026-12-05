import QtQuick
import QtQuick.Layouts
SRow {
    id: s
    property real value: 0
    property real from: 0
    property real to: 1
    property real step: 1
    property string unit: ""
    signal moved(real v)
    readonly property real k: Math.max(0, Math.min(1, (value - from) / (to - from)))
    function put(t) { const v = Number((Math.round((from + Math.max(0, Math.min(1, t)) * (to - from)) / step) * step).toFixed(3)); if (Math.abs(v - value) > step / 2) moved(v) }
    T { text: Number(s.value.toFixed(2)) + s.unit; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; Layout.preferredWidth: 62 }
    Item {
        id: bar
        implicitWidth: 250; implicitHeight: 24
        readonly property real cut: 10 + (width - 24) * s.k
        Rectangle { y: 2; width: bar.cut - 3; height: 20; radius: 9; topRightRadius: 3; bottomRightRadius: 3; color: area.containsMouse ? "#ffffff" : Theme.text }
        Rectangle { x: bar.cut; width: 4; height: 24; radius: 2; color: "#ffffff" }
        Rectangle { x: bar.cut + 7; y: 2; width: Math.max(0, bar.width - x); height: 20; radius: 9; topLeftRadius: 3; bottomLeftRadius: 3; color: "#8c000000"; border.width: 1; border.color: area.containsMouse ? Theme.relief : "#40ffffff" }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; preventStealing: true
            function at(x) { s.put((x - 12) / (width - 24)) }
            onPressed: e => at(e.x); onPositionChanged: e => { if (pressed) at(e.x) } }
    }
}
