import Quickshell
import QtQuick
import QtQuick.Layouts
// menus of tray applications, drawn like every other menu of the shell
Glass {
    id: t
    name: "tray"; w: 300
    title: St.trayItem?.id === "udiskie" ? "dispositius" : St.trayItem?.title || St.trayItem?.id || "menú"
    property var stack: []
    // icones del menú (noms de tema d'udiskie i dels més habituals) -> glifs de la Nerd Font, com la resta de la interfície;
    // "check" i "nocheck" es dibuixen com a casella pròpia; "" vol dir que es fa servir la icona de l'aplicació
    readonly property var glifs: [
        [/checkbox-checked|object-select/, "check"], [/checkbox/, "nocheck"],
        [/submenu|pan-end|go-next/, ""], [/managed devices|dispositius/, "󰋊"],
        [/udiskie-mount|losetup|media-optical|cdrom|disc image/, "󰗮"],
        [/udiskie-unmount/, "󰋊"], [/eject|udiskie-detach/, "󰕓"],
        [/udiskie-unlock/, "󰌿"], [/udiskie-lock/, "󰌾"],
        [/drive|media-|usb|harddisk/, "󰋊"],
        [/document-open|folder/, "󰉋"], [/terminal/, "󰆍"],
        [/edit-delete|trash/, "󰆴"], [/application-exit|system-shutdown|quit/, "󰗼"],
        [/preferences|configure|settings/, "󰒓"], [/help|about|info/, "󰋽"],
        [/refresh|reload|view-refresh/, "󰑐"], [/window|show|restore/, "󰖯"]
    ]
    function glif(e) {
        if (e.buttonType !== undefined && e.buttonType !== QsMenuButtonType.None)
            return e.checkState === Qt.Checked ? "check" : "nocheck"
        // udiskie i altres envien la icona com a imatge sense nom: també es reconeix pel text de l'entrada
        const n = String(e.icon || "") + " " + String(e.text || "").toLowerCase()
        if (n.trim() === "") return e.checkState === Qt.Checked ? "check" : ""
        for (const [rx, g] of glifs) if (rx.test(n)) return g === "" && e.hasChildren ? "-" : g
        return ""
    }
    onVisibleChanged: stack = []
    Connections { target: St; function onTrayItemChanged() { t.stack = [] } }
    QsMenuOpener { id: opener; menu: !t.visible ? null : t.stack.length ? t.stack[t.stack.length - 1] : (St.trayItem?.menu ?? null) }
    Btn { visible: t.stack.length > 0; Layout.fillWidth: true; framed: true; icon: "󰅁"; label: "enrere"; onClicked: t.stack = t.stack.slice(0, -1) }
    Flickable {
        Layout.fillWidth: true; Layout.preferredHeight: Math.min(560, list.implicitHeight)
        contentHeight: list.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: list; width: parent.width; spacing: 5
            Repeater {
                model: opener.children
                Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool sep: modelData.isSeparator
                    // com les files dels altres menús: targeta amb vora, que s'il·lumina en passar-hi
                    width: list.width; height: sep ? 4 : 34; radius: 13
                    color: sep ? "transparent" : m.pressed ? "#55ffffff" : m.containsMouse ? "#24ffffff" : Theme.card
                    border.width: 1; border.color: sep ? "transparent" : m.containsMouse ? Theme.relief : Theme.line
                    Behavior on color { ColorAnimation { duration: 140 } }
                    opacity: sep || modelData.enabled ? 1 : 0.45
                    RowLayout {
                        visible: !row.sep; anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 8
                        Item {
                            readonly property string g: row.sep ? "" : t.glif(row.modelData)
                            readonly property bool caixa: g === "check" || g === "nocheck"
                            implicitWidth: 18; implicitHeight: 18
                            // casella pròpia, rodona: vora fina i, marcada, plena amb el color d'accent
                            Rectangle {
                                anchors.centerIn: parent; visible: parent.caixa; width: 16; height: 16; radius: 8
                                color: parent.g === "check" ? Theme.hot : "transparent"
                                border.width: 1.5; border.color: parent.g === "check" ? Theme.hot : Theme.muted
                                Ic { anchors.centerIn: parent; visible: parent.parent.g === "check"; text: "󰄬"; size: 10; color: "black" }
                            }
                            Ic { anchors.centerIn: parent; visible: !parent.caixa && parent.g !== "" && parent.g !== "-"; text: parent.g; size: 15 }
                            AppIcon { anchors.centerIn: parent; width: 15; height: 15; visible: parent.g === "" && row.modelData.icon !== ""; source: row.modelData.icon }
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
