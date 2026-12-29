# Hyprland starter: установка и состав

Руководство описывает текущее состояние репозитория. В стартере 164 package-записей: 153 официальных и 11 AUR. Пакеты разложены по файлам `packages/*.txt`.

PDF-версия: [Hyprland_starter_guide_2026-12-29.pdf](Hyprland_starter_guide_2026-12-29.pdf).

Шпаргалка по горячим клавишам: [hyprland_keybinds_cheatsheet_2026-12-29.pdf](hyprland_keybinds_cheatsheet_2026-12-29.pdf).

Шпаргалка по клавишам TUI-приложений: [tui_keybinds_cheatsheet_2026-12-29.pdf](tui_keybinds_cheatsheet_2026-12-29.pdf).

## Установка

Стартер рассчитан на свежий Arch Linux или CachyOS с сетью и работающим `sudo`. Ядро, firmware и GPU-драйверы в набор не входят: они зависят от железа. Для Portproton понадобится установленный Vulkan и 32-битный Vulkan-драйвер.

### Быстрый старт

```bash
git clone https://github.com/GlinskiiIvan/hyprland-dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh --dry-run
./bootstrap.sh
```

После установки перезагрузи систему и выбери в SDDM сессию **Hyprland (uwsm-managed)**. Повторный запуск идемпотентен: установленные пакеты пропускаются, актуальные симлинки не пересоздаются.

### Что делает bootstrap

| Шаг | Действие |
|---|---|
| `multilib` | При необходимости включает репозиторий `[multilib]` и синхронизирует базы пакетов. |
| `packages` | Ставит официальные пакеты из `packages/*.txt`, кроме `aur.txt`, и включает pnpm через `corepack enable pnpm`. |
| `aur` | Собирает 11 AUR-пакетов из `packages/aur.txt` через `makepkg -si`. |
| `postgres-init` | Инициализирует кластер PostgreSQL, если он ещё пуст; сервис не включает. |
| `link` | Делает backup существующих конфигов и создаёт симлинки на репозиторий. |
| `shell` | Ставит Oh My Zsh, плагины и powerlevel10k; предлагает сменить login shell на zsh. |
| `zen` | Устанавливает Zen Browser и подключает оформление. |
| `sddm` | Ставит тему SDDM и выбирает её. |
| `services` | Включает NetworkManager, bluetooth, sddm и Docker; добавляет пользователя в группу docker. |
| `theme` | Применяет активную палитру ко всем приложениям. |

### Параметры

| Опция | Что делает |
|---|---|
| `--dry-run` | Показывает команды, ничего не меняет. |
| `--only STEPS` | Выполняет только перечисленные шаги. |
| `--skip STEPS` | Пропускает перечисленные шаги. |
| `--theme NAME` | Применяет указанную палитру. |
| `--no-upgrade` | Ставит пакеты без `pacman -Syu`. |
| `--no-chsh` | Не меняет login shell. |
| `--no-docker-group` | Не добавляет пользователя в группу docker. |
| `--skip postgres-init` | Пропускает initdb; PostgreSQL нужно инициализировать вручную. |
| `--help` | Показывает справку. |

### Перед первым запуском

- Установщик запускается от обычного пользователя с sudo, не от root.
- GPU-драйверы, ядро и firmware поставь заранее под своё железо.
- Для AUR нужны `base-devel` и `git`; они входят в базовый package-список.
- Для `portproton` нужен `[multilib]`; `bootstrap.sh` включает его автоматически. Для самого Portproton всё равно понадобится 32-битный Vulkan-драйвер.
- Если ранее стоял `zathura-pdf-poppler`, удали его перед установкой: он конфликтует с `zathura-pdf-mupdf`. `unrar` также удали, если он установлен: его заменяет `rar`.

## После установки

### Docker

Шаг `services` включает `docker.service` и `docker.socket`, а пользователя добавляет в группу docker. После установки нужен повторный вход. Отключить добавление в группу можно флагом `--no-docker-group`.

### Shell-интеграции

`home/.zshrc` подключает инструменты только при наличии команд:

- `fzf --zsh`;
- `zoxide init zsh`;
- `atuin init zsh`.
- функция `y` запускает Yazi и после выхода переходит в выбранный каталог.

### Kitty

`configs/kitty/start-shell.sh` запускает `pokemon-colorscripts -r` при открытии нового окна Kitty, а затем запускает обычный `$SHELL`. Поэтому покемон не появляется при каждом вложенном запуске zsh.

### Скриншоты

- `Print` — полноэкранный скриншот в `~/Pictures/Screenshots`.
- `SUPER + Print` — выбор окна.
- `SUPER + SHIFT + S` — rofi-меню: весь экран, выделенная область или окно.

