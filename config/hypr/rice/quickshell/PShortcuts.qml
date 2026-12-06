import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    property var all: []
    SCmd { command: ["sed", "-n", "/<<'L'$/,/^L$/{//!p}", St.rice + "/../scripts/ajuda.sh"]; onDone: t => p.all = t.trim().split("\n").filter(l => l.trim() && !l.startsWith("## ")).map(l => l.split(/\s{2,}/)) }
    SField { id: q; hint: "cerca una drecera…" }
    Repeater {
        model: p.all.filter(r => r.join(" ").toLowerCase().includes(q.text.toLowerCase()))
        SRow { required property var modelData; title: modelData.slice(1).join(" "); implicitHeight: 40
            Rectangle { implicitWidth: key.implicitWidth + 20; implicitHeight: 24; radius: 12; color: "#8c000000"; border.width: 1; border.color: "#66ffffff"
                T { id: key; anchors.centerIn: parent; text: modelData[0]; font.pixelSize: 10 } } }
    }
    SRow { title: "Canviar dreceres"; sub: "es defineixen a hyprland.lua"
        Btn { framed: true; label: "obre el fitxer"; onClicked: St.run("exec kitty -e ${EDITOR:-nano} '" + St.rice + "/../hyprland.lua'") } }
}
