#pragma once
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <cstdint>
#include <string>
#include <string_view>
struct ILua {
 alignas(16) unsigned char data[512]{};HMODULE ue;
 void(*ctor)(void*,void*);void(*dtor)(void*);int64_t(*integer)(void*,int);void(*push)(void*,int64_t);void(*text)(void*,std::string_view);
 void*(*property)(void*,const wchar_t*);const int&(*offset)(void*);const int&(*size)(void*);void*(*reallocMemory)(void*,uint64_t,uint32_t);
 ILua(void* L){ue=GetModuleHandleW(L"UE4SS.dll");
 #define IP(field,name) field=(decltype(field))GetProcAddress(ue,name)
 IP(ctor,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z");IP(dtor,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ");IP(integer,"?get_integer@Lua@LuaMadeSimple@RC@@QEBA_JH@Z");IP(push,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z");IP(text,"?set_string@Lua@LuaMadeSimple@RC@@QEBAXV?$basic_string_view@DU?$char_traits@D@std@@@std@@@Z");
 IP(property,"?GetPropertyByNameInChain@UObject@Unreal@RC@@QEAAPEAVFProperty@23@PEB_W@Z");IP(offset,"?GetOffset_Internal@FProperty@Unreal@RC@@QEBAAEBHXZ");IP(size,"?GetPropertiesSize@UStruct@Unreal@RC@@QEBAAEBHXZ");IP(reallocMemory,"?Realloc@FMemory@Unreal@RC@@SAPEAXPEAX_KI@Z");
 #undef IP
 if(ctor&&dtor&&integer&&push&&text&&property&&offset&&size&&reallocMemory)ctor(data,L);else ctor=nullptr;
 }
 ~ILua(){if(ctor)dtor(data);}
 int at(void* obj,const wchar_t* name){auto p=property(obj,name);return p?offset(p):-1;}
 std::string name(uint64_t value){
  auto convert=(void*(*)(void*,void*))GetProcAddress(ue,"?ToString@FName@Unreal@RC@@QEAA?AV?$basic_string@_WU?$char_traits@_W@std@@V?$allocator@_W@2@@std@@XZ");
  std::wstring out;if(convert)convert(&value,&out);int n=WideCharToMultiByte(CP_UTF8,0,out.data(),(int)out.size(),nullptr,0,nullptr,nullptr);std::string result(n,' ');if(n)WideCharToMultiByte(CP_UTF8,0,out.data(),(int)out.size(),result.data(),n,nullptr,nullptr);return result;
 }
};
