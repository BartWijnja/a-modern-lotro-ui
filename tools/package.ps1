<#
.SYNOPSIS
    Builds the release zip: dist\AModernLotroUI-vX.Y.Z.zip

.DESCRIPTION
    The zip contains, ready to unzip into "Documents\The Lord of the Rings Online":
      Plugins\BartWijnja\AModernLotroUI.plugin
      Plugins\BartWijnja\AModernLotroUI\...        (the plugin)
      Plugins\BartWijnja\AModernLotroUI.plugincompendium   (only with -CompendiumId)
      ui\skins\AModernLotroUI\...                   (the skin)
    The version comes from the .plugin file. Skin images are generated first if missing.

.PARAMETER CompendiumId
    The LoTROInterface file id (assigned after the first upload). When given, a
    .plugincompendium file for the Plugin Compendium manager is added.

.EXAMPLE
    .\tools\package.ps1
.EXAMPLE
    .\tools\package.ps1 -CompendiumId 1234
#>
[CmdletBinding()]
param(
    [int]$CompendiumId
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$pluginFile = Join-Path $repo 'Plugins\BartWijnja\AModernLotroUI.plugin'
$version = ([xml](Get-Content $pluginFile -Raw)).Plugin.Information.Version
if (-not $version) { throw "No <Version> in $pluginFile" }

$skinSrc = Join-Path $repo 'ui\skins\AModernLotroUI'
if (-not (Get-ChildItem $skinSrc -Filter *.tga -ErrorAction SilentlyContinue)) {
    if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
        throw "Skin images are missing and Python isn't available to generate them (art-src\generate_skin.py)."
    }
    Write-Host "Generating skin images..."
    python (Join-Path $repo 'art-src\generate_skin.py') | Out-Null
}

$dist = Join-Path $repo 'dist'
$stage = Join-Path $dist 'stage'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
$pluginsDst = Join-Path $stage 'Plugins\BartWijnja'
New-Item -ItemType Directory -Force $pluginsDst | Out-Null

Copy-Item $pluginFile $pluginsDst
Copy-Item (Join-Path $repo 'Plugins\BartWijnja\AModernLotroUI') $pluginsDst -Recurse
# The license travels inside the plugin folder, not at the zip root, so it
# doesn't end up loose in the player's LOTRO folder.
Copy-Item (Join-Path $repo 'LICENSE') (Join-Path $pluginsDst 'AModernLotroUI\LICENSE.txt')
$skinDst = Join-Path $stage 'ui\skins'
New-Item -ItemType Directory -Force $skinDst | Out-Null
Copy-Item $skinSrc $skinDst -Recurse

if ($CompendiumId) {
    $template = Get-Content (Join-Path $PSScriptRoot 'AModernLotroUI.plugincompendium.template') -Raw
    $xml = $template.Replace('{ID}', "$CompendiumId").Replace('{VERSION}', $version)
    Set-Content -Path (Join-Path $pluginsDst 'AModernLotroUI.plugincompendium') -Value $xml -Encoding utf8
}

$zip = Join-Path $dist "AModernLotroUI-v$version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
# Built with .NET rather than Compress-Archive: Windows PowerShell 5.1 writes
# backslashes into zip entry names, which some unzip tools treat as file names.
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($file in Get-ChildItem $stage -Recurse -File) {
        $entry = $file.FullName.Substring($stage.Length + 1).Replace('\', '/')
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, $file.FullName, $entry, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
} finally {
    $archive.Dispose()
}
Remove-Item $stage -Recurse -Force

$size = [math]::Round((Get-Item $zip).Length / 1MB, 1)
Write-Host "Built $zip ($size MB)"
Write-Host "Players unzip it into: Documents\The Lord of the Rings Online"
