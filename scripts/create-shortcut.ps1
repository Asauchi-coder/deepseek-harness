# 在 Windows 桌面创建 DeepSeek Harness 快捷方式（.lnk）
# 若 COM 对象（WScript.Shell）被安全策略阻止，则回退为生成可双击的 .bat 启动器
param(
    [switch]$Force,
    [int]$Port = 3080
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$skillDir = Split-Path -Parent $scriptDir
$icon = Join-Path (Join-Path $skillDir "assets") "deepseek-icon.ico"
$start = Join-Path $scriptDir "start.ps1"

# 桌面路径：优先用系统 API，空则回退到 USERPROFILE\Desktop
$desktop = [Environment]::GetFolderPath("Desktop")
if ([string]::IsNullOrWhiteSpace($desktop) -or -not (Test-Path $desktop)) {
    $desktop = Join-Path $env:USERPROFILE "Desktop"
}
$shortcutName = "DeepSeek Harness.lnk"
$batName = "DeepSeek Harness.bat"
$lnk = Join-Path $desktop $shortcutName
$bat = Join-Path $desktop $batName

if (-not (Test-Path $icon)) {
    Write-Error "图标文件不存在：$icon。请先运行 dsh-manager.py icons 生成图标。"
    exit 1
}
if (-not (Test-Path $start)) {
    Write-Error "启动脚本不存在：$start"
    exit 1
}

if (Test-Path $lnk) {
    if (-not $Force) {
        Write-Warning "桌面快捷方式已存在：$lnk。使用 -Force 参数可覆盖。"
        return
    }
    Remove-Item $lnk -Force
}
if (Test-Path $bat) {
    Remove-Item $bat -Force
}

# 首先尝试创建标准 .lnk 快捷方式
$lnkCreated = $false
try {
    $WshShell = New-Object -ComObject WScript.Shell -ErrorAction Stop
    $shortcut = $WshShell.CreateShortcut($lnk)
    $shortcut.TargetPath = "powershell.exe"
    $shortcut.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$start`" -Port $Port"
    $shortcut.WorkingDirectory = $env:USERPROFILE
    $shortcut.IconLocation = "$icon,0"
    $shortcut.Description = "一键启动 DeepSeek Harness Web UI（端口 $Port）"
    $shortcut.Save()
    $lnkCreated = $true
    Write-Host "[成功] 桌面快捷方式已创建：$lnk"
}
catch {
    Write-Warning "创建 .lnk 快捷方式失败（可能是安全策略阻止了 COM 对象）：$_"
}

# 如果 .lnk 失败，生成 .bat 启动器作为备用
if (-not $lnkCreated) {
    $batContent = @"
@echo off
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$start" -Port $Port
"@
    Set-Content -Path $bat -Value $batContent -Encoding UTF8
    Write-Host "[成功] 已创建备用桌面启动器：$bat"
    Write-Host "  （.bat 启动器暂不支持自定义图标；如需要图标，可右键新建快捷方式指向该 .bat 文件。）"
}
