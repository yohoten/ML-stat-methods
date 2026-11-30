# 数据字典

`data/` 保存 notebook 的原始输入，**只读**；中间产物写入 `data/output/`（已在 `.gitignore` 忽略）。

## 路径约定

| 使用方 | 引用写法 |
| --- | --- |
| `notebooks/*.ipynb` | `../data/<文件名>` |
| 脚本 `scripts/*.py` | `mlstat.paths.DATA_DIR / "<文件名>"` |

内核工作目录必须是对应文件所在目录（JupyterLab / VS Code 默认），否则相对路径不成立。禁止盘符路径（检查器 R007）。

## 文件清单

| 文件 | 规模 | 使用者 | 说明 |
| --- | --- | --- | --- |
| `FuelConsumptionCo2.csv` | 70.9 KB | `01.线性回归` | 车辆油耗与 CO₂ 排放 |
| `housing_price.csv` | 0.7 KB | `01.线性回归` | 单变量房价示例 |
| `population_benefit_data.csv` | 1.4 KB | `01.线性回归` | 人口与收益 |
| `USA_Housing.csv` | 397.0 KB | `01.线性回归` | 多变量房价回归 |
| `gauss.csv` | 3.1 KB | `02.K近邻算法` | 高斯分布二维样本 |
| `mnist_x` | 1.5 MB | `02.K近邻算法` | 手写数字特征矩阵（无扩展名） |
| `mnist_y` | 2.0 KB | `02.K近邻算法` | 手写数字标签（无扩展名） |
| `demo.png` | 0.1 KB | `02.K近邻算法` | 单张预测示例（可选输入） |
| `examination_admitted_data.csv` | 3.8 KB | `04.逻辑斯谛回归` | 考试录取二分类 |
| `lr_dataset.csv` | 16.6 KB | `04.逻辑斯谛回归` | 逻辑回归练习集 |
| `Cust_Segmentation.csv` | 32.6 KB | `05.聚类` | 客户分群 |
| `basketball.csv` | 3.5 KB | `05.聚类` | 球员数据聚类 |
| `weather-stations20140101-20141231.csv` | 126.8 KB | `05.聚类` | 气象站数据（DBSCAN） |
| `xor_dataset.csv` | 16.6 KB | `07.神经网络与多层感知机` | 异或样本 |
| `fm_dataset.csv` | 180.7 KB | `08.双线性模型` | 因子分解机输入 |
| `movielens_100k.csv` | 956.2 KB | `08.双线性模型` | MovieLens 100K 评分 |
| `movielens_100k_movies.csv` | 67.2 KB | — | 电影元数据（当前未被引用） |
| `movies.csv` | 1.7 MB | — | 电影表（当前未被引用） |
| `handwritten_digits.csv` | 260.8 KB | — | 8×8 手写数字（当前未被引用） |
| `cell_samples.csv` | — | `06.支持向量机分类` | **缺失**，需补入 |
| `output/` | — | notebook 中间产物 | 不提交，仅保留 `.gitkeep` |

## 缺失数据

`06.支持向量机分类-SVM.ipynb` 读取 `cell_samples.csv`（细胞样本，含 `Class` 标签列）。补齐后该篇即可完整运行；在补入之前，相关单元会因文件缺失中断。

## 未引用文件

`movielens_100k_movies.csv`、`movies.csv`、`handwritten_digits.csv` 目前没有被任何 notebook 读取，属于历史遗留；确认不再使用后可删除，以减小仓库体积。

## 约定

1. 不修改原始文件；清洗后的数据另存为加 `_clean` 后缀的副本，集中放在单独的子目录。
2. 新增数据须公开、可再分发、单文件 < 5 MB；超过 5 MB 走 Git LFS 或提供下载脚本 + 校验和。
3. 新增文件同步更新本表，并注明使用者与来源许可。
4. 同一份数据只保留一处，不在 `notebooks/` 下再建 `data/` 副本（检查器 R014 会对重复文件告警）。