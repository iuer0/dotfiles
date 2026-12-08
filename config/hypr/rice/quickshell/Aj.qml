pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
// engine of the settings window: keeps only what the user changed, writes rice/ajustos.lua and applies it live
Singleton {
    id: a
    property bool open: false
    property string page: "mouse"
    function show(p) {
        St.open = ""; St.side = false; page = p
        if (!open) open = true
        else Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ window = \"title:^Configuració del sistema$\" })"])
    }
    property var live: ({})          // current Hyprland values, by "section:option"
    property var def: ({ speed: 1, cursor: "Adwaita", cursorSize: 24 })

    readonly property var watched: ["input:sensitivity", "input:accel_profile", "input:left_handed", "input:natural_scroll", "input:scroll_factor",
        "input:touchpad:natural_scroll", "input:touchpad:tap_to_click", "input:touchpad:disable_while_typing", "input:touchpad:scroll_factor",
        "input:follow_mouse", "input:kb_layout", "input:kb_variant", "input:kb_options", "input:repeat_rate", "input:repeat_delay", "input:numlock_by_default",
        "general:gaps_in", "general:gaps_out", "general:border_size", "general:layout", "master:mfact",
        "decoration:rounding", "decoration:active_opacity", "decoration:inactive_opacity", "decoration:blur:enabled", "decoration:blur:size",
        "decoration:blur:passes", "decoration:shadow:enabled", "animations:enabled", "misc:vrr"]
    Process {
        id: reader
        command: ["sh", "-c", "for o in \"$@\"; do hyprctl getoption \"$o\" -j | tr -d '\\n'; echo; done", "sh"].concat(a.watched)
        stdout: StdioCollector {
            onStreamFinished: {
                const v = {}
                for (const l of text.split("\n")) {
                    try {
                        const o = JSON.parse(l)
                        v[o.option] = o.bool !== undefined ? o.bool : o.int !== undefined ? o.int : o.float !== undefined ? o.float
                            : o.str !== undefined ? (o.str === "[[EMPTY]]" ? "" : o.str) : o.css !== undefined ? Number(String(o.css).split(" ")[0]) : undefined
                    } catch (e) {}
                }
                a.live = v
            }
        }
    }
    function read() { reader.running = true }
    function get(k, fallback) { const v = cfg.hypr[k] !== undefined ? cfg.hypr[k] : live[k]; return v === undefined ? fallback : v }

    function lua(v) { return typeof v === "string" ? JSON.stringify(v.replace(/[\x00-\x1f]/g, " ")) : String(v) }
    function table(k, v) { return k.split(":").reduceRight((inner, key) => "{ " + key + " = " + inner + " }", lua(v)) }
    function set(k, v) {
        const h = Object.assign({}, cfg.hypr); h[k] = v; cfg.hypr = h
        Quickshell.execDetached(["hyprctl", "eval", "hl.config(" + table(k, v) + ")"])
        save()
    }
    function animLines() {
        const s = cfg.speed
        if (s === 1) return []
        const base = [["windows", 4, "crom", ""], ["windowsIn", 4, "crom", "popin 88%"], ["windowsOut", 2, "crom", "popin 92%"], ["fade", 3, "crom", ""],
            ["layers", 3, "crom", "fade"], ["workspaces", 4.5, "rebot", "slide"], ["border", 5, "crom", ""]]
        return base.map(b => "hl.animation({ leaf = \"" + b[0] + "\", enabled = true, speed = " + (b[1] * s).toFixed(2) + ", bezier = \"" + b[2] + "\"" + (b[3] ? ", style = \"" + b[3] + "\"" : "") + " })")
    }
    function monitorLine(m) {
        if (m.disabled) return "hl.monitor({ output = " + lua(m.name) + ", disabled = true })"
        return "hl.monitor({ output = " + lua(m.name) + ", mode = " + lua(m.mode) + ", position = " + lua(m.position || "auto") + ", scale = " + Number(m.scale)
            + (m.transform ? ", transform = " + Number(m.transform) : "") + (m.mirror ? ", mirror = " + lua(m.mirror) : "") + " })"
    }
    function script() {
        const out = ["-- Escrit per la finestra de configuració (rice/quickshell/Aj.qml). No cal editar-lo a mà."]
        for (const k in cfg.hypr) out.push("hl.config(" + table(k, cfg.hypr[k]) + ")")
        out.push(...animLines())
        out.push(...padLines())
        if (cfg.monitor.name && !(cfg.monitors || {})[cfg.monitor.name]) out.push(monitorLine(cfg.monitor))
        for (const n in cfg.monitors || {}) out.push(monitorLine(cfg.monitors[n]))
        if (cfg.cursor !== def.cursor || cfg.cursorSize !== def.cursorSize) {
            out.push("hl.env(\"XCURSOR_THEME\", " + lua(cfg.cursor) + ")", "hl.env(\"XCURSOR_SIZE\", \"" + cfg.cursorSize + "\")", "hl.env(\"HYPRCURSOR_SIZE\", \"" + cfg.cursorSize + "\")")
        }
        const auto = (cfg.autostart || []).map(c => "    hl.exec_cmd(" + lua(c) + ")")
        if (cfg.cursor !== def.cursor || cfg.cursorSize !== def.cursorSize) auto.push("    hl.exec_cmd(" + lua("hyprctl setcursor " + cfg.cursor + " " + cfg.cursorSize) + ")")
        if (auto.length) out.push("hl.on(\"hyprland.start\", function()", ...auto, "end)")
        return out.join("\n") + "\n"
    }
    // el panell tàctil té la seva pròpia configuració de dispositiu, així "Velocitat del punter" només mou el ratolí
    property var pads: []
    Process {
        running: true
        command: ["sh", "-c", "hyprctl devices -j"]
        stdout: StdioCollector { onStreamFinished: { try { a.pads = JSON.parse(text).mice.map(m => m.name).filter(n => /touchpad/i.test(n)) } catch (e) {} } }
    }
    function padLines() { return a.pads.map(n => "hl.device({ name = " + lua(n) + ", sensitivity = " + Number(cfg.padSens).toFixed(2) + " })") }
    onPadsChanged: if (pads.length) { for (const l of padLines()) Quickshell.execDetached(["hyprctl", "eval", l]); save() }
    function setPad(v) { cfg.padSens = v; for (const l of padLines()) Quickshell.execDetached(["hyprctl", "eval", l]); save() }
    function save() { writer.restart() }
    Timer { id: writer; interval: 300; onTriggered: out.setText(a.script()) }
    FileView { id: out; path: St.rice + "/ajustos.lua"; preload: false; printErrors: false; atomicWrites: true }
    // forget every change made here and go back to what hyprland.lua says
    function resetKeys(keys) {
        const h = Object.assign({}, cfg.hypr); for (const k of keys) delete h[k]; cfg.hypr = h
        out.setText(script()); reload.restart()
    }
    Timer { id: reload; interval: 400; onTriggered: { St.run("hyprctl reload"); again.restart() } }
    Timer { id: again; interval: 900; onTriggered: a.read() }

    function setSpeed(s) { cfg.speed = s; out.setText(script()); reload.restart() }
    function setCursor(name, size) {
        cfg.cursor = name; cfg.cursorSize = size; save()
        Quickshell.execDetached([St.rice + "/bin/cursor-posa", name, String(size)])      // Hyprland, GTK, X11 i systemd
    }

    // screen changes are tried first and undone unless confirmed
    property var trial: null
    property int left: 0
    function tryMonitor(m) { trial = m; left = 15; Quickshell.execDetached(["hyprctl", "eval", monitorLine(m)]) }
    function keepMonitor() { const h = Object.assign({}, cfg.monitors); h[trial.name] = trial; cfg.monitors = h; trial = null; save() }
    function dropMonitor() { trial = null; St.run("hyprctl reload") }
    Timer { interval: 1000; repeat: true; running: a.trial !== null; onTriggered: if (--a.left <= 0) a.dropMonitor() }

    // compartir pantalla: xdph.conf, amb el selector propi (rice/bin/compartir)
    function setShare(key, v) {
        const o = Object.assign({ fps: 120, token: false }, cfg.share); o[key] = v; cfg.share = o
        shareFile.setText("# Escrit per la finestra de configuració (Compartir i capturar)\nscreencopy {\n    custom_picker_binary = " + St.rice + "/bin/compartir\n    max_fps = " + o.fps
            + "\n    allow_token_by_default = " + (o.token ? "true" : "false") + "\n}\n")
        restartPortal.restart()
    }
    FileView { id: shareFile; path: Quickshell.env("HOME") + "/.config/hypr/xdph.conf"; preload: false; atomicWrites: true }
    Timer { id: restartPortal; interval: 700; onTriggered: St.run("systemctl --user restart xdg-desktop-portal-hyprland") }

    // idle times (seconds, 0 = never) rewrite hypridle.conf
    function setIdle(key, v) {
        const i = Object.assign({ lock: 600, off: 660, suspend: 1800 }, cfg.idle); i[key] = v; cfg.idle = i
        const L = (t, on, resume) => t ? "listener {\n    timeout = " + t + "\n    on-timeout = " + on + "\n" + (resume ? "    on-resume = " + resume + "\n" : "") + "}\n" : ""
        const dpms = s => "hyprctl dispatch 'hl.dsp.dpms({action = \"" + s + "\"})'"
        idleFile.setText("general {\n    lock_cmd = ~/.config/hypr/rice/bin/bloqueja\n    before_sleep_cmd = loginctl lock-session\n    after_sleep_cmd = " + dpms("on") + "\n}\n"
            + L(i.lock, "loginctl lock-session") + L(i.off, dpms("off"), dpms("on")) + L(i.suspend, "systemctl suspend"))
        restartIdle.restart()
    }
    FileView { id: idleFile; path: Quickshell.env("HOME") + "/.config/hypr/hypridle.conf"; preload: false; atomicWrites: true }
    Timer { id: restartIdle; interval: 700; onTriggered: St.run("pkill -x hypridle; sleep 0.3; exec hypridle") }

    onOpenChanged: if (open) { St.open = ""; read() }
    // a reload can cut off a pending write, so bring the Lua file up to date on start
    Component.onCompleted: if (Object.keys(cfg.hypr).length) save()
    property alias cfg: adapter
    FileView {
        path: St.rice + "/quickshell/ajustos.json"
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: adapter
            property var hypr: ({})
            property var monitor: ({})
            property var monitors: ({})
            property var share: ({ fps: 120, token: false })
            property var idle: ({ lock: 600, off: 660, suspend: 1800 })
            property var autostart: []
            property real speed: 1
            property string cursor: "Adwaita"
            property int cursorSize: 24
            property int nightTemp: 4000
            property real padSens: 0          // velocitat pròpia del panell tàctil: la del ratolí no l'afecta
        }
    }
}
