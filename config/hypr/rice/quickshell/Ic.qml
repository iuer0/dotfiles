import QtQuick
// every symbol in the shell comes from one family (Material Design, Nerd Font) at one size grid
Text {
    id: ic
    property int size: 15
    color: Theme.text; font.family: Theme.font; font.pixelSize: size
    renderType: Text.CurveRendering; textFormat: Text.PlainText
    width: Math.round(size * 1.25); horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    // les icones de la Nerd Font són més amples que el seu avanç (600 de 1000) i sobresurten cap a la dreta:
    // es centra el dibuix de debò, no la casella
    FontMetrics { id: fm; font: ic.font }
    readonly property rect ink: fm.tightBoundingRect(text)
    transform: Translate { x: text ? -Math.round((ink.x + ink.width / 2 - fm.advanceWidth(text) / 2) * 2) / 2 : 0 }
}
