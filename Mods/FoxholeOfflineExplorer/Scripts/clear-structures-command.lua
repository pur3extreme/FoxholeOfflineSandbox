local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
return function(saves,log)
    if saves.clearCommandInstalled=='removeall' then return end
    local game=dofile(directory..'game-thread-context.lua')().call
    RegisterConsoleCommandHandler('removeall',function(_,args,output)
        if args and #args>0 then
            if output then output:Log('Usage: removeall') end
            return true
        end
        if output then output:Log('Queued removal of placed structures.') end
        -- Run destruction on the same game-thread scheduler used by Delete.
        ExecuteInGameThread(function()
            local ok,cleared,failed=pcall(game,saves.clearStructures)
            local message
            if ok then
                message=('Cleared %d placed structures.'):format(cleared)
                if failed>0 then message=message..(' Could not remove %d structures.'):format(failed) end
            else
                message=tostring(cleared)
            end
            log(message)
        end)
        return true
    end)
    saves.clearCommandInstalled='removeall'
end
