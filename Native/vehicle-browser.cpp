#define UNICODE
#define _UNICODE
#include "inventory-lua.h"
#include <commctrl.h>
#include <atomic>
#include <vector>
#include <fstream>
#include <sstream>
#include <algorithm>
#pragma comment(lib,"comctl32.lib")
namespace {
struct Row{int id;std::wstring label,code,team,category;uint64_t offset;int width,height,format,image=-1;};
std::vector<Row> rows;std::atomic<int> state{0},selected{0};std::atomic<bool> running{false};std::atomic<HWND> window{nullptr};HWND list,search,team,tabs,status,owner;HIMAGELIST images;HFONT font;
constexpr const wchar_t* categories[]={L"Tanks",L"Boats",L"Planes",L"Trains",L"Field Guns",L"Other"};
int lastTab=0;
std::wstring directory(){HMODULE self;GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)&directory,&self);wchar_t path[32768]{};GetModuleFileNameW(self,path,32768);std::wstring s(path);return s.substr(0,s.find_last_of(L"\\/")+1);}
std::wstring wide(const std::string& v){int n=MultiByteToWideChar(CP_UTF8,0,v.data(),(int)v.size(),nullptr,0);std::wstring out(n,0);MultiByteToWideChar(CP_UTF8,0,v.data(),(int)v.size(),out.data(),n);return out;}
struct Pixel{unsigned char b,g,r,a;};
Pixel color(unsigned short v){return {(unsigned char)((v&31)*255/31),(unsigned char)(((v>>5)&63)*255/63),(unsigned char)(((v>>11)&31)*255/31),255};}
HBITMAP icon(const Row& row,std::ifstream& pak){
 if(!row.offset||row.width<4||row.height<4||row.width>2048||row.height>2048)return nullptr;
 size_t bytes=((row.width+3)/4)*((row.height+3)/4)*(row.format==1?8:16);std::vector<unsigned char> data(bytes);pak.clear();pak.seekg(row.offset);pak.read((char*)data.data(),bytes);if(!pak)return nullptr;
 std::vector<Pixel> pixels(row.width*row.height);size_t at=0;
 for(int by=0;by<row.height;by+=4)for(int bx=0;bx<row.width;bx+=4){auto block=data.data()+at;unsigned char alpha[8]{255,255,255,255,255,255,255,255};uint64_t selectors=0;
  if(row.format==5){alpha[0]=block[0];alpha[1]=block[1];if(alpha[0]>alpha[1])for(int i=1;i<=6;i++)alpha[i+1]=(unsigned char)(((7-i)*alpha[0]+i*alpha[1])/7);else{for(int i=1;i<=4;i++)alpha[i+1]=(unsigned char)(((5-i)*alpha[0]+i*alpha[1])/5);alpha[6]=0;alpha[7]=255;}for(int i=0;i<6;i++)selectors|=uint64_t(block[2+i])<<(8*i);block+=8;}
  unsigned short c0=*(unsigned short*)block,c1=*(unsigned short*)(block+2);Pixel c[4]{color(c0),color(c1)};for(int k=0;k<3;k++){auto a=(unsigned char*)&c[0],b=(unsigned char*)&c[1];((unsigned char*)&c[2])[k]=(2*a[k]+b[k])/3;((unsigned char*)&c[3])[k]=(a[k]+2*b[k])/3;}c[2].a=c[3].a=255;
  if(row.format==1&&c0<=c1){for(int k=0;k<3;k++)((unsigned char*)&c[2])[k]=(((unsigned char*)&c[0])[k]+((unsigned char*)&c[1])[k])/2;c[3]={0,0,0,0};}
  uint32_t indices=*(uint32_t*)(block+4);for(int y=0;y<4;y++)for(int x=0;x<4;x++){int i=y*4+x;if(bx+x>=row.width||by+y>=row.height)continue;Pixel p=c[(indices>>(i*2))&3];if(row.format==5)p.a=alpha[(selectors>>(i*3))&7];pixels[(by+y)*row.width+bx+x]=p;}at+=row.format==1?8:16;
 }
 BITMAPINFO info{};info.bmiHeader={sizeof(BITMAPINFOHEADER),64,-64,1,32,BI_RGB};void* bits=nullptr;auto bitmap=CreateDIBSection(nullptr,&info,DIB_RGB_COLORS,&bits,nullptr,0);if(!bitmap)return nullptr;
 auto out=(Pixel*)bits;for(int y=0;y<64;y++)for(int x=0;x<64;x++){Pixel p=pixels[(y*row.height/64)*row.width+x*row.width/64];int a=p.a;out[y*64+x]={(unsigned char)((p.b*a+32*(255-a))/255),(unsigned char)((p.g*a+32*(255-a))/255),(unsigned char)((p.r*a+32*(255-a))/255),255};}return bitmap;
}
std::wstring lower(std::wstring s){for(auto& c:s)c=(wchar_t)towlower(c);return s;}
void populate(){wchar_t needle[256]{};GetWindowTextW(search,needle,256);auto filter=lower(needle);int faction=(int)SendMessageW(team,CB_GETCURSEL,0,0);
 SendMessageW(list,WM_SETREDRAW,FALSE,0);ListView_DeleteAllItems(list);int count=0;
 for(auto& r:rows){if(r.category!=categories[lastTab])continue;if(faction==1&&r.team==L"Colonial")continue;if(faction==2&&r.team==L"Warden")continue;if(faction==3&&r.team!=L"Neutral")continue;if(!filter.empty()&&lower(r.label+L" "+r.code).find(filter)==std::wstring::npos)continue;
  std::wstring label=r.label+L"\n"+r.team;LVITEMW item{};item.mask=LVIF_TEXT|LVIF_IMAGE|LVIF_PARAM;item.iItem=count++;item.pszText=label.data();item.iImage=r.image;item.lParam=r.id;ListView_InsertItem(list,&item);
 }
 SendMessageW(list,WM_SETREDRAW,TRUE,0);InvalidateRect(list,nullptr,TRUE);SetWindowTextW(status,(std::to_wstring(count)+L" vehicles - double-click or select Place to position a ghost").c_str());
}
void accept(HWND h){int i=ListView_GetNextItem(list,-1,LVNI_SELECTED);if(i<0)return;LVITEMW item{};item.mask=LVIF_PARAM;item.iItem=i;if(ListView_GetItem(list,&item)){selected.store((int)item.lParam);state.store(2);DestroyWindow(h);}}
LRESULT CALLBACK procedure(HWND h,UINT msg,WPARAM w,LPARAM l){
 if(msg==WM_SIZE){int width=LOWORD(l),height=HIWORD(l);MoveWindow(search,18,16,width-260,28,TRUE);MoveWindow(team,width-226,16,208,200,TRUE);MoveWindow(tabs,18,57,width-36,32,TRUE);MoveWindow(list,18,94,width-36,height-162,TRUE);MoveWindow(status,18,height-57,width-220,38,TRUE);MoveWindow(GetDlgItem(h,IDOK),width-190,height-53,82,30,TRUE);MoveWindow(GetDlgItem(h,IDCANCEL),width-100,height-53,82,30,TRUE);return 0;}
 if(msg==WM_COMMAND){if(LOWORD(w)==IDCANCEL){DestroyWindow(h);return 0;}if(LOWORD(w)==IDOK){accept(h);return 0;}if((LOWORD(w)==101&&HIWORD(w)==EN_CHANGE)||(LOWORD(w)==102&&HIWORD(w)==CBN_SELCHANGE)){populate();return 0;}}
 if(msg==WM_NOTIFY){auto n=(NMHDR*)l;if(n->hwndFrom==tabs&&n->code==TCN_SELCHANGE){int tab=TabCtrl_GetCurSel(tabs);if(tab>=0&&tab<TabCtrl_GetItemCount(tabs))lastTab=tab;populate();return 0;}if(n->hwndFrom==list&&n->code==NM_DBLCLK){accept(h);return 0;}}
 if(msg==WM_CLOSE){DestroyWindow(h);return 0;}if(msg==WM_DESTROY){window.store(nullptr);if(state.load()==1)state.store(3);PostQuitMessage(0);return 0;}return DefWindowProcW(h,msg,w,l);
}
BOOL CALLBACK findOwner(HWND h,LPARAM){DWORD pid;GetWindowThreadProcessId(h,&pid);wchar_t cls[128]{};GetClassNameW(h,cls,128);if(pid==GetCurrentProcessId()&&!wcscmp(cls,L"UnrealWindow")){owner=h;return FALSE;}return TRUE;}
DWORD WINAPI worker(void*){
 try{
  rows.clear();std::ifstream catalog(directory()+L"vehicle-browser.tsv");std::string line;if(!catalog)throw 2;
  while(std::getline(catalog,line)){std::stringstream stream(line);std::vector<std::string> c;std::string s;while(std::getline(stream,s,'\t'))c.push_back(s);if(c.size()!=9)continue;rows.push_back({std::stoi(c[0]),wide(c[1]),wide(c[2]),wide(c[3]),wide(c[4]),std::stoull(c[5]),std::stoi(c[6]),std::stoi(c[7]),std::stoi(c[8])});}
  if(rows.empty())throw 3;
  INITCOMMONCONTROLSEX controls{sizeof(controls),ICC_LISTVIEW_CLASSES|ICC_TAB_CLASSES};InitCommonControlsEx(&controls);WNDCLASSW cls{};cls.lpfnWndProc=procedure;cls.hInstance=GetModuleHandleW(nullptr);cls.hCursor=LoadCursorW(nullptr,IDC_ARROW);cls.hbrBackground=(HBRUSH)(COLOR_BTNFACE+1);cls.lpszClassName=L"FoxholeSandboxVehicleBrowser5";RegisterClassW(&cls);owner=nullptr;EnumWindows(findOwner,0);
  auto h=CreateWindowExW(WS_EX_DLGMODALFRAME,cls.lpszClassName,L"Sandbox vehicles - choose a vehicle to place",WS_OVERLAPPEDWINDOW,100,100,950,710,owner,nullptr,cls.hInstance,nullptr);if(!h)throw 1;window.store(h);
  font=CreateFontW(-17,0,0,0,FW_NORMAL,FALSE,FALSE,FALSE,DEFAULT_CHARSET,OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,CLEARTYPE_QUALITY,DEFAULT_PITCH,L"Segoe UI");
  search=CreateWindowExW(WS_EX_CLIENTEDGE,L"EDIT",L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|ES_AUTOHSCROLL,18,16,650,28,h,(HMENU)101,cls.hInstance,nullptr);SendMessageW(search,EM_SETCUEBANNER,TRUE,(LPARAM)L"Search vehicle name or code...");
  team=CreateWindowW(L"COMBOBOX",L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|CBS_DROPDOWNLIST,690,16,208,200,h,(HMENU)102,cls.hInstance,nullptr);for(auto s:{L"Both factions",L"Warden + neutral",L"Colonial + neutral",L"Neutral only"})SendMessageW(team,CB_ADDSTRING,0,(LPARAM)s);SendMessageW(team,CB_SETCURSEL,0,0);
  tabs=CreateWindowW(WC_TABCONTROLW,L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP,18,57,880,32,h,(HMENU)103,cls.hInstance,nullptr);for(auto s:categories){TCITEMW item{};item.mask=TCIF_TEXT;item.pszText=(wchar_t*)s;TabCtrl_InsertItem(tabs,TabCtrl_GetItemCount(tabs),&item);}
  TabCtrl_SetCurSel(tabs,lastTab);
  list=CreateWindowExW(WS_EX_CLIENTEDGE,WC_LISTVIEWW,L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|LVS_ICON|LVS_SINGLESEL|LVS_AUTOARRANGE|LVS_SHOWSELALWAYS,18,94,880,480,h,(HMENU)104,cls.hInstance,nullptr);ListView_SetExtendedListViewStyle(list,LVS_EX_DOUBLEBUFFER);ListView_SetIconSpacing(list,168,120);ListView_SetBkColor(list,RGB(32,32,32));ListView_SetTextBkColor(list,RGB(32,32,32));ListView_SetTextColor(list,RGB(240,240,240));
  status=CreateWindowW(L"STATIC",L"",WS_CHILD|WS_VISIBLE,18,600,650,38,h,(HMENU)105,cls.hInstance,nullptr);CreateWindowW(L"BUTTON",L"Place",WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_DEFPUSHBUTTON,710,600,82,30,h,(HMENU)IDOK,cls.hInstance,nullptr);CreateWindowW(L"BUTTON",L"Cancel",WS_CHILD|WS_VISIBLE|WS_TABSTOP,810,600,82,30,h,(HMENU)IDCANCEL,cls.hInstance,nullptr);
  for(HWND child=GetWindow(h,GW_CHILD);child;child=GetWindow(child,GW_HWNDNEXT))SendMessageW(child,WM_SETFONT,(WPARAM)font,TRUE);
  images=ImageList_Create(64,64,ILC_COLOR32,rows.size(),4);wchar_t exe[32768]{};GetModuleFileNameW(nullptr,exe,32768);std::wstring root(exe);for(int i=0;i<3;i++)root=root.substr(0,root.find_last_of(L"\\/"));std::ifstream pak(root+L"/Content/Paks/War-WindowsNoEditor.pak",std::ios::binary);
  for(auto& r:rows){auto image=icon(r,pak);if(image){r.image=ImageList_Add(images,image,nullptr);DeleteObject(image);}}
  ListView_SetImageList(list,images,LVSIL_NORMAL);populate();RECT rc;GetClientRect(h,&rc);SendMessageW(h,WM_SIZE,0,MAKELPARAM(rc.right,rc.bottom));if(owner)EnableWindow(owner,FALSE);ShowWindow(h,SW_SHOW);SetForegroundWindow(h);SetFocus(search);
  MSG msg;while(GetMessageW(&msg,nullptr,0,0)>0){if(msg.message==WM_KEYDOWN&&msg.wParam==VK_ESCAPE){DestroyWindow(h);continue;}if(msg.message==WM_KEYDOWN&&msg.wParam==VK_RETURN){accept(h);continue;}if(!IsDialogMessageW(h,&msg)){TranslateMessage(&msg);DispatchMessageW(&msg);}}
  if(owner){EnableWindow(owner,TRUE);SetForegroundWindow(owner);}ImageList_Destroy(images);DeleteObject(font);
 }catch(...){state.store(4);auto h=window.exchange(nullptr);if(h)DestroyWindow(h);if(owner)EnableWindow(owner,TRUE);}running.store(false);return 0;
}
}
extern "C" __declspec(dllexport) int vehicle_browser_open(void* L){ILua b(L);if(!b.ctor)return 0;bool idle=false;if(!running.compare_exchange_strong(idle,true)){b.push(b.data,0);return 1;}int expected=0;if(!state.compare_exchange_strong(expected,1)){running.store(false);b.push(b.data,0);return 1;}selected.store(0);auto t=CreateThread(nullptr,0,worker,nullptr,0,nullptr);if(!t){running.store(false);state.store(4);b.push(b.data,0);}else{CloseHandle(t);b.push(b.data,1);}return 1;}
extern "C" __declspec(dllexport) int vehicle_browser_result(void* L){ILua b(L);if(!b.ctor)return 0;b.push(b.data,running.load()?1:state.load());b.push(b.data,selected.load());return 2;}
extern "C" __declspec(dllexport) int vehicle_browser_reset(void* L){ILua b(L);if(!b.ctor)return 0;if(!running.load())state.store(0);return 0;}
extern "C" __declspec(dllexport) int vehicle_browser_cancel(void* L){ILua b(L);if(!b.ctor)return 0;auto h=window.load();if(h)PostMessageW(h,WM_CLOSE,0,0);return 0;}
