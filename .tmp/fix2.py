# -*- coding: utf-8 -*-
"""临时脚本：test_model 增加灰度通道兼容；demo.png 改为 8 位灰度。用完即删。"""
from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image
from sklearn.datasets import load_digits

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
nb_path = ROOT / "notebooks" / "04.K近邻算法.ipynb"
nb = json.loads(nb_path.read_text(encoding="utf-8"))

OLD = "\timg = plt.imread(demo_path)\n\tplt.imshow(img)\n"
NEW = (
    "\timg = plt.imread(demo_path)\n"
    "\tif img.ndim == 3:  # RGB/RGBA 图片只取一个通道，转成 8×8 灰度\n"
    "\t\timg = img[..., 0]\n"
    "\tplt.imshow(img, cmap='gray')\n"
)

hit = 0
for cell in nb["cells"]:
    if cell.get("cell_type") != "code":
        continue
    code = "".join(cell["source"])
    if OLD in code:
        cell["source"] = code.replace(OLD, NEW).splitlines(keepends=True)
        hit += 1
print("patched cells:", hit)
nb_path.write_text(json.dumps(nb, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

digits = load_digits()
img = digits.data[0].astype(int).reshape(8, 8)
demo = ROOT / "data" / "demo.png"
Image.fromarray(img.astype("uint8"), mode="L").save(demo)
print("demo.png ->", Image.open(demo).size, Image.open(demo).mode)