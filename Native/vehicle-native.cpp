#include <string_view>
#include <unordered_map>
#include <cmath>
#include <limits>
#include "explorer-build.h"
struct LuaBridge {
 alignas(16) unsigned char storage[512]{};
 void(*ctor)(void*,void*);void(*dtor)(void*);
 int64_t(*integer)(void*,int);double(*number)(void*,int);
 void(*push)(void*,int64_t);void(*pushNumber)(void*,double);
 void*(*find)(void*,const wchar_t*);void(*process)(void*,void*,void*);
 LuaBridge(void* L) {
  auto m=GetModuleHandleW(L"UE4SS.dll");
  ctor=(decltype(ctor))GetProcAddress(m,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
  dtor=(decltype(dtor))GetProcAddress(m,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
  integer=(decltype(integer))GetProcAddress(m,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
  number=(decltype(number))GetProcAddress(m,"?get_number@Lua@LuaMadeSimple@RC@@QEBANH@Z");
  push=(decltype(push))GetProcAddress(m,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
  pushNumber=(decltype(pushNumber))GetProcAddress(m,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
  find=(decltype(find))GetProcAddress(m,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
  process=(decltype(process))GetProcAddress(m,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
  if(ctor&&dtor&&integer&&number&&push&&pushNumber&&find&&process)ctor(storage,L);else ctor=nullptr;
 }
 ~LuaBridge(){if(ctor)dtor(storage);}
 bool call(void* obj,const wchar_t* name,void* params){auto fn=find(obj,name);if(!fn)return false;process(obj,fn,params);return true;}
};

namespace {
bool signatures(uintptr_t base) {
 const unsigned char enter[]={0x40,0x53,0x56,0x41,0x56,0x48,0x83,0xec,0x50};
 const unsigned char change[]={0x40,0x53,0x56,0x57,0x41,0x54,0x41,0x55,0x41,0x57};
 const unsigned char leave[]={0x48,0x89,0x5c,0x24,0x18,0x48,0x89,0x74,0x24,0x20,0x55,0x57};
 return !memcmp((void*)(base+0xdaa7f0),leave,sizeof(leave)) && explorerBuildSupported(base) && !memcmp((void*)(base+0xdb18e0),enter,sizeof(enter))
  && !memcmp((void*)(base+0xdb4650),change,sizeof(change));
}
bool context(unsigned char* world,unsigned char* pc,unsigned char* actor,unsigned char* character,uintptr_t base) {
 return world&&pc&&actor&&character&&!*(void**)(world+0x38)&&pc[0xf0]==3&&actor[0xf0]==3
  &&character[0xf0]==3
  && ((*(void**)(character+0x258)==pc && *(void**)(pc+0x248)==character)
   || (*(void**)(pc+0x248)==actor && *(void**)(character+0xa00)==actor))
  &&((void*(*)(void*))(base+0x23006a0))(actor)==world;
}
}
extern "C" __declspec(dllexport) int vehicle_seat(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 int seat=(int)b.integer(b.storage,1);int mode=(int)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!signatures(base)){b.push(b.storage,-10);return 1;}
 if(!context(world,pc,actor,character,base)){b.push(b.storage,-11);return 1;}
 auto seats=*(unsigned char***)(actor+0xe68);int count=*(int*)(actor+0xe70);
 if(!seats||count<=0||count>32||seat<0||seat>=count||!seats[seat]){b.push(b.storage,-12);return 1;}
 if(mode==0 || mode==3) {
  if(*(void**)(character+0xa00)){b.push(b.storage,-13);return 1;}
  if(*(void**)(seats[seat]+0x270)||*(void**)(seats[seat]+0x278)){b.push(b.storage,-14);return 1;}
  // Native TryEnter(controller,preferredSeat) validates before committing the
  // seat, setting controller/character occupants and invoking native attach/input.
  if(mode==0){
   int result=((int(*)(void*,void*,int))(base+0xdb18e0))(actor,pc,seat);
   if(result<0){b.push(b.storage,-15);return 1;}
  }else{
   // The menu is explicit. Use the same validation as TryEnter, without its
   // fallback to a different seat when the selected seat is rejected.
   int result[2]={-1,0};
   ((void*(*)(void*,int*,void*))(base+0xd80640))(actor,result,pc);
   if(!result[1])((void*(*)(void*,int*,void*,void*,int,bool,bool,bool))(base+0xd807a0))(actor,result,pc,nullptr,seat,true,true,true);
   if(result[1]||result[0]!=seat){b.push(b.storage,-15);return 1;}
   ((void(*)(void*,void*,int*))(base+0xdb1a00))(actor,pc,result);
  }
 } else if(mode==1) {
  if(*(void**)(character+0xa00)!=actor){b.push(b.storage,-16);return 1;}
  unsigned char* current=nullptr;
  for(int i=0;i<count;i++)if(seats[i]&&*(void**)(seats[i]+0x270)==pc&&*(void**)(seats[i]+0x278)==character){current=seats[i];break;}
  auto target=seats[seat];
  if(current==target){b.push(b.storage,seat);return 1;}
  if(*(void**)(target+0x270)||*(void**)(target+0x278)){b.push(b.storage,-14);return 1;}
  if(!current||pc[0x568]||character[0x12e6]||!(target[0x281]&1)||!((bool(*)(void*,uint8_t))(base+0xafd660))(character,0x20)){
   b.push(b.storage,-20);return 1;
  }
  // Skip the switchable-seat/group filter and keep the vehicle's native
  // transition validation and possession, attachment and mount setup.
  auto vtable=*(uintptr_t**)actor;
  unsigned char reason=0;
  if(!((bool(*)(void*,void*,int,unsigned char*))(vtable[0xc68/8]))(actor,character,seat,&reason)){
   b.push(b.storage,-20);return 1;
  }
  unsigned char activity[3]{};
  if(!((bool(*)(void*,void*,int,void*))(base+0xdb4930))(actor,current,seat,activity)){
   b.push(b.storage,-20);return 1;
  }
 } else if(mode==2) {
  if(*(void**)(character+0xa00)!=actor){b.push(b.storage,-16);return 1;}
  bool ok=((bool(*)(void*,void*,bool,bool,void*,bool))(base+0xdaa7f0))(actor,character,false,false,nullptr,false);
  b.push(b.storage,ok && !*(void**)(character+0xa00)?0:-19);return 1;
 } else {b.push(b.storage,-17);return 1;}
 int actual=-1;
 for(int i=0;i<count;i++)if(seats[i]&&*(void**)(seats[i]+0x270)==pc&&*(void**)(seats[i]+0x278)==character){actual=i;break;}
 if(*(void**)(character+0xa00)!=actor)actual=-18;
 b.push(b.storage,actual);return 1;
}

// FuelTank packs its client/standalone normalized level at +0x10. The engine's
// getter uses the float only for NM_DedicatedServer (1); standalone uses this byte.
extern "C" __declspec(dllexport) int vehicle_fuel(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(unsigned char*)b.integer(b.storage,1);
 auto tank=(unsigned char*)b.integer(b.storage,1);
 int fill=(int)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char getter[]={0x83,0xfa,0x01,0x75,0x20};
 const unsigned char packed[]={0x0f,0xb6,0x41,0x10};
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0x90d100),getter,sizeof(getter))
  ||memcmp((void*)(base+0x90d125),packed,sizeof(packed))){b.push(b.storage,-10);return 1;}
 if(!actor||tank!=actor+0xb1c||actor[0xf0]!=3){b.push(b.storage,-11);return 1;}
 auto world=(unsigned char*)((void*(*)(void*))(base+0x23006a0))(actor);
 if(!world||*(void**)(world+0x38)){b.push(b.storage,-11);return 1;}
 float capacity=*(float*)(tank+4);
 if(!(capacity>0 && capacity<1e9f)){b.push(b.storage,-12);return 1;}
 if(fill==1){*(float*)tank=capacity;tank[0x10]=255;}
 b.push(b.storage,1);b.pushNumber(b.storage,*(float*)tank);
 b.pushNumber(b.storage,capacity);b.push(b.storage,tank[0x10]);
 b.pushNumber(b.storage,((float(*)(void*,int))(base+0x90d100))(tank,0));
 return 5;
}

// Neutral native movement modifiers for newly spawned standalone vehicles.
// Refresh uses the same cache routine as the movement component's initialization.
extern "C" __declspec(dllexport) int vehicle_movement(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(unsigned char*)b.integer(b.storage,1);
 auto movement=(unsigned char*)b.integer(b.storage,1);
 int initialize=(int)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char cache[]={0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x81,0xec,0x80,0,0,0};
 // mulss xmm0,[movement+0x714].
 const unsigned char factorCurrent[]={0xf3,0x0f,0x59,0x83,0x14,0x07,0,0};
 const unsigned char* factor=factorCurrent;
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0xbddb40),cache,sizeof(cache))
  ||memcmp((void*)(base+0xace3b1),factor,sizeof(factorCurrent))){b.push(b.storage,-10);return 1;}
 if(!actor||!movement||*(void**)(actor+0x288)!=movement||actor[0xf0]!=3){b.push(b.storage,-11);return 1;}
 auto world=(unsigned char*)((void*(*)(void*))(base+0x23006a0))(actor);
 if(!world||*(void**)(world+0x38)){b.push(b.storage,-11);return 1;}
 float before=*(float*)(movement+0x714);
 if(initialize==1){
  // These values are normally populated by native replicated movement state.
  // Only repair uninitialized zero modifiers; preserve nonzero native rates.
  const int offsets[]={0x934,0x938,0x700,0x714,0x718};
  for(int offset: offsets)
   if(*(float*)(actor+offset)==0.0f)*(float*)(actor+offset)=1.0f;
  ((void(*)(void*,void*))(base+0xbddb40))(movement,actor);
 }
 b.push(b.storage,1);b.pushNumber(b.storage,before);b.pushNumber(b.storage,*(float*)(movement+0x714));
 return 3;
}


