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
    -- Steam build 27156687: the 20 guard sites from Native/explorer-build.h.
    local supported=timestamp==0x6b133cd9 and size==0x504f000
        and atRva(0x9e5190,12)== '\x40\x55\x53\x56\x57\x41\x54\x41\x55\x41\x56\x48'
        and atRva(0xb6b9c0,12)== '\x48\x89\x5c\x24\x08\x48\x89\x74\x24\x10\x57\x48'
        and atRva(0xc0b740,12)== '\x48\x89\x5c\x24\x08\x48\x89\x74\x24\x10\x57\x48'
        and atRva(0xc100f0,12)== '\x48\x89\x5c\x24\x20\x55\x56\x57\x41\x56\x41\x57'
        and atRva(0xc725d0,12)== '\x40\x53\x57\x48\x83\xec\x28\x48\x8b\xb9\xf0\x01'
        and atRva(0xcc64a0,12)== '\x48\x89\x5c\x24\x08\x48\x89\x74\x24\x18\x57\x48'
        and atRva(0xcd6b80,12)== '\x4c\x8b\xdc\x55\x49\x8d\xab\x78\xfe\xff\xff\x48'
        and atRva(0xcdd290,12)== '\x40\x55\x41\x54\x41\x55\x41\x57\x48\x8d\xac\x24'
        and atRva(0xe117d0,12)== '\x48\x8b\xc4\x48\x89\x58\x10\x55\x56\x57\x41\x56'
        and atRva(0x15c4190,12)== '\x40\x53\x48\x83\xec\x20\x48\x8b\xd9\x48\x85\xd2'
        and atRva(0x22f7e80,12)== '\x40\x55\x56\x57\x41\x56\x41\x57\x48\x8d\x6c\x24'
        and atRva(0x23006a0,12)== '\x40\x53\x48\x83\xec\x20\x8b\x41\x08\x48\x8b\xd9'
        and atRva(0x264ae80,12)== '\x48\x8b\xc4\x55\x53\x56\x57\x41\x54\x41\x55\x41'
        and atRva(0x29ed600,12)== '\x33\xc0\x48\x89\x01\x80\x61\x29\xf0\x48\x89\x41'
        and atRva(0xb97e1c,5)== '\xf6\x83\x60\x0e\x00'
        and atRva(0xb97d6f,5)== '\x48\x8d\x8b\x48\x0d'
        and atRva(0xb532c4,5)== '\x80\xa3\x60\x0e\x00'
        and atRva(0xce01be,5)== '\xe8\xbd\xac\x96\x01'
        and atRva(0xce0640,5)== '\xe8\x3b\x78\x61\x01'
        and atRva(0xbf52fa,5)== '\xe8\x91\xee\x9c\x00'
    file:close()
    assert(supported,'Instant placement disabled: unsupported Foxhole executable; controller field must be reverified')
end

