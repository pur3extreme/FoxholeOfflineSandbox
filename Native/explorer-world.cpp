#include "explorer-build.h"
#include <windows.h>
#include <cstdint>
#include <cstring>
#include <cmath>
#include <unordered_map>
#include <vector>
struct LuaBridge {
 alignas(16) unsigned char storage[512]{};
 void(*ctor)(void*,void*);void(*dtor)(void*);
 int64_t(*integer)(void*,int);double(*number)(void*,int);
 void(*push)(void*,int64_t);void(*pushNumber)(void*,double);
 void*(*find)(void*,const wchar_t*);void(*process)(void*,void*,void*);
 LuaBridge(void* L) {
  auto m=GetModuleHandleW(L"UE4SS.dll");
  ctor=(decltype(ctor))GetProcAddress(m,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
  dtor=(decltype(dtor))GetProcAddress(m,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
  integer=(decltype(integer))GetProcAddress(m,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
  number=(decltype(number))GetProcAddress(m,"?get_number@Lua@LuaMadeSimple@RC@@QEBANH@Z");
  push=(decltype(push))GetProcAddress(m,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
  pushNumber=(decltype(pushNumber))GetProcAddress(m,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
  find=(decltype(find))GetProcAddress(m,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
  process=(decltype(process))GetProcAddress(m,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
  if(ctor&&dtor&&integer&&number&&push&&pushNumber&&find&&process)ctor(storage,L);else ctor=nullptr;
 }
 ~LuaBridge(){if(ctor)dtor(storage);}
 bool call(void* obj,const wchar_t* name,void* params){auto fn=find(obj,name);if(!fn)return false;process(obj,fn,params);return true;}
};
extern "C" __declspec(dllexport) int camera_transform(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto camera=(void*)b.integer(b.storage,1);
 alignas(16) unsigned char loc[192]{},rot[192]{};
 float xyz[3]={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 float angles[3]={(float)b.number(b.storage,1),(float)b.number(b.storage,1),(float)b.number(b.storage,1)};
 memcpy(loc,xyz,12);memcpy(rot,angles,12);loc[152]=1;rot[152]=1;
 bool ok=b.call(camera,L"K2_SetRelativeLocation",loc)&&b.call(camera,L"K2_SetRelativeRotation",rot);
 alignas(16) float out[16]{};b.call(camera,L"K2_GetComponentLocation",out);
 b.push(b.storage,ok?1:0);for(int i=0;i<3;i++)b.pushNumber(b.storage,out[i]);return 4;
}
extern "C" __declspec(dllexport) int ground_height(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto system=(void*)b.integer(b.storage,1);auto world=(void*)b.integer(b.storage,1);
 float x=(float)b.number(b.storage,1),y=(float)b.number(b.storage,1);
 // UE4 KismetSystemLibrary.LineTraceSingle parameter layout, HitResult 0x88 bytes.
 alignas(16) unsigned char params[256]{};memcpy(params,&world,8);
 float start[3]={x,y,100000.f},end[3]={x,y,-100000.f};
 memcpy(params+8,start,12);memcpy(params+20,end,12);params[33]=1;params[196]=1;
 bool called=b.call(system,L"LineTraceSingle",params);
 float z=0;memcpy(&z,params+60+28+8,4); // HitResult.ImpactPoint.Z
 b.push(b.storage,called&&params[236]&&(params[60]&1)?1:0);b.pushNumber(b.storage,z);return 2;
}
extern "C" __declspec(dllexport) int read_connector(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto p=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!p||!explorerBuildSupported(base))return 0;
 b.push(b.storage,(int8_t)p[0]);
  for(int i=0;i<3;i++){float v;memcpy(&v,p+4+i*4,4);b.pushNumber(b.storage,v);}
 float q[4];memcpy(q,p+16,16);
 double x=q[0],y=q[1],z=q[2],w=q[3],deg=180.0/3.141592653589793;
 double pitch=2*(z*x-w*y);if(pitch>1)pitch=1;if(pitch< -1)pitch=-1;
 b.pushNumber(b.storage,asin(pitch)*deg);
 b.pushNumber(b.storage,atan2(2*(w*z+x*y),1-2*(y*y+z*z))*deg);
 b.pushNumber(b.storage,atan2(-2*(w*x+y*z),1-2*(x*x+y*y))*deg);
 b.push(b.storage,p[32]);b.push(b.storage,p[33]);return 9;
}
extern "C" __declspec(dllexport) int write_connector(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto p=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!p||!explorerBuildSupported(base))return 0;
 p[0]=(unsigned char)b.integer(b.storage,1);
  for(int i=0;i<3;i++){float v=(float)b.number(b.storage,1);memcpy(p+4+i*4,&v,4);}
 const double rad=3.141592653589793/360.0;
 double pitch=b.number(b.storage,1)*rad,yaw=b.number(b.storage,1)*rad,roll=b.number(b.storage,1)*rad;
 double sp=sin(pitch),cp=cos(pitch),sy=sin(yaw),cy=cos(yaw),sr=sin(roll),cr=cos(roll);
 float q[4]={(float)(cr*sp*sy-sr*cp*cy),(float)(-cr*sp*cy-sr*cp*sy),(float)(cr*cp*sy-sr*sp*cy),(float)(cr*cp*cy+sr*sp*sy)};
 memcpy(p+16,q,16);
 p[32]=(unsigned char)b.integer(b.storage,1);p[33]=(unsigned char)b.integer(b.storage,1);
 b.push(b.storage,1);return 1;
}

// Restore the configured endpoint in the attachment parent's coordinate space.
extern "C" __declspec(dllexport) int initialize_saved_connector(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);
 auto actor=(unsigned char*)b.integer(b.storage,1);
 auto component=(unsigned char*)b.integer(b.storage,1);
 auto parent=(unsigned char*)b.integer(b.storage,1);
 const bool reverseEndTangent=b.integer(b.storage,1)!=0;
 auto base=(uintptr_t)GetModuleHandleW(nullptr);
 const unsigned char componentTransform[]={0x48,0x8d,0xbb,0xc0,0x01,0,0};
 const unsigned char readTarget[]={0x0f,0x10,0x83,0x20,0x02,0,0};
 const unsigned char relativeEntry[]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10,0x57};
 void* owner=nullptr;
 if(!explorerBuildSupported(base)||memcmp((void*)(base+0xe118c5),componentTransform,sizeof(componentTransform))
  ||memcmp((void*)(base+0xe11876),readTarget,sizeof(readTarget))
  ||memcmp((void*)(base+0x135e790),relativeEntry,sizeof(relativeEntry))
  ||!world||*(void**)(world+0x38)||!actor||actor[0xf0]!=3||!actor[0x726]
  ||actor[0x670]>=128||!component||!parent
  ||((void*(*)(void*))(base+0x23006a0))(actor)!=world
  ||!b.call(component,L"GetOwner",&owner)||owner!=actor){b.push(b.storage,0);return 1;}

 alignas(16) float target[12]{},relative[12]{};
 memcpy(target,actor+0x680,16);
 if(reverseEndTangent){
  // Native rail and manual pipe configurations can record the outward socket.
  // The unlinked spline target takes the direction of travel instead.
  const float x=target[0],y=target[1],z=target[2],w=target[3];
  target[0]=y;target[1]=-x;target[2]=w;target[3]=-z;
 }
 memcpy(target+4,actor+0x674,12);
 target[8]=target[9]=target[10]=1.0f;
 ((void*(*)(const void*,void*,const void*))(base+0x135e790))(target,relative,parent+0x1c0);
 for(float value:relative)if(!std::isfinite(value)){b.push(b.storage,0);return 1;}
 if(relative[4]==0&&relative[5]==0&&relative[6]==0){b.push(b.storage,0);return 1;}

 auto matches=[&](const unsigned char* position){
  float end[3];memcpy(end,position,sizeof(end));
  for(int i=0;i<3;i++)if(!(std::abs(end[i]-target[4+i])<=1.0f))return false;
  return true;
 };
 auto linked=((unsigned char*(*)(void*))(base+0xdf69c0))(component);
 const bool keepLink=linked&&matches(linked+0x1d0);
 // The default socket is otherwise preferred over the saved target on every rebuild.
 unsigned char previous[64];
 memcpy(previous,component+0x1f0,16);
 memcpy(previous+16,component+0x210,48);
 memset(component+0x1f0,0,16);
 memcpy(component+0x210,relative,48);
 const bool generated=((bool(*)(void*,bool,bool))(base+0xe117d0))(component,true,false)
  &&matches(component+0x498);
 if(keepLink||!generated)memcpy(component+0x1f0,previous,16);
 if(!generated)memcpy(component+0x210,previous+16,48);
 b.push(b.storage,generated?1:0);return 1;
}

// Rebuild profiles, then force the selected spline component to regenerate its path.
extern "C" __declspec(dllexport) int rebuild_connector(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!actor||!explorerBuildSupported(base))return 0;
 auto component=(void*)b.integer(b.storage,1);
 if(!component)return 0;
 ((void(*)(void*))(base+0xc100f0))(actor);
 bool generated=((bool(*)(void*,bool,bool))(base+0xe117d0))(component,true,false);
 b.push(b.storage,generated?1:0);return 1;
}

// Finish deferred actors with an explicit unit-scale transform, avoiding borrowed Lua FTransform values.
extern "C" __declspec(dllexport) int finish_connector(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(void*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!actor||!explorerBuildSupported(base))return 0;
 float x=(float)b.number(b.storage,1),y=(float)b.number(b.storage,1),z=(float)b.number(b.storage,1);
 const double rad=3.141592653589793/360.0;
 double p=b.number(b.storage,1)*rad,a=b.number(b.storage,1)*rad,r=b.number(b.storage,1)*rad;
 double sp=sin(p),cp=cos(p),sy=sin(a),cy=cos(a),sr=sin(r),cr=cos(r);
 alignas(16) float t[12]={(float)(cr*sp*sy-sr*cp*cy),(float)(-cr*sp*cy-sr*cp*sy),(float)(cr*cp*sy-sr*sp*cy),(float)(cr*cp*cy+sr*sp*sy),x,y,z,0,1,1,1,0};
 ((void(*)(void*,void*,bool,void*))(base+0x22f7e80))(actor,t,false,nullptr);
 b.push(b.storage,1);return 1;
}

extern "C" __declspec(dllexport) int select_upgrade_target(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto pc=(unsigned char*)b.integer(b.storage,1);auto actor=(void*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!pc||!actor||!explorerBuildSupported(base))return 0;
 // Reflected UpgradeTarget is FWeakObjectPtr at 0xd00 in this supported build.
 ((void(*)(void*,void*))(base+0x15c4190))(pc+0xd00,actor);
 b.push(b.storage,1);return 1;
}
extern "C" __declspec(dllexport) int clock_ms(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;b.push(b.storage,(int64_t)GetTickCount64());return 1;
}

namespace { std::unordered_map<uintptr_t,std::vector<unsigned char>> originalBaseRequirements; }
extern "C" __declspec(dllexport) int clear_base_requirements(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!actor||!explorerBuildSupported(base))return 0;
 // Reflected Structure.TechComponentIDs is TArray<uint8> at 0x388.
 unsigned char* data;int count,capacity;
 memcpy(&data,actor+0x388,8);memcpy(&count,actor+0x390,4);memcpy(&capacity,actor+0x394,4);
 if(count<0||count>capacity||count>256||(count&&!data))return 0;
 auto key=(uintptr_t)actor;
 if(!originalBaseRequirements.count(key)) {
   std::vector<unsigned char> saved;
   if(count)saved.assign(data,data+count);
   originalBaseRequirements.emplace(key,std::move(saved));
 }
 int empty=0;memcpy(actor+0x390,&empty,4);
 b.push(b.storage,count);return 1;
}
extern "C" __declspec(dllexport) int restore_base_requirements(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(unsigned char*)b.integer(b.storage,1);
 auto it=originalBaseRequirements.find((uintptr_t)actor);
 if(it==originalBaseRequirements.end()){b.push(b.storage,1);return 1;}
 unsigned char* data;int capacity;
 memcpy(&data,actor+0x388,8);memcpy(&capacity,actor+0x394,4);
 int count=(int)it->second.size();
 if(capacity<count||(count&&!data)){b.push(b.storage,0);return 1;}
 if(count)memcpy(data,it->second.data(),count);
 memcpy(actor+0x390,&count,4);originalBaseRequirements.erase(it);
 b.push(b.storage,1);return 1;
}

// Local inventory setup used by Structure's client interaction path.
extern "C" __declspec(dllexport) int use_structure(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(unsigned char*)b.integer(b.storage,1);auto character=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!actor||!character||!explorerBuildSupported(base))return 0;
 auto pc=*(unsigned char**)(character+0x258);
 int screen=*(int*)(actor+0x3e8);
 if(!pc||*(unsigned char*)(pc+0xf0)!=3||*(int*)(pc+0xf90)!=0)return 0;
 if(screen!=50&&screen!=51&&screen!=52&&screen!=53&&screen!=55)return 0;
 // Native path: 0xda43b0 -> 0xb6b9c0(pc,actor,3,ScreenToUse).
 // Sets weak active actor at dc8, typed structure at dd0, attaches user
 // components, then selects the inventory screen. The actor's server-use
 // virtual is a no-op and does not perform any of this local setup.
 ((void(*)(void*,void*,unsigned char,int))(base+0xb6b9c0))(pc,actor,3,screen);
 b.push(b.storage,*(int*)(pc+0xf90)==screen?1:0);return 1;
}

namespace {
// UE4 sparse TMap storage: allocation bits select live entries (including holes).
template<class F> bool eachMap(unsigned char* map,int stride,F visit) {
 auto data=*(unsigned char**)map;int count=*(int*)(map+8),bits=*(int*)(map+0x28);
 if(count<0||count>4096||bits<count||bits>4096||(count&&!data))return false;
 auto flags=*(uint32_t**)(map+0x20);if(!flags)flags=(uint32_t*)(map+0x10);
 for(int i=0;i<bits;i++)if(flags[i/32]&(1u<<(i%32)))visit(data+i*stride);
 return true;
}
void zeroResources(unsigned char* amounts) {
 // Resource is FName + uint16 Quantity, padded to 16 bytes.
 *(uint16_t*)(amounts+8)=0;
 auto extra=*(unsigned char**)(amounts+16);int n=*(int*)(amounts+24),cap=*(int*)(amounts+28);
 if(n<0||n>256||n>cap||(n&&!extra))return;
 for(int i=0;i<n;i++)*(uint16_t*)(extra+i*16+8)=0;
}
}
extern "C" __declspec(dllexport) int prepare_modifications(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;auto actor=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!actor||!explorerBuildSupported(base)||actor[0xf0]!=3)return 0;
 auto slots=*(unsigned char***)(actor+0x658);int n=*(int*)(actor+0x660);
 if(n<0||n>128||(n&&!slots))return 0;
 int changed=0;
 for(int i=0;i<n;i++)if(slots[i]) {
  auto map=((unsigned char*(*)(void*))(base+0xc725d0))(slots[i]);
  eachMap(map,0x140,[&](unsigned char* entry){
   auto definition=entry+8;
   eachMap(definition+0xe0,0x78,[&](unsigned char* tier){
    zeroResources(tier+8);zeroResources(tier+8+0x20);changed++;
   });
  });
 }
 b.push(b.storage,changed);return 1;
}
extern "C" __declspec(dllexport) int apply_modification(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto actor=(unsigned char*)b.integer(b.storage,1);auto slot=(unsigned char*)b.integer(b.storage,1);auto type=b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!actor||!slot||type<0||type>255||actor[0xf0]!=3||!explorerBuildSupported(base))return 0;
 auto slots=*(unsigned char***)(actor+0x658);int n=*(int*)(actor+0x660);bool owned=false;
 if(n<0||n>128||(n&&!slots))return 0;
 for(int i=0;i<n;i++)if(slots[i]==slot)owned=true;
 if(!owned||*(unsigned char**)(slot+0xa0)!=actor)return 0;
 // Native completed-modification path updates slot, mask and visual components.
 ((void(*)(void*,void*,unsigned char))(base+0xc0b740))(actor,slot,(unsigned char)type);
 b.push(b.storage,1);return 1;
}

