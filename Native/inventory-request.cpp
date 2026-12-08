#include "inventory-lua.h"
#include "explorer-build.h"
namespace {
using Request=void(*)(void*);Request original=nullptr;
unsigned char* world=nullptr;unsigned char* pc=nullptr;void* stockpile=nullptr;int index=0;
void* volatile pending=nullptr;uint64_t code=0;
bool scoped(unsigned char* request){__try{return world&&pc&&stockpile&&*(void**)request==pc&&*(void**)(request+8)==stockpile&&request[0x30]==1&&pc[0xf0]==3&&*(int*)(pc+0xc)==index&&!*(void**)(world+0x38);}__except(EXCEPTION_EXECUTE_HANDLER){return false;}}
void submit(void* request){if(scoped((unsigned char*)request)){code=*(uint64_t*)((unsigned char*)request+0x28);InterlockedExchangePointer(&pending,stockpile);return;}original(request);}
}
extern "C" __declspec(dllexport) int request_activate(void* L){ILua b(L);if(!b.ctor)return 0;auto w=(unsigned char*)b.integer(b.data,1);auto p=(unsigned char*)b.integer(b.data,1);auto c=(void*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!w||!p||!explorerBuildSupported(base)||p[0xf0]!=3||*(void**)(w+0x38)){b.push(b.data,0);return 1;}
 if(!original){auto site=(unsigned char*)(base+0xc95a60);const unsigned char expected[15]={0x48,0x89,0x5c,0x24,0x10,0x48,0x89,0x74,0x24,0x18,0x57,0x48,0x83,0xec,0x40};if(memcmp(site,expected,15)){b.push(b.data,-1);return 1;}
 auto tr=(unsigned char*)VirtualAlloc(nullptr,29,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!tr){b.push(b.data,-2);return 1;}memcpy(tr,site,15);const unsigned char jump[]={0xff,0x25,0,0,0,0};memcpy(tr+15,jump,6);auto next=site+15;memcpy(tr+21,&next,8);
 DWORD old;if(!VirtualProtect(site,15,PAGE_EXECUTE_READWRITE,&old)){VirtualFree(tr,0,MEM_RELEASE);b.push(b.data,-3);return 1;}original=(Request)tr;unsigned char patch[15];memset(patch,0x90,15);memcpy(patch,jump,6);auto hook=&submit;memcpy(patch+6,&hook,8);memcpy(site,patch,15);FlushInstructionCache(GetCurrentProcess(),site,15);VirtualProtect(site,15,old,&old);
 }
 world=w;pc=p;stockpile=c;index=*(int*)(p+0xc);InterlockedExchangePointer(&pending,nullptr);b.push(b.data,1);return 1;
}
extern "C" __declspec(dllexport) int request_event(void* L){ILua b(L);if(!b.ctor)return 0;auto item=InterlockedExchangePointer(&pending,nullptr);b.push(b.data,(int64_t)item);b.text(b.data,item?b.name(code):"");return 2;}
