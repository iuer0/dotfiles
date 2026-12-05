import QtQuick
SRow {
    id: s
    property bool on: false
    signal toggled(bool v)
    Rectangle {
        implicitWidth: 46; implicitHeight: 26; radius: 13
        color: s.on ? Theme.hot : "#8c000000"; border.width: 1; border.color: m.containsMouse ? Theme.relief : "#40ffffff"
        Behavior on color { ColorAnimation { duration: 140 } }
        Rectangle { y: 4; x: s.on ? 24 : 4; width: 18; height: 18; radius: 9; color: "#ffffff"; Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
        MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.toggled(!s.on) }
    }
}
