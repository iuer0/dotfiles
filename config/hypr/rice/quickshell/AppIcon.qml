import Quickshell
import QtQuick
import QtQuick.Window
// third party icons (tray, applications) in their own colours.
// Les del tema es carreguen a 4 vegades la mida que ocupen i es redueixen sense mipmap: comparades a 16 px i escala
// 1,25, el doble o la mida justa sortien borroses (Qt multiplica sourceSize per l'escala de la pantalla arrodonida, 2,
// i per la de la finestra, 1,25) i el mipmap les estovava; a 4x les vores i els detalls queden nets.
// Els mapes de bits de la safata (només multiplicats per l'escala de la finestra) es carreguen al doble.
Item {
    id: a
    property alias source: img.source
    readonly property alias status: img.status
    readonly property real real_: QsWindow.window?.devicePixelRatio ?? Screen.devicePixelRatio
    readonly property bool pixmap: String(img.source).startsWith("image://qspixmap")
    readonly property int ask: pixmap ? Math.round(width * 2) : Math.max(48, Math.round(width * 4))
    Image { id: img; anchors.fill: parent; sourceSize: Qt.size(a.ask, a.ask); smooth: true; fillMode: Image.PreserveAspectFit }
}
