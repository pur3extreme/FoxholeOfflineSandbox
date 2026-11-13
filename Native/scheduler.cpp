#include "inventory-lua.h"
#include <atomic>
namespace {
void* mainLua=nullptr;
UINT_PTR timer=0;DWORD timerThread=0;bool pumping=false;
std::atomic<HHOOK> bootstrapHook{nullptr};std::atomic<bool> booting{false};std::atomic<int> error{0};
DWORD windowThread=0;HWND window=nullptr;
BOOL CALLBACK findWindow(HWND h,LPARAM){DWORD pid=0;auto thread=GetWindowThreadProcessId(h,&pid);wchar_t name[128]{};GetClassNameW(h,name,128);if(pid==GetCurrentProcessId()&&!wcscmp(name,L"UnrealWindow")){windowThread=thread;window=h;return FALSE;}return TRUE;}
void CALLBACK tick(HWND,UINT,UINT_PTR id,DWORD){
 if(id!=timer||pumping||!mainLua||GetCurrentThreadId()!=timerThread)return;
 KillTimer(nullptr,timer);timer=0;pumping=true;bool ok=true;
 try{
  ILua b(mainLua);
  auto call=(void(*)(void*,std::string_view,int,int))GetProcAddress(GetModuleHandleW(L"UE4SS.dll"),"?call_function@Lua@LuaMadeSimple@RC@@QEBAXV?$basic_string_view@DU?$char_traits@D@std@@@std@@HH@Z");
  if(b.ctor&&call)call(b.data,"FoxholeGameThreadPump",0,0);else ok=false;
 }catch(...){ok=false;error.store(-4);OutputDebugStringW(L"Foxhole sandbox scheduler stopped after a Lua bridge exception.");}
 pumping=false;if(ok)timer=SetTimer(nullptr,0,16,tick);
}
bool begin(){if(timer)return true;if(!mainLua||GetCurrentThreadId()!=windowThread)return false;timerThread=windowThread;timer=SetTimer(nullptr,0,16,tick);if(!timer)error.store(-2);return timer!=0;}
LRESULT CALLBACK bootstrap(int code,WPARAM w,LPARAM l){
 if(code>=0&&GetCurrentThreadId()==windowThread){begin();auto hook=bootstrapHook.exchange(nullptr);if(hook)UnhookWindowsHookEx(hook);}
 return CallNextHookEx(nullptr,code,w,l);
}
DWORD WINAPI waitForWindow(void*){
 // This worker never executes Lua or engine functions. It only installs a
 // one-shot sent-message hook; Unreal does not reliably deliver posted
 // messages through WH_GETMESSAGE. All Lua work stays on the window thread.
 for(int i=0;i<1200;++i){
  EnumWindows(findWindow,0);
  if(windowThread){
   HMODULE self=nullptr;GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)&bootstrap,&self);
   auto hook=SetWindowsHookExW(WH_CALLWNDPROC,bootstrap,self,windowThread);
   if(hook){
    bootstrapHook.store(hook);
    // Windows removes a thread's hooks when the installing thread exits.
    // Keep this Win32-only worker alive until the window thread consumes it.
    while(bootstrapHook.load()){
     if(!IsWindow(window)){auto stale=bootstrapHook.exchange(nullptr);if(stale)UnhookWindowsHookEx(stale);break;}
     SendNotifyMessageW(window,WM_NULL,0,0);Sleep(50);
    }
    if(timerThread){booting.store(false);return 0;}
   }
  }
  Sleep(50);
 }
 error.store(-3);booting.store(false);OutputDebugStringW(L"Foxhole sandbox scheduler could not locate its game window.");return 0;
}
}
extern "C" __declspec(dllexport) int explorer_runtime_prepare(void* L){ILua b(L);if(!b.ctor)return 0;mainLua=L;b.push(b.data,1);return 1;}
extern "C" __declspec(dllexport) int explorer_runtime_start(void* L){
 ILua b(L);if(!b.ctor)return 0;if(timer){b.push(b.data,1);return 1;}
 EnumWindows(findWindow,0);
 if(windowThread==GetCurrentThreadId()&&begin()){b.push(b.data,1);return 1;}
 bool expected=false;
 if(!bootstrapHook.load()&&booting.compare_exchange_strong(expected,true)){
  auto thread=CreateThread(nullptr,0,waitForWindow,nullptr,0,nullptr);
  if(!thread){booting.store(false);error.store(-5);b.push(b.data,-5);return 1;}CloseHandle(thread);
 }
 b.push(b.data,2);return 1;
}
extern "C" __declspec(dllexport) int explorer_runtime_status(void* L){ILua b(L);if(!b.ctor)return 0;b.push(b.data,timer?1:(booting.load()||bootstrapHook.load()?2:error.load()));b.push(b.data,timerThread);return 2;}
