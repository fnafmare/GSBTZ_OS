# GSBTZ OS 1.0 — заметки к релизу

**Дата сборки:** 26.12.2026  
**Основа:** Debian 13 (trixie) + KDE Plasma  
**Загрузка:** BIOS (syslinux) и UEFI (GRUB)  
**Файл:** `gsbtzos-latest.iso`, 2.9 GiB (3 091 660 800 байт)

## Контрольные суммы

```text
MD5     c3ab524391e57d6b67e6a1b041419bc5
SHA256  80dd5bf7ad3e935e70b69e1d185fe77727c863f310406d38e16cfbaad09e20a3
```

## Что внутри

- Оформление KDE Plasma: тема `GSBTZ_OS1`, иконки `Memphis98`, курсоры
  `ModernXP2`, оформление окон `windows-classic-hidpi`, Plasma style
  `memphis-semitranslucent`, цветовая схема `GSBTZ_OS11`.
- Расширенный набор приложений KDE Gear (32 пакета): KCalc, Okular, Gwenview,
  Ark, KolourPaint, KColorChooser, KCharSelect, KRuler, Filelight, KTorrent,
  KGet, Print Manager, KRDC, KRfb, KTeaTime, KTimer, KClock, KWeather, Keysmith,
  Dragon Player, Elisa, Kdenlive, Krita, Skanlite, KDE Connect, Spectacle,
  KFind, KHelpCenter, Info Center, KWalletManager, KWrite, Partition Manager
  (плюс Dolphin, Konsole и Kate).
- Фирменные логотипы, обои, splash-экраны SDDM/Plymouth/GRUB/syslinux.
- В `/etc/skel/Pictures` и `/etc/skel/Music` предустановлены пользовательские
  материалы (48 изображений и 4 музыкальных альбома).
- Firefox ESR открывает `https://gsbtz.site` в качестве домашней страницы.
- Брендирование системы: `/etc/os-release`, `/usr/lib/os-release`,
  `/etc/lsb-release`, `/etc/issue`, `/etc/issue.net`, `/etc/motd`.
- `fastfetch`, `neowofetch`/`neofetch`, `screenfetch`, `hyfetch` показывают
  **GSBTZ OS 1.0** и ASCII-баннер GSBTZ.
- Calamares с двуязычным предупреждением в `show.qml` и ярлыке установщика:
  «НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО — ОНО СЛОМАЕТ ВАМ КОМПУТЕР…» /
  «DO NOT INSTALL THIS SHIT — IT WILL BREAK YOUR COMPUTER…».
- Debian-брендинг по возможности удалён; Breeze оставлен как fallback, чтобы
  система не сломалась окончательно.

## Установка

> [!CAUTION]
> Только виртуальная машина. Не ставьте GSBTZ OS на основной компьютер.
> Инструкция для QEMU — в [TEST-VM.md](../TEST-VM.md).

## Проверка

- `logs/build.exit` — `0`.
- `scripts/verify.sh` — `VERIFY OK`.
- El Torito: BIOS `/isolinux/isolinux.bin` + UEFI `/boot/grub/efi.img`.
- Метка тома: `GSBTZOS`.

> [!NOTE]
> ISO весит больше 2 ГиБ и не коммитится в git (см. `.gitignore`). Прикладывайте
> его к GitHub Releases как отдельный ассет.
