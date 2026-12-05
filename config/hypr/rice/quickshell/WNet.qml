import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
// xarxa: velocitat amb historial, interfície, IP local i latència fins al router
ColumnLayout {
    id: n
    spacing: 6
    property string iface: ""
    property string ip: ""
    property string ping: ""
    property var down: []
    property var up: []
    property var last: null
    function brief(b) { return b >= 1048576 ? (b / 1048576).toFixed(1) + "M" : Math.round(b / 1024) + "k" }
    function rate(b) { return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " kB/s" }
    Process {
        id: read
        command: ["sh", "-c", "set -- $(ip -4 route show default | awk '{for(i=1;i<NF;i++){if($i==\"via\")g=$(i+1); if($i==\"dev\")d=$(i+1)} print d, g; exit}'); [ -n \"$1\" ] || exit 0; echo $1; cat /sys/class/net/$1/statistics/rx_bytes /sys/class/net/$1/statistics/tx_bytes; ip -4 -o addr show dev $1 | awk '{sub(/\\/.*/,\"\",$4); print $4; exit}'; ping -n -c1 -W1 $2 2>/dev/null | sed -n 's/.*time=\\([0-9.]*\\).*/\\1/p'"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.trim().split("\n"), t = Date.now()
                if (v.length < 4) { n.iface = ""; n.ip = ""; n.ping = ""; n.last = null; return }
                const l = n.last, rx = Number(v[1]), tx = Number(v[2])
                if (l && l.i === v[0]) {
                    const s = (t - l.t) / 1000
                    n.down = n.down.concat(Math.max(0, rx - l.rx) / s).slice(-40); n.up = n.up.concat(Math.max(0, tx - l.tx) / s).slice(-40)
                }
                n.last = { i: v[0], rx: rx, tx: tx, t: t }; n.iface = v[0]; n.ip = v[3]; n.ping = v[4] ? Math.round(Number(v[4])) + " ms" : ""
            }
        }
    }
    Timer { interval: 2000; running: n.visible; repeat: true; triggeredOnStart: true; onTriggered: read.running = true }
    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; text: "xarxa · " + (!n.iface ? "sense connexió" : n.iface.startsWith("w") ? "Wi-Fi" : "cable"); color: Theme.muted; font.pixelSize: 11 }
        T { text: n.ping; color: Theme.hot; font.pixelSize: 11 }
    }
    RowLayout { Ic { text: "󰇚"; size: 14; color: Theme.hot } T { Layout.fillWidth: true; text: "baixada"; font.pixelSize: 11 } T { text: n.rate(n.down[n.down.length - 1] ?? 0); font.bold: true } }
    Spark { Layout.fillWidth: true; Layout.preferredHeight: 36; values: n.down; floor: 102400 }
    RowLayout { Ic { text: "󰕒"; size: 14 } T { Layout.fillWidth: true; text: "pujada"; font.pixelSize: 11 } T { text: n.rate(n.up[n.up.length - 1] ?? 0); font.bold: true } }
    Spark { Layout.fillWidth: true; Layout.preferredHeight: 36; values: n.up; floor: 102400; tint: Theme.text }
    T { Layout.fillWidth: true; text: n.ip ? n.iface + " · " + n.ip : ""; color: Theme.muted; font.pixelSize: 10 }
}
