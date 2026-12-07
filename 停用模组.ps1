$ErrorActionPreference = 'Stop'
$gameBin = Join-Path (Split-Path $PSScriptRoot -Parent) 'QueensDomain\Binaries\Win64'
if (Get-Process -Name 'QueensDomain-Win64-Shipping' -ErrorAction SilentlyContinue) {
    Write-Host '请先退出游戏，再运行此脚本。'
    exit 1
}
$loader = Join-Path $gameBin 'dwmapi.dll'
$disabled = Join-Path $gameBin 'dwmapi.dll.QueensGuide-disabled'
if (Test-Path -LiteralPath $disabled) { Write-Host '模组已停用。'; exit 0 }
if (Test-Path -LiteralPath $loader) { Rename-Item -LiteralPath $loader -NewName 'dwmapi.dll.QueensGuide-disabled' }
Write-Host '模组已停用；再次启用请运行 启用模组.ps1。'
