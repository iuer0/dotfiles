import Quickshell
import QtQuick
import QtQuick.Layouts
// gràfic de contribucions de GitHub, de la pàgina pública del perfil (sense sessió ni claus)
ColumnLayout {
    id: g
    spacing: 7
    readonly property string user: St.cfg.github.trim()
    readonly property int weeks: 22
    property var days: []
    property string total: ""
    property string error: ""
    function load() {
        error = ""
        if (!/^[A-Za-z0-9-]{1,39}$/.test(user)) { days = []; total = ""; return }
        const asked = user, x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || asked !== g.user) return
            if (x.status !== 200) { g.error = x.status === 404 ? "usuari no trobat" : "sense connexió"; return }
            g.parse(x.responseText)
        }
        x.open("GET", "https://github.com/users/" + asked + "/contributions"); x.send()
    }
    function parse(html) {
        const count = {}, out = []
        let m
        const tip = /<tool-tip[^>]*\sfor="([^"]+)"[^>]*>\s*(\d+|No) contribution/g
        while ((m = tip.exec(html))) count[m[1]] = m[2] === "No" ? 0 : Number(m[2])
        const cell = /<td[^>]*data-date="(\d{4}-\d\d-\d\d)"[^>]*id="([^"]+)"[^>]*data-level="(\d)"/g
        while ((m = cell.exec(html))) out.push({ date: m[1], level: Number(m[3]), n: count[m[2]] ?? 0 })
        out.sort((a, b) => a.date < b.date ? -1 : 1)
        const t = html.match(/<h2[^>]*>\s*([\d,]+)\s*contributions?/)
        total = t ? t[1].replace(/,/g, "") : ""
        // des d'un diumenge, perquè cada columna sigui una setmana
        const from = out.findIndex((d, i) => i >= out.length - weeks * 7 && new Date(d.date + "T12:00:00").getDay() === 0)
        days = from < 0 ? [] : out.slice(from)
        if (!out.length) error = "no s'ha pogut llegir el gràfic"
    }
    onUserChanged: load()
    Timer { interval: g.days.length ? 1800000 : 120000; running: g.visible; repeat: true; triggeredOnStart: true; onTriggered: g.load() }
    readonly property var picked: hover >= 0 ? days[hover] ?? null : null
    property int hover: -1
    readonly property int streak: {
        let i = days.length - 1, s = 0
        if (i >= 0 && !days[i].n) i--          // avui encara pot comptar
        while (i >= 0 && days[i].n) { s++; i-- }
        return s
    }
    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; text: "github" + (g.user ? " · " + g.user : ""); color: Theme.muted; font.pixelSize: 11 }
        Btn { framed: true; implicitHeight: 24; icon: "󰏌"; visible: g.user !== ""; onClicked: Quickshell.execDetached(["xdg-open", "https://github.com/" + g.user]) }
    }
    T { Layout.fillWidth: true; visible: text !== ""; wrapMode: Text.Wrap; font.pixelSize: 11
        text: !g.user ? "escriu el teu usuari a Configuració → Fons i escriptori" : g.error }
    Item {
        id: grid
        visible: g.days.length > 0
        Layout.fillWidth: true
        readonly property real c: (width - (g.weeks - 1) * 3) / g.weeks
        Layout.preferredHeight: 7 * 12 + 18      // fix: si depengués de l'amplada faria un bucle de disposició
        Repeater {
            model: g.days
            Rectangle {
                required property var modelData
                required property int index
                x: Math.floor(index / 7) * (grid.c + 3); y: (index % 7) * 15
                width: grid.c; height: 12; radius: 3
                color: modelData.level ? Theme.hot : Theme.line
                opacity: modelData.level ? 0.25 + 0.1875 * modelData.level : 1
                border.width: g.hover === index ? 1 : 0; border.color: Theme.text
                MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: g.hover = parent.index; onExited: if (g.hover === parent.index) g.hover = -1 }
            }
        }
    }
    RowLayout {
        visible: g.days.length > 0
        T { Layout.fillWidth: true; font.pixelSize: 10; color: Theme.muted
            text: g.picked ? g.picked.n + " el " + St.locale.toString(new Date(g.picked.date + "T12:00:00"), "d MMMM") : g.total + " contribucions en un any" }
        T { font.pixelSize: 10; color: Theme.hot; text: "ratxa " + g.streak + " d" }
    }
}
