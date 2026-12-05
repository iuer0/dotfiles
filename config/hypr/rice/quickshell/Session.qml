import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
// session menu: big clock, the five actions and the player
PanelWindow {
    id: s
    visible: St.open === "power"
    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#99000000"
    property int sel: 0
    property int armed: -1
    readonly property var actions: [
        { icon: "󰌾", text: "Bloqueja", cmd: "loginctl lock-session", ask: false },
        { icon: "󰤄", text: "Suspèn", cmd: "systemctl suspend", ask: false },
        { icon: "󰍃", text: "Tanca sessió", cmd: "uwsm stop", ask: true },
        { icon: "󰜉", text: "Reinicia", cmd: "systemctl reboot", ask: true },
        { icon: "󰐥", text: "Apaga", cmd: "systemctl poweroff", ask: true }
    ]
    function go(i) { const a = actions[i]; sel = i; if (a.ask && armed !== i) { armed = i; return } St.open = ""; St.run(a.cmd) }
    function move(d) { sel = (sel + d + actions.length) % actions.length; armed = -1 }
    onVisibleChanged: if (visible) { sel = 0; armed = -1; pop.restart(); Qt.callLater(root.forceActiveFocus) }
    MouseArea { anchors.fill: parent; onClicked: St.open = "" }
    ColumnLayout {
        id: root
        anchors.centerIn: parent; spacing: 18; focus: true
        property real k: 1
        opacity: k; anchors.verticalCenterOffset: Math.round((1 - k) * 30)
        NumberAnimation { id: pop; target: root; property: "k"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
        Keys.onEscapePressed: St.open = ""
        Keys.onLeftPressed: s.move(-1)
        Keys.onRightPressed: s.move(1)
        Keys.onTabPressed: s.move(1)
        Keys.onReturnPressed: s.go(s.sel)
        Keys.onEnterPressed: s.go(s.sel)
        Frame {
            Layout.alignment: Qt.AlignHCenter; implicitWidth: 250; implicitHeight: 250; radius: 125
            Column {
                anchors.centerIn: parent; spacing: -12
                T { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(St.now, "HH"); font.pixelSize: 80; font.bold: true }
                T { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(St.now, "mm"); font.pixelSize: 80; font.bold: true; color: Theme.muted }
            }
        }
        T { Layout.alignment: Qt.AlignHCenter; text: St.locale.toString(St.now, "dddd, d MMMM"); color: Theme.muted }
        Frame {
            Layout.alignment: Qt.AlignHCenter; implicitWidth: acts.implicitWidth + 24; implicitHeight: 100; radius: 34
            MouseArea { anchors.fill: parent }
            RowLayout {
                id: acts; anchors.centerIn: parent; spacing: 8
                Repeater {
                    model: s.actions
                    Rectangle {
                        required property var modelData
                        required property int index
                        readonly property bool cur: s.sel === index
                        implicitWidth: 104; implicitHeight: 76; radius: 24
                        color: s.armed === index ? "#8c7a1f3d" : cur ? Theme.deep : Theme.card
                        border.width: 1; border.color: cur ? Theme.relief : Theme.line
                        Behavior on color { ColorAnimation { duration: 140 } }
                        Column {
                            anchors.centerIn: parent; spacing: 6
                            Ic { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.icon; size: 24; scale: parent.parent.cur ? 1.18 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
                            T { anchors.horizontalCenter: parent.horizontalCenter; text: s.armed === index ? "segur?" : modelData.text; font.pixelSize: 11 }
                        }
                        MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: { St.sound("sobre"); if (s.sel !== index) { s.sel = index; s.armed = -1 } } onClicked: s.go(index) }
                    }
                }
            }
        }
        Frame {
            Layout.alignment: Qt.AlignHCenter; implicitWidth: 420; implicitHeight: 94; radius: 28
            MouseArea { anchors.fill: parent }
            Media { x: 10; y: 10; width: parent.width - 20; height: 74 }
        }
    }
}
