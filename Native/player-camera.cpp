#include "inventory-lua.h"
#include "explorer-build.h"
#include <cmath>
#include <vector>
#include <atomic>
#include <cstdio>
#include <cwchar>
namespace{
void* update=nullptr;void* originalTick=nullptr;bool vehicleMode=false;unsigned char* activeCharacter=nullptr;
unsigned char *activeWorld=nullptr,*activePC=nullptr,*activePawn=nullptr,*activeRig=nullptr;std::atomic<bool> enabled{false};
unsigned char* activeCamera=nullptr;std::atomic<bool> orbitAllowed{false};bool dragging=false;ULONGLONG nextMouseCheck=0;int tickCount=0,moveCount=0;float beforeYaw=0,requestedYaw=0,writtenYaw=0,resultYaw=0,targetYaw=0;
void* locationFunction=nullptr;int locationOffset=-1,locationTeleportOffset=-1;
void* rotateFunction=nullptr;void* controlFunction=nullptr;int rotationOffset=-1,teleportOffset=-1,controlOffset=-1,controlRotationOffset=-1;
void(*process)(void*,void*,void*)=nullptr;
struct Rotation{float pitch,yaw,roll;};
Rotation rotationOf(unsigned char* component){Rotation value{};((void*(*)(void*,void*))(uintptr_t(GetModuleHandleW(nullptr))+0x13648a0))(component+0x1c0,&value);return value;}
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
// The rig also leans toward the normalized cursor position that the pawn tick
// publishes (NormalizedAimCurve). During a middle-drag orbit the same mouse
// motion would move the cursor, so the view both turned and panned toward the
// cursor in screen space. Pin the cursor for the drag; raw deltas still flow.
float tickStartYaw=0,ownedYaw=0,preOriginalYaw=0;
// Vehicle rig update itself carries part of a heading change into the
// smoothed camera position (measured ~18% at default zoom). Rotate history by
// the remainder, and re-measure the carried share on every orbit frame.
// Mode 11 switches vehicle orbit to heading-only (the game moves position).
bool gameOnlyOrbit=false;
float orbitCarry=0.177f,orbitDegrees=0,orbitAngle=0,orbitOffset=0;long lastDx=0;bool cursorPinned=false;RECT savedClip{};
void releaseCursor(){if(cursorPinned){ClipCursor(&savedClip);cursorPinned=false;}}
void pinCursor(bool held){
 DWORD pid=0;GetWindowThreadProcessId(GetForegroundWindow(),&pid);
 bool ours=pid==GetCurrentProcessId();
 if(!held||!ours){releaseCursor();return;}
 if(cursorPinned)return;
 POINT p{};if(!GetCursorPos(&p)||!GetClipCursor(&savedClip))return;
 RECT pin{p.x,p.y,p.x+1,p.y+1};if(ClipCursor(&pin))cursorPinned=true;
}
// Raw mouse deltas arrive in uneven per-frame batches (frames alternate
// ~17/40 ms), which turned a steady drag into 12/1/12/1 degree steps. Feed the
// drag through a short exponential follow so heading turns evenly.
float pendingDegrees=0;
void orbit(unsigned char* rig,float delta){
 long dx=rawX.exchange(0);lastDx=dx;
 bool held=orbitAllowed&&(GetAsyncKeyState(VK_MBUTTON)&0x8000);
 pinCursor(held);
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
 // Orbit is a delta on the rig's current heading. Native aiming (vehicles and
 // aircraft) also turns the rig; holding a separate target yaw and restoring
 // it every tick made the two fight and the view vibrate while aiming.
 targetYaw=rotationOf(rig).yaw;
 // In a vehicle something outside the rig update also turns the rig before
 // our tick each frame (correlated with that frame's delta). The player owns
 // vehicle camera heading: only middle-mouse orbit changes it.
 if(vehicleMode)targetYaw=ownedYaw;
 if(!orbitAllowed)pendingDegrees=0;
 else pendingDegrees+=float(dx)/9.f;
 float degrees=pendingDegrees*(1.f-std::exp(-delta*22.f));
 if(std::fabs(pendingDegrees)<0.02f)degrees=pendingDegrees;
 pendingDegrees-=degrees;
 if(std::fabs(degrees)>0.0001f&&orbitAllowed){
  if(dx)++moveCount;targetYaw=std::remainder(targetYaw+degrees,360.f);if(vehicleMode)ownedYaw=targetYaw;
  // The rig stores its smoothed socket world position separately from heading.
  // Rotate history about the actual rig pivot. Aircraft rigs have a native
  // local offset from their root; using the actor origin introduces a second orbit.
  // rig+0x1fc is the smoothed camera position itself. Vehicle rigs sit at a
  // local offset from the actor root, so orbit about the rig's own location;
  // leaving it unrotated made the camera lag around a stale point and stutter.
  auto root=vehicleMode?nullptr:*(unsigned char**)(activePawn+0x130);
  if(vehicleMode)orbitDegrees=degrees;
  if(root){
   float applied=vehicleMode?degrees*(1.f-orbitCarry):degrees;
   float radians=applied*0.017453292519943295f,c=std::cos(radians),s=std::sin(radians);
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
 // Vehicle steering owns control rotation. Orbit must not steer the hull.
 if(vehicleMode)return;
 // Native aim owns the character/controller heading while aiming. Camera
 // yaw remains independent; do not overwrite that heading with orbit yaw.
 if(GetAsyncKeyState(VK_RBUTTON)&0x8000)return;
 Rotation value=*(Rotation*)(activePC+controlRotationOffset);value.yaw=rotationOf(activeCamera).yaw;alignas(16) unsigned char params[1024]{};memcpy(params+controlOffset,&value,sizeof(value));process(activePC,controlFunction,params);}

bool localRig(unsigned char* rig){
 if(!enabled||rig!=activeRig||!activeWorld||!activePC||!activePawn||*(void**)(activeWorld+0x38)||activePC[0xf0]!=3||activePawn[0xf0]!=3)return false;
 if(vehicleMode){
  // Driver seats possess the vehicle; other seats possess the seated character.
  bool driving=*(void**)(activePC+0x248)==activePawn&&*(void**)(activePawn+0x258)==activePC;
  bool riding=activeCharacter&&*(void**)(activePC+0x248)==activeCharacter&&*(void**)(activeCharacter+0x258)==activePC;
  return (driving||riding)&&activeCharacter&&*(void**)(activeCharacter+0xa00)==activePawn;
 }
 if(*(void**)(activePC+0x248)!=activePawn||*(void**)(activePawn+0x258)!=activePC)return false;
 return !*(void**)(activePawn+0xa00);
}
// Diagnostic ring of per-tick rig state, dumped by mode 10.
struct TickRecord{int tick;float delta,yaw,pitch,rx,ry,rz,hx,hy,hz,cx,cy,cz,ox,oy,oz,oyaw,ax,ay,sy,py;int dx,btn;};
TickRecord records[8192];int recordCount=0;
float* f32(unsigned char* p,int o){return (float*)(p+o);}
void record(unsigned char* rig,float delta){
 auto& r=records[recordCount++%8192];Rotation v=rotationOf(rig);auto root=*(unsigned char**)(activePawn+0x130);
 r={tickCount,delta,v.yaw,v.pitch,*f32(rig,0x1d0),*f32(rig,0x1d4),*f32(rig,0x1d8),*f32(rig,0x1fc),*f32(rig,0x200),*f32(rig,0x204),
  *f32(activeCamera,0x1d0),*f32(activeCamera,0x1d4),*f32(activeCamera,0x1d8),root?*f32(root,0x1d0):0,root?*f32(root,0x1d4):0,root?*f32(root,0x1d8):0,
  root?rotationOf(root).yaw:0,vehicleMode?*f32(activePawn,0xeb8):0,vehicleMode?*f32(activePawn,0xebc):0,tickStartYaw,preOriginalYaw,(int)lastDx,((GetAsyncKeyState(VK_RBUTTON)&0x8000)?1:0)|((GetAsyncKeyState(VK_MBUTTON)&0x8000)?2:0)};
}
bool dumpRecords(){
 wchar_t path[MAX_PATH];HMODULE self=nullptr;GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)&dumpRecords,&self);
 GetModuleFileNameW(self,path,MAX_PATH);auto slash=wcsrchr(path,L'\\');if(!slash)return false;wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"camera-ticks.csv");
 FILE* f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return false;
 fprintf(f,"tick,delta,yaw,pitch,rx,ry,rz,hx,hy,hz,cx,cy,cz,ox,oy,oz,oyaw,ax,ay,sy,py,dx,btn\n");
 int n=recordCount<8192?recordCount:8192;
 for(int i=recordCount-n;i<recordCount;++i){auto& r=records[i%8192];fprintf(f,"%d,%.4f,%.3f,%.3f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,%.3f,%.4f,%.4f,%.3f,%.3f,%d,%d\n",r.tick,r.delta,r.yaw,r.pitch,r.rx,r.ry,r.rz,r.hx,r.hy,r.hz,r.cx,r.cy,r.cz,r.ox,r.oy,r.oz,r.oyaw,r.ax,r.ay,r.sy,r.py,r.dx,r.btn);}
 fclose(f);return true;
}
// The rig update turns the camera (aim spin velocity at rig+0x220) in its
// world transform only. The rig uses absolute rotation, so the next parent
// move (an aircraft's physics every frame) rebuilt the transform from the
// stale relative rotation: the view snapped back, then turned again by a
// delta-time-sized step, vibrating between the two. Store the result.
void persistRotation(unsigned char* rig){
 Rotation value=rotationOf(rig);alignas(16) unsigned char params[1024]{};
 memcpy(params+rotationOffset,&value,sizeof(value));params[teleportOffset]=1;process(rig,rotateFunction,params);
}
// SimVehicle::Tick publishes the normalized cursor (the camera lean input) only
// through the vehicle's own controller, so non-driver seats never lean. Do the
// same two calls with the player's controller. Their targets are read from the
// game's own publishing site; both must be plain rel32 calls.
void* cursorPosition=nullptr;void* cursorNormalize=nullptr;bool cursorResolved=false;
void feedCursor(){
 if(!cursorResolved){
  cursorResolved=true;auto exe=(uintptr_t)GetModuleHandleW(nullptr);
  auto site=(unsigned char*)(exe+0xdb5d51);
  if(site[0x27]==0xe8&&site[0x3d]==0xe8){
   cursorPosition=site+0x2c+*(int32_t*)(site+0x28);cursorNormalize=site+0x42+*(int32_t*)(site+0x3e);
  }
 }
 if(!cursorPosition||!cursorNormalize)return;
 alignas(16) float position[4]{};alignas(16) float result[4]{};
 if(!((bool(*)(void*,void*))cursorPosition)(activePC,position))return;
 uint64_t packed;memcpy(&packed,position,8);
 auto normalized=(float*)((void*(*)(void*,void*,uint64_t))cursorNormalize)(result,activePC,packed);
 if(normalized)memcpy(activePawn+0xeb8,normalized,8);
}
void tick(unsigned char* rig,float delta,int kind,void* function){
 if(enabled&&rig==activeRig)preOriginalYaw=rotationOf(rig).yaw;
 ((void(*)(void*,float,int,void*))originalTick)(rig,delta,kind,function);
 if(localRig(rig)&&delta>0&&std::isfinite(delta)){++tickCount;tickStartYaw=rotationOf(rig).yaw;
  if(vehicleMode&&*(void**)(activePC+0x248)!=activePawn)feedCursor();
  if(vehicleMode){float x=*(float*)(rig+0x1fc)-*(float*)(rig+0x1d0),y=*(float*)(rig+0x200)-*(float*)(rig+0x1d4);
   orbitOffset=std::remainder(std::atan2(y,x)*57.29578f-(ownedYaw+180.f),360.f);}
  orbit(rig,delta);
  // The rig's aim spin is a feedback step, yaw += gain*velocity*dt, that lands
  // exactly on its target at 1/60 s. Longer frames overshoot in proportion
  // (dt-1/60) and uneven 17/33 ms frames made the view vibrate between two
  // headings. Sub-step to at most 1/60 s so each step stays stable.
  int steps=(int)std::ceil(delta*60.f-0.01f);if(steps<1)steps=1;if(steps>8)steps=8;
  float heldYaw=vehicleMode?ownedYaw:rotationOf(rig).yaw;
  // The rig reads its owner's controller (pawn+0x258) for the cursor lean and
  // gets none for a vehicle the player only rides in. Lend it ours for the update.
  void** owner=(void**)(activePawn+0x258);void* ownerController=*owner;
  bool lend=vehicleMode&&!ownerController;
  if(lend)*owner=activePC;
  for(int step=0;step<steps;++step)((void(*)(void*,float,bool))update)(rig,delta/steps,(rig[0x1f4]&1)!=0);
  if(lend)*owner=ownerController;
  // Keep the smoothed camera position at the same bearing from the rig,
  // relative to the heading, that it had before this orbit step. The native
  // smoothing otherwise lets it trail the turn and slide back afterwards,
  // which reads as orbiting around the wrong point.
  if(vehicleMode&&!gameOnlyOrbit&&std::fabs(orbitDegrees)>0.0001f){
   float rx=*(float*)(rig+0x1d0),ry=*(float*)(rig+0x1d4);
   float x=*(float*)(rig+0x1fc)-rx,y=*(float*)(rig+0x200)-ry,dist=std::sqrt(x*x+y*y);
   float bearing=(ownedYaw+180.f+orbitOffset)*0.017453292519943295f;
   *(float*)(rig+0x1fc)=rx+dist*std::cos(bearing);*(float*)(rig+0x200)=ry+dist*std::sin(bearing);
   // The update already placed the camera from the old position, so it showed
   // one frame behind the heading. The camera sits at that smoothed position;
   // move it there now.
   if(locationFunction){float at[3]={*(float*)(rig+0x1fc),*(float*)(rig+0x200),*(float*)(rig+0x204)};
    alignas(16) unsigned char params[1024]{};memcpy(params+locationOffset,at,sizeof(at));params[locationTeleportOffset]=1;process(activeCamera,locationFunction,params);}
  }
  orbitDegrees=0;
  // Aircraft rigs also auto-turn toward a heading derived from the aim point
  // under the cursor. Turning the camera moves that point, so the target
  // chases the camera and the view oscillates. Keep vehicle heading under the
  // player's control (middle-mouse orbit); pitch and position stay native.
  if(vehicleMode){Rotation value=rotationOf(rig);if(std::fabs(std::remainder(value.yaw-heldYaw,360.f))>0.001f){
   value.yaw=heldYaw;alignas(16) unsigned char params[1024]{};memcpy(params+rotationOffset,&value,sizeof(value));params[teleportOffset]=1;process(rig,rotateFunction,params);}}resultYaw=rotationOf(rig).yaw;record(rig,delta);syncControl();}else if(rig==activeRig){dragging=false;releaseCursor();}
}
bool install(uintptr_t base){
 if(originalTick)return true;auto fn=(unsigned char*)(base+0xac53e0);
 const unsigned char expected[]={0x40,0x53,0x48,0x83,0xec,0x30,0x0f,0x29,0x74,0x24,0x20,0x48,0x8b,0xd9};
 if(memcmp(fn,expected,14)){
  // Permit live replacement of our previous camera hook only.
  if(fn[0]!=0xff||fn[1]!=0x25||*(int*)(fn+2)!=0)return false;
  auto target=*(void**)(fn+6);MEMORY_BASIC_INFORMATION info{};
  if(!VirtualQuery(target,&info,sizeof(info)))return false;
  wchar_t owner[MAX_PATH]{};GetModuleFileNameW((HMODULE)info.AllocationBase,owner,MAX_PATH);
  auto leaf=wcsrchr(owner,L'\\');bool ours=leaf&&!wcsncmp(leaf+1,L"foxhole-player-camera-",22);
  if(!ours)return false;
  originalTick=target;DWORD old;if(!VirtualProtect(fn,14,PAGE_EXECUTE_READWRITE,&old))return false;auto hook=(void*)tick;memcpy(fn+6,&hook,8);DWORD ignored;VirtualProtect(fn,14,old,&ignored);FlushInstructionCache(GetCurrentProcess(),fn,14);return true;
 }
 auto code=(unsigned char*)VirtualAlloc(nullptr,64,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!code)return false;
 memcpy(code,expected,14);code[14]=0xff;code[15]=0x25;memset(code+16,0,4);auto target=fn+14;memcpy(code+20,&target,8);
 DWORD old;VirtualProtect(code,64,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,64);originalTick=code;
 VirtualProtect(fn,14,PAGE_EXECUTE_READWRITE,&old);fn[0]=0xff;fn[1]=0x25;memset(fn+2,0,4);auto hook=(void*)tick;memcpy(fn+6,&hook,8);DWORD ignored;VirtualProtect(fn,14,old,&ignored);FlushInstructionCache(GetCurrentProcess(),fn,14);return true;
}
// Aircraft rigs turn toward the aim while the owner's aim flag is set
// (AirVehicle +0x1920 bit 0x20). The turn also swings the smoothed camera
// position around the rig, so holding heading afterwards left the view
// circling and snapping. Vehicle camera heading belongs to the player: skip
// that block (je -> jmp) in the rig update. Bytes are verified first.
bool aimTurnPatched=false;
bool patchAimTurn(uintptr_t base){
 if(aimTurnPatched)return true;
 auto at=(unsigned char*)(base+0xac64e0);
 const unsigned char expected[]={0xf6,0x87,0x20,0x19,0,0,0x20,0x0f,0x84,0xdd,0x03,0,0};
 const unsigned char done[]={0xe9,0xde,0x03,0,0,0x90};
 if(!memcmp(at+7,done,6)){aimTurnPatched=true;return true;}
 if(memcmp(at,expected,13))return false;
 DWORD old;if(!VirtualProtect(at+7,6,PAGE_EXECUTE_READWRITE,&old))return false;
 memcpy(at+7,done,6);DWORD ignored;VirtualProtect(at+7,6,old,&ignored);FlushInstructionCache(GetCurrentProcess(),at+7,6);
 aimTurnPatched=true;return true;
}
bool initialize(uintptr_t base){
 if(update)return true;
 const unsigned char start[]={0x40,0x55,0x53,0x41,0x54};
 if(memcmp((void*)(base+0xac5f20),start,5))return false;
 auto code=(unsigned char*)VirtualAlloc(nullptr,128,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);if(!code)return false;
 memcpy(code,(void*)(base+0xac5f20),29);
 code[29]=0x48;code[30]=0xb8;int32_t disp=*(int32_t*)(base+0xac5f40);uint64_t cookie=*(uint64_t*)(base+0xac5f44+disp);memcpy(code+31,&cookie,8);
 memcpy(code+39,(void*)(base+0xac5f44),27);
 code[66]=0xff;code[67]=0x25;memset(code+68,0,4);auto target=base+0xac5f87;memcpy(code+72,&target,8);
 DWORD old;VirtualProtect(code,128,PAGE_EXECUTE_READ,&old);FlushInstructionCache(GetCurrentProcess(),code,128);update=code;return true;
}
}
extern "C" __declspec(dllexport) int native_camera_probe(void* L){
 ILua b(L);if(!b.ctor)return 0;auto w=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto pawn=(unsigned char*)b.integer(b.data,1);int mode=(int)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(mode==3){if(activePC==pc){enabled=false;dragging=false;rawX.store(0);releaseCursor();}b.push(b.data,1);return 1;}
 if(mode==8){
  UINT count=0;GetRegisteredRawInputDevices(nullptr,&count,sizeof(RAWINPUTDEVICE));std::vector<RAWINPUTDEVICE> devices(count);
  if(count&&GetRegisteredRawInputDevices(devices.data(),&count,sizeof(RAWINPUTDEVICE))==(UINT)-1){b.push(b.data,-1);return 1;}
  b.push(b.data,count);for(auto& device:devices){b.push(b.data,device.usUsagePage);b.push(b.data,device.usUsage);b.push(b.data,device.dwFlags);b.push(b.data,(int64_t)device.hwndTarget);}return 1+4*count;
 }
 if(mode==11){gameOnlyOrbit=pawn!=nullptr;b.push(b.data,gameOnlyOrbit?1:0);return 1;}
 if(mode==10){b.push(b.data,dumpRecords()?recordCount:-1);return 1;}
 if(mode==7){b.push(b.data,tickCount);b.push(b.data,rawEvents);b.push(b.data,moveCount);b.push(b.data,orbitAllowed);b.push(b.data,int(beforeYaw*1000));b.push(b.data,int(requestedYaw*1000));b.push(b.data,int(writtenYaw*1000));b.push(b.data,int(resultYaw*1000));return 8;}
 if(mode==6){if(activePC==pc){orbitAllowed=pawn!=nullptr;if(!orbitAllowed){dragging=false;rawX.store(0);releaseCursor();}}b.push(b.data,1);return 1;}
 auto vehicleCamera=mode==9?(unsigned char*)b.integer(b.data,1):nullptr;
 auto vehicleCharacter=mode==9?(unsigned char*)b.integer(b.data,1):nullptr;
 bool occupiedAircraft=mode==9&&pc&&pawn&&vehicleCamera&&vehicleCharacter&&((*(void**)(pc+0x248)==pawn&&*(void**)(pawn+0x258)==pc)||(*(void**)(pc+0x248)==vehicleCharacter&&*(void**)(vehicleCharacter+0x258)==pc))&&*(void**)(vehicleCharacter+0xa00)==pawn&&(*(void**)(vehicleCamera+0xa0)==pawn||*(void**)(vehicleCamera+0xa0)==vehicleCharacter);
 bool onFoot=mode!=9&&pc&&pawn&&*(void**)(pc+0x248)==pawn&&*(void**)(pawn+0x258)==pc&&!*(void**)(pawn+0xa00);
 bool occupiedProbe=mode==4&&pc&&pawn&&*(void**)(pawn+0xa00)==*(void**)(pc+0x248);
 if(!explorerBuildSupported(base)||!w||!pc||!pawn||*(void**)(w+0x38)||pc[0xf0]!=3||pawn[0xf0]!=3||(!onFoot&&!occupiedProbe&&!occupiedAircraft)){b.push(b.data,-1);return 1;}
 int rigOffset=b.at(pawn,L"CameraRigComponent");auto rig=rigOffset>=0?*(unsigned char**)(pawn+rigOffset):nullptr;int off=b.at(pawn,L"TopDownCameraComponent");auto camera=mode==9?vehicleCamera:(off>=0?*(unsigned char**)(pawn+off):nullptr);
 if(!rig||!camera||(*(uintptr_t**)rig)[0x320/8]!=base+0xac53e0||((void*(*)(void*))(base+0x23006a0))(pawn)!=w||!initialize(base)){b.push(b.data,-2);b.push(b.data,rigOffset);b.push(b.data,rig?(*(uintptr_t**)rig)[0x320/8]-base:0);b.push(b.data,off);return 4;}
 float before=*(float*)(camera+0x1d8);
 if(mode==2||mode==9){
 auto ue=GetModuleHandleW(L"UE4SS.dll");auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
 process=(decltype(process))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
 if(!find||!process){b.push(b.data,-4);return 1;}
 rotateFunction=find(rig,L"K2_SetWorldRotation");controlFunction=find(pc,L"SetControlRotation");
 locationFunction=find(camera,L"K2_SetWorldLocation");
 if(locationFunction){locationOffset=b.at(locationFunction,L"NewLocation");locationTeleportOffset=b.at(locationFunction,L"bTeleport");if(locationOffset<0||locationOffset>900||locationTeleportOffset<0||locationTeleportOffset>1000)locationFunction=nullptr;}
 if(!rotateFunction||!controlFunction){b.push(b.data,-4);return 1;}
 rotationOffset=b.at(rotateFunction,L"NewRotation");teleportOffset=b.at(rotateFunction,L"bTeleport");controlOffset=b.at(controlFunction,L"NewRotation");controlRotationOffset=b.at(pc,L"ControlRotation");
 if(controlRotationOffset<0||rotationOffset<0||rotationOffset>900||teleportOffset<0||teleportOffset>1000||controlOffset<0||controlOffset>900){b.push(b.data,-4);return 1;}
 if(!install(base)){b.push(b.data,-3);return 1;}if(mode==9)patchAimTurn(base);vehicleMode=mode==9;activeCharacter=vehicleCharacter;activeWorld=w;activePC=pc;activePawn=pawn;activeRig=rig;activeCamera=camera;enabled=true;orbitAllowed=true;dragging=false;targetYaw=rotationOf(rig).yaw;ownedYaw=targetYaw;}
 if(mode==1||mode==2||mode==4||mode==9)((void(*)(void*,float,bool))update)(rig,0.016f,(rig[0x1f4]&1)!=0);
 b.push(b.data,1);b.push(b.data,(int64_t)std::lround(before));b.push(b.data,(int64_t)std::lround(*(float*)(camera+0x1d8)));return 3;
}

