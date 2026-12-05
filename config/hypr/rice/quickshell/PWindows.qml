import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    SHead { text: "disposició" }
    SChoice { title: "Mosaic"; options: [{ v: "master", t: "principal + pila" }, { v: "dwindle", t: "espiral" }]; value: Aj.get("general:layout", "master"); onPicked: v => Aj.set("general:layout", v) }
    SSlider { title: "Amplada de la finestra principal"; from: 0.3; to: 0.7; step: 0.05; value: Aj.get("master:mfact", 0.5); onMoved: v => Aj.set("master:mfact", v) }
    SSlider { title: "Separació entre finestres"; from: 0; to: 20; unit: " px"; value: Aj.get("general:gaps_in", 5); onMoved: v => Aj.set("general:gaps_in", v) }
    SSlider { title: "Marge amb la pantalla"; from: 0; to: 40; unit: " px"; value: Aj.get("general:gaps_out", 10); onMoved: v => Aj.set("general:gaps_out", v) }
    SHead { text: "aspecte" }
    SSlider { title: "Gruix de la vora"; from: 0; to: 5; unit: " px"; value: Aj.get("general:border_size", 1); onMoved: v => Aj.set("general:border_size", v) }
    SSlider { title: "Arrodoniment de les finestres"; sub: "0 = cantonades rectes"; from: 0; to: 20; unit: " px"; value: Aj.get("decoration:rounding", 0); onMoved: v => Aj.set("decoration:rounding", v) }
    SSlider { title: "Opacitat de la finestra activa"; from: 0.6; to: 1; step: 0.05; value: Aj.get("decoration:active_opacity", 1); onMoved: v => Aj.set("decoration:active_opacity", v) }
    SSlider { title: "Opacitat de les inactives"; from: 0.6; to: 1; step: 0.05; value: Aj.get("decoration:inactive_opacity", 1); onMoved: v => Aj.set("decoration:inactive_opacity", v) }
    SSwitch { title: "Desenfocament"; sub: "darrere dels menús i terminals; apagar-lo estalvia GPU"; on: Aj.get("decoration:blur:enabled", true); onToggled: v => Aj.set("decoration:blur:enabled", v) }
    SSlider { title: "Radi del desenfocament"; from: 1; to: 12; value: Aj.get("decoration:blur:size", 6); onMoved: v => Aj.set("decoration:blur:size", v) }
    SSlider { title: "Passades del desenfocament"; from: 1; to: 5; value: Aj.get("decoration:blur:passes", 3); onMoved: v => Aj.set("decoration:blur:passes", v) }
    SSwitch { title: "Ombres"; on: Aj.get("decoration:shadow:enabled", true); onToggled: v => Aj.set("decoration:shadow:enabled", v) }
    SRow { title: "Valors originals"; sub: "desfà els canvis d'aquesta pàgina"
        Btn { framed: true; label: "restableix"; onClicked: Aj.resetKeys(["general:layout", "master:mfact", "general:gaps_in", "general:gaps_out", "general:border_size", "decoration:rounding", "decoration:active_opacity", "decoration:inactive_opacity", "decoration:blur:enabled", "decoration:blur:size", "decoration:blur:passes", "decoration:shadow:enabled"]) } }
}
