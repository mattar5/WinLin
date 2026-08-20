#!/bin/bash
#
# terminal.sh - Terminal híbrida con 3 modos: Bash, PowerShell, Híbrida
# Ubicación: /usr/local/bin/terminal.sh
#
# Modo Híbrida: acepta comandos tanto en sintaxis Windows como Linux,
# traduce automáticamente (usando traducir.sh) y valida seguridad
# (usando proteger.sh) antes de ejecutar.
#
# Uso:
#   terminal.sh              -> arranca en el modo configurado por defecto
#   terminal.sh --bash        -> fuerza modo bash puro
#   terminal.sh --powershell  -> fuerza modo powershell (requiere pwsh instalado)
#   terminal.sh --hibrida     -> fuerza modo híbrido

set -uo pipefail

CONFIG_FILE="/etc/sistema-hibrido/config.conf"
TRADUCIR="/usr/local/bin/traducir.sh"
PROTEGER="/usr/local/bin/proteger.sh"

# ---------------------------------------------------------------------------
# 1. Cargar configuración (terminal por defecto, idioma)
# ---------------------------------------------------------------------------
TERMINAL_DEFECTO="hibrida"
IDIOMA="es"

if [[ -f "$CONFIG_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
fi

# ---------------------------------------------------------------------------
# 2. Parseo de argumentos: permite forzar modo al arrancar
# ---------------------------------------------------------------------------
MODO="$TERMINAL_DEFECTO"
case "${1:-}" in
    --bash) MODO="bash" ;;
    --powershell) MODO="powershell" ;;
    --hibrida) MODO="hibrida" ;;
esac

# ---------------------------------------------------------------------------
# 3. Textos según idioma
# ---------------------------------------------------------------------------
msg() {
    local clave="$1"
    if [[ "$IDIOMA" == "en" ]]; then
        case "$clave" in
            bienvenida) echo "Hybrid Terminal - type 'modo:bash', 'modo:ps' or 'modo:hibrida' to switch, 'salir' to exit." ;;
            modo_actual) echo "Current mode:" ;;
            saliendo) echo "Closing terminal." ;;
        esac
    else
        case "$clave" in
            bienvenida) echo "Terminal Híbrida - escribí 'modo:bash', 'modo:ps' o 'modo:hibrida' para cambiar, 'salir' para salir." ;;
            modo_actual) echo "Modo actual:" ;;
            saliendo) echo "Cerrando terminal." ;;
        esac
    fi
}

# ---------------------------------------------------------------------------
# 4. Ejecutar un comando en modo híbrido: traducir + validar seguridad + correr
# ---------------------------------------------------------------------------
ejecutar_hibrido() {
    local entrada="$1"
    local traducido

    traducido="$("$TRADUCIR" "$entrada" 2>/dev/null || echo "$entrada")"

    if ! "$PROTEGER" "$traducido"; then
        return 1
    fi

    eval "$traducido"
}

# ---------------------------------------------------------------------------
# 5. Bucle principal según modo
# ---------------------------------------------------------------------------
loop_bash() {
    exec bash --login
}

loop_powershell() {
    if command -v pwsh >/dev/null 2>&1; then
        exec pwsh
    else
        echo "PowerShell (pwsh) no está instalado. Volviendo a modo híbrido."
        loop_hibrida
    fi
}

loop_hibrida() {
    msg bienvenida
    while true; do
        read -r -e -p "híbrida> " linea
        [[ -z "$linea" ]] && continue

        case "$linea" in
            salir|exit)
                msg saliendo
                break
                ;;
            modo:bash)
                MODO="bash"
                echo "$(msg modo_actual) bash"
                loop_bash
                ;;
            modo:ps|modo:powershell)
                MODO="powershell"
                echo "$(msg modo_actual) powershell"
                loop_powershell
                ;;
            modo:hibrida)
                echo "$(msg modo_actual) híbrida"
                continue
                ;;
            *)
                ejecutar_hibrido "$linea"
                ;;
        esac
    done
}

# ---------------------------------------------------------------------------
# 6. Arranque según modo elegido
# ---------------------------------------------------------------------------
case "$MODO" in
    bash) loop_bash ;;
    powershell) loop_powershell ;;
    hibrida|*) loop_hibrida ;;
esac
