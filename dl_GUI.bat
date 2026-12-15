@echo off
chcp 65001 >nul
setlocal EnableExtensions
cd /d "%~dp0"

rem 先將常見的 Deno 安裝位置加入 PATH
set "PATH=%USERPROFILE%\.deno\bin;%LOCALAPPDATA%\Microsoft\WinGet\Links;%PATH%"

where deno >nul 2>&1
if errorlevel 1 (
    echo 未偵測到 Deno，正在嘗試自動安裝...
    call :install_deno
    if errorlevel 1 (
        echo.
        echo 無法自動安裝 Deno，請手動執行：
        echo   winget install --id DenoLand.Deno -e --accept-source-agreements --accept-package-agreements
        pause
        exit /b 1
    )
)

if "%1"=="h" goto begin
start /min cmd /c "%~nx0" h & exit /b
:begin
PowerShell.exe -NoProfile -WindowStyle Hidden -STA -ExecutionPolicy Bypass -File ".\dl_ost_gui.ps1"
exit /b

:install_deno
where winget >nul 2>&1
if not errorlevel 1 (
    echo 使用 winget 安裝 Deno...
    winget install --id DenoLand.Deno -e --source winget --accept-source-agreements --accept-package-agreements --silent
    set "PATH=%USERPROFILE%\.deno\bin;%LOCALAPPDATA%\Microsoft\WinGet\Links;%PATH%"
    where deno >nul 2>&1
    if not errorlevel 1 exit /b 0
)
echo winget 無法安裝 Deno，改用官方安裝程式...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "irm https://deno.land/install.ps1 | iex"
set "PATH=%USERPROFILE%\.deno\bin;%LOCALAPPDATA%\Microsoft\WinGet\Links;%PATH%"
where deno >nul 2>&1
if errorlevel 1 exit /b 1
exit /b 0
