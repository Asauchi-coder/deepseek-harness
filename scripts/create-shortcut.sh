#!/usr/bin/env bash
# 创建桌面快捷方式
#   macOS : ~/Desktop/DeepSeek Harness.app
#   Linux : ~/.local/share/applications/deepseek-harness.desktop + 桌面副本
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
ASSETS_DIR="$SKILL_DIR/assets"
RESOURCES_DIR="$SCRIPT_DIR"

FORCE=0
PORT=3080
for arg in "$@"; do
    case "$arg" in
        --force) FORCE=1 ;;
        --port=*) PORT="${arg#*=}" ;;
    esac
done

OS_TYPE=$(uname -s)

create_macos_app() {
    local APP_DIR="$HOME/Desktop/DeepSeek Harness.app"
    if [[ -d "$APP_DIR" ]]; then
        if [[ "$FORCE" -eq 0 ]]; then
            echo "[警告] 桌面快捷方式已存在：$APP_DIR。使用 --force 可覆盖。"
            return 0
        fi
        rm -rf "$APP_DIR"
    fi

    mkdir -p "$APP_DIR/Contents/MacOS"
    mkdir -p "$APP_DIR/Contents/Resources"

    # 启动器脚本
    local LAUNCHER="$APP_DIR/Contents/MacOS/DeepSeek Harness"
    cat > "$LAUNCHER" <<EOF
#!/usr/bin/env bash
# DeepSeek Harness 启动器
exec "\$(dirname "\$0")/../Resources/start.sh"
EOF
    chmod +x "$LAUNCHER"

    # 复制启动脚本与图标
    cp "$RESOURCES_DIR/start.sh" "$APP_DIR/Contents/Resources/start.sh"
    chmod +x "$APP_DIR/Contents/Resources/start.sh"
    cp "$ASSETS_DIR/deepseek-icon.icns" "$APP_DIR/Contents/Resources/deepseek-icon.icns"

    # Info.plist
    cat > "$APP_DIR/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>DeepSeek Harness</string>
  <key>CFBundleIconFile</key>
  <string>deepseek-icon.icns</string>
  <key>CFBundleIdentifier</key>
  <string>com.deepseek.harness.launcher</string>
  <key>CFBundleName</key>
  <string>DeepSeek Harness</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
</dict>
</plist>
EOF

    echo "[成功] 已创建 macOS 桌面应用：$APP_DIR"
}

create_linux_desktop() {
    local APP_DIR="$HOME/.local/share/applications"
    local DESKTOP_DIR="$HOME/Desktop"
    local DESKTOP_FILE="$APP_DIR/deepseek-harness.desktop"
    mkdir -p "$APP_DIR"

    if [[ -f "$DESKTOP_FILE" ]]; then
        if [[ "$FORCE" -eq 0 ]]; then
            echo "[警告] 应用菜单快捷方式已存在：$DESKTOP_FILE。使用 --force 可覆盖。"
        else
            rm -f "$DESKTOP_FILE"
        fi
    fi

    cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Name=DeepSeek Harness
Comment=一键启动 DeepSeek Harness Web UI
Exec=bash "$SCRIPT_DIR/start.sh" "$PORT"
Icon=$ASSETS_DIR/deepseek-icon.png
Type=Application
Terminal=false
Categories=Development;AI;Network;
StartupNotify=true
EOF
    chmod +x "$DESKTOP_FILE"

    # 同时复制到桌面（如果桌面目录存在）
    if [[ -d "$DESKTOP_DIR" ]]; then
        cp "$DESKTOP_FILE" "$DESKTOP_DIR/deepseek-harness.desktop"
        chmod +x "$DESKTOP_DIR/deepseek-harness.desktop"
        # GNOME 需要设置 trusted 元数据才允许双击启动
        if command -v gio >/dev/null 2>&1; then
            gio set "$DESKTOP_DIR/deepseek-harness.desktop" metadata::trusted true 2>/dev/null || true
        fi
    fi

    echo "[成功] 已创建 Linux 桌面快捷方式：$DESKTOP_FILE"
    if [[ -d "$DESKTOP_DIR" ]]; then
        echo "          桌面副本：$DESKTOP_DIR/deepseek-harness.desktop"
    fi
}

case "$OS_TYPE" in
    Darwin)
        create_macos_app
        ;;
    Linux)
        create_linux_desktop
        ;;
    *)
        echo "[错误] 不支持的系统：$OS_TYPE" >&2
        exit 1
        ;;
esac
