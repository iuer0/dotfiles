import QtQuick
import QtQuick.Layouts
// un grup dins el bloc central de la barra: sense marc propi, separat amb una ratlla fina
RowLayout {
    id: group
    property bool divider: false
    default property alias items: row.data
    spacing: 8
    Rectangle { visible: group.divider; implicitWidth: 1; implicitHeight: 18; color: "#40ffffff" }
    RowLayout { id: row; spacing: 4 }
}
