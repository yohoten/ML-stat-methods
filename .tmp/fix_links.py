# -*- coding: utf-8 -*-
"""临时脚本：迁移配套 .py 脚本、修正 notebook 与 docs 内的失效链接。用完即删。"""
from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
NB = ROOT / "notebooks"
DOCS = ROOT / "docs"

# 1) 配套 .py 收拢到 notebooks/assets/
src_dir = NB / "02_K-NearestNeighbor" / "assets"
dst_dir = NB / "assets"
dst_dir.mkdir(exist_ok=True)
moved = []
if src_dir.exists():
    for p in sorted(src_dir.rglob("*.py")):
        target = dst_dir / p.name
        shutil.move(str(p), str(target))
        moved.append(f"{p.relative_to(ROOT)} -> {target.relative_to(ROOT)}")
print("移动脚本:" if moved else "无需移动")
for m in moved:
    print("  " + m)

# 2) notebook 内的失效链接
NB_LINKS = {
    "notebooks/01.机器学习概述.ipynb": [
        ("assets/数据.md", "../docs/01-机器学习基础/19_数据.md"),
        ("assets/算法.md", "../docs/01-机器学习基础/20_算法.md"),
        ("assets/特征工程的步骤.md", "../docs/01-机器学习基础/21_特征工程的步骤.md"),
        ("assets/模型拟合.md", "../docs/01-机器学习基础/18_模型拟合.md"),
    ],
    "notebooks/04.K近邻算法.ipynb": [
        ("assets/证明：p→∞时，闵氏距离就是切比雪夫距离。.md",
         "../docs/01-机器学习基础/16_闵可夫斯基距离与切比雪夫距离.md"),
        ("assets/利用KNN算法对鸢尾花分类.md", "../docs/01-机器学习基础/17_KNN鸢尾花案例.md"),
    ],
}

for rel, pairs in NB_LINKS.items():
    path = ROOT / rel
    nb = json.loads(path.read_text(encoding="utf-8"))
    n = 0
    for cell in nb["cells"]:
        if cell.get("cell_type") != "markdown":
            continue
        s = cell.get("source", "")
        text = "".join(s) if isinstance(s, list) else str(s)
        new = text
        for old, rep in pairs:
            if old in new:
                new = new.replace(old, rep)
                n += 1
        if new != text:
            cell["source"] = new.splitlines(keepends=True)
    if n:
        path.write_text(json.dumps(nb, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(f"{rel}: 修正 {n} 处链接")

# 3) docs/01 笔记内的失效链接
MD_FIXES = {
    "docs/01-机器学习基础/15_KNN算法.md": [
        ("assets/01_KNN算法_分类思路.py", "../../notebooks/assets/01_KNN算法_分类思路.py"),
        ("assets/02_KNN算法_回归思路.py", "../../notebooks/assets/02_KNN算法_回归思路.py"),
        ("assets/01_特征预处理_归一化操作.py", "../../notebooks/assets/01_特征预处理_归一化操作.py"),
        ("assets/02_特征预处理_标准化操作.py", "../../notebooks/assets/02_特征预处理_标准化操作.py"),
        ("assets/04_网格搜索和交叉验证.py", "../../notebooks/assets/04_网格搜索和交叉验证.py"),
        ("assets/证明：p→∞时，闵氏距离就是切比雪夫距离。.md", "16_闵可夫斯基距离与切比雪夫距离.md"),
        ("assets/利用KNN算法对鸢尾花分类.md", "17_KNN鸢尾花案例.md"),
        ("‘data/手写数字识别.csv’", "'../../data/handwritten_digits.csv'"),
        ("'data/手写数字识别.csv'", "'../../data/handwritten_digits.csv'"),
        ("x = data.iloc[:, 1:] / 255", "x = data.iloc[:, 1:] / 16"),
        ("data_ = data_.reshape(28, 28)", "data_ = data_.reshape(8, 8)"),
    ],
    "docs/01-机器学习基础/17_KNN鸢尾花案例.md": [
        ("利用KNN算法对鸢尾花分类/03_KNN算法_鸢尾花案例.py",
         "../../notebooks/assets/03_KNN算法_鸢尾花案例.py"),
    ],
}

for rel, pairs in MD_FIXES.items():
    path = ROOT / rel
    text = path.read_text(encoding="utf-8")
    original = text
    n = 0
    for old, rep in pairs:
        c = text.count(old)
        if c:
            text = text.replace(old, rep)
            n += c
    if text != original:
        path.write_text(text, encoding="utf-8")
        print(f"{rel}: 修正 {n} 处")

# 4) 清空空壳目录
shell = NB / "02_K-NearestNeighbor"
if shell.exists():
    left = [p for p in shell.rglob("*") if p.is_file()]
    print("遗留文件:", [str(p.relative_to(ROOT)) for p in left])
    if not left:
        for d in sorted(shell.rglob("*"), reverse=True):
            if d.is_dir():
                d.rmdir()
        shell.rmdir()
        print("已删除空目录 notebooks/02_K-NearestNeighbor")
    else:
        for d in sorted([p for p in shell.rglob("*") if p.is_dir()], reverse=True):
            try:
                d.rmdir()
            except OSError:
                pass