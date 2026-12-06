import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
SPage {
    id: p
    property var parts: []
    property var printers: []
    SCmd { id: c; command: ["lsblk", "-J", "-p", "-o", "NAME,LABEL,SIZE,FSTYPE,MOUNTPOINTS,HOTPLUG"]
        onDone: t => { const out = []; const walk = l => l.forEach(d => { if (d.fstype && d.fstype !== "swap" && !/crypto|LVM/.test(d.fstype)) { const mp = (d.mountpoints ?? []).filter(x => x); d.mountpoint = mp.includes("/") ? "/" : mp.includes("/home") ? "/home" : (mp[0] ?? null); out.push(d) } if (d.children) walk(d.children) }); walk(JSON.parse(t).blockdevices); p.parts = out } }
    SCmd { command: ["sh", "-c", "timeout 2 lpstat -e 2>/dev/null"]; onDone: t => p.printers = t.trim().split("\n").filter(x => x) }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: c.again() }
    SHead { name: "discos" }
    Repeater { model: p.parts
        SRow { required property var modelData; title: (modelData.label || modelData.name) + "  ·  " + modelData.size; sub: modelData.fstype + " · " + (modelData.mountpoint || "no muntat")
            // internal partitions are only listed; mounting buttons are for plugged-in drives
            Btn { visible: modelData.hotplug === true; framed: true; label: modelData.mountpoint ? "expulsa" : "munta"; onClicked: Quickshell.execDetached(["udisksctl", modelData.mountpoint ? "unmount" : "mount", "-b", modelData.name]) } } }
    SHead { name: "impressores" }
    Repeater { model: p.printers; SRow { required property string modelData; title: modelData } }
    SRow { title: p.printers.length ? "Gestió d'impressores" : "No hi ha cap impressora configurada"; Btn { framed: true; label: "obre el gestor"; onClicked: St.run("exec system-config-printer") } }
}
