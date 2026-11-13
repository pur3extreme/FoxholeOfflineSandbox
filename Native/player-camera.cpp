#include "inventory-lua.h"
#include "explorer-build.h"
#include <cmath>
#include <vector>
#include <atomic>
namespace{
void* update=nullptr;void* originalTick=nullptr;
unsigned char *activeWorld=nullptr,*activePC=nullptr,*activePawn=nullptr,*activeRig=nullptr;std::atomic<bool> enabled{false};
unsigned char* activeCamera=nullptr;std::atomic<bool> orbitAllowed{false};bool dragging=false;ULONGLONG nextMouseCheck=0;int tickCount=0,moveCount=0;float beforeYaw=0,requestedYaw=0,writtenYaw=0,resultYaw=0,targetYaw=0;
void* rotateFunction=nullptr;void* controlFunction=nullptr;int rotationOffset=-1,teleportOffset=-1,controlOffset=-1,controlRotationOffset=-1;
void(*process)(void*,void*,void*)=nullptr;
struct Rotation{float pitch,yaw,roll;};
Rotation rotationOf(unsigned char* component){Rotation value{};((void*(*)(void*,void*))(uintptr_t(GetModuleHandleW(nullptr))+0x1340910))(component+0x1c0,&value);return value;}
// Relative raw deltas only: screen position and cursor recentering are irrelevant.
HHOOK mouseHook=nullptr;std::atomic<long> rawX{0};std::atomic<int> rawEvents{0};DWORD inputThread=0;HWND inputWindow=nullptr;
LRESULT CALLBACK mouseMessages(int code,WPARAM removed,LPARAM data){
 if(code>=0&&removed==PM_REMOVE){
  auto msg=(MSG*)data;
  if(msg->message==WM_INPUT){
   RAWINPUT input{};UINT size=sizeof(input);
   if(GetRawInputData((HRAWINPUT)msg->lParam,RID_INPUT,&input,&size,sizeof(RAWINPUTHEADER))!=(UINT)-1&&input.header.dwType==RIM_TYPEMOUSE&&!(input.data.mouse.usFlags&MOUSE_MOVE_ABSOLUTE)){
    DWORD pid=0;GetWindowThreadProcessId(GetForegroundWindow(),&pid);
    if(enabled&&pid==GetCurrentProcessId()&&(GetAsyncKeyState(VK_MBUTTON)&0x8000)&&orbitAllowed){rawX+=input.data.mouse.lLastX;++rawEvents;}
   }
  }
 }
 return CallNextHookEx(nullptr,code,removed,data);
}
// Subscribe without NOLEGACY: ordinary game cursor/buttons keep their behavior.
// A message-only target keeps our raw events separate from Unreal's input path.
bool initializeMouse(){
 HMODULE self=nullptr;GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)&mouseMessages,&self);
 UINT count=0;if(GetRegisteredRawInputDevices(nullptr,&count,sizeof(RAWINPUTDEVICE))==(UINT)-1)return false;
 std::vector<RAWINPUTDEVICE> devices(count);
 if(count&&GetRegisteredRawInputDevices(devices.data(),&count,sizeof(RAWINPUTDEVICE))==(UINT)-1)return false;
 DWORD thread=GetCurrentThreadId();bool registered=false;
 for(auto& device:devices)if(device.usUsagePage==1&&device.usUsage==2){
  DWORD targetThread=device.hwndTarget?GetWindowThreadProcessId(device.hwndTarget,nullptr):thread;
  if(targetThread){thread=targetThread;registered=true;}
  break;
 }
 if(!registered){
  if(!inputWindow){
   WNDCLASSW cls{};cls.lpfnWndProc=DefWindowProcW;cls.hInstance=self;cls.lpszClassName=L"FoxholeSandboxOrbitInput18";
   if(!RegisterClassW(&cls)&&GetLastError()!=ERROR_CLASS_ALREADY_EXISTS)return false;
   inputWindow=CreateWindowExW(0,cls.lpszClassName,L"",0,0,0,0,0,HWND_MESSAGE,nullptr,self,nullptr);
   if(!inputWindow)return false;
  }
  RAWINPUTDEVICE mouse{1,2,RIDEV_INPUTSINK,inputWindow};
  if(!RegisterRawInputDevices(&mouse,1,sizeof(mouse)))return false;
 }
 if(mouseHook&&inputThread==thread)return true;
 auto hook=SetWindowsHookExW(WH_GETMESSAGE,mouseMessages,self,thread);
 if(!hook)return false;
 if(mouseHook)UnhookWindowsHookEx(mouseHook);
 mouseHook=hook;inputThread=thread;return true;
}
void orbit(unsigned char* rig){
 long dx=rawX.exchange(0);
 bool held=orbitAllowed&&(GetAsyncKeyState(VK_MBUTTON)&0x8000);
 if(held){
  auto now=GetTickCount64();
  // Unreal can remove or redirect its registration as loading finishes or
  // viewport focus changes. A live message hook alone does not receive raw input.
  if(!dragging||(!dx&&now>=nextMouseCheck)){
   DWORD pid=0;GetWindowThreadProcessId(GetForegroundWindow(),&pid);
   if(pid==GetCurrentProcessId())initializeMouse();
   nextMouseCheck=now+250;
  }else if(dx)nextMouseCheck=now+250;
 }
 dragging=held;
 if(dx&&orbitAllowed){
  ++moveCount;float degrees=float(dx)/9.f;targetYaw=std::remainder(targetYaw+degrees,360.f);
  // The rig stores its smoothed socket world position separately from heading.
  // Rotate that history about the pawn too, rather than lerping from the old arc.
  auto root=*(unsigned char**)(activePawn+0x130);
  if(root){
   float radians=degrees*0.017453292519943295f,c=std::cos(radians),s=std::sin(radians);
   float px=*(float*)(root+0x1d0),py=*(float*)(root+0x1d4);
   float x=*(float*)(rig+0x1fc)-px,y=*(float*)(rig+0x200)-py;
   *(float*)(rig+0x1fc)=px+c*x-s*y;*(float*)(rig+0x200)=py+s*x+c*y;
  }
 }
 Rotation value=rotationOf(rig);beforeYaw=value.yaw;requestedYaw=targetYaw;
 if(std::fabs(std::remainder(value.yaw-targetYaw,360.f))>0.001f){
  value.yaw=targetYaw;alignas(16) unsigned char params[1024]{};
  memcpy(params+rotationOffset,&value,sizeof(value));params[teleportOffset]=1;process(rig,rotateFunction,params);
 }
 writtenYaw=rotationOf(rig).yaw;
}
void syncControl(){
 // Native aim owns the character/controller heading while aiming. Camera
 // yaw remains independent; do not overwrite that heading with orbit yaw.
 if(GetAsyncKeyState(VK_RBUTTON)&0x8000)return;
 Rotation value=*(Rotation*)(activePC+controlRotationOffset);value.yaw=rotationOf(activeCamera).yaw;alignas(16) unsigned char params[1024]{};memcpy(params+controlOffset,&value,sizeof(value));process(activePC,controlFunction,params);}

