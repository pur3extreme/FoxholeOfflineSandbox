-- Incremental A*: each step has a fixed expansion budget; the game never waits
-- for a complete route. Coordinates and clearance are supplied by the world adapter.
local api={}
local function key(x,y) return x..':'..y end
local function distance(a,b) local x,y=a.X-b.X,a.Y-b.Y;return math.sqrt(x*x+y*y) end
function api.new(start,goal,ground,clear,cell,limit)
 cell=cell or 500;limit=limit or 2048
 local sx,sy=math.floor(start.X/cell+.5),math.floor(start.Y/cell+.5)
 local gx,gy=math.floor(goal.X/cell+.5),math.floor(goal.Y/cell+.5)
 local job={open={},nodes={},count=0,done=false}
 local function push(n)
  local heap=job.open;local i=#heap+1
  while i>1 do local p=math.floor(i/2);if heap[p].f<=n.f then break end;heap[i]=heap[p];i=p end
  heap[i]=n
 end
 local function pop()
  local h=job.open;local result=h[1];local last=h[#h];h[#h]=nil
  if #h>0 then
   local i=1
   while i*2<=#h do local c=i*2;if c<#h and h[c+1].f<h[c].f then c=c+1 end
    if last.f<=h[c].f then break end;h[i]=h[c];i=c
   end
   h[i]=last
  end
  return result
 end
 local best
 local origin={X=start.X,Y=start.Y,Z=start.Z,ix=sx,iy=sy,g=0}
 origin.f=distance(start,goal);best=origin;job.nodes[key(sx,sy)]=origin;push(origin)
 function job.step(budget)
  if job.done then return true,job.path end
  for iteration=1,budget do
   local n=pop()
   while n and (n.closed or job.nodes[key(n.ix,n.iy)]~=n) do n=pop() end
   if not n then
    job.done=true
    if best~=origin and limit>=128 then
     local path={};local cursor=best;while cursor.parent do table.insert(path,1,{X=cursor.X,Y=cursor.Y,Z=cursor.Z});cursor=cursor.parent end
     job.path=path;return true,path
    end
    return true
   end
   n.closed=true;job.count=job.count+1
   if distance(n,goal)<distance(best,goal) then best=n end
   if n.ix==gx and n.iy==gy then
    local path={};local cursor=n
    while cursor.parent do table.insert(path,1,{X=cursor.X,Y=cursor.Y,Z=cursor.Z});cursor=cursor.parent end
    path[#path+1]={X=goal.X,Y=goal.Y,Z=goal.Z};job.path=path;job.done=true;return true,path
   end
   if job.count>=limit then
    job.done=true
    if best~=origin and limit>=128 then
     local path={};local cursor=best;while cursor.parent do table.insert(path,1,{X=cursor.X,Y=cursor.Y,Z=cursor.Z});cursor=cursor.parent end
     job.path=path;return true,path
    end
    return true
   end
   for dx=-1,1 do for dy=-1,1 do if dx~=0 or dy~=0 then
    local ix,iy=n.ix+dx,n.iy+dy;local id=key(ix,iy);local old=job.nodes[id]
    if not old or not old.closed then
     local x,y=ix*cell,iy*cell
     if ix==gx and iy==gy then x,y=goal.X,goal.Y end
     local z=(ix==gx and iy==gy) and goal.Z or ground(x,y)
     if z and math.abs(z-n.Z)<=cell*.7 and distance({X=x,Y=y},start)<=distance(start,goal)+12000 then
      local next={X=x,Y=y,Z=z,ix=ix,iy=iy}
      local cost=n.g+distance(n,next)+math.abs(z-n.Z)*.5
      if (not old or cost<old.g) and clear(n,next) then
       next.g=cost;next.f=cost+distance(next,goal);next.parent=n
       job.nodes[id]=next;push(next)
      end
     end
    end
   end end end
  end
  return false
 end
 return job
end
return api
