import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
PanelPage {
    id: cal; name: "calendar"; title: "calendari"
    // mesos endavant o endarrere (botons o roda); en tornar-lo a obrir, el mes d'avui
    property int off: 0
    property var picked: null          // el dia clicat: els seus esdeveniments a sota; sense, els propers
    onVisibleChanged: if (visible) { off = 0; picked = null }
    readonly property date shown: new Date(St.now.getFullYear(), St.now.getMonth() + off, 1)
    function week(d) { const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate())); const n = t.getUTCDay() || 7; t.setUTCDate(t.getUTCDate() + 4 - n); return Math.ceil(((t - new Date(Date.UTC(t.getUTCFullYear(), 0, 1))) / 864e5 + 1) / 7) }
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        ColumnLayout {
            spacing: 0
            T { text: St.locale.standaloneMonthName(cal.shown.getMonth()); font.bold: true; font.pixelSize: 17 }
            T { text: cal.shown.getFullYear() + (cal.off === 0 ? "  ·  setmana " + cal.week(St.now) : ""); color: Theme.muted; font.pixelSize: 10 }
        }
        Item { Layout.fillWidth: true }
        Btn { visible: cal.off !== 0; framed: true; label: "avui"; size: 10; onClicked: cal.off = 0 }
        Btn { framed: true; icon: "󰅁"; onClicked: cal.off-- }
        Btn { framed: true; icon: "󰅂"; onClicked: cal.off++ }
    }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: grid.implicitHeight + 20; radius: 15
        color: Theme.card; border.width: 1; border.color: Theme.line
        WheelHandler { onWheel: e => cal.off += e.angleDelta.y > 0 ? -1 : 1 }
        ColumnLayout {
            id: grid; x: 10; y: 10; width: parent.width - 20; spacing: 4
            DayOfWeekRow { Layout.fillWidth: true; locale: St.locale; delegate: T { required property var model; text: model.shortName; color: Theme.muted; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter } }
            MonthGrid {
                Layout.fillWidth: true; Layout.preferredHeight: 200; locale: St.locale; month: cal.shown.getMonth(); year: cal.shown.getFullYear()
                delegate: Rectangle {
                    id: day
                    required property var model
                    readonly property bool here: model.month === cal.shown.getMonth()
                    readonly property bool weekend: model.date.getDay() === 0 || model.date.getDay() === 6
                    readonly property bool sel: cal.picked !== null && Cal.key(cal.picked) === Cal.key(model.date)
                    readonly property int n: Cal.on(model.date).length
                    radius: 10; color: model.today ? Theme.deep : dm.containsMouse && here ? "#24ffffff" : "transparent"
                    border.width: 1; border.color: sel || dm.containsMouse && here ? Theme.relief : model.today ? Theme.hot : "transparent"
                    Behavior on color { ColorAnimation { duration: 140 } }
                    T { anchors.centerIn: parent; text: day.model.day; font.bold: day.model.today; color: !day.here ? Theme.c("#796051") : day.weekend && !day.model.today ? Theme.muted : Theme.text }
                    // un punt per cada esdeveniment (fins a tres)
                    Row {
                        visible: day.n > 0 && day.here; spacing: 2
                        anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 3
                        Repeater { model: Math.min(3, day.n); Rectangle { width: 4; height: 4; radius: 2; color: day.model.today ? Theme.text : Theme.hot } }
                    }
                    MouseArea {
                        id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: day.here ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onContainsMouseChanged: if (containsMouse && day.here) St.sound("sobre")
                        onClicked: if (day.here) cal.picked = day.sel ? null : day.model.date
                    }
                }
            }
        }
    }
    T { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: St.locale.toString(St.now, "dddd, d MMMM"); color: Theme.muted; font.pixelSize: 10 }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: evs.implicitHeight + 20; radius: 15
        color: Theme.card; border.width: 1; border.color: Theme.line
        CalEvents { id: evs; x: 10; y: 10; width: parent.width - 20; day: cal.picked; max: 6; onCleared: cal.picked = null }
    }
}
