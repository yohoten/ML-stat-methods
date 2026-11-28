# 项目常用任务的薄封装。Windows 未安装 make 时，直接用注释里的 python 命令。

PY ?= python

.PHONY: help check baseline strict lint fmt env index check-docs clean

help:
	@echo "check      仓库规范检查（stdlib，无需第三方包）"
	@echo "baseline   重建 .check_baseline.json（记录当前 ERROR）"
	@echo "strict     连 WARN 一起拦（CI 用）"
	@echo "lint       ruff 静态检查"
	@echo "fmt        ruff 格式化"
	@echo "env        创建 .venv 并安装依赖"
	@echo "index      重新生成 index.html"
	@echo "check-docs 校验 docs 结构与引用"
	@echo "clean      清理 notebook 检查点与缓存"

check:
	$(PY) scripts/check_project.py

baseline:
	$(PY) scripts/check_project.py --update-baseline

strict:
	$(PY) scripts/check_project.py --strict

lint:
	$(PY) -m ruff check .

fmt:
	$(PY) -m ruff format .

env:
	$(PY) -m venv .venv
	$(PY) -m pip install --upgrade pip
	$(PY) -m pip install -e ".[dev]"

index:
	$(PY) scripts/build_index.py

check-docs:
	$(PY) scripts/verify_docs.py

clean:
	$(PY) -c "import shutil,pathlib;[shutil.rmtree(p,ignore_errors=True) for p in pathlib.Path('.').rglob('.ipynb_checkpoints')]"
	$(PY) -c "import shutil;[shutil.rmtree(p,ignore_errors=True) for p in ('.ruff_cache','.pytest_cache')]"