bool localRig(unsigned char* rig){return enabled&&rig==activeRig&&activeWorld&&activePC&&activePawn&&!*(void**)(activeWorld+0x38)&&activePC[0xf0]==3&&activePawn[0xf0]==3&&*(void**)(activePC+0x248)==activePawn&&*(void**)(activePawn+0x258)==activePC&&!*(void**)(activePawn+0xa00);}
void tick(unsigned char* rig,float delta,int kind,void* function){
 ((void(*)(void*,float,int,void*))originalTick)(rig,delta,kind,function);
 if(localRig(rig)&&delta>0&&std::isfinite(delta)){++tickCount;orbit(rig);((void(*)(void*,float,bool))update)(rig,delta,(rig[0x1f4]&1)!=0);resultYaw=rotationOf(rig).yaw;syncControl();}else if(rig==activeRig)dragging=false;
}
bool install(uintptr_t base){
 if(originalTick)return true;auto fn=(unsigned char*)(base+0xab7e30);
 const unsigned char expected[]={0x40,0x53,0x48,0x83,0xec,0x30,0x0f,0x29,0x74,0x24,0x20,0x48,0x8b,0xd9};
 if(memcmp(fn,expected,14)){
  // Permit live replacement of our previous camera hook only.
  if(fn[0]!=0xff||fn[1]!=0x25||*(int*)(fn+2)!=0)return false;
  auto target=*(void**)(fn+6);MEMORY_BASIC_INFORMATION info{};
  if(!VirtualQuery(target,&info,sizeof(info)))return false;
  bool ours=false;for(auto name:{L"foxhole-player-camera-v17.dll",L"foxhole-player-camera-v16.dll",L"foxhole-player-camera-v14.dll",L"foxhole-player-camera-v13.dll",L"foxhole-player-camera-v5.dll"}){
   auto prior=GetModuleHandleW(name);if(prior&&info.AllocationBase==prior)ours=true;
  }
  if(!ours)return false;
  originalTick=target;DWORD old;if(!VirtualProtect(fn,14,PAGE_EXECUTE_READWRITE,&old))return false;auto hook=(void*)tick;memcpy(fn+6,&hook,8);DWORD ignored;VirtualProtect(fn,14,old,&ignored);FlushInstructionCache(GetCurrentProcess(),fn,14);return true;
 }
 auto code=(unsigned char*)VirtualAlloc(nullptr,64,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!code)return false;
 memcpy(code,expected,14);code[14]=0xff;code[15]=0x25;memset(code+16,0,4);auto target=fn+14;memcpy(code+20,&target,8);
 DWORD old;VirtualProtect(code,64,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,64);originalTick=code;
 VirtualProtect(fn,14,PAGE_EXECUTE_READWRITE,&old);fn[0]=0xff;fn[1]=0x25;memset(fn+2,0,4);auto hook=(void*)tick;memcpy(fn+6,&hook,8);DWORD ignored;VirtualProtect(fn,14,old,&ignored);FlushInstructionCache(GetCurrentProcess(),fn,14);return true;
}
bool initialize(uintptr_t base){
 if(update)return true;
 const unsigned char start[]={0x40,0x55,0x53,0x41,0x54};
 if(memcmp((void*)(base+0xab8b30),start,5))return false;
 auto code=(unsigned char*)VirtualAlloc(nullptr,128,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!code)return false;
 memcpy(code,(void*)(base+0xab8b30),29);
 code[29]=0x48;code[30]=0xb8;int32_t disp=*(int32_t*)(base+0xab8b50);uint64_t cookie=*(uint64_t*)(base+0xab8b54+disp);memcpy(code+31,&cookie,8);
 memcpy(code+39,(void*)(base+0xab8b54),27);
 code[66]=0xff;code[67]=0x25;memset(code+68,0,4);auto target=base+0xab8b97;memcpy(code+72,&target,8);
 DWORD old;VirtualProtect(code,128,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,128);update=code;return true;
}
}
extern "C" __declspec(dllexport) int native_camera_probe(void* L){
 ILua b(L);if(!b.ctor)return 0;auto w=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto pawn=(unsigned char*)b.integer(b.data,1);int mode=(int)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(mode==3){if(activePC==pc){enabled=false;dragging=false;rawX.store(0);}b.push(b.data,1);return 1;}
 if(mode==8){
  UINT count=0;GetRegisteredRawInputDevices(nullptr,&count,sizeof(RAWINPUTDEVICE));std::vector<RAWINPUTDEVICE> devices(count);
  if(count&&GetRegisteredRawInputDevices(devices.data(),&count,sizeof(RAWINPUTDEVICE))==(UINT)-1){b.push(b.data,-1);return 1;}
  b.push(b.data,count);for(auto& device:devices){b.push(b.data,device.usUsagePage);b.push(b.data,device.usUsage);b.push(b.data,device.dwFlags);b.push(b.data,(int64_t)device.hwndTarget);}return 1+4*count;
 }
 if(mode==7){b.push(b.data,tickCount);b.push(b.data,rawEvents);b.push(b.data,moveCount);b.push(b.data,orbitAllowed);b.push(b.data,int(beforeYaw*1000));b.push(b.data,int(requestedYaw*1000));b.push(b.data,int(writtenYaw*1000));b.push(b.data,int(resultYaw*1000));return 8;}
 if(mode==6){if(activePC==pc){orbitAllowed=pawn!=nullptr;if(!orbitAllowed){dragging=false;rawX.store(0);}}b.push(b.data,1);return 1;}
 bool onFoot=pc&&pawn&&*(void**)(pc+0x248)==pawn&&*(void**)(pawn+0x258)==pc&&!*(void**)(pawn+0xa00);
 bool occupiedProbe=mode==4&&pc&&pawn&&*(void**)(pawn+0xa00)==*(void**)(pc+0x248);
 if(!explorerBuildSupported(base)||!w||!pc||!pawn||*(void**)(w+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3||(!onFoot&&!occupiedProbe)){b.push(b.data,-1);return 1;}
 int rigOffset=b.at(pawn,L"CameraRigComponent");auto rig=rigOffset>=0?*(unsigned char**)(pawn+rigOffset):nullptr;int off=b.at(pawn,L"TopDownCameraComponent");auto camera=off>=0?*(unsigned char**)(pawn+off):nullptr;
 if(!rig||!camera||(*(uintptr_t**)rig)[0x320/8]!=base+0xab7e30||((void*(*)(void*))(base+0x22dc0f0))(pawn)!=w||!initialize(base)){b.push(b.data,-2);b.push(b.data,rigOffset);b.push(b.data,rig?(*(uintptr_t**)rig)[0x320/8]-base:0);b.push(b.data,off);return 4;}
 float before=*(float*)(camera+0x1d8);
 if(mode==2){
 auto ue=GetModuleHandleW(L"UE4SS.dll");auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
 process=(decltype(process))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
 if(!find||!process){b.push(b.data,-4);return 1;}
 rotateFunction=find(rig,L"K2_SetWorldRotation");controlFunction=find(pc,L"SetControlRotation");
 if(!rotateFunction||!controlFunction){b.push(b.data,-4);return 1;}
 rotationOffset=b.at(rotateFunction,L"NewRotation");teleportOffset=b.at(rotateFunction,L"bTeleport");controlOffset=b.at(controlFunction,L"NewRotation");controlRotationOffset=b.at(pc,L"ControlRotation");
 if(controlRotationOffset<0||rotationOffset<0||rotationOffset>900||teleportOffset<0||teleportOffset>1000||controlOffset<0||controlOffset>900){b.push(b.data,-4);return 1;}
 if(!install(base)){b.push(b.data,-3);return 1;}activeWorld=w;activePC=pc;activePawn=pawn;activeRig=rig;activeCamera=camera;enabled=true;orbitAllowed=true;dragging=false;targetYaw=rotationOf(rig).yaw;}
 if(mode==1||mode==2||mode==4)((void(*)(void*,float,bool))update)(rig,0.016f,(rig[0x1f4]&1)!=0);
 b.push(b.data,1);b.push(b.data,(int64_t)std::lround(before));b.push(b.data,(int64_t)std::lround(*(float*)(camera+0x1d8)));return 3;
}

