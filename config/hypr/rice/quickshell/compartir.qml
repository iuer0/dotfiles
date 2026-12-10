//@ pragma UseQApplication
//@ pragma IconTheme Tela-circle-sunset-dark
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
// Selector de "compartir pantalla" del portal (xdg-desktop-portal-hyprland, custom_picker_binary).
// L'obre rice/bin/compartir; la resposta es deixa a $CROM_DIR/resposta amb el format que espera el portal.
ShellRoot {
    id: s
    readonly property string dir: Quickshell.env("CROM_DIR") || ""
    property bool remember: Quickshell.env("CROM_ALLOW") === "1"
    property string tab: "screen"
    property var pick: null        // { kind, key }
    property bool shotsDone: false
    property bool hidden: false

    // llistes que passa el portal; en prova (sense portal) es fan amb el que hi ha a la sessió
    readonly property bool fromPortal: Quickshell.env("XDPH_OUTPUT_SHARING_LIST") != null
    function until(o, sep) { const i = o.s.indexOf(sep); if (i < 0) return null; const r = o.s.slice(0, i); o.s = o.s.slice(i + sep.length); return r }
    // els noms porten la llargada en bytes
    function counted(o) {
        const n = Number(until(o, ":")); if (!Number.isInteger(n)) return null
        let i = 0, b = 0
        while (i < o.s.length && b < n) { const c = o.s.codePointAt(i); b += c < 128 ? 1 : c < 2048 ? 2 : c < 65536 ? 3 : 4; i += c > 65535 ? 2 : 1 }
        const r = o.s.slice(0, i); o.s = o.s.slice(i); return r
    }
    readonly property var screens: Quickshell.screens.map(x => ({ key: x.name, title: x.name, sub: x.width + " × " + x.height, screen: x }))
    readonly property var windows: {
        const tops = Hyprland.toplevels.values
        if (!fromPortal) return tops.map(t => ({ key: t.address, title: t.title, sub: t.lastIpcObject?.class ?? t.wayland?.appId ?? "", top: t.wayland }))
        const o = { s: Quickshell.env("XDPH_WINDOW_SHARING_LIST") || "" }, out = []
        for (;;) {
            const id = until(o, "[HC>]"), cls = until(o, "[HT>]"), title = until(o, "[HE>]"), addr = until(o, "[HA>]")
            if (addr === null) break
            const hex = Number(addr).toString(16)
            const t = tops.find(x => x.address === hex) ?? tops.find(x => x.title === title && x.wayland?.appId === cls)
            out.push({ key: id, title: title, sub: cls, top: t?.wayland ?? null })
        }
        return out
    }
    readonly property var spaces: {
        const o = { s: Quickshell.env("XDPH_WORKSPACE_SHARING_LIST_V3") || "" }, out = []
        while (o.s.length) {
            const id = until(o, "[HN>]"), name = id === null ? null : counted(o)
            if (name === null || until(o, "[HM>]") === null) break
            const count = Number(until(o, ":")), outs = []
            for (let i = 0; i < count; i++) outs.push(counted(o))
            if (until(o, "[HE>]") === null) break
            out.push({ key: id, title: "Espai " + name, sub: outs.join(", ") })
        }
        return out
    }
    readonly property var tabs: [{ id: "screen", i: "󰍹", t: "pantalles", n: screens.length }, { id: "window", i: "󰖯", t: "finestres", n: windows.length }]
        .concat(spaces.length ? [{ id: "workspace-id", i: "󰕰", t: "espais", n: spaces.length }] : [])
    readonly property var items: tab === "screen" ? screens : tab === "window" ? windows : spaces

    property bool answered: false
    function answer(sel) {
        if (answered) return
        answered = true
        const line = sel ? "[SELECTION]" + (remember ? "r/" : "/") + sel + "\n" : ""
        out.command = ["sh", "-c", "[ -z \"$2\" ] || printf %s \"$1\" > \"$2/resposta\"", "sh", line, dir]
        out.running = true
    }
    function share() { if (pick) answer(pick.kind + ":" + pick.key) }
    function choose(i) { if (i >= 0 && i < items.length) pick = { kind: tab, key: items[i].key } }
    function move(d) { const i = items.findIndex(x => pick && pick.kind === tab && x.key === pick.key); choose(i < 0 ? 0 : Math.max(0, Math.min(items.length - 1, i + d))) }
    function nextTab() { tab = tabs[(tabs.findIndex(t => t.id === tab) + 1) % tabs.length].id }
    function region() { hidden = true; slurpLater.start() }
    Process { id: out; onExited: Qt.quit() }
    Timer { id: slurpLater; interval: 250; onTriggered: slurp.running = true }
    Process {
        id: slurp
        command: ["slurp", "-f", "%o %X %Y %W %H"]
        stdout: StdioCollector { id: area }
        onExited: code => {
            const f = area.text.trim().split(" ")
            if (code === 0 && f.length === 5) s.answer("region:" + f[0] + "@" + f.slice(1).join(","))
            else s.hidden = false
        }
    }
    // les miniatures de les pantalles es fan abans d'obrir res, perquè el selector no s'hi vegi
    Process {
        running: true
        command: ["sh", "-c", "d=$1; shift; [ -n \"$d\" ] || exit 0; for o in \"$@\"; do timeout 3 grim -s 0.35 -o \"$o\" \"$d/$o.png\"; done", "sh", s.dir].concat(Quickshell.screens.map(x => x.name))
        onExited: s.shotsDone = true
    }
    Component.onCompleted: Hyprland.refreshToplevels()
    IpcHandler { target: "compartir"; function cancel(): void { s.answer("") } function tab(t: string): void { s.tab = t } }

    PanelWindow {
        id: win
        visible: s.shotsDone && !s.hidden
        WlrLayershell.namespace: "qs-panel"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "#b3000000"      // fons prou fosc perquè no es llegeixi el diàleg de l'aplicació que hi ha a sota
        onVisibleChanged: if (visible) { unfold.restart(); keys.forceActiveFocus() }
        MouseArea { anchors.fill: parent; onClicked: s.answer("") }
        Frame {
            id: box
            property real k: 1
            anchors.centerIn: parent
            width: Math.min(940, parent.width - 80); height: Math.min(660, parent.height - 80)
            radius: 22; color: Qt.rgba(Theme.panel.r, Theme.panel.g, Theme.panel.b, 1); opacity: k      // opac: no s'hi transparenta res; scale: 0.96 + 0.04 * k
            NumberAnimation { id: unfold; target: box; property: "k"; from: 0; to: 1; duration: 240; easing.type: Easing.OutCubic }
            MouseArea { anchors.fill: parent }
            Item {
                id: keys; focus: true
                Keys.onEscapePressed: s.answer("")
                Keys.onReturnPressed: s.share()
                Keys.onEnterPressed: s.share()
                Keys.onTabPressed: s.nextTab()
                Keys.onLeftPressed: s.move(-1)
                Keys.onRightPressed: s.move(1)
                Keys.onUpPressed: s.move(-3)
                Keys.onDownPressed: s.move(3)
            }
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 20; spacing: 12
                RowLayout {
                    spacing: 10
                    Ic { text: "󰹑"; size: 22 }
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 2
                        T { text: "// compartir pantalla"; color: Theme.muted; font.pixelSize: 11 }
                        T { Layout.fillWidth: true; text: "Una aplicació vol veure l'escriptori. Tria què li ensenyes."; font.pixelSize: 13 }
                    }
                    Btn { icon: "󰅖"; framed: true; onClicked: s.answer("") }
                }
                RowLayout {
                    spacing: 8
                    Repeater { model: s.tabs
                        Btn { required property var modelData; framed: true; implicitHeight: 32; icon: modelData.i; label: modelData.t + "  " + modelData.n; on: s.tab === modelData.id; onClicked: s.tab = modelData.id } }
                    Item { Layout.fillWidth: true }
                    Btn { framed: true; implicitHeight: 32; icon: "󰆞"; label: "una regió…"; onClicked: s.region() }
                }
                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.line }
                GridView {
                    id: grid
                    Layout.fillWidth: true; Layout.fillHeight: true; clip: true; boundsBehavior: Flickable.StopAtBounds
                    readonly property int cols: s.tab === "screen" && s.items.length < 3 ? Math.max(1, s.items.length) : 3
                    cellWidth: Math.floor(width / cols); cellHeight: cols < 3 ? Math.min(height, Math.round(cellWidth * 0.66)) : 200
                    model: s.items
                    delegate: Item {
                        id: cell
                        required property var modelData
                        required property int index
                        width: grid.cellWidth; height: grid.cellHeight
                        readonly property bool sel: s.pick !== null && s.pick.kind === s.tab && s.pick.key === modelData.key
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 6
                            radius: Theme.r
                            color: cell.sel ? Theme.deep : m.containsMouse ? "#24ffffff" : Theme.card
                            border.width: cell.sel ? 2 : 1; border.color: m.containsMouse ? Theme.relief : cell.sel ? Theme.hot : Theme.line
                            scale: m.pressed ? 0.98 : 1
                            Behavior on color { ColorAnimation { duration: 140 } }
                            Item {
                                id: view
                                x: 10; y: 10; width: parent.width - 20; height: parent.height - 62; clip: true
                                Image { id: still; anchors.fill: parent; visible: s.tab === "screen"; cache: false; fillMode: Image.PreserveAspectFit; source: s.shotsDone && s.tab === "screen" && s.dir ? "file://" + s.dir + "/" + cell.modelData.key + ".png" : "" }
                                ScreencopyView {
                                    id: live
                                    anchors.centerIn: parent; visible: s.tab === "window" && hasContent
                                    captureSource: s.tab === "window" ? cell.modelData.top ?? null : null
                                    live: m.containsMouse || cell.sel
                                    constraintSize: Qt.size(view.width, view.height)
                                }
                                Ic { anchors.centerIn: parent; visible: !still.visible && !live.visible; size: 38; color: Theme.muted; text: s.tab === "window" ? "󰖯" : "󰕰" }
                            }
                            AppIcon { visible: s.tab === "window"; x: 14; y: parent.height - 38; width: 24; height: 24
                                // la llista d'aplicacions arriba una mica més tard: cal tornar a buscar quan hi és
                                readonly property var entry: DesktopEntries.applications.values.length ? DesktopEntries.heuristicLookup(cell.modelData.sub) : null
                                source: s.tab === "window" ? Quickshell.iconPath(entry?.icon ?? cell.modelData.sub, "application-x-executable") : "" }
                            Column {
                                x: s.tab === "window" ? 46 : 14; y: parent.height - 43; width: parent.width - x - 36
                                T { width: parent.width; text: cell.modelData.title || cell.modelData.sub; font.pixelSize: 12; font.bold: true }
                                T { width: parent.width; text: cell.modelData.sub; font.pixelSize: 10; color: Theme.muted }
                            }
                            Ic { visible: cell.sel; x: parent.width - 30; y: parent.height - 34; text: "󰄬"; size: 17 }
                            MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: s.choose(cell.index); onDoubleClicked: { s.choose(cell.index); s.share() } }
                        }
                    }
                    T { anchors.centerIn: parent; visible: s.items.length === 0; text: "no hi ha res per compartir aquí"; color: Theme.muted }
                }
                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.line }
                RowLayout {
                    spacing: 8
                    Btn { framed: true; implicitHeight: 34; icon: s.remember ? "󰄲" : "󰄱"; label: "recorda la tria"; on: s.remember; onClicked: s.remember = !s.remember }
                    T { Layout.fillWidth: true; text: "Tab · fletxes · Retorn · Esc"; color: Theme.muted; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter }
                    Btn { framed: true; implicitHeight: 34; implicitWidth: 130; icon: "󰅖"; label: "cancel·la"; onClicked: s.answer("") }
                    Btn { framed: true; implicitHeight: 34; implicitWidth: 150; icon: "󰐊"; label: "comparteix"; on: s.pick !== null; opacity: s.pick ? 1 : 0.5; onClicked: s.share() }
                }
            }
        }
    }
}
