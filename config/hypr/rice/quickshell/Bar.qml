import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
PanelWindow {
    id: bar
    WlrLayershell.namespace: "qs-bar"
    anchors { top: true; left: true; right: true }
    margins { top: 8; left: St.gridSide; right: St.gridSide }      // alineada amb els ginys i el panell
    readonly property bool vectorText: true      // lletra dibuixada com a corbes: nítida amb l'escala 1,25
    implicitHeight: 40
    color: "transparent"

    Component.onCompleted: Hyprland.refreshToplevels()
    function appIcon(id) {
        const k = id.toLowerCase()
        const known = k.includes("claude") ? "claude-desktop" : k.includes("discord") ? "discord" : k.includes("spotify") ? "spotify" : k.startsWith("steam") ? "steam" : ""
        const loaded = DesktopEntries.applications.values.length      // es torna a mirar quan les entrades ja hi són
        return Quickshell.iconPath(known || (loaded && DesktopEntries.heuristicLookup(id)?.icon) || k, "application-x-executable")
    }

    // la icona de safata d'una aplicació amb finestra oberta ja surt al seu espai de treball: no es repeteix
    function trayApp(t) {
        const k = t.id.toLowerCase()
        return k.startsWith("discord") ? "discord" : k.startsWith("claude") ? "claude" : k.startsWith("spotify") ? "spotify"
            : k === "steam" ? "steam" : k === "main-tray" ? "epicgames" : k     // "main-tray": el launcher d'Epic
    }
    function appClass(t) { return (t.wayland?.appId || t.lastIpcObject?.class || "").toLowerCase() }
    readonly property var openApps: St.cfg.barApps ? Hyprland.toplevels.values.map(t => bar.appClass(t)) : []

    RowLayout {
        id: leftRow
        anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; spacing: 6
        Island {      // eines: panell (llançador, cerca i controls), configuració i aparença
            Btn { id: bMark; implicitWidth: 40; implicitHeight: 28; framed: true; on: St.side; onClicked: St.openSide()
                Mark {
                    anchors.centerIn: parent; width: 26; height: implicitHeight * width / implicitWidth
                    scale: bMark.hovered ? 1.14 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } }
                }
            }
            Btn { id: bGear; icon: "󰒓"; on: Aj.open; onClicked: Aj.open = !Aj.open }
            Btn { id: bWall; icon: "󰏘"; on: St.open === "walls"; onClicked: St.toggle("walls") }
        }
        Island {      // espais de treball
            Repeater {
                model: {
                    const ids = new Set([1, 2, 3, 4, 5])
                    for (const w of Hyprland.workspaces.values) if (w.id > 0) ids.add(w.id)
                    return [...ids].sort((a, b) => a - b)
                }
                Rectangle {
                    id: ws
                    required property int modelData
                    readonly property bool active: Hyprland.focusedWorkspace?.id === modelData
                    readonly property var space: Hyprland.workspaces.values.find(w => w.id === modelData) ?? null
                    readonly property bool used: space !== null
                    // les aplicacions que hi ha, sense repetir
                    readonly property var apps: {
                        if (!St.cfg.barApps || !space) return []
                        const ids = space.toplevels.values.map(t => t.wayland?.appId || t.lastIpcObject?.class || "")
                        return ids.filter((x, i) => x && ids.indexOf(x) === i)
                    }
                    implicitWidth: Math.max(active ? 36 : 22, content.implicitWidth + 12); implicitHeight: 24
                    radius: height / 2
                    color: active ? Theme.hot : used ? Theme.c("#80ffd3ad") : "transparent"
                    border.width: 1.5; border.color: Theme.relief
                    // the same raised double rim as the bar, in small
                    Rectangle { anchors.fill: parent; anchors.margins: 2.5; radius: height / 2; color: "transparent"; border.width: 1; border.color: "#2effffff" }
                    Row {
                        id: content; anchors.centerIn: parent; spacing: 4
                        T { text: ws.modelData; height: 16; verticalAlignment: Text.AlignVCenter; font.pixelSize: 12; font.bold: true; color: ws.active ? Theme.c("#2a180f") : Theme.text }
                        Repeater {
                            model: ws.apps.slice(0, 3)
                            AppIcon { required property string modelData; width: 16; height: 16; source: bar.appIcon(modelData) }
                        }
                        T { visible: ws.apps.length > 3; height: 16; verticalAlignment: Text.AlignVCenter; text: "+" + (ws.apps.length - 3); font.pixelSize: 10; font.bold: true; color: ws.active ? Theme.c("#2a180f") : Theme.text }
                    }
                    Behavior on implicitWidth { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: e => {
                            if (e.button === Qt.LeftButton) return Hyprland.dispatch("hl.dsp.focus({workspace=" + ws.modelData + "})")
                            const item = SystemTray.items.values.find(i => i.hasMenu && ws.apps.some(a => a.toLowerCase().includes(bar.trayApp(i))))
                            if (item) St.openTray(item, ws)
                        }
                    }
                }
            }
        }
        Island {      // el resum dels ginys, mentre hi ha finestres obertes
            id: strip
            property real k: St.covered ? 1 : 0
            Behavior on k { NumberAnimation { duration: 420; easing.type: Easing.InOutCubic } }
            visible: k > 0.01; opacity: Math.min(1, k * 1.4); clip: true
            Layout.preferredWidth: implicitWidth * k
            Repeater {
                // fora el que la barra ja ensenya: hora, temps i calendari, música, avisos, xarxa, so i sistema
                model: St.deskItems.filter(w => !["clock", "music", "lyrics", "viz", "weather", "calendar", "notes", "net", "levels", "gauges", "procs"].includes(w.key))
                Btn {
                    required property var modelData
                    visible: modelData.visible
                    icon: modelData.icon; label: hovered ? modelData.value : ""; size: 12; bold: true      // només la icona; amb el ratolí a sobre, la dada
                    onClicked: St.openSide()
                }
            }
        }
    }

    // tota la resta, en un sol bloc entre els espais i els botons de sessió
    readonly property real middle: width - leftRow.width - sessionRow.width - 12
    Frame {
        x: leftRow.width + 6; width: bar.middle; height: parent.height; radius: 14
        color: Theme.panel
        // l'hora, al centre de la pantalla sempre que hi càpiga
        RowLayout {
            id: clockBox
            anchors.verticalCenter: parent.verticalCenter; spacing: 0
            x: Math.round(Math.max(mediaBox.width + 24, Math.min(parent.width - figuresBox.width - width - 24, bar.width / 2 - parent.x - width / 2)))
            BarGroup {
                Btn { id: bClock; label: Qt.formatDateTime(St.now, "HH:mm"); size: 15; bold: true; implicitWidth: 62; on: St.isOpen("calendar"); onClicked: St.toggleAt("calendar", bClock) }
                T { text: St.locale.toString(St.now, "ddd d"); opacity: 0.8; font.pixelSize: 12; font.bold: true }
                Btn { id: bSky; icon: St.weather ? St.skyIcon(St.weather.code) : "󰖕"; label: St.weather ? St.weather.temp + "°" : ""; size: 12; bold: true; on: St.isOpen("weather"); onClicked: St.toggleAt("weather", bSky) }
            }
        }
        RowLayout {
            id: mediaBox
            x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 0
            BarGroup {
                id: media
                visible: bar.middle > 1000 && St.cfg.barMedia
                Cover { implicitWidth: 28; implicitHeight: 28 }
                Item {
                    id: song
                    implicitWidth: 116; implicitHeight: 30
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        T { width: 116; text: St.player?.trackTitle || "sense música"; font.pixelSize: 11; font.bold: true; color: songArea.containsMouse ? "#ffffff" : Theme.text }
                        T { width: 116; text: St.player ? St.mmss(St.player.position) + " / " + St.mmss(St.player.length) : "// afk"; opacity: 0.75; font.pixelSize: 10 }
                    }
                    MouseArea { id: songArea; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: St.toggleAt("music", song) }
                }
                Btn { icon: "󰒮"; onClicked: St.player?.previous() }
                Btn { icon: St.playing ? "󰏤" : "󰐊"; onClicked: St.player?.togglePlaying() }
                Btn { icon: "󰒭"; onClicked: St.player?.next() }
            }
        }
        RowLayout {
            id: figuresBox
            anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 10
            BarGroup {
                visible: St.cfg.barUpdates && St.updates > 0
                Btn { icon: "󰚰"; label: String(St.updates); size: 12; bold: true; onClicked: St.update() }
            }
            BarGroup {      // informació del sistema: processador, memòria, temperatura i bateria
                id: figures
                divider: St.cfg.barUpdates && St.updates > 0
                readonly property bool full: St.cfg.barSys && bar.width > 1700
                Btn { visible: figures.full; icon: "󰻠"; label: St.cpu + "%"; size: 12; bold: true; implicitWidth: 56; onClicked: St.openSide() }
                Btn { visible: figures.full; icon: "󰍛"; label: St.mem + "%"; size: 12; bold: true; implicitWidth: 56; onClicked: St.openSide() }
                Btn { visible: figures.full; icon: "󰔏"; label: St.cpuTemp + "°"; size: 12; bold: true; implicitWidth: 50; onClicked: St.openSide() }
                Btn {
                    id: bBat; on: St.isOpen("battery")
                    readonly property real raw: UPower.displayDevice?.percentage ?? 0
                    readonly property int pc: Math.round(raw <= 1 ? raw * 100 : raw)
                    icon: !UPower.onBattery ? "󰂄" : pc > 85 ? "󰁹" : pc > 65 ? "󰂁" : pc > 45 ? "󰁿" : pc > 25 ? "󰁽" : "󰁻"
                    label: pc + "%"; size: 12; bold: true
                    onClicked: St.toggleAt("battery", bBat)
                    onScrolled: d => St.setBright((St.bright + d * 5) / 100)
                }
            }
            BarGroup {
                id: speed
                divider: true
                visible: St.cfg.barNet && bar.width > 1850
                function brief(t) { return t.replace(" kB/s", "k").replace(" MB/s", "M") }
                Btn { id: bDown; icon: "󰇚"; label: speed.brief(St.down); size: 12; bold: true; implicitWidth: 62; onClicked: St.toggleAt("net", bDown) }
                Btn { id: bUp; icon: "󰕒"; label: speed.brief(St.up); size: 12; bold: true; implicitWidth: 62; onClicked: St.toggleAt("net", bUp) }
            }
            BarGroup {
                id: tray
                divider: true
                // the network and bluetooth applets keep running (notifications, pairing) but the bar already has its own symbols
                readonly property var shown: SystemTray.items.values.filter(i => !["nm-applet", "blueman"].includes(i.id)
                    && !bar.openApps.some(a => a.includes(bar.trayApp(i))))
                visible: shown.length > 0 && St.cfg.barTray
                Repeater {
                    model: tray.shown
                    Rectangle {
                        id: ti
                        required property var modelData
                        implicitWidth: 28; implicitHeight: 28; radius: height / 2
                        color: tm.pressed ? "#55ffffff" : tm.containsMouse ? "#24ffffff" : "transparent"
                        border.width: 1; border.color: tm.containsMouse || (St.open === "tray" && St.trayItem === ti.modelData) ? Theme.relief : "transparent"
                        readonly property string key: ti.modelData.id.toLowerCase()
                        readonly property string glyph: key === "udiskie" ? "󰕓" : ""
                        readonly property string themed: key.startsWith("discord") ? "discord" : key.startsWith("spotify") ? "spotify" : key.startsWith("claude") ? "claude-desktop" : key === "steam" ? "steam" : ""
                        Ic { anchors.centerIn: parent; visible: ti.glyph !== ""; text: ti.glyph; size: 15; scale: tm.containsMouse ? 1.2 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
                        AppIcon { anchors.centerIn: parent; width: 16; height: 16; visible: ti.glyph === ""; source: ti.themed ? Quickshell.iconPath(ti.themed, "application-x-executable") : ti.modelData.icon; scale: tm.containsMouse ? 1.2 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
                        MouseArea {
                            id: tm; anchors.fill: parent; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: e => {
                                if (e.button === Qt.LeftButton && !ti.modelData.onlyMenu && ti.glyph === "") ti.modelData.activate()
                                else if (ti.modelData.hasMenu) St.openTray(ti.modelData, ti)
                            }
                        }
                    }
                }
            }
            BarGroup {      // dispositius: teclat, connexions i so
                divider: true
                Btn { icon: "󰌌"; label: "ES"; size: 12; bold: true; visible: St.cfg.barKeyboard }
                Btn { id: bNet; icon: !St.wifiOn ? "󰖪" : St.net === "cable" ? "󰈀" : "󰖩"; label: St.net.endsWith("%") ? St.net : ""; size: 12; bold: true; on: St.isOpen("net"); onClicked: St.toggleAt("net", bNet) }
                Btn {
                    id: bBt; on: St.isOpen("bt")
                    readonly property int n: Bluetooth.devices.values.filter(d => d.connected).length
                    icon: !Bluetooth.defaultAdapter?.enabled ? "󰂲" : n ? "󰂱" : "󰂯"; label: n ? String(n) : ""; size: 12; bold: true; onClicked: St.toggleAt("bt", bBt)
                }
                Btn { id: bVol; on: St.isOpen("sound"); icon: St.muted ? "󰖁" : "󰕾"; label: St.volume + "%"; size: 12; bold: true; onClicked: e => { if (e.button === Qt.RightButton) { if (St.sink?.audio) St.sink.audio.muted = !St.muted } else St.toggleAt("sound", bVol) } onScrolled: d => St.addVolume(d * 0.05) }
            }
        }
    }

    RowLayout {
        id: sessionRow
        onWidthChanged: St.sessionW = width
        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
        Island {      // sessió: notificacions i apagada
            Btn { icon: St.dnd ? "󰂛" : "󰂚"; label: St.cfg.barCount && St.pending > 0 ? String(St.pending) : ""; size: 12; bold: true; onClicked: St.openNotis() }
            Btn { id: bPow; icon: "󰐥"; on: St.open === "power"; onClicked: St.toggle("power") }
        }
    }
}
