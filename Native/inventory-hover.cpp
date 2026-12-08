#include "inventory-lua.h"
#include "explorer-build.h"
#include <intrin.h>
namespace {
using Lookup=void*(*)(void*);Lookup original=nullptr;
struct Event{uint64_t code,caller;};Event events[4096]{};long cursor=0;ULONGLONG until=0;
void* lookup(void* name){auto caller=(uintptr_t)_ReturnAddress()-(uintptr_t)GetModuleHandleW(nullptr);if(GetTickCount64()<until&&caller>=0x800000&&caller<0xa00000){auto n=InterlockedIncrement(&cursor)-1;if(n<4096)events[n]={*(uint64_t*)name,caller};}return original(name);}
}
extern "C" __declspec(dllexport) int hover_trace(void* L){ILua b(L);if(!b.ctor)return 0;auto base=(uintptr_t)GetModuleHandleW(nullptr);if(!explorerBuildSupported(base)){b.push(b.data,0);return 1;}
if(!original){auto site=(unsigned char*)(base+0xa57850);const unsigned char expected[14]={0x40,0x53,0x48,0x83,0xec,0x20,0x4c,0x8b,0x01,0x48,0x8d,0x54,0x24,0x30};if(memcmp(site,expected,14)){b.push(b.data,-1);return 1;}
 auto tr=(unsigned char*)VirtualAlloc(nullptr,41,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!tr){b.push(b.data,-2);return 1;}
 memcpy(tr,site,14);const unsigned char jump[]={0xff,0x25,0,0,0,0};memcpy(tr+14,jump,6);auto next=site+14;memcpy(tr+20,&next,8);
 DWORD old;VirtualProtect(site,14,PAGE_EXECUTE_READWRITE,&old);original=(Lookup)tr;unsigned char patch[14];memcpy(patch,jump,6);auto hook=&lookup;memcpy(patch+6,&hook,8);memcpy(site,patch,14);FlushInstructionCache(GetCurrentProcess(),site,14);VirtualProtect(site,14,old,&old);
}
cursor=0;until=GetTickCount64()+1000;b.push(b.data,1);return 1;}
extern "C" __declspec(dllexport) int hover_results(void* L){ILua b(L);if(!b.ctor)return 0;std::string output;int n=std::min<long>(cursor,4096);for(int i=0;i<n;i++){output+=std::to_string(events[i].caller)+" "+b.name(events[i].code)+"\n";}b.text(b.data,output);return 1;}
extern "C" __declspec(dllexport) int known_item(void* L){ILua b(L);if(!b.ctor)return 0;uint64_t name=(uint32_t)b.integer(b.data,1);name|=(uint64_t)(uint32_t)b.integer(b.data,1)<<32;auto base=(uintptr_t)GetModuleHandleW(nullptr);b.push(b.data,explorerBuildSupported(base)&&((Lookup)(base+0xa57850))(&name)?1:0);return 1;}
