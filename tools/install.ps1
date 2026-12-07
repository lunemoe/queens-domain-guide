param(
    [Parameter(Mandatory = $true)][string]$GameDirectory
)
$ErrorActionPreference = 'Stop'
$sourceRoot = Split-Path $PSScriptRoot -Parent
$gameRoot = (Resolve-Path -LiteralPath $GameDirectory).Path
$gameBin = Join-Path $gameRoot 'QueensDomain\Binaries\Win64'
$ue4ssRoot = Join-Path $gameBin 'ue4ss'
if (-not (Test-Path -LiteralPath (Join-Path $gameBin 'QueensDomain-Win64-Shipping.exe'))) {
    throw 'GameDirectory must contain QueensDomain\Binaries\Win64\QueensDomain-Win64-Shipping.exe'
}
if (-not (Test-Path -LiteralPath (Join-Path $ue4ssRoot 'UE4SS.dll'))) {
    throw 'Install UE4SS v4.0.0 first; this script deploys the mod source only.'
}
$modules = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'modules.json') -Raw | ConvertFrom-Json
foreach ($name in $modules) {
    if ($name -notmatch '^[a-z]+\.lua$' -or -not (Test-Path -LiteralPath (Join-Path $sourceRoot $name))) {
        throw "Invalid or missing production module: $name"
    }
}
$modsRoot = Join-Path $ue4ssRoot 'Mods'
$destination = Join-Path $modsRoot 'QueensGuide\Scripts'
if (Test-Path -LiteralPath $destination) {
    $backup = Join-Path $sourceRoot ('debug\deployment-backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss-ffff'))
    New-Item -ItemType Directory -Path $backup -Force | Out-Null
    foreach ($name in $modules) {
        $installed = Join-Path $destination $name
        if (Test-Path -LiteralPath $installed) { Copy-Item -LiteralPath $installed -Destination (Join-Path $backup $name) }
    }
}
New-Item -ItemType Directory -Path $destination -Force | Out-Null
foreach ($name in @($modules | Where-Object { $_ -ne 'main.lua' }) + @('main.lua')) {
    $source = Join-Path $sourceRoot $name
    $installed = Join-Path $destination $name
    Copy-Item -LiteralPath $source -Destination $installed -Force
    if ((Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $installed).Hash) {
        throw "Installed module differs from source: $name"
    }
}
$modList = Join-Path $modsRoot 'mods.txt'
$lines = if (Test-Path -LiteralPath $modList) { @(Get-Content -LiteralPath $modList) } else { @() }
$lines = @($lines | Where-Object { $_ -notmatch '^\s*QueensGuide\s*:' }) + 'QueensGuide : 1'
[IO.File]::WriteAllLines($modList, $lines, [Text.UTF8Encoding]::new($false))
Write-Host "Installed $($modules.Count) modules; all SHA-256 hashes match."
if (Get-Process -Name 'QueensDomain-Win64-Shipping' -ErrorAction SilentlyContinue) {
    Write-Host 'The game is running. Restart the game or reload UE4SS Lua mods to apply the update.'
}
