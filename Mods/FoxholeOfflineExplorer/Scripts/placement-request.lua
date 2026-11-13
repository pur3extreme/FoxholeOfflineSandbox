-- Native request hooks shared by startup and live handler refresh.
return function(state,localContext,spawn,native,railGuardCount,log)
 local function valid(o)return o~=nil and o:IsValid()end
 local pre,post
    pre,post=RegisterHook('/Script/War.SimPlayerController:ServerBuildStructure',function(context,code)
        local controller=context:get()
        local key=controller:GetAddress()
        local frames=state.frames[key] or {}; state.frames[key]=frames
        local frame={}; frames[#frames+1]=frame
        if not localContext(controller) then return end
        local ghost=controller.BuildGhost
        if valid(ghost) then
            frame.ghost=ghost
            local angle=ghost:K2_GetActorRotation()
            frame.rotation={Pitch=angle.Pitch,Yaw=angle.Yaw,Roll=angle.Roll}
        end
        frame.railGuards=railGuardCount()
        frame.flags=controller.ExplorerBuildFlags
        local blueprint=native.blueprint(); frame.blueprint=blueprint
        controller.ExplorerBuildFlags=(frame.flags & 0xfd) | (blueprint and 0 or 2)
        log((blueprint and 'Blueprint' or 'Finished structure') .. ' native placement request: ' .. code:get():ToString())
    end,function(context,code,location,rotation,pitch,snap,connector,manual)
        local controller=context:get(); local key=controller:GetAddress()
        local frames=state.frames[key]
        if not frames or #frames==0 then return end
        local frame=table.remove(frames)
        if frame.railGuards and railGuardCount()>frame.railGuards then log('Rail junction: deferred socket-cache refresh because a connection has no native state entry') end
        if frame.flags~=nil and valid(controller) then
            controller.ExplorerBuildFlags=(controller.ExplorerBuildFlags & 0xfd) | (frame.flags & 2)
        end
        if #frames==0 then
            state.frames[key]=nil
            local current=localContext(controller)
            if current then
                local ok,actor=pcall(spawn,current,controller,code:get(),location:get(),rotation:get(),pitch:get(),snap:get(),connector:get(),manual:get(),frame.blueprint,log)
                if not ok then log('Local validated spawn failed: ' .. tostring(actor)) end
                -- Retain selection for finished builds, blueprints and rejected attempts.
                -- Re-enter only after the native input handler has closed its ghost.
                state.repeatPlacement={controller=controller,world=current,ghost=frame.ghost,code=code:get():ToString(),rotation=frame.rotation}
            end
        end
    end)
 return pre,post
end
