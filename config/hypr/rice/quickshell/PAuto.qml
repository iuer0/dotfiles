import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    function add(t) { t = t.trim(); if (!t) return; Aj.cfg.autostart = (Aj.cfg.autostart || []).concat([t]); Aj.save(); field.text = "" }
    function remove(i) { Aj.cfg.autostart = Aj.cfg.autostart.filter((x, j) => j !== i); Aj.save() }
    SHead { name: "afegeix una ordre que s'executi en entrar" }
    RowLayout { Layout.fillWidth: true; spacing: 8
        SField { id: field; hint: "per exemple: discord --start-minimized"; onAccepted: t => p.add(t) }
        Btn { framed: true; icon: "󰐕"; label: "afegeix"; onClicked: p.add(field.text) } }
    Repeater { model: Aj.cfg.autostart
        SRow { required property string modelData; required property int index; title: modelData; Btn { framed: true; icon: "󰆴"; onClicked: p.remove(index) } } }
    SHead { name: "o tria una aplicació" }
    SField { id: q; hint: "cerca…" }
    Repeater { model: q.text.length < 2 ? [] : DesktopEntries.applications.values.filter(a => !a.noDisplay && a.name.toLowerCase().includes(q.text.toLowerCase())).slice(0, 6)
        SRow { required property var modelData; title: modelData.name; Btn { framed: true; label: "afegeix"; onClicked: { p.add("gtk-launch " + modelData.id); q.text = "" } } } }
    SRow { title: "El que ja arrenca amb l'escriptori"; sub: "barra i fons, notificacions, xarxa, bluetooth, discos, claus, repòs i porta-retalls (hyprland.lua)" }
}
