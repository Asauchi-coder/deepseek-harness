# DeepSeek Harness 管理技能

> 安装、运行与维护 **DeepSeek Harness（DSH）** 的跨平台 AI 管理技能。一键环境体检、自动安装、启动 Web UI / CLI、创建桌面快捷方式、平滑升级，并内置常见故障排查。

![Version](https://img.shields.io/badge/version-2.1.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey)
![Python](https://img.shields.io/badge/python-3.9%2B-blue)
![Node](https://img.shields.io/badge/node-%3E%3D18-339933)

---

## 1. 项目简介

**DeepSeek Harness 管理技能**（slug：`deepseek-harness`）是一个以 AI 技能（Skill）形式分发的 DSH 生命周期管理工具。它解决的核心痛点是：DSH 的安装、启动、升级涉及 Node.js / npm 环境依赖与跨平台脚本，手工操作繁琐且容易踩坑（文件锁、PATH 缺失、端口占用等）。

本技能将整套运维流程封装为统一的命令入口，**AI 助手可自动执行**，也可由用户手动运行：

| 能力 | 说明 |
| --- | --- |
| 🔍 环境体检 | 一键检测 Node.js / npm / DSH 是否就绪，输出中文诊断建议 |
| ⚙️ 自动安装 | Node.js 缺失时自动引导安装（winget / Homebrew / 官方包），并完成 DSH 全局安装 |
| 🚀 一键启动 | 启动 Web UI（默认 `http://127.0.0.1:3080`）或 CLI，启动前自动检查新版本 |
| 🖥️ 桌面快捷方式 | Windows（.lnk / ICO）、macOS（.app / ICNS）、Linux（.desktop / PNG）三平台品牌图标 |
| 🔄 平滑升级 | 升级前自动备份配置与 API Key，升级后无需重新配置 |
| 🩺 智能排障 | 内置 EPERM 文件锁、PATH 缺失、EADDRINUSE 端口冲突三类高频问题的诊断流程 |
| 🌍 跨平台 | Windows PowerShell / macOS·Linux Bash / Python 三套入口，核心逻辑单文件 Python 实现 |

**适用人群**：使用 DeepSeek Harness 本地 Web UI 的开发者与 AI 用户；希望让 AI 助手代为管理 DSH 的 WorkBuddy 用户。

---

## 2. 技术栈

| 技术 | 版本要求 | 角色 | 说明 |
| --- | --- | --- | --- |
| Python | ≥ 3.9 | 运行环境 | 管理器脚本运行语言，**仅用标准库，无第三方依赖** |
| Node.js | ≥ 18（建议 LTS） | 运行环境 | DSH 的运行底座，缺失时脚本可自动引导安装 |
| npm | 随 Node.js 附带 | 包管理器 | 安装 DSH 官方包 `@deepseek-ai/dsh` |
| DeepSeek Harness | 最新（npm 包） | 目标应用 | 被管理的本地 Web UI / CLI 服务，官方仓库：[deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness) |
| Bash / PowerShell | 系统自带 | 平台入口 | 各平台的包装脚本（`install/start/update/create-shortcut`） |
| DeepSeek API Key | `sk-...` | 用户配置 | 首次启动后在 DSH 设置中填写，**本技能不收集任何密钥** |

> 设计原则：核心管理逻辑全部收敛在单个 `dsh-manager.py`（标准库实现），平台脚本仅做入口转发，因此一套代码覆盖 Windows / macOS / Linux。

---

## 3. 安装指南

### 3.1 环境要求

- **操作系统**：Windows 10/11、macOS 12+、主流 Linux 发行版
- **Python** ≥ 3.9（脚本执行前请确认 `python --version`）
- **网络**：可访问 npm registry 与 DeepSeek 官方源（安装/升级时）
- **可选**：DeepSeek API Key（不提供则无法使用对话功能，但可正常启动界面）

### 3.2 安装技能本身

**方式一：通过 WorkBuddy / SkillHub 安装（推荐）**

在 WorkBuddy 对话中输入：

```
请根据 https://skillhub.cn/install/skillhub.md，安装 deepseek-harness
```

或通过「设置 → Skills → 搜索 `deepseek-harness`」安装。

**方式二：手动安装**

1. 下载 `deepseek-harness.zip` 并解压。
2. 将 `deepseek-harness` 文件夹放入 Skills 目录：
   - WorkBuddy / OpenClaw：`~/.workbuddy/skills/`（Windows）或 `~/.openclaw/skills/`（macOS / Linux）
3. 重启客户端使技能生效。

### 3.3 安装 DeepSeek Harness（由本技能执行）

进入技能目录后运行环境体检：

```powershell
# Windows PowerShell
python scripts/dsh-manager.py doctor
```

```bash
# macOS / Linux
python scripts/dsh-manager.py doctor
```

`doctor` 会报告 Node.js / npm / DSH 三者的就绪状态。然后执行自动安装：

```powershell
# Windows PowerShell
.\scripts\install.ps1
```

```bash
# macOS / Linux
bash scripts/install.sh
```

```bash
# Python 跨平台通用（推荐）
python scripts/dsh-manager.py install --yes
```

安装过程自动完成：Node.js 引导安装（如缺失）→ 全局安装 `@deepseek-ai/dsh` → 生成品牌图标 → 创建桌面快捷方式。

### 3.4 常见安装问题

| 问题 | 解决方案 |
| --- | --- |
| `dsh` 命令找不到 | 重开终端刷新 PATH；执行 `doctor` 检查 npm 全局 bin 目录是否在 PATH 中 |
| Node.js 版本过低（< 18） | 自动安装脚本会用 winget / Homebrew / 官方包升级到 LTS；也可手动安装后重试 |
| `EPERM: operation not permitted` | 在**非沙箱**环境运行；检查是否有残留 node 进程持有文件句柄；文件被锁时备份后重建 |
| npm 网络超时 | 检查网络与 npm registry 可达性；国内用户可配置 npm 镜像（`npm config set registry https://registry.npmmirror.com`）后重试 |

---

## 4. 使用说明

### 4.1 启动 Web UI（日常最常用）

```bash
python scripts/dsh-manager.py start --web --check-update
```

- 默认监听 `http://127.0.0.1:3080`，启动成功后自动打开浏览器。
- `--check-update` 会先检查新版本；如不想要该行为可省略。
- **首次使用**：在界面设置中填入 DeepSeek API Key（`sk-...`）后即可对话。

### 4.2 启动 CLI 交互界面

```bash
python scripts/dsh-manager.py start --cli
```

### 4.3 创建桌面快捷方式

```bash
python scripts/dsh-manager.py shortcut --force
```

生成位置：

| 平台 | 快捷方式路径 | 图标格式 |
| --- | --- | --- |
| Windows | `%USERPROFILE%\Desktop\DeepSeek Harness.lnk` | ICO |
| macOS | `~/Desktop/DeepSeek Harness.app` | ICNS |
| Linux | `~/.local/share/applications/deepseek-harness.desktop` + `~/Desktop/deepseek-harness.desktop` | PNG |

### 4.4 版本管理与平滑升级

```bash
python scripts/dsh-manager.py version        # 查看当前版本与 npm 最新版本
python scripts/dsh-manager.py update --yes   # 平滑升级（自动备份配置）
```

升级前自动备份 `DSH_HOME`（默认 `~/.dsh`）到 `~/.dsh-manager-backups/config/dsh-<时间戳>`，保留 API Key、工作区与插件配置，升级后无需重新配置。

### 4.5 完整命令速查

| 命令 | 用途 | 关键参数 |
| --- | --- | --- |
| `doctor` | 环境体检 | — |
| `install` | 自动安装 DSH | `--yes` 跳过确认；`--no-shortcut` 不建快捷方式 |
| `start` | 启动 Web UI / CLI | `--web`（默认）；`--cli`；`--port <端口>`；`--check-update`；`--auto-update`；`--quiet` |
| `version` | 版本查询 | — |
| `update` | 平滑升级 | `--yes` |
| `shortcut` | 创建快捷方式 | `--force` |
| `repair` | 修复 `~/.dsh` profiles 符号链接 | — |
| `icons` | 重新生成品牌图标 | — |
| `logs` | 查看管理器日志 | `--tail N`（默认 30 行） |
| `env` | 输出环境变量建议 | — |

> 所有命令均支持 `--help` 查看参数详情。

### 4.6 卸载

```bash
npm uninstall -g @deepseek-ai/dsh        # 卸载 DSH
python scripts/dsh-manager.py logs --tail 50   # 确认日志已保存后可手动清理 ~/.dsh 与 ~/.dsh-manager-backups
```

---

## 5. 项目结构

```
deepseek-harness/
├── SKILL.md                  # 技能定义与使用说明（AI 读取的入口文档）
├── README.md                 # 本文档（面向安装者与开发者）
├── LICENSE                   # MIT 许可证
├── assets/                   # 品牌图标资源
│   ├── deepseek-icon.svg     #   矢量源文件
│   ├── deepseek-icon.png     #   通用位图
│   ├── deepseek-icon.ico     #   Windows 图标
│   └── deepseek-icon.icns    #   macOS 图标
├── references/
│   └── usage.md              # 详细使用说明（排障手册）
└── scripts/
    ├── dsh-manager.py        # ★ Python 跨平台管理器（核心逻辑，标准库实现）
    ├── install.ps1 / .sh     # 安装入口（平台包装）
    ├── start.ps1 / .sh       # 启动入口（平台包装）
    ├── update.ps1 / .sh      # 升级入口（平台包装）
    └── create-shortcut.ps1 / .sh  # 桌面快捷方式入口（平台包装）
```

**模块职责说明**

| 文件 | 职责 |
| --- | --- |
| `dsh-manager.py` | 全部核心逻辑：环境探测、安装引导、端口预检、版本对比、备份升级、图标生成、日志管理。仅 Python 标准库。 |
| `scripts/*.ps1 / *.sh` | 各平台入口脚本，负责找到 Python 解释器并转发到 `dsh-manager.py`，便于桌面与终端直接调用。 |
| `SKILL.md` | 供 AI 助手读取的技能手册，包含触发时机、命令映射、故障排查 SOP。 |
| `references/usage.md` | 面向人类的详细使用与排障文档。 |
| `assets/` | 三平台桌面快捷方式所需图标。 |

---

## 6. API 文档

本技能是本地管理工具，对外提供的是**命令行接口（CLI）**，无独立 HTTP API 服务；DSH 自身运行的 Web UI 即为应用界面。

### 6.1 CLI 命令参考

统一调用方式：`python scripts/dsh-manager.py <command> [options]`

#### `doctor` — 环境体检

```
用法: dsh-manager.py doctor
参数: 无
退出码: 0（环境就绪）/ 1（存在缺失项）
```
检查项：Node.js（≥18）、npm、`@deepseek-ai/dsh` 全局包。

#### `install` — 自动安装

```
用法: dsh-manager.py install [--yes] [--no-shortcut]
--yes          跳过所有确认提示
--no-shortcut  安装完成后不创建桌面快捷方式
退出码: 0 / 1
```

#### `start` — 启动服务

```
用法: dsh-manager.py start [--web|--cli] [--port <端口>] [--check-update] [--auto-update] [--quiet]
--web            启动 Web UI（默认）
--cli            启动命令行交互界面
--port <端口>    指定 Web UI 端口（默认 3080）
--check-update   启动前检查新版本
--auto-update    配合 --check-update：发现新版本自动静默升级
--quiet          静默模式：不询问直接启动

端口预检逻辑:
  - 端口被 DSH 占用（HTTP 200）→ 提示已在运行，直接打开浏览器，退出码 0
  - 端口被其他程序占用（无 HTTP 响应）→ 报错并提示更换端口，退出码 1
```

#### `version` / `update` — 版本管理

```
用法: dsh-manager.py version
       dsh-manager.py update [--yes]
退出码: 0 / 1
```

#### `shortcut` / `repair` / `icons` — 运维辅助

```
用法: dsh-manager.py shortcut [--force]
       dsh-manager.py repair
       dsh-manager.py icons
```

#### `logs` / `env` — 诊断

```
用法: dsh-manager.py logs [--tail N]     # 显示最后 N 行日志（默认 30）
       dsh-manager.py env                 # 输出推荐的环境变量配置
```

### 6.2 环境变量

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `DSH_HOME` | `~/.dsh` | DSH 配置与日志目录；API Key 凭据（`.credentials.yaml`）存储于此 |
| `NODE_BIN` | （可选） | 显式指定 Node.js 全局 bin 目录，供桌面启动器注入 PATH 使用 |

### 6.3 Web UI 端点

启动后访问 `http://127.0.0.1:3080`。健康检查：

```bash
curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:3080/   # 期望 200
```

---

## 7. 贡献指南

欢迎提交 Issue 与 Pull Request。请遵循以下约定：

### 7.1 代码规范

- **Python**：兼容 Python 3.9+，**仅使用标准库**（新增依赖需在 PR 中说明理由）；遵循 [PEP 8](https://peps.python.org/pep-0008/)，函数名 `snake_case`。
- **Shell / PowerShell**：`.sh` 使用 Bash 3.2+ 兼容语法；`.ps1` 文件保存为 **UTF-8 with BOM**（避免 Windows PowerShell 5.1 中文乱码）。
- **文档**：中文为主，代码块与命令示例需标注平台（Windows / macOS / Linux）。
- **安全**：禁止在脚本中硬编码任何密钥、Token 或本机绝对路径；涉及 `~/.dsh` 的操作必须先备份。

### 7.2 分支管理

- `main`：稳定分支，直接与发布版本对应（打 tag，如 `v2.1.0`）。
- `feature/<功能名>`：新功能开发分支，从 `main` 切出。
- `fix/<问题描述>`：缺陷修复分支。

### 7.3 提交信息格式

遵循 [Conventional Commits](https://www.conventionalcommits.org/zh-hans/)：

```
<type>(<scope>): <subject>

type 取值: feat / fix / docs / style / refactor / perf / test / chore
示例:
  feat(manager): 新增 --auto-update 静默升级参数
  fix(start): 修复 EADDRINUSE 场景下浏览器未打开的问题
  docs(readme): 补充贡献指南
```

### 7.4 Pull Request 流程

1. Fork 仓库，从 `main` 切出功能分支。
2. 完成开发，**本地验证**：`python scripts/dsh-manager.py doctor` 至少一次通过；平台脚本需在对应系统验证。
3. 提交时填写清晰的中文描述，关联对应 Issue（如有关联）。
4. 提交 PR 到 `main`，等待审阅；合入后由维护者打版本 tag 并重新打包发布。

---

## 8. 许可证

本项目采用 [MIT License](LICENSE)。

```
MIT License

Copyright (c) 2026 DeepSeek Harness Skill Authors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 相关链接

- 官方仓库：[deepseek-ai/deepseek-harness](https://github.com/deepseek-ai/deepseek-harness)
- DeepSeek API 平台：https://platform.deepseek.com/
- 详细使用说明：[references/usage.md](references/usage.md)
