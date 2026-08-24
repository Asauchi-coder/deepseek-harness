# 更新 DeepSeek Harness（Windows 入口）
param([switch]$Yes)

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
    $argsList = @($manager, "update")
    if ($Yes) { $argsList += "--yes" }
    & $python @argsList
    exit $LASTEXITCODE
}

# 降级方案
echo "[警告] 未检测到 Python，直接执行 npm update ..."
$npm = Get-Command npm -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $npm) {
    Write-Error "未检测到 npm。"
    exit 1
}
& $npm install -g @deepseek-ai/dsh@latest
