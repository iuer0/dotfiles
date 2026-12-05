import QtQuick
import Quickshell.Widgets
ClippingRectangle {
    radius: Math.min(Theme.rs, height / 3)
    color: Theme.card; border.width: 1; border.color: Theme.line
    Ic { anchors.centerIn: parent; width: parent.width; text: "󰎇"; size: parent.height * 0.45; color: Theme.muted; visible: img.status !== Image.Ready }
    Image { id: img; anchors.fill: parent; anchors.margins: 1; source: St.player?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true }
}
