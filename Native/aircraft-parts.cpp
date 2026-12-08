#include "inventory-lua.h"
#include "explorer-build.h"
extern "C" __declspec(dllexport) int aircraft_part_health(void* L){
 ILua b(L);if(!b.ctor)return 0;auto a=(unsigned char*)b.integer(b.data,1);auto c=(unsigned char*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!a||!c||a[0xf0]!=3){b.push(b.data,-1);return 1;}
 auto w=(unsigned char*)((void*(*)(void*))(base+0x23006a0))(a);auto m=*(unsigned char**)(a+0x288);
 if(!w||*(void**)(w+0x38)||!m||(*(uintptr_t**)m)[0x320/8]!=base+0xd3e520){b.push(b.data,-2);return 1;}
 int off=b.at(a,L"PartSlotComponents");if(off<0){b.push(b.data,-3);return 1;}
 auto slots=*(unsigned char***)(a+off);int count=*(int*)(a+off+8);bool found=false;
 if(count<0||count>128){b.push(b.data,-4);return 1;}for(int i=0;i<count;++i)if(slots[i]==c){found=true;break;}
 if(!found){b.push(b.data,-5);return 1;}
 auto row=(unsigned char*)((void*(*)(void*,int))(base+0xcf5390))(c+0x2c8,0);
 int hp=row?*(int*)(row+8):0;if(hp<=0||hp>32767){b.push(b.data,-6);return 1;}
 b.push(b.data,1);b.push(b.data,hp);return 2;
}

// Native part BeginPlay creates render components only for NM_Client. Reuse
// that exact initialization body for a registered standalone aircraft part.
extern "C" __declspec(dllexport) int aircraft_part_visuals(void* L){
 ILua b(L);if(!b.ctor)return 0;auto a=(unsigned char*)b.integer(b.data,1);auto c=(unsigned char*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!a||!c||a[0xf0]!=3){b.push(b.data,-1);return 1;}
 auto w=(unsigned char*)((void*(*)(void*))(base+0x23006a0))(a);auto m=*(unsigned char**)(a+0x288);
 if(!w||*(void**)(w+0x38)||!m||(*(uintptr_t**)m)[0x320/8]!=base+0xd3e520){b.push(b.data,-2);return 1;}
 auto slots=*(unsigned char***)(a+0x1810);int n=*(int*)(a+0x1818);bool found=false;
 if(n<0||n>128){b.push(b.data,-3);return 1;}for(int i=0;i<n;++i)if(slots[i]==c)found=true;
 if(!found){b.push(b.data,-4);return 1;}
 if(!*(void**)(c+0x2b8)&&!*(void**)(c+0x2c0)){
  static void* initialize=nullptr;
  if(!initialize){
   const unsigned char expected[]={0x55,0x48,0x8b,0xec};
   // Supported executable's split prologue, without calls or relative operands.
   auto code=(unsigned char*)VirtualAlloc(nullptr,128,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!code){b.push(b.data,-5);return 1;}
   memcpy(code,(void*)(base+0xcfd4c0),18);
   code[18]=0x48;code[19]=0xb8;int32_t disp=*(int32_t*)(base+0xcfd4d5);uint64_t cookie=*(uint64_t*)(base+0xcfd4d9+disp);memcpy(code+20,&cookie,8);
   memcpy(code+28,(void*)(base+0xcfd4d9),10);
   code[38]=0xff;code[39]=0x25;memset(code+40,0,4);auto target=base+0xcfd503;memcpy(code+44,&target,8);
   DWORD old;VirtualProtect(code,128,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,128);initialize=code;
  }
  ((void(*)(void*))initialize)(c);
 }
 b.push(b.data,1);b.push(b.data,*(void**)(c+0x2b8)?1:0);b.push(b.data,*(void**)(c+0x2c0)?1:0);return 3;
}
