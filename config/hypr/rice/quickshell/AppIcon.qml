import Quickshell
import QtQuick
import QtQuick.Window
// third party icons (tray, applications) in their own colours.
// Es carreguen exactament al doble dels píxels que ocupen: la reducció 2:1 queda neta (amb mipmap sortia tova
// i demanant-les justes arribaven petites). Qt multiplica sourceSize per l'escala de la pantalla arrodonida (2)
// i per la de la finestra (1,25) a les icones del tema; als mapes de bits de la safata només per la de la finestra.
Item {
    id: a
    property alias source: img.source
    readonly property alias status: img.status
    readonly property real real_: QsWindow.window?.devicePixelRatio ?? Screen.devicePixelRatio
    readonly property bool pixmap: String(img.source).startsWith("image://qspixmap")
    readonly property int ask: Math.round(width * 2 / (pixmap ? 1 : Screen.devicePixelRatio))
    Image { id: img; anchors.fill: parent; sourceSize: Qt.size(a.ask, a.ask); smooth: true; fillMode: Image.PreserveAspectFit }
}
