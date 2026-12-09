import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
PanelPage {
    name: "music"; title: "reproductor"
    Player { Layout.fillWidth: true }
    // el volum de l'aplicació que sona (Spotify, el navegador…), independent del del sistema
    Fader { Layout.fillWidth: true; visible: St.playerHasVol; icon: St.playerMuted ? "󰝟" : "󰝚"; value: St.playerVol; onMoved: v => St.setPlayerVol(v); onIconClicked: St.mutePlayer() }
}
