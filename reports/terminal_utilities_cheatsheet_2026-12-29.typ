#set document(title: "Шпаргалка: терминальные утилиты Hyprland starter", author: "Анализ репозитория dotfiles")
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
  #text(fill: white, size: 23pt, weight: "bold")[Терминальные утилиты]
  #v(1pt)
  #text(fill: soft, size: 11pt)[Основные сценарии и команды]
  #v(5pt)
  #text(fill: soft, size: 8pt)[66 блоков · 70 пакетов · 7 категорий · по состоянию на 29 декабря 2026 г.]
]

#v(6pt)
В каждом блоке слева указан сценарий, справа — команда. Примеры рассчитаны на пакеты из стартера; полный синтаксис — `команда --help`. TeX Live (5 пакетов) показан одной строкой. Административные операции требуют `sudo`; команды, меняющие файлы или контейнеры, требуют обычной осторожности.

= Файлы, архивы и поиск — 18

#tool("7z", "пакет 7zip", "Архиватор 7-Zip.",
  "Посмотреть содержимое архива", cmd("7z l archive.7z"),
  "Создать архив", cmd("7z a archive.7z dir/"),
  "Распаковать архив", cmd("7z x archive.7z"),
  "Распаковать в каталог", cmd("7z x archive.7z -oout/"),
  "Добавить файл в архив", cmd("7z a archive.7z file.txt"),
  "Проверить целостность", cmd("7z t archive.7z"),
)

#tool("bat", none, "Просмотр файлов с подсветкой синтаксиса.",
  "Посмотреть файл", cmd("bat file.txt"),
  "Без заголовков и номеров", cmd("bat -p file.txt"),
  "Явно задать язык", cmd("bat -l json data.json"),
  "Показать непечатаемые символы", cmd("bat -A file.txt"),
  "Только диапазон строк", cmd("bat -r 10:20 file.txt"),
  "Несколько файлов", cmd("bat file1 file2"),
)

#tool("dust", none, "Анализ размера каталогов.",
  "Крупнейшие каталоги", cmd("dust"),
  "Ограничить глубину", cmd("dust -d 2"),
  "Показать N крупнейших", cmd("dust -n 20"),
  "Полные пути", cmd("dust -p /var"),
  "Игнорировать каталог", cmd("dust -X node_modules"),
  "Проверить конкретный путь", cmd("dust /home"),
)

#tool("fd", none, "Быстрый поиск файлов.",
  "Найти по имени", cmd("fd pattern"),
  "По расширению", cmd("fd -e md"),
  "Включая скрытые файлы", cmd("fd -H pattern"),
  "Только каталоги", cmd("fd -t d pattern"),
  "Выполнить команду для файлов", cmd("fd -e md -x wc -l {}"),
  "Искать в другом каталоге", cmd("fd -e py pattern /home/user/project"),
)

#tool("file", none, "Определение типа файла.",
  "Определить тип файла", cmd("file file.bin"),
  "Типы всех файлов", cmd("file *"),
  "MIME-тип", cmd("file --mime-type file.bin"),
  "Проверить несколько файлов", cmd("file a.txt b.png c.pdf"),
)

#tool("hexyl", none, "Hex-просмотрщик файлов.",
  "Посмотреть начало файла", cmd("hexyl file.bin"),
  "Первые 64 байта", cmd("hexyl -n 64 file.bin"),
  "Пропустить первые 128 байт", cmd("hexyl -s 128 file.bin"),
  "Не сжимать одинаковые строки", cmd("hexyl -v file.bin"),
)

#tool("jq", none, "Обработка JSON.",
  "Pretty-print JSON", cmd("jq . data.json"),
  "Прочитать поле", cmd("jq '.name' data.json"),
  "Перебрать массив", cmd("jq '.items[].name' data.json"),
  "Отфильтровать элементы", cmd("jq '.items[] | select(.active)' data.json"),
  "Изменить и сохранить", cmd("jq '.enabled = true' data.json > new.json"),
  "Посмотреть ключи", cmd("jq 'keys' data.json"),
)

