#include "inventory-lua.h"
#include <vector>
#include <atomic>
#include <algorithm>
namespace {
 std::atomic<int> state{0},value{0};std::atomic<HWND> dialogWindow{nullptr};int maximum=0,initial=0;
 void word(std::vector<unsigned char>& b,WORD v){b.push_back((unsigned char)v);b.push_back((unsigned char)(v>>8));}
 void dword(std::vector<unsigned char>& b,DWORD v){word(b,(WORD)v);word(b,(WORD)(v>>16));}
 void text(std::vector<unsigned char>& b,const wchar_t* s){while(*s)word(b,*s++);word(b,0);}
 void align(std::vector<unsigned char>& b){while(b.size()%4)b.push_back(0);}
 void control(std::vector<unsigned char>& b,DWORD style,short x,short y,short w,short h,WORD id,WORD cls,const wchar_t* label){
  align(b);dword(b,style|WS_CHILD|WS_VISIBLE);dword(b,0);word(b,x);word(b,y);word(b,w);word(b,h);word(b,id);word(b,0xffff);word(b,cls);text(b,label);word(b,0);
 }
 INT_PTR CALLBACK procedure(HWND h,UINT msg,WPARAM w,LPARAM){
  if(msg==WM_INITDIALOG){
   dialogWindow.store(h);auto label=L"Set quantity (0 to "+std::to_wstring(maximum)+L"):";SetDlgItemTextW(h,100,label.c_str());SetDlgItemInt(h,101,initial,FALSE);SendDlgItemMessageW(h,101,EM_SETSEL,0,-1);
   RECT r{},owner{};GetWindowRect(h,&r);auto parent=GetWindow(h,GW_OWNER);if(parent)GetWindowRect(parent,&owner);else SystemParametersInfoW(SPI_GETWORKAREA,0,&owner,0);
   SetWindowPos(h,HWND_TOP,owner.left+(owner.right-owner.left-r.right+r.left)/2,owner.top+(owner.bottom-owner.top-r.bottom+r.top)/2,0,0,SWP_NOSIZE);SetFocus(GetDlgItem(h,101));return FALSE;
  }
  if(msg==WM_CLOSE){EndDialog(h,IDCANCEL);return TRUE;}
  if(msg==WM_COMMAND&&LOWORD(w)==IDCANCEL){EndDialog(h,IDCANCEL);return TRUE;}
  if(msg==WM_COMMAND&&LOWORD(w)==IDOK){
   wchar_t input[64]{};GetDlgItemTextW(h,101,input,64);wchar_t* end=nullptr;auto amount=wcstoll(input,&end,10);
   if(!input[0]||!end||*end||amount<0||amount>maximum){MessageBoxW(h,L"Enter a whole number within the displayed range.",L"Invalid quantity",MB_OK|MB_ICONWARNING);SetFocus(GetDlgItem(h,101));return TRUE;}
   value.store((int)amount);EndDialog(h,IDOK);return TRUE;
  }
  return FALSE;
 }
 BOOL CALLBACK findWindow(HWND h,LPARAM ptr){DWORD pid=0;GetWindowThreadProcessId(h,&pid);wchar_t cls[128]{};GetClassNameW(h,cls,128);if(pid==GetCurrentProcessId()&&wcscmp(cls,L"UnrealWindow")==0){*(HWND*)ptr=h;return FALSE;}return TRUE;}
 DWORD WINAPI worker(void*){
  std::vector<unsigned char> b;dword(b,WS_POPUP|WS_CAPTION|WS_SYSMENU|DS_MODALFRAME|DS_SETFONT);dword(b,0);word(b,4);word(b,0);word(b,0);word(b,250);word(b,85);word(b,0);word(b,0);text(b,L"Stockpile quantity");word(b,9);text(b,L"Segoe UI");
  control(b,SS_LEFT,12,10,226,15,100,0x82,L"");control(b,WS_BORDER|WS_TABSTOP|ES_NUMBER|ES_AUTOHSCROLL,12,29,226,16,101,0x81,L"");
  control(b,WS_TABSTOP|BS_DEFPUSHBUTTON,124,58,54,16,IDOK,0x80,L"Set");control(b,WS_TABSTOP|BS_PUSHBUTTON,184,58,54,16,IDCANCEL,0x80,L"Cancel");
  HWND owner=nullptr;EnumWindows(findWindow,(LPARAM)&owner);auto result=DialogBoxIndirectParamW(GetModuleHandleW(nullptr),(DLGTEMPLATE*)b.data(),owner,procedure,0);dialogWindow.store(nullptr);state.store(result==IDOK?2:result==IDCANCEL?3:4);return 0;
 }
}
extern "C" __declspec(dllexport) int quantity_dialog(void* L){ILua b(L);if(!b.ctor)return 0;int cap=(int)b.integer(b.data,1),start=(int)b.integer(b.data,1);int expected=0;
 if(cap<0||cap>32767||!state.compare_exchange_strong(expected,1)){b.push(b.data,0);return 1;}maximum=cap;initial=std::max(0,std::min(cap,start));auto thread=CreateThread(nullptr,0,worker,nullptr,0,nullptr);if(!thread){state.store(4);b.push(b.data,0);return 1;}CloseHandle(thread);b.push(b.data,1);return 1;}
extern "C" __declspec(dllexport) int quantity_result(void* L){ILua b(L);if(!b.ctor)return 0;b.push(b.data,state.load());b.push(b.data,value.load());return 2;}
extern "C" __declspec(dllexport) int quantity_reset(void* L){ILua b(L);if(!b.ctor)return 0;if(state.load()!=1)state.store(0);b.push(b.data,1);return 1;}
extern "C" __declspec(dllexport) int quantity_cancel(void* L){ILua b(L);if(!b.ctor)return 0;auto h=dialogWindow.load();if(h)PostMessageW(h,WM_CLOSE,0,0);b.push(b.data,1);return 1;}
