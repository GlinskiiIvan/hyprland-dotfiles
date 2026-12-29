# rofi-config

Многослойная конфигурация rofi (rasi) с переключением палитр.

## Структура

```
.
├── config.rasi                  # глобальный конфиг rofi, подключает @theme "nord"
├── themes/
│   ├── palette.rasi             # активная палитра — единственная точка переключения
│   ├── palettes/
│   │   └── nord.rasi            # палитра: цвета + фоновое изображение
│   ├── base.rasi                # типографика, глобальные дефолты, контракт виджетов
│   └── nord.rasi                # дефолтная тема rofi (макет)
├── scripts/
│   ├── launcher/
│   │   ├── main.sh              # точка входа
│   │   └── style.rasi           # макет лаунчера
│   ├── powermenu/
│   │   ├── main.sh
│   │   └── style.rasi
│   ├── screenshot/
│   │   ├── main.sh              # скриншоты: экран/область/окно (SUPER + SHIFT + S)
│   │   ├── full.sh              # полноэкранный скриншот
│   │   ├── window.sh            # выбор окна с обходом special workspace
│   │   └── style.rasi
│   └── theme-switcher/
│       ├── main.sh              # точка входа (в Hyprland: SUPER + T)
│       ├── mode.sh              # script-mode: список тем и применение
│       └── style.rasi           # галерея обложек
└── images/
```

## Слои стилей

Каждый файл стиля собирается в одном и том же порядке:

1. **Палитра** — `themes/palette.rasi` → `themes/palettes/<схема>.rasi`.
   Здесь цвета (сырые `nord0…nord15` и семантические токены `bg`, `fg`,
   `accent`, `stroke`, `urgent`, …) и фоновое изображение. Никаких виджетов,
   геометрии и шрифтов.

2. **База** — `themes/base.rasi`.
   Шрифт по умолчанию, глобальные цвета, общий контракт виджетов
   (`window`, `inputbar`, `listview`, `element`, `element-icon`,
   `element-text`, `message`, `textbox`). Только цвета и курсоры:
   размеры, отступы, `children`, `columns`, `lines` сюда не входят.

3. **Макет** — `themes/nord.rasi` для дефолтной темы или
   `scripts/<name>/style.rasi` для конкретного скрипта.
   Геометрия, `children`, состояния (`element selected.normal` и т.п.)
   и всё, что специфично для этого окна.

Правила:

- В макетах не должно быть hex-цветов — только семантические токены
  (`@bg`, `@accent`, `@urgent`, …), чтобы смена палитры меняла всё сразу.
- Стиль конкретного скрипта живёт рядом с его `main.sh`; общие слои — в `themes/`.

## Как поменять палитру

1. Добавить файл, например `themes/palettes/catppuccin.rasi`
   (сырые цвета + те же семантические имена).
2. В `themes/palette.rasi` поменять импорт:

   ```rasi
   @import "palettes/catppuccin.rasi"
   ```

Всё остальное подхватится автоматически: и дефолтная тема, и скрипты.

Фон задаётся в той же палитре:

```rasi
wallpaper-tall: url("~/.config/rofi/images/example.jpg", height);
wallpaper-wide: url("~/.config/rofi/images/example.jpg", width);
```

`wallpaper-tall` — для высоких областей (лаунчер), `wallpaper-wide` — для
широких (powermenu). rofi требует режим масштабирования внутри `url()`,
поэтому путей два.

## Как добавить новый скрипт

```bash
mkdir -p ~/.config/rofi/scripts/my-menu
```

`main.sh` — исполняемый файл, запускающий rofi с локальной темой:

```bash
rofi -dmenu -theme "$HOME/.config/rofi/scripts/my-menu/style.rasi"
```

`style.rasi` — минимум:

```rasi
@import "../../themes/palette.rasi"
@import "../../themes/base.rasi"

/* дальше только геометрия и состояния этого окна */
```

