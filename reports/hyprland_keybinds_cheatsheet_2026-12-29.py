#!/usr/bin/env python3
"""Собрать шпаргалку по всем биндам Hyprland из configs/hypr/hyprland.lua."""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "reports" / "hyprland_keybinds_cheatsheet_2026-12-29.typ"
DATE = "29 декабря 2026 г."

GROUPS = [
    (
        "Приложения и меню",
        7,
        [
            ("SUPER + Q", 'Открыть терминал — #raw("kitty")'),
            ("SUPER + E", 'Открыть файловый менеджер — #raw("dolphin")'),
            ("SUPER + R", 'Меню запуска приложений — #raw("rofi -show drun")'),
            ("SUPER + L", 'Лаунчер — #raw("rofi/scripts/launcher/main.sh")'),
            ("SUPER + P", 'Меню питания — #raw("rofi/scripts/powermenu/main.sh")'),
            ("SUPER + T", 'Переключатель тем — #raw("rofi/scripts/theme-switcher/main.sh")'),
            ("SUPER + M", 'Выйти из Hyprland: #raw("hyprshutdown"), иначе dispatch exit'),
        ],
    ),
    (
        "Окна и раскладка",
        17,
        [
            ("SUPER + C", "Закрыть активное окно"),
            ("SUPER + V", "Переключить плавающий режим активного окна"),
            ("SUPER + J", 'Переключить split в dwindle — #raw("togglesplit")'),
            ("SUPER + ← / → / ↑ / ↓", "Перевести фокус на соседнее окно в направлении"),
            ("SUPER + SHIFT + ← / → / ↑ / ↓", "Обменять активное окно с соседним (swap)"),
            ("SUPER + CTRL + ← / → / ↑ / ↓", "Изменить размер активного окна на 20 px (с повтором при удержании)"),
            ("SUPER + ЛКМ + перетаскивание", "Переместить окно мышью"),
            ("SUPER + ПКМ + перетаскивание", "Изменить размер окна мышью"),
        ],
    ),
    (
        "Рабочие столы",
        24,
        [
            ("SUPER + 1…9, SUPER + 0", "Переключиться на workspace 1…10 (клавиша 0 — десятый)"),
            ("SUPER + SHIFT + 1…9, SUPER + SHIFT + 0", "Переместить активное окно на workspace 1…10"),
            ("SUPER + S", 'Переключить special workspace #raw("magic")'),
            ("SUPER + SHIFT + M", 'Переместить активное окно на special workspace #raw("magic")'),
            ("SUPER + колесо вниз", 'Переключиться на следующий существующий workspace (#raw("e+1"))'),
            ("SUPER + колесо вверх", 'Переключиться на предыдущий существующий workspace (#raw("e-1"))'),
        ],
    ),
    (
        "Скриншоты",
        3,
        [
            ("Print", 'Полноэкранный снимок — #raw("rofi/scripts/screenshot/full.sh")'),
            ("SUPER + Print", 'Выбор окна — #raw("rofi/scripts/screenshot/window.sh")'),
            ("SUPER + SHIFT + S", 'Меню скриншотов — #raw("rofi/scripts/screenshot/main.sh")'),
        ],
    ),
    (
        "Мультимедиа и железо",
        10,
        [
            ("XF86AudioRaiseVolume", 'Громкость +5% — #raw("wpctl"), верхний предел 1'),
            ("XF86AudioLowerVolume", 'Громкость −5% — #raw("wpctl")'),
            ("XF86AudioMute", 'Переключить mute на sinks — #raw("wpctl")'),
            ("XF86AudioMicMute", 'Переключить mute на источниках — #raw("wpctl")'),
            ("XF86MonBrightnessUp", 'Яркость +5% — #raw("brightnessctl -e4 -n2")'),
            ("XF86MonBrightnessDown", 'Яркость −5% — #raw("brightnessctl -e4 -n2")'),
            ("XF86AudioNext", 'Следующий трек — #raw("playerctl next")'),
            ("XF86AudioPause", 'Play/pause — #raw("playerctl play-pause")'),
            ("XF86AudioPlay", 'Play/pause — #raw("playerctl play-pause")'),
            ("XF86AudioPrev", 'Предыдущий трек — #raw("playerctl previous")'),
        ],
    ),
]
TOTAL = sum(count for _, count, _ in GROUPS)
assert TOTAL == 61, TOTAL

def ts(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'

preamble = r'''#set document(title: "Шпаргалка: горячие клавиши Hyprland", author: "Конфигурация dotfiles")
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
'''

def typst_table(rows: list[tuple[str, str]]) -> str:
    out = [
        "#table(",
        "  columns: (0.36fr, 0.64fr),",
        "  inset: (x: 4pt, y: 2.2pt),",
        "  stroke: 0.25pt + line,",
        "  fill: (x, y) => if y == 0 { rgb(\"#eaf1f8\") } else { white },",
        "  table.header([*Клавиши*], [*Действие*]),",
    ]
    for keys, action in rows:
        out.append(f"  key({ts(keys)}), [{action}],")
    out.append(")")
    return "\n".join(out)

parts = [
    preamble,
    "",
    r'''#block(fill: navy, inset: 18pt, radius: 5pt, width: 100%)[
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
''',
]

for index, (title, count, rows) in enumerate(GROUPS, start=1):
    parts.append(f"== {index}. {title} — {count}")
    parts.append("")
    parts.append(typst_table(rows))
    parts.append("")

parts.append(
    r'''#v(4pt)
#block(fill: soft, inset: 10pt, radius: 4pt)[
  #text(size: 8pt, fill: muted)[*Примечания.* `SUPER + SHIFT + S` занят меню скриншотов, поэтому special workspace вынесен на `SUPER + SHIFT + M`. Бинд `SUPER + P` для pseudo-режима закомментирован — на нём висит меню питания. Медиа-клавиши и изменение размера с `repeating = true` поддерживают удержание. Команды `playerctl`, `brightnessctl`, `wpctl` и `rofi` должны быть установлены; после правки конфига выполните `hyprctl reload`.]
]
''',
)

OUT.write_text("\n".join(parts), encoding="utf-8")
print(f"Typst: {OUT.relative_to(ROOT)} · binds: {TOTAL}")