#tool("lsd", none, "Современная замена ls с иконками.",
  "Обычный листинг", cmd("lsd"),
  "Подробно + скрытые", cmd("lsd -la"),
  "Дерево каталогов", cmd("lsd --tree"),
  "Сортировка по размеру", cmd("lsd -lS"),
  "Дерево с глубиной", cmd("lsd --tree --depth 2"),
)

#tool("rar", none, "Архиватор RAR; предоставляет unrar.",
  "Создать архив", cmd("rar a archive.rar dir/"),
  "Добавить файл", cmd("rar a archive.rar file.txt"),
  "Распаковать", cmd("rar x archive.rar"),
  "Список содержимого", cmd("rar l archive.rar"),
  "Архив с паролем", cmd("rar a -p archive.rar dir/"),
)

#tool("rg", "пакет ripgrep", "Быстрый рекурсивный поиск.",
  "Поиск по проекту", cmd("rg pattern"),
  "Без учёта регистра", cmd("rg -i pattern"),
  "Только markdown", cmd("rg -g '*.md' pattern"),
  "Только совпадения", cmd("rg -o pattern"),
  "Список файлов с совпадениями", cmd("rg -l pattern"),
  "С контекстом", cmd("rg -C 2 pattern"),
  "Конкретный каталог", cmd("rg pattern /path/to/project"),
)

#tool("rga", "пакет ripgrep-all", "Поиск по PDF, архивам и документам.",
  "Поиск по документам и архивам", cmd("rga pattern"),
  "Без учёта регистра", cmd("rga -i pattern"),
  "Список файлов", cmd("rga -l pattern"),
  "Только PDF", cmd("rga -g '*.pdf' pattern"),
)

#tool("tar", none, "Архиватор tar.",
  "Создать tar", cmd("tar -cf archive.tar dir/"),
  "Создать tar.gz", cmd("tar -czf archive.tar.gz dir/"),
  "Распаковать tar", cmd("tar -xf archive.tar"),
  "Распаковать tar.gz", cmd("tar -xzf archive.tar.gz"),
  "Содержимое", cmd("tar -tf archive.tar"),
  "Содержимое с размерами", cmd("tar -tvf archive.tar"),
)

#tool("trash-cli", none, "Удаление файлов в корзину из CLI.",
  "Отправить в корзину", cmd("trash-put file"),
  "Показать корзину", cmd("trash-list"),
  "Восстановить файл", cmd("trash-restore"),
  "Очистить корзину", cmd("trash-empty"),
  "Очистить старше 30 дней", cmd("trash-empty 30"),
)

#tool("unzip", none, "Распаковка ZIP-архивов.",
  "Распаковать", cmd("unzip archive.zip"),
  "В указанный каталог", cmd("unzip archive.zip -d out/"),
  "Содержимое архива", cmd("unzip -l archive.zip"),
  "Проверить архив", cmd("unzip -t archive.zip"),
  "Список с размерами", cmd("unzip -l archive.zip"),
)

#tool("xz", none, "Сжатие XZ/LZMA.",
  "Сжать файл", cmd("xz file"),
  "Распаковать", cmd("xz -d file.xz"),
  "Оставить оригинал", cmd("xz -k file"),
  "Многопоточно", cmd("xz -T0 file"),
  "Максимальное сжатие", cmd("xz -9 file"),
  "Проверить архив", cmd("xz -t file.xz"),
)

#tool("yq", none, "Обработка YAML/XML/JSON.",
  "Pretty-print YAML", cmd("yq . file.yaml"),
  "Прочитать поле", cmd("yq '.key' file.yaml"),
  "Изменить на месте", cmd("yq -i '.key = \"value\"' file.yaml"),
  "Добавить элемент", cmd("yq -i '.items += [\"new\"]' file.yaml"),
  "Удалить поле", cmd("yq -i 'del(.key)' file.yaml"),
  "YAML → JSON", cmd("yq -o=json '.' file.yaml"),
)

