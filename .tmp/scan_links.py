# -*- coding: utf-8 -*-
"""临时脚本：列出 notebooks/*.ipynb 与 docs/01 笔记里的失效相对链接。用完即删。"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from urllib.parse import unquote

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
LINK = re.compile(r"!?\[[^\]]*\]\(([^)\s]+)\)")
SKIP = ("http://", "https://", "#", "mailto:", "data:")


def check_file(p: Path, text: str) -> None:
    for ref in LINK.findall(text):
        if ref.startswith(SKIP):
            continue
        target = (p.parent / unquote(ref.split("#")[0])).resolve()
        if not target.exists():
            print(f"{p.relative_to(ROOT).as_posix()}  ->  {ref}")


for p in sorted((ROOT / "notebooks").glob("*.ipynb")):
    nb = json.loads(p.read_text(encoding="utf-8"))
    for cell in nb["cells"]:
        if cell.get("cell_type") == "markdown":
            s = cell.get("source", "")
            check_file(p, "".join(s) if isinstance(s, list) else str(s))

for p in sorted((ROOT / "docs").rglob("*.md")):
    check_file(p, p.read_text(encoding="utf-8", errors="replace"))