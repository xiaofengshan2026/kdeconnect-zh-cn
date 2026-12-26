# KDE Connect 简体中文汉化版（Windows）

KDE Connect for Windows 26.04.2（x64）的**非官方简体中文汉化**：把官方 26.04.2 中仍显示英文的插件列表名称/说明和插件设置页，汉化为简体中文。

> 本仓库仅包含 **Windows PC 汉化**相关内容，不包含 Android 版。

![插件设置页汉化效果](verification/pc-plugin-settings-zh-installed.png)

## 下载

- **KDEConnect-26.04.2-zh-CN-Setup.exe** — 在 [Releases](https://github.com/xiaofengshan2026/kdeconnect-zh-cn/releases/latest) 页下载（v1.0.0）
- SHA-256：`18988661f109e89f41c6f3638236459656ad9da4f1fe0e8f2ab6f4729448021c`

## 安装

1. 下载并运行 `KDEConnect-26.04.2-zh-CN-Setup.exe`（需要管理员权限）。
2. 安装程序会先静默安装/重装官方 KDE Connect 26.04.2（内嵌官方安装包，构建时已校验 SHA-256），然后覆盖 26 个汉化插件 DLL 和 `kdeconnect-plugins.mo`。
3. 安装程序会校验中文已生效、英文基础字段已消失；完成后自动启动 KDE Connect。

- 汉化安装包不创建自己的卸载项（`Uninstallable=no`）：安装后只有一个官方 KDE Connect 26.04.2 应用，卸载仍走官方入口。
- KDE Connect 的配对和设置保存在用户配置目录，不会因安装汉化而被删除。
- 静默安装：`KDEConnect-26.04.2-zh-CN-Setup.exe /VERYSILENT`

⚠️ 安装包面向 **KDE Connect 26.04.2 x64**，汉化 payload 与该版本二进制匹配。若官方以后更新版本，请等适配后再安装；运行本安装包会把基础版装回 26.04.2。

## 汉化做了什么

- **插件列表**：26 个插件 DLL 内的 `KPluginMetaData`（CBOR）基础 `Name` / `Description` 按字节原位替换为简体中文（保持原字节长度，不足补空格；PE 大小和机器码不变）。
- **插件设置页**：更新 `kdeconnect-plugins.mo`（使用上游 `zh_CN` 的 91 条翻译，比原安装版多两条）。
- **翻译域修复补丁**：`patches/kdeconnect-kde-zh.patch` 修复 `findthisdevice` 配置页两处漏用 `kdeconnect-plugins` 翻译域的问题（供从 KDE 源码重建时使用）。

## 仓库结构

| 路径 | 说明 |
|---|---|
| `pc-localization/` | 汉化脚本、名称对照表、汉化后的 26 个插件 DLL、`.mo`、Inno Setup 安装器脚本与实际执行的 `install-localize.ps1` |
| `kdeconnect-kde-zh/` | 编译好的 `kdeconnect-plugins.mo` 与可选安装脚本 `apply.ps1` |
| `patches/kdeconnect-kde-zh.patch` | KDE Connect 桌面源码翻译域修复补丁 |
| `verification/` | 验证记录、安装日志与汉化前后截图 |
| `third_party/KDEConnect-COPYING.txt` | 上游 KDE Connect 许可证 |

## 从源码重建

1. 下载官方 KDE Connect 26.04.2 安装器，放到仓库根目录的上一级 `..\downloads\pc-install\kdeconnect-26.04.2-official.exe`（与 `KDEConnect-zh.iss` 里的相对路径一致），并校验 SHA-256：`35717dec80f155ad9143961921493f2764b3d185060aed403e3603dab536f768`。
2. 把官方 26.04.2 已安装的 `bin/kdeconnect` 原始 DLL 作为输入：
   `python pc-localization/localize_plugins.py --source "<官方安装目录>/bin/kdeconnect" --out pc-localization/payload/bin/kdeconnect --report pc-localization/patch-report.txt --map pc-localization/plugin_names_zh.json`
3. 把 `kdeconnect-plugins.mo` 放到 `pc-localization/payload/bin/data/locale/zh_CN/LC_MESSAGES/`。
4. 安装 Inno Setup 7（或 ISCC 6.3+），在仓库根目录执行 `ISCC.exe pc-localization\installer\KDEConnect-zh.iss`，产物在 `pc-localization/installer/output/`。
5. 以管理员运行生成的 Setup，或调用 `install-localize.ps1 -PayloadDir ... -OfficialInstaller ... [-SkipOfficialInstall] [-NoRestart]`。

更多细节见 [`pc-localization/README.md`](pc-localization/README.md)。

## 验证

见 [`verification/README.md`](verification/README.md)：

- 汉化前：`verification/pc-plugin-settings-zh.png`
- 汉化后（实际安装版）：`verification/pc-plugin-settings-zh-installed.png`
- 安装日志：`verification/pc-install.log`（`official exit=0` → `payload applied and verified` → `SUCCESS`）

## 许可证

KDE Connect 为 **GPL-2.0-or-later**。本仓库的修改脚本与安装器脚本沿用 GPL-2.0-or-later；详见 [LICENSE](LICENSE) 和 [third_party/KDEConnect-COPYING.txt](third_party/KDEConnect-COPYING.txt)。KDE Connect 版权归其上游作者所有；本项目为非官方汉化，与 KDE 项目无关。
