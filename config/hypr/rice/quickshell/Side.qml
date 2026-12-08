import Quickshell
import Quickshell.Wayland
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
// full height panel on the right: one page with quick controls and system figures; typing searches applications.
// No es tanca clicant a fora. S'obre des de la pestanya de la barra: un rectangle que neix amb la seva amplada i es desplega cap avall i cap a l'esquerra.
PanelWindow {
    id: c
    // sempre muntada (crear i destruir la finestra a cada cop és el que feia anar a salts); plegada, és buida i no agafa el ratolí
    visible: true
    readonly property bool shown: St.side || k > 0
    mask: shown ? null : nothing
    Region { id: nothing }
    WlrLayershell.namespace: "qs-side"
    WlrLayershell.layer: WlrLayer.Overlay
    // sota demanda: agafa el teclat en obrir-se, però es pot continuar treballant a les finestres
    // mentre és obert el teclat és del panell, encara que el ratolí sigui fora (Esc o Super+Tab el tanquen)
    WlrLayershell.keyboardFocus: St.side && !St.selecting ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None      // en triar una regió de captura, el teclat és per a slurp
    anchors { top: true; bottom: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    margins { top: St.gridHead; bottom: St.gridSide; right: St.gridSide }
    implicitWidth: St.panelW
    color: "transparent"
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property int btN: Bluetooth.devices.values.filter(d => d.connected).length
    readonly property real raw: UPower.displayDevice?.percentage ?? 0
    readonly property int battery: Math.round(raw <= 1 ? raw * 100 : raw)
    function later(cmd) { St.side = false; St.run("sleep 0.8; " + cmd) }
    Connections { target: St; function onSideOpenChanged() { if (St.sideOpen) finder.reset(); else media.open = false } }
    // la capa de la màscara només existeix mentre es mou (i uns instants després), així no es crea i destrueix a cada cop
    property bool moving: false
    Timer { id: settle; interval: 700; onTriggered: c.moving = false }
    // 0 enrotllat, 1 obert del tot
    property real k: St.side ? 1 : 0
    onKChanged: { St.sideK = k; moving = true; settle.restart() }
    Behavior on k { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
    // el forat visible: neix a sota de la pestanya (amb la seva amplada) i creix fins al panell sencer
    readonly property real revW: St.sessionW + (width - St.sessionW) * Math.min(1, k * 1.25)
    readonly property real revH: Math.max(12, height * Math.max(0, (k - 0.05) / 0.95))
    // la fletxa de la pestanya, mentre encara es veu com a tal
    // només mentre el panell es mou: plegat, la pestanya (i la fletxa) són a l'escriptori, sota les finestres
    Ic { z: 2; visible: opacity > 0 && c.shown && !St.ccOpen; opacity: Math.max(0, 1 - k * 6); anchors.right: parent.right; anchors.rightMargin: (c.revW - width) / 2; y: 6 - height / 2; text: "󰅀"; size: 12 }
    Frame {
        id: box
        // el marc creix i retalla (sense capes ni ombrejadors); el contingut té mida fixa, així no es torna a maquetar
        anchors.top: parent.top; anchors.right: parent.right; width: c.revW; height: c.revH; radius: Theme.r; clip: true; visible: c.shown
        ColumnLayout {
            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 16; width: c.width - 32; height: c.height - 32; spacing: 12
            RowLayout {
                spacing: 10
                T { text: Qt.formatDateTime(St.now, "HH:mm"); font.pixelSize: 30; font.bold: true }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 1
                    T { Layout.fillWidth: true; text: St.locale.toString(St.now, "dddd, d MMMM"); font.pixelSize: 11 }
                    T { text: "bat " + c.battery + "%"; color: Theme.muted; font.pixelSize: 10 }
                }
                Btn { icon: St.dnd ? "󰂛" : "󰂚"; framed: true; onClicked: { St.side = false; St.run("swaync-client -t -sw") } }
                Btn { icon: "󰒓"; framed: true; onClicked: { St.side = false; Aj.open = true } }
                Btn { icon: "󰏫"; framed: true; onClicked: St.open = "settings" }
                Btn { icon: "󰐥"; framed: true; onClicked: St.open = "power" }
                Btn { icon: "󰅖"; framed: true; onClicked: St.side = false }
            }
            // search field; the list takes the page over while searching
            Apps { id: finder; Layout.fillWidth: true; Layout.fillHeight: searching }

            // quick controls and system figures, in one page
            ColumnLayout {
                visible: !finder.searching; Layout.fillWidth: true; spacing: 9
                GridLayout {
                    columns: 2; columnSpacing: 8; rowSpacing: 8; Layout.fillWidth: true
                    Tile { implicitHeight: 50; icon: St.wifiOn ? "󰖩" : "󰖪"; title: "Wi-Fi"; sub: St.wifiOn ? St.net : "apagat"; on: St.wifiOn; onClicked: St.toggleWifi() }
                    Tile { implicitHeight: 50; icon: c.bt?.enabled ? "󰂯" : "󰂲"; title: "Bluetooth"; sub: !c.bt?.enabled ? "apagat" : c.btN ? c.btN + " connectats" : "actiu"; on: c.bt?.enabled ?? false; onClicked: if (c.bt) c.bt.enabled = !c.bt.enabled }
                    Tile { implicitHeight: 50; icon: St.dnd ? "󰂛" : "󰂚"; title: "No molestar"; sub: St.dnd ? "activat" : "desactivat"; on: St.dnd; onClicked: St.toggleDnd() }
                    Tile { implicitHeight: 50; icon: "󰖔"; title: "Llum nocturna"; sub: St.night ? Aj.cfg.nightTemp + " K" : "desactivada"; on: St.night; onClicked: St.toggleNight() }
                    Tile { implicitHeight: 50; icon: "󰅶"; title: "Cafeïna"; sub: St.caffeine ? "no s'adorm" : "desactivada"; on: St.caffeine; onClicked: St.caffeine = !St.caffeine }
                    Tile { implicitHeight: 50; icon: St.micMuted ? "󰍭" : "󰍬"; title: "Micròfon"; sub: St.micMuted ? "silenciat" : "actiu"; on: !St.micMuted; onClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
                }
                Fader { icon: St.muted ? "󰖁" : "󰕾"; value: St.volume / 100; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v } onIconClicked: if (St.sink?.audio) St.sink.audio.muted = !St.muted }
                Fader { icon: "󰃟"; value: St.bright / 100; onMoved: v => St.setBright(v) }
                Fader { icon: St.micMuted ? "󰍭" : "󰍬"; value: St.source?.audio?.volume ?? 0; onMoved: v => { if (St.source?.audio) St.source.audio.volume = v } onIconClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
                Media { id: media; canOpen: true }
                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    Repeater {
                        model: 3
                        Rectangle {
                            required property int index
                            Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 124; radius: Theme.r; color: Theme.card; border.width: 1; border.color: Theme.line
                            Ring { anchors.centerIn: parent; width: 108; height: 108; label: ["CPU", "GPU AMD", "NVIDIA"][index]; value: [St.cpu, St.gpu, St.nv][index]; sub: index === 2 ? St.nvSub : (index ? St.gpuTemp : St.cpuTemp) + " °C" }
                        }
                    }
                }
                GridLayout {
                    columns: 3; columnSpacing: 8; Layout.fillWidth: true
                    Tile { implicitHeight: 50; icon: "󰍛"; title: St.mem + "%"; sub: "RAM " + St.memUsed.toFixed(1) + " GB" }
                    Tile { implicitHeight: 50; icon: "󰋊"; title: St.disk + "%"; sub: "disc /" }
                    Tile { implicitHeight: 50; icon: "󰈀"; title: St.ping; sub: "ping router" }
                }
                GridLayout {
                    columns: 3; columnSpacing: 8; Layout.fillWidth: true
                    Tile { implicitHeight: 50; icon: "󰇚"; title: St.down; sub: "baixada" }
                    Tile { implicitHeight: 50; icon: "󰕒"; title: St.up; sub: "pujada" }
                    Tile { implicitHeight: 50; icon: "󰅐"; title: St.uptime; sub: "engegat" }
                }
                T { text: "perfil d'energia"; color: Theme.muted; font.pixelSize: 11 }
                RowLayout {
                    spacing: 8
                    Tile { icon: "󰌪"; title: "Estalvi"; on: PowerProfiles.profile === PowerProfile.PowerSaver; onClicked: PowerProfiles.profile = PowerProfile.PowerSaver }
                    Tile { icon: "󰗑"; title: "Equilibri"; on: PowerProfiles.profile === PowerProfile.Balanced; onClicked: PowerProfiles.profile = PowerProfile.Balanced }
                    Tile { icon: "󱓞"; title: "Potència"; visible: PowerProfiles.hasPerformanceProfile; on: PowerProfiles.profile === PowerProfile.Performance; onClicked: PowerProfiles.profile = PowerProfile.Performance }
                }
                RowLayout {
                    spacing: 6
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰆞"; onClicked: c.later("'" + St.rice + "/bin/captura' editar") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰈊"; onClicked: c.later("hyprpicker -a") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰅎"; onClicked: c.later("qs -p '" + St.rice + "/quickshell' ipc call ui toggle clip") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰏘"; onClicked: St.open = "walls" }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰌾"; onClicked: { St.side = false; St.run("loginctl lock-session") } }
                }
                T { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; color: Theme.muted; font.pixelSize: 9; text: "captura · color · porta-retalls · fons · bloqueja" }
                RowLayout {
                    spacing: 8
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰕾"; label: "so"; onClicked: Aj.show("sound") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰖩"; label: "xarxa"; onClicked: Aj.show("net") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰂯"; label: "dispositius"; onClicked: Aj.show("bt") }
                }
            }

            Notis { visible: !finder.searching; Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 0 }
        }
    }
}
