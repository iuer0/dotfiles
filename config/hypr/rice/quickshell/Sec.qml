import QtQuick
import QtQuick.Layouts
// capçalera de secció dins un menú, amb el mateix "// " que el títol del menú
T {
    property string name: ""
    Layout.fillWidth: true; Layout.topMargin: 2
    text: "// " + name; color: Theme.muted; font.pixelSize: 10
}
