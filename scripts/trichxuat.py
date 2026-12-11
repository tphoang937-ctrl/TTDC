#!/usr/bin/env python3
"""Trích xuất nội dung nháp (Markdown) từ nguồn đề bằng MarkItDown & MarkItDown-OCR.

Hỗ trợ:
  1. Tài liệu Office/HTML/PDF có lớp text (.docx, .xlsx, .xls, .pptx, .html, .pdf):
     dùng MarkItDown(enable_plugins=False).convert_local(...)
  2. PDF scan hoặc bộ ảnh Temp/<ten>/anh/trang_*.jpg:
     - Có --llm-model (+ OPENAI_API_KEY): dùng plugin markitdown-ocr với LLM Vision.
     - Mặc định offline: dùng TesseractOCRService (tương thích giao diện markitdown_ocr)
       chạy song song với ngôn ngữ vie+eng.

Dùng:
  scripts/trichxuat.sh <ten> [nguon1 nguon2 ...] [--llm-model MODEL] [--workers N] [--out PATH]
"""
from __future__ import annotations

import argparse
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Any, BinaryIO

from markitdown import MarkItDown, StreamInfo

try:
    from markitdown_ocr._ocr_service import OCRResult
except ImportError:
    from dataclasses import dataclass

    @dataclass
    class OCRResult:  # type: ignore[no-redef]
        text: str
        confidence: float | None = None
        backend_used: str | None = None
        error: str | None = None


ROOT = Path(__file__).resolve().parent.parent
OFFICE_EXTS = {".docx", ".xlsx", ".xls", ".pptx", ".html", ".htm", ".csv", ".txt", ".md"}
IMAGE_EXTS = {".jpg", ".jpeg", ".png", ".heic", ".heif", ".webp", ".tif", ".tiff"}


class TesseractOCRService:
    """Dịch vụ OCR offline tương thích giao diện LLMVisionOCRService của markitdown-ocr."""

    def __init__(self, lang: str = "vie+eng", psm: int = 3, work_dir: Path | None = None) -> None:
        self.lang = lang
        self.psm = psm
        self.work_dir = Path(os.path.realpath(work_dir)) if work_dir else None

    def extract_text_from_path(self, img_path: Path) -> OCRResult:
        real_path = os.path.realpath(img_path)
        try:
            proc = subprocess.run(
                [
                    "tesseract",
                    real_path,
                    "stdout",
                    "-l",
                    self.lang,
                    "--psm",
                    str(self.psm),
                ],
                capture_output=True,
                text=True,
                check=False,
            )
            if proc.returncode != 0:
                err = proc.stderr.strip() or f"tesseract exit {proc.returncode}"
                return OCRResult(text="", backend_used="tesseract", error=err)
            return OCRResult(text=proc.stdout.strip(), backend_used="tesseract")
        except Exception as exc:
            return OCRResult(text="", backend_used="tesseract", error=str(exc))

    def extract_text(
        self,
        image_stream: BinaryIO,
        prompt: str | None = None,  # noqa: ARG002
        stream_info: StreamInfo | None = None,
        **kwargs: Any,  # noqa: ARG002
    ) -> OCRResult:
        ext = (stream_info.extension if stream_info and stream_info.extension else ".png")
        if not ext.startswith("."):
            ext = "." + ext
        data = image_stream.read()
        image_stream.seek(0)
        parent = self.work_dir if self.work_dir and self.work_dir.exists() else ROOT / "Temp"
        parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(
            dir=os.path.realpath(parent), suffix=ext, delete=True
        ) as tmp:
            tmp.write(data)
            tmp.flush()
            return self.extract_text_from_path(Path(tmp.name))


def _pdf_page_count(pdf_path: Path) -> int:
    try:
        out = subprocess.check_output(
            ["pdfinfo", str(pdf_path)], text=True, stderr=subprocess.DEVNULL
        )
        m = re.search(r"^Pages:\s+(\d+)", out, re.MULTILINE)
        if m:
            return int(m.group(1))
    except Exception:
        pass
    return 1


def _try_markitdown_native(path: Path) -> str:
    md = MarkItDown(enable_plugins=False)
    res = md.convert_local(str(path))
    return (res.markdown or res.text_content or "").strip()


