import QtQuick
import QtQuick.Layouts
// a desktop widget: lives in a column of the desktop grid, so margins are always the same.
// Plegat ensenya només un resum amb símbols; es desplega amb el panell de control (i en mode edició).
Item {
    id: w
    readonly property int radius: Theme.r
    required property string key
    default property alias items: inner.data
    property string icon: ""
    property string value: ""      // el resum del quadrat: una dada
    property string note: ""       // i un detall a sota
    property Component extra      // dibuix petit en lloc de text (visualitzador)
    readonly property bool editing: St.open === "settings"
    readonly property bool folded: !editing && !St.unfold
    // plegat va al seu quadrat de la pila; desplegat, al seu lloc de la graella
    readonly property var home: parent?.slot ? parent.slot(key) : ({ x: 0, y: 0 })
    readonly property var at: folded && parent?.tile ? parent.tile(key) : home
    // heights come in steps, so widgets in neighbouring columns line up
    readonly property int fullHeight: Math.ceil((inner.implicitHeight + 28 + 12) / 40) * 40 - 12
    readonly property int tileSize: parent?.ts ?? 100
    readonly property int foldedHeight: tileSize
    readonly property real tileWidth: parent?.tile ? parent.tile(key).w : tileSize
    readonly property real fullWidth: parent?.cw ?? 360
    readonly property int targetHeight: folded ? foldedHeight : fullHeight
    // 0 plegat, 1 desplegat; cada columna comença una mica més tard que la de la seva esquerra
    property real p: folded ? 0 : 1
    readonly property int wait: Math.max(0, Math.round(home.x / 420)) * 55
    readonly property int turn: 460
    // amb una finestra oberta el giny s'encongeix i puja cap a la barra, on en queda el resum
    readonly property bool away: St.covered && !editing
    property real fly: away ? 1 : 0
    Behavior on fly { SequentialAnimation { PauseAnimation { duration: w.wait * 0.6 } NumberAnimation { duration: 420; easing.type: Easing.InOutCubic } } }
    // si un menú de la barra s'obre a sobre, el giny s'aparta (s'esvaeix) en lloc de quedar-hi trepitjat
    // amb les finestretes d'avís de swaync (centrades a dalt) en canvi només es fa transparent: l'avís marxa sol
    function under(r) {
        if (!r || editing) return false
        const ww = width * scale, hh = height * scale
        return x < r.x + r.w + St.gridGap && x + ww > r.x - St.gridGap && y < r.y + r.h + St.gridGap && y + hh > r.y - St.gridGap
    }
    readonly property bool shadowed: under(St.popRect)
    readonly property bool dimmed: under(St.notifRect)
    property real veil: shadowed ? 1 : dimmed ? 0.75 : 0
    Behavior on veil { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    opacity: Math.max(0, 1 - w.fly * 1.3) * (1 - veil)
    enabled: !away
    transform: [Scale { xScale: 1 - 0.75 * w.fly; yScale: 1 - 0.75 * w.fly },
        Translate { y: -w.fly * (w.y / Math.max(0.2, w.scale) + 34) }]
    Behavior on p { SequentialAnimation { PauseAnimation { duration: w.wait } NumberAnimation { duration: w.turn; easing.type: Easing.InOutCubic } } }
    width: tileWidth + (fullWidth - tileWidth) * p
    height: foldedHeight + (fullHeight - foldedHeight) * p
    scale: parent?.zoom ?? 1
    Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    transformOrigin: Item.TopLeft
    z: area.drag.active ? 5 : 1
    Binding { target: w; property: "x"; value: w.at.x; when: !area.drag.active; restoreMode: Binding.RestoreNone }
    Binding { target: w; property: "y"; value: w.at.y; when: !area.drag.active; restoreMode: Binding.RestoreNone }
    Behavior on x { enabled: !area.drag.active; SequentialAnimation { PauseAnimation { duration: w.wait } NumberAnimation { duration: w.turn; easing.type: Easing.InOutCubic } } }
    // al mateix ritme que el gir, perquè els ginys d'una columna no es trepitgin
    Behavior on y { enabled: !area.drag.active; SequentialAnimation { PauseAnimation { duration: w.wait } NumberAnimation { duration: w.turn; easing.type: Easing.InOutCubic } } }
    // la pàgina amb tot el contingut: es desplega girant des de la vora de dalt.
    // S'amaga amb opacitat perquè continuï mesurant la seva alçada.
    Frame {
        id: page
        width: w.fullWidth; height: w.fullHeight
        color: Theme.panel      // el mateix vidre que la barra i els menús
        enabled: !w.folded; opacity: Math.min(1, w.p * 4)
        transform: [Rotation { origin.x: w.fullWidth / 2; origin.y: 0; axis { x: 1; y: 0; z: 0 } angle: -88 * (1 - w.p) },
            Scale { xScale: w.width / w.fullWidth }]
        Item {
            anchors.fill: parent; anchors.margins: 2; clip: w.p === 1
            ColumnLayout { id: inner; x: 12; y: Math.round((w.fullHeight - implicitHeight) / 2) - 2; width: w.fullWidth - 28 }
        }
        Rectangle { anchors.fill: parent; radius: parent.radius; color: "black"; opacity: 0.6 * (1 - w.p) }      // ombra mentre gira
    }
    // la tapa: el quadrat amb el símbol i el resum; passa com un full cap enrere mentre la pàgina baixa
    Frame {
        id: cover
        width: w.tileWidth; height: w.tileSize
        color: Theme.panel
        opacity: Math.max(0, 1 - w.p * 1.8); visible: opacity > 0
        transform: Rotation { origin.x: w.tileWidth / 2; origin.y: 0; axis { x: 1; y: 0; z: 0 } angle: 100 * w.p }
        Column {
            anchors.centerIn: parent; width: parent.width - 14; spacing: 2
            Ic { anchors.horizontalCenter: parent.horizontalCenter; text: w.icon; size: 28; color: Theme.hot }
            T { width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: w.value !== ""; text: w.value; font.pixelSize: 17; font.bold: true }
            T { width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: !w.extra && w.note !== ""; text: w.note; color: Theme.muted; font.pixelSize: 12 }
            Loader { active: !!w.extra && w.p < 1; visible: active; width: parent.width; height: 32; sourceComponent: w.extra }
        }
    }
    // clic sobre un giny plegat: es despleguen tots
    MouseArea { anchors.fill: parent; visible: w.folded; cursorShape: Qt.PointingHandCursor; onClicked: St.unfold = true }
    Rectangle { anchors.fill: parent; anchors.margins: -4; radius: w.radius + 4; color: "transparent"; border.width: 2; border.color: Theme.hot; visible: w.editing }
    MouseArea {
        id: area
        anchors.fill: parent; visible: w.editing; cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        drag.target: w; drag.threshold: 2
        onReleased: if (drag.active) w.parent.drop(w)
    }
}
