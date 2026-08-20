# Diagrama de Estructura de Carpetas

```
/
├── Sistema/                      # Archivos internos del sistema híbrido
├── Aplicaciones/                 # Apps instaladas (Windows y Linux)
├── Usuarios/                     # Carpetas de usuarios (equivalente a C:\Usuarios)
├── Temporal/                     # Archivos temporales
│   └── .papelera/                # Archivos movidos por limpiar.sh (purga a los 30 días)
│
├── mnt/                          # Discos virtuales adicionales
│   ├── d/  e/  f/  ...  z/       # Unidades D: a Z:
│   └── za/ zb/ ...  zz/          # Unidades ZA: a ZZ: (discos físicos, red, USB)
│
├── etc/sistema-hibrido/
│   └── config.conf               # Configuración generada por el instalador
│
├── usr/local/bin/
│   ├── traducir.sh
│   ├── proteger.sh
│   ├── terminal.sh
│   └── inicio.sh
│
└── home/admin/Escritorio/ReportesSeguridad/
    └── <usuario>_<fecha>.log     # Reportes de comandos peligrosos
```

## Mapeo de unidades

| Unidad Windows | Ruta Linux |
|---|---|
| `C:\` | `/` |
| `D:\` | `/mnt/d/` |
| `E:\` | `/mnt/e/` |
| `...` | `...` |
| `Z:\` | `/mnt/z/` |
| `ZA:\` | `/mnt/za/` |
| `...` | `...` |
| `ZZ:\` | `/mnt/zz/` |

---

# Tabla de Referencia - Comandos Traducidos

## Comandos básicos de archivos

| Windows | Linux |
|---|---|
| `del` | `rm` |
| `copy` | `cp` |
| `move` | `mv` |
| `ren` | `mv` |
| `dir` | `ls` |
| `cls` | `clear` |
| `type` | `cat` |
| `find` | `grep` |
| `md` | `mkdir` |
| `rd` | `rmdir` |
| `attrib` | `chmod` |

## Comandos de sistema

| Windows | Linux |
|---|---|
| `shutdown /s /t 0` | `shutdown -h now` |
| `shutdown /r /t 0` | `reboot` |
| `shutdown /a` | `shutdown -c` |
| `tasklist` | `ps aux` |
| `taskkill` | `kill` |
| `ipconfig` | `ip addr` |
| `tracert` | `traceroute` |
| `net` | `ip` |
| `whoami` | `whoami` |
| `hostname` | `hostname` |

## Comandos bloqueados por seguridad (requieren confirmación)

### Linux
- `rm -rf /`
- `dd if=/dev/zero of=/dev/sdX`
- `mkfs.ext4 /dev/sdX`
- `chmod -R 777 /`
- Fork bomb: `:(){ :|:& };:`
- `kill -9 -1`
- `chown -R ... /`

### Windows
- `del /f /s C:\*`
- `format C: /Q`
- `diskpart`
- `shutdown /s /t 0` (sin confirmar)
- `reg delete`
- `cipher /w`

### Tuberías peligrosas
- `yes |`
- `echo Y | del/rm/format`
- Comandos destructivos encadenados con `&&`
