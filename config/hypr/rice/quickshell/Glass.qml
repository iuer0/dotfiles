import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
// a menu that unfolds from the bar, under the button that opened it
PanelWindow {
    id: pop
    required property string name
    property string title: name
    property int w: 380
    default property alias items: col.data
    property var barWindow
    property real k: 1
    property real defaultX: -1     // where it unfolds when not opened from a button; -1 = centred
    property int fixedX: -1        // set both to pin the menu to one place
    property int fixedY: -1
    property int foldedW: -1       // size it grows from; -1 = full width, header height
    property int foldedH: 36
    property bool typing: false    // takes the keyboard as soon as it opens
    visible: St.open === name
    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: !visible ? WlrKeyboardFocus.None : typing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
    anchors { top: true; left: true }
    margins {
        // never lower than what still fits on the screen
        top: pop.fixedY < 0 ? 6 : Math.max(6, Math.min(pop.fixedY, (pop.screen?.height ?? 1000) - 48 - pop.implicitHeight - 8))
        left: {
            if (pop.fixedX >= 0) return pop.fixedX
            const sw = pop.screen?.width ?? 1600
            const x = St.openX >= 0 ? St.openX : pop.defaultX >= 0 ? pop.defaultX : sw / 2
            return Math.round(Math.max(St.gridSide, Math.min(sw - pop.w - St.gridSide, x - pop.w / 2)))
        }
    }
    implicitWidth: w; implicitHeight: col.implicitHeight + 52
    color: "transparent"
    property bool settled: false   // el focus es captura quan la finestra ja és a la pantalla; si no, es tanca sola
    Timer { running: pop.backingWindowVisible; interval: 250; onTriggered: pop.settled = true; onRunningChanged: if (!running) pop.settled = false }
    HyprlandFocusGrab { windows: pop.barWindow ? [pop, pop.barWindow] : [pop]; active: pop.visible && pop.settled; onCleared: if (St.open === pop.name) St.open = "" }
    NumberAnimation { id: unfold; target: pop; property: "k"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
    onVisibleChanged: if (visible) unfold.restart()
    Frame {
        width: pop.foldedW < 0 ? parent.width : Math.round(pop.foldedW + (parent.width - pop.foldedW) * pop.k)
        height: Math.round(pop.foldedH + (parent.height - pop.foldedH) * pop.k)
        clip: true; focus: true
        Keys.onEscapePressed: St.open = ""
        T { x: 18; y: 13; text: "// " + pop.title; color: Theme.muted; font.pixelSize: 11 }
        Btn { anchors.right: parent.right; anchors.rightMargin: 8; y: 7; icon: "󰅖"; iconSize: 12; implicitHeight: 22; implicitWidth: 22; onClicked: St.open = "" }
        ColumnLayout { id: col; x: 14; y: 36; width: pop.w - 28; spacing: 10; opacity: pop.k }
    }
}
