import QtQuick
// standing version of the thick slider, for the desktop
Item {
    id: f
    property string icon: ""
    property real value: 0
    signal moved(real v)
    signal iconClicked()
    implicitWidth: 52; implicitHeight: 170
    readonly property real v: Math.max(0, Math.min(1, value))
    readonly property real fill: 34 + (height - 34) * v
    Rectangle { anchors.fill: parent; radius: width / 2; color: "#8c000000"; border.width: 1; border.color: area.containsMouse ? Theme.relief : "#40ffffff" }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: f.fill; radius: Math.min(width / 2, height / 2); color: area.containsMouse ? "#ffffff" : Theme.text }
    MouseArea {
        id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; preventStealing: true
        function set(y) { f.moved(Math.max(0, Math.min(1, (height - y - 17) / (height - 34)))) }
        onPressed: e => set(e.y); onPositionChanged: e => { if (pressed) set(e.y) }
        onWheel: e => f.moved(Math.max(0, Math.min(1, f.v + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
    Ic { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 9; text: f.icon; size: 17; color: Theme.c("#0c0806")
        MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: f.iconClicked() } }
}
