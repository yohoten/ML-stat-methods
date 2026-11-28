# 第三方内容说明

本仓库的自有代码与笔记以 MIT 发布，见 [`LICENSE`](LICENSE)。下列内容版权归原权利人，仅用于课程学习，不适用 MIT 许可。

## IBM ML0101EN

- 位置：[`notebooks/`](notebooks/) 根目录，编号 07—12
- 内容：6 篇 IBM Cognitive Class「Machine Learning with Python」实验 notebook。为与课程编号统一，文件名已改为 `NN.IBM主题.ipynb`，原文件名对应关系如下。
- 来源：IBM Cognitive Class / Skills Network。
- 状态：历史存档。使用旧版 scikit-learn API，并从远程 S3 读取数据，不保证当前可直接运行。

| 现文件名 | 原始文件名 |
| --- | --- |
| `07.IBM简单线性回归.ipynb` | `ML0101EN-Reg-Simple-Linear-Regression-Co2-py-v1.ipynb` |
| `08.IBM支持向量机分类.ipynb` | `ML0101EN-Clas-SVM-cancer-py-v1.ipynb` |
| `09.IBM客户分群.ipynb` | `ML0101EN-Clus-K-Means-Customer-Seg-py-v1.ipynb` |
| `10.IBM密度聚类.ipynb` | `ML0101EN-Clus-DBSCN-weather-py-v1.ipynb` |
| `11.IBM内容推荐.ipynb` | `ML0101EN-RecSys-Content-Based-movies-py-v1.ipynb` |
| `12.IBM协同过滤推荐.ipynb` | `ML0101EN-RecSys-Collaborative-Filtering-movies-py-v1.ipynb` |

## LIBSVM 3.12

- 位置：[`third_party/libsvm-3.12/`](third_party/libsvm-3.12/)
- 内容：LIBSVM 3.12 的 C/C++ 源码、Java 与 MATLAB 接口、文档与示例数据。
- 作者：Chih-Chung Chang、Chih-Jen Lin（台湾大学）。
- 许可：3-clause BSD，条文见目录内 `COPYRIGHT`，以原始文件为准。
- 说明：作为支持向量机的参考实现保留，未修改源码。

## 教材与论文

- `references/` 下的教材 PDF、`projects/` 下的报告与论文，版权归原作者与出版方所有。
- 这些文件仅保存在本地用于学习，已在 `.gitignore` 中排除，公开仓库不包含其内容。
- 如需引用，请通过正规渠道获取原书或原文。

## 讲义与笔记中的引用

- `docs/01-机器学习基础/` 的讲义与 PDF 由课程资料整理而来，公式与插图版权归原课程或原作者。
- `docs/02-深度学习入门/` 收录公开网页的结构化阅读笔记，只保留提纲、定义与少量公式，原文版权归各作者，出处已在文内标注。

## 处理方式

若权利人对上述内容的收录有异议，请提出，将立即删除相应文件或目录。
