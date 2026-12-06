import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Scope {
    id: panels
    property var barWindow

    Glass { name: "music"; title: "reproductor"; barWindow: panels.barWindow; w: 420
        Player { Layout.fillWidth: true }
        // el volum de l'aplicació que sona (Spotify, el navegador…), independent del del sistema
        Fader { Layout.fillWidth: true; visible: St.playerHasVol; icon: St.playerMuted ? "󰝟" : "󰝚"; value: St.playerVol; onMoved: v => St.setPlayerVol(v); onIconClicked: St.mutePlayer() }
    }

    // porta-retalls (Super+Shift+V): cerca, miniatures, clic copia; les imatges s'arrosseguen a qualsevol aplicació
    // ocupa el lloc del panell de control (a la dreta, d'alt a baix), que es tanca si era obert
    Glass { id: clipMenu; name: "clip"; title: "porta-retalls"; barWindow: panels.barWindow; typing: true
        w: St.panelW
        fixedX: (screen?.width ?? 1920) - St.gridSide - St.panelW
        fixedY: St.gridHead - St.barReserve
        readonly property real tall: (screen?.height ?? 1080) - St.gridHead - St.gridSide
        onVisibleChanged: if (visible) { cq.text = ""; Qt.callLater(cq.focusIn) }
        SField { id: cq; hint: "cerca al porta-retalls…"; handleEscape: true
            onEscaped: if (text) text = ""; else St.open = ""
            onAccepted: if (cl.shown.length) cl.copy(cl.shown[0]) }
        Clip { id: cl; Layout.fillWidth: true; Layout.preferredHeight: clipMenu.tall - 52 - cq.implicitHeight - 10; limit: 40; titled: false; closeOnCopy: true; query: cq.text }
    }

    Glass { name: "weather"; title: "temps"; barWindow: panels.barWindow
        Weather { Layout.fillWidth: true }
    }

    Glass { id: cal; name: "calendar"; title: "calendari"; barWindow: panels.barWindow; w: 340
        // mesos endavant o endarrere (botons o roda); en tornar-lo a obrir, el mes d'avui
        property int off: 0
        onVisibleChanged: if (visible) off = 0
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
                        radius: 10; color: model.today ? Theme.deep : dm.containsMouse && here ? "#24ffffff" : "transparent"
                        border.width: 1; border.color: model.today ? Theme.hot : dm.containsMouse && here ? Theme.relief : "transparent"
                        Behavior on color { ColorAnimation { duration: 140 } }
                        T { anchors.centerIn: parent; text: day.model.day; font.bold: day.model.today; color: !day.here ? Theme.c("#796051") : day.weekend && !day.model.today ? Theme.muted : Theme.text }
                        MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; onContainsMouseChanged: if (containsMouse && day.here) St.sound("sobre") }
                    }
                }
            }
        }
        T { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: St.locale.toString(St.now, "dddd, d MMMM"); color: Theme.muted; font.pixelSize: 10 }
    }

    WallPicker {}
}
