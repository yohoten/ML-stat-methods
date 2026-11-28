# 机器学习与统计方法

> 课程资料与小组项目仓库：13 篇 notebook（00—12）、10 个算法专题项目、21 篇课程笔记与 8 讲讲义，以及第三方实验与教材索引。

## 目录结构

```text
.
├─ notebooks/                  # 13 篇 notebook 平铺（00—12）+ 规范与索引
│  ├─ 00.机器学习课程笔记.ipynb
│  ├─ 01.机器学习概述.ipynb … 06.贷款违约预测.ipynb     # 自有课程
│  ├─ 07.IBM简单线性回归.ipynb … 12.IBM协同过滤推荐.ipynb # 第三方存档
│  ├─ STYLE.md                 # 命名与单元格规范
│  ├─ README.md                # notebook 索引
│  └─ model/                   # 生成物（*.pth 已忽略）
├─ data/                       # 共享数据与图片，notebook 统一读 ../data/
│  ├─ images/                  # 19 张配图
│  ├─ output/                  # 中间产物（不提交）
│  └─ *.csv                    # 4 份课程数据 + 手写数字
├─ docs/
│  ├─ 01-机器学习基础/         # 21 篇笔记 + 8 讲 HTML 讲义 + 25 份 PDF
│  └─ 02-深度学习入门/         # 外部阅读笔记（CSDN / 李沐）
├─ projects/                   # 10 个小组算法专题
├─ third_party/
│  └─ libsvm-3.12/             # LIBSVM 源码
├─ references/                 # 教材 PDF（仅本地，不提交）
├─ misc/                       # 与主线无关的零散脚本
├─ src/mlstat/                 # 路径与工具函数
├─ scripts/                    # 检查器、索引生成器、迁移脚本、examples/
├─ index.html                  # 由 build_index.py 生成的导航页（notebook 预览、全文检索、PDF 阅读）
├─ Makefile
├─ pyproject.toml
├─ .check_baseline.json        # 已知问题基线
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

只跑课程 notebook 时，安装 `numpy pandas matplotlib scikit-learn scipy seaborn joblib` 即可；`.[ml]` 额外包含 xgboost / lightgbm，当前 notebook 未强制使用。

## Notebook 索引

| 序号 | 主题 | 数据 |
| --- | --- | --- |
| 00 | 课程全程笔记 | — |
| 01 | 人工智能、机器学习、深度学习概念 | — |
| 02 | 单变量线性回归 | `data/population_benefit_data.csv` |
| 03 | 多变量线性回归 | `data/housing_price.csv` |
| 04 | KNN 分类/回归、手写数字 | `data/handwritten_digits.csv` |
| 05 | 逻辑回归 | `data/examination_admitted_data.csv` |
| 06 | 贷款违约预测（期末作业） | `data/loan_train.csv`、`data/loan_test.csv`（待补） |
| 07 | IBM：简单线性回归（CO₂ 排放） | 远程 S3 |
| 08 | IBM：SVM 乳腺癌分类 | 远程 S3 |
| 09 | IBM：K-Means 客户分群 | 远程 S3 |
| 10 | IBM：DBSCAN 天气聚类 | 远程 S3 |
| 11 | IBM：基于内容的电影推荐 | 远程 S3 |
| 12 | IBM：协同过滤电影推荐 | 远程 S3 |

00—06 为自有课程，07—12 为 IBM Cognitive Class 实验存档（`IBM` 前缀标识来源）。完整索引、生成物说明与新增流程见 [`notebooks/README.md`](notebooks/README.md)；命名规范见 [`notebooks/STYLE.md`](notebooks/STYLE.md)。

## 课程笔记

[`docs/01-机器学习基础/`](docs/01-机器学习基础/) 目录平铺，用文件名前缀区分类型：

- `NN_标题.md`：21 篇 Markdown 笔记，编号 01—21，总索引见 [`README.md`](docs/01-机器学习基础/README.md)。
- `NN-标题.html`：8 讲 HTML 讲义（含 KaTeX 公式与离线资源）。
- `NN-标题.pdf`：25 份配套 PDF 与延伸阅读；前 8 份与讲义同号对应。
- `assets/`：样式、图片与 EMF 源文件，供讲义引用。

## 小组项目

10 个算法专题位于 [`projects/`](projects/)，以 PPT/DOC、论文与部分 MATLAB/C++ 代码为主，索引见 [`projects/README.md`](projects/README.md)。

## 数据

- 4 份课程 CSV 与手写数字集已入库，notebook 统一通过 `../data/<文件名>` 读取。
- 06 号 notebook 需要的 `loan_train.csv`、`loan_test.csv` 尚未入库，补齐方式见 [`data/README.md`](data/README.md)。
- 配图集中在 [`data/images/`](data/images/)，命名规则 `<主题>_figNN.png`。
- 教材 PDF 放在 [`references/`](references/)，已在 `.gitignore` 中排除，公开仓库不含这些文件。

## 第三方内容

- 6 篇 IBM Cognitive Class 实验 notebook 位于 [`notebooks/`](notebooks/)，编号 07—12，原名与现文件名的对应关系见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。
- [`third_party/libsvm-3.12/`](third_party/libsvm-3.12/)：LIBSVM 3.12 源码与文档，保留原始 COPYRIGHT。

版权与许可说明见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。

## 质量检查

```bash
python scripts/check_project.py              # 仓库规范检查（仅需标准库）
python scripts/check_project.py --strict     # 连 WARN 一起拦，供 CI 使用
python scripts/check_project.py --update-baseline   # 重建已知问题基线
python scripts/build_index.py                # 重新生成 index.html
make check-docs                              # 校验 docs 结构与引用
pre-commit install && pre-commit run --all-files
```

当前结果：**ERROR 2（基线内 2，基线外 0）/ WARN 19 / INFO 8**，检查通过。2 条基线项都是 06 号 notebook 缺失的贷款 CSV；WARN 主要来自 IBM 实验的旧内核、nbformat 版本与内嵌图片。18 条规则覆盖命名、数据引用、路径合法性、notebook 卫生与文档链接。

## 约定

- 文件与目录名用 ASCII `snake_case`；中文标题放在 README 或 notebook 的 H1。
- `docs/` 按 `NN-章节/` 组织，章内平铺；笔记用 `NN_`，讲义与 PDF 用 `NN-`。
- notebook 平铺在 `notebooks/`，数据读 `../data/`，图片读 `../data/images/`。
- 不在 notebook 中执行 `pip install`；依赖写入 `pyproject.toml`。
- 提交前运行 `ruff check` 与 `python scripts/check_project.py`。
- 不提交账号、密码、token、私钥或版权 PDF。

## 许可

自有代码与笔记采用 MIT 许可，见 [`LICENSE`](LICENSE)。第三方内容不适用该许可，详见 [`THIRD-PARTY.md`](THIRD-PARTY.md)。
