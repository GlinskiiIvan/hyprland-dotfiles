import re
from collections import Counter, defaultdict

# Основная роль пакета: (группа, подкатегория)
M = {
'hyprland': ('gui','Рабочий стол'), 'hyprlock': ('gui','Рабочий стол'), 'uwsm': ('gui','Рабочий стол'),
'waybar': ('gui','Рабочий стол'), 'rofi': ('gui','Рабочий стол'), 'kitty': ('gui','Рабочий стол'),
'dunst': ('gui','Рабочий стол'), 'network-manager-applet': ('gui','Рабочий стол'),
'polkit-kde-agent': ('gui','Рабочий стол'), 'xdg-desktop-portal-hyprland': ('gui','Рабочий стол'),
'xdg-desktop-portal-gtk': ('gui','Рабочий стол'), 'dolphin': ('gui','Рабочий стол'),
'qt6ct': ('gui','Рабочий стол'), 'qt6-wayland': ('gui','Рабочий стол'), 'qt6-svg': ('gui','Рабочий стол'),
'qt6-5compat': ('gui','Рабочий стол'), 'sddm': ('gui','Рабочий стол'), 'libnotify': ('gui','Рабочий стол'),
'gtk3': ('gui','Рабочий стол'), 'libxt': ('gui','Рабочий стол'),
'gimp': ('gui','Приложения'), 'keepassxc': ('gui','Приложения'), 'obs-studio': ('gui','Приложения'),
'pitivi': ('gui','Приложения'), 'obsidian': ('gui','Приложения'), 'dbeaver': ('gui','Приложения'),
'libreoffice-fresh': ('gui','Приложения'), 'libreoffice-fresh-ru': ('gui','Приложения'),
'beekeeper-studio-bin': ('gui','Приложения'), 'insomnia-bin': ('gui','Приложения'),
'onlyoffice-bin': ('gui','Приложения'), 'localsend-bin': ('gui','Приложения'),
'portproton': ('gui','Приложения'), 'mpv': ('gui','Приложения'), 'zathura': ('gui','Приложения'),
'imv': ('gui','Приложения'),
'zathura-pdf-mupdf': ('gui','Приложения'),
'ttf-opensans': ('gui','Шрифты'), 'ttf-meslo-nerd': ('gui','Шрифты'),
'neovim': ('tui','Файлы и система'), 'nano': ('tui','Файлы и система'), 'yazi': ('tui','Файлы и система'),
'tmux': ('tui','Файлы и система'), 'fzf': ('tui','Файлы и система'), 'atuin': ('tui','Файлы и система'),
'btop': ('tui','Файлы и система'), 'bottom': ('tui','Файлы и система'), 'htop': ('tui','Файлы и система'),
'nvtop': ('tui','Файлы и система'), 'lnav': ('tui','Файлы и система'), 'ncdu': ('tui','Файлы и система'),
'lazygit': ('tui','Файлы и система'), 'lazydocker': ('tui','Файлы и система'),
'bandwhich': ('tui','Сеть'), 'mtr': ('tui','Сеть'), 'gping': ('tui','Сеть'), 'termshark': ('tui','Сеть'),
'cmus': ('tui','Медиа'),
'visidata': ('tui','Данные и БД'), 'lazysql-bin': ('tui','Данные и БД'), 'litecli': ('tui','Данные и БД'),
'2048-tui': ('tui','Игры'), 'setrixtui': ('tui','Игры'),
'sudo': ('utils','Система и сервисы'), 'gawk': ('utils','Система и сервисы'), 'procps-ng': ('utils','Система и сервисы'),
'networkmanager': ('utils','Система и сервисы'), 'wpa_supplicant': ('utils','Система и сервисы'),
'pipewire': ('utils','Система и сервисы'), 'pipewire-pulse': ('utils','Система и сервисы'),
'pipewire-alsa': ('utils','Система и сервисы'), 'pipewire-jack': ('utils','Система и сервисы'),
'wireplumber': ('utils','Система и сервисы'), 'gst-plugin-pipewire': ('utils','Система и сервисы'),
'libpulse': ('utils','Система и сервисы'), 'bluez': ('utils','Система и сервисы'),
'bluez-utils': ('utils','Система и сервисы'), 'xdg-utils': ('utils','Система и сервисы'),
'brightnessctl': ('utils','Система и сервисы'), 'playerctl': ('utils','Система и сервисы'),
'nss': ('utils','Система и сервисы'), 'dbus-glib': ('utils','Система и сервисы'),
'wl-clipboard': ('utils','Система и сервисы'), 'lm_sensors': ('utils','Система и сервисы'),
'duf': ('utils','Система и сервисы'), 'fastfetch': ('utils','Система и сервисы'),
'docker': ('utils','Система и сервисы'), 'docker-compose': ('utils','Система и сервисы'),
'docker-buildx': ('utils','Система и сервисы'),
'git': ('utils','Разработка и языки'), 'base-devel': ('utils','Разработка и языки'),
'python': ('utils','Разработка и языки'), 'go': ('utils','Разработка и языки'),
'nodejs': ('utils','Разработка и языки'), 'rust': ('utils','Разработка и языки'),
'jre-openjdk': ('utils','Разработка и языки'), 'perl': ('utils','Разработка и языки'),
'lua': ('utils','Разработка и языки'), 'luajit': ('utils','Разработка и языки'),
'clang': ('utils','Разработка и языки'), 'gcc': ('utils','Разработка и языки'),
'npm': ('utils','Разработка и языки'), 'corepack': ('utils','Разработка и языки'),
'python-pip': ('utils','Разработка и языки'), 'android-tools': ('utils','Разработка и языки'),
'android-udev': ('utils','Разработка и языки'), 'cloc': ('utils','Разработка и языки'),
'gdb': ('utils','Разработка и языки'), 'zsh': ('utils','Разработка и языки'),
'tar': ('utils','Файлы, архивы, поиск'), 'xz': ('utils','Файлы, архивы, поиск'),
'lsd': ('utils','Файлы, архивы, поиск'), 'bat': ('utils','Файлы, архивы, поиск'),
'fd': ('utils','Файлы, архивы, поиск'), 'ripgrep-all': ('utils','Файлы, архивы, поиск'),
'trash-cli': ('utils','Файлы, архивы, поиск'), 'zoxide': ('utils','Файлы, архивы, поиск'),
'unzip': ('utils','Файлы, архивы, поиск'), 'zip': ('utils','Файлы, архивы, поиск'),
'file': ('utils','Файлы, архивы, поиск'), '7zip': ('utils','Файлы, архивы, поиск'),
'rar': ('utils','Файлы, архивы, поиск'), 'jq': ('utils','Файлы, архивы, поиск'),
'yq': ('utils','Файлы, архивы, поиск'), 'hexyl': ('utils','Файлы, архивы, поиск'),
'ripgrep': ('utils','Файлы, архивы, поиск'), 'dust': ('utils','Файлы, архивы, поиск'),
'curl': ('utils','Сеть и загрузка'), 'wget': ('utils','Сеть и загрузка'),
'aria2': ('utils','Сеть и загрузка'), 'dog': ('utils','Сеть и загрузка'),
'nmap': ('utils','Сеть и загрузка'), 'wireguard-tools': ('utils','Сеть и загрузка'),
'ffmpeg': ('utils','Документы и медиа'), 'yt-dlp': ('utils','Документы и медиа'),
'mediainfo': ('utils','Документы и медиа'), 'perl-image-exiftool': ('utils','Документы и медиа'),
'poppler': ('utils','Документы и медиа'), 'poppler-data': ('utils','Документы и медиа'),
'pandoc-cli': ('utils','Документы и медиа'), 'texlive-latexextra': ('utils','Документы и медиа'),
'texlive-binextra': ('utils','Документы и медиа'), 'texlive-fontsrecommended': ('utils','Документы и медиа'),
'texlive-langcyrillic': ('utils','Документы и медиа'), 'texlive-xetex': ('utils','Документы и медиа'),
'typst': ('utils','Документы и медиа'), 'tesseract': ('utils','Документы и медиа'),
'tesseract-data-eng': ('utils','Документы и медиа'), 'tesseract-data-rus': ('utils','Документы и медиа'),
'chafa': ('utils','Документы и медиа'), 'hyprshot': ('utils','Документы и медиа'),
'grim': ('utils','Документы и медиа'), 'imagemagick': ('utils','Документы и медиа'),
'resvg': ('utils','Документы и медиа'), 'jpegoptim': ('utils','Документы и медиа'),
'oxipng': ('utils','Документы и медиа'), 'slurp': ('utils','Документы и медиа'),
'task': ('utils','Продуктивность и данные'), 'timew': ('utils','Продуктивность и данные'),
'csvkit': ('utils','Продуктивность и данные'),
'postgresql': ('utils','Серверы'), 'samba': ('utils','Серверы'), 'valkey': ('utils','Серверы'),
'pokemon-colorscripts-git': ('utils','Разное'),
}

