#set document(title: "Hyprland starter: пакеты по типам интерфейса", author: "Анализ репозитория dotfiles")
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
  #text(fill: white, size: 8pt)[АНАЛИЗ ПАКЕТОВ СТАРТЕРА]
  #v(4pt)
  #text(fill: white, size: 25pt, weight: "bold")[Hyprland starter]
  #v(2pt)
  #text(fill: soft, size: 14pt)[GUI · TUI · терминальные утилиты]
  #v(8pt)
  #text(fill: soft, size: 9pt)[Все 164 package-записей · по состоянию на 29 декабря 2026 г.]
]

#v(10pt)

Отчёт классифицирует весь набор пакетов стартера по типу интерфейса. Источник — файлы `packages/*.txt` и каталог из `docs/starter.md`. Каждый пакет отнесён к одной основной группе; подкатегории внутри групп нужны для навигации.

#v(4pt)
#grid(columns: (1fr, 1fr, 1fr, 1fr), column-gutter: 8pt,
  stat([164], [всего записей], navy),
  stat([39], [GUI / рабочий стол], rgb("#3568a8")),
  stat([24], [TUI], rgb("#2f8a63")),
  stat([101], [терминальные utils], rgb("#a86b2d")),
)

#v(10pt)
== Как читалось

*GUI* — графические приложения, компоненты рабочего стола, GUI-библиотеки и шрифты.  
*TUI* — терминальные приложения с полноэкранным или интерактивным псевдографическим интерфейсом.  
*Utils* — CLI-утилиты, компиляторы и тулчейны, серверные пакеты, библиотеки и системные сервисы без собственного GUI/TUI. Это самая широкая группа: она включает не только интерактивные команды.

Границы проведены по основному способу использования в стартере. `fzf`, `atuin`, `litecli` и `mtr` отнесены к TUI как интерактивные терминальные интерфейсы. `gtk3`, `libxt`, `libnotify`, `zathura-pdf-mupdf` и шрифты отнесены к GUI как части графического стека. `pipewire`, `networkmanager`, `bluez`, `docker` и другие сервисы отнесены к Utils.

#v(4pt)
*Итог по группам.* Из 164 записей: 39 GUI (23.8%), 24 TUI (14.6%) и 101 терминальных utils (61.6%).

#v(8pt)
*Структура подкатегорий.*
#v(3pt)
#table(
  columns: (auto, 1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Группа*], [*Подкатегория*], [*Пакетов*]),
  [GUI], [Рабочий стол], [20],
  [GUI], [Приложения], [17],
  [GUI], [Шрифты], [2],
  [TUI], [Файлы и система], [14],
  [TUI], [Сеть], [4],
  [TUI], [Данные и БД], [3],
  [TUI], [Медиа], [1],
  [TUI], [Игры], [2],
  [Utils], [Система и сервисы], [26],
  [Utils], [Разработка и языки], [20],
  [Utils], [Файлы, архивы, поиск], [18],
  [Utils], [Сеть и загрузка], [6],
  [Utils], [Документы и медиа], [24],
  [Utils], [Продуктивность и данные], [3],
  [Utils], [Серверы], [3],
  [Utils], [Разное], [1],
)

#pagebreak()

= GUI — пакетов: 39

== Рабочий стол — 20

#ptable(
  pkg("dolphin"), "hyprland.txt", "Файловый менеджер KDE.",
  pkg("dunst"), "hyprland.txt", "Демон уведомлений.",
  pkg("gtk3"), "apps.txt", "Библиотеки GTK3.",
  pkg("hyprland"), "hyprland.txt", "Динамический Wayland-композитор.",
  pkg("hyprlock"), "hyprland.txt", "Экран блокировки Hyprland.",
  pkg("kitty"), "hyprland.txt", "GPU-терминал.",
  pkg("libnotify"), "hyprland.txt", "Отправка уведомлений.",
  pkg("libxt"), "apps.txt", "X11-библиотека Xt.",
  pkg("network-manager-applet"), "base.txt", "Трей-апплет NetworkManager.",
  pkg("polkit-kde-agent"), "base.txt", "Агент Polkit для KDE-приложений.",
  pkg("qt6-5compat"), "hyprland.txt", "Совместимость Qt6 с Qt5.",
  pkg("qt6-svg"), "hyprland.txt", "SVG-модуль Qt6.",
  pkg("qt6-wayland"), "hyprland.txt", "Qt6 для Wayland.",
  pkg("qt6ct"), "hyprland.txt", "Настройка Qt6-приложений.",
  pkg("rofi"), "hyprland.txt", "Лаунчер и переключатель окон.",
  pkg("sddm"), "hyprland.txt", "Экран входа SDDM.",
  pkg("uwsm"), "hyprland.txt", "Менеджер Wayland-сессий.",
  pkg("waybar"), "hyprland.txt", "Панель состояния Wayland.",
  pkg("xdg-desktop-portal-gtk"), "base.txt", "GTK-портал XDG.",
  pkg("xdg-desktop-portal-hyprland"), "base.txt", "Портал XDG для Hyprland.",
)

