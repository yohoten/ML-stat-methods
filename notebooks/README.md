# Notebook 索引

`notebooks/` 平铺存放课程 notebook，不按主题建子目录。新增一篇就在根下加 `NN.主题.ipynb`。

命名与单元格规范见 [STYLE.md](STYLE.md)。

## 一览

| 序号 | 文件 | 主题 | 读取的数据 |
| --- | --- | --- | --- |
| 00 | `00.机器学习数学基础.ipynb` | 第 2 章 机器学习的数学基础 | — |
| 00 | `00.机器学习的基本思想.ipynb` | 第 5 章 机器学习的基本思想 | — |
| 01 | `01.线性回归-Linear Regression.ipynb` | 线性回归：单变量、多变量与正则化 | `FuelConsumptionCo2.csv`、`housing_price.csv`、`population_benefit_data.csv`、`USA_Housing.csv` |
| 02 | `02.K近邻算法-KNN.ipynb` | 第 3 章 k 近邻：分类、回归与手写数字 | `gauss.csv`、`mnist_x`、`mnist_y`、`demo.png` |
| 04 | `04.逻辑斯谛回归-Logistic Regression.ipynb` | 第 6 章 逻辑斯谛回归 | `examination_admitted_data.csv`、`lr_dataset.csv` |
| 05 | `05.聚类-Clustering.ipynb` | 聚类：K-Means、DBSCAN 与案例 | `Cust_Segmentation.csv`、`basketball.csv`、`weather-stations20140101-20141231.csv` |
| 06 | `06.支持向量机分类-SVM.ipynb` | 支持向量机分类 | `cell_samples.csv`（**缺失**） |
| 07 | `07.神经网络与多层感知机.ipynb` | 第 8 章 神经网络与多层感知机 | `xor_dataset.csv` |
| 08 | `08.双线性模型.ipynb` | 第 7 章 双线性模型与矩阵分解 | `fm_dataset.csv`、`movielens_100k.csv` |

## 路径约定

- 数据统一放仓库根的 `data/`，notebook 内写 `../data/<文件名>`。
- 内核工作目录为 notebook 所在目录（JupyterLab / VS Code 默认），相对路径才成立；禁止盘符路径。
- 新增或改名数据文件时，同步更新 [`data/README.md`](../data/README.md)。

## 生成物

`model/` 下是训练产物（如 `knn.pth`），已在 `.gitignore` 中按 `*.pth` 排除，不随仓库分发；删除后重跑对应单元即可再生。

## 已知问题

1. **编号重号**：`00.机器学习数学基础` 与 `00.机器学习的基本思想` 同为 00，且序列中缺 03。检查器 R002 会报错，需要确认后再改文件名。
2. **缺数据**：06 号依赖的 `cell_samples.csv` 尚未入库，相关单元会中断。
3. **体积**：02 号约 7.6 MB，主要是内嵌图片，检查器提示 R012；如需减小体积可把图片外置。