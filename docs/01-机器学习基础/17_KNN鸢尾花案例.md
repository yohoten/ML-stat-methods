# 利用KNN算法对鸢尾花分类

![image.png](../../data/images/iris_fig01.png)

![image.png](../../data/images/iris_fig02.png)

# 加载鸢尾花数据集

定义函数，加载鸢尾花数据集，并查看数据集。

```python
from sklearn.datasets import load_iris
# 加载鸢尾花数据集, 并显示属性 dataset.data .target .target_names .feature_names .DESCR
def dm01_loadiris():

  # 加载数据集
	mydataset = load_iris()
	# 查看数据集信息
	print('\n查看数据集信息-->\n', mydataset.data[:5])
	# 查看目标值
	print('mydataset.target-->\n', mydataset.target)
	# 查看目标值名字
	print('mydataset.target_names-->\n', mydataset.target_names)
	# 查看特征名
	print('mydataset.feature_names-->\n', mydataset.feature_names)
	# 查看数据集描述
	print('\nmydataset.DESCR-->\n', mydataset.DESCR)
	# 数据文件路径
	print('mydataset.filename-->\n', mydataset.filename)
```

# 数据集的可视化

定义函数，绘制数据集的散点图。

```python
import seaborn as sns
import matplotlib.pyplot as plt
import pandas as pd

# 显示鸢尾花数据
def dm02_showiris():

    # 1 载入鸢尾花数据集 并显示特征名称.feature_names
    mydataset = load_iris()
    print(mydataset.feature_names)
    
    # 2 把数据转换成dataframe格式 设置data, columns属性 目标值名称
    iris_d = pd.DataFrame(mydataset['data'], columns=mydataset.feature_names)
    iris_d['Species'] = mydataset.target
    print('\niris_d-->\n', iris_d)
    col1 = 'sepal length (cm)'
    col2 = 'petal width (cm)'
    
    # 3 sns.lmplot()显示
    sns.lmplot(x=col1, y=col2, data=iris_d, hue='Species', fit_reg=False)
    plt.xlabel(col1)
    plt.ylabel(col2)
    plt.title('iris')
    plt.show()
```

- `lmplot` ： “linear model plot”，用于绘制线性回归拟合图
    - `hue`：分组字段，这里按照“Species”分组
    - `fit_reg`：是否显示拟合线
- `plt.tight_layout()` ：自动调整子图参数，以使整个图像的边界与子图匹配
- PyCharm右侧边栏有“SciView”/“绘图”功能会显示图表

# 数据集的划分

```python
from sklearn.model_selection import train_test_split
# 数据集划分
def dm03_traintest_split():

    # 1 加载数据集
    mydataset = load_iris()
    # 2 划分数据集
    X_train, X_test, y_train, y_test =  train_test_split(mydataset.data, mydataset.target, test_size=0.3, random_state=22)
    
    print('数据总数量', len(mydataset.data))
    print('训练集中的x-特征值', len(X_train))
    print('测试集中的x-特征值', len(X_test))
    print(y_train)
```

- `train_test_split`：切分数据集
    - 参数1：特征数据
    - 参数2：标签数据
    - `test_size`：测试集的比例
    - `random_state`：随机种子
    - 返回值：长度为4的元组

# 模型训练、模型预测

```python
# 导入类库
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
def dm04_模型训练和预测():
	# 1 获取数据集
	mydataset = load_iris()
	# 2 数据基本处理
	x_train, x_test, y_train, y_test =  train_test_split(mydataset.data, mydataset.target, test_size=0.2, random_state=22)
	# 3 数据集预处理-数据标准化
	transfer = StandardScaler()
	x_train = transfer.fit_transform(x_train)
	# 让测试集的均值和方法, 转换测试集数据;
	x_test = transfer.transform(x_test)
	# 4 机器学习(模型训练)
	estimator = KNeighborsClassifier(n_neighbors=3)
	estimator.fit(x_train, y_train)
	# 5 模型评估 直接计算准确率 100个样本中模型预测对了多少
	myscore = estimator.score(x_test, y_test)
	print(‘myscore-->’, myscore)
	
	# 6 模型预测  # 需要对待预测数据,执行标准化
	print('通过模型查看分类类别-->', estimator.classes_)
	mydata =  [[5.1, 3.5, 1.4, 0.2],
	[4.6, 3.1, 1.5, 0.2]]
	mydata = transfer.transform(mydata)
	print('mydata-->', mydata)
	mypred = estimator.predict(mydata)
	print('mypred-->\n', mypred)
	mypred = estimator.predict_proba(mydata)
	print('mypred-->\n', mypred)
```

- `mydata`：自定义测试集，注意需要标准化处理
- `predict_proba`：查看上述数据集每种分类的预测概率。

# 模型评估

```python
# 1 获取数据集
mydataset = load_iris()
# 2 数据基本处理
x_train, x_test, y_train, y_test = train_test_split(mydataset.data, mydataset.target, test_size=0.2, random_state=22)
# 3 数据集预处理-数据标准化
transfer = StandardScaler()
x_train = transfer.fit_transform(x_train)
# 让测试集的均值和方法, 转换测试集数据;
x_test = transfer.transform(x_test)
# 4 机器学习(模型训练)
estimator = KNeighborsClassifier(n_neighbors=3)
estimator.fit(x_train, y_train)
# 5-1 直接使用score函数 模型评估 100个样本中模型预测对了多少
myscore = estimator.score(x_test, y_test)
print('myscore-->', myscore)
# 5-2 利用sklearn.metrics包中的 accuracy_score 方法
y_predict = estimator.predict(x_test)
myresult = accuracy_score(y_test, y_predict)
print('myresult-->', myresult)
```

- 方式1：直接评分，基于：训练集的特征和训练集的标签 / 测试集的特征和测试集的标签（`score`函数）
- 方式2：基于测试集的标签和预测结果进行评分（`accuracy_score`方法，理论上更准确但实际上通常两种方法结果一样）

# 完整项目

[03_KNN算法_鸢尾花案例.py](../../notebooks/assets/03_KNN算法_鸢尾花案例.py)

# 超参数选择