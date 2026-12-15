# Void Linux (aarch64, `runit`) + Mainline Linux on Samsung Galaxy Tab A 8.0 (2019) — SM-T290 (`gtowifi`)

> **Türkçe rehber için:** [docs/README.tr.md](docs/README.tr.md)
>
> **Disclaimer:** Unlocking the bootloader and flashing custom bootloaders (`lk2nd`), kernels, or system images carries inherent risk — including permanent data loss, soft/hard bricks, or voided warranty. **Proceed entirely at your own risk.** The authors and contributors are not responsible for any damage to your device.

Pure **Void Linux (aarch64, `glibc`)** powered by **`runit`** (zero `systemd`, ultra-fast parallel boot) running on **Mainline Linux 7.2.8** via `lk2nd` + `extlinux.conf` on the **Samsung Galaxy Tab A 8.0 (2019) Wi-Fi** (`SM-T290`, codename `gtowifi`, Qualcomm Snapdragon 429 / `SDM429`).

Includes all hardware fixes ported from [debian-on-gtowifi](https://github.com/Kerem4838/debian-on-gtowifi) to native `runit` + `elogind`:
- Custom `jd9367_wxga_video_txd` mainline DRM panel driver + Adreno 504 Freedreno (`FD505`) 3D acceleration
- Automatic first-boot Qualcomm firmware extraction from local eMMC (`apnhlos`, `modem`, `persist`) — no proprietary blobs redistributed
- Automatic `userdata` rootfs resize on first boot + `zramen` ZRAM
- Built-in USB CDC-ECM Ethernet (`172.16.42.1/24`) + `dnsmasq` DHCP + `sshd` (`runit` service)
- Stereo speakers (QDSP6 ADSP + `aw87319` + ALSA UCM2 + PipeWire/WirePlumber) + physical volume keys
- Deep suspend `s2idle` (`RPM vmin`) via `elogind` (short Power press = suspend)
- Available flavors: **LXQt (`lxqt`)**, **KDE Plasma (`kde`)**, **GNOME (`gnome`)**, **XFCE 4 (`xfce`)**, and **CLI (`cli`)**

## Screenshots

| LXQt Desktop (1280×800 Landscape) | `fastfetch` & Freedreno OpenGL 3.1 |
| :---: | :---: |
| ![LXQt Desktop on SM-T290](docs/images/lxqt-desktop.png) | ![fastfetch and OpenGL on SM-T290](docs/images/fastfetch.png) |
| **GNOME (Wayland, 1280×800)** | **GNOME `fastfetch` & Freedreno GPU** |
| ![GNOME Desktop on SM-T290](docs/images/gnome-desktop.png) | ![GNOME fastfetch on SM-T290](docs/images/gnome-fastfetch.png) |

## Quick Install (Prebuilt Release)

Download your chosen flavor from [**GitHub Releases**](https://github.com/Kerem4838/void-on-gtowifi/releases/latest):

- **Windows (Odin3 — Single File in Download Mode):**
  Extract `gtowifi-void-<flavor>-odin.tar.xz` (`lxqt`, `kde`, `gnome`, `xfce`, or `cli`) → load `.tar` in Odin3's **AP** slot → **Start**.
- **Linux (Heimdall + `lk2nd` Fastboot):**
  ```bash
  xz -dk void-boot-cache.img.xz void-rootfs-kde.simg.xz
  sudo heimdall flash --BOOT lk2nd-msm8952.img --CACHE void-boot-cache.img
  # Hold Vol- while rebooting to enter lk2nd fastboot, then:
  fastboot flash userdata void-rootfs-kde.simg
  fastboot reboot
  ```
- **From `lk2nd` Fastboot (if `lk2nd` is already installed):**
  ```bash
  xz -dk void-boot-cache.img.xz void-rootfs-kde.simg.xz
  fastboot flash cache void-boot-cache.img
  fastboot flash userdata void-rootfs-kde.simg
  fastboot reboot
  ```

## Default Credentials & SSH
- **Users:** `void` (sudo/wheel) and `root`
- **Default password:** `void`
- **USB Ethernet SSH:** Plug into PC via USB and run `ssh void@172.16.42.1`

## Build from Source
```bash
./scripts/build-kernel.sh
FLAVOR=lxqt ./scripts/build-void.sh  # or FLAVOR=kde / FLAVOR=gnome / FLAVOR=xfce / FLAVOR=cli
```

## Credits & Acknowledgments
- **Kerem ([`Kerem4838`](https://github.com/Kerem4838))** — Maintainer, hardware testing on SM-T290, `jd9367_wxga_video_txd` panel driver integration, native `runit` / `elogind` port, userspace/hardware fixes, and automated release builds
- **Yaron Shahrabani ([`yarons`](https://github.com/yarons))** — [`linux_msm89x7`](https://github.com/yarons/linux_msm89x7) (`gtowifi/android-7.2.8-r21`) mainline kernel base, `sdm429-samsung-gtowifi.dts`, MDP5, and `s2idle` / `RPM vmin` fixes
- **[`msm8916-mainline`](https://github.com/msm8916-mainline) & [`msm89x7-mainline`](https://github.com/msm89x7-mainline)** — [`lk2nd`](https://github.com/msm8916-mainline/lk2nd) secondary bootloader and Qualcomm MSM89x7 / SDM429 mainline SoC bring-up
- **postmarketOS Community** — [Samsung Galaxy Tab A 8.0 2019 (`samsung-gtowifi`) wiki](https://wiki.postmarketos.org/wiki/Samsung_Galaxy_Tab_A_8.0_2019_(samsung-gtowifi)) and mainline mobile Linux reference
- **Mesa / Freedreno Developers** — Open-source Adreno 504 (`FD505`) OpenGL 3.1 / OpenGL ES 3.1 GPU driver
- **Void Linux Project & `runit`** — Void Linux `aarch64` (`glibc`), `xbps`, `runit`, and `elogind` ecosystem
- **Heimdall ([Henrik Grimler](https://github.com/Grimler91/Heimdall) / Benjamin Dobell)** — Open-source Samsung Download Mode flashing tool
