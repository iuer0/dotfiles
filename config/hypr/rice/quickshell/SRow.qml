import QtQuick
import QtQuick.Layouts
// one setting: name and explanation on the left, its control on the right
SBox {
    id: r
    property string title: ""
    property string sub: ""
    default property alias items: slot.data
    implicitHeight: Math.max(52, texts.implicitHeight + 20, slot.implicitHeight + 16)
    RowLayout {
        anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 12; spacing: 12
        ColumnLayout {
            id: texts; Layout.fillWidth: true; spacing: 2
            T { Layout.fillWidth: true; text: r.title; font.pixelSize: 12; font.bold: true }
            T { Layout.fillWidth: true; visible: r.sub !== ""; text: r.sub; font.pixelSize: 10; color: Theme.muted; wrapMode: Text.Wrap }
        }
        RowLayout { id: slot; spacing: 6 }
    }
}
