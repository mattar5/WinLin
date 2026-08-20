# Sistema de Seguridad - Sistema Híbrido

## Filosofía

El sistema de seguridad está diseñado para:

1. **Detectar** comandos peligrosos (antes de que se ejecuten).
2. **Advertir** al usuario antes de ejecutarlos.
3. **Pedir confirmación** con la contraseña del usuario (una sola vez).
4. **Registrar** los intentos fallidos (sin guardar contraseñas ni historial).
5. **Notificar** al dueño del sistema si está conectado.

## Comandos peligrosos detectados

### Linux
- `rm -rf /`
- `dd if=/dev/zero of=/dev/sdX`
- `mkfs.ext4 /dev/sdX`
- `chmod -R 777 /`
- `:(){ :|:& };:` (fork bomb)
- `kill -9 -1`
- `chown -R ... /`

### Windows
- `del /f /s C:\*`
- `format C: /Q`
- `diskpart`
- `shutdown /s /t 0`
- `reg delete`
- `cipher /w`

### Tuberías peligrosas
- `yes |`
- `echo Y | del/rm/format/diskpart`
- Comandos destructivos encadenados con `&&`

## ¿Qué pasa si un comando es peligroso?

1. El comando se traduce primero (si viene en sintaxis Windows) para
   que la detección funcione sin importar el idioma del comando.
2. El sistema muestra una advertencia clara.
3. Pide la contraseña del usuario (**una sola vez**, sin reintentos).
4. Si la contraseña es correcta → el comando se ejecuta.
5. Si la contraseña es incorrecta → se genera un log en
   `/home/admin/Escritorio/log` y **el comando se bloquea**.
6. Si el dueño (usuario `admin`) tiene sesión abierta en ese momento,
   recibe una notificación con `write` avisando qué usuario intentó
   qué comando.

> ⚠️ **Importante**: No hay reintentos. Si falla la contraseña, el
> comando se bloquea inmediatamente y queda registrado.

## ¿Qué información se guarda?

- Usuario que intentó el comando.
- Comando que intentó ejecutar.
- Fecha y hora del intento.

**NO se guarda:**
- La contraseña (correcta ni incorrecta).
- Historial de la sesión.
- Ningún puntaje de "qué tan cerca" estuvo la contraseña de la real.
- Archivos o datos del usuario.

Esto es una decisión de diseño deliberada: guardar contraseñas o
pistas sobre ellas en un archivo de log es un riesgo de seguridad
evitable, incluso si el archivo tiene permisos restrictivos.

## ¿Cómo se protege el sistema?

- **Detección por patrones**: el comando (y su traducción) se compara
  contra una lista de patrones peligrosos antes de ejecutarse.
- **Confirmación obligatoria**: ningún comando peligroso corre sin que
  el usuario confirme con su propia contraseña del sistema.
- **Logs centralizados**: todos los intentos bloqueados se guardan en
  un único archivo plano (`/home/admin/Escritorio/log`), sin carpetas
  ni archivos separados por usuario.

## ¿Qué NO hace el sistema? (para evitar falsas expectativas)

- **No usa `chattr +i`** en las carpetas del sistema — esa protección
  no está implementada en ningún script.
- **No permite múltiples intentos de contraseña** — es un único
  intento y se bloquea.
- **No guarda historial de sesión** ni contraseñas de ningún tipo.

## ¿Cómo desactivar la seguridad?

Editá `/etc/sistema-hibrido/config.conf` y cambiá:

```
SEGURIDAD_ACTIVA="false"
```

> ⚠️ **Advertencia**: Desactivar la seguridad expone el sistema a
> comandos peligrosos sin ningún tipo de confirmación previa.
