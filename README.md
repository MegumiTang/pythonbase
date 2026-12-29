# 数字员工管理系统

这是一个从 SQL 到 React 的全栈学习项目。当前的 FastAPI 和 React 工程提供连接检查，后续按[学习计划](Python全栈学习计划.md)逐步实现员工管理、派单、重试和验收。

想先看目标功能，可以用浏览器打开[离线操作演示](数字员工后台演示.html)。演示只使用本地规则，刷新页面会重置数据。

## 在 PyCharm 中开发

打开项目根目录 `D:\python学习`，使用现有 Conda 环境 **HZXZ**。本机的解释器是 `D:\Dev\CondaEnvs\HZXZ\python.exe`，Conda 程序是 `D:\Dev\Anaconda3\Scripts\conda.exe`。如需重新选择，在 PyCharm 的 Python 解释器设置中添加本地解释器，选择 Conda 和已有环境 HZXZ。

项目保留了旧的 uv 环境。PyCharm 如果提示使用项目内的 `.venv`，请选 HZXZ。解释器决定 PyCharm 运行 Python 代码时使用的环境，终端则可以单独激活环境。

项目提供两个 PyCharm 运行配置。`SQL 练习检查` 运行第一周的检查脚本，`FastAPI` 启动后端。两者都跟随项目解释器。使用运行配置启动后端时，无需再用终端重复启动同一服务。

## 启动开发环境

在项目根目录打开两个终端。后端使用 PowerShell 7（`pwsh`）。如果终端已显示 HZXZ 并且 `python` 路径正确，可以跳过激活命令。

在第一个终端启动 FastAPI。

```powershell
conda activate HZXZ
python -c "import sys; print(sys.executable)"
python -m uvicorn backend.main:app --reload --reload-dir backend
```

在第二个终端用 Node.js 启动 React，前端无需激活 Conda。

```powershell
npm --prefix frontend run dev
```

打开 [React 开发页](http://127.0.0.1:5173/)。页面显示“React 前端已启动”和“FastAPI 后端已连接”就表示请求已经通过 Vite 转发到后端。按 `Ctrl+C` 可在对应终端停止服务。

若连接失败，先查看 [FastAPI 健康检查](http://127.0.0.1:8000/api/health) 是否返回 `{"status":"ok"}`。返回正常时，再用浏览器的网络面板检查 [Vite 代理的同一接口](http://127.0.0.1:5173/api/health)。接口文档在 [FastAPI /docs](http://127.0.0.1:8000/docs)。

## 第一周 SQL 练习

只做 SQL 练习时，无需启动前后端服务。填写 [practice.sql](week01/practice.sql)，再修改故意留有统计错误的 [review.sql](week01/review.sql)。两个检查脚本都会重建内存数据库。可以在 PyCharm 中分别运行 `week01/check.py` 和 `week01/review.py`，也可以在已激活 HZXZ 的终端执行下面的命令。

```powershell
python -X utf8 .\week01\check.py
python -X utf8 .\week01\review.py
```

## 测试和构建

```powershell
python -m pytest -q
npm --prefix frontend run build
```

后端入口位于 [backend/main.py](backend/main.py)，前端入口位于 [frontend/src/main.jsx](frontend/src/main.jsx)，测试位于 [tests/test_health.py](tests/test_health.py)。Flask 供第 9 周对照练习使用，日常只启动 FastAPI。

## 在新目录恢复环境

已有 HZXZ 环境时，激活后用它自带的 pip 安装后端依赖。当前电脑已经完成安装，平时无需重复执行。

```powershell
conda activate HZXZ
python -m pip install -r requirements.txt
python -m pip check
npm --prefix frontend ci
```

在没有 HZXZ 的新电脑上，先在项目根目录执行 `conda env create -f environment.yml`。这会创建 Python 3.12 环境并安装 [requirements.txt](requirements.txt) 中的依赖。前端另行执行 `npm --prefix frontend ci`。

如果无法激活环境，可在 PowerShell 7 中用 `conda run -n HZXZ python -m pytest -q` 验证环境。不要在同一个终端同时激活 HZXZ 和 `.venv`。代码仓库排除了本机 IDE 配置、虚拟环境、前端依赖、构建输出、环境变量文件和 SQLite 数据库。
