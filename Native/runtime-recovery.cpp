#include <windows.h>
#include <string_view>
#include <fstream>
#include <string>
#include <exception>
#include "explorer-build.h"
extern "C" __declspec(dllexport) LRESULT CALLBACK explorer_recover_hook(int code,WPARAM value,LPARAM parameter){
 if(code>=0&&value==PM_REMOVE){auto message=(MSG*)parameter;
  if(message&&message->message==WM_APP+0x312&&message->wParam==0x464f58){
   auto game=(uintptr_t)GetModuleHandleW(nullptr);auto scheduler=GetModuleHandleW(L"foxhole-scheduler-v3-r5.dll");
   auto prepare=scheduler?(unsigned char*)GetProcAddress(scheduler,"explorer_runtime_prepare"):nullptr;
   if(explorerBuildSupported(game)&&prepare&&prepare[0x3c]==0x48&&prepare[0x3d]==0x89&&prepare[0x3e]==0x1d){
    auto state=*(void**)(prepare+0x43+*(int32_t*)(prepare+0x3f));
    if(state){
     auto ue=GetModuleHandleW(L"UE4SS.dll");
     auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
     auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
     auto file=(void(*)(void*,std::string_view))GetProcAddress(ue,"?execute_file@Lua@LuaMadeSimple@RC@@QEBAXV?$basic_string_view@DU?$char_traits@D@std@@@std@@@Z");
     if(ctor&&dtor&&file){alignas(16) unsigned char lua[512]{};ctor(lua,state);
      char exe[MAX_PATH]{};GetModuleFileNameA(nullptr,exe,MAX_PATH);std::string directory(exe);directory=directory.substr(0,directory.find_last_of("\\/"))+"/Mods/FoxholeOfflineExplorer/Scripts/";
      try{file(lua,directory+"runtime-recovery.lua");}
      catch(const std::exception& e){std::ofstream(directory+"runtime-script-error.txt")<<e.what();}
      catch(...){OutputDebugStringW(L"Explorer one-shot recovery failed");}
      dtor(lua);
     }
    }
   }
  }
 }
 return CallNextHookEx(nullptr,code,value,parameter);
}

