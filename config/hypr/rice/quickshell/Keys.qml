import Quickshell
import QtQuick
import QtQuick.Layouts
// dreceres de teclat (Super+H): la llista de scripts/ajuda.sh, per seccions, amb les tecles com a tecletes i cerca
Glass {
    id: k
    name: "keys"; title: "dreceres de teclat"; w: 860; typing: true; fixedY: 90; fixedX: Math.round(((screen?.width ?? 1600) - w) / 2)
    property var groups: []      // [{ name, rows: [[tecles, descripció]] }]
    SCmd {
        id: load
        command: ["sed", "-n", "/<<'L'$/,/^L$/{//!p}", St.rice + "/../scripts/ajuda.sh"]
        onDone: t => {
            const g = []
            for (const l of t.trim().split("\n")) {
                if (l.startsWith("## ")) g.push({ name: l.slice(3), rows: [] })
                else if (l.trim()) { if (!g.length) g.push({ name: "dreceres", rows: [] }); g[g.length - 1].rows.push(l.trim().split(/\s{2,}/)) }
            }
            k.groups = g
        }
    }
    onVisibleChanged: if (visible) { q.text = ""; load.again(); Qt.callLater(q.forceActiveFocus) }
    readonly property string needle: q.text.trim().toLowerCase()
    function match(r) { return !needle || r.join(" ").toLowerCase().includes(needle) }
    readonly property var shown: groups.map(g => ({ name: g.name, rows: g.rows.filter(match) })).filter(g => g.rows.length)

    // cerca, com la del panell
    Rectangle {
        Layout.fillWidth: true; implicitHeight: 40; radius: 20; color: Theme.card; border.width: 1; border.color: q.activeFocus ? Theme.relief : Theme.line
        Ic { x: 12; anchors.verticalCenter: parent.verticalCenter; text: "󰌌"; size: 17 }
        T { x: 40; anchors.verticalCenter: parent.verticalCenter; text: "escriu per cercar una drecera…"; color: Theme.muted; visible: !q.text }
        TextInput {
            id: q
            anchors.fill: parent; anchors.leftMargin: 40; anchors.rightMargin: 16
            verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true
            color: Theme.text; font.family: Theme.font; font.pixelSize: 14
            Keys.onEscapePressed: if (text) text = ""; else St.open = ""
        }
    }

    // dues columnes de seccions; les seccions es reparteixen perquè les columnes quedin igualades
    RowLayout {
        Layout.fillWidth: true; spacing: 14
        Repeater {
            model: {
                const cols = [[], []], h = [0, 0]
                for (const g of k.shown) { const c = h[0] <= h[1] ? 0 : 1; cols[c].push(g); h[c] += g.rows.length + 1.5 }
                return cols
            }
            ColumnLayout {
                id: col
                required property var modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.alignment: Qt.AlignTop; spacing: 5
                Repeater {
                    model: col.modelData
                    ColumnLayout {
                        id: sec
                        required property var modelData
                        Layout.fillWidth: true; spacing: 5
                        Sec { name: sec.modelData.name; Layout.topMargin: 6 }
                        Repeater {
                            model: sec.modelData.rows
                            Rectangle {
                                id: row
                                required property var modelData
                                Layout.fillWidth: true; implicitHeight: 36; radius: 13
                                color: m.containsMouse ? "#24ffffff" : Theme.card
                                border.width: 1; border.color: m.containsMouse ? Theme.relief : Theme.line
                                Behavior on color { ColorAnimation { duration: 140 } }
                                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onContainsMouseChanged: if (containsMouse) St.sound("sobre") }
                                // les tecles: "Super + Shift + V" → tres tecletes; "A / B" → alternatives
                                Row {
                                    id: caps
                                    x: 9; anchors.verticalCenter: parent.verticalCenter; spacing: 4
                                    Repeater {
                                        model: row.modelData[0].split(/\s*(\+|\/)\s*/)
                                        Item {
                                            id: cap
                                            required property string modelData
                                            readonly property bool sep: modelData === "+" || modelData === "/"
                                            implicitWidth: sep ? sepT.implicitWidth : Math.max(24, capT.implicitWidth + 14); implicitHeight: 24
                                            T { id: sepT; visible: cap.sep; anchors.centerIn: parent; text: cap.modelData === "/" ? "o" : "+"; color: Theme.muted; font.pixelSize: 10 }
                                            Rectangle {
                                                visible: !cap.sep; anchors.fill: parent; radius: 7
                                                color: "#8c000000"; border.width: 1; border.color: "#59ffffff"
                                                Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 1; height: 2; radius: 1; color: "#1fffffff" }      // el gruix de la tecla
                                                T { id: capT; anchors.centerIn: parent; anchors.verticalCenterOffset: -1; text: cap.modelData; font.pixelSize: 11; font.bold: true; color: "#ffffff" }
                                            }
                                        }
                                    }
                                }
                                T {
                                    anchors.left: caps.right; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                    text: row.modelData.slice(1).join(" "); font.pixelSize: 12; horizontalAlignment: Text.AlignRight; color: m.containsMouse ? "#ffffff" : Theme.text
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Empty { Layout.fillWidth: true; visible: !k.shown.length && k.groups.length; icon: "󰌌"; text: "cap drecera"; hint: "prova amb una altra paraula" }
    T { Layout.fillWidth: true; Layout.bottomMargin: 2; horizontalAlignment: Text.AlignHCenter; text: "Esc tanca · es defineixen a hyprland.lua"; color: Theme.muted; font.pixelSize: 10 }
}
