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
    margins { top: 8; left: 10; right: 10 }
    implicitHeight: 40
    color: "transparent"
    Frame { anchors.fill: parent; radius: height / 2; color: Theme.glass }

    RowLayout {
        anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 8
        Island {
            Btn { id: bMark; implicitWidth: 40; implicitHeight: 28; framed: true; onClicked: St.openSide()
                Mark {
                    anchors.centerIn: parent; width: 26; height: implicitHeight * width / implicitWidth
                    scale: bMark.hovered ? 1.14 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } }
                }
            }
            Btn { icon: "󰍉"; onClicked: St.openSide() }
            Btn { id: bGear; icon: "󰒓"; on: Aj.open; onClicked: Aj.open = !Aj.open }
            Btn { id: bWall; icon: "󰏘"; on: St.open === "walls"; onClicked: St.toggle("walls") }
        }
        Island {
            divider: true
            Repeater {
                model: {
                    const ids = new Set([1, 2, 3, 4, 5])
                    for (const w of Hyprland.workspaces.values) if (w.id > 0) ids.add(w.id)
                    return [...ids].sort((a, b) => a - b)
                }
                Rectangle {
                    required property int modelData
                    readonly property bool active: Hyprland.focusedWorkspace?.id === modelData
                    readonly property bool used: Hyprland.workspaces.values.some(w => w.id === modelData)
                    implicitWidth: active ? 36 : 22; implicitHeight: 22
                    radius: height / 2
                    color: active ? Theme.hot : used ? Theme.c("#80ffd3ad") : "transparent"
                    border.width: 1.5; border.color: Theme.relief
                    // the same raised double rim as the bar, in small
                    Rectangle { anchors.fill: parent; anchors.margins: 2.5; radius: height / 2; color: "transparent"; border.width: 1; border.color: "#2effffff" }
                    T { anchors.centerIn: parent; text: parent.modelData; font.pixelSize: 11; font.bold: true; color: parent.active ? Theme.c("#2a180f") : Theme.text }
                    Behavior on implicitWidth { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    MouseArea { anchors.fill: parent; anchors.margins: -5; cursorShape: Qt.PointingHandCursor; onClicked: Hyprland.dispatch("hl.dsp.focus({workspace=" + parent.modelData + "})") }
                }
            }
        }
    }

    RowLayout {
        anchors.centerIn: parent; anchors.horizontalCenterOffset: -50; spacing: 8
        Island {
            id: media
            visible: bar.width > 1100 && St.cfg.barMedia
            Cover { implicitWidth: 28; implicitHeight: 28 }
            Item {
                id: song
                implicitWidth: 116; implicitHeight: 30
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    T { width: 116; text: St.player?.trackTitle || "sense música"; font.pixelSize: 11; font.bold: true; color: songArea.containsMouse ? "#ffffff" : Theme.text }
                    T { width: 116; text: St.player ? St.mmss(St.player.position) + " / " + St.mmss(St.player.length) : "// afk"; color: Theme.muted; font.pixelSize: 9 }
                }
                MouseArea { id: songArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: St.toggleAt("music", song) }
            }
            Btn { icon: "󰒮"; onClicked: St.player?.previous() }
            Btn { icon: St.playing ? "󰏤" : "󰐊"; onClicked: St.player?.togglePlaying() }
            Btn { icon: "󰒭"; onClicked: St.player?.next() }
        }
        Island {
            divider: true
            Btn { id: bClock; label: Qt.formatDateTime(St.now, "HH:mm"); size: 15; implicitWidth: 62; on: St.open === "calendar"; onClicked: St.toggleAt("calendar", bClock) }
            T { text: St.locale.toString(St.now, "ddd d"); color: Theme.muted; font.pixelSize: 11 }
            Btn { id: bSky; icon: St.weather ? St.skyIcon(St.weather.code) : "󰖕"; label: St.weather ? St.weather.temp + "°" : ""; on: St.open === "weather"; onClicked: St.toggleAt("weather", bSky) }
        }
    }

    RowLayout {
        anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 6
        Island {
            id: tray
            // the network and bluetooth applets keep running (notifications, pairing) but the bar already has its own symbols
            readonly property var shown: SystemTray.items.values.filter(i => !["nm-applet", "blueman"].includes(i.id))
            visible: shown.length > 0 && St.cfg.barTray
            Repeater {
                model: tray.shown
                Rectangle {
                    id: ti
                    required property var modelData
                    implicitWidth: 30; implicitHeight: 28; radius: 13
                    color: tm.pressed ? "#55ffffff" : tm.containsMouse ? "#24ffffff" : "transparent"
                    border.width: 1; border.color: tm.containsMouse || (St.open === "tray" && St.trayItem === ti.modelData) ? Theme.relief : "transparent"
                    readonly property string key: ti.modelData.id.toLowerCase()
                    readonly property string glyph: key === "udiskie" ? "󰕓" : ""
                    readonly property string themed: key.startsWith("discord") ? "discord" : key.startsWith("spotify") ? "spotify" : key.startsWith("claude") ? "claude-desktop" : key === "steam" ? "steam" : ""
                    Ic { anchors.centerIn: parent; visible: ti.glyph !== ""; text: ti.glyph; size: 19; scale: tm.containsMouse ? 1.2 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
                    AppIcon { anchors.centerIn: parent; width: 20; height: 20; visible: ti.glyph === ""; source: ti.themed ? Quickshell.iconPath(ti.themed, "application-x-executable") : ti.modelData.icon; scale: tm.containsMouse ? 1.2 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
                    MouseArea {
                        id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: e => {
                            if (e.button === Qt.LeftButton && !ti.modelData.onlyMenu && ti.glyph === "") ti.modelData.activate()
                            else if (ti.modelData.hasMenu) St.openTray(ti.modelData, ti)
                        }
                    }
                }
            }
        }
        Island {
            divider: true
            Btn { icon: "󰌌"; label: "ES"; size: 11; visible: St.cfg.barKeyboard }
            Btn { id: bNet; icon: !St.wifiOn ? "󰖪" : St.net === "cable" ? "󰈀" : "󰖩"; label: St.net.endsWith("%") ? St.net : ""; size: 11; on: St.open === "net"; onClicked: St.toggleAt("net", bNet) }
            Btn {
                id: bBt; on: St.open === "bt"
                readonly property int n: Bluetooth.devices.values.filter(d => d.connected).length
                icon: !Bluetooth.defaultAdapter?.enabled ? "󰂲" : n ? "󰂱" : "󰂯"; label: n ? String(n) : ""; size: 11; onClicked: St.toggleAt("bt", bBt)
            }
            Btn { id: bVol; on: St.open === "sound"; icon: St.muted ? "󰖁" : "󰕾"; label: St.volume + "%"; size: 11; onClicked: e => { if (e.button === Qt.RightButton) { if (St.sink?.audio) St.sink.audio.muted = !St.muted } else St.toggleAt("sound", bVol) } onScrolled: d => St.addVolume(d * 0.05) }
            Btn {
                id: bBat; on: St.open === "battery"
                readonly property real raw: UPower.displayDevice?.percentage ?? 0
                readonly property int pc: Math.round(raw <= 1 ? raw * 100 : raw)
                icon: !UPower.onBattery ? "󰂄" : pc > 85 ? "󰁹" : pc > 65 ? "󰂁" : pc > 45 ? "󰁿" : pc > 25 ? "󰁽" : "󰁻"
                label: pc + "%"; size: 11
                onClicked: St.toggleAt("battery", bBat)
                onScrolled: d => St.setBright((St.bright + d * 5) / 100)
            }
        }
        Island {
            divider: true
            Btn { id: bCtl; icon: "󰘮"; framed: true; on: St.open === "control"; onClicked: St.openSide() }
            Btn { icon: St.dnd ? "󰂛" : "󰂚"; onClicked: St.run("swaync-client -t -sw") }
            Btn { id: bPow; icon: "󰐥"; on: St.open === "power"; onClicked: St.toggle("power") }
        }
    }
}
