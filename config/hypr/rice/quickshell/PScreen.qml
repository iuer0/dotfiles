import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
SPage {
    id: p
    property var mon: null
    SCmd { id: m; command: ["hyprctl", "monitors", "-j"]; onDone: t => p.mon = JSON.parse(t)[0] }
    Connections { target: Aj; function onTrialChanged() { later.restart() } }
    Timer { id: later; interval: 1200; onTriggered: m.again() }
    readonly property string mode: mon ? mon.width + "x" + mon.height + "@" + Math.round(mon.refreshRate) : ""
    function change(md, sc) { Aj.tryMonitor({ name: mon.name, mode: md, scale: sc }) }
    Rectangle {
        visible: Aj.trial !== null; Layout.fillWidth: true; implicitHeight: 56; radius: 15; color: Theme.deep; border.width: 1; border.color: Theme.relief
        RowLayout { anchors.fill: parent; anchors.margins: 12; spacing: 8
            T { Layout.fillWidth: true; text: "Conservar la pantalla així? Es desfà en " + Aj.left + " s" }
            Btn { framed: true; label: "conserva"; onClicked: Aj.keepMonitor() }
            Btn { framed: true; label: "desfés"; onClicked: Aj.dropMonitor() } }
    }
    SHead { text: p.mon ? p.mon.name + " · " + p.mon.description : "pantalla" }
    SChoice {
        title: "Resolució i refresc"
        options: p.mon ? p.mon.availableModes.map(x => x.replace(/\.\d+Hz/, "")).filter((x, i, a) => a.indexOf(x) === i).map(x => ({ v: x, t: x.replace("@", " · ") + " Hz" })) : []
        value: p.mode; onPicked: v => p.change(v, p.mon.scale)
    }
    SChoice { title: "Escala"; sub: "mida de tot el que es veu"; options: [1, 1.25, 1.6, 2].map(s => ({ v: s, t: Math.round(s * 100) + "%" })); value: p.mon ? Math.round(p.mon.scale * 100) / 100 : 0; onPicked: v => p.change(p.mode, v) }
    SSlider { title: "Brillantor"; from: 5; to: 100; unit: "%"; value: St.bright; onMoved: v => St.setBright(v / 100) }
    SSwitch { title: "Llum nocturna"; sub: "colors càlids"; on: St.night; onToggled: v => St.toggleNight() }
    SChoice { title: "Temperatura de la llum nocturna"; options: [3000, 3500, 4000, 5000].map(k => ({ v: k, t: k + " K" })); value: Aj.cfg.nightTemp
        onPicked: v => { Aj.cfg.nightTemp = v; if (St.night) St.run("pkill -x hyprsunset; sleep 0.3; exec hyprsunset -t " + v) } }
}
