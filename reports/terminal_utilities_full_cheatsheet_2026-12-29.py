import runpy
from collections import defaultdict

user = runpy.run_path('reports/terminal_utilities_cheatsheet_2026-12-29.py')
infra = runpy.run_path('reports/infrastructure_utilities_cheatsheet_2026-12-29.py')

user_entries = user['entries']
user_order = user['ORDER']
infra_by_cat = infra['entries_by_cat']
infra_order = infra['CAT_ORDER']

user_by_cat = defaultdict(list)
for e in user_entries:
    user_by_cat[e['section']].append(e)

assert len(user_entries) == 66
assert sum(len(v) for v in infra_by_cat.values()) == 31

user_blocks = len(user_entries)
infra_blocks = sum(len(v) for v in infra_by_cat.values())
utils_packages = len(user['included']) + infra_blocks
total_blocks = user_blocks + infra_blocks
total_categories = len(user_order) + len(infra_order)

all_sections = [(cat, len(user_by_cat[cat]), 'Пользовательский CLI') for cat in user_order]
all_sections += [(cat, len(infra_by_cat[cat]), 'Служебные утилиты') for cat in infra_order]

def ts(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

preamble = r'''#set document(title: "Терминальные утилиты: полная шпаргалка", author: "Анализ репозитория dotfiles")
#set page(paper: "a4", margin: (x: 11mm, y: 12mm), numbering: "1 / 1")
#set text(font: ("DejaVu Sans",), size: 7.8pt, lang: "ru", hyphenate: true)
#set par(leading: 0.45em, justify: true)

#let navy = rgb("#1f3a5f")
#let teal = rgb("#2a7f8f")
#let ink = rgb("#25313d")
#let muted = rgb("#5f6f7e")
#let line = rgb("#c9d6e3")
#let soft = rgb("#eef3f8")

#show heading.where(level: 1): it => block(
  above: 16pt, below: 8pt, width: 100%, fill: navy.lighten(90%), inset: (x: 8pt, y: 6pt), radius: 3pt,
  text(size: 17pt, weight: "bold", fill: navy, it.body)
)
#show heading.where(level: 2): it => block(
  above: 12pt, below: 5pt, text(size: 13.5pt, weight: "bold", fill: teal, it.body)
)

#let cmd(s) = raw(s)
#let stat(n, label, color) = box(
  width: 100%, fill: color.lighten(88%), inset: 10pt, radius: 4pt,
  stroke: 0.4pt + color.lighten(55%),
  stack(dir: ttb, spacing: 2pt,
    text(size: 22pt, weight: "bold", fill: color, n),
    text(size: 7.2pt, fill: muted, label),
  )
)
#let tool(title, note, desc, ..cells) = block(
  breakable: false,
  width: 100%,
  inset: (x: 5pt, y: 4pt),
  stroke: 0.35pt + line,
  radius: 3pt,
  fill: white,
  above: 6pt,
  below: 6pt,
)[
  #text(size: 10.5pt, weight: "bold", fill: navy, raw(title))
  #if note != none [
    #h(5pt)
    #text(size: 6.8pt, fill: muted, note)
  ]
  #v(1pt)
  #text(size: 7.2pt, fill: ink, desc)
  #v(2pt)
  #table(
    columns: (0.38fr, 1fr),
    inset: (x: 3pt, y: 1.8pt),
    stroke: 0.25pt + line,
    fill: (x, y) => if x == 0 { rgb("#f3f8fc") } else { white },
    ..cells
  )
]
'''

summary_lines = []
for cat, n, part in all_sections:
    summary_lines.append(f'  [{part}], [{cat}], [{n}],')
summary_table = f'''#table(
  columns: (auto, 1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 {{ rgb("#eaf1f8") }} else {{ white }},
  table.header([*Часть*], [*Категория*], [*Блоков*]),
{chr(10).join(summary_lines)}
)'''

head = f'''#block(fill: navy, inset: 14pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 7.5pt)[ПОЛНАЯ ШПАРГАЛКА]
  #v(3pt)
  #text(fill: white, size: 23pt, weight: "bold")[Терминальные утилиты]
  #v(1pt)
  #text(fill: soft, size: 11pt)[Пользовательский CLI + служебные утилиты и инфраструктура]
  #v(5pt)
  #text(fill: soft, size: 8pt)[блоков: {total_blocks} · пакетов Utils: {utils_packages} · категорий: {total_categories} · по состоянию на 29 декабря 2026 г.]
]

#v(6pt)
Документ объединяет два предыдущих читшита: пользовательский CLI (блоков: {user_blocks}, пакетов: {len(user['included'])}) и служебные утилиты/инфраструктуру (пакетов: {infra_blocks}). TeX Live показан одной строкой, поэтому пакеты Utils ({utils_packages}) дают {total_blocks} блоков. В каждом блоке слева сценарий, справа команда; полный синтаксис — `команда --help`.

#v(4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 8pt,
  stat([{total_blocks}], [блоков], navy),
  stat([{utils_packages}], [пакетов Utils], rgb("#3568a8")),
  stat([{user_blocks}], [пользовательский CLI], rgb("#2f8a63")),
  stat([{infra_blocks}], [служебные пакеты], rgb("#a86b2d")),
)

#v(8pt)
*Структура.*

#v(3pt)
{summary_table}

#v(6pt)
Сервисы PostgreSQL, Samba и Valkey стартер не включает автоматически — их запускают вручную. Команды с `sudo` требуют прав администратора. У библиотек и data-пакетов может не быть собственной команды; в таких блоках показаны проверочные команды и вызов через связанные утилиты.

'''

def tool_block(e):
    out = f'#tool({ts(e["title"])}, {"none" if e["note"] is None else ts(e["note"])}, {ts(e["purpose"])},\n'
    for scenario, command in e['scenarios']:
        out += f'  {ts(scenario)}, cmd({ts(command)}),\n'
    out += ')\n\n'
    return out

body = f'= Часть 1. Пользовательский CLI — {user_blocks} блоков\n\n'
for cat in user_order:
    items = user_by_cat[cat]
    body += f'== {cat} — {len(items)}\n\n'
    for e in items:
        body += tool_block(e)

body += f'#pagebreak()\n= Часть 2. Служебные утилиты и инфраструктура — пакетов: {infra_blocks}\n\n'
for cat in infra_order:
    items = infra_by_cat[cat]
    body += f'== {cat} — {len(items)}\n\n'
    for e in items:
        body += tool_block(e)

tail = f'''
#v(4pt)
#block(fill: soft, inset: 10pt, radius: 4pt)[
  #text(size: 7.3pt, fill: muted)[TeX Live в части 1 объединяет пакеты: texlive-latexextra, texlive-binextra, texlive-fontsrecommended, texlive-langcyrillic, texlive-xetex. Состав частей соответствует двум предыдущим читшитам: {len(user['included'])} пользовательских пакетов + {infra_blocks} служебных = {utils_packages} пакетов Utils. Сценарии подобраны как типовые; для нестандартных задач смотрите `--help` и документацию конкретной утилиты.]
]
'''

open('reports/terminal_utilities_full_cheatsheet_2026-12-29.typ','w',encoding='utf-8').write(preamble + '\n' + head + body + tail)
print('sections:', len(all_sections), 'blocks:', sum(n for _, n, _ in all_sections))
