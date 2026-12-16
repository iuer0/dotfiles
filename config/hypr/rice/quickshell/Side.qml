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
    // només agafa el ratolí on hi ha el panell: si s'encongeix (pàgina curta), a sota s'hi pot continuar clicant
    mask: shown ? area : nothing
    Region { id: nothing }
    Region { id: area; item: box }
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
    Connections { target: St; function onSideOpenChanged() { if (St.sideOpen) { finder.reset(); if (St.page === "clip") pClip.focusField() } } }
    // la capa de la màscara només existeix mentre es mou (i uns instants després), així no es crea i destrueix a cada cop
    property bool moving: false
    Timer { id: settle; interval: 700; onTriggered: c.moving = false }
    // 0 enrotllat, 1 obert del tot
    property real k: St.side ? 1 : 0
    onKChanged: {
        St.sideK = k; moving = true; settle.restart()
        // la pàgina, la música desplegada i la cerca s'esborren quan el panell ja és plegat del tot, no a mig gest
        // (si la cerca quedés escrita, en tornar-lo a obrir es desplegaria amb la llista d'aplicacions)
        if (k === 0 && !St.side) { media.open = false; St.page = ""; finder.reset() }
    }
    Behavior on k { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
    // el forat visible: neix a sota de la pestanya (amb la seva amplada) i creix fins al panell sencer
    readonly property real revW: St.sessionW + (width - St.sessionW) * Math.min(1, k * 1.25)
    readonly property real revH: Math.max(12, fullH * Math.max(0, (k - 0.05) / 0.95))
    // amb una pàgina oberta (música, temps…), el panell només és tan alt com el seu contingut
    readonly property var pageItem: [notis, pMusic, pCal, pWeather, pSound, pNet, pBt, pBat, pClip].find(p => p.name === St.page) ?? null
    // on començarà la pàgina un cop amagats els controls (capçalera, cercador i la pàgina), no on és a mig moviment:
    // així l'alçada final se sap des del primer moment i el panell no creix per tornar-se a encongir
    readonly property real pageTop: headRow.height + 12 + finder.height + 12
    readonly property real wantH: pageItem ? Math.min(height, 16 + pageTop + pageItem.naturalH + 16) : height
    property real fullH: wantH
    // només s'anima amb el panell ja obert (canviar de pàgina); en desplegar-se o plegar-se, ja té la mida bona
    Behavior on fullH { enabled: St.sideOpen; NumberAnimation { duration: 340; easing.type: Easing.InOutCubic } }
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
                id: headRow
                spacing: 10
                // l'hora i la data: un clic obre el calendari (com a pàgina del panell)
                Item {
                    Layout.fillWidth: true; implicitHeight: hora.implicitHeight; implicitWidth: hora.implicitWidth
                    RowLayout {
                        id: hora; anchors.fill: parent; spacing: 10
                        T { text: Qt.formatDateTime(St.now, "HH:mm"); font.pixelSize: 30; font.bold: true; color: clock.containsMouse ? Theme.hot : Theme.text
                            Behavior on color { ColorAnimation { duration: 140 } } }
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 1
                            T { Layout.fillWidth: true; text: St.locale.toString(St.now, "dddd, d MMMM"); font.pixelSize: 11 }
                            T { text: "bat " + c.battery + "%"; color: Theme.muted; font.pixelSize: 10 }
                        }
                    }
                    MouseArea { id: clock; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onContainsMouseChanged: if (containsMouse) St.sound("sobre")
                        onClicked: St.page = St.page === "calendar" ? "" : "calendar" }
                }
                Btn { icon: St.dnd ? "󰂛" : "󰂚"; framed: true; on: St.page === "notis"; onClicked: St.page = St.page === "notis" ? "" : "notis" }      // les notificacions a tot el panell, sense tancar-lo
                Btn { icon: "󰒓"; framed: true; onClicked: { St.side = false; Aj.open = true } }
                Btn { icon: "󰏫"; framed: true; onClicked: St.open = "settings" }
                Btn { icon: "󰐥"; framed: true; onClicked: St.open = "power" }
                Btn { icon: "󰅖"; framed: true; onClicked: St.side = false }
            }
            // search field; the list takes the page over while searching
            Apps { id: finder; Layout.fillWidth: true; Layout.fillHeight: searching }

            // quick controls and system figures, in one page
            // amb les notificacions a tot el panell, aquesta part puja i s'esvaeix mentre la llista creix
            Item {
                id: ctlBox
                property real f: St.page !== "" || finder.searching ? 1 : 0      // en cercar, el mateix gest que en obrir una pàgina
                // en cercar va més de pressa: els controls marxen abans que surti la llista, sense veure's una cosa sobre l'altra
                Behavior on f { enabled: St.sideOpen; NumberAnimation { duration: finder.searching ? 200 : 340; easing.type: finder.searching ? Easing.OutCubic : Easing.InOutCubic } }
                visible: f < 1; Layout.fillWidth: true; clip: true
                Layout.preferredHeight: ctl.implicitHeight * (1 - f)
            ColumnLayout {
                id: ctl
                width: parent.width; y: Math.round(-ctl.implicitHeight * 0.25 * ctlBox.f); opacity: 1 - ctlBox.f * (finder.searching ? 3 : 1.4); spacing: 9      // y enter: el text no es difumina
                GridLayout {
                    columns: 2; columnSpacing: 8; rowSpacing: 8; Layout.fillWidth: true
                    Tile { implicitHeight: 50; more: "net"; icon: St.wifiOn ? "󰖩" : "󰖪"; title: "Wi-Fi"; sub: St.wifiOn ? St.net : "apagat"; on: St.wifiOn; onClicked: St.toggleWifi() }
                    Tile { implicitHeight: 50; more: "bt"; icon: c.bt?.enabled ? "󰂯" : "󰂲"; title: "Bluetooth"; sub: !c.bt?.enabled ? "apagat" : c.btN ? c.btN + " connectats" : "actiu"; on: c.bt?.enabled ?? false; onClicked: if (c.bt) c.bt.enabled = !c.bt.enabled }
                    Tile { implicitHeight: 50; icon: St.dnd ? "󰂛" : "󰂚"; title: "No molestar"; sub: St.dnd ? "activat" : "desactivat"; on: St.dnd; onClicked: St.toggleDnd() }
                    Tile { implicitHeight: 50; icon: "󰖔"; title: "Llum nocturna"; sub: St.night ? Aj.cfg.nightTemp + " K" : "desactivada"; on: St.night; onClicked: St.toggleNight() }
                    Tile { implicitHeight: 50; icon: "󰅶"; title: "Cafeïna"; sub: St.caffeine ? "no s'adorm" : "desactivada"; on: St.caffeine; onClicked: St.caffeine = !St.caffeine }
                    Tile { implicitHeight: 50; more: "sound"; icon: St.micMuted ? "󰍭" : "󰍬"; title: "Micròfon"; sub: St.micMuted ? "silenciat" : "actiu"; on: !St.micMuted; onClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
                }
                RowLayout { Layout.fillWidth: true; spacing: 6
                    Fader { Layout.fillWidth: true; icon: St.muted ? "󰖁" : "󰕾"; value: St.volume / 100; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v } onIconClicked: if (St.sink?.audio) St.sink.audio.muted = !St.muted }
                    Btn { framed: true; implicitHeight: 34; implicitWidth: 34; icon: "󰅂"; onClicked: St.page = "sound" } }
                RowLayout { Layout.fillWidth: true; spacing: 6
                    Fader { Layout.fillWidth: true; icon: "󰃟"; value: St.bright / 100; onMoved: v => St.setBright(v) }
                    Btn { framed: true; implicitHeight: 34; implicitWidth: 34; icon: "󰅂"; onClicked: St.page = "battery" } }      // la lluentor és a la pàgina d'energia
                RowLayout { Layout.fillWidth: true; spacing: 6
                    Fader { Layout.fillWidth: true; icon: St.micMuted ? "󰍭" : "󰍬"; value: St.source?.audio?.volume ?? 0; onMoved: v => { if (St.source?.audio) St.source.audio.volume = v } onIconClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
                    Btn { framed: true; implicitHeight: 34; implicitWidth: 34; icon: "󰅂"; onClicked: St.page = "sound" } }
                Media { id: media; canOpen: true; more: "music" }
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
                    Btn { framed: true; implicitHeight: 48; implicitWidth: 34; icon: "󰅂"; onClicked: St.page = "battery" }
                }
                RowLayout {
                    spacing: 6
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰆞"; onClicked: c.later("'" + St.rice + "/bin/captura' editar") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰈊"; onClicked: c.later("hyprpicker -a") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰅎"; onClicked: St.page = "clip" }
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
            }

            Notis { id: notis; visible: !finder.searching && (St.page === "" || St.page === "notis"); Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 0 }
            // els menús del sistema, com a pàgines del panell (només se'n veu una, a tota l'alçada)
            MusicPage { id: pMusic; Layout.fillWidth: true; Layout.fillHeight: true }
            CalendarPage { id: pCal; Layout.fillWidth: true; Layout.fillHeight: true }
            WeatherPage { id: pWeather; Layout.fillWidth: true; Layout.fillHeight: true }
            SoundMenu { id: pSound; Layout.fillWidth: true; Layout.fillHeight: true }
            NetMenu { id: pNet; Layout.fillWidth: true; Layout.fillHeight: true }
            BtMenu { id: pBt; Layout.fillWidth: true; Layout.fillHeight: true }
            BatteryMenu { id: pBat; Layout.fillWidth: true; Layout.fillHeight: true }
            ClipPage { id: pClip; Layout.fillWidth: true; Layout.fillHeight: true }
        }
    }
}
