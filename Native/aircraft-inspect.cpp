#include "inventory-lua.h"
#include "explorer-build.h"
#include <cmath>
extern "C" __declspec(dllexport) int aircraft_inspect(void* L){
 ILua b(L);if(!b.ctor)return 0;auto w=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto a=(unsigned char*)b.integer(b.data,1);int step=(int)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 auto m=a?*(unsigned char**)(a+0x288):nullptr;
 if(!explorerBuildSupported(base)||!w||!pc||!a||!m||*(void**)(w+0x38)||pc[0xf0]!=3||a[0xf0]!=3||*(void**)(pc+0x248)!=a||*(void**)(a+0x258)!=pc||(*(uintptr_t**)m)[0x320/8]!=base+0xd3e570){b.push(b.data,-1);return 1;}
 if(step==1)((void(*)(void*,float,int,void*))(base+0xd3e570))(m,0.016f,0,m+0x30);
 b.push(b.data,1);b.push(b.data,(int64_t)std::lround(*(float*)(a+0x16c0)*10000));b.push(b.data,(int64_t)std::lround(*(float*)(m+0x1180)*10000));b.push(b.data,((bool(*)(void*))(base+0x242b2a0))(m)?1:0);return 4;
}
