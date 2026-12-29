# Прогресс

Проект перенесён в `/home/fnafmare/Github/GSBTZ_OS-main/`.
Контейнер `gsbtzos-builder` пересоздан из сохранённого образа
`gsbtzos-builder:local` и монтирует новый каталог в `/build`.
Старый путь `/home/fnafmare/gsbtzos-os` удалён.

## Обновление: LegsBreaker, удаление Firefox и GSBTZ Prank (29.12.2026)

### Браузер LegsBreaker
- `LegsBreaker 158.0.8127.88` распакован из AppImage в `/usr/lib/legsbreaker/`
  (Chromium 158, локали, ресурсы, Qt5/Qt6-шимы), установлены
  `/usr/bin/legsbreaker`, `/usr/share/applications/legsbreaker.desktop`,
  иконки hicolor 16–256 px и `/usr/share/doc/legsbreaker/`.
- Добавлен `scripts/25-install-legsbreaker.sh` для распаковки AppImage в
  include-дерево; сам бинарный payload `/usr/lib/legsbreaker/` в git не
  хранится (исключён в `.gitignore`).
- Браузер назначен браузером по умолчанию: `/etc/xdg/mimeapps.list`
  (`text/html`, `x-scheme-handler/http`, `https`, `ftp` и др.),
  `BrowserApplication=legsbreaker.desktop` в `/etc/xdg/kdeglobals` и
  `/etc/skel/.config/kdeglobals`, иконка ярлыка `gsbtz.site` заменена на
  `legsbreaker`, лаунчер и task manager в Plasma используют
  `legsbreaker.desktop`.
- Хук `0700-browser-and-prank.hook.chroot` переключает альтернативы
  `x-www-browser` и `gnome-www-browser` на `/usr/bin/legsbreaker`.
- Встроенная стартовая страница и редирект LegsBreaker ведут на
  `https://gsbtz.site`.

### Удаление Firefox ESR
- `firefox-esr` удалён из `gsbtzos.list.chroot`; в
  `/etc/apt/preferences.d/99-gsbtzos-no-firefox` добавлен pin с приоритетом
  `-1` для `firefox-esr` и `firefox`, чтобы apt не ставил их снова.
- Хук `0700` удаляет `firefox-esr`, если его подтянул Recommends
  `webext-plasma-browser-integration`, и чистит остатки `/etc/firefox-esr`,
  `/usr/lib/firefox-esr`, `/usr/share/firefox-esr` и desktop-файлы.
- В итоговом образе пакет `firefox-esr` и файлы Firefox отсутствуют.

### GSBTZ Prank
- Скрипт `gsbtz-prank` из `Downloads/gsbtz-prank/prank.py` установлен в
  `/usr/local/bin/gsbtz-prank` (30% приложений, маркер `X-GSBTZ-Prank=true`,
  `TerminalEmulator` исключён).
- Добавлен системный автозапуск `/etc/xdg/autostart/gsbtz-prank.desktop`
  (`Exec=/usr/local/bin/gsbtz-prank`, `NoDisplay=true`). При первом входе
  скрипт копирует себя в `~/.local/bin/gsbtz-prank`, создаёт пользовательский
  автозапуск и раскладывает сломанные `.desktop`-override в
  `~/.local/share/applications`.

### ISO и проверка
- `out/gsbtzos-latest.iso` — 3 204 448 256 байт (2.98 ГиБ), гибридный ISO
  (BIOS `/isolinux/isolinux.bin` + UEFI `/boot/grub/efi.img`), метка тома
  `GSBTZOS`.
- MD5 ISO: `7ebf8b6ba91d5a75bfa2f7a85bf62397`
- SHA256 ISO: `3dec7512e428d4d617aaac39d39d6d36d31cda58ec1c77c6cdcfdf28372d2fe6`
- `out/gsbtzos-1.0-amd64.tar.gz` — 3 188 114 957 байт (2.97 ГиБ), внутри
  `gsbtzos-1.0-amd64.iso`; MD5: `193cb1ecff43d7d79caed282a20ef7ea`, SHA256:
  `13bc88c4520e664f9a2f249adbd92095c3ed88a3cf96bb10e323a835ed7d59dc`.
