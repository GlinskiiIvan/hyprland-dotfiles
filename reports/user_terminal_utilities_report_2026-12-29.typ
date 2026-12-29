#set document(title: "Пользовательские терминальные утилиты Hyprland starter", author: "Анализ репозитория dotfiles")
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

#block(fill: navy, inset: 18pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 8pt)[ПОЛЬЗОВАТЕЛЬСКИЙ CLI]
  #v(4pt)
  #text(fill: white, size: 25pt, weight: "bold")[Терминальные утилиты]
  #v(2pt)
  #text(fill: soft, size: 14pt)[70 команд, которые запускает пользователь]
  #v(8pt)
  #text(fill: soft, size: 9pt)[По состоянию на 29 декабря 2026 г.]
]

#v(10pt)

Это уточнение первого отчёта: из группы Utils (пакетов: 101) отобраны 70 пользовательских CLI-утилит. В отчёт не входят GUI- и TUI-приложения — они разобраны в первом отчёте — а также компиляторы, рантаймы, build-тулчейн, библиотеки-зависимости, системные сервисы и серверные пакеты.

#v(4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 8pt,
  stat([70], [утилит в отчёте], navy),
  stat([7], [категорий], rgb("#3568a8")),
  stat([31], [исключено из Utils], rgb("#a86b2d")),
  stat([101], [всего в Utils], rgb("#2f8a63")),
)

#v(10pt)
*Что не вошло.* В группе Utils (пакетов: 101) исключены 31: языки, компиляторы и рантаймы; `base-devel`; системные сервисы и демоны; библиотеки-зависимости; серверные пакеты; данные, udev-правила и языковые пакеты OCR.

#v(3pt)
#table(
  columns: (1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Что не вошло*], [*Пакетов*]),
  [Языки, компиляторы и рантаймы], [10],
  [Сборка AUR], [1],
  [Системные сервисы и демоны], [9],
  [Библиотеки-зависимости], [4],
  [Серверные пакеты], [3],
  [Данные и udev-правила], [4],
)

#v(8pt)
*Структура отчёта.*

#v(3pt)
#table(
  columns: (1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Категория*], [*Утилит*]),
  [Файлы, архивы и поиск], [18],
  [Сеть и загрузка], [6],
  [Документы, медиа и графика], [21],
  [Система и контейнеры], [13],
  [Разработка и оболочка], [8],
  [Продуктивность и данные], [3],
  [Оформление], [1],
)

#pagebreak()

= Файлы, архивы и поиск — 18

#ptable(
  pkg("7zip"), "cli.txt", "Архиватор 7-Zip; нужен Yazi для работы с архивами.",
  pkg("bat"), "cli.txt", "Просмотр файлов с подсветкой синтаксиса.",
  pkg("dust"), "monitoring.txt", "Анализ размера каталогов.",
  pkg("fd"), "cli.txt", "Быстрый поиск файлов.",
  pkg("file"), "cli.txt", "Определение типа файла; требуется Yazi.",
  pkg("hexyl"), "cli.txt", "Hex-просмотрщик файлов.",
  pkg("jq"), "cli.txt", "Обработка JSON.",
  pkg("lsd"), "cli.txt", "Современная замена ls с иконками.",
  pkg("rar"), "aur.txt", "Архиватор RAR; предоставляет unrar.",
  pkg("ripgrep"), "cli.txt", "Быстрый рекурсивный поиск.",
  pkg("ripgrep-all"), "cli.txt", "Поиск по PDF, архивам и документам.",
  pkg("tar"), "base.txt", "Архиватор tar.",
  pkg("trash-cli"), "cli.txt", "Удаление файлов в корзину из CLI.",
  pkg("unzip"), "cli.txt", "Распаковка ZIP-архивов.",
  pkg("xz"), "base.txt", "Сжатие XZ/LZMA.",
  pkg("yq"), "cli.txt", "Обработка YAML/XML/JSON.",
  pkg("zip"), "cli.txt", "Создание и изменение ZIP-архивов.",
  pkg("zoxide"), "cli.txt", "Умное переключение каталогов.",
)

= Сеть и загрузка — 6

#ptable(
  pkg("aria2"), "network.txt", "Многосоединённый загрузчик.",
  pkg("curl"), "base.txt", "HTTP/HTTPS-клиент и загрузчик.",
  pkg("dog"), "network.txt", "DNS-клиент.",
  pkg("nmap"), "network.txt", "Сетевой сканер.",
  pkg("wget"), "base.txt", "Загрузчик файлов из сети по HTTP/HTTPS/FTP.",
  pkg("wireguard-tools"), "network.txt", "WG-утилиты; конфигурация туннеля отдельно.",
)

= Документы, медиа и графика — 21

