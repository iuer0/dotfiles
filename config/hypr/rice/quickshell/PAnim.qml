import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    SSwitch { title: "Animacions"; sub: "finestres, espais de treball i menús"; on: Aj.get("animations:enabled", true); onToggled: v => Aj.set("animations:enabled", v) }
    SChoice { title: "Velocitat"; options: [{ v: 0.5, t: "ràpida" }, { v: 1, t: "normal" }, { v: 1.7, t: "pausada" }]; value: Aj.cfg.speed; onPicked: v => Aj.setSpeed(v) }
    SChoice { title: "Refresc variable (VRR)"; options: [{ v: 0, t: "apagat" }, { v: 1, t: "sempre" }, { v: 2, t: "a pantalla completa" }]; value: Aj.get("misc:vrr", 0); onPicked: v => Aj.set("misc:vrr", v) }
}
