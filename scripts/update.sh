#!/usr/bin/env bash
# 更新 DeepSeek Harness（macOS / Linux 入口）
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
    ARGS=()
    [[ "${1:-}" == "--yes" ]] && ARGS+=("--yes")
    exec "$PYTHON" "$MANAGER" update "${ARGS[@]}"
fi

echo "[警告] 未检测到 Python（python3），直接执行 npm update ..."
if ! command -v npm >/dev/null 2>&1; then
    echo "[错误] 未检测到 npm。" >&2
    exit 1
fi
npm install -g @deepseek-ai/dsh@latest
