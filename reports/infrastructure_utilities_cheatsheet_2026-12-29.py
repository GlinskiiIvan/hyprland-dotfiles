import ast, re
from collections import defaultdict

def get_assign(path, name):
    tree = ast.parse(open(path, encoding='utf-8').read())
    for node in tree.body:
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == name for t in node.targets):
            return ast.literal_eval(node.value)
    raise KeyError(name)

EXCLUDED = get_assign('reports/user_terminal_utilities_report_2026-12-29.py', 'EXCLUDED')
TITLES = {
    'rust': 'rustc / cargo',
    'jre-openjdk': 'java',
    'clang': 'clang / clang++',
    'gcc': 'gcc / g++',
    'networkmanager': 'nmcli',
    'wpa_supplicant': 'wpa_supplicant / wpa_cli',
    'pipewire-jack': 'pw-jack',
    'wireplumber': 'wpctl',
    'bluez-utils': 'bluetoothctl',
    'nss': 'certutil / modutil',
    'libpulse': 'pactl / paplay',
    'gst-plugin-pipewire': 'gst-inspect-1.0',
    'valkey': 'valkey-cli',
    'android-udev': 'udevadm',
}

S = {
'python': [
 ('Версия Python', 'python --version'),
 ('Запустить скрипт', 'python script.py'),
 ('Выполнить выражение', "python -c 'print(1 + 2)'"),
 ('HTTP-сервер', 'python -m http.server 8000'),
 ('Форматировать JSON', 'python -m json.tool data.json'),
 ('Создать venv', 'python -m venv .venv'),
 ('Интерактивный REPL', 'python'),
],
'go': [
 ('Версия Go', 'go version'),
 ('Запустить файл', 'go run main.go'),
 ('Собрать бинарник', 'go build -o app .'),
 ('Прогнать тесты', 'go test ./...'),
 ('Создать модуль', 'go mod init example.com/app'),
 ('Подтянуть зависимости', 'go mod tidy'),
 ('Форматировать код', 'go fmt ./...'),
],
'nodejs': [
 ('Версия Node.js', 'node --version'),
 ('Запустить файл', 'node script.js'),
 ('Выполнить выражение', "node -e 'console.log(1 + 2)'"),
 ('Следить за файлом', 'node --watch app.js'),
 ('Режим отладки', 'node --inspect app.js'),
 ('Интерактивный REPL', 'node'),
],
'rust': [
 ('Версии инструментов', 'rustc --version && cargo --version'),
 ('Создать проект', 'cargo new app'),
 ('Запустить проект', 'cargo run'),
 ('Release-сборка', 'cargo build --release'),
 ('Запустить тесты', 'cargo test'),
 ('Форматировать код', 'cargo fmt'),
 ('Скомпилировать файл', 'rustc main.rs -o main'),
],
'jre-openjdk': [
 ('Версия Java', 'java --version'),
 ('Запустить JAR', 'java -jar app.jar'),
 ('Ограничить память', 'java -Xmx2g -jar app.jar'),
 ('Список модулей', 'java --list-modules'),
 ('Запустить класс', 'java -cp libs/* Main'),
],
'perl': [
 ('Версия Perl', 'perl --version'),
 ('Запустить скрипт', 'perl script.pl'),
 ('Однострочник', 'perl -e \'print "hi\\n"\''),
 ('Проверить синтаксис', 'perl -c script.pl'),
 ('Запустить с модулем', 'perl -MList::Util -e 1'),
],
'lua': [
 ('Версия Lua', 'lua -v'),
 ('Запустить скрипт', 'lua script.lua'),
 ('Однострочник', "lua -e 'print(1 + 2)'"),
 ('Интерактивный режим', 'lua -i'),
 ('Загрузить модуль', 'lua -l mymodule'),
],
'luajit': [
 ('Версия LuaJIT', 'luajit -v'),
 ('Запустить скрипт', 'luajit script.lua'),
 ('Однострочник', "luajit -e 'print(1 + 2)'"),
 ('Показать JIT-события', 'luajit -jv script.lua'),
 ('Интерактивный режим', 'luajit -i'),
],
'clang': [
 ('Версия Clang', 'clang --version'),
 ('Собрать C', 'clang main.c -o main'),
 ('Собрать C++', 'clang++ main.cpp -o main'),
 ('С предупреждениями', 'clang -Wall -Wextra main.c -o main'),
 ('Отладочная сборка', 'clang -g -O0 main.c -o main'),
 ('ASan', 'clang -fsanitize=address -g main.c -o main'),
],
'gcc': [
 ('Версия GCC', 'gcc --version'),
 ('Собрать C', 'gcc main.c -o main'),
 ('Собрать C++', 'g++ main.cpp -o main'),
 ('С предупреждениями', 'gcc -Wall -Wextra main.c -o main'),
 ('Отладочная сборка', 'gcc -g -O0 main.c -o main'),
 ('Собрать библиотеку', 'gcc -shared -fPIC lib.c -o lib.so'),
],
'base-devel': [
 ('Собрать AUR-пакет', 'makepkg -si'),
 ('Собрать из исходников', './configure && make'),
 ('Установить собранное', 'sudo make install'),
 ('Проверить сборку', 'make check'),
 ('Флаги pkg-config', 'pkg-config --cflags --libs openssl'),
 ('Обновить autotools', 'autoreconf -fi'),
],
'networkmanager': [
 ('Общий статус', 'nmcli general status'),
 ('Список устройств', 'nmcli device status'),
 ('Wi-Fi сети', 'nmcli device wifi list'),
 ('Подключиться к Wi-Fi', "nmcli device wifi connect SSID password 'PASSWORD'"),
 ('Список подключений', 'nmcli connection show'),
 ('Поднять подключение', 'nmcli connection up NAME'),
 ('Опустить подключение', 'nmcli connection down NAME'),
],
'wpa_supplicant': [
 ('Посчитать хэш пароля', 'wpa_passphrase SSID password'),
 ('Запустить в фоне', 'sudo wpa_supplicant -i wlan0 -c /etc/wpa_supplicant/wpa_supplicant.conf -B'),
 ('Статус', 'wpa_cli -i wlan0 status'),
 ('Сканировать сети', 'wpa_cli -i wlan0 scan'),
 ('Перечитать конфиг', 'wpa_cli -i wlan0 reconfigure'),
 ('Сервис', 'systemctl status wpa_supplicant'),
],
'pipewire': [
 ('Статус', 'systemctl --user status pipewire'),
 ('Перезапуск', 'systemctl --user restart pipewire'),
 ('Информация о ядре', 'pw-cli info 0'),
 ('Дамп графа', 'pw-dump'),
 ('Мониторинг', 'pw-mon'),
 ('Воспроизвести', 'pw-play file.ogg'),
 ('Записать', 'pw-record out.wav'),
],
'pipewire-pulse': [
 ('Статус', 'systemctl --user status pipewire-pulse'),
 ('Перезапуск', 'systemctl --user restart pipewire-pulse'),
 ('Информация Pulse', 'pactl info'),
 ('Список sink', 'pactl list short sinks'),
 ('Список source', 'pactl list short sources'),
 ('Громкость', 'pactl set-sink-volume @DEFAULT_SINK@ 50%'),
],
'pipewire-alsa': [
 ('Файлы пакета', 'pacman -Ql pipewire-alsa'),
 ('Показать ALSA-конфиг', 'cat /etc/alsa/conf.d/99-pipewire-default.conf'),
 ('Узлы PipeWire', 'pw-cli list-objects Node'),
 ('Проверить Pulse-слой', 'pactl info'),
 ('Статус PipeWire', 'systemctl --user status pipewire'),
],
'pipewire-jack': [
 ('Запустить JACK-программу', 'pw-jack program'),
 ('Показать помощь', 'pw-jack -h'),
 ('Задать частоту', 'pw-jack -s 48000 program'),
 ('Задать период', 'pw-jack -p 1024 program'),
 ('Узлы PipeWire', 'pw-cli list-objects Node'),
],
'wireplumber': [
 ('Статус сервиса', 'systemctl --user status wireplumber'),
 ('Перезапуск', 'systemctl --user restart wireplumber'),
 ('Общий статус аудио', 'wpctl status'),
 ('Громкость sink', 'wpctl get-volume @DEFAULT_AUDIO_SINK@'),
 ('Установить громкость', 'wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%'),
 ('Mute toggle', 'wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle'),
],
'bluez': [
 ('Статус сервиса', 'systemctl status bluetooth'),
 ('Перезапуск', 'sudo systemctl restart bluetooth'),
 ('Логи', 'journalctl -u bluetooth -f'),
 ('Проверить rfkill', 'rfkill list bluetooth'),
 ('Включить сервис', 'sudo systemctl enable --now bluetooth'),
],
'bluez-utils': [
 ('Включить адаптер', 'bluetoothctl power on'),
 ('Сканировать', 'bluetoothctl scan on'),
 ('Список устройств', 'bluetoothctl devices'),
 ('Сопрячь устройство', 'bluetoothctl pair MAC'),
 ('Подключить устройство', 'bluetoothctl connect MAC'),
 ('Информация об устройстве', 'bluetoothctl info MAC'),
 ('Интерактивный режим', 'bluetoothctl'),
],
'nss': [
 ('Версия NSS', 'pkg-config --modversion nss'),
 ('Флаги сборки', 'pkg-config --cflags --libs nss'),
 ('Сертификаты в базе', 'certutil -L -d sql:$HOME/.pki/nssdb'),
 ('Список модулей', 'modutil -list -dbdir sql:$HOME/.pki/nssdb'),
 ('Добавить сертификат', 'certutil -A -n Name -t "C,," -i cert.pem -d sql:$HOME/.pki/nssdb'),
],
'dbus-glib': [
 ('Версия библиотеки', 'pkg-config --modversion dbus-glib-1'),
 ('Флаги сборки', 'pkg-config --cflags --libs dbus-glib-1'),
 ('Информация о пакете', 'pacman -Qi dbus-glib'),
],
'libpulse': [
 ('Информация о звуке', 'pactl info'),
 ('Список sink', 'pactl list short sinks'),
 ('Список source', 'pactl list short sources'),
 ('Громкость', 'pactl set-sink-volume @DEFAULT_SINK@ 50%'),
 ('Mute toggle', 'pactl set-sink-mute @DEFAULT_SINK@ toggle'),
 ('Воспроизвести файл', 'paplay file.wav'),
],
'gst-plugin-pipewire': [
 ('Проверить плагин', 'gst-inspect-1.0 pipewire'),
 ('Проверить источник', 'gst-inspect-1.0 pipewiresrc'),
 ('Проверить приёмник', 'gst-inspect-1.0 pipewiresink'),
 ('Список плагинов', 'gst-inspect-1.0 --list-plugins'),
],
'postgresql': [
 ('Запустить сервис', 'sudo systemctl start postgresql'),
 ('Статус сервиса', 'systemctl status postgresql'),
 ('Подключиться', 'sudo -iu postgres psql'),
 ('Создать БД', 'sudo -iu postgres createdb mydb'),
 ('Создать пользователя', 'sudo -iu postgres createuser alice'),
 ('Сделать дамп', 'pg_dump mydb > dump.sql'),
 ('Восстановить дамп', 'psql mydb < dump.sql'),
 ('Подключиться по TCP', 'psql -h localhost -U postgres'),
],
'samba': [
 ('Запустить сервис', 'sudo systemctl start smb'),
 ('Статус сервиса', 'systemctl status smb'),
 ('Пароль Samba', 'sudo smbpasswd -a USER'),
 ('Проверить конфиг', 'sudo testparm -s'),
 ('Список ресурсов', 'smbclient -L localhost -U USER'),
 ('Подключиться к шаре', 'smbclient //localhost/share -U USER'),
 ('Включить сервис', 'sudo systemctl enable --now smb'),
],
'valkey': [
 ('Запустить сервис', 'sudo systemctl start valkey'),
 ('Статус сервиса', 'systemctl status valkey'),
 ('Ping', 'valkey-cli ping'),
 ('Записать ключ', 'valkey-cli set key value'),
 ('Прочитать ключ', 'valkey-cli get key'),
 ('Информация', 'valkey-cli info'),
 ('Список ключей', 'valkey-cli --scan'),
 ('Конфиг', 'valkey-cli CONFIG GET maxmemory'),
],
'android-udev': [
 ('Перезагрузить правила', 'sudo udevadm control --reload-rules'),
 ('Применить правила', 'sudo udevadm trigger'),
 ('Проверить Android-устройство', 'adb devices'),
 ('Атрибуты USB-устройства', 'udevadm info -a -n /dev/bus/usb/001/002'),
 ('Файлы пакета', 'pacman -Ql android-udev'),
],
'poppler-data': [
 ('Проверить пакет', 'pacman -Q poppler-data'),
 ('Файлы пакета', 'pacman -Ql poppler-data'),
 ('Извлечь текст CJK PDF', 'pdftotext cjk.pdf -'),
 ('Проверить CJK PDF', 'pdfinfo cjk.pdf'),
],
'tesseract-data-eng': [
 ('Проверить пакет', 'pacman -Q tesseract-data-eng'),
 ('Файлы пакета', 'pacman -Ql tesseract-data-eng'),
 ('Проверить языковые данные', 'tesseract --list-langs'),
 ('Распознать английский текст', 'tesseract image.png stdout -l eng'),
],
'tesseract-data-rus': [
 ('Проверить пакет', 'pacman -Q tesseract-data-rus'),
 ('Файлы пакета', 'pacman -Ql tesseract-data-rus'),
 ('Проверить языковые данные', 'tesseract --list-langs'),
 ('Распознать русский текст', 'tesseract image.png stdout -l rus'),
],
}