== Приложения — 17

#ptable(
  pkg("beekeeper-studio-bin"), "aur.txt", "GUI SQL-клиент.",
  pkg("dbeaver"), "database.txt", "GUI-клиент баз данных.",
  pkg("gimp"), "gui.txt", "Растровый графический редактор.",
  pkg("imv"), "graphics.txt", "Лёгкий просмотрщик изображений для Wayland и X11.",
  pkg("insomnia-bin"), "aur.txt", "GUI-клиент для API.",
  pkg("keepassxc"), "gui.txt", "Менеджер паролей.",
  pkg("libreoffice-fresh"), "office.txt", "Офисный пакет для DOCX, XLSX, PPTX, ODT, ODS, RTF и других форматов.",
  pkg("libreoffice-fresh-ru"), "office.txt", "Русский языковой пакет для LibreOffice Fresh.",
  pkg("localsend-bin"), "aur.txt", "Локальная передача файлов по сети.",
  pkg("mpv"), "media.txt", "Видеоплеер.",
  pkg("obs-studio"), "gui.txt", "Запись и стриминг экрана.",
  pkg("obsidian"), "gui.txt", "Приложение для заметок и базы знаний в Markdown.",
  pkg("onlyoffice-bin"), "aur.txt", "Офисный пакет ONLYOFFICE для DOCX, XLSX, PPTX и других форматов.",
  pkg("pitivi"), "gui.txt", "Видеоредактор.",
  pkg("portproton"), "aur.txt", "Запуск Windows-игр; нужны Vulkan-драйверы.",
  pkg("zathura"), "docs.txt", "PDF-просмотрщик.",
  pkg("zathura-pdf-mupdf"), "docs.txt", "PDF/ePub/XPS backend MuPDF.",
)

== Шрифты — 2

#ptable(
  pkg("ttf-meslo-nerd"), "fonts.txt", "MesloLGS Nerd Font.",
  pkg("ttf-opensans"), "fonts.txt", "Шрифт Open Sans.",
)

#pagebreak()
= TUI — пакетов: 24

== Файлы и система — 14

#ptable(
  pkg("atuin"), "cli.txt", "История команд с поиском и синхронизацией.",
  pkg("bottom"), "monitoring.txt", "Монитор ресурсов.",
  pkg("btop"), "monitoring.txt", "Монитор ресурсов и процессов.",
  pkg("fzf"), "cli.txt", "Нечёткий поиск в терминале.",
  pkg("htop"), "monitoring.txt", "Интерактивный монитор процессов.",
  pkg("lazydocker"), "cli.txt", "TUI-клиент Docker.",
  pkg("lazygit"), "cli.txt", "TUI-клиент Git.",
  pkg("lnav"), "monitoring.txt", "TUI-просмотр логов.",
  pkg("nano"), "cli.txt", "Простой текстовый редактор.",
  pkg("ncdu"), "monitoring.txt", "TUI-анализ размера каталогов.",
  pkg("neovim"), "apps.txt", "Текстовый редактор Neovim.",
  pkg("nvtop"), "monitoring.txt", "Монитор GPU.",
  pkg("tmux"), "cli.txt", "Терминальный мультиплексор.",
  pkg("yazi"), "cli.txt", "TUI-файловый менеджер.",
)

== Сеть — 4

#ptable(
  pkg("bandwhich"), "network.txt", "Сетевой монитор по процессам.",
  pkg("gping"), "network.txt", "ping с графиком.",
  pkg("mtr"), "network.txt", "Трассировка маршрута и потери пакетов.",
  pkg("termshark"), "network.txt", "TUI-анализатор трафика.",
)

== Данные и БД — 3

#ptable(
  pkg("lazysql-bin"), "aur.txt", "TUI-клиент SQL-баз.",
  pkg("litecli"), "aur.txt", "SQLite CLI с автодополнением.",
  pkg("visidata"), "data.txt", "TUI для табличных данных.",
)

