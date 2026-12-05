import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
Glass {
    id: s
    name: "sound"; title: "so"; w: 360
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && !n.isStream)
    PwObjectTracker { objects: s.visible ? s.nodes : [] }
    function label(n) { return n.description || n.nickname || n.name }
    Fader { Layout.fillWidth: true; icon: St.muted ? "󰖁" : "󰕾"; value: St.volume / 100; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v } onIconClicked: if (St.sink?.audio) St.sink.audio.muted = !St.muted }
    Fader { Layout.fillWidth: true; icon: St.micMuted ? "󰍭" : "󰍬"; value: St.source?.audio?.volume ?? 0; onMoved: v => { if (St.source?.audio) St.source.audio.volume = v } onIconClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
    T { text: "sortida"; color: Theme.muted; font.pixelSize: 11 }
    Repeater {
        model: s.nodes.filter(n => n.isSink)
        Entry { required property var modelData; icon: "󰓃"; title: s.label(modelData); on: St.sink === modelData; onClicked: Pipewire.preferredDefaultAudioSink = modelData }
    }
    T { text: "entrada"; color: Theme.muted; font.pixelSize: 11 }
    Repeater {
        model: s.nodes.filter(n => !n.isSink)
        Entry { required property var modelData; icon: "󰍬"; title: s.label(modelData); on: St.source === modelData; onClicked: Pipewire.preferredDefaultAudioSource = modelData }
    }
    Btn { Layout.fillWidth: true; framed: true; icon: "󰘮"; label: "més ajustos de so"; onClicked: Aj.show("sound") }
}
