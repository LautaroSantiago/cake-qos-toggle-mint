#!/bin/bash
IFACE="wlxe0d362fc7e7e"
IFB="ifb0"

if tc qdisc show dev "$IFACE" 2>/dev/null | grep -q "cake"; then
    tc qdisc del dev "$IFACE" root 2>/dev/null
    tc qdisc del dev "$IFACE" ingress 2>/dev/null
    ip link set dev "$IFB" down 2>/dev/null
    rmmod ifb 2>/dev/null
else
    modprobe ifb numifbs=1 2>/dev/null
    ip link set dev "$IFB" up
    tc qdisc add dev "$IFACE" handle ffff: ingress
    tc filter add dev "$IFACE" parent ffff: protocol all u32 match u32 0 0 action mirred egress redirect dev "$IFB"
    tc qdisc add dev "$IFB" root cake bandwidth 105mbit besteffort
    tc qdisc replace dev "$IFACE" root cake bandwidth 40mbit besteffort
fi
