# KNN算法（K-近邻算法）

# K-近邻算法思想

K-近邻算法（K Nearest Neighbor），如果一个样本在特征空间中的$k$个最相似*（相似度取决于距离，在scikit-learn库中默认采取**欧氏距离**的计算方法）*的样本中的大多数属于某一个类别，则该样本也属于这个类别。例如，训练集的样本量为$10$，测试时分别计算输入样本与$10$条样本的距离，当$k=5$时，取$10$条样本中与输入样本距离最近的$5$条样本取众数。

## 样本相似性

样本都是属于一个任务**数据集**的。样本距离**越近则越相似**。

## K值选择

### K值过小

用较小邻域中的训练实例进行预测。

- 容易受到**异常点**的影响（取到脏的特征）
- K值的減小就意味着**会对有限样本的诸多特征过度分析**，使整体模型变得复杂，容易发生**过拟合**

### K值过大

用较大邻域中的训练实例进行预测。

- 受到**样本均衡**的问题
- 且K值的增大就意味着**对目标的定位不再精准**，整体的模型变得简单，容易发生**欠拟合**

e.g. K=N（N为训练样本个数）：无论输入实例是什么，只会按训练集中最多的类别进行预测，受到样本均衡的影响

### 如何对K超参数进行调优

*超参数：需要用户手动输入的参数，例如*$k$

交叉验证、网格搜索

## 分类流程

1. 计算未知样本到每一个训练样本的距离
2. 将训练样本根据距离大小升序排列
3. 取出距离最近的K个训练样本
4. 进行**多数表决**，统计K个样本中哪个类别的样本个数最多
5. 将未知的样本归属到**出现次数最多的类别**

## 回归流程

1. 计算未知样本到每一个训练样本的距离
2. 将训练样本根据距离大小升序排列
3. 取出距离最近的K个训练样本
4. 把这个K个样本的目标值**计算其平均值**
5. 作为将未知的样本预测的值

## K-近邻算法分类代码实现

投票。*K个邻居标签的众数*。

KNN分类API的调用：`sklearn.neighbors.KNeighborsClassifier(n_neighbors=5)` 

- `sklearn`：官方名称scikit-learn的简写，用在导入scikit-learn库时，减少输入量。但安装时命令中依然要使用`scikit-learn`。
- `neighbors`：scikit-learn库中的一个模块（module），封装了基于邻居的算法（KNN分类、KNN回归、近邻搜索等）
- `KNeighborsClassifier`：neighbors模块定义的一个**类**，KNN分类器
- `n_neighbors`：int，可选（默认= 5），`k_neighbors`查询默认使用的邻居数

```python
from sklearn.neighbors import KNeighborsClassifier
def dm01_knnapi_分类():
	estimator =  KNeighborsClassifier(n_neighbors=1)
	X = [[0], [1], [2], [3]]
	y = [0, 0, 1, 1]
	estimator.fit(X, y)
	myret = estimator.predict([[4]])
	print('myret-->', myret)
```

完整项目：

```python
# 1. 导包
from sklearn.neighbors import KNeighborsClassifier  # 分类

# 2. 准备数据集（测试集 和 训练集）
x_train = [[0], [1], [2], [3]]      # 训练集的特征数据，因为样本可以有多个特征（一行），所以是一个二维数组
y_train = [0, 0, 1, 1]              # 训练集的标签数据，因为标签是离散的（一列），所以是一个一维数组
x_test = [[5]]                      # 测试集的特征数据

# 3. 创建（KNN分类模型）模型对象
# estimator: 估计器/评估器，模型对象，也可以用变量名model做接收.
estimator = KNeighborsClassifier(n_neighbors=3)

# 4. 模型训练
# 传入：训练集的特征数据，训练集的标签数据
estimator.fit(x_train, y_train)

# 5. 模型预测
# 传入：测试集的特征数据，获取到：预测结果（测试集的标签，y_test）
y_pre = estimator.predict(x_test)

# 6. 打印预测结果
print(f'预测值为: {y_pre}')
```

