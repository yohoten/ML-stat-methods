# -*- coding: utf-8 -*-
"""临时脚本：导出各 notebook 的 markdown 标题、代码单元统计。用完即删。"""
import json
import sys
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
NB = ROOT / "notebooks"


def src(cell):
    s = cell.get("source", "")
    return "".join(s) if isinstance(s, list) else str(s)


for p in sorted(NB.glob("*.ipynb")):
    nb = json.loads(p.read_text(encoding="utf-8"))
    codes = [c for c in nb["cells"] if c.get("cell_type") == "code"]
    mds = [c for c in nb["cells"] if c.get("cell_type") == "markdown"]
    nulls = sum(1 for c in codes if not isinstance(c.get("execution_count"), int))
    empty = sum(1 for c in codes if not src(c).strip())
    print(f"\n=== {p.name} | cells={len(nb['cells'])} code={len(codes)} md={len(mds)} null_exec={nulls} empty_code={empty}")
    print(f"    nbformat={nb.get('nbformat')}.{nb.get('nbformat_minor')} "
          f"kernel={nb.get('metadata', {}).get('kernelspec', {}).get('name')} "
          f"pyver={nb.get('metadata', {}).get('language_info', {}).get('version')}")
    for c in mds:
        for line in src(c).splitlines():
            s = line.strip()
            if s.startswith("#"):
                level = len(s) - len(s.lstrip("#"))
                if level <= 2:
                    print(f"    {'  ' * (level - 1)}H{level}: {s[level:].strip()[:60]}")
    for i, c in enumerate(codes, 1):
        if not src(c).strip():
            print(f"    [空代码单元] index#{i}")