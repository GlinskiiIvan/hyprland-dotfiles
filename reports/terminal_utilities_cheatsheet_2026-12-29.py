import ast, re
from collections import defaultdict

def get_assign(path, name):
    tree = ast.parse(open(path, encoding='utf-8').read())
    for node in tree.body:
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == name for t in node.targets):
            return ast.literal_eval(node.value)
    raise KeyError(name)

old_M = get_assign('reports/package_interface_report_2026-12-29.py', 'M')
EXCLUDED = get_assign('reports/user_terminal_utilities_report_2026-12-29.py', 'EXCLUDED')
excluded_names = {p for pkgs in EXCLUDED.values() for p in pkgs}
included = {p: v for p, v in old_M.items() if v[0] == 'utils' and p not in excluded_names}
assert len(included) == 70, len(included)

TEX = ['texlive-latexextra', 'texlive-binextra', 'texlive-fontsrecommended', 'texlive-langcyrillic', 'texlive-xetex']

TITLES = {
'7zip': '7z', 'ripgrep': 'rg', 'ripgrep-all': 'rga',
'poppler': 'pdftotext / pdfinfo / pdftoppm', 'procps-ng': 'ps / top / kill',
'wl-clipboard': 'wl-copy / wl-paste', 'perl-image-exiftool': 'exiftool',
'python-pip': 'pip', 'gawk': 'awk / gawk', 'android-tools': 'adb / fastboot',
'imagemagick': 'magick', 'pandoc-cli': 'pandoc', 'docker-buildx': 'docker buildx',
'docker-compose': 'docker compose', 'lm_sensors': 'sensors',
'xdg-utils': 'xdg-open / xdg-mime', 'pokemon-colorscripts-git': 'pokemon-colorscripts',
'csvkit': 'csvlook / csvcut / csvgrep', 'zoxide': 'zoxide (z, zi)',
'wireguard-tools': 'wg / wg-quick',
}

