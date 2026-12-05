import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    SHead { name: "fons" }
    SRow { title: "Imatge de fons"; sub: St.cfg.wall.split("/").pop()
        Btn { framed: true; label: "obre aparença"; onClicked: { Aj.open = false; St.open = "walls" } } }
    SHead { name: "ginys de l'escriptori" }
    Repeater {
        model: St.widgets
        SSwitch { required property var modelData; title: modelData.t.charAt(0).toUpperCase() + modelData.t.slice(1); on: St.cfg[modelData.k]; onToggled: v => St.cfg[modelData.k] = v }
    }
    SRow { title: "Usuari de GitHub"; sub: "per al giny; només es llegeix el perfil públic"; SField { Layout.fillWidth: false; text: St.cfg.github; hint: "cap"; onAccepted: t => St.cfg.github = t.trim() } }
    SRow { title: "Horari de classe"; sub: "una classe per línia"; Btn { framed: true; label: "edita"; onClicked: Quickshell.execDetached(["kate", St.rice + "/quickshell/horari.txt"]) } }
    SChoice { title: "Columnes de la graella"; sub: "amb més columnes, ginys més petits"; options: [4, 5, 6].map(n => ({ v: n, t: n + " columnes" })); value: St.cfg.ncols; onPicked: v => St.cfg.ncols = v }
    SRow { title: "Posició dels ginys"; sub: "arrossega'ls en mode edició"
        Btn { framed: true; label: "mode edició"; onClicked: { Aj.open = false; St.open = "settings" } } }
    SHead { name: "barra" }
    Repeater {
        model: [{ k: "barApps", t: "Icones de les apps als espais" }, { k: "barUpdates", t: "Actualitzacions pendents" }, { k: "barSys", t: "CPU, RAM i temperatura" }, { k: "barNet", t: "Velocitat de la xarxa" }, { k: "barCount", t: "Nombre de notificacions" }]
        SSwitch { required property var modelData; title: modelData.t; on: St.cfg[modelData.k]; onToggled: v => St.cfg[modelData.k] = v }
    }
    SSwitch { title: "Música a la barra"; on: St.cfg.barMedia; onToggled: v => St.cfg.barMedia = v }
    SSwitch { title: "Safata d'aplicacions"; on: St.cfg.barTray; onToggled: v => St.cfg.barTray = v }
    SSwitch { title: "Indicador de teclat"; on: St.cfg.barKeyboard; onToggled: v => St.cfg.barKeyboard = v }
    SHead { name: "temps" }
    SRow { title: "Ciutat"; sub: "s'envia a open-meteo.com; prem Retorn"; SField { Layout.fillWidth: false; text: St.cfg.city; hint: "cap"; onAccepted: t => { St.cfg.city = t; St.refreshWeather() } } }
}
