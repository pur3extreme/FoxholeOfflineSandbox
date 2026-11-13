# Foxhole Offline Sandbox

Build on Windows from the **x64 Native Tools Command Prompt for Visual Studio 2022**. Install the Desktop development with C++ workload and Windows SDK, then run:

```bat
Build-Source.cmd
```

The script builds the native DLLs into the mod's Scripts directory. Historical vehicle and world DLL names are generated from the available current source. This is a compatibility build, and those substitutions require in-game verification.

To run locally, download UE4SS v3.0.1 from its official release and extract it into `runtime/UE4SS_v3.0.1` so it contains UE4SS.dll, dwmapi.dll and UE4SS-settings.ini. Install the official x64 Visual C++ Redistributable. Double-click `Launch-Offline.cmd` outside the Foxhole installation. The launcher checks the pinned Foxhole executable and creates a separate client.

- [UE4SS v3.0.1](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v3.0.1)
- [Microsoft Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe)

The game, redistributables, compiled files and loading-screen PAK are external to this source tree.
