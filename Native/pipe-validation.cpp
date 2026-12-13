#include "inventory-lua.h"
#include "explorer-build.h"
#include <vector>

namespace {
void* standaloneWorld=nullptr;
bool installed=false;

struct Gate {
 uintptr_t site,skip;
 unsigned char worldOperand;
 unsigned char signature[12];
};
constexpr Gate gatesCurrent[]={
 {0xbff503,0xbff53d,0x1b,{0x83,0xf8,0x03,0x75,0x35,0x83,0xbb,0x48,0x0d,0,0,0}},
 {0xbebc6b,0xbebcb4,0x1f,{0x83,0xf8,0x03,0x75,0x44,0x83,0xbf,0x48,0x0d,0,0,0}},
};

std::vector<unsigned char> makeStub(uintptr_t base,const Gate& gate) {
 std::vector<unsigned char> code;
 auto emit=[&](std::initializer_list<unsigned char> bytes){code.insert(code.end(),bytes);};
 auto address=[&](uintptr_t value){
  auto bytes=(const unsigned char*)&value;code.insert(code.end(),bytes,bytes+sizeof(value));
 };
 auto jump=[&](uintptr_t target){emit({0xff,0x25,0,0,0,0});address(target);};
 auto branch=[&](unsigned char opcode){emit({opcode,0});return code.size()-1;};
 emit({0x83,0xf8,0x03});const auto client=branch(0x74);
 emit({0x85,0xc0});const auto otherMode=branch(0x75);
 emit({0x49,0xbb});address((uintptr_t)&standaloneWorld);
 emit({0x4d,0x8b,0x1b,0x4c,0x39,gate.worldOperand});const auto otherWorld=branch(0x75);
 const auto measure=code.size();jump(base+gate.site+5);
 const auto skip=code.size();jump(base+gate.skip);
 code[client]=(unsigned char)(measure-client-1);
 code[otherMode]=(unsigned char)(skip-otherMode-1);
 code[otherWorld]=(unsigned char)(skip-otherWorld-1);
 return code;
}

bool install(uintptr_t base) {
 if(installed)return true;
 const Gate* gates=gatesCurrent;
 // The enclosing check verifies the pipe class. Its point sampler has no other callers.
 const unsigned char pipeCheckCurrent[]={0xe8,0x60,0x55,0x62,0x00,0x49,0x8b,0x56,0x10};
 if(memcmp((void*)(base+0xbff42b),pipeCheckCurrent,sizeof(pipeCheckCurrent)))return false;
 for(size_t i=0;i<2;i++)
  if(memcmp((void*)(base+gates[i].site),gates[i].signature,sizeof(gates[i].signature)))return false;

 constexpr size_t stride=64;
 unsigned char* page=nullptr;
 for(uintptr_t offset=0x10000000;offset<0x60000000&&!page;offset+=0x10000)
  page=(unsigned char*)VirtualAlloc((void*)((base+offset)&~0xffffull),stride*2,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
 if(!page)return false;
 for(size_t i=0;i<2;i++){
  const auto code=makeStub(base,gates[i]);memcpy(page+i*stride,code.data(),code.size());
 }
 DWORD ignored,original[2];
 if(!VirtualProtect(page,stride*2,PAGE_EXECUTE_READ,&ignored)){
  VirtualFree(page,0,MEM_RELEASE);return false;
 }
 FlushInstructionCache(GetCurrentProcess(),page,stride*2);
 size_t writable=0;
 for(;writable<2;writable++)
  if(!VirtualProtect((void*)(base+gates[writable].site),5,PAGE_EXECUTE_READWRITE,&original[writable]))break;
 if(writable!=2){
  while(writable>0){
   --writable;
   VirtualProtect((void*)(base+gates[writable].site),5,original[writable],&ignored);
  }
  VirtualFree(page,0,MEM_RELEASE);return false;
 }
 for(size_t i=0;i<2;i++){
  const uintptr_t site=base+gates[i].site;
  const int32_t relative=(int32_t)((uintptr_t)(page+i*stride)-site-5);
  unsigned char replacement[]={0xe9,0,0,0,0};
  memcpy(replacement+1,&relative,sizeof(relative));
  memcpy((void*)site,replacement,sizeof(replacement));
  VirtualProtect((void*)site,5,original[i],&ignored);
  FlushInstructionCache(GetCurrentProcess(),(void*)site,5);
 }
 installed=true;
 return true;
}
}

extern "C" __declspec(dllexport) int pipe_validation_enable(void* L) {
 ILua b(L);if(!b.ctor)return 0;
 auto world=(char*)b.integer(b.data,1);
 auto pc=(char*)b.integer(b.data,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!explorerBuildSupported(base)||!world||!pc||*(void**)(world+0x38)||pc[0xf0]!=3
    ||((void*(*)(void*))(base+0x2300740))(pc)!=world){b.push(b.data,-1);return 1;}
 standaloneWorld=world;
 b.push(b.data,install(base)?1:-2);
 return 1;
}
