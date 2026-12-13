@echo off
rem Builds every native module the current scripts load (Foxhole Steam build 27293478).
rem Run from the x64 Native Tools Command Prompt for Visual Studio 2022.
call "%~dp0Native\Build-R4.cmd"
exit /b %errorlevel%
