<#
.SYNOPSIS
    Builds guidelines/index.md from the header of each guideline file.

.DESCRIPTION
    Each file in the guidelines folder (except index.md) starts with a header comment:
        <!-- summary: <one line>
             applies: <when to read the file> -->
    The index lists one line per file. Files without a header are listed with a note.

.PARAMETER GuidelinesPath
    Folder with the guideline files. Default: project/guidelines next to this script's folder.
#>
param(
    [string]$GuidelinesPath = (Join-Path $PSScriptRoot '..\project\guidelines')
)

$ErrorActionPreference = 'Stop'

$folder = (Resolve-Path $GuidelinesPath).Path
$indexFile = Join-Path $folder 'index.md'

$lines = @(
    '# Guidelines index',
    '',
    'Generated from the header of each file - do not edit. Read a file before doing what it applies to.',
    ''
)

$files = Get-ChildItem -Path $folder -Filter '*.md' -File |
    Where-Object { $_.Name -ne 'index.md' } |
    Sort-Object Name

foreach ($file in $files) {
    $text = [System.IO.File]::ReadAllText($file.FullName)
    $header = [regex]::Match($text, '\A\s*<!--(.*?)-->', 'Singleline')
    $summary = $null
    $applies = $null
    if ($header.Success) {
        $summaryMatch = [regex]::Match($header.Groups[1].Value, '(?m)^\s*summary:\s*(.+?)\s*$')
        $appliesMatch = [regex]::Match($header.Groups[1].Value, '(?m)^\s*applies:\s*(.+?)\s*$')
        if ($summaryMatch.Success) { $summary = $summaryMatch.Groups[1].Value }
        if ($appliesMatch.Success) { $applies = $appliesMatch.Groups[1].Value }
    }
    if ($summary -and $applies) {
        $lines += "- ``$($file.Name)``: $summary Read before: $applies."
    }
    else {
        $lines += "- ``$($file.Name)``: (no summary header)"
    }
}

$content = ($lines -join "`n") + "`n"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($indexFile, $content, $utf8NoBom)
Write-Output "Written: $indexFile ($($files.Count) guideline(s))"
