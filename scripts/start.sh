#!/usr/bin/env bash
# 启动 DeepSeek Harness（macOS / Linux 入口）
set -euo pipefail

PORT="${1:-3080}"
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
    echo "[信息] 使用 Python 管理器启动 DeepSeek Harness ..."
    exec "$PYTHON" "$MANAGER" start --web --port "$PORT" --check-update
fi

echo "[警告] 未检测到 Python（python3），尝试直接启动 dsh web ..."
export DSH_HOME="${DSH_HOME:-$HOME/.dsh}"
mkdir -p "$DSH_HOME"
exec dsh web --port "$PORT"