#tool("zip", none, "Создание и изменение ZIP-архивов.",
  "Создать архив", cmd("zip -r archive.zip dir/"),
  "Добавить файл", cmd("zip archive.zip file.txt"),
  "Зашифровать архив", cmd("zip -e archive.zip file"),
  "Исключить файлы", cmd("zip -r archive.zip dir/ -x '*.log'"),
  "Список содержимого", cmd("unzip -l archive.zip"),
)

#tool("zoxide (z, zi)", "пакет zoxide", "Умное переключение каталогов.",
  "Перейти по истории", cmd("z dotfiles"),
  "Интерактивный выбор", cmd("zi"),
  "Добавить путь вручную", cmd("zoxide add /path/to/dir"),
  "Показать базу", cmd("zoxide query --list"),
  "Удалить путь", cmd("zoxide remove /path/to/dir"),
)

= Сеть и загрузка — 6

#tool("aria2", none, "Многосоединённый загрузчик.",
  "Скачать файл", cmd("aria2c URL"),
  "Несколько соединений", cmd("aria2c -x 8 URL"),
  "Список URL из файла", cmd("aria2c -i urls.txt"),
  "Скачать в каталог", cmd("aria2c -d downloads URL"),
  "Продолжить загрузку", cmd("aria2c -c URL"),
  "Скачать torrent", cmd("aria2c file.torrent"),
)

#tool("curl", none, "HTTP/HTTPS-клиент и загрузчик.",
  "GET-запрос", cmd("curl URL"),
  "Сохранить в файл", cmd("curl -o file URL"),
  "Только заголовки", cmd("curl -I URL"),
  "Следовать редиректам", cmd("curl -L URL"),
  "POST с JSON", cmd("curl -X POST -H 'Content-Type: application/json' -d '{\"a\":1}' URL"),
  "Скачать с исходным именем", cmd("curl -O URL"),
)

#tool("dog", none, "DNS-клиент.",
  "A-запись", cmd("dog example.com"),
  "MX-запись", cmd("dog example.com MX"),
  "Через 1.1.1.1", cmd("dog example.com @1.1.1.1"),
  "TCP-запрос", cmd("dog example.com MX @1.1.1.1 -T"),
  "DNS over TLS", cmd("dog example.com -S"),
)

#tool("nmap", none, "Сетевой сканер.",
  "Ping-скан сети", cmd("nmap -sn 192.168.1.0/24"),
  "Открытые порты", cmd("nmap host"),
  "Версии сервисов", cmd("nmap -sV host"),
  "Определение ОС", cmd("sudo nmap -O host"),
  "Только определённые порты", cmd("nmap -p 22,80,443 host"),
  "Синхронный scan", cmd("sudo nmap -sS host"),
)

#tool("wg / wg-quick", "пакет wireguard-tools", "WG-утилиты; конфигурация туннеля отдельно.",
  "Показать интерфейсы", cmd("sudo wg show"),
  "Поднять интерфейс", cmd("sudo wg-quick up wg0"),
  "Опустить интерфейс", cmd("sudo wg-quick down wg0"),
  "Сгенерировать ключи", cmd("wg genkey | tee privatekey | wg pubkey > publickey"),
  "Добавить peer", cmd("sudo wg set wg0 peer PUBLICKEY allowed-ips 10.0.0.2/32"),
)

#tool("wget", none, "Загрузчик файлов из сети по HTTP/HTTPS/FTP.",
  "Скачать файл", cmd("wget URL"),
  "Сохранить как", cmd("wget -O file URL"),
  "Продолжить загрузку", cmd("wget -c URL"),
  "Рекурсивно скачать сайт", cmd("wget -r -np URL"),
  "Тихий режим", cmd("wget -q URL"),
)

= Документы, медиа и графика — 17

#tool("chafa", none, "Просмотр изображений в терминале.",
  "Показать изображение", cmd("chafa image.png"),
  "Задать размер", cmd("chafa -s 80x40 image.png"),
  "Без цветов", cmd("chafa -c none image.png"),
  "Показать GIF", cmd("chafa animation.gif"),
)

