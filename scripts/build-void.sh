#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
OUT_DIR="$ROOT_DIR/out"
ROOTFS="$BUILD_DIR/void-rootfs"
KBUILD_DIR="${KBUILD_DIR:-$BUILD_DIR/kernel-out}"
MOD_DIR="${MOD_DIR:-$BUILD_DIR/kernel-modules}"
FW_DIR="${FW_DIR:-$BUILD_DIR/firmware}"
RELEASE_COMPRESS="${RELEASE_COMPRESS:-0}"
FLAVOR="${FLAVOR:-xfce}" # xfce (default), kde, gnome, cli

LK2ND_URL="https://github.com/msm8916-mainline/lk2nd/releases/download/23.1/lk2nd-msm8952.img"
VOID_ROOTFS_URL="${VOID_ROOTFS_URL:-https://repo-default.voidlinux.org/live/current/void-aarch64-ROOTFS-20250202.tar.xz}"

BASE_PKGS="e2fsprogs parted iproute2 iputils curl wget nano htop sudo openssh NetworkManager wpa_supplicant wireless-regdb iw bluez dnsmasq chrony elogind dbus polkit zramen alsa-utils alsa-ucm-conf pipewire wireplumber alsa-pipewire libspa-bluetooth iio-sensor-proxy linux-firmware-qualcomm usbutils i2c-tools evtest fastfetch"

case "$FLAVOR" in
    xfce)
        EXTRA_PKGS="xorg-minimal xf86-input-libinput xrandr xinput mesa-dri mesa-demos glxinfo xfce4 xfce4-pulseaudio-plugin xfce4-power-manager lightdm lightdm-gtk3-greeter network-manager-applet onboard dejavu-fonts-ttf adwaita-icon-theme mousepad gvfs"
        DM_SV="lightdm"
        RAW_SIZE="2300M"
        SUFFIX="-xfce"
        ;;
    kde)
        EXTRA_PKGS="xorg-minimal xf86-input-libinput xrandr xinput mesa-dri mesa-demos glxinfo kde-plasma sddm konsole dolphin dejavu-fonts-ttf"
        DM_SV="sddm"
        RAW_SIZE="3800M"
        SUFFIX="-kde"
        ;;
    gnome)
        EXTRA_PKGS="xorg-minimal xf86-input-libinput xrandr xinput mesa-dri mesa-demos glxinfo gnome-core gdm dejavu-fonts-ttf"
        DM_SV="gdm"
        RAW_SIZE="3800M"
        SUFFIX="-gnome"
        ;;
    lxqt)
        EXTRA_PKGS="xorg-minimal xf86-input-libinput xrandr xinput mesa-dri mesa-demos glxinfo lxqt openbox qterminal pcmanfm-qt lightdm lightdm-gtk3-greeter network-manager-applet onboard dejavu-fonts-ttf adwaita-icon-theme gvfs"
        DM_SV="lightdm"
        RAW_SIZE="2300M"
        SUFFIX="-lxqt"
        ;;
    cli)
        EXTRA_PKGS=""
        DM_SV=""
        RAW_SIZE="1200M"
        SUFFIX="-cli"
        ;;
    *)
        echo "Unsupported FLAVOR: $FLAVOR (use: xfce, kde, gnome, cli)" >&2
        exit 1
        ;;
esac

[ -f "$KBUILD_DIR/arch/arm64/boot/Image" ] || { echo "Run scripts/build-kernel.sh first"; exit 1; }

mkdir -p "$OUT_DIR" "$BUILD_DIR"

if [ ! -f "$OUT_DIR/lk2nd-msm8952.img" ]; then
    echo "[*] Downloading lk2nd-msm8952.img..."
    curl -4 -fL "$LK2ND_URL" -o "$OUT_DIR/lk2nd-msm8952.img"
fi

