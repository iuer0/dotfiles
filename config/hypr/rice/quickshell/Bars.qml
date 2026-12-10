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
            // sense animació: cava ja en dona 30 per segon, i una animació més llarga que l'espai entre fotogrames
            // no s'atura mai i fa redibuixar (i refer el vidre a Hyprland) a 240 Hz
        }
    }
}
