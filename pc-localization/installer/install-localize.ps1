param(
    [Parameter(Mandatory=$true)][string]$PayloadDir,
    [Parameter(Mandatory=$true)][string]$OfficialInstaller,
    [string]$InstallDir = '',
    [switch]$SkipOfficialInstall,
    [switch]$NoRestart
)
$ErrorActionPreference = 'Stop'
$log = Join-Path $env:ProgramData 'KDEConnect-zh-install.log'
function Log([string]$m) { Add-Content -LiteralPath $log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss ') + $m) -Encoding UTF8 }
try {
    Log '=== start ==='
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw '需要管理员权限' }
    if (-not $InstallDir) { $pf64 = $env:ProgramW6432; if (-not $pf64) { $pf64 = $env:ProgramFiles }; $InstallDir = Join-Path $pf64 'KDE Connect' }
    if (-not (Test-Path (Join-Path $PayloadDir 'bin\kdeconnect\kdeconnect_clipboard.dll'))) { throw '汉化文件不完整' }
    if (-not $SkipOfficialInstall -and -not (Test-Path $OfficialInstaller)) { throw '找不到官方基础安装包' }
    $meshProcs = @(Get-Process -Name KdeConnectMesh -ErrorAction SilentlyContinue)
    $meshPath = ''
    if ($meshProcs.Count -gt 0) { $meshPath = $meshProcs[0].Path }
    Log ('meshWasRunning=' + ($meshProcs.Count -gt 0) + ' meshPath=' + $meshPath)
    foreach ($name in @('KdeConnectMesh','kdeconnect-app','kdeconnect-indicator','kdeconnectd')) {
        Get-Process -Name $name -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Milliseconds 1200
    if (-not $SkipOfficialInstall) {
        Log 'installing official base 26.04.2 silently'
        $p = Start-Process -FilePath $OfficialInstaller -ArgumentList '/S' -PassThru -Wait
        Log ('official exit=' + $p.ExitCode)
        if ($p.ExitCode -ne 0) { throw ('官方基础安装失败，退出码 ' + $p.ExitCode) }
        Start-Sleep -Milliseconds 1200
        foreach ($name in @('kdeconnect-app','kdeconnect-indicator','kdeconnectd')) {
            Get-Process -Name $name -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        }
        Start-Sleep -Milliseconds 1200
    }
    $baseExe = Join-Path $InstallDir 'bin\kdeconnect-indicator.exe'
    if (-not (Test-Path -LiteralPath $baseExe)) { throw ('找不到已安装的 KDE Connect：' + $InstallDir) }
    Copy-Item -Path (Join-Path $PayloadDir '*') -Destination $InstallDir -Recurse -Force
    $verify = [Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes((Join-Path $InstallDir 'bin\kdeconnect\kdeconnect_clipboard.dll')))
    if (-not $verify.Contains('剪贴板同步')) { throw '汉化元数据校验失败' }
    if ($verify.Contains('Clipboard synchronization')) { throw '英文元数据仍存在，汉化未生效' }
    Log 'payload applied and verified'
    if (-not $NoRestart) {
        if ($meshPath -and (Test-Path -LiteralPath $meshPath)) {
            Start-Process -FilePath $meshPath -ArgumentList '--silent' | Out-Null
            Log 'restarted KdeConnectMesh'
        } else {
            $indicator = Join-Path $InstallDir 'bin\kdeconnect-indicator.exe'
            Start-Process -FilePath $indicator | Out-Null
            Log 'started kdeconnect-indicator'
        }
    }
    Log 'SUCCESS'
    exit 0
} catch {
    Log ('ERROR ' + $_.Exception.Message)
    exit 1
}