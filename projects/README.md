# 小组项目索引

10 个课程小组的算法专题，按 `NN_主题` 命名。原始 PPT/DOC、论文与代码保持组内结构，未做深度拆分；主报告以原始格式保存，如需 PDF 可用 Office 自行导出。

| 编号 | 主题 | 主要交付物 | 代码/数据入口 |
| --- | --- | --- | --- |
| 01 | 决策树 | `决策树 .ppt`、`ID3_C4.5概述.ppt`、`ID3算法_C4.5算法的例子.doc`、剪枝论文 | 无代码 |
| 02 | k-means | `人工智能K-means讲稿.doc`、`demo/`（MATLAB + HTML 导出） | `demo/demo.m` |
| 03 | SVM | `第三组SVM.ppt`、`二班SVM.ppt`、实验截图 | LIBSVM 移至 `third_party/libsvm-3.12/` |
| 04 | Apriori | `Apriori算法讲解.pptx`、`Apriori算法.doc`、关联规则论文/教材 | 原 exe 演示已归档，无源码 |
| 05 | EM | `EM最大期望值算法.pptx`、`EM截图.docx`、算法 PDF | 原 `EM.exe` 已归档 |
| 06 | PageRank | `PageRank_终稿1.ppt`、`pr/` MATLAB 实现与 `.mat` 数据 | `pr/main.m`、`pr/pagerank.m` |
| 07 | AdaBoost | `adaboost.ppt`、`Hongbo.ppt`、简介/论文、`Adaboost.txt` | 以讲义与伪代码为主 |
| 08 | KNN | `KNN算法2010.ppt`、`KNN算法.ppt`、参考文献翻译、Java 实现 PDF | 无独立源码 |
| 09 | 朴素贝叶斯 | `第九组 朴素贝叶斯算法.pptx`、MATLAB 实现、8 篇论文 | `MATLAB实现Native Bayes分类算法.../my_bayes.m` |
| 10 | CART / 随机森林 | `CART-2班.ppt`、随机森林论文 | 无代码 |

## 统一建议

每个项目建议补齐以下内容（当前 README 已给出占位）：

- 小组成员与分工
- 任务描述与数据来源
- 方法/算法说明
- 可运行入口与依赖
- 结果、结论与局限
- 参考论文与许可

## 已归档内容

以下与算法演示无关或无法维护的二进制已移出仓库，保存在项目外备份：

- `02_kmeans/KMeans/`：完整的 Prezi 导出应用（含 `prezi.app`、`prezi.exe`、多语言资源）。
- `04_apriori/Apriori Demo/`：仅含 `Apriori.exe` / `vshost.exe`，无源码。
- `05_em/EM.exe`：仅 Windows 可执行文件。
