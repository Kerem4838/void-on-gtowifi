#!/bin/sh
# Configure USB CDC-ECM Ethernet gadget (172.16.42.1/24) on SM-T290 (gtowifi)
set -e

modprobe libcomposite 2>/dev/null || true
mountpoint -q /sys/kernel/config || mount -t configfs none /sys/kernel/config

G=/sys/kernel/config/usb_gadget/gtowifi
if [ ! -d "$G" ]; then
    mkdir -p "$G"
    echo 0x1d6b > "$G/idVendor"
    echo 0x0104 > "$G/idProduct"
    echo 0x0100 > "$G/bcdDevice"
    echo 0x0200 > "$G/bcdUSB"

    mkdir -p "$G/strings/0x409"
    echo "gtowifi-void" > "$G/strings/0x409/serialnumber"
    echo "Samsung" > "$G/strings/0x409/manufacturer"
    echo "SM-T290 Void Linux USB Ethernet" > "$G/strings/0x409/product"

    mkdir -p "$G/configs/c.1/strings/0x409"
    echo "CDC ECM Ethernet" > "$G/configs/c.1/strings/0x409/configuration"
    echo 250 > "$G/configs/c.1/MaxPower"

    mkdir -p "$G/functions/ecm.usb0"
    echo "02:11:22:33:44:55" > "$G/functions/ecm.usb0/host_addr"
    echo "02:11:22:33:44:56" > "$G/functions/ecm.usb0/dev_addr"
    ln -sf "$G/functions/ecm.usb0" "$G/configs/c.1/"
fi

if [ -z "$(cat "$G/UDC" 2>/dev/null || true)" ]; then
    for _ in $(seq 1 30); do
        UDC="$(ls /sys/class/udc 2>/dev/null | head -n1)"
        if [ -n "$UDC" ]; then
            echo "$UDC" > "$G/UDC"
            break
        fi
        sleep 0.5
    done
fi

for _ in 1 2 3 4 5 6 7 8 9 10; do
    ip link show usb0 >/dev/null 2>&1 && break
    sleep 0.5
done

ip addr flush dev usb0 2>/dev/null || true
ip addr add 172.16.42.1/24 dev usb0 2>/dev/null || true
ip link set usb0 up
