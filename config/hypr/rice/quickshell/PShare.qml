import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    readonly property var s: Aj.cfg.share || ({})
    // la carpeta d'imatges del sistema, en el seu idioma (bin/imatges)
    property string shots: ""
    SCmd { command: [St.rice + "/bin/imatges"]; onDone: t => p.shots = t.trim() + "/Captures" }
    property bool doomed: false
    // primer es tanca aquesta finestra, perquè no surti a la captura
    function shoot(args) { Aj.open = false; St.run("sleep 0.6; exec '" + St.rice + "/bin/captura' " + args) }
    SHead { name: "compartir pantalla" }
    SRow { title: "Selector de pantalla"; sub: "surt quan Discord, el navegador o l'OBS demanen veure l'escriptori"
        Btn { framed: true; icon: "󰐊"; label: "prova'l"; onClicked: Quickshell.execDetached([St.rice + "/bin/compartir"]) } }
    SChoice { title: "Fotogrames per segon"; sub: "màxim del que es comparteix; canviar-ho talla el que s'estigui compartint"
        options: [30, 60, 120].map(n => ({ v: n, t: n + " fps" })); value: p.s.fps ?? 120; onPicked: v => Aj.setShare("fps", v) }
    SSwitch { title: "Recorda la tria"; sub: "marca per defecte que l'aplicació no ho torni a preguntar"; on: p.s.token ?? false; onToggled: v => Aj.setShare("token", v) }
    SRow { title: "Si no es pot compartir"; sub: "reinicia el portal d'escriptori"
        Btn { framed: true; label: "reinicia"; onClicked: St.run("systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal") } }
    SHead { name: "captures de pantalla" }
    SRow { title: "Capturar i editar"; sub: "Impr Pant · retalla, dibuixa, encercla i prem Retorn"
        Btn { framed: true; on: true; icon: "󰏫"; label: "ara"; onClicked: p.shoot("editar") }
        Btn { framed: true; icon: "󰔛"; label: "en 5 s"; onClicked: p.shoot("editar 5") } }
    SRow { title: "Captura ràpida, sense editar"; sub: "Ctrl + Impr Pant: regió · Maj + Impr Pant: pantalla"
        Btn { framed: true; icon: "󰆞"; label: "regió"; onClicked: p.shoot("regio") }
        Btn { framed: true; icon: "󰖯"; label: "finestra"; onClicked: p.shoot("finestra") }
        Btn { framed: true; icon: "󰍹"; label: "pantalla"; onClicked: p.shoot("pantalla") } }
    SRow { title: "Carpeta de captures"; sub: p.shots.replace(Quickshell.env("HOME") + "/", "~/"); Btn { framed: true; label: "obre-la"; enabled: p.shots !== ""; onClicked: Quickshell.execDetached(["sh", "-c", "mkdir -p \"$1\" && exec xdg-open \"$1\"", "sh", p.shots]) } }
    SHead { name: "porta-retalls" }
    SRow { title: "Historial del porta-retalls"; sub: "Super + Maj + V"
        Btn { framed: true; label: p.doomed ? "segur?" : "esborra'l"; onClicked: { if (!p.doomed) { p.doomed = true; return } p.doomed = false; Quickshell.execDetached(["cliphist", "wipe"]) } } }
}
