import QtQuick
Rectangle {
    id: b
    property string label: ""
    property string icon: ""
    property bool on: false
    property int size: 12
    property int iconSize: 15
    property bool framed: false
    property bool bold: false
    property alias hovered: m.containsMouse
    signal clicked(var mouse)
    signal scrolled(int dir)
    radius: height / 2
    implicitWidth: label ? Math.max(28, row.implicitWidth + 18) : 28; implicitHeight: 28      // només icona: una rodona
    color: m.pressed ? "#55ffffff" : on ? Theme.deep : m.containsMouse ? "#24ffffff" : framed ? Theme.card : "transparent"
    border.width: 1; border.color: m.containsMouse ? Theme.relief : on ? Theme.hot : framed ? Theme.line : "transparent"
    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }
    Behavior on implicitWidth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Row {
        id: row; anchors.centerIn: parent; spacing: 5
        Ic {
            visible: b.icon !== ""; text: b.icon; size: b.iconSize; height: 18
            scale: m.pressed ? 0.85 : m.containsMouse ? 1.2 : 1
            Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } }
        }
        T { visible: b.label !== ""; text: b.label; font.pixelSize: b.size; font.bold: b.bold; height: 18; verticalAlignment: Text.AlignVCenter }
    }
    MouseArea {
        id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: if (containsMouse) St.sound("sobre")
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => b.clicked(e)
        onWheel: e => b.scrolled(e.angleDelta.y > 0 ? 1 : -1)
    }
}
