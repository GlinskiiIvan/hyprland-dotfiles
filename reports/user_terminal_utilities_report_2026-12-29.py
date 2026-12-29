import ast, re
from collections import Counter, defaultdict

# Берём исходную классификацию из первого отчёта, чтобы не дублировать её.
old_src = open('reports/package_interface_report_2026-12-29.py', encoding='utf-8').read()
old_tree = ast.parse(old_src)
old_M = None
for node in old_tree.body:
    if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == 'M' for t in node.targets):
        old_M = ast.literal_eval(node.value)
        break
assert old_M is not None

EXCLUDED = {
    'Языки, компиляторы и рантаймы': ['python','go','nodejs','rust','jre-openjdk','perl','lua','luajit','clang','gcc'],
    'Сборка AUR': ['base-devel'],
    'Системные сервисы и демоны': ['networkmanager','wpa_supplicant','pipewire','pipewire-pulse','pipewire-alsa','pipewire-jack','wireplumber','bluez','bluez-utils'],
    'Библиотеки-зависимости': ['nss','dbus-glib','libpulse','gst-plugin-pipewire'],
    'Серверные пакеты': ['postgresql','samba','valkey'],
    'Данные и udev-правила': ['android-udev','poppler-data','tesseract-data-eng','tesseract-data-rus'],
}
excluded_names = {p for group in EXCLUDED.values() for p in group}
utils = {p: v for p, v in old_M.items() if v[0] == 'utils'}
included = {p: v for p, v in utils.items() if p not in excluded_names}
assert len(utils) == 101, len(utils)
assert len(included) == 70, len(included)
assert set(utils) - set(included) == excluded_names

text = open('docs/starter.md', encoding='utf-8').read()
secs = re.findall(r'^### (\w+)\.txt — .*?\((\d+)\)\n\n\| Пакет \| Краткое описание \|\n\|---\|---\|\n((?:\|.*\n)+)', text, re.M)
desc = {}
for sec, n, body in secs:
    for line in body.strip().splitlines():
        m = re.match(r'\| `([^`]+)` \| (.*?) \|$', line)
        if m:
            desc[m.group(1)] = (sec, m.group(2))

SECTIONS = [
    ('Файлы, архивы и поиск', 'Файлы, архивы, поиск'),
    ('Сеть и загрузка', 'Сеть и загрузка'),
    ('Документы, медиа и графика', 'Документы и медиа'),
    ('Система и контейнеры', 'Система и сервисы'),
    ('Разработка и оболочка', 'Разработка и языки'),
    ('Продуктивность и данные', 'Продуктивность и данные'),
    ('Оформление', 'Разное'),
]
rows = defaultdict(list)
for p, (cat, sub) in included.items():
    sec, d = desc[p]
    rows[sub].append((p, sec, d))
for sub in rows:
    rows[sub].sort(key=lambda x: x[0].lower())

section_counts = {title: len(rows[old]) for title, old in SECTIONS}
assert sum(section_counts.values()) == len(included)
section_sizes = sorted(section_counts.items(), key=lambda item: item[1], reverse=True)
exclusion_counts = {name: len(pkgs) for name, pkgs in EXCLUDED.items()}

