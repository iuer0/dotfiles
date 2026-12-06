pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
Singleton {
    id: t
    // paleta activa: rice/bin/paleta escriu {color original: color nou}; amb "posta" és buit
    property var map: ({})
    FileView { path: Quickshell.shellDir + "/../paletes-estat/qml.json"; blockLoading: true; watchChanges: true; printErrors: false
        onFileChanged: reload(); onLoaded: { try { t.map = JSON.parse(text()) } catch (e) {} } }
    // c("#rrggbb" o "#aarrggbb"): el mateix color dins la paleta activa
    function c(hex) {
        const i = hex.length === 9 ? 3 : 1, n = map[hex.slice(i, i + 6).toLowerCase()]
        return n ? hex.slice(0, i) + n : hex
    }
    // translucent glass: Hyprland blurs what is behind (layer rules for qs-*)
    readonly property color glass: "#59000000"
    readonly property color panel: "#73000000"
    property color card: c("#12ffd3ad"); Behavior on card { ColorAnimation { duration: 450 } }
    property color line: c("#24ffd3ad"); Behavior on line { ColorAnimation { duration: 450 } }
    property color hot: c("#f2a66b"); Behavior on hot { ColorAnimation { duration: 450 } }
    property color deep: c("#b38c4a26"); Behavior on deep { ColorAnimation { duration: 450 } }
    property color text: c("#f8e9dc"); Behavior on text { ColorAnimation { duration: 450 } }
    property color muted: c("#d6bba7"); Behavior on muted { ColorAnimation { duration: 450 } }
    readonly property int r: 18      // panels and cards
    readonly property int rs: 11     // rows and small boxes
    readonly property color relief: "#d9ffffff"
    readonly property string font: "GeistMono Nerd Font"     // icones i capçaleres //
    readonly property string sans: "Geist"                   // el text de la interfície
}
