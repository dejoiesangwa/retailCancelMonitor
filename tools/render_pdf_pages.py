# Student: Dejoie Sangwa | ID: 202521SEN209 | Group: I
# Project: Retail Cancellation Monitor | PDF visual quality helper
"""Render all pages of a local PDF to PNG files for visual quality review."""

from __future__ import annotations

import sys
from pathlib import Path

import pypdfium2 as pdfium

source = Path(sys.argv[1]).resolve()
target = Path(sys.argv[2]).resolve()
target.mkdir(parents=True, exist_ok=True)
pdf = pdfium.PdfDocument(source)
for index, page in enumerate(pdf):
    bitmap = page.render(scale=1.6)
    bitmap.to_pil().save(target / f"page-{index + 1:02d}.png")
print(f"Rendered {len(pdf)} pages to {target}")