Для области используется `hyprshot`, для выбора окна — исправленная обёртка `window.sh` (hyprshot падает, если есть окно на special workspace). Оба варианта сохраняют снимок в `~/Pictures/Screenshots`, копируют его в буфер и показывают уведомление. Полноэкранный снимок теперь тоже копируется в буфер и показывает уведомление.

### Управление окнами

- `SUPER + стрелки` — перемещение фокуса между окнами.
- `SUPER + SHIFT + стрелки` — обмен активного окна с соседним.
- `SUPER + CTRL + стрелки` — изменение размера активного окна с шагом 20 px.
- `SUPER + ЛКМ` и перетаскивание — перемещение окна; `SUPER + ПКМ` и перетаскивание — изменение размера мышью.

### Изображения и видео

Изображения по умолчанию открываются в `imv`, видео и аудио — в `mpv`. Ассоциации прописаны в `configs/root/mimeapps.list`; GIMP остаётся альтернативой для изображений. ICO, PSD и PPM назначены на GIMP.

### Текст и исходники

- `.txt`, JSON, YAML, TOML, исходники и конфиги → Neovim;
- TypeScript `.ts`, `.tsx`, `.mts`, `.cts` → Neovim;
- `.md` → Obsidian;
- `.html`, `.xml` → Zen;
- `.csv`, `.tsv`, `.rtf` → ONLYOFFICE.

Dolphin запускает терминальные приложения (включая Neovim) через Kitty: в `kdeglobals` выставляются `TerminalApplication=kitty` и `TerminalService=kitty.desktop`.

### PostgreSQL

Пакет и кластер уже готовы после `postgres-init`. Сервис остаётся выключенным:

```bash
sudo systemctl enable --now postgresql.service
```

Параметры DBeaver: host `localhost`, port `5432`, database `postgres`, user `postgres`, пароль пустой. Роль и база созданы по умолчанию, действует локальная `trust`-аутентификация. PostgreSQL слушает localhost; любой локальный пользователь может подключиться как postgres.

### Samba

Пакет установлен, сервис выключен, шар нет. Пример конфигурации:

```bash
sudo cp ~/dotfiles/examples/samba/smb.conf.example /etc/samba/smb.conf
sudo smbpasswd -a "$USER"
sudo testparm -s
sudo systemctl enable --now smb.service
```

Блок `[share]` в примере закомментирован; его нужно раскомментировать и адаптировать под свои каталоги и права. `nmb.service` нужен только для старого NetBIOS-обзора.

### Valkey

Пакет установлен, сервис выключен. Пакетный `/etc/valkey/valkey.conf` уже содержит локальные настройки. Справочный шаблон для пароля, persistence и лимита памяти:

```bash
~/dotfiles/examples/valkey/valkey.conf.example
sudo systemctl enable --now valkey.service
```

По умолчанию Valkey слушает `127.0.0.1:6379` и не требует пароля. Для удалённого доступа или нескольких пользователей настрой ACL.

### Офисные документы

В стартере два офисных пакета: LibreOffice Fresh и ONLYOFFICE. Шаг `link` подключает `configs/root/mimeapps.list`, в котором DOC/DOCX/ODT, XLS/XLSX/ODS, PPT/PPTX/ODP, CSV/TSV и RTF по умолчанию назначены на `onlyoffice-desktopeditors.desktop`, а PDF — на zathura. LibreOffice установлен и доступен через «Открыть с помощью»; чтобы сделать его основным, замени `onlyoffice-desktopeditors.desktop` на `libreoffice-*.desktop` в этом файле.

### Обновление

```bash
cd ~/dotfiles
git pull --ff-only
./bootstrap.sh --only link,theme
```

После изменения package-списков:

```bash
./bootstrap.sh --only packages,aur,postgres-init
```

## Каталог пакетов

В рабочем наборе 164 пакетных записей: 153 официальных и 11 AUR. Ниже — все пакеты по file-спискам с кратким назначением. AUR-пакеты собраны отдельно; остальные ставятся из официальных репозиториев.

### base.txt — База системы (25)

