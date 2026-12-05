import QtQuick
// la part ja desplegada d'un pergamí: mig pla girat 45 graus des de la cantonada de dalt a la dreta.
// edge: distància, en diagonal, fins a la vora que avança
Item {
    id: m
    property real edge: 0
    readonly property real far: 2 * (width + height) + 200
    visible: false
    Item { x: m.width; rotation: 45
        Rectangle { x: -m.far / 2; y: -m.far / 2; width: m.far; height: m.far / 2 + m.edge; color: "black"; antialiasing: true } }
}
