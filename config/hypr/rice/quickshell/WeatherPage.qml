import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
PanelPage {
    name: "weather"; title: "temps"
    Weather { Layout.fillWidth: true; live: St.side }
}
