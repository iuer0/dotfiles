import QtQuick
import QtQuick.Layouts
// collapsible block of the edit column
Rectangle {
    id: s
    property string icon: ""
    property string title: ""
    property string sub: ""
    property bool open: false
    default property alias items: body.data
    Layout.fillWidth: true; implicitHeight: 50 + (open ? body.implicitHeight + 12 : 0)
    radius: Theme.r; color: Theme.card; border.width: 1; border.color: head.containsMouse ? Theme.relief : Theme.line; clip: true
    Behavior on implicitHeight { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Ic { x: 14; y: 16; text: s.icon; size: 17 }
    Column {
        x: 44; y: 9; width: s.width - 80
        T { width: parent.width; text: s.title; font.pixelSize: 12; font.bold: true }
        T { width: parent.width; text: s.sub; font.pixelSize: 9; color: Theme.muted }
    }
    Ic { x: s.width - 32; y: 16; text: "󰅀"; size: 17; rotation: s.open ? 180 : 0; Behavior on rotation { NumberAnimation { duration: 200 } } }
    MouseArea { id: head; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); width: parent.width; height: 50; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.open = !s.open }
    ColumnLayout { id: body; x: 10; y: 52; width: s.width - 20; spacing: 6; visible: s.open || s.implicitHeight > 52 }
}
