#set document(title: "Шпаргалка: служебные утилиты и инфраструктура", author: "Анализ репозитория dotfiles")
#set page(paper: "a4", margin: (x: 11mm, y: 12mm), numbering: "1 / 1")
#set text(font: ("DejaVu Sans",), size: 7.8pt, lang: "ru", hyphenate: true)
#set par(leading: 0.45em, justify: true)

#let navy = rgb("#1f3a5f")
#let teal = rgb("#2a7f8f")
#let ink = rgb("#25313d")
#let muted = rgb("#5f6f7e")
#let line = rgb("#c9d6e3")
#let soft = rgb("#eef3f8")

#show heading.where(level: 1): it => block(above: 12pt, below: 5pt, text(size: 15pt, weight: "bold", fill: navy, it.body))

#let cmd(s) = raw(s)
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

#block(fill: navy, inset: 14pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 7.5pt)[ШПАРГАЛКА]
  #v(3pt)
  #text(fill: white, size: 23pt, weight: "bold")[Служебные утилиты]
  #v(1pt)
  #text(fill: soft, size: 11pt)[Рантаймы, сервисы, библиотеки и инфраструктура]
  #v(5pt)
  #text(fill: soft, size: 8pt)[пакетов: 31 · категорий: 6 · по состоянию на 29 декабря 2026 г.]
]

#v(6pt)
Этот читшит дополняет пользовательскую шпаргалку: в него попали пакеты группы Utils (всего 31), которые не являются повседневными CLI-утилитами. Для компиляторов и рантаймов показаны команды запуска и сборки, для сервисов — управление через `systemctl` и профильные CLI, для библиотек и data-пакетов — проверка и использование через другие инструменты.

#v(4pt)
#table(
  columns: (1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 { rgb("#eaf1f8") } else { white },
  table.header([*Категория*], [*Пакетов*]),
  [Языки, компиляторы и рантаймы], [10],
  [Сборка AUR], [1],
  [Системные сервисы и демоны], [9],
  [Библиотеки-зависимости], [4],
  [Серверные пакеты], [3],
  [Данные и udev-правила], [4],
)

#v(4pt)
Сервисы PostgreSQL, Samba и Valkey стартер не включает автоматически — их запускают вручную. У библиотек и data-пакетов может не быть собственной команды; в таких блоках показаны проверочные команды и вызов через связанные утилиты.

= Языки, компиляторы и рантаймы — 10

#tool("clang / clang++", "пакет clang", "Компилятор C/C++ семейства Clang/LLVM.",
  "Версия Clang", cmd("clang --version"),
  "Собрать C", cmd("clang main.c -o main"),
  "Собрать C++", cmd("clang++ main.cpp -o main"),
  "С предупреждениями", cmd("clang -Wall -Wextra main.c -o main"),
  "Отладочная сборка", cmd("clang -g -O0 main.c -o main"),
  "ASan", cmd("clang -fsanitize=address -g main.c -o main"),
)

#tool("gcc / g++", "пакет gcc", "Компилятор C/C++ GNU Compiler Collection.",
  "Версия GCC", cmd("gcc --version"),
  "Собрать C", cmd("gcc main.c -o main"),
  "Собрать C++", cmd("g++ main.cpp -o main"),
  "С предупреждениями", cmd("gcc -Wall -Wextra main.c -o main"),
  "Отладочная сборка", cmd("gcc -g -O0 main.c -o main"),
  "Собрать библиотеку", cmd("gcc -shared -fPIC lib.c -o lib.so"),
)

#tool("go", none, "Компилятор Go.",
  "Версия Go", cmd("go version"),
  "Запустить файл", cmd("go run main.go"),
  "Собрать бинарник", cmd("go build -o app ."),
  "Прогнать тесты", cmd("go test ./..."),
  "Создать модуль", cmd("go mod init example.com/app"),
  "Подтянуть зависимости", cmd("go mod tidy"),
  "Форматировать код", cmd("go fmt ./..."),
)

#tool("java", "пакет jre-openjdk", "Java Runtime Environment OpenJDK.",
  "Версия Java", cmd("java --version"),
  "Запустить JAR", cmd("java -jar app.jar"),
  "Ограничить память", cmd("java -Xmx2g -jar app.jar"),
  "Список модулей", cmd("java --list-modules"),
  "Запустить класс", cmd("java -cp libs/* Main"),
)

#tool("lua", none, "Интерпретатор Lua.",
  "Версия Lua", cmd("lua -v"),
  "Запустить скрипт", cmd("lua script.lua"),
  "Однострочник", cmd("lua -e 'print(1 + 2)'"),
  "Интерактивный режим", cmd("lua -i"),
  "Загрузить модуль", cmd("lua -l mymodule"),
)

