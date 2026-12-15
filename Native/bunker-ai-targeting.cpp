#ifndef NOMINMAX
#define NOMINMAX
#endif
#include "explorer-build.h"
#include "inventory-lua.h"
#include <cstring>
#include <cmath>
extern "C" __declspec(dllexport)int target_check(void* L){
 ILua b(L);if(!b.ctor)return 0;
 auto component=(unsigned char*)b.integer(b.data,1);auto target=(void*)b.integer(b.data,1);auto world=(unsigned char*)b.integer(b.data,1);auto owner=(void*)b.integer(b.data,1);auto system=(void*)b.integer(b.data,1);bool ignore=b.integer(b.data,1)!=0;
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(b.ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
 auto process=(void(*)(void*,void*,void*))GetProcAddress(b.ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
 auto weak=(void*(*)(void*))GetProcAddress(b.ue,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");
 auto number=(void(*)(void*,double))GetProcAddress(b.ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
 if(explorerBuildId()==ExplorerBuildUnknown||!component||!target||!world||*(void**)(world+0x38)||!find||!process||!weak||!number){b.push(b.data,-1);return 1;}
 auto call=[&](void* o,const wchar_t* name,void* p){auto f=find(o,name);if(!f)return false;process(o,f,p);return true;};
 alignas(16)float point[4]{},origin[4]{},root[4]{};
 ((void*(*)(void*,void*))(base+0x9f9d90))(point,target);
 ((void*(*)(void*,void*))(base+0x9af5f0))(component,origin);
 call(component,L"K2_GetComponentLocation",root);
 int max=b.at(component,L"MaximumRange"),min=b.at(component,L"MinimumRange");float dist=0;for(int k=0;k<3;++k)dist+=(point[k]-root[k])*(point[k]-root[k]);
 bool range=max>=0&&min>=0&&dist<=powf(*(float*)(component+max),2)&&dist>=powf(*(float*)(component+min),2);
 bool arc=((bool(*)(void*,void*))(base+0x9b63e0))(component,point);
 alignas(16)unsigned char trace[256]{};memcpy(trace,&world,8);memcpy(trace+8,origin,12);memcpy(trace+20,point,12);trace[33]=1;trace[196]=1;
 void* ignored[]={owner};struct Array{void* data;int num,max;}skip{ignored,1,1};memcpy(trace+40,&skip,16);
 bool called=call(system,L"LineTraceSingle",trace);bool blocked=called&&trace[236]&&(trace[60]&1);auto obstacle=blocked?weak(trace+60+104):nullptr;
 bool clear=ignore||(called&&(!blocked||obstacle==target));
 b.push(b.data,range&&arc&&clear?1:0);b.push(b.data,(range?1:0)|(arc?2:0)|(clear?4:0));b.push(b.data,(int64_t)obstacle);
 for(int k=0;k<3;++k)number(b.data,origin[k]);for(int k=0;k<3;++k)number(b.data,point[k]);return 9;
}
