import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    property var list: []
    SCmd { id: c; command: ["nmcli", "-t", "-f", "ACTIVE,TYPE,NAME", "connection", "show"]
        onDone: t => p.list = t.trim().split("\n").map(l => { const a = l.split(":"); return { on: a[0] === "yes", type: a[1], name: a.slice(2).join(":").replace(/\\(.)/g, "$1") } }).filter(x => x.type && /wireless|ethernet|vpn|wireguard/.test(x.type)).sort((x, y) => y.on - x.on) }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: c.again() }
    SSwitch { title: "Wi-Fi"; sub: St.wifiOn ? St.net : "apagat"; on: St.wifiOn; onToggled: v => St.toggleWifi() }
    SRow { title: "Xarxes disponibles"; Btn { framed: true; label: "mostra la llista"; onClicked: { Aj.open = false; St.toggle("net") } } }
    property string editing: ""
    property bool manual: false
    property bool autoc: true
    property bool doomed: false
    property string error: ""
    function edit(name) { if (editing === name) { editing = ""; return } editing = name; error = ""; doomed = false; read.running = false; read.running = true }
    function apply() {
        const dns = fDns.text.trim()
        const cmd = ["nmcli", "connection", "modify", "id", editing, "connection.autoconnect", autoc ? "yes" : "no",
            "ipv4.method", manual ? "manual" : "auto", "ipv4.addresses", manual ? fAddr.text.trim() : "", "ipv4.gateway", manual ? fGw.text.trim() : "",
            "ipv4.dns", dns, "ipv4.ignore-auto-dns", dns ? "yes" : "no"]
        save.command = cmd; error = "desant…"; save.running = true
    }
    // connection names are passed as single arguments, never through a shell
    Process { id: read; command: ["nmcli", "-t", "-f", "connection.autoconnect,ipv4.method,ipv4.addresses,ipv4.gateway,ipv4.dns", "connection", "show", "id", p.editing]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector { onStreamFinished: {
            const o = {}; for (const l of text.split("\n")) { const i = l.indexOf(":"); if (i > 0) o[l.slice(0, i)] = l.slice(i + 1).replace(/\\:/g, ":").replace(/^--$/, "") }
            p.autoc = o["connection.autoconnect"] === "yes"; p.manual = o["ipv4.method"] === "manual"
            fAddr.text = o["ipv4.addresses"] || ""; fGw.text = o["ipv4.gateway"] || ""; fDns.text = o["ipv4.dns"] || "" } } }
    Process { id: save; stderr: StdioCollector { id: oops }
        onExited: code => { if (code !== 0) { p.error = oops.text.trim() || "no s'ha pogut desar"; return }
            p.error = "desat"; if (p.list.some(x => x.name === p.editing && x.on)) Quickshell.execDetached(["nmcli", "connection", "up", "id", p.editing]) } }
    SHead { name: "connexions desades" }
    Repeater { model: p.list
        SRow { required property var modelData; title: modelData.name; sub: (modelData.type.includes("wireless") ? "Wi-Fi" : modelData.type.includes("ethernet") ? "cable" : "VPN") + (modelData.on ? " · connectada" : "")
            Btn { framed: true; label: modelData.on ? "desconnecta" : "connecta"; on: modelData.on; onClicked: Quickshell.execDetached(["nmcli", "connection", modelData.on ? "down" : "up", "id", modelData.name]) }
            Btn { framed: true; icon: "󰏫"; on: p.editing === modelData.name; onClicked: p.edit(modelData.name) } } }
    ColumnLayout {
        visible: p.editing !== ""; Layout.fillWidth: true; spacing: 8
        SHead { name: "editant · " + p.editing }
        SSwitch { title: "Connecta automàticament"; on: p.autoc; onToggled: v => p.autoc = v }
        SChoice { title: "Adreça IP"; options: [{ v: false, t: "automàtica (DHCP)" }, { v: true, t: "manual" }]; value: p.manual; onPicked: v => p.manual = v }
        SRow { visible: p.manual; title: "Adreça i màscara"; SField { id: fAddr; Layout.fillWidth: false; implicitWidth: 280; hint: "192.168.1.50/24" } }
        SRow { visible: p.manual; title: "Porta d'enllaç"; SField { id: fGw; Layout.fillWidth: false; implicitWidth: 280; hint: "192.168.1.1" } }
        SRow { title: "Servidors DNS"; sub: "buit: els que dona la xarxa"; SField { id: fDns; Layout.fillWidth: false; implicitWidth: 280; hint: "1.1.1.1,9.9.9.9" } }
        SRow { title: p.error || "Desa els canvis"; sub: "si la connexió està activa, es reconnecta"
            Btn { framed: true; label: p.doomed ? "segur?" : "oblida la xarxa"; onClicked: { if (!p.doomed) { p.doomed = true; return } Quickshell.execDetached(["nmcli", "connection", "delete", "id", p.editing]); p.editing = "" } }
            Btn { framed: true; on: true; label: "desa"; onClicked: p.apply() } }
    }
    SRow { title: "VPN, 802.1X i servidor intermediari"; sub: "opcions poc habituals"; Btn { framed: true; label: "editor clàssic"; onClicked: St.run("exec nm-connection-editor") } }
}