[01_KNN算法_分类思路.py](../../scripts/examples/01_KNN算法_分类思路.py)

## K-近邻算法回归代码实现

均值。*K个邻居标签的平均数*。

KNN回归API的调用：`sklearn.neighbors.KNeighborsRegressor(n_neighbors=5)` 

```python
from sklearn.neighbors import KNeighborsRegressor
def dm02_knnapi_回归():
    estimator =  KNeighborsRegressor(n_neighbors=2)
    X = [[0, 0, 1],
         [1, 1, 0],
         [3, 10, 10],
         [4, 11, 12]]
    y = [0.1, 0.2, 0.3, 0.4]
    estimator.fit(X, y)
    myret = estimator.predict([[3, 11, 10]])
    print('myret-->', myret)
```

完整项目：

```python
# 1. 导包
from sklearn.neighbors import KNeighborsRegressor       # KNN算法的回归模型

# 2. 准备数据集（测试集 和 训练集）
# 开根号:     14.53      14.28       1           2.24
# 平方和:      211        204        1            5
# 差值:     (3,11,9)   (2,10,10)  (0,1,0)      (1,0,2)
x_train = [[0, 0, 1], [1, 1, 0], [3, 10, 10], [4, 11, 12]]      # 训练集的特征数据，因为样本可以有多个特征，所以是一个二维数组
y_train = [0.1, 0.2, 0.3, 0.4]                                  # 训练集的标签数据，因为标签是连续的，所以是一个一维数组
x_test = [[3, 11, 10]]                                          # 测试集的特征数据

# 3. 创建（KNN回归模型）模型对象
estimator = KNeighborsRegressor(n_neighbors=2)

# 4. 模型训练
estimator.fit(x_train, y_train)

# 5. 模型预测
y_pre = estimator.predict(x_test)

# 6. 打印预测结果
print(f'预测值为: {y_pre}')
```

[02_KNN算法_回归思路.py](../../scripts/examples/02_KNN算法_回归思路.py)

# 距离度量

## 欧几里得距离（Euclidean Distance）

直观的距离度量方法，两个点在空间中的距离一般都是指欧氏距离，数学符号为$d_{2}$。

对应维度差值平方和，开平方根。

- 二维平面上点$a(x_1,y_1)$与$b(x_2,y_2)$间的欧氏距离（勾股定理）：

$$
d_{2}(a,b)=\sqrt{(x_1 - x_2)^2 + (y_1 - y_2)^2}

$$

![image.png](../../data/images/knn_fig01.png)

- 三维空间点$a(x_1,y_1,z_1)$与$b(x_2,y_2,z_2)$间的欧氏距离：

$$
d_{2} (a,b)= \sqrt{(x_1 - x_2)^2 + (y_1 - y_2)^2 + (z_1 - z_2)^2}
$$

- $n$维空间点$a(x_{11},x_{12},\dots,x_{1n})$与$b(x_{21},x_{22},\dots,x_{2n})$间的欧氏距离（两个$n$维向量）：

$$
d_{2} (a,b)= \sqrt{\sum_{k=1}^{n} (x_{1k} - x_{2k})^2}
$$

## 曼哈顿距离（Manhattan Distance）

也称为“城市街区距离”（City Block distance），曼哈顿城市特点：横平竖直。数学符号为$d_{1}$。

![image.png](../../data/images/knn_fig02.png)

对应维度差值的绝对值之和。

二维平面两点$a(x_1,y_1)$与$b(x_2,y_2)$间的曼哈顿距离：

$$
d_{1}(a,b)=| x_1 - x_2| + |y_1 - y_2|
$$

$n$维空间点$a(x_{11},x_{12},\dots,x_{1n})$与$b(x_{21},x_{22},\dots,x_{2n})$的曼哈顿距离：

$$
d_{1}(a,b)=\sum_{k=1}^{n} |x_{1k} - x_{2k}|
$$

## 切比雪夫距离（Chebyshev Distance）

国际象棋中，国王可以直行、横行、斜行，所以国王走一步可以移动到相邻8个方格中的任意一个。
国王从格子$(x_{1},y_{1})$走到格子$(x_{2},y_{2})$最少需要的步数/距离就叫切比雪夫距离，数学符号为$d_{\infty}$。

