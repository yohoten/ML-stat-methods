# 机器学习与统计方法

> 课程资料与小组项目仓库：7 个自有 notebook、10 个算法专题项目、课程笔记，以及第三方实验与教材索引。

## 目录结构

```text
.
├─ notebooks/                  # 自有 notebook（按主题分目录）
│  ├─ 00_course_notes/         # 课程笔记
│  ├─ 01_basics/               # 机器学习概述
│  ├─ 02_knn/                  # KNN 分类/回归
│  ├─ 03_linear_regression/    # 单变量/多变量线性回归
│  ├─ 04_logistic_regression/  # 逻辑回归
│  └─ 05_final_assignment/     # 期末作业
├─ docs/01-机器学习基础/       # 讲义、笔记与 PDF
│  ├─ lectures/                # 8 讲 HTML 讲义
│  ├─ notes/                   # 10 篇课程笔记（Markdown）
│  ├─ handouts/                # 配套 PDF 与延伸阅读
│  └─ assets/                  # 样式、图片与 EMF 源文件
├─ docs/02-深度学习入门/        # 占位章
├─ docs/03-external/           # 公开网页阅读笔记
├─ projects/                   # 10 个小组算法专题
├─ third_party/                # IBM ML0101EN 实验、LIBSVM
├─ references/                 # 教材 PDF（本地保留，不提交）
├─ misc/                       # 与课程主线无关的零散脚本
├─ data/                       # 共享数据与数据规范
├─ src/mlstat/                 # 可复用的路径与工具函数
├─ scripts/check_project.py    # 仓库规范检查器
├─ scripts/verify_docs.py      # docs 结构与引用校验
├─ .check_baseline.json        # 已知问题基线
├─ Makefile
├─ pyproject.toml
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

如果只需要运行基础 notebook，安装 `numpy pandas matplotlib scikit-learn scipy seaborn joblib` 即可；`.[ml]` 额外包含 xgboost/lightgbm，当前 notebook 未强制使用。

## Notebook 索引

| 目录 | 内容 | 执行状态 |
| --- | --- | --- |
| `notebooks/00_course_notes/` | 机器学习课程笔记 | 5/5 代码单元已执行 |
| `notebooks/01_basics/` | 人工智能、机器学习、深度学习概念 | 0 个代码单元；安装命令已移至 Markdown |
| `notebooks/02_knn/` | KNN 分类、回归、归一化/标准化、网格搜索、手写数字 | 1/15 已执行；手写数字数据待补 |
| `notebooks/03_linear_regression/` | 单变量、多变量线性回归 | 21/22、20/20 已执行 |
| `notebooks/04_logistic_regression/` | 逻辑回归、Sigmoid、求解 | 19/19 已执行 |
| `notebooks/05_final_assignment/` | 贷款数据可视化与分类 | 42/45 已执行；数据为远程 S3 |

详细索引与已知缺口见 [`notebooks/README.md`](notebooks/README.md)。

## 小组项目

10 个算法专题位于 `projects/`，以 PPT/DOC、论文和部分 MATLAB/C++ 代码为主。主报告以原始 PPT/DOC 保存；如需 PDF，可用 Office 导出为 `report.pdf`。索引见 [`projects/README.md`](projects/README.md)。

## 数据

- 线性回归与逻辑回归数据已随 notebook 放在各自 `data/` 目录。
- KNN 手写数字数据缺失，格式与补齐方式见 [`notebooks/02_knn/data/README.md`](notebooks/02_knn/data/README.md)。
- 期末作业的 `loan_train.csv` / `loan_test.csv` 需要自行放入 `notebooks/05_final_assignment/`。
- 教材 PDF 位于 `references/`，已在 `.gitignore` 中排除，公开仓库不包含这些文件。

## 课程笔记

[`docs/01-机器学习基础/`](docs/01-机器学习基础/) 收录 10 篇 Markdown 笔记、8 讲 HTML 讲义与 8 份配套 PDF：认识机器学习、算法分类、数据集构建、模型训练、模型评估、模型调优、环境搭建、常用术语、正则化、梯度下降。总索引见 [`docs/README.md`](docs/README.md)，章索引见 [`docs/01-机器学习基础/index.md`](docs/01-机器学习基础/index.md)。

[`docs/03-external/`](docs/03-external/) 收录公开网页的结构化阅读笔记：李沐《实用机器学习》、CSDN 监督学习/线性回归/代价函数、学习率与逻辑回归，以及 16 篇同系列文章索引。

## 第三方内容

- `third_party/ibm_ml0101en/`：6 个 IBM Cognitive Class 实验 notebook，使用旧版 scikit-learn API 与远程 S3 数据，作为历史存档。
- `third_party/libsvm-3.12/`：LIBSVM 3.12 源码与文档，保留原始 COPYRIGHT。
- `references/*.pdf`、`projects/*` 中的教材/论文/课件版权归原权利人，仅用于学习。

完整说明见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。

## 质量检查

```bash
python scripts/check_project.py
make check-docs          # 校验 docs 结构、语义与本地引用
# 首次使用 pre-commit 时
pre-commit install
pre-commit run --all-files
```

当前基线为 **ERROR 3（基线内 3，基线外 0）/ WARN 41**。3 个基线 ERROR 都是尚未补齐的数据引用（KNN 手写数字 CSV、期末作业两个贷款 CSV）；WARN 主要为跨讲重复图片、notebook 执行不完整与 kernel 不一致，不阻塞提交。严格模式可用 `python scripts/check_project.py --no-baseline`。如需 CI，可在工作流中依次运行 `python scripts/check_project.py` 与 `python scripts/verify_docs.py`。

## 约定

- 目录与新增文件名使用 ASCII `snake_case`；中文标题放在 README 或 notebook 的 H1。
- `docs/` 按 `NN-章节/` 组织，章内固定 `notes/`、`lectures/`、`handouts/`、`assets/`；讲义与 PDF 共用 `L01`–`L08` 讲次编号。
- notebook 以自身目录为工作目录，数据放在同目录 `data/`，图片放在 `assets/`。
- 不在 notebook 中执行 `pip install`；依赖写入 `pyproject.toml`。
- 提交前运行 `ruff check`，并确认 notebook 路径与输出一致。
- 不提交账号、密码、token、私钥或版权 PDF。

## 许可

自有代码与笔记采用 MIT 许可，见 [`LICENSE`](LICENSE)。第三方内容不适用该许可，详见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。
# ML-stat-methods
# ML-stat-methods