S = {
'hyprshot': [
 ('Скриншот всего экрана', 'hyprshot -m output'),
 ('Скриншот области', 'hyprshot -m region'),
 ('Скриншот окна', 'hyprshot -m window'),
 ('Сохранить в другой каталог', 'hyprshot -m region -o ~/Pictures/Screenshots'),
],
'tesseract': [
 ('Распознать текст на изображении', 'tesseract image.png stdout -l rus+eng'),
 ('Сохранить результат в файл', 'tesseract image.png out -l rus+eng'),
 ('Распознать PDF', 'tesseract scan.pdf stdout -l rus+eng'),
 ('Сохранить распознанный PDF', 'tesseract image.png out pdf -l rus+eng'),
 ('Список установленных языков', 'tesseract --list-langs'),
],
'7zip': [
 ('Посмотреть содержимое архива', '7z l archive.7z'),
 ('Создать архив', '7z a archive.7z dir/'),
 ('Распаковать архив', '7z x archive.7z'),
 ('Распаковать в каталог', '7z x archive.7z -oout/'),
 ('Добавить файл в архив', '7z a archive.7z file.txt'),
 ('Проверить целостность', '7z t archive.7z'),
],
'bat': [
 ('Посмотреть файл', 'bat file.txt'),
 ('Без заголовков и номеров', 'bat -p file.txt'),
 ('Явно задать язык', 'bat -l json data.json'),
 ('Показать непечатаемые символы', 'bat -A file.txt'),
 ('Только диапазон строк', 'bat -r 10:20 file.txt'),
 ('Несколько файлов', 'bat file1 file2'),
],
'dust': [
 ('Крупнейшие каталоги', 'dust'),
 ('Ограничить глубину', 'dust -d 2'),
 ('Показать N крупнейших', 'dust -n 20'),
 ('Полные пути', 'dust -p /var'),
 ('Игнорировать каталог', 'dust -X node_modules'),
 ('Проверить конкретный путь', 'dust /home'),
],
'fd': [
 ('Найти по имени', 'fd pattern'),
 ('По расширению', 'fd -e md'),
 ('Включая скрытые файлы', 'fd -H pattern'),
 ('Только каталоги', 'fd -t d pattern'),
 ('Выполнить команду для файлов', 'fd -e md -x wc -l {}'),
 ('Искать в другом каталоге', 'fd -e py pattern /home/user/project'),
],
'file': [
 ('Определить тип файла', 'file file.bin'),
 ('Типы всех файлов', 'file *'),
 ('MIME-тип', 'file --mime-type file.bin'),
 ('Проверить несколько файлов', 'file a.txt b.png c.pdf'),
],
'hexyl': [
 ('Посмотреть начало файла', 'hexyl file.bin'),
 ('Первые 64 байта', 'hexyl -n 64 file.bin'),
 ('Пропустить первые 128 байт', 'hexyl -s 128 file.bin'),
 ('Не сжимать одинаковые строки', 'hexyl -v file.bin'),
],
'jq': [
 ('Pretty-print JSON', 'jq . data.json'),
 ('Прочитать поле', "jq '.name' data.json"),
 ('Перебрать массив', "jq '.items[].name' data.json"),
 ('Отфильтровать элементы', "jq '.items[] | select(.active)' data.json"),
 ('Изменить и сохранить', "jq '.enabled = true' data.json > new.json"),
 ('Посмотреть ключи', "jq 'keys' data.json"),
],
'lsd': [
 ('Обычный листинг', 'lsd'),
 ('Подробно + скрытые', 'lsd -la'),
 ('Дерево каталогов', 'lsd --tree'),
 ('Сортировка по размеру', 'lsd -lS'),
 ('Дерево с глубиной', 'lsd --tree --depth 2'),
],
'rar': [
 ('Создать архив', 'rar a archive.rar dir/'),
 ('Добавить файл', 'rar a archive.rar file.txt'),
 ('Распаковать', 'rar x archive.rar'),
 ('Список содержимого', 'rar l archive.rar'),
 ('Архив с паролем', 'rar a -p archive.rar dir/'),
],
'ripgrep': [
 ('Поиск по проекту', 'rg pattern'),
 ('Без учёта регистра', 'rg -i pattern'),
 ('Только markdown', "rg -g '*.md' pattern"),
 ('Только совпадения', 'rg -o pattern'),
 ('Список файлов с совпадениями', 'rg -l pattern'),
 ('С контекстом', 'rg -C 2 pattern'),
 ('Конкретный каталог', 'rg pattern /path/to/project'),
],
'ripgrep-all': [
 ('Поиск по документам и архивам', 'rga pattern'),
 ('Без учёта регистра', 'rga -i pattern'),
 ('Список файлов', 'rga -l pattern'),
 ('Только PDF', "rga -g '*.pdf' pattern"),
],
'tar': [
 ('Создать tar', 'tar -cf archive.tar dir/'),
 ('Создать tar.gz', 'tar -czf archive.tar.gz dir/'),
 ('Распаковать tar', 'tar -xf archive.tar'),
 ('Распаковать tar.gz', 'tar -xzf archive.tar.gz'),
 ('Содержимое', 'tar -tf archive.tar'),
 ('Содержимое с размерами', 'tar -tvf archive.tar'),
],
'trash-cli': [
 ('Отправить в корзину', 'trash-put file'),
 ('Показать корзину', 'trash-list'),
 ('Восстановить файл', 'trash-restore'),
 ('Очистить корзину', 'trash-empty'),
 ('Очистить старше 30 дней', 'trash-empty 30'),
],
'unzip': [
 ('Распаковать', 'unzip archive.zip'),
 ('В указанный каталог', 'unzip archive.zip -d out/'),
 ('Содержимое архива', 'unzip -l archive.zip'),
 ('Проверить архив', 'unzip -t archive.zip'),
 ('Список с размерами', 'unzip -l archive.zip'),
],
'xz': [
 ('Сжать файл', 'xz file'),
 ('Распаковать', 'xz -d file.xz'),
 ('Оставить оригинал', 'xz -k file'),
 ('Многопоточно', 'xz -T0 file'),
 ('Максимальное сжатие', 'xz -9 file'),
 ('Проверить архив', 'xz -t file.xz'),
],
'yq': [
 ('Pretty-print YAML', 'yq . file.yaml'),
 ('Прочитать поле', "yq '.key' file.yaml"),
 ('Изменить на месте', "yq -i '.key = \"value\"' file.yaml"),
 ('Добавить элемент', "yq -i '.items += [\"new\"]' file.yaml"),
 ('Удалить поле', "yq -i 'del(.key)' file.yaml"),
 ('YAML → JSON', "yq -o=json '.' file.yaml"),
],
'zip': [
 ('Создать архив', 'zip -r archive.zip dir/'),
 ('Добавить файл', 'zip archive.zip file.txt'),
 ('Зашифровать архив', 'zip -e archive.zip file'),
 ('Исключить файлы', "zip -r archive.zip dir/ -x '*.log'"),
 ('Список содержимого', 'unzip -l archive.zip'),
],
'zoxide': [
 ('Перейти по истории', 'z dotfiles'),
 ('Интерактивный выбор', 'zi'),
 ('Добавить путь вручную', 'zoxide add /path/to/dir'),
 ('Показать базу', 'zoxide query --list'),
 ('Удалить путь', 'zoxide remove /path/to/dir'),
],
'aria2': [
 ('Скачать файл', 'aria2c URL'),
 ('Несколько соединений', 'aria2c -x 8 URL'),
 ('Список URL из файла', 'aria2c -i urls.txt'),
 ('Скачать в каталог', 'aria2c -d downloads URL'),
 ('Продолжить загрузку', 'aria2c -c URL'),
 ('Скачать torrent', 'aria2c file.torrent'),
],
'curl': [
 ('GET-запрос', 'curl URL'),
 ('Сохранить в файл', 'curl -o file URL'),
 ('Только заголовки', 'curl -I URL'),
 ('Следовать редиректам', 'curl -L URL'),
 ('POST с JSON', "curl -X POST -H 'Content-Type: application/json' -d '{\"a\":1}' URL"),
 ('Скачать с исходным именем', 'curl -O URL'),
],
'dog': [
 ('A-запись', 'dog example.com'),
 ('MX-запись', 'dog example.com MX'),
 ('Через 1.1.1.1', 'dog example.com @1.1.1.1'),
 ('TCP-запрос', 'dog example.com MX @1.1.1.1 -T'),
 ('DNS over TLS', 'dog example.com -S'),
],
'nmap': [
 ('Ping-скан сети', 'nmap -sn 192.168.1.0/24'),
 ('Открытые порты', 'nmap host'),
 ('Версии сервисов', 'nmap -sV host'),
 ('Определение ОС', 'sudo nmap -O host'),
 ('Только определённые порты', 'nmap -p 22,80,443 host'),
 ('Синхронный scan', 'sudo nmap -sS host'),
],
'wget': [
 ('Скачать файл', 'wget URL'),
 ('Сохранить как', 'wget -O file URL'),
 ('Продолжить загрузку', 'wget -c URL'),
 ('Рекурсивно скачать сайт', 'wget -r -np URL'),
 ('Тихий режим', 'wget -q URL'),
],
'wireguard-tools': [
 ('Показать интерфейсы', 'sudo wg show'),
 ('Поднять интерфейс', 'sudo wg-quick up wg0'),
 ('Опустить интерфейс', 'sudo wg-quick down wg0'),
 ('Сгенерировать ключи', 'wg genkey | tee privatekey | wg pubkey > publickey'),
 ('Добавить peer', 'sudo wg set wg0 peer PUBLICKEY allowed-ips 10.0.0.2/32'),
],
'chafa': [
 ('Показать изображение', 'chafa image.png'),
 ('Задать размер', 'chafa -s 80x40 image.png'),
 ('Без цветов', 'chafa -c none image.png'),
 ('Показать GIF', 'chafa animation.gif'),
],
'ffmpeg': [
 ('Сменить контейнер', 'ffmpeg -i in.mp4 out.mkv'),
 ('Изменить разрешение', 'ffmpeg -i in.mp4 -vf scale=1280:-1 out.mp4'),
 ('Извлечь звук', 'ffmpeg -i in.mp4 -vn -c:a libmp3lame out.mp3'),
 ('Обрезать фрагмент', 'ffmpeg -i in.mp4 -ss 00:01:00 -to 00:02:00 -c copy out.mp4'),
 ('Извлечь кадр', 'ffmpeg -i in.mp4 -ss 5 -frames:v 1 frame.png'),
 ('Сделать GIF', 'ffmpeg -i in.mp4 -vf fps=10 out.gif'),
],
'grim': [
 ('Скриншот всего экрана', 'grim shot.png'),
 ('Скриншот области', 'grim -g "$(slurp)" shot.png'),
 ('Скриншот с курсором', 'grim -c shot.png'),
 ('Скриншот с масштабом', 'grim -s 2 shot.png'),
],
'imagemagick': [
 ('Конвертировать формат', 'magick input.jpg output.png'),
 ('Изменить размер', 'magick image.jpg -resize 50% small.jpg'),
 ('Обрезать изображение', 'magick image.jpg -crop 800x600+100+50 out.jpg'),
 ('Повернуть', 'magick image.jpg -rotate 90 out.jpg'),
 ('Получить метаданные', 'magick identify image.jpg'),
 ('Склеить по горизонтали', 'magick a.jpg b.jpg +append out.jpg'),
],
'jpegoptim': [
 ('Оптимизировать JPEG', 'jpegoptim image.jpg'),
 ('Удалить метаданные', 'jpegoptim --strip-all image.jpg'),
 ('Задать качество', 'jpegoptim -m85 image.jpg'),
 ('Все JPEG в каталоге', 'jpegoptim *.jpg'),
],
'mediainfo': [
 ('Информация о файле', 'mediainfo video.mp4'),
 ('Вывод в JSON', 'mediainfo --Output=JSON video.mp4'),
 ('Только видео-поток', "mediainfo --Inform='Video;%Width%x%Height%' video.mp4"),
 ('Только аудио-формат', "mediainfo --Inform='Audio;%Format%' video.mp4"),
],
'oxipng': [
 ('Оптимизировать PNG', 'oxipng image.png'),
 ('Максимальная оптимизация', 'oxipng -o max image.png'),
 ('Удалить метаданные', 'oxipng --strip safe image.png'),
 ('Все PNG в каталоге', 'oxipng -o 4 *.png'),
],
'pandoc-cli': [
 ('Markdown → PDF', 'pandoc in.md -o out.pdf'),
 ('Markdown → HTML', 'pandoc in.md -o out.html'),
 ('DOCX → Markdown', 'pandoc in.docx -t markdown -o out.md'),
 ('PDF через XeLaTeX', 'pandoc in.md -o out.pdf --pdf-engine=xelatex'),
 ('Standalone HTML', 'pandoc in.md -s -o out.html'),
],
'perl-image-exiftool': [
 ('Прочитать метаданные', 'exiftool image.jpg'),
 ('Краткий вывод', 'exiftool -s image.jpg'),
 ('Изменить заголовок', 'exiftool -Title="New" image.jpg'),
 ('Удалить все метаданные', 'exiftool -all= image.jpg'),
 ('Обработать все JPEG', 'exiftool *.jpg'),
],
'poppler': [
 ('Извлечь текст', 'pdftotext file.pdf -'),
 ('Информация о PDF', 'pdfinfo file.pdf'),
 ('PDF → PNG', 'pdftoppm -png file.pdf page'),
 ('Только первая страница', 'pdftoppm -f 1 -l 1 -png file.pdf page'),
 ('Задать DPI', 'pdftoppm -r 150 -png file.pdf page'),
 ('Извлечь изображения', 'pdfimages -png file.pdf img'),
],
'resvg': [
 ('SVG → PNG', 'resvg input.svg output.png'),
 ('Задать ширину', 'resvg -w 1920 input.svg output.png'),
 ('Увеличить масштаб', 'resvg -z 2 input.svg output.png'),
 ('Вывести в stdout', 'resvg input.svg -c > output.png'),
 ('Проверить границы', 'resvg --query-bbox input.svg'),
],
'slurp': [
 ('Выбрать область', 'slurp'),
 ('Скриншот области', 'grim -g "$(slurp)" shot.png'),
 ('Показать размеры', 'slurp -d'),
 ('Выбрать точку', 'slurp -p'),
 ('Выбрать дисплей', 'slurp -o'),
],
'TeX Live': [
 ('Компиляция XeLaTeX', 'xelatex document.tex'),
 ('Компиляция PDFLaTeX', 'pdflatex document.tex'),
 ('Автосборка', 'latexmk -xelatex document.tex'),
 ('Очистить aux-файлы', 'latexmk -c'),
 ('Полная очистка', 'latexmk -C'),
 ('Режим без пауз', 'xelatex -interaction=nonstopmode document.tex'),
],
'typst': [
 ('Компиляция PDF', 'typst compile doc.typ'),
 ('Отслеживание изменений', 'typst watch doc.typ'),
 ('Задать выходной файл', 'typst compile doc.typ out.pdf'),
 ('Список шрифтов', 'typst fonts'),
 ('Проверка выражения', "typst eval '1 + 2'"),
],
'yt-dlp': [
 ('Скачать видео', 'yt-dlp URL'),
 ('Только аудио в MP3', 'yt-dlp -x --audio-format mp3 URL'),
 ('Выбрать формат', "yt-dlp -f 'bestvideo+bestaudio' URL"),
 ('Список форматов', 'yt-dlp -F URL'),
 ('Имя файла по названию', "yt-dlp -o '%(title)s.%(ext)s' URL"),
 ('Скачать субтитры', 'yt-dlp --write-subs --sub-langs ru URL'),
],
'brightnessctl': [
 ('Текущая яркость', 'brightnessctl get'),
 ('Установить 50%', 'brightnessctl set 50%'),
 ('Увеличить на 10%', 'brightnessctl set +10%'),
 ('Уменьшить на 10%', 'brightnessctl set 10%-'),
 ('Список устройств', 'brightnessctl -l'),
],
'docker': [
 ('Запустить контейнер', 'docker run --rm -it alpine sh'),
 ('Список контейнеров', 'docker ps -a'),
 ('Логи контейнера', 'docker logs -f container'),
 ('Команда внутри контейнера', 'docker exec -it container sh'),
 ('Список образов', 'docker images'),
 ('Остановить и удалить', 'docker stop container && docker rm container'),
 ('Собрать образ', 'docker build -t app .'),
],
'docker-buildx': [
 ('Список билдеров', 'docker buildx ls'),
 ('Собрать образ', 'docker buildx build -t app .'),
 ('Мультиарх-сборка', 'docker buildx build --platform linux/amd64,linux/arm64 -t app .'),
 ('Создать билдер', 'docker buildx create --name mybuilder --use'),
 ('Инициализировать билдер', 'docker buildx inspect --bootstrap'),
],
'docker-compose': [
 ('Запустить в фоне', 'docker compose up -d'),
 ('Остановить', 'docker compose down'),
 ('Логи', 'docker compose logs -f'),
 ('Статус', 'docker compose ps'),
 ('Пересобрать и запустить', 'docker compose up -d --build'),
 ('Удалить с volume', 'docker compose down -v'),
],
'duf': [
 ('Все файловые системы', 'duf'),
 ('Только локальные', 'duf -only local'),
 ('Скрыть loop-устройства', 'duf -hide loops'),
 ('Вывод в JSON', 'duf --json'),
 ('Проверить /home', 'duf /home'),
],
'fastfetch': [
 ('Стандартный вывод', 'fastfetch'),
 ('Без логотипа', 'fastfetch --logo none'),
 ('Выбрать модули', 'fastfetch -s os:kernel:uptime'),
 ('Свой конфиг', 'fastfetch -c ~/.config/fastfetch/config.jsonc'),
],
'gawk': [
 ('Первый столбец', "awk '{print $1}' file"),
 ('Другой разделитель', "gawk -F: '{print $1}' /etc/passwd"),
 ('Условие', "awk '$3 > 100 {print $1, $3}' file"),
 ('Сумма значений', "awk '{sum += $1} END {print sum}' file"),
 ('Несколько файлов', "awk '{print FILENAME, $0}' a.txt b.txt"),
],
'lm_sensors': [
 ('Все датчики', 'sensors'),
 ('Обновлять каждую секунду', 'watch -n 1 sensors'),
 ('Вывод в JSON', 'sensors -j'),
 ('Конкретный чип', 'sensors coretemp-isa-0000'),
],
'playerctl': [
 ('Play/pause', 'playerctl play-pause'),
 ('Следующий трек', 'playerctl next'),
 ('Метаданные трека', 'playerctl metadata'),
 ('Список плееров', 'playerctl -l'),
 ('Громкость', 'playerctl volume 0.5'),
],
'procps-ng': [
 ('Все процессы', 'ps aux'),
 ('Интерактивный монитор', 'top'),
 ('Убить процесс', 'kill PID'),
 ('Убить по имени', 'pkill firefox'),
 ('Дерево процессов', 'pstree -p'),
 ('Память', 'free -h'),
],
'sudo': [
 ('Выполнить команду', 'sudo command'),
 ('Root shell', 'sudo -i'),
 ('От другого пользователя', 'sudo -u postgres psql'),
 ('Проверить права', 'sudo -l'),
],
'wl-clipboard': [
 ('Скопировать файл', 'wl-copy < file'),
 ('Вставить в файл', 'wl-paste > file'),
 ('Скопировать текст', 'wl-copy "text"'),
 ('Показать буфер', 'wl-paste'),
 ('Очистить буфер', 'wl-copy --clear'),
 ('Primary selection', 'wl-paste -p'),
],
'xdg-utils': [
 ('Открыть файл', 'xdg-open file.pdf'),
 ('Открыть URL', 'xdg-open https://example.com'),
 ('Текущий обработчик', 'xdg-mime query default application/pdf'),
 ('Назначить обработчик', 'xdg-mime default org.pwmt.zathura.desktop application/pdf'),
],
'android-tools': [
 ('Список устройств', 'adb devices'),
 ('Оболочка устройства', 'adb shell'),
 ('Установить APK', 'adb install app.apk'),
 ('Скопировать файл', 'adb push local /sdcard/'),
 ('Логи Android', 'adb logcat'),
 ('Fastboot-устройства', 'fastboot devices'),
 ('Перезагрузка в fastboot', 'adb reboot bootloader'),
],
'cloc': [
 ('Подсчёт в проекте', 'cloc .'),
 ('Только нужные расширения', 'cloc --include-ext py,js .'),
 ('Исключить каталоги', 'cloc --exclude-dir node_modules,.git .'),
 ('Вывод в JSON', 'cloc --json .'),
],
'corepack': [
 ('Включить pnpm-шим', 'sudo corepack enable pnpm'),
 ('Отключить pnpm-шим', 'sudo corepack disable pnpm'),
 ('Подготовить версию', 'corepack prepare pnpm@latest --activate'),
 ('Версия пакетного менеджера', 'corepack --version'),
 ('Закрепить pnpm в проекте', 'corepack use pnpm@latest'),
],
'gdb': [
 ('Запустить под отладчиком', 'gdb ./program'),
 ('С аргументами', 'gdb --args ./program arg1 arg2'),
 ('Присоединиться к процессу', 'gdb -p PID'),
 ('Точка останова и запуск', "gdb -ex 'break main' -ex run ./program"),
 ('Backtrace', 'gdb -batch -ex run -ex bt ./program'),
],
'git': [
 ('Статус репозитория', 'git status'),
 ('Показать изменения', 'git diff'),
 ('Закоммитить всё', 'git add . && git commit -m "msg"'),
 ('История', 'git log --oneline --graph'),
 ('Новая ветка', 'git switch -c feature'),
 ('Перейти на ветку', 'git switch main'),
 ('Обновить с remote', 'git pull --ff-only'),
 ('Затолкать изменения', 'git push'),
 ('Спрятать изменения', 'git stash'),
 ('Вернуть stash', 'git stash pop'),
 ('Откатить файл', 'git restore file'),
],
'npm': [
 ('Инициализировать проект', 'npm init -y'),
 ('Установить зависимости', 'npm install'),
 ('Добавить пакет', 'npm install package'),
 ('Добавить dev-пакет', 'npm install -D package'),
 ('Запустить скрипт', 'npm run build'),
 ('Проверить устаревшие', 'npm outdated'),
 ('Обновить пакеты', 'npm update'),
 ('Аудит уязвимостей', 'npm audit'),
],
'python-pip': [
 ('Установить пакет', 'pip install package'),
 ('Показать установленные', 'pip list'),
 ('Сохранить зависимости', 'pip freeze > requirements.txt'),
 ('Установить из файла', 'pip install -r requirements.txt'),
 ('Создать venv', 'python -m venv .venv'),
 ('Активировать venv', 'source .venv/bin/activate'),
 ('Удалить пакет', 'pip uninstall package'),
 ('Обновить пакет', 'pip install -U package'),
],
'zsh': [
 ('Запустить zsh', 'zsh'),
 ('Проверить синтаксис', 'zsh -n script.zsh'),
 ('Выполнить команду', "zsh -c 'command'"),
 ('Сменить login shell', 'chsh -s /usr/bin/zsh'),
 ('Перечитать конфиг', 'source ~/.zshrc'),
 ('Отладка скрипта', 'zsh -x script.zsh'),
],
'csvkit': [
 ('Просмотреть CSV', 'csvlook file.csv'),
 ('Выбрать колонки', 'csvcut -c name,email file.csv'),
 ('Отфильтровать строки', 'csvgrep -c city -m Berlin file.csv'),
 ('Статистика', 'csvstat file.csv'),
 ('Объединить таблицы', 'csvjoin -c id users.csv orders.csv'),
 ('CSV → JSON', 'csvjson file.csv > file.json'),
],
'task': [
 ('Добавить задачу', 'task add "Buy milk"'),
 ('Список задач', 'task list'),
 ('Завершить задачу', 'task done 1'),
 ('Изменить приоритет', 'task modify 1 priority:H'),
 ('Удалить задачу', 'task delete 1'),
 ('Добавить в проект', 'task add project:home "Clean room"'),
],
'timew': [
 ('Начать задачу', 'timew start project'),
 ('Остановить', 'timew stop'),
 ('Продолжить', 'timew continue'),
 ('Сводка', 'timew summary'),
 ('Отчёт за неделю', 'timew report :week'),
 ('Добавить тег', 'timew start project tag1'),
],
'pokemon-colorscripts-git': [
 ('Случайный покемон', 'pokemon-colorscripts -r'),
 ('Конкретный покемон', 'pokemon-colorscripts -n pikachu'),
 ('Список покемонов', 'pokemon-colorscripts -l'),
 ('Без названия', 'pokemon-colorscripts -r --no-title'),
 ('Shiny-версия', 'pokemon-colorscripts -r -s'),
 ('Большой спрайт', 'pokemon-colorscripts -r -b'),
],
}

