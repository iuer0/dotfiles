import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
ColumnLayout {
    id: mo
    spacing: 8
    // el dia clicat (els seus esdeveniments a sota); un altre clic al mateix dia torna als propers
    property var picked: null
    // mesos endavant o endarrere (botons o roda); en plegar els ginys torna al mes d'avui
    property int off: 0
    readonly property date shown: new Date(St.now.getFullYear(), St.now.getMonth() + off, 1)
    Connections { target: St; function onUnfoldChanged() { mo.off = 0; mo.picked = null } }
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        T { Layout.fillWidth: true; text: St.locale.standaloneMonthName(mo.shown.getMonth()) + " " + mo.shown.getFullYear(); font.bold: true; font.pixelSize: 15 }
        Btn { visible: mo.off !== 0; framed: true; implicitHeight: 24; label: "avui"; size: 10; onClicked: { mo.off = 0; mo.picked = null } }
        Btn { framed: true; implicitHeight: 24; implicitWidth: 24; icon: "󰅁"; onClicked: mo.off-- }
        Btn { framed: true; implicitHeight: 24; implicitWidth: 24; icon: "󰅂"; onClicked: mo.off++ }
    }
    DayOfWeekRow { Layout.fillWidth: true; locale: St.locale; delegate: T { required property var model; text: model.shortName; color: Theme.muted; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter } }
    MonthGrid {
        Layout.fillWidth: true; Layout.preferredHeight: 180; locale: St.locale; month: mo.shown.getMonth(); year: mo.shown.getFullYear()
        WheelHandler { onWheel: e => mo.off += e.angleDelta.y > 0 ? -1 : 1 }
        delegate: Rectangle {
            id: day
            required property var model
            readonly property bool here: model.month === mo.shown.getMonth()
            readonly property bool sel: mo.picked !== null && Cal.key(mo.picked) === Cal.key(model.date)
            readonly property int n: Cal.on(model.date).length
            radius: Theme.rs; color: model.today ? Theme.deep : dm.containsMouse && here ? "#24ffffff" : "transparent"
            border.width: model.today || sel || dm.containsMouse && here ? 1 : 0
            border.color: sel ? Theme.relief : dm.containsMouse && here && !model.today ? Theme.relief : Theme.hot
            T { anchors.centerIn: parent; text: parent.model.day; color: parent.here ? Theme.text : Theme.c("#796051") }
            Rectangle {
                visible: day.n > 0 && day.here
                anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 3
                width: 4; height: 4; radius: 2; color: day.model.today ? Theme.text : Theme.hot
            }
            MouseArea {
                id: dm; anchors.fill: parent; hoverEnabled: true; enabled: day.here
                onClicked: mo.picked = day.sel ? null : day.model.date
            }
        }
    }
    CalEvents { Layout.fillWidth: true; day: mo.picked; max: 3; onCleared: mo.picked = null }
}