// Construction-vehicle requirement override for the registered standalone character.
namespace {
using UpgradeCheck=bool(*)(void*,void*,uint64_t);
UpgradeCheck originalUpgradeCheck=nullptr;
unsigned char *upgradeWorld=nullptr,*upgradeCharacter=nullptr,*upgradeController=nullptr;
int upgradeCharacterIndex=0;
bool explorerUpgradeCheck(void* target,void* character,uint64_t code) {
 __try {
  if(character==upgradeCharacter && upgradeWorld && upgradeController
   && *(int*)(upgradeCharacter+0xc)==upgradeCharacterIndex
   && *(void**)(upgradeCharacter+0x258)==upgradeController
   && upgradeController[0xf0]==3 && ((unsigned char*)target)[0xf0]==3
   && !*(void**)(upgradeWorld+0x38)) return false;
 } __except(EXCEPTION_EXECUTE_HANDLER) {}
 return originalUpgradeCheck(target,character,code);
}
}
extern "C" __declspec(dllexport) int prepare_upgrade_eligibility(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);
 auto pc=(unsigned char*)b.integer(b.storage,1);
 auto character=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!world||!pc||!character||pc[0xf0]!=3||*(void**)(character+0x258)!=pc
  ||*(void**)(world+0x38)||!explorerBuildSupported(base))return 0;
 if(!originalUpgradeCheck) {
  auto site=(unsigned char*)(base+0xcda820);
  const unsigned char expected[15]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10,0x4c,0x89,0x44,0x24,0x18};
  // A prior explorer module may already own this verified jump. Chain it for
  // all non-explorer calls, while correcting the local requirement result.
  const unsigned char installedJump[6]={0xff,0x25,0,0,0,0};
  bool priorExplorer=memcmp(site,installedJump,6)==0 && site[14]==0x90;
  if(memcmp(site,expected,15) && !priorExplorer)return 0;
  if(priorExplorer) {
   auto previous=*(UpgradeCheck*)(site+6);
   HMODULE owner=nullptr;wchar_t path[MAX_PATH]{};
   if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)previous,&owner)
    || !GetModuleFileNameW(owner,path,MAX_PATH) || !wcsstr(path,L"foxhole-world-v13.dll"))return 0;
   DWORD old;if(!VirtualProtect(site,15,PAGE_EXECUTE_READWRITE,&old))return 0;
   originalUpgradeCheck=previous;auto replacement=&explorerUpgradeCheck;memcpy(site+6,&replacement,8);
   FlushInstructionCache(GetCurrentProcess(),site,15);VirtualProtect(site,15,old,&old);
  } else {
  auto trampoline=(unsigned char*)VirtualAlloc(nullptr,29,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);
  if(!trampoline)return 0;
  memcpy(trampoline,site,15);
  const unsigned char jump[6]={0xff,0x25,0,0,0,0};
  memcpy(trampoline+15,jump,6);auto continuation=site+15;memcpy(trampoline+21,&continuation,8);
  DWORD old;if(!VirtualProtect(site,15,PAGE_EXECUTE_READWRITE,&old)){VirtualFree(trampoline,0,MEM_RELEASE);return 0;}
  originalUpgradeCheck=(UpgradeCheck)trampoline;
  unsigned char patch[15];memset(patch,0x90,15);memcpy(patch,jump,6);
  auto replacement=&explorerUpgradeCheck;memcpy(patch+6,&replacement,8);memcpy(site,patch,15);
  FlushInstructionCache(GetCurrentProcess(),site,15);VirtualProtect(site,15,old,&old);
 }
 }
 upgradeWorld=world;upgradeController=pc;upgradeCharacter=character;upgradeCharacterIndex=*(int*)(character+0xc);
 b.push(b.storage,1);return 1;
}


