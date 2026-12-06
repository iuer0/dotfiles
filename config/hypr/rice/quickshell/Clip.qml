import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
// historial del porta-retalls (cliphist): clic = torna a copiar, creu = treu
ColumnLayout {
    id: c
    spacing: 6
    property var items: []       // línies "id<tab>vista prèvia" de cliphist
    property bool armed: false   // "esborra" demana un segon clic
    property string copied: ""
    readonly property bool hide: St.cfg.clipHide
    function refresh() { list.running = false; list.running = true }
    function act(script, line) { Quickshell.execDetached(["sh", "-c", script, "clip", line]); soon.restart() }
    function label(line) {
        const t = line.slice(line.indexOf("\t") + 1)
        const img = t.match(/^\[\[ binary data (.+?) (\w+) (\d+x\d+) \]\]$/)
        return img ? "󰋩  imatge " + img[3].replace("x", "×") + " · " + img[1] : t
    }
    Process { id: list; command: ["sh", "-c", "cliphist list | head -n 12"]; stdout: StdioCollector { onStreamFinished: c.items = text.split("\n").filter(x => x) } }
    // wl-paste avisa de cada còpia; s'espera un moment perquè cliphist l'hagi desada
    Process { running: c.visible; command: ["wl-paste", "--watch", "echo", "copiat"]; stdout: SplitParser { onRead: soon.restart() } }
    Timer { id: soon; interval: 350; onTriggered: c.refresh() }
    Timer { id: disarm; interval: 3000; onTriggered: c.armed = false }
    Timer { id: flash; interval: 1200; onTriggered: c.copied = "" }
    onVisibleChanged: if (visible) refresh()
    Component.onCompleted: refresh()
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        T { Layout.fillWidth: true; text: "// porta-retalls"; color: Theme.muted; font.pixelSize: 10 }
        Btn { framed: true; implicitHeight: 24; icon: c.hide ? "󰈉" : "󰈈"; on: c.hide; onClicked: St.cfg.clipHide = !St.cfg.clipHide }
        Btn { framed: true; implicitHeight: 24; label: c.armed ? "segur?" : "buida"; visible: c.items.length > 0
            onClicked: { if (!c.armed) { c.armed = true; disarm.restart(); return } c.armed = false; c.act("cliphist wipe", "") } }
    }
    ListView {
        id: view
        Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 5
        model: c.items
        delegate: Rectangle {
            id: card
            required property string modelData
            width: view.width; height: 34; radius: 13
            Behavior on color { ColorAnimation { duration: 140 } }
            color: m.pressed ? "#55ffffff" : m.containsMouse ? "#24ffffff" : Theme.card; border.width: 1; border.color: c.copied === modelData ? Theme.hot : m.containsMouse ? Theme.relief : Theme.line
            T {
                x: 13; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 46; font.pixelSize: 11
                text: c.copied === card.modelData ? "copiat" : c.hide && !m.containsMouse ? "••••••••••••" : c.label(card.modelData)
            }
            MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: { c.copied = card.modelData; flash.restart(); c.act("printf '%s' \"$1\" | cliphist decode | wl-copy", card.modelData) } }
            Item {
                anchors.right: parent.right; width: 34; height: parent.height; visible: m.containsMouse || x_.containsMouse
                Ic { anchors.centerIn: parent; text: "󰅖"; size: 13 }
                MouseArea { id: x_; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: c.act("printf '%s' \"$1\" | cliphist delete", card.modelData) }
            }
        }
        Empty { anchors.centerIn: parent; width: parent.width; visible: !c.items.length; icon: "󰅌"; text: "res copiat"; hint: "el que copiïs apareixerà aquí" }
    }
}
