# Windows Theme Toggle

在 Windows 任务栏一键切换系统亮色 / 深色模式的小工具。**零第三方依赖、不常驻后台、不重启资源管理器。**

One-click Light/Dark mode toggle pinned to your Windows taskbar. Pure built-in Windows PowerShell 5.1, no tray process, no Explorer restart, no admin rights.

## 为什么用它

- **即时生效，连任务栏一起变色**：写入 `AppsUseLightTheme` 与 `SystemUsesLightTheme` 后广播 `WM_SETTINGCHANGE`（`lParam = "ImmersiveColorSet"`），不需要重启 Explorer，已打开的文件夹窗口也不会被关掉。
- **零依赖**：只用 Windows 10 / 11 自带的 Windows PowerShell 5.1。不需要 PowerShell 7 (`pwsh`)、Python、VBScript 或管理员权限。
- **不占后台**：点击运行完就退出，没有常驻托盘进程，平时也不占内存。

## 快速安装（固定到任务栏）

在 PowerShell 里执行（或在仓库文件夹里右键 `Install.ps1` 用 PowerShell 运行）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
```

安装脚本会把文件复制到 `%LOCALAPPDATA%\ThemeToggle`（固定路径，避免桌面 OneDrive 同步或移动仓库导致快捷方式失效），并在桌面创建 `Toggle Theme.lnk`。

然后手动做最后一步：

> **右键桌面上的 `Toggle Theme.lnk` → 固定到任务栏**

（Windows 11 限制第三方程序自动固定到任务栏，所以这一步由你自己点一下最稳妥。）

可选参数：

```powershell
# 同时放到开始菜单，并绑定快捷键 Ctrl+Alt+D
.\Install.ps1 -StartMenu -Hotkey "CTRL+ALT+D"
```

## 手动安装（不用脚本）

1. 把 `src\Toggle-Theme.ps1` 放到一个固定目录，例如 `C:\Tools\Toggle-Theme.ps1`。
2. 新建快捷方式，目标填：

   ```
   C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\Tools\Toggle-Theme.ps1"
   ```
3. 快捷方式「属性 → 更改图标」选择 `assets\theme-toggle.ico`。
4. 右键快捷方式 → 固定到任务栏。

## 命令行用法

```powershell
# 切换
powershell -NoProfile -ExecutionPolicy Bypass -File .\src\Toggle-Theme.ps1
# 强制深色 / 强制浅色
.\src\Toggle-Theme.ps1 -Mode Dark
.\src\Toggle-Theme.ps1 -Mode Light
# 查看当前状态
.\src\Toggle-Theme.ps1 -Status
```

## 原理

1. 修改注册表键 `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize`：
   - `AppsUseLightTheme`：应用主题（1 亮 / 0 暗）
   - `SystemUsesLightTheme`：系统界面主题，包括任务栏、开始菜单、操作中心
2. 通过 `SendMessageTimeout` 向 `HWND_BROADCAST` 发送 `WM_SETTINGCHANGE (0x001A)`，`lParam` 为 `"ImmersiveColorSet"`。
   - 只写注册表不广播：部分应用会变色，但 Windows 11 任务栏可能保留原配色。
   - 只调用 `rundll32 user32.dll,UpdatePerUserSystemParameters`：实测在 Windows 11 上不足以刷新任务栏配色。

## 已知限制

- **任务栏图标是静态的**：图标固定为半黑半白圆，不会随亮暗状态自动变成太阳/月亮。任务栏固定的是快捷方式副本，自动换图标不可靠，故不做。
- **已打开的文件夹窗口**：部分已打开的 File Explorer 窗口标题栏在 Windows 11 上不会立即重绘（这是 Windows 自身限制，微软 PowerToys Light Switch 也有同样表现）；新打开的窗口会正常应用新主题。第三方应用是否立即跟随取决于该应用自身实现。
- **组策略**：如果电脑被域策略强制锁定主题或禁用脚本执行，命令行 `-ExecutionPolicy Bypass` 可能无法覆盖组策略。

## 卸载

先右键任务栏图标选择「从任务栏取消固定」，然后运行：

```powershell
.\Uninstall.ps1
```

它会删除桌面/开始菜单快捷方式与 `%LOCALAPPDATA%\ThemeToggle` 安装目录，不会改动注册表其他设置。

## License

MIT