text = open('docs/starter.md', encoding='utf-8').read()
secs = re.findall(r'^### (\w+)\.txt — .*?\((\d+)\)\n\n\| Пакет \| Краткое описание \|\n\|---\|---\|\n((?:\|.*\n)+)', text, re.M)
desc = {}
for sec, n, body in secs:
    for line in body.strip().splitlines():
        m = re.match(r'\| `([^`]+)` \| (.*?) \|$', line)
        if m:
            desc[m.group(1)] = (sec, m.group(2))
allp = set(desc)
assert allp == set(M), (sorted(allp - set(M)), sorted(set(M) - allp))

group_names = {'gui':'GUI', 'tui':'TUI', 'utils':'Utils'}
group_order = ['gui','tui','utils']
subcat_order = {
 'gui': ['Рабочий стол','Приложения','Шрифты'],
 'tui': ['Файлы и система','Сеть','Данные и БД','Медиа','Игры'],
 'utils': ['Система и сервисы','Разработка и языки','Файлы, архивы, поиск','Сеть и загрузка','Документы и медиа','Продуктивность и данные','Серверы','Разное'],
}
counts = Counter(c for c,_ in M.values())
subcounts = Counter((c,s) for c,s in M.values())
total = len(M)
rows = defaultdict(lambda: defaultdict(list))
for p,(cat,sub) in M.items():
    sec, d = desc[p]
    rows[cat][sub].append((p,sec,d))
