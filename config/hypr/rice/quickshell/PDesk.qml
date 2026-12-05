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
        model: [{ k: "wClock", t: "Rellotge" }, { k: "wMusic", t: "Música" }, { k: "wWeather", t: "Temps" }, { k: "wGauges", t: "Indicadors CPU, GPU i RAM" }, { k: "wLevels", t: "Nivells" }, { k: "wCalendar", t: "Calendari" }, { k: "wNotes", t: "Notificacions" }, { k: "wClip", t: "Porta-retalls" }]
        SSwitch { required property var modelData; title: modelData.t; on: St.cfg[modelData.k]; onToggled: v => St.cfg[modelData.k] = v }
    }
    SRow { title: "Posició dels ginys"; sub: "arrossega'ls en mode edició"
        Btn { framed: true; label: "mode edició"; onClicked: { Aj.open = false; St.open = "settings" } } }
    SHead { name: "barra" }
    SSwitch { title: "Música a la barra"; on: St.cfg.barMedia; onToggled: v => St.cfg.barMedia = v }
    SSwitch { title: "Safata d'aplicacions"; on: St.cfg.barTray; onToggled: v => St.cfg.barTray = v }
    SSwitch { title: "Indicador de teclat"; on: St.cfg.barKeyboard; onToggled: v => St.cfg.barKeyboard = v }
    SHead { name: "temps" }
    SRow { title: "Ciutat"; sub: "s'envia a open-meteo.com; prem Retorn"; SField { Layout.fillWidth: false; text: St.cfg.city; hint: "cap"; onAccepted: t => { St.cfg.city = t; St.refreshWeather() } } }
}
