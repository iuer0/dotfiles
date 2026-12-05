import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    property var cursors: []
    property real textScale: 1
    SCmd { command: ["sh", "-c", "for d in /usr/share/icons/* \"$HOME\"/.local/share/icons/* \"$HOME\"/.icons/*; do [ -d \"$d/cursors\" ] && basename \"$d\"; done | sort -u"]; onDone: t => p.cursors = t.trim().split("\n").filter(x => x && x !== "default").map(x => ({ v: x, t: x })) }
    SCmd { command: ["gsettings", "get", "org.gnome.desktop.interface", "text-scaling-factor"]; onDone: t => p.textScale = Number(t) || 1 }
    SHead { name: "paleta de colors del sistema" }
    GridLayout {
        Layout.fillWidth: true; columns: 3; columnSpacing: 10; rowSpacing: 10
        Repeater { model: Paletes.list; PaletteCard { Layout.fillWidth: true; Layout.preferredWidth: 1 } }
    }
    T { Layout.leftMargin: 4; Layout.fillWidth: true; font.pixelSize: 10; color: Theme.muted; wrapMode: Text.Wrap
        text: "La barra, els menús i el terminal canvien al moment; les aplicacions obertes (GTK, Qt, Spotify, Obsidian) en reobrir-les." }
    SHead { name: "punter" }
    SChoice { title: "Tema del punter"; options: p.cursors; value: Aj.cfg.cursor; onPicked: v => Aj.setCursor(v, Aj.cfg.cursorSize) }
    SChoice { title: "Mida del punter"; options: [20, 24, 32, 48].map(n => ({ v: n, t: n + " px" })); value: Aj.cfg.cursorSize; onPicked: v => Aj.setCursor(Aj.cfg.cursor, v) }
    SHead { name: "text i temes d'aplicacions" }
    SSlider { title: "Escala del text"; sub: "aplicacions GTK"; from: 0.8; to: 1.5; step: 0.05; unit: "×"; value: p.textScale
        onMoved: v => { p.textScale = v; Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "text-scaling-factor", String(v)]) } }
    SRow { title: "Aplicacions Qt / KDE"; sub: "estil, icones i tipografies"; Btn { framed: true; label: "obre qt6ct"; onClicked: St.run("exec qt6ct") } }
    SRow { title: "Aplicacions GTK"; sub: "tema, icones i tipografies"; Btn { framed: true; label: "obre nwg-look"; onClicked: St.run("exec nwg-look") } }
}