== Медиа — 1

#ptable(
  pkg("cmus"), "media.txt", "TUI-аудиоплеер.",
)

== Игры — 2

#ptable(
  pkg("2048-tui"), "aur.txt", "Игра 2048 в терминале.",
  pkg("setrixtui"), "aur.txt", "Головоломка Setrix в терминале.",
)

#pagebreak()
= Utils — пакетов: 101

== Система и сервисы — 26

#ptable(
  pkg("bluez"), "base.txt", "Стек Bluetooth.",
  pkg("bluez-utils"), "base.txt", "Утилиты Bluetooth, включая bluetoothctl.",
  pkg("brightnessctl"), "hyprland.txt", "Управление яркостью экрана.",
  pkg("dbus-glib"), "apps.txt", "GLib-обвязка D-Bus.",
  pkg("docker"), "docker.txt", "Docker Engine.",
  pkg("docker-buildx"), "docker.txt", "Расширенный сборщик Docker Buildx.",
  pkg("docker-compose"), "docker.txt", "Docker Compose v2.",
  pkg("duf"), "monitoring.txt", "Информация о дисках и файловых системах.",
  pkg("fastfetch"), "monitoring.txt", "Информация о системе в терминале.",
  pkg("gawk"), "base.txt", "GNU awk для обработки текста.",
  pkg("gst-plugin-pipewire"), "base.txt", "GStreamer-плагин PipeWire.",
  pkg("libpulse"), "base.txt", "Библиотеки PulseAudio.",
  pkg("lm_sensors"), "monitoring.txt", "Датчики температуры и напряжения.",
  pkg("networkmanager"), "base.txt", "Управление сетевыми подключениями.",
  pkg("nss"), "apps.txt", "Network Security Services для TLS.",
  pkg("pipewire"), "base.txt", "Медиасервер PipeWire.",
  pkg("pipewire-alsa"), "base.txt", "ALSA через PipeWire.",
  pkg("pipewire-jack"), "base.txt", "JACK через PipeWire.",
  pkg("pipewire-pulse"), "base.txt", "PulseAudio-совместимый сервис PipeWire.",
  pkg("playerctl"), "hyprland.txt", "Управление медиаплеерами.",
  pkg("procps-ng"), "base.txt", "Утилиты процессов: ps, top, kill.",
  pkg("sudo"), "base.txt", "Запуск команд с правами администратора.",
  pkg("wireplumber"), "base.txt", "Менеджер сессий PipeWire.",
  pkg("wl-clipboard"), "cli.txt", "Утилиты буфера обмена Wayland; нужны Yazi.",
  pkg("wpa_supplicant"), "base.txt", "Подключение к Wi-Fi WPA/WPA2.",
  pkg("xdg-utils"), "base.txt", "Утилиты xdg-open и другие.",
)

== Разработка и языки — 20

#ptable(
  pkg("android-tools"), "dev.txt", "adb, fastboot и другие Android-утилиты.",
  pkg("android-udev"), "dev.txt", "udev-правила для Android-устройств.",
  pkg("base-devel"), "base.txt", "Инструменты сборки AUR-пакетов.",
  pkg("clang"), "lang.txt", "Компилятор C/C++ семейства Clang/LLVM.",
  pkg("cloc"), "dev.txt", "Подсчёт строк кода.",
  pkg("corepack"), "dev.txt", "Управление версиями пакетных менеджеров Node.js; pnpm активируется через corepack enable pnpm.",
  pkg("gcc"), "lang.txt", "Компилятор C/C++ GNU Compiler Collection.",
  pkg("gdb"), "dev.txt", "Отладчик GNU.",
  pkg("git"), "base.txt", "Система контроля версий Git.",
  pkg("go"), "lang.txt", "Компилятор Go.",
  pkg("jre-openjdk"), "lang.txt", "Java Runtime Environment OpenJDK.",
  pkg("lua"), "lang.txt", "Интерпретатор Lua.",
  pkg("luajit"), "lang.txt", "JIT-компилятор Lua 5.1.",
  pkg("nodejs"), "lang.txt", "Среда выполнения JavaScript Node.js.",
  pkg("npm"), "dev.txt", "Менеджер пакетов Node.js.",
  pkg("perl"), "lang.txt", "Интерпретатор Perl.",
  pkg("python"), "lang.txt", "Python 3; venv и ensurepip уже внутри.",
  pkg("python-pip"), "cli.txt", "Пакетный менеджер pip.",
  pkg("rust"), "lang.txt", "Компилятор Rust; пакет также предоставляет Cargo и rustfmt.",
  pkg("zsh"), "apps.txt", "Оболочка Zsh.",
)

