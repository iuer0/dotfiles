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

    Image { anchors.fill: parent; source: config.background ? Qt.resolvedUrl(config.background) : ""; fillMode: Image.PreserveAspectCrop; smooth: true; mipmap: true }
    // el mateix enfosquiment que la pantalla de bloqueig
    Rectangle { anchors.fill: parent; color: "#29000000" }

    component Label: Text { color: root.ink; font.family: root.mono; font.pixelSize: 18 * root.u; renderType: Text.NativeRendering; textFormat: Text.PlainText; elide: Text.ElideRight }
    // botó sense marc: només es dibuixa el relleu quan hi ets a sobre
    component Flat: Rectangle {
        id: flat
        property string icon: ""
        property string label: ""
        signal clicked()
        height: 44 * root.u; width: Math.max(height, row.implicitWidth + 28 * root.u); radius: height / 2
        color: m.pressed ? "#59ffffff" : m.containsMouse || activeFocus ? "#8c000000" : "transparent"
        border.width: Math.max(1, 2 * root.u); border.color: m.containsMouse || activeFocus ? root.relief : "transparent"
        activeFocusOnTab: true
        Keys.onReturnPressed: flat.clicked()
        Keys.onSpacePressed: flat.clicked()
        Behavior on color { ColorAnimation { duration: 140 } }
        Row { id: row; anchors.centerIn: parent; spacing: 9 * root.u
            Label { visible: flat.icon !== ""; text: flat.icon; font.pixelSize: 21 * root.u; style: Text.Raised; styleColor: "#b3000000" }
            Label { visible: flat.label !== ""; text: flat.label; font.pixelSize: 16 * root.u; style: Text.Raised; styleColor: "#b3000000" } }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: flat.clicked() }
    }

    // rellotge i data
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 150 * root.u; text: Qt.formatTime(root.now, "HH:mm"); font.pixelSize: 150 * root.u; font.weight: Font.Light; style: Text.Raised; styleColor: "#80000000" }
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 360 * root.u; font.pixelSize: 23 * root.u; style: Text.Raised; styleColor: "#bf000000"
        text: root.now.toLocaleDateString(Qt.locale("ca_ES"), "dddd, d MMMM") }

    // entrada: l'usuari i la contrasenya, res més
    Item {
        id: box
        property real k: 0
        property real dx: 0
        width: 340 * root.u; height: 52 * root.u
        x: (root.width - width) / 2 + dx; y: 1046 * root.u + (1 - k) * 18 * root.u; opacity: k
        NumberAnimation on k { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: box; property: "dx"; to: 18 * root.u; duration: 50 }
            NumberAnimation { target: box; property: "dx"; to: -15 * root.u; duration: 70 }
            NumberAnimation { target: box; property: "dx"; to: 8 * root.u; duration: 60 }
            NumberAnimation { target: box; property: "dx"; to: 0; duration: 60 }
        }
        Flat {
            anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.top; anchors.bottomMargin: 10 * root.u
            label: root.users.length ? root.users[root.userIndex].real : ""
            enabled: root.users.length > 1
            onClicked: { root.userIndex = (root.userIndex + 1) % root.users.length; pass.text = ""; root.failed = false; pass.forceActiveFocus() }
        }
        Rectangle {
            anchors.fill: parent; radius: height / 2; color: "#8c000000"
            border.width: Math.max(1, 2 * root.u); border.color: root.failed ? "#ff9db5" : root.relief
            Label { anchors.centerIn: parent; visible: !pass.text; opacity: 0.7; font.pixelSize: 16 * root.u; text: root.busy ? "entrant…" : "contrasenya" }
            TextInput {
                id: pass
                anchors.fill: parent; anchors.leftMargin: 26 * root.u; anchors.rightMargin: 26 * root.u
                verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignHCenter; clip: true; focus: true
                echoMode: TextInput.Password; passwordCharacter: "●"; color: root.ink; font.family: root.mono; font.pixelSize: 15 * root.u; font.letterSpacing: 4 * root.u
                activeFocusOnTab: true
                cursorDelegate: Rectangle { width: Math.max(1, 2 * root.u); color: root.ink; visible: pass.activeFocus && pass.text.length > 0 }
                onAccepted: root.enter()
            }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.bottom; anchors.topMargin: 14 * root.u; font.pixelSize: 15 * root.u
            style: Text.Raised; styleColor: "#bf000000"; color: root.failed ? "#ff9db5" : root.ink
            text: root.failed ? "contrasenya incorrecta" : keyboard.capsLock ? "󰪛  Bloq Maj activat" : ""
        }
    }

    // sessió a l'esquerra; teclat i energia a la dreta, només icones
    Flat {
        anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 28 * root.u
        icon: "󰍹"; label: root.sessions.length ? root.sessions[root.sessionIndex] : ""
        onClicked: { if (root.sessions.length) root.sessionIndex = (root.sessionIndex + 1) % root.sessions.length }
    }
    Row {
        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 28 * root.u; spacing: 6 * root.u
        Flat { visible: keyboard.layouts.length > 0; label: keyboard.layouts.length > 0 ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
            onClicked: keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length }
        Flat { icon: "󰤄"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Flat { icon: "󰜉"; visible: sddm.canReboot; onClicked: sddm.reboot() }
        Flat { icon: "󰐥"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }
    Component.onCompleted: pass.forceActiveFocus()
}