#tool("exiftool", "пакет perl-image-exiftool", "Чтение и запись EXIF-метаданных.",
  "Прочитать метаданные", cmd("exiftool image.jpg"),
  "Краткий вывод", cmd("exiftool -s image.jpg"),
  "Изменить заголовок", cmd("exiftool -Title=\"New\" image.jpg"),
  "Удалить все метаданные", cmd("exiftool -all= image.jpg"),
  "Обработать все JPEG", cmd("exiftool *.jpg"),
)

#tool("ffmpeg", none, "Кодеки и утилиты FFmpeg.",
  "Сменить контейнер", cmd("ffmpeg -i in.mp4 out.mkv"),
  "Изменить разрешение", cmd("ffmpeg -i in.mp4 -vf scale=1280:-1 out.mp4"),
  "Извлечь звук", cmd("ffmpeg -i in.mp4 -vn -c:a libmp3lame out.mp3"),
  "Обрезать фрагмент", cmd("ffmpeg -i in.mp4 -ss 00:01:00 -to 00:02:00 -c copy out.mp4"),
  "Извлечь кадр", cmd("ffmpeg -i in.mp4 -ss 5 -frames:v 1 frame.png"),
  "Сделать GIF", cmd("ffmpeg -i in.mp4 -vf fps=10 out.gif"),
)

#tool("grim", none, "Скриншоты в Wayland.",
  "Скриншот всего экрана", cmd("grim shot.png"),
  "Скриншот области", cmd("grim -g \"$(slurp)\" shot.png"),
  "Скриншот с курсором", cmd("grim -c shot.png"),
  "Скриншот с масштабом", cmd("grim -s 2 shot.png"),
)

#tool("hyprshot", none, "Скриншоты окон, областей и мониторов Hyprland; выбор окна мышью.",
  "Скриншот всего экрана", cmd("hyprshot -m output"),
  "Скриншот области", cmd("hyprshot -m region"),
  "Скриншот окна", cmd("hyprshot -m window"),
  "Сохранить в другой каталог", cmd("hyprshot -m region -o ~/Pictures/Screenshots"),
)

#tool("jpegoptim", none, "Оптимизация JPEG.",
  "Оптимизировать JPEG", cmd("jpegoptim image.jpg"),
  "Удалить метаданные", cmd("jpegoptim --strip-all image.jpg"),
  "Задать качество", cmd("jpegoptim -m85 image.jpg"),
  "Все JPEG в каталоге", cmd("jpegoptim *.jpg"),
)

#tool("magick", "пакет imagemagick", "Обработка изображений из CLI.",
  "Конвертировать формат", cmd("magick input.jpg output.png"),
  "Изменить размер", cmd("magick image.jpg -resize 50% small.jpg"),
  "Обрезать изображение", cmd("magick image.jpg -crop 800x600+100+50 out.jpg"),
  "Повернуть", cmd("magick image.jpg -rotate 90 out.jpg"),
  "Получить метаданные", cmd("magick identify image.jpg"),
  "Склеить по горизонтали", cmd("magick a.jpg b.jpg +append out.jpg"),
)

#tool("mediainfo", none, "Информация о медиафайлах.",
  "Информация о файле", cmd("mediainfo video.mp4"),
  "Вывод в JSON", cmd("mediainfo --Output=JSON video.mp4"),
  "Только видео-поток", cmd("mediainfo --Inform='Video;%Width%x%Height%' video.mp4"),
  "Только аудио-формат", cmd("mediainfo --Inform='Audio;%Format%' video.mp4"),
)

#tool("oxipng", none, "Оптимизация PNG.",
  "Оптимизировать PNG", cmd("oxipng image.png"),
  "Максимальная оптимизация", cmd("oxipng -o max image.png"),
  "Удалить метаданные", cmd("oxipng --strip safe image.png"),
  "Все PNG в каталоге", cmd("oxipng -o 4 *.png"),
)