![image.png](../../data/images/knn_fig03.png)

二维平面两点$a(x_1,y_1)$与$b(x_2,y_2)$间的切比雪夫距离：

$$
d_{\infty} (a,b)= \max\bigl(|x_1 - x_2|,\,|y_1 - y_2|\bigr)
$$

$n$维空间点$a(x_{11},x_{12},\dots,x_{1n})$与$b(x_{21},x_{22},\dots,x_{2n})$的切比雪夫距离：

$$
\displaystyle d_\infty (a,b)= \max_{k=1}^{n}|x_{1k}-x_{2k}|
$$

## 闵可夫斯基距离（Minkowski Distance）

闵氏距离不是一种新的距离的度量方式，是对多个距离度量公式的概括性的表述。

两个$n$维变量$a(x_{11} ,x_{12},\dots, x_{1n})$与$b(x_{21}, x_{22},\dots,x_{2n})$间的闵可夫斯基距离定义为：

$$
d_{p}=\sqrt[p]{\sum_{k=1}^{n}\left|x_{1k}-x_{2k}\right|^p}
$$

其中$p$是一个变参数：

- 当$p=1$时，就是曼哈顿距离；
- 当$p=2$时，就是欧氏距离；
- 当 $p\rightarrow\infty$时，就是切比雪夫距离。
    
    [证明：p→∞时，闵氏距离就是切比雪夫距离。](16_闵可夫斯基距离与切比雪夫距离.md)
    

根据**$p$的不同**，闵氏距离可表示**某一类种的距离**。

# 特征预处理

## 为什么做归一化和标准化？

特征的**单位或者大小相差较大，或者某特征的方差相比其他的特征要大出几个数量级**，**容易影响（支配）目标结果**，使得一些模型（算法）无法学习到其它的特征，模型评估较低。

## 数据归一化

### 定义

通过对原始数据进行变换把数据映射到$[mi,mx]$（最小值和最大值，默认为$[0,1]$）之间。

$$
⁍
$$

$$
X''=X'\cdot (mx-mi)+mi
$$

$X''$用于重新定位最值区间。

### 弊端

很容易受到有偏差的最值的影响，因此只适用于小数据集的操作。

如果**出现异常点，影响了最大值和最小值**，那么结果显然会发生改变。

### 数据归一化API

- 调用API：`sklearn.preprocessing.MinMaxScaler (feature_range=(0,1)...)`
    - `preprocessing`：scikit-learn库中的预处理模块
    - `MinMaxScaler` ：最小-最大缩放器
    - `feature_range`：缩放区间，也就是$mx-mi$
- 训练模型并转换：`fit_transform(X)`
    - 第一次处理时，使用该函数训练一个模型，适用于训练集
- 转换：`transform(X)`
    - 后续使用相同归一化对象，不需要拟合就是用该函数，适用于测试集

```python
import numpy as np
from sklearn.preprocessing import MinMaxScaler
def dm01_MinMaxScaler(): # 1. 准备数据
    data = [[90, 2, 10, 40],
            [60, 4, 15, 45],
            [75, 3, 13, 46]]

    # 2. 初始化归一化对象
    transformer = MinMaxScaler()

    # 3. 对原始特征进行变换
    data = transformer.fit_transform(data)

    # 4. 打印归一化后的结果
    print(data)
```

完整项目：

```python
# 导包
from sklearn.preprocessing import MinMaxScaler, StandardScaler  # 归一化对象

# 1. 准备数据集（归一化之前的原数据）
x_train = [[90, 2, 10, 40], [60, 4, 15, 45], [75, 3, 13, 46]]

# 2. 创建归一化对象
# 参数feature_range表示生成范围，默认为：0,1，如果就是这个区间，则参数可以省略不写
transfer = MinMaxScaler()
# transfer = MinMaxScaler(feature_range=(3, 5))

# 3. 对原数据集进行归一化操作
x_train_new = transfer.fit_transform(x_train)

# 4. 打印处理后的数据
print('归一化后的数据集为: \n')
print(x_train_new)
```

