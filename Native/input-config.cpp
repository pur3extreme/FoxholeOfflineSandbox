#include "inventory-lua.h"
#include "explorer-build.h"
#include <tlhelp32.h>
#include <atomic>
namespace {
struct Binding{int key;int modifiers;};Binding keys[256];bool initialized=false;
std::atomic<bool> consoleOpen{false};
SHORT WINAPI configured(int key){
 if(consoleOpen.load(std::memory_order_relaxed))return 0;
 if(key<0||key>255)return 0;auto b=keys[key];if(!b.key)return 0;
 if((b.modifiers&1)&&!(GetAsyncKeyState(VK_CONTROL)&0x8000))return 0;
 if((b.modifiers&2)&&!(GetAsyncKeyState(VK_SHIFT)&0x8000))return 0;
 if((b.modifiers&4)&&!(GetAsyncKeyState(VK_MENU)&0x8000))return 0;
 return GetAsyncKeyState(b.key);
}
void initialize(){if(initialized)return;for(int i=0;i<256;++i)keys[i]={i,0};initialized=true;}
int patch(){
 int count=0;auto snapshot=CreateToolhelp32Snapshot(TH32CS_SNAPMODULE,GetCurrentProcessId());if(snapshot==INVALID_HANDLE_VALUE)return -1;
 MODULEENTRY32W m{};m.dwSize=sizeof(m);
 for(bool ok=Module32FirstW(snapshot,&m);ok;ok=Module32NextW(snapshot,&m)){
  std::wstring name=m.szModule;
  if(name.rfind(L"foxhole-",0)!=0||name.rfind(L"foxhole-input-config-",0)==0||name==L"foxhole-vehicle-v19-r5.dll"||name==L"foxhole-vehicle-v22-r5.dll")continue;
  auto base=(unsigned char*)m.modBaseAddr;auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
  auto imports=nt->OptionalHeader.DataDirectory[IMAGE_DIRECTORY_ENTRY_IMPORT];if(!imports.VirtualAddress)continue;
  for(auto d=(IMAGE_IMPORT_DESCRIPTOR*)(base+imports.VirtualAddress);d->Name;++d){
   if(!d->OriginalFirstThunk)continue;auto names=(IMAGE_THUNK_DATA64*)(base+d->OriginalFirstThunk);auto slots=(IMAGE_THUNK_DATA64*)(base+d->FirstThunk);
   for(int i=0;names[i].u1.AddressOfData;++i){if(IMAGE_SNAP_BY_ORDINAL64(names[i].u1.Ordinal))continue;
    auto import=(IMAGE_IMPORT_BY_NAME*)(base+names[i].u1.AddressOfData);
    if(strcmp((char*)import->Name,"GetAsyncKeyState"))continue;
    if(slots[i].u1.Function==(uintptr_t)configured)continue;
    DWORD prior;if(VirtualProtect(&slots[i].u1.Function,8,PAGE_READWRITE,&prior)){InterlockedExchangePointer((PVOID volatile*)&slots[i].u1.Function,(void*)configured);VirtualProtect(&slots[i].u1.Function,8,prior,&prior);++count;}
   }
  }
 }
 CloseHandle(snapshot);return count;
}
}
extern "C" __declspec(dllexport) int input_config_set(void* L){ILua b(L);if(!b.ctor)return 0;initialize();int logical=(int)b.integer(b.data,1),physical=(int)b.integer(b.data,1),mask=(int)b.integer(b.data,1);if(logical>=0&&logical<256&&physical>=0&&physical<256)keys[logical]={physical,mask};return 0;}
extern "C" __declspec(dllexport) int input_config_patch(void* L){ILua b(L);if(!b.ctor)return 0;initialize();b.push(b.data,patch());return 1;}
extern "C" __declspec(dllexport) int input_physical_state(void* L){ILua b(L);if(!b.ctor)return 0;int key=(int)b.integer(b.data,1);DWORD pid=0;GetWindowThreadProcessId(GetForegroundWindow(),&pid);SHORT state=key>0&&key<256&&pid==GetCurrentProcessId()?GetAsyncKeyState(key):0;b.push(b.data,((state&0x8000)?2:0)|((state&1)?1:0));return 1;}
extern "C" __declspec(dllexport) int input_console_active(void* L){
 ILua b(L);if(!b.ctor)return 0;
 auto console=reinterpret_cast<const unsigned char*>(b.integer(b.data,1));
 static const bool supported=explorerBuildSupported(reinterpret_cast<uintptr_t>(GetModuleHandleW(nullptr)));
 // UConsole::InputKey treats the FName at +0xd8 as inactive when it is None.
 uint64_t state=0;
 if(supported&&console)memcpy(&state,console+0xd8,sizeof(state));
 consoleOpen.store(state!=0,std::memory_order_relaxed);
 b.push(b.data,state!=0?1:0);return 1;
}
