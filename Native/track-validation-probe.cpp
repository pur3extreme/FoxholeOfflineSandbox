#include "inventory-lua.h"
#include "explorer-build.h"
#include <sstream>
namespace{
using Check=unsigned char(*)(void*,void*);Check original=nullptr;unsigned char* site=nullptr;long calls=0;unsigned char status=0;void* cdo=nullptr;int count=0;unsigned char ends[96]{};
const unsigned char expected[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x6c,0x24,0x10,0x48,0x89,0x74,0x24,0x18};
unsigned char check(void* object,void* samples){
 auto result=original(object,samples);++calls;status=result;cdo=object;count=*(int*)((char*)samples+8);auto data=*(char**)samples;
 if(data&&count>0&&count<10000){memcpy(ends,data,48);memcpy(ends+48,data+48*(count-1),48);}return result;
}
}
extern "C" __declspec(dllexport) int track_validation_probe(void* L){
 ILua b(L);if(!b.ctor)return 0;int mode=(int)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(mode==1&&!original){
  site=(unsigned char*)(base+0xc729c0);if(!explorerBuildSupported(base)||memcmp(site,expected,15)){b.push(b.data,-1);return 1;}
  auto code=(unsigned char*)VirtualAlloc(nullptr,32,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);memcpy(code,expected,15);code[15]=0xff;code[16]=0x25;memset(code+17,0,4);auto resume=site+15;memcpy(code+21,&resume,8);DWORD old;VirtualProtect(code,32,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,32);original=(Check)code;
  VirtualProtect(site,15,PAGE_EXECUTE_READWRITE,&old);site[0]=0xff;site[1]=0x25;memset(site+2,0,4);auto target=&check;memcpy(site+6,&target,8);site[14]=0x90;DWORD ignored;VirtualProtect(site,15,old,&ignored);FlushInstructionCache(GetCurrentProcess(),site,15);
 }
 if(mode==2&&site&&original){DWORD old;VirtualProtect(site,15,PAGE_EXECUTE_READWRITE,&old);memcpy(site,expected,15);DWORD ignored;VirtualProtect(site,15,old,&ignored);FlushInstructionCache(GetCurrentProcess(),site,15);site=nullptr;}
 b.push(b.data,calls);b.push(b.data,status);b.push(b.data,(int64_t)cdo);b.push(b.data,count);
 for(int i=0;i<12;++i){uint64_t v;memcpy(&v,ends+i*8,8);b.push(b.data,(int64_t)v);}return 16;
}
