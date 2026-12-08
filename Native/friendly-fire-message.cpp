// Sandbox friendly fire: the native friendly-damage tracker (exe rva 0x11a61a0)
// calls the "excessive friendly fire" chat broadcast (rva 0x11a6340) from rva
// 0x11a62a8 whenever a running total passes a small limit. While AI hits deal
// real damage, that one call is replaced by a 5-byte NOP; restoring writes the
// original call back. Bytes are checked first, so another game build is left alone.
#include "inventory-lua.h"
#include "explorer-build.h"
#include <cstring>
#define kCallSite ((uintptr_t)0x11a62a8)
#define kBroadcast ((uintptr_t)0x11a6340)
static const unsigned char kNop[5]={0x0f,0x1f,0x44,0x00,0x00};
static bool supported(){auto b=(uintptr_t)GetModuleHandleW(nullptr);auto nt=(IMAGE_NT_HEADERS64*)(b+((IMAGE_DOS_HEADER*)b)->e_lfanew);return explorerBuildId()!=ExplorerBuildUnknown;}
static void original(unsigned char*out){int32_t rel=(int32_t)(kBroadcast-(kCallSite+5));out[0]=0xe8;memcpy(out+1,&rel,4);}
static bool write(unsigned char*site,const unsigned char*bytes){
 DWORD old=0;if(!VirtualProtect(site,5,PAGE_EXECUTE_READWRITE,&old))return false;
 memcpy(site,bytes,5);DWORD unused=0;VirtualProtect(site,5,old,&unused);FlushInstructionCache(GetCurrentProcess(),site,5);return true;
}
// suppress_friendly_fire_message(1) suppresses, (0) restores.
// Returns 1 when the site is in the requested state, 0 on another game build,
// -1 when the bytes match neither state, -2 when the page could not be written.
extern "C" __declspec(dllexport)int suppress_friendly_fire_message(void*L){
 ILua b(L);if(!b.ctor)return 0;
 bool suppress=b.integer(b.data,1)!=0;
 if(!supported()){b.push(b.data,0);return 1;}
 auto site=(unsigned char*)GetModuleHandleW(nullptr)+kCallSite;
 unsigned char call[5];original(call);
 const unsigned char*want=suppress?kNop:call;const unsigned char*from=suppress?call:kNop;
 if(memcmp(site,want,5)==0){b.push(b.data,1);return 1;}
 if(memcmp(site,from,5)!=0){b.push(b.data,-1);return 1;}
 b.push(b.data,write(site,want)?1:-2);return 1;
}
