import QtQuick
import QtQuick.Layouts
// estat buit d'un menú: una targeta amb símbol gran, en lloc d'una línia de text solta
Rectangle {
    id: e
    property string icon: ""
    property string text: ""
    property string hint: ""
    Layout.fillWidth: true; implicitHeight: col.implicitHeight + 26; radius: 15
    color: Theme.card; border.width: 1; border.color: Theme.line
    Column {
        id: col; anchors.centerIn: parent; width: parent.width - 28; spacing: 5
        Ic { anchors.horizontalCenter: parent.horizontalCenter; text: e.icon; size: 26; color: Theme.muted }
        T { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: e.text; font.pixelSize: 11 }
        T { width: parent.width; visible: e.hint !== ""; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: e.hint; color: Theme.muted; font.pixelSize: 9 }
    }
}
