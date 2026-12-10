import QtQuick
import QtQuick.Layouts
ColumnLayout {
    id: w
    spacing: 8
    property bool live: true        // si es veu: plegat o tapat, la icona de recarregar no gira (si no, redibuixa a 240 Hz)
    Empty {
        visible: !St.weather; icon: St.weatherError ? "󰖪" : "󰖐"
        text: St.weatherError || (St.cfg.city ? "carregant el temps…" : "temps desactivat")
        hint: St.cfg.city ? "" : "escriu la ciutat a ajustos (Super+I)"
    }
    Btn {      // torna a mirar on som i el temps; la icona gira mentre busca
        id: refresca0
        Layout.alignment: Qt.AlignHCenter; visible: !St.weather && !!St.cfg.city
        framed: true; implicitHeight: 26; implicitWidth: 26; icon: "󰑐"; on: St.weatherBusy
        onClicked: if (!St.weatherBusy) St.refreshWeather()
        RotationAnimator on rotation { from: 0; to: 360; duration: 900; loops: Animation.Infinite; running: St.weatherBusy && w.live && refresca0.visible; onStopped: refresca0.rotation = 0 }
    }
    RowLayout {
        visible: !!St.weather
        T { text: St.weather ? St.skyIcon(St.weather.code) : ""; font.pixelSize: 30; color: Theme.hot }
        T { text: (St.weather?.temp ?? "") + "°"; font.pixelSize: 40; font.bold: true }
        Item { Layout.fillWidth: true }
        ColumnLayout {
            T { Layout.alignment: Qt.AlignRight; text: St.weather?.name ?? ""; font.bold: true }
            T { Layout.alignment: Qt.AlignRight; text: St.weather ? St.sky(St.weather.code) : ""; color: Theme.muted }
            T { Layout.alignment: Qt.AlignRight; text: "sensació " + (St.weather?.feels ?? "") + "°"; color: Theme.muted; font.pixelSize: 11 }
        }
        Btn {      // torna a mirar on som i el temps; la icona gira mentre busca
            id: refresca1
            Layout.alignment: Qt.AlignTop
            framed: true; implicitHeight: 26; implicitWidth: 26; icon: "󰑐"; on: St.weatherBusy
            onClicked: if (!St.weatherBusy) St.refreshWeather()
            RotationAnimator on rotation { from: 0; to: 360; duration: 900; loops: Animation.Infinite; running: St.weatherBusy && w.live && refresca1.visible; onStopped: refresca1.rotation = 0 }
        }
    }
    // màxima i mínima d'avui, vent i humitat
    RowLayout {
        visible: !!St.weather && St.weather.max !== undefined; spacing: 6
        Repeater {
            model: St.weather ? [{ i: "󰔏", v: St.weather.max + "° / " + St.weather.min + "°", l: "màx / mín" }, { i: "󰖝", v: St.weather.wind + " km/h", l: "vent" }, { i: "󰖎", v: St.weather.hum + "%", l: "humitat" }] : []
            Rectangle {
                required property var modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1; implicitHeight: 44; radius: 13; color: Theme.card; border.width: 1; border.color: Theme.line
                Ic { x: 10; anchors.verticalCenter: parent.verticalCenter; text: parent.modelData.i; size: 16; color: Theme.hot }
                Column {
                    x: 34; anchors.verticalCenter: parent.verticalCenter
                    T { text: parent.parent.modelData.v; font.pixelSize: 11; font.bold: true }
                    T { text: parent.parent.modelData.l; font.pixelSize: 9; color: Theme.muted }
                }
            }
        }
    }
    Sec { visible: !!St.weather; name: "properes hores" }
    RowLayout {
        visible: !!St.weather; spacing: 6
        Repeater {
            model: St.weather?.hours ?? []
            Rectangle {
                required property var modelData
                Layout.fillWidth: true; implicitHeight: 64; radius: Theme.rs; color: Theme.card; border.width: 1; border.color: Theme.line
                Column {
                    anchors.centerIn: parent; spacing: 3
                    T { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.t + "°" }
                    T { anchors.horizontalCenter: parent.horizontalCenter; text: St.skyIcon(modelData.code); color: Theme.hot }
                    T { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.h; color: Theme.muted; font.pixelSize: 10 }
                }
            }
        }
    }
}
