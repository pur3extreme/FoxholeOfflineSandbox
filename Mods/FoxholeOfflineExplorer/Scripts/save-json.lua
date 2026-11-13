-- Data-only JSON. Save files are never evaluated as Lua.
local json={}
json.null={}
local escapes={['"']='\\"',['\\']='\\\\',['\b']='\\b',['\f']='\\f',['\n']='\\n',['\r']='\\r',['\t']='\\t'}
local function quote(s)
    return '"'..s:gsub('[%z\1-\31\\"]',function(c) return escapes[c] or string.format('\\u%04x',c:byte()) end)..'"'
end
function json.encode(v)
    local t=type(v)
    if v==json.null then return 'null' end
    if t=='string' then return quote(v) end
    if t=='boolean' then return tostring(v) end
    if t=='number' then assert(v==v and math.abs(v)<math.huge,'Non-finite JSON number'); return string.format('%.17g',v) end
    assert(t=='table','Unsupported JSON value')
    local out={}
    local kind=(getmetatable(v) or {}).__json
    if kind=='array' or (kind~='object' and (#v>0 or next(v)==nil)) then
        for i=1,#v do out[i]=json.encode(v[i]) end
        return '['..table.concat(out,',')..']'
    end
    local keys={}; for k in pairs(v) do assert(type(k)=='string','JSON object keys must be strings'); keys[#keys+1]=k end
    table.sort(keys)
    for _,k in ipairs(keys) do out[#out+1]=quote(k)..':'..json.encode(v[k]) end
    return '{'..table.concat(out,',')..'}'
end
function json.decode(s)
    local i,depth=1,0
    local parse
    local function skip() local _,e=s:find('^[ \t\r\n]*',i); i=(e or i-1)+1 end
    local function str()
        assert(s:sub(i,i)=='"','Expected JSON string'); i=i+1; local out={}
        while i<=#s do
            local c=s:sub(i,i); i=i+1
            if c=='"' then return table.concat(out) end
            if c=='\\' then
                local e=s:sub(i,i); i=i+1
                local map={['"']='"',['\\']='\\',['/']='/',b='\b',f='\f',n='\n',r='\r',t='\t'}
                if e=='u' then
                    local h=s:sub(i,i+3); assert(h:match('^%x%x%x%x$'),'Invalid Unicode escape'); i=i+4
                    local n=tonumber(h,16)
                    if n>=0xd800 and n<=0xdbff then
                        assert(s:sub(i,i+1)=='\\u','Missing Unicode surrogate'); i=i+2
                        h=s:sub(i,i+3); assert(h:match('^%x%x%x%x$'),'Invalid surrogate'); i=i+4
                        local low=tonumber(h,16); assert(low>=0xdc00 and low<=0xdfff,'Invalid surrogate')
                        n=0x10000+(n-0xd800)*0x400+low-0xdc00
                    else assert(n<0xdc00 or n>0xdfff,'Unexpected low surrogate') end
                    out[#out+1]=utf8.char(n)
                else assert(map[e],'Invalid JSON escape'); out[#out+1]=map[e] end
            else assert(c:byte()>=32,'Control character in JSON string'); out[#out+1]=c end
        end
        error('Unterminated JSON string')
    end
    parse=function()
        skip(); depth=depth+1; assert(depth<=32,'JSON nesting too deep')
        local c=s:sub(i,i); local value
        if c=='"' then value=str()
        elseif c=='{' or c=='[' then
            local object=c=='{'; local close=object and '}' or ']'
            value=setmetatable({},{__json=object and 'object' or 'array'}); i=i+1; skip()
            if s:sub(i,i)~=close then
                while true do
                    local key
                    if object then key=str(); assert(value[key]==nil,'Duplicate JSON key'); skip(); assert(s:sub(i,i)==':','Expected colon'); i=i+1 end
                    local v=parse(); if object then value[key]=v else value[#value+1]=v end
                    skip(); local separator=s:sub(i,i); if separator==close then break end
                    assert(separator==',','Expected comma'); i=i+1; skip()
                end
            end
            i=i+1
        elseif s:sub(i,i+3)=='true' then value=true; i=i+4
        elseif s:sub(i,i+4)=='false' then value=false; i=i+5
        elseif s:sub(i,i+3)=='null' then value=json.null; i=i+4
        else
            local token=s:sub(i):match('^-?%d+%.?%d*[eE][+-]?%d+') or s:sub(i):match('^-?%d+%.?%d*')
            assert(token and not token:match('^-?0%d') and not token:match('%.$') and not token:match('%.[eE]'),'Invalid JSON number')
            value=tonumber(token); assert(value and value==value and math.abs(value)<math.huge,'Invalid finite number'); i=i+#token
        end
        depth=depth-1; return value
    end
    local value=parse(); skip(); assert(i>#s,'Trailing JSON data'); return value
end
return json
