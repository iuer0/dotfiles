import QtQuick
import QtQuick.Layouts
Flickable {
    id: p
    default property alias items: body.data
    contentHeight: body.implicitHeight + 24; clip: true; boundsBehavior: Flickable.StopAtBounds
    ColumnLayout { id: body; width: p.width - 14; spacing: 8 }
    Rectangle { x: p.width - 5; y: p.contentY + p.visibleArea.yPosition * p.height; width: 4; radius: 2; height: p.visibleArea.heightRatio * p.height; color: "#50ffffff"; visible: p.contentHeight > p.height }
}
