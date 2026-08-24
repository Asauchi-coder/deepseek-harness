# DeepSeek Harness 使用说明

## 一、快速开始

### 1.1 安装并启动

进入 Skill 目录后，根据平台选择命令：

**Windows（PowerShell）**

```powershell
# 体检
python scripts/dsh-manager.py doctor

# 安装（自动处理 Node.js / npm / DSH）
.\scripts\install.ps1

# 启动 Web UI（自动检查新版本）
.\scripts\start.ps1
```

**macOS / Linux（Bash）**

```bash
# 体检
python scripts/dsh-manager.py doctor

# 安装
bash scripts/install.sh

# 启动
bash scripts/start.sh
```

**Python（跨平台通用）**

```bash
python scripts/dsh-manager.py install --yes
python scripts/dsh-manager.py start --web --check-update
```

启动后浏览器自动打开 `http://127.0.0.1:3080`。首次运行需在设置中填入 DeepSeek API Key。

### 1.2 创建桌面快捷方式

```bash
# Windows PowerShell
.\scripts\create-shortcut.ps1 -Force -Port 3080

# macOS / Linux
bash scripts/create-shortcut.sh --force --port=3080

# Python 跨平台
python scripts/dsh-manager.py shortcut --force
```

生成位置：

- Windows：`%USERPROFILE%\Desktop\DeepSeek Harness.lnk`
- macOS：`~/Desktop/DeepSeek Harness.app`
- Linux：`~/.local/share/applications/deepseek-harness.desktop` 与 `~/Desktop/deepseek-harness.desktop`

## 二、版本管理

### 2.1 查看版本

```bash
python scripts/dsh-manager.py version
```

输出示例：

```text
  当前已安装版本：1.5.2
  npm 最新版本  ：1.6.0
  [警告] 有新版本可用，可运行 update 命令升级。
```

### 2.2 平滑升级

```bash
python scripts/dsh-manager.py update
```

或使用平台入口：

```powershell
.\scripts\update.ps1
```

升级前会自动备份 `DSH_HOME`（默认 `~/.dsh`）到 `~/.dsh-manager-backups/config/dsh-<时间戳>`，保留：

- `.credentials.yaml`（API Key）
- 工作区配置
- 插件配置

升级完成后无需重新配置 API Key。

### 2.3 启动时自动更新

```bash
python scripts/dsh-manager.py start --web --check-update
```

- 发现新版本时提示用户确认。
- 配合 `--auto-update` 可实现静默升级：

```bash
python scripts/dsh-manager.py start --web --check-update --auto-update
```

- 配合 `--quiet` 可跳过询问直接启动：

```bash
python scripts/dsh-manager.py start --web --check-update --quiet
```

## 三、配置环境变量

DSH 使用 `DSH_HOME` 作为配置根目录，默认 `~/.dsh`。

### Windows

```powershell
setx DSH_HOME "$env:USERPROFILE\.dsh"
```

### macOS / Linux

```bash
echo 'export DSH_HOME="$HOME/.dsh"' >> ~/.bashrc
# 或 zsh
echo 'export DSH_HOME="$HOME/.dsh"' >> ~/.zshrc
```

## 四、常见问题

### 4.1 `dsh` 命令找不到

- 重新打开终端，让 PATH 刷新。
- 检查 npm 全局 bin 目录是否在 PATH 中：

```bash
npm bin -g
```

- Windows 下可能是 `%APPDATA%\npm` 未加入 PATH；可手动添加。

### 4.2 `npm install -g` 权限不足

**Windows**：以管理员身份运行 PowerShell / 终端。

**macOS / Linux**：

```bash
sudo npm install -g @deepseek-ai/dsh
```

### 4.3 无法查询最新版本

通常是网络问题，无法访问 `registry.npmjs.org`。

- 检查网络连接。
- 切换 npm 官方源：

```bash
npm config set registry https://registry.npmjs.org
```

### 4.4 图标不是官方原版

本 Skill 内置的品牌图标为 DeepSeek 风格图标（蓝底白鲸），可用于快捷方式显示。如需使用官方原版图标：

1. 准备 `deepseek-icon.ico`（Windows）、`deepseek-icon.icns`（macOS）或 `deepseek-icon.png`（Linux）。
2. 替换 `assets/` 目录下同名文件。
3. 重新创建桌面快捷方式。

## 五、卸载

卸载不会自动删除 `DSH_HOME`，如需保留配置可跳过第 3 步。

```bash
# 1. 卸载 npm 全局包
npm uninstall -g @deepseek-ai/dsh

# 2. 删除桌面快捷方式
# Windows: 手动删除 "DeepSeek Harness.lnk"
# macOS: rm -rf "$HOME/Desktop/DeepSeek Harness.app"
# Linux: rm "$HOME/Desktop/deepseek-harness.desktop" "$HOME/.local/share/applications/deepseek-harness.desktop"

# 3. 删除配置与日志（可选，会丢失 API Key 与工作区）
rm -rf ~/.dsh
rm -rf ~/.dsh-manager-backups
```

## 六、命令速查表

| 命令 | 作用 |
| --- | --- |
| `dsh-manager.py doctor` | 环境体检 |
| `dsh-manager.py install --yes` | 自动安装 |
| `dsh-manager.py start --web --check-update` | 启动 Web UI 并检查更新 |
| `dsh-manager.py start --cli` | 启动 CLI |
| `dsh-manager.py version` | 查看版本 |
| `dsh-manager.py update --yes` | 平滑升级 |
| `dsh-manager.py shortcut --force` | 创建桌面快捷方式 |
| `dsh-manager.py icons` | 生成品牌图标 |
| `dsh-manager.py logs --tail 50` | 查看日志 |
| `dsh-manager.py env` | 输出环境变量建议 |
