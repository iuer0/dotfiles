import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
SPage {
    id: p
    readonly property var ad: Bluetooth.defaultAdapter
    SSwitch { title: "Bluetooth"; on: p.ad?.enabled ?? false; onToggled: v => { if (p.ad) p.ad.enabled = v } }
    SSwitch { title: "Visible per a altres"; on: p.ad?.discoverable ?? false; onToggled: v => { if (p.ad) p.ad.discoverable = v } }
    SSwitch { title: "Cerca dispositius"; on: p.ad?.discovering ?? false; onToggled: v => { if (p.ad) p.ad.discovering = v } }
    Component.onDestruction: if (p.ad?.discovering) p.ad.discovering = false
    property string doomed: ""
    SHead { text: "dispositius" }
    SRow { visible: Bluetooth.devices.values.filter(d => d.name).length === 0; title: "Cap dispositiu"; sub: "activa «Cerca dispositius» i posa l'aparell en mode d'aparellament" }
    Repeater { model: Bluetooth.devices.values.filter(d => d.name).sort((x, y) => (y.connected - x.connected) || (y.paired - x.paired))
        SRow { id: row; required property var modelData; title: modelData.name
            sub: (modelData.pairing ? "aparellant…" : modelData.connected ? "connectat" : modelData.paired ? "aparellat" : "nou") + (modelData.connected && modelData.batteryAvailable ? " · bateria " + Math.round(modelData.battery * 100) + "%" : "")
            Btn { visible: !row.modelData.paired; framed: true; label: "aparella"; onClicked: row.modelData.pair() }
            Btn { visible: row.modelData.paired; framed: true; label: row.modelData.connected ? "desconnecta" : "connecta"; on: row.modelData.connected; onClicked: row.modelData.connected = !row.modelData.connected }
            Btn { visible: row.modelData.paired; framed: true; label: "de confiança"; on: row.modelData.trusted; onClicked: row.modelData.trusted = !row.modelData.trusted }
            Btn { visible: row.modelData.paired; framed: true; label: p.doomed === row.modelData.address ? "segur?" : "oblida"
                onClicked: { if (p.doomed === row.modelData.address) { p.doomed = ""; row.modelData.forget() } else p.doomed = row.modelData.address } } } }
    SRow { title: "Enviar i rebre fitxers"; sub: "encara es fa amb Blueman"; Btn { framed: true; label: "obre Blueman"; onClicked: St.run("exec blueman-manager") } }
}
