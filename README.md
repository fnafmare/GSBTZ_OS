<p align="center"><img src="assets/banner.svg" alt="GSBTZ OS" width="100%"></p>

<p align="center">
<img src="https://img.shields.io/badge/build-possibly-yellow" alt="build">
<img src="https://img.shields.io/badge/stability-no-red" alt="stability">
<img src="https://img.shields.io/badge/uptime-%D0%B1%D1%8B%D0%B2%D0%B0%D0%B5%D1%82-blue" alt="uptime">
<img src="https://img.shields.io/badge/code-100%25%20vibes-blueviolet" alt="vibes">
<img src="https://img.shields.io/badge/ISO%209001-%D0%B2%D0%B8%D0%B4%D0%B5%D0%BB%D0%B8%20%D0%B8%D0%B7%D0%B4%D0%B0%D0%BB%D0%B8-lightgrey" alt="iso">
</p>

<p align="center">
<b>Русский</b> · <a href="README.la.md">Lingua Latina</a> · <a href="https://gsbtz.site/">gsbtz.site</a>
</p>

---

## О продукте

**GSBTZ OS** — флагманская операционная система на базе Debian с KDE Plasma от корпорации **GSBTZ Production**, разработанная для пользователей, которым слишком хорошо жилось.

Мы переосмыслили современные вычисления. Потом переосмыслили ещё раз. Потом забыли, что именно переосмысляли, и попросили нейросеть доделать.

> «Это меняет всё. Особенно то, что раньше работало».
> — генеральный директор GSBTZ Production, не приходя в сознание

## Ключевые возможности

| Технология | Описание | Статус |
|---|---|---|
| **SmartDeny™** | Интеллектуально отключает 30% программ при входе и объясняет это максимально убедительной чушью | Работает (к сожалению) |
| **ReverseSetup™** | Установщик спрашивает, куда вы **не** хотите ставить систему, и ставит именно туда | Запатентовано во дворе |
| **ComicCore™** | Comic Sans как системный стандарт деловой переписки | Обжалованию не подлежит |
| **Debian** | Надёжный фундамент, на котором мы построили всё ненадёжное | Держится |
| **KDE Plasma** | С тайлингом. Окна сами решают, где им жить | Окна против |
| **GSBTZ Browser Experience** | LegsBreaker на базе Chromium — браузер по умолчанию и сразу открывает самый важный сайт в интернете | gsbtz.site |

## Приложения KDE

В системе предустановлен набор приложений KDE Gear:

- **Файлы и система:** Dolphin, Konsole, Kate, KWrite, KFind, KHelpCenter, Info Center, Spectacle, KDE Connect, KWalletManager, Partition Manager, Filelight, Print Manager.
- **Документы и графика:** Okular, Gwenview, Ark, KCalc, KolourPaint, KColorChooser, KCharSelect, KRuler, Skanlite, Krita.
- **Медиа и сеть:** Dragon Player, Elisa, KTorrent, KGet, KRDC, KRfb, Kdenlive.
- **Мелочи:** KTeaTime, KTimer, KClock, KWeather, Keysmith.

## Системные требования

| | Минимальные | Рекомендуемые |
|---|---|---|
| Процессор | Есть | Есть, но другой |
| Память | 4 ГБ | 4 ГБ и хорошая, чтобы помнить, как было раньше |
| Диск | 25 ГБ | Тот, который не жалко |
| Монитор | Желателен | Выключенный |
| Пользователь | 1 шт. | Терпеливый |

## Установка

> [!CAUTION]
> Ставьте **только в виртуальную машину**. Это не часть шутки. Ну, почти не часть.

1. Скачайте ISO из [раздела релизов](../../releases).
2. Создайте виртуальную машину и извинитесь перед ней.
3. Загрузитесь с ISO.
4. Внимательно прочитайте вопрос установщика. Затем прочитайте ещё раз.
5. Дождитесь окончания установки (от 10 минут до феодализма).
6. Поздравляем! Возможно.

## Сборка из исходников

В репозитории лежит всё для пересборки ISO: конфигурация `live-build`, тема
оформления, брендинг загрузчика, скрипты и проверки.

| Путь | Назначение |
|---|---|
| `gsbtzos-iso/config/` | Конфигурация `live-build`: пакеты, хуки, include-файлы, брендинг |
| `scripts/20-apply-theme.sh` | Тема KDE, иконки, курсоры, обои, Pictures/Music, браузер по умолчанию |
| `scripts/21-branding-extra.sh` | Векторные логотипы, splash-экраны, GRUB/syslinux, хуки |
| `scripts/25-install-legsbreaker.sh` | Распаковка LegsBreaker AppImage в include-дерево (бинарники в git не хранятся) |
| `scripts/build.sh` | Пересборка ISO в контейнере `gsbtzos-builder` |
| `scripts/verify.sh` | Проверка брендирования и содержимого squashfs |
| `docs/BUILDING.md` | Подробная инструкция по сборке |
| `assets/` | Логотипы, баннер и материалы для страницы GitHub |

Кратко:

```bash
bash scripts/20-apply-theme.sh
bash scripts/25-install-legsbreaker.sh
bash scripts/21-branding-extra.sh
docker exec gsbtzos-builder bash /build/scripts/build.sh
docker exec gsbtzos-builder bash /build/scripts/verify.sh
```

Готовый ISO собирается в `gsbtzos-iso/` и публикуется в
[разделе релизов](../../releases). Тяжёлые артефакты сборки (`chroot/`,
`binary/`, `cache/`, `out/`, `logs/`) в git не попадают — см. `.gitignore`.

## Сравнение с конкурентами

| Функция | GSBTZ OS | Windows | macOS | Обычный Linux |
|---|:-:|:-:|:-:|:-:|
| Ломается | ✅ | ✅ | 🤫 | ✅ |
| Ломается **намеренно** | ✅ | ❓ | ❌ | ❌ |
| Есть латинская документация | ✅ | ❌ | ❌ | ❌ |
| Уважает ваше время | ❌ | ❌ | ❌ | `man` |

## Примеры фирменной диагностики

```text
$ telegram
ОШИБКА 0x0000ЛОЛ: Telegram ушёл за хлебом.

$ steam
ОТКАЗАНО: у вас слишком уверенный вид.

$ legsbreaker
КРИТИЧЕСКИЙ СБОЙ: браузер ушёл за хлебом и не вернулся.
```

## Дорожная карта

- [x] Придумать название
- [x] Придумать компанию, чтобы название выглядело солиднее
- [ ] Стабильность
- [ ] Ещё менее стабильная стабильность
- [ ] Поддержка тостеров
- [ ] Выход на IPO (Initial Придурочное Offering)

## FAQ

**Это вирус?** Нет. Вирусы обычно работают.

**Можно использовать на работе?** Один раз.

**Почему оно не запускается?** Это премиальная функция «Цифровой детокс».

**Кто писал код?** Мы внимательно смотрели, как его пишет нейросеть.

## Участие в разработке

Прочтите [CONTRIBUTING](CONTRIBUTING.md), [кодекс поведения](CODE_OF_CONDUCT.md), [политику безопасности](SECURITY.md) и [как получить поддержку](SUPPORT.md). Или не читайте, мы тоже не читали.

## Лицензия

Собственные материалы проекта — под [GSBTZ Public License](LICENSE.md). Сторонние компоненты остаются под своими настоящими лицензиями.

---

<p align="center"><sub>© GSBTZ Production. Все права где-то тут были.<br><i>Per aspera ad kernel panic.</i></sub></p>
