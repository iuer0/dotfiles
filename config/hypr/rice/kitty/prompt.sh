# Capçalera en píndoles per a kitty (necessita una Nerd Font):
#   ╭─(  usuari♥host )  ~ )                      ( ✓ )─╮
#   ╰─ cursor
__pindoles() {
    local codi=$? e=$'\e' c dir icona esq dre marc clar fosc nit text amplada ample_dre
    # colors de l'escriptori
    clar='248;233;220'; fosc='140;74;38'; nit='42;24;15'; marc='168;145;127'
    [ "$EUID" -eq 0 ] && fosc='150;50;50'
    local L=$'' R=$'' arch=$''
    if [ "$PWD" = "$HOME" ]; then icona=$''; else icona=$''; fi
    # només per mesurar: al prompt la carpeta surt amb \w, que bash escriu sense interpretar-la
    dir=${PWD/#"$HOME"/\~}
    amplada=$(( 2 + 1 + ${#USER} + ${#HOSTNAME} + 5 + ${#dir} + 4 + 1 ))

    esq="\[${e}[0;38;2;${marc}m\]╭─\[${e}[38;2;${clar}m\]$L"
    esq+="\[${e}[48;2;${clar};38;2;${nit};1m\] $arch \u♥\h "
    esq+="\[${e}[48;2;${fosc};38;2;${clar}m\]$R"
    esq+="\[${e}[38;2;255;255;255m\] $icona \w "
    esq+="\[${e}[0;38;2;${fosc}m\]$R\[${e}[0m\]"

    if [ "$codi" -eq 0 ]; then c='74;55;43'; text='✓'; else c='140;52;52'; text="✗ $codi"; fi
    ample_dre=$(( ${#text} + 6 ))
    dre=""
    if [ $(( amplada + ample_dre + 1 )) -lt "${COLUMNS:-80}" ]; then
        dre="\[${e}[$(( COLUMNS - ample_dre + 1 ))G${e}[38;2;${c}m\]$L"
        dre+="\[${e}[48;2;${c};38;2;${clar}m\] $text "
        dre+="\[${e}[0;38;2;${c}m\]$R\[${e}[38;2;${marc}m\]─╮\[${e}[0m\]"
    fi
    PS1="$esq$dre\n\[${e}[38;2;${marc}m\]╰─\[${e}[0m\] "
}
PROMPT_DIRTRIM=3
# el primer a executar-se, per llegir el codi de sortida de l'ordre anterior
PROMPT_COMMAND="__pindoles${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
