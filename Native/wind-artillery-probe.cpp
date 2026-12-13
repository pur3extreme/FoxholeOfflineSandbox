// Wind/artillery study probe (diagnostic only, not loaded by the mod).
// Calls the game's own artillery shot solver, exe rva 0x9fa710
// (reached from ArtilleryGunnerMountComponent vtable slot 0x4f8, rva 0xd22c50).
// The solver aims a 2D direction at a horizontal distance, adds a random point
// inside an accuracy radius lerped over range, solves the launch velocity
// (SuggestProjectileVelocity, speed sqrt(d*g)+5), adds the SimGameState wind
// (km/h * 27.78 -> cm/s) times ServerSettings.WarTweakables.WindFactor to the
// horizontal launch velocity, then traces the arc (PredictProjectilePath).
// Only the supported build is accepted: the prologue bytes are checked first.
#include "inventory-lua.h"
#include "explorer-build.h"
#include <cstring>
#include <cstddef>
#include <cmath>
#pragma pack(push,4)
struct ShotParams{
 uint8_t highArc;      // +0x00 (mount flag 0x974 bit 4)
 uint8_t fixedDelay;   // +0x01 (mount flag 0x974 bit 1)
 uint8_t pad0[2];
 float distance;       // +0x04 horizontal distance to target (cm)
 float dir[3];         // +0x08 aim direction (only XY used, normalized)
 float origin[3];      // +0x14 muzzle/launch location
 void* ignore;         // +0x20 actor ignored by the arc trace
 float delayScale;     // +0x28 mount +0x950
 float minRange;       // +0x2c MountDynamicData +0x50
 float maxRange;       // +0x30 MountDynamicData +0x54
 float accuracyMin;    // +0x34 ArtilleryAccuracyMinDist (spread radius at min range)
 float accuracyMax;    // +0x38 ArtilleryAccuracyMaxDist (spread radius at max range)
};
#pragma pack(pop)
static_assert(offsetof(ShotParams,distance)==0x04,"layout");
static_assert(offsetof(ShotParams,origin)==0x14,"layout");
static_assert(offsetof(ShotParams,ignore)==0x20,"layout");
static_assert(offsetof(ShotParams,delayScale)==0x28,"layout");
static_assert(offsetof(ShotParams,accuracyMax)==0x38,"layout");
typedef bool(__fastcall*Solver)(void*world,ShotParams*params,unsigned char*out);
static const unsigned char kPrologue[]={0x48,0x8b,0xc4,0x48,0x89,0x58,0x18,0x55,0x56,0x57,0x41,0x56,0x41,0x57};
// wind_artillery_shot(world, distanceCm, yawMilliDeg, originX, originY, originZ, highArc,
//                     accuracyMinCm, accuracyMaxCm, minRangeCm, maxRangeCm, delayScaleMilli)
// Arguments are consumed in order (the UE4SS Lua wrapper removes each one it reads).
// Returns status, impact X/Y/Z (cm*10), last arc point X/Y/Z (cm*10), delay (ms), blocking-hit flag.
// status: 1 solved, 0 solver found no arc, -1 unsupported build, -2 unexpected bytes.
extern "C" __declspec(dllexport)int wind_artillery_shot(void*L){
 ILua b(L);if(!b.ctor)return 0;
 if(explorerBuildId()==ExplorerBuildUnknown){b.push(b.data,-1);return 1;}
 auto base=(unsigned char*)GetModuleHandleW(nullptr);
 if(memcmp(base+0x9fa710,kPrologue,sizeof kPrologue)!=0){b.push(b.data,-2);return 1;}
 void*world=(void*)b.integer(b.data,1);
 ShotParams p{};
 p.distance=(float)b.integer(b.data,1);
 double yaw=(double)b.integer(b.data,1)/1000.0*3.14159265358979/180.0;
 p.dir[0]=(float)cos(yaw);p.dir[1]=(float)sin(yaw);p.dir[2]=0;
 p.origin[0]=(float)b.integer(b.data,1);p.origin[1]=(float)b.integer(b.data,1);p.origin[2]=(float)b.integer(b.data,1);
 p.highArc=(uint8_t)b.integer(b.data,1);
 p.accuracyMin=(float)b.integer(b.data,1);p.accuracyMax=(float)b.integer(b.data,1);
 p.minRange=(float)b.integer(b.data,1);p.maxRange=(float)b.integer(b.data,1);
 p.delayScale=(float)b.integer(b.data,1)/1000.0f;
 alignas(16) unsigned char out[0x200]{};
 bool ok=((Solver)(base+0x9fa710))(world,&p,out);
 float f[16];memcpy(f,out,sizeof f);
 auto at=[&](int off){float v;memcpy(&v,out+off,4);return v;};
 b.push(b.data,ok?1:0);
 b.push(b.data,(int64_t)(at(0x1c)*10));b.push(b.data,(int64_t)(at(0x20)*10));b.push(b.data,(int64_t)(at(0x24)*10));
 b.push(b.data,(int64_t)(at(0x8c)*10));b.push(b.data,(int64_t)(at(0x90)*10));b.push(b.data,(int64_t)(at(0x94)*10));
 b.push(b.data,(int64_t)(at(0x88)*1000));b.push(b.data,(int64_t)(out[0]));
 return 9;
}


