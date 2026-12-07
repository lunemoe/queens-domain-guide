-- Plain progress facts. Inserted items and observed history form a union, not a sum.
return function(facts,history)
    local current,known,labels={},{},{}
    local function assetPath(path)return path:match("^%S+%s+(/.*)$")or path end
    for _,item in ipairs(facts.inventory or{})do
        if item.count>0 then
            local path=assetPath(item.path)
            current[path]=math.max(current[path]or 0,item.count)
            if item.label then labels[item.label]=true end
        end
    end
    for path,n in pairs(history or{})do if n>0 then
        path=assetPath(path);known[path]=math.max(known[path]or 0,n)
    end end
    for path,n in pairs(current)do known[path]=math.max(known[path]or 0,n)end
    for _,items in ipairs({facts.puzzles.insertedItems or{},facts.puzzles.insertedTridentKeys or{}})do
        for path,n in pairs(items)do
            if n==true then n=1 end
            if type(n)=="number"and n>0 then
                path=assetPath(path);known[path]=math.max(known[path]or 0,n)
            end
        end
    end
    local function counter(items,distinct)
        local cache={}
        return function(fragment)
            if cache[fragment]~=nil then return cache[fragment]end
            local count=0
            for path,n in pairs(items)do if path:find(fragment,1,true)then count=count+(distinct and 1 or n)end end
            cache[fragment]=count;return count
        end
    end
    facts.count=counter(current,false);facts.foundCount=counter(known,false)
    facts.distinctCount=counter(current,true);facts.foundDistinctCount=counter(known,true)
    facts.has=function(part)return facts.count(part)>0 end
    facts.found=function(part)return facts.foundCount(part)>0 end
    facts.hasNamed=function(label)return labels[label]==true end
    facts.hasEquipped=function(part)
        for path in pairs(facts.equipped or{})do if path:find(part,1,true)then return true end end
        return false
    end
    return facts
end
