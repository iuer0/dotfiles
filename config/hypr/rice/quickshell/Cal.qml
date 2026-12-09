pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
// esdeveniments del Google Calendar (bin/calendari els baixa a ~/.cache/crom-calendari/events.json).
// Cada 15 minuts, i cada vegada que s'obre el calendari al panell.
Singleton {
    id: cal
    readonly property string file: Quickshell.env("HOME") + "/.cache/crom-calendari/events.json"
    property string status: ""          // ok, nourl, nodeps, offline ("" encara no se sap)
    property var events: []
    property string updated: ""
    readonly property bool configured: status !== "" && status !== "nourl"
    // per dia: "aaaa-mm-dd" → esdeveniments
    readonly property var byDate: {
        const m = {}
        for (const e of events) (m[e.date] = m[e.date] ?? []).push(e)
        return m
    }
    function key(d) { return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0") }
    function on(d) { return byDate[key(d)] ?? [] }
    // els propers: avui (els que encara no s'han acabat) i els dies que vénen
    function upcoming(n) {
        const today = key(St.now), hm = Qt.formatTime(St.now, "HH:mm")
        return events.filter(e => e.date > today || (e.date === today && (e.allDay || !e.end || e.end > hm))).slice(0, n)
    }
    function when(e) { return e.allDay ? "tot el dia" : e.start && e.end ? e.start + "–" + e.end : e.start ? "des de " + e.start : "fins a " + e.end }
    function dayName(date) {
        const d = new Date(date + "T12:00:00"), t = new Date(St.now.getFullYear(), St.now.getMonth(), St.now.getDate(), 12)
        const diff = Math.round((d - t) / 864e5)
        return diff === 0 ? "avui" : diff === 1 ? "demà" : St.locale.toString(d, diff < 7 ? "dddd" : "ddd d MMM")
    }
    readonly property string hint: status === "nourl" ? "per veure el Google Calendar, desa l'adreça secreta iCal a ~/.config/crom-privat/google-calendar.url"
        : status === "nodeps" ? "falten python-icalendar i python-recurring-ical-events"
        : status === "offline" ? "sense connexió amb Google Calendar" : ""

    function refresh() { if (!fetch.running) fetch.running = true }
    Process {
        id: fetch
        command: [St.rice + "/bin/calendari"]
        onExited: view.reload()
    }
    FileView {
        id: view
        path: cal.file; watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const j = JSON.parse(text())
                cal.status = j.status ?? ""; cal.events = j.events ?? []
                if (j.updated) cal.updated = j.updated
            } catch (e) {}
        }
    }
    Timer { interval: 900000; running: true; repeat: true; triggeredOnStart: true; onTriggered: cal.refresh() }
    // en obrir el calendari del panell, al dia
    Connections { target: St; function onPageChanged() { if (St.page === "calendar") cal.refresh() } }
}
