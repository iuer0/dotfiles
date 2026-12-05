import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
// els processos que més gasten; la creu demana confirmació abans de tancar-los (SIGTERM)
ColumnLayout {
    id: p
    spacing: 5
    property string by: "CPU"
    property var rows: []
    property int armed: 0          // pid pendent de confirmar; mentrestant la llista no es mou
    // no es poden tancar des d'aquí: se n'aniria la sessió o aquest mateix escriptori
    readonly property var keep: ["Hyprland", "qs", "quickshell", "systemd", "sddm", "start-hyprland"]
    Process {
        id: read
        command: ["sh", "-c", "top -b -n 2 -d 1 -w 200 -o \"%$1\" | awk '/^ *PID /{f++; next} f==2 && NF>=12 && c<6 { if ($12!=\"top\") { n=$12; for(i=13;i<=NF;i++) n=n\" \"$i; print $1\"\\t\"$9\"\\t\"$10\"\\t\"n; c++ } }'", "sh", p.by === "CPU" ? "CPU" : "MEM"]
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: {
                if (p.armed) return
                p.rows = text.trim().split("\n").filter(l => l).slice(0, 5).map(l => { const v = l.split("\t"); return { pid: Number(v[0]), cpu: Number(v[1]), mem: Number(v[2]), name: v[3] } })
            }
        }
    }
    Timer { interval: St.unfold ? 4000 : 15000; running: p.visible; repeat: true; triggeredOnStart: true; onTriggered: read.running = true }
    Timer { id: disarm; interval: 4000; onTriggered: p.armed = 0 }
    function ask(row) {
        if (armed !== row.pid) { armed = row.pid; disarm.restart(); return }
        // comprova que el número encara és el mateix procés
        Quickshell.execDetached(["sh", "-c", "[ \"$(cat /proc/$1/comm)\" = \"$2\" ] && kill -TERM \"$1\"", "sh", String(row.pid), row.name])
        armed = 0; again.restart()
    }
    Timer { id: again; interval: 600; onTriggered: read.running = true }
    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; text: "processos"; color: Theme.muted; font.pixelSize: 11 }
        Repeater { model: ["CPU", "RAM"]; Btn { required property string modelData; framed: true; implicitHeight: 24; label: modelData; on: p.by === modelData; onClicked: { p.armed = 0; p.by = modelData; read.running = true } } }
    }
    Repeater {
        model: p.rows
        Rectangle {
            id: row
            required property var modelData
            readonly property bool sure: p.armed === modelData.pid
            Layout.fillWidth: true; implicitHeight: 28; radius: 14
            color: sure ? Theme.deep : Theme.card; border.width: 1; border.color: sure ? Theme.hot : Theme.line
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 11; anchors.rightMargin: 3; spacing: 8
                T { Layout.fillWidth: true; text: row.sure ? "tancar " + row.modelData.name + "?" : row.modelData.name; font.pixelSize: 11 }
                T { text: (p.by === "CPU" ? row.modelData.cpu : row.modelData.mem).toFixed(1) + "%"; font.pixelSize: 11; font.bold: true }
                Btn { implicitHeight: 22; visible: !p.keep.includes(row.modelData.name); on: row.sure; icon: row.sure ? "󰄬" : "󰅖"; iconSize: 13; onClicked: p.ask(row.modelData) }
                Item { visible: p.keep.includes(row.modelData.name); implicitWidth: 28 }
            }
        }
    }
    T { Layout.fillWidth: true; text: p.by === "CPU" ? "100% = un nucli sencer" : "percentatge de la memòria total"; color: Theme.muted; font.pixelSize: 9 }
}
