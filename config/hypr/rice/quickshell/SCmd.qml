import Quickshell.Io
import QtQuick
// runs a command and hands over what it printed
Process {
    id: p
    property string text: ""
    signal done(string t)
    environment: ({ LC_ALL: "C.UTF-8" })
    running: true
    function again() { running = false; running = true }
    stdout: StdioCollector { onStreamFinished: { p.text = text; p.done(text) } }
}
