import QtQuick
import QtQuick.Layouts
// compact player card with a thin progress line
// amb canOpen, un clic a la targeta la desplega i mostra el volum de l'aplicació que sona (no el del sistema)
Rectangle {
    id: m
    property bool canOpen: false
    property bool open: false
    property string more: ""        // pàgina del panell amb el reproductor sencer (fletxa a la dreta)
    Layout.fillWidth: true; implicitHeight: open ? 120 : 74; radius: Theme.r; clip: true
    Behavior on implicitHeight { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    color: Theme.card; border.width: 1; border.color: card.containsMouse || m.open ? Theme.relief : Theme.line
    Behavior on border.color { ColorAnimation { duration: 140 } }
    // a sota de tot: els botons i el lliscador agafen els seus clics primer
    MouseArea { id: card; anchors.fill: parent; enabled: m.canOpen; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: m.open = !m.open }
    RowLayout {
        x: 10; y: 9; width: parent.width - 20; spacing: 10
        Cover { Layout.preferredWidth: 44; Layout.preferredHeight: 44 }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 2
            T { Layout.fillWidth: true; text: St.player?.trackTitle || "res en reproducció"; font.pixelSize: 12; font.bold: true }
            T { Layout.fillWidth: true; text: m.open ? "volum de " + (St.player?.identity || "l'aplicació") : St.player?.trackArtist || ""; font.pixelSize: 10; color: Theme.muted }
        }
        Btn { icon: "󰒮"; framed: true; onClicked: St.player?.previous() }
        Btn { icon: St.playing ? "󰏤" : "󰐊"; framed: true; on: St.playing; onClicked: St.player?.togglePlaying() }
        Btn { icon: "󰒭"; framed: true; onClicked: St.player?.next() }
        Btn { visible: m.more !== ""; icon: "󰅂"; framed: true; onClicked: St.page = m.more }
    }
    Rectangle {
        x: 14; y: 62; width: parent.width - 28; height: 4; radius: 2; color: "#30ffffff"
        Rectangle { height: parent.height; radius: 2; color: Theme.text; width: St.player && St.player.length > 0 ? parent.width * Math.min(1, St.player.position / St.player.length) : 0 }
    }
    RowLayout {
        x: 10; y: 76; width: parent.width - 20; spacing: 8
        visible: m.open || m.implicitHeight > 74
        Fader { visible: St.playerHasVol; icon: St.playerMuted ? "󰝟" : "󰝚"; value: St.playerVol; onMoved: v => St.setPlayerVol(v); onIconClicked: St.mutePlayer() }
        T { visible: !St.playerHasVol; Layout.fillWidth: true; Layout.preferredHeight: 34; verticalAlignment: Text.AlignVCenter; text: "aquesta aplicació no té un flux d'àudio propi"; font.pixelSize: 10; color: Theme.muted }
        Btn { icon: "󰅖"; framed: true; onClicked: m.open = false }
    }
}
