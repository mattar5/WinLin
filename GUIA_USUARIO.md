# Guía de Usuario - Sistema Híbrido Windows + Linux

## 1. Iniciar el sistema

Al abrir sesión (o manualmente):

```bash
inicio.sh
```

Te muestra uso de disco, cantidad de temporales, reportes de seguridad del día y tu configuración actual.

## 2. Usar la terminal híbrida

```bash
terminal.sh
```

Dentro de la terminal podés escribir comandos en sintaxis **Windows o Linux indistintamente**:

```
híbrida> dir C:\Usuarios
híbrida> ls /Usuarios
híbrida> del archivo.txt
híbrida> rm archivo.txt
```

Todos se traducen y ejecutan igual.

### Cambiar de modo dentro de la terminal

```
híbrida> modo:bash        # pasa a bash puro
híbrida> modo:ps          # pasa a PowerShell (si está instalado)
híbrida> modo:hibrida     # vuelve al modo híbrido
```

### Forzar un modo al arrancar

```bash
terminal.sh --bash
terminal.sh --powershell
terminal.sh --hibrida
```

## 3. Ejemplos de traducción de comandos

| Comando Windows | Se traduce a |
|---|---|
| `dir` | `ls` |
| `del archivo.txt` | `rm archivo.txt` |
| `copy a.txt b.txt` | `cp a.txt b.txt` |
| `move a.txt carpeta\` | `mv a.txt carpeta/` |
| `cls` | `clear` |
| `type archivo.txt` | `cat archivo.txt` |
| `find "texto"` | `grep "texto"` |
| `shutdown /s /t 0` | `shutdown -h now` |
| `shutdown /r /t 0` | `reboot` |
| `C:\Usuarios\Juan` | `/Usuarios/Juan` |
| `D:\Datos` | `/mnt/d/Datos` |
| `ZB:\Backup` | `/mnt/zb/Backup` |

## 4. Comandos peligrosos: qué pasa si los escribís

Si escribís algo como:

```
híbrida> rm -rf /
```

El sistema va a:

1. Mostrarte una advertencia clara.
2. Pedirte tu contraseña de usuario para confirmar.
3. Si confirmás: se ejecuta y queda registrado en un reporte.
4. Si cancelás o no ingresás la contraseña: se bloquea y también queda registrado.

Los reportes se guardan en:

```
/home/admin/Escritorio/ReportesSeguridad/<usuario>_<fecha>.log
```

## 5. Limpieza de archivos temporales

Se ejecuta sola todos los días a las 3:00 AM. También la podés correr manualmente:

```bash
limpiar.sh                # limpieza normal (archivos +7 días)
limpiar.sh --dry-run       # simula sin borrar nada
limpiar.sh --dias 3        # borra archivos con más de 3 días
```

Si un archivo está siendo usado por algún programa, la limpieza lo salta automáticamente y prioriza los archivos más antiguos que sí estén libres.

Los archivos no se borran directamente: se mueven a `/Temporal/.papelera/` y de ahí se eliminan definitivamente a los 30 días.

## 6. Discos virtuales

| Unidad Windows | Ruta Linux equivalente |
|---|---|
| `C:\` | `/` (raíz del sistema) |
| `D:\` ... `Z:\` | `/mnt/d/` ... `/mnt/z/` |
| `ZA:\` ... `ZZ:\` | `/mnt/za/` ... `/mnt/zz/` |

Estas unidades sirven para discos físicos adicionales, unidades de red o USB.

## 7. Ver o cambiar tu configuración

```bash
cat /etc/sistema-hibrido/config.conf
```

Para cambiar algo (tema, idioma, terminal por defecto, etc.), editá el archivo con permisos de administrador:

```bash
sudo nano /etc/sistema-hibrido/config.conf
```

## 8. Agregar nuevos comandos al traductor

`traducir.sh` es extensible. Para sumar un comando nuevo, editá el array `COMANDOS` dentro del script y agregá una línea con el formato:

```bash
["comando_windows"]="comando_linux"
```
