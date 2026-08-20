#!/bin/bash
#
# traducir.sh - Traductor de comandos y rutas Windows -> Linux
# Ubicación: /usr/local/bin/traducir.sh
#
# Uso:
#   traducir.sh "comando windows completo"
#   echo "dir C:\Usuarios" | traducir.sh -
#
# Este script toma un comando estilo Windows/CMD/PowerShell y lo convierte
# a su equivalente en Bash/Linux. Es extensible: para agregar comandos nuevos
# solo hay que sumar una línea al mapa COMANDOS (ver abajo).

set -euo pipefail

# ---------------------------------------------------------------------------
# 1. MAPA DE COMANDOS BÁSICOS (Windows -> Linux)
# ---------------------------------------------------------------------------
declare -A COMANDOS=(
    ["del"]="rm"
    ["copy"]="cp"
    ["move"]="mv"
    ["dir"]="ls"
    ["cls"]="clear"
    ["type"]="cat"
    ["find"]="grep"
    ["ren"]="mv"
    ["md"]="mkdir"
    ["rd"]="rmdir"
    ["attrib"]="chmod"
    ["tasklist"]="ps aux"
    ["taskkill"]="kill"
    ["ipconfig"]="ip addr"
    ["ping"]="ping"
    ["cd"]="cd"
    ["echo"]="echo"
    ["set"]="export"
    ["exit"]="exit"
    ["whoami"]="whoami"
    ["hostname"]="hostname"
    ["net"]="ip"
    ["tracert"]="traceroute"
    ["cmd"]="bash"
)

# ---------------------------------------------------------------------------
# 2. MAPA DE COMANDOS DE SISTEMA (frases completas, se tratan aparte)
# ---------------------------------------------------------------------------
traducir_comando_sistema() {
    local cmd="$1"
    case "$cmd" in
        *"shutdown /s /t 0"*|*"shutdown /s"*)
            echo "shutdown -h now"
            return 0
            ;;
        *"shutdown /r /t 0"*|*"shutdown /r"*)
            echo "reboot"
            return 0
            ;;
        *"shutdown /a"*)
            echo "shutdown -c"
            return 0
            ;;
    esac
    return 1
}

# ---------------------------------------------------------------------------
# 3. TRADUCCIÓN DE RUTAS
#    C:\           -> /
#    D:\ a Z:\     -> /mnt/letra/   (ej: D:\ -> /mnt/d/)
#    ZA:\ a ZZ:\   -> /mnt/za/ ... /mnt/zz/
# ---------------------------------------------------------------------------
traducir_ruta() {
    local ruta="$1"

    # Reemplazar backslashes por forward slashes primero (excepto al final del match)
    # Caso especial: unidad C:
    if [[ "$ruta" =~ ^[Cc]:\\?(.*)$ ]]; then
        local resto="${BASH_REMATCH[1]}"
        resto="${resto//\\//}"
        echo "/${resto}"
        return 0
    fi

    # Caso: unidad de una sola letra D: a Z: (excluyendo C)
    if [[ "$ruta" =~ ^([D-Zd-z]):\\?(.*)$ ]]; then
        local letra="${BASH_REMATCH[1]}"
        local resto="${BASH_REMATCH[2]}"
        letra="${letra,,}" # a minúscula
        resto="${resto//\\//}"
        echo "/mnt/${letra}/${resto}"
        return 0
    fi

    # Caso: unidad de doble letra ZA: a ZZ:
    if [[ "$ruta" =~ ^([Zz][A-Za-z]):\\?(.*)$ ]]; then
        local letra="${BASH_REMATCH[1]}"
        local resto="${BASH_REMATCH[2]}"
        letra="${letra,,}"
        resto="${resto//\\//}"
        echo "/mnt/${letra}/${resto}"
        return 0
    fi

    # Si no matchea ningún patrón de unidad, devolver tal cual (con barras normalizadas)
    echo "${ruta//\\//}"
}

# ---------------------------------------------------------------------------
# 4. TRADUCCIÓN GENERAL DE UNA LÍNEA DE COMANDO
# ---------------------------------------------------------------------------
traducir_linea() {
    local linea="$1"

    # Primero intentar match de comando de sistema completo
    local resultado_sistema
    if resultado_sistema=$(traducir_comando_sistema "$linea"); then
        echo "$resultado_sistema"
        return 0
    fi

    # Separar el primer token (comando) del resto (argumentos)
    local comando="${linea%% *}"
    local args="${linea#* }"
    [[ "$comando" == "$linea" ]] && args=""

    local comando_lower="${comando,,}"
    local comando_traducido="${COMANDOS[$comando_lower]:-$comando}"

    # Traducir cada token de argumento que parezca una ruta Windows (contiene ':' o '\')
    local nuevos_args=()
    if [[ -n "$args" ]]; then
        for token in $args; do
            if [[ "$token" =~ [A-Za-z]: || "$token" == *"\\"* ]]; then
                nuevos_args+=("$(traducir_ruta "$token")")
            else
                nuevos_args+=("$token")
            fi
        done
    fi

    if [[ ${#nuevos_args[@]} -gt 0 ]]; then
        echo "$comando_traducido ${nuevos_args[*]}"
    else
        echo "$comando_traducido"
    fi
}

# ---------------------------------------------------------------------------
# 5. PUNTO DE ENTRADA
# ---------------------------------------------------------------------------
main() {
    local entrada=""

    if [[ "${1:-}" == "-" ]]; then
        entrada="$(cat -)"
    elif [[ $# -ge 1 ]]; then
        entrada="$*"
    else
        echo "Uso: traducir.sh \"comando windows\"  |  echo comando | traducir.sh -" >&2
        exit 1
    fi

    traducir_linea "$entrada"
}

main "$@"
