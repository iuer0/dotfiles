import QtQuick
// the look shared by the bar and every menu: see-through black, raised white rim, rounded
Rectangle {
    radius: Theme.r
    color: Theme.panel; border.width: 1.5; border.color: Theme.relief
    Rectangle { anchors.fill: parent; anchors.margins: 2.5; radius: Math.max(0, parent.radius - 2.5); color: "transparent"; border.width: 1; border.color: "#2effffff" }
}
