import QtQuick
import QtQuick.Layouts
ColumnLayout {
    spacing: 8
    T {
        visible: !St.weather; Layout.fillWidth: true; wrapMode: Text.Wrap; color: Theme.muted
        text: St.weatherError || (St.cfg.city ? "carregant el temps…" : "temps desactivat\nescriu la ciutat a ajustos (Super+I)")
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
    }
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
