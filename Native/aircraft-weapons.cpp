#include "inventory-lua.h"
#include "explorer-build.h"

extern "C" __declspec(dllexport) int aircraft_weapon(void* L) {
    ILua lua(L);
    if (!lua.ctor) return 0;
    const auto world = reinterpret_cast<unsigned char*>(lua.integer(lua.data, 1));
    const auto pc = reinterpret_cast<unsigned char*>(lua.integer(lua.data, 1));
    const auto aircraft = reinterpret_cast<unsigned char*>(lua.integer(lua.data, 1));
    const auto mode = lua.integer(lua.data, 1);
    const auto base = reinterpret_cast<uintptr_t>(GetModuleHandleW(nullptr));
    auto fail = [&]() { lua.push(lua.data, 0); return 1; };
    if (!explorerBuildSupported(base) || !world || !pc || !aircraft || *reinterpret_cast<void**>(world + 0x38) ||
        pc[0xf0] != 3 || aircraft[0xf0] != 3 || *reinterpret_cast<void**>(pc + 0x248) != aircraft ||
        *reinterpret_cast<void**>(aircraft + 0x258) != pc ||
        reinterpret_cast<void*(*)(void*)>(base + 0x22dc0f0)(aircraft) != world) return fail();

    // The selected fixed gun is indexed by the native pilot weapon selector.
    if (lua.at(aircraft, L"WeaponConfigs") != 0x1300 || lua.at(aircraft, L"WeaponStates") != 0x1310 ||
        aircraft[0x18f8] != 1) return fail();
    const auto index = aircraft[0x143a];
    const auto configs = *reinterpret_cast<unsigned char**>(aircraft + 0x1300);
    const auto states = *reinterpret_cast<unsigned char**>(aircraft + 0x1310);
    if (!configs || !states || index >= *reinterpret_cast<int*>(aircraft + 0x1308) ||
        index >= *reinterpret_cast<int*>(aircraft + 0x1318)) return fail();
    const auto config = configs + index * 0x90;
    const auto state = states + index * 0x38;
    const auto data = *reinterpret_cast<unsigned char**>(state + 8);
    if (!data || !*reinterpret_cast<void**>(state)) return fail();
    const auto capacity = *reinterpret_cast<int*>(data + 0x4c);
    if (capacity <= 0 || capacity > INT16_MAX) return fail();
    auto& rounds = *reinterpret_cast<int16_t*>(state + 0x32);

    if (mode == 0 || mode == 3 || mode == 4) {
        // Same convergence and muzzle-prediction routine used by the autonomous pilot.
        if (!*reinterpret_cast<void**>(aircraft + 0x288) ||
            !*reinterpret_cast<void**>(state + 0x10) ||
            *reinterpret_cast<int*>(config + 0x30) <= 0) return fail();
        if (mode == 3) {
            reinterpret_cast<void(*)(void*)>(base + 0xcf6160)(aircraft);
        } else if (mode == 4) {
            reinterpret_cast<void(*)(void*)>(base + 0xcf61a0)(aircraft);
        }
        reinterpret_cast<void(*)(void*, unsigned char)>(base + 0xd003e0)(aircraft, index);
    } else if (mode == 2 && rounds < capacity) {
        // Feed one magazine through the original aircraft ammo-loaded callback.
        const auto code = *reinterpret_cast<uint64_t*>(config + 0x18);
        reinterpret_cast<void(*)(void*, uint64_t)>(base + 0xcf8380)(aircraft, code);
    } else if (mode == 5 && rounds > 0) {
        // The stock repeat callback uses this same single-shot routine.
        reinterpret_cast<bool(*)(void*, unsigned char)>(base + 0xcfecd0)(aircraft, index);
    }
    lua.push(lua.data, 1);
    lua.push(lua.data, index + 1);
    lua.push(lua.data, rounds);
    lua.push(lua.data, capacity);
    return 4;
}