// Mounted-item interface: native magazine capacity/load and ammo synchronization.
extern "C" __declspec(dllexport) int vehicle_weapon(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto mount=(unsigned char*)b.integer(b.storage,1);int mode=(int)b.integer(b.storage,1);
 uint64_t name=(uint64_t)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char multi[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10};
 const unsigned char single[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10,0x57};
 const unsigned char projectileLoad[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10,0x48,0x89,0x7c,0x24,0x18,0x41,0x56};
 // movsx eax,byte [rcx+rounds]; ret.
 const unsigned char projectileReadCurrent[]={0x0f,0xbe,0x81,0x65,0x08,0,0,0xc3};
 const unsigned char* projectileRead=projectileReadCurrent;
 const unsigned char dataGetterCurrent[]={0x40,0x57,0x48,0x83,0xec,0x70,0x80,0xb9,0xc0,0x08,0,0,0};
 const unsigned char* dataGetter=dataGetterCurrent;
 if(!signatures(base)||memcmp((void*)(base+0xd64d80),multi,sizeof(multi))
  ||memcmp((void*)(base+0xd64d10),single,sizeof(single))
  ||memcmp((void*)(base+0xab3b80),dataGetter,sizeof(dataGetterCurrent))){b.push(b.storage,-10);return 1;}
 if(!context(world,pc,actor,character,base)||*(void**)(character+0xa00)!=actor
  ||!mount||*(void**)(mount+0xa0)!=character){b.push(b.storage,-11);return 1;}
 auto item=mount+0xb0;auto vt=*(uintptr_t**)item;
 auto load=vt[0x198/8];auto read=vt[0x1b0/8];auto maximum=vt[0x1b8/8];
 const bool projectile=load==base+0xabc7b0&&read==base+0xab42b0;
 const bool existing=(load==base+0xd64d80||load==base+0xd64d10)
  &&(read==base+0xd58a80||read==base+0xd58a70);
 if((!existing&&!projectile)||maximum!=base+0xaac8c0){b.push(b.storage,-12);return 1;}
 if(projectile&&(mode<0||mode>2||memcmp((void*)load,projectileLoad,sizeof(projectileLoad))
  ||memcmp((void*)read,projectileRead,sizeof(projectileReadCurrent)))){b.push(b.storage,-12);return 1;}
 auto data=(unsigned char*)((void*(*)(void*))(base+0xab3b80))(mount);
 if(!data){b.push(b.storage,-13);return 1;}
 int before=((int(*)(void*))read)(item),capacity=((int(*)(void*))maximum)(item);
 if(capacity<1||capacity>(projectile?127:10000)){b.push(b.storage,-14);return 1;}
 if(mode==1 && before<capacity)((void(*)(void*,uint64_t))load)(item,name);
 else if(mode==2 && before>0){
  // ClientSyncAmmo updates the client cache, not the authoritative magazine.
  // The exact native read implementation above identifies the correct storage.
  if(projectile){
   const unsigned char consumeCurrent[]={0x28,0x91,0x15,0x09,0,0,0xc3};
   if((*(uintptr_t**)mount)[0x4f8/8]!=base+0xac4970
    ||memcmp((void*)(base+0xac4970),consumeCurrent,sizeof(consumeCurrent))){b.push(b.storage,-12);return 1;}
   ((void(*)(void*,uint8_t))(base+0xac4970))(mount,1);
  }else{
   *(int*)(item+(read==base+0xd58a80?0x820:0x8c4))=before-1;
   int amount=before-1;b.call(mount,L"ClientSyncAmmo",&amount);
  }
 }
 int after=((int(*)(void*))read)(item);
 b.push(b.storage,1);b.push(b.storage,before);b.push(b.storage,after);b.push(b.storage,capacity);
 b.pushNumber(b.storage,*(float*)(data+0x74));b.pushNumber(b.storage,*(float*)(data+0x78));
 b.pushNumber(b.storage,*(float*)(data+0x54));
 return 7;
}


namespace {
struct ReflectedFields {
 void(*name)(void*,const wchar_t*,int,void*);
 void*(*property)(void*,uint64_t);int*(*offset)(void*);
 ReflectedFields(){auto m=GetModuleHandleW(L"UE4SS.dll");
  name=(decltype(name))GetProcAddress(m,"??0FName@Unreal@RC@@QEAA@PEB_WW4EFindName@12@PEAX@Z");
  property=(decltype(property))GetProcAddress(m,"?FindProperty@UStruct@Unreal@RC@@QEAAPEAVFProperty@23@UFName@23@@Z");
  offset=(decltype(offset))GetProcAddress(m,"?GetOffset_Internal@FProperty@Unreal@RC@@QEAAAEAHXZ");}
 int at(void* structure,const wchar_t* text){if(!name||!property||!offset)return -1;
  uint64_t n=0;name(&n,text,0,nullptr);auto p=property(structure,n);if(!p)return -1;
  int o=*offset(p);return o>=0&&o<16384?o:-1;}
 template<class T>bool put(void* structure,unsigned char* bytes,const wchar_t* text,T value){
  int o=at(structure,text);if(o<0||o+(int)sizeof(T)>1024)return false;memcpy(bytes+o,&value,sizeof(T));return true;}
};
}
// Use the game's ammo damage row and damage type for offline impacts.
extern "C" __declspec(dllexport) int weapon_impact(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto table=(unsigned char*)b.integer(b.storage,1);auto structure=(void*)b.integer(b.storage,1);
 uint64_t code=(uint64_t)b.integer(b.storage,1);auto gameplay=(void*)b.integer(b.storage,1);
 auto system=(void*)b.integer(b.storage,1);int radial=(int)b.integer(b.storage,1);
 float point[3]={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!signatures(base)||!context(world,pc,actor,character,base)||!table||!structure
  ||*(void**)(table+0x28)!=structure||!gameplay||!system){b.push(b.storage,-11);return 1;}
 auto map=table+0x30;auto entries=*(unsigned char**)map;int count=*(int*)(map+8),bits=*(int*)(map+0x28);
 if(count<0||count>4096||bits<count||bits>4096||(count&&!entries)){b.push(b.storage,-12);return 1;}
 auto flags=*(uint32_t**)(map+0x20);if(!flags)flags=(uint32_t*)(map+0x10);
 unsigned char* row=nullptr;
 for(int i=0;i<bits;i++)if((flags[i/32]&(1u<<(i%32)))&&*(uint64_t*)(entries+i*24)==code)row=*(unsigned char**)(entries+i*24+8);
 if(!row){b.push(b.storage,-13);return 1;}
 ReflectedFields f;int damageOffset=f.at(structure,L"Damage"),typeOffset=f.at(structure,L"DamageType"),radiusOffset=f.at(structure,L"ExplosionRadius");
 if(damageOffset<0||typeOffset<0||radiusOffset<0){b.push(b.storage,-14);return 1;}
 float damage=*(float*)(row+damageOffset),radius=*(float*)(row+radiusOffset);void* type=*(void**)(row+typeOffset);
 if(!(damage>0&&damage<1e7f)||!type||!(radius>=0&&radius<1e6f)){b.push(b.storage,-15);return 1;}
 alignas(16) unsigned char params[1024]{};void* ignored[2]={actor,character};struct Array{void* data;int num,max;} ignore{ignored,2,2};
 bool ok=true;
 if(radial&&radius>0){
  auto fn=b.find(gameplay,L"ApplyRadialDamage");if(!fn){b.push(b.storage,-16);return 1;}
  ok=f.put(fn,params,L"WorldContextObject",world)&&f.put(fn,params,L"BaseDamage",damage)
   &&f.put(fn,params,L"DamageRadius",radius)&&f.put(fn,params,L"DamageTypeClass",type)
   &&f.put(fn,params,L"IgnoreActors",ignore)&&f.put(fn,params,L"DamageCauser",actor)
   &&f.put(fn,params,L"InstigatedByController",pc);
  int origin=f.at(fn,L"Origin");if(origin<0)ok=false;else memcpy(params+origin,point,12);
  if(ok)b.process(gameplay,fn,params);
 }else{
  // Visibility trace from the gun platform to the cursor, ignoring its own occupants.
  float start[3]{};b.call(actor,L"K2_GetActorLocation",start);start[2]+=150;
  alignas(16) unsigned char trace[256]{};memcpy(trace,&world,8);memcpy(trace+8,start,12);memcpy(trace+20,point,12);
  trace[33]=1;memcpy(trace+40,&ignore,sizeof(ignore));trace[196]=1;
  if(!b.call(system,L"LineTraceSingle",trace)||!trace[236]||!(trace[60]&1)){b.push(b.storage,0);b.pushNumber(b.storage,damage);return 2;}
  auto weak=(void*(*)(void*))GetProcAddress(GetModuleHandleW(L"UE4SS.dll"),"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");
  auto target=weak?weak(trace+60+104):nullptr;if(!target){b.push(b.storage,0);return 1;}
  auto fn=b.find(gameplay,L"ApplyPointDamage");if(!fn){b.push(b.storage,-16);return 1;}
  ok=f.put(fn,params,L"DamagedActor",target)&&f.put(fn,params,L"BaseDamage",damage)
   &&f.put(fn,params,L"EventInstigator",pc)&&f.put(fn,params,L"DamageCauser",actor)&&f.put(fn,params,L"DamageTypeClass",type);
  int hit=f.at(fn,L"HitInfo"),direction=f.at(fn,L"HitFromDirection");if(hit<0||direction<0)ok=false;
  else{memcpy(params+hit,trace+60,136);float v[3]={point[0]-start[0],point[1]-start[1],point[2]-start[2]};
   float length=sqrtf(v[0]*v[0]+v[1]*v[1]+v[2]*v[2]);if(length>0)for(float& x:v)x/=length;memcpy(params+direction,v,12);}
  if(ok)b.process(gameplay,fn,params);
 }
 b.push(b.storage,ok?1:-17);b.pushNumber(b.storage,damage);b.pushNumber(b.storage,radius);return 3;
}


// One cursor query per shot; never scans actors or traces from an idle tick.
extern "C" __declspec(dllexport) int weapon_cursor(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);
 auto world=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!signatures(base)||!pc||!actor||!world||*(void**)(world+0x38)||pc[0xf0]!=3
  ||((void*(*)(void*))(base+0x23006a0))(actor)!=world){b.push(b.storage,0);return 1;}
 alignas(16) unsigned char hit[1024]{};ReflectedFields f;
 auto fn=b.find(pc,L"GetHitResultUnderCursor");if(!fn){b.push(b.storage,0);return 1;}
 int result=f.at(fn,L"ReturnValue"),out=f.at(fn,L"HitResult");
 if(result<0||out<0||!f.put(fn,hit,L"TraceChannel",(unsigned char)3)){b.push(b.storage,0);return 1;}
 b.process(pc,fn,hit);
 b.push(b.storage,hit[result]&&(hit[out]&1)?1:0);
 for(int i=0;i<3;i++)b.pushNumber(b.storage,*(float*)(hit+out+28+i*4));
 for(int i=0;i<3;i++)b.pushNumber(b.storage,*(float*)(hit+out+52+i*4));
 return 7;
}


