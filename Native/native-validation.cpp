#include "explorer-build.h"
#include <windows.h>
#include <cstdint>
#include <cstring>
#include <cmath>
#include <string>

// Diagnostic bridge: invoked on the game thread through package.loadlib.
extern "C" __declspec(dllexport) int validate(void* L) {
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
    auto location=(void*)integer(lua,1);
    float rotation=(float)number(lua,1);
    float pitch=(float)number(lua,1);
    auto snap=(void*)integer(lua,1);
    auto connector=(void*)integer(lua,1);
    auto manual=(void*)integer(lua,1);
    alignas(16) unsigned char out[128]{};
    using Place=void(*)(void*,void*,void*,void*,void*,void*,float,float,void*);
    ((Place)(base+0x9e5190))(out,pc,&name,snap,connector,location,rotation,pitch,manual && *(unsigned char*)manual!=255?manual:nullptr);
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

extern "C" __declspec(dllexport) int spawn_deferred(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto number=(double(*)(void*,int))GetProcAddress(ue,"?get_number@Lua@LuaMadeSimple@RC@@QEBANH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    if(!ctor||!dtor||!integer||!number||!push) return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto base=(uintptr_t)GetModuleHandleW(nullptr);
    auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
    if(!explorerBuildSupported(base)){push(lua,0);dtor(lua);return 1;}
    // LuaMadeSimple getters consume their argument; each next argument is index 1.
    auto world=(void*)integer(lua,1);auto cls=(void*)integer(lua,1);
    float location[3]={(float)number(lua,1),(float)number(lua,1),(float)number(lua,1)};
    float rotation[3]={(float)number(lua,1),(float)number(lua,1),(float)number(lua,1)};
    auto owner=(void*)integer(lua,1);
    alignas(16) unsigned char params[96]{};
    ((void(*)(void*))(base+0x29ed600))(params);
    memcpy(params+16,&owner,8);params[40]=1;params[41]|=4;
        const double rad=3.141592653589793/360.0;
    const double sp=sin(rotation[0]*rad),cp=cos(rotation[0]*rad),sy=sin(rotation[1]*rad),cy=cos(rotation[1]*rad),sr=sin(rotation[2]*rad),cr=cos(rotation[2]*rad);
    alignas(16) float transform[12]={(float)(cr*sp*sy-sr*cp*cy),(float)(-cr*sp*cy-sr*cp*sy),(float)(cr*cp*sy-sr*sp*cy),(float)(cr*cp*cy+sr*sp*sy),location[0],location[1],location[2],0,1,1,1,0};
    // This overload takes FTransform and FActorSpawnParameters in R8/R9.
    auto actor=((void*(*)(void*,void*,void*,void*))(base+0x264ae80))(world,cls,transform,params);
    push(lua,(int64_t)actor);dtor(lua);return 1;
}


extern "C" __declspec(dllexport) int cursor_ray(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto pc=(void*)integer(lua,1);
    alignas(16) unsigned char params[64]{};
    auto fn=find(pc,L"DeprojectMousePositionToWorld");
    if(fn)process(pc,fn,params);
    push(lua,params[24]);
    for(int i=0;i<6;i++){float v;memcpy(&v,params+i*4,4);pushNumber(lua,v);}
    push(lua,(GetAsyncKeyState('P')&0x8000)?1:0);
    dtor(lua);return 8;
}
extern "C" __declspec(dllexport) int trace_actor(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto pc=(void*)integer(lua,1);
    alignas(16) unsigned char params[64]{};
    auto weakGet=(void*(*)(void*))GetProcAddress(ue,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");
    auto fn=find(pc,L"GetHitResultUnderCursor");

    uintptr_t actor=0;
    if(fn&&weakGet)for(int channel=0;channel<32;channel++) {
        alignas(16) unsigned char hit[192]{};hit[0]=(unsigned char)channel;hit[1]=0;
        process(pc,fn,hit);
        actor=0; if(hit[140] && (hit[4]&1))actor=(uintptr_t)weakGet(hit+4+104); push(lua,(int64_t)actor);
    }
    dtor(lua);return 32;
}extern "C" __declspec(dllexport) int blueprint_key(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    push(lua,(GetAsyncKeyState('P')&0x8000)?1:0);dtor(lua);return 1;
}



extern "C" __declspec(dllexport) int actor_bounds(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto actor=(void*)integer(lua,1);
    alignas(16) unsigned char params[64]{};
    auto fn=find(actor,L"GetActorBounds");
    if(fn)process(actor,fn,params);
    for(int i=0;i<6;i++){float v;memcpy(&v,params+4+i*4,4);pushNumber(lua,v);}
    dtor(lua);return 6;
}
extern "C" __declspec(dllexport) int components(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto actor=(void*)integer(lua,1);auto cls=(void*)integer(lua,1);
    alignas(16) unsigned char params[64]{};memcpy(params,&cls,8);
    auto fn=find(actor,L"GetComponentsByClass");if(fn)process(actor,fn,params);
    void** items=nullptr;int count=0;memcpy(&items,params+8,8);memcpy(&count,params+16,4);
    if(count<0||count>1024)count=0;
    for(int i=0;i<count;i++)push(lua,(int64_t)items[i]);
    auto freeMemory=(void(*)(void*))GetProcAddress(ue,"?Free@FMemory@Unreal@RC@@SAXPEAX@Z");
    if(items&&freeMemory)freeMemory(items);
    dtor(lua);return count;
}
extern "C" __declspec(dllexport) int add_mesh(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto actor=(void*)integer(lua,1);auto cls=(void*)integer(lua,1);
    alignas(16) unsigned char params[96]{};memcpy(params,&cls,8);
    float identity[12]={0,0,0,1,0,0,0,0,1,1,1,0};memcpy(params+16,identity,48);
    params[8]=1;
    auto fn=find(actor,L"AddComponentByClass");if(fn)process(actor,fn,params);
    uintptr_t component=0;memcpy(&component,params+72,8);push(lua,component);
    dtor(lua);return 1;
}
extern "C" __declspec(dllexport) int initialize_site(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto site=(void*)integer(lua,1);
    auto base=(uintptr_t)GetModuleHandleW(nullptr);
    auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
    if(!explorerBuildSupported(base)){push(lua,0);dtor(lua);return 1;}
    ((void(*)(void*))(base+0xcdd290))(site);
    push(lua,1);dtor(lua);return 1;
}
extern "C" __declspec(dllexport) int initialize_site_from_structure(void* L) {
    auto ue=GetModuleHandleW(L"UE4SS.dll");
    auto ctor=(void(*)(void*,void*))GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");
    auto dtor=(void(*)(void*))GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");
    auto integer=(int64_t(*)(void*,int))GetProcAddress(ue,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");
    auto push=(void(*)(void*,int64_t))GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");
    auto pushNumber=(void(*)(void*,double))GetProcAddress(ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
    auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
    auto process=(void(*)(void*,void*,void*))GetProcAddress(ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
    if(!ctor||!dtor||!integer||!push||!pushNumber||!find||!process)return 0;
    alignas(16) unsigned char lua[512]{};ctor(lua,L);
    auto site=(void*)integer(lua,1);auto source=(void*)integer(lua,1);
    auto base=(uintptr_t)GetModuleHandleW(nullptr);
    auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
    if(!explorerBuildSupported(base)){push(lua,0);dtor(lua);return 1;}
    ((void(*)(void*,void*))(base+0xcd6b80))(site,source);
    push(lua,1);dtor(lua);return 1;
}
