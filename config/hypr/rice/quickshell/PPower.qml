import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
SPage {
    id: p
    readonly property var bat: UPower.displayDevice
    readonly property real raw: bat?.percentage ?? 0
    readonly property var times: [0, 120, 300, 600, 900, 1800, 3600].map(s => ({ v: s, t: s ? (s / 60) + " min" : "mai" }))
    function idle(k, d) { const v = (Aj.cfg.idle || {})[k]; return v === undefined ? d : v }
    SRow { title: "Bateria"; sub: UPower.onBattery ? "descarregant-se" : "endollat"; T { text: Math.round(p.raw <= 1 ? p.raw * 100 : p.raw) + "%"; font.pixelSize: 18; font.bold: true } }
    SChoice { title: "Perfil d'energia"; options: [{ v: PowerProfile.PowerSaver, t: "Estalvi" }, { v: PowerProfile.Balanced, t: "Equilibri" }, { v: PowerProfile.Performance, t: "Potència" }]; value: PowerProfiles.profile; onPicked: v => PowerProfiles.profile = v }
    SSwitch { title: "Cafeïna"; sub: "l'ordinador no s'adorm"; on: St.caffeine; onToggled: v => St.caffeine = v }
    SHead { text: "quan no fas res" }
    SChoice { title: "Bloqueja la sessió"; options: p.times; value: p.idle("lock", 600); onPicked: v => Aj.setIdle("lock", v) }
    SChoice { title: "Apaga la pantalla"; options: p.times.concat([{ v: 660, t: "11 min" }]).sort((a, b) => a.v - b.v); value: p.idle("off", 660); onPicked: v => Aj.setIdle("off", v) }
    SChoice { title: "Suspèn l'ordinador"; options: p.times; value: p.idle("suspend", 1800); onPicked: v => Aj.setIdle("suspend", v) }
    SRow { title: "Pantalla de bloqueig"; sub: "Super + L"; Btn { framed: true; label: "bloqueja ara"; onClicked: St.run("loginctl lock-session") } }
}
