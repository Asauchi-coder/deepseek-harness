# 安装 DeepSeek Harness（Windows 入口）
# 若未提供 -Interactive 参数，默认使用 --yes 模式静默安装
param(
    [switch]$Interactive,
    [switch]$NoShortcut
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$manager = Join-Path $scriptDir "dsh-manager.py"

function Find-Python {
    foreach ($name in @("python", "python3", "py")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
        if ($cmd) { return $cmd }
    }
    return $null
}

$python = Find-Python

if ($python) {
    Write-Host "[信息] 使用 Python 管理器执行安装：$python"
    $argsList = @($manager, "install")
    if (-not $Interactive) { $argsList += "--yes" }
    if ($NoShortcut) { $argsList += "--no-shortcut" }
    & $python @argsList
    exit $LASTEXITCODE
}

# 无 Python 时的降级方案：直接调用 npm
Write-Host "[警告] 未检测到 Python（python/py），将使用简化路径直接安装 npm 包。"
$npm = Get-Command npm -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $npm) {
    Write-Error "未检测到 npm。请先安装 Node.js：https://nodejs.org/zh-cn/download"
    exit 1
}

Write-Host "[信息] 正在全局安装 @deepseek-ai/dsh ..."
& $npm install -g @deepseek-ai/dsh
if ($LASTEXITCODE -ne 0) {
    Write-Error "npm 安装失败。请检查网络与权限（建议用管理员终端重试）。"
    exit $LASTEXITCODE
}

Write-Host "[成功] DeepSeek Harness 安装完成。"
Write-Host "  启动命令：dsh web"
Write-Host "  首次使用：浏览器打开 http://127.0.0.1:3080 ，填入 DeepSeek API Key。"
