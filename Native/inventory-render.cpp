#include "inventory-lua.h"
#include "explorer-build.h"
extern "C" __declspec(dllexport) int render_refresh(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto renderer=(unsigned char*)b.integer(b.data,1);auto stockpile=(void*)b.integer(b.data,1);auto child=(void*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!world||!pc||!renderer||!stockpile||!explorerBuildSupported(base)||pc[0xf0]!=3||*(void**)(world+0x38)||*(uintptr_t*)renderer!=base+0x351b348){b.push(b.data,0);return 1;}
 const unsigned char signature[]={0x40,0x55,0x56,0x48,0x83,0xec,0x48,0x48,0x8b,0xe9};if(memcmp((void*)(base+0xa47210),signature,sizeof(signature))){b.push(b.data,-1);return 1;}
 auto weak=(void(*)(void*,void*))(base+0x15c4190);weak(renderer+0x208,stockpile);
 if(child){
  auto map=renderer+0x210;int count=*(int*)(map+0xe8);if(count<0||count>4096){b.push(b.data,-2);return 1;}
  uint64_t key=0;weak(&key,child);auto heap=*(unsigned char**)(map+0xe0);auto data=heap?heap:map;auto bits=*(uint32_t**)(map+0xf8);if(!bits)bits=(uint32_t*)(map+0xf0);bool found=false;
  for(int i=0;i<count;i++)if((bits[i/32]&(1u<<(i%32)))&&*(uint64_t*)(data+i*0x1c)==key){found=true;break;}
  if(!found){uint64_t out=0;void** argument=&child;((void*(*)(void*,void*,void*,void*))(base+0xa13050))(map,&out,&argument,nullptr);}
 }
 ((void(*)(void*))(base+0xa47210))(renderer);b.push(b.data,1);return 1;
}

