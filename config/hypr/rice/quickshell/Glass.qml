import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
// a menu that unfolds from the bar, under the button that opened it
PanelWindow {
    id: pop
    required property string name
    property string title: name
    property int w: 380
    // l'amplada de debò: la d'una columna de ginys (o de les que calguin), perquè el menú hi encaixi exactament
    readonly property real fitW: {
        if (fixedX >= 0 || !St.gridCols.length) return w
        const cw = St.gridCols[0].w, k = Math.max(1, Math.round((w + St.gridGap) / (cw + St.gridGap)))
        return Math.round(k * cw + (k - 1) * St.gridGap)
    }
    default property alias items: col.data
    property var barWindow
    property real k: 1
    property real defaultX: -1     // where it unfolds when not opened from a button; -1 = centred
    property int fixedX: -1        // set both to pin the menu to one place
    property int fixedY: -1
    property int foldedW: -1       // size it grows from; -1 = full width, header height
    property int foldedH: 36
    property bool typing: false    // takes the keyboard as soon as it opens
    visible: St.open === name
    WlrLayershell.namespace: "qs-menu"      // amb desenfocament real d'Hyprland quan hi ha finestres al darrere (hyprland.lua)
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: !visible || St.selecting ? WlrKeyboardFocus.None : typing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
    anchors { top: true; left: true }
    margins {
        // never lower than what still fits on the screen
        // a la mateixa altura que la primera fila de ginys (la finestra ja comença a sota de la barra)
        top: pop.fixedY < 0 ? St.gridHead - St.barReserve : Math.max(6, Math.min(pop.fixedY, (pop.screen?.height ?? 1000) - 48 - pop.implicitHeight - 8))
        left: {
            if (pop.fixedX >= 0) return pop.fixedX
            const sw = pop.screen?.width ?? 1600
            const x = St.openX >= 0 ? St.openX : pop.defaultX >= 0 ? pop.defaultX : sw / 2
            // una vora del menú coincideix amb la d'una columna de ginys (o amb el marge de la dreta): la que el deixa més a prop del botó
            const c = [St.gridSide, sw - St.gridSide - pop.fitW]
            for (const g of St.gridCols) c.push(g.x, g.x + g.w - pop.fitW)
            let best = x - pop.fitW / 2, d = 1e9
            for (const l of c) if (l >= St.gridSide - 0.5 && l + pop.fitW <= sw - St.gridSide + 0.5 && Math.abs(l + pop.fitW / 2 - x) < d) { d = Math.abs(l + pop.fitW / 2 - x); best = l }
            return Math.round(Math.max(St.gridSide, Math.min(sw - pop.fitW - St.gridSide, best)))
        }
    }
    implicitWidth: fitW; implicitHeight: col.implicitHeight + 52
    // on queda a la pantalla, perquè els ginys de sota s'apartin; en tancar-se, l'esborra (només si encara és el seu)
    readonly property var screenRect: ({ x: margins.left, y: St.barReserve + margins.top, w: width, h: height })
    function syncRect() {
        if (visible) { St.popOwner = pop; St.popRect = screenRect }
        else if (St.popOwner === pop) { St.popOwner = null; St.popRect = null }
    }
    onScreenRectChanged: if (visible) syncRect()
    color: "transparent"
    property bool settled: false   // el focus es captura quan la finestra ja és a la pantalla; si no, es tanca sola
    Timer { running: pop.backingWindowVisible; interval: 250; onTriggered: pop.settled = true; onRunningChanged: if (!running) pop.settled = false }
    HyprlandFocusGrab { windows: pop.barWindow ? [pop, pop.barWindow] : [pop]; active: pop.visible && pop.settled; onCleared: if (St.open === pop.name) St.open = "" }
    NumberAnimation { id: unfold; target: pop; property: "k"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
    onVisibleChanged: { syncRect(); if (visible) unfold.restart() }
    Frame {
        width: pop.foldedW < 0 ? parent.width : Math.round(pop.foldedW + (parent.width - pop.foldedW) * pop.k)
        height: Math.round(pop.foldedH + (parent.height - pop.foldedH) * pop.k)
        clip: true; focus: true
        Keys.onEscapePressed: St.open = ""
        T { x: 18; y: 13; text: "// " + pop.title; color: Theme.muted; font.pixelSize: 11 }
        Btn { anchors.right: parent.right; anchors.rightMargin: 8; y: 7; icon: "󰅖"; iconSize: 12; implicitHeight: 22; implicitWidth: 22; onClicked: St.open = "" }
        ColumnLayout { id: col; x: 14; y: 36; width: pop.fitW - 28; spacing: 10; opacity: pop.k }
    }
}