PURPOSE = {
'rust': 'Компилятор Rust; пакет также предоставляет rustc, cargo и rustfmt.',
'jre-openjdk': 'Java Runtime Environment OpenJDK.',
'networkmanager': 'Управление сетевыми подключениями (CLI: nmcli).',
'wpa_supplicant': 'Подключение к Wi-Fi WPA/WPA2.',
'pipewire': 'Медиасервер PipeWire.',
'pipewire-pulse': 'PulseAudio-совместимый сервис PipeWire.',
'pipewire-alsa': 'ALSA-плагин PipeWire.',
'pipewire-jack': 'JACK-совместимый слой PipeWire.',
'wireplumber': 'Менеджер сессий PipeWire; CLI: wpctl.',
'bluez': 'Стек и демон Bluetooth.',
'bluez-utils': 'Утилиты Bluetooth, включая bluetoothctl.',
'nss': 'NSS: TLS/криптография и хранилище сертификатов.',
'dbus-glib': 'GLib-обвязка D-Bus (библиотека для сборки).',
'libpulse': 'Клиентская библиотека PulseAudio; CLI: pactl, paplay.',
'gst-plugin-pipewire': 'GStreamer-плагин PipeWire.',
'postgresql': 'Сервер PostgreSQL; сервис не включается автоматически.',
'samba': 'Samba (SMB/CIFS); сервис не включается автоматически.',
'valkey': 'Сервер Valkey, Redis-совместимый; сервис не включается автоматически.',
'android-udev': 'udev-правила для Android-устройств.',
'poppler-data': 'Данные для PDF с CJK-кодировками.',
'tesseract-data-eng': 'Английские языковые данные OCR.',
'tesseract-data-rus': 'Русские языковые данные OCR.',
}

