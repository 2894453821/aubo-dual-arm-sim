# Linux部署说明（Ubuntu 22.04 x86_64）

## 文件作用

将Windows `main/windows-v1.0`版本部署为Linux版本。当前Linux分支支持MuJoCo、OMEGA7/OMEGA6 DHD读取、夹爪/按钮离合和主手重力补偿，但仍不向真实AUBO发送命令。

## 一、系统要求

- 推荐Ubuntu 22.04 Desktop x86_64，不建议使用WSL控制USB主手；
- 使用带图形桌面的本机，Tk和GLFW画中画需要X11或Wayland；
- Python 3.10及以上、64位；
- Force Dimension SDK必须使用Linux x86_64版本，Windows的DLL不能复用。

安装系统依赖：

```bash
sudo apt update
sudo apt install -y python3 python3-venv python3-tk build-essential \
  libgl1-mesa-dri libglx-mesa0 libglfw3 x11-utils git
```

## 二、目录结构

建议保持SDK与项目同级：

```text
~/surgicalrobot/
├── aubo-dual-arm-sim-linux/
└── sdk-3.17.7/
```

从Force Dimension官方下载并解压 `sdk-3.17.7-linux-x86_64-gcc.tar.gz`。如果解压后的目录名不同，可设置：

```bash
export FORCE_DIMENSION_SDK_ROOT="$HOME/surgicalrobot/实际SDK目录名"
```

如程序仍找不到库，先定位：

```bash
find "$FORCE_DIMENSION_SDK_ROOT" -name 'libdhd.so*' -print
```

再显式指定实际文件：

```bash
export DHD_LIBRARY_PATH="/实际路径/libdhd.so"
export LD_LIBRARY_PATH="$(dirname "$DHD_LIBRARY_PATH"):${LD_LIBRARY_PATH:-}"
```

## 三、USB权限

在Linux SDK目录中查找厂家提供的udev规则：

```bash
find "$FORCE_DIMENSION_SDK_ROOT" -name '*.rules' -print
```

将找到的厂家规则安装到 `/etc/udev/rules.d/`，然后重新加载并重新插拔两台主手：

```bash
sudo install -m 0644 /厂家规则实际路径.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger
```

不要长期使用 `sudo python` 绕过USB权限；应正确安装udev规则。

## 四、Python环境

```bash
cd ~/surgicalrobot/aubo-dual-arm-sim-linux
chmod +x setup_linux.sh
./setup_linux.sh
source .venv/bin/activate
```

不要复制Windows的 `.conda-env`；Linux必须重新创建环境。

## 五、分级测试

先完全不连接主手验证仿真：

```bash
python test_realtime_pipeline.py
python test_pose_mapper.py
python test_mujoco.py
python run_mujoco.py
```

再关闭仿真，只读检查主手：

```bash
python -m input_devices.omega7_reader --list
python -m input_devices.omega7_reader --device-id 0 --duration 10
python -m input_devices.omega7_reader --device-id 1 --duration 10
python -m input_devices.dual_master_reader --duration 10
```

只有两台只读测试都通过后，才逐台验证重力补偿。双主手仿真默认会启用真实主手重力补偿；第一次Linux联调建议先禁用：

```bash
python run_omega_mujoco.py --no-gravity-compensation
```

确认离合、坐标和频率后，扶住设备并运行：

```bash
python run_omega_mujoco.py
```

控制窗口 `H/S/V` 的目标为 `1000/500/60 Hz`。H=1000 Hz只是Python调度目标，不是硬实时保证；必须以实测值和数据龄期为准。

## 六、AUBO SDK边界

当前代码还没有 `AuboSdkAdapter`，因此Linux迁移完成后仍只控制MuJoCo。AUBO官方提供Linux SDK/Python wheel，但后续必须使用与控制柜版本兼容的SDK包，先做只读状态与关节反馈，再单独审查ServoJ控制和实机安全链路，不能直接把仿真关节目标发送给真实机器人。
