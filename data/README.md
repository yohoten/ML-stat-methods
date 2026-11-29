# 数据字典

`data/` 保存 notebook 与笔记的原始输入，**只读**；中间产物写入 `data/output/`（已在 `.gitignore` 忽略）。

## 路径约定

| 使用方 | 引用写法 |
| --- | --- |
| `notebooks/*.ipynb` | `../data/<文件名>` |
| `docs/01-机器学习基础/*.md` | `../../data/images/<文件名>.png` |
| 脚本 `scripts/*.py` | `mlstat.paths.DATA_DIR / "<文件名>"` |

内核工作目录必须是对应文件所在目录（JupyterLab / VS Code 默认），否则相对路径不成立。禁止盘符路径（检查器 R007）。

## 文件清单

| 文件 | 规模 | 使用者 | 来源 | 状态 |
| --- | --- | --- | --- | --- |
| `examination_admitted_data.csv` | 3.8 KB | `05.逻辑回归` | 课程数据 | 已入库 |
| `housing_price.csv` | 0.7 KB | `03.多元线性回归` | 课程数据 | 已入库 |
| `population_benefit_data.csv` | 1.4 KB | `02.线性回归-Linear Regression` | 课程数据 | 已入库 |
| `loan_train.csv` | — | `06.贷款违约预测` | IBM ML0101EN（远程 S3） | **缺失**，需本地补入 |
| `loan_test.csv` | — | `06.贷款违约预测` | IBM ML0101EN（远程 S3） | **缺失**，需本地补入 |
| `handwritten_digits.csv` | 260.8 KB | `04.K近邻算法` | 课程数据 | 已入库，64 列像素 + `label` |
| `FuelConsumptionCo2.csv` | 70.9 KB | `02.线性回归-Linear Regression`（对应 IBM 简单线性回归实验的远程 S3 数据） | IBM ML0101EN，原始数据来自加拿大政府开放数据 | 已入库，1067 行 × 13 列 |
| `movielens_100k.csv` | 956.2 KB | `14.协同过滤` | GroupLens MovieLens 100k（`u.data`，1998） | 已入库，10 万条评分，无表头 |
| `movielens_100k_movies.csv` | 67.2 KB | `14.协同过滤` | GroupLens MovieLens 100k（`u.item`） | 已入库，1682 部，`movieId/title/year/genres` |
| `Cust_Segmentation.csv` | 32.6 KB | `15.聚类` | IBM ML0101EN（远程 S3） | 已入库，850 行 × 10 列 |
| `weather-stations20140101-20141231.csv` | 126.8 KB | `15.聚类` | IBM ML0101EN（远程 S3） | 已入库，1341 行 × 25 列 |
| `basketball.csv` | 3.5 KB | `15.聚类` | 《数学建模算法与应用》配套数据 | 已入库，256 行 × 3 列，无表头 |
| `demo.png` | 0.1 KB | `04.K近邻算法` | 课程数据 | 单张预测示例（可选输入） |
| `images/` | 19 个 PNG | `00`、`01`、`04`、`05` 与 docs 笔记 | 截图 / 课件 | 命名 `<主题>_figNN.png` |
| `output/` | — | notebook 中间产物 | 运行时生成 | 不提交，仅保留 `.gitkeep` |

## 缺失数据补齐方式

- **贷款数据**：从 IBM Cognitive Class `ML0101ENv3` 课程页下载 `loan_train.csv`、`loan_test.csv`，放入本目录；notebook 内已改为 `../data/loan_*.csv`，不再使用 `!wget`。
- **手写数字**：8×8 像素灰度矩阵，最后一列为标签（0—9），列名 `pixel_0`—`pixel_63`、`label`；补齐后 04 号 notebook 的 `read_csv` 即可直接运行。

## 约定

1. 不修改原始文件；清洗后的数据另存为加 `_clean` 后缀的副本，集中放在单独的子目录。
2. 新增数据须公开、可再分发、单文件 < 5 MB；超过 5 MB 走 Git LFS 或提供下载脚本 + 校验和。
3. 新增文件同步更新本表，并注明使用者与来源许可。
4. 同一份数据只保留一处，不在 `notebooks/` 下再建 `data/` 副本（检查器 R014 会对重复文件告警）。
