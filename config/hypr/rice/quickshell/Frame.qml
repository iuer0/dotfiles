import QtQuick
// the look shared by the bar and every menu: see-through black, raised white rim, rounded
// the "glass" underneath is Vidre: the wallpaper already blurred, instead of Hyprland blurring live
Rectangle {
    readonly property bool isFrame: true
    radius: Theme.r
    color: Theme.panel; border.width: 1.5; border.color: Theme.relief
    Vidre { radius: parent.radius }
    Rectangle { anchors.fill: parent; anchors.margins: 2.5; radius: Math.max(0, parent.radius - 2.5); color: "transparent"; border.width: 1; border.color: "#2effffff" }
}