[01_特征预处理_归一化操作.py](../../scripts/examples/01_特征预处理_归一化操作.py)

## 数据标准化

### 定义

通过对原始数据进行标准化，转换为**均值为0、标准差为1**的标准正态分布的数据。

$$
X' = \frac{x - \text{mean}}{\sigma}=\frac{当前值-该列平均值}{该列标准差}
$$

- $\text{mean}$为特征的平均值
- $\sigma$为特征的标准差

### 正态分布

正态分布是一种概率分布，也叫高斯分布、钟形分布。

- 正态分布记作$N(\mu,\sigma)$，$\mu$决定了其位置，其标准差$\sigma$决定了分布的幅度。
- 当$\mu = 0, \sigma = 1$时的正态分布是**标准正态分布**。

![正态分布的$3\sigma$法则（68-95-99.7 法则）](../../data/images/knn_fig04.png)

正态分布的$3\sigma$法则（68-95-99.7 法则）

### 方差和标准差

**方差$\sigma^2$**是在概率论和统计方差衡量一组数据时离散程度的度量。其中$M$为均值 ，$n$为数据总数：

$$
\sigma^2 = \frac{(x_1 - M)^2 + (x_2 - M)^2 + (x_3 - M)^2 + \dots + (x_n - M)^2}{n}
$$

**标准差**$\sigma$是方差开根号。

$$
\sigma = \sqrt{\frac{1}{N} \sum_{i=1}^{N} (x_i - \mu)^2}
$$

### 应用场景

避免了最值极端情况的影响，更加精确；但是数据量小的时候容易发生偏差，因此适用于大数据集的处理。

如果出现异常点，由于具有一定数据量，少量的异常点对于**平均值的影响并不大**

### 数据标准化API

- 调用API：`sklearn.preprocessing.StandardScaler()`
    - `StandardScaler`：标准缩放器
- 训练模型并转换：`fit_transform(X)`
    - 第一次处理时，使用该函数训练一个模型，适用于训练集
- 转换：`transform(X)`
    - 后续使用相同标准化对象，不需要拟合就是用该函数，适用于测试集
- 数据集的统计量
    - 数据集的均值：`数据集.mean_`
    - 数据集的方差：`数据集.var_`
    - 数据集的标准差：`数据集.scale_`
    - 在变量末尾的下划线是为与自定义的变量名区分，说明这是程序自带变量

```python
from sklearn.preprocessing import StandardScaler
def dm03_StandardScaler():      # 对特征值进行标准化
	    # 1. 准备数据
    data = [[90, 2, 10, 40],
            [60, 4, 15, 45],
            [75, 3, 13, 46]]

    # 2. 初始化标准化对象
    transformer = StandardScaler()

    # 3. 对原始特征进行变换
    data = transformer.fit_transform(data)

    # 4. 打印归一化后的结果
    print(data)
    # 5 打印每1列数据的均值和标准差
		print('transfer.mean_-->', transfer.mean_)
		print('transfer.var_-->', transfer.var_)
```

完整项目：

```python
# 导包
from sklearn.preprocessing import StandardScaler  # 标准化对象

# 1. 准备数据集(标准化之前的原数据)
x_train = [[90, 2, 10, 40], [60, 4, 15, 45], [75, 3, 13, 46]]

# 2. 创建标准化对象
transfer = StandardScaler()

# 3. 对原数据集进行标准化操作
x_train_new = transfer.fit_transform(x_train)

# 4. 打印处理后的数据
print('标准化后的数据集为: \n')
print(x_train_new)

# 5. 打印数据集的均值和方差
print(f'数据集的均值为: {transfer.mean_}')
print(f'数据集的方差为: {transfer.var_}')
print(f'数据集的标准差为: {transfer.scale_}')
```

[02_特征预处理_标准化操作.py](../../scripts/examples/02_特征预处理_标准化操作.py)

# 实战案例1：鸢尾花分类

[利用KNN算法对鸢尾花分类](17_KNN鸢尾花案例.md)

