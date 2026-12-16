import Quickshell
import QtQuick
import QtQuick.Layouts
// application finder: search field on top; results only while typing (or when browsing the whole list)
ColumnLayout {
    id: apps
    spacing: 8
    property bool browse: false
    readonly property bool searching: browse || input.text !== ""
    readonly property var results: {
        const q = input.text.trim().toLowerCase()
        const all = DesktopEntries.applications.values.filter(a => !a.noDisplay)
        const hit = all.filter(a => !q || (a.name + " " + a.genericName + " " + a.id).toLowerCase().includes(q))
        return hit.sort((a, b) => (b.name.toLowerCase().startsWith(q) - a.name.toLowerCase().startsWith(q)) || a.name.localeCompare(b.name))
    }
    function launch(e) { if (!e) return; St.side = false; e.execute() }
    function reset() { input.text = ""; browse = false; list.currentIndex = 0; list.positionViewAtBeginning(); input.forceActiveFocus() }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: 40; radius: 20; color: Theme.card; border.width: 1; border.color: input.activeFocus ? Theme.relief : Theme.line
        Ic { x: 11; anchors.verticalCenter: parent.verticalCenter; text: "󰍉"; size: 17 }
        T { x: 38; anchors.verticalCenter: parent.verticalCenter; text: "escriu per cercar aplicacions…"; color: Theme.muted; visible: !input.text }
        TextInput {
            id: input
            anchors.fill: parent; anchors.leftMargin: 38; anchors.rightMargin: 44
            verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true
            color: Theme.text; font.family: Theme.sans; font.pixelSize: 14
            onTextChanged: list.currentIndex = 0
            onAccepted: if (apps.searching) apps.launch(apps.results[list.currentIndex])
            Keys.onEscapePressed: if (apps.searching || apps.browse) apps.reset(); else St.side = false
            Keys.onTabPressed: if (apps.searching) list.incrementCurrentIndex()
            Keys.onBacktabPressed: if (apps.searching) list.decrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: if (apps.searching) list.incrementCurrentIndex(); else apps.browse = true
        }
        // whole application list, for when the name does not come to mind
        Btn {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            icon: apps.searching ? "󰅖" : "󰀻"
            onClicked: { if (apps.searching) apps.reset(); else { apps.browse = true; input.forceActiveFocus() } }
        }
    }
    ListView {
        id: list
        visible: apps.searching
        Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 2
        model: apps.results
        highlightMoveDuration: 90; boundsBehavior: Flickable.StopAtBounds
        // en aparèixer, la llista baixa una mica i s'encén, mentre els controls pugen (com les pàgines del panell)
        opacity: 0
        property real slide: 0
        transform: Translate { y: Math.round(list.slide) }      // en píxels sencers: el text es manté nítid
        SequentialAnimation {
            id: appear
            PauseAnimation { duration: 70 }      // els controls ja s'han esvaït
            ParallelAnimation {
                NumberAnimation { target: list; property: "opacity"; from: 0; to: 1; duration: 150; easing.type: Easing.OutCubic }
                NumberAnimation { target: list; property: "slide"; from: -8; to: 0; duration: 180; easing.type: Easing.OutCubic }
            }
        }
        onVisibleChanged: if (visible) appear.restart(); else opacity = 0
        delegate: Rectangle {
            id: row
            required property var modelData
            required property int index
            width: list.width; height: 38; radius: Theme.rs
            color: ListView.isCurrentItem ? Theme.deep : "transparent"
            border.width: 1; border.color: ListView.isCurrentItem ? Theme.hot : "transparent"
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8; spacing: 10
                AppIcon { implicitWidth: 25; implicitHeight: 25; source: Quickshell.iconPath(row.modelData.icon, "application-x-executable") }
                T { Layout.fillWidth: true; text: row.modelData.name }
            }
            MouseArea {
                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                property bool over: false           // només sona si és el cursor el que es mou, no la llista
                onPositionChanged: { if (!over) { over = true; St.sound("sobre") } list.currentIndex = row.index }
                onExited: over = false
                onClicked: apps.launch(row.modelData)
            }
        }
    }
}
