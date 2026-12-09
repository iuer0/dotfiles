import QtQuick
import QtQuick.Layouts
// un menú del sistema dins del panell lateral (com les notificacions): ocupa tota l'alçada del panell,
// mentre els controls pugen i s'esvaeixen (Side.qml). La fletxa torna als controls; la creu plega el panell.
ColumnLayout {
    id: pg
    required property string name
    property string title: name
    property int w: 0                       // l'amplada que tenia com a menú flotant: aquí mana el panell
    default property alias items: col.data
    property bool fill: false               // el contingut omple tot el panell i es desplaça ell mateix (porta-retalls)
    // l'alçada que demana el contingut: si és més curt que el panell, el panell s'encongeix fins aquí (Side.qml)
    readonly property real naturalH: fill ? 1e6 : head.implicitHeight + spacing + col.implicitHeight
    visible: St.page === name      // es queda mentre el panell es plega; Side.qml esborra la pàgina quan ja és plegat
    spacing: 10
    // en aparèixer, baixa una mica i s'encén, al mateix temps que els controls pugen
    opacity: 0
    transform: Translate { id: shift; y: 0 }
    ParallelAnimation {
        id: appear
        NumberAnimation { target: pg; property: "opacity"; from: 0; to: 1; duration: 300; easing.type: Easing.OutCubic }
        NumberAnimation { target: shift; property: "y"; from: -14; to: 0; duration: 340; easing.type: Easing.OutCubic }
    }
    onVisibleChanged: if (visible) appear.restart(); else opacity = 0
    RowLayout {
        id: head
        Layout.fillWidth: true; spacing: 6
        Btn { framed: true; implicitHeight: 24; icon: "󰅁"; onClicked: St.page = "" }
        T { Layout.fillWidth: true; text: pg.title; font.pixelSize: 13; font.bold: true }
        Btn { framed: true; implicitHeight: 24; icon: "󰅖"; onClicked: St.side = false }
    }
    Flickable {
        Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 0
        id: flick
        contentHeight: pg.fill ? height : col.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds; interactive: !pg.fill
        ColumnLayout { id: col; width: parent.width; height: pg.fill ? flick.height : implicitHeight; spacing: 10 }
    }
}