- Для GitHub Releases архив разбит на две части (обе < 2 ГиБ):
  `gsbtzos-1.0-amd64.tar.gz.part-01` (2 000 000 000 байт, SHA256
  `730843be8488ad350fd63a253cde6f539d9d49936d6fcd7000a66592a42c5015`) и
  `gsbtzos-1.0-amd64.tar.gz.part-02` (1 188 114 957 байт, SHA256
  `3d286f2ebc33f2ebdfe40910a16d24cc0fc4868c09ce526551ab2db9323c108f`).
  Опубликовано в релизе `v1.0` вместе с `SHA256SUMS.txt` и `MD5SUMS.txt`.
- `scripts/verify.sh`: **VERIFY OK** (включая проверки LegsBreaker, браузера по
  умолчанию, удаления Firefox и автозапуска GSBTZ Prank); `logs/build.exit`: `0`.
- В chroot проверено: `xdg-mime`/`xdg-settings`/`gio mime` возвращают
  `legsbreaker.desktop`, `x-www-browser` указывает на `/usr/bin/legsbreaker`,
  `legsbreaker --version` печатает `LegsBreaker 158.0.8127.88`, а
  `gsbtz-prank install` ломает 15 из 49 приложений, не трогая Konsole.

## Финальная сборка GSBTZ OS 1.0 (26.12.2026)

### Тема и оформление
- Глобальная тема `GSBTZ_OS1` (Plasma Look-and-Feel), тема значков `Memphis98`,
  курсоры `ModernXP2`, оформление окон `windows-classic-hidpi`, Plasma style
  `memphis-semitranslucent`, цветовая схема `GSBTZ_OS11` (сгенерирована из
  тёмной `GSBTZ_OS.colors`).
- `widgetStyle=Windows`, `LookAndFeelPackage=GSBTZ_OS1`, splash `GSBTZ_OS1`;
  дефолты записаны в `/etc/xdg` и `/etc/skel/.config`.
- Часы: активная группа `/Appearance`, шрифт `DejaVu Sans` Bold, без
  `holidaysevents.so`.
- Из `panelWidgets` удалены `archlinux-logo` и `nekobox`.
- SDDM: тема `gsbtzos` на базе Breeze, затемнённые обои, бейдж вместо логотипа;
  висячая alternative `sddm-debian-theme` переключена на Breeze.
- Plymouth `joy` перебрендирован белым логотипом.

### Логотипы и графика
- Векторный логотип (potrace) + PNG-производные: `gsbtzos-logo`,
  `gsbtzos-logo-white`, логотипы с текстом и версией.
- Заменены Debian-логотипы: `/usr/share/desktop-base/debian-logos/*`,
  эмблемы `desktop-base` и `hicolor` (16–256 px + scalable SVG), Plymouth,
  `pixmaps`, иконки AppStream/swcatalog.
- Для swcatalog добавлен apt post-invoke
  `/usr/local/sbin/gsbtzos-fix-appstream-icons`, возвращающий брендинг после
  `apt-get update`; конфиг `/etc/apt/apt.conf.d/99-gsbtzos-icons`.
- Calamares: `gsbtzos-logo.png` / `gsbtzos-logo-white.png`, `show.qml` с
  двуязычным предупреждением «НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО…» / «DO NOT INSTALL
  THIS SHIT…», ярлык установщика с таким же предупреждением,
  `productUrl=https://gsbtz.site/`.
- В `/usr/share/calamares/lang/` установлены скомпилированные переводы
  `calamares_{C,POSIX,en,en_US,ru,ru_RU}.qm` (все четыре welcome-строки
  содержат `%1`, предупреждений `QString::arg` нет).
- Загрузка: брендированные splash для GRUB (800x600) и syslinux (640x480),
  заголовок меню `GSBTZ OS`, фоны установленного GRUB заменены в активной теме
  `ceratopsian-theme`.

### Пользовательские данные и система
- `/etc/os-release` и `/usr/lib/os-release`:
  `PRETTY_NAME="GSBTZ OS 1.0"`, `NAME="GSBTZ OS"`, `VERSION_ID="1.0"`,
  `ID=gsbtzos`, `ID_LIKE=debian`, ссылки на `https://gsbtz.site/`.
