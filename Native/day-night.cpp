#ifndef NOMINMAX
#define NOMINMAX
#endif
#include "explorer-build.h"
#include "inventory-lua.h"
extern "C" __declspec(dllexport)int inspect_cycle(void*L){ILua b(L);if(!b.ctor)return 0;auto m=(unsigned char*)b.integer(b.data,1);auto number=(void(*)(void*,double))GetProcAddress(b.ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
 for(auto name:{L"MinNightVisibilityRadius",L"MaxNightVisibilityRadius",L"VisibilityRadiusIntensityCurve",L"SunAngle"}){int o=b.at(m,name);b.push(b.data,o);if(number)number(b.data,o>=0?*(float*)(m+o):0);}return 8;}

#include <algorithm>
#include <cmath>
extern "C" __declspec(dllexport)int visibility_radius(void*L){
 ILua b(L);if(!b.ctor)return 0;auto m=(unsigned char*)b.integer(b.data,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 auto push=(void(*)(void*,double))GetProcAddress(b.ue,"?set_number@Lua@LuaMadeSimple@RC@@QEBAXN@Z");
 auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(b.ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");
 auto process=(void(*)(void*,void*,void*))GetProcAddress(b.ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");
 if(!m||!push||!find||!process||explorerBuildId()==ExplorerBuildUnknown){b.push(b.data,0);return 1;}
 int low=b.at(m,L"MinNightVisibilityRadius"),high=b.at(m,L"MaxNightVisibilityRadius"),offset=b.at(m,L"VisibilityRadiusIntensityCurve");
 if(low<0||high<0||offset<0){b.push(b.data,0);return 1;}auto curve=*(void**)(m+offset);auto f=curve?find(curve,L"GetFloatValue"):nullptr;
 int input=f?b.at(f,L"InTime"):-1,result=f?b.at(f,L"ReturnValue"):-1;
 if(input<0||result<0){b.push(b.data,0);return 1;}
 float height=((float(*)(void*))(base+0xa2e750))(m);alignas(16)unsigned char params[128]{};memcpy(params+input,&height,4);process(curve,f,params);
 float scale=std::clamp(*(float*)(params+result),0.f,1.f);float min=*(float*)(m+low),max=*(float*)(m+high);float radius=max+(min-max)*scale;
 if(!std::isfinite(radius)||radius<=0){b.push(b.data,0);return 1;}b.push(b.data,1);push(b.data,radius);push(b.data,height);return 3;
}