VOID_TARBALL="$BUILD_DIR/$(basename "$VOID_ROOTFS_URL")"
if [ ! -f "$VOID_TARBALL" ]; then
    echo "[*] Downloading Void Linux aarch64 ROOTFS..."
    curl -4 -fL "$VOID_ROOTFS_URL" -o "$VOID_TARBALL"
fi

echo "[*] Extracting Void Linux aarch64 ROOTFS ($FLAVOR)..."
sudo rm -rf "$ROOTFS"
sudo mkdir -p "$ROOTFS"
sudo tar -xJf "$VOID_TARBALL" -C "$ROOTFS"

cleanup_mounts() {
    for m in dev/pts dev proc sys; do
        mountpoint -q "$ROOTFS/$m" 2>/dev/null && sudo umount -lf "$ROOTFS/$m" || true
    done
}
trap cleanup_mounts EXIT

sudo mount --bind /dev "$ROOTFS/dev"
sudo mount --bind /dev/pts "$ROOTFS/dev/pts"
sudo mount -t proc proc "$ROOTFS/proc"
sudo mount -t sysfs sysfs "$ROOTFS/sys"
sudo cp -L /etc/resolv.conf "$ROOTFS/etc/resolv.conf"

echo "[*] Updating XBPS and installing packages ($FLAVOR)..."
sudo chroot "$ROOTFS" /bin/sh -euxc "
export XBPS_ARCH=aarch64
xbps-install -Syu xbps
xbps-install -Syu
xbps-install -y $BASE_PKGS $EXTRA_PKGS
xbps-remove -Oy || true
rm -rf /var/cache/xbps/*
"

KVER="$(ls "$MOD_DIR/lib/modules/")"
echo "[*] Installing kernel modules ($KVER)..."
sudo mkdir -p "$ROOTFS/usr/lib/modules" "$ROOTFS/usr/lib/firmware"
sudo cp -a "$MOD_DIR/lib/modules/$KVER" "$ROOTFS/usr/lib/modules/"
sudo rm -rf "$ROOTFS/usr/lib/modules/$KVER/build" "$ROOTFS/usr/lib/modules/$KVER/source"
if [ -d "$FW_DIR" ] && [ -n "$(ls -A "$FW_DIR" 2>/dev/null)" ]; then
    echo "[*] Copying pre-extracted Qualcomm firmware..."
    sudo cp -a "$FW_DIR/"* "$ROOTFS/usr/lib/firmware/"
fi

echo "[*] Applying gtowifi Void Linux overlay..."
sudo cp -rP --no-preserve=ownership "$ROOT_DIR/overlay/"* "$ROOTFS/"
sudo chmod 755 "$ROOTFS/usr/local/sbin/gtowifi-usb-gadget.sh" \
               "$ROOTFS/usr/local/sbin/gtowifi-firstboot-firmware.sh" \
               "$ROOTFS/usr/local/bin/gtowifi-touch-sync" \
               "$ROOTFS/usr/local/bin/rotate-screen" \
               "$ROOTFS/usr/local/bin/gtowifi-vol" \
               "$ROOTFS/etc/sv/gtowifi-usb-gadget/run"

echo "[*] Configuring Void Linux users, hostname, locales, and runit services..."
VOID_HASH="$(openssl passwd -6 void)"
sudo chroot "$ROOTFS" /bin/sh -euxc "
echo 'sm-t290-void' > /etc/hostname
cat > /etc/hosts << 'EOF'
127.0.0.1 localhost
127.0.1.1 sm-t290-void
::1       localhost ip6-localhost ip6-loopback
EOF

sed -i 's/^#en_US.UTF-8/en_US.UTF-8/' /etc/default/libc-locales
xbps-reconfigure -f glibc-locales

usermod -p '$VOID_HASH' root
if ! id -u void >/dev/null 2>&1; then
    useradd -m -s /bin/bash -G wheel,audio,video,input,plugdev,bluetooth,network void
fi
usermod -p '$VOID_HASH' void
grep -q 'sshd_config.d' /etc/ssh/sshd_config || echo 'Include /etc/ssh/sshd_config.d/*.conf' >> /etc/ssh/sshd_config
if [ -f /etc/elogind/logind.conf ]; then
    sed -i 's/^#*HandlePowerKey=.*/HandlePowerKey=suspend/; s/^#*HandlePowerKeyLongPress=.*/HandlePowerKeyLongPress=poweroff/' /etc/elogind/logind.conf
    grep -q '^HandlePowerKey=' /etc/elogind/logind.conf || echo 'HandlePowerKey=suspend' >> /etc/elogind/logind.conf
    grep -q '^HandlePowerKeyLongPress=' /etc/elogind/logind.conf || echo 'HandlePowerKeyLongPress=poweroff' >> /etc/elogind/logind.conf
