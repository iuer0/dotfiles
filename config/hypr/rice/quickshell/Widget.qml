import QtQuick
import QtQuick.Layouts
// a desktop widget: lives in a column of the desktop grid, so margins are always the same
Frame {
    id: w
    required property string key
    default property alias items: inner.data
    readonly property bool editing: St.open === "settings"
    readonly property var at: parent?.slot ? parent.slot(key) : ({ x: 0, y: 0 })
    width: parent?.cw ?? 360
    scale: parent?.zoom ?? 1
    transformOrigin: Item.TopLeft
    // heights come in steps, so widgets in neighbouring columns line up
    height: Math.ceil((inner.implicitHeight + 28 + 12) / 40) * 40 - 12
    color: Theme.panel
    z: area.drag.active ? 5 : 1
    Binding { target: w; property: "x"; value: w.at.x; when: !area.drag.active; restoreMode: Binding.RestoreNone }
    Binding { target: w; property: "y"; value: w.at.y; when: !area.drag.active; restoreMode: Binding.RestoreNone }
    Behavior on x { enabled: !area.drag.active; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on y { enabled: !area.drag.active; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    ColumnLayout { id: inner; x: 14; y: Math.round((parent.height - implicitHeight) / 2); width: parent.width - 28 }
    Rectangle { anchors.fill: parent; anchors.margins: -4; radius: w.radius + 4; color: "transparent"; border.width: 2; border.color: Theme.hot; visible: w.editing }
    MouseArea {
        id: area
        anchors.fill: parent; visible: w.editing; cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        drag.target: w; drag.threshold: 2
        onReleased: if (drag.active) w.parent.drop(w)
    }
}
