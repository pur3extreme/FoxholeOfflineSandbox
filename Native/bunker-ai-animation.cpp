#ifndef NOMINMAX
#define NOMINMAX
#endif
#include "explorer-build.h"
#include "inventory-lua.h"
#include <limits>
#include <unordered_map>
#include <cmath>
extern "C" __declspec(dllexport)int prepare_aim(void*L){
 ILua b(L);if(!b.ctor)return 0;auto c=(unsigned char*)b.integer(b.data,1);auto world=(unsigned char*)b.integer(b.data,1);auto owner=(unsigned char*)b.integer(b.data,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 const unsigned char signature[]={0x48,0x81,0xec,0x88,0,0,0,0xf3,0x0f,0x10,0x29};
 if(explorerBuildId()==ExplorerBuildUnknown||memcmp((void*)(base+0xa3b9c0),signature,sizeof(signature))||!world||*(void**)(world+0x38)||!c||!owner||*(void**)(c+0xa0)!=owner){b.push(b.data,-1);return 1;}
 int offset=b.at(c,L"GunnerIndex");if(offset<0){b.push(b.data,-2);return 1;}int index=*(int*)(c+offset);
 auto support=((void*(*)(void*,void*))(base+0x15a9ac0))(owner,((void*(*)())(base+0x12007b0))());
 if(!support||index<0||index>31){b.push(b.data,0);return 1;}
 auto sv=*(uintptr_t**)support;auto state=((float*(*)(void*,int))sv[0x18/8])(support,index);
 int changed=0;const float unset=std::numeric_limits<float>::max();
 if(state&&state[0]==unset&&state[1]==unset){uint64_t angles=0;((void*(*)(void*,void*,int))sv[0x10/8])(support,&angles,index);((bool(*)(void*,uint64_t))(base+0xa3b9c0))(state,angles);changed=1;}
 b.push(b.data,changed);auto push=(void(*)(void*,double))GetProcAddress(b.ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");if(state&&push){for(int i=0;i<4;++i)push(b.data,state[i]);return 5;}return 1;
}

namespace{
struct Binding{unsigned char*component;unsigned char*world;void*owner;float*state;int angle;void**original;void**copy;};
std::unordered_map<void*,Binding> bindings;
void update(void*animation,float dt){
 auto i=bindings.find(animation);if(i==bindings.end())return;auto&b=i->second;
 ((void(*)(void*,float))b.original[0x2a0/8])(animation,dt);
 if(b.world&&!*(void**)(b.world+0x38)&&*(void**)(b.component+0xa0)==b.owner&&b.state&&std::isfinite(b.state[2]))
  *(float*)((unsigned char*)animation+b.angle)=b.state[2];
}
}
extern "C" __declspec(dllexport)int register_animation(void*L){
 ILua b(L);if(!b.ctor)return 0;
 auto component=(unsigned char*)b.integer(b.data,1);auto world=(unsigned char*)b.integer(b.data,1);auto owner=(void*)b.integer(b.data,1);auto anim=(void*)b.integer(b.data,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(explorerBuildId()==ExplorerBuildUnknown||!anim||!world||*(void**)(world+0x38)||!component||*(void**)(component+0xa0)!=owner){b.push(b.data,-1);return 1;}
 if(bindings.count(anim)){b.push(b.data,0);return 1;}
 int angle=b.at(anim,L"TrackingAngle"),indexOffset=b.at(component,L"GunnerIndex");auto vt=*(void***)anim;
 if(angle<0||indexOffset<0||vt[0x2a0/8]!=(void*)(base+0xc53000)){b.push(b.data,-2);return 1;}
 auto support=((void*(*)(void*,void*))(base+0x15a9ac0))(owner,((void*(*)())(base+0x12007b0))());if(!support){b.push(b.data,-3);return 1;}
 int index=*(int*)(component+indexOffset);if(index<0||index>31){b.push(b.data,-3);return 1;}
 auto sv=*(uintptr_t**)support;auto state=((float*(*)(void*,int))sv[0x18/8])(support,index);if(!state){b.push(b.data,-3);return 1;}
 auto copy=(void**)VirtualAlloc(nullptr,0x400,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!copy){b.push(b.data,-4);return 1;}
 memcpy(copy,vt,0x400);copy[0x2a0/8]=(void*)update;DWORD old;VirtualProtect(copy,0x400,PAGE_READONLY,&old);
 bindings[anim]={component,world,owner,state,angle,vt,copy};InterlockedExchangePointer((PVOID volatile*)anim,copy);
 b.push(b.data,1);return 1;
}
extern "C" __declspec(dllexport)int unregister_animation(void*L){ILua b(L);if(!b.ctor)return 0;auto anim=(void*)b.integer(b.data,1);bool alive=b.integer(b.data,1)!=0;auto i=bindings.find(anim);if(i!=bindings.end()){
 if(alive&&*(void***)anim==i->second.copy)InterlockedExchangePointer((PVOID volatile*)anim,i->second.original);
 VirtualFree(i->second.copy,0,MEM_RELEASE);bindings.erase(i);
 }b.push(b.data,1);return 1;}
