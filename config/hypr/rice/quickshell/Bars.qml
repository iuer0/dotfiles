import QtQuick
Row {
    id: v
    spacing: 3
    Repeater {
        model: 28
        Rectangle {
            required property int index
            width: (v.width - 27 * v.spacing) / 28
            height: 2 + (St.bars[index] ?? 0) * (v.height - 2)
            anchors.bottom: parent.bottom
            radius: width / 2
            color: index % 7 === 3 ? Theme.text : Theme.hot
            opacity: 0.85
            Behavior on height { NumberAnimation { duration: 60 } }
        }
    }
}
