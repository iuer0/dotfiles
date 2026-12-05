import QtQuick
import QtQuick.Layouts
// visualitzador d'àudio: les bandes de cava, emmirallades; clic per canviar la forma
ColumnLayout {
    id: v
    spacing: 6
    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; text: "àudio"; color: Theme.muted; font.pixelSize: 11 }
        T { text: St.playing ? (St.player?.trackTitle ?? "") : "en silenci"; color: Theme.hot; font.pixelSize: 10; Layout.maximumWidth: 220 }
    }
    Item {
        id: area
        Layout.fillWidth: true; Layout.preferredHeight: 128
        Row {
            anchors.fill: parent; spacing: 3
            Repeater {
                model: 28
                Rectangle {
                    required property int index
                    readonly property real level: St.bars[index] ?? 0
                    width: (area.width - 27 * 3) / 28
                    height: 4 + level * (area.height - 4)
                    y: St.cfg.vizMirror ? (area.height - height) / 2 : area.height - height
                    radius: width / 2
                    gradient: Gradient { GradientStop { position: 0; color: Theme.text } GradientStop { position: 0.5; color: Theme.hot } GradientStop { position: 1; color: St.cfg.vizMirror ? Theme.text : Theme.hot } }
                    opacity: 0.55 + 0.45 * level
                    Behavior on height { NumberAnimation { duration: 60 } }
                }
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: St.cfg.vizMirror = !St.cfg.vizMirror }
    }
}
