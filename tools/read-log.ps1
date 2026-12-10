<#
.SYNOPSIS
    Shows the plugin's debug log saved by "/amlu savelog" (or /amlu probe, or unloading) and copies it to the clipboard.

.DESCRIPTION
    Reads PluginData\<account>\AllServers\AModernLotroUI_Log.plugindata under your LOTRO user folder.
    With several accounts, the most recently written log is used.

.PARAMETER LotroPath
    Override the LOTRO user folder (the one that contains PluginData).

.PARAMETER NoClipboard
    Only print the log, don't copy it.
#>
[CmdletBinding()]
param(
    [string]$LotroPath,
    [switch]$NoClipboard
)

$ErrorActionPreference = 'Stop'
if (-not $LotroPath) {
    $LotroPath = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'The Lord of the Rings Online'
}
$root = Join-Path $LotroPath 'PluginData'
$file = Get-ChildItem $root -Recurse -Filter 'AModernLotroUI_Log.plugindata' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $file) {
    Write-Error "No saved log found under $root. In game, type /amlu savelog first."
}

# Lines look like:  ["L001"] = "[00:00.0] INFO Main: loaded ...",
$lines = foreach ($m in [regex]::Matches((Get-Content $file.FullName -Raw), '\["(L\d+)"\]\s*=\s*"((?:[^"\\]|\\.)*)"')) {
    [pscustomobject]@{
        Key  = $m.Groups[1].Value
        Text = $m.Groups[2].Value -replace '\\"', '"' -replace '\\\\', '\'
    }
}
$text = ($lines | Sort-Object Key | ForEach-Object Text) -join "`r`n"

Write-Host "Log saved $($file.LastWriteTime) ($($lines.Count) lines):"
Write-Host ""
Write-Host $text
if (-not $NoClipboard) {
    Set-Clipboard -Value $text
    Write-Host ""
    Write-Host "Copied to the clipboard."
}
