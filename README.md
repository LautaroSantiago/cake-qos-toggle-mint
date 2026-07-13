# 🎂 Cake QoS Toggle — Linux Mint MATE

Script liviano para activar/desactivar **Smart Queue Management (SQM)** con `cake` en un adaptador WiFi, mediante un atajo de teclado. Soluciona el *bufferbloat* (esos picos de ping que aparecen cuando hay una descarga pesada corriendo) sin necesidad de un router con OpenWrt.

## ¿Qué problema resuelve?

Cuando bajás algo pesado (una descarga, un backup, un juego actualizando), el ping de todo lo demás —videollamadas, juegos online, navegación— se puede disparar de 6ms a 200-300ms. Esto se llama **bufferbloat**: la cola de paquetes se llena y todo espera turno. `cake` reordena esa cola de forma inteligente, priorizando paquetes chicos (como un ping) sobre transferencias grandes.

## Requisitos

- Linux Mint (o cualquier distro con MATE/GNOME) con kernel ≥ 4.19
- Paquete `iproute2` con soporte para `sch_cake` (viene en la mayoría de las distros modernas)
- Adaptador WiFi (o cualquier interfaz de red)
- `notify-send` para las notificaciones visuales (viene preinstalado en MATE)

Verificá que tu kernel soporte `cake`:
```bash
sudo modprobe sch_cake
lsmod | grep cake
```
Si aparece `sch_cake` en la lista, estás listo.

## Instalación

1. Cloná el repo:
```bash
   git clone https://github.com/LautaroSantiago/cake-qos-toggle-mint.git
   cd cake-qos-toggle-mint
```

2. **Editá `cake-toggle-priv.sh`** y ajustá estas dos variables a tu caso:
```bash
   IFACE="wlxXXXXXXXXXXXX"   # tu interfaz de red (mirá con: ip a)
```
   También podés ajustar los valores de ancho de banda según tu plan de internet (recomendado: ~85% de tu velocidad medida con `speedtest-cli --simple`):
```bash
   tc qdisc add dev "$IFB" root cake bandwidth 105mbit besteffort   # bajada
   tc qdisc replace dev "$IFACE" root cake bandwidth 40mbit besteffort  # subida
```

3. Instalá el script privilegiado:
```bash
   sudo cp cake-toggle-priv.sh /usr/local/bin/
   sudo chmod 750 /usr/local/bin/cake-toggle-priv.sh
   sudo chown root:root /usr/local/bin/cake-toggle-priv.sh
```

4. Dale permiso de sudo sin contraseña *solo a ese script* (no a `tc`/`ip` en general):
```bash
   echo "$USER ALL=(ALL) NOPASSWD: /usr/local/bin/cake-toggle-priv.sh" | sudo tee /etc/sudoers.d/cake-toggle
   sudo chmod 440 /etc/sudoers.d/cake-toggle
   sudo visudo -c   # valida que no haya errores de sintaxis
```

5. Instalá el script de usuario:
```bash
   mkdir -p ~/.local/bin
   cp cake-toggle.sh ~/.local/bin/
   chmod +x ~/.local/bin/cake-toggle.sh
```

6. Asigná un atajo de teclado:
   - **Preferencias del Sistema → Teclado → Atajos de teclado → Accesos directos personalizados**
   - Comando: `/home/TU_USUARIO/.local/bin/cake-toggle.sh` (ruta completa, sin `~`)
   - Asignále la combinación que quieras

## Uso

Apretá tu atajo. Vas a ver una notificación:
- ✅ **Activado** — cake está limitando y priorizando el tráfico
- ❌ **Desactivado** — volviste a la cola por defecto del sistema

Para verificar el estado manualmente:
```bash
tc qdisc show dev TU_INTERFAZ
```
Si aparece `cake` en la salida, está activo.

## Cómo funciona (por dentro)

Linux no permite controlar directamente el tráfico *entrante* (solo el saliente). El script crea una interfaz virtual (`ifb0`) que "espeja" el tráfico entrante, permitiendo aplicarle `cake` también a la bajada, no solo a la subida. Es la misma técnica que usan los routers con OpenWrt/SQM.

## Desinstalar

```bash
sudo rm /usr/local/bin/cake-toggle-priv.sh
sudo rm /etc/sudoers.d/cake-toggle
rm ~/.local/bin/cake-toggle.sh
```
Y borrá el atajo de teclado desde Preferencias del Sistema.

## Notas

- El límite de ancho de banda es un techo *intencional*, levemente menor a tu velocidad máxima — es el trade-off estándar de cualquier sistema anti-bufferbloat.
- Si tu WiFi tiene señal débil, vas a seguir viendo algún pico ocasional: eso es a nivel de radio (capa física) y ningún software de cola puede corregirlo — solo mejora la congestión de tráfico, no la calidad de señal.
- Se pierde al reiniciar la PC (por diseño). Si querés que arranque activado siempre, se puede armar como servicio `systemd` (no incluido en esta versión).

## Autor

**Lautaro Subeldia** — [github.com/LautaroSantiago](https://github.com/LautaroSantiago)

## Licencia

MIT — ver [LICENSE](LICENSE)
