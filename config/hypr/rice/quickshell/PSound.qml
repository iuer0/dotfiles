import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
SPage {
    id: p
    readonly property var outs: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var ins: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink && !n.name.startsWith("speech-dispatcher"))
    PwObjectTracker { objects: p.streams }
    SHead { name: "sons de l'escriptori" }
    SSwitch { title: "Efectes de so"; sub: "suaus; segueixen el volum de les apps i en una trucada baixen una mica"; on: St.cfg.sounds; onToggled: v => { St.cfg.sounds = v; if (v) St.sound("finestra") } }
    SSwitch { title: "So en passar per sobre dels botons"; on: St.cfg.soundHover; onToggled: v => St.cfg.soundHover = v }
    SSlider { title: "Volum dels efectes"; from: 0; to: 100; step: 5; unit: "%"; value: Math.round(St.cfg.soundVol * 100); onMoved: v => { St.cfg.soundVol = v / 100; St.sound("menu") } }
    SRow { title: "Escolta'ls"
        Repeater { model: [{ n: "avis", t: "avís" }, { n: "panell-obre", t: "panell" }, { n: "pagina", t: "pàgina" }, { n: "commuta", t: "interruptor" }, { n: "ginys-obre", t: "ginys" }, { n: "captura", t: "captura" }]
            Btn { required property var modelData; framed: true; label: modelData.t; onClicked: St.sound(modelData.n) } } }
    SHead { name: "sortida" }
    SSlider { title: "Volum"; from: 0; to: 100; unit: "%"; value: St.volume; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v / 100 } }
    SSwitch { title: "Silencia"; on: St.muted; onToggled: v => { if (St.sink?.audio) St.sink.audio.muted = v } }
    SChoice { title: "Dispositiu"; options: p.outs.map(n => ({ v: n.id, t: n.description || n.name })); value: St.sink?.id; onPicked: v => Pipewire.preferredDefaultAudioSink = p.outs.find(n => n.id === v) }
    SHead { name: "entrada" }
    SSlider { title: "Volum del micròfon"; from: 0; to: 100; unit: "%"; value: Math.round((St.source?.audio?.volume ?? 0) * 100); onMoved: v => { if (St.source?.audio) St.source.audio.volume = v / 100 } }
    SSwitch { title: "Silencia el micròfon"; on: St.micMuted; onToggled: v => { if (St.source?.audio) St.source.audio.muted = v } }
    SChoice { title: "Dispositiu"; options: p.ins.map(n => ({ v: n.id, t: n.description || n.name })); value: St.source?.id; onPicked: v => Pipewire.preferredDefaultAudioSource = p.ins.find(n => n.id === v) }
    SHead { name: "aplicacions"; visible: p.streams.length > 0 }
    Repeater { model: p.streams
        SSlider { required property var modelData; title: modelData.properties["application.name"] || modelData.name; from: 0; to: 100; unit: "%"; value: Math.round((modelData.audio?.volume ?? 0) * 100); onMoved: v => modelData.audio.volume = v / 100 } }
    property var sinks: []
    property var inputs: []
    property var cards: []
    property string seen: ""
    SCmd { id: pa; command: ["sh", "-c", "pactl -f json list sinks; echo; echo @@; pactl -f json list sink-inputs; echo; echo @@; pactl -f json list cards"]
        onDone: t => {
            if (t === p.seen) return
            const [a, b, c] = t.split("@@").map(x => { try { return JSON.parse(x) } catch (e) { return [] } })
            const inputs = b.map(i => ({ id: i.index, sink: i.sink, name: i.properties["application.name"] || "aplicació " + i.index })).filter(i => !i.name.startsWith("speech-dispatcher"))
            const cards = c.map(k => ({ id: k.name, title: k.properties["device.description"] || k.name, active: k.active_profile,
                profiles: Object.entries(k.profiles).filter(([n, v]) => v.available !== false).map(([n, v]) => ({ v: n, t: v.description })) }))
            const sinks = a.map(k => ({ id: k.index, name: k.name, title: k.description }))
            if (JSON.stringify([sinks, inputs, cards]) !== JSON.stringify([p.sinks, p.inputs, p.cards])) { p.sinks = sinks; p.inputs = inputs; p.cards = cards }
        } }
    Timer { interval: 2000; running: true; repeat: true; onTriggered: pa.again() }
    Timer { id: soon; interval: 400; onTriggered: pa.again() }
    SHead { name: "per on sona cada aplicació"; visible: p.inputs.length > 0 && p.sinks.length > 1 }
    Repeater { model: p.sinks.length > 1 ? p.inputs : []
        SChoice { required property var modelData; title: modelData.name; options: p.sinks.map(k => ({ v: k.id, t: k.title })); value: modelData.sink
            onPicked: v => { Quickshell.execDetached(["pactl", "move-sink-input", String(modelData.id), String(v)]); soon.restart() } } }
    SHead { name: "perfil de cada targeta"; visible: p.cards.length > 0 }
    Repeater { model: p.cards
        SChoice { required property var modelData; title: modelData.title; options: modelData.profiles; value: modelData.active
            onPicked: v => { Quickshell.execDetached(["pactl", "set-card-profile", modelData.id, v]); soon.restart() } } }
}
