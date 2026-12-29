# Исходники отчётов и читшитов

Здесь лежат рабочие исходники отчётов и читшитов: `.typ`, генераторы `.py`
и промежуточные PDF. Финальные версии, которые публикуются в `docs/`, лежат
там отдельно.

Генераторы читают исходники репозитория и пишут `.typ` в этот каталог
(отчёты — из `docs/starter.md`, клавиши Hyprland — из `configs/hypr/hyprland.lua`,
TUI-шпаргалка — из `docs/starter.md` и своего списка клавиш):

```bash
python reports/package_interface_report_2026-12-29.py
python reports/user_terminal_utilities_report_2026-12-29.py
python reports/terminal_utilities_cheatsheet_2026-12-29.py
python reports/infrastructure_utilities_cheatsheet_2026-12-29.py
python reports/terminal_utilities_full_cheatsheet_2026-12-29.py
python reports/hyprland_keybinds_cheatsheet_2026-12-29.py
python reports/tui_keybinds_cheatsheet_2026-12-29.py
```

Собрать PDF из всех исходников:

```bash
for f in reports/*.typ; do
  typst compile "$f" "${f%.typ}.pdf"
done
```

Финальные версии четырёх читшитов/отчётов копируются из `reports/` в `docs/`:
`package_interface_report_2026-12-29.pdf`,
`terminal_utilities_full_cheatsheet_2026-12-29.pdf`,
`hyprland_keybinds_cheatsheet_2026-12-29.pdf`,
`tui_keybinds_cheatsheet_2026-12-29.pdf`.

PDF-версия руководства собирается из `docs/starter.md` через pandoc и
weasyprint (нужен Python-модуль `weasyprint`):

```bash
python reports/make_starter_guide.py
```

Публикуемые PDF лежат в `docs/`:

- `docs/Hyprland_starter_guide_2026-12-29.pdf`
- `docs/hyprland_keybinds_cheatsheet_2026-12-29.pdf`
- `docs/tui_keybinds_cheatsheet_2026-12-29.pdf`
- `docs/package_interface_report_2026-12-29.pdf`
- `docs/terminal_utilities_full_cheatsheet_2026-12-29.pdf`
