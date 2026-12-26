# Сборка GSBTZ OS

В репозитории лежит всё необходимое для сборки ISO: конфигурация `live-build`,
скрипты применения темы и брендирования, хуки и проверки. Готовый ISO в git не
хранится — его собирают локально (и прикладывают к GitHub Releases).

## Что где лежит

```text
gsbtzos-iso/
  config/
    package-lists/gsbtzos.list.chroot   # пакеты системы
    package-lists/live.list.chroot      # пакеты live-режима
    hooks/live/                         # хуки внутри chroot при сборке
    includes.chroot_after_packages/     # файлы, попадающие в ISO
    branding/                           # splash-экраны загрузчика
  auto/                                 # генерируется live-build (не коммитить)
  binary/ chroot/ cache/ .build/        # генерируется при сборке (не коммитить)
scripts/
  10-lb-config.sh                       # lb config (запускается в контейнере)
  20-apply-theme.sh                     # тема, иконки, обои, Pictures/Music, Firefox (хост)
  21-branding-extra.sh                  # логотипы, splash, хуки, GRUB/syslinux (хост)
  build.sh                              # полная пересборка ISO (контейнер)
  verify.sh                             # проверка содержимого squashfs (контейнер)
assets/                                 # логотипы, баннер и материалы для GitHub
docs/                                   # документация по сборке
```

## Требования

### Хост

Скрипты `20-apply-theme.sh` и `21-branding-extra.sh` запускаются **на хосте**, а
не в контейнере: им нужны исходники темы, картинок и утилиты обработки графики.

- Debian/Ubuntu-подобный Linux с `bash`, `python3`, Pillow (`python3-pil`),
  ImageMagick 7 (`magick`), `potrace`.
- Docker с образом контейнера `gsbtzos-builder` (Debian trixie, внутри
  установлены `live-build`, `debootstrap`, `xorriso`, `squashfs-tools` и т.п.).
- Контейнер должен быть запущен с bind-монтированием корня репозитория в `/build`,
  `--privileged` и `--network host`:

  ```bash
  docker run -d --name gsbtzos-builder \
    --privileged --network host \
    -v "$PWD:/build" \
    <образ-с-live-build> sleep infinity
  ```

### Исходники оформления на хосте

Скрипты `20-apply-theme.sh` и `21-branding-extra.sh` берут пользовательские
материалы из домашнего каталога (`$HOME`, по умолчанию `/home/fnafmare`):

- `~/.local/share/plasma/look-and-feel/GSBTZ_OS1`
- `~/.local/share/icons/Memphis98`
- `~/.icons/ModernXP2`
- `~/.local/share/aurorae/themes/windows-classic-hidpi`
- `~/.local/share/plasma/desktoptheme/memphis-semitranslucent`
- `~/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer`
- `~/.local/share/plasma/plasmoids/com.github.itayavra.batterywatch`
- `~/.local/share/color-schemes/GSBTZ_OS.colors`
- `~/Desktop/Temp/Лого.png`, `~/Desktop/Temp/Обои.png`
- `~/Desktop/Temp/Эти картинки добавить в папку Pictures`
- `~/Desktop/Temp/Это закинуть в Music`

Если исходники лежат в другом месте, переопределите `HOST_HOME` при запуске:

```bash
HOST_HOME=/путь/к/дому bash scripts/20-apply-theme.sh
```

## Порядок сборки

Из корня репозитория на хосте:

```bash
# 1. Применить тему, обои, логотипы, Pictures/Music, настройки Firefox и т.д.
bash scripts/20-apply-theme.sh

# 2. Сгенерировать векторные логотипы, splash-экраны, хуки брендирования
bash scripts/21-branding-extra.sh

# 3. Пересобрать ISO внутри контейнера (live-build)
docker exec gsbtzos-builder bash /build/scripts/build.sh
cat logs/build.exit   # должно быть 0

# 4. Проверить содержимое squashfs
docker exec gsbtzos-builder bash /build/scripts/verify.sh
```

`build.sh` выполняет `lb clean`, заново применяет `scripts/10-lb-config.sh` и
запускает `lb build`. Лог пишется в `logs/build.log`, код возврата — в
`logs/build.exit`.

## Результат

`live-build` создаёт гибридный ISO (BIOS + UEFI) в каталоге `gsbtzos-iso/`
(обычно `live-image-amd64.hybrid.iso`). Для публикации скопируйте его в `out/`
под понятным именем и посчитайте контрольные суммы:

```bash
mkdir -p out
cp gsbtzos-iso/live-image-amd64.hybrid.iso out/gsbtzos-latest.iso
md5sum out/gsbtzos-latest.iso
sha256sum out/gsbtzos-latest.iso
```

Каталог `out/`, как и `chroot/`, `binary/`, `cache/`, `.build/`, `logs/` и
`theme-build/`, указан в `.gitignore` — в репозиторий их коммитить не нужно.

## Проверка в виртуальной машине

Инструкция по запуску в QEMU — в [TEST-VM.md](../TEST-VM.md). Устанавливайте
систему только в виртуальную машину.

## Полезные замечания

- `scripts/30-calamares-baseline.sh` и `scripts/20-check-packages.sh` —
  вспомогательные скрипты, запускаются внутри контейнера (`/build`).
- Порядок хуков в `gsbtzos-iso/config/hooks/live/` важен: `0100` пишет
  `os-release`/`lsb-release`, `0200` — ярлык установщика, `0250` — патчит
  fetch-утилиты, `0800`/`0900`/`0950` — чистят темы и права.
- После `lb clean` каталог `config/hooks/live` и `config/includes...` не
  трогаются, но `auto/` пересоздаётся.
- Если сборка упала на скачивании пакетов, проверьте DNS внутри контейнера и
  `chroot`: `cp /etc/resolv.conf /build/gsbtzos-iso/chroot/etc/resolv.conf`.
