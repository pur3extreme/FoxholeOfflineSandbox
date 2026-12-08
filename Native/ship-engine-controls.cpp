#include "inventory-lua.h"
#include "explorer-build.h"
#include <cmath>

extern "C" __declspec(dllexport) int toggle_ship_engine(void* L) {
 ILua lua(L);
 if(!lua.ctor)return 0;
 auto world=(unsigned char*)lua.integer(lua.data,1);
 auto pc=(unsigned char*)lua.integer(lua.data,1);
 auto ship=(unsigned char*)lua.integer(lua.data,1);
 const auto side=lua.integer(lua.data,1);
 const auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char toggleEntry[]={0x48,0x89,0x5c,0x24,0x08,0x57,0x48,0x83,0xec,0x20,0x48,0x8b,0x99,0x88,0x02,0,0};
 const unsigned char reverseWrite[]={0x0f,0xb6,0x8b,0x84,0x0e,0,0,0x0f,0xbb,0xf9};
 auto result=[&](int state){lua.push(lua.data,state);return 1;};
 if(!explorerBuildSupported(base)
    ||memcmp((void*)(base+0xdb7790),toggleEntry,sizeof(toggleEntry))
    ||memcmp((void*)(base+0xdb77cd),reverseWrite,sizeof(reverseWrite))
    ||side<0||side>1||!world||!pc||!ship||*(void**)(world+0x38)
    ||pc[0xf0]!=3||ship[0xf0]!=3)return result(-1);
 auto getWorld=(void*(*)(void*))(base+0x23006a0);
 if(getWorld(pc)!=world||getWorld(ship)!=world||lua.at(ship,L"PropellerPositions")!=0x1358)return result(-1);

 auto seats=*(unsigned char***)(ship+0xe68);
 const auto count=*(int*)(ship+0xe70);
 if(!seats||count<1||count>32||!seats[0]||*(void**)(seats[0]+0x270)!=pc)return result(-2);
 auto movement=*(unsigned char**)(ship+0x288);
 if(!movement||lua.at(movement,L"ThrustCurve")!=0xe68||!(movement[0xe78]&2))return result(-3);

 // Unreal's positive local Y points right. Native propeller order can vary.
 const float first=*(float*)(ship+0x135c),second=*(float*)(ship+0x1368);
 if(!std::isfinite(first)||!std::isfinite(second)||std::abs(first-second)<1.f)return result(-3);
 const int left=first<second?0:1;
 const int index=side==0?left:1-left;
 const unsigned char before=movement[0xe84];
 ((void(*)(void*,unsigned char))(base+0xdb7790))(ship,(unsigned char)index);
 const unsigned char after=movement[0xe84];
 if((before^after)!=(1<<index))return result(-3);
 return result((after>>index)&1);
}
