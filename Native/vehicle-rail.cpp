#include "inventory-lua.h"
#include "explorer-build.h"
#include <cmath>
#include <algorithm>
#include <unordered_map>
struct V{float x,y,z;};
struct Point{void* track;float alpha;unsigned char forward;unsigned char pad[3];};
struct State{float quat[4];void* front;void* rear;V location;float momentum,impulses,forces,speed,fa,ra;unsigned char ff,rf,collision,blocked;};
static_assert(sizeof(State)==0x48);
static uintptr_t base(){return (uintptr_t)GetModuleHandleW(nullptr);}
static float sample(void* t,float a,V& v){return ((float(*)(void*,float,V*))(base()+0xc66110))(t,a,&v);}
static bool supported(){auto b=base();const unsigned char sig[]={0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x83,0xec,0x40};return explorerBuildSupported(b)&&!memcmp((void*)(b+0xc66110),sig,sizeof(sig));}
static double distance(const V&a,const V&b){return (a.x-b.x)*(a.x-b.x)+(a.y-b.y)*(a.y-b.y)+(a.z-b.z)*(a.z-b.z);}
static bool snap(void* track,void* cdo,V target,float yaw,State& out,double& dist){
 auto spline=*(void**)((char*)track+0x8e0);if(!spline)return false;
 float length=((float(*)(void*))(base()+0xde42b0))(spline);if(!std::isfinite(length)||length<10||length>1e7)return false;
 float best=0;double score=1e30;V p;
 for(int i=0;i<=64;i++){float a=i/64.f;sample(track,a,p);double d=distance(p,target);if(d<score){score=d;best=a;}}
 float lo=std::max(0.f,best-1/64.f),hi=std::min(1.f,best+1/64.f);
 for(int i=0;i<14;i++){float a=lo+(hi-lo)/3,b=hi-(hi-lo)/3;V pa,pb;sample(track,a,pa);sample(track,b,pb);if(distance(pa,target)<distance(pb,target))hi=b;else lo=a;}
 best=(lo+hi)*.5f;sample(track,best,p);dist=distance(p,target);if(dist>700*700)return false;
 V a,b;sample(track,std::max(0.f,best-.001f),a);sample(track,std::min(1.f,best+.001f),b);
 float angle=yaw*.01745329252f;bool forward=(b.x-a.x)*cosf(angle)+(b.y-a.y)*sinf(angle)>=0;
 Point center{track,best,(unsigned char)forward,{}},front{},rear{};
 float wheelbase=*(float*)((char*)cdo+0x12fc); // checked by reflected offset in export below
 if(!std::isfinite(wheelbase)||wheelbase<10||wheelbase>10000)return false;
 auto walk=(bool(*)(Point*,bool,float,Point*,void*))(base()+0xc60b60);
 bool blockedFront=walk(&center,true,(forward?1:-1)*wheelbase*.5f,&front,nullptr);
 bool blockedRear=walk(&center,false,(forward?-1:1)*wheelbase*.5f,&rear,nullptr);
 if(blockedFront||blockedRear||!front.track||!rear.track)return false;
 out={};out.front=front.track;out.rear=rear.track;out.fa=front.alpha;out.ra=rear.alpha;out.ff=front.forward;out.rf=rear.forward;
 return ((bool(*)(State*,void*))(base()+0xae4e70))(&out,cdo);
}
extern "C" __declspec(dllexport) int rail_preview(void* L){
 ILua b(L);if(!b.ctor)return 0;auto track=(char*)b.integer(b.data,1);auto cdo=(char*)b.integer(b.data,1);
 V target{(float)b.integer(b.data,1),(float)b.integer(b.data,1),(float)b.integer(b.data,1)};float yaw=(float)b.integer(b.data,1)/1000.f;
 if(!supported()||!track||!cdo||b.at(track,L"SplineConnector")!=0x8e0||b.at(cdo,L"WheelBase")!=0x12fc){b.push(b.data,-1);return 1;}
 State s{};double d;if(!snap(track,cdo,target,yaw,s,d)){b.push(b.data,0);return 1;}
 float qx=s.quat[0],qy=s.quat[1],qz=s.quat[2],qw=s.quat[3];float heading=atan2f(2*(qw*qz+qx*qy),1-2*(qy*qy+qz*qz))*57.295779513f;
 b.push(b.data,1);b.push(b.data,(int64_t)d);b.push(b.data,(int64_t)s.front);b.push(b.data,(int64_t)s.rear);
 b.push(b.data,llround(s.fa*1e6));b.push(b.data,llround(s.ra*1e6));b.push(b.data,s.ff);b.push(b.data,s.rf);
 b.push(b.data,llround(s.location.x));b.push(b.data,llround(s.location.y));b.push(b.data,llround(s.location.z));b.push(b.data,llround(heading*1000));return 12;
}
struct Motion{char* world;char* pc;char* actor;};
static std::unordered_map<void*,Motion> motions;
static void railTick(void* component,float dt,int iterations){
 auto found=motions.find(component);if(found==motions.end())return;auto& m=found->second;
 auto accel=(float*)((char*)component+0x230);accel[0]=accel[1]=accel[2]=0;
 if(!*(void**)(m.world+0x38)&&m.actor[0xf0]==3&&*(void**)(m.pc+0x248)==m.actor&&*(void**)(m.actor+0x258)==m.pc){
  DWORD foreground=0;GetWindowThreadProcessId(GetForegroundWindow(),&foreground);
  if(foreground==GetCurrentProcessId())accel[0]=((GetAsyncKeyState('W')&0x8000)?1.f:0.f)-((GetAsyncKeyState('S')&0x8000)?1.f:0.f);
 }
 ((void(*)(void*,float,int))(base()+0xad1b80))(component,dt,iterations);
}
extern "C" __declspec(dllexport) int rail_bind(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(char*)b.integer(b.data,1);auto pc=(char*)b.integer(b.data,1);auto actor=(char*)b.integer(b.data,1);
 State s{};s.front=(void*)b.integer(b.data,1);s.rear=(void*)b.integer(b.data,1);s.fa=b.integer(b.data,1)/1e6f;s.ra=b.integer(b.data,1)/1e6f;s.ff=(unsigned char)b.integer(b.data,1);s.rf=(unsigned char)b.integer(b.data,1);bool adapter=b.integer(b.data,1)==1;
 if(!supported()||!world||!pc||!actor||*(void**)(world+0x38)||actor[0xf0]!=3||!s.front||!s.rear){b.push(b.data,-1);return 1;}
 auto m=(char*)((void*(*)(void*))(base()+0xd42f30))(actor);
 if(!m||b.at(m,L"PhysicsState")!=0xe60){b.push(b.data,-2);return 1;}
 if(!((bool(*)(State*,void*))(base()+0xae4e70))(&s,actor)){b.push(b.data,-3);return 1;}
 ((void(*)(void*,void*,void*,State*,void*))(base()+0xae3d60))(actor,nullptr,nullptr,&s,nullptr);
 memcpy(m+0xe60,&s,sizeof(s));
 if(adapter&&!motions.count(m)){
  auto vt=*(uintptr_t**)m;
  if(vt[0x830/8]!=base()+0xad1b80){b.push(b.data,-4);return 1;}
  auto copy=(uintptr_t*)VirtualAlloc(nullptr,0xc00,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
  if(!copy){b.push(b.data,-5);return 1;}memcpy(copy,vt,0xc00);
  copy[0x710/8]=base()+0xad3ed0;copy[0x830/8]=(uintptr_t)railTick;
  motions[m]={world,pc,actor};DWORD old;VirtualProtect(copy,0xc00,PAGE_READONLY,&old);InterlockedExchangePointer((PVOID volatile*)m,copy);
 }
 b.push(b.data,1);b.push(b.data,llround(s.location.x));b.push(b.data,llround(s.location.y));b.push(b.data,llround(s.location.z));return 4;
}

extern "C" __declspec(dllexport) int rail_offsets(void* L){ILua b(L);if(!b.ctor)return 0;auto t=(void*)b.integer(b.data,1);auto c=(void*)b.integer(b.data,1);b.push(b.data,b.at(t,L"SplineConnector"));b.push(b.data,b.at(c,L"WheelBase"));return 2;}
