import QtQuick
// historial en barretes: values (el més nou al final), escalat al màxim
Row {
    id: s
    property var values: []
    property real floor: 1
    property color tint: Theme.hot
    readonly property real peak: Math.max(floor, ...values)
    spacing: 2
    Repeater {
        model: 40
        Rectangle {
            required property int index
            readonly property real v: s.values[s.values.length - 40 + index] ?? 0
            width: (s.width - 39 * s.spacing) / 40; height: 2 + (s.height - 2) * v / s.peak
            anchors.bottom: parent.bottom; radius: width / 2; color: s.tint; opacity: v ? 0.9 : 0.3
        }
    }
}
