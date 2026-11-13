@echo off
setlocal
cd /d "%~dp0Native"
where cl >nul 2>&1
if errorlevel 1 (
  echo Run from the x64 Native Tools Command Prompt for Visual Studio 2022.
  exit /b 1
)
cl /std:c++17 /nologo /LD /EHsc /O2 aircraft-control.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-aircraft-control-v10.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 aircraft-engine-audio.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-aircraft-engine-audio-v3.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 aircraft-parts.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-aircraft-parts-v2.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 aircraft-weapons.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-aircraft-weapons-v3.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 input-config.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-input-config-v2.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 inventory-render.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-inventory-render-v2.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 inventory-request.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-inventory-request-v1.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 inventory-editor.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-inventory-v1.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 layout-input.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-layout-input-v4.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 pipe-validation.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-pipe-validation-v2.dll || exit /b 1
cl /nologo /LD /EHsc /O2 native-validation.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-placement-v10.dll || exit /b 1
cl /nologo /LD /EHsc /O2 planner-validation.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-planner-validation-v3.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 player-camera.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-player-camera-v18.dll || exit /b 1
cl /nologo /LD /EHsc /O2 power-disconnect.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-power-disconnect-v1.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 quantity-dialog.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-quantity-dialog-v2.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 rail-coupling.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-rail-coupling-v2.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 rail-state.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-rail-state-v2.dll || exit /b 1
cl /nologo /LD /EHsc /std:c++17 /O2 save-dialogs.cpp /link user32.lib comdlg32.lib ole32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-save-dialogs-v2.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 scheduler.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-scheduler-v3.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 ship-engine-controls.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-ship-engine-controls-v1.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 sky-hauler-motion.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-sky-hauler-motion-v4.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 sky-hauler.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-sky-hauler-v1.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 stockpile-click.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-stockpile-click-v3.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 stockpile-tooltip.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-stockpile-tooltip-v2.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 track-validation.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-track-validation-v1.dll || exit /b 1
cl /std:c++17 /utf-8 /nologo /LD /EHsc /O2 vehicle-browser.cpp /link user32.lib gdi32.lib comctl32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-browser-v5.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 vehicle-rail.cpp /link user32.lib /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-rail-v4.dll || exit /b 1
cl /std:c++17 /nologo /LD /EHsc /O2 vehicle-native.cpp user32.lib /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll || exit /b 1
cl /nologo /LD /EHsc /O2 explorer-world.cpp /link /OUT:..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-world-v28.dll || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v10.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v16.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v19.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v20.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v21.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v22.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v24.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v25.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v26.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v27.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v29.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v3.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v40.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v41.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v42.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v43.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v44.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v46.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v47.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v48.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v52.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v53.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v54.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v56.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v58.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v61.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v62.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v63.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v67.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-vehicle-v66.dll >nul || exit /b 1
copy /y ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-world-v28.dll ..\Mods\FoxholeOfflineExplorer\Scripts\foxhole-world-v20.dll >nul || exit /b 1
echo Native sandbox build complete.
