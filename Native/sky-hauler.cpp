#include "inventory-lua.h"
#include "explorer-build.h"
extern "C" __declspec(dllexport) int fund_rail_site(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto site=(unsigned char*)b.integer(b.data,1);
 uint64_t vehicle=(uint32_t)b.integer(b.data,1),resource=(uint32_t)b.integer(b.data,1);int amount=(int)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);auto pawn=pc?*(void**)(pc+0x248):nullptr;
 if(!world||!pc||!site||!pawn||!explorerBuildSupported(base)||pc[0xf0]!=3||site[0xf0]!=3||*(void**)(world+0x38)||amount<1||amount>250||((void*(*)(void*))(base+0x22dc0f0))(site)!=world){b.push(b.data,-1);return 1;}
 auto table=*(uintptr_t**)site;if(table[0x968/8]!=base+0xc6b5f0){b.push(b.data,-2);return 1;}
 int code=b.at(site,L"VehicleCodeName"),requirements=b.at(site,L"ResourceRequirements"),defaults=b.at(site,L"DefaultResourceRequirements");
 const unsigned char expected[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10,0x48,0x89,0x7c,0x24,0x18};
 if(code<0||requirements!=0x640||defaults!=0x620||memcmp((void*)(base+0xbec470),expected,sizeof(expected))||*(uint64_t*)(site+code)!=vehicle||*(uint64_t*)(site+requirements)!=resource||*(int*)(site+requirements+0x18)!=0){b.push(b.data,-3);return 1;}
 int remaining=*(int16_t*)(site+requirements+8);if(remaining<=0||remaining>250){b.push(b.data,-4);return 1;}
 int paid=std::min(amount,remaining);remaining-=paid;*(int16_t*)(site+requirements+8)=(int16_t)remaining;
 void* actor=nullptr;if(remaining==0)actor=((void*(*)(void*,void*))(base+0xbec470))(site,pawn);
 b.push(b.data,remaining==0?(actor?2:-5):1);b.push(b.data,(int64_t)actor);b.push(b.data,remaining);b.push(b.data,paid);return 4;
}
