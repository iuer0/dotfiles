import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import QtQuick
import QtQuick.Layouts
// password dialog for administrator actions (polkit agent), drawn like every other menu
Scope {
    PolkitAgent { id: agent }
    PanelWindow {
        id: win
        visible: agent.isActive
        readonly property var flow: agent.flow
        WlrLayershell.namespace: "qs-panel"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "#66000000"
        function send() { if (win.flow?.isResponseRequired) { win.flow.submit(input.text); input.text = "" } }
        function cancel() { input.text = ""; win.flow?.cancelAuthenticationRequest() }
        onVisibleChanged: { input.text = ""; if (visible) { unfold.restart(); Qt.callLater(input.forceActiveFocus) } }
        Frame {
            id: box
            property real k: 1
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round((parent.height - full) / 2)
            readonly property int full: col.implicitHeight + 40
            width: 440; height: Math.round(46 + (full - 46) * k); clip: true
            color: Theme.panel
            NumberAnimation { id: unfold; target: box; property: "k"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
            ColumnLayout {
                id: col; x: 20; y: 20; width: parent.width - 40; spacing: 12; opacity: box.k
                RowLayout {
                    spacing: 10
                    Ic { text: "󰌾"; size: 22 }
                    T { Layout.fillWidth: true; text: "// cal autenticació"; color: Theme.muted; font.pixelSize: 11 }
                }
                T { Layout.fillWidth: true; text: win.flow?.message ?? ""; wrapMode: Text.WordWrap; font.pixelSize: 13 }
                T { Layout.fillWidth: true; text: win.flow?.actionId ?? ""; color: Theme.muted; font.pixelSize: 9 }
                T { text: "󰀄  " + (win.flow?.selectedIdentity?.displayName ?? ""); color: Theme.muted; font.pixelSize: 11 }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 40; radius: 20; color: "#8c000000"
                    border.width: 1; border.color: win.flow?.failed ? "#ff9db5" : input.activeFocus ? Theme.relief : Theme.line
                    T { x: 16; anchors.verticalCenter: parent.verticalCenter; visible: !input.text; color: Theme.muted; text: win.flow?.inputPrompt?.trim() || "contrasenya" }
                    TextInput {
                        id: input
                        anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16
                        verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true
                        echoMode: win.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        // la contrasenya no es pinta: hi van les formes de sota
                        readonly property bool secret: echoMode === TextInput.Password
                        color: secret ? "transparent" : Theme.text; font.family: Theme.sans; font.pixelSize: 14
                        cursorDelegate: Rectangle { width: 2; color: Theme.text; visible: input.activeFocus && !input.secret }
                        onAccepted: win.send()
                        Keys.onEscapePressed: win.cancel()
                    }
                    Formes {
                        visible: input.secret
                        x: 16; anchors.verticalCenter: parent.verticalCenter
                        count: input.text.length; size: 10; color: Theme.text
                    }
                }
                T {
                    Layout.fillWidth: true; wrapMode: Text.WordWrap; font.pixelSize: 11
                    visible: text !== ""
                    text: win.flow?.supplementaryMessage || (win.flow?.failed ? "contrasenya incorrecta, torna-ho a provar" : "")
                    color: (win.flow?.supplementaryIsError || win.flow?.failed) ? "#ff9db5" : Theme.muted
                }
                RowLayout {
                    spacing: 8
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰅖"; label: "cancel·la"; onClicked: win.cancel() }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰄬"; label: "autentica"; on: true; onClicked: win.send() }
                }
            }
        }
    }
}
