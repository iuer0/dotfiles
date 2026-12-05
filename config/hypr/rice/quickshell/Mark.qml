import QtQuick
import QtQuick.Shapes
// the "i0." icon of the site, redrawn as curves so it stays sharp at any size
// (coordinates follow the 192 px favicon; the 0 sits 5 units further right so it does not touch the i)
Item {
    id: m
    readonly property real k: width / 147
    implicitWidth: 25; implicitHeight: 101 * implicitWidth / 147
    Shape {
        width: 147; height: 101; preferredRendererType: Shape.CurveRenderer
        transform: Scale { xScale: m.k; yScale: m.k }
        ShapePath {
            strokeWidth: -1; fillColor: "#ffffff"; fillRule: ShapePath.OddEvenFill
            PathSvg { path: "M 0 11.5 C 0 5.1 5.7 0 12.7 0 C 19.7 0 25.4 5.1 25.4 11.5 C 25.4 17.9 19.7 23 12.7 23 C 5.7 23 0 17.9 0 11.5 Z M 0 30 H 25.5 V 100 H 0 Z M 73 5.2 C 97 5.2 114.2 25 114.2 53.1 C 114.2 81 97 101 73 101 C 49 101 31.8 81 31.8 53.1 C 31.8 25 49 5.2 73 5.2 Z M 72.9 26 C 64 26 58 37 58 53.4 C 58 70 64 80.8 72.9 80.8 C 82 80.8 87.8 70 87.8 53.4 C 87.8 37 82 26 72.9 26 Z" }
        }
        ShapePath {
            strokeWidth: -1; fillColor: Theme.hot
            PathSvg { path: "M 120.2 88.4 C 120.2 81.4 126 75.8 133.2 75.8 C 140.4 75.8 146.2 81.4 146.2 88.4 C 146.2 95.4 140.4 101 133.2 101 C 126 101 120.2 95.4 120.2 88.4 Z" }
        }
    }
}
