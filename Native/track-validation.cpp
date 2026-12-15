#include "inventory-lua.h"
#include "explorer-build.h"
#include <vector>
namespace {
void* localWorld=nullptr;bool installed=false;
bool install(uintptr_t base){
 if(installed)return true;
 auto site=(unsigned char*)(base+0xbffff1);
 // Spline surface checks originally run only in NM_Client (3).
 const unsigned char expected[]={0x83,0xf8,0x03,0x0f,0x85,0xed,0,0,0,0x49,0x8b,0x86,0x40,0x0d,0,0};
 if(memcmp(site,expected,sizeof(expected)))return false;
 std::vector<unsigned char> code;
 auto bytes=[&](std::initializer_list<unsigned char> data){code.insert(code.end(),data);};
 auto pointer=[&](uintptr_t p){auto b=(unsigned char*)&p;code.insert(code.end(),b,b+8);};
 auto branch=[&](unsigned char condition){bytes({0x0f,condition,0,0,0,0});return code.size()-4;};
 auto absolute=[&](uintptr_t target){bytes({0xff,0x25,0,0,0,0});pointer(target);};
 bytes({0x83,0xf8,0x03});auto client=branch(0x84);
 bytes({0x85,0xc0});auto nonStandalone=branch(0x85);
 bytes({0x4d,0x8b,0x1e,0x48,0xb8});pointer((uintptr_t)&localWorld);
 bytes({0x4c,0x3b,0x18});auto otherWorld=branch(0x85);
 // Limit the standalone extension to the actual RailwayTrack surface
 // validator; other spline types retain their existing native behavior.
 bytes({0x4d,0x8b,0x5e,0x18,0x4d,0x85,0xdb});auto missingCDO=branch(0x84);
 bytes({0x4d,0x8b,0x1b,0x4d,0x8b,0x9b,0xc0,0x09,0,0,0x48,0xb8});pointer(base+0xc72e60);
 bytes({0x49,0x39,0xc3});auto otherType=branch(0x85);
 auto allow=code.size();code.insert(code.end(),expected+9,expected+16);absolute(base+0xc00001);
 auto reject=code.size();absolute(base+0xc000e7);
 auto fix=[&](size_t at,size_t target){int32_t d=(int32_t)(target-at-4);memcpy(code.data()+at,&d,4);};
 fix(client,allow);fix(nonStandalone,reject);fix(otherWorld,reject);fix(missingCDO,reject);fix(otherType,reject);
 auto stub=(unsigned char*)VirtualAlloc(nullptr,code.size(),MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);if(!stub)return false;
 memcpy(stub,code.data(),code.size());DWORD old;
 if(!VirtualProtect(stub,code.size(),PAGE_EXECUTE_READ,&old))return false;
 FlushInstructionCache(GetCurrentProcess(),stub,code.size());
 if(!VirtualProtect(site,16,PAGE_EXECUTE_READWRITE,&old))return false;
 site[0]=0xff;site[1]=0x25;memset(site+2,0,4);memcpy(site+6,&stub,8);site[14]=site[15]=0x90;
 DWORD ignored;VirtualProtect(site,16,old,&ignored);FlushInstructionCache(GetCurrentProcess(),site,16);installed=true;return true;
}
}
extern "C" __declspec(dllexport) int track_validation_enable(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(char*)b.integer(b.data,1);auto pc=(char*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||!pc||*(void**)(world+0x38)||pc[0xf0]!=3||((void*(*)(void*))(base+0x2300bb0))(pc)!=world){b.push(b.data,-1);return 1;}
 localWorld=world;b.push(b.data,install(base)?1:-2);return 1;
}
