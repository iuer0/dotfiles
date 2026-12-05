import QtQuick
// el rotlle del pergamí: un cilindre a la vora que avança
Item {
    id: r
    property real edge: 0
    property real thick: 40
    readonly property real far: 2 * (width + height) + 200
    clip: true
    Item { x: r.width; rotation: 45
        Rectangle {
            x: -r.far / 2; width: r.far; y: r.edge - height / 2; height: r.thick
            antialiasing: true; border.width: 1; border.color: Theme.relief
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.darker(Theme.hot, 3.2) }
                GradientStop { position: 0.32; color: Theme.hot }
                GradientStop { position: 0.5; color: Theme.text }
                GradientStop { position: 0.72; color: Qt.darker(Theme.hot, 1.6) }
                GradientStop { position: 1; color: Qt.darker(Theme.hot, 4) }
            }
        }
    }
}
