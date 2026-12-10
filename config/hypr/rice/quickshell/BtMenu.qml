import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
PanelPage {
    id: b
    name: "bt"; title: "bluetooth"; w: 320
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices.values.filter(d => d.paired || d.connected).sort((x, y) => (y.connected - x.connected) || x.name.localeCompare(y.name))
    function symbol(i) { return i.includes("audio") || i.includes("head") ? "󰋋" : i.includes("mouse") ? "󰍽" : i.includes("keyboard") ? "󰌌" : i.includes("phone") ? "󰄜" : i.includes("gaming") ? "󰊗" : "󰂯" }
    PageSwitch { icon: b.adapter?.enabled ? "󰂯" : "󰂲"; title: "Bluetooth"; sub: b.adapter?.enabled ? "activat" : "apagat"; on: b.adapter?.enabled ?? false; onClicked: if (b.adapter) b.adapter.enabled = !b.adapter.enabled }
    Sec { visible: b.adapter?.enabled ?? false; name: "dispositius" }
    Empty { visible: (b.adapter?.enabled ?? false) && b.devices.length === 0; icon: "󰂲"; text: "cap dispositiu aparellat"; hint: "posa l'aparell en mode d'aparellament i obre la gestió" }
    Repeater {
        model: b.adapter?.enabled ? b.devices : []
        Entry {
            required property var modelData
            icon: b.symbol(modelData.icon ?? ""); title: modelData.name; on: modelData.connected
            detail: modelData.connected && modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : modelData.connected ? "connectat" : ""
            onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
        }
    }
    Btn { Layout.fillWidth: true; framed: true; icon: "󰐕"; label: "aparella o gestiona"; onClicked: Aj.show("bt") }
}
