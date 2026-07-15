#!/usr/bin/env bash
# 文件作用：在Ubuntu Linux中创建项目虚拟环境并安装MuJoCo/Python依赖。
# 输入：系统中的python3，以及项目根目录的requirements-linux.txt。
# 输出：项目根目录下的.venv；不安装DHD、不修改udev、不连接任何硬件。
# 运行：chmod +x setup_linux.sh && ./setup_linux.sh
# 安全边界：本脚本只创建本地Python环境，不使用sudo，不启动主手或机械臂。

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_ROOT"

python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements-linux.txt

echo "Linux Python环境已创建：$PROJECT_ROOT/.venv"
echo "下一步：source .venv/bin/activate && python test_mujoco.py"
