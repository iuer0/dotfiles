import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    property var info: ({})
    property var zones: []
    SCmd { id: c; command: ["timedatectl", "show"]; onDone: t => { const o = {}; for (const l of t.trim().split("\n")) { const [k, v] = l.split("="); o[k] = v } p.info = o } }
    SCmd { command: ["timedatectl", "list-timezones"]; onDone: t => p.zones = t.trim().split("\n") }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: c.again() }
    SRow { title: St.locale.toString(St.now, "dddd, d MMMM yyyy"); sub: p.info.Timezone || ""; T { text: Qt.formatDateTime(St.now, "HH:mm:ss"); font.pixelSize: 20; font.bold: true } }
    SSwitch { title: "Hora automàtica"; sub: "per xarxa (NTP); demana contrasenya"; on: p.info.NTP === "yes"; onToggled: v => Quickshell.execDetached(["timedatectl", "set-ntp", String(v)]) }
    SHead { text: "fus horari (demana contrasenya)" }
    SField { id: q; hint: "cerca una ciutat: Madrid, London, Tokyo…" }
    Repeater { model: q.text.length < 2 ? [] : p.zones.filter(z => z.toLowerCase().includes(q.text.toLowerCase().replace(/ /g, "_"))).slice(0, 6)
        SRow { required property string modelData; title: modelData; Btn { framed: true; label: "fes servir"; onClicked: { Quickshell.execDetached(["timedatectl", "set-timezone", modelData]); q.text = "" } } } }
    SHead { text: "idioma i regió" }
    SRow { title: "Idioma del sistema"; sub: Quickshell.env("LANG") || "?" }
}