TEX_SCENARIOS = [
 ('Компиляция XeLaTeX', 'xelatex document.tex'),
 ('Компиляция PDFLaTeX', 'pdflatex document.tex'),
 ('Автосборка', 'latexmk -xelatex document.tex'),
 ('Очистить aux-файлы', 'latexmk -c'),
 ('Полная очистка', 'latexmk -C'),
 ('Режим без пауз', 'xelatex -interaction=nonstopmode document.tex'),
]

PURPOSE = {
'file': 'Определение типа файла.',
'7zip': 'Архиватор 7-Zip.',
'wl-clipboard': 'Буфер обмена Wayland.',
'resvg': 'Рендеринг SVG в PNG.',
'corepack': 'Управление версиями пакетных менеджеров Node.js.',
'pokemon-colorscripts-git': 'Случайный Pokémon ASCII в терминале.',
'ripgrep-all': 'Поиск по PDF, архивам и документам.',
}
TEX_PURPOSE = 'LaTeX-тулчейн: XeLaTeX, latexmk, кириллица и шрифты.'

text = open('docs/starter.md', encoding='utf-8').read()
secs = re.findall(r'^### (\w+)\.txt — .*?\((\d+)\)\n\n\| Пакет \| Краткое описание \|\n\|---\|---\|\n((?:\|.*\n)+)', text, re.M)
desc = {}
for sec, n, body in secs:
    for line in body.strip().splitlines():
        m = re.match(r'\| `([^`]+)` \| (.*?) \|$', line)
        if m:
            desc[m.group(1)] = (sec, m.group(2))

