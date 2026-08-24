# 启动 DeepSeek Harness（Windows 入口）
# 若希望不自动检查新版本，可在下方调用参数中移除 --check-update
param(
    [int]$Port = 3080
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$manager = Join-Path $scriptDir "dsh-manager.py"

function Find-Python {
    # 优先使用 WorkBuddy 托管 Python（确定性高，不依赖 PATH），按版本号降序探测
    $managed = @(
        (Get-ChildItem (Join-Path $env:USERPROFILE ".workbuddy\binaries\python\versions\*\python.exe") -ErrorAction SilentlyContinue |
            Sort-Object Name -Descending | Select-Object -First 1 -ExpandProperty FullName),
        (Join-Path $env:USERPROFILE ".workbuddy\binaries\python\envs\default\Scripts\python.exe")
    )
    foreach ($p in $managed) {
        if ($p -and (Test-Path $p)) { return $p }
    }
    foreach ($name in @("python", "python3", "py")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
        if ($cmd) { return $cmd }
    }
    return $null
}

$python = Find-Python

if ($python) {
    Write-Host "[信息] 使用 Python 管理器启动 DeepSeek Harness ..."
    & $python $manager start --web --port $Port --check-update
    exit $LASTEXITCODE
}

# 无 Python 时的降级方案
echo "[警告] 未检测到 Python，尝试直接启动 dsh web ..."
if (-not $env:DSH_HOME) {
    $env:DSH_HOME = Join-Path $env:USERPROFILE ".dsh"
}
New-Item -ItemType Directory -Force -Path $env:DSH_HOME | Out-Null

dsh web --port $Port
