import QtQuick
import QtQuick.Layouts
// porta-retalls (Super+Shift+V) com a pàgina del panell: cerca, miniatures, clic copia (i plega el panell);
// les imatges s'arrosseguen a qualsevol aplicació. Ocupa tot el panell: la llista es desplaça sola.
PanelPage {
    id: cp
    name: "clip"; title: "porta-retalls"; fill: true
    function focusField() { cq.text = ""; Qt.callLater(cq.focusIn) }
    onVisibleChanged: if (visible) focusField()
    SField { id: cq; Layout.fillWidth: true; hint: "cerca al porta-retalls…"; handleEscape: true
        onEscaped: if (text) text = ""; else St.side = false
        onAccepted: if (cl.shown.length) cl.copy(cl.shown[0]) }
    Clip { id: cl; Layout.fillWidth: true; Layout.fillHeight: true; limit: 40; titled: false; closeOnCopy: true; query: cq.text }
}