def ts(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

def clean(s):
    return s.replace('`', '')

def ptable_call(items):
    lines = ['#ptable(']
    for p, sec, d in items:
        lines.append(f'  pkg({ts(p)}), {ts(sec + ".txt")}, {ts(clean(d))},')
    lines.append(')')
    return '\n'.join(lines)

preamble = r'''#set document(title: "Пользовательские терминальные утилиты Hyprland starter", author: "Анализ репозитория dotfiles")
#set page(paper: "a4", margin: (x: 14mm, y: 15mm), numbering: "1 / 1")
#set text(font: ("DejaVu Sans",), size: 8.8pt, lang: "ru", hyphenate: true)
#set par(leading: 0.55em, justify: true)

#let navy = rgb("#1f3a5f")
#let teal = rgb("#2a7f8f")
#let ink = rgb("#25313d")
#let muted = rgb("#5f6f7e")
#let line = rgb("#c9d6e3")
#let soft = rgb("#eef3f8")

#show heading.where(level: 1): it => block(above: 14pt, below: 7pt, text(size: 17pt, weight: "bold", fill: navy, it.body))
#show heading.where(level: 2): it => block(above: 10pt, below: 4pt, text(size: 11.5pt, weight: "bold", fill: teal, it.body))

#let pkg(s) = raw(s)
#let stat(n, label, color) = box(
  width: 100%, fill: color.lighten(88%), inset: 10pt, radius: 4pt,
  stroke: 0.4pt + color.lighten(55%),
  stack(dir: ttb, spacing: 2pt,
    text(size: 22pt, weight: "bold", fill: color, n),
    text(size: 7.2pt, fill: muted, label),
  )
)
#let ptable(..cells) = table(
  columns: (auto, auto, 1fr),
  inset: (x: 4pt, y: 3pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Пакет*], [*Файл*], [*Назначение*]),
  ..cells
)
'''

excl_lines = []
for name, n in exclusion_counts.items():
    excl_lines.append(f'  [{name}], [{n}],')
excl_table = f'''#table(
  columns: (1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 {{ rgb("#eaf1f8") }} else {{ white }},
  table.header([*Что не вошло*], [*Пакетов*]),
{chr(10).join(excl_lines)}
)'''

summary_lines = []
for title, old in SECTIONS:
    summary_lines.append(f'  [{title}], [{section_counts[title]}],')
summary_table = f'''#table(
  columns: (1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 {{ rgb("#eaf1f8") }} else {{ white }},
  table.header([*Категория*], [*Утилит*]),
{chr(10).join(summary_lines)}
)'''

head = f'''#block(fill: navy, inset: 18pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 8pt)[ПОЛЬЗОВАТЕЛЬСКИЙ CLI]
  #v(4pt)
  #text(fill: white, size: 25pt, weight: "bold")[Терминальные утилиты]
  #v(2pt)
  #text(fill: soft, size: 14pt)[{len(included)} команд, которые запускает пользователь]
  #v(8pt)
  #text(fill: soft, size: 9pt)[По состоянию на 29 декабря 2026 г.]
]

#v(10pt)

Это уточнение первого отчёта: из группы Utils (пакетов: {len(utils)}) отобраны {len(included)} пользовательских CLI-утилит. В отчёт не входят GUI- и TUI-приложения — они разобраны в первом отчёте — а также компиляторы, рантаймы, build-тулчейн, библиотеки-зависимости, системные сервисы и серверные пакеты.

#v(4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 8pt,
  stat([{len(included)}], [утилит в отчёте], navy),
  stat([{len(SECTIONS)}], [категорий], rgb("#3568a8")),
  stat([{sum(exclusion_counts.values())}], [исключено из Utils], rgb("#a86b2d")),
  stat([{len(utils)}], [всего в Utils], rgb("#2f8a63")),
)

#v(10pt)
*Что не вошло.* В группе Utils (пакетов: {len(utils)}) исключены {sum(exclusion_counts.values())}: языки, компиляторы и рантаймы; `base-devel`; системные сервисы и демоны; библиотеки-зависимости; серверные пакеты; данные, udev-правила и языковые пакеты OCR.

#v(3pt)
{excl_table}

#v(8pt)
*Структура отчёта.*

#v(3pt)
{summary_table}

#pagebreak()
'''

body = ''
for title, old in SECTIONS:
    items = rows.get(old, [])
    if not items:
        continue
    body += f'= {title} — {len(items)}\n\n'
    body += ptable_call(items) + '\n\n'
body = body.rsplit('#pagebreak()', 1)[0]

tail = f'''
#v(8pt)
= Коротко

- {len(included)} утилит распределены по {len(SECTIONS)} категориям; это только те команды из Utils, которые пользователь запускает сам.
- Самая большая категория — {section_sizes[0][0].lower()} ({section_sizes[0][1]}), затем {section_sizes[1][0].lower()} ({section_sizes[1][1]}) и {section_sizes[2][0].lower()} ({section_sizes[2][1]}).
- Разработка представлена только пользовательскими CLI-инструментами (git, npm, docker и др.); компиляторы, языковые рантаймы и `base-devel` в отчёт не включены.
- Если нужны команды вроде `nmcli`, `bluetoothctl`, `wpctl` или `psql`, их можно добавить отдельно: сейчас пакеты с этими демонами и серверами исключены как инфраструктура.

#v(8pt)
#block(fill: soft, inset: 12pt, radius: 4pt)[
  #text(size: 8pt, fill: muted)[Отчёт подготовлен по состоянию репозитория на 29 декабря 2026 г. Классификация — редакторская и ориентирована на повседневное использование в терминале.]
]
'''

open('reports/user_terminal_utilities_report_2026-12-29.typ','w',encoding='utf-8').write(preamble + '\n' + head + '\n' + body + tail)
print('included:', len(included), 'sections:', section_counts, 'excluded:', exclusion_counts)
