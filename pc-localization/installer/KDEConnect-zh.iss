; KDE Connect 26.04.2 Simplified Chinese overlay installer (Inno Setup 7)
#define AppVersion "26.04.2"
#define PayloadRoot ".."
[Setup]
AppId={{8F8F8D76-5CE0-4BD8-8753-KDECONNECTZH}}
AppName=KDE Connect 简体中文汉化版
AppVersion={#AppVersion}
AppVerName=KDE Connect 简体中文汉化版 {#AppVersion}
AppPublisher=KDE Connect 社区汉化（非官方修改）
AppPublisherURL=https://kdeconnect.kde.org/
VersionInfoVersion=26.4.2.0
VersionInfoDescription=KDE Connect 简体中文汉化安装程序
DefaultDirName={autopf}\KDE Connect
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableWelcomePage=no
Uninstallable=no
CreateAppDir=no
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=output
OutputBaseFilename=KDEConnect-26.04.2-zh-CN-Setup
Compression=lzma2/fast
SolidCompression=no
SetupIconFile=icon.ico
WizardStyle=modern
SetupLogging=yes
InfoBeforeFile=安装说明.txt
[Languages]
Name: "chinesesimp"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"
[Files]
Source: "..\..\..\downloads\pc-install\kdeconnect-26.04.2-official.exe"; DestDir: "{tmp}"; DestName: "kdeconnect-26.04.2-official.exe"; Flags: deleteafterinstall nocompression
Source: "..\payload\*"; DestDir: "{tmp}\payload"; Flags: recursesubdirs createallsubdirs deleteafterinstall
Source: "install-localize.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall
[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
  ScriptPath: String;
  Params: String;
begin
  if CurStep = ssPostInstall then
  begin
    ScriptPath := ExpandConstant('{tmp}\install-localize.ps1');
    Params := '-NoProfile -ExecutionPolicy Bypass -File "' + ScriptPath + '" -PayloadDir "' + ExpandConstant('{tmp}\payload') + '" -OfficialInstaller "' + ExpandConstant('{tmp}\kdeconnect-26.04.2-official.exe') + '"';
    if (not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), Params, '', SW_HIDE, ewWaitUntilTerminated, ResultCode)) or (ResultCode <> 0) then
    begin
      MsgBox('汉化应用失败。请查看 C:\ProgramData\KDEConnect-zh-install.log。' + #13#10 + '官方 KDE Connect 可能已被重新安装，请重新运行此汉化安装程序。', mbError, MB_OK);
    end;
  end;
end;