#tool("pandoc", "пакет pandoc-cli", "Конвертер документов Pandoc.",
  "Markdown → PDF", cmd("pandoc in.md -o out.pdf"),
  "Markdown → HTML", cmd("pandoc in.md -o out.html"),
  "DOCX → Markdown", cmd("pandoc in.docx -t markdown -o out.md"),
  "PDF через XeLaTeX", cmd("pandoc in.md -o out.pdf --pdf-engine=xelatex"),
  "Standalone HTML", cmd("pandoc in.md -s -o out.html"),
)

#tool("pdftotext / pdfinfo / pdftoppm", "пакет poppler", "PDF-утилиты: pdftotext, pdfinfo и другие.",
  "Извлечь текст", cmd("pdftotext file.pdf -"),
  "Информация о PDF", cmd("pdfinfo file.pdf"),
  "PDF → PNG", cmd("pdftoppm -png file.pdf page"),
  "Только первая страница", cmd("pdftoppm -f 1 -l 1 -png file.pdf page"),
  "Задать DPI", cmd("pdftoppm -r 150 -png file.pdf page"),
  "Извлечь изображения", cmd("pdfimages -png file.pdf img"),
)

#tool("resvg", none, "Рендеринг SVG в PNG.",
  "SVG → PNG", cmd("resvg input.svg output.png"),
  "Задать ширину", cmd("resvg -w 1920 input.svg output.png"),
  "Увеличить масштаб", cmd("resvg -z 2 input.svg output.png"),
  "Вывести в stdout", cmd("resvg input.svg -c > output.png"),
  "Проверить границы", cmd("resvg --query-bbox input.svg"),
)

#tool("slurp", none, "Выбор области экрана для grim.",
  "Выбрать область", cmd("slurp"),
  "Скриншот области", cmd("grim -g \"$(slurp)\" shot.png"),
  "Показать размеры", cmd("slurp -d"),
  "Выбрать точку", cmd("slurp -p"),
  "Выбрать дисплей", cmd("slurp -o"),
)

#tool("tesseract", none, "OCR-движок для распознавания текста.",
  "Распознать текст на изображении", cmd("tesseract image.png stdout -l rus+eng"),
  "Сохранить результат в файл", cmd("tesseract image.png out -l rus+eng"),
  "Распознать PDF", cmd("tesseract scan.pdf stdout -l rus+eng"),
  "Сохранить распознанный PDF", cmd("tesseract image.png out pdf -l rus+eng"),
  "Список установленных языков", cmd("tesseract --list-langs"),
)

#tool("TeX Live", "5 пакетов", "LaTeX-тулчейн: XeLaTeX, latexmk, кириллица и шрифты.",
  "Компиляция XeLaTeX", cmd("xelatex document.tex"),
  "Компиляция PDFLaTeX", cmd("pdflatex document.tex"),
  "Автосборка", cmd("latexmk -xelatex document.tex"),
  "Очистить aux-файлы", cmd("latexmk -c"),
  "Полная очистка", cmd("latexmk -C"),
  "Режим без пауз", cmd("xelatex -interaction=nonstopmode document.tex"),
)

#tool("typst", none, "Компилятор Typst для вёрстки документов.",
  "Компиляция PDF", cmd("typst compile doc.typ"),
  "Отслеживание изменений", cmd("typst watch doc.typ"),
  "Задать выходной файл", cmd("typst compile doc.typ out.pdf"),
  "Список шрифтов", cmd("typst fonts"),
  "Проверка выражения", cmd("typst eval '1 + 2'"),
)

#tool("yt-dlp", none, "Загрузчик видео и аудио.",
  "Скачать видео", cmd("yt-dlp URL"),
  "Только аудио в MP3", cmd("yt-dlp -x --audio-format mp3 URL"),
  "Выбрать формат", cmd("yt-dlp -f 'bestvideo+bestaudio' URL"),
  "Список форматов", cmd("yt-dlp -F URL"),
  "Имя файла по названию", cmd("yt-dlp -o '%(title)s.%(ext)s' URL"),
  "Скачать субтитры", cmd("yt-dlp --write-subs --sub-langs ru URL"),
)