fi
if [ -f /etc/elogind/sleep.conf ]; then
    sed -i 's/^#*SuspendState=.*/SuspendState=freeze/; s/^#*MemorySleepMode=.*/MemorySleepMode=s2idle/' /etc/elogind/sleep.conf
    grep -q '^SuspendState=' /etc/elogind/sleep.conf || echo 'SuspendState=freeze' >> /etc/elogind/sleep.conf
    grep -q '^MemorySleepMode=' /etc/elogind/sleep.conf || echo 'MemorySleepMode=s2idle' >> /etc/elogind/sleep.conf
fi
echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/90-wheel-nopasswd
chmod 440 /etc/sudoers.d/90-wheel-nopasswd
chown -R void:void /home/void

# PipeWire & WirePlumber XDG autostart for XFCE (runit has no systemd --user)
mkdir -p /etc/xdg/autostart
for f in pipewire.desktop pipewire-pulse.desktop wireplumber.desktop; do
    [ -f /usr/share/applications/\$f ] && ln -sf /usr/share/applications/\$f /etc/xdg/autostart/\$f
done

# Enable runit services
mkdir -p /etc/runit/runsvdir/default
for sv in dbus elogind polkitd NetworkManager bluetoothd chronyd sshd zramen iio-sensor-proxy gtowifi-usb-gadget; do
    [ -d /etc/sv/\$sv ] && ln -sf /etc/sv/\$sv /etc/runit/runsvdir/default/\$sv
done
if [ -n '$DM_SV' ] && [ -d /etc/sv/$DM_SV ]; then
    ln -sf /etc/sv/$DM_SV /etc/runit/runsvdir/default/$DM_SV
fi
if [ '$FLAVOR' = 'kde' ]; then
    mkdir -p /etc/sddm.conf.d
    cat > /etc/sddm.conf.d/autologin.conf << 'EOF'
[Autologin]
User=void
Session=plasma
EOF
elif [ '$FLAVOR' = 'gnome' ]; then
    mkdir -p /etc/gdm /etc/profile.d
    cat > /etc/gdm/custom.conf << 'EOF'
[daemon]
AutomaticLoginEnable=True
AutomaticLogin=void
EOF
    cat > /etc/profile.d/99-gtowifi-gnome.sh << 'EOF'
export FD_MESA_DEBUG=noubwc
export GSK_RENDERER=cairo
export MUTTER_DEBUG_DISABLE_DIRECT_SCANOUT=1
EOF
elif [ '$FLAVOR' = 'lxqt' ]; then
    sed -i 's/^autologin-session=.*/autologin-session=lxqt/; s/^user-session=.*/user-session=lxqt/' /etc/lightdm/lightdm.conf
fi
# Remove dhcpcd if present so NetworkManager owns wlan0 cleanly
rm -f /etc/runit/runsvdir/default/dhcpcd

depmod -a $KVER
xbps-reconfigure -fa
"

cleanup_mounts
sudo ln -sf /run/NetworkManager/resolv.conf "$ROOTFS/etc/resolv.conf"

