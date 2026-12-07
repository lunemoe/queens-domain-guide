$ErrorActionPreference = 'Stop'
$gameBin = Join-Path (Split-Path $PSScriptRoot -Parent) 'QueensDomain\Binaries\Win64'
if (Get-Process -Name 'QueensDomain-Win64-Shipping' -ErrorAction SilentlyContinue) {
    Write-Host '请先退出游戏，再运行此脚本。'
    exit 1
}
$loader = Join-Path $gameBin 'dwmapi.dll'
$disabled = Join-Path $gameBin 'dwmapi.dll.QueensGuide-disabled'
if (Test-Path -LiteralPath $loader) { Write-Host '模组已启用。'; exit 0 }
if (Test-Path -LiteralPath $disabled) { Rename-Item -LiteralPath $disabled -NewName 'dwmapi.dll' }
Write-Host '模组已启用。'