# 超参数选择方法

## 交叉验证

是一种数据集的分割方法，将训练集划分为n份，拿一份做验证集（测试集）、其他n-1份做训练集。

也叫n折（交叉）验证，训练集被划分为几份就叫几折验证。

复验（重复实验）。

![Microsoft PowerPoint 2026-01-18 21.17.43.png](../../data/images/knn_fig05.png)

交叉验证法，是划分数据集的一种方法，目的就是为了得到**更加准确可信的模型评分**。

### 交叉验证法原理：将数据集划分为cv=4份

1. 第一次：把**第一份**数据做验证集，其他数据做训练
2. 第二次：把**第二份**数据做验证集，其他数据做训练
3. ... 以此类推，总共**训练4次，评估4次**。
4. 使用训练集+验证集多次评估模型，取平均值做交叉验证为模型得分
5. 若k=5模型得分最好，再使用**全部训练集**(训练集+验证集) 对k=5模型再训练一边，**再使用测试集***（注意是测试集而非验证集，因此这里使用的数据集是单独的）***对k=5模型做评估**

## 网格搜索

### 为什么需要网格搜索？

- 模型有很多超参数，其能力也存在很大的差异。需要**手动产生很多超参数组合**，来训练模型
- 每组超参数都采用**交叉验证评估**，最后选出最优参数组合建立模型。

### 作用

- 网格搜索是**模型调参的有力工具**，寻找最优超参数的工具。
- 只需要将**若干参数**传递给**网格搜索对象**，它自动帮我们完成不同超参数的组合、模型训练、模型评估，最终**返回一组最优的超参数**。

### **网格搜索 + 交叉验证的强力组合 (模型选择和调优)**

- 交叉验证解决**模型的数据输入问题（数据集划分）**得到更可靠的模型
- 网格搜索解决**超参数的组合**
- 两个组合再一起形成一个模型参数调优的解决方案

## 交叉验证网格搜索API

API调用：`sklearn.model_selection.GridSearchCV(estimator,param_grid=None,cv=None)`

- 对估计器的指定参数值进行详尽搜索
- `estimator`：估计器对象
- `param_grid`：估计器参数，数据类型为字典
    - e.g.`{"n_neighbors":[1,3,5]}`
- `cv`：指定几折交叉验证
- `fit`：输入训练数据
- `score`：准确率
- 结果分析：
    - `bestscore_`：在交叉验证中验证的最好结果
    - `bestestimator`：最好的参数模型*（就是超参数写什么效果最好）*
    - `cvresults`：每次交叉验证后的验证集准确率结果和训练集准确率结果

### 案例：鸢尾花分类

网格搜索+交叉验证，本质上指的是 GridsearchCV这个API，它会帮我们寻找最优超参（供参考）。

```python
from sklearn.datasets import load_iris
import matplotlib.pyplot as plt
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split, GridSearchCV
from sklearn.neighbors import KNeighborsClassifier

def dm01_鸢尾花knn分类_交叉验证网格搜索():
# 1 获取数据集
mydataset = load_iris()

# 2 数据基本处理-划分数据集
x_train, x_test, y_train ,y_test = train_test_split(mydataset.data, mydataset.target, test_size=0.2,random_state=22)

# 3 数据集预处理-数据标准化
transfer = StandardScaler()
x_train = transfer.fit_transform(x_train)
x_test = transfer.transform(x_test)
# 4 机器学习(模型训练)
estimator = KNeighborsClassifier()
print('estimator-->', estimator)

# 4-2 使用校验验证网格搜索
param_grid = {'n_neighbors':[1,3,5,7]}
# 输入一个estimator, 出来一个estimator(功能变的强大)
estimator = GridSearchCV(estimator=estimator, param_grid=param_grid, cv=5)
estimator.fit(x_train, y_train)# 4个模型 每个模型进行网格搜素找到做好的模型

# 4-3 交叉验证网格搜索结果查看
# estimator.best_score_ .best_estimator_ .best_params_ .cv_results_
print('estimator.best_score_---', estimator.best_score_)
print('estimator.best_estimator_---', estimator.best_estimator_)
print('estimator.best_params_---', estimator.best_params_)
print('estimator.cv_results_---', estimator.cv_results_)

# 4-4 保存交叉验证结果
myret = pd.DataFrame(estimator.cv_results_)myret.to_csv(path_or_buf='./mygridsearchcv.csv')
# 5 模型评估
myscore = estimator.score(x_test, y_test)
print('myscore-->', myscore)
```

