import QtQuick
import QtQuick.Layouts
// a group inside the single top bar
RowLayout {
    id: group
    property bool accent: false
    property bool divider: false
    default property alias items: row.data
    spacing: 8
    Rectangle { visible: group.divider; implicitWidth: 1; implicitHeight: 16; color: Theme.line }
    RowLayout { id: row; spacing: 4 }
}
