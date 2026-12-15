@echo off
rem Builds every native module the current scripts load (Foxhole Steam build 27386789).
rem Run from the x64 Native Tools Command Prompt for Visual Studio 2022.
call "%~dp0Native\Build-R5.cmd"
exit /b %errorlevel%
