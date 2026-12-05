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
        delegate: Rectangle {
            id: card
            required property var modelData
            required property int index
            width: list.width; height: col.implicitHeight + 14; radius: Theme.r
            color: m.containsMouse ? "#24ffffff" : Theme.card; border.width: 1; border.color: m.containsMouse ? Theme.relief : Theme.line
            Column {
                id: col
                x: 12; y: 7; width: parent.width - 40; spacing: 1
                T { width: parent.width; textFormat: Text.PlainText; elide: Text.ElideRight; text: card.modelData.app + " · " + card.modelData.time; color: Theme.muted; font.pixelSize: 9 }
                T { width: parent.width; textFormat: Text.PlainText; elide: Text.ElideRight; text: card.modelData.title; font.pixelSize: 11; font.bold: true }
                T { width: parent.width; visible: text !== ""; textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; text: card.modelData.body; font.pixelSize: 10 }
            }
            MouseArea { id: m; onContainsMouseChanged: if (containsMouse) St.sound("sobre"); anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: St.dropNote(card.index) }
            Ic { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: "󰅖"; size: 13; visible: m.containsMouse }
        }
        T { anchors.centerIn: parent; visible: !St.notes.length; text: "cap notificació"; color: Theme.muted; font.pixelSize: 11 }
    }
}
