$ErrorActionPreference = 'Stop'
$mo = Join-Path $PSScriptRoot 'locale\zh_CN\LC_MESSAGES\kdeconnect-plugins.mo'
$candidates = @('C:\Program Files\KDE Connect\bin\data\locale\zh_CN\LC_MESSAGES', (Join-Path $env:ProgramFiles 'KDE Connect\bin\data\locale\zh_CN\LC_MESSAGES')) | Select-Object -Unique
$targetDir = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $targetDir) { throw '未找到已安装的 KDE Connect 中文翻译目录。请确认已安装官方 Windows 版。' }
$target = Join-Path $targetDir 'kdeconnect-plugins.mo'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { throw '请右键以管理员身份运行 PowerShell，再执行本脚本（需要写入 Program Files）。' }
if (Test-Path $target) { Copy-Item $target "$target.before-kdeconnect-mesh" -Force }
Copy-Item $mo $target -Force
Write-Host '已更新 kdeconnect-plugins.mo。请完全退出并重新打开 KDE Connect。'
Write-Host '完整修复插件设置中漏用翻译域的两处文字需要从修改后的 kdeconnect-kde 源码重新构建。'
