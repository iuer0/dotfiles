import QtQuick
import QtQuick.Layouts
ColumnLayout {
    spacing: 10
    RowLayout {
        spacing: 12
        Cover { Layout.preferredWidth: 84; Layout.preferredHeight: 84 }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 4
            T { Layout.fillWidth: true; text: St.player?.trackTitle || "res en reproducció"; font.pixelSize: 15; font.bold: true }
            T { Layout.fillWidth: true; text: St.player?.trackArtist || "// node_00"; color: Theme.muted }
            T { Layout.fillWidth: true; text: St.player?.identity ?? ""; color: Theme.hot; font.pixelSize: 11 }
        }
    }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: 4; radius: 2; color: Theme.line
        readonly property real f: St.player && St.player.length > 0 ? Math.min(1, St.player.position / St.player.length) : 0
        Rectangle { width: parent.width * parent.f; height: parent.height; radius: 2; color: Theme.hot }
        MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: e => { if (St.player?.canSeek) St.player.position = St.player.length * Math.max(0, Math.min(1, (e.x - 6) / parent.width)) } }
    }
    RowLayout {
        T { text: St.mmss(St.player?.position); color: Theme.muted; font.pixelSize: 11 }
        Item { Layout.fillWidth: true }
        Btn { icon: "󰒮"; framed: true; onClicked: St.player?.previous() }
        Btn { icon: St.playing ? "󰏤" : "󰐊"; framed: true; on: St.playing; implicitWidth: 46; onClicked: St.player?.togglePlaying() }
        Btn { icon: "󰒭"; framed: true; onClicked: St.player?.next() }
        Item { Layout.fillWidth: true }
        T { text: St.mmss(St.player?.length); color: Theme.muted; font.pixelSize: 11 }
    }
    Bars { Layout.fillWidth: true; Layout.preferredHeight: 44 }
}
