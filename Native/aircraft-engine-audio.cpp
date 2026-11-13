#include "inventory-lua.h"
#include "explorer-build.h"

namespace {
bool enableEngineAudio(uintptr_t base) {
    auto site = reinterpret_cast<unsigned char*>(base + 0xd044a2);
    static bool installed = false;
    if (installed) return true;

    // Keep the stock engine loop, RPM threshold, fuel check, and pitch curve.
    // Extend its NM_Client gate to NM_Standalone.
    const unsigned char expected[] = {
        0x83, 0xf8, 0x03, 0x0f, 0x85, 0x01, 0x07, 0, 0,
        0x48, 0x83, 0xbf, 0xf8, 0x15, 0, 0, 0
    };
    unsigned char code[] = {
        0x83, 0xf8, 0x03,       // cmp eax, NM_Client
        0x74, 0x04,             // je allow
        0x85, 0xc0,             // test eax, eax (NM_Standalone)
        0x75, 0x16,             // jne reject
        0x48, 0x83, 0xbf, 0xf8, 0x15, 0, 0, 0, // Original sound asset check
        0xff, 0x25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0xff, 0x25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    };
    const uintptr_t resume = base + 0xd044b3, skip = base + 0xd04bac;
    memcpy(code + 23, &resume, sizeof(resume));
    memcpy(code + 37, &skip, sizeof(skip));
    if (memcmp(site, expected, sizeof(expected))) {
        // A running sandbox may already have the identical audio gate.
        if (!GetModuleHandleW(L"foxhole-aircraft-engine-audio-v1.dll") ||
            memcmp(site, "\xff\x25\0\0\0\0", 6)) return false;
        void* prior;
        memcpy(&prior, site + 6, sizeof(prior));
        return prior && !memcmp(prior, code, sizeof(code));
    }
    auto stub = VirtualAlloc(nullptr, sizeof(code), MEM_RESERVE | MEM_COMMIT, PAGE_READWRITE);
    if (!stub) return false;
    memcpy(stub, code, sizeof(code));
    DWORD protection;
    if (!VirtualProtect(stub, sizeof(code), PAGE_EXECUTE_READ, &protection) ||
        !VirtualProtect(site, sizeof(expected), PAGE_EXECUTE_READWRITE, &protection)) {
        VirtualFree(stub, 0, MEM_RELEASE);
        return false;
    }
    FlushInstructionCache(GetCurrentProcess(), stub, sizeof(code));

    unsigned char jump[] = {0xff, 0x25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x90, 0x90, 0x90};
    memcpy(jump + 6, &stub, sizeof(stub));
    memcpy(site, jump, sizeof(jump));
    DWORD ignored;
    VirtualProtect(site, sizeof(expected), protection, &ignored);
    FlushInstructionCache(GetCurrentProcess(), site, sizeof(expected));
    installed = true;
    return true;
}
}

extern "C" __declspec(dllexport) int aircraft_engine_audio(void* L) {
    ILua lua(L);
    if (!lua.ctor) return 0;
    const auto base = reinterpret_cast<uintptr_t>(GetModuleHandleW(nullptr));
    const auto world = reinterpret_cast<unsigned char*>(lua.integer(lua.data, 1));
    const auto pc = reinterpret_cast<unsigned char*>(lua.integer(lua.data, 1));
    const auto aircraft = reinterpret_cast<unsigned char*>(lua.integer(lua.data, 1));
    const bool initialize = lua.integer(lua.data, 1) != 0;
    const bool localWorld = explorerBuildSupported(base) && world && !*reinterpret_cast<void**>(world + 0x38);
    if (!localWorld || !pc || !aircraft || pc[0xf0] != 3 || aircraft[0xf0] != 3 ||
        *reinterpret_cast<void**>(pc + 0x248) != aircraft || *reinterpret_cast<void**>(aircraft + 0x258) != pc ||
        reinterpret_cast<void*(*)(void*)>(base + 0x22dc0f0)(aircraft) != world || !enableEngineAudio(base)) {
        lua.push(lua.data, 0);
        return 1;
    }
    if (initialize) {
        // Possession in standalone skips the normal engine state refresh.
        reinterpret_cast<void(*)(void*)>(base + 0xd9bcd0)(aircraft);
    }
    // The standalone actor tick does not dispatch the client audio callback.
    reinterpret_cast<void(*)(void*)>(base + 0xd04450)(aircraft);
    lua.push(lua.data, 1);
    return 1;
}
