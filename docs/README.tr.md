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

## Teşekkürler (Credits)
- **Kerem ([`Kerem4838`](https://github.com/Kerem4838))** — Proje geliştiricisi, SM-T290 gerçek cihaz testleri, `jd9367_wxga_video_txd` panel sürücü entegrasyonu, `runit` / `elogind` portu, donanım düzeltmeleri ve otomatik release derlemeleri
- **Yaron Shahrabani ([`yarons`](https://github.com/yarons))** — [`linux_msm89x7`](https://github.com/yarons/linux_msm89x7) (`gtowifi/android-7.2.8-r21`) mainline çekirdek tabanı, `sdm429-samsung-gtowifi.dts`, MDP5 ve `s2idle` / `RPM vmin` düzeltmeleri
- **[`msm8916-mainline`](https://github.com/msm8916-mainline) & [`msm89x7-mainline`](https://github.com/msm89x7-mainline)** — [`lk2nd`](https://github.com/msm8916-mainline/lk2nd) ikincil önyükleyici ve Qualcomm MSM89x7 / SDM429 mainline desteği
- **postmarketOS Topluluğu** — [Samsung Galaxy Tab A 8.0 2019 (`samsung-gtowifi`) wiki](https://wiki.postmarketos.org/wiki/Samsung_Galaxy_Tab_A_8.0_2019_(samsung-gtowifi)) ve mainline mobil Linux referansı
- **Mesa / Freedreno Geliştiricileri** — Açık kaynak Adreno 504 (`FD505`) OpenGL 3.1 / OpenGL ES 3.1 GPU sürücüsü
- **Void Linux Projesi & `runit`** — Void Linux `aarch64` (`glibc`), `xbps`, `runit` ve `elogind` ekosistemi
- **Heimdall ([Henrik Grimler](https://github.com/Grimler91/Heimdall) / Benjamin Dobell)** — Açık kaynak Samsung Download Mode flashlama aracı
