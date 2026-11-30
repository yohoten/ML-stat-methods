# 机器学习与统计方法

> 课程资料与小组项目仓库：9 篇课程 notebook、10 个算法专题项目、21 篇课程笔记与 8 讲讲义，以及 8 份教材 PDF。

## 目录结构

```text
.
├─ notebooks/                  # 9 篇 notebook 平铺，不分子目录
│  ├─ 00.机器学习数学基础.ipynb
│  ├─ 00.机器学习的基本思想.ipynb
│  ├─ 01.线性回归-Linear Regression.ipynb … 08.双线性模型.ipynb
│  ├─ assets/                  # 笔记配图与示例脚本
│  ├─ model/                   # 生成物（*.pth 已忽略）
│  ├─ STYLE.md                 # 命名与单元格规范
│  └─ README.md                # notebook 索引
├─ data/                       # 19 个数据文件，notebook 统一读 ../data/
│  └─ output/                  # 中间产物（不提交）
├─ docs/
│  ├─ 01-机器学习基础/         # 21 篇笔记 + 8 讲 HTML 讲义 + 25 份 PDF
│  └─ 02-深度学习入门/         # 外部阅读笔记（CSDN / 李沐）
├─ projects/                   # 10 个小组算法专题
├─ third_party/
│  └─ libsvm-3.12/             # LIBSVM 源码
├─ references/                 # 8 份教材 PDF（已随仓库提交）
├─ misc/                       # 与主线无关的零散脚本
├─ src/mlstat/                 # 路径与工具函数
├─ scripts/                    # 检查器、索引生成器、迁移脚本、examples/
├─ index.html                  # 导航页（notebook 预览、全文检索、PDF 阅读）
├─ Makefile
├─ pyproject.toml
├─ .check_baseline.json
├─ THIRD-PARTY.md
└─ LICENSE
```

## 快速开始

```bash
python -m venv .venv
# Windows
.venv\Scripts\activate
# macOS / Linux
source .venv/bin/activate

pip install -e ".[dev]"
jupyter lab
```

只跑基础 notebook 时，安装 `numpy pandas matplotlib scikit-learn scipy seaborn joblib` 即可；`02` 另需 `scikit-image`，`07` 需 `torch`，`08` 需 `tqdm`（当前未写入 `pyproject.toml`，见「质量检查」）。

## Notebook 索引

| 序号 | 主题 | 数据 |
| --- | --- | --- |
| 00 | 机器学习的数学基础 | — |
| 00 | 机器学习的基本思想 | — |
| 01 | 线性回归 | `data/FuelConsumptionCo2.csv`、`housing_price.csv`、`population_benefit_data.csv`、`USA_Housing.csv` |
| 02 | k 近邻：分类、回归与手写数字 | `data/gauss.csv`、`mnist_x`、`mnist_y`、`demo.png` |
| 04 | 逻辑斯谛回归 | `data/examination_admitted_data.csv`、`lr_dataset.csv` |
| 05 | 聚类：K-Means 与 DBSCAN | `data/Cust_Segmentation.csv`、`basketball.csv`、`weather-stations20140101-20141231.csv` |
| 06 | 支持向量机分类 | `data/cell_samples.csv`（缺失） |
| 07 | 神经网络与多层感知机 | `data/xor_dataset.csv` |
| 08 | 双线性模型 | `data/fm_dataset.csv`、`movielens_100k.csv` |

完整索引、生成物说明与已知问题见 [`notebooks/README.md`](notebooks/README.md)；命名规范见 [`notebooks/STYLE.md`](notebooks/STYLE.md)。

## 课程笔记

[`docs/01-机器学习基础/`](docs/01-机器学习基础/) 目录平铺，用文件名前缀区分类型：

- `NN_标题.md`：21 篇 Markdown 笔记，编号 01—21，总索引见 [`README.md`](docs/01-机器学习基础/README.md)。
- `NN-标题.html`：8 讲 HTML 讲义，含 KaTeX 公式与离线资源（`assets/css`、`assets/vendor`）。
- `NN-标题.pdf`：25 份配套 PDF 与延伸阅读；前 8 份与讲义同号对应。

## 小组项目

10 个算法专题位于 [`projects/`](projects/)，以 PPT/DOC、论文与部分 MATLAB/C++ 代码为主，索引见 [`projects/README.md`](projects/README.md)。

## 数据

- 19 个文件统一放在 [`data/`](data/)，notebook 通过 `../data/<文件名>` 读取。
- `06` 号需要的 `cell_samples.csv` 尚未入库，补齐方式见 [`data/README.md`](data/README.md)。
- `handwritten_digits.csv`、`movies.csv`、`movielens_100k_movies.csv` 当前没有 notebook 引用，属历史遗留。

## 第三方内容

- [`third_party/libsvm-3.12/`](third_party/libsvm-3.12/)：LIBSVM 3.12 源码与文档，保留原始 COPYRIGHT。
- [`references/`](references/)：8 份教材与专著 PDF，已随仓库提交，可在导航页「教材阅读」中打开。

版权与许可说明见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。

## 质量检查

```bash
python scripts/check_project.py              # 仓库规范检查（仅需标准库）
python scripts/check_project.py --strict     # 连 WARN 一起拦，供 CI 使用
python scripts/build_index.py                # 重新生成 index.html
make check-docs                              # 校验 docs 结构与引用
pre-commit install && pre-commit run --all-files
```

当前检查未通过，剩余 4 条 ERROR 都属于「需要先定方案」的项，暂未自动改动：

1. **R002 编号重复**：`00.机器学习数学基础` 与 `00.机器学习的基本思想` 同为 00，序列中缺 03。
2. **R014 依赖未声明**：`02` 用到 `scikit-image`、`07` 用到 `torch`、`08` 用到 `tqdm`，均未写入 `pyproject.toml`。

其余 WARN 主要是 notebook 内嵌图片体积、空代码单元与旧内核元数据。

## 约定

- 文件与目录名用 ASCII `snake_case`；中文标题放在 README 或 notebook 的 H1。
- `docs/` 按 `NN-章节/` 组织，章内平铺；笔记用 `NN_`，讲义与 PDF 用 `NN-`。
- notebook 平铺在 `notebooks/`，数据读 `../data/`。
- 不在 notebook 中执行 `pip install`；依赖写入 `pyproject.toml`。
- 提交前运行 `ruff check` 与 `python scripts/check_project.py`。
- 不提交账号、密码、token、私钥或版权 PDF。

## 许可

自有代码与笔记采用 MIT 许可，见 [`LICENSE`](LICENSE)。第三方内容不适用该许可，详见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。