SECTION_MAP = {
    'Файлы, архивы, поиск': 'Файлы, архивы и поиск',
    'Сеть и загрузка': 'Сеть и загрузка',
    'Документы и медиа': 'Документы, медиа и графика',
    'Система и сервисы': 'Система и контейнеры',
    'Разработка и языки': 'Разработка и оболочка',
    'Продуктивность и данные': 'Продуктивность и данные',
    'Разное': 'Оформление',
}
ORDER = ['Файлы, архивы и поиск','Сеть и загрузка','Документы, медиа и графика','Система и контейнеры','Разработка и оболочка','Продуктивность и данные','Оформление']

entries = []
for p, (cat, sub) in included.items():
    if p in TEX:
        continue
    if p not in S:
        raise KeyError(p)
    title = TITLES.get(p, p)
    note = None if title == p else f'пакет {p}'
    purpose = PURPOSE.get(p, desc[p][1].replace('`', ''))
    entries.append({'section': SECTION_MAP[sub], 'title': title, 'note': note, 'purpose': purpose, 'scenarios': S[p]})
entries.append({'section': 'Документы, медиа и графика', 'title': 'TeX Live', 'note': '5 пакетов', 'purpose': TEX_PURPOSE, 'scenarios': TEX_SCENARIOS})
assert len(entries) == 66, len(entries)

