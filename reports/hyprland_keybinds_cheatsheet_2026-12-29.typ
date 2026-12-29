#set document(title: "Шпаргалка: горячие клавиши Hyprland", author: "Конфигурация dotfiles")
#set page(paper: "a4", margin: (x: 13mm, y: 14mm), numbering: "1 / 1")
#set text(font: ("DejaVu Sans",), size: 9pt, lang: "ru", hyphenate: true)
#set par(leading: 0.5em, justify: true)

#let navy = rgb("#142d44")
#let teal = rgb("#1bae9f")
#let ink = rgb("#25313d")
#let muted = rgb("#5f6f7e")
#let line = rgb("#c9d6e3")
#let soft = rgb("#eef3f8")

#show heading.where(level: 1): it => block(above: 12pt, below: 5pt, text(size: 15pt, weight: "bold", fill: navy, it.body))
#show heading.where(level: 2): it => block(above: 10pt, below: 4pt, text(size: 12pt, weight: "bold", fill: teal, it.body))

#let key(s) = box(fill: soft, stroke: 0.35pt + line, radius: 2pt, inset: (x: 3pt, y: 1.5pt), raw(s))
#let bindrow(keys, action) = (key(keys), action)


#block(fill: navy, inset: 18pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 8pt)[ШПАРГАЛКА]
  #v(4pt)
  #text(fill: white, size: 25pt, weight: "bold")[Горячие клавиши Hyprland]
  #v(2pt)
  #text(fill: soft, size: 12pt)[Все бинды из configs/hypr/hyprland.lua]
  #v(8pt)
  #text(fill: soft, size: 9pt)[mainMod = SUPER (клавиша Windows) · 61 бинд · 5 групп]
]

#v(10pt)
В конфигурации `configs/hypr/hyprland.lua` основной модификатор — *SUPER* (клавиша Windows). Бинды выполняются через `hl.bind`; команды, отмеченные #raw("locked = true"), срабатывают и на экране блокировки. Для групп `← / → / ↑ / ↓` перечислены все четыре направления.

#v(8pt)

== 1. Приложения и меню — 7

#table(
  columns: (0.36fr, 0.64fr),
  inset: (x: 4pt, y: 2.2pt),
  stroke: 0.25pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Клавиши*], [*Действие*]),
  key("SUPER + Q"), [Открыть терминал — #raw("kitty")],
  key("SUPER + E"), [Открыть файловый менеджер — #raw("dolphin")],
  key("SUPER + R"), [Меню запуска приложений — #raw("rofi -show drun")],
  key("SUPER + L"), [Лаунчер — #raw("rofi/scripts/launcher/main.sh")],
  key("SUPER + P"), [Меню питания — #raw("rofi/scripts/powermenu/main.sh")],
  key("SUPER + T"), [Переключатель тем — #raw("rofi/scripts/theme-switcher/main.sh")],
  key("SUPER + M"), [Выйти из Hyprland: #raw("hyprshutdown"), иначе dispatch exit],
)

== 2. Окна и раскладка — 17

#table(
  columns: (0.36fr, 0.64fr),
  inset: (x: 4pt, y: 2.2pt),
  stroke: 0.25pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Клавиши*], [*Действие*]),
  key("SUPER + C"), [Закрыть активное окно],
  key("SUPER + V"), [Переключить плавающий режим активного окна],
  key("SUPER + J"), [Переключить split в dwindle — #raw("togglesplit")],
  key("SUPER + ← / → / ↑ / ↓"), [Перевести фокус на соседнее окно в направлении],
  key("SUPER + SHIFT + ← / → / ↑ / ↓"), [Обменять активное окно с соседним (swap)],
  key("SUPER + CTRL + ← / → / ↑ / ↓"), [Изменить размер активного окна на 20 px (с повтором при удержании)],
  key("SUPER + ЛКМ + перетаскивание"), [Переместить окно мышью],
  key("SUPER + ПКМ + перетаскивание"), [Изменить размер окна мышью],
)

== 3. Рабочие столы — 24

#table(
  columns: (0.36fr, 0.64fr),
  inset: (x: 4pt, y: 2.2pt),
  stroke: 0.25pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Клавиши*], [*Действие*]),
  key("SUPER + 1…9, SUPER + 0"), [Переключиться на workspace 1…10 (клавиша 0 — десятый)],
  key("SUPER + SHIFT + 1…9, SUPER + SHIFT + 0"), [Переместить активное окно на workspace 1…10],
  key("SUPER + S"), [Переключить special workspace #raw("magic")],
  key("SUPER + SHIFT + M"), [Переместить активное окно на special workspace #raw("magic")],
  key("SUPER + колесо вниз"), [Переключиться на следующий существующий workspace (#raw("e+1"))],
  key("SUPER + колесо вверх"), [Переключиться на предыдущий существующий workspace (#raw("e-1"))],
)

== 4. Скриншоты — 3

#table(
  columns: (0.36fr, 0.64fr),
  inset: (x: 4pt, y: 2.2pt),
  stroke: 0.25pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Клавиши*], [*Действие*]),
  key("Print"), [Полноэкранный снимок — #raw("rofi/scripts/screenshot/full.sh")],
  key("SUPER + Print"), [Выбор окна — #raw("rofi/scripts/screenshot/window.sh")],
  key("SUPER + SHIFT + S"), [Меню скриншотов — #raw("rofi/scripts/screenshot/main.sh")],
)

== 5. Мультимедиа и железо — 10

#table(
  columns: (0.36fr, 0.64fr),
  inset: (x: 4pt, y: 2.2pt),
  stroke: 0.25pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Клавиши*], [*Действие*]),
  key("XF86AudioRaiseVolume"), [Громкость +5% — #raw("wpctl"), верхний предел 1],
  key("XF86AudioLowerVolume"), [Громкость −5% — #raw("wpctl")],
  key("XF86AudioMute"), [Переключить mute на sinks — #raw("wpctl")],
  key("XF86AudioMicMute"), [Переключить mute на источниках — #raw("wpctl")],
  key("XF86MonBrightnessUp"), [Яркость +5% — #raw("brightnessctl -e4 -n2")],
  key("XF86MonBrightnessDown"), [Яркость −5% — #raw("brightnessctl -e4 -n2")],
  key("XF86AudioNext"), [Следующий трек — #raw("playerctl next")],
  key("XF86AudioPause"), [Play/pause — #raw("playerctl play-pause")],
  key("XF86AudioPlay"), [Play/pause — #raw("playerctl play-pause")],
  key("XF86AudioPrev"), [Предыдущий трек — #raw("playerctl previous")],
)

#v(4pt)
#block(fill: soft, inset: 10pt, radius: 4pt)[
  #text(size: 8pt, fill: muted)[*Примечания.* `SUPER + SHIFT + S` занят меню скриншотов, поэтому special workspace вынесен на `SUPER + SHIFT + M`. Бинд `SUPER + P` для pseudo-режима закомментирован — на нём висит меню питания. Медиа-клавиши и изменение размера с `repeating = true` поддерживают удержание. Команды `playerctl`, `brightnessctl`, `wpctl` и `rofi` должны быть установлены; после правки конфига выполните `hyprctl reload`.]
]
