import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
// desktop widgets and their edit mode
PanelWindow {
    id: desk
    readonly property bool editing: St.open === "settings"
    readonly property int sw: screen?.width ?? 1600
    readonly property int sh: screen?.height ?? 1000
    readonly property bool vectorText: true      // text stays sharp on the enlarged widgets (see T.qml)
    WlrLayershell.namespace: "qs-desk"
    WlrLayershell.layer: editing ? WlrLayer.Overlay : WlrLayer.Bottom
    WlrLayershell.keyboardFocus: editing ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.top: editing ? 48 : 0       // the bar stays usable while editing
    color: editing ? "#2b000000" : "transparent"

    Item {
        id: canvas
        width: desk.sw; height: desk.sh
        focus: desk.editing
        // amb el selector de fons obert els ginys s'aparten: no se solapen i el fons es veu sencer
        opacity: St.open === "walls" ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Keys.onEscapePressed: St.open = ""
        // the grid: the same gap everywhere
        readonly property int cw0: 360      // amplada de disseny d'un giny; l'amplada real (cw) l'eixampla perquè les columnes omplin la fila
        // graella plena: les columnes triades (4, 5 o 6) omplen l'amplada fins al lloc del panell de control, amb qualsevol resolució o escala.
        // Només si una columna no hi cabés d'alt s'encongeix tot, i les columnes es reparteixen l'amplada.
        readonly property int n: Math.max(4, Math.min(6, St.cfg.ncols))
        readonly property real room: width - 2 * side - St.panelW - gap      // la resta és del panell de control: allà no hi van ginys
        readonly property real zoom: Math.max(0.15, Math.min((room - (n - 1) * gap) / (n * cw0), fitTall))
        // si l'alçada obliga a encongir, els ginys s'eixamplen (no s'escampen): així l'espai entre columnes és sempre gap
        readonly property real cw: (room - (n - 1) * gap) / (n * zoom)
        readonly property real fitTall: Math.min(...cols.map(col => { const u = units(col); return u.n ? (height - head - side - (u.n - 1) * gap) / u.h : 99 }))
        // quants ginys visibles té una columna i quina alçada sumen sense escalar
        function units(col) {
            let n = 0, h = 0
            for (const k of col) { const o = find(k); if (o && o.visible) { n++; h += o.fullHeight } }
            return { n: n, h: h }
        }
        readonly property real zw: cw * zoom
        readonly property int gap: St.gridGap
        readonly property int side: St.gridSide
        readonly property int head: St.gridHead
        function colX(c) { return side + c * (zw + gap) }
        // les columnes, en coordenades de pantalla: els menús que s'obren de la barra s'hi alineen
        Binding { target: St; property: "gridCols"; value: Array.from({ length: canvas.n }, (x, c) => ({ x: canvas.colX(c), w: canvas.zw })) }
        // la distribució desada, més els ginys nous que encara no hi surten (a la seva columna per defecte)
        readonly property var cols: {
            const cols = Array.from({ length: n }, (x, i) => Array.from(St.cfg.cols[i] ?? []))
            for (let i = n; i < St.cfg.cols.length; i++) cols[n - 1].push(...Array.from(St.cfg.cols[i] ?? []))   // si se'n treuen columnes
            const known = [].concat(...cols)
            const emptiest = () => cols.reduce((best, c, i) => c.length < cols[best].length ? i : best, 0)
            St.defaultCols.forEach((col, i) => col.forEach(k => { if (!known.includes(k)) cols[i < n ? i : emptiest()].push(k) }))
            return cols
        }
        function find(key) { for (let i = 0; i < children.length; i++) if (children[i].key === key) return children[i]; return null }
        function slot(key) {
            for (let c = 0; c < cols.length; c++) {
                let y = head
                for (const k of cols[c]) {
                    if (k === key) return { x: colX(c), y: y }
                    const o = find(k); if (o && o.visible) y += o.targetHeight * zoom + gap
                }
            }
            return { x: side, y: head }
        }
        // plegats: els mateixos quadrats formen, encaixats, un quadrat a dalt a l'esquerra (sense cap caixa a fora).
        // k×k caselles per a n ginys: a cada fila les caselles que sobren eixamplen els ginys amb més text
        readonly property int ts: 100
        readonly property var wideFirst: ["music", "horari", "viz", "net", "procs", "clock", "notes", "github", "weather", "calendar"]
        readonly property var block: {
            const shown = [].concat(...cols).filter(k => find(k)?.visible)
            const k = Math.max(1, Math.ceil(Math.sqrt(shown.length))), rows = Math.min(k, shown.length)
            const rank = key => { const i = wideFirst.indexOf(key); return i < 0 ? 99 : i }
            const out = {}
            let at = 0
            for (let r = 0; r < rows; r++) {
                const count = Math.floor(shown.length / rows) + (r < shown.length % rows ? 1 : 0)
                const row = shown.slice(at, at + count).map(key => ({ key: key, w: 1 }))
                at += count
                for (let extra = k - count; extra > 0; extra--)
                    row.slice().sort((a, b) => a.w - b.w || rank(a.key) - rank(b.key))[0].w++
                let c = 0
                for (const t of row) { out[t.key] = { col: c, row: r, w: t.w }; c += t.w }
            }
            return out
        }
        function tile(key) {
            const t = block[key] ?? { col: 0, row: 0, w: 1 }, step = ts * zoom + 8
            return { x: side + t.col * step, y: head + t.row * step, w: t.w * ts + (t.w - 1) * 8 / zoom }
        }
        // a dropped widget joins the nearest column, between the widgets it was dropped between
        function drop(w) {
            let c = 0
            for (let i = 1; i < n; i++) if (Math.abs(colX(i) - w.x) < Math.abs(colX(c) - w.x)) c = i
            const cols = canvas.cols.map(col => col.filter(k => k !== w.key))
            const mid = w.y + w.targetHeight * zoom / 2
            let y = head, at = cols[c].length, found = false
            for (let i = 0; i < cols[c].length; i++) {
                const o = find(cols[c][i]); if (!o || !o.visible) continue
                if (!found && mid < y + o.targetHeight * zoom / 2) { at = i; found = true }
                y += o.targetHeight * zoom + gap
            }
            const u = units(cols[c])                     // es pot encongir una mica per fer-hi lloc, no més
            if (head + (u.h + w.fullHeight) * zoom * 0.8 + u.n * gap > height - side) return
            cols[c].splice(at, 0, w.key)
            St.cfg.cols = cols
        }
        Repeater {
            model: canvas.n
            Rectangle {
                required property int index
                visible: desk.editing; x: canvas.colX(index); y: canvas.head; width: canvas.zw; height: canvas.height - canvas.head - canvas.side
                radius: Theme.r; color: "#14ffffff"; border.width: 1; border.color: "#50ffffff"
            }
        }
        // el lloc del panell de control, marcat en mode edició
        Rectangle {
            visible: desk.editing; x: canvas.width - canvas.side - width; y: canvas.head; width: St.panelW; height: canvas.height - canvas.head - canvas.side
            radius: Theme.r; color: "#66000000"; border.width: 1; border.color: "#30ffffff"
            Column {
                anchors.centerIn: parent; spacing: 8
                Ic { anchors.horizontalCenter: parent.horizontalCenter; text: "󰘮"; size: 26; color: Theme.muted }
                T { anchors.horizontalCenter: parent.horizontalCenter; text: "panell de control"; color: Theme.muted }
            }
        }
        transformOrigin: Item.TopLeft
        // while editing the desktop shrinks to make room for the column on the left
        property real k: desk.editing ? 1 : 0
        Behavior on k { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        scale: 1 - k * (1 - (desk.sw - 342) / desk.sw)
        x: k * 330; y: k * 40
        Rectangle { anchors.fill: parent; visible: canvas.k > 0; opacity: canvas.k; color: "#1a000000"; radius: 30; border.width: 2; border.color: Theme.relief }

        Widget {
            key: "clock"; visible: St.cfg.wClock
            icon: "󰅐"; value: Qt.formatDateTime(St.now, "HH:mm"); note: St.locale.toString(St.now, "ddd d")
            T { text: Qt.formatDateTime(St.now, "HH:mm"); font.pixelSize: 64; font.bold: true }
            T { text: St.locale.toString(St.now, "dddd, d MMMM"); color: Theme.muted }
        }
        Widget {
            key: "music"; visible: St.cfg.wMusic
            icon: St.playing ? "󰎇" : "󰏤"; value: St.player?.trackTitle || "silenci"; note: St.player?.trackArtist ?? ""
            Player { Layout.fillWidth: true }
        }
        Widget {
            key: "weather"; visible: St.cfg.wWeather && (St.cfg.city !== "" || desk.editing)
            icon: St.weather ? St.skyIcon(St.weather.code) : "󰖕"
            value: St.weather ? St.weather.temp + "°" : "—"; note: St.weather ? St.sky(St.weather.code) : "temps"
            Weather { Layout.fillWidth: true; live: St.unfold && !St.covered }
        }
        Widget {
            key: "gauges"; visible: St.cfg.wGauges
            icon: "󰓅"; value: St.cpu + "%"; note: "ram " + St.mem + "%"
            GridLayout {
                Layout.fillWidth: true; columns: 2; columnSpacing: 6; rowSpacing: 10
                Ring { Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 128; implicitWidth: 128; label: "CPU"; value: St.cpu; sub: St.cpuTemp + " °C" }
                Ring { Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 128; implicitWidth: 128; label: "AMD"; value: St.gpu; sub: St.gpuTemp + " °C" }
                Ring { Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 128; implicitWidth: 128; label: "NVIDIA"; value: St.nv; sub: St.nvSub }
                Ring { Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 128; implicitWidth: 128; label: "RAM"; value: St.mem; sub: St.memUsed.toFixed(1) + " GB" }
            }
        }
        Widget {
            key: "levels"; visible: St.cfg.wLevels
            icon: St.muted ? "󰖁" : "󰕾"; value: St.volume + "%"; note: "llum " + St.bright + "%"
            RowLayout {
                Layout.alignment: Qt.AlignHCenter; spacing: 52
                VFader { icon: St.muted ? "󰖁" : "󰕾"; value: St.volume / 100; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v } onIconClicked: if (St.sink?.audio) St.sink.audio.muted = !St.muted }
                VFader { icon: "󰃟"; value: St.bright / 100; onMoved: v => St.setBright(v) }
                VFader { icon: St.micMuted ? "󰍭" : "󰍬"; value: St.source?.audio?.volume ?? 0; onMoved: v => { if (St.source?.audio) St.source.audio.volume = v } onIconClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
            }
        }
        Widget {
            key: "calendar"; visible: St.cfg.wCalendar
            icon: "󰃭"; value: String(St.now.getDate()); note: St.locale.standaloneMonthName(St.now.getMonth())
            Month { Layout.fillWidth: true }
        }
        Widget {
            key: "notes"; visible: St.cfg.wNotes
            icon: St.dnd ? "󰂛" : "󰂚"; value: String(St.notes.length); note: "avisos"
            Notis { Layout.fillWidth: true; Layout.preferredHeight: 320 }
        }
        Widget {
            key: "clip"; visible: St.cfg.wClip
            icon: "󰅌"; note: "retalls"
            Clip { Layout.fillWidth: true; Layout.preferredHeight: 320 }
        }

        Widget {
            key: "horari"; visible: St.cfg.wSchedule
            readonly property var c: hor.current ?? hor.next ?? hor.later
            icon: "󰑴"; value: c ? hor.short(c.name) : "—"
            note: hor.current ? hor.span(hor.current.b - hor.mins) : !c ? "horari" : (hor.over ? hor.days[c.day] + " " : "") + hor.hm(c.a)
            WSchedule { id: hor; Layout.fillWidth: true }
        }
        Widget {
            key: "net"; visible: St.cfg.wNet
            icon: net.iface ? (net.iface.startsWith("w") ? "󰖩" : "󰈀") : "󰖪"
            value: "↓" + net.brief(net.down[net.down.length - 1] ?? 0); note: "↑" + net.brief(net.up[net.up.length - 1] ?? 0)
            WNet { id: net; Layout.fillWidth: true }
        }
        Widget {
            key: "procs"; visible: St.cfg.wProcs
            icon: "󰍛"; value: procs.rows[0] ? (procs.by === "CPU" ? procs.rows[0].cpu : procs.rows[0].mem).toFixed(0) + "%" : "—"; note: procs.rows[0]?.name ?? ""
            WProcs { id: procs; Layout.fillWidth: true }
        }
        Widget {
            key: "disks"; visible: St.cfg.wDisks
            readonly property var v: disks.vols[0]
            icon: "󰋊"; value: v ? Math.round(100 * v.used / Math.max(1, v.used + v.free)) + "%" : "—"; note: disks.temp
            WDisks { id: disks; Layout.fillWidth: true }
        }
        Widget {
            key: "viz"; visible: St.cfg.wViz
            icon: "󰺢"; extra: Component { Bars { spacing: 1 } }
            WViz { Layout.fillWidth: true }
        }
        Widget {
            key: "github"; visible: St.cfg.wGithub
            icon: "󰊤"; value: git.days.length ? String(git.days[git.days.length - 1].n) : "—"; note: git.days.length ? "ratxa " + git.streak + " d" : "github"
            WGithub { id: git; Layout.fillWidth: true }
        }
        Widget {
            key: "lyrics"; visible: St.cfg.wLyrics
            icon: ""; value: lyr.current ? "♪" : "—"; note: lyr.current || (St.player?.trackTitle ?? "lletres")
            WLyrics { id: lyr; Layout.fillWidth: true; live: St.unfold && !St.covered }
        }

        // el panell de control, plegat: una pestanya prima i horitzontal, tan ampla com el bloc de sessió i just a sota
        Frame {
            id: tab
            visible: !desk.editing && St.sideK <= 0.001 && !St.ccOpen      // quan el panell neix, ell n'és el començament; amb el centre de notificacions obert, s'amaga (es veuria a través del vidre)
            width: St.sessionW; height: 12; radius: 6      // tan ampla com el bloc de sessió, que és just a sobre
            x: canvas.width - St.gridSide - width; y: St.gridHead      // just on comença el panell
            color: grip.pressed ? "#55ffffff" : grip.containsMouse ? Theme.c("#8c181310") : Theme.panel
            Ic { anchors.centerIn: parent; text: St.side ? "󰅃" : "󰅀"; size: 12; scale: grip.containsMouse ? 1.25 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
            MouseArea { id: grip; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: St.openSide() }
        }

        Component.onCompleted: St.deskItems = children.filter(c => c.key !== undefined && c.fullHeight !== undefined)
    }

    Frame {
        id: column
        visible: desk.editing
        x: 10; y: 8; width: 308; height: parent.height - 16; radius: 26
        color: Theme.panel
        Flickable {
            anchors.fill: parent; anchors.margins: 12; clip: true; boundsBehavior: Flickable.StopAtBounds
            contentHeight: edit.implicitHeight
            ColumnLayout {
                id: edit; width: parent.width; spacing: 8
                RowLayout {
                    Ic { text: "󰏫"; size: 18 }
                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 1
                        T { text: "mode edició"; font.bold: true }
                        T { text: "arrossega els ginys a una columna"; color: Theme.muted; font.pixelSize: 10 }
                    }
                    Btn { icon: "󰄬"; label: "fet"; framed: true; on: true; onClicked: St.open = "" }
                }
                Section {
                    icon: "󰕮"; title: "ginys"; open: true
                    sub: St.widgets.filter(w => St.cfg[w.k]).length + " de " + St.widgets.length + " actius"
                    GridLayout {
                        columns: 2; columnSpacing: 6; rowSpacing: 6; Layout.fillWidth: true
                        Repeater {
                            model: St.widgets
                            Btn { required property var modelData; Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: modelData.i; label: modelData.t; on: St.cfg[modelData.k]; onClicked: St.cfg[modelData.k] = !St.cfg[modelData.k] }
                        }
                    }
                    RowLayout {
                        spacing: 6
                        T { Layout.fillWidth: true; text: "columnes"; color: Theme.muted; font.pixelSize: 11 }
                        Repeater { model: [4, 5, 6]; Btn { required property int modelData; framed: true; label: String(modelData); on: canvas.n === modelData; onClicked: St.cfg.ncols = modelData } }
                    }
                    Btn { Layout.fillWidth: true; framed: true; icon: "󰑐"; label: "restableix posicions"; onClicked: St.cfg.cols = St.defaultCols }
                }
                Section {
                    icon: "󱔓"; title: "barra"; sub: "què s'hi mostra"
                    Entry { icon: "󰀻"; title: "apps als espais"; on: St.cfg.barApps; onClicked: St.cfg.barApps = !St.cfg.barApps }
                    Entry { icon: "󰚰"; title: "actualitzacions"; on: St.cfg.barUpdates; onClicked: St.cfg.barUpdates = !St.cfg.barUpdates }
                    Entry { icon: "󰻠"; title: "sistema"; on: St.cfg.barSys; onClicked: St.cfg.barSys = !St.cfg.barSys }
                    Entry { icon: "󰇚"; title: "velocitat de xarxa"; on: St.cfg.barNet; onClicked: St.cfg.barNet = !St.cfg.barNet }
                    Entry { icon: "󰂚"; title: "nombre d'avisos"; on: St.cfg.barCount; onClicked: St.cfg.barCount = !St.cfg.barCount }
                    Entry { icon: "󰎇"; title: "reproductor"; on: St.cfg.barMedia; onClicked: St.cfg.barMedia = !St.cfg.barMedia }
                    Entry { icon: "󰀻"; title: "safata d'aplicacions"; on: St.cfg.barTray; onClicked: St.cfg.barTray = !St.cfg.barTray }
                    Entry { icon: "󰌌"; title: "idioma del teclat"; on: St.cfg.barKeyboard; onClicked: St.cfg.barKeyboard = !St.cfg.barKeyboard }
                }
                Section {
                    icon: "󰋩"; title: "fons"; sub: St.cfg.wall.split("/").pop()
                    Btn { Layout.fillWidth: true; framed: true; icon: "󰏘"; label: "aparença: fons i colors"; onClicked: St.open = "walls" }
                }
                Section {
                    icon: "󰖕"; title: "temps"; sub: St.cfg.city || "sense ciutat"
                    Rectangle {
                        Layout.fillWidth: true; implicitHeight: 32; radius: 16; color: "#8c000000"; border.width: 1; border.color: city.activeFocus ? Theme.relief : Theme.line
                        TextInput {
                            id: city; anchors.fill: parent; anchors.margins: 8; clip: true
                            color: Theme.text; font.family: Theme.sans; font.pixelSize: 13; text: St.cfg.city
                            onAccepted: { St.cfg.city = text.trim(); St.refreshWeather() }
                            Keys.onEscapePressed: St.open = ""
                        }
                    }
                    T { Layout.fillWidth: true; wrapMode: Text.Wrap; text: "ciutat i Enter; el nom s'envia a open-meteo.com"; color: Theme.muted; font.pixelSize: 10 }
                }
            }
        }
    }
}
