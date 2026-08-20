#!/bin/bash
#
# instalador.sh - Instalador interactivo del Sistema Híbrido
# Ubicación temporal de ejecución: cualquiera (se corre con sudo una vez)
#
# Instala: estructura de carpetas, copia los demás scripts a /usr/local/bin,
# genera el archivo de configuración, crea el cron de limpieza diaria y
# deja el sistema listo para usar.

set -uo pipefail

CONFIG_DIR="/etc/sistema-hibrido"
CONFIG_FILE="${CONFIG_DIR}/config.conf"
BIN_DIR="/usr/local/bin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "============================================================"
echo "   INSTALADOR - Sistema Híbrido Windows + Linux"
echo "============================================================"
echo ""

# ---------------------------------------------------------------------------
# 0. Verificación de permisos
# ---------------------------------------------------------------------------
if [[ "$EUID" -ne 0 ]]; then
    echo "❌ Este instalador necesita permisos de administrador."
    echo "   Ejecutalo con: sudo bash instalador.sh"
    exit 1
fi

# ---------------------------------------------------------------------------
# 1. Preguntas interactivas
# ---------------------------------------------------------------------------
echo "--- Versión de Windows a soportar ---"
select VERSION_WIN in "Windows 7" "Windows 10" "Windows 11"; do
    [[ -n "$VERSION_WIN" ]] && break
done

echo ""
echo "--- Distribución base de Linux ---"
select VERSION_LINUX in "Ubuntu" "Debian" "Fedora" "Arch" "Mint"; do
    [[ -n "$VERSION_LINUX" ]] && break
done

echo ""
echo "--- Tema visual ---"
select TEMA in "Claro" "Oscuro"; do
    [[ -n "$TEMA" ]] && break
done

echo ""
echo "--- Idioma del sistema ---"
select IDIOMA_SEL in "Español" "English"; do
    [[ -n "$IDIOMA_SEL" ]] && break
done
IDIOMA="es"
[[ "$IDIOMA_SEL" == "English" ]] && IDIOMA="en"

echo ""
echo "--- Terminal por defecto ---"
select TERMINAL_SEL in "PowerShell" "Bash" "Híbrida"; do
    [[ -n "$TERMINAL_SEL" ]] && break
done
TERMINAL_DEFECTO="hibrida"
case "$TERMINAL_SEL" in
    "PowerShell") TERMINAL_DEFECTO="powershell" ;;
    "Bash") TERMINAL_DEFECTO="bash" ;;
    "Híbrida") TERMINAL_DEFECTO="hibrida" ;;
esac

echo ""
echo "--- ¿Activar seguridad (detección de comandos peligrosos)? ---"
select SEG_SEL in "Sí" "No"; do
    [[ -n "$SEG_SEL" ]] && break
done
SEGURIDAD_ACTIVA="true"
[[ "$SEG_SEL" == "No" ]] && SEGURIDAD_ACTIVA="false"

echo ""
read -r -p "Nombre de usuario dueño del sistema [admin]: " USUARIO_DUENO
USUARIO_DUENO="${USUARIO_DUENO:-admin}"

# ---------------------------------------------------------------------------
# 2. Crear estructura de carpetas
# ---------------------------------------------------------------------------
echo ""
echo "📁 Creando estructura de carpetas..."
mkdir -p /Sistema /Aplicaciones /Usuarios /Temporal /Temporal/.papelera
mkdir -p "/home/${USUARIO_DUENO}/Escritorio/ReportesSeguridad"
mkdir -p "$CONFIG_DIR"

for letra in {d..z}; do
    mkdir -p "/mnt/${letra}"
done
for l1 in z; do
    for l2 in {a..z}; do
        mkdir -p "/mnt/${l1}${l2}"
    done
done

# ---------------------------------------------------------------------------
# 3. Copiar scripts a /usr/local/bin
# ---------------------------------------------------------------------------
echo "📜 Instalando scripts..."
for script in traducir.sh proteger.sh terminal.sh inicio.sh; do
    if [[ -f "${SCRIPT_DIR}/${script}" ]]; then
        cp "${SCRIPT_DIR}/${script}" "${BIN_DIR}/${script}"
        chmod 755 "${BIN_DIR}/${script}"
    fi
done

if [[ -f "${SCRIPT_DIR}/limpiar.sh" ]]; then
    cp "${SCRIPT_DIR}/limpiar.sh" "/Temporal/limpiar.sh"
    chmod 755 "/Temporal/limpiar.sh"
    ln -sf "/Temporal/limpiar.sh" "${BIN_DIR}/limpiar.sh"
fi

# ---------------------------------------------------------------------------
# 4. Generar archivo de configuración
# ---------------------------------------------------------------------------
echo "⚙️  Guardando configuración..."
cat > "$CONFIG_FILE" << EOF
# Configuración generada por instalador.sh - $(date)
VERSION_WIN="${VERSION_WIN}"
VERSION_LINUX="${VERSION_LINUX}"
TEMA="${TEMA,,}"
IDIOMA="${IDIOMA}"
TERMINAL_DEFECTO="${TERMINAL_DEFECTO}"
SEGURIDAD_ACTIVA="${SEGURIDAD_ACTIVA}"
USUARIO_DUENO="${USUARIO_DUENO}"
EOF
chmod 644 "$CONFIG_FILE"

# ---------------------------------------------------------------------------
# 5. Configurar limpieza diaria (cron)
# ---------------------------------------------------------------------------
echo "🧹 Configurando limpieza automática diaria..."
CRON_LINE="0 3 * * * root /Temporal/limpiar.sh >> /var/log/sistema-hibrido-limpieza.log 2>&1"
CRON_FILE="/etc/cron.d/sistema-hibrido-limpieza"
echo "$CRON_LINE" > "$CRON_FILE"
chmod 644 "$CRON_FILE"

# ---------------------------------------------------------------------------
# 6. Verificar Wine si se necesita compatibilidad Windows
# ---------------------------------------------------------------------------
if ! command -v wine >/dev/null 2>&1; then
    echo "⚠️  Wine no está instalado. Para compatibilidad completa con Windows,"
    echo "   instalalo luego con: sudo apt install wine wine64"
fi

echo ""
echo "============================================================"
echo "✅ Instalación completa."
echo "   Configuración guardada en: $CONFIG_FILE"
echo "   Terminal por defecto: $TERMINAL_DEFECTO"
echo "   Seguridad activa: $SEGURIDAD_ACTIVA"
echo ""
echo "   Para empezar a usar el sistema, ejecutá: inicio.sh"
echo "============================================================"