#tool("luajit", none, "JIT-компилятор Lua 5.1.",
  "Версия LuaJIT", cmd("luajit -v"),
  "Запустить скрипт", cmd("luajit script.lua"),
  "Однострочник", cmd("luajit -e 'print(1 + 2)'"),
  "Показать JIT-события", cmd("luajit -jv script.lua"),
  "Интерактивный режим", cmd("luajit -i"),
)

#tool("nodejs", none, "Среда выполнения JavaScript Node.js.",
  "Версия Node.js", cmd("node --version"),
  "Запустить файл", cmd("node script.js"),
  "Выполнить выражение", cmd("node -e 'console.log(1 + 2)'"),
  "Следить за файлом", cmd("node --watch app.js"),
  "Режим отладки", cmd("node --inspect app.js"),
  "Интерактивный REPL", cmd("node"),
)

#tool("perl", none, "Интерпретатор Perl.",
  "Версия Perl", cmd("perl --version"),
  "Запустить скрипт", cmd("perl script.pl"),
  "Однострочник", cmd("perl -e 'print \"hi\\n\"'"),
  "Проверить синтаксис", cmd("perl -c script.pl"),
  "Запустить с модулем", cmd("perl -MList::Util -e 1"),
)

#tool("python", none, "Python 3; venv и ensurepip уже внутри.",
  "Версия Python", cmd("python --version"),
  "Запустить скрипт", cmd("python script.py"),
  "Выполнить выражение", cmd("python -c 'print(1 + 2)'"),
  "HTTP-сервер", cmd("python -m http.server 8000"),
  "Форматировать JSON", cmd("python -m json.tool data.json"),
  "Создать venv", cmd("python -m venv .venv"),
  "Интерактивный REPL", cmd("python"),
)

#tool("rustc / cargo", "пакет rust", "Компилятор Rust; пакет также предоставляет rustc, cargo и rustfmt.",
  "Версии инструментов", cmd("rustc --version && cargo --version"),
  "Создать проект", cmd("cargo new app"),
  "Запустить проект", cmd("cargo run"),
  "Release-сборка", cmd("cargo build --release"),
  "Запустить тесты", cmd("cargo test"),
  "Форматировать код", cmd("cargo fmt"),
  "Скомпилировать файл", cmd("rustc main.rs -o main"),
)

= Сборка AUR — 1

#tool("base-devel", none, "Инструменты сборки AUR-пакетов.",
  "Собрать AUR-пакет", cmd("makepkg -si"),
  "Собрать из исходников", cmd("./configure && make"),
  "Установить собранное", cmd("sudo make install"),
  "Проверить сборку", cmd("make check"),
  "Флаги pkg-config", cmd("pkg-config --cflags --libs openssl"),
  "Обновить autotools", cmd("autoreconf -fi"),
)

= Системные сервисы и демоны — 9

#tool("bluetoothctl", "пакет bluez-utils", "Утилиты Bluetooth, включая bluetoothctl.",
  "Включить адаптер", cmd("bluetoothctl power on"),
  "Сканировать", cmd("bluetoothctl scan on"),
  "Список устройств", cmd("bluetoothctl devices"),
  "Сопрячь устройство", cmd("bluetoothctl pair MAC"),
  "Подключить устройство", cmd("bluetoothctl connect MAC"),
  "Информация об устройстве", cmd("bluetoothctl info MAC"),
  "Интерактивный режим", cmd("bluetoothctl"),
)

#tool("bluez", none, "Стек и демон Bluetooth.",
  "Статус сервиса", cmd("systemctl status bluetooth"),
  "Перезапуск", cmd("sudo systemctl restart bluetooth"),
  "Логи", cmd("journalctl -u bluetooth -f"),
  "Проверить rfkill", cmd("rfkill list bluetooth"),
  "Включить сервис", cmd("sudo systemctl enable --now bluetooth"),
)

#tool("nmcli", "пакет networkmanager", "Управление сетевыми подключениями (CLI: nmcli).",
  "Общий статус", cmd("nmcli general status"),
  "Список устройств", cmd("nmcli device status"),
  "Wi-Fi сети", cmd("nmcli device wifi list"),
  "Подключиться к Wi-Fi", cmd("nmcli device wifi connect SSID password 'PASSWORD'"),
  "Список подключений", cmd("nmcli connection show"),
  "Поднять подключение", cmd("nmcli connection up NAME"),
  "Опустить подключение", cmd("nmcli connection down NAME"),
)