= Система и контейнеры — 13

#tool("awk / gawk", "пакет gawk", "GNU awk для обработки текста.",
  "Первый столбец", cmd("awk '{print $1}' file"),
  "Другой разделитель", cmd("gawk -F: '{print $1}' /etc/passwd"),
  "Условие", cmd("awk '$3 > 100 {print $1, $3}' file"),
  "Сумма значений", cmd("awk '{sum += $1} END {print sum}' file"),
  "Несколько файлов", cmd("awk '{print FILENAME, $0}' a.txt b.txt"),
)

#tool("brightnessctl", none, "Управление яркостью экрана.",
  "Текущая яркость", cmd("brightnessctl get"),
  "Установить 50%", cmd("brightnessctl set 50%"),
  "Увеличить на 10%", cmd("brightnessctl set +10%"),
  "Уменьшить на 10%", cmd("brightnessctl set 10%-"),
  "Список устройств", cmd("brightnessctl -l"),
)

#tool("docker", none, "Docker Engine.",
  "Запустить контейнер", cmd("docker run --rm -it alpine sh"),
  "Список контейнеров", cmd("docker ps -a"),
  "Логи контейнера", cmd("docker logs -f container"),
  "Команда внутри контейнера", cmd("docker exec -it container sh"),
  "Список образов", cmd("docker images"),
  "Остановить и удалить", cmd("docker stop container && docker rm container"),
  "Собрать образ", cmd("docker build -t app ."),
)

#tool("docker buildx", "пакет docker-buildx", "Расширенный сборщик Docker Buildx.",
  "Список билдеров", cmd("docker buildx ls"),
  "Собрать образ", cmd("docker buildx build -t app ."),
  "Мультиарх-сборка", cmd("docker buildx build --platform linux/amd64,linux/arm64 -t app ."),
  "Создать билдер", cmd("docker buildx create --name mybuilder --use"),
  "Инициализировать билдер", cmd("docker buildx inspect --bootstrap"),
)

#tool("docker compose", "пакет docker-compose", "Docker Compose v2.",
  "Запустить в фоне", cmd("docker compose up -d"),
  "Остановить", cmd("docker compose down"),
  "Логи", cmd("docker compose logs -f"),
  "Статус", cmd("docker compose ps"),
  "Пересобрать и запустить", cmd("docker compose up -d --build"),
  "Удалить с volume", cmd("docker compose down -v"),
)

#tool("duf", none, "Информация о дисках и файловых системах.",
  "Все файловые системы", cmd("duf"),
  "Только локальные", cmd("duf -only local"),
  "Скрыть loop-устройства", cmd("duf -hide loops"),
  "Вывод в JSON", cmd("duf --json"),
  "Проверить /home", cmd("duf /home"),
)

#tool("fastfetch", none, "Информация о системе в терминале.",
  "Стандартный вывод", cmd("fastfetch"),
  "Без логотипа", cmd("fastfetch --logo none"),
  "Выбрать модули", cmd("fastfetch -s os:kernel:uptime"),
  "Свой конфиг", cmd("fastfetch -c ~/.config/fastfetch/config.jsonc"),
)

#tool("playerctl", none, "Управление медиаплеерами.",
  "Play/pause", cmd("playerctl play-pause"),
  "Следующий трек", cmd("playerctl next"),
  "Метаданные трека", cmd("playerctl metadata"),
  "Список плееров", cmd("playerctl -l"),
  "Громкость", cmd("playerctl volume 0.5"),
)

#tool("ps / top / kill", "пакет procps-ng", "Утилиты процессов: ps, top, kill.",
  "Все процессы", cmd("ps aux"),
  "Интерактивный монитор", cmd("top"),
  "Убить процесс", cmd("kill PID"),
  "Убить по имени", cmd("pkill firefox"),
  "Дерево процессов", cmd("pstree -p"),
  "Память", cmd("free -h"),
)

