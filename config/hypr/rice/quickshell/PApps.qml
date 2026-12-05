import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    readonly property var kinds: [
        { t: "Navegador web", mimes: ["x-scheme-handler/https", "x-scheme-handler/http", "text/html"] },
        { t: "Gestor de fitxers", mimes: ["inode/directory"] },
        { t: "Editor de text", mimes: ["text/plain"] },
        { t: "Visor d'imatges", mimes: ["image/png", "image/jpeg", "image/webp", "image/gif"] },
        { t: "Reproductor de vídeo", mimes: ["video/mp4", "video/x-matroska", "video/webm"] },
        { t: "Reproductor de música", mimes: ["audio/mpeg", "audio/flac", "audio/ogg"] },
        { t: "Documents PDF", mimes: ["application/pdf"] }]
    Repeater {
        model: p.kinds
        SChoice {
            id: k
            required property var modelData
            property var ids: []
            title: modelData.t
            function name(id) { return DesktopEntries.byId(id.replace(/\.desktop$/, ""))?.name ?? id.replace(/\.desktop$/, "") }
            options: ids.map(i => ({ v: i, t: name(i) }))
            SCmd { id: c; command: ["gio", "mime", k.modelData.mimes[0]]
                onDone: t => { const m = t.match(/Default application for [^:]*: (\S+)/); k.value = m ? m[1] : ""; k.ids = (t.match(/^\t\S+\.desktop$/gm) || []).map(s => s.trim()).filter((x, i, a) => a.indexOf(x) === i) } }
            Timer { id: later; interval: 600; onTriggered: c.again() }
            onPicked: v => { Quickshell.execDetached(["xdg-mime", "default", v].concat(modelData.mimes)); later.restart() }
        }
    }
}