// wind_artillery_gravity(world): the gravity the solver reads (cm/s^2 * 1000) through world+0x100 vtable 0x638.
extern "C" __declspec(dllexport)int wind_artillery_gravity(void*L){
 ILua b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.data,1);
 void*obj=*(void**)(world+0x100);
 if(!obj){b.push(b.data,-999999999);return 1;}
 typedef float(__fastcall*G)(void*);
 float g=(*(G**)obj)[0x638/8](obj);
 b.push(b.data,(int64_t)(g*1000));b.push(b.data,(int64_t)(uintptr_t)obj);return 2;
}
// wind_artillery_suggest(world, dx, dz, speed): the solver's SuggestProjectileVelocity call (rva 0x259c6a0) alone.
extern "C" __declspec(dllexport)int wind_artillery_suggest(void*L){
 ILua b(L);if(!b.ctor)return 0;
 auto base=(unsigned char*)GetModuleHandleW(nullptr);
 void*world=(void*)b.integer(b.data,1);
 float start[3]={0,0,100000},end[3]={(float)b.integer(b.data,1),0,100000+(float)b.integer(b.data,1)},vel[3]={};
 struct{void*d;int n,m;}ignore{};
 typedef bool(__fastcall*S)(void*,float*,const float*,const float*,float,bool,float,float,int,void*,void*,bool);
 bool ok=((S)(base+0x259c6a0))(world,vel,start,end,(float)b.integer(b.data,1),false,10.0f,0.0f,0,base+0x4add258,&ignore,false);
 b.push(b.data,ok);b.push(b.data,(int64_t)vel[0]);b.push(b.data,(int64_t)vel[2]);return 3;
}
// wind_artillery_suggest2(world, ox, oy, oz, dist, high, radius): replicate the solver's speed and call; returns ok, raw float bits of vx, vz, speed.
extern "C" __declspec(dllexport)int wind_artillery_suggest2(void*L){
 ILua b(L);if(!b.ctor)return 0;
 auto base=(unsigned char*)GetModuleHandleW(nullptr);
 auto world=(unsigned char*)b.integer(b.data,1);
 float start[3]={(float)b.integer(b.data,1),(float)b.integer(b.data,1),(float)b.integer(b.data,1)};
 float dist=(float)b.integer(b.data,1);
 float end[3]={start[0]+dist,start[1],start[2]},vel[3]={};
 void*obj=*(void**)(world+0x100);typedef float(__fastcall*G)(void*);float g=(*(G**)obj)[0x638/8](obj);
 float speed=sqrtf(sqrtf(dist*dist)*-g)+5.0f;
 struct{void*d;int n,m;}ignore{};
 typedef bool(__fastcall*S)(void*,float*,const float*,const float*,float,bool,float,float,int,void*,void*,bool);
 bool high=b.integer(b.data,1)!=0;float radius=(float)b.integer(b.data,1);
 bool ok=((S)(base+0x259c6a0))(world,vel,start,end,speed,high,radius,0.0f,0,base+0x4add258,&ignore,false);
 uint32_t bits[3];memcpy(&bits[0],&vel[0],4);memcpy(&bits[1],&vel[2],4);memcpy(&bits[2],&speed,4);
 b.push(b.data,ok);b.push(b.data,bits[0]);b.push(b.data,bits[1]);b.push(b.data,bits[2]);return 4;
}

// wind_artillery_set_factor(serverSettings, factorMilli): writes ServerSettings.WarTweakables(+0x118).WindFactor(+0x300); returns the value read back (milli).
extern "C" __declspec(dllexport)int wind_artillery_set_factor(void*L){
 ILua b(L);if(!b.ctor)return 0;
 auto s=(unsigned char*)b.integer(b.data,1);float v=(float)b.integer(b.data,1)/1000.0f;
 if(explorerBuildId()==ExplorerBuildUnknown||!s){b.push(b.data,-1);return 1;}
 memcpy(s+0x118+0x300,&v,4);float r;memcpy(&r,s+0x118+0x300,4);
 b.push(b.data,(int64_t)(r*1000));return 1;
}
