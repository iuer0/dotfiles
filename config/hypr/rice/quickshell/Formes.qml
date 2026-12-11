import QtQuick
import QtQuick.Shapes
// la contrasenya amagada: una forma plena i arrodonida per lletra, ben diferents entre elles (cercle, quadrat, pentàgon,
// galeta, escut, arc, triangle, rombe, cor) i gairebé enganxades, en un ordre que sembla a l'atzar i
// canvia cada cop que s'obre el camp; dues seguides mai són iguals, i cada una neix amb un petit salt.
// També és a rice/sddm/crom-fosc.
Row {
    id: f
    property int count: 0
    property color color: "white"
    property real size: 9
    spacing: Math.max(1, Math.round(size * 0.22))
    readonly property int seed: Math.floor(Math.random() * 100000)

    // cada forma és una llista de contorns (punts entre -1 i 1); els forats anirien com a segon contorn
    readonly property var shapes: [
        () => [f.polar(t => 1)],                                                 // cercle
        () => [f.rrect(0.34, 0.34, 0.34, 0.34)],                                 // quadrat arrodonit
        () => [f.polar(t => f.poly(t, 5, 0.22), -Math.PI / 2)],                 // pentàgon
        () => [f.polar(t => 0.9 + 0.1 * Math.cos(4 * t), Math.PI / 4)],          // galeta de quatre lòbuls
        () => [f.polar(t => f.poly(t, 3, 0.3), Math.PI / 2)],                   // escut (triangle cap per avall)
        () => [f.rrect(1, 1, 0.16, 0.16)],                                       // arc
        () => [f.polar(t => f.poly(t, 3, 0.3), -Math.PI / 2)],                  // triangle
        () => [f.polar(t => f.poly(t, 4, 0.3))],                                 // rombe
        () => [f.heart()]                                                        // cor
    ]
    // polígon regular de n costats amb les puntes arrodonides (round: 0 punxegut, 1 cercle)
    function poly(t, n, round) {
        const a = Math.PI / n, u = ((t % (2 * a)) + 2 * a) % (2 * a) - a
        return Math.cos(a) / Math.cos(u) * (1 - round) + round
    }
    function heart() {
        const out = []
        for (let i = 0; i < 128; i++) {
            const t = 2 * Math.PI * i / 128
            out.push({ x: 16 * Math.pow(Math.sin(t), 3), y: -(13 * Math.cos(t) - 5 * Math.cos(2 * t) - 2 * Math.cos(3 * t) - Math.cos(4 * t)) })
        }
        return out
    }
    function polar(r, turn) {
        const out = [], N = 128
        for (let i = 0; i < N; i++) {
            const t = 2 * Math.PI * i / N, a = t + (turn ?? 0), v = r(t)
            out.push({ x: v * Math.cos(a), y: v * Math.sin(a) })
        }
        return out
    }
    // rectangle de costat 2·half amb un radi per cantó (en fracció del costat: 1 = mig cercle sencer):
    // dalt-esquerra, dalt-dreta, baix-dreta, baix-esquerra; en sentit invers si és un forat
    function rrect(tl, tr, br, bl, half) {
        const h = half ?? 1, out = []
        const corner = (cx, cy, rad, a0) => {
            const r = rad * h
            for (let i = 0; i <= 10; i++) {
                const a = a0 + (Math.PI / 2) * i / 10
                out.push({ x: cx * (h - r) + r * Math.cos(a), y: cy * (h - r) + r * Math.sin(a) })
            }
        }
        corner(1, -1, tr, -Math.PI / 2)
        corner(1, 1, br, 0)
        corner(-1, 1, bl, Math.PI / 2)
        corner(-1, -1, tl, Math.PI)
        return half !== undefined ? out.reverse() : out
    }
    // els contorns d'una forma, a la casella (0..1): totes amb la mateixa àrea perquè semblin igual de grans,
    // però sense sortir de la casella
    property var cache: ({})
    function contours(k) {
        if (cache[k]) return cache[k]
        const cs = shapes[k]()
        let area = 0, x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9
        for (const c of cs) {
            let a = 0
            for (let i = 0; i < c.length; i++) { const p = c[i], q = c[(i + 1) % c.length]; a += p.x * q.y - q.x * p.y }
            area += a / 2
        }
        for (const p of cs[0]) { x0 = Math.min(x0, p.x); x1 = Math.max(x1, p.x); y0 = Math.min(y0, p.y); y1 = Math.max(y1, p.y) }
        const want = 2.9      // àrea (en unitats de -1..1) d'un quadrat arrodonit que omple el ~85 % de la casella
        const span = Math.max(x1 - x0, y1 - y0)
        const sc = Math.min(Math.sqrt(want / Math.abs(area)), 2 / span) / 2
        const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2
        const out = cs.map(c => { const p = c.map(q => Qt.point(0.5 + (q.x - cx) * sc, 0.5 + (q.y - cy) * sc)); p.push(p[0]); return p })
        cache[k] = out
        return out
    }
    // barreja de bits (com murmur3): sense cicles visibles; si surt la mateixa que l'anterior, la següent
    function hash(i) {
        let x = Math.imul((i + 1) ^ Math.imul(f.seed, 0x9e3779b1), 0x85ebca6b)
        x ^= x >>> 13; x = Math.imul(x, 0xc2b2ae35); x ^= x >>> 16
        return (x >>> 0) % shapes.length
    }
    function kind(i) {
        const k = hash(i)
        return i > 0 && k === hash(i - 1) ? (k + 1) % shapes.length : k
    }

    Repeater {
        model: f.count
        Item {
            id: cell
            required property int index
            readonly property var paths: f.contours(f.kind(index)).map(c => c.map(p => Qt.point(p.x * f.size, p.y * f.size)))
            width: f.size; height: f.size
            anchors.verticalCenter: parent?.verticalCenter
            scale: 0
            Component.onCompleted: scale = 1
            Behavior on scale { NumberAnimation { duration: 190; easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: f.color; strokeColor: "transparent"; fillRule: ShapePath.OddEvenFill
                    PathMultiline { paths: cell.paths }
                }
            }
        }
    }
}
