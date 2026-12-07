param([string]$GameDirectory = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
$gameBin = Join-Path (Resolve-Path -LiteralPath $GameDirectory).Path 'QueensDomain\Binaries\Win64'
if (-not (Test-Path -LiteralPath (Join-Path $gameBin 'QueensDomain-Win64-Shipping.exe'))) {
    throw '请用 -GameDirectory 指定实际游戏目录。'
}
if (Get-Process -Name 'QueensDomain-Win64-Shipping' -ErrorAction SilentlyContinue) {
    Write-Host '请先退出游戏，再运行此脚本。'
    exit 1
}
$loader = Join-Path $gameBin 'dwmapi.dll'
$disabled = Join-Path $gameBin 'dwmapi.dll.QueensGuide-disabled'
if (Test-Path -LiteralPath $loader) { Write-Host '模组已启用。'; exit 0 }
if (-not (Test-Path -LiteralPath $disabled)) { throw '未找到 UE4SS 加载器，请先安装 UE4SS。' }
Rename-Item -LiteralPath $disabled -NewName 'dwmapi.dll'
Write-Host '模组已启用。'