text = open('docs/starter.md', encoding='utf-8').read()
secs = re.findall(r'^### (\w+)\.txt — .*?\((\d+)\)\n\n\| Пакет \| Краткое описание \|\n\|---\|---\|\n((?:\|.*\n)+)', text, re.M)
desc = {}
for sec, n, body in secs:
    for line in body.strip().splitlines():
        m = re.match(r'\| `([^`]+)` \| (.*?) \|$', line)
        if m:
            desc[m.group(1)] = (sec, m.group(2))

CAT_ORDER = list(EXCLUDED.keys())
entries_by_cat = defaultdict(list)
for cat in CAT_ORDER:
    for p in EXCLUDED[cat]:
        if p not in S:
            raise KeyError(p)
        title = TITLES.get(p, p)
        note = None if title == p else f'пакет {p}'
        purpose = PURPOSE.get(p, desc[p][1].replace('`', ''))
        entries_by_cat[cat].append({'title': title, 'note': note, 'purpose': purpose, 'scenarios': S[p]})
    entries_by_cat[cat].sort(key=lambda e: e['title'].lower())
total = sum(len(v) for v in entries_by_cat.values())
assert total == 31, total

def ts(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

preamble = r'''#set document(title: "Шпаргалка: служебные утилиты и инфраструктура", author: "Анализ репозитория dotfiles")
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
'''

# Summary table
summary_lines = []
for cat in CAT_ORDER:
    summary_lines.append(f'  [{cat}], [{len(EXCLUDED[cat])}],')
summary_table = f'''#table(
  columns: (1fr, auto),
  inset: (x: 4pt, y: 2pt),
  stroke: 0.35pt + line,
  fill: (x, y) => if y == 0 {{ rgb("#eaf1f8") }} else {{ white }},
  table.header([*Категория*], [*Пакетов*]),
{chr(10).join(summary_lines)}
)'''

head = f'''#block(fill: navy, inset: 14pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 7.5pt)[ШПАРГАЛКА]
  #v(3pt)
  #text(fill: white, size: 23pt, weight: "bold")[Служебные утилиты]
  #v(1pt)
  #text(fill: soft, size: 11pt)[Рантаймы, сервисы, библиотеки и инфраструктура]
  #v(5pt)
  #text(fill: soft, size: 8pt)[пакетов: {total} · категорий: {len(CAT_ORDER)} · по состоянию на 29 декабря 2026 г.]
]

#v(6pt)
Этот читшит дополняет пользовательскую шпаргалку: в него попали пакеты группы Utils (всего {total}), которые не являются повседневными CLI-утилитами. Для компиляторов и рантаймов показаны команды запуска и сборки, для сервисов — управление через `systemctl` и профильные CLI, для библиотек и data-пакетов — проверка и использование через другие инструменты.

#v(4pt)
{summary_table}

#v(4pt)
Сервисы PostgreSQL, Samba и Valkey стартер не включает автоматически — их запускают вручную. У библиотек и data-пакетов может не быть собственной команды; в таких блоках показаны проверочные команды и вызов через связанные утилиты.

'''

body = ''
for cat in CAT_ORDER:
    items = entries_by_cat[cat]
    body += f'= {cat} — {len(items)}\n\n'
    for e in items:
        body += f'#tool({ts(e["title"])}, {"none" if e["note"] is None else ts(e["note"])}, {ts(e["purpose"])},\n'
        for scenario, command in e['scenarios']:
            body += f'  {ts(scenario)}, cmd({ts(command)}),\n'
        body += ')\n\n'

tail = '''
#v(4pt)
#block(fill: soft, inset: 10pt, radius: 4pt)[
  #text(size: 7.3pt, fill: muted)[Группы и состав взяты из первого отчёта: 10 языков/рантаймов, base-devel, 9 сервисов и демонов, 4 библиотеки-зависимости, 3 серверных пакета, 2 data/udev-пакета. Команды с `sudo` требуют прав администратора; для сервисов проверяйте, включён ли он через `systemctl status`.]
]
'''

open('reports/infrastructure_utilities_cheatsheet_2026-12-29.typ','w',encoding='utf-8').write(preamble + '\n' + head + body + tail)
print('packages:', total, 'categories:', {c: len(v) for c, v in entries_by_cat.items()})
