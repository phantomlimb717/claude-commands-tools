# install.ps1 — installs Claude Code commands globally on Windows
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$Dest = Join-Path $env:USERPROFILE ".claude\commands"

New-Item -ItemType Directory -Force -Path $Dest | Out-Null

$count = 0
Get-ChildItem -Path $ScriptDir -Filter "*.md" | Where-Object { $_.Name -ne "README.md" } | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination (Join-Path $Dest $_.Name) -Force
    Write-Host "  installed: $($_.Name)"
    $count++
}

Write-Host ""
Write-Host "$count command(s) installed to $Dest"
