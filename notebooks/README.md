# Notebook 索引

`notebooks/` 只放课程 notebook，**全部平铺**，不再按主题建子目录。新增一篇就在根下加 `NN.主题.ipynb`，序号顺延。

命名与单元格规范见 [STYLE.md](STYLE.md)。编号 07—12 为 IBM 实验，同样遵守 `NN.主题` 规则。

## 一览

| 序号 | 文件 | 主题 | 读取的数据 |
| --- | --- | --- | --- |
| 00 | `00.机器学习课程笔记.ipynb` | 课程全程笔记，含 2 张截图 | — |
| 01 | `01.机器学习概述.ipynb` | 人工智能 / 机器学习 / 深度学习概念 | — |
| 02 | `02.简单线性回归.ipynb` | 单变量线性回归、代价函数、梯度下降 | `../data/population_benefit_data.csv` |
| 03 | `03.多元线性回归.ipynb` | 多变量线性回归、特征缩放、正规方程 | `../data/housing_price.csv` |
| 04 | `04.K近邻算法.ipynb` | KNN 分类与回归、距离度量、网格搜索、手写数字 | `../data/handwritten_digits.csv` |
| 05 | `05.逻辑回归.ipynb` | Sigmoid、决策边界、正则化 | `../data/examination_admitted_data.csv` |
| 06 | `06.贷款违约预测.ipynb` | 期末作业：贷款数据可视化与分类 | `../data/loan_train.csv`、`../data/loan_test.csv`（待补） |

## 第三方实验（编号 07—12）

6 篇 IBM Cognitive Class 实验已纳入统一编号，以 `IBM` 前缀标识来源：

| 序号 | 文件 | 主题 | 数据 |
| --- | --- | --- | --- |
| 07 | `07.IBM简单线性回归.ipynb` | 简单线性回归（CO₂ 排放） | 远程 S3 |
| 08 | `08.IBM支持向量机分类.ipynb` | SVM 乳腺癌分类 | 远程 S3 |
| 09 | `09.IBM客户分群.ipynb` | K-Means 客户分群 | 远程 S3 |
| 10 | `10.IBM密度聚类.ipynb` | DBSCAN 天气聚类 | 远程 S3 |
| 11 | `11.IBM内容推荐.ipynb` | 基于内容的电影推荐 | 远程 S3 |
| 12 | `12.IBM协同过滤推荐.ipynb` | 协同过滤电影推荐 | 远程 S3 |

这些 notebook 使用旧版 scikit-learn API，并从远程 S3 读取数据，不保证当前可直接运行；原文件名与现文件名的对应关系见 [`THIRD-PARTY.md`](../THIRD-PARTY.md)。

## 路径约定

- 数据统一放仓库根的 `data/`，notebook 内写 `../data/<文件名>`；不要在每个主题下另建 data 子目录。
- 配图放 `data/images/`，notebook 内写 `../data/images/<图名>.png`，文档里写 `../../data/images/<图名>.png`。
- 内核工作目录为 notebook 所在目录（JupyterLab / VS Code 默认），相对路径才成立；禁止盘符路径。
- 新增或改名数据文件时，同步更新 [`data/README.md`](../data/README.md)。

## 生成物

`model/knn.pth` 是 04 号 notebook 训练后保存的模型，属于生成物，已在 `.gitignore` 中按 `*.pth` 排除，不随仓库分发。删除后重跑对应单元即可再生。

需要长期保留的中间结果写到 `data/output/`，同样不提交。

## 已知缺口

06 号 notebook 依赖的两个贷款 CSV 尚未入库，代码单元会因文件缺失中断。补齐方式见 [`data/README.md`](../data/README.md)。

## 新增一篇的步骤

1. 复制最接近的一篇作为模板，改名为 `NN.主题.ipynb`（两位序号、半角句点、主题内不带分隔符）。
2. 清空输出后按顺序执行一遍，确认无报错、无 `!pip install`。
3. 数据引用改为 `../data/...`，图片引用改为 `../data/images/...`。
4. 在本页表格补一行，然后运行 `python scripts/check_project.py`，排除新增告警后再提交。
