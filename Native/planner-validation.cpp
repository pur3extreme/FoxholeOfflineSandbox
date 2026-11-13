#include "explorer-build.h"
#include <windows.h>
#include <cstdint>
#include <cstring>
#include <cmath>
#include <string>
#include <utility>

// Diagnostic bridge: invoked on the game thread through package.loadlib.
extern "C" __declspec(dllexport) int validate_layout(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto number=(double(*)(void*,int))GetProcAddress(ue,"?get_number@Lua@LuaMadeSimple@RC@@QEBANH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    if(!ctor||!dtor||!integer||!number||!push||!pushNumber) return 0;
    alignas(16) unsigned char lua[512]{}; ctor(lua,L);
    auto base=(uintptr_t)GetModuleHandleW(nullptr);
    auto dos=(IMAGE_DOS_HEADER*)base;
    auto nt=(IMAGE_NT_HEADERS64*)(base+dos->e_lfanew);
    if(!explorerBuildSupported(base)) {push(lua,-1);dtor(lua);return 1;}
    auto pc=(void*)integer(lua,1);
    uint64_t name=(uint32_t)integer(lua,1);
    float location[3]={(float)number(lua,1),(float)number(lua,1),(float)number(lua,1)};
    float rotation=(float)number(lua,1),pitch=(float)number(lua,1);
    // ESnapType::None is zero; no socket/path UObject pointers are supplied.
    alignas(16) unsigned char snap[256]{},connector[256]{},manual[48]{};
    manual[0]=255;
    int socket=(int)integer(lua,1);
    float target[3]={(float)number(lua,1),(float)number(lua,1),(float)number(lua,1)};
    double targetPitch=number(lua,1),targetYaw=number(lua,1),targetRoll=number(lua,1);
    int custom=(int)integer(lua,1),flags=(int)integer(lua,1);
    if(socket>=0&&socket<128){
      manual[0]=(unsigned char)socket;memcpy(manual+4,target,12);
      const double rad=3.141592653589793/360.0;
      double sp=sin(targetPitch*rad),cp=cos(targetPitch*rad),sy=sin(targetYaw*rad),cy=cos(targetYaw*rad),sr=sin(targetRoll*rad),cr=cos(targetRoll*rad);
      float q[4]={(float)(cr*sp*sy-sr*cp*cy),(float)(-cr*sp*cy-sr*cp*sy),(float)(cr*cp*sy-sr*sp*cy),(float)(cr*cp*cy+sr*sp*sy)};
      memcpy(manual+16,q,16);manual[32]=(unsigned char)custom;manual[33]=(unsigned char)flags;
    }
    alignas(16) unsigned char out[128]{};
    using Place=void(*)(void*,void*,void*,void*,void*,void*,float,float,void*);
    ((Place)(base+0x9dd9f0))(out,pc,&name,snap,connector,location,rotation,pitch,manual[0]!=255?manual:nullptr);
    uintptr_t actor=0; memcpy(&actor,out+0x48,8);
    float transform[12]{}; memcpy(transform,out,48);
    const double x=transform[0],y=transform[1],z=transform[2],w=transform[3],deg=180.0/3.141592653589793;
    double sinPitch=2*(z*x-w*y); if(sinPitch>1)sinPitch=1; if(sinPitch< -1)sinPitch=-1;
    push(lua,out[0x30]); push(lua,out[0x31]);
    pushNumber(lua,transform[4]);pushNumber(lua,transform[5]);pushNumber(lua,transform[6]);
    pushNumber(lua,asin(sinPitch)*deg);
    pushNumber(lua,atan2(2*(w*z+x*y),1-2*(y*y+z*z))*deg);
    pushNumber(lua,atan2(-2*(w*x+y*z),1-2*(x*x+y*y))*deg);
    push(lua,(int64_t)actor);
    dtor(lua);return 9;
}
// Reflected collision queries for layouts: no gameplay actors are spawned for validation.
struct PlannerLua {
 alignas(16) unsigned char data[512]{};HMODULE ue;
 void(*ctor)(void*,void*);void(*dtor)(void*);int64_t(*integer)(void*,int);double(*number)(void*,int);void(*push)(void*,int64_t);void(*pushNumber)(void*,double);
 void*(*find)(void*,const wchar_t*);void(*process)(void*,void*,void*);void*(*property)(void*,const wchar_t*);const int&(*offset)(void*);const int&(*size)(void*);
 void*(*weak)(void*);bool(*isa)(void*,void*);void(*freeMemory)(void*);
 PlannerLua(void* L){ue=GetModuleHandleW(L"UE4SS.dll");
 #define P(field,name) field=(decltype(field))GetProcAddress(ue,name)
 P(ctor,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");P(dtor,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
 P(integer,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");P(number,"?get_number@Lua@LuaMadeSimple@RC@@QEBANH@Z");P(push,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");P(pushNumber,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
 P(find,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");P(process,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
 P(property,"?GetPropertyByNameInChain@UObject@Unreal@RC@@QEAAPEAVFProperty@23@PEB_W@Z");P(offset,"?GetOffset_Internal@FProperty@Unreal@RC@@QEBAAEBHXZ");P(size,"?GetPropertiesSize@UStruct@Unreal@RC@@QEBAAEBHXZ");
 P(weak,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");P(isa,"?IsA@UObjectBase@Unreal@RC@@QEBA_NPEAVUClass@23@@Z");P(freeMemory,"?Free@FMemory@Unreal@RC@@SAXPEAX@Z");
 #undef P
 if(ctor&&dtor&&integer&&number&&push&&pushNumber&&find&&process&&property&&offset&&size&&weak&&isa&&freeMemory)ctor(data,L);else ctor=nullptr;
 }
 ~PlannerLua(){if(ctor)dtor(data);}
 int at(void* f,const wchar_t* name){auto p=property(f,name);return p?offset(p):-1;}
};
struct PlannerArray{void* data;int count,capacity;};
extern "C" __declspec(dllexport) int layout_surface_material(void* L){
 PlannerLua b(L);if(!b.ctor)return 0;
 auto system=(void*)b.integer(b.data,1);auto world=(void*)b.integer(b.data,1);
 auto pawn=(void*)b.integer(b.data,1);auto hitStruct=(void*)b.integer(b.data,1);
 float x=(float)b.number(b.data,1),y=(float)b.number(b.data,1),z=(float)b.number(b.data,1);
 auto result=[&](void* material){b.push(b.data,(int64_t)material);return 1;};
 if(!explorerBuildSupported((uintptr_t)GetModuleHandleW(nullptr))||!system||!world||!hitStruct||
    *(void**)((unsigned char*)world+0x38))return result(nullptr);
 auto fn=b.find(system,L"LineTraceSingle");if(!fn)return result(nullptr);
 alignas(16) unsigned char args[512]{};
 auto put=[&](const wchar_t* name,const void* value,int bytes){
  int off=b.at(fn,name);if(off<0||off+bytes>sizeof(args))return false;
  memcpy(args+off,value,bytes);return true;
 };
 float start[3]={x,y,z+200},end[3]={x,y,z-250};
 unsigned char complex=1;PlannerArray ignored{&pawn,pawn?1:0,pawn?1:0};
 if(!put(L"WorldContextObject",&world,8)||!put(L"Start",start,12)||!put(L"End",end,12)||
    !put(L"bTraceComplex",&complex,1)||!put(L"ActorsToIgnore",&ignored,16))return result(nullptr);
 const int out=b.at(fn,L"OutHit"),material=b.at(hitStruct,L"PhysMaterial");
 if(out<0||material<0||out+material+8>sizeof(args))return result(nullptr);
 b.process(system,fn,args);
 return result(b.weak(args+out+material));
}
extern "C" __declspec(dllexport) int footprint_check(void* L){
 PlannerLua b(L);if(!b.ctor)return 0;
 auto system=(void*)b.integer(b.data,1);auto world=(void*)b.integer(b.data,1);auto pawn=(void*)b.integer(b.data,1);
 auto landscape=(void*)b.integer(b.data,1);auto hitStruct=(void*)b.integer(b.data,1);
 float pos[3]={(float)b.number(b.data,1),(float)b.number(b.data,1),(float)b.number(b.data,1)};
 float half[3]={(float)b.number(b.data,1),(float)b.number(b.data,1),(float)b.number(b.data,1)};
 float rot[3]={0,(float)b.number(b.data,1),0};float rootZ=(float)b.number(b.data,1),tolerance=(float)b.number(b.data,1);
 if(!explorerBuildSupported((uintptr_t)GetModuleHandleW(nullptr))||!system||!world||!landscape||!hitStruct){b.push(b.data,-1);return 1;}
 int hitSize=b.size(hitStruct),actorOffset=b.at(hitStruct,L"Actor"),pointOffset=b.at(hitStruct,L"ImpactPoint");
 if(hitSize<100||hitSize>256||actorOffset<0||pointOffset<0){b.push(b.data,-2);return 1;}
 auto trace=[&](bool box,float x,float y,float z)->std::pair<int,float>{
  auto fn=b.find(system,box?L"BoxTraceMultiForObjects":L"LineTraceMultiForObjects");if(!fn)return {-1,0};
  alignas(16) unsigned char args[512]{};
  auto put=[&](const wchar_t* name,const void* data,int bytes){int off=b.at(fn,name);if(off<0||off+bytes>512)return false;memcpy(args+off,data,bytes);return true;};
  float start[3]={x,y,box?z:100000.f},end[3]={x,y,box?z+.01f:-100000.f};unsigned char types[2]={0,1};PlannerArray typeArray{types,2,2},ignored{&pawn,1,1};
  if(!put(L"WorldContextObject",&world,8)||!put(L"Start",start,12)||!put(L"End",end,12)||!put(L"ObjectTypes",&typeArray,16)||!put(L"ActorsToIgnore",&ignored,16))return {-1,0};
  if(box&&(!put(L"HalfSize",half,12)||!put(L"Orientation",rot,12)))return {-1,0};
  int out=b.at(fn,L"OutHits");if(out<0||out+16>512)return {-1,0};
  b.process(system,fn,args);PlannerArray hits{};memcpy(&hits,args+out,16);int blocked=0;float ground=-100000.f;
  if(hits.count<0||hits.count>8192){if(hits.data)b.freeMemory(hits.data);return {-1,0};}
  for(int i=0;i<hits.count;i++){
   auto hit=(unsigned char*)hits.data+i*hitSize;auto actor=b.weak(hit+actorOffset);if(!actor)continue;
   if(b.isa(actor,landscape)){float hz;memcpy(&hz,hit+pointOffset+8,4);if(hz>ground)ground=hz;}
   else if(box)blocked++;
  }
  if(hits.data)b.freeMemory(hits.data);return {blocked,ground};
 };
 auto collision=trace(true,pos[0],pos[1],pos[2]);if(collision.first<0){b.push(b.data,-3);return 1;}
 if(collision.first>0){b.push(b.data,1);b.push(b.data,collision.first);return 2;}
 auto terrain=trace(false,pos[0],pos[1],rootZ);
 if(terrain.first<0||terrain.second<=-99999.f){b.push(b.data,2);return 1;}
 if(fabs(rootZ-terrain.second)>tolerance){b.push(b.data,3);b.pushNumber(b.data,terrain.second);return 2;}
 b.push(b.data,0);b.pushNumber(b.data,terrain.second);return 2;
}
