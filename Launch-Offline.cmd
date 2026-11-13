@echo off
setlocal
rem Double-click defaults to the native explorer with building, camera toggles, and saves.
rem Bypass applies only to this helper process; system execution policy is unchanged.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Sandbox-Launcher.ps1" %*
set "ExplorerExit=%ERRORLEVEL%"
if not "%ExplorerExit%"=="0" (
    echo.
    echo Explorer launcher failed with exit code %ExplorerExit%.
    pause
)
exit /b %ExplorerExit%
