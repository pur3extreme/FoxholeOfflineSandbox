#include "inventory-lua.h"
#include "explorer-build.h"
namespace {
using Click=void*(*)(void*,void*,uint64_t,unsigned char,bool);Click original=nullptr;
unsigned char* world=nullptr;unsigned char* pc=nullptr;void* stockpile=nullptr;int index=0;
void* volatile pending=nullptr;uint64_t code=0;
bool scoped(){__try{return world&&pc&&pc[0xf0]==3&&*(int*)(pc+0xc)==index&&!*(void**)(world+0x38);}__except(EXCEPTION_EXECUTE_HANDLER){return false;}}
void* click(void* ui,void* result,uint64_t item,unsigned char action,bool extra){
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(scoped()&&stockpile&&((void*(*)(void*))(base+0x15c6940))((unsigned char*)ui+0x408)==stockpile){
  code=item;InterlockedExchangePointer(&pending,stockpile);return ((void*(*)(void*))(base+0x84f830))(result);
 }
 return original(ui,result,item,action,extra);
}
}
extern "C" __declspec(dllexport) int slot_activate(void* L){
 ILua b(L);if(!b.ctor)return 0;auto w=(unsigned char*)b.integer(b.data,1);auto p=(unsigned char*)b.integer(b.data,1);auto s=(void*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!w||!p||!explorerBuildSupported(base)||p[0xf0]!=3||*(void**)(w+0x38)){b.push(b.data,0);return 1;}
 if(!original){
  auto site=(unsigned char*)(base+0x926de0);const unsigned char expected[15]={0x44,0x88,0x4c,0x24,0x20,0x4c,0x89,0x44,0x24,0x18,0x48,0x89,0x54,0x24,0x10};
  // The disassembly uses REX prefixes for R9/R8: preserve all three whole stores.
  auto previous=GetModuleHandleW(L"foxhole-stockpile-click-v2.dll");
  if(previous&&site[0]==0xff&&site[1]==0x25){void* target=nullptr;memcpy(&target,site+6,8);MEMORY_BASIC_INFORMATION info{};VirtualQuery(target,&info,sizeof(info));if(info.AllocationBase==previous){DWORD old; if(VirtualProtect(site,15,PAGE_EXECUTE_READWRITE,&old)){memcpy(site,expected,15);FlushInstructionCache(GetCurrentProcess(),site,15);VirtualProtect(site,15,old,&old);}}}
  if(memcmp(site,expected,15)){b.push(b.data,-1);return 1;}
  auto trampoline=(unsigned char*)VirtualAlloc(nullptr,29,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!trampoline){b.push(b.data,-2);return 1;}
  const unsigned char jump[6]={0xff,0x25,0,0,0,0};memcpy(trampoline,site,15);memcpy(trampoline+15,jump,6);auto next=site+15;memcpy(trampoline+21,&next,8);
  DWORD old;if(!VirtualProtect(site,15,PAGE_EXECUTE_READWRITE,&old)){VirtualFree(trampoline,0,MEM_RELEASE);b.push(b.data,-3);return 1;}
  original=(Click)trampoline;unsigned char patch[15];memset(patch,0x90,15);memcpy(patch,jump,6);auto target=&click;memcpy(patch+6,&target,8);memcpy(site,patch,15);FlushInstructionCache(GetCurrentProcess(),site,15);VirtualProtect(site,15,old,&old);
 }
 world=w;pc=p;index=*(int*)(p+0xc);stockpile=s;InterlockedExchangePointer(&pending,nullptr);b.push(b.data,1);return 1;
}
extern "C" __declspec(dllexport) int slot_event(void* L){ILua b(L);if(!b.ctor)return 0;auto c=InterlockedExchangePointer(&pending,nullptr);b.push(b.data,c&&scoped()?(int64_t)c:0);b.text(b.data,c?b.name(code):"");return 2;}

