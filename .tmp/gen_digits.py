# -*- coding: utf-8 -*-
"""临时脚本：用 scikit-learn 内置 optdigits（8×8 手写数字）生成
data/handwritten_digits.csv 与示例图片 data/demo.png。用完即删。
"""
from __future__ import annotations

import sys
from pathlib import Path

import matplotlib
import pandas as pd

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from sklearn.datasets import load_digits  # noqa: E402

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"

digits = load_digits()
X, y = digits.data.astype(int), digits.target.astype(int)

cols = {"label": y}
for i in range(X.shape[1]):
    cols[f"pixel_{i}"] = X[:, i]
df = pd.DataFrame(cols)

out = DATA / "handwritten_digits.csv"
df.to_csv(out, index=False, encoding="utf-8")
print(f"wrote {out}  shape={df.shape}  size={out.stat().st_size / 1024:.0f} KB")
print("列名:", list(df.columns[:3]), "...", list(df.columns[-1:]))

idx = 0
img = X[idx].reshape(8, 8)
demo = DATA / "demo.png"
plt.imsave(demo, img, cmap="gray", vmin=0, vmax=16)
print(f"wrote {demo}  label={y[idx]}  size={demo.stat().st_size} B")