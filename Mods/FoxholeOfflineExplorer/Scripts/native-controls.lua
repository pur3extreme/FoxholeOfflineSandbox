-- Read native output storage after ProcessEvent returns; Lua post-hook structs
-- are separate copies and do not contain the engine's final trace output.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
-- One target cache shared by every caller (Q/E/I, Delete, hover highlight...).
-- FindAllOf over structures costs ~250 ms with a few hundred actors, so the
-- list is kept and only rebuilt when the cursor trace hits an unknown actor.
local cache=_G.FoxholeInteractCache or {}
_G.FoxholeInteractCache=cache
-- Engine channels 0-7 (WorldStatic..Destructible, incl. Visibility/Camera)
-- follow the visible meshes. Higher game channels also hit invisible helper
-- volumes that reach past a structure's model (the liquid transfer station's
-- volume covers the water pump next to it), so structures and vehicles must be hit on 0-7.
local visibleChannels=8
return function()
    local trace=assert(package.loadlib(directory..'foxhole-vehicle-v21-r5.dll','explorer_cursor_hits'))
    local key=assert(package.loadlib(directory..'foxhole-placement-v10-r5.dll','blueprint_key'))
    local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r5.dll','cursor_ray'))
    local bounds=assert(package.loadlib(directory..'foxhole-vehicle-v20-r5.dll','explorer_collision_bounds'))
    local lastP=-10
    local function rebuild(now)
        cache.time=now;cache.rows={};cache.vehicles={}
        -- Freed addresses can be reused by new structures; forget skips now and then.
        if not cache.ignored or now-cache.ignored>60 then cache.ignore={};cache.ignored=now end
        for _,class in ipairs({'Structure','BuildSite','SimVehicle'}) do
            for _,actor in ipairs(FindAllOf(class) or {}) do
                if actor:IsValid() then
                    local address=actor:GetAddress()
                    local row=cache.rows[address] or {actor=actor,classes={}}
                    row.classes[class]=true
                    if class=='SimVehicle' and not row.vehicle then row.vehicle=true;cache.vehicles[#cache.vehicles+1]=row end
                    cache.rows[address]=row
                end
            end
        end
    end
    -- includeVehicles/vehiclesOnly/eligible as before. throttle=true (hover)
    -- rebuilds at most every ten seconds; key presses rebuild whenever needed.
    local function pick(pc,includeVehicles,vehiclesOnly,eligible,throttle)
        local hits={trace(pc:GetAddress())}
        local all,visible={},{}
        for i=1,#hits,2 do
            local address,distance=hits[i],hits[i+1]
            if address~=0 and distance and distance>=0 then
                all[address]=math.min(all[address] or math.huge,distance)
                if (i-1)//2<visibleChannels then visible[address]=math.min(visible[address] or math.huge,distance) end
            end
        end
        local now=os.clock()
        local unknown=not cache.rows
        if not unknown then
            for address in pairs(all) do
                local row=cache.rows[address]
                -- A destroyed actor's address can come back as a new structure.
                if (not row and not cache.ignore[address]) or (row and not row.actor:IsValid()) then unknown=true;break end
            end
        end
        local rebuilt=false
        if unknown and (not throttle or not cache.time or now-cache.time>10) then rebuild(now);rebuilt=true end
        if not cache.rows then return end
        -- Only a fresh list proves an address is not a structure or vehicle.
        if rebuilt then for address in pairs(all) do if not cache.rows[address] then cache.ignore[address]=true end end end
        local ok,x,y,z,dx,dy,dz=ray(pc:GetAddress())
        if ok~=1 then return end
        local function slab(cx,cy,cz,ex,ey,ez)
            if not cx or ex+ey+ez<=0 then return 0,-1 end
            local lo,hi=0,10000
            for _,a in ipairs({{x,dx,cx,ex},{y,dy,cy,ey},{z,dz,cz,ez}}) do
                if math.abs(a[2])<0.000001 then
                    if a[1]<a[3]-a[4] or a[1]>a[3]+a[4] then return 0,-1 end
                else
                    local t1,t2=(a[3]-a[4]-a[1])/a[2],(a[3]+a[4]-a[1])/a[2]
                    lo=math.max(lo,math.min(t1,t2)); hi=math.min(hi,math.max(t1,t2))
                end
            end
            return lo,hi
        end
        local function wanted(row)
            if vehiclesOnly then return row.vehicle end
            if row.vehicle and not includeVehicles then return row.classes.Structure or row.classes.BuildSite end
            return true
        end
        local nearest,distance
        local accepted={}
        for address in pairs(all) do
            local row=cache.rows[address]
            -- Structures and vehicles both need a visible-channel hit.
            local hitDistance=row and visible[address]
            if hitDistance and wanted(row) and row.actor:IsValid() and not row.actor.bHidden
                and (not eligible or eligible(row.actor)) then
                -- Structures do not move: read their bounds once, when first hit.
                if not row.vehicle and not row.bounds then row.bounds={bounds(address)};row.p=row.actor:K2_GetActorLocation() end
                local p=row.vehicle and row.actor:K2_GetActorLocation() or row.p
                local b=row.vehicle and {bounds(address)} or row.bounds
                local lo,hi=slab(b[1],b[2],b[3],b[4],b[5],b[6])
                if (p.X-x)^2+(p.Y-y)^2+(p.Z-z)^2<100000000 and hi>=lo and hitDistance>=lo-1 and hitDistance<=hi+1 then
                    accepted[address]=true
                    if not distance or hitDistance<distance then nearest,distance=row.actor,hitDistance end
                end
            end
        end
        -- Some vehicle meshes omit cursor collision; retain entry fallback.
        local fallback,fallbackDistance
        if includeVehicles or vehiclesOnly then
            for _,row in ipairs(cache.vehicles) do
                local actor=row.actor
                if actor:IsValid() and not actor.bHidden and not accepted[actor:GetAddress()]
                    and (not eligible or eligible(actor)) then
                    local p=actor:K2_GetActorLocation()
                    if (p.X-x)^2+(p.Y-y)^2+(p.Z-z)^2<100000000 then
                        local lo,hi=slab(bounds(actor:GetAddress()))
                        if hi>=lo and (not fallbackDistance or lo<fallbackDistance) then fallback,fallbackDistance=actor,lo end
                    end
                end
            end
        end
        if fallback and (not distance or fallbackDistance<distance) then return fallback end
        return nearest
    end
    return {
        poll=function() if key()==1 then lastP=os.clock() end end,
        blueprint=function() return key()==1 or os.clock()-lastP<0.3 end,
        actor=function(pc,includeVehicles,vehiclesOnly,eligible)
            return pick(pc,includeVehicles,vehiclesOnly,eligible,false)
        end,
        -- Hover highlight: same choice as actor(pc,true,false), throttled rebuilds.
        cachedActor=function(pc)
            return pick(pc,true,false,nil,true)
        end,
        invalidate=function() cache.rows=nil end
    }
end