namespace {
struct MotionFix {
 unsigned char *world,*actor,*movement,*anim;
 void** movementOriginal;void** animOriginal;
 float last[3]{};bool haveLast=false;
 bool throttleScaled=false;
};
// Opt-in analog control ("acontrol" console command). Off keeps stock behavior.
volatile long analogMode=0;float analogThrottleScale=1;
float analogLastInput[2]{},analogLastSpeed=0;volatile long analogHooked=0;
std::unordered_map<void*,MotionFix*> motionComponents,motionAnimations;
bool localMotion(MotionFix* s){return s&&s->actor&&s->world&&!*(void**)(s->world+0x38)
 &&s->actor[0xf0]==3&&*(void**)(s->actor+0x288)==s->movement;}
void steering(MotionFix* s){
 if(!localMotion(s))return;
 // The native client saved-move path normally translates acceleration.Y into
 // +/- MaxSteeringAngle (ADA557..ADA57C). Standalone never enters that path.
 float axis=*(float*)(s->movement+0x234),maximum=*(float*)(s->movement+0xe74);
 if(!std::isfinite(axis)||!(maximum>0&&maximum<=180))return;
 if(analogMode){
  // Proportional: a partial stick deflection steers to the same fraction of the limit.
  float scale=axis>1?1:axis<-1?-1:axis;if(fabsf(scale)<0.02f)scale=0;
  *(float*)(s->movement+0x12c4)=-maximum*scale;return;
 }
 *(float*)(s->movement+0x12c4)=axis>0?-maximum:axis<0?maximum:0;
}
// Preserve the stock tread/material calculation, skipping its NM_Client gate.
using TreadUpdate=void(*)(void*,float,float*,float,void*);
TreadUpdate treadUpdate=nullptr;
bool initializeTreadUpdate(uintptr_t base){
 if(treadUpdate)return true;
 const unsigned char prefix[]={0x48,0x8b,0xc4,0x55,0x53,0x56,0x48,0x8d,0x68,0xa9,
  0x48,0x81,0xec,0xc0,0,0,0,0x0f,0x29,0x70,0xd8,0x48,0x8b,0xf1};
 const unsigned char args[]={0x44,0x0f,0x29,0x48,0xa8,0x49,0x8b,0xd8,0x44,0x0f,0x28,0xcb,0x0f,0x28,0xf1};
 const unsigned char gate[]={0x83,0xf8,0x03,0x0f,0x85,0x7f,0x03,0,0};
 const unsigned char body[]={0x48,0x8b,0x06,0x48,0x8d,0x55,0xbf};
 if(memcmp((void*)(base+0xdc16d0),prefix,sizeof(prefix))
  ||memcmp((void*)(base+0xdc16f0),args,sizeof(args))
  ||memcmp((void*)(base+0xdc1734),gate,sizeof(gate))
  ||memcmp((void*)(base+0xdc173d),body,sizeof(body)))return false;
 auto code=(unsigned char*)VirtualAlloc(nullptr,64,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);
 if(!code)return false;
 memcpy(code,prefix,sizeof(prefix));
 memcpy(code+sizeof(prefix),args,sizeof(args));
 auto jump=code+sizeof(prefix)+sizeof(args);
 const unsigned char indirect[]={0xff,0x25,0,0,0,0};
 memcpy(jump,indirect,sizeof(indirect));
 auto target=base+0xdc173d;
 memcpy(jump+sizeof(indirect),&target,sizeof(target));
 DWORD old;
 if(!VirtualProtect(code,64,PAGE_EXECUTE_READ,&old)){VirtualFree(code,0,MEM_RELEASE);return false;}
 FlushInstructionCache(GetCurrentProcess(),code,64);
 treadUpdate=(TreadUpdate)code;
 return true;
}
void animateTreads(MotionFix* s,float dt,uintptr_t base){
 if(!treadUpdate||!localMotion(s)||!std::isfinite(dt)||dt<=0)return;
 auto actor=s->actor;
 auto tread=actor+0xcfc;
 float length=*(float*)(tread+8);
 if(!std::isfinite(length)||length<=0||!*(void**)(actor+0x280))return;
 // Match the original tick: use signed angular motion for near-stationary turns.
 auto velocity=(float*)(s->movement+0xc4);
 float speedSquared=velocity[0]*velocity[0]+velocity[1]*velocity[1]+velocity[2]*velocity[2];
 if(!std::isfinite(speedSquared))return;
 float angular=0;
 if(speedSquared<4.0f){
  angular=((float(*)(void*,void*,void*,void*,float))(base+0xd90b10))(
   actor,s->movement,tread+0x14,tread+0x18,dt);
  if(!std::isfinite(angular)||std::abs(angular)<=0.001f)return;
 }
 treadUpdate(actor,dt,(float*)(tread+0xc),angular,tread);
}
void motionTick(void* component,float dt,int tick,void* function){
 auto s=motionComponents.at(component);steering(s);s->throttleScaled=false;
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 ((void(*)(void*,float,int,void*))(base+0xaf0ca0))(component,dt,tick,function);
 animateTreads(s,dt,base);
}
void motionWalking(void* component,float dt,int iterations){
 auto s=motionComponents.at(component);
 if(localMotion(s)&&!s->throttleScaled){
  // Record the raw input once per tick, before any test throttle scaling.
  auto input=(float*)(s->movement+0x230),velocity=(float*)(s->movement+0xc4);
  analogLastInput[0]=input[0];analogLastInput[1]=input[1];
  analogLastSpeed=sqrtf(velocity[0]*velocity[0]+velocity[1]*velocity[1]);
  if(analogMode&&analogThrottleScale<1&&std::isfinite(input[0]))input[0]*=analogThrottleScale;
  s->throttleScaled=true;
 }
 steering(s);
 ((void(*)(void*,float,int))((uintptr_t)GetModuleHandleW(nullptr)+0xae2e70))(component,dt,iterations);
}
void motionAnimation(void* animation,float dt){
 auto s=motionAnimations.at(animation);
 ((void(*)(void*,float))((uintptr_t)GetModuleHandleW(nullptr)+0xd5e8f0))(animation,dt);
 if(!localMotion(s))return;
 auto root=*(unsigned char**)(s->actor+0x130);if(!root)return;
 float position[3];memcpy(position,root+0x1d0,12);
 if(s->haveLast&&dt>0&&dt<1){
  float dx=position[0]-s->last[0],dy=position[1]-s->last[1];float length=sqrtf(dx*dx+dy*dy);
  if(length<1000){
   auto q=(float*)(root+0x1c0);float forwardX=1-2*(q[1]*q[1]+q[2]*q[2]);
   float forwardY=2*(q[0]*q[1]+q[3]*q[2]);
   float speed=length/dt;float dot=dx*forwardX+dy*forwardY;
   // Native graph inputs: signed planar speed and its configured leg-angle curve.
   float signedSpeed=dot<0?-speed:speed;
   *(float*)((unsigned char*)animation+0x268)=signedSpeed;
   auto angular=(float*)((unsigned char*)animation+0x26c);
   float threshold=*(float*)((unsigned char*)animation+0x290);
   // ABP_Mech selects its turning playback rate on exact angular != 0.
   // Translation must use walking playback, not tiny angular drift/noise.
   if(speed>threshold||fabsf(*angular)<0.001f)*angular=0;
   if(signedSpeed>threshold){
    auto curve=*(void**)((unsigned char*)animation+0x298);
    if(curve){float angle=(atan2f(dy,dx)-atan2f(forwardY,forwardX))*57.295779513f;
     while(angle>180)angle-=360;while(angle< -180)angle+=360;
     auto base=(uintptr_t)GetModuleHandleW(nullptr);
     *(float*)((unsigned char*)animation+0x270)=((float(*)(void*,float))(base+0x24dfea0))(curve,angle);}
   }
  }
 }
 memcpy(s->last,position,12);s->haveLast=true;
}
bool previousMotionHook(void* pointer){
 // Any earlier foxhole-vehicle-vN.dll may already own the hooked tables (v61 in
 // a running session); this copy replaces them, still calling the original natives.
 for(int version=11;version<100;version++){
  wchar_t name[32];swprintf(name,32,L"foxhole-vehicle-v%d.dll",version);
  auto old=(uintptr_t)GetModuleHandleW(name);
  if(!old)continue;
  auto nt=(IMAGE_NT_HEADERS64*)(old+((IMAGE_DOS_HEADER*)old)->e_lfanew);
  if((uintptr_t)pointer>=old&&(uintptr_t)pointer<old+nt->OptionalHeader.SizeOfImage)return true;
 }
 return false;
}
void** copyVirtuals(void** original,size_t size){
 auto result=(void**)VirtualAlloc(nullptr,size,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
 if(result)memcpy(result,original,size);return result;
}
}
// Simple vehicles use cached native speed multipliers for both walking and swimming.
// Standalone spawn leaves them at zero and does not refresh them.
namespace {
void** simpleMovementTable=nullptr;
void simpleMovementTick(unsigned char* movement,float dt,int tick,void* function){
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto actor=*(unsigned char**)(movement+0x148);
 if(actor&&actor[0xf0]==3
  &&*(void**)(actor+0x288)==movement&&*(void**)(actor+0x258)
  &&memcmp(movement+0x700,actor+0x930,3*sizeof(float))){
  auto world=(unsigned char*)((void*(*)(void*))(base+0x23006a0))(actor);
  if(world&&!*(void**)(world+0x38))((void(*)(void*,void*))(base+0xbddb40))(movement,actor);
 }
 ((void(*)(void*,float,int,void*))(base+0x2448400))(movement,dt,tick,function);
}
}
extern "C" __declspec(dllexport) int vehicle_simple_movement(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto actor=(unsigned char*)b.integer(b.storage,1);
 auto movement=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char cache[]={0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x81,0xec,0x80,0,0,0};
 const unsigned char tick[]={0x48,0x89,0x5c,0x24,0x10,0x48,0x89,0x74,0x24,0x18,0x57,0x48,0x83,0xec,0x60};
 const unsigned char simVehicleClass[]={0x4c,0x8b,0xdc,0x48,0x81,0xec,0x88,0,0,0};
 const unsigned char speed[]={0xf3,0x0f,0x10,0x83,0x0c,0x07,0,0,0xf3,0x0f,0x59,0x83,0,0x07,0,0};
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0xbddb40),cache,sizeof(cache))
  ||memcmp((void*)(base+0x2448400),tick,sizeof(tick))
  ||memcmp((void*)(base+0x126c510),simVehicleClass,sizeof(simVehicleClass))
  ||memcmp((void*)(base+0xbcc127),speed,sizeof(speed))){b.push(b.storage,-10);return 1;}
 if(!world||!actor||!movement||*(void**)(world+0x38)||actor[0xf0]!=3
  ||(*(uintptr_t*)movement!=base+0x3570740
   &&*(void***)movement!=simpleMovementTable)
  ||*(void**)(actor+0x288)!=movement||*(void**)(movement+0x148)!=actor
  ||((void*(*)(void*))(base+0x23006a0))(actor)!=world){b.push(b.storage,-11);return 1;}
 auto simClass=((unsigned char*(*)())(base+0x126c510))();
 auto actorClass=*(unsigned char**)(actor+0x10);
 const int classIndex=*(int*)(simClass+0x38);
 if(!actorClass||classIndex<0||classIndex>*(int*)(actorClass+0x38)
  ||(*(void***)(actorClass+0x30))[classIndex]!=simClass+0x30){b.push(b.storage,-11);return 1;}
 if(!simpleMovementTable){
  auto table=copyVirtuals(*(void***)movement,0xc00);
  if(!table){b.push(b.storage,-12);return 1;}
  table[0x320/8]=(void*)simpleMovementTick;
  DWORD old;
  if(!VirtualProtect(table,0xc00,PAGE_READONLY,&old)){
   VirtualFree(table,0,MEM_RELEASE);b.push(b.storage,-12);return 1;
  }
  simpleMovementTable=table;
 }
 ((void(*)(void*,void*))(base+0xbddb40))(movement,actor);
 InterlockedExchangePointer((PVOID volatile*)movement,simpleMovementTable);
 b.push(b.storage,1);return 1;
}

extern "C" __declspec(dllexport) int vehicle_visual_motion(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto actor=(unsigned char*)b.integer(b.storage,1);
 auto movement=(unsigned char*)b.integer(b.storage,1);auto animation=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char animCode[]={0x48,0x89,0x74,0x24,0x10,0x57,0x48,0x81,0xec,0x80,0,0,0};
 const unsigned char steeringCodeCurrent[]={0xf3,0x0f,0x11,0xb3,0xc4,0x12,0,0};
 const unsigned char* steeringCode=steeringCodeCurrent;
 if(!signatures(base)||memcmp((void*)(base+0xd5e8f0),animCode,sizeof(animCode))
  ||memcmp((void*)(base+0xae93fc),steeringCode,sizeof(steeringCodeCurrent))
  ||!initializeTreadUpdate(base)){b.push(b.storage,-10);return 1;}
 if(!world||!actor||!movement||*(void**)(world+0x38)||actor[0xf0]!=3
  ||*(void**)(actor+0x288)!=movement||*(void**)(movement+0x148)!=actor
  ||((void*(*)(void*))(base+0x23006a0))(actor)!=world){b.push(b.storage,-11);return 1;}
 if(motionComponents.count(movement)&&(*(void***)movement)[0x320/8]==(void*)motionTick){b.push(b.storage,1);return 1;}
 auto vt=*(void***)movement;
 if((vt[0x320/8]!=(void*)(base+0xaf0ca0)&&!previousMotionHook(vt[0x320/8]))||(vt[0x810/8]!=(void*)(base+0xae2e70)&&!previousMotionHook(vt[0x810/8]))){b.push(b.storage,-12);return 1;}
 auto av=animation?*(void***)animation:nullptr;
 if(av&&av[0x2a0/8]!=(void*)(base+0xd5e8f0)&&!previousMotionHook(av[0x2a0/8])){b.push(b.storage,-13);return 1;}
 auto mv=copyVirtuals(vt,0xc00);auto copyAnim=av?copyVirtuals(av,0x300):nullptr;
 if(!mv||(av&&!copyAnim)){if(mv)VirtualFree(mv,0,MEM_RELEASE);b.push(b.storage,-14);return 1;}
 auto s=new MotionFix{world,actor,movement,animation,vt,av};motionComponents[movement]=s;InterlockedIncrement(&analogHooked);
 mv[0x320/8]=(void*)motionTick;mv[0x810/8]=(void*)motionWalking;
 DWORD old;VirtualProtect(mv,0xc00,PAGE_READONLY,&old);InterlockedExchangePointer((PVOID volatile*)movement,mv);
 if(av){motionAnimations[animation]=s;copyAnim[0x2a0/8]=(void*)motionAnimation;
  VirtualProtect(copyAnim,0x300,PAGE_READONLY,&old);InterlockedExchangePointer((PVOID volatile*)animation,copyAnim);}
 b.push(b.storage,1);b.push(b.storage,av?1:0);return 2;
}

