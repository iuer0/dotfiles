import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    SSwitch { title: "No molestar"; sub: "amaga els avisos emergents"; on: St.dnd; onToggled: v => St.toggleDnd() }
    SRow { title: "Centre de notificacions"; sub: "Super + N"; Btn { framed: true; label: "obre'l"; onClicked: St.run("swaync-client -t -sw") } }
    SRow { title: "Notificació de prova"; Btn { framed: true; label: "envia"; onClicked: Quickshell.execDetached(["notify-send", "Prova", "Així es veuen les notificacions."]) } }
    SRow { title: "Esborra totes les notificacions"; Btn { framed: true; label: "esborra"; onClicked: St.run("swaync-client -C -sw") } }
}
