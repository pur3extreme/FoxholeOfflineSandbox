#define NOMINMAX
#include "explorer-build.h"
#include <windows.h>
#include <cstdint>
#include <cstring>
#include <string>
#include <string_view>
#include <vector>
#include <atomic>
#include <algorithm>
#include "inventory-lua.h"
namespace {
 using Retrieve=void(*)(void*,void*,void*,void*,uint64_t,uint8_t,uint16_t,bool);
 Retrieve original=nullptr;unsigned char* activeWorld=nullptr;unsigned char* activePc=nullptr;void* activeStockpile=nullptr;int activeIndex=0;
 void* volatile pending=nullptr;uint64_t pendingCode=0;int pendingType=0;
 bool scoped(void* pc){__try{return pc==activePc&&activePc&&activeWorld&&activePc[0xf0]==3&&*(int*)(activePc+0xc)==activeIndex&&!*(void**)(activeWorld+0x38);}__except(EXCEPTION_EXECUTE_HANDLER){return false;}}
 void retrieve(void* pc,void* from,void* to,void* name,uint64_t code,uint8_t type,uint16_t amount,bool extra){
  if(scoped(pc)&&activeStockpile&&from==activeStockpile&&type==1){pendingCode=code;pendingType=type;InterlockedExchangePointer(&pending,from);return;}
  original(pc,from,to,name,code,type,amount,extra);
 }
 struct Array{unsigned char* data;int count,capacity;};
}
extern "C" __declspec(dllexport) int inventory_activate(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto stockpile=(void*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!world||!pc||!explorerBuildSupported(base)||pc[0xf0]!=3||*(void**)(world+0x38)){b.push(b.data,0);return 1;}
 if(!original){
  auto site=(unsigned char*)(base+0xc9c8f0);const unsigned char expected[14]={0x48,0x89,0x5c,0x24,0x08,0x48,0x89,0x74,0x24,0x10,0x55,0x57,0x41,0x56};
  if(memcmp(site,expected,14)){b.push(b.data,-1);return 1;}
  auto trampoline=(unsigned char*)VirtualAlloc(nullptr,28,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!trampoline){b.push(b.data,-2);return 1;}
  const unsigned char jump[6]={0xff,0x25,0,0,0,0};memcpy(trampoline,site,14);memcpy(trampoline+14,jump,6);auto next=site+14;memcpy(trampoline+20,&next,8);
  DWORD old;if(!VirtualProtect(site,14,PAGE_EXECUTE_READWRITE,&old)){VirtualFree(trampoline,0,MEM_RELEASE);b.push(b.data,-3);return 1;}
  original=(Retrieve)trampoline;unsigned char patch[14];memcpy(patch,jump,6);auto hook=&retrieve;memcpy(patch+6,&hook,8);memcpy(site,patch,14);FlushInstructionCache(GetCurrentProcess(),site,14);VirtualProtect(site,14,old,&old);
 }
 activeWorld=world;activePc=pc;activeIndex=*(int*)(pc+0xc);activeStockpile=stockpile;InterlockedExchangePointer(&pending,nullptr);b.push(b.data,1);return 1;
}
extern "C" __declspec(dllexport) int inventory_event(void* L){ILua b(L);if(!b.ctor)return 0;auto item=InterlockedExchangePointer(&pending,nullptr);b.push(b.data,item&&scoped(activePc)?(int64_t)item:0);b.text(b.data,item?b.name(pendingCode):"");b.push(b.data,pendingType);return 3;}
extern "C" __declspec(dllexport) int inventory_screen(void* L){ILua b(L);if(!b.ctor)return 0;auto pc=(unsigned char*)b.integer(b.data,1);b.push(b.data,pc?*(int*)(pc+0xf90):-1);return 1;}
extern "C" __declspec(dllexport) int inventory_open(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto actor=(unsigned char*)b.integer(b.data,1);auto hammer=(unsigned char*)b.integer(b.data,1);auto base=(uintptr_t)GetModuleHandleW(nullptr);
 if(!world||!pc||!actor||!explorerBuildSupported(base)||pc[0xf0]!=3||actor[0xf0]!=3||*(void**)(world+0x38)){b.push(b.data,0);return 1;}
 int screen=*(int*)(actor+0x3e8);if(screen<=0||screen>100){b.push(b.data,0);return 1;}
 const unsigned char mode[]={0x80,0xb9,0x50,0x09,0x00,0x00,0x00,0x74,0x10,0x80,0xb9,0x6c,0x09,0x00,0x00,0x00};
 if(hammer&&hammer[0xa1c]&&memcmp((void*)(base+0xa61380),mode,sizeof(mode))==0)((bool(*)(void*))(base+0xa61380))(hammer+0xb0);
 ((void(*)(void*,void*,unsigned char,int))(base+0xb5a980))(pc,actor,3,screen);b.push(b.data,*(int*)(pc+0xf90)==screen?1:0);return 1;
}
extern "C" __declspec(dllexport) int stockpile_set(void* L){
 ILua b(L);if(!b.ctor)return 0;auto world=(unsigned char*)b.integer(b.data,1);auto pc=(unsigned char*)b.integer(b.data,1);auto component=(unsigned char*)b.integer(b.data,1);auto entry=(void*)b.integer(b.data,1);
 uint64_t code=(uint32_t)b.integer(b.data,1);code|=(uint64_t)(uint32_t)b.integer(b.data,1)<<32;int amount=(int)b.integer(b.data,1);
 if(!world||!pc||!component||!entry||!explorerBuildSupported((uintptr_t)GetModuleHandleW(nullptr))||pc[0xf0]!=3||*(void**)(world+0x38)||amount<0||amount>32767){b.push(b.data,0);return 1;}
 int off=b.at(component,L"Items"),stride=b.size(entry),co=b.at(entry,L"CodeName"),qo=b.at(entry,L"Quantity");
 if(off<0||stride<10||stride>128||co<0||qo<0){b.push(b.data,0);return 1;}
 auto a=(Array*)(component+off);if(a->count<0||a->count>2048||a->capacity<a->count||(a->count&&!a->data)){b.push(b.data,0);return 1;}
 int index=-1;for(int i=0;i<a->count;i++)if(*(uint64_t*)(a->data+i*stride+co)==code){index=i;break;}
 if(index>=0&&amount==0){memmove(a->data+index*stride,a->data+(index+1)*stride,(a->count-index-1)*stride);a->count--;b.push(b.data,1);return 1;}
 if(index<0&&amount>0){
  if(a->count>=2048){b.push(b.data,0);return 1;}
  if(a->count==a->capacity){int capacity=std::min(2048,std::max(8,a->capacity*2));auto data=(unsigned char*)b.reallocMemory(a->data,(uint64_t)capacity*stride,0);if(!data){b.push(b.data,0);return 1;}a->data=data;a->capacity=capacity;}
  index=a->count++;memset(a->data+index*stride,0,stride);memcpy(a->data+index*stride+co,&code,8);
 }
 if(index>=0) *(int16_t*)(a->data+index*stride+qo)=(int16_t)amount;b.push(b.data,1);return 1;
}