// acontrol: mode 0/1 sets analog steering, -1 only queries; scale in (0,1] caps throttle for testing.
extern "C" __declspec(dllexport) int vehicle_analog_control(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto mode=b.integer(b.storage,1);double scale=b.number(b.storage,1);
 if(mode==0||mode==1)InterlockedExchange(&analogMode,(long)mode);
 if(std::isfinite(scale)&&scale>0&&scale<=1)analogThrottleScale=(float)scale;
 b.push(b.storage,analogMode);b.pushNumber(b.storage,analogThrottleScale);
 b.pushNumber(b.storage,analogLastInput[0]);b.pushNumber(b.storage,analogLastInput[1]);
 b.pushNumber(b.storage,analogLastSpeed);b.push(b.storage,analogHooked);
 return 6;
}

namespace {
bool weaponFxSignatures(uintptr_t base){
 const unsigned char support[]={0x40,0x53,0x48,0x83,0xec,0x20,0x48,0x81,0xc1,0xf0,0x07,0,0};
 const unsigned char emitter[]={0x48,0x8b,0xc4,0x48,0x89,0x58,0x10,0x48,0x89,0x68,0x18};
 const unsigned char sound[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x6c,0x24,0x10};
 const unsigned char hitscan[]={0x48,0x85,0xc9,0x0f,0x84,0xfe,0x03,0,0,0x55,0x53,0x56,0x57};
 const unsigned char explosionCurrent[]={0x40,0x55,0x53,0x56,0x57,0x41,0x55,0x41,0x56,0x41,0x57,0x48,0x8d,0x6c};
 const unsigned char* explosion=explosionCurrent;
 return signatures(base)&&!memcmp((void*)(base+0xab1f70),support,sizeof(support))
  &&!memcmp((void*)(base+0x25994b0),emitter,sizeof(emitter))
  &&!memcmp((void*)(base+0x11b90f0),sound,sizeof(sound))
  &&!memcmp((void*)(base+0xa07440),hitscan,sizeof(hitscan))
  &&!memcmp((void*)(base+0xde0100),explosion,sizeof(explosionCurrent));
}
bool artilleryMount(uintptr_t* table,uintptr_t base){
 return table[0x4d8/8]==base+0xd2eb10&&table[0x4f0/8]==base+0xd37d00;
}
}
// Standalone seats never receive the initial turret replication update.
extern "C" __declspec(dllexport) int vehicle_prepare_gunner_aim(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto mount=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char initialize[]={0x48,0x81,0xec,0x88,0,0,0,0xf3,0x0f,0x10,0x29};
 if(!weaponFxSignatures(base)||memcmp((void*)(base+0xa3b5b0),initialize,sizeof(initialize))){
  b.push(b.storage,-10);return 1;
 }
 if(!context(world,pc,actor,character,base)||*(void**)(character+0xa00)!=actor
  ||!mount||*(void**)(mount+0xa0)!=character||!(mount[0x819]&1)){
  b.push(b.storage,-11);return 1;
 }
 auto vt=*(uintptr_t**)mount;
 const bool artillery=artilleryMount(vt,base);
 if(vt[0x4d8/8]!=base+0xdff400&&vt[0x4c8/8]!=base+0xd5e000&&!artillery){
  b.push(b.storage,0);return 1;
 }
 auto support=((void*(*)(void*))(base+0xab1f70))(mount);
 const int index=(int)*(int8_t*)(mount+0x818);
 if(!support||index<0||index>31){b.push(b.storage,0);return 1;}
 auto sv=*(uintptr_t**)support;
 auto state=((float*(*)(void*,int))sv[0x18/8])(support,index);
 const float unset=(std::numeric_limits<float>::max)();
 if(!state||state[0]!=unset||state[1]!=unset){b.push(b.storage,0);return 1;}
 // Use the same interpolation initializer as OnRep_GunnerYawAndPitch.
 uint64_t angles=0;
 ((void*(*)(void*,void*,int))sv[0x10/8])(support,&angles,index);
 ((bool(*)(void*,uint64_t))(base+0xa3b5b0))(state,angles);
 b.push(b.storage,1);return 1;
}

extern "C" __declspec(dllexport) int vehicle_ship_traverse(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto ship=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto mount=(unsigned char*)b.integer(b.storage,1);float yaw=(float)b.number(b.storage,1);
 float delta=(float)b.number(b.storage,1);auto dataStruct=(void*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!weaponFxSignatures(base)||!std::isfinite(yaw)||std::abs(yaw)>180.f||!std::isfinite(delta)||delta<0||delta>0.1f||!dataStruct
  ||!context(world,pc,ship,character,base)||*(void**)(character+0xa00)!=ship
  ||!mount||*(void**)(mount+0xa0)!=character||!(mount[0x819]&1)
  ||!artilleryMount(*(uintptr_t**)mount,base)){b.push(b.storage,0);return 1;}
 auto support=((unsigned char*(*)(void*))(base+0xab1f70))(mount);
 if(support!=ship+0x13c0){b.push(b.storage,0);return 1;}
 auto table=*(uintptr_t**)support;
 const int index=(int)*(int8_t*)(mount+0x818);
 if(table[0xc8/8]!=base+0xd535a0||table[0x20/8]!=base+0xac7bc0||index<1||index>32){b.push(b.storage,0);return 1;}
 auto row=((unsigned char*(*)(void*,int))table[0xc8/8])(support,index);
 if(!row||(row[0x2c]&4)){b.push(b.storage,0);return 1;}
 static int trackingSpeed=-1;
 if(trackingSpeed<0)trackingSpeed=ReflectedFields().at(dataStruct,L"TrackingSpeed");
 auto data=(unsigned char*)((void*(*)(void*))(base+0xab3b80))(mount);
 if(!data||trackingSpeed<0||trackingSpeed>256){b.push(b.storage,0);return 1;}
 float rate=*(float*)(data+trackingSpeed);
 float current=*(float*)row;
 if(!std::isfinite(rate)||rate<0||rate>3600||!std::isfinite(current)){b.push(b.storage,0);return 1;}
 float difference=std::remainder(yaw-current,360.f),step=rate*delta;
 if(rate>0)yaw=std::remainder(current+std::copysign(std::fmin(std::fabs(difference),step),difference),360.f);
 // Preserve the gun's elevation and publish the native local yaw. Standalone
 // skips the replicated interpolator used by the ship's rendering path.
 float angles[2]={yaw,*(float*)(row+4)};
 uint64_t packed;memcpy(&packed,angles,sizeof(packed));
 ((void(*)(void*,int,uint64_t))table[0x20/8])(support,index,packed);
 memcpy(row+8,angles,sizeof(angles));memcpy(row+16,angles,sizeof(angles));
 *(float*)(row+24)=0;*(float*)(row+28)=0;
 b.push(b.storage,1);b.pushNumber(b.storage,rate);b.pushNumber(b.storage,yaw);return 3;
}

// The replication notifications skip standalone, but their particle routines
// already resolve the correct barrel socket and update the stock effects.
extern "C" __declspec(dllexport) int vehicle_flame_fx(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto mount=(unsigned char*)b.integer(b.storage,1);int mode=(int)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char stream[]={0x48,0x8b,0xc4,0x57,0x48,0x81,0xec,0x90,0,0,0};
 const unsigned char burst[]={0x40,0x53,0x48,0x83,0xec,0x60,0x48,0x8b,0xd9};
 if(!weaponFxSignatures(base)||memcmp((void*)(base+0xd6e760),stream,sizeof(stream))
  ||memcmp((void*)(base+0xd6ef40),burst,sizeof(burst))||!world||*(void**)(world+0x38)
  ||!pc||pc[0xf0]!=3||!character||character[0xf0]!=3||!mount||*(void**)(mount+0xa0)!=character){b.push(b.storage,0);return 1;}
 auto vt=*(uintptr_t**)mount;
 if(vt[0x4c8/8]!=base+0xd5e000||vt[0x4f0/8]!=base+0xd67910||vt[0x478/8]!=base+0xd57740){b.push(b.storage,0);return 1;}
 auto setStream=(void(*)(void*,float))(base+0xd6e760);
 auto setBurst=(void(*)(void*,bool,void*))(base+0xd6ef40);
 float point[3]{};
 if(!mode){setStream(mount,-1.f);setBurst(mount,false,point);b.push(b.storage,1);return 1;}
 for(auto& coord:point)coord=(float)b.number(b.storage,1);
 if(!context(world,pc,actor,character,base)||*(void**)(character+0xa00)!=actor||!(mount[0x819]&1)
  ||!*(void**)(mount+0x9d8)||!std::isfinite(point[0])||!std::isfinite(point[1])||!std::isfinite(point[2])){b.push(b.storage,0);return 1;}
 auto support=((void*(*)(void*))(base+0xab1f70))(mount);
 int index=(int)*(int8_t*)(mount+0x818);
 if(!support||index<0||index>31||!((void*(*)(void*,int))(base+0xab4430))(actor,index)){b.push(b.storage,0);return 1;}
 alignas(16) float muzzle[12]{};
 ((void*(*)(void*,void*,int,int))(*(uintptr_t**)support)[0x78/8])(support,muzzle,index,0);
 float range=((float(*)(void*))vt[0x478/8])(mount);
 float length=std::hypot(std::hypot(point[0]-muzzle[4],point[1]-muzzle[5]),point[2]-muzzle[6]);
 if(!std::isfinite(length)||!std::isfinite(range)||range<=0||muzzle[8]<=0){b.push(b.storage,0);return 1;}
 setStream(mount,std::fmin(1.f,std::fmin(length,range)/1800.f));
 setBurst(mount,mode==2&&length<=range&&*(void**)(mount+0x9e0),point);
 b.push(b.storage,*(void**)(mount+0x9e8)?1:0);return 1;
}

