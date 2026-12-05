import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
// discs muntats, activitat, temperatura de l'SSD i l'última snapshot
ColumnLayout {
    id: d
    spacing: 7
    property var vols: []
    property string temp: ""
    property string snap: ""
    function size(b) { return b >= 1099511627776 ? (b / 1099511627776).toFixed(1) + " TB" : Math.round(b / 1073741824) + " GB" }
    Process {
        id: read
        command: ["sh", "-c", "df -B1 --output=source,size,used,avail,target -x tmpfs -x devtmpfs -x efivarfs -x overlay 2>/dev/null | tail -n +2; for h in /sys/class/hwmon/hwmon*; do [ \"$(cat $h/name)\" = nvme ] && { echo temp $(($(cat $h/temp1_input)/1000)); break; }; done; echo snap $(snapper --csvout --iso -c root list --columns number,date 2>/dev/null | tail -n 1)"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                const by = {}
                for (const l of text.trim().split("\n")) {
                    if (l.startsWith("temp ")) { d.temp = l.slice(5) + " °C"; continue }
                    if (l.startsWith("snap")) { const v = l.slice(5).split(","); d.snap = v.length > 1 && Number(v[0]) ? "#" + v[0] + " · " + v[1].slice(0, 16) : ""; continue }
                    const m = l.match(/^(\S+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(.+)$/)
                    // els subvolums btrfs comparteixen disc: es mostra un cop; les particions petites (EFI) no
                    if (!m || Number(m[2]) < 4e9 || (by[m[1]] && by[m[1]].at.length <= m[5].length)) continue
                    by[m[1]] = { dev: m[1].replace("/dev/", ""), size: Number(m[2]), used: Number(m[3]), free: Number(m[4]), at: m[5] }
                }
                d.vols = Object.values(by).slice(0, 4)
            }
        }
    }
    Timer { interval: 30000; running: d.visible; repeat: true; triggeredOnStart: true; onTriggered: read.running = true }
    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; text: "discs"; color: Theme.muted; font.pixelSize: 11 }
        T { text: d.temp; color: Theme.hot; font.pixelSize: 11 }
    }
    Repeater {
        model: d.vols
        ColumnLayout {
            id: vol
            required property var modelData
            readonly property real f: modelData.used / Math.max(1, modelData.used + modelData.free)
            Layout.fillWidth: true; spacing: 4
            RowLayout {
                Ic { text: "󰋊"; size: 14 }
                T { Layout.fillWidth: true; text: vol.modelData.at === "/" ? "sistema i dades" : vol.modelData.at.split("/").pop(); font.pixelSize: 12 }
                T { text: Math.round(vol.f * 100) + "%"; font.bold: true }
            }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 8; radius: 4; color: Theme.line
                Rectangle { height: 8; radius: 4; width: Math.max(8, parent.width * vol.f); color: vol.f > 0.85 ? "#ff9db5" : Theme.hot }
                MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["xdg-open", vol.modelData.at]) }
            }
            T { Layout.fillWidth: true; text: d.size(vol.modelData.free) + " lliures de " + d.size(vol.modelData.size) + " · " + vol.modelData.dev; color: Theme.muted; font.pixelSize: 10 }
        }
    }
    T { Layout.fillWidth: true; visible: d.snap !== ""; text: "última snapshot " + d.snap; color: Theme.muted; font.pixelSize: 10 }
}
