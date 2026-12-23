# Windows Theme Toggle

One-click Light/Dark mode toggle pinned to your Windows taskbar.

Pure built-in Windows PowerShell 5.1. No third-party dependencies, no background process, no Explorer restart, no admin rights.

## Why this

- **Instant and complete, including the taskbar**: writes `AppsUseLightTheme` and `SystemUsesLightTheme`, then broadcasts `WM_SETTINGCHANGE` with `lParam = "ImmersiveColorSet"`. No Explorer restart, and your open File Explorer windows stay open.
- **Zero dependencies**: uses the Windows PowerShell 5.1 that ships with Windows 10 / 11. No PowerShell 7 (`pwsh`), Python, VBScript, or elevation required.
- **Runs and exits**: each click launches the script and finishes immediately. Nothing stays resident in memory.

## Install (pin to taskbar)

Run in PowerShell from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
```

The installer copies the script and icon to `%LOCALAPPDATA%\ThemeToggle` (a stable path, so moving the cloned repo or OneDrive Desktop sync won't break the shortcut) and creates `Toggle Theme.lnk` on your Desktop.

One last step has to be done by hand (Windows 11 blocks programmatic taskbar pinning):

> **Right-click `Toggle Theme.lnk` on your Desktop → Pin to taskbar**

Optional parameters:

```powershell
# Also add a Start Menu shortcut and assign a keyboard shortcut (Ctrl+Alt+D)
.\Install.ps1 -StartMenu -Hotkey "CTRL+ALT+D"
```

## Manual install (no installer script)

1. Copy `src\Toggle-Theme.ps1` to a stable folder, e.g. `C:\Tools\Toggle-Theme.ps1`.
2. Create a shortcut with this target:

   ```
   C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\Tools\Toggle-Theme.ps1"
   ```
3. Right-click the shortcut → **Properties → Change Icon** → pick `assets\theme-toggle.ico`.
4. Right-click the shortcut → **Pin to taskbar**.

## Command-line usage

```powershell
# Toggle between light and dark
powershell -NoProfile -ExecutionPolicy Bypass -File .\src\Toggle-Theme.ps1

# Force a specific mode
.\src\Toggle-Theme.ps1 -Mode Dark
.\src\Toggle-Theme.ps1 -Mode Light

# Show current state
.\src\Toggle-Theme.ps1 -Status
```

## How it works

1. Writes to `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize`:
   - `AppsUseLightTheme` — app theme (1 = light, 0 = dark)
   - `SystemUsesLightTheme` — system UI theme (taskbar, Start menu, Action Center)
2. Calls `SendMessageTimeout` to `HWND_BROADCAST` with `WM_SETTINGCHANGE (0x001A)` and `lParam = "ImmersiveColorSet"`.

   - Writing the registry values alone updates most apps, but on Windows 11 the taskbar can keep the old color.
   - Calling `rundll32 user32.dll,UpdatePerUserSystemParameters` alone was tested on Windows 11 and does not refresh the taskbar color. The `ImmersiveColorSet` broadcast does.

## Known limitations

- **Static taskbar icon**: the icon stays the half-dark/half-light circle rather than switching between sun and moon glyphs. Pinned taskbar shortcuts are cached copies, so reliable icon swapping isn't feasible without workarounds.
- **Already-open File Explorer windows**: on Windows 11, title bars of File Explorer windows that are already open may not repaint immediately (a Windows limitation shared by Microsoft's own PowerToys Light Switch). Newly opened windows follow the new theme. Whether third-party apps repaint live depends on each app.
- **Group Policy**: on domain-managed machines that enforce theme settings or restrict scripts, command-line `-ExecutionPolicy Bypass` may be overridden by policy.

## Uninstall

First right-click the taskbar icon and choose **Unpin from taskbar**, then run:

```powershell
.\Uninstall.ps1
```

It removes the Desktop/Start Menu shortcuts and the `%LOCALAPPDATA%\ThemeToggle` install folder, and leaves your current theme setting unchanged.

## License

MIT