// The projectile mount resolves its current barrel through native gun support.
extern "C" __declspec(dllexport) int vehicle_rocket_muzzle(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto mount=(unsigned char*)b.integer(b.storage,1);auto particle=(void*)b.integer(b.storage,1);
 auto sound=(void*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char muzzle[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10,0x48,0x89,0x7c,0x24};
 if(!weaponFxSignatures(base)||memcmp((void*)(base+0xab0cc0),muzzle,sizeof(muzzle))
  ||!context(world,pc,actor,character,base)||*(void**)(character+0xa00)!=actor
  ||!mount||*(void**)(mount+0xa0)!=character||!(mount[0x819]&1)
  ||(*(uintptr_t**)mount)[0x4e0/8]!=base+0xabf1b0){b.push(b.storage,0);return 1;}
 alignas(16) float transform[12]{};
 ((void*(*)(void*,void*))(base+0xab0cc0))(mount,transform);
 for(float value:transform)if(!std::isfinite(value)){b.push(b.storage,0);return 1;}
 if(transform[8]<=0||transform[9]<=0||transform[10]<=0){b.push(b.storage,0);return 1;}
 if(particle)((void*(*)(void*,void*,void*,bool,unsigned char,bool))(base+0x25994b0))(world,particle,transform,true,0,true);
 if(sound){
  float rotation[3]{};
  ((void*(*)(void*,void*))(base+0x13648a0))(transform,rotation);
  ((void(*)(void*,void*,void*,void*,float,float,float,void*,void*,void*))(base+0x11b90f0))(world,sound,transform+4,rotation,1,1,0,nullptr,nullptr,character);
 }
 b.push(b.storage,1);
 for(int i=4;i<7;i++)b.pushNumber(b.storage,transform[i]);
 return 4;
}

// Same native gun-support transform and effect factories as AABFC0/D521F0.
// Their outer NM_Client-only dispatch is omitted for this local authority mount.
extern "C" __declspec(dllexport) int weapon_muzzle_fx(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto mount=(unsigned char*)b.integer(b.storage,1);auto particle=(void*)b.integer(b.storage,1);
 auto sound=(void*)b.integer(b.storage,1);auto tracer=(void*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!weaponFxSignatures(base)){b.push(b.storage,-10);return 1;}
 if(!context(world,pc,actor,character,base)||*(void**)(character+0xa00)!=actor
  ||!mount||*(void**)(mount+0xa0)!=character){b.push(b.storage,-11);return 1;}
 auto vt=*(uintptr_t**)mount;bool cannon=vt[0x4d8/8]==base+0xdff400;
 bool hmg=vt[0x4c8/8]==base+0xd5e000;
 bool artillery=artilleryMount(vt,base);
 if(!cannon&&!hmg&&!artillery){b.push(b.storage,-12);return 1;}
 auto support=((void*(*)(void*))(base+0xab1f70))(mount);
 if(!support){b.push(b.storage,-13);return 1;}
 int index=(int)*(int8_t*)(mount+0x818);if(index<0||index>31){b.push(b.storage,-14);return 1;}
 auto sv=*(uintptr_t**)support;
 int barrel=0;
 bool alternate=artillery?(mount[0x974]&0x20)!=0:cannon?mount[0x918]!=0:mount[0x8ce]!=0;
 if(alternate){
  int count=((int(*)(void*,int))sv[0x80/8])(support,index);
  if(count<1||count>32){b.push(b.storage,-15);return 1;}
  auto last=mount+(artillery?0x976:cannon?0x94d:0x97d);barrel=(*last+1)%count;*last=(unsigned char)barrel;
 }
 alignas(16) float transform[12]{};
 ((void*(*)(void*,void*,int,int))sv[0x78/8])(support,transform,index,barrel);
 for(int i=0;i<12;i++)if(!std::isfinite(transform[i])){b.push(b.storage,-16);return 1;}
 // Native barrel transforms include their full rotation, translation and scale.
 if(!artillery)((void(*)(void*,int,bool))sv[0x58/8])(support,index,true);
 uintptr_t component=0;
 if(cannon||artillery){
  if(cannon&&((bool(*)(void*))(base+0xab7b80))(mount)){b.push(b.storage,0);return 1;}
  if(particle)component=(uintptr_t)((void*(*)(void*,void*,void*,bool,unsigned char,bool))(base+0x25994b0))(world,particle,transform,true,0,true);
  if(sound){
   const float x=transform[0],y=transform[1],z=transform[2],w=transform[3];
   float s=2*(z*x-w*y);if(s>1)s=1;if(s< -1)s=-1;
   const float deg=57.295779513f;
   float rotation[3]={asinf(s)*deg,atan2f(2*(w*z+x*y),1-2*(y*y+z*z))*deg,atan2f(-2*(w*x+y*z),1-2*(x*x+y*y))*deg};
   ((void(*)(void*,void*,void*,void*,float,float,float,void*,void*,void*))(base+0x11b90f0))(world,sound,transform+4,rotation,1,1,0,nullptr,nullptr,character);
  }
 }else{
  // Native hitscan factory supplies muzzle flash, shot sound and weapon tracer.
  ((void(*)(void*,void*,void*,void*,void*,void*,void*))(base+0xa07440))(actor,mount+0x918,transform+4,transform,tracer,particle,sound);
 }
 b.push(b.storage,1);b.push(b.storage,component);b.push(b.storage,barrel);
 for(int i=4;i<7;i++)b.pushNumber(b.storage,transform[i]);return 6;
}
// Native WarExplosionEffect particle/decal branch (vtable630) is normally called
// only for NM_Client by DAAE00. Detonation and damage remain separate operations.
extern "C" __declspec(dllexport) int weapon_explosion_fx(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto effect=(unsigned char*)b.integer(b.storage,1);auto system=(void*)b.integer(b.storage,1);
 float point[3]={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 float normal[3]={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!weaponFxSignatures(base)){b.push(b.storage,-10);return 1;}
 if(!context(world,pc,actor,character,base)||!effect||effect[0xf0]!=3||!system
  ||((void*(*)(void*))(base+0x23006a0))(effect)!=world){b.push(b.storage,-11);return 1;}
 auto vt=*(uintptr_t**)effect;
 if(vt[0x630/8]!=base+0xde0100||vt[0x610/8]!=base+0xdd6c90){b.push(b.storage,-12);return 1;}
 auto hit=effect+0x29c;memset(hit,0,136);hit[0]=1;
 for(int o:{96,104,112})*(int*)(hit+o)=-1;
 memcpy(hit+16,point,12);memcpy(hit+28,point,12);memcpy(hit+40,normal,12);memcpy(hit+52,normal,12);
 // Retrieve the real physical material/component for the effect's surface variants.
 alignas(16) unsigned char trace[256]{};memcpy(trace,&world,8);
 float start[3]={point[0],point[1],point[2]+25},end[3]={point[0],point[1],point[2]-100};
 memcpy(trace+8,start,12);memcpy(trace+20,end,12);trace[33]=1;trace[196]=1;
 void* ignore[2]={actor,character};struct Array{void* data;int num,max;} ignored{ignore,2,2};memcpy(trace+40,&ignored,16);
 if(b.call(system,L"LineTraceSingle",trace)&&trace[236]&&(trace[60]&1))memcpy(hit,trace+60,136);
 // The normal detonation path still runs its light, sound, BPDetonate and lifecycle.
 ((void(*)(void*,float))(base+0xde0100))(effect,0.0f);
 if(!b.call(effect,L"MulticastDetonate",nullptr)){b.push(b.storage,-13);return 1;}
 b.push(b.storage,1);b.push(b.storage,(int64_t)*(void**)(effect+0x338));return 2;
}


namespace {
struct VehicleCameraFix {unsigned char *world,*pc,*vehicle,*character;void** original;};
std::unordered_map<void*,VehicleCameraFix> vehicleCameras;
void* localCameraUpdate=nullptr;
void vehicleCameraTick(void* component,float dt,int kind,void* tick){
 auto it=vehicleCameras.find(component);if(it==vehicleCameras.end())return;
 auto s=it->second;
 ((void(*)(void*,float,int,void*))s.original[0x320/8])(component,dt,kind,tick);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(localCameraUpdate&&context(s.world,s.pc,s.vehicle,s.character,base)
  &&*(void**)(s.character+0xa00)==s.vehicle)
  ((void(*)(void*,float,bool))localCameraUpdate)(component,dt,(*(unsigned char*)((unsigned char*)component+0x1f4)&1)!=0);
}
}
// The stock rig's tick and arm update both require NM_Client. Enter the original
// arm-update body with its original prologue, scoped to the occupied offline rig.
extern "C" __declspec(dllexport) int vehicle_camera(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto vehicle=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto rig=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char tickCode[]={0x40,0x53,0x48,0x83,0xec,0x30,0x0f,0x29,0x74,0x24,0x20};
 const unsigned char updateCode[]={0x40,0x55,0x53,0x41,0x54,0x48,0x8d,0xac,0x24,0xb0,0xfe,0xff,0xff,0x48,0x81,0xec,0x50,0x02,0,0};
 if(!signatures(base)||memcmp((void*)(base+0xac53e0),tickCode,sizeof(tickCode))
  ||memcmp((void*)(base+0xac5f20),updateCode,sizeof(updateCode))){b.push(b.storage,-10);return 1;}
 if(!context(world,pc,vehicle,character,base)||*(void**)(character+0xa00)!=vehicle
  ||!rig||*(void**)(rig+0xa0)!=vehicle){b.push(b.storage,-11);return 1;}
 auto vt=*(void***)rig;
 if(vehicleCameras.count(rig)&&vt[0x320/8]==(void*)vehicleCameraTick){b.push(b.storage,1);return 1;}
 if(vt[0x320/8]!=(void*)(base+0xac53e0)){b.push(b.storage,-12);return 1;}
 if(!localCameraUpdate){
  auto source=(unsigned char*)(base+0xac5f20);
  auto code=(unsigned char*)VirtualAlloc(nullptr,128,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
  if(!code){b.push(b.storage,-13);return 1;}
  memcpy(code,source,0x1d);size_t n=0x1d;
  // Relocate the prologue's security-cookie load; all other copied instructions
  // use only registers/stack. Resume at the original body after client gates.
  uintptr_t cookie=(uintptr_t)(source+0x24)+*(int32_t*)(source+0x20);
  code[n++]=0x48;code[n++]=0xb8;memcpy(code+n,&cookie,8);n+=8;
  const unsigned char dereference[]={0x48,0x8b,0};memcpy(code+n,dereference,3);n+=3;
  memcpy(code+n,source+0x24,0x1b);n+=0x1b;
  code[n++]=0xff;code[n++]=0x25;memset(code+n,0,4);n+=4;
  uintptr_t body=base+0xac5f87;memcpy(code+n,&body,8);n+=8;
  DWORD old;VirtualProtect(code,128,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,n);
  localCameraUpdate=code;
 }
 auto copy=copyVirtuals(vt,0x800);if(!copy){b.push(b.storage,-13);return 1;}
 vehicleCameras[rig]={world,pc,vehicle,character,vt};copy[0x320/8]=(void*)vehicleCameraTick;
 DWORD old;VirtualProtect(copy,0x800,PAGE_READONLY,&old);InterlockedExchangePointer((PVOID volatile*)rig,copy);
 b.push(b.storage,1);return 1;
}

// Poll editor key bindings on the game thread, without UE4SS input-thread Lua.
extern "C" __declspec(dllexport) int explorer_key_down(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 int key=(int)b.integer(b.storage,1);DWORD process=0;
 auto window=GetForegroundWindow();if(window)GetWindowThreadProcessId(window,&process);
 bool down=key>=0&&key<=255&&process==GetCurrentProcessId()&&(GetAsyncKeyState(key)&0x8000)!=0;
 b.push(b.storage,down?1:0);return 1;
}

namespace {
void* explorerMainLua=nullptr;
UINT_PTR explorerTimer=0;
DWORD explorerTimerThread=0;
bool explorerPumping=false;
BOOL CALLBACK findExplorerWindow(HWND window,LPARAM value){
 DWORD pid=0;DWORD thread=GetWindowThreadProcessId(window,&pid);
 wchar_t name[128]{};GetClassNameW(window,name,128);
 if(pid==GetCurrentProcessId()&&wcscmp(name,L"UnrealWindow")==0){*(DWORD*)value=thread;return FALSE;}
 return TRUE;
}
void CALLBACK explorerTimerTick(HWND,UINT,UINT_PTR id,DWORD){
 if(id!=explorerTimer)return;
 if(explorerPumping||!explorerMainLua||GetCurrentThreadId()!=explorerTimerThread)return;
 KillTimer(nullptr,explorerTimer);explorerTimer=0;
 explorerPumping=true;
 bool success=true;
 try{
  LuaBridge b(explorerMainLua);
  auto call=(void(*)(void*,std::string_view,int,int))GetProcAddress(GetModuleHandleW(L"UE4SS.dll"),"?call_function@Lua@LuaMadeSimple@RC@@QEBAXV?$basic_string_view@DU?$char_traits@D@std@@@std@@HH@Z");
  if(b.ctor&&call)call(b.storage,"FoxholeGameThreadPump",0,0);
 }catch(...){success=false;OutputDebugStringW(L"Foxhole explorer game-thread scheduler stopped after an unexpected Lua bridge exception.");}
 explorerPumping=false;
 // Rearm only after work completes: a repeating WM_TIMER can otherwise keep
 // the engine message loop permanently busy when callbacks exceed 16ms.
 if(success)explorerTimer=SetTimer(nullptr,0,16,explorerTimerTick);
}
}
extern "C" __declspec(dllexport) int explorer_runtime_prepare(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 // Called once directly by main.lua; UE4SS roots this main Lua state itself.
 explorerMainLua=L;b.push(b.storage,1);return 1;
}
extern "C" __declspec(dllexport) int explorer_runtime_start(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 if(explorerTimer){b.push(b.storage,1);return 1;}
 DWORD windowThread=0;EnumWindows(findExplorerWindow,(LPARAM)&windowThread);
 if(!explorerMainLua||!windowThread||windowThread!=GetCurrentThreadId()){b.push(b.storage,-1);return 1;}
 explorerTimerThread=windowThread;
 // WM_TIMER executes on the owning game/window thread, even before any HUD.
 explorerTimer=SetTimer(nullptr,0,16,explorerTimerTick);
 b.push(b.storage,explorerTimer?1:-2);return 1;
}

// One-time migration of a running v18 test session; no restart/actor loss.
extern "C" __declspec(dllexport) int explorer_runtime_takeover(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 DWORD thread=0;EnumWindows(findExplorerWindow,(LPARAM)&thread);
 if(!thread||thread!=GetCurrentThreadId()){b.push(b.storage,-1);return 1;}
 auto old=GetModuleHandleW(L"foxhole-vehicle-v18.dll");
 auto start=old?(unsigned char*)GetProcAddress(old,"explorer_runtime_start"):nullptr;
 const unsigned char expected[]={0x48,0x83,0x3d};
 if(start){
  if(memcmp(start+0x3a,expected,3)||start[0x41]!=0){b.push(b.storage,-3);return 1;}
  auto timer=(UINT_PTR*)(start+0x42+*(int32_t*)(start+0x3d));
  if(*timer){KillTimer(nullptr,*timer);*timer=0;}
 }
 explorerMainLua=L;explorerTimerThread=thread;
 if(!explorerTimer)explorerTimer=SetTimer(nullptr,0,16,explorerTimerTick);
 b.push(b.storage,explorerTimer?1:-2);return 1;
}

// Exclude non-colliding facility helper/VFX components from cursor selection.
extern "C" __declspec(dllexport) int explorer_collision_bounds(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(void*)b.integer(b.storage,1);alignas(16) unsigned char params[64]{};
 params[0]=1;
 if(!actor||!b.call(actor,L"GetActorBounds",params))return 0;
 for(int i=0;i<6;i++)b.pushNumber(b.storage,*(float*)(params+4+i*4));
 return 6;
}

// Preserve each real collision hit's distance; actor AABBs are only a fallback.
extern "C" __declspec(dllexport) int explorer_cursor_hits(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;auto pc=(void*)b.integer(b.storage,1);
 auto fn=pc?b.find(pc,L"GetHitResultUnderCursor"):nullptr;ReflectedFields f;
 auto weak=(void*(*)(void*))GetProcAddress(GetModuleHandleW(L"UE4SS.dll"),"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");
 if(!fn||!weak)return 0;
 int result=f.at(fn,L"ReturnValue"),out=f.at(fn,L"HitResult");if(result<0||out<0||out+136>1024)return 0;
 for(int channel=0;channel<32;channel++){
  alignas(16) unsigned char hit[1024]{};
  if(!f.put(fn,hit,L"TraceChannel",(unsigned char)channel)||!f.put(fn,hit,L"bTraceComplex",true))return 0;
  b.process(pc,fn,hit);
  auto actor=hit[result]&&(hit[out]&1)?weak(hit+out+104):nullptr;
  float distance=*(float*)(hit+out+12);
  b.push(b.storage,(int64_t)actor);b.pushNumber(b.storage,actor&&std::isfinite(distance)&&distance>=0?distance:0);
 }
 return 64;
}

// Include a latched short press so polling does not miss F5 taps between updates.
extern "C" __declspec(dllexport) int explorer_key_state(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;int key=(int)b.integer(b.storage,1);DWORD pid=0;
 auto window=GetForegroundWindow();if(window)GetWindowThreadProcessId(window,&pid);
 int result=0;if(key>=0&&key<=255&&pid==GetCurrentProcessId()){
  SHORT state=GetAsyncKeyState(key);result=((state&0x8000)?2:0)|((state&1)?1:0);
 }
 b.push(b.storage,result);return 1;
}

// WarHUD's own map conversion: region under the cursor and region-local position.
// Run on the game thread, only while the standalone controller's map is open.
extern "C" __declspec(dllexport) int explorer_map_cursor(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);
 auto pc=(unsigned char*)b.integer(b.storage,1);
 auto hud=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char expected[]={0x40,0x56,0x57,0x41,0x54,0x41,0x56,0x41,0x57};
 if(!explorerBuildSupported(base)){b.push(b.storage,-10);return 1;}
 if(memcmp((void*)(base+0x97f010),expected,sizeof(expected))){b.push(b.storage,-11);return 1;}
 if(!world||!pc||!hud||*(void**)(world+0x38)||pc[0xf0]!=3
  ||*(int*)(pc+0xf90)!=0x15){b.push(b.storage,-12);return 1;}
 auto instance=*(void**)(world+0x170);
 auto map=instance?((unsigned char*(*)(void*))(base+0x1160e20))(instance):nullptr;
 unsigned char region=0;float point[2]{};
 if(map&&map[0x28]){
  if(!((bool(*)(void*,void*,void*))(base+0x97f010))(hud,&region,point)){
   b.push(b.storage,-20);return 1;
  }
  // These are the same bounds used by the native remote-map click handler.
  auto bounds=(float*)(base+0x457ca98);
  point[0]=bounds[0]+point[0]*(bounds[2]-bounds[0]);
  point[1]=bounds[1]+point[1]*(bounds[3]-bounds[1]);
 }else{
  region=((unsigned char(*)(void*))(base+0x11b5ef0))(world);
  ((void*(*)(void*,void*))(base+0x977940))(hud,point);
 }
 if(!std::isfinite(point[0])||!std::isfinite(point[1])){
  b.push(b.storage,0);return 1;
 }
 b.push(b.storage,region?region:-1);b.pushNumber(b.storage,point[0]);b.pushNumber(b.storage,point[1]);return 3;
}

extern "C" __declspec(dllexport) int explorer_map_open(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;auto pc=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 b.push(b.storage,explorerBuildSupported(base)&&pc&&pc[0xf0]==3&&*(int*)(pc+0xf90)==0x15?1:0);return 1;
}

// Native Toggle Crouch/Prone set these movement requests. Clear them and use
// the movement component's own uncrouch/from-prone transition on free-cam entry.
extern "C" __declspec(dllexport) int explorer_stand(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto pawn=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char uncrouch[]={0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x83,0xec,0x20};
 const unsigned char unprone[]={0x40,0x53,0x48,0x83,0xec,0x20,0x48,0x8b,0x99,0x48,0x01,0x00,0x00};
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0xac5ae0),uncrouch,sizeof(uncrouch))
  ||memcmp((void*)(base+0xac5b40),unprone,sizeof(unprone))){b.push(b.storage,-10);return 1;}
 if(!world||!pc||!pawn||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
  ||*(void**)(pc+0x248)!=pawn||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)
  ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 auto movement=*(unsigned char**)(pawn+0x288);
 if(!movement||*(void**)(movement+0x148)!=pawn){b.push(b.storage,-12);return 1;}
 movement[0x388]&=~0x10;movement[0x6d9]&=~0x06;
 if(movement[0x6d8]==1)((void(*)(void*,bool))(base+0xac5ae0))(movement,false);
 else if(movement[0x6d8]==2)((void(*)(void*))(base+0xac5b40))(movement);
 b.push(b.storage,movement[0x6d8]);return 1;
}

