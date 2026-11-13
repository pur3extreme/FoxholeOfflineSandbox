#include "inventory-lua.h"
#include "explorer-build.h"
static bool refresh(uintptr_t base,void* actor){
 static void(*draw)(void*)=nullptr;
 if(!draw){
  auto source=(unsigned char*)(base+0xd55ed0);
  const unsigned char expected[]={0x40,0x57,0x48,0x81,0xec,0xa0,0,0,0,0x48,0x8b,0xf9};
  const unsigned char body[]={0x48,0x8b,0x97,0x08,0x13,0,0};
  if(memcmp(source,expected,sizeof(expected))||memcmp((void*)(base+0xd55f22),body,sizeof(body)))return false;
  auto code=(unsigned char*)VirtualAlloc(nullptr,32,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!code)return false;
  memcpy(code,source,12);code[12]=0xff;code[13]=0x25;memset(code+14,0,4);auto target=base+0xd55f22;memcpy(code+18,&target,8);
  DWORD prior;VirtualProtect(code,32,PAGE_EXECUTE_READ,&prior);FlushInstructionCache(GetCurrentProcess(),code,32);draw=(void(*)(void*))code;
 }
 draw(actor);return true;
}
static int execute(uintptr_t base,void* a,void* b,bool unlink){
 alignas(16) unsigned char context[0xd0]{};*(int*)(context+0xa8)=-1;
 int result=unlink?((unsigned char(*)(void*,void*,void*,bool))(base+0xab85c0))(context,a,b,false):((unsigned char(*)(void*,void*,void*,bool,void*))(base+0xaaac90))(context,a,b,false,nullptr);
 ((void(*)(void*))(base+0xa9f8d0))(context);
 auto freeMemory=(void(*)(void*))(base+0x12daf40);
 if(*(void**)(context+0xc0))freeMemory(*(void**)(context+0xc0));
 *(int*)(context+0x88)=0;
 if(*(int*)(context+0x8c))((void(*)(void*,int))(base+0xa648c0))(context,0);
 *(int*)(context+0xa8)=-1;*(int*)(context+0xac)=0;*(int*)(context+0xa0)=0;
 if(*(int*)(context+0xa4)){*(int*)(context+0xa4)=0;((void(*)(void*,int))(base+0x985d40))(context+0x90,0);}
 if(*(void**)(context+0x98))freeMemory(*(void**)(context+0x98));
 if(*(void**)(context+0x80))freeMemory(*(void**)(context+0x80));return result;
}
extern "C" __declspec(dllexport) int rail_couple(void* L){
 ILua lua(L);if(!lua.ctor)return 0;auto world=(char*)lua.integer(lua.data,1);auto a=(char*)lua.integer(lua.data,1);auto b=(char*)lua.integer(lua.data,1);bool unlink=lua.integer(lua.data,1)==1;
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||!a||!b||a==b||*(void**)(world+0x38)||a[0xf0]!=3||b[0xf0]!=3||lua.at(a,L"FrontCoupler")!=0x1338||lua.at(b,L"FrontCoupler")!=0x1338){lua.push(lua.data,-1);return 1;}
 int result=execute(base,a,b,unlink);if(result==0){refresh(base,a);refresh(base,b);}lua.push(lua.data,result);return 1;
}

extern "C" __declspec(dllexport) int rail_visuals(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(char*)b.integer(b.data,1);auto actor=(char*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||!actor||*(void**)(world+0x38)||actor[0xf0]!=3||b.at(actor,L"FrontCableComponent")!=0x1348){b.push(b.data,-1);return 1;}
 bool ok=refresh(base,actor);b.push(b.data,ok?1:0);b.push(b.data,(int64_t)*(void**)(actor+0x1348));return 2;
}
