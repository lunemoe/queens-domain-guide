-- Scene discovery owns Unreal references. UI reads the resulting plain snapshots.
return function(cfg)
    local find=StaticFindObject
    local clock=function()return os.clock()*1000 end
    local gameplay=find("/Script/Engine.Default__GameplayStatics")
    local system=find("/Script/Engine.Default__KismetSystemLibrary")
    local interface=find("/Game/LD45/Blueprints/InteractibleInterface.InteractibleInterface_C")
    local beaconPath="/Game/Enemies/Gargler_00/Gargoyle_Switch.Gargoyle_Switch_C"
    local beaconClass=find(beaconPath)
    local beaconActors={}
    local aquaPath="/Game/RuinsLevel/AquaRuins/AquaDoor_00.AquaDoor_00_C"
    local aquaClass=find(aquaPath)
    local aquaDoors={}
    local extraSpecs={
        {"/Game/Enemies/EnemySpawner.EnemySpawner_C","spawner"},
        {"/Game/OtherWorld/OW_MK/NodeKit/ElecPuzzleTerminal.ElecPuzzleTerminal_C","terminal"},
        {"/Game/RuinsLevel/Mausoleum/QueensGrave/RuneButton.RuneButton_C","rune"},
        {"/Game/RuinsLevel/Library/BossDoor/Lib_BossDoor_BP.Lib_BossDoor_BP_C","archives"},
        {"/Game/RuinsLevel/AquaRuins/BossDoor/AquaBossDoor_BP.AquaBossDoor_BP_C","aqua-boss-door"},
    }
    local extraClasses,history,acquiredActors,observed={},{},{},{}
    local cache,classes,records,objectives,work={},{},{},{},nil
    local scene={metrics={queryMs=0,stepMaxMs=0,objects=0,completed=0}}
    local function checkValid(o)return o:IsValid()end
    local function valid(o)
        if not o then return false end
        local ok,result=pcall(checkValid,o)
        return ok and result
    end
    local function getClass(o)return o:GetClass()end
    local function getType(v)return v:type()end
    local function toStr(v)return v:ToString()end
    local function unwrap(value)
        local ok,kind=pcall(getType,value)
        if ok and(kind=="RemoteUnrealParam"or kind=="LocalUnrealParam")then return value:get()end
        return value
    end
    local function point(q)return {X=q.X,Y=q.Y,Z=q.Z}end
    local function distance(a,b)return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)end
    local function property(o,name)
        if not valid(o)then return end
        local ok,cl=pcall(getClass,o)
        if not ok or not valid(cl)then return end
        local id=cl:GetAddress()
        classes[id]=classes[id]or{properties={}}
        local props=classes[id].properties
        if props[name]==nil then props[name]=o:Reflection():GetProperty(name):IsValid()end
        if props[name]then return o[name]end
    end
    local function text(o,name)
        local value=property(o,name)
        if value then local ok,s=pcall(toStr,value);if ok and s and s~=""then return s end end
    end
    local function category(a)
        local cl=a:GetClass();local id=cl:GetAddress()
        classes[id]=classes[id]or{properties={}}
        local c=classes[id]
        if c.category then return c end
        c.name=cl:GetFName():ToString();local n=c.name:lower()
        c.pickup=a:IsA("/Game/Blueprints/CoreItemPickupActor.CoreItemPickupActor_C")
        c.beacon=n=="gargoyle_switch_c"
        c.slates=n=="aquadoor_00_c"
        c.category="interact"
        if c.beacon then c.category="secret"
        elseif c.pickup then c.category="loot"
        elseif n:find("npc")or n:find("shop")or cl:GetFullName():lower():find("/npcs/",1,true)then c.category="npc"
        elseif n:find("checkpoint")or n:find("teleporter")or n:find("savepoint")then c.category="save"
        elseif n:find("secret")or n:find("switch")or n:find("lever")or n:find("button")then c.category="secret"
        elseif n:find("door")or n:find("gate")or n:find("exit")then c.category="door"
        elseif n:find("chest")or n:find("relic")or n:find("item")or n:find("pickup")then c.category="loot"end
        return c
    end
    local function towerSwitch(a)
        local name=a:GetFullName()
        return name:find(".300_LIB:PersistentLevel.Gargler_TabletPose8",1,true)~=nil
            or name:find(".300_LIB:PersistentLevel.Gargler_TabletPose9",1,true)~=nil
    end
    local fallback={loot="收集物",npc="人物",save="存档 / 传送点",secret="机关 / 秘密",door="门 / 出口",interact="互动点"}
    local function label(a,c)
        local paths,names={},{}
        local items=property(a,"ItemsToGrant")
        if items then items:ForEach(function(k)
            local path=k:get():GetObjectID():GetAssetPathName():ToString()
            paths[#paths+1]=path
            local item=find(path)
            names[#names+1]={path=path,name=valid(item)and text(item,"Name")or nil}
        end)end
        table.sort(paths);table.sort(names,function(x,y)return x.path<y.path end)
        local n=c.name:lower()
        if c.beacon then return "石像鬼信标 "..tostring(a.SwitchIndex+1),paths end
        if c.slates then return "奥布穆尔神殿大门",paths end
        if n:find("knifebelt")then return "匕首腰带",paths end
        if names[1]and names[1].name then return names[1].name..(#names>1 and " 等"..#names.."项"or""),paths end
        local display=text(a,"DisplayName")or text(a,"NPCName")
        if not display then
            for _,field in ipairs({"LocationData","NPCData","Data"})do
                local data=property(a,field)
                if valid(data)then display=text(data,"Name");if display then break end end
            end
        end
        if display then return display,paths end
        if n:find("swordshrine")then return "恩杜神殿大门",paths end
        if n:find("chest")then return "宝箱",paths end
        if n:find("secretwall")then return "隐藏墙壁",paths end
        if n:find("inspecttext")then return "查看线索",paths end
        if n:find("elevator")then return "升降梯机关",paths end
        return fallback[c.category],paths
    end
    local function marker(a,loc)
        if not valid(system)then system=find("/Script/Engine.Default__KismetSystemLibrary")end
        if property(a,"Lit")~=nil and property(a,"Gargoyle_Switch_Fire")then
            return point(a.Gargoyle_Switch_Fire:K2_GetComponentLocation()),a.SkeletalMesh
        end
        for _,field in ipairs({"PickupGraphics","TridentKey","KeyMesh","Mesh","AquaDoor_00_SM"})do
            local mesh=property(a,field)
            local ok,isComponent=pcall(function()return valid(mesh)and mesh:IsA("/Script/Engine.SceneComponent")end)
            if ok and isComponent then
                local origin,extent,radius={},{},{}
                system:GetComponentBounds(mesh,origin,extent,radius)
                if origin.X and (extent.X or 0)+(extent.Y or 0)+(extent.Z or 0)>0 then
                    return point(origin),mesh
                end
                local q=mesh:K2_GetComponentLocation()
                if q then return point(q),mesh end
            end
        end
        return {X=loc.X,Y=loc.Y,Z=loc.Z+60},nil
    end
    function scene.eligible(t)
        local a=t and t.actor
        if not valid(a)or a:IsActorBeingDestroyed()then if t then t.available=false end;return false end
        if t.pickup and a.Acquired then t.available=false;return false end
        if not cfg.includeHidden and a.bHidden and not t.guidanceOnly then t.available=false;return false end
        return true
    end
    function scene.invalidate(a)
        if not valid(a)then return end
        local t=cache[a:GetAddress()]
        if t then scene.eligible(t)end
    end
    local function refreshKey(t)
        local key=property(t.actor,"ContainedKey")
        t.keyPath=valid(key)and key:GetFullName()or nil
        t.keyLabel=t.keyPath and(text(key,"Name")or "三叉戟钥匙")or nil
        if t.keyPath then history[t.keyPath]=math.max(history[t.keyPath]or 0,1)end
        if t.role=="memory-receptacle"then
            t.label=t.keyLabel and("回忆祭坛槽 · "..t.keyLabel)or "回忆祭坛槽 · 空"
            t.completed=t.keyPath~=nil
        elseif t.role=="book-receptacle"then
            t.label=t.keyLabel and("书槽 · "..t.keyLabel)or "书槽 · 空"
            t.completed=t.keyPath~=nil
        else t.label=t.keyLabel and("钥匙底座 · "..t.keyLabel)or "三叉戟钥匙底座 · 空"end
    end
    local function terminalInfo(a)
        local controller=property(a,"PuzzleController")
        local script=property(controller,"ElecNodeNetworkScript")
        local nodes=property(script,"AllNodes")
        if not nodes then return end
        local total=0
        nodes:ForEach(function()total=total+1 end)
        if total==0 then return end
        local finished=property(controller,"Finished")
        if type(finished)=="boolean"then return total,finished end
        return total,nil
    end
    local function describe(a,p,loc,role)
        local id=a:GetAddress();local t=cache[id]
        if t and not valid(t.actor)then t=nil end
        if not t then
            local c=category(a)
            local actorName=a:GetFullName()
            t={actor=a,id=id,actorName=actorName,category=c.category,pickup=c.pickup,beacon=c.beacon,slates=c.slates,matchText=actorName:lower()}
            t.worldName=actorName:match("%.([^%.:]+):PersistentLevel%.")
            t.instanceName=actorName:match(":PersistentLevel%.(.+)$")
            t.routeId=t.worldName and(t.worldName..":"..t.instanceName)or actorName
            if c.beacon then t.beaconIndex=a.SwitchIndex+1;t.actionKind="fire"end
            if c.beacon and towerSwitch(a)then t.role="tower-switch";t.beaconIndex=nil end
            if c.category=="npc"and c.name:lower():find("ghost",1,true)then t.guidanceOnly=true end
            t.label,t.itemPaths=label(a,c)
            t.matchText=t.matchText.." "..t.label:lower().." "..a:GetClass():GetFullName():lower()
            if c.name:lower()=="aqr_keyrecepticle_bp_c"then t.role="key-receptacle";t.category="interact"end
            if c.name:lower()=="mementorecepticle_c"then t.role="memory-receptacle";t.category="interact"end
            if c.name:lower()=="lib_bookrecepticle_bp_c"then t.role="book-receptacle";t.category="interact"end
            for _,field in ipairs({"NPCData","Data","LocationData","EnemyData"})do
                local data=property(a,field)
                if valid(data)then t.matchText=t.matchText.." "..data:GetFullName():lower()end
            end
        end
        if role then
            t.role=role
            if role=="spawner"then
                t.category="combat";t.guidanceOnly=true;t.actionKind="fight"
                if not t.spawnerMatched then
                    local data=property(a,"EnemyData")
                    if valid(data)then
                        t.enemyType=data:GetFullName():lower()
                        t.label=text(data,"Name")or text(data,"DisplayName")or t.label
                        t.matchText=t.matchText.." "..t.label:lower()
                    end
                    t.spawnerMatched=true
                end
                t.completed=a.UseMaxKillCount and a.MaxKillCount>0 and a.CurrentKillCount>=a.MaxKillCount
            elseif role=="rune"then
                t.actionKind="vision";t.category="secret";t.guidanceOnly=true
                local className=a:GetClass():GetFName():ToString()
                t.runeGroup=(className=="RuneButton_C"or className=="Puwema_Rune_BP_C"and t.worldName=="450_MAUS_darkmaze")and "puwema"
                    or className=="PTSeal_SipehaRune_BP_C"and "sipeha-seal"or "statue"
                t.label=t.runeGroup=="puwema"and "普维玛绿色符印"or t.runeGroup=="sipeha-seal"and "西佩哈神像封印"or "神镜片隐藏标记"
                t.completed=property(a,"ToggledOn")==true
            elseif role=="terminal"then
                t.category="secret";t.actionKind="shock"
                local n,solved=terminalInfo(a)
                if n then t.nodeCount=n;t.label="电力终端 · "..n.." 灯";t.completed=solved==true end
            elseif role=="archives"then t.label="禁忌档案馆金门"
            elseif role=="aqua-boss-door"then t.label="海王大门"end
        end
        if t.role=="key-receptacle"or t.role=="memory-receptacle"or t.role=="book-receptacle"then refreshKey(t)end
        if t.category=="loot"and t.matchText:find("chest",1,true)or t.matchText:find("secretwall",1,true)then
            local opened=property(a,"Opened")
            if type(opened)=="boolean"then
                t.completed=opened
                if opened then observed[t.routeId]={completed=true,loc=t.loc or point(a:K2_GetActorLocation())}end
            end
        end
        if t.pickup and a.Acquired then
            observed[t.routeId]={completed=true,loc=t.loc or point(a:K2_GetActorLocation())}
            if not acquiredActors[t.actorName]then
                acquiredActors[t.actorName]=true
                for _,path in ipairs(t.itemPaths or{})do history[path]=(history[path]or 0)+1 end
            end
        end
        if not scene.eligible(t)then return end
        local q=point(a:K2_GetActorLocation())
        if math.abs(q.X)+math.abs(q.Y)+math.abs(q.Z)<1 then return end
        local d=distance(q,loc)/100
        if not t.markerLoc or not t.loc or distance(q,t.loc)>1 then t.markerLoc,t.mesh=marker(a,q)end
        t.loc=q;t.distance=d;t.available=true
        if t.beacon then
            t.completed=a.Lit
            t.label=(t.role=="tower-switch"and "塔内 III / VII 真机关"or "石像鬼信标 "..t.beaconIndex)..(t.completed and " · 已点亮"or " · 未点亮")
        end
        cache[id]=t
        return t
    end
    function scene.request(p)
        if work then return false end
        if not valid(interface)then interface=find("/Game/LD45/Blueprints/InteractibleInterface.InteractibleInterface_C")end
        if not valid(gameplay)then gameplay=find("/Script/Engine.Default__GameplayStatics")end
        if not valid(interface)or not valid(gameplay)then return false end
        local start=clock();local actors={}
        gameplay:GetAllActorsWithInterface(p,interface,actors)
        if not valid(beaconClass)then beaconClass=find(beaconPath)end
        -- Fire-triggered beacons do not implement InteractibleInterface.
        -- Query just their class, never all global actors.
        local beacons={}
        if valid(beaconClass)then gameplay:GetAllActorsOfClass(p,beaconClass,beacons)end
        if not valid(aquaClass)then aquaClass=find(aquaPath)end
        local doors={}
        if valid(aquaClass)then gameplay:GetAllActorsOfClass(p,aquaClass,doors)end
        -- Out-array elements are parameter wrappers in UE4SS 4. Unwrap before
        -- retaining actor references for later frames.
        for i,value in ipairs(actors)do actors[i]=unwrap(value)end
        beaconActors={}
        local seen={};for _,a in ipairs(actors)do if valid(a)then seen[a:GetAddress()]=true end end
        for _,value in ipairs(beacons)do
            local a=unwrap(value)
            if valid(a)then
                if not towerSwitch(a)then beaconActors[#beaconActors+1]=a end
                if not seen[a:GetAddress()]then actors[#actors+1]=a;seen[a:GetAddress()]=true end
            end
        end
        aquaDoors={}
        for _,value in ipairs(doors)do
            local a=unwrap(value)
            if valid(a)then
                aquaDoors[#aquaDoors+1]=a
                if not seen[a:GetAddress()]then actors[#actors+1]=a;seen[a:GetAddress()]=true end
            end
        end
        scene.metrics.queryMs=clock()-start
        scene.metrics.objects=#actors
        local queries={}
        for _,spec in ipairs(extraSpecs)do
            local cl=extraClasses[spec[1]]
            if not valid(cl)then cl=find(spec[1]);extraClasses[spec[1]]=cl end
            if valid(cl)then queries[#queries+1]={class=cl,role=spec[2]}end
        end
        work={actors=actors,index=1,list={},loc=point(p:K2_GetActorLocation()),started=start,pawn=p,
            queries=queries,queryIndex=1,roles={},seen=seen}
        return true
    end
    function scene.step()
        if not work then return false end
        if not valid(work.pawn)then work=nil;return false end
        local started=clock();local processed=0
        if work.queryIndex<=#work.queries then
            local q=work.queries[work.queryIndex];work.queryIndex=work.queryIndex+1
            local out={};gameplay:GetAllActorsOfClass(work.pawn,q.class,out)
            for _,value in ipairs(out)do
                local a=unwrap(value)
                if valid(a)then
                    local id=a:GetAddress();work.roles[id]=q.role
                    if not work.seen[id]then work.actors[#work.actors+1]=a;work.seen[id]=true end
                end
            end
            scene.metrics.extraQueryMaxMs=math.max(scene.metrics.extraQueryMaxMs or 0,clock()-started)
            scene.metrics.objects=#work.actors
            return false
        end
        while work.index<=#work.actors and processed<(cfg.scanBatchSize or 32)do
            local a=work.actors[work.index];work.index=work.index+1;processed=processed+1
            if valid(a)and a~=work.pawn then
                local ok,t=pcall(describe,a,work.pawn,work.loc,work.roles[a:GetAddress()])
                if ok and t then work.list[#work.list+1]=t end
                if not ok then scene.metrics.lastError=t end
            end
            if clock()-started>=(cfg.scanBudgetMs or 1.5)then break end
        end
        scene.metrics.stepMaxMs=math.max(scene.metrics.stepMaxMs,clock()-started)
        if work.index>#work.actors then
            table.sort(work.list,function(a,b)if a.distance==b.distance then return a.id<b.id end;return a.distance<b.distance end)
            objectives=work.list
            records={}
            for _,t in ipairs(objectives)do if t.distance<=cfg.radiusMetres and not t.guidanceOnly then records[#records+1]=t end end
            local kept={};for _,t in ipairs(records)do kept[t.id]=t end;cache=kept
            for _,t in ipairs(objectives)do cache[t.id]=t end
            scene.metrics.completed=scene.metrics.completed+1
            scene.metrics.totalMs=clock()-work.started
            work=nil
            return true
        end
        return false
    end
    function scene.snapshot()return records,work~=nil end
    function scene.objectives()return objectives end
    function scene.clear()cache={};classes={};records={};objectives={};work=nil;beaconActors={};aquaDoors={};history={};acquiredActors={};observed={}end
    function scene.history()return history end
    function scene.states()return observed end
    function scene.kills()
        local kills={}
        for _,t in ipairs(objectives)do if t.role=="spawner"and valid(t.actor)then
            kills[t.matchText]=t.actor.CurrentKillCount or 0
        end end
        return kills
    end
    function scene.progress()
        local states={}
        for _,a in ipairs(beaconActors)do if valid(a)then states[a.SwitchIndex+1]=a.Lit end end
        return states
    end
    function scene.puzzles(pawn)
        local facts={insertedTridentKeys={},insertedItems={}}
        local player=valid(pawn)and point(pawn:K2_GetActorLocation())or nil
        local vaultCount,vaultNear=0,false
        for _,a in ipairs(aquaDoors)do if valid(a)then
            local inserted=0
            for i=1,4 do if a["Key"..i.."In"]then inserted=inserted+1 end end
            facts.slatesInserted=inserted;facts.aquaDoorOpen=inserted==4
        end end
        local puwema,statues,puwemaTotal,statueTotal=0,0,0,0
        facts.towers={}
        local towerLit,towerTotal=0,0
        for _,t in ipairs(objectives)do
            local role=t.role
            local isSpecialDoor=(t.worldName=="210_AQ_underground"and t.instanceName=="AquaGate_00_BP10")
                or (t.worldName=="300_LIB"and t.instanceName=="Lib_MidDoor_BP1")
            if (role and role~="spawner" or isSpecialDoor) and valid(t.actor) then
                if role=="key-receptacle"or role=="memory-receptacle"or role=="book-receptacle"then
                    refreshKey(t)
                    if t.keyPath then
                        facts.insertedItems[t.keyPath]=true
                        if role=="key-receptacle"then facts.insertedTridentKeys[t.keyPath]=true end
                    end
                    if t.worldName=="210_AQ_underground"and(t.instanceName=="AQR_KeyRecepticle_BP13"or t.instanceName=="AQR_KeyRecepticle_BP14"or t.instanceName=="AQR_KeyRecepticle_BP15")then
                        if t.keyPath then vaultCount=vaultCount+1 end
                        if player and t.loc and distance(player,t.loc)<=1200 then vaultNear=true end
                    end
                elseif role=="tower-switch"then
                    towerTotal=towerTotal+1;t.completed=property(t.actor,"Lit")==true
                    if t.completed then towerLit=towerLit+1 end
                elseif role=="terminal"then
                    local n,solved=terminalInfo(t.actor)
                    if n then facts.towers[n]=solved;t.completed=solved==true end
                elseif role=="archives"then facts.archivesDoorOpen=t.actor.Unlocked
                elseif role=="aqua-boss-door"then facts.aquaBossDoorOpen=t.actor.DoorOpen
                elseif role=="rune"then
                    local done=property(t.actor,"ToggledOn")==true
                    if t.runeGroup=="puwema"then puwemaTotal=puwemaTotal+1;if done then puwema=puwema+1 end
                    elseif t.runeGroup=="sipeha-seal"then
                        statueTotal=statueTotal+1;if done then statues=statues+1 end
                    end
                end
                if isSpecialDoor then
                    if t.instanceName=="AquaGate_00_BP10"then
                        facts.threeKeyVaultOpen=property(t.actor,"Opened")
                    elseif t.instanceName=="Lib_MidDoor_BP1"then
                        facts.towerMidDoorOpen=property(t.actor,"Opened")==true or property(t.actor,"Unlocked")==true
                    end
                end
            end
        end
        if towerTotal>0 then facts.towerLit=towerLit end
        facts.threeKeyVaultNear=vaultNear;facts.threeKeyVaultInserted=vaultCount
        if puwemaTotal>=6 then facts.puwemaSigils=puwema end
        if statueTotal>=8 then facts.statueSeals=statues end
        return facts
    end
    function scene.inspect(p,t,goal)
        if not scene.eligible(t)then return nil end
        local loc=point(p:K2_GetActorLocation())
        t.loc=point(t.actor:K2_GetActorLocation());t.markerLoc,t.mesh=marker(t.actor,t.loc)
        t.distance=distance(loc,t.loc)/100
        if goal and goal.actionKind=="mirror"then
            return {actionKind="mirror",completed=goal.completed,reachMetres=4,distance=t.distance,
                hint="在人物原位置使用回忆镜，显现鬼魂后对准并交谈领取回忆；仅用镜子不算完成。"}
        end
        if t.actionKind=="fight"and not(goal and goal.actionKind=="interact"and goal.includeCompleted)then
            return {actionKind="fight",completed=t.completed,reachMetres=10,distance=t.distance,
                heightMetres=(t.markerLoc.Z-loc.Z)/100,hint=goal and goal.hint or "进入标记范围触发战斗，按当前阶段说明推进。"}
        end
        if t.role=="spawner"and goal and goal.actionKind=="interact"then
            return {actionKind="interact",reachMetres=6,distance=t.distance,hint=goal.hint,
                heightMetres=(t.markerLoc.Z-loc.Z)/100}
        end
        if t.beacon then
            t.completed=t.actor.Lit
            local weapon=property(p,"CurrentInHandWeapon")
            local equipped=valid(weapon)and weapon:GetFullName():find("Torch_WeaponScript",1,true)~=nil
            return {actionKind="fire",completed=t.completed,torchEquipped=equipped,
                reachMetres=12,heightMetres=(t.markerLoc.Z-loc.Z)/100,distance=distance(loc,t.markerLoc)/100,
                hint=t.completed and "已点亮，选择下一处信标。"or equipped and "对准嘴部标记，使用火炬副攻击发射火球。"or "先在装备菜单装备苍焰火炬，再切换到手持火炬。"}
        end
        local can,override,range={},{},{}
        t.actor:GetInteractInfo(p,can,override,range)
        local interaction=property(p,"PlayerInteractionComponent")
        local focused=valid(interaction)and property(interaction,"Current Interact Actor")or nil
        local reach=p.InteractionDistance
        if override.EnableInteractDistanceOverride and range.InteractDistanceOverride then reach=range.InteractDistanceOverride end
        local hint
        if t.role=="memory-receptacle"then
            refreshKey(t)
            hint=t.completed and "该槽已献上回忆；检查其他空槽，锻造结束后领取武器。"or "对准回忆槽按互动键，选择对应回忆献上。"
        elseif t.role=="book-receptacle"then
            refreshKey(t)
            hint=t.keyPath and "此书槽已放入书籍；不需要因为背包里没有该书而重新寻找。"or "按互动键，将详细攻略注明的书放入指定编号槽。"
        elseif t.role=="key-receptacle"then
            refreshKey(t)
            hint=t.keyLabel and("对准底座按互动键，取回"..t.keyLabel.."；先站到门或升降梯需要前往的一侧。")or "底座当前为空；按互动键选择背包中的三叉戟钥匙。"
        elseif t.slates then
            local inserted=0;for i=1,4 do if t.actor["Key"..i.."In"]then inserted=inserted+1 end end
            hint="门上已放入 "..inserted.." / 4 块石板。对准门互动，补入剩余石板。"
        end
        return {canInteract=can.IsInteractible,focused=valid(focused)and focused==t.actor,
            reachMetres=reach/100,heightMetres=(t.markerLoc.Z-loc.Z)/100,distance=t.distance,hint=hint}
    end
    return scene
end
