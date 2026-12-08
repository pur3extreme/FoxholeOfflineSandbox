@echo off
rem Native modules for Foxhole Steam build 27156687 (see explorer-build.h).
rem Every DLL gets an "-r3" name so binaries built for an earlier game build are
rem never loaded by the current scripts. Version names map 1:1 to "<name>-r3.dll";
rem the vehicle module keeps one copy per old version name, as before, because
rem input-config treats the v19/v22 copies (physical keys) differently.
setlocal
where cl >nul 2>&1 || call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
where cl >nul 2>&1 || (echo Run from the x64 Native Tools Command Prompt for Visual Studio 2022.& exit /b 1)
pushd "%~dp0"
if not exist build-r3 mkdir build-r3
set "OUT=..\Mods\FoxholeOfflineExplorer\Scripts"
set "CLFLAGS=/std:c++17 /nologo /LD /EHsc /O2 /W1 /Fobuild-r3\"
call :one aircraft-control.cpp aircraft-control-v10 user32.lib || goto fail
call :one aircraft-camera-input.cpp aircraft-camera-input-v2 || goto fail
call :one aircraft-mouse.cpp aircraft-mouse-v1 || goto fail
call :one aircraft-engine-audio.cpp aircraft-engine-audio-v3 || goto fail
call :one aircraft-parts.cpp aircraft-parts-v2 user32.lib || goto fail
call :one aircraft-weapons.cpp aircraft-weapons-v3 || goto fail
call :one bunker-ai.cpp bunker-ai-v5 || goto fail
call :one bunker-ai-targeting.cpp bunker-ai-targeting-v1 || goto fail
call :one bunker-ai-guns.cpp bunker-ai-guns-v1 || goto fail
call :one bunker-ai-animation.cpp bunker-ai-animation-v2 || goto fail
call :one friendly-fire-message.cpp friendly-fire-message-v1 || goto fail
call :one damage-blocked.cpp damage-blocked-v1 || goto fail
call :one day-night.cpp day-night-v3 || goto fail
call :one ai-ranges.cpp ai-ranges-v11 || goto fail
call :one input-config.cpp input-config-v2 user32.lib || goto fail
call :one inventory-render.cpp inventory-render-v2 user32.lib || goto fail
call :one inventory-request.cpp inventory-request-v1 user32.lib || goto fail
call :one inventory-editor.cpp inventory-v1 user32.lib || goto fail
call :one layout-input.cpp layout-input-v4 user32.lib || goto fail
call :one pipe-validation.cpp pipe-validation-v2 || goto fail
call :one native-validation.cpp placement-v10 user32.lib || goto fail
call :one planner-validation.cpp planner-validation-v3 || goto fail
call :one player-camera.cpp player-camera-v42 user32.lib || goto fail
call :one gunner-aim-input.cpp gunner-aim-input-v1 user32.lib || goto fail
call :one power-disconnect.cpp power-disconnect-v1 || goto fail
call :one quantity-dialog.cpp quantity-dialog-v2 user32.lib || goto fail
call :one rail-coupling.cpp rail-coupling-v2 || goto fail
call :one rail-state.cpp rail-state-v2 || goto fail
call :one save-dialogs.cpp save-dialogs-v2 "user32.lib comdlg32.lib ole32.lib" || goto fail
call :one scheduler.cpp scheduler-v3 user32.lib || goto fail
call :one ship-engine-controls.cpp ship-engine-controls-v1 || goto fail
call :one sky-hauler-motion.cpp sky-hauler-motion-v4 user32.lib || goto fail
call :one sky-hauler.cpp sky-hauler-v1 user32.lib || goto fail
call :one stockpile-click.cpp stockpile-click-v3 user32.lib || goto fail
call :one tank-aa-mode.cpp tank-aa-mode-v4 || goto fail
call :one stockpile-tooltip.cpp stockpile-tooltip-v3 user32.lib || goto fail
call :one track-validation.cpp track-validation-v1 || goto fail
call :one vehicle-rail.cpp vehicle-rail-v4 user32.lib || goto fail
call :one explorer-world.cpp world-v28 || goto fail
copy /y "%OUT%\foxhole-world-v28-r3.dll" "%OUT%\foxhole-world-v20-r3.dll" >nul || goto fail
cl %CLFLAGS% /utf-8 vehicle-browser.cpp /link user32.lib gdi32.lib comctl32.lib /IMPLIB:build-r3\vehicle-browser.lib /OUT:%OUT%\foxhole-vehicle-browser-v6-r3.dll || goto fail
call :one vehicle-native.cpp vehicle-v68 user32.lib || goto fail
for %%v in (3 10 16 19 20 21 22 24 25 26 27 29 40 41 42 43 44 46 47 48 52 53 54 56 58 62 63 66 67) do copy /y "%OUT%\foxhole-vehicle-v68-r3.dll" "%OUT%\foxhole-vehicle-v%%v-r3.dll" >nul || goto fail
popd
echo Native r3 build complete.
exit /b 0
:one
cl %CLFLAGS% %1 /link %~3 /IMPLIB:build-r3\%~n1.lib /OUT:%OUT%\foxhole-%2-r3.dll
exit /b %errorlevel%
:fail
popd
echo Native r3 build FAILED.
exit /b 1
