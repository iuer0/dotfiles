import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
// l'avís de quan Quickshell recarrega la configuració, amb el mateix vidre que el panell (substitueix la finestreta de sèrie)
PanelWindow {
    id: t
    property bool ok: true
    property string msg: ""
    property bool on: false
    visible: on || k > 0
    property real k: on ? 1 : 0
    Behavior on k { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; right: true }
    margins { top: St.gridHead; right: St.gridSide }
    implicitWidth: St.notifW;      // com les finestretes d'avís, que surten al mateix lloc
    implicitHeight: box.implicitHeight + 4
    color: "transparent"
    mask: Region { item: box }
    Connections {
        target: Quickshell
        function onReloadCompleted() { Quickshell.inhibitReloadPopup(); t.show(true, "") }
        function onReloadFailed(error) { Quickshell.inhibitReloadPopup(); const l = error.trim().split("\n"); t.show(false, l[l.length - 1].trim().replace(/^caused by /, "")) }      // la causa de fons és l'última línia
    }
    function show(good, text) { ok = good; msg = text; on = true; hide.interval = good ? 2200 : 9000; hide.restart(); if (!good) St.sound("avis") }
    Timer { id: hide; onTriggered: t.on = false }
    Frame {
        id: box
        width: parent.width; implicitHeight: col.implicitHeight + 26
        opacity: t.k; y: -10 * (1 - t.k)
        border.color: t.ok ? Theme.relief : Theme.hot
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: t.on = false }
        RowLayout {
            id: col
            x: 14; y: 13; width: parent.width - 28; spacing: 12
            Rectangle {
                Layout.alignment: Qt.AlignTop; implicitWidth: 34; implicitHeight: 34; radius: 11
                color: t.ok ? Theme.card : Theme.deep; border.width: 1; border.color: t.ok ? Theme.line : Theme.hot
                Ic { anchors.centerIn: parent; text: t.ok ? "󰑓" : "󰀦"; size: 16; color: t.ok ? Theme.text : Theme.hot }
            }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 3
                T { text: "// quickshell"; color: Theme.muted; font.pixelSize: 10 }
                T { Layout.fillWidth: true; text: t.ok ? "configuració recarregada" : "no s'ha pogut recarregar"; font.pixelSize: 13; font.bold: true }
                T {
                    Layout.fillWidth: true; visible: !t.ok; text: t.msg + "\nes manté la configuració anterior"; color: Theme.muted; font.pixelSize: 11
                    wrapMode: Text.Wrap; elide: Text.ElideNone; maximumLineCount: 6
                }
            }
        }
    }
}
