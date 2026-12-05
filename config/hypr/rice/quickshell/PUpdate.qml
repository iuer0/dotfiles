import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    property string pending: "…"
    property string cache: "…"
    property string disk: "…"
    // tot el que demana contrasenya s'obre en un terminal: l'escrius tu
    function term(cmd) { Quickshell.execDetached(["kitty", "--title", "manteniment", "sh", "-c", cmd + "; echo; printf 'Prem Retorn per tancar '; read _"]) }
    SCmd { id: a; command: ["sh", "-c", "pacman -Qu 2>/dev/null | wc -l"]; onDone: t => p.pending = t.trim() }
    SCmd { command: ["sh", "-c", "du -sh /var/cache/pacman/pkg 2>/dev/null | cut -f1"]; onDone: t => p.cache = t.trim() }
    SCmd { command: ["sh", "-c", "df -h --output=avail,size / | tail -1 | awk '{print $1\" lliures de \"$2}'"]; onDone: t => p.disk = t.trim() }
    Timer { interval: 5000; running: true; repeat: true; onTriggered: a.again() }
    SHead { name: "actualitzacions" }
    SRow { title: "Sistema i AUR"; sub: p.pending === "0" ? "res pendent segons la darrera consulta" : p.pending + " paquets pendents"
        Btn { framed: true; on: true; icon: "󰚰"; label: "actualitza"; onClicked: p.term("paru -Syu") } }
    SRow { title: "Aplicacions Flatpak"; Btn { framed: true; label: "actualitza"; onClicked: p.term("flatpak update") } }
    SHead { name: "instantànies del sistema" }
    SRow { title: "Snapper"; sub: "punts de retorn de l'arrel; demanen contrasenya"
        Btn { framed: true; label: "llista"; onClicked: p.term("sudo snapper -c root list") }
        Btn { framed: true; icon: "󰐕"; label: "crea'n una"; onClicked: p.term("sudo snapper -c root create -d manual && sudo snapper -c root list | tail -3") } }
    SHead { name: "espai" }
    SRow { title: "Disc del sistema"; sub: p.disk }
    SRow { title: "Memòria cau de paquets"; sub: p.cache; Btn { framed: true; label: "neteja"; onClicked: p.term("paru -Sc") } }
}
