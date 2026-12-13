// Prepare a gunner mount's aim state at the moment the right button goes down.
// The mod's key bindings run on a later scheduler pass, after the game has
// already started (or failed to start) the aim for that press, so a single
// click often did not aim and a double click was needed. A message hook on the
// game thread sees WM_RBUTTONDOWN before Unreal processes it.
// Lua arms the current gunner mount every few frames (0 disarms).
#include "inventory-lua.h"
#include "explorer-build.h"
#include <atomic>
#include <limits>
#include <cstring>
namespace{
std::atomic<unsigned char*> armedMount{nullptr};
unsigned char* armedCharacter=nullptr;
HHOOK hook=nullptr;DWORD hookThread=0;uintptr_t base=0;
std::atomic<int> prepared{0},presses{0};
bool signatures(){
 const unsigned char support[]={0x40,0x53,0x48,0x83,0xec,0x20,0x48,0x81,0xc1,0xf0,0x07,0,0};
 const unsigned char initialize[]={0x48,0x81,0xec,0x88,0,0,0,0xf3,0x0f,0x10,0x29};
 return !memcmp((void*)(base+0xab1fc0),support,sizeof(support))
  &&!memcmp((void*)(base+0xa3b600),initialize,sizeof(initialize));
}
// Same steps as vehicle_prepare_gunner_aim: initialize only an unset state.
void prepare(unsigned char* mount){
 if(!mount||*(void**)(mount+0xa0)!=armedCharacter||!(mount[0x819]&1))return;
 auto support=((void*(*)(void*))(base+0xab1fc0))(mount);
 const int index=(int)*(int8_t*)(mount+0x818);
 if(!support||index<0||index>31)return;
 auto sv=*(uintptr_t**)support;
 auto state=((float*(*)(void*,int))sv[0x18/8])(support,index);
 const float unset=(std::numeric_limits<float>::max)();
 if(!state||state[0]!=unset||state[1]!=unset)return;
 uint64_t angles=0;
 ((void*(*)(void*,void*,int))sv[0x10/8])(support,&angles,index);
 ((bool(*)(void*,uint64_t))(base+0xa3b600))(state,angles);
 ++prepared;
}
LRESULT CALLBACK messages(int code,WPARAM removed,LPARAM data){
 if(code>=0&&removed==PM_REMOVE){
  auto msg=(MSG*)data;
  if(msg->message==WM_RBUTTONDOWN||msg->message==WM_RBUTTONDBLCLK){
   ++presses;
   auto mount=armedMount.load();
   if(mount)prepare(mount);
  }
 }
 return CallNextHookEx(nullptr,code,removed,data);
}
}
// gunner_aim_arm(mountAddress, characterAddress): call on the game thread.
extern "C" __declspec(dllexport) int gunner_aim_arm(void* L){
 ILua b(L);if(!b.ctor)return 0;
 auto mount=(unsigned char*)b.integer(b.data,1);auto character=(unsigned char*)b.integer(b.data,1);
 base=(uintptr_t)GetModuleHandleW(nullptr);
 if(explorerBuildId()==ExplorerBuildUnknown||!signatures()){b.push(b.data,-1);return 1;}
 if(!hook||hookThread!=GetCurrentThreadId()){
  HMODULE self=nullptr;GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)&messages,&self);
  auto installed=SetWindowsHookExW(WH_GETMESSAGE,messages,self,GetCurrentThreadId());
  if(!installed){b.push(b.data,-2);return 1;}
  if(hook)UnhookWindowsHookEx(hook);
  hook=installed;hookThread=GetCurrentThreadId();
 }
 armedCharacter=character;armedMount.store(mount&&character?mount:nullptr);
 b.push(b.data,1);b.push(b.data,presses.load());b.push(b.data,prepared.load());return 3;
}
