import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    property var rows: []
    property var gpus: []
    SCmd { command: ["sh", "-c", "lspci | awk -F': ' '/VGA|3D controller|Display controller/{sub(/ \\(rev.*/, \"\", $2); print \"Gràfica|\" $2}'"]; onDone: t => p.gpus = t.trim().split("\n").map(l => l.split("|")) }
    SCmd { command: ["sh", "-c", ". /etc/os-release; echo \"Sistema|$PRETTY_NAME\"; echo \"Nucli|$(uname -r)\"; echo \"Hyprland|$(hyprctl version -j | sed -n 's/.*\"version\": *\"\\([^\"]*\\)\".*/\\1/p')\"; echo \"Equip|$(cat /sys/class/dmi/id/product_name)\"; echo \"Processador|$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo)\"; echo \"Memòria|$(free -h | awk '/^Mem/{print $2}')\"; echo \"Disc|$(df -h --output=used,size / | tail -1 | awk '{print $1\" de \"$2}')\"; echo \"Engegat|$(awk '{s=int($1); d=int(s/86400); printf \"%s%d h %d min\", (d ? d \" d \" : \"\"), int(s%86400/3600), int(s%3600/60)}' /proc/uptime)\"; echo \"Usuari|$(id -un)@$(uname -n)\""]
        onDone: t => p.rows = t.trim().split("\n").map(l => l.split("|")) }
    Repeater { model: p.rows.concat(p.gpus)
        SRow { required property var modelData; title: modelData[0]; T { text: modelData[1] || "—"; font.pixelSize: 11; Layout.maximumWidth: 440 } } }
    SRow { title: "Contrasenya de l'usuari"; sub: "l'escrius tu en un terminal"; Btn { framed: true; label: "canvia-la"; onClicked: St.run("exec kitty -e passwd") } }
}
