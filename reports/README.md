# Исходники отчётов и читшитов

Здесь лежат рабочие исходники отчётов и читшитов: `.typ`, генераторы `.py`
и промежуточные PDF. Финальные версии, которые публикуются в `docs/`, лежат
там отдельно.

Генераторы читают `docs/starter.md` и пишут `.typ` в этот каталог:

```bash
python reports/package_interface_report_2026-12-29.py
python reports/user_terminal_utilities_report_2026-12-29.py
python reports/terminal_utilities_cheatsheet_2026-12-29.py
python reports/infrastructure_utilities_cheatsheet_2026-12-29.py
python reports/terminal_utilities_full_cheatsheet_2026-12-29.py
```

Собрать PDF из исходника:

```bash
typst compile reports/package_interface_report_2026-12-29.typ reports/package_interface_report_2026-12-29.pdf
typst compile reports/terminal_utilities_full_cheatsheet_2026-12-29.typ reports/terminal_utilities_full_cheatsheet_2026-12-29.pdf
```

Публикуемые PDF лежат в `docs/`:

- `docs/package_interface_report_2026-12-29.pdf`
- `docs/terminal_utilities_full_cheatsheet_2026-12-29.pdf`
