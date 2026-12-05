import QtQuick
import QtQuick.Layouts
Rectangle {
    id: t
    property string icon: ""
    property string title: ""
    property string sub: ""
    property bool on: false
    signal clicked()
    Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 48; radius: 15
    color: m.pressed ? "#55ffffff" : on ? Theme.deep : m.containsMouse ? "#24ffffff" : Theme.card
    border.width: 1; border.color: m.containsMouse ? Theme.relief : on ? Theme.hot : Theme.line
    Behavior on color { ColorAnimation { duration: 140 } }
    Ic { x: 10; anchors.verticalCenter: parent.verticalCenter; text: t.icon; size: 18; scale: m.containsMouse ? 1.18 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
    Column {
        x: 40; width: parent.width - 46; anchors.verticalCenter: parent.verticalCenter
        T { width: parent.width; text: t.title; font.pixelSize: 11; font.bold: true }
        T { width: parent.width; visible: t.sub !== ""; text: t.sub; font.pixelSize: 9; color: Theme.muted }
    }
    MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.clicked() }
}
