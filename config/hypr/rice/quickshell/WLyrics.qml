import QtQuick
import QtQuick.Layouts
// la lletra de la cançó que sona, sincronitzada, de LRCLIB (lrclib.net: oberta, sense comptes ni claus).
// Només s'hi envia el títol, l'artista, l'àlbum i la durada. Clicar una línia hi salta.
ColumnLayout {
    id: l
    spacing: 8
    readonly property var p: St.player
    readonly property string song: p && p.trackTitle ? (p.trackArtist ?? "") + "\n" + p.trackTitle : ""
    property var lines: []          // [{ t: segons (-1 si la lletra no té temps), s: text }]
    property bool synced: false
    property bool approx: false     // la lletra no té temps: s'estimen repartint-la per la cançó
    property string status: ""      // per sota de la capçalera: cercant, instrumental, sense lletra…
    property var cache: ({})
    property real pos: 0
    property bool live: true        // si es veu: plegat o tapat, el rellotge de 150 ms s'atura
    readonly property int idx: {
        if (!synced) return -1
        let i = -1
        for (let k = 0; k < lines.length && lines[k].t <= pos + 0.25; k++) i = k
        return i
    }
    readonly property string current: idx >= 0 ? lines[idx].s : ""

    function parse(lrc) {
        const out = []
        for (const row of lrc.split("\n")) {
            const s = row.replace(/\[[^\]]*\]/g, "").trim()
            const tag = /\[(\d+):(\d+(?:\.\d+)?)\]/g      // una línia pot tenir diversos temps (es repeteix)
            let m
            while ((m = tag.exec(row))) out.push({ t: Number(m[1]) * 60 + Number(m[2]), s: s || "♪" })
        }
        return out.sort((a, b) => a.t - b.t)
    }
    function show(r) {
        lines = r.lines; synced = r.synced; approx = !!r.approx; status = r.status
        list.positionViewAtBeginning()
    }
    function pick(list, len) {
        // de la cerca: la més propera en durada, primer les sincronitzades
        const near = x => !len || Math.abs((x.duration ?? 0) - len) < 6
        return list.find(x => near(x) && x.syncedLyrics) ?? list.find(x => near(x) && x.instrumental)
            ?? list.find(x => near(x) && x.plainLyrics) ?? list.find(x => x.syncedLyrics) ?? null
    }
    // una lletra sense temps: les línies es reparteixen per la cançó segons la llargada (les línies llargues triguen
    // més a cantar-se, "[x3]" compta tres vegades, i un salt d'estrofa és una pausa), deixant una intro i un final
    function estimate(text, len) {
        const rows = text.split("\n").map(s => s.trim())
        const out = []
        let gap = 0
        for (const s of rows) {
            if (!s) { gap += 1.5; continue }
            const times = Number((s.match(/[\[(]\s*x\s*(\d+)\s*[\])]/i) ?? [])[1]) || 1
            const tag = /^[\[(].*[\])]$/.test(s)          // [Chorus], (Instrumental)…
            out.push({ s: s, w: tag ? 0.6 : (2 + s.length / 9) * times, gap: gap })
            gap = 0
        }
        const a = Math.min(15, len * 0.08), b = len - Math.min(10, len * 0.05)
        const total = out.reduce((n, r) => n + r.w + r.gap, 0) || 1
        let t = a
        return out.map(r => { t += r.gap * (b - a) / total; const row = { t: t, s: r.s }; t += r.w * (b - a) / total; return row })
    }
    function result(x, len) {
        if (!x) return { lines: [], synced: false, status: "no hi ha lletra per a aquesta cançó" }
        if (x.instrumental) return { lines: [], synced: false, status: "instrumental" }
        if (x.syncedLyrics) return { lines: parse(x.syncedLyrics), synced: true, status: "" }
        const n = len || x.duration || 0
        if (n > 0) return { lines: estimate(x.plainLyrics, n), synced: true, approx: true, status: "" }
        return { lines: x.plainLyrics.split("\n").map(s => ({ t: -1, s: s.trim() })), synced: false, status: "sense temps: la lletra no segueix la cançó" }
    }
    function load() {
        const asked = song
        if (!asked) { show({ lines: [], synced: false, status: "" }); return }
        if (cache[asked]) { show(cache[asked]); return }
        show({ lines: [], synced: false, status: "cercant la lletra…" })
        const q = (k, v) => k + "=" + encodeURIComponent(v ?? "")
        const len = Math.round(p.length || 0)
        const ask = (url, done) => {
            const x = new XMLHttpRequest()
            x.onreadystatechange = () => {
                if (x.readyState !== XMLHttpRequest.DONE || asked !== l.song) return
                let d = null
                try { d = JSON.parse(x.responseText) } catch (e) {}
                done(x.status, d)
            }
            x.open("GET", "https://lrclib.net/api/" + url); x.send()
        }
        const keep = r => { l.cache[asked] = r; l.show(r) }
        // si la coincidència exacta no té temps, potser una altra versió de la mateixa cançó sí
        const search = got => ask("search?" + [q("track_name", p.trackTitle), q("artist_name", p.trackArtist)].join("&"), (st, d) => {
            const found = st === 200 && Array.isArray(d) ? pick(d, len) : null
            if (found?.syncedLyrics || !got) {
                if (!found && st !== 200) { l.status = "sense connexió amb lrclib.net"; return }
                keep(result(found, len))
            } else keep(result(got, len))
        })
        ask("get?" + [q("track_name", p.trackTitle), q("artist_name", p.trackArtist), q("album_name", p.trackAlbum), q("duration", len)].join("&"), (st, d) => {
            if (st === 200 && d?.syncedLyrics) keep(result(d, len))
            else if (st === 0) l.status = "sense connexió amb lrclib.net"
            else search(st === 200 && (d?.plainLyrics || d?.instrumental) ? d : null)
        })
    }
    // la durada arriba una mica després del títol: s'espera un moment abans de demanar-la
    onSongChanged: wait.restart()
    Timer { id: wait; interval: 400; onTriggered: l.load() }
    Component.onCompleted: wait.restart()
    // MPRIS dona la posició calculada en llegir-la: amb un rellotge propi les línies canvien a temps
    Timer { interval: 150; repeat: true; running: l.synced && l.live && l.visible && St.playing; triggeredOnStart: true; onTriggered: l.pos = l.p?.position ?? 0 }
    Connections { target: l.p; function onPositionChanged() { l.pos = l.p.position } }

    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; color: Theme.muted; font.pixelSize: 11
            text: l.p?.trackTitle ? l.p.trackTitle + (l.p.trackArtist ? " · " + l.p.trackArtist : "") : "lletres" }
        T { text: (l.approx ? "temps aproximat · " : "") + "lrclib"; color: Theme.muted; opacity: 0.6; font.pixelSize: 10 }
    }
    T { Layout.fillWidth: true; visible: !l.lines.length; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignLeft
        Layout.preferredHeight: 196; verticalAlignment: Text.AlignVCenter; color: Theme.muted
        text: !l.song ? "res en reproducció" : l.status }
    ListView {
        id: list
        visible: l.lines.length > 0
        Layout.fillWidth: true; Layout.preferredHeight: 196      // fixa: si depengués del text faria un bucle de disposició
        clip: true; spacing: 6; model: l.lines
        interactive: !l.synced; boundsBehavior: Flickable.StopAtBounds
        currentIndex: l.idx
        highlightRangeMode: l.synced ? ListView.StrictlyEnforceRange : ListView.NoHighlightRange
        preferredHighlightBegin: height / 2 - 14; preferredHighlightEnd: height / 2 + 14
        highlightMoveDuration: 420; highlightMoveVelocity: -1
        delegate: T {
            id: row
            required property var modelData
            required property int index
            readonly property int d: l.idx < 0 ? 0 : Math.abs(index - l.idx)
            width: ListView.view.width
            text: modelData.s
            wrapMode: Text.Wrap; elide: Text.ElideNone; horizontalAlignment: Text.AlignLeft
            font.pixelSize: l.synced && d === 0 ? 16 : 13
            font.bold: l.synced && d === 0
            color: l.synced && d === 0 ? Theme.hot : l.synced ? Theme.text : Theme.muted
            opacity: !l.synced ? 1 : d === 0 ? 1 : Math.max(0.18, 0.7 - 0.17 * d)
            Behavior on opacity { NumberAnimation { duration: 300 } }
            Behavior on font.pixelSize { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            MouseArea {
                anchors.fill: parent; enabled: l.synced && (l.p?.canSeek ?? false); cursorShape: Qt.PointingHandCursor
                onClicked: { l.p.position = row.modelData.t; l.pos = row.modelData.t }
            }
        }
    }
}
