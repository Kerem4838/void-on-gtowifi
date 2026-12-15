# SM-T290 (gtowifi) first-boot hardware initialization for Void Linux runit
msg "Running gtowifi first-boot checks..."

if [ ! -f /usr/lib/firmware/wcnss.mdt ] || [ ! -f /usr/lib/firmware/adsp.mdt ]; then
    /usr/local/sbin/gtowifi-firstboot-firmware.sh || true
fi

if [ ! -f /var/lib/gtowifi-resized ] && [ -b /dev/mmcblk0p69 ]; then
    msg "Resizing root filesystem on /dev/mmcblk0p69..."
    resize2fs /dev/mmcblk0p69 >/dev/null 2>&1 && touch /var/lib/gtowifi-resized || true
fi
