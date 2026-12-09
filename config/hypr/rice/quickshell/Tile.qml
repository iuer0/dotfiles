import QtQuick
import QtQuick.Layouts
Rectangle {
    id: t
    property string icon: ""
    property string title: ""
    property string sub: ""
    property bool on: false
    // pàgina del panell amb el menú propi d'aquest apartat (St.pages): una fletxa a la dreta l'obre; la resta de la targeta continua commutant
    property string more: ""
    signal clicked()
    Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 48; radius: 15
    color: m.pressed ? "#55ffffff" : on ? Theme.deep : m.containsMouse ? "#24ffffff" : Theme.card
    border.width: 1; border.color: m.containsMouse ? Theme.relief : on ? Theme.hot : Theme.line
    Behavior on color { ColorAnimation { duration: 140 } }
    Ic { x: 10; anchors.verticalCenter: parent.verticalCenter; text: t.icon; size: 18; scale: m.containsMouse ? 1.18 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
    Column {
        x: 40; width: parent.width - 46 - (t.more ? 26 : 0); anchors.verticalCenter: parent.verticalCenter
        T { width: parent.width; text: t.title; font.pixelSize: 11; font.bold: true }
        T { width: parent.width; visible: t.sub !== ""; text: t.sub; font.pixelSize: 9; color: Theme.muted }
    }
    MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { St.sound(t.on ? "commuta-off" : "commuta"); t.clicked() } }
    // la fletxa: una franja separada per una línia fina, que s'il·lumina sola en passar-hi
    Item {
        visible: t.more !== ""; anchors.right: parent.right; width: 30; height: parent.height
        Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; width: 1; height: parent.height - 18; color: Theme.line }
        Ic { anchors.centerIn: parent; text: "󰅂"; size: 14; color: mm.containsMouse ? Theme.text : Theme.muted; scale: mm.containsMouse ? 1.2 : 1
            Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
        MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); onClicked: St.page = t.more }
    }
}
