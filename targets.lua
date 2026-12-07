-- Matches plain cached records; no Unreal lookup or scan occurs here.
local names={peha=true,gagi=true,erma=true,erda=true,wami=true,yepo=true,budaen=true,ossi=true,gius=true,saijha=true,sipeha=true,okbujo=true}
local function contains(text,pattern)
    pattern=pattern:lower();text=(text or ""):lower()
    if names[pattern]then return text:find("%f[%w]"..pattern.."%f[%W]")~=nil end
    return text:find(pattern,1,true)~=nil
end
return function(goal,records)
    local best
    for _,t in ipairs(records or{})do
        local hit=goal.beaconIndex and t.beaconIndex==goal.beaconIndex or goal.category and t.category==goal.category
        local actorPatterns=goal.actorPatterns or goal.patterns or{}
        local itemPatterns=goal.itemPatterns or goal.patterns or{}
        for _,pattern in ipairs(itemPatterns)do
            for _,path in ipairs(t.itemPaths or{})do if contains(path,pattern)then hit=true end end
        end
        if not goal.actorCategory or t.category==goal.actorCategory then
            for _,pattern in ipairs(actorPatterns)do if contains(t.matchText,pattern)then hit=true end end
        end
        if goal.targetRole and t.role~=goal.targetRole then hit=false end
        if goal.map and(t.worldName or ""):lower()~=goal.map:lower()then hit=false end
        if goal.instance and(t.instanceName or ""):lower()~=goal.instance:lower()then hit=false end
        if goal.instances then
            local exact=false
            for _,name in ipairs(goal.instances)do if(t.instanceName or ""):lower()==name:lower()then exact=true end end
            if not exact then hit=false end
        end
        if goal.worldPatterns then
            local inWorld=false
            for _,pattern in ipairs(goal.worldPatterns)do if contains(t.matchText,pattern)then inWorld=true end end
            if not inWorld then hit=false end
        end
        if goal.keyPatterns then
            local neededKey=false
            for _,pattern in ipairs(goal.keyPatterns)do if t.keyPath and contains(t.keyPath,pattern)then neededKey=true end end
            if not neededKey then hit=false end
        end
        if goal.runeGroup and t.runeGroup~=goal.runeGroup then hit=false end
        if goal.nodeCount and t.nodeCount~=goal.nodeCount then hit=false end
        for _,pattern in ipairs(goal.excludePatterns or{})do if contains(t.matchText,pattern)then hit=false end end
        if hit and t.available~=false and(not t.completed or goal.includeCompleted)and(not best or t.distance<best.distance)then best=t end
    end
    return best
end