| Пакет | Краткое описание |
|---|---|
| `git` | Система контроля версий Git. |
| `curl` | HTTP/HTTPS-клиент и загрузчик. |
| `wget` | Загрузчик файлов из сети по HTTP/HTTPS/FTP. |
| `tar` | Архиватор tar. |
| `xz` | Сжатие XZ/LZMA. |
| `sudo` | Запуск команд с правами администратора. |
| `gawk` | GNU awk для обработки текста. |
| `procps-ng` | Утилиты процессов: ps, top, kill. |
| `base-devel` | Инструменты сборки AUR-пакетов. |
| `networkmanager` | Управление сетевыми подключениями. |
| `network-manager-applet` | Трей-апплет NetworkManager. |
| `wpa_supplicant` | Подключение к Wi-Fi WPA/WPA2. |
| `pipewire` | Медиасервер PipeWire. |
| `pipewire-pulse` | PulseAudio-совместимый сервис PipeWire. |
| `pipewire-alsa` | ALSA через PipeWire. |
| `pipewire-jack` | JACK через PipeWire. |
| `wireplumber` | Менеджер сессий PipeWire. |
| `gst-plugin-pipewire` | GStreamer-плагин PipeWire. |
| `libpulse` | Библиотеки PulseAudio. |
| `bluez` | Стек Bluetooth. |
| `bluez-utils` | Утилиты Bluetooth, включая bluetoothctl. |
| `polkit-kde-agent` | Агент Polkit для KDE-приложений. |
| `xdg-desktop-portal-hyprland` | Портал XDG для Hyprland. |
| `xdg-desktop-portal-gtk` | GTK-портал XDG. |
| `xdg-utils` | Утилиты xdg-open и другие. |

### apps.txt — Приложения и зависимости (7)

| Пакет | Краткое описание |
|---|---|
| `neovim` | Текстовый редактор Neovim. |
| `zsh` | Оболочка Zsh. |
| `gtk3` | Библиотеки GTK3. |
| `libxt` | X11-библиотека Xt. |
| `nss` | Network Security Services для TLS. |
| `dbus-glib` | GLib-обвязка D-Bus. |
| `ffmpeg` | Кодеки и утилиты FFmpeg. |

### hyprland.txt — Рабочий стол Hyprland (16)

| Пакет | Краткое описание |
|---|---|
| `hyprland` | Динамический Wayland-композитор. |
| `hyprlock` | Экран блокировки Hyprland. |
| `uwsm` | Менеджер Wayland-сессий. |
| `waybar` | Панель состояния Wayland. |
| `rofi` | Лаунчер и переключатель окон. |
| `kitty` | GPU-терминал. |
| `dunst` | Демон уведомлений. |
| `brightnessctl` | Управление яркостью экрана. |
| `playerctl` | Управление медиаплеерами. |
| `libnotify` | Отправка уведомлений. |
| `dolphin` | Файловый менеджер KDE. |
| `qt6ct` | Настройка Qt6-приложений. |
| `qt6-wayland` | Qt6 для Wayland. |
| `qt6-svg` | SVG-модуль Qt6. |
| `qt6-5compat` | Совместимость Qt6 с Qt5. |
| `sddm` | Экран входа SDDM. |

### fonts.txt — Шрифты (2)

| Пакет | Краткое описание |
|---|---|
| `ttf-opensans` | Шрифт Open Sans. |
| `ttf-meslo-nerd` | MesloLGS Nerd Font. |

### docker.txt — Docker (3)

| Пакет | Краткое описание |
|---|---|
| `docker` | Docker Engine. |
| `docker-compose` | Docker Compose v2. |
| `docker-buildx` | Расширенный сборщик Docker Buildx. |

### cli.txt — CLI и текстовые инструменты (23)

| Пакет | Краткое описание |
|---|---|
| `lsd` | Современная замена ls с иконками. |
| `bat` | Просмотр файлов с подсветкой синтаксиса. |
| `lazygit` | TUI-клиент Git. |
| `lazydocker` | TUI-клиент Docker. |
| `atuin` | История команд с поиском и синхронизацией. |
| `fd` | Быстрый поиск файлов. |
| `fzf` | Нечёткий поиск в терминале. |
| `ripgrep-all` | Поиск по PDF, архивам и документам. |
| `tmux` | Терминальный мультиплексор. |
| `trash-cli` | Удаление файлов в корзину из CLI. |
| `yazi` | TUI-файловый менеджер. |
| `zoxide` | Умное переключение каталогов. |
| `unzip` | Распаковка ZIP-архивов. |
| `zip` | Создание и изменение ZIP-архивов. |
| `file` | Определение типа файла; требуется Yazi. |
| `7zip` | Архиватор 7-Zip; нужен Yazi для работы с архивами. |
| `wl-clipboard` | Утилиты буфера обмена Wayland; нужны Yazi. |
| `jq` | Обработка JSON. |
| `yq` | Обработка YAML/XML/JSON. |
| `python-pip` | Пакетный менеджер pip. |
| `hexyl` | Hex-просмотрщик файлов. |
| `nano` | Простой текстовый редактор. |
| `ripgrep` | Быстрый рекурсивный поиск. |