## Переключатель тем

`scripts/theme-switcher/main.sh` (в Hyprland — `SUPER + T`) открывает
галерею палитр: обложка + название, активная помечена `✓`. `Enter`
применяет выбранную тему.

Переключение идёт в девять мест:

1. `themes/palette.rasi` — для rofi;
2. `~/.config/waybar/scripts/theme.sh <тема>` — для Waybar (CSS-палитра,
   фрагмент часов и перезапуск бара);
3. `~/.config/kitty/themes/palette.conf` — для Kitty (меняет активный
   `include`; запущенные терминалы получают SIGUSR1 и перечитывают конфиг);
4. `~/.config/hypr/themes/palette.lua` — для Hyprland (активный
   `return require(...)`; после записи выполняется `hyprctl reload`).
5. `~/.config/nvim/lua/themes/palette.lua` — для Neovim (активный
   `return require(...)`; запущенные экземпляры следят за файлом и
   перекрашиваются сами);
6. `~/.config/kde/theme.sh <тема>` — для Dolphin (генерирует qt6ct и
   `kdeglobals` из той же rasi-палитры);
7. `~/.config/zen/<profile>/chrome/userChrome.css` — для интерфейса Zen
   (активный `@import url("palettes/<тема>.css")`; там же
   `userContent.css` переключает тему встроенных `about:`-страниц, если
   для темы есть `content-palettes/<тема>.css`). Zen читает эти файлы
   при запуске, поэтому переключатель сам перезапускает запущенный Zen
   после смены палитры (несохранённые формы при этом теряются как при
   обычном закрытии окна).
8. `~/.config/sddm/theme.sh <тема>` — для SDDM (копирует выбранную слой
   палитры в `theme.conf.user` установленной темы; greeter SDDM работает
   от системного пользователя `sddm` и не может читать `~/.config`,
   поэтому каталог установленной темы должен быть доступен на запись
   пользователю — см. README темы `brodyga-nord`).
9. `~/.config/hyprlock/palette.conf` — для экрана блокировки hyprlock
   (генерируется из палитры SDDM-темы: цвета, обои и аватар; активный
   layout `~/.config/hyprlock/layouts/sddm.conf` повторяет вид
   SDDM greeter).

Если темы для какого-либо приложения нет либо произошла ошибка, rofi всё
равно переключится, а уведомление сообщит о проблеме. Путь к Waybar-скрипту
можно переопределить через `WAYBAR_THEME_SCRIPT`, к конфигу Kitty — через
`KITTY_CONFIG_DIR`, к конфигу Hyprland — через `HYPR_CONFIG_DIR`, к конфигу
Neovim — через `NVIM_CONFIG_DIR`, к каталогу Zen — через `ZEN_CONFIG_DIR`
(профиль можно задать явно через `ZEN_PROFILE_DIR`, исполняемый файл —
через `ZEN_BIN`), к скрипту SDDM — через `SDDM_THEME_SCRIPT`, к конфигу
Hyprlock — через `HYPRLOCK_CONFIG_DIR`, к каталогу установленной темы
SDDM (источник палитр для SDDM и Hyprlock) — через `SDDM_THEME_DIR`.

## Проверка

Рендер темы без открытия окна:

```bash
rofi -theme ~/.config/rofi/themes/nord.rasi -dump-theme | less
rofi -theme ~/.config/rofi/scripts/launcher/style.rasi -dump-theme | less
rofi -theme ~/.config/rofi/scripts/powermenu/style.rasi -dump-theme | less
```

Если rofi молча показывает встроенную тему (светлую), значит сломан путь
в `@import` — проверьте его первым делом.

Отдельная ловушка rasi: `*/` внутри комментария закрывает его досрочно.
Например, `scripts/*/style.rasi` в тексте комментария обрывает комментарий
и ломает файл; rofi при этом молча игнорирует тему. В комментариях пишите
`scripts/<name>/style.rasi`.
