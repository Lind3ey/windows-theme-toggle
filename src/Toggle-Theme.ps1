param(
    [ValidateSet('Toggle', 'Dark', 'Light')]
    [string]$Mode = 'Toggle',

    [switch]$Status
)

$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$curApps = (Get-ItemProperty -Path $key -Name AppsUseLightTheme -ErrorAction Stop).AppsUseLightTheme
$curSystem = (Get-ItemProperty -Path $key -Name SystemUsesLightTheme -ErrorAction Stop).SystemUsesLightTheme

if ($Status) {
    $appsState = if ($curApps -eq 1) { 'light' } else { 'dark' }
    $sysState = if ($curSystem -eq 1) { 'light' } else { 'dark' }
    Write-Output ("Apps=" + $appsState + " System=" + $sysState)
    return
}

$targetLight = $null
if ($Mode -eq 'Dark') {
    $targetLight = 0
} elseif ($Mode -eq 'Light') {
    $targetLight = 1
} else {
    $targetLight = if ($curApps -eq 1) { 0 } else { 1 }
}

Set-ItemProperty -Path $key -Name AppsUseLightTheme -Value $targetLight -Type DWord
Set-ItemProperty -Path $key -Name SystemUsesLightTheme -Value $targetLight -Type DWord

$src = @"
using System;
using System.Runtime.InteropServices;
public static class ThemeNotify {
    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam, string lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);
}
"@
if (-not ('ThemeNotify' -as [type])) {
    Add-Type -TypeDefinition $src
}

$r = [UIntPtr]::Zero
[ThemeNotify]::SendMessageTimeout([IntPtr]0xFFFF, 0x001A, [UIntPtr]::Zero, 'ImmersiveColorSet', 2, 3000, [ref]$r) | Out-Null