for cat in rows:
    for sub in rows[cat]:
        rows[cat][sub].sort(key=lambda x:x[0].lower())

def ts(s):
    return '"' + s.replace('\\','\\\\').replace('"','\\"') + '"'

def clean(s):
    return s.replace('`','')

def ptable_call(items):
    lines = ['#ptable(']
    for p,sec,d in items:
        lines.append(f'  pkg({ts(p)}), {ts(sec + ".txt")}, {ts(clean(d))},')
    lines.append(')')
    return '\n'.join(lines)

preamble = r'''#set document(title: "Hyprland starter: пакеты по типам интерфейса", author: "Анализ репозитория dotfiles")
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

summary_lines = []
for cat in group_order:
    for sub in subcat_order[cat]:
        summary_lines.append(f'  [{group_names[cat]}], [{sub}], [{subcounts[(cat, sub)]}],')
summary_table = f'''#table(
  columns: (auto, 1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 {{ rgb("#eaf1f8") }} else {{ white }},
  table.header([*Группа*], [*Подкатегория*], [*Пакетов*]),
{chr(10).join(summary_lines)}
)'''

head = f'''#block(fill: navy, inset: 18pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 8pt)[АНАЛИЗ ПАКЕТОВ СТАРТЕРА]
  #v(4pt)
  #text(fill: white, size: 25pt, weight: "bold")[Hyprland starter]
  #v(2pt)
  #text(fill: soft, size: 14pt)[GUI · TUI · терминальные утилиты]
  #v(8pt)
  #text(fill: soft, size: 9pt)[Все {total} package-записей · по состоянию на 29 декабря 2026 г.]
]

#v(10pt)

Отчёт классифицирует весь набор пакетов стартера по типу интерфейса. Источник — файлы `packages/*.txt` и каталог из `docs/starter.md`. Каждый пакет отнесён к одной основной группе; подкатегории внутри групп нужны для навигации.

