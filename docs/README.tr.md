# Samsung Galaxy Tab A 8.0 (2019) SM-T290 (`gtowifi`) — Void Linux (`runit`) Rehberi

> **Sorumluluk Reddi:** Bootloader kilidini açmak ve cihaza özel bootloader (`lk2nd`), çekirdek veya sistem imajları flashlamak veri kaybı, brick veya garanti dışı kalması gibi riskler içerir. **Tüm işlemlerin sorumluluğu tamamen kullanıcıya aittir.**

Bu proje, **Samsung Galaxy Tab A 8.0 (2019) Wi-Fi (`SM-T290` / `gtowifi`)** tabletine `systemd` yerine çok daha hızlı ve hafif **`runit`** init sistemi kullanan saf **Void Linux (`aarch64`, `glibc`) + Mainline Linux 7.2.8** kurulumunu içerir.

## Varyantlar
- **KDE Plasma (`kde`)** — `sddm` + Plasma + Konsole + Dolphin
- **GNOME (`gnome`)** — `gdm` + GNOME Core (`FD_MESA_DEBUG=noubwc` + `GSK_RENDERER=cairo` ile Adreno 504 uyumlu)
- **XFCE (`xfce`)** — `lightdm` + XFCE 4 + 4 yönlü dokunmatik senkronizasyonu
- **CLI (`cli`)** — Masaüstüsüz ultra hafif `runit` + SSH / USB Ethernet

## Hızlı Kurulum
[**GitHub Releases**](https://github.com/Kerem4838/void-on-gtowifi/releases/latest) sayfasından istediğiniz varyantı indirin:
- **Windows (Odin3):** `gtowifi-void-<varyant>-odin.tar.xz` dosyasını çıkarıp Odin3 **AP** slotundan flashlayın.
- **Linux (Heimdall + `lk2nd` Fastboot):**
  ```bash
  xz -dk void-boot-cache.img.xz void-rootfs-kde.simg.xz
  sudo heimdall flash --BOOT lk2nd-msm8952.img --CACHE void-boot-cache.img
  # Yeniden başlarken Ses Kısma'ya basılı tutup lk2nd fastboot'a girin:
  fastboot flash userdata void-rootfs-kde.simg
  fastboot reboot
  ```
- **USB Ethernet SSH:** `ssh void@172.16.42.1` (varsayılan şifre `void` ve `root` için: `void`).
