#!/usr/bin/env python3
"""Quét Input/, gom ảnh thành từng đề, đặt tên <ten> không dấu -> Temp/danhsach.json
   python3 -I scripts/lapdanhsach.py
Quy tắc gom: cùng thư mục, tên file chỉ khác hậu tố "(n)" hoặc ".n" => các trang của một đề.
"""
import json, re, sys, unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INP = ROOT / "Input"
IMG = {
    ".jpg", ".jpeg", ".png", ".heic", ".heif", ".webp", ".tif", ".tiff", ".pdf",
    ".docx", ".xlsx", ".xls", ".pptx", ".html", ".htm",
}

def slug(s):
    s = s.replace("đ", "d").replace("Đ", "D")
    s = unicodedata.normalize("NFD", s)
    s = "".join(c for c in s if unicodedata.category(c) != "Mn")
    s = re.sub(r"[^A-Za-z0-9\-]+", "_", s).strip("_")
    return s

groups = {}
skipped = []
for p in sorted(INP.rglob("*")):
    if not p.is_file() or p.name.startswith("."):
        continue
    if p.suffix.lower() not in IMG:
        skipped.append(str(p.relative_to(ROOT)))
        continue
    rel = p.relative_to(INP)
    mon = [x.strip() for x in rel.parts[:-1]]
    stem = p.stem.strip()
    m = re.match(r"^(.*?)\s*(?:\((\d+)\)|\.(\d+))$", stem)
    base, idx = (m.group(1).strip(), int(m.group(2) or m.group(3))) if m else (stem, 0)
    key = (tuple(mon), base, p.suffix.lower() if idx == 0 else "")
    groups.setdefault(key, []).append((idx, p.name, str(p)))

used, out = set(), []
for (mon, base, _ext), files in sorted(groups.items()):
    files.sort()
    ten = "__".join(slug(x) for x in (*mon, base) if x)
    while ten in used:
        ten += "_b"
    used.add(ten)
    out.append({
        "ten": ten,
        "mon": " / ".join(mon),
        "nhan": base,
        "anh": [f[2] for f in files],
    })

(ROOT / "Temp").mkdir(exist_ok=True)
(ROOT / "Temp" / "danhsach.json").write_text(json.dumps(out, ensure_ascii=False, indent=1))
print(f"{len(out)} đề, {sum(len(d['anh']) for d in out)} ảnh; bỏ qua {len(skipped)} file không phải ảnh:")
for s in skipped:
    print("  -", s)
