#include "inventory-lua.h"
#include "explorer-build.h"
#include <cmath>
#include <initializer_list>
namespace {
unsigned char *activeWorld=nullptr,*activePC=nullptr,*activeActor=nullptr;
void *original=nullptr,*legacy=nullptr,*inputOriginal=nullptr,*tickOriginal=nullptr;float flightDelta=0;bool assistReset=true;int calls=0,changes=0;
bool local(unsigned char* a){return a&&a==activeActor&&activeWorld&&activePC&&!*(void**)(activeWorld+0x38)&&a[0xf0]==3&&activePC[0xf0]==3&&*(void**)(activePC+0x248)==a&&*(void**)(a+0x258)==activePC;}
void throttle(unsigned char* actor,float delta){
 if(!local(actor)){((void(*)(void*,float))original)(actor,delta);return;}
 if(delta!=0)++calls;float before=*(float*)(actor+0x16c0);
 int n=*(int*)(actor+0x1818); auto slots=*(void***)(actor+0x1810); bool empty=true; for(int i=0;i<n;++i)if(slots[i]){empty=false;break;}
 ((void(*)(void*,float))(empty&&delta!=0?legacy:original))(actor,delta);
 if(*(float*)(actor+0x16c0)!=before)++changes;
}
// The native tick only publishes input to the flight solver for autonomous
// proxies. Standalone possession is authority: publish the same quantized input
// after its normal capture, before native physics, without changing network roles.
void flightTick(unsigned char* movement,float delta,int type,void* tick){
 float previous=flightDelta;flightDelta=delta;
 ((void(*)(void*,float,int,void*))tickOriginal)(movement,delta,type,tick);
 flightDelta=previous;
}
void* capture(unsigned char* actor,void* output){
 const bool standalone=local(actor);
 if(standalone){
  // Native capture returns the previous input snapshot, then refreshes cruise
  // from bCruiseMode. Publish the current cruise bit in that snapshot.
  actor[0x16c6]=(actor[0x191e]&4)!=0;
 }
 auto result=((void*(*)(void*,void*))inputOriginal)(actor,output);
 if(standalone){
  auto movement=*(unsigned char**)(actor+0x288);
  auto base=(uintptr_t)GetModuleHandleW(nullptr);auto prior=movement[0x1187];
  ((void*(*)(void*,void*))(base+0xd03d90))(output,movement+0x1170);
  if(prior!=movement[0x1187]||assistReset){
   for(int offset:{0x136c,0x13b4,0x13d8,0x13fc}){*(uint64_t*)(movement+offset)=0x7f7fffff;*(int*)(movement+offset+8)=0;}
   assistReset=false;
  }
  auto data=(unsigned char*)((void*(*)(void*,int))(base+0x8fcc40))(movement+0xe68,0);
  auto config=data?*(void**)(data+0x170):nullptr;
  if(config&&flightDelta>0&&std::isfinite(flightDelta)){
   bool automatic=((bool(*)(void*,void*))(base+0xcfeea0))(actor,movement+0x1170);
   ((void(*)(void*,float,void*,void*,bool))(base+0xd3ff60))(movement,flightDelta,actor,config,automatic);
  }
 }
 return result;
}
void jump(unsigned char* at,void* target){at[0]=0xff;at[1]=0x25;memset(at+2,0,4);memcpy(at+6,&target,8);}
using DoorAction = bool(*)(void*);
DoorAction originalDoorAction=nullptr;
void* blockedDoorClasses[2]{};

bool paratrooperDoorAction(void* inputOwner){
 const auto base=reinterpret_cast<uintptr_t>(GetModuleHandleW(nullptr));
 auto aircraft=reinterpret_cast<unsigned char*(*)(void*)>(base+0xab3d70)(inputOwner);
 if(aircraft){
  auto cls=*reinterpret_cast<void**>(aircraft+0x10);
  if(cls&&(cls==blockedDoorClasses[0]||cls==blockedDoorClasses[1])){
   auto world=reinterpret_cast<unsigned char*(*)(void*)>(base+0x23006a0)(aircraft);
   if(world&&!*reinterpret_cast<void**>(world+0x38)&&aircraft[0xf0]==3)return true;
  }
 }
 return originalDoorAction(inputOwner);
}

bool installDoorGuard(uintptr_t base){
 if(originalDoorAction)return true;
 auto entry=reinterpret_cast<unsigned char*>(base+0xd15960);
 const unsigned char expected[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x6c,0x24,0x10,
     0x48,0x89,0x74,0x24,0x18,0x48,0x89,0x7c,0x24,0x20};
 if(memcmp(entry,expected,sizeof(expected)))return false;
 auto trampoline=static_cast<unsigned char*>(VirtualAlloc(nullptr,64,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE));
 if(!trampoline)return false;
 memcpy(trampoline,expected,sizeof(expected));
 jump(trampoline+sizeof(expected),entry+sizeof(expected));
 DWORD old;
 if(!VirtualProtect(trampoline,64,PAGE_EXECUTE_READ,&old)||
    !VirtualProtect(entry,sizeof(expected),PAGE_EXECUTE_READWRITE,&old)){
  VirtualFree(trampoline,0,MEM_RELEASE);
  return false;
 }
 FlushInstructionCache(GetCurrentProcess(),trampoline,64);
 originalDoorAction=reinterpret_cast<DoorAction>(trampoline);
 jump(entry,reinterpret_cast<void*>(&paratrooperDoorAction));
 memset(entry+14,0x90,sizeof(expected)-14);
 DWORD ignored;
 VirtualProtect(entry,sizeof(expected),old,&ignored);
 FlushInstructionCache(GetCurrentProcess(),entry,sizeof(expected));
 return true;
}
bool install(uintptr_t base){
 if(original)return true;auto src=(unsigned char*)(base+0xd13990);
 const unsigned char expected[]={0x48,0x89,0x5c,0x24,0x10,0x48,0x89,0x74,0x24,0x18,0x57,0x48,0x83,0xec,0x40};
 bool oldHook=false;auto prior=(uintptr_t)GetModuleHandleW(L"foxhole-aircraft-control-v6.dll");
 if(prior&&src[0]==0xff&&src[1]==0x25){uintptr_t target=0;memcpy(&target,src+6,8);auto nt=(IMAGE_NT_HEADERS64*)(prior+((IMAGE_DOS_HEADER*)prior)->e_lfanew);oldHook=target>=prior&&target<prior+nt->OptionalHeader.SizeOfImage;}
 if(memcmp(src,expected,15)&&!oldHook)return false;
 // Throttle prologue through the delta/zero register setup. The continuation
 // expects this build's own xmm6/xmm7 register use.
 const unsigned char prologueCurrent[]={0x48,0x89,0x5c,0x24,0x10,0x48,0x89,0x74,0x24,0x18,0x57,0x48,0x83,0xec,0x40,0xf,0x29,0x74,0x24,0x30,0x48,0x8b,0xd9,0xf,0x29,0x7c,0x24,0x20,0xf,0x28,0xf1,0xf,0x57,0xff};
 const unsigned char* prologue=prologueCurrent;
 if(!oldHook&&memcmp(src,prologue,0x22))return false;
 auto input=(unsigned char*)(base+0xcef9f0);
 // test [rcx+InputFlags],4 ; movups xmm0,[rcx+CurrentInput]: AirVehicle fields.
 const unsigned char inputExpectedCurrent[]={0x48,0x83,0xec,0x28,0xf6,0x81,0x1f,0x19,0,0,4,0xf,0x10,0x81,0xb0,0x16,0,0};
 const unsigned char* inputExpected=inputExpectedCurrent;
 bool oldInput=false;
 if(prior&&input[0]==0xff&&input[1]==0x25){uintptr_t target=0;memcpy(&target,input+6,8);auto nt=(IMAGE_NT_HEADERS64*)(prior+((IMAGE_DOS_HEADER*)prior)->e_lfanew);oldInput=target>=prior&&target<prior+nt->OptionalHeader.SizeOfImage;}
 if(memcmp(input,inputExpected,18)&&!oldInput)return false;
 auto tick=(unsigned char*)(base+0xd3e520);
 const unsigned char tickExpectedCurrent[]={ 0x40,0x57,0x41,0x56,0x41,0x57,0x48,0x81,0xec,0xd0,0x0,0x0,0x0,0x48,0x8b,0x1,0x4d,0x8b,0xf1 };
 const unsigned char* tickExpected=tickExpectedCurrent;
 if(memcmp(tick,tickExpected,19))return false;
 auto tickCode=(unsigned char*)VirtualAlloc(nullptr,64,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!tickCode)return false;
 memcpy(tickCode,tickExpected,19);jump(tickCode+19,tick+19);DWORD tickOld;
 VirtualProtect(tickCode,64,PAGE_EXECUTE_READ,&tickOld);FlushInstructionCache(GetCurrentProcess(),tickCode,64);tickOriginal=tickCode;
 VirtualProtect(tick,19,PAGE_EXECUTE_READWRITE,&tickOld);jump(tick,(void*)flightTick);memset(tick+14,0x90,5);DWORD tickIgnored;VirtualProtect(tick,19,tickOld,&tickIgnored);FlushInstructionCache(GetCurrentProcess(),tick,19);
 auto inputCode=(unsigned char*)VirtualAlloc(nullptr,64,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!inputCode)return false;
 memcpy(inputCode,inputExpected,18);jump(inputCode+18,input+18);DWORD inputOld;
 VirtualProtect(inputCode,64,PAGE_EXECUTE_READ,&inputOld);FlushInstructionCache(GetCurrentProcess(),inputCode,64);inputOriginal=inputCode;
 VirtualProtect(input,18,PAGE_EXECUTE_READWRITE,&inputOld);jump(input,(void*)capture);memset(input+14,0x90,4);DWORD inputIgnored;VirtualProtect(input,18,inputOld,&inputIgnored);FlushInstructionCache(GetCurrentProcess(),input,18);
 auto code=(unsigned char*)VirtualAlloc(nullptr,128,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!code)return false;

 memcpy(code,prologue,15);jump(code+15,src+15);memcpy(code+48,prologue,0x22);jump(code+48+0x22,(void*)(base+0xd13af5));
 DWORD old;VirtualProtect(code,128,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,128);original=code;legacy=code+48;
 VirtualProtect(src,15,PAGE_EXECUTE_READWRITE,&old);jump(src,(void*)throttle);src[14]=0x90;DWORD ignored;VirtualProtect(src,15,old,&ignored);FlushInstructionCache(GetCurrentProcess(),src,15);return true;
}
}
extern "C" __declspec(dllexport) int aircraft_throttle(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto actor=(unsigned char*)b.integer(b.data,1);int mode=(int)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto m=actor?*(unsigned char**)(actor+0x288):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!actor||!m||*(void**)(world+0x38)||pc[0xf0]!=3||actor[0xf0]!=3||*(void**)(pc+0x248)!=actor||*(void**)(actor+0x258)!=pc||(*(uintptr_t**)m)[0x320/8]!=base+0xd3e520||((void*(*)(void*))(base+0x23006a0))(actor)!=world){b.push(b.data,-1);return 1;}
 if(!install(base)){b.push(b.data,-2);return 1;}
 if(activeActor!=actor)assistReset=true;
 activeWorld=world;activePC=pc;activeActor=actor;
 if(mode==1)throttle(actor,1.0f);
 b.push(b.data,1);b.push(b.data,(int64_t)std::lround(*(float*)(actor+0x16c0)*10000));b.push(b.data,calls);b.push(b.data,changes);return 4;
}


extern "C" __declspec(dllexport) int aircraft_block_paratrooper_doors(void* L){
 ILua lua(L);
 if(!lua.ctor)return 0;
 auto aircraft=reinterpret_cast<unsigned char*>(lua.integer(lua.data,1));
 auto base=reinterpret_cast<uintptr_t>(GetModuleHandleW(nullptr));
 if(!explorerBuildSupported(base)||!aircraft||aircraft[0xf0]!=3){lua.push(lua.data,0);return 1;}
 auto world=reinterpret_cast<unsigned char*(*)(void*)>(base+0x23006a0)(aircraft);
 auto cls=*reinterpret_cast<void**>(aircraft+0x10);
 if(!world||*reinterpret_cast<void**>(world+0x38)||!cls||!installDoorGuard(base)){
  lua.push(lua.data,0);return 1;
 }
 for(auto& blocked:blockedDoorClasses){
  if(!blocked||blocked==cls){blocked=cls;lua.push(lua.data,1);return 1;}
 }
 lua.push(lua.data,0);
 return 1;
}
