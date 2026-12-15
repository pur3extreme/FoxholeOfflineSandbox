// Anti-aircraft mode toggle for seated rocket gunners (vehicle-weapons.lua, F key).
//
// ProjectileGunnerMountComponent keeps FAntiAircraftMode at +0x918:
//   +0x00 float transition start time, +0x04 bIsEnabled, +0x05 State
//   (0 normal, 1 transitioning, 2 anti-aircraft), +0x28/+0x2c transition pitches.
// The game's client input (rva 0xaba0b0) starts the character's 3 s activity 0x46
// and sends ServerTransitionAntiAircraftMode; the server then moves State through
// 1 to 2 (or back to 0) and replication runs OnRep_AntiAircraftMode (struct rva
// 0xd37070), which records the start time and pitches that the mount tick
// (struct rva 0xd3e880) animates. In the sandbox the input never reaches the mount
// and no server sets State, so the explorer does those two steps itself:
//   tank_aa_begin(mount)          -> starts the 3 s activity (server implementation
//                                    rva 0xabfaa0), sets State 1 and runs the OnRep
//   tank_aa_finish(mount, target) -> sets State 0 or 2 and runs the OnRep
// Only BPBattleTank-style ProjectileGunnerMountComponents are accepted (vtable slot
// 0x4b8 must be the known implementation); prologue bytes are checked first.
#include "inventory-lua.h"
#include "explorer-build.h"
#include <cstring>
#include <cstdint>
typedef void(__fastcall*Transition)(void*mount,uint8_t*change);
typedef void(__fastcall*OnRepMode)(uint8_t*mode,const uint8_t*previous);
static const unsigned char kTransition[]={0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x83,0xec,0x20,0x48,0x8d,0x99,0x18,0x09,0x00,0x00};
static const unsigned char kOnRep[]={0x48,0x89,0x5c,0x24,0x20,0x56,0x48,0x83,0xec,0x20,0x80,0x79,0x04,0x00};
static const size_t kModeOffset=0x918,kModeSize=0x40;
// status: 1 ok, -1 unsupported build, -2 unexpected bytes, -3 no mount,
// -4 not a supported mount, -5 mount has no anti-aircraft mode, -6 already transitioning
static int check(ILua&b,void*&mount,unsigned char*&base){
 if(explorerBuildId()==ExplorerBuildUnknown)return -1;
 base=(unsigned char*)GetModuleHandleW(nullptr);
 if(memcmp(base+0xabfaa0,kTransition,sizeof kTransition)!=0||memcmp(base+0xd37070,kOnRep,sizeof kOnRep)!=0)return -2;
 mount=(void*)b.integer(b.data,1);
 if(!mount)return -3;
 void**vt=*(void***)mount;
 if((unsigned char*)vt[0x4b8/8]!=base+0xabfaa0)return -4;
 uint8_t*mode=(uint8_t*)mount+kModeOffset;
 if(!mode[4])return -5;
 return 1;
}
static void setState(unsigned char*base,uint8_t*mode,uint8_t state){
 uint8_t previous[kModeSize];memcpy(previous,mode,kModeSize);
 mode[5]=state;
 ((OnRepMode)(base+0xd37070))(mode,previous);
}
// tank_aa_state(mount) -> status, enabled, state
extern "C" __declspec(dllexport)int tank_aa_state(void*L){
 ILua b(L);if(!b.ctor)return 0;
 void*mount;unsigned char*base;int status=check(b,mount,base);
 if(status!=1&&status!=-5){b.push(b.data,status);return 1;}
 uint8_t*mode=(uint8_t*)mount+kModeOffset;
 b.push(b.data,1);b.push(b.data,mode[4]);b.push(b.data,mode[5]);return 3;
}
// tank_aa_begin(mount) -> status, previous state
extern "C" __declspec(dllexport)int tank_aa_begin(void*L){
 ILua b(L);if(!b.ctor)return 0;
 void*mount;unsigned char*base;int status=check(b,mount,base);
 if(status!=1){b.push(b.data,status);return 1;}
 uint8_t*mode=(uint8_t*)mount+kModeOffset;
 uint8_t previous=mode[5];
 if(previous==1){b.push(b.data,-6);return 1;}
 uint8_t change[4]={0,0,0,0};
 ((Transition)(base+0xabfaa0))(mount,change);
 setState(base,mode,1);
 b.push(b.data,1);b.push(b.data,previous);return 2;
}
// tank_aa_finish(mount, target) -> status, state
extern "C" __declspec(dllexport)int tank_aa_finish(void*L){
 ILua b(L);if(!b.ctor)return 0;
 void*mount;unsigned char*base;int status=check(b,mount,base);
 if(status!=1){b.push(b.data,status);return 1;}
 uint8_t target=b.integer(b.data,1)==2?2:0;
 uint8_t*mode=(uint8_t*)mount+kModeOffset;
 setState(base,mode,target);
 b.push(b.data,1);b.push(b.data,mode[5]);return 2;
}
// tank_aa_elevation(mount, delta) -> status, state, elevation, min, max
// The anti-aircraft aim elevation (cm above the cursor's ground point) lives at
// mode+0x14 and is clamped by the game to [mode+0x0c, mode+0x10] (4000..10000 for
// BPBattleTankAAW). delta is added before clamping; pass 0 to read.
extern "C" __declspec(dllexport)int tank_aa_elevation(void*L){
 ILua b(L);if(!b.ctor)return 0;
 void*mount;unsigned char*base;int status=check(b,mount,base);
 if(status!=1){b.push(b.data,status);return 1;}
 int64_t delta=b.integer(b.data,1);
 uint8_t*mode=(uint8_t*)mount+kModeOffset;
 float*lo=(float*)(mode+0x0c),*hi=(float*)(mode+0x10),*value=(float*)(mode+0x14);
 float next=*value+(float)delta;
 if(next<*lo)next=*lo;if(next>*hi)next=*hi;
 *value=next;
 b.push(b.data,1);b.push(b.data,mode[5]);b.push(b.data,(int64_t)next);b.push(b.data,(int64_t)*lo);b.push(b.data,(int64_t)*hi);
 return 5;
}
// tank_aa_burst(effect, x, y, z) -> status
// Mid-air detonation visuals for the AA rocket's BPAARocketExplosion
// (ShrapnelExplosionEffect). vehicle-native's weapon_explosion_fx accepts only the
// base WarExplosionEffect vtable630 (rva 0xde0670); the shrapnel override (rva
// 0xb1fb40) calls it first and then adds its shrapnel effects. Airbursts have no
// surface, so the hit result is a plain upward hit at the point.
// status: 1 ok, -1 unsupported build, -2 unexpected bytes, -3 no effect,
// -4 not a known explosion effect, -5 UE4SS exports missing, -6 MulticastDetonate missing
typedef void(__fastcall*ExplosionFx)(void*effect,float);
static const unsigned char kExplosion[]={0x40,0x55,0x53,0x56,0x57,0x41,0x55,0x41,0x56,0x41,0x57,0x48,0x8d,0x6c};
static const unsigned char kShrapnel[]={0x40,0x55,0x57,0x48,0x8d,0x6c,0x24,0xb1,0x48,0x81,0xec,0xa8,0x00,0x00,0x00};
extern "C" __declspec(dllexport)int tank_aa_burst(void*L){
 ILua b(L);if(!b.ctor)return 0;
 typedef double(*Number)(void*,int);
 typedef void*(*Find)(void*,const wchar_t*);
 typedef void(*Process)(void*,void*,void*);
 auto number=(Number)GetProcAddress(b.ue,"?get_number@Lua@LuaMadeSimple@RC@@QEBANH@Z");
 auto find=(Find)GetProcAddress(b.ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
 auto process=(Process)GetProcAddress(b.ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
 if(!number||!find||!process){b.push(b.data,-5);return 1;}
 if(explorerBuildId()==ExplorerBuildUnknown){b.push(b.data,-1);return 1;}
 unsigned char*base=(unsigned char*)GetModuleHandleW(nullptr);
 if(memcmp(base+0xde0670,kExplosion,sizeof kExplosion)!=0||memcmp(base+0xb1fb40,kShrapnel,sizeof kShrapnel)!=0){b.push(b.data,-2);return 1;}
 auto effect=(unsigned char*)b.integer(b.data,1);
 float point[3]={(float)number(b.data,1),(float)number(b.data,1),(float)number(b.data,1)};
 if(!effect){b.push(b.data,-3);return 1;}
 void**vt=*(void***)effect;
 void*fx=vt[0x630/8];
 if(fx!=base+0xde0670&&fx!=base+0xb1fb40){b.push(b.data,-4);return 1;}
 void*detonate=find(effect,L"MulticastDetonate");
 if(!detonate){b.push(b.data,-6);return 1;}
 // FHitResult at +0x29c, laid out as vehicle-native's weapon_explosion_fx fills it.
 unsigned char*hit=effect+0x29c;memset(hit,0,136);hit[0]=1;
 for(int o:{96,104,112})*(int*)(hit+o)=-1;
 float up[3]={0,0,1};
 memcpy(hit+16,point,12);memcpy(hit+28,point,12);memcpy(hit+40,up,12);memcpy(hit+52,up,12);
 ((ExplosionFx)fx)(effect,0.0f);
 process(effect,detonate,nullptr);
 b.push(b.data,1);return 1;
}
