import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
// full height panel on the right: one page with quick controls and system figures; typing searches applications
PanelWindow {
    id: c
    property var barWindow
    visible: St.open === "control"
    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; right: true }
    margins { top: 6; bottom: 8; right: 10 }
    implicitWidth: 440
    color: "transparent"
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property int btN: Bluetooth.devices.values.filter(d => d.connected).length
    readonly property real raw: UPower.displayDevice?.percentage ?? 0
    readonly property int battery: Math.round(raw <= 1 ? raw * 100 : raw)
    function later(cmd) { St.open = ""; St.run("sleep 0.4; " + cmd) }
    onVisibleChanged: if (visible) { slide.restart(); Qt.callLater(finder.reset) }
    property bool settled: false   // el focus es captura quan la finestra ja és a la pantalla; si no, es tanca sola
    Timer { running: c.backingWindowVisible; interval: 250; onTriggered: c.settled = true; onRunningChanged: if (!running) c.settled = false }
    HyprlandFocusGrab { windows: c.barWindow ? [c, c.barWindow] : [c]; active: c.visible && c.settled; onCleared: if (St.open === "control") St.open = "" }
    NumberAnimation { id: slide; target: box; property: "k"; from: 0; to: 1; duration: 280; easing.type: Easing.OutCubic }
    Frame {
        id: box
        property real k: 1
        x: Math.round((1 - k) * parent.width); width: parent.width; height: parent.height; radius: 26
        Keys.onEscapePressed: St.open = ""
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 16; spacing: 12
            RowLayout {
                spacing: 10
                T { text: Qt.formatDateTime(St.now, "HH:mm"); font.pixelSize: 30; font.bold: true }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 1
                    T { Layout.fillWidth: true; text: St.locale.toString(St.now, "dddd, d MMMM"); font.pixelSize: 11 }
                    T { text: "bat " + c.battery + "%"; color: Theme.muted; font.pixelSize: 10 }
                }
                Btn { icon: St.dnd ? "󰂛" : "󰂚"; framed: true; onClicked: { St.open = ""; St.run("swaync-client -t -sw") } }
                Btn { icon: "󰒓"; framed: true; onClicked: { St.open = ""; Aj.open = true } }
                Btn { icon: "󰏫"; framed: true; onClicked: St.open = "settings" }
                Btn { icon: "󰐥"; framed: true; onClicked: St.open = "power" }
                Btn { icon: "󰅖"; framed: true; onClicked: St.open = "" }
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
                Media {}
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
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰆞"; onClicked: c.later("hyprshot -m region -o \"$HOME/Imatges/Captures\"") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰈊"; onClicked: c.later("hyprpicker -a") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰅎"; onClicked: c.later("cliphist list | rofi -theme '" + St.rice + "/rofi.rasi' -dmenu -p Porta-retalls | cliphist decode | wl-copy") }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰏘"; onClicked: St.open = "walls" }
                    Btn { Layout.fillWidth: true; framed: true; implicitHeight: 34; icon: "󰌾"; onClicked: { St.open = ""; St.run("loginctl lock-session") } }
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
