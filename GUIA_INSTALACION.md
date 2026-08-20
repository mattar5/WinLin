# Guía de Instalación - Sistema Híbrido Windows + Linux

## Requisitos previos

| Requisito | Detalle |
|---|---|
| Base | Ubuntu 22.04 LTS o superior (también soporta Debian, Fedora, Arch, Mint) |
| Kernel | Linux 5.15+ |
| Permisos | Acceso root / sudo |
| Espacio libre | Mínimo 5 GB recomendado |
| Wine (opcional) | 8.0+ para compatibilidad completa con apps Windows |

## Paso 1: Preparar los archivos

Copiá los 6 scripts a una misma carpeta, por ejemplo `~/sistema-hibrido/`:

```
traducir.sh
proteger.sh
terminal.sh
limpiar.sh
instalador.sh
inicio.sh
```

Dales permisos de ejecución:

```bash
chmod +x ~/sistema-hibrido/*.sh
```

## Paso 2: Ejecutar el instalador

```bash
cd ~/sistema-hibrido
sudo bash instalador.sh
```

El instalador te va a preguntar, en orden:

1. **Versión de Windows** a soportar (7 / 10 / 11)
2. **Distribución Linux** base (Ubuntu por defecto, o Debian/Fedora/Arch/Mint)
3. **Tema visual** (Claro / Oscuro)
4. **Idioma** (Español / English)
5. **Terminal por defecto** (PowerShell / Bash / Híbrida)
6. **Activar seguridad** (Sí / No)
7. **Usuario dueño** del sistema (por defecto `admin`, recibe los reportes)

## Paso 3: Qué hace el instalador automáticamente

- Crea la estructura de carpetas: `/Sistema/`, `/Aplicaciones/`, `/Usuarios/`, `/Temporal/`
- Crea los puntos de montaje de discos virtuales: `/mnt/d/` a `/mnt/z/` y `/mnt/za/` a `/mnt/zz/`
- Copia los scripts a `/usr/local/bin/` (accesibles desde cualquier lugar)
- Guarda tu configuración en `/etc/sistema-hibrido/config.conf`
- Programa la limpieza automática diaria (cron a las 3:00 AM)
- Crea la carpeta de reportes: `/home/<usuario>/Escritorio/ReportesSeguridad/`

## Paso 4: Verificar la instalación

```bash
inicio.sh
```

Deberías ver la pantalla de estadísticas del sistema con uso de disco, archivos temporales y estado de seguridad.

## Paso 5 (opcional): Instalar Wine para compatibilidad Windows completa

Si el instalador avisó que Wine no está presente:

```bash
sudo dpkg --add-architecture i386
sudo apt update
sudo apt install wine wine64 winetricks
```

## Desinstalación

```bash
sudo rm -f /usr/local/bin/{traducir,proteger,terminal,inicio,limpiar}.sh
sudo rm -rf /etc/sistema-hibrido
sudo rm -f /etc/cron.d/sistema-hibrido-limpieza
```

> Nota: esto no borra `/Sistema/`, `/Aplicaciones/`, `/Usuarios/` ni `/Temporal/` por seguridad. Si querés borrarlos también, hacelo manualmente y con cuidado.

## Problemas comunes

| Problema | Solución |
|---|---|
| "Permission denied" al correr instalador.sh | Falta `sudo` |
| Terminal híbrida no traduce bien un comando | Revisar/agregar el comando en `traducir.sh` (es extensible) |
| proteger.sh pide contraseña siempre | Es esperado si el comando matchea un patrón peligroso; es la validación de seguridad funcionando |
| limpiar.sh no borra nada | Puede ser que todos los archivos tengan menos de 7 días (umbral por defecto) |