#tool("sensors", "пакет lm_sensors", "Датчики температуры и напряжения.",
  "Все датчики", cmd("sensors"),
  "Обновлять каждую секунду", cmd("watch -n 1 sensors"),
  "Вывод в JSON", cmd("sensors -j"),
  "Конкретный чип", cmd("sensors coretemp-isa-0000"),
)

#tool("sudo", none, "Запуск команд с правами администратора.",
  "Выполнить команду", cmd("sudo command"),
  "Root shell", cmd("sudo -i"),
  "От другого пользователя", cmd("sudo -u postgres psql"),
  "Проверить права", cmd("sudo -l"),
)

#tool("wl-copy / wl-paste", "пакет wl-clipboard", "Буфер обмена Wayland.",
  "Скопировать файл", cmd("wl-copy < file"),
  "Вставить в файл", cmd("wl-paste > file"),
  "Скопировать текст", cmd("wl-copy \"text\""),
  "Показать буфер", cmd("wl-paste"),
  "Очистить буфер", cmd("wl-copy --clear"),
  "Primary selection", cmd("wl-paste -p"),
)

#tool("xdg-open / xdg-mime", "пакет xdg-utils", "Утилиты xdg-open и другие.",
  "Открыть файл", cmd("xdg-open file.pdf"),
  "Открыть URL", cmd("xdg-open https://example.com"),
  "Текущий обработчик", cmd("xdg-mime query default application/pdf"),
  "Назначить обработчик", cmd("xdg-mime default org.pwmt.zathura.desktop application/pdf"),
)

= Разработка и оболочка — 8

#tool("adb / fastboot", "пакет android-tools", "adb, fastboot и другие Android-утилиты.",
  "Список устройств", cmd("adb devices"),
  "Оболочка устройства", cmd("adb shell"),
  "Установить APK", cmd("adb install app.apk"),
  "Скопировать файл", cmd("adb push local /sdcard/"),
  "Логи Android", cmd("adb logcat"),
  "Fastboot-устройства", cmd("fastboot devices"),
  "Перезагрузка в fastboot", cmd("adb reboot bootloader"),
)

#tool("cloc", none, "Подсчёт строк кода.",
  "Подсчёт в проекте", cmd("cloc ."),
  "Только нужные расширения", cmd("cloc --include-ext py,js ."),
  "Исключить каталоги", cmd("cloc --exclude-dir node_modules,.git ."),
  "Вывод в JSON", cmd("cloc --json ."),
)

#tool("corepack", none, "Управление версиями пакетных менеджеров Node.js.",
  "Включить pnpm-шим", cmd("sudo corepack enable pnpm"),
  "Отключить pnpm-шим", cmd("sudo corepack disable pnpm"),
  "Подготовить версию", cmd("corepack prepare pnpm@latest --activate"),
  "Версия пакетного менеджера", cmd("corepack --version"),
  "Закрепить pnpm в проекте", cmd("corepack use pnpm@latest"),
)

#tool("gdb", none, "Отладчик GNU.",
  "Запустить под отладчиком", cmd("gdb ./program"),
  "С аргументами", cmd("gdb --args ./program arg1 arg2"),
  "Присоединиться к процессу", cmd("gdb -p PID"),
  "Точка останова и запуск", cmd("gdb -ex 'break main' -ex run ./program"),
  "Backtrace", cmd("gdb -batch -ex run -ex bt ./program"),
)

#tool("git", none, "Система контроля версий Git.",
  "Статус репозитория", cmd("git status"),
  "Показать изменения", cmd("git diff"),
  "Закоммитить всё", cmd("git add . && git commit -m \"msg\""),
  "История", cmd("git log --oneline --graph"),
  "Новая ветка", cmd("git switch -c feature"),
  "Перейти на ветку", cmd("git switch main"),
  "Обновить с remote", cmd("git pull --ff-only"),
  "Затолкать изменения", cmd("git push"),
  "Спрятать изменения", cmd("git stash"),
  "Вернуть stash", cmd("git stash pop"),
  "Откатить файл", cmd("git restore file"),
)

