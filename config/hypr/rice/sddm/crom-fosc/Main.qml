import QtQuick
import QtQuick.Effects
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
    readonly property string mono: "GeistMono Nerd Font"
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

    // com T.qml de l'escriptori: Geist per al text, la mono per a les etiquetes "//" (les icones la demanen a part)
    component Label: Text { color: root.ink; font.family: text.startsWith("//") ? root.mono : root.sans; font.pixelSize: 18 * root.u; renderType: Text.NativeRendering; textFormat: Text.PlainText; elide: Text.ElideRight }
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
            Label { visible: flat.icon !== ""; text: flat.icon; font.family: root.mono; font.pixelSize: 21 * root.u; style: Text.Raised; styleColor: "#b3000000" }
            Label { visible: flat.label !== ""; text: flat.label; font.weight: Font.Bold; font.pixelSize: 15 * root.u; style: Text.Raised; styleColor: "#b3000000" } }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: flat.clicked() }
    }

    // rellotge i data
    // en Geist negreta, com l'hora de la barra (Bar.qml); SDDM no veu les fonts de l'usuari: la porta el tema (instalar.sh)
    FontLoader { id: geist; source: "Geist.ttf" }
    readonly property string sans: geist.status === FontLoader.Ready ? geist.name : root.mono
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 150 * root.u; text: Qt.formatTime(root.now, "HH:mm"); font.family: root.sans; font.pixelSize: 150 * root.u; font.weight: Font.Bold; style: Text.Raised; styleColor: "#80000000" }
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 360 * root.u; font.family: root.sans; font.pixelSize: 23 * root.u; font.weight: Font.Bold; style: Text.Raised; styleColor: "#bf000000"
        text: root.now.toLocaleDateString(Qt.locale("ca_ES"), "dddd, d MMMM") }

    // entrada: una targeta com els menús de l'escriptori (Frame.qml): vidre fosc, relleu blanc, filet interior i radi 18.
    // El vidre és el fons ja desenfocat (vidre.jpg, el prepara instalar.sh amb bin/fons-vidre): res es desenfoca en directe
    Item {
        id: card
        property real k: 0
        property real dx: 0
        readonly property real r: 18 * root.u
        width: Math.round(400 * root.u); height: Math.round(col.implicitHeight + 2 * pad)
        readonly property real pad: Math.round(18 * root.u)
        x: Math.round((root.width - width) / 2 + dx); y: Math.round(930 * root.u + (1 - k) * 18 * root.u); opacity: k
        NumberAnimation on k { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: card; property: "dx"; to: 18 * root.u; duration: 50 }
            NumberAnimation { target: card; property: "dx"; to: -15 * root.u; duration: 70 }
            NumberAnimation { target: card; property: "dx"; to: 8 * root.u; duration: 60 }
            NumberAnimation { target: card; property: "dx"; to: 0; duration: 60 }
        }

        // vidre: el tros del fons desenfocat que hi ha just a sota, retallat amb les cantonades rodones
        Item {
            id: glass
            anchors.fill: parent
            visible: vidre.status === Image.Ready
            layer.enabled: true
            layer.effect: MultiEffect { maskEnabled: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
            Image {
                id: vidre
                x: -card.x; y: -card.y; width: root.width; height: root.height
                source: config.vidre ? Qt.resolvedUrl(config.vidre) : ""
                fillMode: Image.PreserveAspectCrop; smooth: true
            }
        }
        Item {
            id: mask
            anchors.fill: parent; visible: false; layer.enabled: true
            Rectangle { anchors.fill: parent; radius: card.r; color: "black"; antialiasing: true }
        }
        Rectangle {
            anchors.fill: parent; radius: card.r; color: "#73000000"
            border.width: Math.max(1, 1.5 * root.u); border.color: root.failed ? "#ff9db5" : root.relief
            Behavior on border.color { ColorAnimation { duration: 160 } }
        }
        Rectangle {
            anchors.fill: parent; anchors.margins: 2.5 * root.u; radius: card.r - 2.5 * root.u
            color: "transparent"; border.width: 1; border.color: "#2effffff"
        }

        Column {
            id: col
            x: card.pad; y: card.pad; width: card.width - 2 * card.pad
            spacing: Math.round(14 * root.u)

            // qui entra: inicial, nom i la sessió; si hi ha més d'un usuari, un clic canvia
            Item {
                width: parent.width; height: Math.round(48 * root.u)
                Rectangle {
                    id: avatar
                    width: parent.height; height: width; radius: width / 2
                    color: root.deep; border.width: Math.max(1, 1.5 * root.u); border.color: root.accent
                    Text {
                        anchors.centerIn: parent
                        text: root.users.length ? root.users[root.userIndex].real.charAt(0).toUpperCase() : ""
                        color: root.ink; font.family: root.sans; font.weight: Font.Bold; font.pixelSize: 21 * root.u
                        renderType: Text.NativeRendering
                    }
                }
                Column {
                    anchors.left: avatar.right; anchors.leftMargin: Math.round(14 * root.u); anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter; spacing: Math.round(3 * root.u)
                    Label { width: parent.width; text: root.users.length ? root.users[root.userIndex].real : ""; font.family: root.sans; font.weight: Font.Bold; font.pixelSize: 17 * root.u }
                    Label { width: parent.width; text: "// " + (root.sessions.length ? root.sessions[root.sessionIndex] : "sessió"); color: root.muted; font.pixelSize: 11 * root.u }
                }
                MouseArea {
                    anchors.fill: parent; enabled: root.users.length > 1; cursorShape: Qt.PointingHandCursor
                    onClicked: { root.userIndex = (root.userIndex + 1) % root.users.length; pass.text = ""; root.failed = false; pass.forceActiveFocus() }
                }
            }

            // la casella: com els camps de cerca de l'escriptori (SField.qml)
            Rectangle {
                id: field
                width: parent.width; height: Math.round(50 * root.u); radius: 12 * root.u
                color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.07)
                border.width: 1; border.color: pass.activeFocus ? root.relief : Qt.rgba(1, 1, 1, 0.14)
                Behavior on border.color { ColorAnimation { duration: 160 } }
                Label {
                    id: lock
                    anchors.left: parent.left; anchors.leftMargin: Math.round(16 * root.u); anchors.verticalCenter: parent.verticalCenter
                    text: "󰌾"; font.family: root.mono; font.pixelSize: 18 * root.u; color: root.failed ? "#ff9db5" : root.muted
                }
                Label {
                    anchors.left: lock.right; anchors.leftMargin: Math.round(12 * root.u); anchors.verticalCenter: parent.verticalCenter
                    visible: !pass.text; color: root.muted; font.family: root.sans; font.pixelSize: 15 * root.u
                    text: root.busy ? "entrant…" : "contrasenya"
                }
                TextInput {
                    id: pass
                    anchors.left: lock.right; anchors.leftMargin: Math.round(12 * root.u); anchors.right: go.left; anchors.rightMargin: Math.round(10 * root.u)
                    anchors.top: parent.top; anchors.bottom: parent.bottom
                    verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true
                    // la contrasenya no es pinta: hi van les formes (Formes.qml), una per lletra
                    echoMode: TextInput.Password; color: "transparent"
                    font.family: root.sans; font.pixelSize: 14 * root.u
                    renderType: Text.NativeRendering
                    activeFocusOnTab: true
                    cursorDelegate: Item {}
                    onAccepted: root.enter()
                }
                Formes {
                    anchors.left: pass.left; anchors.verticalCenter: parent.verticalCenter
                    count: pass.text.length; size: 11 * root.u; color: root.ink
                }
                // entrar: s'encén en l'accent quan hi ha alguna cosa escrita
                Rectangle {
                    id: go
                    anchors.right: parent.right; anchors.rightMargin: Math.round(8 * root.u); anchors.verticalCenter: parent.verticalCenter
                    width: Math.round(34 * root.u); height: width; radius: width / 2
                    readonly property bool ready: pass.text.length > 0 && !root.busy
                    color: gm.pressed ? "#59ffffff" : ready ? root.accent : gm.containsMouse ? "#24ffffff" : "transparent"
                    border.width: 1; border.color: ready ? root.accent : gm.containsMouse ? root.relief : Qt.rgba(1, 1, 1, 0.14)
                    Behavior on color { ColorAnimation { duration: 160 } }
                    Label { anchors.centerIn: parent; text: root.busy ? "󰔟" : "󰁔"; font.family: root.mono; font.pixelSize: 18 * root.u; color: go.ready ? root.color : root.ink }
                    MouseArea { id: gm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.enter() }
                }
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.bottom; anchors.topMargin: 14 * root.u
            font.family: root.sans; font.weight: Font.Bold; font.pixelSize: 14 * root.u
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
