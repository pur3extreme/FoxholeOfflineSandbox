#include "inventory-lua.h"
#include "explorer-build.h"
#include <cmath>
#include <algorithm>
struct Point{void* track;float alpha;unsigned char forward;unsigned char pad[3];};
struct V{float x,y,z;};
struct State{float quat[4];void* front;void* rear;V location;float momentum,impulses,forces,speed,fa,ra;unsigned char ff,rf,collision,blocked;};
static_assert(sizeof(State)==0x48);
extern "C" __declspec(dllexport) int rail_capture(void* L){
 ILua b(L);if(!b.ctor)return 0;auto actor=(char*)b.integer(b.data,1);auto game=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(game)||!actor){b.push(b.data,0);return 1;}
 auto m=(char*)((void*(*)(void*))(game+0xd58290))(actor);
 if(!m||b.at(m,L"PhysicsState")!=0xe60){b.push(b.data,0);return 1;}
 auto& s=*(State*)(m+0xe60);
 if(!s.front||!s.rear){b.push(b.data,0);return 1;}
 b.push(b.data,1);b.push(b.data,(int64_t)s.front);b.push(b.data,(int64_t)s.rear);
 b.push(b.data,(int64_t)(s.fa*1000000.f));b.push(b.data,(int64_t)(s.ra*1000000.f));b.push(b.data,s.ff);b.push(b.data,s.rf);return 7;
}

static uintptr_t base(){return (uintptr_t)GetModuleHandleW(nullptr);}
static float sample(void* t,float a,V& v){return ((float(*)(void*,float,V*))(base()+0xc72ea0))(t,a,&v);}
static bool supported(){auto b=base();const unsigned char sig[]={0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x83,0xec,0x40};return explorerBuildSupported(b)&&!memcmp((void*)(b+0xc72ea0),sig,sizeof(sig));}
static double distance(const V&a,const V&b){return (a.x-b.x)*(a.x-b.x)+(a.y-b.y)*(a.y-b.y)+(a.z-b.z)*(a.z-b.z);}
static bool restoreSnap(void* track,void* cdo,V target,float yaw,State& out,double& dist){
 auto spline=*(void**)((char*)track+0x8e0);if(!spline)return false;
 float length=((float(*)(void*))(base()+0xdfa470))(spline);if(!std::isfinite(length)||length<10||length>1e7)return false;
 float wheelbase=*(float*)((char*)cdo+0x1314);if(!std::isfinite(wheelbase)||wheelbase<10||wheelbase>10000)return false;
 auto walk=(bool(*)(Point*,bool,float,Point*,void*))(base()+0xc6c690);
 auto solve=[&](float alpha,State& state)->double {
  V a,b;sample(track,std::max(0.f,alpha-.001f),a);sample(track,std::min(1.f,alpha+.001f),b);
  float angle=yaw*.01745329252f;bool forward=(b.x-a.x)*cosf(angle)+(b.y-a.y)*sinf(angle)>=0;
  Point center{track,alpha,(unsigned char)forward,{}},front{},rear{};
  bool bf=walk(&center,true,(forward?1:-1)*wheelbase*.5f,&front,nullptr);
  bool br=walk(&center,false,(forward?-1:1)*wheelbase*.5f,&rear,nullptr);
  if(bf||br||!front.track||!rear.track)return 1e30;
  state={};state.front=front.track;state.rear=rear.track;state.fa=front.alpha;state.ra=rear.alpha;state.ff=front.forward;state.rf=rear.forward;
  if(!((bool(*)(State*,void*))(base()+0xaf41f0))(&state,cdo))return 1e30;
  return distance(state.location,target);
 };
 float best=0;dist=1e30;
 auto consider=[&](float alpha){State s{};double score=solve(alpha,s);if(score<dist){dist=score;best=alpha;out=s;}return score;};
 for(int i=0;i<=64;++i)consider(i/64.f);
 if(dist>=1e30)return false;
 float lo=std::max(0.f,best-1/64.f),hi=std::min(1.f,best+1/64.f);
 for(int i=0;i<18;++i){float a=lo+(hi-lo)/3,b=hi-(hi-lo)/3;double da=consider(a),db=consider(b);if(da<db)hi=b;else lo=a;}
 consider((lo+hi)*.5f);return dist<=700*700;
}
extern "C" __declspec(dllexport) int rail_restore_preview(void* L){
 ILua b(L);if(!b.ctor)return 0;auto track=(char*)b.integer(b.data,1);auto cdo=(char*)b.integer(b.data,1);
 V target{(float)b.integer(b.data,1),(float)b.integer(b.data,1),(float)b.integer(b.data,1)};float yaw=(float)b.integer(b.data,1)/1000.f;
 if(!supported()||!track||!cdo||b.at(track,L"SplineConnector")!=0x8e0||b.at(cdo,L"WheelBase")!=0x1314){b.push(b.data,-1);return 1;}
 State s{};double d;if(!restoreSnap(track,cdo,target,yaw,s,d)){b.push(b.data,0);return 1;}
 float qx=s.quat[0],qy=s.quat[1],qz=s.quat[2],qw=s.quat[3];float heading=atan2f(2*(qw*qz+qx*qy),1-2*(qy*qy+qz*qz))*57.295779513f;
 b.push(b.data,1);b.push(b.data,(int64_t)d);b.push(b.data,(int64_t)s.front);b.push(b.data,(int64_t)s.rear);
 b.push(b.data,llround(s.fa*1e6));b.push(b.data,llround(s.ra*1e6));b.push(b.data,s.ff);b.push(b.data,s.rf);
 b.push(b.data,llround(s.location.x));b.push(b.data,llround(s.location.y));b.push(b.data,llround(s.location.z));b.push(b.data,llround(heading*1000));return 12;
}
