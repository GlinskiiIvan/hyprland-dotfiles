# Hyprland dotfiles

Один репозиторий со всем десктопом: Hyprland, Hyprlock, Waybar, Kitty,
rofi, Neovim, Dunst, Dolphin/Qt, SDDM, Zen Browser и общий переключатель
пяти палитр — Nord, Gruvbox Dark, Everforest Dark, Dracula и Rosé Pine.

Все приложения хранят конфигурацию здесь, а установщик раскладывает её в
`~/.config` симлинками. Так один `git commit` меняет тему сразу во всём
десктопе, а не в девяти отдельных репозиториях.

## Документация

- [docs/starter.md](docs/starter.md) — установка, параметры bootstrap,
  настройка сервисов и полный каталог 164 пакетов с описаниями.
- [docs/Hyprland_starter_guide_2026-12-29.pdf](docs/Hyprland_starter_guide_2026-12-29.pdf) — PDF-версия руководства.
- [docs/package_interface_report_2026-12-29.pdf](docs/package_interface_report_2026-12-29.pdf) — пакеты по типам интерфейса (GUI/TUI/Utils).
- [docs/terminal_utilities_full_cheatsheet_2026-12-29.pdf](docs/terminal_utilities_full_cheatsheet_2026-12-29.pdf) — полная шпаргалка по терминальным утилитам.
- [docs/hyprland_keybinds_cheatsheet_2026-12-29.pdf](docs/hyprland_keybinds_cheatsheet_2026-12-29.pdf) — все горячие клавиши Hyprland.
- [docs/tui_keybinds_cheatsheet_2026-12-29.pdf](docs/tui_keybinds_cheatsheet_2026-12-29.pdf) — горячие клавиши всех TUI-приложений стартера.
- [reports/README.md](reports/README.md) — исходники отчётов и генераторы.

## Быстрая установка

Требуется свежий Arch Linux или CachyOS с загруженной системой, сетью и
работающим `sudo`. Ядро, firmware и GPU-драйверы в стартер не входят: они
зависят от железа.

