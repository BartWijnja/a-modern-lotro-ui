<#
.SYNOPSIS
    Copies the plugin (and the skin, once it exists) into your LOTRO user folder for testing.

.DESCRIPTION
    Finds "The Lord of the Rings Online" under your real Documents folder (this also
    works when Documents is redirected to OneDrive), then mirrors:
      Plugins\BartWijnja\AModernLotroUI        -> <LOTRO>\Plugins\BartWijnja\AModernLotroUI
      Plugins\BartWijnja\AModernLotroUI.plugin -> <LOTRO>\Plugins\BartWijnja\
      ui\skins\AModernLotroUI                  -> <LOTRO>\ui\skins\AModernLotroUI
    Only these folders are mirrored, so other plugins in <LOTRO>\Plugins\BartWijnja are left alone.

.PARAMETER LotroPath
    Override the LOTRO user folder (the one that contains Plugins and ui).

.EXAMPLE
    .\tools\deploy.ps1
.EXAMPLE
    .\tools\deploy.ps1 -LotroPath "D:\Games\The Lord of the Rings Online"
#>
[CmdletBinding()]
param(
    [string]$LotroPath
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot

if (-not $LotroPath) {
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $LotroPath = Join-Path $docs 'The Lord of the Rings Online'
}

if (-not (Test-Path $LotroPath)) {
    Write-Error "LOTRO user folder not found: $LotroPath`nStart the game once, or pass -LotroPath."
}

function Sync-Folder([string]$from, [string]$to) {
    if (-not (Test-Path $from)) { return $false }
    New-Item -ItemType Directory -Force $to | Out-Null
    # /MIR mirrors (removes files deleted from the repo); robocopy exit codes below 8 mean success.
    robocopy $from $to /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE) copying $from" }
    return $true
}

$pluginSrc = Join-Path $repo 'Plugins\BartWijnja'
$pluginDst = Join-Path $LotroPath 'Plugins\BartWijnja'

Sync-Folder (Join-Path $pluginSrc 'AModernLotroUI') (Join-Path $pluginDst 'AModernLotroUI') | Out-Null
Copy-Item (Join-Path $pluginSrc 'AModernLotroUI.plugin') $pluginDst -Force
Write-Host "Plugin deployed to $pluginDst"

$skinSrc = Join-Path $repo 'ui\skins\AModernLotroUI'
# The skin's images are generated (not stored in git): build them if missing.
if (-not (Get-ChildItem $skinSrc -Filter *.tga -ErrorAction SilentlyContinue)) {
    if (Get-Command python -ErrorAction SilentlyContinue) {
        Write-Host "Generating skin images..."
        python (Join-Path $repo 'art-src\generate_skin.py') | Out-Null
    } else {
        Write-Warning "Python not found: skin images not generated (run art-src\generate_skin.py)."
    }
}
if (Sync-Folder $skinSrc (Join-Path $LotroPath 'ui\skins\AModernLotroUI')) {
    Write-Host "Skin deployed to $(Join-Path $LotroPath 'ui\skins\AModernLotroUI')"
}

Write-Host ""
Write-Host "In game:"
Write-Host "  /plugins unload AModernLotroUI   (only if it was already loaded)"
Write-Host "  /plugins refresh"
Write-Host "  /plugins load AModernLotroUI"
