import QtQuick
import QtQuick.Layouts
// one line of a menu: symbol, name, detail and a tick when it is the active one
Rectangle {
    id: e
    property string icon: ""
    property string title: ""
    property string detail: ""
    property bool on: false
    signal clicked()
    Layout.fillWidth: true; implicitHeight: 38; radius: 13
    color: m.pressed ? "#55ffffff" : on ? Theme.deep : m.containsMouse ? "#24ffffff" : Theme.card
    border.width: 1; border.color: m.containsMouse ? Theme.relief : on ? Theme.hot : Theme.line
    Behavior on border.color { ColorAnimation { duration: 140 } }
    Behavior on color { ColorAnimation { duration: 140 } }
    RowLayout {
        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 9
        Ic { text: e.icon; size: 16; scale: m.containsMouse ? 1.18 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
        T { Layout.fillWidth: true; text: e.title; font.pixelSize: 12 }
        T { visible: e.detail !== ""; text: e.detail; font.pixelSize: 10; color: Theme.muted }
        Ic { visible: e.on; text: "󰄬"; size: 14 }
    }
    MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: e.clicked() }
}
