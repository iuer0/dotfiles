import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
// horari de classe: es llegeix de horari.txt (una classe per línia)
ColumnLayout {
    id: s
    spacing: 6
    property var classes: []
    readonly property var days: ["dg", "dl", "dt", "dc", "dj", "dv", "ds"]
    function parse(t) {
        const out = []
        for (const l of t.split("\n")) {
            const m = l.trim().match(/^(dl|dt|dc|dj|dv|ds|dg)\s+(\d{1,2}):(\d\d)\s*-\s*(\d{1,2}):(\d\d)\s+(.+)$/i)
            if (!m) continue
            const p = m[6].split("·")
            out.push({ day: days.indexOf(m[1].toLowerCase()), a: m[2] * 60 + Number(m[3]), b: m[4] * 60 + Number(m[5]), name: p[0].trim(), room: p.slice(1).join("·").trim() })
        }
        classes = out.sort((x, y) => x.day - y.day || x.a - y.a)
    }
    FileView { path: St.rice + "/quickshell/horari.txt"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoaded: s.parse(text()) }
    readonly property int today: St.now.getDay()
    readonly property int mins: St.now.getHours() * 60 + St.now.getMinutes()
    readonly property var list: classes.filter(c => c.day === today)
    readonly property var current: list.find(c => c.a <= mins && mins < c.b) ?? null
    readonly property var next: list.find(c => c.a > mins) ?? null
    // el proper dia amb classe, quan avui ja no en queda cap
    readonly property var later: {
        for (let i = 1; i <= 7; i++) { const c = classes.find(c => c.day === (today + i) % 7); if (c) return c }
        return null
    }
    readonly property bool over: !current && !next
    function hm(m) { return Math.floor(m / 60) + ":" + String(m % 60).padStart(2, "0") }
    function span(m) { return m >= 60 ? Math.floor(m / 60) + " h " + (m % 60) + " min" : m + " min" }
    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; text: "horari de la setmana"; color: Theme.muted; font.pixelSize: 11 }
        Btn { framed: true; implicitHeight: 24; icon: "󰏫"; label: "edita"; onClicked: Quickshell.execDetached(["kate", St.rice + "/quickshell/horari.txt"]) }
    }
    T { Layout.fillWidth: true; visible: !s.classes.length; wrapMode: Text.Wrap; text: "encara no hi ha cap classe: prem «edita» i escriu el teu horari"; font.pixelSize: 12 }
    ColumnLayout {
        visible: s.classes.length > 0; spacing: 2; Layout.fillWidth: true
        T { Layout.fillWidth: true; font.pixelSize: 10; color: Theme.hot; text: s.current ? "ara · queden " + s.span(s.current.b - s.mins) : s.next ? "següent · d'aquí a " + s.span(s.next.a - s.mins) : "avui ja no queda cap classe" }
        T { Layout.fillWidth: true; font.pixelSize: 18; font.bold: true; text: (s.current ?? s.next ?? s.later)?.name ?? "" }
        T { Layout.fillWidth: true; color: Theme.muted; font.pixelSize: 11
            text: { const c = s.current ?? s.next ?? s.later; if (!c) return ""
                return (s.over ? St.locale.dayName(c.day, 0) + " · " : "") + s.hm(c.a) + "–" + s.hm(c.b) + (c.room ? " · " + c.room : "") } }
        Rectangle {
            visible: s.current !== null; Layout.fillWidth: true; Layout.topMargin: 4; implicitHeight: 4; radius: 2; color: Theme.line
            Rectangle { height: 4; radius: 2; color: Theme.hot; width: s.current ? parent.width * (s.mins - s.current.a) / (s.current.b - s.current.a) : 0 }
        }
    }
    // tota la setmana: una columna per dia, cada classe a la seva hora
    readonly property var week: [1, 2, 3, 4, 5].concat([6, 0].filter(d => classes.some(c => c.day === d)))
    readonly property int first: classes.length ? Math.min(...classes.map(c => c.a)) : 0
    readonly property int end: classes.length ? Math.max(...classes.map(c => c.b)) : 0
    readonly property real px: 0.92            // alçada d'un minut
    property var picked: null                  // la classe sota el ratolí
    // sigles de les paraules amb pes: «Sistemes operatius en xarxa» → SOX; un nom d'una paraula, les quatre primeres lletres
    function short(name) {
        const w = name.split(/\s+/).filter(x => !/^(de|del|dels|en|i|la|el|a|amb)$/i.test(x))
        return w.length > 1 ? w.map(x => x[0].toUpperCase()).join("") : name.slice(0, 4)
    }
    readonly property var tints: ["#6fa8dc", "#e78fb8", "#e57373", "#e8c468", "#b39ddb", "#9ccc65", "#4db6ac", "#f2a66b"]
    readonly property var names: classes.map(c => c.name).filter((n, i, l) => n !== "Pati" && l.indexOf(n) === i)
    function tint(name) { return name === "Pati" ? "#9e9e9e" : tints[Math.max(0, names.indexOf(name)) % tints.length] }
    Item {
        id: table
        visible: s.classes.length > 0
        Layout.fillWidth: true; Layout.topMargin: 4
        Layout.preferredHeight: 18 + (s.end - s.first) * s.px
        readonly property real gutter: 34
        readonly property real cw: (width - gutter - (s.week.length - 1) * 3) / s.week.length
        function cx(i) { return gutter + i * (cw + 3) }
        Repeater {
            model: s.week
            T {
                required property int modelData
                required property int index
                x: table.cx(index); width: table.cw; horizontalAlignment: Text.AlignHCenter
                text: s.days[modelData]; font.pixelSize: 11; font.bold: modelData === s.today
                color: modelData === s.today ? Theme.hot : Theme.muted
            }
        }
        Repeater {
            model: s.classes.map(c => c.a).filter((v, i, l) => l.indexOf(v) === i)
            T { required property int modelData; y: 18 + (modelData - s.first) * s.px; text: s.hm(modelData); color: Theme.muted; font.pixelSize: 9 }
        }
        Repeater {
            model: s.classes
            Rectangle {
                required property var modelData
                readonly property int col: s.week.indexOf(modelData.day)
                readonly property bool now: s.current === modelData
                readonly property color base: s.tint(modelData.name)
                x: table.cx(col); y: 18 + (modelData.a - s.first) * s.px
                width: table.cw; height: (modelData.b - modelData.a) * s.px - 2; radius: 7
                color: Qt.alpha(base, now ? 0.75 : modelData.day === s.today ? 0.46 : 0.28)
                border.width: now || s.picked === modelData ? 1.5 : 1
                border.color: now || s.picked === modelData ? Theme.relief : Qt.alpha(base, 0.6)
                Column {
                    anchors.centerIn: parent; width: parent.width - 4
                    T { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: s.short(modelData.name); font.pixelSize: modelData.b - modelData.a < 45 ? 9 : 12; font.bold: true }
                    T { width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: modelData.b - modelData.a >= 45; text: modelData.room; font.pixelSize: 9; color: Theme.muted }
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: s.picked = parent.modelData; onExited: if (s.picked === parent.modelData) s.picked = null }
            }
        }
    }
    T {
        visible: s.classes.length > 0; Layout.fillWidth: true; font.pixelSize: 10; color: Theme.muted
        text: s.picked ? s.picked.name + " · " + s.hm(s.picked.a) + "–" + s.hm(s.picked.b) : "passa-hi el ratolí per veure el nom sencer"
    }
}
