#include "inventory-lua.h"
#include "explorer-build.h"
#include <unordered_map>
#include <cmath>
struct RailMotion{unsigned char *world,*pc,*actor,*movement,*crane;uintptr_t* original;int ticks=0,moving=0;bool enabled=false;};
static std::unordered_map<void*,RailMotion> motions;
static void railFlying(void* component,float dt,int iterations){
 auto it=motions.find(component);if(it==motions.end())return;auto& s=it->second;++s.ticks;
 if(!*(void**)(s.world+0x38)&&s.actor[0xf0]==3&&*(void**)(s.pc+0x248)==s.actor&&*(void**)(s.actor+0x258)==s.pc&&s.crane[0x208]==0){
  DWORD foregroundPid=0;GetWindowThreadProcessId(GetForegroundWindow(),&foregroundPid);
  int axis=s.enabled&&foregroundPid==GetCurrentProcessId()?(((GetAsyncKeyState('W')&0x8000)?1:0)-((GetAsyncKeyState('S')&0x8000)?1:0)):0;
  if(axis)++s.moving;
  auto a=(float*)(s.movement+0x230);a[0]=(float)axis;a[1]=0;a[2]=0;
 }
 ((void(*)(void*,float,int))((uintptr_t)GetModuleHandleW(nullptr)+0xad1b80))(component,dt,iterations);
}
extern "C" __declspec(dllexport) int rail_motion(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto actor=(unsigned char*)b.integer(b.data,1);auto m=(unsigned char*)b.integer(b.data,1);auto c=(unsigned char*)b.integer(b.data,1);bool enabled=b.integer(b.data,1)==1;auto anim=(unsigned char*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||!pc||!actor||!m||!c||*(void**)(world+0x38)||pc[0xf0]!=3||actor[0xf0]!=3||*(void**)(actor+0x288)!=m||*(void**)(m+0x148)!=actor||*(void**)(c+0xa0)!=actor){b.push(b.data,-1);return 1;}
 auto it=motions.find(m);if(it==motions.end()){
  auto vt=*(uintptr_t**)m;auto prior=(uintptr_t)GetModuleHandleW(L"foxhole-sky-hauler-motion-v3.dll");bool oldHook=false;
  if(prior){auto nt=(IMAGE_NT_HEADERS64*)(prior+((IMAGE_DOS_HEADER*)prior)->e_lfanew);oldHook=vt[0x830/8]>=prior&&vt[0x830/8]<prior+nt->OptionalHeader.SizeOfImage;}
  if(vt[0x830/8]!=base+0xad1b80&&!oldHook){b.push(b.data,-2);return 1;}
  auto copy=(uintptr_t*)VirtualAlloc(nullptr,0xc00,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!copy){b.push(b.data,-3);return 1;}memcpy(copy,vt,0xc00);copy[0x710/8]=base+0xad3ed0;copy[0x830/8]=(uintptr_t)railFlying;motions[m]={world,pc,actor,m,c,vt};DWORD old;VirtualProtect(copy,0xc00,PAGE_READONLY,&old);InterlockedExchangePointer((PVOID volatile*)m,copy);it=motions.find(m);
 }
 it->second.enabled=enabled;
 if(anim&&(*(uintptr_t**)anim)[0x2a0/8]==base+0xd1b0d0)((void(*)(void*,void*))(base+0x159f930))(anim+0x288,c);
 b.push(b.data,1);b.push(b.data,it->second.ticks);b.push(b.data,it->second.moving);return 3;
}
