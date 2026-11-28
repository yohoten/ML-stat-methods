# -*- coding: utf-8 -*-
"""校验 docs 目录结构、HTML 语义与本地引用。

用法：
    python scripts/verify_docs.py
"""
from __future__ import annotations

import json
import os
import re
import sys
from collections import Counter
from pathlib import Path
from urllib.parse import unquote

from lxml import html as LH

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
CHAPTERS = ["01-机器学习基础", "02-深度学习入门", "03-external"]
HTML_SKIP = ("http://", "https://", "//", "#", "mailto:", "data:", "javascript:")

errors: list[str] = []
warnings: list[str] = []


def rel(p: Path) -> str:
    return p.relative_to(ROOT).as_posix()


def check(cond: bool, msg: str) -> None:
    if not cond:
        errors.append(msg)


def local_path(base: Path, ref: str) -> Path:
    return (base / unquote(ref.split("#")[0].split("?")[0])).resolve()


def main() -> int:
    # 章节目录
    for ch in CHAPTERS:
        check((DOCS / ch).is_dir(), f"缺少章节目录: docs/{ch}")

    manifest_path = DOCS / "01-机器学习基础" / "manifest.json"
    check(manifest_path.exists(), "缺少 manifest.json")
    if not manifest_path.exists():
        return report()

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    lectures = manifest.get("lectures", [])
    check(len(lectures) == 8, f"讲义数量应为 8，实际 {len(lectures)}")

    total_img = 0
    total_fig = 0
    for item in lectures:
        html_path = DOCS / "01-机器学习基础" / item["html"]
        pdf_path = DOCS / "01-机器学习基础" / item["pdf"]
        check(html_path.exists(), f"缺少讲义: {item['html']}")
        check(pdf_path.exists(), f"缺少 PDF: {item['pdf']}")
        if not html_path.exists():
            continue

        raw = html_path.read_text(encoding="utf-8")
        doc = LH.fromstring(raw)
        mains = doc.xpath("//main")
        check(len(mains) == 1, f"{html_path.name}: 应恰有 1 个 main")
        if len(mains) != 1:
            continue
        main_el = mains[0]

        h1 = main_el.xpath("./h1")
        check(len(h1) == 1, f"{html_path.name}: 应恰有 1 个 H1")
        check(bool(h1 and h1[0].get("id") == "top"), f"{html_path.name}: H1 缺少 id=top")

        levels = [int(h.tag[1]) for h in main_el.xpath(".//h1|.//h2|.//h3|.//h4|.//h5|.//h6")]
        jumps = [(a, b) for a, b in zip(levels, levels[1:]) if b - a > 1]
        check(not jumps, f"{html_path.name}: 标题跨级 {jumps[:3]}")

        ids = [e.get("id") for e in doc.xpath("//*[@id]")]
        dup = [k for k, v in Counter(ids).items() if v > 1]
        check(not dup, f"{html_path.name}: 重复 id {dup[:3]}")
        check(not any(re.fullmatch(r"_\d+", i or "") for i in ids),
              f"{html_path.name}: 存在平台式锚点 id")

        check(len(doc.xpath("//style")) == 0, f"{html_path.name}: 仍有内联 style")
        check(len(doc.xpath("//script")) == 0, f"{html_path.name}: 仍有 script")
        check("_files" not in raw, f"{html_path.name}: 仍引用 *_files")
        check(".emf" not in raw, f"{html_path.name}: 仍引用 .emf")

        imgs = doc.xpath("//img")
        total_img += len(imgs)
        total_fig += len(doc.xpath("//figure"))
        for im in imgs:
            src = (im.get("src") or "").strip()
            check(bool(src), f"{html_path.name}: 存在空 src 图片")
            check(bool((im.get("alt") or "").strip()), f"{html_path.name}: 图片缺少 alt")
            if src and not src.startswith(HTML_SKIP):
                check(local_path(html_path.parent, src).exists(),
                      f"{html_path.name}: 图片不存在 {src}")

        # 块级图片必须包在 figure 中
        for im in imgs:
            p = im.getparent()
            if p is not None and p.tag == "p" and not "".join(p.itertext()).strip():
                errors.append(f"{html_path.name}: 仍有未包 figure 的块级图片")

        for table in doc.xpath("//table"):
            check(bool(table.xpath("./caption")), f"{html_path.name}: 表格缺少 caption")
            for th in table.xpath(".//th"):
                check(th.get("scope") == "col", f"{html_path.name}: 表头缺少 scope=col")

        for e in doc.xpath("//link|//a[@href]"):
            ref = e.get("href") or ""
            if not ref or ref.startswith(HTML_SKIP):
                continue
            check(local_path(html_path.parent, ref).exists(),
                  f"{html_path.name}: 链接不存在 {ref}")

        check("<title>" in raw, f"{html_path.name}: 缺少 title")
        check('name="description"' in raw, f"{html_path.name}: 缺少 description")
        check('name="lecture"' in raw, f"{html_path.name}: 缺少 lecture 元数据")

    # 笔记与阅读
    for item in manifest.get("notes", []):
        check((DOCS / "01-机器学习基础" / item["file"]).exists(), f"缺少笔记 {item['file']}")
    for item in manifest.get("readings", []):
        check((DOCS / "01-机器学习基础" / item["file"]).exists(), f"缺少阅读 {item['file']}")

    # 索引链接
    for idx in (DOCS / "README.md", DOCS / "01-机器学习基础" / "index.md"):
        if not idx.exists():
            errors.append(f"缺少索引 {rel(idx)}")
            continue
        text = idx.read_text(encoding="utf-8")
        for link in re.findall(r"\[[^\]]*\]\(([^)]+)\)", text):
            if link.startswith(HTML_SKIP):
                continue
            check(local_path(idx.parent, link).exists(), f"{rel(idx)}: 死链 {link}")

    # 样式与入口
    for css in ("reader.css", "lecture.css", "print.css"):
        check((DOCS / "01-机器学习基础" / "assets" / "css" / css).exists(), f"缺少样式 {css}")
    check((DOCS / "01-机器学习基础" / "assets" / "vendor" / "katex" / "katex.min.css").exists(),
          "缺少 KaTeX 样式")
    check((ROOT / "index.html").stat().st_size > 0, "根 index.html 为空")

    print(f"讲义 {len(lectures)} 篇，图片 {total_img} 张，figure {total_fig} 个")
    return report()


def report() -> int:
    for w in warnings:
        print(f"警告: {w}")
    for e in errors:
        print(f"错误: {e}")
    if errors:
        print(f"\n校验失败：{len(errors)} 项")
        return 1
    print("校验通过：结构、语义与本地引用均正常")
    return 0


if __name__ == "__main__":
    sys.exit(main())