// F -> held-item interface ToggleMode. Hammer's true mode is Upgrade Mode,
// verified by the native HUD formatter; avoid toggling an already selected mode.
extern "C" __declspec(dllexport) int explorer_hammer_upgrade_mode(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto hammer=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char expectedCurrent[]={0x80,0xb9,0x60,0x09,0x00,0x00,0x00,0x74,0x10,0x80,0xb9,0x7c,0x09,0x00,0x00,0x00};
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0xa6bdf0),expectedCurrent,sizeof(expectedCurrent))){b.push(b.storage,-10);return 1;}
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!world||!pc||!pawn||!hammer||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
  ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)
  ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 auto item=hammer+0xb0;auto table=*(uintptr_t**)item;
 if(!table||table[0xb8/8]!=base+0xa6bdf0){b.push(b.storage,-12);return 1;}
 if(!hammer[0xa2c])((bool(*)(void*))(base+0xa6bdf0))(item);
 b.push(b.storage,hammer[0xa2c]?1:-13);return 1;
}

// Standalone client aim intent can clear while the server aim flag remains set.
// Reconcile only released on-foot aim; the native tick derives movement/animation.
extern "C" __declspec(dllexport) int explorer_release_aim(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char expected[]={0x48,0x89,0x5c,0x24,0x10,0x57,0x48,0x83,0xec,0x20,0x83,0xa1,0x48,0x17,0,0,0xfb};
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0xb1b600),expected,sizeof(expected))){b.push(b.storage,-10);return 1;}
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!world||!pc||!pawn||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
  ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)
  ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,0);return 1;}
 auto flags=*(unsigned*)(pawn+0x1748);
 if((GetAsyncKeyState(VK_RBUTTON)&0x8000)||(flags&0xa0)||!(flags&4)){b.push(b.storage,0);return 1;}
 float aim[2]={*(float*)(pawn+0x1624),*(float*)(pawn+0x1628)};
 ((void(*)(void*,bool,const float*))(base+0xb1b600))(pawn,false,aim);
 b.push(b.storage,1);return 1;
}

