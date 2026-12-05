import Quickshell
import QtQuick
import QtQuick.Layouts
// menus of tray applications, drawn like every other menu of the shell
Glass {
    id: t
    name: "tray"; w: 300
    title: St.trayItem?.id === "udiskie" ? "dispositius" : St.trayItem?.title || St.trayItem?.id || "menú"
    property var stack: []
    onVisibleChanged: stack = []
    Connections { target: St; function onTrayItemChanged() { t.stack = [] } }
    QsMenuOpener { id: opener; menu: !t.visible ? null : t.stack.length ? t.stack[t.stack.length - 1] : (St.trayItem?.menu ?? null) }
    Btn { visible: t.stack.length > 0; Layout.fillWidth: true; framed: true; icon: "󰅁"; label: "enrere"; onClicked: t.stack = t.stack.slice(0, -1) }
    Flickable {
        Layout.fillWidth: true; Layout.preferredHeight: Math.min(560, list.implicitHeight)
        contentHeight: list.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: list; width: parent.width; spacing: 2
            Repeater {
                model: opener.children
                Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool sep: modelData.isSeparator
                    width: list.width; height: sep ? 7 : 30; radius: Theme.rs
                    color: !sep && m.containsMouse ? "#24ffffff" : "transparent"
                    border.width: 1; border.color: !sep && m.containsMouse ? Theme.relief : "transparent"
                    opacity: sep || modelData.enabled ? 1 : 0.45
                    Rectangle { visible: row.sep; x: 6; y: 3; width: parent.width - 12; height: 1; color: "#30ffffff" }
                    RowLayout {
                        visible: !row.sep; anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 8
                        Item {
                            implicitWidth: 18; implicitHeight: 18
                            Ic { anchors.centerIn: parent; visible: row.modelData.checkState === Qt.Checked; text: "󰄬"; size: 14 }
                            AppIcon { anchors.centerIn: parent; width: 15; height: 15; visible: row.modelData.checkState !== Qt.Checked && row.modelData.icon !== ""; source: row.modelData.icon }
                        }
                        T { Layout.fillWidth: true; text: row.modelData.text.replace(/_(?=\S)/, ""); font.pixelSize: 12 }
                        Ic { visible: row.modelData.hasChildren; text: "󰅂"; size: 14 }
                    }
                    MouseArea {
                        id: m; anchors.fill: parent; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); hoverEnabled: true; enabled: !row.sep && row.modelData.enabled; cursorShape: Qt.PointingHandCursor
                        onClicked: { if (row.modelData.hasChildren) t.stack = t.stack.concat([row.modelData]); else { row.modelData.triggered(); St.open = "" } }
                    }
                }
            }
        }
    }
}
