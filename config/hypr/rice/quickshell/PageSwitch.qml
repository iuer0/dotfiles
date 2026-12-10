import QtQuick
import QtQuick.Layouts
// l'interruptor general d'una pàgina del panell (Wi-Fi, Bluetooth): una càpsula de vidre de la mateixa alçada que les
// files, però arrodonida del tot i amb un interruptor petit, perquè no es confongui amb les xarxes o els dispositius
Rectangle {
    id: p
    property string icon: ""
    property string title: ""
    property string sub: ""
    property bool on: false
    signal clicked()
    Layout.fillWidth: true; implicitHeight: 38; radius: height / 2
    color: m.pressed ? "#40ffffff" : m.containsMouse ? "#1cffffff" : "#0dffffff"
    border.width: 1; border.color: m.containsMouse ? Theme.relief : "#26ffffff"
    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }
    // reflex de vidre a la meitat de dalt
    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 1 }
        height: parent.height / 2; radius: p.radius
        gradient: Gradient { GradientStop { position: 0; color: "#14ffffff" } GradientStop { position: 1; color: "#00ffffff" } }
    }
    RowLayout {
        anchors.fill: parent; anchors.leftMargin: 13; anchors.rightMargin: 8; spacing: 9
        Ic { text: p.icon; size: 16; color: p.on ? Theme.hot : Theme.muted; Behavior on color { ColorAnimation { duration: 140 } } }
        T { text: p.title; font.pixelSize: 12; font.bold: true }
        T { Layout.fillWidth: true; text: p.sub; font.pixelSize: 10; color: Theme.muted }
        Rectangle {
            implicitWidth: 34; implicitHeight: 20; radius: 10
            color: p.on ? Theme.hot : "#33000000"; opacity: p.on ? 0.9 : 1
            border.width: 1; border.color: p.on ? "#40ffffff" : "#30ffffff"
            Behavior on color { ColorAnimation { duration: 140 } }
            Rectangle {
                y: 3; x: p.on ? parent.width - width - 3 : 3; width: 14; height: 14; radius: 7
                color: p.on ? "#ffffff" : "#b3ffffff"
                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }
        }
    }
    MouseArea {
        id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: if (containsMouse) St.sound("sobre")
        onClicked: { St.sound(p.on ? "commuta-off" : "commuta"); p.clicked() }
    }
}
