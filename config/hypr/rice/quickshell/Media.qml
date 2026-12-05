import QtQuick
import QtQuick.Layouts
// compact player card with a thin progress line
Rectangle {
    Layout.fillWidth: true; implicitHeight: 74; radius: Theme.r; color: Theme.card; border.width: 1; border.color: Theme.line
    RowLayout {
        x: 10; y: 9; width: parent.width - 20; spacing: 10
        Cover { Layout.preferredWidth: 44; Layout.preferredHeight: 44 }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 2
            T { Layout.fillWidth: true; text: St.player?.trackTitle || "res en reproducció"; font.pixelSize: 12; font.bold: true }
            T { Layout.fillWidth: true; text: St.player?.trackArtist || ""; font.pixelSize: 10; color: Theme.muted }
        }
        Btn { icon: "󰒮"; framed: true; onClicked: St.player?.previous() }
        Btn { icon: St.playing ? "󰏤" : "󰐊"; framed: true; on: St.playing; onClicked: St.player?.togglePlaying() }
        Btn { icon: "󰒭"; framed: true; onClicked: St.player?.next() }
    }
    Rectangle {
        x: 14; anchors.bottom: parent.bottom; anchors.bottomMargin: 8; width: parent.width - 28; height: 4; radius: 2; color: "#30ffffff"
        Rectangle { height: parent.height; radius: 2; color: Theme.text; width: St.player && St.player.length > 0 ? parent.width * Math.min(1, St.player.position / St.player.length) : 0 }
    }
}
