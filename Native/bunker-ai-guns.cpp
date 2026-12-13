#ifndef NOMINMAX
#define NOMINMAX
#endif
#include "explorer-build.h"
#include "inventory-lua.h"
#include "bunker-ai-geometry.h"
#include <cstring>
#include <cmath>
#include <algorithm>
struct GunLua:ILua{
 void*(*find)(void*,const wchar_t*);void(*process)(void*,void*,void*);void*(*weak)(void*);void(*assign)(void*,void*);double(*number)(void*,int);void(*pushNumber)(void*,double);
 GunLua(void*L):ILua(L){
 find=(decltype(find))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");process=(decltype(process))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");weak=(decltype(weak))GetProcAddress(ue,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");assign=(decltype(assign))GetProcAddress(ue,"??4FWeakObjectPtr@Unreal@RC@@QEAAXPEAVUObject@12@@Z");number=(decltype(number))GetProcAddress(ue,"?get_number@Lua@LuaMadeSimple@RC@@QEBANH@Z");pushNumber=(decltype(pushNumber))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");}
 bool ready(){return ctor&&find&&process&&weak&&assign&&number&&pushNumber;}
 bool call(void*o,const wchar_t*n,void*p){auto f=find(o,n);if(!f)return false;process(o,f,p);return true;}
 template<class T>bool put(void*f,unsigned char*p,const wchar_t*n,T value){int o=at(f,n);if(o<0||o+sizeof(T)>1024)return false;memcpy(p+o,&value,sizeof(T));return true;}
};
static bool supported(){auto b=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(b+((IMAGE_DOS_HEADER*)b)->e_lfanew);return explorerBuildId()!=ExplorerBuildUnknown;}
static bool trace(GunLua&b,void*system,void*world,void*owner,float*from,float*to,unsigned char*out){
 memset(out,0,256);memcpy(out,&world,8);memcpy(out+8,from,12);memcpy(out+20,to,12);out[33]=1;out[196]=1;
 void*ignored[]={owner};struct Array{void*data;int num,max;}skip{ignored,1,1};memcpy(out+40,&skip,16);
 return b.call(system,L"LineTraceSingle",out)&&out[236]&&(out[60]&1);
}
extern "C" __declspec(dllexport)int gun_fire(void*L){
 GunLua b(L);if(!b.ready())return 0;
 auto c=(unsigned char*)b.integer(b.data,1);auto target=(unsigned char*)b.integer(b.data,1);auto world=(unsigned char*)b.integer(b.data,1);auto owner=(void*)b.integer(b.data,1);auto system=(void*)b.integer(b.data,1);auto math=(void*)b.integer(b.data,1);
 if(!supported()||!c||!target||!world||*(void**)(world+0x38)){b.push(b.data,-1);return 1;}
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 float period=((float(*)(void*))(base+0x9af320))(c);int periodMs=(int)std::clamp(period*1000.f,100.f,60000.f);
 if(!((bool(*)(void*,void*))(base+0x9b6270))(c,nullptr)){b.push(b.data,0);b.push(b.data,periodMs);return 2;}
 alignas(16)float aim[4]{},origin[4]{};((void*(*)(void*,void*))(base+0x9f99d0))(aim,target);((void*(*)(void*,void*))(base+0x9af230))(c,origin);
 if(!((bool(*)(void*,void*))(base+0x9b6020))(c,aim)){b.push(b.data,0);b.push(b.data,periodMs);return 2;}
 auto vt=*(uintptr_t**)c;auto attrs=((void*(*)(void*))vt[0x538/8])(c);float angle=((float(*)(void*,void*))(base+0x9aeaa0))(c,attrs);
 float direction[3]={aim[0]-origin[0],aim[1]-origin[1],aim[2]-origin[2]};float length=std::sqrt(direction[0]*direction[0]+direction[1]*direction[1]+direction[2]*direction[2]);if(length<=0){b.push(b.data,0);return 1;}for(float&v:direction)v/=length;
 auto random=b.find(math,L"RandomUnitVectorInConeInDegrees");alignas(16)unsigned char randomParams[1024]{};
 if(!random||!b.put(random,randomParams,L"ConeHalfAngleInDegrees",angle)){b.push(b.data,-2);return 1;}
 int dir=b.at(random,L"ConeDir"),result=b.at(random,L"ReturnValue");if(dir<0||result<0){b.push(b.data,-2);return 1;}memcpy(randomParams+dir,direction,12);b.process(math,random,randomParams);memcpy(direction,randomParams+result,12);
 float end[3];for(int k=0;k<3;++k)end[k]=origin[k]+direction[k]*length;
 alignas(16)unsigned char cast[256]{},hit[136]{};bool blocked=trace(b,system,world,owner,origin,end,cast);
 if(blocked)memcpy(hit,cast+60,136);else{
  hit[0]=1;for(int offset:{96,104,112})*(int*)(hit+offset)=-1;
  memcpy(hit+16,end,12);memcpy(hit+28,end,12);float up[3]={0,0,1};memcpy(hit+40,up,12);memcpy(hit+52,up,12);memcpy(hit+64,origin,12);memcpy(hit+76,end,12);
 }
 bool confirmed=blocked&&b.weak(hit+104)==target;
 if(!confirmed){int off=b.at(target,L"CapsuleComponent");if(off<0)off=b.at(target,L"RootComponent");auto cap=off>=0?*(void**)(target+off):nullptr;
  float center[3]{},r=0,h=0;
  if(cap&&b.call(cap,L"K2_GetComponentLocation",center)&&b.call(cap,L"GetScaledCapsuleRadius",&r)&&b.call(cap,L"GetScaledCapsuleHalfHeight",&h)){
   double t=bunkerCapsuleHit(origin,end,center,r,h);float obstacle=1;if(blocked)memcpy(&obstacle,hit+4,4);
   confirmed=t>=0&&t<=obstacle+1e-5;if(confirmed){for(int k=0;k<3;++k)end[k]=origin[k]+float(t)*(end[k]-origin[k]);memcpy(hit+16,end,12);memcpy(hit+28,end,12);b.assign(hit+104,target);}
  }
 }
 auto fx=b.find(c,L"MulticastPlayFiringFX");alignas(16)unsigned char params[1024]{};int offset=fx?b.at(fx,L"HitResult"):-1;
 if(offset<0){b.push(b.data,-3);return 1;}memcpy(params+offset,hit,136);b.process(c,fx,params);
 int delay=b.at(c,L"DamageDelay");float seconds=delay>=0?*(float*)(c+delay):0;
 b.push(b.data,confirmed?2:1);b.push(b.data,periodMs);for(int k=0;k<3;++k){float p;memcpy(&p,hit+28+k*4,4);b.pushNumber(b.data,p);}b.push(b.data,(int64_t)std::clamp(seconds*1000.f,0.f,60000.f));return 6;
}
extern "C" __declspec(dllexport)int damage_hit(void*L){
 GunLua b(L);if(!b.ready())return 0;
 auto c=(unsigned char*)b.integer(b.data,1);auto target=(void*)b.integer(b.data,1);auto world=(unsigned char*)b.integer(b.data,1);auto owner=(void*)b.integer(b.data,1);auto gameplay=(void*)b.integer(b.data,1);auto schema=(void*)b.integer(b.data,1);
 float point[3];for(auto&x:point)x=(float)b.number(b.data,1);
 if(!supported()||!c||!target||!world||*(void**)(world+0x38)){b.push(b.data,-1);return 1;}
 auto name=(void(*)(void*,const wchar_t*,int,void*))GetProcAddress(b.ue,"??0FName@Unreal@RC@@QEAA@PEB_WW4EFindName@12@PEAX@Z");auto prop=(void*(*)(void*,uint64_t))GetProcAddress(b.ue,"?FindProperty@UStruct@Unreal@RC@@QEAAPEAVFProperty@23@UFName@23@@Z");
 if(!name||!prop){b.push(b.data,-2);return 1;}
 auto field=[&](const wchar_t*text){uint64_t n=0;name(&n,text,0,nullptr);auto p=prop(schema,n);return p?b.offset(p):-1;};
 auto attrs=((unsigned char*(*)(void*))(*(uintptr_t**)c)[0x538/8])(c);int amount=field(L"WeaponDamage"),type=field(L"DamageType");
 if(amount<0||type<0){b.push(b.data,-2);return 1;}float damage=*(float*)(attrs+amount);auto damageType=*(void**)(attrs+type);
 if(!(damage>0&&std::isfinite(damage))){b.push(b.data,0);return 1;}
 auto fn=b.find(gameplay,L"ApplyPointDamage");alignas(16)unsigned char params[1024]{},hit[136]{};hit[0]=1;
 for(int o:{96,104,112})*(int*)(hit+o)=-1;b.assign(hit+104,target);memcpy(hit+16,point,12);memcpy(hit+28,point,12);
 float origin[3]{};((void*(*)(void*,void*))((uintptr_t)GetModuleHandleW(nullptr)+0x9af230))(c,origin);float direction[3];float length=0;for(int k=0;k<3;++k){direction[k]=point[k]-origin[k];length+=direction[k]*direction[k];}length=std::sqrt(length);if(length>0)for(float&x:direction)x/=length;
 bool ok=fn&&b.put(fn,params,L"DamagedActor",target)&&b.put(fn,params,L"BaseDamage",damage)&&b.put(fn,params,L"DamageCauser",owner)&&b.put(fn,params,L"DamageTypeClass",damageType);
 int hi=fn?b.at(fn,L"HitInfo"):-1,di=fn?b.at(fn,L"HitFromDirection"):-1;
 if(ok&&hi>=0&&di>=0){memcpy(params+hi,hit,136);memcpy(params+di,direction,12);b.process(gameplay,fn,params);b.push(b.data,1);}else b.push(b.data,-3);return 1;
}
