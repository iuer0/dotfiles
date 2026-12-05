import QtQuick
// every symbol in the shell comes from one family (Material Design, Nerd Font) at one size grid
Text {
    property int size: 15
    color: Theme.text; font.family: Theme.font; font.pixelSize: size
    renderType: Text.CurveRendering; textFormat: Text.PlainText
    width: Math.round(size * 1.25); horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
}
