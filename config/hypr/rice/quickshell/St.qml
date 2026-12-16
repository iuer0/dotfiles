pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Hyprland
import QtQuick
Singleton {
    id: root
    readonly property string rice: Quickshell.env("HOME") + "/.config/hypr/rice"
    property string open: ""
    // hi ha alguna finestra a l'espai actual: els ginys s'amaguen i passen a la barra
    readonly property bool covered: (Hyprland.focusedWorkspace?.toplevels?.values?.length ?? 0) > 0
    // on són les finestres de l'espai actual (a la pantalla): allà el vidre fals (el fons desenfocat) no diu la veritat
    // i Vidre.qml s'amaga perquè es vegi el desenfocament real d'Hyprland (layer_rule a hyprland.lua)
    readonly property var winRects: {
        const ox = Hyprland.focusedMonitor?.lastIpcObject?.x ?? 0, oy = Hyprland.focusedMonitor?.lastIpcObject?.y ?? 0
        return (Hyprland.focusedWorkspace?.toplevels?.values ?? []).map(t => t.lastIpcObject)
            .filter(o => o && o.at && o.size && !o.hidden)
            .map(o => ({ x: o.at[0] - ox, y: o.at[1] - oy, w: o.size[0], h: o.size[1] }))
    }
    // Hyprland no avisa quan una finestra canvia de mida o de lloc: es torna a demanar després dels canvis que ho fan
    Timer { id: winsSoon; interval: 120; onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshMonitors(); winsLate.restart() } }
    Timer { id: winsLate; interval: 600; onTriggered: Hyprland.refreshToplevels() }
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (/^(openwindow|closewindow|movewindow|movewindowv2|changefloatingmode|fullscreen|workspace|workspacev2|focusedmon|activewindowv2|minimized)$/.test(e.name)) winsSoon.restart()
        }
    }
    // les mesures i ordres del panell esperen que s'hagi desplegat del tot: així el moviment no competeix amb la feina
    readonly property bool sideOpen: side && sideK >= 1
    readonly property bool sideMoving: side ? sideK < 1 : sideK > 0      // el vídeo de fons s'atura mentre el panell es mou
    property real sideK: 0        // 0 panell plegat, 1 obert: la pestanya de l'escriptori s'hi fon mentre es desplega
    property real sessionW: 140   // amplada del bloc de sessió de la barra (la pestanya del panell hi queda centrada a sota)
    property var deskItems: []    // els ginys de l'escriptori, perquè la barra en pugui mostrar el resum
    property bool unfold: false   // ginys desplegats: amb la seva pròpia drecera (Super+R)
    property bool side: false     // panell de control: va a part, només es tanca expressament (Super+Tab o els seus botons)
    // mides compartides per la graella de ginys i el panell de control, perquè quedin alineats
    readonly property int gridHead: 64      // a sota de la barra
    readonly property int gridSide: 16      // marge als costats i a baix
    readonly property int gridGap: 12
    readonly property int panelW: 440       // panell de control: a la dreta, amb el seu lloc reservat
    readonly property var defaultCols: [["clock", "music", "calendar"], ["gauges", "levels", "notes"], ["weather", "clip", "lyrics"], ["horari", "github"], ["net", "disks", "viz"], ["procs"]]
    // tots els ginys: clau de la graella, opció desada, nom i icona
    readonly property var widgets: [
        { key: "clock", k: "wClock", t: "rellotge", i: "󰅐" }, { key: "music", k: "wMusic", t: "música", i: "󰎇" },
        { key: "weather", k: "wWeather", t: "temps", i: "󰖕" }, { key: "gauges", k: "wGauges", t: "mesuradors", i: "󰓅" },
        { key: "levels", k: "wLevels", t: "nivells", i: "󰘮" }, { key: "calendar", k: "wCalendar", t: "calendari", i: "󰃭" },
        { key: "notes", k: "wNotes", t: "notificacions", i: "󰂚" }, { key: "clip", k: "wClip", t: "porta-retalls", i: "󰅌" },
        { key: "horari", k: "wSchedule", t: "horari", i: "󰑴" }, { key: "net", k: "wNet", t: "xarxa", i: "󰖩" },
        { key: "procs", k: "wProcs", t: "processos", i: "󰍛" }, { key: "disks", k: "wDisks", t: "discs", i: "󰋊" },
        { key: "viz", k: "wViz", t: "visualitzador", i: "󰺢" }, { key: "github", k: "wGithub", t: "github", i: "󰊤" },
        { key: "lyrics", k: "wLyrics", t: "lletres", i: "" }]
    property real openX: -1       // screen x under which the open menu unfolds; -1 = centred
    property var gridCols: []     // les columnes de ginys ({x, w}, pantalla): els menús s'hi alineen
    property var popRect: null    // on és el menú obert ({x, y, w, h}, pantalla): els ginys de sota s'aparten
    property var popOwner: null
    property var trayItem: null
    property int deskH: 0         // height of the desktop widgets, so the control panel can sit under them
    // Super+Tab: amb una pàgina oberta (música, temps…) torna als controls del panell; als controls, el plega
    function openSide() {
        release()
        if (side && page !== "") { page = ""; return }
        side = !side; if (side) { open = ""; page = "" }
    }
    // menús del sistema dins del panell (PanelPage.qml): s'obren desplegant el panell amb aquella pàgina a tota l'alçada;
    // "" = els controls. Tornar a prémer el mateix botó plega el panell.
    property string page: ""
    readonly property var pages: ["notis", "music", "calendar", "weather", "sound", "net", "bt", "battery", "clip"]
    readonly property bool notisFull: side && page === "notis"
    function openPage(n) {
        release()
        if (side && page === n) { side = false; return }
        page = n; if (!side) { side = true; open = "" }
    }
    function openNotis() { openPage("notis") }
    function isOpen(n) { return open === n || (side && page === n) }
    // l'editor de captures (bin/captura) és obert: es treuen menús i panell, que li prendrien el teclat. En acabar,
    // el panell torna si hi era. Si l'editor queda amagat (un joc a pantalla completa al damunt) i es demana el panell
    // o els ginys, el mode s'acaba: res no ha de quedar bloquejat.
    function release() { if (capturing) { sideBeforeCapture = false; capturing = false } }
    property bool capturing: false
    property bool sideBeforeCapture: false
    // s'està triant una regió o finestra per capturar (hyprshot): el que hi ha obert es queda, però sense prendre el teclat
    property bool selecting: false
    onCapturingChanged: {
        if (capturing) { sideBeforeCapture = side; open = ""; side = false; unfold = false }
        else if (sideBeforeCapture) { sideBeforeCapture = false; side = true }
    }
    function toggle(n, x) {
        if (n !== "updates") release()
        if (n === "updates") { counter.running = true; return }
        if (n === "ginys") { unfold = !unfold; return }
        if (n === "ajustos") { Aj.open = !Aj.open; return }
        if (n === "control" || n === "controls" || n === "system") { openSide(); return }
        if (n === "notificacions") n = "notis"
        if (pages.includes(n)) { openPage(n); return }
        if (open === n) { open = ""; return } open = ""; openX = x === undefined ? -1 : x; open = n
    }
    // sons de l'escriptori (rice/sons). Els primers segons calla: en arrencar tot "canvia" de cop
    property bool soundReady: false
    Timer { interval: 4000; running: true; onTriggered: root.soundReady = true }
    property var soundLast: ({})
    property real soundBusy: 0
    function sound(n) {
        if (!cfg.sounds || !soundReady || !/^[a-z-]+$/.test(n)) return
        const t = Date.now()
        if (t - (soundLast[n] ?? 0) < (n === "avis" ? 900 : 90)) return
        if (n === "sobre" && (!cfg.soundHover || t - soundBusy < 220)) return      // no trepitja els altres sons
        soundLast[n] = t
        if (n !== "sobre") soundBusy = t
        Quickshell.execDetached([rice + "/bin/so", n, String(cfg.soundVol)])      // s'adapta a l'àudio de les apps
    }
    readonly property int space: Hyprland.focusedWorkspace?.id ?? 0
    property int spaceBefore: 0
    onSpaceChanged: { if (space > 0 && spaceBefore > 0) sound("escriptori"); if (space > 0) spaceBefore = space }
    // terminals: el closewindow només porta l'adreça, per això es recorda quines ho són
    readonly property var termClass: /^(kitty|foot|Alacritty|com\.mitchellh\.ghostty)$/
    property var terms: ({})
    Process {
        running: true; command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector { onStreamFinished: JSON.parse(text || "[]").forEach(c => { if (root.termClass.test(c.class)) root.terms[c.address.replace("0x", "")] = true }) }
    }
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "openwindow") {
                const d = e.data.split(",")
                if (root.termClass.test(d[2] ?? "")) { root.terms[d[0]] = true; root.sound("terminal") }
            } else if (e.name === "closewindow" && root.terms[e.data]) { delete root.terms[e.data]; root.sound("terminal-tanca") }
        }
    }
    onUnfoldChanged: sound(unfold ? "ginys-obre" : "ginys-tanca")
    Connections { target: Aj; function onOpenChanged() { root.sound(Aj.open ? "finestra" : "menu-tanca") } }
    onVolumeChanged: volumeTick.restart()
    onMutedChanged: if (!muted) volumeTick.restart()
    Timer { id: volumeTick; interval: 90; onTriggered: if (!root.muted) root.sound("volum") }
    readonly property bool onMains: !UPower.onBattery
    onOnMainsChanged: sound(onMains ? "endollat" : "desendollat")
    readonly property bool lowBattery: {
        const raw = UPower.displayDevice?.percentage ?? 0
        return UPower.onBattery && raw > 0 && (raw <= 1 ? raw * 100 : raw) <= 15
    }
    onLowBatteryChanged: if (lowBattery) sound("bateria")

    // actualitzacions pendents (repositoris i AUR), cada mitja hora
    property int updates: 0
    Process {
        id: counter
        command: [root.rice + "/bin/actualitzacions"]
        stdout: StdioCollector { onStreamFinished: { const v = text.trim().split(" ").map(Number); if (v.length === 2) root.updates = v[0] + v[1] } }
    }
    Timer { interval: 1800000; running: root.cfg.barUpdates; repeat: true; triggeredOnStart: true; onTriggered: counter.running = true }
    function update() { run("exec kitty --title Actualització sh -c 'paru -Syu; echo; echo \"Prem Retorn per tancar\"; read x; qs -p \"" + rice + "/quickshell\" ipc call ui toggle updates'") }

    // notificacions pendents al centre de swaync
    property int pending: 0
    property bool ccOpen: false          // el centre de swaync és obert: la pestanya del panell s'amaga per no trepitjar-lo
    onCcOpenChanged: { sound(ccOpen ? "menu" : "menu-tanca"); if (ccOpen && side) side = false }      // sona com els altres menús; i no es trepitgen: obrir-ne un tanca l'altre
    Process {
        running: true
        command: ["swaync-client", "-s"]
        stdout: SplitParser { onRead: d => { try { const j = JSON.parse(d); root.pending = j.count; root.ccOpen = j.visible } catch (e) {} } }
    }

    // system figures for the gauges
    property int gpu: 0                  // AMD, integrated
    property string nvState: "off"        // NVIDIA: off, idle or on
    property int nv: 0
    property int nvTemp: 0
    readonly property string nvSub: nvState === "on" ? nvTemp + " °C" : nvState === "idle" ? "en repòs" : "adormida"
    property int cpuTemp: 0
    property int gpuTemp: 0
    property real memUsed: 0
    property real memTotal: 0
    property int disk: 0
    property string ping: "…"
    Process {
        id: pinger
        command: ["sh", "-c", "g=$(ip route show default | awk '{print $3; exit}'); [ -n \"$g\" ] && ping -n -c1 -W1 \"$g\" | sed -n 's/.*time=\\([0-9.]*\\).*/\\1/p'"]
        stdout: StdioCollector { onStreamFinished: root.ping = text.trim() ? Math.round(Number(text.trim()) * 10) / 10 + " ms" : "sense xarxa" }
    }
    Timer { interval: 3000; running: root.sideOpen; repeat: true; triggeredOnStart: true; onTriggered: pinger.running = true }
    // notification history for the panel, read from the session bus; kept only in memory
    property var notes: []
    function addNote(line) {
        let m
        try { m = JSON.parse(line) } catch (e) { return }
        const d = m?.payload?.data
        if (m?.member !== "Notify" || !d) return
        const hints = d[6] ?? {}
        if (hints.transient?.data || hints["x-canonical-private-synchronous"]) return
        const plain = t => String(t ?? "").replace(/<[^>]*>/g, "").trim()
        // la mateixa icona que mostra swaync: la imatge de l'avís, la icona que demana l'aplicació o la de la seva entrada d'escriptori
        const file = p => p.startsWith("file://") ? p : p.startsWith("/") ? "file://" + p : ""
        const named = n => n ? (file(n) || Quickshell.iconPath(n, true)) : ""
        const entry = hints["desktop-entry"]?.data || d[0]
        const de = entry && DesktopEntries.applications.values.length ? DesktopEntries.heuristicLookup(entry) : null
        const icon = named(hints["image-path"]?.data ?? hints["image_path"]?.data ?? "") || named(d[2] ?? "") || named(de?.icon ?? "")
        const note = { app: d[0] || "sistema", title: plain(d[3]), body: plain(d[4]), time: Qt.formatDateTime(new Date(), "HH:mm"),
                       icon: icon, critical: (hints.urgency?.data ?? 1) >= 2 }
        notes = [note].concat(notes).slice(0, 30)
        // una finestreta més a dalt (si no és que només n'actualitza una que ja hi és)
        if (!dnd && !side && !d[1]) {
            const urg = hints.urgency?.data ?? 1, exp = Number(d[7] ?? -1)
            const ms = urg >= 2 ? Infinity : exp > 0 ? exp : (urg === 0 ? 5000 : 10000)
            notifUntil = notifUntil.concat([Date.now() + ms + 500])
        }
        // sense so amb "No molestar", si l'aplicació ho demana o si només actualitza un avís anterior
        if (!dnd && !hints["suppress-sound"]?.data && !d[1]) sound("avis")
    }
    // les finestretes de swaync surten a dalt a la dreta, a gridHead (swaync/style.css): els ginys de sota s'aparten
    // mentre hi són, com amb els menús. Hyprland diu quan la capa s'obre i es tanca; quantes n'hi ha ho comptem
    // amb el temps de cada avís (els de swaync: 5 s els baixos, 10 s els normals, els crítics fins que es tanquen)
    property bool notifOpen: false
    property var notifUntil: []        // quan caduca cada finestreta visible (ms; Infinity els crítics)
    readonly property int notifW: 460  // la targeta, com Toast.qml
    readonly property var notifRect: notifOpen && notifUntil.length
        ? { x: (Quickshell.screens[0]?.width ?? 1920) - gridSide - notifW, y: gridHead, w: notifW, h: Math.min(notifUntil.length, 4) * 110 - 8 }
        : null
    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            if (ev.data !== "swaync-notification-window") return
            if (ev.name === "openlayer") root.notifOpen = true
            else if (ev.name === "closelayer") { root.notifOpen = false; root.notifUntil = [] }
        }
    }
    Timer {
        interval: 1000; repeat: true; running: root.notifUntil.length > 0
        onTriggered: { const t = Date.now(); root.notifUntil = root.notifUntil.filter(u => u > t) }
    }
    function dropNote(i) { notes = notes.filter((x, k) => k !== i) }
    function dropNoteObj(o) { notes = notes.filter(x => x !== o) }      // per objecte: l'índex pot haver canviat mentre s'animava
    function clearNotes() { notes = []; run("swaync-client -C -sw") }
    Process {
        id: avisos
        running: true
        // bin/avisos: busctl monitor, però les imatges que venen dins l'avís (la foto de Discord) ja desades en fitxer
        command: [root.rice + "/bin/avisos"]
        stdout: SplitParser { onRead: d => root.addNote(d) }
        onExited: avisosTorna.restart()      // si s'atura (el bus es reinicia...), l'historial no s'ha de quedar sord
    }
    Timer { id: avisosTorna; interval: 2000; onTriggered: avisos.running = true }

    // network speed and uptime, only while the panel is open
    property string down: "…"
    property string up: "…"
    property string uptime: "…"
    property var netLast: null
    function rate(b) { return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " kB/s" }
    Process {
        id: traffic
        command: ["sh", "-c", "i=$(ip route show default | awk '{print $5; exit}'); cat /sys/class/net/$i/statistics/rx_bytes /sys/class/net/$i/statistics/tx_bytes 2>/dev/null || printf '0\\n0\\n'; cut -d' ' -f1 /proc/uptime"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.trim().split("\n").map(Number), t = Date.now()
                if (v.length < 3) return
                const l = root.netLast
                if (l && t - l[2] < 6000) { const s = (t - l[2]) / 1000; root.down = root.rate(Math.max(0, v[0] - l[0]) / s); root.up = root.rate(Math.max(0, v[1] - l[1]) / s) }
                root.netLast = [v[0], v[1], t]
                const h = Math.floor(v[2] / 3600), mi = Math.floor(v[2] % 3600 / 60)
                root.uptime = (h ? h + " h " : "") + mi + " min"
            }
        }
    }
    Timer { interval: 2000; running: root.sideOpen || root.cfg.barNet; repeat: true; triggeredOnStart: true; onTriggered: traffic.running = true }

    function toggleAt(n, item) { toggle(n, item.mapToItem(null, item.width / 2, 0).x + gridSide) }
    function openTray(it, item) { const same = open === "tray" && trayItem === it; open = ""; if (same) return; trayItem = it; toggleAt("tray", item) }

    // quick settings
    property bool wifiOn: true
    property bool dnd: false
    property bool night: false
    property bool caffeine: false
    property int bright: 100
    property int cpu: 0
    property int mem: 0
    property var cpuLast: [0, 0]
    readonly property var source: Pipewire.defaultAudioSource
    readonly property bool micMuted: source?.audio?.muted ?? false
    function toggleWifi() { run("nmcli radio wifi " + (wifiOn ? "off" : "on")); wifiOn = !wifiOn }
    function toggleDnd() { run("swaync-client -d -sw"); dnd = !dnd }
    function toggleNight() { run(night ? "pkill -x hyprsunset" : "exec hyprsunset -t " + Aj.cfg.nightTemp); night = !night }
    function setBright(v) { bright = Math.max(5, Math.round(v * 100)); run("brightnessctl -q s " + bright + "%") }
    Process { running: root.caffeine; command: ["systemd-inhibit", "--what=idle", "--who=barra", "--why=cafeina", "sleep", "infinity"] }
    Process {
        id: quick
        command: ["sh", "-c", "echo wifi $(nmcli radio wifi); echo dnd $(timeout 1 swaync-client -D); echo night $(pgrep -x -r R,S,D hyprsunset >/dev/null && echo 1 || echo 0); echo bright $(brightnessctl -m | cut -d, -f4 | tr -d %); awk '/^cpu /{t=0; for(n=2;n<=9;n++)t+=$n; print \"cpu\",t,$5+$6}' /proc/stat; awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{print \"mem\",int((t-a)*100/t),(t-a)/1048576,t/1048576}' /proc/meminfo; echo gpu $(cat /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -1); for h in /sys/class/hwmon/hwmon*; do n=$(cat $h/name); case $n in k10temp|coretemp) echo ctemp $(($(cat $h/temp1_input)/1000));; amdgpu) echo gtemp $(($(cat $h/temp1_input)/1000));; esac; done; echo disk $(df --output=pcent / | tail -1 | tr -dc 0-9); sh \"$0\"", root.rice + "/quickshell/nvidia.sh"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                for (const l of text.trim().split("\n")) {
                    const [k, a, b] = l.split(" ")
                    if (k === "wifi") root.wifiOn = a === "enabled"
                    else if (k === "dnd") root.dnd = a === "true"
                    else if (k === "night") root.night = a === "1"
                    else if (k === "bright") root.bright = Number(a)
                    else if (k === "mem") { const p = l.split(" "); root.mem = Number(a); root.memUsed = Number(p[2]); root.memTotal = Number(p[3]) }
                    else if (k === "gpu") root.gpu = Number(a)
                    else if (k === "nv") { root.nvState = a; root.nv = Number(b); root.nvTemp = Number(l.split(" ")[3]) }
                    else if (k === "ctemp") root.cpuTemp = Number(a)
                    else if (k === "gtemp") root.gpuTemp = Number(a)
                    else if (k === "disk") root.disk = Number(a)
                    else if (k === "cpu") {
                        const t = Number(a), i = Number(b), dt = t - root.cpuLast[0]
                        if (root.cpuLast[0] && dt > 0) root.cpu = Math.round(100 * (1 - (i - root.cpuLast[1]) / dt))
                        root.cpuLast = [t, i]
                    }
                }
            }
        }
    }
    // cada 2 s només si es veuen els mesuradors (panell obert, o ginys sense finestres a sobre); si no, la barra o res
    Timer { interval: root.sideOpen || (root.cfg.wGauges && !root.covered) ? 2000 : root.cfg.barSys ? 4000 : 15000; running: true; repeat: true; triggeredOnStart: true; onTriggered: quick.running = true }
    // el mode edició, el selector d'aparença i el menú d'apagada necessiten la pantalla: el panell es plega
    property string openBefore: ""
    onOpenChanged: {
        if (!open && openBefore && openBefore !== "walls") menuClose.restart()      // el de fons també el posa WallPicker
        openBefore = open
        if (open) menuClose.stop()
        if (open && open !== "walls") sound(open === "settings" ? "edicio" : open === "power" ? "apagada" : "menu")      // el de fons el posa WallPicker
        if (open === "settings" || open === "walls" || open === "power") side = false
        if (!open) { popRect = null; popOwner = null }      // cap menú obert: cap giny tapat
    }
    // en tancar, el mateix gest a la inversa; s'espera un instant per no sonar si només se salta d'un menú a un altre
    Timer { id: menuClose; interval: 60; onTriggered: if (!root.open) root.sound("menu-tanca") }
    onSideOpenChanged: if (sideOpen) quick.running = true
    // passar pàgina dins del panell obert (en desplegar-lo o plegar-lo ja sona el flap del panell)
    onPageChanged: if (sideOpen) sound(page ? "pagina" : "pagina-torna")
    onSideChanged: {
        // amb el panell obert, els avisos ja surten a la seva llista: res de finestretes a sobre
        run(side ? "swaync-client -Ia qs-panell; swaync-client --hide-all; swaync-client -cp" : "swaync-client -Ir qs-panell")
        // si es plega perquè s'obre una altra cosa, ja sona aquella
        if (!capturing && !["settings", "walls", "power"].includes(open)) panelSound.restart()      // en capturar ja sona l'obturador
    }
    // el so es dóna només quan el gest s'ha aturat: si es plega i desplega de pressa no s'amunteguen processos
    Timer { id: panelSound; interval: 45; onTriggered: if (!["settings", "walls", "power"].includes(root.open)) root.sound(root.side ? "panell-obre" : "panell-tanca") }
    function run(cmd) { Quickshell.execDetached(["sh", "-c", cmd]) }

    property alias cfg: adapter
    FileView {
        path: root.rice + "/quickshell/state.json"
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: adapter
            property string city: ""
            // the saved city arrives after the first timer tick, so ask again as soon as it is there
            onCityChanged: Qt.callLater(root.refreshWeather)
            property string wall: ""
            property bool wClock: true
            property bool wMusic: true
            property bool wWeather: true
            property bool wGauges: true
            property bool wLevels: true
            property bool wCalendar: true
            property bool wNotes: true
            property bool wClip: true
            property bool wSchedule: true
            property bool wNet: true
            property bool wProcs: true
            property bool wDisks: true
            property bool wViz: true
            property bool wGithub: true
            property bool wLyrics: true
            property string github: ""      // usuari de GitHub del giny; buit: no es demana res
            property bool vizMirror: true
            property bool clipHide: false
            property bool barMedia: true
            property bool sounds: true
            property bool soundHover: true
            property real soundVol: 0.55
            property bool barApps: true
            property bool barUpdates: false
            property bool barSys: true
            property bool barNet: false
            property bool barCount: true
            property bool barTray: true
            property bool barKeyboard: true
            property var cols: root.defaultCols
            property int ncols: 5          // columnes de la graella de ginys
        }
    }

    SystemClock { id: clk; precision: SystemClock.Seconds }
    readonly property date now: clk.date ?? new Date()      // el primer instant encara no té hora
    readonly property var locale: Qt.locale("ca_ES")

    readonly property var player: {
        // les trucades de Discord també surten com a reproductor: es descarten perquè els ginys i la barra segueixin amb la música
        const call = p => /discord|vesktop|webcord|legcord/i.test((p.dbusName ?? "") + " " + (p.identity ?? "") + " " + (p.desktopEntry ?? ""))
        const l = Mpris.players.values.filter(p => !call(p))
        // browser tabs often expose a player with no real metadata; prefer one that has some
        const rich = p => !!(p.trackArtist || p.trackArtUrl)
        return l.find(p => p.isPlaying && rich(p)) ?? l.find(p => p.isPlaying) ?? l.find(rich) ?? l[0] ?? null
    }
    readonly property bool playing: player?.isPlaying ?? false
    function mmss(s) { s = Math.max(0, Math.floor(s || 0)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }
    Timer { interval: 1000; repeat: true; running: root.playing; onTriggered: root.player.positionChanged() }

    // el volum de la font de la música (els fluxos de PipeWire de l'aplicació que fa de reproductor), no el del sistema
    readonly property var playerStreams: {
        const words = ((player?.identity ?? "") + " " + (player?.desktopEntry ?? "")).toLowerCase().split(/[^a-z0-9]+/).filter(w => w.length > 2 && w !== "mozilla")
        if (!words.length) return []
        return Pipewire.nodes.values.filter(n => n.isStream && n.audio && words.some(w =>
            ((n.properties["application.name"] ?? "") + " " + (n.properties["application.process.binary"] ?? "") + " " + (n.name ?? "")).toLowerCase().includes(w)))
    }
    PwObjectTracker { objects: root.playerStreams }
    readonly property bool playerHasVol: playerStreams.length > 0 || (player?.volumeSupported ?? false)
    readonly property real playerVol: playerStreams.length ? playerStreams[0].audio.volume : player?.volumeSupported ? player.volume : 0
    readonly property bool playerMuted: playerStreams.length ? playerStreams[0].audio.muted : false
    function setPlayerVol(v) {
        if (playerStreams.length) playerStreams.forEach(n => n.audio.volume = v)
        else if (player?.canControl && player?.volumeSupported) player.volume = v
    }
    function mutePlayer() { const m = !playerMuted; playerStreams.forEach(n => n.audio.muted = m) }

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [root.sink, root.source] }
    readonly property int volume: Math.round((sink?.audio?.volume ?? 0) * 100)
    readonly property bool muted: sink?.audio?.muted ?? false
    function addVolume(d) { if (sink?.audio) sink.audio.volume = Math.max(0, Math.min(1, sink.audio.volume + d)) }

    // visualiser: cava only runs while something that shows it is on screen and music plays
    property var bars: Array(28).fill(0)
    Process {
        // els ginys s'amaguen quan hi ha finestres: llavors no cal (si no, la capa de sota canvia a cada fotograma i Hyprland refà el vidre de tota la pantalla)
        running: root.playing && (root.open === "music" || (root.side && root.page === "music") || ((root.cfg.wMusic || root.cfg.wViz) && !root.covered))
        // només el flux del reproductor de música: les trucades i la resta d'àudio no hi entren
        command: [root.rice + "/bin/cava-musica", root.player?.identity ?? ""]
        stdout: SplitParser { onRead: d => root.bars = d.split(";").slice(0, 28).map(v => Number(v) / 100) }
        onRunningChanged: if (!running) root.bars = Array(28).fill(0)
    }

    property string net: "…"
    Process {
        id: nm
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE,CONNECTION device | awk -F: '$2 ~ /^(connected|connectat)/ && ($1==\"wifi\"||$1==\"ethernet\"){print $1\":\"$3; exit}'; nmcli -t -f ACTIVE,SIGNAL device wifi list --rescan no | awk -F: '$1==\"yes\"||$1==\"sí\"{print $2; exit}'"]
        environment: ({ LC_ALL: "C.UTF-8" })
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n")
                if (!l[0]) root.net = "sense xarxa"
                else if (l[0].startsWith("ethernet")) root.net = "cable"
                else root.net = (l[1] ?? "?") + "%"
            }
        }
    }
    Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: nm.running = true }

    // weather (Open-Meteo): on ets de veritat (bin/on-soc: GeoClue amb les xarxes Wi-Fi properes); si no se sap, la ciutat dels ajustos
    property var weather: null
    property string weatherError: ""
    function get(url, cb) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            if (x.status === 200) cb(JSON.parse(x.responseText))
            else root.weatherError = "sense connexió"
        }
        x.open("GET", url); x.send()
    }
    Process {
        id: whereAmI
        command: [root.rice + "/bin/on-soc"]
        stdout: StdioCollector { onStreamFinished: {
            const f = text.trim().split(/\s+/), lat = Number(f[0]), lon = Number(f[1])
            root.placeFrom(f.length >= 2 && !isNaN(lat) && !isNaN(lon) ? { lat: lat, lon: lon, name: f.slice(3).join(" ") } : null)
        } }
        onExited: code => { if (code !== 0) root.placeFrom(null) }
    }
    property bool placeDone: false
    function refreshWeather() { weatherError = ""; placeDone = false; whereAmI.running = true }
    readonly property bool weatherBusy: whereAmI.running      // buscant on som (fins a 25 s) abans de demanar el temps
    function km(a, b) {       // distància aproximada entre dos punts
        const r = Math.PI / 180, x = (b.lon - a.lon) * r * Math.cos((a.lat + b.lat) / 2 * r), y = (b.lat - a.lat) * r
        return Math.sqrt(x * x + y * y) * 6371
    }
    // amb la posició: el nom del poble que diu on-soc (si no en té, el de la ciutat dels ajustos si és a prop)
    function placeFrom(here) {
        if (placeDone) return
        placeDone = true
        const c = cfg.city.trim()
        if (!c && !here) { weather = null; return }
        if (here?.name) { forecast(here, here.name); return }
        if (!c) { forecast(here, "ubicació actual"); return }
        get("https://geocoding-api.open-meteo.com/v1/search?count=1&language=ca&name=" + encodeURIComponent(c), g => {
            const p = g.results?.[0]
            if (here) forecast(here, p && km(here, { lat: p.latitude, lon: p.longitude }) < 15 ? p.name : "ubicació actual")
            else if (p) forecast({ lat: p.latitude, lon: p.longitude }, p.name)
            else { root.weather = null; root.weatherError = "ciutat no trobada" }
        })
    }
    function forecast(at, name) {
        get("https://api.open-meteo.com/v1/forecast?timezone=auto&forecast_days=2&current=temperature_2m,apparent_temperature,weather_code,relative_humidity_2m,wind_speed_10m&daily=temperature_2m_max,temperature_2m_min&hourly=temperature_2m,weather_code&latitude=" + at.lat.toFixed(3) + "&longitude=" + at.lon.toFixed(3), w => {
            const i = w.hourly.time.findIndex(t => t > w.current.time)
            root.weather = { name: name, temp: Math.round(w.current.temperature_2m), feels: Math.round(w.current.apparent_temperature), code: w.current.weather_code,
                hum: w.current.relative_humidity_2m, wind: Math.round(w.current.wind_speed_10m), max: Math.round(w.daily.temperature_2m_max[0]), min: Math.round(w.daily.temperature_2m_min[0]),
                hours: [0, 3, 6, 9].map(k => ({ h: w.hourly.time[i + k].slice(11, 16), t: Math.round(w.hourly.temperature_2m[i + k]), code: w.hourly.weather_code[i + k] })) }
        })
    }
    function sky(c) { return c === 0 ? "serè" : c <= 2 ? "poc ennuvolat" : c === 3 ? "ennuvolat" : c <= 48 ? "boira" : c <= 67 ? "pluja" : c <= 77 ? "neu" : c <= 82 ? "ruixats" : c <= 86 ? "neu" : "tempesta" }
    function skyIcon(c) { return c === 0 ? "󰖙" : c <= 3 ? "󰖕" : c <= 48 ? "󰖑" : (c <= 67 || (c >= 80 && c <= 82)) ? "󰖗" : c <= 86 ? "󰖘" : "󰖓" }
    // every 15 min; every minute while there is nothing to show (no network yet at login)
    Timer { interval: root.weather ? 900000 : 60000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refreshWeather() }

    // wallpapers are landscape photos in rice/walls (or <pictures folder>/Fons, bin/imatges), drawn by Wall.qml
    readonly property string defaultWall: rice + "/walls/06-everest.jpg"
    // els fons també poden ser vídeos en bucle; el primer fotograma es desa a la memòria cau
    function isVideo(p) { return /\.(mp4|webm|mkv)$/i.test(p) }
    function poster(p) { return Quickshell.env("HOME") + "/.cache/crom-walls/" + p.replace(/\//g, "_") + ".jpg" }

    // vidre fals: el fons ja desenfocat (bin/fons-vidre) que mostren els Frame en lloc del desenfocament d'Hyprland.
    // Així la barra i els ginys no fan treballar la gràfica a cada fotograma. Si és un vídeo, el seu primer fotograma.
    property string glassWall: ""
    readonly property string glassSrc: cfg.wall && cfg.wall !== "live" ? cfg.wall : ""
    readonly property int barReserve: 48       // l'espai que la barra es reserva a dalt (marge 8 + alçada 40)
    onGlassSrcChanged: makeGlass()
    function makeGlass() {
        glassMake.running = false
        if (!glassSrc) { glassWall = ""; return }
        const sc = Quickshell.screens[0]
        const k = sc?.devicePixelRatio ?? 1
        glassMake.out = Quickshell.env("HOME") + "/.cache/crom-walls/vidre-" + glassSrc.replace(/\//g, "_") + ".jpg"
        glassMake.command = [rice + "/bin/fons-vidre", glassSrc, glassMake.out, String(Math.round((sc?.width ?? 1920) * k)), String(Math.round((sc?.height ?? 1080) * k))]
        glassMake.running = true
    }
    Process { id: glassMake; property string out: ""; onExited: code => { if (code === 0) root.glassWall = "file://" + out } }
    Timer { running: true; interval: 1500; onTriggered: if (!root.glassWall) root.makeGlass() }      // a l'arrencada, quan ja s'ha llegit el fons desat
    function applyWall() {
        if (!cfg.wall || cfg.wall === "live") setWall(defaultWall)
        run("pkill -x fons; pkill -x hyprpaper; true")
    }
    function setWall(w) {
        cfg.wall = w
        // a screen sized PNG copy for the lock screen and the fallback session
        Quickshell.execDetached(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-vf", "scale=2560:1600:force_original_aspect_ratio=increase:flags=lanczos,crop=2560:1600", "-frames:v", "1", rice + "/wallpaper.png"])
    }
    Timer { interval: 1500; running: true; onTriggered: root.applyWall() }
}
