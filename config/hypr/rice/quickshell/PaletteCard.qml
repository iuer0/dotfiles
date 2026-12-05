import QtQuick
// una paleta: els seus colors i el nom; es clica per posar-la. Amb "shear" fa la inclinació de la barra.
Item {
    id: card
    required property var modelData
    property real shear: 0
    readonly property bool on: Paletes.actual === modelData.id
    readonly property bool waiting: Paletes.busy && Paletes.wanted === modelData.id
    property bool passive: false      // el menú d'aparença porta el ratolí des de fora, per poder arrossegar
    property bool lit: false
    readonly property bool hovered: passive ? lit : m.containsMouse
    implicitHeight: 74
    Rectangle {
        anchors.fill: parent; radius: Theme.r; antialiasing: true
        color: card.modelData.colors[0]
        border.width: card.on ? 2.5 : 1; border.color: card.on ? card.modelData.colors[1] : card.hovered ? Theme.relief : "#40ffffff"
        Behavior on border.color { ColorAnimation { duration: 180 } }
        transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -card.shear, 0, card.shear * card.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
        MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); enabled: !card.passive; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Paletes.apply(card.modelData.id) }
    }
    Column {
        anchors.centerIn: parent; spacing: 9; clip: false
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 5
            Repeater { model: card.modelData.colors.slice(1); Rectangle { required property string modelData; width: card.width > 150 ? 17 : 14; height: width; radius: width / 2; color: modelData } }
        }
        T { anchors.horizontalCenter: parent.horizontalCenter; font.pixelSize: card.width > 150 ? 12 : 11; color: card.modelData.colors[3]
            text: card.waiting ? "aplicant…" : (card.on ? "󰄬  " : "") + card.modelData.nom }
    }
}