echo "[*] Building sparse /boot (ext2 cache image for lk2nd extlinux)..."
BOOT_TREE="$BUILD_DIR/boot-tree"
rm -rf "$BOOT_TREE"
mkdir -p "$BOOT_TREE/extlinux" "$BOOT_TREE/dtbs"
cp "$KBUILD_DIR/arch/arm64/boot/Image" "$BOOT_TREE/Image"
cp "$KBUILD_DIR/arch/arm64/boot/dts/qcom/sdm429-samsung-gtowifi.dtb" "$BOOT_TREE/dtbs/sdm429-samsung-gtowifi.dtb"
cat > "$BOOT_TREE/extlinux/extlinux.conf" << 'EOF'
TIMEOUT 10
DEFAULT void

LABEL void
    MENU LABEL Void Linux (aarch64) Mainline Linux 7.2.8-gtowifi
    LINUX /Image
    FDT /dtbs/sdm429-samsung-gtowifi.dtb
    APPEND root=/dev/mmcblk0p69 rootfstype=ext4 rw rootwait console=tty0 loglevel=4 clk_ignore_unused pd_ignore_unused
EOF

ROOTFS_SIMG="$OUT_DIR/void-rootfs${SUFFIX}.simg"
ODIN_TAR="$OUT_DIR/gtowifi-void${SUFFIX}-odin.tar"

rm -f "$OUT_DIR/void-boot-cache.img" "$ROOTFS_SIMG" "$ODIN_TAR"
RAW_BOOT="$BUILD_DIR/void-boot-cache.raw"
rm -f "$RAW_BOOT"
truncate -s 128M "$RAW_BOOT"
/usr/sbin/mkfs.ext2 -q -L void-boot -d "$BOOT_TREE" "$RAW_BOOT"
img2simg "$RAW_BOOT" "$OUT_DIR/void-boot-cache.img"
rm -f "$RAW_BOOT"

echo "[*] Building sparse ext4 rootfs image ($FLAVOR, $RAW_SIZE)..."
RAW_IMG="$BUILD_DIR/void-rootfs.raw"
rm -f "$RAW_IMG"
truncate -s "$RAW_SIZE" "$RAW_IMG"
sudo /usr/sbin/mkfs.ext4 -q -L void-root -O ^metadata_csum_seed -d "$ROOTFS" "$RAW_IMG"
img2simg "$RAW_IMG" "$ROOTFS_SIMG"
rm -f "$RAW_IMG"

echo "[*] Creating Odin-compatible tar archive (boot.img + cache.img + userdata.img)..."
ODIN_STAGE="$BUILD_DIR/odin-stage"
rm -rf "$ODIN_STAGE"
mkdir -p "$ODIN_STAGE"
ln -f "$OUT_DIR/lk2nd-msm8952.img" "$ODIN_STAGE/boot.img"
ln -f "$OUT_DIR/void-boot-cache.img" "$ODIN_STAGE/cache.img"
ln -f "$ROOTFS_SIMG" "$ODIN_STAGE/userdata.img"
tar -cf "$ODIN_TAR" -C "$ODIN_STAGE" boot.img cache.img userdata.img
rm -rf "$ODIN_STAGE"

if [ "$RELEASE_COMPRESS" = "1" ]; then
    echo "[*] Compressing release artifacts with xz -T0..."
    xz -T0 -k -f "$OUT_DIR/void-boot-cache.img"
    xz -T0 -k -f "$ROOTFS_SIMG"
    xz -T0 -k -f "$ODIN_TAR"
    (
        cd "$OUT_DIR"
        sha256sum lk2nd-msm8952.img \
                  void-boot-cache.img.xz \
                  "$(basename "$ROOTFS_SIMG").xz" \
                  "$(basename "$ODIN_TAR").xz" > "SHA256SUMS${SUFFIX}.txt"
    )
fi

ls -lh "$OUT_DIR"
