import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
// historial del porta-retalls (cliphist): clic = torna a copiar, creu = treu; les imatges es veuen en miniatura
// i es poden arrossegar a qualsevol aplicació (s'hi deixa el fitxer de la imatge sencera)
ColumnLayout {
    id: c
    spacing: 6
    property var items: []       // línies "id<tab>vista prèvia" de cliphist
    property int limit: 12       // quantes en mostra
    property string query: ""    // només les que contenen aquest text (el menú té cercador)
    property bool titled: true   // la capçalera "// porta-retalls" (el menú ja porta el seu títol)
    readonly property var shown: { const q = query.trim().toLowerCase(); return q ? items.filter(l => label(l).toLowerCase().includes(q)) : items }
    property bool closeOnCopy: false   // el menú es tanca en triar, com feia el de rofi
    function copy(line) { copied = line; flash.restart(); if (closeOnCopy) { St.open = ""; St.side = false } act("printf '%s' \"$1\" | cliphist decode | wl-copy", line) }
    property bool armed: false   // "esborra" demana un segon clic
    property string copied: ""
    readonly property bool hide: St.cfg.clipHide
    function refresh() { list.running = false; list.running = true }
    function act(script, line) { Quickshell.execDetached(["sh", "-c", script, "clip", line]); soon.restart() }
    readonly property string thumbs: Quickshell.env("HOME") + "/.cache/crom-clip"
    function isImage(line) { return line.indexOf("\t[[ binary data ") > 0 }
    function thumb(line) { return "file://" + thumbs + "/" + line.slice(0, line.indexOf("\t")) }
    function full(line) {
        const m = line.match(/ (\w+) \d+x\d+ \]\]$/), ext = m ? (m[1] === "jpeg" ? "jpg" : m[1]) : "png"
        return "file://" + thumbs + "/sencera/" + line.slice(0, line.indexOf("\t")) + "." + ext
    }
    function label(line) {
        const t = line.slice(line.indexOf("\t") + 1)
        const img = t.match(/^\[\[ binary data (.+?) (\w+) (\d+x\d+) \]\]$/)
        return img ? "imatge " + img[3].replace("x", "×") + " · " + img[1] : t
    }
    // bin/porta-retalls fa les miniatures de les imatges a ~/.cache/crom-clip/<id> i esborra les velles
    Process {
        id: list
        command: [St.rice + "/bin/porta-retalls", "llista", String(c.limit)]
        stdout: StdioCollector { onStreamFinished: c.items = text.split("\n").filter(x => x) }
    }
    // wl-paste avisa de cada còpia; s'espera un moment perquè cliphist l'hagi desada
    Process { running: c.visible; command: ["wl-paste", "--watch", "echo", "copiat"]; stdout: SplitParser { onRead: soon.restart() } }
    Timer { id: soon; interval: 350; onTriggered: c.refresh() }
    Timer { id: disarm; interval: 3000; onTriggered: c.armed = false }
    Timer { id: flash; interval: 1200; onTriggered: c.copied = "" }
    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: refresh()
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        T { Layout.fillWidth: true; text: c.titled ? "// porta-retalls" : c.shown.length + (c.shown.length === 1 ? " retall" : " retalls"); color: Theme.muted; font.pixelSize: 10 }
        Btn { framed: true; implicitHeight: 24; icon: c.hide ? "󰈉" : "󰈈"; on: c.hide; onClicked: St.cfg.clipHide = !St.cfg.clipHide }
        Btn { framed: true; implicitHeight: 24; label: c.armed ? "segur?" : "buida"; visible: c.items.length > 0
            onClicked: { if (!c.armed) { c.armed = true; disarm.restart(); return } c.armed = false; c.act("cliphist wipe", "") } }
    }
    ListView {
        id: view
        Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 5
        model: c.shown
        delegate: Rectangle {
            id: card
            required property string modelData
            readonly property bool img: c.isImage(modelData)
            width: view.width; height: img ? 76 : 34; radius: 13
            Behavior on color { ColorAnimation { duration: 140 } }
            color: m.pressed ? "#55ffffff" : m.containsMouse ? "#24ffffff" : Theme.card; border.width: 1; border.color: c.copied === modelData ? Theme.hot : m.containsMouse ? Theme.relief : Theme.line
            // miniatura: amagada també quan el porta-retalls està en mode privat
            Rectangle {
                id: pic
                visible: card.img; x: 6; anchors.verticalCenter: parent.verticalCenter; width: 92; height: parent.height - 12; radius: 9
                color: "#8c000000"; border.width: 1; border.color: Theme.line; clip: true
                Image {
                    anchors.fill: parent; anchors.margins: 1; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
                    sourceSize.width: 184; source: card.img ? c.thumb(card.modelData) : ""
                    visible: !(c.hide && !m.containsMouse)
                }
                Ic { anchors.centerIn: parent; text: "󰋩"; size: 18; color: Theme.muted; visible: c.hide && !m.containsMouse }
            }
            T {
                x: card.img ? pic.width + 18 : 13; anchors.verticalCenter: parent.verticalCenter; width: parent.width - x - 33; font.pixelSize: 11
                text: c.copied === card.modelData ? "copiat" : c.hide && !m.containsMouse ? "••••••••••••" : c.label(card.modelData)
            }
            // el que s'arrossega: la imatge sencera com a fitxer (Firefox, Discord, Dolphin… l'accepten com si la deixessis anar des d'una carpeta)
            Item {
                id: grab
                width: 1; height: 1
                Drag.active: card.img && m.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.CopyAction
                Drag.mimeData: card.img ? { "text/uri-list": c.full(card.modelData) + "\r\n" } : ({})
                Drag.imageSource: card.img ? c.thumb(card.modelData) : ""
                Drag.hotSpot.x: 46; Drag.hotSpot.y: 32
                Drag.onDragFinished: { x = 0; y = 0 }
            }
            MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true
                cursorShape: card.img ? (drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor) : Qt.PointingHandCursor
                drag.target: card.img ? grab : null; drag.threshold: 8
                onClicked: c.copy(card.modelData) }
            Item {
                anchors.right: parent.right; width: 34; height: parent.height; visible: m.containsMouse || x_.containsMouse
                Ic { anchors.centerIn: parent; text: "󰅖"; size: 13 }
                MouseArea { id: x_; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: c.act("printf '%s' \"$1\" | cliphist delete", card.modelData) }
            }
        }
        Empty { anchors.centerIn: parent; width: parent.width; visible: !c.shown.length; icon: "󰅌"; text: c.query ? "res trobat" : "res copiat"; hint: c.query ? "prova amb una altra paraula" : "el que copiïs apareixerà aquí" }
    }
}
