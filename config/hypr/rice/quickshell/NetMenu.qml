import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
Glass {
    id: n
    name: "net"; title: "xarxa"; w: 340
    property var list: []
    property var saved: []
    onVisibleChanged: if (visible) { scan.running = true; known.running = true; rescan.running = true }
    function fields(l) { return l.replace(/\\:/g, "\u0001").split(":").map(x => x.replace(/\u0001/g, ":").replace(/\\\\/g, "\\")) }
    // network names come from the air: always passed as single arguments, never through a shell
    function connect(net) {
        St.open = ""
        if (n.saved.includes(net.ssid)) Quickshell.execDetached(["nmcli", "connection", "up", "id", net.ssid])
        else if (!net.secure) Quickshell.execDetached(["nmcli", "device", "wifi", "connect", net.ssid])
        else Quickshell.execDetached(["kitty", "--title", "xarxa", "nmcli", "--ask", "device", "wifi", "connect", net.ssid])
    }
    Process {
        id: scan
        command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list", "--rescan", "no"]   // what is already known, at once
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                const best = {}
                for (const l of text.split("\n")) {
                    const f = n.fields(l)
                    if (f.length < 4 || !f[3]) continue
                    const e = { used: f[0] === "*", signal: Number(f[1]), secure: f[2] !== "" && f[2] !== "--", ssid: f[3] }
                    const old = best[e.ssid]
                    if (!old || e.used || (!old.used && e.signal > old.signal)) best[e.ssid] = e
                }
                n.list = Object.values(best).sort((a, b) => (b.used - a.used) || (b.signal - a.signal)).slice(0, 8)
            }
        }
    }
    Process {
        id: known
        command: ["nmcli", "-t", "-f", "TYPE,NAME", "connection", "show"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector { onStreamFinished: n.saved = text.split("\n").map(l => n.fields(l)).filter(f => f[0] === "802-11-wireless").map(f => f[1]) }
    }
    Process { id: rescan; command: ["nmcli", "device", "wifi", "rescan"]; onExited: scan.running = true }
    Timer { interval: 3000; running: n.visible; repeat: true; onTriggered: scan.running = true }
    Entry { icon: St.wifiOn ? "󰖩" : "󰖪"; title: "Wi-Fi"; detail: St.wifiOn ? "activat" : "apagat"; on: St.wifiOn; onClicked: St.toggleWifi() }
    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.line }
    T { visible: St.wifiOn && n.list.length === 0; text: "cercant xarxes…"; color: Theme.muted; font.pixelSize: 11 }
    Repeater {
        model: St.wifiOn ? n.list : []
        Entry {
            required property var modelData
            icon: modelData.signal > 75 ? "󰤨" : modelData.signal > 50 ? "󰤥" : modelData.signal > 25 ? "󰤢" : "󰤟"
            title: modelData.ssid; on: modelData.used
            detail: (modelData.secure ? "󰌾  " : "") + modelData.signal + "%"
            onClicked: if (!modelData.used) n.connect(modelData)
        }
    }
    Btn { Layout.fillWidth: true; framed: true; icon: "󰒓"; label: "ajustos de xarxa"; onClicked: Aj.show("net") }
}
