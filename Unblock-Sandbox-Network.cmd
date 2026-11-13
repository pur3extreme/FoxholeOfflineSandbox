@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Network-Isolation.ps1" -Mode Disable
if errorlevel 1 (
 echo Firewall configuration failed. See the message above and Network-Isolation.log.
 pause
 exit /b 1
)
echo Sandbox network configuration updated.
pause
