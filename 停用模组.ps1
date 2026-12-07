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
if (Test-Path -LiteralPath $disabled) { Write-Host '模组已停用。'; exit 0 }
if (-not (Test-Path -LiteralPath $loader)) { throw '未找到 UE4SS 加载器。' }
Rename-Item -LiteralPath $loader -NewName 'dwmapi.dll.QueensGuide-disabled'
Write-Host '模组已停用；再次启用请运行 启用模组.ps1。'
