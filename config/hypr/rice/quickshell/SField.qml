import QtQuick
import QtQuick.Layouts
Rectangle {
    id: f
    property alias text: input.text
    property string hint: ""
    signal accepted(string t)
    signal escaped()
    property bool handleEscape: false     // Esc avisa (escaped) en lloc de deixar-lo passar
    function focusIn() { input.forceActiveFocus() }
    Layout.fillWidth: true; implicitHeight: 36; implicitWidth: 220; radius: 18; color: "#8c000000"; border.width: 1; border.color: input.activeFocus ? Theme.relief : "#40ffffff"
    T { x: 14; width: parent.width - 28; anchors.verticalCenter: parent.verticalCenter; text: f.hint; color: Theme.muted; font.pixelSize: 11; visible: !input.text }
    TextInput { id: input; anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; verticalAlignment: TextInput.AlignVCenter; clip: true
        color: Theme.text; font.family: Theme.sans; font.pixelSize: 12; onAccepted: f.accepted(text)
        Keys.onEscapePressed: event => { if (f.handleEscape) f.escaped(); else event.accepted = false } }
}