#tool("pipewire", none, "Медиасервер PipeWire.",
  "Статус", cmd("systemctl --user status pipewire"),
  "Перезапуск", cmd("systemctl --user restart pipewire"),
  "Информация о ядре", cmd("pw-cli info 0"),
  "Дамп графа", cmd("pw-dump"),
  "Мониторинг", cmd("pw-mon"),
  "Воспроизвести", cmd("pw-play file.ogg"),
  "Записать", cmd("pw-record out.wav"),
)

#tool("pipewire-alsa", none, "ALSA-плагин PipeWire.",
  "Файлы пакета", cmd("pacman -Ql pipewire-alsa"),
  "Показать ALSA-конфиг", cmd("cat /etc/alsa/conf.d/99-pipewire-default.conf"),
  "Узлы PipeWire", cmd("pw-cli list-objects Node"),
  "Проверить Pulse-слой", cmd("pactl info"),
  "Статус PipeWire", cmd("systemctl --user status pipewire"),
)

#tool("pipewire-pulse", none, "PulseAudio-совместимый сервис PipeWire.",
  "Статус", cmd("systemctl --user status pipewire-pulse"),
  "Перезапуск", cmd("systemctl --user restart pipewire-pulse"),
  "Информация Pulse", cmd("pactl info"),
  "Список sink", cmd("pactl list short sinks"),
  "Список source", cmd("pactl list short sources"),
  "Громкость", cmd("pactl set-sink-volume @DEFAULT_SINK@ 50%"),
)

#tool("pw-jack", "пакет pipewire-jack", "JACK-совместимый слой PipeWire.",
  "Запустить JACK-программу", cmd("pw-jack program"),
  "Показать помощь", cmd("pw-jack -h"),
  "Задать частоту", cmd("pw-jack -s 48000 program"),
  "Задать период", cmd("pw-jack -p 1024 program"),
  "Узлы PipeWire", cmd("pw-cli list-objects Node"),
)

#tool("wpa_supplicant / wpa_cli", "пакет wpa_supplicant", "Подключение к Wi-Fi WPA/WPA2.",
  "Посчитать хэш пароля", cmd("wpa_passphrase SSID password"),
  "Запустить в фоне", cmd("sudo wpa_supplicant -i wlan0 -c /etc/wpa_supplicant/wpa_supplicant.conf -B"),
  "Статус", cmd("wpa_cli -i wlan0 status"),
  "Сканировать сети", cmd("wpa_cli -i wlan0 scan"),
  "Перечитать конфиг", cmd("wpa_cli -i wlan0 reconfigure"),
  "Сервис", cmd("systemctl status wpa_supplicant"),
)

#tool("wpctl", "пакет wireplumber", "Менеджер сессий PipeWire; CLI: wpctl.",
  "Статус сервиса", cmd("systemctl --user status wireplumber"),
  "Перезапуск", cmd("systemctl --user restart wireplumber"),
  "Общий статус аудио", cmd("wpctl status"),
  "Громкость sink", cmd("wpctl get-volume @DEFAULT_AUDIO_SINK@"),
  "Установить громкость", cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%"),
  "Mute toggle", cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
)

= Библиотеки-зависимости — 4

#tool("certutil / modutil", "пакет nss", "NSS: TLS/криптография и хранилище сертификатов.",
  "Версия NSS", cmd("pkg-config --modversion nss"),
  "Флаги сборки", cmd("pkg-config --cflags --libs nss"),
  "Сертификаты в базе", cmd("certutil -L -d sql:$HOME/.pki/nssdb"),
  "Список модулей", cmd("modutil -list -dbdir sql:$HOME/.pki/nssdb"),
  "Добавить сертификат", cmd("certutil -A -n Name -t \"C,,\" -i cert.pem -d sql:$HOME/.pki/nssdb"),
)

#tool("dbus-glib", none, "GLib-обвязка D-Bus (библиотека для сборки).",
  "Версия библиотеки", cmd("pkg-config --modversion dbus-glib-1"),
  "Флаги сборки", cmd("pkg-config --cflags --libs dbus-glib-1"),
  "Информация о пакете", cmd("pacman -Qi dbus-glib"),
)

#tool("gst-inspect-1.0", "пакет gst-plugin-pipewire", "GStreamer-плагин PipeWire.",
  "Проверить плагин", cmd("gst-inspect-1.0 pipewire"),
  "Проверить источник", cmd("gst-inspect-1.0 pipewiresrc"),
  "Проверить приёмник", cmd("gst-inspect-1.0 pipewiresink"),
  "Список плагинов", cmd("gst-inspect-1.0 --list-plugins"),
)

