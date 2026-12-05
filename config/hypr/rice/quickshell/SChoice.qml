import QtQuick
import QtQuick.Layouts
// a setting with a handful of values shown as pills
Rectangle {
    id: c
    property string title: ""
    property string sub: ""
    property var options: []      // [{ v, t }]
    property var value
    signal picked(var v)
    Layout.fillWidth: true; implicitHeight: col.implicitHeight + 20
    radius: 15; color: Theme.card; border.width: 1; border.color: Theme.line
    ColumnLayout {
        id: col; x: 14; y: 10; width: c.width - 28; spacing: 7
        T { Layout.fillWidth: true; text: c.title; font.pixelSize: 12; font.bold: true }
        T { Layout.fillWidth: true; visible: c.sub !== ""; text: c.sub; font.pixelSize: 10; color: Theme.muted; wrapMode: Text.Wrap }
        Flow {
            Layout.fillWidth: true; spacing: 6
            Repeater { model: c.options
                Btn { required property var modelData; framed: true; label: modelData.t; size: 11; on: c.value === modelData.v; onClicked: c.picked(modelData.v) } }
        }
    }
}
