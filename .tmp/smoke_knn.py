# -*- coding: utf-8 -*-
"""临时脚本：冒烟验证 04.K近邻算法 的手写数字三段代码可用。用完即删。"""
from __future__ import annotations

import json
import os
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
os.chdir(ROOT / "notebooks")  # 内核工作目录 = notebooks/

nb = json.loads((ROOT / "notebooks" / "04.K近邻算法.ipynb").read_text(encoding="utf-8"))
g = {}
for cell in nb["cells"]:
    if cell.get("cell_type") != "code":
        continue
    code = "".join(cell["source"])
    if "def show_digit" in code or "def train_model" in code or "def test_model" in code:
        exec(compile(code, "<cell>", "exec"), g)

g["show_digit"](0)
g["train_model"]()
g["test_model"]()