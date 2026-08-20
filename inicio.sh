#!/bin/bash
#
# inicio.sh - Pantalla de inicio: estadísticas y accesos rápidos
# Ubicación: /usr/local/bin/inicio.sh
#
# Se ejecuta al abrir sesión o al invocar "inicio.sh" manualmente.
# Muestra un resumen del sistema y ofrece accesos directos a las
# funciones principales.

set -uo pipefail

CONFIG_FILE="/etc/sistema-hibrido/config.conf"
IDIOMA="es"

if [[ -f "$CONFIG_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$CONFIG_FILE"
fi

# ---------------------------------------------------------------------------
# 1. Textos según idioma
# ---------------------------------------------------------------------------
t() {
    local clave="$1"
    if [[ "$IDIOMA" == "en" ]]; then
        case "$clave" in
            titulo) echo "HYBRID SYSTEM - Windows + Linux" ;;
            uso_disco) echo "Disk usage:" ;;
            temporal) echo "Temp files:" ;;
            reportes) echo "Security reports today:" ;;
            terminal) echo "Default terminal:" ;;
            seguridad) echo "Security:" ;;
            activa) echo "ACTIVE" ;;
            inactiva) echo "INACTIVE" ;;
            accesos) echo "Quick access:" ;;
        esac
    else
        case "$clave" in
            titulo) echo "SISTEMA HÍBRIDO - Windows + Linux" ;;
            uso_disco) echo "Uso de disco:" ;;
            temporal) echo "Archivos temporales:" ;;
            reportes) echo "Reportes de seguridad hoy:" ;;
            terminal) echo "Terminal por defecto:" ;;
            seguridad) echo "Seguridad:" ;;
            activa) echo "ACTIVA" ;;
            inactiva) echo "INACTIVA" ;;
            accesos) echo "Accesos rápidos:" ;;
        esac
    fi
}

# ---------------------------------------------------------------------------
# 2. Recolectar estadísticas
# ---------------------------------------------------------------------------
USO_DISCO="$(df -h / 2>/dev/null | awk 'NR==2 {print $3" / "$2" ("$5")"}')"
CANT_TEMPORALES="$(find /Temporal -maxdepth 2 -type f 2>/dev/null | wc -l)"
REPORTES_HOY="$(find "/home/${USUARIO_DUENO:-admin}/Escritorio/ReportesSeguridad" -name "*$(date +%Y-%m-%d)*" 2>/dev/null | wc -l)"
ESTADO_SEG="$(t inactiva)"
[[ "${SEGURIDAD_ACTIVA:-true}" == "true" ]] && ESTADO_SEG="$(t activa)"

# ---------------------------------------------------------------------------
# 3. Mostrar pantalla
# ---------------------------------------------------------------------------
clear
echo "============================================================"
echo "   $(t titulo)"
echo "============================================================"
echo ""
echo "  $(t uso_disco) ${USO_DISCO:-N/A}"
echo "  $(t temporal) ${CANT_TEMPORALES}"
echo "  $(t reportes) ${REPORTES_HOY}"
echo "  $(t terminal) ${TERMINAL_DEFECTO:-hibrida}"
echo "  $(t seguridad) ${ESTADO_SEG}"
echo ""
echo "------------------------------------------------------------"
echo "  $(t accesos)"
echo "    1) terminal.sh        -> abrir terminal híbrida"
echo "    2) limpiar.sh         -> limpiar temporales ahora"
echo "    3) cat config.conf    -> ver configuración"
echo "------------------------------------------------------------"
