import QtQuick
import QtQuick.Layouts
// recent notifications inside the side panel; swaync keeps drawing the pop-ups
ColumnLayout {
    id: n
    spacing: 6
    RowLayout {
        Layout.fillWidth: true
        T { Layout.fillWidth: true; text: "notificacions" + (St.notes.length ? " · " + St.notes.length : ""); color: Theme.muted; font.pixelSize: 11 }
        Btn { framed: true; implicitHeight: 24; label: "esborra"; visible: St.notes.length > 0; onClicked: St.clearNotes() }
    }
    ListView {
        id: list
        Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 6
        model: St.notes
        // com les finestretes de swaync: icona a l'esquerra, títol en negreta, cos i, a sobre, aplicació i hora
        delegate: Rectangle {
            id: card
            required property var modelData
            required property int index
            width: list.width; height: Math.max(row.implicitHeight, 44) + 18; radius: Theme.r
            color: m.containsMouse ? "#24ffffff" : Theme.card; border.width: card.modelData.critical ? 1.5 : 1
            border.color: card.modelData.critical ? Theme.hot : m.containsMouse ? Theme.relief : Theme.line
            RowLayout {
                id: row
                x: 10; y: 9; width: parent.width - 20; spacing: 10
                Item {
                    Layout.preferredWidth: 40; Layout.preferredHeight: 40; Layout.alignment: Qt.AlignTop
                    AppIcon { id: pic; anchors.fill: parent; visible: card.modelData.icon !== "" && status !== Image.Error; source: card.modelData.icon ?? "" }
                    Rectangle {
                        anchors.fill: parent; radius: 12; visible: !pic.visible; color: Theme.deep; border.width: 1; border.color: Theme.line
                        Ic { anchors.centerIn: parent; text: card.modelData.critical ? "󰀪" : "󰂚"; size: 18; color: card.modelData.critical ? Theme.hot : Theme.text }
                    }
                }
                Column {
                    Layout.fillWidth: true; spacing: 2
                    T { width: parent.width - (m.containsMouse ? 18 : 0); textFormat: Text.PlainText; elide: Text.ElideRight; text: card.modelData.app + " · " + card.modelData.time; color: Theme.muted; font.pixelSize: 9 }
                    T { width: parent.width; textFormat: Text.PlainText; elide: Text.ElideRight; text: card.modelData.title; font.pixelSize: 12; font.bold: true }
                    T { width: parent.width; visible: text !== ""; textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; text: card.modelData.body; font.pixelSize: 10 }
                }
            }
            MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: St.dropNote(card.index) }
            Ic { anchors.right: parent.right; anchors.rightMargin: 10; anchors.top: parent.top; anchors.topMargin: 8; text: "󰅖"; size: 13; visible: m.containsMouse }
        }
        T { anchors.centerIn: parent; visible: !St.notes.length; text: "cap notificació"; color: Theme.muted; font.pixelSize: 11 }
    }
}
