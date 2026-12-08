@echo off
rem Builds every native module the current scripts load (Foxhole Steam build 27156687).
rem Run from the x64 Native Tools Command Prompt for Visual Studio 2022.
call "%~dp0Native\Build-R3.cmd"
exit /b %errorlevel%
