import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
SPage {
    id: p
    property var all: []
    property string chosen: ""
    readonly property var mon: all.find(x => x.name === chosen) ?? all[0] ?? null
    readonly property int lit: all.filter(x => !x.disabled).length
    SCmd { id: m; command: ["hyprctl", "monitors", "all", "-j"]; onDone: t => p.all = JSON.parse(t) }
    Connections { target: Aj; function onTrialChanged() { later.restart() } }
    Timer { id: later; interval: 1200; onTriggered: m.again() }
    Timer { interval: 4000; running: true; repeat: true; onTriggered: m.again() }
    readonly property string mode: mon && mon.width ? mon.width + "x" + mon.height + "@" + Math.round(mon.refreshRate) : "preferred"
    readonly property string mirrored: mon ? (Aj.cfg.monitors || {})[mon.name]?.mirror ?? "" : ""
    // es parteix de com està ara la pantalla i només es canvia el que s'ha triat
    function change(patch) {
        const base = { name: mon.name, mode: mode, scale: mon.disabled ? 1 : mon.scale, transform: mon.transform, position: mon.disabled ? "auto" : mon.x + "x" + mon.y, mirror: mirrored, disabled: false }
        Aj.tryMonitor(Object.assign(base, patch))
    }
    Rectangle {
        visible: Aj.trial !== null; Layout.fillWidth: true; implicitHeight: 56; radius: Theme.r; color: Theme.deep; border.width: 1; border.color: Theme.relief
        RowLayout { anchors.fill: parent; anchors.margins: 12; spacing: 8
            T { Layout.fillWidth: true; text: "Conservar la pantalla així? Es desfà en " + Aj.left + " s" }
            Btn { framed: true; label: "conserva"; onClicked: Aj.keepMonitor() }
            Btn { framed: true; label: "desfés"; onClicked: Aj.dropMonitor() } }
    }
    SChoice { visible: p.all.length > 1; title: "Pantalla"; options: p.all.map(x => ({ v: x.name, t: x.name + (x.disabled ? " (apagada)" : "") })); value: p.mon?.name; onPicked: v => p.chosen = v }
    SHead { name: p.mon ? p.mon.name + " · " + p.mon.description : "pantalla" }
    SChoice { visible: p.all.length > 1; title: "Ús d'aquesta pantalla"
        options: [{ v: "on", t: "amplia l'escriptori" }].concat(p.all.filter(x => x.name !== p.mon?.name && !x.disabled).map(x => ({ v: x.name, t: "duplica " + x.name })), p.lit > 1 || p.mon?.disabled ? [{ v: "off", t: "apagada" }] : [])
        value: p.mon?.disabled ? "off" : p.mirrored || "on"
        onPicked: v => p.change(v === "off" ? { disabled: true } : { mirror: v === "on" ? "" : v, position: "auto" }) }
    SChoice { visible: p.lit > 1 && !p.mon?.disabled && !p.mirrored; title: "Posició respecte de les altres"
        options: [{ v: "auto-left", t: "a l'esquerra" }, { v: "auto-right", t: "a la dreta" }, { v: "auto-up", t: "a sobre" }, { v: "auto-down", t: "a sota" }]
        value: (Aj.cfg.monitors || {})[p.mon?.name]?.position; onPicked: v => p.change({ position: v }) }
    SChoice {
        visible: !p.mon?.disabled; title: "Resolució i refresc"
        options: p.mon ? p.mon.availableModes.map(x => x.replace(/\.\d+Hz/, "")).filter((x, i, a) => a.indexOf(x) === i).map(x => ({ v: x, t: x.replace("@", " · ") + " Hz" })) : []
        value: p.mode; onPicked: v => p.change({ mode: v })
    }
    SChoice { visible: !p.mon?.disabled; title: "Escala"; sub: "mida de tot el que es veu"; options: [1, 1.25, 1.6, 2].map(s => ({ v: s, t: Math.round(s * 100) + "%" })); value: p.mon ? Math.round(p.mon.scale * 100) / 100 : 0; onPicked: v => p.change({ scale: v }) }
    SChoice { visible: !p.mon?.disabled; title: "Orientació"; options: [{ v: 0, t: "horitzontal" }, { v: 1, t: "girada 90°" }, { v: 2, t: "cap per avall" }, { v: 3, t: "girada 270°" }]; value: p.mon?.transform; onPicked: v => p.change({ transform: v }) }
    SHead { name: "llum" }
    SSlider { title: "Brillantor"; from: 5; to: 100; unit: "%"; value: St.bright; onMoved: v => St.setBright(v / 100) }
    SSwitch { title: "Llum nocturna"; sub: "colors càlids"; on: St.night; onToggled: v => St.toggleNight() }
    SChoice { title: "Temperatura de la llum nocturna"; options: [3000, 3500, 4000, 5000].map(k => ({ v: k, t: k + " K" })); value: Aj.cfg.nightTemp
        onPicked: v => { Aj.cfg.nightTemp = v; if (St.night) St.run("pkill -x hyprsunset; sleep 0.3; exec hyprsunset -t " + v) } }
}