#ptable(
  pkg("chafa"), "graphics.txt", "Просмотр изображений в терминале.",
  pkg("ffmpeg"), "apps.txt", "Кодеки и утилиты FFmpeg.",
  pkg("grim"), "graphics.txt", "Скриншоты в Wayland.",
  pkg("hyprshot"), "graphics.txt", "Скриншоты окон, областей и мониторов Hyprland; выбор окна мышью.",
  pkg("imagemagick"), "graphics.txt", "Обработка изображений из CLI.",
  pkg("jpegoptim"), "graphics.txt", "Оптимизация JPEG.",
  pkg("mediainfo"), "media.txt", "Информация о медиафайлах.",
  pkg("oxipng"), "graphics.txt", "Оптимизация PNG.",
  pkg("pandoc-cli"), "docs.txt", "Конвертер документов Pandoc.",
  pkg("perl-image-exiftool"), "media.txt", "Чтение и запись EXIF-метаданных.",
  pkg("poppler"), "docs.txt", "PDF-утилиты: pdftotext, pdfinfo и другие.",
  pkg("resvg"), "graphics.txt", "Рендеринг SVG; нужен Yazi для SVG-превью.",
  pkg("slurp"), "graphics.txt", "Выбор области экрана для grim.",
  pkg("tesseract"), "docs.txt", "OCR-движок для распознавания текста.",
  pkg("texlive-binextra"), "docs.txt", "Вспомогательные утилиты TeX Live: latexmk, biber и другие.",
  pkg("texlive-fontsrecommended"), "docs.txt", "Рекомендуемые шрифты TeX Live.",
  pkg("texlive-langcyrillic"), "docs.txt", "Поддержка кириллицы в LaTeX, включая русский язык.",
  pkg("texlive-latexextra"), "docs.txt", "LaTeX и дополнительные пакеты для сборки документов.",
  pkg("texlive-xetex"), "docs.txt", "XeLaTeX для сборки документов с системными шрифтами.",
  pkg("typst"), "docs.txt", "Компилятор Typst для вёрстки документов.",
  pkg("yt-dlp"), "media.txt", "Загрузчик видео и аудио.",
)

= Система и контейнеры — 13

#ptable(
  pkg("brightnessctl"), "hyprland.txt", "Управление яркостью экрана.",
  pkg("docker"), "docker.txt", "Docker Engine.",
  pkg("docker-buildx"), "docker.txt", "Расширенный сборщик Docker Buildx.",
  pkg("docker-compose"), "docker.txt", "Docker Compose v2.",
  pkg("duf"), "monitoring.txt", "Информация о дисках и файловых системах.",
  pkg("fastfetch"), "monitoring.txt", "Информация о системе в терминале.",
  pkg("gawk"), "base.txt", "GNU awk для обработки текста.",
  pkg("lm_sensors"), "monitoring.txt", "Датчики температуры и напряжения.",
  pkg("playerctl"), "hyprland.txt", "Управление медиаплеерами.",
  pkg("procps-ng"), "base.txt", "Утилиты процессов: ps, top, kill.",
  pkg("sudo"), "base.txt", "Запуск команд с правами администратора.",
  pkg("wl-clipboard"), "cli.txt", "Утилиты буфера обмена Wayland; нужны Yazi.",
  pkg("xdg-utils"), "base.txt", "Утилиты xdg-open и другие.",
)

= Разработка и оболочка — 8

#ptable(
  pkg("android-tools"), "dev.txt", "adb, fastboot и другие Android-утилиты.",
  pkg("cloc"), "dev.txt", "Подсчёт строк кода.",
  pkg("corepack"), "dev.txt", "Управление версиями пакетных менеджеров Node.js; pnpm активируется через corepack enable pnpm.",
  pkg("gdb"), "dev.txt", "Отладчик GNU.",
  pkg("git"), "base.txt", "Система контроля версий Git.",
  pkg("npm"), "dev.txt", "Менеджер пакетов Node.js.",
  pkg("python-pip"), "cli.txt", "Пакетный менеджер pip.",
  pkg("zsh"), "apps.txt", "Оболочка Zsh.",
)

= Продуктивность и данные — 3

#ptable(
  pkg("csvkit"), "data.txt", "Утилиты для CSV.",
  pkg("task"), "productivity.txt", "Taskwarrior для управления задачами.",
  pkg("timew"), "productivity.txt", "Timewarrior для учёта времени.",
)

= Оформление — 1

#ptable(
  pkg("pokemon-colorscripts-git"), "aur.txt", "Случайный Pokemon ASCII при старте окна Kitty.",
)


#v(8pt)
= Коротко

- 70 утилит распределены по 7 категориям; это только те команды из Utils, которые пользователь запускает сам.
- Самая большая категория — документы, медиа и графика (21), затем файлы, архивы и поиск (18) и система и контейнеры (13).
- Разработка представлена только пользовательскими CLI-инструментами (git, npm, docker и др.); компиляторы, языковые рантаймы и `base-devel` в отчёт не включены.
- Если нужны команды вроде `nmcli`, `bluetoothctl`, `wpctl` или `psql`, их можно добавить отдельно: сейчас пакеты с этими демонами и серверами исключены как инфраструктура.

#v(8pt)
#block(fill: soft, inset: 12pt, radius: 4pt)[
  #text(size: 8pt, fill: muted)[Отчёт подготовлен по состоянию репозитория на 29 декабря 2026 г. Классификация — редакторская и ориентирована на повседневное использование в терминале.]
]