- `/etc/lsb-release`: `DISTRIB_ID="GSBTZ OS"`,
  `DISTRIB_DESCRIPTION="GSBTZ OS 1.0"`.
- Брендированы `/etc/issue`, `/etc/issue.net`, `/etc/motd`,
  `GRUB_DISTRIBUTOR="GSBTZ OS"`.
- `/etc/skel/Pictures` — 48 файлов из «Эти картинки добавить в папку Pictures».
- `/etc/skel/Music` — 4 альбома из «Это закинуть в Music» (28 записей).
- `/etc/skel/.face` — бейдж GSBTZ (PNG), `.face.icon` сохранён.
- `/etc/skel/.config` — предустановленные настройки KDE (тема, splash, курсор,
  окна, Plasma style, экран блокировки, «О системе», hyfetch).
- Firefox ESR: `browser.startup.homepage=https://gsbtz.site`.
- Ярлык `gsbtz.site.desktop` на рабочем столе.

### Fetch-утилиты
- Установлены `fastfetch`, `neowofetch`, `screenfetch`, `hyfetch`, `lsb-release`;
  `/usr/bin/neofetch` — симлинк на `neowofetch`.
- `neowofetch` и `screenfetch` пропатчены хуком `0250-gsbtzos-fetch.hook.chroot`:
  определяют `ID=gsbtzos` и показывают `GSBTZ OS 1.0` и ASCII-баннер GSBTZ.
- `fastfetch` использует `/etc/xdg/fastfetch/config.jsonc` и ANSI-логотип
  `/usr/share/gsbtzos/ascii/fastfetch-logo.txt` (36x36 px, 18 строк).
- `hyfetch` по умолчанию использует backend `neofetch` с `--stdout=off`.

### Приложения KDE
- Установлен расширенный набор KDE Gear (32 пакета): `kcalc`, `okular`,
  `gwenview`, `ark`, `kolourpaint`, `kcolorchooser`, `kcharselect`, `kruler`,
  `filelight`, `ktorrent`, `kget`, `print-manager`, `krdc`, `krfb`, `kteatime`,
  `ktimer`, `kclock`, `kweather`, `keysmith`, `dragonplayer`, `elisa`,
  `kdenlive`, `krita`, `skanlite`, `kdeconnect`, `kde-spectacle`, `kfind`,
  `khelpcenter`, `kinfocenter`, `kwalletmanager`, `kwrite`, `partitionmanager`.
- Вместе с `dolphin`, `konsole`, `kate` и `kwrite` в системе 2049 пакетов
  (было 1707).

### Удаление Debian-брендинга
- Удалены Debian-обои, `org.debian.desktop`, `breezedark`/`breezetwilight`,
  Debian SDDM-темы, Calamares branding `debian`, неиспользуемые Plymouth-темы,
  `BreezeClassic.colors`. Breeze оставлен как fallback.

### ISO

- `out/gsbtzos-latest.iso` — 2.9 GiB (3 091 660 800 байт), гибридный ISO
  (El Torito: BIOS `/isolinux/isolinux.bin` + UEFI `/boot/grub/efi.img`),
  метка тома `GSBTZOS`.
- MD5: `c3ab524391e57d6b67e6a1b041419bc5`
- SHA256: `80dd5bf7ad3e935e70b69e1d185fe77727c863f310406d38e16cfbaad09e20a3`
- `scripts/verify.sh`: **VERIFY OK** (все проверки os-release, Calamares,
  переводов, fetch-утилит, KDE-приложений, KDE-темы, Pictures/Music и удаления
  Debian-брендинга).
- `logs/build.exit`: `0`.

## Предыдущие этапы

- ПУНКТ 1–7: готово (live-build, контейнер с `--network host`, брендинг).
- ПУНКТ 8: тема применена в финальной сборке.
- ПУНКТ 9–10: финальная сборка и проверка выполнены 24.11.2026 и повторены
  26.12.2026 после добавления fetch-утилит, предупреждений Calamares и
  обновления `os-release`.
