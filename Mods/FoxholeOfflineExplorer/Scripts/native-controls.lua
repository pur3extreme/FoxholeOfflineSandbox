-- Read native output storage after ProcessEvent returns; Lua post-hook structs
-- are separate copies and do not contain the engine's final trace output.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
return function()
    local trace=assert(package.loadlib(directory..'foxhole-vehicle-v21.dll','explorer_cursor_hits'))
    local key=assert(package.loadlib(directory..'foxhole-placement-v10.dll','blueprint_key'))
    local ray=assert(package.loadlib(directory..'foxhole-placement-v10.dll','cursor_ray'))
    local bounds=assert(package.loadlib(directory..'foxhole-vehicle-v20.dll','explorer_collision_bounds'))
    local lastP=-10
    return {
        poll=function() if key()==1 then lastP=os.clock() end end,
        blueprint=function() return key()==1 or os.clock()-lastP<0.3 end,
        actor=function(pc,includeVehicles,vehiclesOnly,eligible)
            local addresses={}
            local hits={trace(pc:GetAddress())}
            for i=1,#hits,2 do
                local address,distance=hits[i],hits[i+1]
                if address~=0 and distance and distance>=0 then
                    addresses[address]=math.min(addresses[address] or math.huge,distance)
                end
            end
            local ok,x,y,z,dx,dy,dz=ray(pc:GetAddress())
            local nearest,distance
            local fallback,fallbackDistance
            -- Q entry ignores scenery/structures sharing the vehicle footprint.
            local classes=vehiclesOnly and {'SimVehicle'} or (includeVehicles and {'Structure','BuildSite','SimVehicle'} or {'Structure','BuildSite'})
            for _,class in ipairs(classes) do
                for _,actor in ipairs(FindAllOf(class) or {}) do
                    if ok==1 and actor:IsValid() and not actor.bHidden and (not eligible or eligible(actor)) then
                        local p=actor:K2_GetActorLocation()
                        if (p.X-x)^2+(p.Y-y)^2+(p.Z-z)^2<100000000 then
                            local cx,cy,cz,ex,ey,ez=bounds(actor:GetAddress())
                            local lo,hi=0,10000
                            for _,a in ipairs({{x,dx,cx,ex},{y,dy,cy,ey},{z,dz,cz,ez}}) do
                                if math.abs(a[2])<0.000001 then
                                    if a[1]<a[3]-a[4] or a[1]>a[3]+a[4] then hi=-1; break end
                                else
                                    local t1,t2=(a[3]-a[4]-a[1])/a[2],(a[3]+a[4]-a[1])/a[2]
                                    lo=math.max(lo,math.min(t1,t2)); hi=math.min(hi,math.max(t1,t2))
                                end
                            end
                            if ex+ey+ez>0 and hi>=lo then
                                local hitDistance=addresses[actor:GetAddress()]
                                if hitDistance and hitDistance>=lo-1 and hitDistance<=hi+1 then
                                    if not distance or hitDistance<distance then nearest,distance=actor,hitDistance end
                                elseif class=='SimVehicle' and (not fallbackDistance or lo<fallbackDistance) then
                                    -- Some vehicle meshes omit cursor collision; retain entry fallback.
                                    fallback,fallbackDistance=actor,lo
                                end
                            end
                        end
                    end
                end
            end
            if fallback and (not distance or fallbackDistance<distance) then return fallback end
            return nearest
        end
    }
end