def _extract_images_from_pdf(pdf_path: Path, dest_dir: Path) -> list[Path]:
    dest_dir.mkdir(parents=True, exist_ok=True)
    pages = _pdf_page_count(pdf_path)
    # Kiểm tra nếu mỗi trang là 1 ảnh JPEG thì rút nguyên gốc rất nhanh
    use_pdfimages = False
    try:
        listing = subprocess.check_output(
            ["pdfimages", "-list", str(pdf_path)], text=True, stderr=subprocess.DEVNULL
        )
        rows = [ln.split() for ln in listing.splitlines()[2:] if ln.strip()]
        if len(rows) == pages and all(len(r) >= 9 and r[8].lower() == "jpeg" for r in rows):
            use_pdfimages = True
    except Exception:
        pass

    prefix = dest_dir / "p"
    if use_pdfimages:
        subprocess.run(["pdfimages", "-j", str(pdf_path), str(prefix)], check=True)
    else:
        subprocess.run(
            ["pdftoppm", "-scale-to", "2400", "-jpeg", str(pdf_path), str(prefix)],
            check=True,
        )
    return sorted(dest_dir.glob("p*.jpg")) + sorted(dest_dir.glob("p*.png"))


def _ocr_image_list(
    images: list[Path],
    workers: int,
    llm_model: str | None = None,
    work_dir: Path | None = None,
) -> tuple[str, dict[str, Any]]:
    meta_pages: list[dict[str, Any]] = []
    empty_pages: list[int] = []

    if llm_model:
        try:
            from openai import OpenAI  # type: ignore[import-not-found]
        except ImportError as exc:
            raise SystemExit(f"Thiếu gói openai để dùng --llm-model: {exc}") from exc

        md = MarkItDown(
            enable_plugins=True,
            llm_client=OpenAI(),
            llm_model=llm_model,
        )
        backend = "markitdown-ocr-llm"

        def _run_one(item: tuple[int, Path]) -> tuple[int, Path, str, str | None]:
            idx, img = item
            try:
                res = md.convert_local(str(img))
                txt = (res.markdown or res.text_content or "").strip()
                return idx, img, txt, None
            except Exception as exc:
                return idx, img, "", str(exc)
    else:
        service = TesseractOCRService(lang="vie+eng", psm=3, work_dir=work_dir)
        backend = "markitdown-ocr-tesseract"

        def _run_one(item: tuple[int, Path]) -> tuple[int, Path, str, str | None]:
            idx, img = item
            # Ảnh quá nhỏ (< 30KB) thường là trang trắng do scan 2 mặt
            if img.stat().st_size < 30_000:
                res = service.extract_text_from_path(img)
                if len(re.sub(r"\s+", "", res.text)) < 15:
                    return idx, img, "", None
                return idx, img, res.text, res.error
            res = service.extract_text_from_path(img)
            return idx, img, res.text, res.error

    items = list(enumerate(images, start=1))
    with ThreadPoolExecutor(max_workers=max(1, workers)) as pool:
        results = list(pool.map(_run_one, items))

    chunks: list[str] = []
    for idx, img, text, err in results:
        non_ws = len(re.sub(r"\s+", "", text))
        is_blank = non_ws < 15
        if is_blank:
            empty_pages.append(idx)
            chunks.append(f"<!-- trang {idx:02d} (trang trống) -->")
        else:
            chunks.append(f"<!-- trang {idx:02d} -->\n\n{text}")
        entry: dict[str, Any] = {
            "trang": idx,
            "file": img.name,
            "ky_tu": len(text),
            "ky_tu_khong_trang": non_ws,
            "trong": is_blank,
        }
        if err:
            entry["loi"] = err
        meta_pages.append(entry)

    meta = {
        "backend": backend,
        "so_trang": len(images),
        "trang_trong": empty_pages,
        "trang": meta_pages,
    }
    return "\n\n".join(chunks).strip() + "\n", meta


