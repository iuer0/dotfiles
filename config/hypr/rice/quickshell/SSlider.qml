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
        implicitWidth: 230; implicitHeight: 24
        Rectangle { y: 8; width: parent.width; height: 8; radius: 4; color: "#8c000000"; border.width: 1; border.color: "#40ffffff" }
        Rectangle { y: 8; width: 8 + (parent.width - 8) * s.k; height: 8; radius: 4; color: Theme.text }
        Rectangle { x: (parent.width - 8) * s.k; y: 2; width: 8; height: 20; radius: 4; color: "#ffffff" }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; preventStealing: true
            onPressed: e => s.put(e.x / width); onPositionChanged: e => { if (pressed) s.put(e.x / width) } }
    }
}
