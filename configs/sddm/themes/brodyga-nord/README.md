# Nord Card — тема SDDM

Экран входа в стиле hyprlock: крупные часы и дата сверху, по центру тёмная
«стеклянная» карточка с аватаром, именем пользователя, выбором сессии, полем
пароля, чекбоксом «Show password» и широкой кнопкой Login, а под карточкой —
крупные кнопки питания с иконками и подписями.

Тема следует той же палитре, что и остальной десктоп: Nord, Gruvbox Dark,
Everforest Dark, Dracula и Rosé Pine. Цвета и размытые обои меняются через
центральный переключатель тем (rofi, `SUPER + T`).

## Состав

| Файл | Назначение |
|---|---|
| `Main.qml` | вся вёрстка и логика экрана входа |
| `theme.conf` | дефолтная палитра Nord и `fallbackSession` |
| `palettes/*.conf` | слои палитр для всех пяти схем |
| `metadata.desktop` | метаданные темы для SDDM |
| `assets/background-<схема>.jpg` | заранее размытые обои каждой палитры |
| `assets/avatar.png` | аватар по умолчанию (замените своим) |
| `assets/icons/*.svg` | иконки питания, сессии, стрелки и галочки |

## Палитры

В `palettes/` лежат: `nord`, `gruvbox-dark`, `everforest-dark`, `dracula`,
`rose-pine`. Значения взяты из тех же rasi-палитр, что использует rofi,
Waybar, Kitty, Hyprland, Neovim и Zen.

Активная палитра пишется в `theme.conf.user` установленной темы — SDDM
накладывает его поверх `theme.conf`. Делает это
`~/.config/sddm/theme.sh <схема>`, который вызывается из
`~/.config/rofi/scripts/theme-switcher` при выборе темы в галерее.

Вручную:

```bash
~/.config/sddm/theme.sh nord
~/.config/sddm/theme.sh dracula
~/.config/sddm/theme.sh --list
```

Чтобы добавить новую палитру, создайте `palettes/<имя>.conf` по образцу
существующих и добавьте `assets/background-<имя>.jpg`. Переключатель
подхватит её автоматически.

## Требования

- SDDM 0.21+ с Qt 6-греетером
- `qt6-declarative`, `qt6-svg`, `qt6-5compat` (круглая маска аватара и
  перекраска SVG-иконок)
- шрифт `Open Sans` (уже установлен в `/usr/share/fonts/TTF`)

## Установка и обновление

```bash
sudo mkdir -p /usr/share/sddm/themes
sudo install -d /usr/share/sddm/themes/brodyga-nord
sudo cp -r ~/.config/sddm/themes/brodyga-nord/. \
  /usr/share/sddm/themes/brodyga-nord/
sudo chown -R "$USER:$USER" /usr/share/sddm/themes/brodyga-nord
sudo chmod -R u+rwX,go+rX /usr/share/sddm/themes/brodyga-nord
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=brodyga-nord\n' | sudo tee /etc/sddm.conf.d/20-theme.conf
```

`chown` нужен один раз: greeter SDDM работает от системного пользователя
`sddm` и не может читать `~/.config`, поэтому палитра хранится рядом с
установленной темой. Владение каталогом у вас позволяет
`~/.config/sddm/theme.sh` переключать палитру без sudo. Если оставить
каталог за root, рофи-переключатель будет сообщать `SDDM: failed`, а
палитру придётся обновлять вручную через sudo.

`chmod` обязателен: `Main.qml`, `theme.conf` и `metadata.desktop` должны
быть читаемы пользователем `sddm`, иначе greeter упадёт на встроенную тему.

После установки примените текущую палитру:

```bash
~/.config/sddm/theme.sh nord
```

и перезагрузитесь. Если раньше был установлен автологин
(`/etc/sddm.conf.d/10-autologin.conf`), его нужно убрать. В
`~/.config/hypr/hyprland.lua` не должно остаться `hl.exec_cmd("hyprlock")` в
автозапуске — иначе после входа пароль попросит ещё и hyprlock. Сам
hyprlock остаётся для ручной блокировки (`Super+L` и т.п.).

## Проверка без перезагрузки

Установленная тема:

```bash
sddm-greeter --test-mode --theme /usr/share/sddm/themes/brodyga-nord
```

Палитру можно предпросмотреть и из исходников, не трогая установленную тему:

```bash
SDDM_THEME_DIR=~/.config/sddm/themes/brodyga-nord \
  ~/.config/sddm/theme.sh dracula
sddm-greeter --test-mode \
  --theme ~/.config/sddm/themes/brodyga-nord
```

В test-mode SDDM может не отдавать список сессий и разрешения на питание —
поэтому в пилюле показывается `Hyprland` из `fallbackSession`, а кнопки
питания могут выглядеть приглушёнными. В настоящем greeter'е имя сессии и
доступность действий берутся из SDDM.

## Настройка

В `theme.conf` (и в `palettes/*.conf`) задаются:

- `background` — путь к фону (относительно папки темы или абсолютный);
- `bgColor`, `bgAltColor`, `bgElevatedColor`, `bgMutedColor` — поверхности;
- `fgColor`, `fgMutedColor`, `fgBrightColor` — текст;
- `accentColor`, `accentAltColor`, `accentStrongColor` — акценты;
- `strokeColor`, `urgentColor` — рамки и ошибки;
- `fallbackSession` — что показать, если модель сессий пуста (только в
  `theme.conf`).

`theme.conf.user` полностью перекрывает совпадающие ключи из `theme.conf`,
поэтому его можно смело перезаписывать при смене палитры.

Чтобы сменить аватар, замените `assets/avatar.png` (или положите
`/usr/share/sddm/faces/<user>.face.icon` — тема подхватит иконку
пользователя из SDDM, если она не является стандартной заглушкой).
Шрифт и размеры заданы в `Main.qml`.