namespace {
HHOOK cameraWheelHook=nullptr;
int cameraWheelDelta=0;
int cameraOrbitX=0,cameraOrbitY=0;
int cameraLookX=0,cameraLookY=0;
bool cameraLooking=false;
POINT cameraLastMouse{};bool cameraDragging=false;
LRESULT CALLBACK captureCameraWheel(int code,WPARAM removed,LPARAM data){
 if(code>=0&&removed==PM_REMOVE){
  auto message=(MSG*)data;DWORD pid=0;
  GetWindowThreadProcessId(GetForegroundWindow(),&pid);
  if(message->message==WM_MOUSEWHEEL&&pid==GetCurrentProcessId())
   cameraWheelDelta+=(short)HIWORD(message->wParam);
  if(pid!=GetCurrentProcessId()){cameraDragging=false;cameraLooking=false;}
  else if(message->message==WM_MBUTTONDOWN){
   cameraLastMouse={(short)LOWORD(message->lParam),(short)HIWORD(message->lParam)};cameraDragging=true;
  }else if(message->message==WM_RBUTTONDOWN){
   cameraLastMouse={(short)LOWORD(message->lParam),(short)HIWORD(message->lParam)};cameraLooking=true;
  }else if(message->message==WM_MOUSEMOVE){
   POINT current={(short)LOWORD(message->lParam),(short)HIWORD(message->lParam)};
   bool drag=(GetAsyncKeyState(VK_MBUTTON)&0x8000)!=0,look=(GetAsyncKeyState(VK_RBUTTON)&0x8000)!=0;
   if(cameraDragging&&drag){cameraOrbitX+=current.x-cameraLastMouse.x;cameraOrbitY+=current.y-cameraLastMouse.y;}
   if(cameraLooking&&look){cameraLookX+=current.x-cameraLastMouse.x;cameraLookY+=current.y-cameraLastMouse.y;}
   cameraLooking=look;cameraLastMouse=current;cameraDragging=drag;
  }else if(message->message==WM_MBUTTONUP)cameraDragging=false;
  else if(message->message==WM_RBUTTONUP)cameraLooking=false;
  else if(message->message==WM_KILLFOCUS){cameraDragging=false;cameraLooking=false;cameraOrbitX=cameraOrbitY=cameraLookX=cameraLookY=cameraWheelDelta=0;}
 }
 return CallNextHookEx(cameraWheelHook,code,removed,data);
}
}
// Capture every wheel message without running Lua on an input thread.
extern "C" __declspec(dllexport) int explorer_camera_wheel(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 DWORD thread=0;EnumWindows(findExplorerWindow,(LPARAM)&thread);
 if(!thread||thread!=GetCurrentThreadId()){b.pushNumber(b.storage,0);return 1;}
 if(!cameraWheelHook)cameraWheelHook=SetWindowsHookExW(WH_GETMESSAGE,captureCameraWheel,nullptr,thread);
 int delta=cameraWheelDelta;cameraWheelDelta=0;
 b.pushNumber(b.storage,(double)delta/WHEEL_DELTA);return 1;
}
// Move Forward/Right read yaw from PlayerCharacter +1648's world transform.
extern "C" __declspec(dllexport) int explorer_camera_basis(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 struct Rotation{float pitch,yaw,roll;} rotation={(float)b.number(b.storage,1),(float)b.number(b.storage,1),0};
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char expected[]={0x48,0x8b,0xbb,0x48,0x16,0,0};
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0xb10875),expected,sizeof(expected))){b.push(b.storage,-10);return 1;}
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!world||!pc||!pawn||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)
 ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,0);return 1;}
 auto rig=*(void**)(pawn+0x1648);auto fn=rig?b.find(rig,L"K2_SetWorldRotation"):nullptr;
 if(!fn){b.push(b.storage,-12);return 1;}
 ReflectedFields fields;alignas(16) unsigned char params[1024]{};
 if(!fields.put(fn,params,L"NewRotation",rotation)||!fields.put(fn,params,L"bTeleport",true)){b.push(b.storage,-13);return 1;}
 b.process(rig,fn,params);b.push(b.storage,1);return 1;
}

// Drain drag deltas, including a complete press/move/release between Lua updates.
extern "C" __declspec(dllexport) int explorer_camera_input(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 DWORD thread=0;EnumWindows(findExplorerWindow,(LPARAM)&thread);
 if(!thread||thread!=GetCurrentThreadId()){b.pushNumber(b.storage,0);b.pushNumber(b.storage,0);b.pushNumber(b.storage,0);b.pushNumber(b.storage,0);b.pushNumber(b.storage,0);return 5;}
 if(!cameraWheelHook)cameraWheelHook=SetWindowsHookExW(WH_GETMESSAGE,captureCameraWheel,nullptr,thread);
 b.pushNumber(b.storage,(double)cameraWheelDelta/WHEEL_DELTA);
 b.pushNumber(b.storage,cameraOrbitX);b.pushNumber(b.storage,-cameraOrbitY);
 b.pushNumber(b.storage,cameraLookX);b.pushNumber(b.storage,-cameraLookY);
 cameraWheelDelta=0;cameraOrbitX=0;cameraOrbitY=0;cameraLookX=0;cameraLookY=0;return 5;
}

// Load the actual equipment magazine, then synchronize the displayed ammo count.
extern "C" __declspec(dllexport) int explorer_load_hand_weapon(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto component=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!pawn||!component||*(void**)(world+0x38)
 ||pc[0xf0]!=3||pawn[0xf0]!=3||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)
 ||*(void**)(component+0xa0)!=pawn||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 auto item=component+0xb0;auto table=*(uintptr_t**)item;
 uint64_t ammo=(uint64_t)b.integer(b.storage,1);
 bool hitscan=table&&table[0x1b0/8]==base+0xa61f10&&table[0x1b8/8]==base+0xa280f0
  &&(table[0x198/8]==base+0xa6da00||table[0x198/8]==base+0xa6d9c0);
 // The RPG's item overrides the projectile load with 0xa96920, which adds
 // AmmoPerReload (item+0x920) up to capacity instead of filling the magazine
 // like the base 0xa968c0; repeat it until full.
 bool projectile=table&&table[0x1b0/8]==base+0xa8ebe0&&table[0x1b8/8]==base+0xa8a070
  &&(table[0x198/8]==base+0xa968c0||table[0x198/8]==base+0xa96920);
 if(!hitscan&&!projectile){b.push(b.storage,-12);return 1;}
 int capacity=((int(*)(void*))table[0x1b8/8])(item);
 if(capacity<1||capacity>1000){b.push(b.storage,-13);return 1;}
 int amount=0;
 for(int pass=0;pass<capacity&&amount<capacity;pass++){
  if(projectile)((void(*)(void*,uint64_t))table[0x198/8])(item,ammo);
  else ((void(*)(void*))table[0x198/8])(item);
  int next=((int(*)(void*))table[0x1b0/8])(item);
  if(next<=amount&&pass)break;
  amount=next;
 }
 if(amount!=capacity){b.push(b.storage,-14);return 1;}
 b.call(component,L"ClientSyncAmmo",&amount);b.push(b.storage,amount);return 1;
}

extern "C" __declspec(dllexport) int explorer_equip_hand_weapon(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 int index=(int)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!pawn||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
 ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)||index<0||index>7
 ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 ((bool(*)(void*,signed char,bool))(base+0xafdb80))(pawn,(signed char)index,true);
 b.push(b.storage,1);return 1;
}

extern "C" __declspec(dllexport) int explorer_hand_weapon_status(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto pc=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!pawn||pawn[0xf0]!=3||*(void**)(pawn+0xa00)){b.push(b.storage,-1);return 1;}
 auto item=((unsigned char*(*)(void*,bool,bool))(base+0xb07580))(pawn,true,true);
 auto table=*(uintptr_t**)item;
 b.push(b.storage,(int64_t)item);b.push(b.storage,(int64_t)table[0x88/8]-base);
 int eligibility=table[0x88/8]==base+0xa5f3f0?((int(*)(void*))table[0x88/8])(item):-99;
 b.push(b.storage,eligibility);b.push(b.storage,*(unsigned*)(pawn+0x1748));
 b.push(b.storage,pawn[0x12e0]);b.push(b.storage,pawn[0x12e6]);
 b.push(b.storage,((bool(*)(void*))(base+0xb79a50))(pc));
 b.push(b.storage,((bool(*)(void*))(base+0xb7ab10))(pc));
 return 8;
}

extern "C" __declspec(dllexport) int explorer_fire_hand_weapon(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto component=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!pawn||!component||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
 ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)||*(void**)(component+0xa0)!=pawn
 ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 auto item=component+0xb0;auto table=*(uintptr_t**)item;
 bool hitscan=table&&table[0x10/8]==base+0xa6a860&&table[0x88/8]==base+0xa5f3f0;
 bool sniper=table&&table[0x10/8]==base+0xa6b0b0&&table[0x88/8]==base+0xa8d970;
 bool explosive=table&&table[0x10/8]==base+0xa69c10&&table[0x88/8]==base+0x9f5bd0;
 bool projectile=table&&table[0x10/8]==base+0xa949c0&&table[0x88/8]==base+0xa8d650;
 if(!hitscan&&!projectile&&!sniper&&!explosive){b.push(b.storage,-12);return 1;}
 if(((void*(*)(void*,bool,bool))(base+0xb07580))(pawn,true,true)!=item){b.push(b.storage,-13);return 1;}
 int eligibility=((int(*)(void*))table[0x88/8])(item);
 if(eligibility){b.push(b.storage,eligibility);return 1;}
 int before=explosive?0:((int(*)(void*))table[0x1b0/8])(item);
 ((void(*)(void*,void*))table[0x10/8])(item,pawn+0x9bc);
 int after=explosive?0:((int(*)(void*))table[0x1b0/8])(item);
 b.push(b.storage,0);b.push(b.storage,before);b.push(b.storage,after);return 3;
}

// Diagnostic only: exercise the same character aim handlers as physical input.
extern "C" __declspec(dllexport) int explorer_test_hand_aim(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 int pressed=(int)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!pawn||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
 ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 ((void(*)(void*))(base+(pressed?0xb11460:0xb114c0)))(pawn);b.push(b.storage,1);return 1;
}

extern "C" __declspec(dllexport) int explorer_hand_weapon_fx(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto component=(unsigned char*)b.integer(b.storage,1);auto mesh=(unsigned char*)b.integer(b.storage,1);
 uint64_t socket=(uint64_t)b.integer(b.storage,1);
 auto tracer=(void*)b.integer(b.storage,1);auto particle=(void*)b.integer(b.storage,1);auto sound=(void*)b.integer(b.storage,1);
 auto hitscanClass=(void*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!weaponFxSignatures(base)||!world||!pc||!pawn||!component||!mesh||*(void**)(world+0x38)
 ||pc[0xf0]!=3||pawn[0xf0]!=3||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)||*(void**)(component+0xa0)!=pawn
 ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 ReflectedFields f;auto fn=b.find(mesh,L"GetSocketTransform");alignas(16) unsigned char params[1024]{};
 int result=fn?f.at(fn,L"ReturnValue"):-1;
 int notify=f.at(*(void**)(component+0x10),L"SimulatedHitNotify");
 if(notify<0&&hitscanClass)notify=f.at(hitscanClass,L"SimulatedHitNotify");
 if(!fn){b.push(b.storage,-12);return 1;}
 if(result<0){b.push(b.storage,-14);return 1;}
 if(notify<0&&hitscanClass){b.push(b.storage,-15);return 1;}
 if(!f.put(fn,params,L"InSocketName",socket)||!f.put(fn,params,L"TransformSpace",(unsigned char)0)){b.push(b.storage,-16);return 1;}
 b.process(mesh,fn,params);auto transform=(float*)(params+result);
 for(int i=0;i<12;i++)if(!std::isfinite(transform[i])){b.push(b.storage,-13);return 1;}
 alignas(16) unsigned char fallback[64]{};
 memcpy(fallback+8,pawn+0x9bc,12);
 ((void(*)(void*,void*,void*,void*,void*,void*,void*))(base+0xa07440))(pawn,notify>=0?component+notify:fallback,transform+4,transform,tracer,particle,sound);
 b.push(b.storage,1);return 1;
}

extern "C" __declspec(dllexport) int explorer_prepare_hand_weapon(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto component=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!pawn||!component||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
 ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)||*(void**)(component+0xa0)!=pawn
 ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 int created=(int)b.integer(b.storage,1);
 const unsigned char registerCode[]={0x40,0x53,0x48,0x83,0xec,0x20,0x48,0x8b,0xd9};
 if(memcmp((void*)(base+0x2438670),registerCode,sizeof(registerCode))){b.push(b.storage,-13);return 1;}
 // RegisterComponent follows OnComponentCreated in AActor::AddComponent.
 if(created){
  auto table=*(uintptr_t**)component;
  ((void(*)(void*))table[0x390/8])(component);
  ((void(*)(void*))(base+0x2438670))(component);
 }
 ReflectedFields f;int offset=f.at(*(void**)(component+0x10),L"ActivityStateInfos");
 if(offset!=0xc0){b.push(b.storage,-12);return 1;}
 auto info=component+offset+3*24;auto montage=*(void**)info;
 float length=0;
 if(montage&&*(float*)(info+12)<=0&&b.call(montage,L"GetPlayLength",&length)&&length>0&&length<60)
  *(float*)(info+12)=length;
 b.pushNumber(b.storage,*(float*)(info+12));return 1;
}