== Файлы, архивы, поиск — 18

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

== Сеть и загрузка — 6

#ptable(
  pkg("aria2"), "network.txt", "Многосоединённый загрузчик.",
  pkg("curl"), "base.txt", "HTTP/HTTPS-клиент и загрузчик.",
  pkg("dog"), "network.txt", "DNS-клиент.",
  pkg("nmap"), "network.txt", "Сетевой сканер.",
  pkg("wget"), "base.txt", "Загрузчик файлов из сети по HTTP/HTTPS/FTP.",
  pkg("wireguard-tools"), "network.txt", "WG-утилиты; конфигурация туннеля отдельно.",
)

== Документы и медиа — 24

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
  pkg("poppler-data"), "docs.txt", "Данные для PDF с CJK-кодировками.",
  pkg("resvg"), "graphics.txt", "Рендеринг SVG; нужен Yazi для SVG-превью.",
  pkg("slurp"), "graphics.txt", "Выбор области экрана для grim.",
  pkg("tesseract"), "docs.txt", "OCR-движок для распознавания текста.",
  pkg("tesseract-data-eng"), "docs.txt", "Английские языковые данные OCR.",
  pkg("tesseract-data-rus"), "docs.txt", "Русские языковые данные OCR.",
  pkg("texlive-binextra"), "docs.txt", "Вспомогательные утилиты TeX Live: latexmk, biber и другие.",
  pkg("texlive-fontsrecommended"), "docs.txt", "Рекомендуемые шрифты TeX Live.",
  pkg("texlive-langcyrillic"), "docs.txt", "Поддержка кириллицы в LaTeX, включая русский язык.",
  pkg("texlive-latexextra"), "docs.txt", "LaTeX и дополнительные пакеты для сборки документов.",
  pkg("texlive-xetex"), "docs.txt", "XeLaTeX для сборки документов с системными шрифтами.",
  pkg("typst"), "docs.txt", "Компилятор Typst для вёрстки документов.",
  pkg("yt-dlp"), "media.txt", "Загрузчик видео и аудио.",
)

== Продуктивность и данные — 3

#ptable(
  pkg("csvkit"), "data.txt", "Утилиты для CSV.",
  pkg("task"), "productivity.txt", "Taskwarrior для управления задачами.",
  pkg("timew"), "productivity.txt", "Timewarrior для учёта времени.",
)

== Серверы — 3

#ptable(
  pkg("postgresql"), "servers.txt", "Сервер PostgreSQL; сервис не включается.",
  pkg("samba"), "servers.txt", "Samba (SMB/CIFS); сервис не включается.",
  pkg("valkey"), "servers.txt", "Сервер Valkey, Redis-совместимый; сервис не включается.",
)

== Разное — 1

#ptable(
  pkg("pokemon-colorscripts-git"), "aur.txt", "Случайный Pokemon ASCII при старте окна Kitty.",
)


#v(8pt)
= Выводы

- Больше половины набора — 101 из 164 пакетов (61.6%) — относится к терминальным утилитам, тулчейнам, серверам, библиотекам и системным сервисам.
- GUI-слой: 39 пакетов, из них 20 компонентов рабочего стола, 17 приложений и 2 шрифта. Это самая заметная пользовательская часть, но не большинство списка.
- TUI: 24 пакета, преимущественно файловые и системные инструменты (14), сетевые мониторы (4), клиенты данных и БД (3), игры (2) и аудиоплеер (1).
- В Utils больше всего системных и сервисных пакетов (26), затем идут разработка и языки (20), документы и медиа (24), файлы/архивы/поиск (18).
- Практический вывод: стартер в основном автоматизирует CLI-инфраструктуру и рабочие тулчейны; графических приложений и TUI-инструментов в нём существенно меньше.

#v(8pt)
#block(fill: soft, inset: 12pt, radius: 4pt)[
  #text(size: 8pt, fill: muted)[Сводка подготовлена по состоянию репозитория на 29 декабря 2026 г. Классификация — редакторская: один пакет может выполнять несколько ролей, поэтому в отчёте указана основная роль в рамках стартера.]
]
