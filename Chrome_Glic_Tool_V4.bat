@echo off
setlocal enabledelayedexpansion
:: 先切 UTF-8
chcp 65001 >nul
set "__USE_UTF8=1"

:: UTF-8 探测
for /f %%A in ('echo 测试') do set "__UTF8_OK=1"
if not defined __UTF8_OK (
    set "__USE_UTF8="
)

:: ⚠️ 只要要用 more / findstr 抽脚本，一定在 UTF-8 下做
if defined __USE_UTF8 (
    rem --- more / findstr / powershell 抽脚本都在这里 ---
) else (
    rem --- 不抽脚本，或者走备用逻辑 ---
    chcp 936 >nul
)

:: 1. 自动请求管理员权限
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"
if '%errorlevel%' NEQ '0' (
    echo 正在请求管理员权限...
    goto UACPrompt
) else ( goto gotAdmin )
:UACPrompt
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin_vbs"
    echo UAC.ShellExecute "%~s0", "", "", "runas", 1 >> "%temp%\getadmin_vbs"
    "%temp%\getadmin_vbs"
    exit /B
:gotAdmin
    if exist "%temp%\getadmin_vbs" ( del "%temp%\getadmin_vbs" )
    pushd "%CD%"
    CD /D "%~dp0"

:MENU
cls
echo ======================================================
echo          Chrome Glic AI + 语言管理工具 (V4 兼容版)
echo ======================================================
echo.
echo    [1] 开启 Glic 助手 + 切换英文环境 (en-US)
echo    [2] 关闭 Glic 助手 + 还原中文环境 (zh-CN)
echo    [3] 退出
echo.
echo ======================================================
set /p choice=请输入数字 [1-3] 并按回车: 

if "%choice%"=="1" ( set "TARGET=ENABLE" & goto EXECUTE )
if "%choice%"=="2" ( set "TARGET=RESTORE" & goto EXECUTE )
if "%choice%"=="3" ( exit )
goto MENU

:EXECUTE
echo.
echo 正在准备环境...

set "PS1_FILE=%temp%\glic_logic_v4.ps1"
if exist "%PS1_FILE%" del "%PS1_FILE%"

:: 提取脚本末尾的 PowerShell 逻辑
set "START_LINE="
for /f "tokens=1 delims=:" %%a in ('findstr /n "___PS_START___" "%~f0"') do set /a START_LINE=%%a
more +%START_LINE% "%~f0" > "%PS1_FILE%"

echo 正在执行 %TARGET% 操作...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1_FILE%" -Action "%TARGET%"

if exist "%PS1_FILE%" del "%PS1_FILE%"

echo.
echo 操作已完成！
pause
goto MENU

exit /b
___PS_START___
param([string]$Action)

# 兼容性改动：使用 if-else 代替三元运算符
if ($Action -eq "ENABLE") {
    $glicVal  = "true"
    $country  = "us"
    $locale   = "en-US"
    $accept   = "en-US,en"
} else {
    $glicVal  = "false"
    $country  = "cn"
    $locale   = "zh-CN"
    $accept   = "zh-CN,zh"
}

$userDataBase = "$env:LOCALAPPDATA\Google"
$chromePaths = @("Chrome\User Data", "Chrome SxS\User Data", "Chrome Dev\User Data", "Chrome Beta\User Data")

Write-Host "1. 正在尝试关闭 Chrome 进程..." -ForegroundColor Cyan
$procs = Get-Process chrome -ErrorAction SilentlyContinue
$exePaths = @()
if ($procs) {
    foreach ($p in $procs) {
        try { $exePaths += $p.Path; Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch {}
    }
    Start-Sleep -Seconds 2
}

foreach ($sub in $chromePaths) {
    $fullPath = Join-Path $userDataBase $sub
    if (-not (Test-Path $fullPath)) { continue }
    
    Write-Host "正在处理: $fullPath" -ForegroundColor Yellow
    
    $lsFile = Join-Path $fullPath "Local State"
    if (Test-Path $lsFile) {
        try {
            $raw = Get-Content $lsFile -Raw -Encoding UTF8
            $raw = $raw -replace '"is_glic_eligible"\s*:\s*(true|false)', ('"is_glic_eligible":' + $glicVal)
            $json = $raw | ConvertFrom-Json
            $json.variations_country = $country
            if ($json.variations_permanent_consistency_country) {
                $json.variations_permanent_consistency_country[1] = $country
            }
            if (-not $json.intl) { 
                $json | Add-Member -MemberType NoteProperty -Name "intl" -Value @{app_locale=$locale} 
            } else { 
                $json.intl.app_locale = $locale 
            }
            $json | ConvertTo-Json -Depth 100 -Compress | Out-File $lsFile -Encoding UTF8
        } catch { Write-Host "警告: Local State 处理失败" -ForegroundColor Red }
    }
    
    $profiles = Get-ChildItem -Path $fullPath -Directory | Where-Object { $_.Name -eq "Default" -or $_.Name -like "Profile*" }
    foreach ($prof in $profiles) {
        $prefFile = Join-Path $prof.FullName "Preferences"
        if (Test-Path $prefFile) {
            try {
                $pJson = Get-Content $prefFile -Raw -Encoding UTF8 | ConvertFrom-Json
                if (-not $pJson.intl) { $pJson | Add-Member -MemberType NoteProperty -Name "intl" -Value @{} }
                $pJson.intl.accept_languages = $accept
                $pJson.intl.selected_languages = $accept
                $pJson | ConvertTo-Json -Depth 100 -Compress | Out-File $prefFile -Encoding UTF8
            } catch { Write-Host "警告: Profile $($prof.Name) 处理失败" -ForegroundColor Red }
        }
    }
}

if ($exePaths) {
    Write-Host "2. 正在重启 Chrome..." -ForegroundColor Cyan
    $exePaths | Select-Object -Unique | ForEach-Object { if ($_) { Start-Process $_ } }
}