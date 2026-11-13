#include <windows.h>
#include <commdlg.h>
#include <objbase.h>
#include <atomic>
#include <cstdint>
#include <string>

namespace {
std::atomic<int> state{0}; // 0 idle, 1 dialog, 2 selected, 3 canceled, 4 error
std::wstring selected;
std::wstring folder() {
    HMODULE self{};
    GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
        reinterpret_cast<LPCWSTR>(&folder), &self);
    wchar_t path[32768]{};
    GetModuleFileNameW(self, path, 32768);
    std::wstring result(path);
    return result.substr(0, result.find_last_of(L"\\/") + 1);
}
BOOL CALLBACK find_owner(HWND window, LPARAM target) {
    DWORD process{}; GetWindowThreadProcessId(window, &process);
    if (process == GetCurrentProcessId() && IsWindowVisible(window) && !GetWindow(window, GW_OWNER)) {
        auto result=reinterpret_cast<HWND*>(target);
        if (!*result) *result=window;
        wchar_t name[128]{}; GetClassNameW(window,name,128);
        if (std::wstring(name)==L"UnrealWindow") { *result=window; return FALSE; }
    }
    return TRUE;
}
DWORD WINAPI dialog_thread(void* value) {
    struct ComScope { HRESULT status=CoInitializeEx(nullptr,COINIT_APARTMENTTHREADED);
        ~ComScope() { if (SUCCEEDED(status)) CoUninitialize(); } } com;
    auto mode=reinterpret_cast<uintptr_t>(value);
    bool saving=(mode==1||mode==3),planner=(mode>=2);
    HWND owner{}; EnumWindows(find_owner, reinterpret_cast<LPARAM>(&owner));
    wchar_t path[32768]{};
    wcscpy_s(path,planner?L"Foxhole-layout.json":L"Foxhole-buildings.fhbuild.json");
    auto initial = folder() + L"Saves"; CreateDirectoryW(initial.c_str(), nullptr);
    OPENFILENAMEW options{}; options.lStructSize = sizeof(options); options.hwndOwner = owner;
    options.lpstrFilter = (planner&&saving)?L"Foxhole Planner JSON (*.json)\0*.json\0\0":planner?L"Foxhole Planner (*.json;*.plan;*.zip;*.smf)\0*.json;*.plan;*.zip;*.smf\0All files\0*.*\0\0":L"Foxhole building saves (*.fhbuild.json)\0*.fhbuild.json\0JSON files (*.json)\0*.json\0All files\0*.*\0\0";
    options.lpstrFile = path; options.nMaxFile = 32768;
    options.lpstrInitialDir = initial.c_str(); options.lpstrDefExt = planner?L"json":L"fhbuild.json";
    options.lpstrTitle = planner?(saving?L"Export layout for Foxhole Planner":L"Import Foxhole Planner layout (preview before placement)"):(saving ? L"Save placed Foxhole buildings" : L"Load placed Foxhole buildings");
    options.Flags = OFN_EXPLORER | OFN_NOCHANGEDIR | OFN_PATHMUSTEXIST |
        (saving ? OFN_OVERWRITEPROMPT : OFN_FILEMUSTEXIST);
    BOOL ok = saving ? GetSaveFileNameW(&options) : GetOpenFileNameW(&options);
    if (!ok) { state.store(CommDlgExtendedError() ? 4 : 3); return 0; }
    selected = path;
    if(planner && saving) {
        auto dot=selected.find_last_of(L".");
        if(dot==std::wstring::npos||_wcsicmp(selected.substr(dot+1).c_str(),L"json")!=0){state.store(4);return 0;}
    }
    if (!saving) {
        WIN32_FILE_ATTRIBUTE_DATA info{};
        if (!GetFileAttributesExW(path, GetFileExInfoStandard, &info) || info.nFileSizeHigh ||
            info.nFileSizeLow > 8 * 1024 * 1024 ||
            !CopyFileW(path, (folder() + L"building-load-staging.json").c_str(), FALSE)) {
            state.store(4); return 0;
        }
    }
    if (planner && !saving) {
        // Parsing runs outside the game thread; no archive files are extracted.
        auto ext=selected.substr(selected.find_last_of(L".")+1);
        if (_wcsicmp(ext.c_str(),L"json")!=0) {
            auto config=folder()+L"planner-python.txt";
            HANDLE f=CreateFileW(config.c_str(),GENERIC_READ,FILE_SHARE_READ,nullptr,OPEN_EXISTING,0,nullptr);
            if(f==INVALID_HANDLE_VALUE){state.store(4);return 0;}
            char bytes[4096]{};DWORD count=0;ReadFile(f,bytes,sizeof(bytes)-1,&count,nullptr);CloseHandle(f);
            int size=MultiByteToWideChar(CP_UTF8,0,bytes,count,nullptr,0);std::wstring python(size,L' ');
            MultiByteToWideChar(CP_UTF8,0,bytes,count,python.data(),size);
            while(!python.empty()&&(python.back()==L'\r'||python.back()==L'\n'))python.pop_back();
            auto command=L"\""+python+L"\" \""+folder()+L"planner-file.py\" \""+selected+L"\" \""+folder()+L"building-load-staging.json\"";
            STARTUPINFOW start{};start.cb=sizeof(start);PROCESS_INFORMATION process{};
            if(!CreateProcessW(python.c_str(),command.data(),nullptr,nullptr,FALSE,CREATE_NO_WINDOW,nullptr,nullptr,&start,&process)){state.store(4);return 0;}
            DWORD wait=WaitForSingleObject(process.hProcess,30000),exit=1;
            if(wait==WAIT_TIMEOUT)TerminateProcess(process.hProcess,1);
            GetExitCodeProcess(process.hProcess,&exit);CloseHandle(process.hThread);CloseHandle(process.hProcess);
            if(exit!=0){state.store(4);return 0;}
        }
    }
    state.store(2); return 0;
}
int result(void* L, int value) {
    auto ue = GetModuleHandleW(L"UE4SS.dll");
    auto ctor = reinterpret_cast<void(*)(void*,void*)>(GetProcAddress(ue,"??0Lua@LuaMadeSimple@RC@@QEAA@PEAUlua_State@@@Z"));
    auto dtor = reinterpret_cast<void(*)(void*)>(GetProcAddress(ue,"??1Lua@LuaMadeSimple@RC@@QEAA@XZ"));
    auto push = reinterpret_cast<void(*)(void*,int64_t)>(GetProcAddress(ue,"?set_integer@Lua@LuaMadeSimple@RC@@QEBAX_J@Z"));
    if (!ctor || !dtor || !push) return 0;
    alignas(16) unsigned char lua[512]{}; ctor(lua,L); push(lua,value); dtor(lua); return 1;
}
int begin(void* L, uintptr_t mode) {
    int expected = 0;
    if (!state.compare_exchange_strong(expected,1)) return result(L,0);
    auto thread = CreateThread(nullptr,0,dialog_thread,reinterpret_cast<void*>(mode),0,nullptr);
    if (!thread) { state.store(4); return result(L,0); }
    CloseHandle(thread); return result(L,1);
}
}
extern "C" __declspec(dllexport) int save_dialog(void* L) { return begin(L,1); }
extern "C" __declspec(dllexport) int load_dialog(void* L) { return begin(L,0); }
extern "C" __declspec(dllexport) int dialog_state(void* L) { return result(L,state.load()); }
extern "C" __declspec(dllexport) int reset_dialog(void* L) {
    if (state.load() != 1) { selected.clear(); state.store(0); }
    return result(L,1);
}
extern "C" __declspec(dllexport) int commit_save(void* L) {
    if (state.load() != 2 || selected.empty()) return result(L,0);
    auto temporary = selected + L".writing";
    if (!CopyFileW((folder() + L"building-save-staging.json").c_str(), temporary.c_str(), FALSE)) return result(L,0);
    bool ok = MoveFileExW(temporary.c_str(),selected.c_str(),MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH) != 0;
    if (!ok) DeleteFileW(temporary.c_str());
    return result(L,ok ? 1 : 0);
}

extern "C" __declspec(dllexport) int planner_save_dialog(void* L) { return begin(L,3); }
extern "C" __declspec(dllexport) int planner_load_dialog(void* L) { return begin(L,2); }
