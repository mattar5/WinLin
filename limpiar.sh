#!/bin/bash
#
# limpiar.sh - Limpieza inteligente de /Temporal/
# Ubicación: /Temporal/limpiar.sh (y linkeado en /usr/local/bin/)
#
# Se ejecuta diariamente (vía cron/systemd timer). Prioriza borrar los
# archivos más antiguos. Si un archivo está siendo usado por algún proceso
# (lsof lo detecta), se saltea y se reintenta en la próxima corrida.
#
# Uso:
#   limpiar.sh              -> corre limpieza normal
#   limpiar.sh --dry-run    -> muestra qué borraría sin borrar nada
#   limpiar.sh --dias N     -> solo borra archivos con más de N días (default 7)

set -uo pipefail

DIR_TEMPORAL="/Temporal"
DIR_PAPELERA="/Temporal/.papelera"
DIR_REPORTES="/home/admin/Escritorio/ReportesSeguridad"
LOG_FILE="${DIR_REPORTES}/limpieza_$(date +%Y-%m-%d).log"
DIAS_ANTIGUEDAD=7
DRY_RUN=false

mkdir -p "$DIR_TEMPORAL" "$DIR_PAPELERA" "$DIR_REPORTES" 2>/dev/null || true

# ---------------------------------------------------------------------------
# 1. Parseo de argumentos
# ---------------------------------------------------------------------------
while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) DRY_RUN=true; shift ;;
        --dias) DIAS_ANTIGUEDAD="$2"; shift 2 ;;
        *) shift ;;
    esac
done

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" | tee -a "$LOG_FILE"
}

# ---------------------------------------------------------------------------
# 2. ¿El archivo está en uso por algún proceso?
# ---------------------------------------------------------------------------
archivo_en_uso() {
    local archivo="$1"
    if command -v lsof >/dev/null 2>&1; then
        lsof -- "$archivo" >/dev/null 2>&1
        return $?
    fi
    # Si no hay lsof, asumimos que no está en uso (fallback conservador)
    return 1
}

# ---------------------------------------------------------------------------
# 3. Listar candidatos ordenados por antigüedad (más viejo primero)
# ---------------------------------------------------------------------------
listar_candidatos() {
    find "$DIR_TEMPORAL" -maxdepth 3 -type f \
        -not -path "${DIR_PAPELERA}/*" \
        -mtime "+${DIAS_ANTIGUEDAD}" \
        -printf '%T@ %p\n' 2>/dev/null | sort -n | awk '{ $1=""; sub(/^ /,""); print }'
}

# ---------------------------------------------------------------------------
# 4. Proceso principal de limpieza
# ---------------------------------------------------------------------------
main() {
    log "=== Inicio de limpieza (umbral: ${DIAS_ANTIGUEDAD} días, dry-run: ${DRY_RUN}) ==="

    local total_borrados=0
    local total_saltados=0

    while IFS= read -r archivo; do
        [[ -z "$archivo" ]] && continue

        if archivo_en_uso "$archivo"; then
            log "SALTEADO (en uso): $archivo"
            total_saltados=$((total_saltados + 1))
            continue
        fi

        if $DRY_RUN; then
            log "SIMULADO (se borraría): $archivo"
        else
            local destino="${DIR_PAPELERA}/$(basename "$archivo").$(date +%s)"
            if mv "$archivo" "$destino" 2>/dev/null; then
                log "MOVIDO A PAPELERA: $archivo -> $destino"
                total_borrados=$((total_borrados + 1))
            else
                log "ERROR al mover: $archivo"
            fi
        fi
    done < <(listar_candidatos)

    # Purgar papelera de más de 30 días (definitivo)
    if ! $DRY_RUN; then
        find "$DIR_PAPELERA" -type f -mtime +30 -delete 2>/dev/null
    fi

    log "=== Fin de limpieza. Movidos: ${total_borrados} | Salteados por uso: ${total_saltados} ==="
}

main
