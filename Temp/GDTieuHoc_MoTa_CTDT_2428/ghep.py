#!/usr/bin/env python3
"""Ghép khung_dau.tex + muc/phan_01..08.tex + khung_cuoi.tex thành GDTieuHoc_MoTa_CTDT_2428.tex độc lập."""
from pathlib import Path

BASE = Path(__file__).resolve().parent
parts = [BASE / "khung_dau.tex"]
for i in range(1, 9):
    p = BASE / "muc" / f"phan_{i:02d}.tex"
    if not p.exists():
        raise SystemExit(f"Thiếu phân đoạn: {p}")
    parts.append(p)
parts.append(BASE / "khung_cuoi.tex")

content = "\n".join(p.read_text(encoding="utf-8").rstrip() for p in parts) + "\n"
out = BASE / "GDTieuHoc_MoTa_CTDT_2428.tex"
out.write_text(content, encoding="utf-8")
print(f"Đã ghép {len(parts)} tệp -> {out} ({len(content.splitlines())} dòng)")
