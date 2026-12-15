// Damage-off hint: counts vehicle hits that the native damage receiver drops
// because the game instance has no ServerSettings (the sandbox's "damage off").
// The receiver (rva 0xd9e520, vtable slot 0x10 of the SimVehicle damage
// interface at vehicle+0x8f8) runs its health, damage-type, ShouldTakeDamage and
// friendly-fire gates, then reads World->GameInstance->ServerSettings through
// rva 0x11610a0 and leaves with 0 damage at 0xd9e61b "je 0xd9f239" when it is
// null. That branch is pointed at a small stub near the executable which adds
// one to a counter and continues to the original target, so behaviour is
// unchanged; Lua polls the counter and shows "Damage is off - H to toggle".
// Bytes are checked first, so another game build is left alone.
#include "inventory-lua.h"
#include "explorer-build.h"
#include <cstring>
#define kBranch ((uintptr_t)0xd9e61b)
#define kTarget ((uintptr_t)0xd9f239)
static const unsigned char kOriginal[6]={0x0f,0x84,0x18,0x0c,0x00,0x00};
static unsigned char*stub=nullptr;
static volatile LONG*counter=nullptr;
static unsigned char*exeBase(){return (unsigned char*)GetModuleHandleW(nullptr);}
// rel32 reach: the stub must sit within 2 GB of the branch.
static unsigned char*allocateNear(uintptr_t at){
 SYSTEM_INFO si;GetSystemInfo(&si);uintptr_t g=si.dwAllocationGranularity;
 for(uintptr_t step=1;step<0x6000;step++){
  for(int dir=-1;dir<=1;dir+=2){
   uintptr_t want=((at&~(g-1))+(intptr_t)dir*(intptr_t)(step*g));
   void*p=VirtualAlloc((void*)want,0x1000,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);
   if(p){intptr_t d=(intptr_t)p-(intptr_t)at;if(d>-0x7ff00000LL&&d<0x7ff00000LL)return (unsigned char*)p;VirtualFree(p,0,MEM_RELEASE);}
  }
 }
 return nullptr;
}
static bool buildStub(){
 if(stub)return true;
 auto b=exeBase();auto site=b+kBranch;
 stub=allocateNear((uintptr_t)site);if(!stub)return false;
 counter=(volatile LONG*)(stub+0x800);*counter=0;
 unsigned char*p=stub;
 // lock inc dword ptr [rip+disp32]
 int32_t disp=(int32_t)((uintptr_t)counter-((uintptr_t)p+7));
 *p++=0xf0;*p++=0xff;*p++=0x05;memcpy(p,&disp,4);p+=4;
 // jmp qword ptr [rip+0]; dq target
 *p++=0xff;*p++=0x25;memset(p,0,4);p+=4;
 uint64_t target=(uint64_t)(b+kTarget);memcpy(p,&target,8);p+=8;
 FlushInstructionCache(GetCurrentProcess(),stub,0x40);
 return true;
}
static void patched(unsigned char*out){
 out[0]=0x0f;out[1]=0x84;int32_t rel=(int32_t)((intptr_t)stub-(intptr_t)(exeBase()+kBranch+6));memcpy(out+2,&rel,4);
}
static bool write(unsigned char*site,const unsigned char*bytes){
 DWORD old=0;if(!VirtualProtect(site,6,PAGE_EXECUTE_READWRITE,&old))return false;
 memcpy(site,bytes,6);DWORD unused=0;VirtualProtect(site,6,old,&unused);FlushInstructionCache(GetCurrentProcess(),site,6);return true;
}
// damage_blocked_install(1) points the branch at the counting stub, (0) restores it.
// Returns 1 when the site is in the requested state, 0 on another game build,
// -1 when the bytes match neither state, -2 when the page could not be written,
// -3 when no stub memory could be reserved near the executable.
extern "C" __declspec(dllexport)int damage_blocked_install(void*L){
 ILua b(L);if(!b.ctor)return 0;
 bool install=b.integer(b.data,1)!=0;
 if(explorerBuildId()!=ExplorerBuildCurrent){b.push(b.data,0);return 1;}
 auto site=exeBase()+kBranch;
 if(!stub&&memcmp(site,kOriginal,6)!=0){b.push(b.data,-1);return 1;}
 if(!buildStub()){b.push(b.data,-3);return 1;}
 unsigned char hook[6];patched(hook);
 const unsigned char*want=install?hook:kOriginal;const unsigned char*from=install?kOriginal:hook;
 if(memcmp(site,want,6)==0){b.push(b.data,1);return 1;}
 if(memcmp(site,from,6)!=0){b.push(b.data,-1);return 1;}
 b.push(b.data,write(site,want)?1:-2);return 1;
}
// damage_blocked_count() returns how many vehicle hits were dropped so far.
extern "C" __declspec(dllexport)int damage_blocked_count(void*L){
 ILua b(L);if(!b.ctor)return 0;
 b.push(b.data,counter?(int64_t)*counter:0);return 1;
}
