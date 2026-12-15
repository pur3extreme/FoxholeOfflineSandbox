#ifndef NOMINMAX
#define NOMINMAX
#endif
#include "explorer-build.h"
#include "inventory-lua.h"
#include <vector>
#include <initializer_list>
namespace {
unsigned char *world=nullptr,*controller=nullptr,*aircraft=nullptr;
void* installed=nullptr;
bool install(uintptr_t base){
 if(installed)return true;
 auto entry=(unsigned char*)(base+0xdb62c1);
 // SimVehicle::Tick publishes the native normalized cursor position to
 // PlayerCameraRigComponent. Its controller role guard skips standalone.
 const unsigned char expected[]={0x80,0xbb,0xf0,0,0,0,2,0x75,0x45,0x8b,0x86,0x20,2,0,0};
 // An earlier build of this module may already own the site (absolute jmp +
 // nop). Then only its jump target is swapped for this module's gate.
 const bool replacing=entry[0]==0xff&&entry[1]==0x25&&!*(int*)(entry+2)&&entry[14]==0x90;
 if(!replacing&&memcmp(entry,expected,sizeof(expected)))return false;
 std::vector<unsigned char> code;std::vector<size_t> rejected,accepted;
 auto emit=[&](std::initializer_list<unsigned char> b){code.insert(code.end(),b);};
 auto pointer=[&](const void* p){auto b=(const unsigned char*)&p;code.insert(code.end(),b,b+8);};
 auto branch=[&](unsigned char condition,std::vector<size_t>& list){emit({condition,0});list.push_back(code.size()-1);};
 auto absolute=[&](const void* p){emit({0xff,0x25,0,0,0,0});pointer(p);};
 emit({0x50,0x80,0xbb,0xf0,0,0,0,2});branch(0x74,accepted); // preserve normal clients
 emit({0x48,0xb8});pointer(&aircraft);emit({0x48,0x39,0x30});branch(0x75,rejected);
 emit({0x80,0xbe,0xf0,0,0,0,3});branch(0x75,rejected);
 emit({0x48,0xb8});pointer(&world);emit({0x48,0x8b,0,0x48,0x83,0x78,0x38,0});branch(0x75,rejected);
 emit({0x48,0xb8});pointer(&controller);emit({0x48,0x8b,0,0x48,0x39,0xb0,0x48,2,0,0});branch(0x75,rejected);
 emit({0x48,0x39,0xd8});branch(0x75,rejected);
 const size_t allow=code.size();emit({0x58,0x8b,0x86,0x20,2,0,0});absolute((void*)(base+0xdb62d0));
 const size_t deny=code.size();emit({0x58});absolute((void*)(base+0xdb630f));
 for(auto offset:accepted)code[offset]=(unsigned char)(allow-offset-1);
 for(auto offset:rejected)code[offset]=(unsigned char)(deny-offset-1);
 auto memory=(unsigned char*)VirtualAlloc(nullptr,code.size(),MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
 if(!memory)return false;memcpy(memory,code.data(),code.size());DWORD old;
 if(!VirtualProtect(memory,code.size(),PAGE_EXECUTE_READ,&old)){VirtualFree(memory,0,MEM_RELEASE);return false;}
 FlushInstructionCache(GetCurrentProcess(),memory,code.size());
 if(!VirtualProtect(entry,sizeof(expected),PAGE_EXECUTE_READWRITE,&old)){VirtualFree(memory,0,MEM_RELEASE);return false;}
 unsigned char replacement[15]={0xff,0x25,0,0,0,0};memcpy(replacement+6,&memory,8);replacement[14]=0x90;
 if(replacing)memcpy(entry+6,&memory,8);else memcpy(entry,replacement,sizeof(replacement));DWORD ignored;VirtualProtect(entry,sizeof(expected),old,&ignored);
 FlushInstructionCache(GetCurrentProcess(),entry,sizeof(expected));installed=memory;return true;
}
}
extern "C" __declspec(dllexport) int aircraft_camera_input_prepare(void* L){
 ILua lua(L);if(!lua.ctor)return 0;
 auto w=(unsigned char*)lua.integer(lua.data,1),pc=(unsigned char*)lua.integer(lua.data,1),actor=(unsigned char*)lua.integer(lua.data,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(explorerBuildId()==ExplorerBuildUnknown||!w||!pc||!actor||
  *(void**)(w+0x38)||pc[0xf0]!=3||actor[0xf0]!=3||*(void**)(pc+0x248)!=actor||*(void**)(actor+0x258)!=pc||
  ((void*(*)(void*))(base+0x2300bb0))(actor)!=w){lua.push(lua.data,-1);return 1;}
 world=w;controller=pc;aircraft=actor;
 lua.push(lua.data,install(base)?1:-2);return 1;
}
