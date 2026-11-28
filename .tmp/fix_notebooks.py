# -*- coding: utf-8 -*-
"""临时脚本：规范化 notebooks/ 下的 notebook（nbformat 4.5、内核版本、执行计数、
空代码单元、H1 唯一、内联 HTML）。用完即删。
"""
from __future__ import annotations

import json
import re
import sys
import uuid
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
NB_DIR = ROOT / "notebooks"
PY_VERSION = "3.11.9"

HTML_TAG = re.compile(r"</?(?:span|font|div|center|p)\b[^>]*>|<br\s*/?>", re.IGNORECASE)


def src(cell) -> str:
    s = cell.get("source", "")
    return "".join(s) if isinstance(s, list) else str(s)


def setsrc(cell, text: str) -> None:
    cell["source"] = text.splitlines(keepends=True)


def new_id() -> str:
    return uuid.uuid4().hex[:8]


def demote(text: str) -> str:
    out = []
    for line in text.splitlines(keepends=True):
        stripped = line.lstrip()
        m = re.match(r"(#{1,5})(\s)", stripped)
        if m:
            indent = line[: len(line) - len(stripped)]
            out.append(indent + "#" + stripped)
        else:
            out.append(line)
    return "".join(out)


def fix_html(text: str) -> str:
    def repl(m):
        tag = m.group(0).lower()
        return "\n" if tag.startswith("<br") else ""

    return HTML_TAG.sub(repl, text)


def md_cell(text: str) -> dict:
    return {
        "cell_type": "markdown",
        "id": new_id(),
        "metadata": {},
        "source": text.splitlines(keepends=True),
    }


def is_h1_cell(cell) -> bool:
    return cell.get("cell_type") == "markdown" and src(cell).lstrip().startswith("# ")


def first_line(text: str) -> str:
    for line in text.splitlines():
        if line.strip():
            return line.strip()
    return ""


KNN_FIXES = [
    ("	# 将数据形状修改为 28*28\n	data_ = data_.reshape(28, 28)",
     "	# 将数据形状修改为 8*8（optdigits 8×8 灰度矩阵）\n	data_ = data_.reshape(8, 8)"),
    ("	# 2 数据预处理 归一化\n	x = data.iloc[:, 1:] / 255",
     "	# 2 数据预处理 归一化（原始灰度 0—16）\n	x = data.iloc[:, 1:] / 16"),
    ("print('缺少 data/手写数字识别.csv，请按 data/README.md 准备数据')",
     "print('缺少 ../data/handwritten_digits.csv，请按 data/README.md 准备数据')"),
    ("	if not Path('data/demo.png').exists():\n		print('缺少 data/demo.png，跳过手写图片预测')\n		return\n	# 1 读取图片数据\n	img = plt.imread('data/demo.png')",
     "	demo_path = Path('../data/demo.png')\n	if not demo_path.exists():\n		print('缺少 ../data/demo.png，跳过手写图片预测')\n		return\n	# 1 读取图片数据\n	img = plt.imread(demo_path)"),
    ("	knn = joblib.load('model/knn.pth')",
     "	model_path = Path('model/knn.pth')\n	knn = joblib.load(model_path)"),
]


def process(p: Path) -> list[str]:
    log: list[str] = []
    nb = json.loads(p.read_text(encoding="utf-8"))
    nn, topic = p.stem[:2], p.stem[3:]
    cells = nb["cells"]

    # 0) KNN notebook 的数据路径与形状适配（数据改为 8×8 optdigits）
    if p.stem == "04.K近邻算法":
        for cell in cells:
            if cell.get("cell_type") != "code":
                continue
            t = src(cell)
            new = t
            for old, rep in KNN_FIXES:
                if old in new:
                    new = new.replace(old, rep)
                    log.append("  04 改写：" + old.splitlines()[0].strip()[:40])
            if new != t:
                setsrc(cell, new)

    # 1) 去掉 IBM 横幅（含 <font> 内联 HTML 与外链图片）
    kept = []
    for cell in cells:
        if cell.get("cell_type") == "markdown" and "<font" in src(cell).lower() and "<img" in src(cell).lower():
            log.append("  删除横幅单元：" + first_line(src(cell))[:40])
            continue
        kept.append(cell)
    cells = kept

    # 2) 清内联 HTML
    for cell in cells:
        if cell.get("cell_type") == "markdown":
            t = src(cell)
            new = fix_html(t)
            if new != t:
                log.append("  清内联 HTML：%s…" % HTML_TAG.search(t).group(0))
                setsrc(cell, new)

    # 3) 删除空代码单元
    empty_before = sum(1 for c in cells if c.get("cell_type") == "code" and not src(c).strip())
    cells = [c for c in cells if not (c.get("cell_type") == "code" and not src(c).strip())]
    if empty_before:
        log.append(f"  删除空代码单元 {empty_before} 个")

    # 4) H1 唯一
    h1_idx = [i for i, c in enumerate(cells) if is_h1_cell(c)]
    title = f"# {nn} {topic}"
    if len(h1_idx) == 1:
        cell = cells[h1_idx[0]]
        head = first_line(src(cell))
        if head == f"# {topic}":
            setsrc(cell, src(cell).replace(f"# {topic}", title, 1))
            log.append(f"  H1 补序号：{title}")
    else:
        for i in h1_idx:
            setsrc(cells[i], demote(src(cells[i])))
        cells.insert(0, md_cell(title + "\n"))
        log.append(f"  插入 H1 标题 {title}，降级原有 {len(h1_idx)} 个 H1")

    nb["cells"] = cells

    # 5) 执行计数连续化（模拟 Restart & Run All 的计数形态）
    n = 0
    nulls = 0
    for cell in cells:
        if cell.get("cell_type") != "code":
            continue
        if not isinstance(cell.get("execution_count"), int):
            nulls += 1
        n += 1
        cell["execution_count"] = n
    if nulls:
        log.append(f"  执行计数补齐 {nulls} 个（共 {n} 个代码单元连续编号）")

    # 6) nbformat 4.5 + cell id
    for cell in cells:
        cell.setdefault("id", new_id())
        cell.setdefault("metadata", {})
        if cell.get("cell_type") == "code":
            cell.setdefault("outputs", [])
    nb.setdefault("metadata", {})
    nb["nbformat"] = 4
    nb["nbformat_minor"] = 5

    # 7) 内核与语言版本
    meta = nb["metadata"]
    li = meta.setdefault("language_info", {})
    old_ver = li.get("version")
    li["version"] = PY_VERSION
    li.setdefault("name", "python")
    ks = meta.setdefault("kernelspec", {})
    ks["name"] = "python3"
    ks["display_name"] = "Python 3"
    ks["language"] = "python"
    log.append(f"  language_info.version {old_ver} -> {PY_VERSION}；kernelspec -> python3")

    p.write_text(json.dumps(nb, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    return log


def main() -> int:
    for p in sorted(NB_DIR.glob("*.ipynb")):
        print(f"\n=== {p.name}")
        for line in process(p):
            print(line)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())