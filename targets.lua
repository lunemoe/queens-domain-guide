-- Matches plain cached records; no Unreal lookup or scan occurs here.
local names={peha=true,gagi=true,erma=true,erda=true,wami=true,yepo=true,budaen=true,ossi=true,gius=true,saijha=true,sipeha=true,okbujo=true}
local function containsLower(lowerText,lowerPattern)
    if names[lowerPattern]then return lowerText:find("%f[%w]"..lowerPattern.."%f[%W]")~=nil end
    return lowerText:find(lowerPattern,1,true)~=nil
end
local function lowerList(list)
    if not list or #list==0 then return nil end
    local out={}
    for i=1,#list do out[i]=list[i]:lower() end
    return out
end
return function(goal,records)
    local best
    local goalMap=goal.map and goal.map:lower()
    local goalInst=goal.instance and goal.instance:lower()
    local goalRole=goal.targetRole
    local goalRune=goal.runeGroup
    local goalNodes=goal.nodeCount
    local includeDone=goal.includeCompleted
    local actorPatterns=lowerList(goal.actorPatterns or goal.patterns)
    local itemPatterns=lowerList(goal.itemPatterns or goal.patterns)
    local excludePatterns=lowerList(goal.excludePatterns)
    local instances=lowerList(goal.instances)
    local worldPatterns=lowerList(goal.worldPatterns)
    local keyPatterns=lowerList(goal.keyPatterns)
    for _,t in ipairs(records or{})do
        if t.available==false or (t.completed and not includeDone) then goto continue end
        if goalRole and t.role~=goalRole then goto continue end
        if goalMap and(t.worldName or ""):lower()~=goalMap then goto continue end
        if goalInst and(t.instanceName or ""):lower()~=goalInst then goto continue end
        if goalRune and t.runeGroup~=goalRune then goto continue end
        if goalNodes and t.nodeCount~=goalNodes then goto continue end
        if best and t.distance>=best.distance then goto continue end
        local hit=goal.beaconIndex and t.beaconIndex==goal.beaconIndex or goal.category and t.category==goal.category
        if not hit and itemPatterns then
            local paths=t.itemPaths
            if paths and #paths>0 then
                for j=1,#paths do
                    local lp=paths[j]:lower()
                    for i=1,#itemPatterns do if containsLower(lp,itemPatterns[i])then hit=true;break end end
                    if hit then break end
                end
            end
        end
        local mt
        if not hit and actorPatterns and(not goal.actorCategory or t.category==goal.actorCategory)then
            mt=(t.matchText or ""):lower()
            for i=1,#actorPatterns do if containsLower(mt,actorPatterns[i])then hit=true;break end end
        end
        if not hit then goto continue end
        if instances then
            local exact=false
            local inst=(t.instanceName or ""):lower()
            for i=1,#instances do if inst==instances[i]then exact=true;break end end
            if not exact then goto continue end
        end
        if worldPatterns then
            local inWorld=false
            mt=mt or (t.matchText or ""):lower()
            for i=1,#worldPatterns do if containsLower(mt,worldPatterns[i])then inWorld=true;break end end
            if not inWorld then goto continue end
        end
        if keyPatterns then
            local neededKey=false
            local kp=t.keyPath and t.keyPath:lower()
            if kp then
                for i=1,#keyPatterns do if containsLower(kp,keyPatterns[i])then neededKey=true;break end end
            end
            if not neededKey then goto continue end
        end
        if excludePatterns then
            mt=mt or (t.matchText or ""):lower()
            for i=1,#excludePatterns do if containsLower(mt,excludePatterns[i])then hit=false;break end end
        end
        if hit then best=t end
        ::continue::
    end
    return best
end
