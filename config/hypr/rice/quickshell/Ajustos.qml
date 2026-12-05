import Quickshell
import QtQuick
import QtQuick.Layouts
// system settings window: categories on the left, the chosen page on the right
LazyLoader {
    active: Aj.open
    FloatingWindow {
        id: w
        title: "Configuració del sistema"
        implicitWidth: 1040; implicitHeight: 700
        color: Theme.c("#0d0907")
        onVisibleChanged: if (!visible) Aj.open = false
        readonly property var pages: [
            { g: "entrada", id: "mouse", f: "PMouse", i: "󰍽", t: "Ratolí i panell tàctil", k: "punter touchpad desplaçament" },
            { g: "entrada", id: "keyboard", f: "PKeyboard", i: "󰌌", t: "Teclat", k: "distribució idioma repetició" },
            { g: "entrada", id: "shortcuts", f: "PShortcuts", i: "󰘳", t: "Dreceres", k: "tecles" },
            { g: "aparença", id: "theme", f: "PTheme", i: "󰏘", t: "Temes, text i punter", k: "cursor icones tipografia lletra gtk qt paleta colors" },
            { g: "aparença", id: "windows", f: "PWindows", i: "󰖯", t: "Finestres i efectes", k: "vora blur desenfocament opacitat mosaic marges" },
            { g: "aparença", id: "anim", f: "PAnim", i: "󰗘", t: "Animacions", k: "velocitat vrr" },
            { g: "aparença", id: "desk", f: "PDesk", i: "󰋩", t: "Fons i escriptori", k: "ginys barra temps ciutat" },
            { g: "maquinari", id: "screen", f: "PScreen", i: "󰍹", t: "Pantalla", k: "resolució escala brillantor nocturna monitor" },
            { g: "maquinari", id: "sound", f: "PSound", i: "󰕾", t: "So", k: "volum micròfon altaveus" },
            { g: "maquinari", id: "power", f: "PPower", i: "󰁹", t: "Energia i bloqueig", k: "bateria suspèn repòs perfil" },
            { g: "maquinari", id: "net", f: "PNet", i: "󰖩", t: "Xarxa", k: "wifi vpn dns" },
            { g: "maquinari", id: "bt", f: "PBt", i: "󰂯", t: "Bluetooth", k: "aparellar" },
            { g: "maquinari", id: "disks", f: "PDisks", i: "󰋊", t: "Discos i impressores", k: "usb muntar expulsar" },
            { g: "sistema", id: "notif", f: "PNotif", i: "󰂚", t: "Notificacions", k: "molestar" },
            { g: "sistema", id: "apps", f: "PApps", i: "󰀻", t: "Aplicacions predeterminades", k: "navegador obrir amb pdf" },
            { g: "sistema", id: "auto", f: "PAuto", i: "󰑣", t: "Inici automàtic", k: "arrencada" },
            { g: "sistema", id: "time", f: "PTime", i: "󰥔", t: "Data, hora i idioma", k: "fus horari regió" },
            { g: "sistema", id: "about", f: "PAbout", i: "󰋽", t: "Sobre aquest sistema", k: "informació usuari contrasenya" }]
        readonly property var cur: pages.find(p => p.id === Aj.page) ?? pages[0]
        readonly property var shown: { const q = search.text.trim().toLowerCase(); return pages.filter(p => !q || (p.t + " " + p.g + " " + p.k).toLowerCase().includes(q)) }
        Item {
            anchors.fill: parent; focus: true
            Keys.onEscapePressed: Aj.open = false
            RowLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 12
                Frame {
                    Layout.preferredWidth: 280; Layout.fillHeight: true; radius: 22
                    ColumnLayout {
                        anchors.fill: parent; anchors.margins: 12; spacing: 8
                        SField { id: search; Layout.fillWidth: true; hint: "cerca un ajust…"; onAccepted: { if (w.shown.length) Aj.page = w.shown[0].id } }
                        ListView {
                            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 1; boundsBehavior: Flickable.StopAtBounds
                            model: w.shown
                            delegate: Column {
                                id: d
                                required property var modelData
                                required property int index
                                width: ListView.view.width
                                T { visible: d.index === 0 || w.shown[d.index - 1]?.g !== d.modelData.g; text: d.modelData.g; color: Theme.muted; font.pixelSize: 10; topPadding: 4; bottomPadding: 2; leftPadding: 8 }
                                Rectangle {
                                    readonly property bool sel: Aj.page === d.modelData.id
                                    width: parent.width; height: 27; radius: 13.5
                                    color: sel ? Theme.deep : m.containsMouse ? "#24ffffff" : "transparent"
                                    border.width: 1; border.color: m.containsMouse ? Theme.relief : sel ? Theme.hot : "transparent"
                                    Ic { x: 11; anchors.verticalCenter: parent.verticalCenter; text: d.modelData.i; size: 15 }
                                    T { x: 36; width: parent.width - 44; anchors.verticalCenter: parent.verticalCenter; text: d.modelData.t; font.pixelSize: 11 }
                                    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Aj.page = d.modelData.id }
                                }
                            }
                        }
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true; Layout.fillHeight: true; spacing: 10
                    RowLayout {
                        Layout.topMargin: 6; spacing: 10
                        Ic { text: w.cur.i; size: 22 }
                        T { Layout.fillWidth: true; text: w.cur.t; font.pixelSize: 20; font.bold: true }
                        Btn { icon: "󰅖"; framed: true; onClicked: Aj.open = false }
                    }
                    Loader { Layout.fillWidth: true; Layout.fillHeight: true; source: w.cur.f + ".qml" }
                }
            }
        }
    }
}
