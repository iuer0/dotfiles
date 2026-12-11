import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Widgets
import QtQuick
// Pantalla de bloqueig (Super + L, hypridle): el mateix disseny que tenia hyprlock (hyprlock.conf), però la
// contrasenya es veu amb formes (Formes.qml). La comprova PAM amb la configuració de hyprlock.
// Si Quickshell no hi és, bin/bloqueja fa servir hyprlock. Si Quickshell petés amb la pantalla bloquejada, Hyprland
// la manté bloquejada (misc:allow_session_lock_restore deixa tornar a bloquejar des d'una consola amb hyprlock).
Scope {
    id: lk
    property bool locked: false
    property string text: ""        // el que s'ha escrit, compartit per totes les pantalles
    property bool failed: false
    property string message: ""
    property bool busy: pam.active
    function lock() { if (locked) return; text = ""; failed = false; message = ""; locked = true }
    function submit() {
        if (!text || pam.active) return
        failed = false; message = ""
        pam.start()
    }

    PamContext {
        id: pam
        config: "hyprlock"
        onResponseRequiredChanged: if (responseRequired) respond(lk.text)
        onPamMessage: if (messageIsError) lk.message = message
        onCompleted: result => {
            if (result === PamResult.Success) { lk.locked = false; lk.text = ""; return }
            lk.failed = true; lk.text = ""
            lk.message = result === PamResult.Failed ? "contrasenya incorrecta" : (lk.message || "no s'ha pogut comprovar")
        }
    }

    WlSessionLock {
        locked: lk.locked
        WlSessionLockSurface {
            id: surf
            color: "black"
            readonly property real h: height
            Image {
                anchors.fill: parent; fillMode: Image.PreserveAspectCrop
                source: "file://" + St.rice + "/wallpaper.png"; asynchronous: false; cache: false
            }
            Rectangle { anchors.fill: parent; color: "#29000000" }

            // hora i data, com la barra: Geist Bold blanca amb ombra
            Text {
                anchors.horizontalCenter: parent.horizontalCenter; y: surf.h / 2 - 490 - height / 2
                text: Qt.formatDateTime(St.now, "HH:mm"); color: "white"
                font.family: "Geist"; font.bold: true; font.pointSize: 142
                style: Text.Raised; styleColor: "#55000000"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter; y: surf.h / 2 - 330 - height / 2
                text: St.locale.toString(St.now, "dddd, d MMMM"); color: "white"
                font.family: "Geist"; font.bold: true; font.pointSize: 22
                style: Text.Raised; styleColor: "#bf000000"
            }

            // la targeta: vidre (el fons desenfocat), vora blanca doble, inicial, usuari i camp
            Item {
                id: card
                width: 400; height: 148
                anchors.horizontalCenter: parent.horizontalCenter; y: surf.h / 2 + 364 - height / 2
                transform: Translate { id: shake }
                ClippingRectangle {
                    anchors.fill: parent; radius: 18; color: "transparent"
                    Image {
                        visible: St.glassWall !== ""
                        x: -card.x; y: -card.y; width: surf.width; height: surf.height
                        source: St.glassWall; fillMode: Image.PreserveAspectCrop
                    }
                }
                Rectangle { anchors.fill: parent; radius: 18; color: "#73000000"; border.width: 2; border.color: "#d9ffffff" }
                Rectangle { anchors.fill: parent; anchors.margins: 3.5; radius: 15; color: "transparent"; border.width: 1; border.color: "#2effffff" }

                Rectangle {
                    id: avatar
                    width: 48; height: 48; radius: 24; x: 200 - 158 - 24; y: 74 - 32 - 24
                    color: "#1fffffff"; border.width: 2; border.color: "#d9ffffff"
                    Text {
                        anchors.centerIn: parent; color: "white"; font.family: "Geist"; font.bold: true; font.pointSize: 17
                        text: (Quickshell.env("USER") ?? "?").charAt(0).toUpperCase()
                    }
                }
                Column {
                    anchors.left: avatar.right; anchors.leftMargin: 14; anchors.verticalCenter: avatar.verticalCenter; spacing: 1
                    Text { text: Quickshell.env("USER") ?? ""; color: "white"; font.family: "Geist"; font.bold: true; font.pointSize: 14 }
                    Text { text: "// hyprland"; color: "#99ffffff"; font.family: "GeistMono Nerd Font"; font.pointSize: 9 }
                }

                // el camp de la contrasenya
                Rectangle {
                    id: field
                    width: 364; height: 50; radius: 12
                    anchors.horizontalCenter: parent.horizontalCenter; y: 74 + 31 - 25
                    color: "#12ffffff"; border.width: 1
                    border.color: lk.failed ? "#ff9db5" : "#24ffffff"
                    Behavior on border.color { ColorAnimation { duration: 160 } }
                    Text {
                        anchors.centerIn: parent; visible: !lk.text
                        color: lk.failed ? "#ff9db5" : "#99ffffff"; font.family: "Geist"; font.pointSize: 11
                        text: lk.busy ? "comprovant…" : lk.failed ? lk.message : "󰌾   contrasenya"
                    }
                    Formes {
                        anchors.centerIn: parent
                        count: lk.text.length; size: 12; color: "white"
                    }
                    TextInput {
                        id: input
                        anchors.fill: parent; opacity: 0      // només rep les tecles: el que s'escriu es veu amb les formes
                        focus: true; echoMode: TextInput.Password
                        enabled: !lk.busy
                        onTextEdited: { lk.text = text; if (text) lk.failed = false }
                        Connections { target: lk; function onTextChanged() { if (input.text !== lk.text) input.text = lk.text } }
                        onAccepted: lk.submit()
                        Keys.onEscapePressed: { lk.text = ""; text = "" }
                        Component.onCompleted: forceActiveFocus()
                    }
                }
            }
            // si falla, la targeta fa que no amb el cap
            SequentialAnimation {
                running: lk.failed
                NumberAnimation { target: shake; property: "x"; to: -10; duration: 50 }
                NumberAnimation { target: shake; property: "x"; to: 9; duration: 70 }
                NumberAnimation { target: shake; property: "x"; to: -6; duration: 70 }
                NumberAnimation { target: shake; property: "x"; to: 0; duration: 80; easing.type: Easing.OutCubic }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.BlankCursor; onClicked: input.forceActiveFocus() }
        }
    }
}
