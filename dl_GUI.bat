@echo off
cd /d "%~dp0"
if "%1"=="h" goto begin
start /min cmd /c "%~nx0" h & exit
:begin
PowerShell.exe -NoProfile -WindowStyle Hidden -STA -ExecutionPolicy Bypass -File ".\dl_ost_gui.ps1"