[04_网格搜索和交叉验证.py](../../scripts/examples/04_网格搜索和交叉验证.py)

# 实战案例2：手写数字识别

## 显示图像

```python
import matplotlib.pyplot as plt
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
import joblib
from collections import Counter

def show_digit(idx):
	# 1 加载数据
	data = pd.read_csv('../../data/handwritten_digits.csv')
	if idx < 0 or idx > len(data) - 1:
		return
	# 2 打印数据基本信息
	x = data.iloc[:, 1:]
	y = data.iloc[:, 0]
	print('数据基本信息:', x.shape)
	print('类别数据比例:', Counter(y))
	
	print('当前数字的标签为:',y[idx])
	
	# 3 显示指定的图片 # data修改为ndarray 类型
	data_ = x.iloc[idx].values
	# 将数据形状修改为 28*28
	data_ = data_.reshape(8, 8)
	# 关闭坐标轴标签
	plt.axis('off')
	# 显示图像
	plt.imshow(data_,cmap='gray')	
	plt.show()
```

## 训练模型

```python
def train_model():
	# 1 加载手写数字数据集
	data = pd.read_csv('../../data/handwritten_digits.csv')
	
	# 2 数据预处理 归一化
	x = data.iloc[:, 1:] / 16
	y = data.iloc[:, 0]
	
	# 3 分割数据集
	split_data = train_test_split(x, y, test_size=0.2, stratify=y, random_state=0)
	x_train, x_test, y_train, y_test = split_data
	
	# 4 模型训练
	estimator = KNeighborsClassifier(n_neighbors=3)
	estimator.fit(x_train, y_train)
	
	# 5 模型评估
	acc = estimator.score(x_test, y_test)
	print('测试集准确率: %.2f' % acc)
	
	# 6 模型保存
	joblib.dump(estimator, 'model/knn.pth')
```

- `stratify=y`：参考y列进行抽取分割，防止训练集和测试集的标签比例严重失衡
- `joblib.dump`：保存模型
    - pth是PyTorch的模型存储格式，安全性更高
    - pkl（pickle文件）是Python（Pandas）独有的文件类型，安全性较低，但练习项目里常用

## 模型测试

```python
def test_model():
	# 1 读取图片数据
	img = plt.imread('data/demo.png')
	plt.imshow(img)
	
	# 2 加载模型
	knn = joblib.load('model/knn.pth')
	
	# 3 预测图片
	y_pred = knn.predict(img.reshape(1, -1))
	print('您绘制的数字是:', y_pred)
```

- Matplotlib库的`imread`函数读取png格式图片时，通常会自动进行归一化操作，返回`float32`类型，范围是`[0, 1]`。
- `reshape`：分辨率转换，`(1,-1)`中`1`表示转换1行，`-1`表示全部转换
- Python中，如果函数名以`test`开头（e.g. `test_model`），会默认调用pytest包进行测试，不能运行复杂函数，可能会出错
- 语法糖：**Syntactic Sugar**，指的是编程语言中添加的一种**特殊的语法格式**。这种格式对于计算机（编译器或解释器）来说，并没有提供新的功能，但对于程序员来说，它让代码变得**更简洁、更易读、更符合人类的思维习惯**。
    - e.g.列表推导式
        - 原本：
        
        ```python
        squares = []
        for x in range(10):
        	squares.append(x**2)
        ```
        
        - 语法糖：
        
        ```python
        squares = [x**2 for x in range(10)]
        ```
        

## 扩展：忽略警告

```python
import warnings
warnings.filterwarnings('ignore',module='sklearn') # 参1：忽略警告，参2：忽略的模块
```