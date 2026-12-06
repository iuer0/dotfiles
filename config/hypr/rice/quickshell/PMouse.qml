import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    SHead { name: "ratolí" }
    SSlider { title: "Velocitat del punter"; from: -1; to: 1; step: 0.05; value: Aj.get("input:sensitivity", 0); onMoved: v => Aj.set("input:sensitivity", v) }
    SChoice { title: "Acceleració"; options: [{ v: "", t: "predeterminada" }, { v: "adaptive", t: "adaptativa" }, { v: "flat", t: "plana (sense)" }]; value: Aj.get("input:accel_profile", ""); onPicked: v => Aj.set("input:accel_profile", v) }
    SSwitch { title: "Mode esquerrà"; sub: "intercanvia els botons"; on: Aj.get("input:left_handed", false); onToggled: v => Aj.set("input:left_handed", v) }
    SSwitch { title: "Desplaçament natural"; sub: "roda del ratolí"; on: Aj.get("input:natural_scroll", false); onToggled: v => Aj.set("input:natural_scroll", v) }
    SChoice { title: "Focus de les finestres"; options: [{ v: 1, t: "segueix el punter" }, { v: 0, t: "només en clicar" }]; value: Aj.get("input:follow_mouse", 1); onPicked: v => Aj.set("input:follow_mouse", v) }
    SHead { name: "panell tàctil" }
    SSlider { title: "Velocitat del punter"; sub: "independent de la del ratolí"; from: -1; to: 1; step: 0.05; value: Aj.cfg.padSens; onMoved: v => Aj.setPad(v) }
    SSwitch { title: "Desplaçament natural"; on: Aj.get("input:touchpad:natural_scroll", true); onToggled: v => Aj.set("input:touchpad:natural_scroll", v) }
    SSwitch { title: "Toc per clicar"; on: Aj.get("input:touchpad:tap_to_click", true); onToggled: v => Aj.set("input:touchpad:tap_to_click", v) }
    SSwitch { title: "Desactiva'l mentre escrius"; on: Aj.get("input:touchpad:disable_while_typing", true); onToggled: v => Aj.set("input:touchpad:disable_while_typing", v) }
    SSlider { title: "Velocitat de desplaçament"; from: 0.1; to: 2; step: 0.1; unit: "×"; value: Aj.get("input:touchpad:scroll_factor", 1); onMoved: v => Aj.set("input:touchpad:scroll_factor", v) }
}
