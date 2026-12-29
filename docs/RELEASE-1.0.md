# GSBTZ OS 1.0 — заметки к релизу

**Дата сборки:** 29.12.2026  
**Основа:** Debian 13 (trixie) + KDE Plasma  
**Загрузка:** BIOS (syslinux) и UEFI (GRUB)  
**Архив:** `gsbtzos-1.0-amd64.tar.gz`, 3 188 114 957 байт (2.97 ГиБ)  
**ISO внутри архива:** `gsbtzos-1.0-amd64.iso`, 3 204 448 256 байт (2.98 ГиБ)  
**Релиз:** https://github.com/fnafmare/GSBTZ_OS/releases/tag/v1.0

## Контрольные суммы

```text
Архив tar.gz:
MD5     193cb1ecff43d7d79caed282a20ef7ea
SHA256  13bc88c4520e664f9a2f249adbd92095c3ed88a3cf96bb10e323a835ed7d59dc

ISO внутри архива:
MD5     7ebf8b6ba91d5a75bfa2f7a85bf62397
SHA256  3dec7512e428d4d617aaac39d39d6d36d31cda58ec1c77c6cdcfdf28372d2fe6
```

## Файлы релиза

Из-за лимита GitHub в 2 ГиБ на один файл архив `tar.gz` разбит на две части
(сам ISO внутри архива остаётся целым):

| Файл | Размер | SHA256 | MD5 |
|------|--------|--------|-----|
| `gsbtzos-1.0-amd64.tar.gz.part-01` | 2 000 000 000 байт | `730843be8488ad350fd63a253cde6f539d9d49936d6fcd7000a66592a42c5015` | `14a5c880abfacaf931d12e8e5d0ed8b6` |
| `gsbtzos-1.0-amd64.tar.gz.part-02` | 1 188 114 957 байт | `3d286f2ebc33f2ebdfe40910a16d24cc0fc4868c09ce526551ab2db9323c108f` | `078624d920e5296a050367d212b2f698` |
| `SHA256SUMS.txt`, `MD5SUMS.txt` | — | контрольные суммы архива, ISO и частей | — |

Сборка и распаковка:

```bash
cat gsbtzos-1.0-amd64.tar.gz.part-01 gsbtzos-1.0-amd64.tar.gz.part-02 > gsbtzos-1.0-amd64.tar.gz
sha256sum -c SHA256SUMS.txt --ignore-missing
tar -xzf gsbtzos-1.0-amd64.tar.gz
sha256sum gsbtzos-1.0-amd64.iso
```

## Что внутри

- Браузер **LegsBreaker 158.0.8127.88** (Chromium 158) — браузер по умолчанию:
  `/usr/lib/legsbreaker/`, `/usr/bin/legsbreaker`, ярлык, иконки, MIME-ассоциации,
  `x-www-browser`/`gnome-www-browser`, лаунчер и task manager Plasma.
  Встроенная стартовая страница ведёт на `https://gsbtz.site`.
- **Firefox ESR удалён** из системы; apt-pin запрещает его повторную установку.
- **GSBTZ Prank** (`/usr/local/bin/gsbtz-prank` + автозапуск
  `/etc/xdg/autostart/gsbtz-prank.desktop`): при входе ломает 30% приложений
  забавными ошибками, не трогая Konsole.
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
- В chroot: `xdg-mime`/`xdg-settings`/`gio mime` возвращают
  `legsbreaker.desktop`, `x-www-browser --version` выводит
  `LegsBreaker 158.0.8127.88`, `gsbtz-prank install` ломает 15 из 49 приложений.
- El Torito: BIOS `/isolinux/isolinux.bin` + UEFI `/boot/grub/efi.img`.
- Метка тома: `GSBTZOS`.

> [!NOTE]
> ISO и архив не коммитятся в git (см. `.gitignore`). Готовый образ опубликован
> в GitHub Releases с тегом `v1.0` двумя частями `tar.gz`-архива.
