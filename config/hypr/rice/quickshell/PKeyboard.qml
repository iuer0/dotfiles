import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    readonly property string cur: Aj.get("input:kb_layout", "es") + "|" + Aj.get("input:kb_variant", "")
    SChoice {
        title: "Distribució"
        options: [{ v: "es|", t: "Espanyol" }, { v: "es|cat", t: "Català" }, { v: "us|", t: "Anglès (EUA)" }, { v: "us|intl", t: "Anglès internacional" }, { v: "gb|", t: "Anglès (R.U.)" }, { v: "fr|", t: "Francès" }, { v: "de|", t: "Alemany" }, { v: "es,us|", t: "Espanyol + Anglès (Alt+Maj)" }]
        value: p.cur
        onPicked: v => { const [l, va] = v.split("|"); Aj.set("input:kb_variant", va); Aj.set("input:kb_layout", l); Aj.set("input:kb_options", l.includes(",") ? "grp:alt_shift_toggle" : "") }
    }
    SSlider { title: "Retard de repetició"; from: 150; to: 1000; step: 25; unit: " ms"; value: Aj.get("input:repeat_delay", 600); onMoved: v => Aj.set("input:repeat_delay", v) }
    SSlider { title: "Velocitat de repetició"; from: 10; to: 70; step: 1; unit: "/s"; value: Aj.get("input:repeat_rate", 25); onMoved: v => Aj.set("input:repeat_rate", v) }
    SSwitch { title: "Bloq Num activat en entrar"; on: Aj.get("input:numlock_by_default", false); onToggled: v => Aj.set("input:numlock_by_default", v) }
    SHead { name: "prova-ho aquí" }
    SField { hint: "escriu per provar el teclat…" }
}