#v(4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 8pt,
  stat([{total}], [всего записей], navy),
  stat([{counts['gui']}], [GUI / рабочий стол], rgb("#3568a8")),
  stat([{counts['tui']}], [TUI], rgb("#2f8a63")),
  stat([{counts['utils']}], [терминальные utils], rgb("#a86b2d")),
)

#v(10pt)
== Как читалось

*GUI* — графические приложения, компоненты рабочего стола, GUI-библиотеки и шрифты.  
*TUI* — терминальные приложения с полноэкранным или интерактивным псевдографическим интерфейсом.  
*Utils* — CLI-утилиты, компиляторы и тулчейны, серверные пакеты, библиотеки и системные сервисы без собственного GUI/TUI. Это самая широкая группа: она включает не только интерактивные команды.

Границы проведены по основному способу использования в стартере. `fzf`, `atuin`, `litecli` и `mtr` отнесены к TUI как интерактивные терминальные интерфейсы. `gtk3`, `libxt`, `libnotify`, `zathura-pdf-mupdf` и шрифты отнесены к GUI как части графического стека. `pipewire`, `networkmanager`, `bluez`, `docker` и другие сервисы отнесены к Utils.

#v(4pt)
*Итог по группам.* Из {total} записей: {counts['gui']} GUI ({counts['gui']/total*100:.1f}%), {counts['tui']} TUI ({counts['tui']/total*100:.1f}%) и {counts['utils']} терминальных utils ({counts['utils']/total*100:.1f}%).

#v(8pt)
*Структура подкатегорий.*
#v(3pt)
{summary_table}

#pagebreak()
'''

body = ''
for cat in group_order:
    body += f'= {group_names[cat]} — пакетов: {counts[cat]}\n\n'
    for sub in subcat_order[cat]:
        items = rows[cat].get(sub, [])
        if not items:
            continue
        body += f'== {sub} — {subcounts[(cat, sub)]}\n\n'
        body += ptable_call(items) + '\n\n'
    body += '#pagebreak()\n'
body = body.rsplit('#pagebreak()', 1)[0]

tail = f'''
#v(8pt)
= Выводы

- Больше половины набора — {counts['utils']} из {total} пакетов ({counts['utils']/total*100:.1f}%) — относится к терминальным утилитам, тулчейнам, серверам, библиотекам и системным сервисам.
- GUI-слой: {counts['gui']} пакетов, из них {subcounts[('gui','Рабочий стол')]} компонентов рабочего стола, {subcounts[('gui','Приложения')]} приложений и {subcounts[('gui','Шрифты')]} шрифта. Это самая заметная пользовательская часть, но не большинство списка.
- TUI: {counts['tui']} пакета, преимущественно файловые и системные инструменты ({subcounts[('tui','Файлы и система')]}), сетевые мониторы ({subcounts[('tui','Сеть')]}), клиенты данных и БД ({subcounts[('tui','Данные и БД')]}), игры ({subcounts[('tui','Игры')]}) и аудиоплеер ({subcounts[('tui','Медиа')]}).
- В Utils больше всего системных и сервисных пакетов ({subcounts[('utils','Система и сервисы')]}), затем идут разработка и языки ({subcounts[('utils','Разработка и языки')]}), документы и медиа ({subcounts[('utils','Документы и медиа')]}), файлы/архивы/поиск ({subcounts[('utils','Файлы, архивы, поиск')]}).
- Практический вывод: стартер в основном автоматизирует CLI-инфраструктуру и рабочие тулчейны; графических приложений и TUI-инструментов в нём существенно меньше.

#v(8pt)
#block(fill: soft, inset: 12pt, radius: 4pt)[
  #text(size: 8pt, fill: muted)[Сводка подготовлена по состоянию репозитория на 29 декабря 2026 г. Классификация — редакторская: один пакет может выполнять несколько ролей, поэтому в отчёте указана основная роль в рамках стартера.]
]
'''

open('reports/package_interface_report_2026-12-29.typ','w',encoding='utf-8').write(preamble + '\n' + head + '\n' + body + tail)
print('counts:', counts)
print('subcounts:', subcounts)
