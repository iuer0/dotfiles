import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
PanelPage {
    id: b
    name: "battery"; title: "energia"; w: 320
    readonly property var dev: UPower.displayDevice
    readonly property real raw: dev?.percentage ?? 0
    readonly property int pc: Math.round(raw <= 1 ? raw * 100 : raw)
    function span(s) { return Math.floor(s / 3600) + " h " + Math.round((s % 3600) / 60) + " min" }
    RowLayout {
        spacing: 12
        T { text: b.pc + "%"; font.pixelSize: 30; font.bold: true }
        T { Layout.fillWidth: true; color: Theme.muted; font.pixelSize: 11
            text: !UPower.onBattery ? (b.dev?.timeToFull > 0 ? "carregant · " + b.span(b.dev.timeToFull) : "endollat") : (b.dev?.timeToEmpty > 0 ? "queden " + b.span(b.dev.timeToEmpty) : "amb bateria") }
    }
    Fader { Layout.fillWidth: true; icon: "󰃟"; value: St.bright / 100; onMoved: v => St.setBright(v) }
    Sec { name: "perfil d'energia" }
    Entry { icon: "󰌪"; title: "Estalvi"; on: PowerProfiles.profile === PowerProfile.PowerSaver; onClicked: PowerProfiles.profile = PowerProfile.PowerSaver }
    Entry { icon: "󰗑"; title: "Equilibri"; on: PowerProfiles.profile === PowerProfile.Balanced; onClicked: PowerProfiles.profile = PowerProfile.Balanced }
    Entry { visible: PowerProfiles.hasPerformanceProfile; icon: "󱓞"; title: "Potència"; on: PowerProfiles.profile === PowerProfile.Performance; onClicked: PowerProfiles.profile = PowerProfile.Performance }
}
