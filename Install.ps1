param(
    [string]$InstallDir = "$env:LOCALAPPDATA\ThemeToggle",
    [switch]$StartMenu,
    [string]$Hotkey = '',
    [switch]$NoShortcut
)

$ErrorActionPreference = 'Stop'

$srcScript = Join-Path $PSScriptRoot 'src\Toggle-Theme.ps1'
$srcIcon = Join-Path $PSScriptRoot 'assets\theme-toggle.ico'
if (-not (Test-Path $srcScript) -or -not (Test-Path $srcIcon)) {
    throw "Missing src\Toggle-Theme.ps1 or assets\theme-toggle.ico next to Install.ps1. Run from the repository root."
}

New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
Copy-Item $srcScript (Join-Path $InstallDir 'Toggle-Theme.ps1') -Force
Copy-Item $srcIcon (Join-Path $InstallDir 'theme-toggle.ico') -Force

if (-not $NoShortcut) {
    $target = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $args = '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + (Join-Path $InstallDir 'Toggle-Theme.ps1') + '"'
    $desktopDir = [Environment]::GetFolderPath('Desktop')

    $dirs = @($desktopDir)
    if ($StartMenu) {
        $dirs += Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
    }

    $ws = New-Object -ComObject WScript.Shell
    foreach ($d in $dirs) {
        $lnkPath = Join-Path $d 'Toggle Theme.lnk'
        $sc = $ws.CreateShortcut($lnkPath)
        $sc.TargetPath = $target
        $sc.Arguments = $args
        $sc.WorkingDirectory = $InstallDir
        $sc.IconLocation = (Join-Path $InstallDir 'theme-toggle.ico') + ',0'
        $sc.WindowStyle = 7
        $sc.Description = 'Toggle Windows light/dark theme'
        if ($Hotkey) { $sc.Hotkey = $Hotkey }
        $sc.Save()
        Write-Output "Created shortcut: $lnkPath"
    }
}

Write-Output "Installed to: $InstallDir"
Write-Output "Next step: right-click the shortcut on your Desktop and choose 'Pin to taskbar'."
