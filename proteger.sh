#!/bin/bash
#
# proteger.sh - Sistema de seguridad: detecta comandos peligrosos,
# pide contraseña de confirmación y genera reportes al dueño.
# Ubicación: /usr/local/bin/proteger.sh
#
# Uso:
#   proteger.sh "comando a evaluar"
#
# Códigos de salida:
#   0 = comando permitido, se puede ejecutar
#   1 = comando bloqueado por el usuario (no ingresó contraseña / canceló)
#   2 = comando bloqueado, error de configuración

set -uo pipefail

USUARIO_DUENO="admin"
ARCHIVO_LOG="/home/${USUARIO_DUENO}/Escritorio/log"
FECHA="$(date +%Y-%m-%d)"
HORA="$(date +%H:%M:%S)"
USUARIO_ACTUAL="$(whoami)"
TRADUCIR="/usr/local/bin/traducir.sh"
CONFIG_FILE="/etc/sistema-hibrido/config.conf"

mkdir -p "$(dirname "$ARCHIVO_LOG")" 2>/dev/null || true

# Cargar configuración (por ejemplo, USUARIO_DUENO real y SEGURIDAD_ACTIVA)
if [[ -f "$CONFIG_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
    ARCHIVO_LOG="/home/${USUARIO_DUENO}/Escritorio/log"
fi

# ---------------------------------------------------------------------------
# 1. PATRONES PELIGROSOS (Linux)
# ---------------------------------------------------------------------------
PATRONES_LINUX=(
    'rm[[:space:]]+-rf[[:space:]]+/([[:space:]]|$)'
    'rm[[:space:]]+-rf[[:space:]]+/\*'
    'dd[[:space:]]+if=.*of=/dev/(sd|hd|nvme|vd)'
    'mkfs\.[a-z0-9]+[[:space:]]+/dev/'
    'chmod[[:space:]]+-R[[:space:]]+777[[:space:]]+/([[:space:]]|$)'
    ':\(\)\{[[:space:]]*:\|:&[[:space:]]*\};:'   # fork bomb clásica
    'kill[[:space:]]+-9[[:space:]]+-1'
    '>[[:space:]]*/dev/sd[a-z]'
    'mv[[:space:]]+/\*[[:space:]]+/dev/null'
    'wget.*\|[[:space:]]*bash'
    'curl.*\|[[:space:]]*bash'
    'chown[[:space:]]+-R.*[[:space:]]+/([[:space:]]|$)'
)

# ---------------------------------------------------------------------------
# 2. PATRONES PELIGROSOS (Windows)
# ---------------------------------------------------------------------------
PATRONES_WINDOWS=(
    'del[[:space:]]+/f[[:space:]]+/s[[:space:]]+[Cc]:\\\*'
    'del[[:space:]]+/f[[:space:]]+/q[[:space:]]+/s'
    'format[[:space:]]+[Cc]:.*\/[Qq]'
    'diskpart'
    'shutdown[[:space:]]+/s[[:space:]]+/t[[:space:]]+0'
    'shutdown[[:space:]]+/r[[:space:]]+/t[[:space:]]+0'
    'reg[[:space:]]+delete'
    'cipher[[:space:]]+/w'
)

# ---------------------------------------------------------------------------
# 3. PATRONES DE TUBERÍAS PELIGROSAS
# ---------------------------------------------------------------------------
PATRONES_TUBERIAS=(
    'yes[[:space:]]*\|'
    'echo[[:space:]]+[Yy][[:space:]]*\|.*(del|rm|format|diskpart)'
    '(del|rm|format).*&&.*(del|rm|format)'
)

# ---------------------------------------------------------------------------
# 4. FUNCIÓN: traducir el comando (si existe traducir.sh) antes de evaluarlo
#    Esto permite detectar comandos peligrosos aunque vengan en sintaxis
#    Windows (ej: "del /f /s C:\*" se traduce y también se chequea igual).
# ---------------------------------------------------------------------------
traducir_si_corresponde() {
    local cmd="$1"
    if [[ -x "$TRADUCIR" ]]; then
        "$TRADUCIR" "$cmd" 2>/dev/null || echo "$cmd"
    else
        echo "$cmd"
    fi
}

# ---------------------------------------------------------------------------
# 5. FUNCIÓN: ¿el comando matchea algún patrón peligroso?
#    Se evalúa TANTO el comando original COMO su traducción, para no
#    dejar pasar nada por diferencias de sintaxis.
# ---------------------------------------------------------------------------
es_peligroso() {
    local cmd="$1"
    local cmd_traducido="$2"
    local patron

    for patron in "${PATRONES_LINUX[@]}" "${PATRONES_WINDOWS[@]}" "${PATRONES_TUBERIAS[@]}"; do
        if [[ "$cmd" =~ $patron ]] || [[ "$cmd_traducido" =~ $patron ]]; then
            echo "$patron"
            return 0
        fi
    done
    return 1
}

# ---------------------------------------------------------------------------
# 6. FUNCIÓN: generar reporte (solo usuario y comando)
# ---------------------------------------------------------------------------
generar_reporte() {
    local cmd="$1"

    # Solo se guarda usuario y comando. Nada de contraseñas, patrones,
    # ni historial de sesión.
    echo "[$FECHA $HORA] Usuario: $USUARIO_ACTUAL | Comando: $cmd" >> "$ARCHIVO_LOG"
}

# ---------------------------------------------------------------------------
# 7. FUNCIÓN: notificar al dueño si está con sesión abierta ahora mismo
#    Solo avisa que hubo un intento bloqueado, con usuario y comando.
#    No manda contraseñas ni ningún otro dato.
# ---------------------------------------------------------------------------
notificar_dueno() {
    local cmd="$1"

    # No notificarse a uno mismo si el que ejecuta ya es el dueño
    [[ "$USUARIO_ACTUAL" == "$USUARIO_DUENO" ]] && return 0

    if command -v write >/dev/null 2>&1 && who | grep -q "^${USUARIO_DUENO} "; then
        {
            echo "Aviso de seguridad: ${USUARIO_ACTUAL} intentó ejecutar un comando bloqueado."
            echo "Comando: ${cmd}"
        } | write "$USUARIO_DUENO" 2>/dev/null || true
    fi
}

# ---------------------------------------------------------------------------
# 8. FUNCIÓN: pedir confirmación (contraseña del sistema del usuario actual)
# ---------------------------------------------------------------------------
pedir_confirmacion() {
    local cmd="$1"
    echo "⚠️  ADVERTENCIA DE SEGURIDAD ⚠️"
    echo "El siguiente comando puede dañar el sistema:"
    echo "    $cmd"
    echo ""
    echo "Para continuar, confirmá con tu contraseña de usuario."

    # -p no muestra el comando, solo pide password; usa 'sudo -v' para validar
    if sudo -k -p "Contraseña [$USUARIO_ACTUAL]: " -v 2>/dev/null; then
        return 0
    else
        return 1
    fi
}

# ---------------------------------------------------------------------------
# 9. MAIN
# ---------------------------------------------------------------------------
main() {
    if [[ $# -lt 1 ]]; then
        echo "Uso: proteger.sh \"comando a evaluar\"" >&2
        exit 2
    fi

    local cmd="$*"
    local cmd_traducido
    local patron

    # Traducir antes de verificar, para detectar peligros aunque vengan
    # en sintaxis Windows (ej: "del /f /s C:\*")
    cmd_traducido="$(traducir_si_corresponde "$cmd")"

    if patron=$(es_peligroso "$cmd" "$cmd_traducido"); then
        if pedir_confirmacion "$cmd"; then
            echo "✅ Comando confirmado. Ejecutando bajo tu responsabilidad."
            exit 0
        else
            generar_reporte "$cmd"
            notificar_dueno "$cmd"
            echo "❌ Comando bloqueado. No se ejecutó nada."
            exit 1
        fi
    else
        # Comando normal, no requiere reporte ni confirmación
        exit 0
    fi
}

main "$@"
