# PC 端插件设置汉化（KDE Connect 26.04.2 Windows）

## 结果

本目录用于把官方 KDE Connect for Windows 26.04.2 的英文插件列表和插件设置页汉化为简体中文。已在本机安装验证，真实安装版截图见 `../verification/pc-plugin-settings-zh-installed.png`：请见截图：右侧插件名称和说明为中文，左侧/右侧“插件设置”也是中文。

## 英文来源与处理

- 右侧列表名称与说明来自插件的 `KPluginMetaData`。它在官方 26.04.2 的插件 DLL 中以 **CBOR** 形式嵌入，虽然源码 JSON 有 `Name[zh_CN]` / `Description[zh_CN]`，但在这个 Windows 环境实际返回英文基础字段。
- `localize_plugins.py` 读取每个 `kdeconnect_*.dll`，在 CBOR 中定位基础 `Name` 与 `Description` 文本，原位替换为中文；因 CBOR 长度头、资源偏移和 PE 大小保持不变，中文后补空格到原字节长度。**不修改机器码**。每个 DLL 有两份元数据副本（原图像/资源），脚本全部替换；替换报告见 `patch-report.txt`。
- `plugin_names_zh.json` 是 30 个插件的精简中文名称/说明映射；当前安装存在的 26 个插件全部匹配成功（Ping 保留通用名称）。名称受原文字节长度约束的用了较短译名，例如 Sync Contacts → 联系人、Send remote mouse input → 远程鼠标输入。
- 插件设置页 UI 的 .mo：使用上游 `po/zh_CN/kdeconnect-plugins.po`（91 条中文）编译的 `kdeconnect-plugins.mo`，比原安装版多两条；当前安装的 6 个 `*_config.qml` 里的全部 `i18n` 字符串在此 mo 中都有非空译文，没有其他可见硬编码英文。`findthisdevice` 的 QML 配置页在 26.04.2 安装版中未单独安装；master 源码的两处 `i18n` → `i18nd` 修复在 `../patches/kdeconnect-kde-zh.patch`，供以后重建使用。

## 安装器

GitHub Releases 中的 `KDEConnect-26.04.2-zh-CN-Setup.exe`

- Inno Setup 7 构建，简体中文界面。
- 内嵌官方 KDE Connect 26.04.2 安装器（来源 https://download.kde.org/stable/release-service/26.04.2/windows/kdeconnect-kde-windows-cl-msvc2022-x86_64.exe ；SHA-256 `35717dec80f155ad9143961921493f2764b3d185060aed403e3603dab536f768`，已校验）。
- 流程：短暂停止 KDE Connect 相关进程 → 以 `/S` 静默运行官方安装器 → 再停止 KDE 进程 → 覆盖 `payload`（26 个 DLL + `kdeconnect-plugins.mo`）→ 校验中文存在且基础英文不存在 → 启动 kdeconnect-indicator。配对/配置保存在用户目录，不删。
- 不创建自己的卸载项（`Uninstallable=no`），所以安装后只有一个官方 KDE Connect 26.04.2 应用，卸载仍走官方入口。没有留下第二个应用或旧副本。
- 在本机运行结果：`C:\ProgramData\KDEConnect-zh-install.log` 记录 `official exit=0`、`payload applied and verified`、`SUCCESS`；实际安装文件 `C:\Program Files\KDE Connect\bin\kdeconnect\kdeconnect_clipboard.dll` 中中文存在、英文基础字段不存在。之后用已安装的 `kdeconnect-app.exe` 打开“插件设置”截图确认。

注意：安装器面向 **KDE Connect 26.04.2 x64**；内嵌官方安装器，所以网络可用时会先重新安装该版本。如果未来官方更新到新版，本汉化安装器会把基础版回退到 26.04.2（payload 与该版匹配），需要重新适配新版。

## 文件

- `localize_plugins.py`：对安装目录中的插件 DLL 做 CBOR 元数据原位汉化（需要 Python 3）。
- `plugin_names_zh.json`：英文基础名/说明与中文对照表。
- `patch-report.txt`：26 个插件替换结果。
- `payload/bin/kdeconnect/*.dll`：已汉化的 26 个插件（可直接覆盖安装目录中同名文件）。
- `payload/bin/data/locale/zh_CN/LC_MESSAGES/kdeconnect-plugins.mo`：更新后的中文消息目录。
- `installer/install-localize.ps1`：安装器执行的实际安装脚本（UTF-8 BOM，兼容 Windows PowerShell 5.1；不直接双击，由 Inno 调用）。
- `installer/KDEConnect-zh.iss`：Inno Setup 工程脚本。
- `installer/安装说明.txt`、`installer/icon.ico`、`installer/GPL-2.0-or-later.txt`。

## 重建步骤

1. 下载官方 KDE Connect 26.04.2 安装器，放到仓库根目录的上一级 `..\downloads\pc-install\kdeconnect-26.04.2-official.exe`（与 `KDEConnect-zh.iss` 里的相对路径一致），并校验 SHA-256。
2. 将已安装的 26.04.2 原始 `bin/kdeconnect` 作为 `localize_plugins.py --source ... --out payload/bin/kdeconnect --report ...` 的输入（或者在干净官方安装目录运行）。`--map plugin_names_zh.json`。
3. 把新的 kdeconnect-plugins.mo 放到 `payload/bin/data/locale/zh_CN/LC_MESSAGES/`。
4. 安装 Inno Setup 7（或 ISCC 6.3+），在仓库根目录执行 `ISCC.exe pc-localization\installer\KDEConnect-zh.iss`，产物在 `installer/output/`。
5. 以管理员运行生成的 Setup 进行安装；或解压/调用脚本时传入 `-PayloadDir ... -OfficialInstaller ... [-SkipOfficialInstall] [-NoRestart]`。

许可证：KDE Connect 为 GPL-2.0-or-later；本目录的修改脚本和安装器脚本沿用 GPL-2.0-or-later。完整许可文本见仓库根目录的 `LICENSE` 与 `third_party/KDEConnect-COPYING.txt`。
