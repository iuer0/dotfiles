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
        // the grid: four columns, the same gap everywhere
        readonly property int cw: 360
        // widgets are drawn a bit larger; with the fourth column in use, only as much as four columns fit
        readonly property real zoom: (St.cfg.cols[3]?.length ?? 0) ? Math.max(1, Math.min(1.15, (width - 68 - 3 * gap) / (4 * cw))) : 1.15
        readonly property real zw: cw * zoom
        readonly property int gap: 12
        readonly property int side: 16
        readonly property int head: 64       // below the bar
        function colX(c) { return c === 3 ? width - 52 - zw : side + c * (zw + gap) }   // the last one hugs the right edge
        // la distribució desada, més els ginys nous que encara no hi surten (a la seva columna per defecte)
        readonly property var cols: {
            const cols = [0, 1, 2, 3].map(i => Array.from(St.cfg.cols[i] ?? []))
            const known = [].concat(...cols)
            St.defaultCols.forEach((col, i) => col.forEach(k => { if (!known.includes(k)) cols[i].push(k) }))
            return cols
        }
        function find(key) { for (let i = 0; i < children.length; i++) if (children[i].key === key) return children[i]; return null }
        function slot(key) {
            for (let c = 0; c < cols.length; c++) {
                let y = head
                for (const k of cols[c]) {
                    if (k === key) return { x: colX(c), y: y }
                    const o = find(k); if (o && o.visible) y += o.height * zoom + gap
                }
            }
            return { x: side, y: head }
        }
        // a dropped widget joins the nearest column, between the widgets it was dropped between
        function drop(w) {
            let c = 0
            for (let i = 1; i < 4; i++) if (Math.abs(colX(i) - w.x) < Math.abs(colX(c) - w.x)) c = i
            const cols = [0, 1, 2, 3].map(i => canvas.cols[i].filter(k => k !== w.key))
            const mid = w.y + w.height * zoom / 2
            let y = head, at = cols[c].length, used = w.height * zoom, found = false
            for (let i = 0; i < cols[c].length; i++) {
                const o = find(cols[c][i]); if (!o || !o.visible) continue
                if (!found && mid < y + o.height * zoom / 2) { at = i; found = true }
                y += o.height * zoom + gap; used += o.height * zoom + gap
            }
            if (head + used > height - side) return      // no room: it goes back
            cols[c].splice(at, 0, w.key)
            St.cfg.cols = cols
        }
        Repeater {
            model: 4
            Rectangle {
                required property int index
                visible: desk.editing; x: canvas.colX(index); y: canvas.head; width: canvas.zw; height: canvas.height - canvas.head - canvas.side
                radius: Theme.r; color: "#14ffffff"; border.width: 1; border.color: "#50ffffff"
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
            T { text: Qt.formatDateTime(St.now, "HH:mm"); font.pixelSize: 64; font.bold: true }
            T { text: St.locale.toString(St.now, "dddd, d MMMM"); color: Theme.muted }
        }
        Widget { key: "music"; visible: St.cfg.wMusic; Player { Layout.fillWidth: true } }
        Widget { key: "weather"; visible: St.cfg.wWeather && (St.cfg.city !== "" || desk.editing); Weather { Layout.fillWidth: true } }
        Widget {
            key: "gauges"; visible: St.cfg.wGauges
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
            RowLayout {
                Layout.alignment: Qt.AlignHCenter; spacing: 52
                VFader { icon: St.muted ? "󰖁" : "󰕾"; value: St.volume / 100; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v } onIconClicked: if (St.sink?.audio) St.sink.audio.muted = !St.muted }
                VFader { icon: "󰃟"; value: St.bright / 100; onMoved: v => St.setBright(v) }
                VFader { icon: St.micMuted ? "󰍭" : "󰍬"; value: St.source?.audio?.volume ?? 0; onMoved: v => { if (St.source?.audio) St.source.audio.volume = v } onIconClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
            }
        }
        Widget { key: "calendar"; visible: St.cfg.wCalendar; Month { Layout.fillWidth: true } }
        Widget { key: "notes"; visible: St.cfg.wNotes; Notis { Layout.fillWidth: true; Layout.preferredHeight: 160 } }
        Widget { key: "clip"; visible: St.cfg.wClip; Clip { Layout.fillWidth: true; Layout.preferredHeight: 320 } }

        // the side panel while folded: a slim handle on the right edge
        Frame {
            visible: !desk.editing
            x: canvas.width - 40; y: Math.round(canvas.height / 2 - 70); width: 30; height: 140; radius: 15
            color: grip.pressed ? "#55ffffff" : grip.containsMouse ? Theme.c("#8c181310") : Theme.panel
            Column {
                anchors.centerIn: parent; spacing: 14
                Ic { text: "󰅁"; size: 17; scale: grip.containsMouse ? 1.25 : 1; Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack } } }
                Ic { text: "󰍉"; size: 14; color: Theme.muted }
                Ic { text: "󰘮"; size: 14; color: Theme.muted }
            }
            MouseArea { id: grip; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: St.openSide() }
        }
    }

    Frame {
        id: column
        visible: desk.editing
        x: 10; y: 8; width: 308; height: parent.height - 16; radius: 26
        color: "#eb000000"      // solid enough to read over the wallpaper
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
                    sub: [St.cfg.wClock, St.cfg.wMusic, St.cfg.wWeather, St.cfg.wGauges, St.cfg.wLevels, St.cfg.wCalendar, St.cfg.wNotes, St.cfg.wClip].filter(x => x).length + " de 8 actius"
                    GridLayout {
                        columns: 2; columnSpacing: 6; rowSpacing: 6; Layout.fillWidth: true
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰅐"; label: "rellotge"; on: St.cfg.wClock; onClicked: St.cfg.wClock = !St.cfg.wClock }
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰎇"; label: "música"; on: St.cfg.wMusic; onClicked: St.cfg.wMusic = !St.cfg.wMusic }
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰖕"; label: "temps"; on: St.cfg.wWeather; onClicked: St.cfg.wWeather = !St.cfg.wWeather }
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰓅"; label: "mesuradors"; on: St.cfg.wGauges; onClicked: St.cfg.wGauges = !St.cfg.wGauges }
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰘮"; label: "nivells"; on: St.cfg.wLevels; onClicked: St.cfg.wLevels = !St.cfg.wLevels }
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰃭"; label: "calendari"; on: St.cfg.wCalendar; onClicked: St.cfg.wCalendar = !St.cfg.wCalendar }
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰂚"; label: "notificacions"; on: St.cfg.wNotes; onClicked: St.cfg.wNotes = !St.cfg.wNotes }
                        Btn { Layout.fillWidth: true; Layout.preferredWidth: 1; framed: true; icon: "󰅌"; label: "porta-retalls"; on: St.cfg.wClip; onClicked: St.cfg.wClip = !St.cfg.wClip }
                    }
                    Btn { Layout.fillWidth: true; framed: true; icon: "󰑐"; label: "restableix posicions"; onClicked: St.cfg.cols = St.defaultCols }
                }
                Section {
                    icon: "󱔓"; title: "barra"; sub: "què s'hi mostra"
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
                            color: Theme.text; font.family: Theme.font; font.pixelSize: 13; text: St.cfg.city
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
