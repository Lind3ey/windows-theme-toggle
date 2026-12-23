param(
    [string]$InstallDir = "$env:LOCALAPPDATA\ThemeToggle",
    [switch]$Force
)

if (-not $Force) {
    $ans = Read-Host "Remove shortcuts and $InstallDir? (y/N)"
    if ($ans -notmatch '^[yY]') {
        Write-Output 'Cancelled.'
        exit 0
    }
}

$paths = @(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Toggle Theme.lnk'),
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Toggle Theme.lnk')
)
foreach ($p in $paths) {
    if (Test-Path $p) { Remove-Item -LiteralPath $p -Force }
}

if (Test-Path $InstallDir) {
    Remove-Item -LiteralPath $InstallDir -Recurse -Force
}

Write-Output 'Uninstalled. If pinned to the taskbar, right-click the taskbar icon and choose Unpin from taskbar.'
