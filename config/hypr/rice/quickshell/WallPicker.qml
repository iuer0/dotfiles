import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
// menú d'aparença a pantalla completa: una barra inclinada; a l'esquerra en surten les paletes;
// a la dreta, els fons en una franja entre dues línies i a sota la informació
PanelWindow {
    id: win
    readonly property bool wanted: St.open === "walls"
    property real k: wanted ? 1 : 0          // entrada i sortida
    Behavior on k { NumberAnimation { duration: win.wanted ? 520 : 200; easing.type: win.wanted ? Easing.OutQuad : Easing.InQuad } }
    visible: wanted || k > 0.001
    WlrLayershell.namespace: "qs-walls"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: wanted ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    readonly property bool vectorText: true

    property var files: []
    property var minis: ({})                 // fitxer -> miniatura
    property var facts: ({})                 // fitxer -> [píxels, bytes]
    property int index: 0
    property bool moving: false              // fals mentre es col·loca d'entrada, sense animar
    property real pos: 0                     // posició animada del carrusel
    property bool sliding: false             // arrossegant o lliscant: la posició segueix el dit
    property int hover: -1
    Behavior on pos { enabled: win.moving && !win.sliding; NumberAnimation { duration: 420; easing.type: Easing.OutQuint } }
    readonly property string file: files[index] ?? ""

    // ---- geometria: la barra i totes les targetes comparteixen la mateixa inclinació ----
    readonly property real shear: 0.26
    readonly property int barTop: Math.round(width * 0.245)    // vora esquerra de la barra, a dalt de tot
    readonly property int barW: 108
    function barL(y) { return barTop - shear * y }             // vora esquerra de la barra a l'altura y
    function barR(y) { return barL(y) + barW }
    readonly property int lineA: Math.round(height * 0.19)     // les dues línies que emmarquen els fons
    readonly property int lineB: Math.round(height * 0.545)
    readonly property int midY: Math.round((lineA + lineB) / 2)
    readonly property int tall: lineB - lineA - 30
    readonly property real stageX: barL(lineB)
    readonly property real areaMid: (barR(midY) + width) / 2   // centre de la zona dels fons
    readonly property int big: Math.round(Math.min((width - barR(midY)) * 0.52, tall * 1.75))
    readonly property int slim: 108
    readonly property int gap: 14
    readonly property real sk: shear * tall
    readonly property int palY: Math.round(height * 0.5)       // centre de la columna de paletes
    readonly property real infoMid: (barR(height * 0.76) + width) / 2

    // ---- desplaçament de la columna de paletes (en targetes) ----
    property real pscroll: 0
    property bool psliding: false             // arrossegant: la columna segueix el ratolí
    property int phover: -1
    function paletteAt(x, y) {                // quina llengüeta hi ha sota el punter
        for (let i = 0; i < swatches.count; i++) {
            const c = swatches.itemAt(i)
            if (!c || !c.visible) continue
            const ly = y - c.y, lx = x - c.x + shear * ly - shear * c.height / 2
            if (ly >= 0 && ly <= c.height && lx >= 0 && lx <= c.width) return i
        }
        return -1
    }
    Behavior on pscroll { enabled: win.moving && !win.psliding; NumberAnimation { duration: 380; easing.type: Easing.OutQuint } }
    function pslide(p) { pscroll = Math.max(0, Math.min(Paletes.list.length - 1, p)) }
    function follow() {
        const i = Paletes.list.findIndex(x => x.id === (Paletes.wanted || Paletes.actual))
        if (i >= 0) pscroll = i
    }
    Connections { target: Paletes; function onWantedChanged() { if (Paletes.wanted) win.follow() } }

    // la del centre és una franja com les altres fins que hi poses el cursor
    property real wide: hover === index && !sliding ? 1 : 0
    Behavior on wide { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    readonly property real core: slim + (big - slim) * wide     // amplada actual de la del centre
    onCoreChanged: if (pointer.containsMouse && !pointer.pressed) hover = cardAt(pointer.mouseX, pointer.mouseY)

    function jump() {
        moving = false
        sliding = false; hover = -1; psliding = false; phover = -1
        index = Math.max(0, files.indexOf(St.cfg.wall))
        pos = index
        follow()
        moving = true
    }
    function step(n) { index = Math.max(0, Math.min(files.length - 1, index + n)) }
    function slide(p) {
        sliding = true
        pos = Math.max(0, Math.min(files.length - 1, p))
        index = Math.round(pos)
    }
    function rest(fling) {                   // en deixar anar, s'encaixa a la targeta més propera
        if (!sliding) return
        const to = Math.max(0, Math.min(files.length - 1, Math.round(pos + fling)))
        sliding = false
        index = to; pos = to
        intro.restart()
    }
    // quina targeta hi ha sota el punter (tenint en compte la inclinació)
    function cardAt(x, y) {
        for (let i = 0; i < cards.count; i++) {
            const c = cards.itemAt(i)
            if (!c || !c.visible) continue
            const ly = y - c.y, lx = x - c.x + shear * ly - sk / 2
            if (ly >= 0 && ly <= c.height && lx >= 0 && lx <= c.width) return i
        }
        return -1
    }
    function apply() { if (!file) return; St.sound("fons-posa"); applied = true; St.setWall(file); close.restart() }
    property bool applied: false             // en tancar després de posar-ne un ja ha sonat
    function number(f) { const m = f.split("/").pop().match(/^(\d+)-/); return m ? m[1] : "" }
    function size(b) { return b > 0 ? (b / 1048576).toFixed(1).replace(".", ",") + " MB" : "" }
    function title(f) {
        const s = f.split("/").pop().replace(/\.[^.]+$/, "").replace(/^\d+-/, "").replace(/[-_]+/g, " ")
        return s.charAt(0).toUpperCase() + s.slice(1)
    }
    onWantedChanged: {
        if (wanted) { applied = false; St.sound("fons-obre"); typed.text = ""; jump(); scan.running = true; keys.forceActiveFocus() }
        else if (!applied) St.sound("fons-tanca")
    }
    onHoverChanged: if (wanted && hover >= 0 && hover !== index) St.sound("sobre")
    onPhoverChanged: if (wanted && phover >= 0) St.sound("sobre")
    readonly property int pnear: Math.round(pscroll)      // la llengüeta que passa pel centre
    onPnearChanged: if (wanted && moving) St.sound("paleta-passa")
    onIndexChanged: {
        if (!sliding) pos = index
        if (wanted && !sliding) intro.restart()
        if (wanted && moving) St.sound("fons-passa")
    }
    onFileChanged: settle.restart()
    Timer { id: close; interval: 170; onTriggered: if (win.wanted) St.open = "" }

    Process {
        id: scan
        command: [St.rice + "/bin/fons-llista"]
        stdout: StdioCollector {
            onStreamFinished: {
                const rows = text.trim().split("\n").filter(x => x).map(x => x.split("\t"))
                const m = {}, x = {}; rows.forEach(r => { m[r[0]] = r[1]; x[r[0]] = [r[2], Number(r[3])] })
                win.facts = x
                const list = rows.map(r => r[0])
                win.minis = m
                if (list.join("\n") !== win.files.join("\n")) { win.files = list; win.jump() }
            }
        }
    }

    // ---- rerefons: el fons assenyalat, desenfocat i enfosquit, amb fosa ----
    property bool flip: false
    Timer { id: settle; interval: 110; onTriggered: {
        if (!win.file) return
        const next = win.flip ? backA : backB
        const src = "file://" + win.minis[win.file]
        if (next.source != src) next.source = src
        if (next.status === Image.Ready) win.flip = next === backB    // si ja era a la memòria cau no avisa
    } }
    Item {
        anchors.fill: parent; opacity: win.k
        Rectangle { anchors.fill: parent; color: Theme.c("#090605") }
        Item {
            id: backs; anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 1; blurMax: 40; autoPaddingEnabled: false }
            Image { id: backA; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                opacity: win.flip ? 0 : 1; Behavior on opacity { NumberAnimation { duration: 380 } }
                onStatusChanged: if (status === Image.Ready && win.flip) win.flip = false }
            Image { id: backB; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                opacity: win.flip ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 380 } }
                onStatusChanged: if (status === Image.Ready && !win.flip) win.flip = true }
        }
        Rectangle { anchors.fill: parent; color: Theme.c("#a8070504") }
    }
    Item {
        id: keys; focus: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) St.open = ""
            else if (e.key === Qt.Key_Left) win.step(-1)
            else if (e.key === Qt.Key_Right) win.step(1)
            else if (e.key === Qt.Key_Up) Paletes.step(-1)
            else if (e.key === Qt.Key_Down) Paletes.step(1)
            else if (e.key === Qt.Key_Home) win.index = 0
            else if (e.key === Qt.Key_End) win.step(win.files.length)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) win.apply()
            else if (/^[0-9]$/.test(e.text)) {
                // escriure un número salta a aquell fons
                const find = s => win.files.findIndex(f => Number(win.number(f)) === Number(s))
                let s = typed.text + e.text
                if (find(s) < 0) s = e.text
                typed.text = s; forget.restart()
                if (find(s) >= 0) win.index = find(s)
            } else return
            e.accepted = true
        }
    }
    Text { id: typed; visible: false }
    Timer { id: forget; interval: 900; onTriggered: typed.text = "" }

    T {
        x: Math.round(win.areaMid - width / 2); y: win.lineA - 44 - (1 - win.k) * 16; opacity: win.k
        text: "// aparença"; color: Theme.muted; font.pixelSize: 12; font.letterSpacing: 3
    }
    Repeater {                               // les dues línies, des de la barra fins a la vora
        model: [win.lineA, win.lineB]
        Rectangle {
            required property int modelData
            x: Math.round(win.barR(modelData)); y: modelData - 1; height: 2; color: "#8cffffff"
            width: Math.round((win.width - x) * Math.max(0, Math.min(1, win.k * 1.5 - 0.25))); opacity: win.k
        }
    }

    // ---- escenari dels fons, a la dreta de la barra ----
    Item {
        id: stage
        x: Math.round(win.stageX); width: win.width - x; height: parent.height; clip: true; z: 10

        // ---- carrusel ----
        Repeater {
            id: cards
            model: win.files
            Item {
                id: card
                required property int index
                required property string modelData
                readonly property real d: index - win.pos
                readonly property real far: Math.min(1, Math.abs(d))     // 0 al centre, 1 als costats
                readonly property real step: win.core / 2 + win.gap + win.slim / 2
                readonly property real cx: Math.abs(d) <= 1 ? d * step : Math.sign(d) * (step + (Math.abs(d) - 1) * (win.slim + win.gap))
                readonly property real into: Math.max(0, Math.min(1, win.k * 1.7 - Math.min(Math.abs(d), 6) * 0.11))
                readonly property real home: win.areaMid - stage.x + cx + push - width / 2
                // s'esvaeixen en arribar a la vora dreta o en ficar-se dins la barra
                readonly property real edge: Math.max(0, Math.min(1, (stage.width - home - width / 2) / 190, (home + stage.x - win.barL(win.midY)) / win.barW))
                readonly property bool picked: index === win.index
                readonly property bool current: St.cfg.wall === modelData
                property bool near: Math.abs(index - win.index) < 12
                property bool loaded: false
                onNearChanged: if (near) loaded = true
                Component.onCompleted: if (near) loaded = true
                // amb el cursor a sobre la franja s'eixampla i empeny les de més enfora
                property real grow: win.hover === index && !win.sliding && !picked ? 92 : 0
                Behavior on grow { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                readonly property real push: {
                    win.hover
                    let p = grow / 2
                    const dir = index > win.index ? 1 : -1
                    for (let i = win.index + dir; i !== index && index !== win.index; i += dir) p += cards.itemAt(i)?.grow ?? 0
                    return index === win.index ? 0 : dir * p
                }
                width: Math.round(win.slim + (win.core - win.slim) * (1 - far) + grow); height: win.tall
                x: Math.round(home - Math.pow(1 - into, 2) * (home + stage.x - win.barL(win.midY)))     // surt de la barra
                y: Math.round(win.midY - height / 2)
                z: 10 - far
                opacity: Math.min(1, into * 2.5) * edge; visible: opacity > 0.01
                scale: picked && close.running ? 1.05 : 1
                Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                ClippingRectangle {
                    anchors.fill: parent; radius: Theme.r; color: Theme.c("#1a120d")
                    antialiasing: true
                    border.width: card.picked ? 2.5 : 1.5
                    border.color: card.picked ? Theme.hot : win.hover === card.index ? Theme.relief : "#66ffffff"
                    Behavior on border.color { ColorAnimation { duration: 180 } }
                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -win.shear, 0, win.sk / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    Image {
                        // desfà la inclinació: la foto queda recta dins la targeta
                        width: Math.ceil(win.big + win.sk) + 4; height: parent.height     // més ample que la franja: en eixamplar-se descobreix foto
                        x: Math.round((parent.width - width) / 2)
                        transform: Matrix4x4 { matrix: Qt.matrix4x4(1, win.shear, 0, -win.sk / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                        asynchronous: true; smooth: true; fillMode: Image.PreserveAspectCrop
                        source: card.loaded ? "file://" + win.minis[card.modelData] : ""
                        opacity: status === Image.Ready ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220 } }
                    }
                    Rectangle { anchors.fill: parent; color: "black"; opacity: card.far * (win.hover === card.index ? 0.12 : 0.42); Behavior on opacity { enabled: !win.moving; NumberAnimation { duration: 160 } } }
                }
                T {
                    x: Math.round((parent.width - width) / 2 - win.sk / 2 + 5); y: parent.height - 30
                    opacity: Math.max(card.far, 1 - win.wide); text: win.number(card.modelData); font.bold: true; font.pixelSize: 13; style: Text.Outline; styleColor: "#b0000000"
                }
                Rectangle {
                    visible: card.current
                    x: Math.round(parent.width / 2 + win.sk / 2 - width / 2 - 4); y: 12
                    width: 9; height: 9; radius: 5; color: Theme.hot; border.width: 1; border.color: "#ffffff"
                }
            }
        }

        // ---- ratolí: arrossegar, lliscar amb el touchpad, roda i clics ----
        MouseArea {
            id: pointer
            anchors.fill: parent; z: 20; hoverEnabled: true
            cursorShape: win.sliding && pressed ? Qt.ClosedHandCursor : win.hover >= 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
            readonly property real unit: win.slim + win.gap     // píxels d'arrossegament per fons: segueix el dit
            property real x0: 0
            property real p0: 0
            property bool dragged: false
            property real lastX: 0
            property real lastT: 0
            property real speed: 0               // fons per segon, per a la inèrcia
            property real acc: 0
            onPressed: e => { wheelRest.stop(); x0 = lastX = e.x; p0 = win.pos; lastT = Date.now(); speed = 0; dragged = false }
            onPositionChanged: e => {
                if (!pressed) { win.hover = win.cardAt(e.x, e.y); return }
                if (!dragged && Math.abs(e.x - x0) < 8) return
                dragged = true; win.hover = -1
                const t = Date.now()
                if (t > lastT) speed = (lastX - e.x) / unit / (t - lastT) * 1000
                lastX = e.x; lastT = t
                win.slide(p0 - (e.x - x0) / unit)
            }
            onReleased: e => {
                if (dragged) { win.rest(Date.now() - lastT < 80 ? Math.max(-5, Math.min(5, speed * 0.18)) : 0); return }
                win.rest(0)
                const i = win.cardAt(e.x, e.y)
                if (i < 0) St.open = ""
                else if (i === win.index) win.apply()
                else win.index = i
            }
            onCanceled: win.rest(0)
            onExited: win.hover = -1
            onWheel: w => {
                const a = Math.abs(w.angleDelta.x) > Math.abs(w.angleDelta.y) ? w.angleDelta.x : w.angleDelta.y
                const px = Math.abs(w.pixelDelta.x) > Math.abs(w.pixelDelta.y) ? w.pixelDelta.x : w.pixelDelta.y
                if (a !== 0 && a % 120 === 0) {  // roda amb clics: un fons per clic
                    win.rest(0)
                    acc += a
                    while (acc >= 120) { win.step(-1); acc -= 120 }
                    while (acc <= -120) { win.step(1); acc += 120 }
                } else {                         // touchpad: segueix els dits i s'encaixa en parar
                    const d = px !== 0 ? px : a / 8
                    if (d === 0) return
                    win.slide(win.pos - d / 90)
                    wheelRest.restart()
                }
            }
        }
        Timer { id: wheelRest; interval: 160; onTriggered: win.rest(0) }
    }

    // ---- informació, sota la franja dels fons ----
    Column {
        id: foot
        property real in_: 1
        x: Math.round(win.infoMid - width / 2)
        y: Math.round(win.lineB + 58 + (1 - win.k) * 30 + (1 - in_) * 12)
        opacity: win.k * in_; spacing: 20; z: 15
        NumberAnimation { id: intro; target: foot; property: "in_"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 24
            T { text: win.number(win.file); visible: text !== ""; color: Theme.hot; font.pixelSize: 68; font.bold: true }
            T { anchors.verticalCenter: parent.verticalCenter; text: win.file ? win.title(win.file) : "cap fons"; font.pixelSize: 28; font.bold: true }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 12
            Repeater {
                model: {
                    const x = win.facts[win.file] ?? ["", 0]
                    return [["resolució", x[0] ? x[0].replace("x", " × ") : "—"], ["mida", win.size(x[1]) || "—"],
                        ["tipus", St.isVideo(win.file) ? "󰕧  vídeo animat" : "imatge fixa"], ["posició", (win.index + 1) + " de " + win.files.length],
                        ["estat", St.cfg.wall === win.file ? "󰄬  posat" : "Retorn per posar-lo"]]
                }
                Rectangle {
                    required property var modelData
                    width: 190; height: 66; radius: Theme.r; color: "#73000000"; border.width: 1; border.color: "#40ffffff"
                    Column {
                        anchors.centerIn: parent; spacing: 6
                        T { anchors.horizontalCenter: parent.horizontalCenter; text: modelData[0]; color: Theme.muted; font.pixelSize: 10; font.letterSpacing: 2 }
                        T { anchors.horizontalCenter: parent.horizontalCenter; text: modelData[1]; font.pixelSize: 13; font.bold: true }
                    }
                }
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter; width: 420; height: 3; radius: 2; color: "#30ffffff"
            Rectangle {
                width: Math.max(18, parent.width / Math.max(1, win.files.length)); height: parent.height; radius: 2; color: Theme.hot
                x: (parent.width - width) * Math.max(0, Math.min(1, win.pos / Math.max(1, win.files.length - 1)))
            }
        }
        Column {
            anchors.horizontalCenter: parent.horizontalCenter; topPadding: 14; spacing: 14
            readonly property var pal: Paletes.list.find(x => x.id === Paletes.actual)
            id: now
            T { anchors.horizontalCenter: parent.horizontalCenter; text: "paleta  ·  " + (now.pal?.nom ?? ""); font.pixelSize: 15; font.bold: true }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter; spacing: 12
                Repeater {
                    model: now.pal?.colors ?? []
                    Column {
                        required property string modelData
                        spacing: 7
                        Rectangle { width: 92; height: 30; radius: 10; color: modelData; border.width: 1; border.color: "#66ffffff"; Behavior on color { ColorAnimation { duration: 450 } } }
                        T { anchors.horizontalCenter: parent.horizontalCenter; text: modelData; color: Theme.muted; font.pixelSize: 10 }
                    }
                }
            }
        }
    }

    // ---- la barra inclinada: creix de dalt a baix en obrir; cobreix els fons que s'hi fiquen ----
    Item {
        z: 25; opacity: Math.min(1, win.k * 3)
        readonly property real h: win.height * Math.min(1, win.k * 1.6)
        transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -win.shear, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
        Rectangle { x: win.barTop; width: win.barW; height: parent.h; color: Theme.c("#eb0c0806"); antialiasing: true }
        Rectangle { x: win.barTop; width: 2.5; height: parent.h; color: Theme.relief; antialiasing: true }
        Rectangle { x: win.barTop + win.barW - 2.5; width: 2.5; height: parent.h; color: Theme.relief; antialiasing: true }
        Rectangle {                           // marca del color de la paleta, a l'altura de la targeta central
            x: win.barTop - 2; y: win.palY - 44; width: 8; height: 88; radius: 3; color: Theme.hot; antialiasing: true
            visible: parent.h > win.palY + 44
        }
    }

    // ---- paletes: llengüetes que surten de la barra cap a l'esquerra ----
    Item {
        anchors.fill: parent; z: 30
        Repeater {
            id: swatches
            model: Paletes.list
            PaletteCard {
                id: slot
                passive: true; lit: win.phover === index
                required property int index
                readonly property real d: index - win.pscroll
                readonly property real mid: 1 - Math.min(1, Math.abs(d))
                readonly property real into: Math.max(0, Math.min(1, win.k * 1.9 - 0.25 - Math.min(Math.abs(d), 5) * 0.13))
                property real reach: hovered ? 24 : 0
                Behavior on reach { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                readonly property real full: 196 + mid * 36 + reach
                readonly property real cy: win.palY + d * 96
                shear: win.shear
                width: Math.round(full * (0.25 + 0.75 * (1 - Math.pow(1 - into, 3)))); height: 78
                x: Math.round(win.barL(cy) - width - 7); y: Math.round(cy - height / 2)     // enganxada a la barra
                opacity: Math.min(1, into * 2) * Math.max(0, Math.min(1, (4.3 - Math.abs(d)) / 1.3)); visible: opacity > 0.01
            }
        }
        MouseArea {                          // a l'esquerra de la barra: arrossegar, roda, touchpad i clics
            id: ppointer
            anchors.fill: parent; z: 5; hoverEnabled: true
            containmentMask: QtObject { function contains(p: point): bool { return p.x < win.barR(p.y) } }
            cursorShape: win.psliding && pressed ? Qt.ClosedHandCursor : win.phover >= 0 ? Qt.PointingHandCursor : Qt.OpenHandCursor
            readonly property real unit: 96  // píxels d'arrossegament per paleta
            property real y0: 0
            property real p0: 0
            property bool dragged: false
            property real lastY: 0
            property real lastT: 0
            property real speed: 0
            property real acc: 0
            function snap(fling) {       // (no es pot dir "settle": ja és el nom d'un temporitzador)
                const to = Math.round(win.pscroll + fling)
                win.psliding = false
                win.pslide(to)
            }
            onPressed: e => { psnap.stop(); y0 = lastY = e.y; p0 = win.pscroll; lastT = Date.now(); speed = 0; dragged = false }
            onPositionChanged: e => {
                if (!pressed) { win.phover = win.paletteAt(e.x, e.y); return }
                if (!dragged && Math.abs(e.y - y0) < 8) return
                dragged = true; win.phover = -1; win.psliding = true
                const t = Date.now()
                if (t > lastT) speed = (lastY - e.y) / unit / (t - lastT) * 1000
                lastY = e.y; lastT = t
                win.pslide(p0 - (e.y - y0) / unit)
            }
            onReleased: e => {
                if (dragged) { snap(Date.now() - lastT < 80 ? Math.max(-6, Math.min(6, speed * 0.18)) : 0); return }
                const i = win.paletteAt(e.x, e.y)
                if (i < 0) St.open = ""
                else Paletes.apply(Paletes.list[i].id)
            }
            onCanceled: snap(0)
            onExited: win.phover = -1
            onWheel: w => {
                const a = w.angleDelta.y, px = w.pixelDelta.y
                if (a !== 0 && a % 120 === 0) {
                    acc += a
                    while (acc >= 120) { win.pslide(Math.round(win.pscroll) - 1); acc -= 120 }
                    while (acc <= -120) { win.pslide(Math.round(win.pscroll) + 1); acc += 120 }
                } else {
                    const d = px !== 0 ? px : a / 8
                    if (d === 0) return
                    win.pslide(win.pscroll - d / 94); psnap.restart()
                }
            }
        }
        Timer { id: psnap; interval: 160; onTriggered: win.pslide(Math.round(win.pscroll)) }
        T { x: Math.round(win.barL(y) - width - 40); y: win.palY - 482; opacity: win.k; text: "// paleta"; color: Theme.muted; font.pixelSize: 12; font.letterSpacing: 3 }
        T { x: Math.max(14, Math.round(win.barL(y) - width - 22)); y: win.palY + 424; opacity: win.k * 0.8; text: "arrossega  ·  clic"; color: Theme.muted; font.pixelSize: 11 }
    }

    T {
        x: Math.round(win.infoMid - width / 2); z: 15
        y: win.height - 46 + (1 - win.k) * 16; opacity: win.k * 0.8
        text: "arrossega, llisca o ← → per navegar   ·   número per saltar   ·   Retorn per posar el fons   ·   ↑ ↓ paleta   ·   Esc per sortir"; color: Theme.muted; font.pixelSize: 11
    }
}
