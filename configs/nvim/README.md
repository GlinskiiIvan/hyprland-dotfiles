# nvim-config

Neovim на LazyVim с общей для всей конфигурации системой палитр
(Waybar / Kitty / rofi / Hyprland / Neovim).

## Темы

Доступные палитры: `nord`, `gruvbox-dark`, `everforest-dark`, `dracula`,
`rose-pine`.

### Структура

```
lua/themes/
├── palette.lua               # активная палитра — единственная точка переключения
├── palettes/
│   ├── nord.lua              # Nord: сырая рампа, семантические и синтакс-токены
│   ├── gruvbox-dark.lua      # Gruvbox Dark в том же контракте
│   ├── everforest-dark.lua   # Everforest Dark в том же контракте
│   ├── dracula.lua           # Dracula в том же контракте
│   └── rose-pine.lua         # Rosé Pine в том же контракте
├── base.lua                  # слой цветов: токены → highlight-группы и ANSI 0–15
└── init.lua                  # загрузка, сброс кеша и наблюдение за palette.lua
lua/plugins/theme.lua         # подключает themes/init.lua как colorscheme LazyVim
```

Слои:

1. **Палитра** — `lua/themes/palettes/<схема>.lua`. Только цвета.
   Семантические имена (`bg`, `fg`, `accent`, `info`, `urgent`, …) и
   синтакс-акценты (`red`, `orange`, `yellow`, `green`, `cyan`, `blue`,
   `purple`) совпадают с контрактом остальных приложений, поэтому одна
   схема выглядит одинаково во всей сессии.
2. **Слой цветов** — `lua/themes/base.lua`. Переводит токены в
   highlight-группы (редактор, синтаксис, Treesitter, LSP, диагностика,
   diff, git-знаки, плагины) и в `terminal_color_0…15`. Hex-цветов здесь
   нет: только токены палитры и `blend()` для полупрозрачных подложек.
3. **Загрузчик** — `lua/themes/init.lua`. Применяет группы, сбрасывает
   кеш `require` и следит за `palette.lua`, чтобы работающий Neovim
   перекрашивался при смене темы без перезапуска.

`lua/plugins/theme.lua` заменяет стандартный `colorscheme` LazyVim на
`require("themes").load()`. Имя схемы попадает в `vim.g.colors_name`,
поэтому lualine (`theme = "auto"`) и плагины, реагирующие на
`ColorScheme`, подхватывают тему сами.

### Как переключить тему

1. Общий способ — переключатель тем в rofi (`SUPER + T`): он меняет
   `~/.config/nvim/lua/themes/palette.lua` вместе с темами остальных
   приложений. Запущенные Neovim замечают правку файла и применяют её.
2. Вручную — поменять активный `return require(...)` в
   `lua/themes/palette.lua` и сохранить файл.

### Как добавить палитру

1. Создать `lua/themes/palettes/<схема>.lua` с теми же именами токенов,
   что у `nord.lua`.
2. Прописать `return require("themes.palettes.<схема>")` в
   `lua/themes/palette.lua`.

После этого схема станет доступна и общему переключателю тем.

## Проверка

Загрузка темы без интерфейса:

```bash
nvim --headless -u NONE --cmd 'set rtp+=~/.config/nvim' \
  -c 'lua require("themes").load(); print(vim.g.colors_name)' -c 'qa'
```

Полный старт конфигурации:

```bash
nvim --headless -i NONE \
  -c 'lua print(vim.g.colors_name, vim.inspect(vim.api.nvim_get_hl(0, { name = "Normal" })))' -c 'qa!'
```
