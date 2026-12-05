import QtQuick
import QtQuick.Layouts
// a group in the single top bar: its own block, with the same look as the desktop widgets
Frame {
    id: group
    default property alias items: row.data
    radius: 14
    color: "#a6000000"
    implicitWidth: row.implicitWidth + 14; implicitHeight: 40
    RowLayout { id: row; anchors.centerIn: parent; spacing: 4 }
}
