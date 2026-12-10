import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
PanelPage {
    id: s
    name: "sound"; title: "so"; w: 360
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && !n.isStream)
    // el so que fa cada aplicació (fluxos de reproducció); no els sons del mateix escriptori (bin/so, amb pw-play)
    readonly property var apps: Pipewire.nodes.values.filter(n => n.isStream && n.audio && n.properties["media.class"] === "Stream/Output/Audio"
        && !["pw-play", "pw-cat", "paplay", "aplay"].includes(n.properties["application.process.binary"] ?? ""))
    PwObjectTracker { objects: s.visible ? s.nodes.concat(s.apps) : [] }
    function appName(n) { return n.properties["application.name"] || n.properties["application.process.binary"] || n.name || "aplicació" }
    function appIcon(n) {
        const p = n.properties
        for (const k of [p["application.icon-name"], p["application.process.binary"], (p["application.name"] ?? "").toLowerCase()])
            if (k) { const i = Quickshell.iconPath(k, true); if (i) return i }
        return ""
    }
    function label(n) { return n.description || n.nickname || n.name }
    Fader { Layout.fillWidth: true; icon: St.muted ? "󰖁" : "󰕾"; value: St.volume / 100; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v } onIconClicked: if (St.sink?.audio) St.sink.audio.muted = !St.muted }
    Fader { Layout.fillWidth: true; icon: St.micMuted ? "󰍭" : "󰍬"; value: St.source?.audio?.volume ?? 0; onMoved: v => { if (St.source?.audio) St.source.audio.volume = v } onIconClicked: if (St.source?.audio) St.source.audio.muted = !St.micMuted }
    Sec { name: "aplicacions" }
    T { visible: s.apps.length === 0; text: "cap aplicació fa so ara mateix"; color: Theme.muted; font.pixelSize: 11; Layout.leftMargin: 4 }
    Repeater {
        model: s.apps
        ColumnLayout {
            id: app
            required property var modelData
            readonly property string what: modelData.properties["media.name"] ?? ""
            Layout.fillWidth: true; spacing: 5
            RowLayout {
                Layout.leftMargin: 4; spacing: 7
                Item {
                    implicitWidth: 16; implicitHeight: 16
                    AppIcon { id: ai; anchors.fill: parent; source: s.appIcon(app.modelData); visible: source != "" && status !== Image.Error }
                    Ic { anchors.centerIn: parent; visible: !ai.visible; text: "󰎆"; size: 14; color: Theme.muted }
                }
                T { text: s.appName(app.modelData); font.pixelSize: 11; font.bold: true }
                T { Layout.fillWidth: true; visible: app.what !== "" && app.what !== s.appName(app.modelData); text: app.what; elide: Text.ElideRight; font.pixelSize: 10; color: Theme.muted }
            }
            Fader {
                Layout.fillWidth: true; icon: app.modelData.audio.muted ? "󰖁" : "󰕾"; value: app.modelData.audio.volume
                onMoved: v => app.modelData.audio.volume = v
                onIconClicked: app.modelData.audio.muted = !app.modelData.audio.muted
            }
        }
    }
    Sec { name: "sortida" }
    Repeater {
        model: s.nodes.filter(n => n.isSink)
        Entry { required property var modelData; icon: "󰓃"; title: s.label(modelData); on: St.sink === modelData; onClicked: Pipewire.preferredDefaultAudioSink = modelData }
    }
    Sec { name: "entrada" }
    Repeater {
        model: s.nodes.filter(n => !n.isSink)
        Entry { required property var modelData; icon: "󰍬"; title: s.label(modelData); on: St.source === modelData; onClicked: Pipewire.preferredDefaultAudioSource = modelData }
    }
    Btn { Layout.fillWidth: true; framed: true; icon: "󰘮"; label: "més ajustos de so"; onClicked: Aj.show("sound") }
}
