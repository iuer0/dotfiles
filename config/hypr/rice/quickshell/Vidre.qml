import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
// vidre fals: darrere d'un Frame, el tros del fons ja desenfocat (St.glassWall) que hi ha just a sota a la pantalla.
// Fa el paper del desenfocament d'Hyprland sense que la gràfica l'hagi de refer a cada fotograma.
// Només a les finestres de capa (barra, ginys, panell, menús): d'una finestra normal no se'n sap la posició.
ClippingRectangle {
    id: v
    z: -1
    anchors.fill: parent
    color: "transparent"
    readonly property var win: QsWindow.window
    // si un Frame en conté un altre, només el de fora porta vidre (el de dins ja hi és a sobre)
    readonly property bool nested: {
        for (let it = parent?.parent; it; it = it.parent) if (it.isFrame === true) return true
        return false
    }
    // si hi ha una finestra al darrere, el fons desenfocat no hi pinta res: s'amaga i es veu el desenfocament real d'Hyprland
    readonly property bool overWindow: St.winRects.some(r => r.x < at.x + width && r.x + r.w > at.x && r.y < at.y + height && r.y + r.h > at.y)
    visible: St.glassWall !== "" && !nested && at.x > -1e5 && !overWindow

    // on comença la finestra a la pantalla, a partir dels seus anclatges i marges (Hyprland no ho diu als clients)
    function origin(w) {
        if (!w || w.anchors === undefined || w.margins === undefined || !w.screen) return null
        const a = w.anchors, m = w.margins, sw = w.screen.width, sh = w.screen.height
        // les finestres que no ignoren l'espai de la barra (els menús) queden per sota d'ella
        const top = (w.exclusionMode !== ExclusionMode.Ignore && !(a.left && a.right)) ? St.barReserve : 0
        const x = a.left ? m.left : a.right ? sw - w.width - m.right : (sw - w.width) / 2
        const y = a.top ? top + m.top : a.bottom ? sh - w.height - m.bottom : top + (sh - top - w.height) / 2
        return Qt.point(x, y)
    }
    // la posició d'aquest element a la pantalla; es recalcula quan es mou qualsevol dels seus contenidors
    readonly property point at: {
        for (let it = v; it; it = it.parent) {
            it.x; it.y; it.width; it.height; it.scale
            if (it.p !== undefined) it.p          // els ginys es despleguen girant
            if (it.fly !== undefined) it.fly
            if (it.k !== undefined) it.k          // els menús i el panell s'obren animats
        }
        const o = origin(win)
        if (!o) return Qt.point(-1e6, 0)
        const p = v.mapToItem(null, 0, 0)
        return Qt.point(Math.round(o.x + p.x), Math.round(o.y + p.y))
    }
    Image {
        x: -v.at.x; y: -v.at.y
        width: v.win?.screen?.width ?? 0; height: v.win?.screen?.height ?? 0
        source: St.glassWall
        fillMode: Image.Stretch; smooth: true; cache: true; asynchronous: true
    }
}