### network.txt — Сеть (8)

| Пакет | Краткое описание |
|---|---|
| `aria2` | Многосоединённый загрузчик. |
| `bandwhich` | Сетевой монитор по процессам. |
| `dog` | DNS-клиент. |
| `mtr` | Трассировка маршрута и потери пакетов. |
| `nmap` | Сетевой сканер. |
| `gping` | ping с графиком. |
| `termshark` | TUI-анализатор трафика. |
| `wireguard-tools` | WG-утилиты; конфигурация туннеля отдельно. |

### monitoring.txt — Мониторинг (10)

| Пакет | Краткое описание |
|---|---|
| `btop` | Монитор ресурсов и процессов. |
| `duf` | Информация о дисках и файловых системах. |
| `fastfetch` | Информация о системе в терминале. |
| `lm_sensors` | Датчики температуры и напряжения. |
| `lnav` | TUI-просмотр логов. |
| `nvtop` | Монитор GPU. |
| `bottom` | Монитор ресурсов. |
| `htop` | Интерактивный монитор процессов. |
| `dust` | Анализ размера каталогов. |
| `ncdu` | TUI-анализ размера каталогов. |

### media.txt — Медиа (5)

| Пакет | Краткое описание |
|---|---|
| `mpv` | Видеоплеер. |
| `yt-dlp` | Загрузчик видео и аудио. |
| `cmus` | TUI-аудиоплеер. |
| `mediainfo` | Информация о медиафайлах. |
| `perl-image-exiftool` | Чтение и запись EXIF-метаданных. |

### docs.txt — Документы и PDF (14)

| Пакет | Краткое описание |
|---|---|
| `poppler` | PDF-утилиты: pdftotext, pdfinfo и другие. |
| `poppler-data` | Данные для PDF с CJK-кодировками. |
| `zathura` | PDF-просмотрщик. |
| `zathura-pdf-mupdf` | PDF/ePub/XPS backend MuPDF. |
| `pandoc-cli` | Конвертер документов Pandoc. |
| `texlive-latexextra` | LaTeX и дополнительные пакеты для сборки документов. |
| `texlive-binextra` | Вспомогательные утилиты TeX Live: latexmk, biber и другие. |
| `texlive-fontsrecommended` | Рекомендуемые шрифты TeX Live. |
| `texlive-langcyrillic` | Поддержка кириллицы в LaTeX, включая русский язык. |
| `texlive-xetex` | XeLaTeX для сборки документов с системными шрифтами. |
| `typst` | Компилятор Typst для вёрстки документов. |
| `tesseract` | OCR-движок для распознавания текста. |
| `tesseract-data-eng` | Английские языковые данные OCR. |
| `tesseract-data-rus` | Русские языковые данные OCR. |

### office.txt — Офисные документы (2)

| Пакет | Краткое описание |
|---|---|
| `libreoffice-fresh` | Офисный пакет для DOCX, XLSX, PPTX, ODT, ODS, RTF и других форматов. |
| `libreoffice-fresh-ru` | Русский языковой пакет для LibreOffice Fresh. |

### gui.txt — GUI-приложения (5)

| Пакет | Краткое описание |
|---|---|
| `gimp` | Растровый графический редактор. |
| `keepassxc` | Менеджер паролей. |
| `obs-studio` | Запись и стриминг экрана. |
| `pitivi` | Видеоредактор. |
| `obsidian` | Приложение для заметок и базы знаний в Markdown. |

### graphics.txt — Графика (9)

| Пакет | Краткое описание |
|---|---|
| `chafa` | Просмотр изображений в терминале. |
| `grim` | Скриншоты в Wayland. |
| `hyprshot` | Скриншоты окон, областей и мониторов Hyprland; выбор окна мышью. |
| `imagemagick` | Обработка изображений из CLI. |
| `imv` | Лёгкий просмотрщик изображений для Wayland и X11. |
| `resvg` | Рендеринг SVG; нужен Yazi для SVG-превью. |
| `jpegoptim` | Оптимизация JPEG. |
| `oxipng` | Оптимизация PNG. |
| `slurp` | Выбор области экрана для grim. |

### productivity.txt — Задачи и время (2)

| Пакет | Краткое описание |
|---|---|
| `task` | Taskwarrior для управления задачами. |
| `timew` | Timewarrior для учёта времени. |

### data.txt — Данные (2)

| Пакет | Краткое описание |
|---|---|
| `csvkit` | Утилиты для CSV. |
| `visidata` | TUI для табличных данных. |

### database.txt — Базы данных (1)

