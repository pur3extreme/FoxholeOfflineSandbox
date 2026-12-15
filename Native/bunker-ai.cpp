#ifndef NOMINMAX
#define NOMINMAX
#endif
#include "explorer-build.h"
#include "inventory-lua.h"
#include <cstring>
#include <cmath>
#include <unordered_map>
#include <array>
#include "bunker-ai-geometry.h"
static bool supported(){auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);return explorerBuildId()!=ExplorerBuildUnknown;}
extern "C" __declspec(dllexport) int set_enemy(void* L){
 ILua b(L);if(!b.ctor)return 0;auto component=(unsigned char*)b.integer(b.data,1);auto target=(void*)b.integer(b.data,1);
 auto assign=(void(*)(void*,void*))GetProcAddress(b.ue,"??4FWeakObjectPtr@Unreal@RC@@QEAAXPEAVUObject@12@@Z");
 auto get=(void*(*)(void*))GetProcAddress(b.ue,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");
 auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(b.ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
 auto process=(void(*)(void*,void*,void*))GetProcAddress(b.ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
 int offset=component?b.at(component,L"CurrentEnemy"):-1;
 if(!supported()||offset<0||!assign||!get||!find||!process){b.push(b.data,-1);return 1;}
 auto previous=get(component+offset);if(previous!=target){assign(component+offset,target);auto fn=find(component,L"OnRep_CurrentEnemy");if(fn)process(component,fn,nullptr);}
 b.push(b.data,previous!=target?1:0);return 1;
}
extern "C" __declspec(dllexport) int enemy_address(void* L){ILua b(L);if(!b.ctor)return 0;auto c=(unsigned char*)b.integer(b.data,1);auto get=(void*(*)(void*))GetProcAddress(b.ue,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");int o=c?b.at(c,L"CurrentEnemy"):-1;b.push(b.data,o>=0&&get?(int64_t)get(c+o):0);return 1;}

namespace {
struct Context {void* world;void* owner;void* gameplay;void* system;int shots=0,hits=0;};
std::unordered_map<void*,Context> contexts;
void*(*findFn)(void*,const wchar_t*)=nullptr;void(*processFn)(void*,void*,void*)=nullptr;
void*(*propFn)(void*,const wchar_t*)=nullptr;const int&(*offsetFn)(void*)=nullptr;
void*(*weakFn)(void*)=nullptr;
using Shot=void(*)(void*,float*,float*,float*);Shot originalShot=nullptr;
int field(void* o,const wchar_t* name){auto p=propFn(o,name);return p?offsetFn(p):-1;}
template<class T>bool put(void* f,unsigned char* bytes,const wchar_t* name,const T&value){int off=field(f,name);if(off<0||off+sizeof(T)>1024)return false;memcpy(bytes+off,&value,sizeof(T));return true;}
bool call(void* o,const wchar_t* name,void* p){auto f=findFn(o,name);if(!f)return false;processFn(o,f,p);return true;}
struct Array{void* data;int num,max;};
bool trace(const Context&c,const float* start,const float* end,unsigned char* out){
 void* ignored[]={c.owner};Array ignore{ignored,1,1};memset(out,0,256);memcpy(out,&c.world,8);memcpy(out+8,start,12);memcpy(out+20,end,12);out[33]=1;memcpy(out+40,&ignore,16);out[196]=1;
 return call(c.system,L"LineTraceSingle",out)&&out[236]&&(out[60]&1);
}
struct HitEvent{void* world;void* target;void* component;float point[3];};
std::array<HitEvent,128> events{};unsigned readEvent=0,writeEvent=0;
thread_local void* emittingComponent=nullptr;
using Factory=void(*)(void*,unsigned char*,float*,void*,void*,void*,void*);
Factory originalFactory=nullptr;
void enqueue(const Context&c,void* component,void* actor,const float* point){
 if(writeEvent-readEvent>=events.size())++readEvent;
 auto&e=events[writeEvent++%events.size()];e.world=c.world;e.target=actor;e.component=component;memcpy(e.point,point,12);
}
void cosmeticShot(void* component,const float* origin,const float* destination){
 auto i=contexts.find(component);if(i==contexts.end())return;auto&c=i->second;
 if(!c.world||*(void**)((unsigned char*)c.world+0x38))return;
 ++c.shots;int enemyOffset=field(component,L"CurrentEnemy");
 auto enemy=enemyOffset>=0?weakFn((unsigned char*)component+enemyOffset):nullptr;if(!enemy)return;
 alignas(16)unsigned char hit[256]{};bool blocked=trace(c,origin,destination,hit);
 void* hitActor=blocked?weakFn(hit+60+104):nullptr;
 float point[3]{};bool confirmed=hitActor==enemy;
 if(confirmed)memcpy(point,hit+60+28,12);
 else{
  // Some standalone pawns ignore Visibility traces. Test the *randomized*
  // native shot against their real capsule, still respecting earlier cover.
  int capOffset=field(enemy,L"CapsuleComponent");auto capsule=capOffset>=0?*(void**)((unsigned char*)enemy+capOffset):nullptr;
  float center[3]{},radius=0,halfHeight=0;
  if(capsule&&call(capsule,L"K2_GetComponentLocation",center)&&call(capsule,L"GetScaledCapsuleRadius",&radius)&&call(capsule,L"GetScaledCapsuleHalfHeight",&halfHeight)){
   double t=bunkerCapsuleHit(origin,destination,center,radius,halfHeight);float obstacleTime=1;
   if(blocked)memcpy(&obstacleTime,hit+60+4,4);
   confirmed=t>=0&&t<=obstacleTime+1e-5;
   if(confirmed)for(int k=0;k<3;++k)point[k]=origin[k]+float(t)*(destination[k]-origin[k]);
  }
 }
 if(confirmed){++c.hits;enqueue(c,component,enemy,point);}
}
void factory(void* owner,unsigned char* info,float* origin,void* transform,void* fx,void* impact,void* sound){
 // AITurretComponent has already applied its native focus-dependent random
 // spread. HitNotify.ImpactPoint is at +8; do not trace toward CurrentEnemy.
 if(emittingComponent&&info&&origin)cosmeticShot(emittingComponent,origin,(float*)(info+8));
 originalFactory(owner,info,origin,transform,fx,impact,sound);
}
void emitted(void* component,float* target,float* origin,float* end){
 void* prior=emittingComponent;emittingComponent=contexts.count(component)?component:nullptr;
 originalShot(component,target,origin,end);emittingComponent=prior;
}
void jump(unsigned char* at,void* fn){at[0]=0xff;at[1]=0x25;memset(at+2,0,4);memcpy(at+6,&fn,8);}
bool factoryHook(){
 if(originalFactory)return true;
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto at=(unsigned char*)base+0x9d121c;
 if(at[0]!=0xe8)return false;
 auto previousFactory=at+5+*(int*)(at+1);
 if(previousFactory!=(unsigned char*)base+0xa07850&&(previousFactory[0]!=0xff||previousFactory[1]!=0x25))return false;
 unsigned char* relay=nullptr;uintptr_t page=(uintptr_t)at&~uintptr_t(0xffff);
 for(uintptr_t step=0x10000;step<0x70000000&&!relay;step+=0x10000)
  relay=(unsigned char*)VirtualAlloc((void*)(page+step),0x1000,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
 if(!relay)return false;
 jump(relay,(void*)factory);DWORD old;
 if(!VirtualProtect(relay,0x1000,PAGE_EXECUTE_READ,&old))return false;
 if(!VirtualProtect(at,5,PAGE_EXECUTE_READWRITE,&old))return false;
 originalFactory=(Factory)previousFactory;int displacement=(int)(relay-(at+5));memcpy(at+1,&displacement,4);
 VirtualProtect(at,5,old,&old);FlushInstructionCache(GetCurrentProcess(),at,5);return true;
}
bool hook(){if(originalShot)return true;if(!supported()||!factoryHook())return false;
 auto at=(unsigned char*)GetModuleHandleW(nullptr)+0x9d0f90;
 const unsigned char prefix[]={0x48,0x8b,0xc4,0x48,0x89,0x58,0x10,0x48,0x89,0x70,0x20,0x55,0x57,0x41,0x56};
 if(at[0]==0xff&&at[1]==0x25&&*(int*)(at+2)==0){
  // Live revision: chain the earlier local-only hook after its contexts have
  // been removed. A fresh process installs the verified original prologue.
  originalShot=*(Shot*)(at+6);DWORD old;if(!VirtualProtect(at,15,PAGE_EXECUTE_READWRITE,&old))return false;
  jump(at,(void*)emitted);VirtualProtect(at,15,old,&old);FlushInstructionCache(GetCurrentProcess(),at,15);return true;
 }
 if(memcmp(at,prefix,sizeof(prefix)))return false;
 auto bridge=(unsigned char*)VirtualAlloc(nullptr,64,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!bridge)return false;
 memcpy(bridge,prefix,sizeof(prefix));jump(bridge+sizeof(prefix),at+sizeof(prefix));DWORD old;
 if(!VirtualProtect(bridge,64,PAGE_EXECUTE_READ,&old))return false;
 originalShot=(Shot)bridge;if(!VirtualProtect(at,sizeof(prefix),PAGE_EXECUTE_READWRITE,&old))return false;
 jump(at,(void*)emitted);at[14]=0x90;VirtualProtect(at,sizeof(prefix),old,&old);FlushInstructionCache(GetCurrentProcess(),at,sizeof(prefix));return true;
}
bool prepare(ILua&b){findFn=(decltype(findFn))GetProcAddress(b.ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");processFn=(decltype(processFn))GetProcAddress(b.ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");propFn=b.property;offsetFn=b.offset;weakFn=(decltype(weakFn))GetProcAddress(b.ue,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");return findFn&&processFn&&weakFn;}
}
extern "C" __declspec(dllexport)int register_turret(void* L){
 ILua b(L);if(!b.ctor)return 0;auto component=(void*)b.integer(b.data,1);Context c{};c.world=(void*)b.integer(b.data,1);c.owner=(void*)b.integer(b.data,1);c.gameplay=(void*)b.integer(b.data,1);c.system=(void*)b.integer(b.data,1);
 bool ok=component&&c.world&&c.owner&&c.gameplay&&c.system&&!*(void**)((unsigned char*)c.world+0x38)&&prepare(b)&&hook();if(ok)contexts[component]=c;b.push(b.data,ok?1:0);return 1;
}
extern "C" __declspec(dllexport)int unregister_turret(void* L){ILua b(L);if(!b.ctor)return 0;auto c=(void*)b.integer(b.data,1);contexts.erase(c);b.push(b.data,1);return 1;}
extern "C" __declspec(dllexport)int shot_counts(void* L){ILua b(L);if(!b.ctor)return 0;auto c=(void*)b.integer(b.data,1);auto i=contexts.find(c);b.push(b.data,i==contexts.end()?0:i->second.shots);b.push(b.data,i==contexts.end()?0:i->second.hits);return 2;}
extern "C" __declspec(dllexport)int can_engage(void* L){
 ILua b(L);if(!b.ctor)return 0;auto component=(unsigned char*)b.integer(b.data,1);auto target=(void*)b.integer(b.data,1);bool ignore=b.integer(b.data,1)!=0;
 auto i=contexts.find(component);if(i==contexts.end()||!target){b.push(b.data,0);return 1;}auto base=(uintptr_t)GetModuleHandleW(nullptr);
 float point[3]{},origin[3]{};((void*(*)(void*,void*))(base+0x9f9d90))(point,target);call(component,L"K2_GetComponentLocation",origin);
 int max=field(component,L"MaximumRange"),min=field(component,L"MinimumRange");float distance=0;for(int k=0;k<3;++k)distance+=(point[k]-origin[k])*(point[k]-origin[k]);
 bool ok=max>=0&&min>=0&&distance<=powf(*(float*)(component+max),2)&&distance>=powf(*(float*)(component+min),2)&&((bool(*)(void*,void*))(base+0x9b63e0))(component,point);
 if(ok&&!ignore){alignas(16)unsigned char hit[256]{};ok=!trace(i->second,origin,point,hit)||weakFn(hit+60+104)==target;}
 b.push(b.data,ok?1:0);return 1;
}

extern "C" __declspec(dllexport)int consume_hit(void* L){
 ILua b(L);if(!b.ctor)return 0;if(readEvent==writeEvent){b.push(b.data,0);return 1;}
 auto e=events[readEvent++%events.size()];auto number=(void(*)(void*,double))GetProcAddress(b.ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
 if(!number){b.push(b.data,0);return 1;}b.push(b.data,(int64_t)e.world);b.push(b.data,(int64_t)e.target);for(float x:e.point)number(b.data,x);b.push(b.data,(int64_t)e.component);return 6;
}
extern "C" __declspec(dllexport)int clear_hits(void* L){ILua b(L);if(!b.ctor)return 0;readEvent=writeEvent=0;b.push(b.data,1);return 1;}
