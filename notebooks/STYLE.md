# Notebook 版式规范

适用于 `notebooks/` 下的全部 `.ipynb`（当前 7 篇，扁平存放）。新增或修改 notebook 时按本文件执行；与 `scripts/check_project.py` 的 R002/R005/R006/R009/R011/R013 对应。

## 1. 文件与标题

- 文件名：`NN.主题.ipynb`，`NN` 为两位序号（00—99），序号与句点为半角。
- 主题用简洁中文，不夹半角标点，不用 `—`、`-`、空格分隔。
- 序号唯一、不重复；新增篇目排在末尾，不插号。
- 每个 notebook 只有一个一级标题：`# NN 标题`，标题文本与文件名主题一致。

示例：`02.简单线性回归.ipynb` → `# 02 简单线性回归`。

## 2. 顶部元信息

标题下紧接一行，三项固定顺序，用全角 `｜` 分隔：

```markdown
> **模块**：回归 ｜ **数据**：`../data/housing_price.csv` ｜ **依赖**：numpy、pandas、matplotlib、scikit-learn
```

- **模块**取值：基础、回归、分类、聚类、评估、综合（与 `notebooks/README.md` 的索引一致）。
- **数据**只列实际读取的文件，路径以 `../data/` 开头；无外部数据写“无（内置示例）”。
- **依赖**列代码实际导入的第三方库，最多 5 个，超出写“等”。

## 3. 章节结构

### 实验型（02—06）

| 层级 | 章节 |
| --- | --- |
| H2 | 1. 问题背景 |
| H2 | 2. 学习目标 |
| H2 | 3. 环境与数据 |
| H2 | 4. 方法与实现 |
| H2 | 5. 小结 |

“学习目标”“环境与数据”用无序列表，不再拆三级标题；“方法与实现”下展开 `4.1`、`4.1.1`。

### 讲义型（00、01）

按知识主题编号 `## 1.`、`## 2.`……，每个主题下用 `### X.Y`；目录类内容统一叫“内容导览”。

## 4. 标题层级

- 只允许一个 H1，正文从 H2 开始。
- H2 `## n. 标题`；H3 `### n.m 标题`；H4 `#### n.m.k 标题`。
- 同级编号连续，不跳号，不出现两个内容相同的标题。
- 标题末尾不加句号、冒号；超过 30 字且带句读的句子降为加粗段落。

## 5. 文字与图片

- 禁止 `<span>`、`<font>`、`<div>`、`<p>`、`<center>`、`<br>` 等内联 HTML 控制排版。
- 标题与正文段落前后各留一个空行；无序列表用 `-`，有序列表用 `1.`。
- 代码块必须标注语言：`python` / `bash` / `text`，围栏成对闭合。
- 独立公式 `$$ ... $$` 前后留空行；行内公式 `$ ... $`。
- 中文正文用中文标点；代码、变量名、文件名用反引号包裹。
- 图片一律 `![说明](../data/images/<topic>_figNN.png)`，替代文本写清图意，不写 `image.png`。

### 禁止 `attachment:`

`attachment:` 引用依赖 notebook 内嵌的 base64 数据，复制、导出或清理元数据后立即失效。图片必须外置到 `../data/images/`，用相对路径引用。`scripts/check_project.py` 的 R006 会直接报 ERROR。

暂无配图时用一行占位代替破图：

```markdown
> *原稿配图未随 notebook 保存，此处暂缺。*
```

## 6. 代码与数据

- 数据统一放仓库根 `data/`，只读；notebook 内只用相对路径：

```python
from pathlib import Path

DATA = Path.cwd().parent / "data"     # 内核工作目录 = notebooks/
df = pd.read_csv(DATA / "housing_price.csv")
```

- 不修改 `data/` 中的原始文件；中间产物写入 `data/output/`（已在 `.gitignore` 忽略）。
- 保留有意义的执行输出；提交前删除空代码单元、报错堆栈与调试打印。
- 一个 notebook 只解决一个主题，不把其他篇目的内容粘进来。
- 不在 notebook 内执行 `pip install` / `conda install`，依赖写进 `pyproject.toml`。

## 7. 内核与执行状态

- kernelspec 统一为 `python3`，`language_info.version` 落在 3.10 / 3.11。
- 提交前 `Kernel → Restart & Run All`：`execution_count` 从 1 连续递增，无报错。
- 未执行的单元要么补跑，要么删除，不留半成品。

## 8. 提交前检查

1. 文件名与 H1 一致，序号无重复。
2. 顶部元信息的模块、数据、依赖与实际代码一致。
3. 图片全部为 `../data/images/` 相对路径，无 `attachment:`。
4. 代码单元可从上到下运行，数据路径不指向个人机器。
5. `python scripts/check_project.py` 无新增 ERROR。
