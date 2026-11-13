#include "inventory-lua.h"
namespace {
HHOOK hook=nullptr;unsigned owners=0;int layoutWheel=0,cameraWheel=0,vehicleWheel=0;
int zoomKey=0,zoomModifiers=0;
bool held(int key,WPARAM wheel){
 switch(key){
  case VK_CONTROL:return (wheel&MK_CONTROL)!=0;
  case VK_SHIFT:return (wheel&MK_SHIFT)!=0;
  case VK_MBUTTON:return (wheel&MK_MBUTTON)!=0;
  case VK_LBUTTON:return (wheel&MK_LBUTTON)!=0;
  case VK_RBUTTON:return (wheel&MK_RBUTTON)!=0;
  default:return (GetKeyState(key)&0x8000)!=0;
 }
}
bool zoom(WPARAM wheel){
 return zoomKey&&held(zoomKey,wheel)&&(!(zoomModifiers&1)||held(VK_CONTROL,wheel))
  &&(!(zoomModifiers&2)||held(VK_SHIFT,wheel))&&(!(zoomModifiers&4)||held(VK_MENU,wheel));
}
bool routeWheel(WPARAM wheel){
 int delta=(short)HIWORD(wheel);
 // Layout height has priority over detached height, then vehicle zoom.
 if((owners&1)&&(!(owners&2)||held(VK_CONTROL,wheel)))layoutWheel+=delta;
 else if(owners&2)cameraWheel+=delta;
 else if((owners&4)&&zoom(wheel))vehicleWheel+=delta;
 else return false;
 return true;
}
LRESULT CALLBACK capture(int code,WPARAM removed,LPARAM data){
 if(code>=0&&removed==PM_REMOVE&&owners){
  auto message=(MSG*)data;DWORD pid=0;GetWindowThreadProcessId(GetForegroundWindow(),&pid);
  if(pid==GetCurrentProcessId()&&message->message==WM_MOUSEWHEEL){
   // Leave unmodified wheel messages available for native throttle.
   if(routeWheel(message->wParam)){message->message=WM_NULL;message->wParam=0;message->lParam=0;}
  }else if(message->message==WM_KILLFOCUS)layoutWheel=cameraWheel=vehicleWheel=0;
 }
 return CallNextHookEx(hook,code,removed,data);
}
int enable(void* L,unsigned owner){
 ILua b(L);if(!b.ctor)return 0;bool active=b.integer(b.data,1)!=0;
 if(owner==4){zoomKey=active?(int)b.integer(b.data,1):0;zoomModifiers=active?(int)b.integer(b.data,1):0;}
 if(active){if(!hook)hook=SetWindowsHookExW(WH_GETMESSAGE,capture,nullptr,GetCurrentThreadId());if(!hook){b.push(b.data,0);return 1;}owners|=owner;}
 else owners&=~owner;
 if(owner==1){layoutWheel=0;cameraWheel=0;vehicleWheel=0;}
 else if(owner==2)cameraWheel=0;
 else vehicleWheel=0;
 if(!owners&&hook){UnhookWindowsHookEx(hook);hook=nullptr;}
 b.push(b.data,1);return 1;
}
}
extern "C" __declspec(dllexport) int layout_input(void* L){return enable(L,1);}
extern "C" __declspec(dllexport) int free_camera_scroll(void* L){return enable(L,2);}
extern "C" __declspec(dllexport) int vehicle_zoom_scroll(void* L){return enable(L,4);}
extern "C" __declspec(dllexport) int layout_wheel(void* L){ILua b(L);if(!b.ctor)return 0;int delta=layoutWheel;layoutWheel=0;b.push(b.data,delta);return 1;}
extern "C" __declspec(dllexport) int free_camera_wheel(void* L){ILua b(L);if(!b.ctor)return 0;int delta=cameraWheel;cameraWheel=0;b.push(b.data,delta);return 1;}
extern "C" __declspec(dllexport) int vehicle_zoom_wheel(void* L){ILua b(L);if(!b.ctor)return 0;int delta=vehicleWheel;vehicleWheel=0;b.push(b.data,delta);return 1;}
