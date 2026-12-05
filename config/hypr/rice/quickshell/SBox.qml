import QtQuick
import QtQuick.Layouts
// la targeta de la configuració: la mateixa que els blocs dels menús, amb el relleu blanc en passar-hi
Rectangle {
    Layout.fillWidth: true
    radius: Theme.r; color: Theme.card
    border.width: 1; border.color: over.hovered ? "#8cffffff" : Theme.line
    Behavior on border.color { ColorAnimation { duration: 140 } }
    HoverHandler { id: over }
}
