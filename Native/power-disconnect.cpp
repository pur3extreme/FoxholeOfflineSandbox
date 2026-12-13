#include "explorer-build.h"
#include <windows.h>
#include <cstdint>
#include <cstring>
struct Bridge {
 alignas(16) unsigned char lua[512]{};
 void(*ctor)(void*,void*);void(*dtor)(void*);int64_t(*integer)(void*,int);void(*push)(void*,int64_t);
 Bridge(void* L){auto m=GetModuleHandleW(L"UE4SS.dll");
 ctor=(decltype(ctor))GetProcAddress(m,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");dtor=(decltype(dtor))GetProcAddress(m,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");integer=(decltype(integer))GetProcAddress(m,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");push=(decltype(push))GetProcAddress(m,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
 if(ctor&&dtor&&integer&&push)ctor(lua,L);else ctor=nullptr;}
 ~Bridge(){if(ctor)dtor(lua);}
};
namespace {
 using Reset=void(*)(void*,void*);Reset original=nullptr;
 unsigned char* world=nullptr;unsigned char* controller=nullptr;int controllerIndex=0;
 void* volatile pending=nullptr;
 bool scoped(void* pc){
  __try{return pc==controller&&world&&controller&&controller[0xf0]==3&&*(int*)(controller+0xc)==controllerIndex&&!*(void**)(world+0x38);}
  __except(EXCEPTION_EXECUTE_HANDLER){return false;}
 }
 void reset(void* pc,void* actor){
  if(actor&&scoped(pc))InterlockedExchangePointer(&pending,actor);
  original(pc,actor);
 }
}
extern "C" __declspec(dllexport) int install_disconnect(void* L){
 Bridge b(L);if(!b.ctor)return 0;
 auto w=(unsigned char*)b.integer(b.lua,1);auto pc=(unsigned char*)b.integer(b.lua,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!w||!pc||!explorerBuildSupported(base)||pc[0xf0]!=3||*(void**)(w+0x38)){b.push(b.lua,0);return 1;}
 if(!original){
  auto site=(unsigned char*)(base+0xb90900);
  const unsigned char expected[16]={0x48,0x89,0x5c,0x24,0x10,0x56,0x48,0x83,0xec,0x20,0x45,0x33,0xc0,0x48,0x8b,0xf2};
  if(memcmp(site,expected,16)){b.push(b.lua,-1);return 1;}
  auto trampoline=(unsigned char*)VirtualAlloc(nullptr,30,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!trampoline){b.push(b.lua,-2);return 1;}
  memcpy(trampoline,site,16);const unsigned char jump[6]={0xff,0x25,0,0,0,0};memcpy(trampoline+16,jump,6);auto continuation=site+16;memcpy(trampoline+22,&continuation,8);
  DWORD old;if(!VirtualProtect(site,16,PAGE_EXECUTE_READWRITE,&old)){VirtualFree(trampoline,0,MEM_RELEASE);b.push(b.lua,-3);return 1;}
  original=(Reset)trampoline;unsigned char patch[16];memset(patch,0x90,16);memcpy(patch,jump,6);auto hook=&reset;memcpy(patch+6,&hook,8);memcpy(site,patch,16);
  FlushInstructionCache(GetCurrentProcess(),site,16);VirtualProtect(site,16,old,&old);
 }
 world=w;controller=pc;controllerIndex=*(int*)(pc+0xc);b.push(b.lua,1);return 1;
}
extern "C" __declspec(dllexport) int poll_disconnect(void* L){
 Bridge b(L);if(!b.ctor)return 0;
 auto actor=InterlockedExchangePointer(&pending,nullptr);
 b.push(b.lua,scoped(controller)?(int64_t)actor:0);return 1;
}
