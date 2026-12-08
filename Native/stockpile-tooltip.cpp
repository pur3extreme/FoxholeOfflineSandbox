#include "inventory-lua.h"
#include "explorer-build.h"
namespace {
using Tooltip=void*(*)(void*,void*);Tooltip original=nullptr;
unsigned char* world=nullptr;unsigned char* pc=nullptr;void* component=nullptr;int index=0;
uint64_t hovered=0;ULONGLONG when=0;POINT point{};int kind=0;
bool scoped(){__try{return world&&pc&&component&&pc[0xf0]==3&&*(int*)(pc+0xc)==index&&!*(void**)(world+0x38)&&*(int*)(pc+0xf90)==25;}__except(EXCEPTION_EXECUTE_HANDLER){return false;}}
void* tooltip(void* out,void* object){if(scoped()){hovered=*(uint64_t*)((unsigned char*)object+0x1b0);kind=*((unsigned char*)object+0x1c0);GetCursorPos(&point);when=GetTickCount64();}return original(out,object);}
}
extern "C" __declspec(dllexport) int hover_activate(void* L){ILua b(L);if(!b.ctor)return 0;auto w=(unsigned char*)b.integer(b.data,1);auto p=(unsigned char*)b.integer(b.data,1);auto c=(void*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);if(!w||!p||!explorerBuildSupported(base)||p[0xf0]!=3||*(void**)(w+0x38)){b.push(b.data,0);return 1;}
 // SItemTooltip content builder (0x10af430): 17-byte prologue, hovered FName (+0x1b0)
 // and kind (+0x1c0) reads.
 if(!original){auto site=(unsigned char*)(base+0x10af430);const unsigned char expected[17]={0x48,0x89,0x54,0x24,0x10,0x48,0x89,0x4c,0x24,0x08,0x56,0x57,0xb8,0x28,0x59,0,0};
 if(site[0]==0xff&&site[1]==0x25){void* target=nullptr;memcpy(&target,site+6,8);MEMORY_BASIC_INFORMATION info{};VirtualQuery(target,&info,sizeof(info));wchar_t owner[MAX_PATH]{};GetModuleFileNameW((HMODULE)info.AllocationBase,owner,MAX_PATH);auto leaf=wcsrchr(owner,L'\\');if(leaf&&!wcsncmp(leaf+1,L"foxhole-stockpile-tooltip-",26)){DWORD old;if(VirtualProtect(site,17,PAGE_EXECUTE_READWRITE,&old)){memcpy(site,expected,17);FlushInstructionCache(GetCurrentProcess(),site,17);VirtualProtect(site,17,old,&old);}}}
 if(memcmp(site,expected,17)){b.push(b.data,-1);return 1;}
 auto tr=(unsigned char*)VirtualAlloc(nullptr,31,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!tr){b.push(b.data,-2);return 1;}memcpy(tr,site,17);const unsigned char jump[]={0xff,0x25,0,0,0,0};memcpy(tr+17,jump,6);auto next=site+17;memcpy(tr+23,&next,8);
 DWORD old;if(!VirtualProtect(site,17,PAGE_EXECUTE_READWRITE,&old)){VirtualFree(tr,0,MEM_RELEASE);b.push(b.data,-3);return 1;}original=(Tooltip)tr;unsigned char patch[17];memset(patch,0x90,17);memcpy(patch,jump,6);auto target=&tooltip;memcpy(patch+6,&target,8);memcpy(site,patch,17);FlushInstructionCache(GetCurrentProcess(),site,17);VirtualProtect(site,17,old,&old);
 }
 world=w;pc=p;component=c;index=*(int*)(p+0xc);hovered=0;when=0;b.push(b.data,1);return 1;
}
extern "C" __declspec(dllexport) int hover_item(void* L){ILua b(L);if(!b.ctor)return 0;POINT now{};GetCursorPos(&now);auto age=GetTickCount64()-when;bool match=scoped()&&hovered&&age<15000&&abs(now.x-point.x)<=12&&abs(now.y-point.y)<=12;b.text(b.data,match?b.name(hovered):"");b.push(b.data,kind);b.push(b.data,age);return 3;}
extern "C" __declspec(dllexport) int known_item(void* L){ILua b(L);if(!b.ctor)return 0;uint64_t name=(uint32_t)b.integer(b.data,1);name|=(uint64_t)(uint32_t)b.integer(b.data,1)<<32;auto base=(uintptr_t)GetModuleHandleW(nullptr);b.push(b.data,explorerBuildSupported(base)&&((void*(*)(void*))(base+0xa57850))(&name)?1:0);return 1;}