// Complete only the local ammunition transaction after a projectile exists.
extern "C" __declspec(dllexport) int explorer_commit_hand_projectile(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);
 auto component=(unsigned char*)b.integer(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!pawn||!component||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
 ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)||*(void**)(component+0xa0)!=pawn
 ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-11);return 1;}
 auto table=*(uintptr_t**)(component+0xb0);
 if(!table||table[0x10/8]!=base+0xa949c0||table[0x1b0/8]!=base+0xa8ebe0){b.push(b.storage,-12);return 1;}
 auto entry=((unsigned char*(*)(void*,bool))(base+0xa5faa0))(component,false);
 if(!entry||!*(uint16_t*)(entry+0x1a)||*(int*)(component+0x930)<=0){b.push(b.storage,0);return 1;}
 --*(uint16_t*)(entry+0x1a);int amount=--*(int*)(component+0x930);
 b.call(component,L"ClientSyncAmmo",&amount);b.push(b.storage,1);return 1;
}

// Capsule clearance for the bounded offline zombie path planner. No actor scans.
extern "C" __declspec(dllexport) int zombie_segment(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto actor=(void*)b.integer(b.storage,1);auto target=(void*)b.integer(b.storage,1);
 auto system=(void*)b.integer(b.storage,1);
 struct Vector{float x,y,z;} start={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 Vector end={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||*(void**)(world+0x38)||!system||!actor
 ||((void*(*)(void*))(base+0x23006a0))(actor)!=world){b.push(b.storage,0);return 1;}
 auto fn=b.find(system,L"CapsuleTraceSingleForObjects");ReflectedFields f;alignas(16) unsigned char params[1024]{};
 unsigned char types[2]={0,1};void* ignored[2]={actor,target};
 struct Array{void* data;int num,max;} objects{types,2,2},ignore{ignored,2,2};
 int result=fn?f.at(fn,L"ReturnValue"):-1;
 if(result<0||!f.put(fn,params,L"WorldContextObject",world)||!f.put(fn,params,L"Start",start)
 ||!f.put(fn,params,L"End",end)||!f.put(fn,params,L"Radius",33.f)||!f.put(fn,params,L"HalfHeight",78.f)
 ||!f.put(fn,params,L"ObjectTypes",objects)||!f.put(fn,params,L"ActorsToIgnore",ignore)
 ||!f.put(fn,params,L"bTraceComplex",true)||!f.put(fn,params,L"bIgnoreSelf",true)){b.push(b.storage,-1);return 1;}
 b.process(system,fn,params);b.push(b.storage,params[result]?0:1);return 1;
}

// AI characters have no connected player session; keep their offline expiry in the future.
extern "C" __declspec(dllexport) int zombie_lifetime(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto actor=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||*(void**)(world+0x38)||!actor
 ||((void*(*)(void*))(base+0x23006a0))(actor)!=world){b.push(b.storage,0);return 1;}
 ReflectedFields f;int offset=f.at(*(void**)(actor+0x10),L"OfflineExpiryTime");
 if(offset<0){b.push(b.storage,0);return 1;}
 int64_t old=0,future=3155378975999999999LL;memcpy(&old,actor+offset,8);memcpy(actor+offset,&future,8);
 b.push(b.storage,1);b.push(b.storage,old);return 2;
}

// Invert the same map transforms used by WarHUD's map cursor, including pan/zoom.
extern "C" __declspec(dllexport) int zombie_map_project(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);auto hud=(unsigned char*)b.integer(b.storage,1);
 float x=(float)b.number(b.storage,1),y=(float)b.number(b.storage,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||!pc||!hud||*(void**)(world+0x38)||pc[0xf0]!=3||*(int*)(pc+0xf90)!=0x15){b.push(b.storage,0);return 1;}
 auto bounds=(float*)(base+0x457ca98);float nx=(x-bounds[0])/(bounds[2]-bounds[0]),ny=(y-bounds[1])/(bounds[3]-bounds[1]);
 auto instance=*(void**)(world+0x170);auto map=instance?((unsigned char*(*)(void*))(base+0x1160e20))(instance):nullptr;
 auto view=*(float**)(hud+0x378);if(!view){b.push(b.storage,0);return 1;}
 float sx=0,sy=0;
 if(map&&map[0x28]){
  auto data=((void*(*)(void*))(base+0x11b0190))(world);auto region=((unsigned char(*)(void*))(base+0x11b5ef0))(world);
  static void* cached=nullptr;static int cachedRegion=-1;static uint64_t grid=0;static bool found=false;
  if(data!=cached||region!=cachedRegion){cached=data;cachedRegion=region;found=false;
   if(data)for(int a=-12;a<=12&&!found;a++)for(int c=-12;c<=12;c++){
    uint64_t candidate=(uint32_t)a|((uint64_t)(uint32_t)c<<32);void* unused=nullptr;
    auto info=((unsigned char*(*)(void*,void*,void*))(base+0x9088c0))(data,&candidate,&unused);
    if(info&&info[0x18]==region){grid=candidate;found=true;break;}
   }
  }
  if(!found){b.push(b.storage,0);return 1;}
  alignas(16) float rect[8]{};uint64_t top=0;memcpy(&top,view,8);uint64_t origin=0;memcpy(&origin,map+0x2c,8);
  ((void*(*)(void*,void*,uint64_t,uint64_t,uint64_t))(base+0x9775b0))(hud,rect,grid,origin,top);
  sx=rect[2]+(nx-.5f)*(view[2]-view[0]);sy=rect[3]+(ny-.5f)*(view[3]-view[1]);
 }else{
  auto vp=*(unsigned char**)(hud+0x348);auto size=vp?*(int**)(vp+0xe8):nullptr;
  float zoom=view[11];if(!size||zoom<=0){b.push(b.storage,0);return 1;}
  sx=nx*size[0]*zoom-size[0]*zoom*.5f+*(float*)(hud+0xce70)*.5f+*(float*)(hud+0xce60);
  sy=ny*size[1]*zoom-size[1]*zoom*.5f+*(float*)(hud+0xce74)*.5f+*(float*)(hud+0xce64);
 }
 if(!std::isfinite(sx)||!std::isfinite(sy)){b.push(b.storage,0);return 1;}
 b.push(b.storage,1);b.pushNumber(b.storage,sx);b.pushNumber(b.storage,sy);return 3;
}

// Probe the character's foot clearance against actual water volumes, not terrain elevation.
extern "C" __declspec(dllexport) int zombie_dry_ground(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto system=(void*)b.integer(b.storage,1);auto waterClass=(void*)b.integer(b.storage,1);
 struct Vector{float x,y,z;} point={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||*(void**)(world+0x38)||!system||!waterClass){b.push(b.storage,-1);return 1;}
 auto fn=b.find(system,L"SphereOverlapActors");ReflectedFields f;alignas(16) unsigned char params[1024]{};
 unsigned char types[]={0,1,2,3,4,5};struct Array{void* data;int num,max;} objects{types,6,6},ignore{nullptr,0,0};
 int out=fn?f.at(fn,L"OutActors"):-1;if(out<0||out+16>1024
 ||!f.put(fn,params,L"WorldContextObject",world)||!f.put(fn,params,L"SpherePos",point)
 ||!f.put(fn,params,L"SphereRadius",40.f)||!f.put(fn,params,L"ObjectTypes",objects)
 ||!f.put(fn,params,L"ActorClassFilter",waterClass)||!f.put(fn,params,L"ActorsToIgnore",ignore)){b.push(b.storage,-1);return 1;}
 b.process(system,fn,params);auto result=(Array*)(params+out);int count=result->num;
 if(result->data)((void(*)(void*))(base+0x12feed0))(result->data);
 b.push(b.storage,count==0?1:0);return 1;
}

extern "C" __declspec(dllexport) int explorer_hand_ammo(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);auto pc=(unsigned char*)b.integer(b.storage,1);auto component=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto pawn=pc?*(unsigned char**)(pc+0x248):nullptr;
 if(!explorerBuildSupported(base)||!world||!pc||!pawn||!component||*(void**)(world+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3
 ||*(void**)(pawn+0x258)!=pc||*(void**)(pawn+0xa00)||*(void**)(component+0xa0)!=pawn
 ||((void*(*)(void*))(base+0x23006a0))(pawn)!=world){b.push(b.storage,-1);return 1;}
 auto item=component+0xb0;auto table=*(uintptr_t**)item;
 if(!table||!((table[0x10/8]==base+0xa6a860&&table[0x88/8]==base+0xa5f3f0)
 ||(table[0x10/8]==base+0xa6b0b0&&table[0x88/8]==base+0xa8d970)
 ||(table[0x10/8]==base+0xa949c0&&table[0x88/8]==base+0xa8d650))){b.push(b.storage,-1);return 1;}
 b.push(b.storage,((int(*)(void*))table[0x1b0/8])(item));return 1;
}



extern "C" __declspec(dllexport) int explorer_ui_text_font(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto label=(unsigned char*)b.integer(b.storage,1);auto font=(void*)b.integer(b.storage,1);auto info=(void*)b.integer(b.storage,1);int size=(int)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);if(!explorerBuildSupported(base)||!label||!font||!info||size<8||size>72){b.push(b.storage,-1);return 1;}
 ReflectedFields f;auto cls=*(void**)(label+0x10);uint64_t name=0;f.name(&name,L"Font",0,nullptr);auto property=f.property(cls,name);
 int source=f.at(cls,L"Font"),object=f.at(info,L"FontObject"),pointSize=f.at(info,L"Size");
 auto fn=b.find(label,L"SetFont");int dest=fn?f.at(fn,L"InFontInfo"):-1;int bytes=property?*(int*)((unsigned char*)property+0x34):0;
 if(source<0||dest<0||object<0||pointSize<0||bytes<16||bytes>256||object+8>bytes||pointSize+4>bytes){b.push(b.storage,-2);return 1;}
 alignas(16) unsigned char p[1024]{};memcpy(p+dest,label+source,bytes);memcpy(p+dest+object,&font,8);memcpy(p+dest+pointSize,&size,4);
 b.process(label,fn,p);b.push(b.storage,1);return 1;
}

extern "C" __declspec(dllexport) int explorer_ui_text_color(void* L){
 LuaBridge b(L);if(!b.ctor)return 0;
 auto label=(unsigned char*)b.integer(b.storage,1);auto colorInfo=(void*)b.integer(b.storage,1);
 float rgba[4]={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 auto base=(uintptr_t)GetModuleHandleW(nullptr);if(!explorerBuildSupported(base)||!label||!colorInfo){b.push(b.storage,-1);return 1;}
 for(auto v:rgba)if(!std::isfinite(v)||v<0||v>1){b.push(b.storage,-1);return 1;}
 ReflectedFields f;auto cls=*(void**)(label+0x10);uint64_t name=0;f.name(&name,L"ColorAndOpacity",0,nullptr);auto property=f.property(cls,name);
 int source=f.at(cls,L"ColorAndOpacity"),color=f.at(colorInfo,L"SpecifiedColor"),rule=f.at(colorInfo,L"ColorUseRule");
 auto fn=b.find(label,L"SetColorAndOpacity");int dest=fn?f.at(fn,L"InColorAndOpacity"):-1;int bytes=property?*(int*)((unsigned char*)property+0x34):0;
 if(source<0||dest<0||color<0||rule<0||bytes<16||bytes>256||color+16>bytes||rule>=bytes){b.push(b.storage,-2);return 1;}
 alignas(16) unsigned char p[1024]{};memcpy(p+dest,label+source,bytes);memcpy(p+dest+color,rgba,16);p[dest+rule]=0;
 b.process(label,fn,p);b.push(b.storage,1);return 1;
}