// Match cd13a0's deferred upgrade-site initialization order, without upgrading
// an existing actor or setting upgrade-only fields on ordinary blueprints.
extern "C" __declspec(dllexport) int initialize_blueprint(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto site=(unsigned char*)b.integer(b.storage,1);auto cdo=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!site||!cdo||!explorerBuildSupported(base)||site[0xf0]!=3)return 0;
 // Native factory calls the site's InitializeFromCDO virtual (slot 0x990) before
 // FinishSpawning. Slot 0x998 (0xcd6b80) is the distinct instance-copy routine.
 auto vt=*(uintptr_t**)site;
 ((void(*)(void*,void*))vt[0x990/8])(site,cdo);
 b.push(b.storage,1);return 1;
}

// Rail socket refresh assumes every connection ID has a state entry. During
// standalone junction validation a provisional connection can lack that entry.
namespace {
using RailRefresh=void(*)(unsigned char*);
RailRefresh originalRailRefresh=nullptr;
unsigned char* railWorld=nullptr;
uint64_t blockedRailRefreshes=0;
void explorerRailRefresh(unsigned char* actor) {
 if(railWorld && actor && actor[0xf0]==3 && !*(void**)(railWorld+0x38)) {
  auto base=(uintptr_t)GetModuleHandleW(nullptr);
  auto world=((void*(*)(void*))(base+0x23006a0))(actor);
  if(world==railWorld) {
   auto links=*(unsigned char**)(actor+0x638);int count=*(int*)(actor+0x640);
   auto states=*(unsigned char**)(actor+0x930);int stateCount=*(int*)(actor+0x938);
   if(count>=0 && count<=4096 && stateCount>=0 && stateCount<=4096
      && (!count||links) && (!stateCount||states)) {
    for(int i=0;i<count;i++) {
     bool found=false;
     for(int j=0;j<stateCount;j++)if(links[i*24]==states[j*2]){found=true;break;}
     // Leave the previous cache intact until native socket states catch up.
     // Do not invent switch state or dereference the missing lookup result.
     if(!found){++blockedRailRefreshes;return;}
    }
   }
  }
 }
 originalRailRefresh(actor);
}
}
extern "C" __declspec(dllexport) int prepare_rail_guard(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;
 auto world=(unsigned char*)b.integer(b.storage,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 if(!world||*(void**)(world+0x38)||!explorerBuildSupported(base))return 0;
 if(!originalRailRefresh) {
  auto site=(unsigned char*)(base+0xc7a3d0);
  const unsigned char expected[18]={0x40,0x53,0x55,0x56,0x57,0x41,0x54,0x48,0x83,0xec,0x40,0x48,0x8d,0xb1,0x20,0x09,0,0};
  if(memcmp(site,expected,18))return 0;
  auto trampoline=(unsigned char*)VirtualAlloc(nullptr,32,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);
  if(!trampoline)return 0;
  memcpy(trampoline,site,18);const unsigned char jump[6]={0xff,0x25,0,0,0,0};
  memcpy(trampoline+18,jump,6);auto continuation=site+18;memcpy(trampoline+24,&continuation,8);
  DWORD old;if(!VirtualProtect(site,18,PAGE_EXECUTE_READWRITE,&old)){VirtualFree(trampoline,0,MEM_RELEASE);return 0;}
  originalRailRefresh=(RailRefresh)trampoline;
  unsigned char patch[18];memset(patch,0x90,18);memcpy(patch,jump,6);
  auto replacement=&explorerRailRefresh;memcpy(patch+6,&replacement,8);memcpy(site,patch,18);
  FlushInstructionCache(GetCurrentProcess(),site,18);VirtualProtect(site,18,old,&old);
 }
 railWorld=world;b.push(b.storage,1);return 1;
}
extern "C" __declspec(dllexport) int rail_guard_count(void* L) {
 LuaBridge b(L);if(!b.ctor)return 0;b.push(b.storage,blockedRailRefreshes);return 1;
}
