import QtQuick
import SddmComponents 2.0

// Pantalla d'inici "crom fosc". Els colors i el fons els prepara ../instalar.sh a partir de la paleta posada.
Rectangle {
    id: root
    width: 1920; height: 1200
    color: String(config.fons || "#100c0a")
    readonly property color accent: String(config.accent || "#f2a66b")
    readonly property color deep: String(config.fosc || "#8c4a26")
    readonly property color ink: String(config.text || "#f8e9dc")
    readonly property color muted: String(config.apagat || "#d6bba7")
    readonly property color relief: "#d9ffffff"
    readonly property string mono: "JetBrainsMono Nerd Font"
    // tot es dibuixa sobre una alçada de 1280: el greeter no aplica l'escala de la pantalla
    readonly property real u: height / 1280

    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property var users: []
    property var sessions: []
    property bool failed: false
    property bool busy: false
    property date now: new Date()
    function enter() {
        if (!users.length || busy) return
        busy = true; failed = false
        sddm.login(users[userIndex].name, pass.text, sessionIndex)
    }
    Connections {
        target: sddm
        function onLoginFailed() { root.busy = false; root.failed = true; pass.text = ""; pass.forceActiveFocus(); shake.restart() }
        function onLoginSucceeded() { root.busy = false }
    }
    Repeater { model: userModel
        Item { Component.onCompleted: { const l = root.users.slice(); l[index] = { name: model.name, real: model.realName || model.name }; root.users = l } } }
    Repeater { model: sessionModel
        Item { Component.onCompleted: { const l = root.sessions.slice(); l[index] = model.name; root.sessions = l } } }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Image { anchors.fill: parent; source: config.background ? Qt.resolvedUrl(config.background) : ""; fillMode: Image.PreserveAspectCrop; smooth: true }
    Rectangle { anchors.fill: parent; color: "#59000000" }

    // el vidre de tots els menús
    component Glass: Rectangle {
        radius: 36 * root.u; color: "#8c000000"; border.width: Math.max(1, 2 * root.u); border.color: root.relief
        Rectangle { anchors.fill: parent; anchors.margins: 4 * root.u; radius: Math.max(0, parent.radius - 4 * root.u); color: "transparent"; border.width: 1; border.color: "#2effffff" }
    }
    component Label: Text { color: root.ink; font.family: root.mono; font.pixelSize: 18 * root.u; renderType: Text.NativeRendering; textFormat: Text.PlainText; elide: Text.ElideRight }
    component Pill: Rectangle {
        id: pill
        property string icon: ""
        property string label: ""
        property bool strong: false
        signal clicked()
        height: 48 * root.u; width: Math.max(height, row.implicitWidth + 34 * root.u); radius: height / 2
        color: m.pressed ? "#55ffffff" : strong ? Qt.alpha(root.deep, 0.75) : m.containsMouse || activeFocus ? "#24ffffff" : "#12ffffff"
        border.width: 1; border.color: m.containsMouse || activeFocus ? root.relief : strong ? root.accent : "#40ffffff"
        activeFocusOnTab: true
        Keys.onReturnPressed: pill.clicked()
        Keys.onSpacePressed: pill.clicked()
        Behavior on color { ColorAnimation { duration: 140 } }
        Row { id: row; anchors.centerIn: parent; spacing: 9 * root.u
            Label { visible: pill.icon !== ""; text: pill.icon; font.pixelSize: 21 * root.u }
            Label { visible: pill.label !== ""; text: pill.label } }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pill.clicked() }
    }

    // rellotge
    Column {
        anchors.horizontalCenter: parent.horizontalCenter; y: 130 * root.u; spacing: 2 * root.u
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(root.now, "HH:mm"); font.pixelSize: 168 * root.u; font.weight: Font.ExtraBold }
        Label { anchors.horizontalCenter: parent.horizontalCenter; color: root.muted; font.pixelSize: 21 * root.u
            text: "// " + (sddm.hostName || "inici") + " · " + root.now.toLocaleDateString(Qt.locale("ca_ES"), "dddd, d MMMM") }
    }

    // entrada
    Glass {
        id: box
        property real k: 0
        anchors.horizontalCenter: parent.horizontalCenter; anchors.horizontalCenterOffset: dx
        property real dx: 0
        y: 520 * root.u + (1 - k) * 30 * root.u; opacity: k
        width: 600 * root.u; height: form.implicitHeight + 68 * root.u
        NumberAnimation on k { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: box; property: "dx"; to: 18 * root.u; duration: 50 }
            NumberAnimation { target: box; property: "dx"; to: -15 * root.u; duration: 70 }
            NumberAnimation { target: box; property: "dx"; to: 8 * root.u; duration: 60 }
            NumberAnimation { target: box; property: "dx"; to: 0; duration: 60 }
        }
        Column {
            id: form
            x: 34 * root.u; y: 34 * root.u; width: parent.width - 68 * root.u; spacing: 18 * root.u
            Label { text: "// inicia la sessió"; color: root.muted; font.pixelSize: 15 * root.u }
            Pill {
                anchors.horizontalCenter: parent.horizontalCenter
                icon: "󰀄"; label: root.users.length ? root.users[root.userIndex].real : ""
                onClicked: { if (root.users.length > 1) { root.userIndex = (root.userIndex + 1) % root.users.length; pass.text = ""; root.failed = false } }
            }
            Rectangle {
                width: parent.width; height: 64 * root.u; radius: height / 2; color: "#8c000000"
                border.width: 1; border.color: root.failed ? "#ff9db5" : pass.activeFocus ? root.relief : "#40ffffff"
                Label { anchors.centerIn: parent; visible: !pass.text; color: root.muted; text: "[ contrasenya ]" }
                TextInput {
                    id: pass
                    anchors.fill: parent; anchors.leftMargin: 26 * root.u; anchors.rightMargin: 70 * root.u
                    verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignHCenter; clip: true; focus: true
                    echoMode: TextInput.Password; passwordCharacter: "●"; color: root.ink; font.family: root.mono; font.pixelSize: 20 * root.u
                    activeFocusOnTab: true
                    cursorDelegate: Rectangle { width: Math.max(1, 2 * root.u); color: root.ink; visible: pass.activeFocus && pass.text.length > 0 }
                    onAccepted: root.enter()
                }
                Pill { anchors.right: parent.right; anchors.rightMargin: 8 * root.u; anchors.verticalCenter: parent.verticalCenter; strong: true; icon: root.busy ? "󰔟" : "󰁔"; onClicked: root.enter() }
            }
            Label {
                width: parent.width; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 15 * root.u
                color: root.failed ? "#ff9db5" : root.muted
                text: root.failed ? "contrasenya incorrecta, torna-ho a provar" : keyboard.capsLock ? "󰪛  Bloq Maj activat" : root.busy ? "entrant…" : "Retorn per entrar"
            }
            Rectangle { width: parent.width; height: 1; color: "#30ffffff" }
            Pill {
                anchors.horizontalCenter: parent.horizontalCenter
                icon: "󰍹"; label: root.sessions.length ? root.sessions[root.sessionIndex] : ""
                onClicked: { if (root.sessions.length) root.sessionIndex = (root.sessionIndex + 1) % root.sessions.length }
            }
        }
    }

    // energia i teclat
    Glass {
        visible: power.implicitWidth > 0
        anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 56 * root.u
        width: power.implicitWidth + 28 * root.u; height: 76 * root.u; radius: height / 2
        Row {
            id: power; anchors.centerIn: parent; spacing: 10 * root.u
            Pill { icon: "󰌌"; visible: keyboard.layouts.length > 0; label: keyboard.layouts.length > 0 ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
                onClicked: keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length }
            Pill { icon: "󰤄"; label: "suspèn"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
            Pill { icon: "󰜉"; label: "reinicia"; visible: sddm.canReboot; onClicked: sddm.reboot() }
            Pill { icon: "󰐥"; label: "apaga"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
        }
    }
    Component.onCompleted: pass.forceActiveFocus()
}