| Пакет | Краткое описание |
|---|---|
| `dbeaver` | GUI-клиент баз данных. |

### lang.txt — Языки программирования (10)

| Пакет | Краткое описание |
|---|---|
| `python` | Python 3; venv и ensurepip уже внутри. |
| `go` | Компилятор Go. |
| `nodejs` | Среда выполнения JavaScript Node.js. |
| `rust` | Компилятор Rust; пакет также предоставляет Cargo и rustfmt. |
| `jre-openjdk` | Java Runtime Environment OpenJDK. |
| `perl` | Интерпретатор Perl. |
| `lua` | Интерпретатор Lua. |
| `luajit` | JIT-компилятор Lua 5.1. |
| `clang` | Компилятор C/C++ семейства Clang/LLVM. |
| `gcc` | Компилятор C/C++ GNU Compiler Collection. |

### dev.txt — Разработка (6)

| Пакет | Краткое описание |
|---|---|
| `android-tools` | adb, fastboot и другие Android-утилиты. |
| `android-udev` | udev-правила для Android-устройств. |
| `cloc` | Подсчёт строк кода. |
| `gdb` | Отладчик GNU. |
| `npm` | Менеджер пакетов Node.js. |
| `corepack` | Управление версиями пакетных менеджеров Node.js; pnpm активируется через `corepack enable pnpm`. |

### servers.txt — Серверы (3)

| Пакет | Краткое описание |
|---|---|
| `postgresql` | Сервер PostgreSQL; сервис не включается. |
| `samba` | Samba (SMB/CIFS); сервис не включается. |
| `valkey` | Сервер Valkey, Redis-совместимый; сервис не включается. |

### aur.txt — AUR-пакеты (11)

| Пакет | Краткое описание |
|---|---|
| `lazysql-bin` | TUI-клиент SQL-баз. |
| `localsend-bin` | Локальная передача файлов по сети. |
| `rar` | Архиватор RAR; предоставляет unrar. |
| `beekeeper-studio-bin` | GUI SQL-клиент. |
| `litecli` | SQLite CLI с автодополнением. |
| `insomnia-bin` | GUI-клиент для API. |
| `onlyoffice-bin` | Офисный пакет ONLYOFFICE для DOCX, XLSX, PPTX и других форматов. |
| `pokemon-colorscripts-git` | Случайный Pokemon ASCII при старте окна Kitty. |
| `2048-tui` | Игра 2048 в терминале. |
| `setrixtui` | Головоломка Setrix в терминале. |
| `portproton` | Запуск Windows-игр; нужны Vulkan-драйверы. |

## Обслуживание и ограничения

### Исключённые пакеты

- `starship` — промпт остаётся на powerlevel10k.
- `unrar` — заменён на `rar`, который предоставляет unrar.
- `doom-ascii` и `ninvaders` — исключены из набора.

### Конфликты

- `zathura-pdf-mupdf` конфликтует с `zathura-pdf-poppler`; в стартере оставлен mupdf.
- `rar` конфликтует с `unrar`; в стартере только rar.
- `zip` и `unzip` не конфликтуют и решают разные задачи; оба остаются.

### Ограничения

- Ядро, firmware и GPU-драйверы в стартер не входят — их ставят под конкретное железо.
- `portproton` требует `[multilib]`, Vulkan и 32-битный Vulkan-драйвер; multilib включается автоматически, но GPU-драйвер остаётся на пользователе.
- Для NVIDIA 580xx 32-битный драйвер для Portproton — `lib32-nvidia-580xx-utils` из AUR; для остальных карт — соответствующий `lib32-vulkan-*` из `multilib`.
- SDDM использует X11. На NVIDIA 580xx с `xorg-server` 26+ нужен `nvidia-580xx-utils` не ниже `580.196.11-3` (пакет ставит `20-nvidia-ignore-abi.conf` с `IgnoreABI`); иначе Xorg не загружает `nvidia_drv.so` и SDDM не показывает greeter, хотя Hyprland через Wayland работает.
- WireGuard-туннель, Samba-шары и параметры Valkey намеренно не настраиваются автоматически: сервисы остаются выключенными до ручного включения.
- Пароли, токены, данные баз и Samba-пользователей в репозиторий не входят.

### Проверка

```bash
cd ~/dotfiles
bash -n bootstrap.sh
zsh -n home/.zshrc
./bootstrap.sh --only packages --dry-run
./bootstrap.sh --only aur --dry-run
```

Первый dry-run должен показать 153 официальных пакета и `sudo corepack enable pnpm`, второй — 11 AUR-пакетов. Полную установку AUR и серверных сервисов лучше проверять на чистой ВМ.