```bash
git clone https://github.com/GlinskiiIvan/hyprland-dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

После установки перезагрузитесь и выберите в SDDM сессию
**Hyprland (uwsm-managed)**.

Установщик:

1. При необходимости включает репозиторий `multilib`, затем ставит
   пакеты из `packages/*.txt`, включает pnpm через
   `corepack enable pnpm` и собирает AUR-пакеты из
   `packages/aur.txt` через `makepkg`.
2. Инициализирует кластер PostgreSQL, если каталог данных ещё пуст;
   сервис при этом не включается.
3. Переносит существующие `~/.config/*` в
   `~/.dotfiles-backup-<дата-время>`, затем создаёт симлинки на этот
   репозиторий.
4. Ставит Oh My Zsh, `zsh-autosuggestions`, `zsh-syntax-highlighting` и
   powerlevel10k. В `.zshrc` подключает интеграции `fzf`, `zoxide`
   и `atuin`, а также функцию `y` для Yazi, если соответствующие команды
   доступны. Покемон в Kitty запускается из
   `configs/kitty/start-shell.sh`. При интерактивном запуске может
   предложить сменить login shell на zsh.
5. Устанавливает Zen Browser из официального tarball, создаёт первый
   профиль в headless-режиме и подключает к нему только `chrome/` и
   `user.js`.
6. Копирует SDDM-тему в `/usr/share/sddm/themes/brodyga-nord` и выбирает
   её в `/etc/sddm.conf.d/20-theme.conf`.
7. Включает `NetworkManager`, `bluetooth`, `sddm` и Docker
   (`docker.service`, `docker.socket`), добавляет текущего пользователя
   в группу `docker` и выставляет `graphical.target`. Сервисы PostgreSQL,
   Samba и Valkey не включаются.
8. Применяет выбранную палитру ко всем приложениям.

Повторный запуск идемпотентен. Уже установленные пакеты пропускаются,
актуальные симлинки не пересоздаются.

## Параметры bootstrap.sh

```bash
./bootstrap.sh --dry-run
./bootstrap.sh --only packages
./bootstrap.sh --only packages,aur
./bootstrap.sh --only packages,postgres-init
./bootstrap.sh --only link,zen,theme
./bootstrap.sh --skip packages,aur,zen
./bootstrap.sh --theme dracula
./bootstrap.sh --no-upgrade
./bootstrap.sh --no-chsh
./bootstrap.sh --no-docker-group
./bootstrap.sh --help
```

Шаги по умолчанию: `multilib packages aur postgres-init link shell zen sddm services theme`.

- `--dry-run` только показывает команды.
- `--only` и `--skip` принимают список шагов через запятую.
- `--theme` задаёт палитру; по умолчанию берётся активная из
  `configs/rofi/themes/palette.rasi`.
- `--no-upgrade` ставит пакеты без `pacman -Syu` (база должна быть уже
  синхронизирована).
- `--no-chsh` не трогает login shell.
- `--no-docker-group` не добавляет пользователя в группу `docker`.
- `postgres-init` можно пропустить через `--skip postgres-init`; тогда
  `initdb` нужно выполнить вручную.
- `multilib` можно пропустить через `--skip multilib`; перед сборкой AUR
  он всё равно включается автоматически, потому что этого требует Portproton.

## Как устроен репозиторий

```text
~/dotfiles/
├── bootstrap.sh
├── configs/
│   ├── hypr/         Hyprland + hyprlock.conf
│   ├── hyprlock/     активная раскладка, обои и оверлеи блокировки
│   ├── waybar/       бар, модули, палитры
│   ├── kitty/        терминал
│   ├── rofi/         лаунчер, питание, звук, Bluetooth, скриншоты, темы
│   ├── nvim/         LazyVim и палитры
│   ├── dunst/        уведомления
│   ├── sddm/         исходники темы экрана входа и theme.sh
│   ├── kde/          генерация палитры Dolphin/qt6ct
│   ├── qt6ct/        сюда пишутся сгенерированные цвета
│   ├── root/         mimeapps.list, dolphinrc, baloofileinformationrc
│   └── zen/          chrome/ и user.js
├── home/
│   ├── .zshrc
│   ├── .p10k.zsh
│   └── .local/bin/zen
├── packages/         списки пакетов по ролям
├── docs/             руководство по установке и каталог пакетов
├── reports/          исходники отчётов, читшитов и генераторы
├── examples/         примеры конфигов Samba и Valkey
├── system/           конфигурация SDDM
└── README.md
```

После установки:

- `~/.config/<app>` → `~/dotfiles/configs/<app>`;
- `~/.config/mimeapps.list`, `dolphinrc`, `baloofileinformationrc` →
  файлы из `configs/root/`;
- `~/.zshrc`, `~/.p10k.zsh`, `~/.local/bin/zen` → файлы из `home/`.

Сгенерированные файлы в git не попадают:

- `configs/dunst/dunstrc.d/00-theme.conf`;
- `configs/hyprlock/palette.conf`;
- `configs/qt6ct/colors/` и `configs/qt6ct/qt6ct.conf`;
- `configs/zen/chrome/zen-themes.css` (его создаёт Zen Mods);
- `~/.config/kdeglobals` и `~/.local/share/color-schemes/dsh-*.colors`.

Их создаёт `bootstrap.sh` или переключатель тем.

## Темы

Переключатель открывается в Hyprland по `SUPER + T`. Он меняет палитру
одновременно в rofi, Waybar, Kitty, Hyprland, Hyprlock, Neovim, Dunst,
Dolphin/qt6ct, Zen и SDDM (активная палитра SDDM пишется в
`theme.conf.user` установленной темы).

Палитры: `nord`, `gruvbox-dark`, `everforest-dark`, `dracula`,
`rose-pine`. Активная по умолчанию — `everforest-dark`.

Применение из терминала без открытия rofi:

```bash
ROFI_RETV=1 ROFI_INFO=rose-pine \
  ~/.config/rofi/scripts/theme-switcher/mode.sh
```

`THEME_SWITCHER_SKIP_RESTART=1` в этом окружении запрещает перезапуск
приложений — так установщик применяет палитру, не запуская их.

> Каталог установленной SDDM-темы принадлежит пользователю. Это нужно,
> чтобы переключать палитру экрана входа без `sudo`; SDDM читает тему от
> системного пользователя `sddm`. Не храните в этом каталоге ничего,
> кроме файлов темы.

## Скриншоты

- `Print` — полноэкранный скриншот в `~/Pictures/Screenshots`.
- `SUPER + Print` — выбор окна.
- `SUPER + SHIFT + S` — rofi-меню: весь экран, выделенная область или окно.

Для области используется `hyprshot`, для выбора окна — исправленная
обёртка `window.sh` (hyprshot падает, если есть окно на special workspace).
Оба варианта сохраняют снимок в `~/Pictures/Screenshots`, копируют его в
буфер и показывают уведомление. Полноэкранный снимок теперь тоже
копируется в буфер и показывает уведомление.

## Управление окнами

- `SUPER + стрелки` — перемещение фокуса между окнами.
- `SUPER + SHIFT + стрелки` — обмен активного окна с соседним.
- `SUPER + CTRL + стрелки` — изменение размера активного окна с шагом 20 px.
- `SUPER + ЛКМ` и перетаскивание — перемещение окна; `SUPER + ПКМ` и
  перетаскивание — изменение размера мышью.

## Изображения и видео

Изображения по умолчанию открываются в `imv`, видео и аудио — в `mpv`.
Ассоциации прописаны в `configs/root/mimeapps.list`; GIMP остаётся
альтернативой для изображений. ICO, PSD и PPM назначены на GIMP.

## Текст и исходники

- `.txt`, JSON, YAML, TOML, исходники и конфиги → Neovim;
- TypeScript `.ts`, `.tsx`, `.mts`, `.cts` → Neovim;
- `.md` → Obsidian;
- `.html`, `.xml` → Zen;
- `.csv`, `.tsv`, `.rtf` → ONLYOFFICE.

Dolphin запускает терминальные приложения (включая Neovim) через Kitty:
в `kdeglobals` выставляются `TerminalApplication=kitty` и
`TerminalService=kitty.desktop`.

## Пакеты

Списки лежат в `packages/` и разбиты по смыслу:

- `base.txt` — сеть, звук, Bluetooth, порталы, утилиты;
- `hyprland.txt` — Hyprland, Waybar, rofi, Kitty, SDDM, Qt/KDE-темизация;
- `fonts.txt` — Open Sans и MesloLGS Nerd Font;
- `apps.txt` — Neovim, zsh и runtime-зависимости Zen Browser.
- `cli.txt` — lsd, bat, lazygit, lazydocker, а также CLI-набор
  (atuin, fd, fzf, ripgrep-all, tmux, trash-cli, yazi, zoxide,
  zip/unzip/7zip, file, wl-clipboard, jq/yq, python-pip, hexyl, nano,
  ripgrep);
- `network.txt` — aria2, bandwhich, dog, mtr, nmap, gping, termshark,
  wireguard-tools;
- `monitoring.txt` — btop, duf, fastfetch, lm_sensors, lnav, nvtop,
  bottom, htop, dust, ncdu;
- `dev.txt` — android-tools, android-udev, cloc, gdb, npm, corepack;
- `lang.txt` — python, go, nodejs, rust (cargo), jre-openjdk, perl, lua,
  luajit, clang, gcc;
- `data.txt` — csvkit, visidata;
- `graphics.txt` — chafa, grim, hyprshot, imagemagick, imv, resvg, jpegoptim,
  oxipng, slurp;
- `media.txt` — mpv, yt-dlp, cmus, mediainfo, perl-image-exiftool;
- `docs.txt` — poppler, poppler-data, zathura, backend `zathura-pdf-mupdf`,
  pandoc-cli, TeX Live (latexextra, binextra, fontsrecommended,
  langcyrillic, xetex), typst, tesseract с английскими и русскими
  языковыми данными;
- `office.txt` — LibreOffice Fresh для DOCX, XLSX, PPTX, ODT, ODS и других
  офисных форматов, а также русский языковой пакет;
- `gui.txt` — gimp, keepassxc, obs-studio, pitivi, obsidian;
- `productivity.txt` — task, timew;
- `database.txt` — dbeaver;
- `servers.txt` — postgresql, samba и valkey; сервисы не включаются;
- `docker.txt` — Docker Engine, `docker-compose` и `docker-buildx`;
- `aur.txt` — пакеты, которых нет в официальных репозиториях
  (`lazysql-bin`, `localsend-bin`, `rar`, `beekeeper-studio-bin`,
  `litecli`, `insomnia-bin`, `pokemon-colorscripts-git`, `2048-tui`,
  `setrixtui`, `portproton`, `onlyoffice-bin`).

Офисные документы по умолчанию открываются в ONLYOFFICE: шаг `link`
подключает `configs/root/mimeapps.list`, где DOC/DOCX/ODT, XLS/XLSX/ODS,
PPT/PPTX/ODP, CSV/TSV и RTF назначены на `onlyoffice-desktopeditors.desktop`.
LibreOffice установлен и доступен через «Открыть с помощью»; чтобы сделать
его основным, замени `onlyoffice-desktopeditors.desktop` на
`libreoffice-*.desktop` в этом файле.

Для AUR-пакетов, у которых есть бинарный вариант, используются `-bin`
сборки: `localsend-bin`, `beekeeper-studio-bin`, `insomnia-bin`.
Пакеты `rar` и `unrar` конфликтуют — `rar` сам предоставляет `unrar`,
поэтому `unrar` полностью исключён. `zip` и `unzip` не конфликтуют и
решают разные задачи, поэтому оба остаются в списке.

Android-инструменты ставятся парой: `android-tools` и `android-udev`.
`wireguard-tools` установлен, но для VPN-туннеля всё ещё нужна отдельная
конфигурация. GUI-приложения `gimp`, `obs-studio`, `pitivi` и `keepassxc`
добавлены в `gui.txt`. В `aur.txt` также добавлены развлечения:
`pokemon-colorscripts-git`, `2048-tui`, `setrixtui` и `portproton`.
`doom-ascii` и `ninvaders` исключены. Серверные пакеты (`postgresql`,
`valkey`, `samba`) добавлены в `servers.txt`; их сервисы не включаются
автоматически. Настройка серверов описана ниже.

На Arch пакет `bat` устанавливает команду `bat` (в Debian её называют
`batcat`; при желании можно добавить `alias batcat='bat'`). `lazydocker`
использует Docker из `docker.txt`. Шаг `services` включает `docker.service`
и `docker.socket` и по умолчанию добавляет текущего пользователя в группу
`docker`. После этого нужен повторный вход.

Если добавляешь пользователя вручную (или запускаешь с
`--no-docker-group`):

```bash
sudo usermod -aG docker "$USER"
```

Учти: членство в группе `docker` даёт фактически root-эквивалентный доступ
к системе. Если это нежелательно, запусти установщик с
`--no-docker-group` и добавь пользователя в группу вручную после проверки.

`zathura` без backend не откроет PDF: в `docs.txt` вместе с ним добавлен
`zathura-pdf-mupdf`. Он конфликтует с `zathura-pdf-poppler`, поэтому
используется один backend. `poppler` и `poppler-data` остаются для
`pdftotext` и корректного отображения PDF с CJK-кодировками. В
`configs/root/mimeapps.list` PDF по умолчанию назначен на
`org.pwmt.zathura.desktop`.

Если на существующей системе уже установлен `zathura-pdf-poppler`, перед
обновлением удали его, иначе `zathura-pdf-mupdf` не установится:

```bash
sudo pacman -R zathura-pdf-poppler
```

Аналогично, если установлен `unrar`, он конфликтует с `rar`; удали `unrar`
перед установкой нового набора.

AUR-пакеты собираются из их AUR git-репозиториев через `makepkg -si`.
`base-devel` уже входит в `base.txt`. `makepkg -si` доустанавливает
отсутствующие зависимости из официальных репозиториев; зависимости,
которые есть только в AUR, должны быть добавлены заранее.

Для `portproton` нужен репозиторий `multilib`. Шаг `multilib` включает его
автоматически и синхронизирует базы; если запустить только `--only aur`,
это сделает сам AUR-шаг. После включения всё равно нужен правильный
32-битный Vulkan-драйвер — он зависит от видеокарты и в стартер не входит.
Для NVIDIA 580xx это `lib32-nvidia-580xx-utils` из AUR; для остальных карт
подойдёт соответствующий `lib32-vulkan-*` из `multilib`.

Изменить состав можно в этих файлах, затем:

```bash
./bootstrap.sh --only packages,aur
```

## Серверы

Пакеты `postgresql`, `samba` и `valkey` входят в `servers.txt`, но их
сервисы не включаются и не запускаются автоматически. Пользователь
настраивает их и включает сам.

### PostgreSQL

`bootstrap.sh` по шагу `postgres-init` один раз инициализирует кластер в
`/var/lib/postgres/data`, если он ещё пуст. Сервис остаётся выключенным.
После установки включи:

```bash
sudo systemctl enable --now postgresql.service
```

Параметры для DBeaver:

- host: `localhost`;
- port: `5432`;
- database: `postgres`;
- user: `postgres`;
- password: пустой.

`initdb` выполняется с дефолтной для Arch локальной `trust`-аутентификацией
и ролью `postgres`. Это удобно для локальной разработки, но любой локальный
пользователь сможет подключиться как `postgres`; PostgreSQL по умолчанию
слушает только localhost. Если нужна парольная аутентификация, её можно
настроить позже через `pg_hba.conf` и `ALTER ROLE`.

Если шаг `postgres-init` был пропущен, кластер можно создать вручную:

```bash
sudo -iu postgres initdb -D /var/lib/postgres/data \
  --locale=C.UTF-8 --encoding=UTF8 \
  --auth-local=trust --auth-host=trust
```

### Samba

`samba` установлен, но `smb.service` не включён. Шары не создаются:
пример конфигурации лежит в `examples/samba/smb.conf.example`.

```bash
sudo cp ~/dotfiles/examples/samba/smb.conf.example /etc/samba/smb.conf
sudo smbpasswd -a "$USER"
sudo testparm -s
sudo systemctl enable --now smb.service
```

В примере нет активных шар: блок `[share]` закомментирован. Создай каталог
и раскомментируй его, когда определишься с путями и правами. `nmb.service`
нужен только для старого NetBIOS-обзора.

### Valkey

`valkey` установлен, но `valkey.service` не включён. Пакет уже поставляет
`/etc/valkey/valkey.conf` с локальными настройками и портом `6379`.
Справочный шаблон для пароля, persistence и лимита памяти лежит в
`examples/valkey/valkey.conf.example`; его не нужно слепо заменять целиком.

```bash
sudo systemctl enable --now valkey.service
```

По умолчанию Valkey слушает `127.0.0.1:6379` и не требует пароля. Для
удалённого доступа или нескольких пользователей настрой ACL.

## Интеграции в zsh

`.zshrc` подключает инструменты только при наличии соответствующих команд:

- `fzf --zsh`;
- `zoxide init zsh`;
- `atuin init zsh`.
- функция `y` запускает Yazi и после выхода переходит в выбранный каталог.

Промпт остаётся на powerlevel10k.

## Интеграции в Kitty

`configs/kitty/start-shell.sh` запускает `pokemon-colorscripts -r` при
открытии нового окна Kitty, а затем запускает обычный `$SHELL`. Поэтому
покемон не появляется при каждом вложенном запуске zsh.

## Обновление конфигов

```bash
cd ~/dotfiles
git pull --ff-only
./bootstrap.sh --only link,theme
```

Новые пакеты и SDDM-тему при необходимости обновляют отдельными шагами:

```bash
./bootstrap.sh --only packages,aur,postgres-init,sddm,theme
```

## Бэкапы

Если `~/.config/kitty`, `~/.zshrc` или другой целевой путь уже
существует, установщик переносит его в
`~/.dotfiles-backup-YYYYMMDD-HHMMSS/` с сохранением относительного пути.
Вернуть можно обычным `mv`.

## Что в репозиторий не входит

- пароли, токены, SSH-ключи, `~/.dsh/.credentials.yaml`;
- cookies, логины, история и остальные базы профиля Zen;
- кеши, логи, `~/.config/pulse`, `dconf/user`, `session/` и бэкапы.

Для Zen переносится только оформление. Профиль браузера создаётся заново
и не содержит персональных данных.

## Проверка

```bash
bash -n bootstrap.sh
./bootstrap.sh --dry-run
```

После установки можно проверить отдельные компоненты:

```bash
waybar -c ~/.config/waybar/config.jsonc -l warn
rofi -theme ~/.config/rofi/themes/nord.rasi -dump-theme >/dev/null
nvim --headless -u NONE --cmd 'set rtp+=~/.config/nvim' \
  -c 'lua require("themes").load(); print(vim.g.colors_name)' -c 'qa'
```

Документация по слоям темизации лежит в
[configs/waybar/README.md](configs/waybar/README.md),
[configs/rofi/README.md](configs/rofi/README.md),
[configs/nvim/README.md](configs/nvim/README.md) и
[configs/sddm/themes/brodyga-nord/README.md](configs/sddm/themes/brodyga-nord/README.md).

## Подводные камни

- Если в `/etc/sddm.conf.d/` остался автологин, экран входа не
  появится. Установщик предупредит об этом, но файл не удаляет.
- Если включён другой display manager (`gdm`, `lightdm`, `ly`,
  `greetd`), его нужно отключить перед использованием `sddm`.
- SDDM запускает greeter через X11. На NVIDIA 580xx после обновления
  `xorg-server` до 26+ нужен `nvidia-580xx-utils` не ниже
  `580.196.11-3`: в нём есть `/usr/share/X11/xorg.conf.d/20-nvidia-ignore-abi.conf`
  с `Option "IgnoreABI" "1"`. Без него Xorg не загружает `nvidia_drv.so`,
  и SDDM остаётся на экране инициализации, хотя Hyprland (Wayland)
  запускается. Обновите пакет из AUR.
- Настройки мониторов в `hyprland.lua` универсальные (`preferred` /
  `auto`). Для конкретного ноутбука или нескольких мониторов их стоит
  поправить под себя.
- Hyprland запускает Waybar, но не запускает Dunst явно: уведомления
  поднимаются через D-Bus-активацию при первом `notify-send`.
