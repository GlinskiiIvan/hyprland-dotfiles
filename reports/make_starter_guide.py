#!/usr/bin/env python3
"""Собрать PDF-версию docs/starter.md.

Исходник — docs/starter.md, поэтому PDF всегда повторяет актуальный текст
руководства. Нужны pandoc и Python-модуль weasyprint.
"""
from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

try:
    from weasyprint import HTML
except ImportError as exc:  # pragma: no cover - зависит от окружения
    raise SystemExit(
        "weasyprint не установлен: запустите скрипт в окружении с weasyprint"
    ) from exc

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "docs" / "starter.md"
OUTPUT = ROOT / "docs" / "Hyprland_starter_guide_2026-12-29.pdf"
DATE = "29 декабря 2026 г."

if not SOURCE.is_file():
    raise SystemExit(f"не найден исходник: {SOURCE}")
if not shutil.which("pandoc"):
    raise SystemExit("pandoc не найден: установите пакет pandoc-cli")

fragment = subprocess.check_output(
    ["pandoc", "--from", "gfm+pipe_tables", "--to", "html5", str(SOURCE)],
    text=True,
)

css = r"""
@page {
  size: A4;
  margin: 20mm 15mm 16mm 15mm;
  @top-left {
    content: "Hyprland starter — установка и состав";
    font-family: 'DejaVu Sans';
    font-size: 7pt;
    color: #7d8b99;
    padding-bottom: 2mm;
    border-bottom: 0.3mm solid #e2e8ee;
  }
  @top-right {
    content: "__DATE__";
    font-family: 'DejaVu Sans';
    font-size: 7pt;
    color: #7d8b99;
    padding-bottom: 2mm;
    border-bottom: 0.3mm solid #e2e8ee;
  }
  @bottom-right {
    content: "Страница " counter(page) " из " counter(pages);
    font-family: 'DejaVu Sans';
    font-size: 7pt;
    color: #7d8b99;
  }
}
html, body { margin: 0; padding: 0; }
body {
  font-family: 'DejaVu Sans', sans-serif;
  color: #1c2b3a;
  font-size: 9.6pt;
  line-height: 1.45;
}
h1 {
  background: #142d44;
  color: #fff;
  padding: 7mm 8mm;
  border-left: 3mm solid #1bae9f;
  border-radius: 1.5mm;
  font-size: 23pt;
  line-height: 1.12;
  margin: 0 0 7mm;
}
h2 {
  color: #142d44;
  font-size: 15pt;
  line-height: 1.2;
  margin: 8mm 0 2.5mm;
  padding-bottom: 1.5mm;
  border-bottom: 0.4mm solid #d8e2ea;
  break-after: avoid;
}
h3 {
  color: #1b6f7d;
  font-size: 11.5pt;
  margin: 5mm 0 2mm;
  break-after: avoid;
}
p { margin: 0 0 2.5mm; }
a { color: #1b6f7d; text-decoration: none; }
ul, ol { margin: 0 0 3mm; padding-left: 6mm; }
li { margin-bottom: 1mm; }
code {
  font-family: 'DejaVu Sans Mono', monospace;
  font-size: 8.2pt;
  background: #eef3f7;
  padding: 0.3mm 1mm;
  border-radius: 0.7mm;
  color: #142d44;
}
pre {
  background: #f4f7f9;
  border-left: 1.2mm solid #1bae9f;
  padding: 3mm 4mm;
  margin: 2mm 0 4mm;
  white-space: pre-wrap;
  break-inside: avoid;
}
pre code { background: none; padding: 0; font-size: 8.1pt; }
table {
  width: 100%;
  border-collapse: collapse;
  margin: 2mm 0 5mm;
  font-size: 8.3pt;
  line-height: 1.3;
}
th {
  background: #eaf1f6;
  color: #142d44;
  text-align: left;
  font-weight: 600;
  padding: 1.5mm 2mm;
  border-bottom: 0.5mm solid #b9c9d6;
}
td {
  padding: 1.3mm 2mm;
  border-bottom: 0.25mm solid #e0e7ed;
  vertical-align: top;
}
tr { break-inside: avoid; }
td:first-child { width: 26%; }
blockquote {
  margin: 2mm 0 4mm;
  padding: 2.5mm 4mm;
  background: #f4f7f9;
  border-left: 1.2mm solid #1bae9f;
  color: #3c4d5c;
}
strong { color: #142d44; }
""".replace("__DATE__", DATE)

html_doc = f"""<!doctype html>
<html lang="ru"><head><meta charset="utf-8">
<title>Hyprland starter — установка и состав</title>
<style>{css}</style></head>
<body>
{fragment}
</body></html>"""

HTML(string=html_doc, base_url=str(SOURCE.parent) + "/").write_pdf(str(OUTPUT))
print(f"PDF: {OUTPUT.relative_to(ROOT)}")
