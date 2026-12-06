import Quickshell
import QtQuick
Text { color: Theme.text; font.family: text.startsWith("//") ? Theme.font : Theme.sans; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText; renderType: QsWindow.window?.vectorText ? Text.CurveRendering : Text.NativeRendering }
