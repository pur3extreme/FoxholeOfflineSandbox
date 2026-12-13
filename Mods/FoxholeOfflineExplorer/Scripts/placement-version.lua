-- Refuse the private controller field on an unverified executable.
return function(path)
    local file=assert(io.open(path,'rb'),'Copied executable unavailable for placement version check')
    local function bytes(offset,n) file:seek('set',offset); local value=file:read(n); assert(value and #value==n,'Truncated executable'); return value end
    local function u32(offset) return string.unpack('<I4',bytes(offset,4)) end
    local pe=u32(0x3c)
    assert(bytes(pe,4)=='PE\0\0','Invalid executable header')
    local timestamp=u32(pe+8)
    local size=u32(pe+24+56)
    local sections=string.unpack('<I2',bytes(pe+6,2))
    local optional=string.unpack('<I2',bytes(pe+20,2))
    local function atRva(rva,n)
        for i=0,sections-1 do
            local section=pe+24+optional+i*40
            local virtualSize,virtualAddress,rawSize,rawAddress=string.unpack('<I4I4I4I4',bytes(section+8,16))
            if rva>=virtualAddress and rva+n<=virtualAddress+rawSize then return bytes(rawAddress+rva-virtualAddress,n) end
        end
        error('Placement signature outside executable sections')
    end
    -- Steam build 27293478: the 20 guard sites from Native/explorer-build.h.
    local supported=timestamp==0x6b1ac845 and size==0x504f000
        and atRva(0x9e51e0,12)== '\x40\x55\x53\x56\x57\x41\x54\x41\x55\x41\x56\x48'
        and atRva(0xb6ba10,12)== '\x48\x89\x5c\x24\x08\x48\x89\x74\x24\x10\x57\x48'
        and atRva(0xc0b790,12)== '\x48\x89\x5c\x24\x08\x48\x89\x74\x24\x10\x57\x48'
        and atRva(0xc10140,12)== '\x48\x89\x5c\x24\x20\x55\x56\x57\x41\x56\x41\x57'
        and atRva(0xc72620,12)== '\x40\x53\x57\x48\x83\xec\x28\x48\x8b\xb9\xf0\x01'
        and atRva(0xcc64f0,12)== '\x48\x89\x5c\x24\x08\x48\x89\x74\x24\x18\x57\x48'
        and atRva(0xcd6bd0,12)== '\x4c\x8b\xdc\x55\x49\x8d\xab\x78\xfe\xff\xff\x48'
        and atRva(0xcdd2e0,12)== '\x40\x55\x41\x54\x41\x55\x41\x57\x48\x8d\xac\x24'
        and atRva(0xe118a0,12)== '\x48\x8b\xc4\x48\x89\x58\x10\x55\x56\x57\x41\x56'
        and atRva(0x15c4260,12)== '\x40\x53\x48\x83\xec\x20\x48\x8b\xd9\x48\x85\xd2'
        and atRva(0x22f7f20,12)== '\x40\x55\x56\x57\x41\x56\x41\x57\x48\x8d\x6c\x24'
        and atRva(0x2300740,12)== '\x40\x53\x48\x83\xec\x20\x8b\x41\x08\x48\x8b\xd9'
        and atRva(0x264af20,12)== '\x48\x8b\xc4\x55\x53\x56\x57\x41\x54\x41\x55\x41'
        and atRva(0x29ed6a0,12)== '\x33\xc0\x48\x89\x01\x80\x61\x29\xf0\x48\x89\x41'
        and atRva(0xb97e6c,5)== '\xf6\x83\x60\x0e\x00'
        and atRva(0xb97dbf,5)== '\x48\x8d\x8b\x48\x0d'
        and atRva(0xb53314,5)== '\x80\xa3\x60\x0e\x00'
        and atRva(0xce020e,5)== '\xe8\x0d\xad\x96\x01'
        and atRva(0xce0690,5)== '\xe8\x8b\x78\x61\x01'
        and atRva(0xbf534a,5)== '\xe8\x11\xef\x9c\x00'
    file:close()
    assert(supported,'Instant placement disabled: unsupported Foxhole executable; controller field must be reverified')
end