#tool("npm", none, "Менеджер пакетов Node.js.",
  "Инициализировать проект", cmd("npm init -y"),
  "Установить зависимости", cmd("npm install"),
  "Добавить пакет", cmd("npm install package"),
  "Добавить dev-пакет", cmd("npm install -D package"),
  "Запустить скрипт", cmd("npm run build"),
  "Проверить устаревшие", cmd("npm outdated"),
  "Обновить пакеты", cmd("npm update"),
  "Аудит уязвимостей", cmd("npm audit"),
)

#tool("pip", "пакет python-pip", "Пакетный менеджер pip.",
  "Установить пакет", cmd("pip install package"),
  "Показать установленные", cmd("pip list"),
  "Сохранить зависимости", cmd("pip freeze > requirements.txt"),
  "Установить из файла", cmd("pip install -r requirements.txt"),
  "Создать venv", cmd("python -m venv .venv"),
  "Активировать venv", cmd("source .venv/bin/activate"),
  "Удалить пакет", cmd("pip uninstall package"),
  "Обновить пакет", cmd("pip install -U package"),
)

#tool("zsh", none, "Оболочка Zsh.",
  "Запустить zsh", cmd("zsh"),
  "Проверить синтаксис", cmd("zsh -n script.zsh"),
  "Выполнить команду", cmd("zsh -c 'command'"),
  "Сменить login shell", cmd("chsh -s /usr/bin/zsh"),
  "Перечитать конфиг", cmd("source ~/.zshrc"),
  "Отладка скрипта", cmd("zsh -x script.zsh"),
)

= Продуктивность и данные — 3

#tool("csvlook / csvcut / csvgrep", "пакет csvkit", "Утилиты для CSV.",
  "Просмотреть CSV", cmd("csvlook file.csv"),
  "Выбрать колонки", cmd("csvcut -c name,email file.csv"),
  "Отфильтровать строки", cmd("csvgrep -c city -m Berlin file.csv"),
  "Статистика", cmd("csvstat file.csv"),
  "Объединить таблицы", cmd("csvjoin -c id users.csv orders.csv"),
  "CSV → JSON", cmd("csvjson file.csv > file.json"),
)

#tool("task", none, "Taskwarrior для управления задачами.",
  "Добавить задачу", cmd("task add \"Buy milk\""),
  "Список задач", cmd("task list"),
  "Завершить задачу", cmd("task done 1"),
  "Изменить приоритет", cmd("task modify 1 priority:H"),
  "Удалить задачу", cmd("task delete 1"),
  "Добавить в проект", cmd("task add project:home \"Clean room\""),
)

#tool("timew", none, "Timewarrior для учёта времени.",
  "Начать задачу", cmd("timew start project"),
  "Остановить", cmd("timew stop"),
  "Продолжить", cmd("timew continue"),
  "Сводка", cmd("timew summary"),
  "Отчёт за неделю", cmd("timew report :week"),
  "Добавить тег", cmd("timew start project tag1"),
)

= Оформление — 1

#tool("pokemon-colorscripts", "пакет pokemon-colorscripts-git", "Случайный Pokémon ASCII в терминале.",
  "Случайный покемон", cmd("pokemon-colorscripts -r"),
  "Конкретный покемон", cmd("pokemon-colorscripts -n pikachu"),
  "Список покемонов", cmd("pokemon-colorscripts -l"),
  "Без названия", cmd("pokemon-colorscripts -r --no-title"),
  "Shiny-версия", cmd("pokemon-colorscripts -r -s"),
  "Большой спрайт", cmd("pokemon-colorscripts -r -b"),
)


#v(4pt)
#block(fill: soft, inset: 10pt, radius: 4pt)[
  #text(size: 7.3pt, fill: muted)[TeX Live в таблице объединяет пакеты: texlive-latexextra, texlive-binextra, texlive-fontsrecommended, texlive-langcyrillic, texlive-xetex. Сценарии подобраны как типовые; для нестандартных задач смотрите `--help` и документацию конкретной утилиты.]
]