by_section = defaultdict(list)
for e in entries:
    by_section[e['section']].append(e)
for s in by_section:
    by_section[s].sort(key=lambda e: e['title'].lower())

def ts(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

preamble = r'''#set document(title: "Шпаргалка: терминальные утилиты Hyprland starter", author: "Анализ репозитория dotfiles")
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

head = f'''#block(fill: navy, inset: 14pt, radius: 5pt, width: 100%)[
  #text(fill: white, size: 7.5pt)[ШПАРГАЛКА]
  #v(3pt)
  #text(fill: white, size: 23pt, weight: "bold")[Терминальные утилиты]
  #v(1pt)
  #text(fill: soft, size: 11pt)[Основные сценарии и команды]
  #v(5pt)
  #text(fill: soft, size: 8pt)[{len(entries)} блоков · {len(included)} пакетов · {len(ORDER)} категорий · по состоянию на 29 декабря 2026 г.]
]

#v(6pt)
В каждом блоке слева указан сценарий, справа — команда. Примеры рассчитаны на пакеты из стартера; полный синтаксис — `команда --help`. TeX Live (5 пакетов) показан одной строкой. Административные операции требуют `sudo`; команды, меняющие файлы или контейнеры, требуют обычной осторожности.

'''

body = ''
for section in ORDER:
    items = by_section.get(section, [])
    if not items:
        continue
    body += f'= {section} — {len(items)}\n\n'
    for e in items:
        body += f'#tool({ts(e["title"])}, {"none" if e["note"] is None else ts(e["note"])}, {ts(e["purpose"])},\n'
        for scenario, command in e['scenarios']:
            body += f'  {ts(scenario)}, cmd({ts(command)}),\n'
        body += ')\n\n'

tail = '''
#v(4pt)
#block(fill: soft, inset: 10pt, radius: 4pt)[
  #text(size: 7.3pt, fill: muted)[TeX Live в таблице объединяет пакеты: texlive-latexextra, texlive-binextra, texlive-fontsrecommended, texlive-langcyrillic, texlive-xetex. Сценарии подобраны как типовые; для нестандартных задач смотрите `--help` и документацию конкретной утилиты.]
]
'''

open('reports/terminal_utilities_cheatsheet_2026-12-29.typ','w',encoding='utf-8').write(preamble + '\n' + head + body + tail)
print('tools:', len(entries), 'sections:', {s: len(by_section[s]) for s in ORDER})