def main() -> int:
    parser = argparse.ArgumentParser(description="Trích xuất nguồn đề sang Markdown nháp.")
    parser.add_argument("ten", help="Tên thư mục đề trong Temp/<ten>")
    parser.add_argument("nguon", nargs="*", help="Đường dẫn file nguồn (PDF/DOCX/XLSX/PPTX/ảnh)")
    parser.add_argument("--llm-model", default=None, help="Model LLM Vision (nếu dùng OpenAI-compatible)")
    parser.add_argument("--workers", type=int, default=min(8, os.cpu_count() or 4), help="Số luồng OCR")
    parser.add_argument("--out", default=None, help="Đường dẫn file Markdown đầu ra (mặc định Temp/<ten>/nguon.md)")
    args = parser.parse_args()

    ten = args.ten.replace(" ", "_")
    temp_dir = ROOT / "Temp" / ten
    temp_dir.mkdir(parents=True, exist_ok=True)
    out_md = Path(args.out) if args.out else (temp_dir / "nguon.md")
    out_meta = out_md.with_name("nguon_meta.json")

    sources = [Path(s).expanduser().resolve() for s in args.nguon]
    if not sources:
        anh_dir = temp_dir / "anh"
        sources = sorted(anh_dir.glob("trang_*.jpg")) + sorted(anh_dir.glob("trang_*.png"))
    if not sources:
        print(f"Không tìm thấy file nguồn hay ảnh trong {temp_dir / 'anh'}", file=sys.stderr)
        return 1

    # Trường hợp 1: toàn ảnh
    if all(p.suffix.lower() in IMAGE_EXTS for p in sources):
        md_text, meta = _ocr_image_list(
            sources, workers=args.workers, llm_model=args.llm_model, work_dir=temp_dir / "build"
        )
        meta["ten"] = ten
        meta["nguon"] = [str(p) for p in sources]
        out_md.write_text(md_text, encoding="utf-8")
        out_meta.write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"OK ({meta['backend']}): {out_md} ({meta['so_trang']} trang, trống: {meta['trang_trong']})")
        return 0

    # Trường hợp 2: một hoặc nhiều file Office / PDF
    sections: list[str] = []
    all_meta: list[dict[str, Any]] = []
    for src in sources:
        ext = src.suffix.lower()
        if ext in OFFICE_EXTS:
            txt = _try_markitdown_native(src)
            sections.append(f"<!-- nguon: {src.name} -->\n\n{txt}")
            all_meta.append({"nguon": str(src), "backend": "markitdown", "ky_tu": len(txt)})
        elif ext == ".pdf":
            pages = _pdf_page_count(src)
            if args.llm_model:
                from openai import OpenAI  # type: ignore[import-not-found]

                md = MarkItDown(enable_plugins=True, llm_client=OpenAI(), llm_model=args.llm_model)
                res = md.convert_local(str(src))
                txt = (res.markdown or res.text_content or "").strip()
                sections.append(f"<!-- nguon: {src.name} -->\n\n{txt}")
                all_meta.append({
                    "nguon": str(src),
                    "backend": "markitdown-ocr-llm",
                    "so_trang": pages,
                    "ky_tu": len(txt),
                })
                continue

            txt = _try_markitdown_native(src)
            non_ws = len(re.sub(r"\s+", "", txt))
            if non_ws >= max(30, pages * 30):
                sections.append(f"<!-- nguon: {src.name} -->\n\n{txt}")
                all_meta.append({
                    "nguon": str(src),
                    "backend": "markitdown",
                    "so_trang": pages,
                    "ky_tu": len(txt),
                })
            else:
                # PDF scan: ưu tiên ảnh đã tách sẵn trong Temp/<ten>/anh/ nếu khớp số trang
                anh_dir = temp_dir / "anh"
                existing_imgs = sorted(anh_dir.glob("trang_*.jpg")) + sorted(anh_dir.glob("trang_*.png"))
                tmp_extract: Path | None = None
                if len(existing_imgs) == pages and len(sources) == 1:
                    imgs = existing_imgs
                else:
                    build_dir = temp_dir / "build"
                    build_dir.mkdir(parents=True, exist_ok=True)
                    tmp_extract = Path(tempfile.mkdtemp(dir=os.path.realpath(build_dir), prefix="pdf_ocr_"))
                    imgs = _extract_images_from_pdf(src, tmp_extract)
                try:
                    ocr_txt, ocr_meta = _ocr_image_list(
                        imgs, workers=args.workers, llm_model=None, work_dir=temp_dir / "build"
                    )
                    ocr_meta["nguon"] = str(src)
                    sections.append(ocr_txt.strip())
                    all_meta.append(ocr_meta)
                finally:
                    if tmp_extract and tmp_extract.exists():
                        shutil.rmtree(tmp_extract, ignore_errors=True)
        else:
            txt = _try_markitdown_native(src)
            sections.append(f"<!-- nguon: {src.name} -->\n\n{txt}")
            all_meta.append({"nguon": str(src), "backend": "markitdown", "ky_tu": len(txt)})

    out_md.write_text("\n\n".join(sections).strip() + "\n", encoding="utf-8")
    final_meta: dict[str, Any] = all_meta[0] if len(all_meta) == 1 else {"nguon": all_meta}
    final_meta["ten"] = ten
    out_meta.write_text(json.dumps(final_meta, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"OK: {out_md} -> {out_meta.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
