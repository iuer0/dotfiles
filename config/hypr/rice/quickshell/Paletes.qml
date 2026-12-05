pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
// les paletes del sistema (rice/paletes.json), quina hi ha posada i com canviar-la (rice/bin/paleta)
Singleton {
    id: p
    readonly property string rice: Quickshell.shellDir + "/.."
    property var list: []
    property string actual: "posta"
    property string wanted: ""      // la darrera que s'ha demanat
    readonly property bool busy: wanted !== "" && wanted !== actual
    // ordre cromàtic pel color principal: rosa, terracota, taronja, groc, verd, blau, lila; els grisos al final
    function chroma(x) {
        const c = Qt.color(x.colors[1])
        return c.hslSaturation < 0.12 ? 2 : ((c.hslHue + 20 / 360) % 1)
    }
    function apply(id) { if (id !== (wanted || actual)) St.sound("paleta-posa"); wanted = id; run() }
    function step(n) {
        const i = list.findIndex(x => x.id === (wanted || actual))
        if (i >= 0) apply(list[(i + n + list.length) % list.length].id)
    }
    function run() {                // d'una en una: si se'n demana una altra mentrestant, va després
        if (job.running || !busy) return
        job.command = [rice + "/bin/paleta", wanted]
        job.running = true
    }
    Process { id: job; onExited: code => { if (code !== 0 || job.command[1] === p.wanted) p.wanted = ""; else p.run() } }
    FileView { path: p.rice + "/paletes.json"; watchChanges: true; onFileChanged: reload(); onLoaded: p.list = JSON.parse(text()).sort((a, b) => p.chroma(a) - p.chroma(b)) }
    FileView { path: p.rice + "/paletes-estat/actual"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoaded: if (text().trim()) p.actual = text().trim() }
}
