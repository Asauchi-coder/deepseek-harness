#!/usr/bin/env bash
# 安装 DeepSeek Harness（macOS / Linux 入口）
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MANAGER="$SCRIPT_DIR/dsh-manager.py"

find_python() {
    for cmd in python3 python py; do
        if command -v "$cmd" >/dev/null 2>&1; then
            command -v "$cmd"
            return 0
        fi
    done
    return 1
}

PYTHON=$(find_python || true)

if [[ -n "$PYTHON" ]]; then
    echo "[信息] 使用 Python 管理器执行安装：$PYTHON"
    ARGS=()
    [[ "${1:-}" == "--yes" ]] && ARGS+=("--yes")
    [[ "${1:-}" == "--no-shortcut" ]] && ARGS+=("--no-shortcut")
    exec "$PYTHON" "$MANAGER" install "${ARGS[@]}"
fi

echo "[警告] 未检测到 Python（python3），将使用简化路径直接安装 npm 包。"
if ! command -v npm >/dev/null 2>&1; then
    echo "[错误] 未检测到 npm。请先安装 Node.js：https://nodejs.org/zh-cn/download" >&2
    exit 1
fi

npm install -g @deepseek-ai/dsh
echo "[成功] DeepSeek Harness 安装完成。"
echo "  启动命令：dsh web"
echo "  首次使用：浏览器打开 http://127.0.0.1:3080 ，填入 DeepSeek API Key。"
