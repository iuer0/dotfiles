import QtQuick
import QtQuick.Layouts
// la llista d'esdeveniments del Google Calendar (Cal.qml): els d'un dia concret o, sense dia, els propers
ColumnLayout {
    id: ce
    property var day: null              // Date o null
    property int max: 4
    signal cleared()                    // l'usuari torna als propers
    spacing: 5
    readonly property var list: day ? Cal.on(day).slice(0, max) : Cal.upcoming(max)
    readonly property int hidden: day ? Math.max(0, Cal.on(day).length - max) : 0
    RowLayout {
        Layout.fillWidth: true; spacing: 6; visible: Cal.configured
        T { Layout.fillWidth: true; text: !ce.day ? "propers" : (Cal.key(ce.day) === Cal.key(St.now) ? "avui · " : "") + St.locale.toString(ce.day, "dddd d MMMM"); color: Theme.muted; font.pixelSize: 11 }
        Btn { visible: ce.day !== null; framed: true; implicitHeight: 22; label: "propers"; size: 10; onClicked: ce.cleared() }
    }
    Repeater {
        model: ce.list
        RowLayout {
            id: row
            required property var modelData
            Layout.fillWidth: true; spacing: 8
            Rectangle { Layout.fillHeight: true; Layout.topMargin: 2; Layout.bottomMargin: 2; implicitWidth: 3; radius: 2; color: row.modelData.allDay ? Theme.muted : Theme.hot }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 0
                T { Layout.fillWidth: true; text: row.modelData.title }
                T {
                    Layout.fillWidth: true; color: Theme.muted; font.pixelSize: 10
                    text: (ce.day ? "" : Cal.dayName(row.modelData.date) + " · ") + Cal.when(row.modelData) + (row.modelData.where ? " · " + row.modelData.where : "")
                }
            }
        }
    }
    T { visible: Cal.configured && ce.list.length === 0; Layout.fillWidth: true; color: Theme.muted; font.pixelSize: 11; text: ce.day ? "res previst" : "res previst en els propers dies" }
    T { visible: ce.hidden > 0; color: Theme.muted; font.pixelSize: 10; text: "i " + ce.hidden + " més" }
    T { visible: Cal.hint !== ""; Layout.fillWidth: true; wrapMode: Text.Wrap; color: Theme.muted; font.pixelSize: 10; text: Cal.hint }
}
