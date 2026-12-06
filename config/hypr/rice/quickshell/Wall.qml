import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtMultimedia
import QtQuick
// still and video wallpapers, with a wipe-and-zoom transition between them
PanelWindow {
    id: win
    WlrLayershell.namespace: "qs-wall"
    WlrLayershell.layer: WlrLayer.Background
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: Theme.c("#090605")
    property string shown: ""
    readonly property string file: St.cfg.wall && St.cfg.wall !== "live" ? St.cfg.wall : ""
    readonly property bool video: St.isVideo(file)
    // la imatge fixa del fons triat: la foto mateixa, o el primer fotograma si és un vídeo
    property string wanted: ""
    function pick() {
        make.running = false
        if (!file) return
        if (!St.isVideo(file)) { wanted = "file://" + file; return } // "video" encara pot tenir el valor anterior
        wanted = ""
        make.command = [St.rice + "/bin/fons-poster", file, St.poster(file)]
        make.running = true
    }
    Process { id: make; onExited: code => { if (code === 0 && St.isVideo(win.file)) win.wanted = "file://" + St.poster(win.file) } }
    onFileChanged: pick()
    Component.onCompleted: { if (file && !video) shown = "file://" + file; pick() }
    onWantedChanged: if (wanted && wanted !== shown) { next.source = ""; next.source = wanted }
    // sourceSize: les fotos enormes es descodifiquen reduïdes a l'amplada que necessita la pantalla
    Image { anchors.fill: parent; source: win.shown; fillMode: Image.PreserveAspectCrop; sourceSize.width: 3200 }
    Item {
        id: wipe; height: parent.height; width: 0; clip: true
        Image {
            id: next; width: win.width; height: win.height; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 3200
            onStatusChanged: if (status === Image.Ready && source != "") anim.restart()
        }
        Rectangle { anchors.right: parent.right; width: 3; height: parent.height; color: Theme.hot; visible: anim.running }
    }
    SequentialAnimation {
        id: anim
        ParallelAnimation {
            NumberAnimation { target: wipe; property: "width"; from: 0; to: win.width; duration: 700; easing.type: Easing.InOutCubic }
            NumberAnimation { target: next; property: "scale"; from: 1.08; to: 1; duration: 700; easing.type: Easing.OutCubic }
        }
        ScriptAction { script: win.shown = win.wanted }
        PauseAnimation { duration: 150 }
        PropertyAction { target: wipe; property: "width"; value: 0 }
    }
    // el vídeo va a sobre de la seva imatge fixa i comença quan acaba la transició; es pausa quan hi ha alguna finestra a l'escriptori (estalvia la gràfica: si no, Hyprland repinta el vidre a cada fotograma)
    Loader {
        anchors.fill: parent
        active: win.video && win.wanted !== "" && win.shown === win.wanted
        sourceComponent: VideoOutput {
            id: out
            fillMode: VideoOutput.PreserveAspectCrop
            opacity: player.position > 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 400 } }
            readonly property bool covered: St.covered || (Hyprland.focusedWorkspace?.hasFullscreen ?? false)      // abans també es pausava mentre el panell es movia (St.sideMoving): feia veure el fons aturat
            onCoveredChanged: covered ? player.pause() : player.play()
            MediaPlayer {
                id: player
                source: "file://" + win.file
                videoOutput: out
                loops: MediaPlayer.Infinite
                Component.onCompleted: if (!out.covered) play()
            }
        }
    }
}
