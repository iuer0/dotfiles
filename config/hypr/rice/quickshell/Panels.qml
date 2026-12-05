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
        Fader { Layout.fillWidth: true; icon: St.muted ? "󰖁" : "󰕾"; value: St.volume / 100; onMoved: v => { if (St.sink?.audio) St.sink.audio.volume = v } onIconClicked: if (St.sink?.audio) St.sink.audio.muted = !St.muted }
    }

    Glass { name: "weather"; title: "temps"; barWindow: panels.barWindow
        Weather { Layout.fillWidth: true }
    }

    Glass { name: "calendar"; title: "calendari"; barWindow: panels.barWindow; w: 320
        T { text: St.locale.standaloneMonthName(St.now.getMonth()) + " " + St.now.getFullYear(); font.bold: true; font.pixelSize: 15 }
        DayOfWeekRow { Layout.fillWidth: true; locale: St.locale; delegate: T { required property var model; text: model.shortName; color: Theme.muted; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter } }
        MonthGrid {
            Layout.fillWidth: true; Layout.preferredHeight: 190; locale: St.locale; month: St.now.getMonth(); year: St.now.getFullYear()
            delegate: Rectangle {
                required property var model
                radius: Theme.rs; color: model.today ? Theme.deep : "transparent"; border.width: model.today ? 1 : 0; border.color: Theme.hot
                T { anchors.centerIn: parent; text: parent.model.day; color: parent.model.month === St.now.getMonth() ? Theme.text : Theme.c("#796051") }
            }
        }
    }

    WallPicker {}
}
