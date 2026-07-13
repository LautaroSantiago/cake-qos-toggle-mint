#!/bin/bash
IFACE="wlxe0d362fc7e7e"

if tc qdisc show dev "$IFACE" 2>/dev/null | grep -q "cake"; then
    STATE_BEFORE="ON"
else
    STATE_BEFORE="OFF"
fi

sudo /usr/local/bin/cake-toggle-priv.sh

if [ "$STATE_BEFORE" = "ON" ]; then
    notify-send -i network-wireless-disconnected "QoS Cake" "Desactivado ❌" -t 3000
else
    notify-send -i network-wireless "QoS Cake" "Activado ✅ (105↓ / 40↑ Mbit/s)" -t 3000
fi
