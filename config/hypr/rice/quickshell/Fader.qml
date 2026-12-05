import QtQuick
import QtQuick.Layouts
// thick pill slider: filled part in silver, a bar-shaped handle, symbol and value inside
Item {
    id: f
    property string icon: ""
    property real value: 0
    signal moved(real v)
    signal iconClicked()
    Layout.fillWidth: true; implicitHeight: 34; implicitWidth: 200
    readonly property real v: Math.max(0, Math.min(1, value))
    readonly property real cut: 36 + (width - 36 - 8) * v
    Rectangle { width: f.cut - 3; height: parent.height; radius: 12; topRightRadius: 3; bottomRightRadius: 3; color: area.containsMouse ? "#ffffff" : Theme.text }
    Rectangle { x: f.cut; y: 1; width: 4; height: parent.height - 2; radius: 2; color: "#ffffff" }
    Rectangle { x: f.cut + 7; width: Math.max(0, f.width - x); height: parent.height; radius: 12; topLeftRadius: 3; bottomLeftRadius: 3; color: "#8c000000"; border.width: 1; border.color: area.containsMouse ? Theme.relief : "#40ffffff" }
    T { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: Math.round(f.v * 100) + "%"; font.pixelSize: 11; color: f.v > 0.82 ? Theme.c("#0c0806") : Theme.text }
    MouseArea {
        id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; preventStealing: true
        function set(x) { f.moved(Math.max(0, Math.min(1, (x - 36) / (width - 44)))) }
        onPressed: e => set(e.x); onPositionChanged: e => { if (pressed) set(e.x) }
        onWheel: e => f.moved(Math.max(0, Math.min(1, f.v + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
    Ic { x: 10; anchors.verticalCenter: parent.verticalCenter; text: f.icon; size: 16; color: Theme.c("#0c0806")
        MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: f.iconClicked() } }
}