#tool("pactl / paplay", "пакет libpulse", "Клиентская библиотека PulseAudio; CLI: pactl, paplay.",
  "Информация о звуке", cmd("pactl info"),
  "Список sink", cmd("pactl list short sinks"),
  "Список source", cmd("pactl list short sources"),
  "Громкость", cmd("pactl set-sink-volume @DEFAULT_SINK@ 50%"),
  "Mute toggle", cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"),
  "Воспроизвести файл", cmd("paplay file.wav"),
)

= Серверные пакеты — 3

#tool("postgresql", none, "Сервер PostgreSQL; сервис не включается автоматически.",
  "Запустить сервис", cmd("sudo systemctl start postgresql"),
  "Статус сервиса", cmd("systemctl status postgresql"),
  "Подключиться", cmd("sudo -iu postgres psql"),
  "Создать БД", cmd("sudo -iu postgres createdb mydb"),
  "Создать пользователя", cmd("sudo -iu postgres createuser alice"),
  "Сделать дамп", cmd("pg_dump mydb > dump.sql"),
  "Восстановить дамп", cmd("psql mydb < dump.sql"),
  "Подключиться по TCP", cmd("psql -h localhost -U postgres"),
)

#tool("samba", none, "Samba (SMB/CIFS); сервис не включается автоматически.",
  "Запустить сервис", cmd("sudo systemctl start smb"),
  "Статус сервиса", cmd("systemctl status smb"),
  "Пароль Samba", cmd("sudo smbpasswd -a USER"),
  "Проверить конфиг", cmd("sudo testparm -s"),
  "Список ресурсов", cmd("smbclient -L localhost -U USER"),
  "Подключиться к шаре", cmd("smbclient //localhost/share -U USER"),
  "Включить сервис", cmd("sudo systemctl enable --now smb"),
)

#tool("valkey-cli", "пакет valkey", "Сервер Valkey, Redis-совместимый; сервис не включается автоматически.",
  "Запустить сервис", cmd("sudo systemctl start valkey"),
  "Статус сервиса", cmd("systemctl status valkey"),
  "Ping", cmd("valkey-cli ping"),
  "Записать ключ", cmd("valkey-cli set key value"),
  "Прочитать ключ", cmd("valkey-cli get key"),
  "Информация", cmd("valkey-cli info"),
  "Список ключей", cmd("valkey-cli --scan"),
  "Конфиг", cmd("valkey-cli CONFIG GET maxmemory"),
)

= Данные и udev-правила — 4

#tool("poppler-data", none, "Данные для PDF с CJK-кодировками.",
  "Проверить пакет", cmd("pacman -Q poppler-data"),
  "Файлы пакета", cmd("pacman -Ql poppler-data"),
  "Извлечь текст CJK PDF", cmd("pdftotext cjk.pdf -"),
  "Проверить CJK PDF", cmd("pdfinfo cjk.pdf"),
)

#tool("tesseract-data-eng", none, "Английские языковые данные OCR.",
  "Проверить пакет", cmd("pacman -Q tesseract-data-eng"),
  "Файлы пакета", cmd("pacman -Ql tesseract-data-eng"),
  "Проверить языковые данные", cmd("tesseract --list-langs"),
  "Распознать английский текст", cmd("tesseract image.png stdout -l eng"),
)

#tool("tesseract-data-rus", none, "Русские языковые данные OCR.",
  "Проверить пакет", cmd("pacman -Q tesseract-data-rus"),
  "Файлы пакета", cmd("pacman -Ql tesseract-data-rus"),
  "Проверить языковые данные", cmd("tesseract --list-langs"),
  "Распознать русский текст", cmd("tesseract image.png stdout -l rus"),
)

#tool("udevadm", "пакет android-udev", "udev-правила для Android-устройств.",
  "Перезагрузить правила", cmd("sudo udevadm control --reload-rules"),
  "Применить правила", cmd("sudo udevadm trigger"),
  "Проверить Android-устройство", cmd("adb devices"),
  "Атрибуты USB-устройства", cmd("udevadm info -a -n /dev/bus/usb/001/002"),
  "Файлы пакета", cmd("pacman -Ql android-udev"),
)


#v(4pt)
#block(fill: soft, inset: 10pt, radius: 4pt)[
  #text(size: 7.3pt, fill: muted)[Группы и состав взяты из первого отчёта: 10 языков/рантаймов, base-devel, 9 сервисов и демонов, 4 библиотеки-зависимости, 3 серверных пакета, 2 data/udev-пакета. Команды с `sudo` требуют прав администратора; для сервисов проверяйте, включён ли он через `systemctl status`.]
]
