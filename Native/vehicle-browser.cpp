#define UNICODE
#define _UNICODE
#include "inventory-lua.h"
#include <commctrl.h>
#include <atomic>
#include <vector>
#include <fstream>
#include <sstream>
#include <algorithm>
#include <unordered_map>
#include <cstring>
#pragma comment(lib,"comctl32.lib")
namespace {
struct Row{int id;std::wstring label,code,team,category;std::string asset;int image=-1;bool vet=false;};
std::vector<Row> rows;std::atomic<int> state{0},selected{0},vetting{0};std::atomic<bool> running{false};std::atomic<HWND> window{nullptr};HWND list,search,team,vet,tabs,status,owner;HIMAGELIST images;HFONT font;
constexpr const wchar_t* categories[]={L"Tanks",L"Boats",L"Planes",L"Trains",L"Field Guns",L"Other"};
int lastTab=0,lastVet=0;
std::wstring directory(){HMODULE self;GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)&directory,&self);wchar_t path[32768]{};GetModuleFileNameW(self,path,32768);std::wstring s(path);return s.substr(0,s.find_last_of(L"\\/")+1);}
std::wstring wide(const std::string& v){int n=MultiByteToWideChar(CP_UTF8,0,v.data(),(int)v.size(),nullptr,0);std::wstring out(n,0);MultiByteToWideChar(CP_UTF8,0,v.data(),(int)v.size(),out.data(),n);return out;}
struct Pixel{unsigned char b,g,r,a;};
Pixel color(unsigned short v){return {(unsigned char)((v&31)*255/31),(unsigned char)(((v>>5)&63)*255/63),(unsigned char)(((v>>11)&31)*255/31),255};}
// Icons are looked up by archive path in the pak index each time the browser opens, so a game patch
// that moves data inside War-WindowsNoEditor.pak does not break them. Supports the v8 pak layout with
// uncompressed, unencrypted entries (what Foxhole ships); anything else just leaves text labels.
std::unordered_map<std::string,std::pair<uint64_t,uint64_t>> pakIndex(std::ifstream& pak){
 std::unordered_map<std::string,std::pair<uint64_t,uint64_t>> out;pak.clear();pak.seekg(0,std::ios::end);int64_t end=pak.tellg();if(end<300)return out;
 unsigned char tail[300];pak.seekg(end-300);pak.read((char*)tail,300);if(!pak)return out;int at=-1;for(int i=300-24;i>=0;i--)if(*(uint32_t*)(tail+i)==0x5A6F12E1){at=i;break;}
 if(at<0||*(uint32_t*)(tail+at+4)!=8)return out;int64_t offset=*(int64_t*)(tail+at+8),size=*(int64_t*)(tail+at+16);if(offset<0||size<=0||size>256ll<<20||offset+size>end)return out;
 std::vector<unsigned char> d(size);pak.seekg(offset);pak.read((char*)d.data(),size);if(!pak)return out;size_t pos=0;
 auto fits=[&](size_t n){return pos+n<=d.size();};
 auto fstring=[&](std::string& s)->bool{if(!fits(4))return false;int n=*(int*)(d.data()+pos);pos+=4;if(n<0){size_t bytes=size_t(-n)*2;if(!fits(bytes))return false;std::wstring w((wchar_t*)(d.data()+pos),size_t(-n)-1);pos+=bytes;int m=WideCharToMultiByte(CP_UTF8,0,w.data(),(int)w.size(),nullptr,0,nullptr,nullptr);s.assign(m,0);WideCharToMultiByte(CP_UTF8,0,w.data(),(int)w.size(),s.data(),m,nullptr,nullptr);}else{if(!fits(n))return false;s.assign((char*)d.data()+pos,n?n-1:0);pos+=n;}return true;};
 std::string name;if(!fstring(name)||!fits(4))return out;int count=*(int*)(d.data()+pos);pos+=4;
 for(int i=0;i<count;i++){if(!fstring(name)||!fits(48))break;int64_t o=*(int64_t*)(d.data()+pos),sz=*(int64_t*)(d.data()+pos+8);uint32_t method=*(uint32_t*)(d.data()+pos+24);pos+=48;
  if(method){if(!fits(4))break;pos+=4+16*size_t(*(uint32_t*)(d.data()+pos));}if(!fits(5))break;bool encrypted=d[pos];pos+=5;if(!method&&!encrypted)out.emplace(name,std::make_pair(uint64_t(o)+53,uint64_t(sz)));}
 return out;
}
struct Texture{const unsigned char* data=nullptr;int width=0,height=0,format=0;}; // format: 1 DXT1, 5 DXT5, 2 BGRA8
Texture texture(const std::vector<unsigned char>& b){
 static const std::pair<std::string,int> formats[]={{std::string("\x08\0\0\0PF_DXT1\0",12),1},{std::string("\x08\0\0\0PF_DXT5\0",12),5},{std::string("\x0c\0\0\0PF_B8G8R8A8\0",16),2}};
 for(size_t i=12;i+16<b.size();i++)for(auto& [tag,format]:formats){
  if(i+tag.size()>b.size()||memcmp(b.data()+i,tag.data(),tag.size()))continue;int w=*(int*)(b.data()+i-12),h=*(int*)(b.data()+i-8),slices=*(int*)(b.data()+i-4);if(w<=0||h<=0||w>4096||h>4096||slices!=1)continue;
  size_t at=i+tag.size()+4;if(at+4>b.size())return {};int mips=*(int*)(b.data()+at);at+=4;
  for(int m=0;m<mips&&at+24<=b.size();m++){uint32_t flags=*(uint32_t*)(b.data()+at+4);int count=*(int*)(b.data()+at+8);at+=24;bool inline_=!(flags&0x121);
   size_t expected=format==2?size_t(w)*h*4:size_t((w+3)/4)*((h+3)/4)*(format==1?8:16);
   if(inline_&&count>=0&&size_t(count)==expected&&at+expected<=b.size())return {b.data()+at,w,h,format};
   if(inline_&&count>0)at+=count;at+=12;w=std::max(1,w>>1);h=std::max(1,h>>1);}
  return {};
 }
 return {};
}
HBITMAP icon(const Row& row,std::ifstream& pak,const std::unordered_map<std::string,std::pair<uint64_t,uint64_t>>& index){
 auto entry=index.find(row.asset);if(row.asset.empty()||entry==index.end()||entry->second.second>(16u<<20))return nullptr;
 std::vector<unsigned char> blob(entry->second.second);pak.clear();pak.seekg(entry->second.first);pak.read((char*)blob.data(),blob.size());if(!pak)return nullptr;
 auto tex=texture(blob);if(!tex.data||tex.width<4||tex.height<4)return nullptr;auto data=tex.data;
 std::vector<Pixel> pixels(size_t(tex.width)*tex.height);size_t at=0;
 if(tex.format==2)memcpy(pixels.data(),data,pixels.size()*4);
 else for(int by=0;by<tex.height;by+=4)for(int bx=0;bx<tex.width;bx+=4){auto block=data+at;unsigned char alpha[8]{255,255,255,255,255,255,255,255};uint64_t selectors=0;
  if(tex.format==5){alpha[0]=block[0];alpha[1]=block[1];if(alpha[0]>alpha[1])for(int i=1;i<=6;i++)alpha[i+1]=(unsigned char)(((7-i)*alpha[0]+i*alpha[1])/7);else{for(int i=1;i<=4;i++)alpha[i+1]=(unsigned char)(((5-i)*alpha[0]+i*alpha[1])/5);alpha[6]=0;alpha[7]=255;}for(int i=0;i<6;i++)selectors|=uint64_t(block[2+i])<<(8*i);block+=8;}
  unsigned short c0=*(unsigned short*)block,c1=*(unsigned short*)(block+2);Pixel c[4]{color(c0),color(c1)};for(int k=0;k<3;k++){auto a=(unsigned char*)&c[0],b=(unsigned char*)&c[1];((unsigned char*)&c[2])[k]=(2*a[k]+b[k])/3;((unsigned char*)&c[3])[k]=(a[k]+2*b[k])/3;}c[2].a=c[3].a=255;
  if(tex.format==1&&c0<=c1){for(int k=0;k<3;k++)((unsigned char*)&c[2])[k]=(((unsigned char*)&c[0])[k]+((unsigned char*)&c[1])[k])/2;c[3]={0,0,0,0};}
  uint32_t indices=*(uint32_t*)(block+4);for(int y=0;y<4;y++)for(int x=0;x<4;x++){int i=y*4+x;if(bx+x>=tex.width||by+y>=tex.height)continue;Pixel p=c[(indices>>(i*2))&3];if(tex.format==5)p.a=alpha[(selectors>>(i*3))&7];pixels[size_t(by+y)*tex.width+bx+x]=p;}at+=tex.format==1?8:16;
 }
 BITMAPINFO info{};info.bmiHeader={sizeof(BITMAPINFOHEADER),64,-64,1,32,BI_RGB};void* bits=nullptr;auto bitmap=CreateDIBSection(nullptr,&info,DIB_RGB_COLORS,&bits,nullptr,0);if(!bitmap)return nullptr;
 auto out=(Pixel*)bits;for(int y=0;y<64;y++)for(int x=0;x<64;x++){Pixel p=pixels[size_t(y*tex.height/64)*tex.width+x*tex.width/64];int a=p.a;out[y*64+x]={(unsigned char)((p.b*a+32*(255-a))/255),(unsigned char)((p.g*a+32*(255-a))/255),(unsigned char)((p.r*a+32*(255-a))/255),255};}return bitmap;
}
std::wstring lower(std::wstring s){for(auto& c:s)c=(wchar_t)towlower(c);return s;}
void populate(){wchar_t needle[256]{};GetWindowTextW(search,needle,256);auto filter=lower(needle);int faction=(int)SendMessageW(team,CB_GETCURSEL,0,0);int level=(int)SendMessageW(vet,CB_GETCURSEL,0,0);if(level<0)level=0;lastVet=level;int unvettable=0;
 SendMessageW(list,WM_SETREDRAW,FALSE,0);ListView_DeleteAllItems(list);int count=0;
 for(auto& r:rows){if(r.category!=categories[lastTab])continue;if(faction==1&&r.team==L"Colonial")continue;if(faction==2&&r.team==L"Warden")continue;if(faction==3&&r.team!=L"Neutral")continue;if(!filter.empty()&&lower(r.label+L" "+r.code).find(filter)==std::wstring::npos)continue;
  std::wstring label=r.label;if(level>0&&!r.vet){label+=L" (no vet)";unvettable++;}LVITEMW item{};item.mask=LVIF_TEXT|LVIF_IMAGE|LVIF_PARAM;item.iItem=count++;item.pszText=label.data();item.iImage=r.image;item.lParam=r.id;ListView_InsertItem(list,&item);
 }
 SendMessageW(list,WM_SETREDRAW,TRUE,0);InvalidateRect(list,nullptr,TRUE);std::wstring text=std::to_wstring(count)+L" vehicles (blue Warden, green Colonial, white neutral) - double-click or Place to position a ghost";if(level>0&&unvettable)text+=L"\n"+std::to_wstring(unvettable)+L" marked (no vet) spawn as normal vehicles";SetWindowTextW(status,text.c_str());
}
void accept(HWND h){int i=ListView_GetNextItem(list,-1,LVNI_SELECTED);if(i<0)return;LVITEMW item{};item.mask=LVIF_PARAM;item.iItem=i;if(ListView_GetItem(list,&item)){selected.store((int)item.lParam);int level=(int)SendMessageW(vet,CB_GETCURSEL,0,0);vetting.store(level>0?level:0);state.store(2);DestroyWindow(h);}}
LRESULT CALLBACK procedure(HWND h,UINT msg,WPARAM w,LPARAM l){
 if(msg==WM_SIZE){int width=LOWORD(l),height=HIWORD(l);MoveWindow(search,18,16,width-404,28,TRUE);MoveWindow(vet,width-370,16,130,200,TRUE);MoveWindow(team,width-226,16,208,200,TRUE);MoveWindow(tabs,18,57,width-36,32,TRUE);MoveWindow(list,18,94,width-36,height-162,TRUE);MoveWindow(status,18,height-57,width-220,38,TRUE);MoveWindow(GetDlgItem(h,IDOK),width-190,height-53,82,30,TRUE);MoveWindow(GetDlgItem(h,IDCANCEL),width-100,height-53,82,30,TRUE);return 0;}
 if(msg==WM_COMMAND){if(LOWORD(w)==IDCANCEL){DestroyWindow(h);return 0;}if(LOWORD(w)==IDOK){accept(h);return 0;}if((LOWORD(w)==101&&HIWORD(w)==EN_CHANGE)||((LOWORD(w)==102||LOWORD(w)==106)&&HIWORD(w)==CBN_SELCHANGE)){populate();return 0;}}
 if(msg==WM_NOTIFY){auto n=(NMHDR*)l;if(n->hwndFrom==tabs&&n->code==TCN_SELCHANGE){int tab=TabCtrl_GetCurSel(tabs);if(tab>=0&&tab<TabCtrl_GetItemCount(tabs))lastTab=tab;populate();return 0;}if(n->hwndFrom==list&&n->code==NM_DBLCLK){accept(h);return 0;}
  // Faction is shown by label colour: icon-view labels cannot hold a line break, so "name\nfaction" ran together.
  if(n->hwndFrom==list&&n->code==NM_CUSTOMDRAW){auto cd=(NMLVCUSTOMDRAW*)l;if(cd->nmcd.dwDrawStage==CDDS_PREPAINT)return CDRF_NOTIFYITEMDRAW;if(cd->nmcd.dwDrawStage==CDDS_ITEMPREPAINT){int id=(int)cd->nmcd.lItemlParam;for(auto& r:rows)if(r.id==id){cd->clrText=r.team==L"Warden"?RGB(125,175,255):r.team==L"Colonial"?RGB(140,215,120):RGB(235,235,235);break;}return CDRF_DODEFAULT;}}}
 if(msg==WM_CLOSE){DestroyWindow(h);return 0;}if(msg==WM_DESTROY){window.store(nullptr);if(state.load()==1)state.store(3);PostQuitMessage(0);return 0;}return DefWindowProcW(h,msg,w,l);
}
BOOL CALLBACK findOwner(HWND h,LPARAM){DWORD pid;GetWindowThreadProcessId(h,&pid);wchar_t cls[128]{};GetClassNameW(h,cls,128);if(pid==GetCurrentProcessId()&&!wcscmp(cls,L"UnrealWindow")){owner=h;return FALSE;}return TRUE;}
DWORD WINAPI worker(void*){
 try{
  rows.clear();std::ifstream catalog(directory()+L"vehicle-browser.tsv");std::string line;if(!catalog)throw 2;
  while(std::getline(catalog,line)){std::stringstream stream(line);std::vector<std::string> c;std::string s;while(std::getline(stream,s,'\t'))c.push_back(s);if(c.size()<9)continue;Row row{std::stoi(c[0]),wide(c[1]),wide(c[2]),wide(c[3]),wide(c[4]),c[5]};row.vet=c.size()>9&&c[9]=="1";rows.push_back(row);}
  if(rows.empty())throw 3;
  INITCOMMONCONTROLSEX controls{sizeof(controls),ICC_LISTVIEW_CLASSES|ICC_TAB_CLASSES};InitCommonControlsEx(&controls);WNDCLASSW cls{};cls.lpfnWndProc=procedure;cls.hInstance=GetModuleHandleW(nullptr);cls.hCursor=LoadCursorW(nullptr,IDC_ARROW);cls.hbrBackground=(HBRUSH)(COLOR_BTNFACE+1);cls.lpszClassName=L"FoxholeSandboxVehicleBrowser6";RegisterClassW(&cls);owner=nullptr;EnumWindows(findOwner,0);
  auto h=CreateWindowExW(WS_EX_DLGMODALFRAME,cls.lpszClassName,L"Sandbox vehicles - choose a vehicle to place",WS_OVERLAPPEDWINDOW,100,100,950,710,owner,nullptr,cls.hInstance,nullptr);if(!h)throw 1;window.store(h);
  font=CreateFontW(-17,0,0,0,FW_NORMAL,FALSE,FALSE,FALSE,DEFAULT_CHARSET,OUT_DEFAULT_PRECIS,CLIP_DEFAULT_PRECIS,CLEARTYPE_QUALITY,DEFAULT_PITCH,L"Segoe UI");
  search=CreateWindowExW(WS_EX_CLIENTEDGE,L"EDIT",L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|ES_AUTOHSCROLL,18,16,650,28,h,(HMENU)101,cls.hInstance,nullptr);SendMessageW(search,EM_SETCUEBANNER,TRUE,(LPARAM)L"Search vehicle name or code...");
  team=CreateWindowW(L"COMBOBOX",L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|CBS_DROPDOWNLIST,690,16,208,200,h,(HMENU)102,cls.hInstance,nullptr);for(auto s:{L"Both factions",L"Warden + neutral",L"Colonial + neutral",L"Neutral only"})SendMessageW(team,CB_ADDSTRING,0,(LPARAM)s);SendMessageW(team,CB_SETCURSEL,0,0);
  vet=CreateWindowW(L"COMBOBOX",L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|CBS_DROPDOWNLIST,550,16,130,200,h,(HMENU)106,cls.hInstance,nullptr);for(auto s:{L"Vet: None",L"Vet 1",L"Vet 2"})SendMessageW(vet,CB_ADDSTRING,0,(LPARAM)s);SendMessageW(vet,CB_SETCURSEL,lastVet,0);
  tabs=CreateWindowW(WC_TABCONTROLW,L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP,18,57,880,32,h,(HMENU)103,cls.hInstance,nullptr);for(auto s:categories){TCITEMW item{};item.mask=TCIF_TEXT;item.pszText=(wchar_t*)s;TabCtrl_InsertItem(tabs,TabCtrl_GetItemCount(tabs),&item);}
  TabCtrl_SetCurSel(tabs,lastTab);
  list=CreateWindowExW(WS_EX_CLIENTEDGE,WC_LISTVIEWW,L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|LVS_ICON|LVS_SINGLESEL|LVS_AUTOARRANGE|LVS_SHOWSELALWAYS,18,94,880,480,h,(HMENU)104,cls.hInstance,nullptr);ListView_SetExtendedListViewStyle(list,LVS_EX_DOUBLEBUFFER);ListView_SetIconSpacing(list,168,120);ListView_SetBkColor(list,RGB(32,32,32));ListView_SetTextBkColor(list,RGB(32,32,32));ListView_SetTextColor(list,RGB(240,240,240));
  status=CreateWindowW(L"STATIC",L"",WS_CHILD|WS_VISIBLE,18,600,650,38,h,(HMENU)105,cls.hInstance,nullptr);CreateWindowW(L"BUTTON",L"Place",WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_DEFPUSHBUTTON,710,600,82,30,h,(HMENU)IDOK,cls.hInstance,nullptr);CreateWindowW(L"BUTTON",L"Cancel",WS_CHILD|WS_VISIBLE|WS_TABSTOP,810,600,82,30,h,(HMENU)IDCANCEL,cls.hInstance,nullptr);
  for(HWND child=GetWindow(h,GW_CHILD);child;child=GetWindow(child,GW_HWNDNEXT))SendMessageW(child,WM_SETFONT,(WPARAM)font,TRUE);
  images=ImageList_Create(64,64,ILC_COLOR32,rows.size(),4);wchar_t exe[32768]{};GetModuleFileNameW(nullptr,exe,32768);std::wstring root(exe);for(int i=0;i<3;i++)root=root.substr(0,root.find_last_of(L"\\/"));std::ifstream pak(root+L"/Content/Paks/War-WindowsNoEditor.pak",std::ios::binary);
  auto index=pakIndex(pak);for(auto& r:rows){auto image=icon(r,pak,index);if(image){r.image=ImageList_Add(images,image,nullptr);DeleteObject(image);}}
  ListView_SetImageList(list,images,LVSIL_NORMAL);populate();RECT rc;GetClientRect(h,&rc);SendMessageW(h,WM_SIZE,0,MAKELPARAM(rc.right,rc.bottom));if(owner)EnableWindow(owner,FALSE);ShowWindow(h,SW_SHOW);SetForegroundWindow(h);SetFocus(search);
  MSG msg;while(GetMessageW(&msg,nullptr,0,0)>0){if(msg.message==WM_KEYDOWN&&msg.wParam==VK_ESCAPE){DestroyWindow(h);continue;}if(msg.message==WM_KEYDOWN&&msg.wParam==VK_RETURN){accept(h);continue;}if(!IsDialogMessageW(h,&msg)){TranslateMessage(&msg);DispatchMessageW(&msg);}}
  if(owner){EnableWindow(owner,TRUE);SetForegroundWindow(owner);}ImageList_Destroy(images);DeleteObject(font);
 }catch(...){state.store(4);auto h=window.exchange(nullptr);if(h)DestroyWindow(h);if(owner)EnableWindow(owner,TRUE);}running.store(false);return 0;
}
}
extern "C" __declspec(dllexport) int vehicle_browser_open(void* L){ILua b(L);if(!b.ctor)return 0;bool idle=false;if(!running.compare_exchange_strong(idle,true)){b.push(b.data,0);return 1;}int expected=0;if(!state.compare_exchange_strong(expected,1)){running.store(false);b.push(b.data,0);return 1;}selected.store(0);vetting.store(0);auto t=CreateThread(nullptr,0,worker,nullptr,0,nullptr);if(!t){running.store(false);state.store(4);b.push(b.data,0);}else{CloseHandle(t);b.push(b.data,1);}return 1;}
extern "C" __declspec(dllexport) int vehicle_browser_result(void* L){ILua b(L);if(!b.ctor)return 0;b.push(b.data,running.load()?1:state.load());b.push(b.data,selected.load());b.push(b.data,vetting.load());return 3;}
extern "C" __declspec(dllexport) int vehicle_browser_reset(void* L){ILua b(L);if(!b.ctor)return 0;if(!running.load())state.store(0);return 0;}
extern "C" __declspec(dllexport) int vehicle_browser_cancel(void* L){ILua b(L);if(!b.ctor)return 0;auto h=window.load();if(h)PostMessageW(h,WM_CLOSE,0,0);return 0;}
