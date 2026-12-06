//@ pragma UseQApplication
//@ pragma IconTheme Tela-circle-sunset-dark
import Quickshell
import Quickshell.Io
ShellRoot {
    Wall {}
    Desk {}
    Bar { id: bar }
    Panels { barWindow: bar }
    Side {}
    Session {}
    Ajustos {}
    NetMenu { barWindow: bar }
    BtMenu { barWindow: bar }
    SoundMenu { barWindow: bar }
    BatteryMenu { barWindow: bar }
    Auth {}
    TrayMenu { barWindow: bar }
    Keys { barWindow: bar }
    Toast {}
    IpcHandler {
        target: "ui"
        function toggle(name: string): void { St.toggle(name) }
        function so(nom: string): void { St.sound(nom) }
        function captura(on: bool): void { St.capturing = on }
        function tria(on: bool): void { St.selecting = on }
        // per diagnosticar: què hi ha obert ara mateix
        function estat(): string { return JSON.stringify({ open: St.open, side: St.side, capturing: St.capturing, selecting: St.selecting, unfold: St.unfold }) }
        function cursor(nom: string, mida: int): void { Aj.setCursor(nom, mida) }
        function page(p: string): void { Aj.page = p }
        function obre(p: string): void { Aj.show(p) }
        function wall(path: string): void { St.setWall(path) }
        function paleta(id: string): void { Paletes.apply(id) }
    }
}
