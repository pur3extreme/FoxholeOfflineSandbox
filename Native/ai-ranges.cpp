#ifndef NOMINMAX
#define NOMINMAX
#endif
#include "explorer-build.h"
#include "inventory-lua.h"
#include <vector>
#include <cmath>
#include <algorithm>
#include <cstring>
// Retained terrain coverage; use the native muzzle, cone check and engine traces.
extern "C" __declspec(dllexport)int coverage_mesh(void* L){
 ILua b(L);if(!b.ctor)return 0;auto mesh=(void*)b.integer(b.data,1);auto c=(unsigned char*)b.integer(b.data,1);auto world=(unsigned char*)b.integer(b.data,1);auto system=(void*)b.integer(b.data,1);auto owner=(void*)b.integer(b.data,1);auto visual=(void*)b.integer(b.data,1);auto landscape=(void*)b.integer(b.data,1);float radius=(float)b.integer(b.data,1);int section=(int)b.integer(b.data,1);
 auto base=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(base+((IMAGE_DOS_HEADER*)base)->e_lfanew);
 auto find=(void*(*)(void*,const wchar_t*))GetProcAddress(b.ue,"?GetFunctionByNameInChain@UObject@Unreal@RC@@QEAAPEAVUFunction@23@PEB_W@Z");auto process=(void(*)(void*,void*,void*))GetProcAddress(b.ue,"?ProcessEvent@UObject@Unreal@RC@@QEAAXPEAVUFunction@23@PEAX@Z");auto weak=(void*(*)(void*))GetProcAddress(b.ue,"?Get@FWeakObjectPtr@Unreal@RC@@QEBAPEAVUObject@23@XZ");auto isa=(bool(*)(void*,void*))GetProcAddress(b.ue,"?IsA@UObjectBase@Unreal@RC@@QEBA_NPEAVUClass@23@@Z");
 if(!mesh||!c||!world||*(void**)(world+0x38)||!find||!process||!weak||!isa||!landscape||section<1||explorerBuildId()==ExplorerBuildUnknown){b.push(b.data,-1);return 1;}
 int lo=b.at(c,L"MinimumRange"),hi=b.at(c,L"MaximumRange"),angle=b.at(c,L"FiringConeAngle");auto fn=find(mesh,L"CreateMeshSection_LinearColor"),trace=find(system,L"LineTraceSingle"),loc=find(c,L"K2_GetComponentLocation"),rot=find(c,L"K2_GetComponentRotation");if(lo<0||hi<0||angle<0||!fn||!trace||!loc||!rot){b.push(b.data,-2);return 1;}
 float inner=std::max(0.f,*(float*)(c+lo)),outer=std::min(radius,*(float*)(c+hi)),half=std::clamp(*(float*)(c+angle),0.f,180.f);if(!std::isfinite(outer)||outer<=inner||outer>100000||half<=0){b.push(b.data,0);return 1;}
 struct V{float x,y,z;};struct UV{float x,y;};struct Array{void* data;int num,max;};V origin{},rotation{},muzzle{};process(c,loc,&origin);process(c,rot,&rotation);((void*(*)(void*,void*))(base+0x9af1e0))(c,&muzzle);
 auto cast=[&](V start,V end,std::vector<void*>& ignored,unsigned char* p){memset(p,0,256);memcpy(p,&world,8);memcpy(p+8,&start,12);memcpy(p+20,&end,12);p[33]=1;p[196]=1;Array skip{ignored.data(),(int)ignored.size(),(int)ignored.size()};memcpy(p+40,&skip,16);process(system,trace,p);return p[236]&&(p[60]&1);};
 constexpr int slices=96,rings=32;std::vector<V> vertices,normals;std::vector<UV> uv;std::vector<int> triangles;std::vector<bool> valid;vertices.reserve((rings+1)*(slices+1));
 for(int r=0;r<=rings;r++)for(int s=0;s<=slices;s++){
  float dist=inner+(outer-inner)*r/rings,a=(rotation.y-half+2*half*s/slices)*3.14159265359f/180;V v{origin.x+dist*cosf(a),origin.y+dist*sinf(a),origin.z};bool ground=false;
  std::vector<void*> ignore{owner,visual};alignas(16)unsigned char p[256]{};
  // Never drape triangles from roofs down to terrain: trace through non-terrain
  // actors and only accept the actual Landscape surface.
  for(int attempt=0;attempt<24;attempt++){
   if(!cast({v.x,v.y,origin.z+5000},{v.x,v.y,origin.z-10000},ignore,p))break;
   auto hit=weak(p+164);if(hit&&isa(hit,landscape)){memcpy(&v.z,p+96,4);ground=true;break;}if(!hit)break;ignore.push_back(hit);
  }
  bool clear=ground;V target{v.x,v.y,v.z+100};v.z+=157.5f;
  if(clear)clear=((bool(*)(void*,void*))(base+0x9b5fd0))(c,&target);
  if(clear){ignore={owner,visual};if(cast(muzzle,target,ignore,p)){V hit;memcpy(&hit,p+88,12);float dx=hit.x-target.x,dy=hit.y-target.y,dz=hit.z-target.z;clear=dx*dx+dy*dy+dz*dz<10000;}}
  vertices.push_back(v);normals.push_back({0,0,1});uv.push_back({v.x/1000,v.y/1000});valid.push_back(clear);
 }
 // Unreal front faces require clockwise winding; the opposite order leaves
 // custom-depth outlines visible while the surface fill is culled.
 for(int r=0;r<rings;r++)for(int s=0;s<slices;s++){int a=r*(slices+1)+s,c=a+slices+1;auto add=[&](int x,int y,int z){if(valid[x]&&valid[y]&&valid[z]){triangles.push_back(x);triangles.push_back(z);triangles.push_back(y);}};add(a,c,a+1);add(a+1,c,c+1);}
 alignas(16)unsigned char params[512]{};int index=b.at(fn,L"SectionIndex");if(index<0){b.push(b.data,-3);return 1;}memcpy(params+index,&section,4);auto array=[&](const wchar_t* name,void* data,int count){int o=b.at(fn,name);if(o<0||o+16>512)return false;Array a{data,count,count};memcpy(params+o,&a,16);return true;};
 if(!array(L"Vertices",vertices.data(),(int)vertices.size())||!array(L"Triangles",triangles.data(),(int)triangles.size())||!array(L"Normals",normals.data(),(int)normals.size())||!array(L"UV0",uv.data(),(int)uv.size())){b.push(b.data,-4);return 1;}
 process(mesh,fn,params);b.push(b.data,1);b.push(b.data,triangles.size()/3);return 2;
}
