return function(cfg)
    if _G.QueensGuide then
        if _G.QueensGuide.timer then CancelDelayedAction(_G.QueensGuide.timer)end
        if _G.QueensGuide.worker then CancelDelayedAction(_G.QueensGuide.worker)end
    end
    for _,name in ipairs({"ReceiveDrawHUD","GetXPMultiplier","GetWeaponXPMultiplier","AddItemToInventory","Set Health Points","Interact","GrantItemsAndActivate","TryApplyDamage"})do UnregisterCustomEvent(name)end
    local H = require("UEHelpers")
    local S = _G.QueensGuide or {
        menu = cfg.menuOnStart, row = 1, filter = 1, markers = cfg.markers,
        routeEnabled = cfg.route, god = cfg.god, stamina = cfg.stamina,
        energy = cfg.energy, ultra = cfg.ultra, oneHit=cfg.oneHit, speed = cfg.speed,
        xpMult = cfg.xpMultiplier, coinMult = cfg.coinMultiplier,
        actors = {}, targets = {}, points = {}, routeMode = "等待目标",
        scanAt = 0, routeAt = 0, toast = "F1 菜单 | F2 下一目标 | F4 路线开关",
        toastUntil = 0, errors = {}, classCache = {}, labelCache = {}, coinGuard = false,
    }
    S.errors={};S.classCache={};S.scanAt=0;S.routeAt=0;S.appliedSpeed=nil
    if S.advice==nil then S.advice=cfg.adviceOnStart end
    if cfg.savedPrefs then
        if S.guideDetails==nil and cfg.savedPrefs.guideDetails~=nil then S.guideDetails=cfg.savedPrefs.guideDetails end
        if S.taskHideDone==nil and cfg.savedPrefs.taskHideDone~=nil then S.taskHideDone=cfg.savedPrefs.taskHideDone end
        if S.taskOnlyLoaded==nil and cfg.savedPrefs.taskOnlyLoaded~=nil then S.taskOnlyLoaded=cfg.savedPrefs.taskOnlyLoaded end
    end
    if S.taskHideDone==nil then S.taskHideDone=false end
    if S.taskOnlyLoaded==nil then S.taskOnlyLoaded=false end
    if ModRef then
        for _,field in ipairs({"god","stamina","energy","ultra","oneHit","speed","xpMult","coinMult","markers","routeEnabled","advice","guideDetails","taskHideDone","taskOnlyLoaded","menuTab"})do
            local value=ModRef:GetSharedVariable("QueensGuide/setting/"..field)
            if value~=nil then S[field]=value end
        end
    end
    _G.QueensGuide=S
    local filters = {
        {"全部",nil}, {"收集物","loot"}, {"互动点","interact"},
        {"门 / 出口","door"}, {"NPC","npc"}, {"存档 / 传送","save"}, {"机关 / 秘密","secret"},
    }
    local function valid(o) return o and o:IsValid() end
    local function copy(q) return {X=q.X,Y=q.Y,Z=q.Z} end
    local function dist(a,b) return math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2) end
    local function now() return os.clock() * 1000 end
    local function log(s) print("[QueensGuide] "..tostring(s).."\n") end
    local function attempt(name,fn)
        local ok,result=pcall(fn)
        if not ok and not S.errors[name] then S.errors[name]=true; log(name..": "..tostring(result)) end
        return ok,result
    end
    local function toast(s)
        S.toast=s; S.toastUntil=now()+5500
        log(s)
    end
    local objectCache={}
    local function object(path)
        local value=objectCache[path]
        if not valid(value)then value=StaticFindObject(path);objectCache[path]=value end
        return value
    end
    local function maxHP(p)
        local hp,nw={},{}
        p:GetMaxHP(false,hp,nw)
        return hp.HP or p.BaseHealth
    end
    local function maxEnergy(p)
        local out={}
        object("/Game/Player/PlayerStatsAndUtils.Default__PlayerStatsAndUtils_C"):GetMaxEnergy(p,out)
        return out.Max or 0
    end
    local function activeSave(p)
        local gi=FindFirstOf("FS_GameInstance_C")
        return gi.ActiveSaveSlot
    end
    local function softPath(soft) return soft:GetObjectID():GetAssetPathName():ToString() end
    local scene=cfg.sceneBuilder(cfg)
    S.scene=scene
    local function eligible(t)return scene.eligible(t)end
    local function choose(index)
        if #S.targets==0 then S.target=nil; S.points={}; return end
        index=((index-1)%#S.targets)+1
        S.target=S.targets[index]; S.routeAt=0; S.points={}
    end
    local function nextTarget(delta)
        S.followMain=false;S.followGoal=nil
        local index=0
        for i,t in ipairs(S.targets) do if t==S.target then index=i; break end end
        choose(index+delta)
        if S.target then toast("指引目标："..S.target.label) end
    end
    local function commitSnapshot()
        S.visible,S.scanning=scene.snapshot()
        S.targets={};S.drawTargets={}
        for _,t in ipairs(S.visible)do
            if not filters[S.filter][2]or t.category==filters[S.filter][2]then
                S.targets[#S.targets+1]=t
                if #S.drawTargets<cfg.renderCandidateLimit then S.drawTargets[#S.drawTargets+1]=t end
            end
        end
        local retained=false
        for _,t in ipairs(S.targets)do if t==S.target then retained=true;break end end
        if not retained and not S.followGoal then choose(1)end
    end
    local function scan()
        local began=scene.request(S.pawn)
        S.scanning=select(2,scene.snapshot())
        return began
    end
    S.commitSnapshot=commitSnapshot
    local function readProgress()
        local save=activeSave(S.pawn)
        assert(valid(save),"存档尚未载入")
        if S.seenSave~=save:GetAddress()then
            S.itemSeen={};S.seenSave=save:GetAddress();scene.clear()
            S.visible={};S.targets={};S.drawTargets={};S.target=nil;S.targetInfo=nil;S.points={};S.scanAt=0
        end
        local facts={flags={},inventory={},area="",beacons=scene.progress(),puzzles=scene.puzzles(S.pawn),kills=scene.kills(),equipped={},energyCapacity=S.energyMax or 0,objectStates=scene.states(),shopPurchases=nil}
        local labels=S.itemLabels or{};S.itemLabels=labels
        save.InventoryContents:ForEach(function(k,v)
            local item=k:get()
            local path=item:GetFullName();local n=v:get()
            S.itemSeen[path]=math.max(S.itemSeen[path]or 0,n)
            if labels[path]==nil then
                local ok,name=pcall(function()return item.Name:ToString()end)
                labels[path]=ok and name or ""
            end
            facts.inventory[#facts.inventory+1]={path=path,count=n,label=labels[path]}
        end)
        save.NamedSaveData:ForEach(function(k,v)facts.flags[k:get():ToString()]=v:get()end)
        if save:Reflection():GetProperty("ShopPurchases"):IsValid() and save.ShopPurchases then
            local purchases={}
            local ok=pcall(function()
                save.ShopPurchases:ForEach(function(k,v)purchases[k:get():ToString()]=v:get()end)
            end)
            if ok then facts.shopPurchases=purchases end
        end
        if type(facts.flags.SipehaRunesActivated)=="number"then
            facts.puzzles.statueSeals=math.max(facts.puzzles.statueSeals or 0,facts.flags.SipehaRunesActivated)
        end
        if save:Reflection():GetProperty("KilledEnemyCounts"):IsValid()then
            save.KilledEnemyCounts:ForEach(function(k,v)
                local item=k:get();if valid(item)then
                    local path=item:GetFullName():lower()
                    facts.kills[path]=math.max(facts.kills[path]or 0,v:get())
                end
            end)
        end
        save.Equipment:ForEach(function(k)facts.equipped[k:get():GetFullName()]=true end)
        local history={};for path,n in pairs(scene.history())do history[path]=n end
        for path,n in pairs(S.itemSeen)do history[path]=math.max(history[path]or 0,n)end
        facts.world=S.pawn:GetFullName()
        cfg.progressBuilder(facts,history)
        if valid(save.SavedArea)then facts.area=save.SavedArea.AreaName:ToString().." · "..save.SavedArea.Name:ToString()end
        S.progress=facts
        if cfg.guidanceBuilder then
            S.guidance=cfg.guidanceBuilder(facts)
            if cfg.phaseBuilder then S.guidance=cfg.phaseBuilder(facts,S.guidance,cfg.taskData)end
            if cfg.tasksBuilder then S.guidance=cfg.tasksBuilder(facts,S.guidance,scene.objectives())end
        end
    end
    local function resolveGoal(goal)
        if goal.noWorldTarget then return end
        local pool=(goal.scope=="nearby"or(goal.category and goal.scope~="world"))and S.visible or scene.objectives()
        return cfg.targetMatcher(goal,pool)
    end
    local function trackGoal(index,quiet)
        if not S.guidance then toast("攻略建议正在读取存档")return end
        local goal=index==5 and S.guidance.catalogue[S.taskCatalogueIndex]or index==6 and S.guidance.taskRecommendation or index==4 and S.guidance.catalogue and S.guidance.catalogue[S.phaseFollowIndex]or S.guidance.goals[index]
        if not goal then toast("请先选择一个攻略阶段")return end
        if index==1 and not quiet then S.guidePhaseIndex=0;S.phaseFollowIndex=nil;S.guideScroll=0 end
        if not quiet then S.detailTaskIndex=nil;S.guidePhaseIndex=0;S.guideScroll=0 end
        S.followMain=index==1;S.followGoal=index
        S.activeGoal=goal
        local next=resolveGoal(goal)
        if next~=S.target or goal.id~=S.followGoalId then S.target=next;S.targetInfo=nil;S.inspectAt=0;S.routeAt=0;S.points={}end
        S.followGoalId=goal.id
        if not quiet then toast(goal.noWorldTarget and goal.hint or S.target and ("开始指引："..goal.title) or ("目标所在区域尚未载入或条件待确认："..goal.hint))end
    end
    S.readProgress=readProgress;S.trackGoal=trackGoal;S.resolveGoal=resolveGoal
    local function buildRoute()
        if not S.target or not eligible(S.target)then S.points={};S.routeMode="等待目标";return end
        local start=copy(S.pawn:K2_GetActorLocation())
        local finish=copy(S.target.loc)
        if S.routeStart and S.routeFinish and dist(start,S.routeStart)<150 and dist(finish,S.routeFinish)<60 and now()-(S.routeBuiltAt or 0)<5000 then return end
        S.routeStart=start;S.routeFinish=finish;S.routeBuiltAt=now();S.points={}
        if dist(start,finish)>25000 or math.abs(start.Z-finish.Z)>8000 then
            S.points={start,finish};S.routeMode="跨区方向 · 按攻略进入目标区域";return
        end
        local ok,path=attempt("navigation",function()
            return object("/Script/NavigationSystem.Default__NavigationSystemV1"):FindPathToLocationSynchronously(S.pawn,start,finish,S.pawn,nil)
        end)
        if ok and valid(path) and not path:IsPartial() and #path.PathPoints>1 then
            path.PathPoints:ForEach(function(_,v) S.points[#S.points+1]=copy(v:get()) end)
            if dist(S.points[#S.points],finish)<=350 then S.routeMode="导航路线"; return end
        end
        S.points={start,finish}; S.routeMode="直线指引 · 需自行绕行"
    end
    local function lockMenu(open)
        S.menu=open
        if valid(S.controller) and S.menuLocked~=open then
            S.controller:SetIgnoreMoveInput(open)
            S.controller:SetIgnoreLookInput(open)
            S.menuLocked=open
        end
    end
    local function updatePawn()
        local pc=S.controller
        if not valid(pc)then pc=H.GetPlayerController()end
        local p=valid(pc) and pc.Pawn or nil
        if not valid(p) or not p:IsA("/Game/Player/FS_PlayerChar.FS_PlayerChar_C") then return false end
        if p~=S.pawn then
            S.pawn=p; S.controller=pc; S.target=nil; S.actors={}; S.classCache={}; S.points={}; S.scanAt=0
            S.baseSpeed=p.InternalDefaultMaxWalkSpeed
            S.baseAccel=p["Internal Default Max Accel"]
            S.baseDamage=p.bCanBeDamaged
            S.baseJump=p.JumpMaxCount
            S.godApplied=false;S.menuLocked=false;S.appliedSpeed=nil;S.returnPoint=nil
            S.routeStart=nil;S.routeFinish=nil;scene.clear()
            local input=object("/Script/Engine.Default__InputSettings")
            S.interactKey="E";S.throwKey="Q";S.altAttackKey="鼠标右键"
            input.ActionMappings:ForEach(function(_,v)
                local m=v:get();local key=m.Key.KeyName:ToString()
                local action=m.ActionName:ToString()
                if not key:find("Gamepad")and key~="None"then
                    if action=="Interact"then S.interactKey=key end
                    if action=="NormalDaggerThrow"then S.throwKey=key end
                    if action=="SecondaryAttack"then S.altAttackKey=key=="RightMouseButton"and "鼠标右键"or key end
                end
            end)
            S.energyMax=maxEnergy(p)
            lockMenu(S.menu)
            log("Attached to "..p:GetFullName())
        end
        S.controller=pc
        return true
    end
    local function cheatsTick()
        local p=S.pawn
        if S.god then
            p.bCanBeDamaged=false; S.godApplied=true
            local full=maxHP(p)
            if p.Health<full and not p.IsDead then p["Set Health Points"](p,full) end
        elseif S.godApplied then p.bCanBeDamaged=S.baseDamage; S.godApplied=false end
        if S.stamina then p.PowerMeterLogic.CurrentPowerSeconds=60 end
        if S.energy then
            S.energyMax=maxEnergy(p)
            if S.energyMax>0 then p.EnergyChargeLogic.CurrentPowerCharge=S.energyMax end
        end
        if S.ultra then
            local c=FindFirstOf("FS_Cheats_C")
            if S.progress and S.progress.has("/UltraGem/") and valid(c)then c:FillMyUltraHole()end
        end
        if S.speed~=S.appliedSpeed then
            p.InternalDefaultMaxWalkSpeed=S.baseSpeed*S.speed
            p["Internal Default Max Accel"]=S.baseAccel*S.speed
            p.CharacterMovement.MaxWalkSpeed=S.baseSpeed*S.speed
            p.CharacterMovement.MaxAcceleration=S.baseAccel*S.speed
            S.appliedSpeed=S.speed
        end
    end
    local function grantCoins(count)
        local coin=object("/Game/Items/Treasure/Coins/Coin.Coin")
        assert(valid(coin),"金币数据未加载")
        local soft=object("/Script/Engine.Default__KismetSystemLibrary"):Conv_ObjectToSoftObjectReference(coin)
        S.coinGuard=true
        local ok,err=pcall(function()
            object("/Game/Blueprints/SaveSystem/SaveFunctions.Default__SaveFunctions_C"):AddItemToInventory(soft,count,S.pawn)
        end)
        S.coinGuard=false
        if not ok then error(err) end
    end
    local function gameCheat(name)
        local c=FindFirstOf("FS_Cheats_C")
        assert(valid(c),"开发者作弊接口尚未加载")
        c[name](c)
    end
    local function teleport(back)
        local p=S.pawn
        assert(not p.IsDead and not p.InIntroCutscene and not p.Teleporting,"当前状态无法传送")
        local dest
        if back then assert(S.returnPoint,"没有返回位置"); dest=S.returnPoint
        else
            if not (S.target and eligible(S.target)) then
                local area=S.activeGoal and S.activeGoal.areaLabel
                if area then error("目标位于「"..area.."」尚未载入，无法跨图传送；请先前往该区域") end
                error("请先选择有效目标")
            end
            local pos=copy(p:K2_GetActorLocation()); local q=copy(S.target.actor:K2_GetActorLocation())
            local dx,dy=pos.X-q.X,pos.Y-q.Y; local len=math.sqrt(dx*dx+dy*dy)
            local offset=140
            if S.target.beacon then
                local mouth=S.target.markerLoc
                dx,dy=mouth.X-q.X,mouth.Y-q.Y;len=math.sqrt(dx*dx+dy*dy);offset=400
            end
            if len<1 then dx,dy,len=1,0,1 end
            dest={X=q.X+dx/len*offset,Y=q.Y+dy/len*offset,Z=q.Z+p.CapsuleComponent:GetScaledCapsuleHalfHeight()+12}
            S.pendingReturnPoint=pos
            local r=S.controller:GetControlRotation()
            S.pendingReturnRotation={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll}
        end
        local ok=p:K2_TeleportTo(dest,p:K2_GetActorRotation())
        if not ok then S.pendingReturnPoint=nil;error("目标附近没有可站立空间，传送已取消")end
        if not back then S.returnPoint=S.pendingReturnPoint;S.returnRotation=S.pendingReturnRotation;S.pendingReturnPoint=nil end
        p.CharacterMovement:StopMovementImmediately()
        S.teleportAim={atMs=now()+150,pawn=p,rotation=back and S.returnRotation or nil,point=not back and copy(S.target.markerLoc or S.target.loc)or nil}
        S.routeAt=0; S.scanAt=0
        toast(back and "已返回传送前的位置" or "已传送到目标附近 · Alt+B 返回")
    end
    local function savePrefs()
        if not cfg.settings or not cfg.settingsPath then return end
        cfg.settings.save(cfg.settingsPath,{
            markers=S.markers,routeEnabled=S.routeEnabled,advice=S.advice,
            guideDetails=S.guideDetails,taskHideDone=S.taskHideDone,taskOnlyLoaded=S.taskOnlyLoaded,
            radiusMetres=cfg.radiusMetres,uiScale=cfg.uiScale,performancePreset=cfg.performancePreset,
        })
    end
    local function taskGroup()
        return S.guidance and S.guidance.taskGroups and S.guidance.taskGroups[S.taskGroupIndex or 1]
    end
    local function taskGroupLabel()
        local group=taskGroup()
        if not group then return "正在读取"end
        if S.guidance and S.guidance.groupStats then
            local st=S.guidance.groupStats(group)
            if st.loadedUnfinished>0 then
                return string.format("%s · 本区%d待做",group.title,st.loadedUnfinished)
            elseif st.done>0 then
                return string.format("%s · %d/%d",group.title,st.done,st.total)
            end
        end
        return group.title
    end
    local function visibleTaskIndices()
        local group=taskGroup()
        if not group then return {}end
        if S.guidance and S.guidance.filterTaskIndices then
            return S.guidance.filterTaskIndices(group,S.taskHideDone,S.taskOnlyLoaded)
        end
        return group.indices or{}
    end
    local function selectTask(delta)
        local indices=visibleTaskIndices()
        if #indices==0 then
            S.taskCatalogueIndex=nil
            toast((S.taskHideDone or S.taskOnlyLoaded)and "当前筛选条件下暂无任务，可放宽筛选开关"or "当前分类暂无任务")
            return
        end
        S.taskIndex=((S.taskIndex or 1)-1+(delta or 0))%#indices+1
        S.taskCatalogueIndex=indices[S.taskIndex]
        S.detailTaskIndex=S.taskCatalogueIndex;S.guidePhaseIndex=0
        S.guideDetails=true;S.guideScroll=0
    end
    local function cycleTaskGroup(delta)
        if not S.guidance or not S.guidance.taskGroups then toast("任务正在读取");return end
        S.taskGroupIndex=((S.taskGroupIndex or 1)-1+(delta or 1))%#S.guidance.taskGroups+1
        S.taskIndex=1;selectTask(0)
    end
    local function currentTaskLabel()
        local indices=visibleTaskIndices()
        if #indices==0 then return (S.taskHideDone or S.taskOnlyLoaded)and "筛选结果 0 项"or "正在读取"end
        local pos=math.max(1,math.min(S.taskIndex or 1,#indices))
        local index=indices[pos]
        local goal=S.guidance and S.guidance.catalogue[index]
        if not goal then return "正在读取"end
        local tag=(goal.completed and "✓ "or goal.loaded and "● "or "")
        return string.format("%d/%d · %s%s",pos,#indices,tag,goal.title)
    end
    local function currentTaskCounter()
        local indices=visibleTaskIndices()
        if #indices==0 then return "0 / 0"end
        return string.format("%d / %d",math.max(1,math.min(S.taskIndex or 1,#indices)),#indices)
    end
    local function followSelectedTask()
        local indices=visibleTaskIndices()
        if #indices==0 then toast("当前筛选条件下暂无可跟随任务");return end
        local pos=math.max(1,math.min(S.taskIndex or 1,#indices))
        S.taskIndex=pos;S.taskCatalogueIndex=indices[pos]
        trackGoal(5);S.guideDetails=true
    end
    local function nearestInGroupLabel()
        local group=taskGroup()
        if not group or not S.guidance or not S.guidance.nearestUnfinishedIndex then return "未载入"end
        local idx,d=S.guidance.nearestUnfinishedIndex(group)
        if not idx then return "当前区域无未完成项"end
        local goal=S.guidance.catalogue[idx]
        return goal and string.format("%.0fm · %s",d or 0,goal.title)or "未载入"
    end
    local function followNearestInGroup()
        local group=taskGroup()
        if not group or not S.guidance or not S.guidance.nearestUnfinishedIndex then toast("任务正在读取");return end
        local idx=S.guidance.nearestUnfinishedIndex(group)
        if not idx then toast("当前分类在已载入区域内没有未完成目标");return end
        S.taskCatalogueIndex=idx;S.detailTaskIndex=idx
        local indices=visibleTaskIndices()
        for i,v in ipairs(indices)do if v==idx then S.taskIndex=i;break end end
        trackGoal(5);S.guideDetails=true
    end
    local function nearestAnyLabel()
        if not S.guidance or not S.guidance.nearestUnfinishedAny then return "未载入"end
        local idx,d=S.guidance.nearestUnfinishedAny()
        if not idx then return "本区暂无未完成项"end
        local goal=S.guidance.catalogue[idx]
        return goal and string.format("%.0fm · %s",d or 0,goal.title)or "未载入"
    end
    local function followNearestAny()
        if not S.guidance or not S.guidance.nearestUnfinishedAny then toast("任务正在读取");return end
        local idx,_,gi=S.guidance.nearestUnfinishedAny()
        if not idx then toast("当前已载入区域内暂无未完成任务目标");return end
        if gi then S.taskGroupIndex=gi end
        S.taskCatalogueIndex=idx;S.detailTaskIndex=idx
        local indices=visibleTaskIndices()
        for i,v in ipairs(indices)do if v==idx then S.taskIndex=i;break end end
        trackGoal(5);S.guideDetails=true
    end
    local function equipTorch()
        local item=object("/Game/Items/Weapons/Torch/Torch_Weapon_Item.Torch_Weapon_Item")
        assert(valid(item),"苍焰火炬尚未载入")
        S.pawn:AutoEquipItem(item);S.pawn:EquipItemWeapon(item)
        toast("已装备苍焰火炬 · 用 "..(S.altAttackKey or "鼠标右键").." 发射火球")
    end
    local function equipCestus()
        local item=object("/Game/Items/Weapons/Cestus/Cestus_Item.Cestus_Item")
        assert(valid(item),"拳套尚未载入")
        S.pawn:AutoEquipItem(item);S.pawn:EquipItemWeapon(item)
        toast("已装备拳套 · 跳起后按 "..(S.altAttackKey or "鼠标右键").." 施放上勾跳")
    end
    local function equipShockRifle()
        local item=object("/Game/Items/Weapons/ElecGun/ElecGun_item.ElecGun_item")
        assert(valid(item),"电击步枪尚未载入")
        S.pawn:AutoEquipItem(item);S.pawn:EquipItemWeapon(item)
        toast("已装备电击步枪 · 解电塔请使用普通射击")
    end
    local function equipMask()
        local item=object("/Game/Items/Accessories/RuneVisionAccessory/RuneVisionCharm.RuneVisionCharm")
        assert(valid(item),"灵视面具尚未载入")
        S.pawn:AutoEquipItem(item);toast("已装备灵视面具 · 携带对应镜片后对准符印互动")
    end
    local function warpLabel()
        if not cfg.warp then return "未加载"end
        local entry, idx = cfg.warp.get(S.warpIndex or 1)
        if not entry then return "无"end
        return string.format("%d/%d %s", idx, #cfg.warp.points, entry.label)
    end
    local function cycleWarp(delta)
        if not cfg.warp then return end
        local _, idx = cfg.warp.get((S.warpIndex or 1) + (delta or 1))
        S.warpIndex = idx
    end
    local function warpToSelected()
        assert(cfg.warp, "传送模块未加载")
        local entry = cfg.warp.get(S.warpIndex or 1)
        assert(entry, "请先选择传送点")
        if S.menu then lockMenu(false) end
        local label = cfg.warp.execute(S.pawn, entry, object, LoadAsset, valid)
        S.returnPoint=nil;S.target=nil;S.targetInfo=nil;S.points={};S.scanAt=0;S.progressAt=0;S.routeAt=0
        toast("正在跨图传送至：" .. label)
    end
    local function openWingAltarUI()
        local p=S.pawn
        assert(not p.IsDead and not p.InIntroCutscene and not p.Teleporting,"当前状态无法传送")
        if S.menu then lockMenu(false) end
        p:DoTeleporterWingStone(false)
        toast("已打开羽翼祭坛传送界面")
    end
    local function warpToLastSave()
        local p=S.pawn
        assert(not p.IsDead and not p.InIntroCutscene and not p.Teleporting,"当前状态无法传送")
        if S.menu then lockMenu(false) end
        p:TryTeleportingBackToLastSave(false)
        S.returnPoint=nil;S.target=nil;S.targetInfo=nil;S.points={};S.scanAt=0;S.progressAt=0;S.routeAt=0
        toast("正在返回上次存档水晶")
    end
    local menu=cfg.menuBuilder.build({
        S=S,cfg=cfg,filters=filters,now=now,toast=toast,savePrefs=savePrefs,
        nextTarget=nextTarget,trackGoal=trackGoal,commitSnapshot=commitSnapshot,
        grantCoins=grantCoins,giveXP=function(n)S.pawn:Player_GiveXP(n)end,
        teleport=teleport,gameCheat=gameCheat,equipTorch=equipTorch,equipCestus=equipCestus,
        equipShockRifle=equipShockRifle,equipMask=equipMask,
        warpLabel=warpLabel,cycleWarp=cycleWarp,warpToSelected=warpToSelected,
        openWingAltarUI=openWingAltarUI,warpToLastSave=warpToLastSave,
        taskGroup=taskGroup,taskGroupLabel=taskGroupLabel,cycleTaskGroup=cycleTaskGroup,selectTask=selectTask,
        currentTaskLabel=currentTaskLabel,currentTaskCounter=currentTaskCounter,
        followSelectedTask=followSelectedTask,nearestInGroupLabel=nearestInGroupLabel,
        followNearestInGroup=followNearestInGroup,nearestAnyLabel=nearestAnyLabel,
        followNearestAny=followNearestAny,
    })
    S.menuApi=menu;S.savePrefs=savePrefs
    local function invokeAction(target,delta,confirmed)
        if not updatePawn() then toast("请先进入游戏") return end
        if S.pawn.IsDead then toast("角色已死亡，请先继续游戏")return end
        local row=type(target)=="number"and S.rows[target]or target
        local ok,err=pcall(function()menu.execute(row,delta or 1,confirmed)end)
        if not ok then
            local msg=tostring(err):match("[^\n]+") or "未知错误"
            msg=msg:gsub("^.-:%d+:%s*","")
            toast("操作未完成："..msg)
        end
    end
    local function invoke(index,delta,confirmed)return invokeAction(index,delta,confirmed)end
    local function invokeId(id,delta,confirmed)return invokeAction(id,delta,confirmed)end
    S.invoke=invoke;S.invokeId=invokeId;S.scan=scan;S.buildRoute=buildRoute;S.teleport=teleport;S.grantCoins=grantCoins;S.activeSave=activeSave
    local function key(k,fn,modifiers)
        _G.QueensGuideBindings = _G.QueensGuideBindings or {}
        local modifierIds={};for _,m in ipairs(modifiers or{})do modifierIds[#modifierIds+1]=m end;table.sort(modifierIds)
        local id=tostring(k)..":"..table.concat(modifierIds,",")
        _G.QueensGuideBindings[id]=function()ExecuteInGameThread(function()attempt("key "..tostring(k),fn)end)end
        if IsKeyBindRegistered(k,modifiers or {}) then return end
        local callback=function()local f=_G.QueensGuideBindings[id];if f then f()end end
        if modifiers then RegisterKeyBind(k,modifiers,callback) else RegisterKeyBind(k,callback) end
    end
    key(Key.F1,function()if updatePawn()and not S.pawn.IsDead and not S.pawn.InIntroCutscene then lockMenu(not S.menu)end end)
    key(Key.F2,function()invokeId("next_target",1)end)
    key(Key.F2,function()invokeId("next_target",-1)end,{ModifierKey.SHIFT})
    -- Replace the old callbacks too when this file is hot-reloaded.
    if _G.QueensGuideBindings then
        _G.QueensGuideBindings[tostring(Key.F11)..":"]=function()end
        _G.QueensGuideBindings[tostring(Key.F12)..":"]=function()end
    end
    for k,actionId in pairs({
        [Key.F3]="target_filter",[Key.F4]="route_toggle",[Key.F5]="god_mode",
        [Key.F6]="inf_stamina",[Key.F7]="inf_energy",[Key.F8]="move_speed",
        [Key.F9]="add_coins",[Key.F10]="add_xp",
    }) do
        local id=actionId;key(k,function()invokeId(id,1)end)
    end
    -- Clear legacy Tab and Control+... bindings on hot reload.
    -- Queen's Domain natively binds LeftControl to WindDash and Tab to Status/Inventory,
    -- so we use Z / X (and top-bar Left/Right) for menu tabs and Alt+... for global shortcuts.
    if _G.QueensGuideBindings then
        _G.QueensGuideBindings[tostring(Key.TAB)..":"]=function()end
        _G.QueensGuideBindings[tostring(Key.TAB)..":"..tostring(ModifierKey.SHIFT)]=function()end
        for _,oldKey in ipairs({Key.G,Key.ONE,Key.TWO,Key.THREE,Key.T,Key.B,Key.H,Key.J,Key.K,Key.N,Key.PAGE_UP,Key.PAGE_DOWN})do
            _G.QueensGuideBindings[tostring(oldKey)..":"..tostring(ModifierKey.CONTROL)]=function()end
        end
    end
    local function switchTab(delta,keepTop)
        local tab=menu.setTab(delta,false,keepTop)
        if tab and tab.title then toast("分区："..tab.title)end
    end
    key(Key.Z,function()if S.menu then switchTab(-1,S.row==0)end end)
    key(Key.X,function()if S.menu then switchTab(1,S.row==0)end end)
    key(Key.OEM_FOUR,function()if S.menu then switchTab(-1,S.row==0)end end)
    key(Key.OEM_SIX,function()if S.menu then switchTab(1,S.row==0)end end)
    key(Key.UP_ARROW,function()
        if not S.menu then return end
        local n=#S.rows
        if S.row<=0 then S.row=n
        elseif S.row==1 then S.row=0
        else S.row=S.row-1 end
        S.pending=nil
    end)
    key(Key.DOWN_ARROW,function()
        if not S.menu then return end
        local n=#S.rows
        if S.row<=0 then S.row=1
        elseif S.row>=n then S.row=0
        else S.row=S.row+1 end
        S.pending=nil
    end)
    key(Key.LEFT_ARROW,function()
        if not S.menu then return end
        if S.row==0 then switchTab(-1,true)else invoke(S.row,-1)end
    end)
    key(Key.RIGHT_ARROW,function()
        if not S.menu then return end
        if S.row==0 then switchTab(1,true)else invoke(S.row,1)end
    end)
    key(Key.RETURN,function()
        if not S.menu then return end
        if S.row==0 then S.row=1 else invoke(S.row,1,true)end
    end)
    key(Key.PAGE_UP,function()
        if S.menu then S.row=math.max(1,(S.row<=0 and 1 or S.row)-10);S.pending=nil
        elseif S.guideDetails then S.guideScroll=math.max(0,(S.guideScroll or 0)-4)end
    end)
    key(Key.PAGE_DOWN,function()
        if S.menu then S.row=math.min(#S.rows,(S.row<=0 and 1 or S.row)+10);S.pending=nil
        elseif S.guideDetails then S.guideScroll=(S.guideScroll or 0)+4 end
    end)
    key(Key.HOME,function()invokeId("one_hit")end)
    key(Key.G,function()invokeId("advice_toggle")end,{ModifierKey.ALT})
    key(Key.ONE,function()invokeId("follow_main")end,{ModifierKey.ALT})
    key(Key.TWO,function()invokeId("follow_upgrade")end,{ModifierKey.ALT})
    key(Key.THREE,function()invokeId("follow_collect")end,{ModifierKey.ALT})
    key(Key.T,function()invokeId("teleport_target")end,{ModifierKey.ALT})
    key(Key.B,function()invokeId("teleport_back")end,{ModifierKey.ALT})
    key(Key.H,function()invokeId("guide_details")end,{ModifierKey.ALT})
    key(Key.J,function()invokeId("follow_task")end,{ModifierKey.ALT})
    key(Key.K,function()invokeId("follow_recommended")end,{ModifierKey.ALT})
    key(Key.N,function()invokeId("follow_nearest_any")end,{ModifierKey.ALT})
    key(Key.M,function()invokeId("warp_go")end,{ModifierKey.ALT})
    key(Key.PAGE_UP,function()S.guideScroll=math.max(0,(S.guideScroll or 0)-4)end,{ModifierKey.ALT})
    key(Key.PAGE_DOWN,function()S.guideScroll=(S.guideScroll or 0)+4 end,{ModifierKey.ALT})
    -- Blueprint hooks operate after the original function and keep game events intact.
    RegisterCustomEvent("GetXPMultiplier",function(ctx,mult)
        if valid(S.pawn) and ctx:get()==S.pawn and S.xpMult~=1 then mult:set(mult:get()*S.xpMult) end
    end)
    RegisterCustomEvent("GetWeaponXPMultiplier",function(ctx,mult)
        if valid(S.pawn) and ctx:get()==S.pawn and S.xpMult~=1 then mult:set(mult:get()*S.xpMult) end
    end)
    RegisterCustomEvent("AddItemToInventory",function(_,item,count)
        if not S.coinGuard and S.coinMult>1 and valid(S.pawn) and count:get()>0 then
            attempt("coin multiplier",function()
                if softPath(item:get())=="/Game/Items/Treasure/Coins/Coin.Coin" then grantCoins(math.floor(count:get()*(S.coinMult-1))) end
            end)
        end
    end)
    RegisterCustomEvent("Set Health Points",function(ctx)
        if S.god and valid(S.pawn) and not S.pawn.IsDead and ctx:get()==S.pawn and not S.healthGuard then
            local p=S.pawn
            local full=maxHP(p)
            if p.Health<full then
                S.healthGuard=true
                attempt("health restore",function()p["Set Health Points"](p,full)end)
                S.healthGuard=false
            end
        end
    end)
    for _,name in ipairs({"Interact","GrantItemsAndActivate"})do
        RegisterCustomEvent(name,function(ctx)scene.invalidate(ctx:get());S.scanAt=0;S.progressAt=0 end)
    end
    local combat=cfg.combatBuilder(S)
    RegisterCustomEvent("TryApplyDamage",function(ctx,hit,incoming,applier,applied)
        local actor=ctx:get()
        if valid(actor)and actor:GetClass():GetFName():ToString()=="Gargoyle_Switch_C"then
            S.progressAt=0;S.scanAt=0
        end
        local ok,err=pcall(combat,ctx,hit,incoming,applier,applied)
        if not ok then S.combatError=tostring(err)end
    end)
    local renderer=cfg.uiBuilder.create(cfg)
    local function render(hud)
        local start=now()
        renderer:draw(hud,S)
        local elapsed=now()-start
        S.renderMaxMs=math.max(S.renderMaxMs or 0,elapsed)
        S.renderCount=(S.renderCount or 0)+1;S.renderSumMs=(S.renderSumMs or 0)+elapsed
    end
    RegisterCustomEvent("ReceiveDrawHUD",function(ctx)attempt("render",function()render(ctx:get())end)end)
    S.render=render;S.lockMenu=lockMenu;S.cheatsTick=cheatsTick
    local samples,lastFrame,frameIndex={},nil,0
    S.worker=LoopInGameThreadAfterFrames(1,function()
        attempt("scene update",function()
            if not valid(S.pawn)then lastFrame=nil;return end
            local t=now()
            if S.teleportAim and t>=S.teleportAim.atMs then
                local aim=S.teleportAim;S.teleportAim=nil
                if aim.pawn==S.pawn then
                    local rotation=aim.rotation
                    if aim.point then
                        local view=S.controller.PlayerCameraManager:GetCameraLocation()
                        rotation=object("/Script/Engine.Default__KismetMathLibrary"):FindLookAtRotation(view,aim.point)
                    end
                    if rotation then S.controller:SetControlRotation(rotation)end
                end
            end
            if lastFrame then
                frameIndex=frameIndex%240+1;samples[frameIndex]=t-lastFrame
            end
            lastFrame=t
            if scene.step()then
                commitSnapshot()
                if S.followGoal and S.guidance then trackGoal(S.followMain and 1 or S.followGoal,true)end
            end
        end)
    end)
    S.timer=LoopInGameThreadWithDelay(100,function()
        attempt("update",function()
            if not updatePawn()then
                if valid(S.controller)and S.menuLocked then lockMenu(false)end
                S.pawn=nil;return
            end
            local t=now()
            S.playerLoc=copy(S.pawn:K2_GetActorLocation());S.dead=S.pawn.IsDead;S.intro=S.pawn.InIntroCutscene
            if (S.dead or S.intro)and S.menu then lockMenu(false)end
            cheatsTick()
            if t>=(S.progressAt or 0)then
                local pStart=now()
                attempt("progress",readProgress);S.energyMax=maxEnergy(S.pawn)
                if S.followMain==nil and S.guidance then S.followMain=true;S.followGoal=1 end
                if S.followGoal and S.guidance then trackGoal(S.followMain and 1 or S.followGoal,true)end
                local pMs=now()-pStart
                S.progressMs=pMs;S.progressMaxMs=math.max(S.progressMaxMs or 0,pMs)
                S.progressAt=t+cfg.progressMilliseconds
            end
            if (S.markers or S.routeEnabled or S.advice or S.menu)and t>=S.scanAt and scan()then S.scanAt=t+cfg.scanMilliseconds end
            if S.target and not eligible(S.target)then S.target=nil;S.targetInfo=nil;S.scanAt=0;S.points={}end
            if S.target and t>=(S.inspectAt or 0)then
                attempt("target inspection",function()
                    local goal=S.followGoal and S.activeGoal or nil
                    S.targetInfo=scene.inspect(S.pawn,S.target,goal)
                    if S.targetInfo and goal and goal.actionKind=="vision"then
                        S.targetInfo.actionKind="vision"
                        S.targetInfo.maskEquipped=S.progress.hasEquipped("/RuneVisionAccessory/RuneVisionCharm.")
                    end
                end)
                S.inspectAt=t+200
            end
            if S.routeEnabled and t>=S.routeAt then buildRoute();S.routeAt=t+cfg.routeMilliseconds end
            local currentRow=S.rows and S.rows[S.row]
            if S.pending and(t>S.pending.untilMs or not currentRow or currentRow.id~=S.pending.id)then S.pending=nil end
            if t>=(S.publishAt or 0)and ModRef then
                local ordered={};for i,v in ipairs(samples)do ordered[i]=v end;table.sort(ordered)
                local values={queryMs=scene.metrics.queryMs,stepMaxMs=scene.metrics.stepMaxMs,objects=scene.metrics.objects,
                    renderMaxMs=S.renderMaxMs or 0,frameP95=ordered[math.max(1,math.floor(#ordered*.95))]or 0,
                    frameMax=ordered[#ordered]or 0,completed=scene.metrics.completed,
                    renderAvgMs=(S.renderSumMs or 0)/math.max(S.renderCount or 0,1),oneHitKills=S.oneHitKills or 0,
                    sceneError=scene.metrics.lastError or "",combatError=S.combatError or "",
                    visible=#(S.visible or{}),worldTargets=#scene.objectives(),extraQueryMaxMs=scene.metrics.extraQueryMaxMs or 0,
                    guideGoal=S.guidance and S.guidance.main.id or "",
                    targetLabel=S.target and S.target.label or "",oneHitEnabled=S.oneHit,
                    progressMs=S.progressMs or 0,progressMaxMs=S.progressMaxMs or 0}
                for key,value in pairs(values)do ModRef:SetSharedVariable("QueensGuide/metric/"..key,value)end
                S.publishAt=t+3000
            end
        end)
    end)
    if ModRef then ModRef.OnUnload=function()
        savePrefs()
        for _,field in ipairs({"god","stamina","energy","ultra","oneHit","speed","xpMult","coinMult","markers","routeEnabled","advice","guideDetails","taskHideDone","taskOnlyLoaded","menuTab"})do
            ModRef:SetSharedVariable("QueensGuide/setting/"..field,S[field])
        end
        if valid(S.pawn)then
            if S.godApplied then S.pawn.bCanBeDamaged=S.baseDamage end
            S.pawn.InternalDefaultMaxWalkSpeed=S.baseSpeed
            S.pawn["Internal Default Max Accel"]=S.baseAccel
            S.pawn.CharacterMovement.MaxWalkSpeed=S.baseSpeed
            S.pawn.CharacterMovement.MaxAcceleration=S.baseAccel
        end
        if valid(S.controller)and S.menuLocked then lockMenu(false)end
    end end
    log("Ready: F1 menu, F2 target, F4 route. Cheats default to off.")
    return S
end
