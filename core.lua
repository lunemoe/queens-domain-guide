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
    if ModRef then
        for _,field in ipairs({"god","stamina","energy","ultra","oneHit","speed","xpMult","coinMult","markers","routeEnabled","advice","guideDetails"})do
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
        local facts={flags={},inventory={},area="",beacons=scene.progress(),puzzles=scene.puzzles(S.pawn),kills=scene.kills(),equipped={},energyCapacity=S.energyMax or 0,objectStates=scene.states()}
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
            assert(S.target and eligible(S.target),"请先选择有效目标")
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
        toast(back and "已返回传送前的位置" or "已传送到目标附近 · Ctrl+B 返回")
    end
    local function cycle(value,choices,delta)
        local i=1; for n,v in ipairs(choices) do if v==value then i=n;break end end
        return choices[((i-1+delta)%#choices)+1]
    end
    local function toggle(field)
        S[field]=not S[field]
    end
    local function onOff(value) return value and "开启" or "关闭" end
    local function taskGroup()
        return S.guidance and S.guidance.taskGroups and S.guidance.taskGroups[S.taskGroupIndex or 1]
    end
    local function selectTask(delta)
        local group=taskGroup()
        if not group or #group.indices==0 then toast("当前分类暂无任务")return end
        S.taskIndex=((S.taskIndex or 1)-1+(delta or 0))%#group.indices+1
        S.taskCatalogueIndex=group.indices[S.taskIndex]
        S.detailTaskIndex=S.taskCatalogueIndex;S.guidePhaseIndex=0
        S.guideDetails=true;S.guideScroll=0
    end
    local newRows={
        {"路线指引 [F4]",function()return onOff(S.routeEnabled) end,function()toggle("routeEnabled"); S.routeAt=0 end},
        {"物品 / 互动标记",function()return onOff(S.markers) end,function()toggle("markers")end},
        {"目标类别 [F3]",function()return filters[S.filter][1] end,function(d)S.filter=cycle(S.filter,{1,2,3,4,5,6,7},d);S.target=nil;S.followMain=false;S.followGoal=nil;S.scanAt=0 end},
        {"切换目标 [F2 / Shift+F2]",function()return (#S.targets).." 个目标" end,function(d)nextTarget(d)end},
        {"无敌 / 自动满血 [F5]",function()return onOff(S.god) end,function()toggle("god")end},
        {"无限体力 [F6]",function()return onOff(S.stamina) end,function()toggle("stamina")end},
        {"无限法力 / 能量 [F7]",function()return onOff(S.energy)..((S.energyMax or 0)<=0 and " · 尚未解锁" or "") end,function()toggle("energy")end},
        {"无限必杀能量",function()return onOff(S.ultra)..((S.progress and not S.progress.has("/UltraGem/"))and " · 尚未解锁" or "") end,function()toggle("ultra")end},
        {"移动速度 [F8]",function()return S.speed.." 倍" end,function(d)S.speed=cycle(S.speed,{1,1.5,2,3,5},d)end},
        {"经验 / 武器经验倍率",function()return S.xpMult.." 倍" end,function(d)S.xpMult=cycle(S.xpMult,{1,2,5,10,50},d)end},
        {"金币拾取倍率",function()return S.coinMult.." 倍" end,function(d)S.coinMult=cycle(S.coinMult,{1,2,5,10,50},d)end},
        {"增加 10000 金币 [F9]",nil,function()grantCoins(10000);toast("已增加 10000 金币")end},
        {"增加 10000 经验 [F10]",nil,function()S.pawn:Player_GiveXP(10000);toast("已增加经验（应用当前倍率）")end},
        {"传送到目标 [Ctrl+T]",nil,function()teleport(false)end},
        {"返回传送前的位置 [Ctrl+B]",nil,function()teleport(true)end},
        {"获得全部武器",nil,function()gameCheat("GiveAllWeapons");toast("已获得全部武器")end},
        {"获得全部饰品",nil,function()gameCheat("GiveAllAccessories");toast("已获得全部饰品")end},
        {"获得全部投掷武器",nil,function()gameCheat("GiveAllThrowingWeapons");toast("已获得全部投掷武器")end},
        {"获得全部消耗品",nil,function()gameCheat("GiveAllConsumables");toast("已获得全部消耗品")end},
        {"获得全部钥匙",nil,function()gameCheat("GiveAllKeys");toast("已获得全部钥匙")end},
        {"解锁全部传送点",nil,function()gameCheat("UnlockAllTeleporters");toast("已解锁全部传送点")end},
        {"解锁全部检查点",nil,function()gameCheat("UnlockAllCheckpoints");toast("已解锁全部检查点")end},
        {"获得全部游戏指南",nil,function()gameCheat("GiveAllGuides");toast("已获得全部游戏指南")end},
        {"扫描距离",function()return cfg.radiusMetres.." 米" end,function(d)cfg.radiusMetres=cycle(cfg.radiusMetres,{100,250,500,1000},d);S.scanAt=0 end},
        {"跟随当前主线建议 [Ctrl+1]",nil,function()trackGoal(1)end},
        {"跟随能力提升建议 [Ctrl+2]",nil,function()trackGoal(2)end},
        {"跟随附近收集建议 [Ctrl+3]",nil,function()trackGoal(3)end},
        {"当前可做的事 [Ctrl+G]",function()return onOff(S.advice)end,function()toggle("advice")end},
        {"显示密度",function()return ({"轻量","标准","详细"})[cfg.performancePreset]end,function(d)
            cfg.performancePreset=cycle(cfg.performancePreset,{1,2,3},d)
            local settings=({{8,6000,24},{14,4000,40},{24,3000,60}})[cfg.performancePreset]
            cfg.maxLabels,cfg.scanMilliseconds,cfg.renderCandidateLimit=settings[1],settings[2],settings[3]
            commitSnapshot();toast("显示密度："..({"轻量","标准","详细"})[cfg.performancePreset])
        end},
        {"界面大小",function()return string.format("%.0f%%",cfg.uiScale*100)end,function(d)
            cfg.uiScale=cycle(cfg.uiScale,{.85,1,1.15},d);toast("界面大小："..math.floor(cfg.uiScale*100).."%")
        end},
        {"一击必杀 [Home]",function()return onOff(S.oneHit)end,function()toggle("oneHit")end},
        {"当前步骤详细攻略 [Ctrl+H]",function()return onOff(S.guideDetails)end,function()toggle("guideDetails");S.guideScroll=0 end},
        {"切换到已持有的苍焰火炬",nil,function()
            local item=object("/Game/Items/Weapons/Torch/Torch_Weapon_Item.Torch_Weapon_Item")
            assert(valid(item),"苍焰火炬尚未载入")
            S.pawn:AutoEquipItem(item);S.pawn:EquipItemWeapon(item)
            toast("已装备苍焰火炬 · 用 "..(S.altAttackKey or "鼠标右键").." 发射火球")
        end},
        {"查看攻略阶段",function()
            local n=S.guidePhaseIndex or 0
            return n==0 and "当前自动阶段"or S.guidance and S.guidance.catalogue[n].title or "正在读取"
        end,function(d)
            if not S.guidance or not S.guidance.catalogue then toast("攻略正在读取")return end
            S.guidePhaseIndex=((S.guidePhaseIndex or 0)+d)%(#S.guidance.catalogue+1)
            S.guideDetails=true;S.guideScroll=0
        end},
        {"跟随所选攻略阶段",nil,function()
            if not S.guidePhaseIndex or S.guidePhaseIndex==0 then trackGoal(1);return end
            S.phaseFollowIndex=S.guidePhaseIndex;trackGoal(4)
        end},
        {"装备已持有的灵视面具",nil,function()
            local item=object("/Game/Items/Accessories/RuneVisionAccessory/RuneVisionCharm.RuneVisionCharm")
            assert(valid(item),"灵视面具尚未载入")
            S.pawn:AutoEquipItem(item);toast("已装备灵视面具 · 携带对应镜片后对准符印互动")
        end},
        {"任务分类",function()local group=taskGroup();return group and group.title or "正在读取"end,function(d)
            if not S.guidance or not S.guidance.taskGroups then toast("任务正在读取")return end
            S.taskGroupIndex=((S.taskGroupIndex or 1)-1+d)%#S.guidance.taskGroups+1
            S.taskIndex=1;selectTask(0)
        end},
        {"查看本类任务",function()
            local group=taskGroup();local index=group and group.indices[S.taskIndex or 1]
            local goal=index and S.guidance.catalogue[index]
            return goal and string.format("%d/%d · %s%s",S.taskIndex or 1,#group.indices,goal.completed and "✓ "or "",goal.title)or "正在读取"
        end,function(d)selectTask(d)end},
        {"跟随本类任务 [Ctrl+J]",nil,function()
            local group=taskGroup();S.taskCatalogueIndex=group and group.indices[S.taskIndex or 1]
            trackGoal(5);S.guideDetails=true
        end},
        {"跟随推荐任务 [Ctrl+K]",function()return S.guidance and S.guidance.taskRecommendation and S.guidance.taskRecommendation.title or "请在分类中查看任务"end,function()
            trackGoal(6);S.guideDetails=true
        end},
    }
    local descriptions={
        [1]="导航路线沿地形显示；方向参考仅指示目标方向。靠近物品后会显示拾取提示。",
        [2]="标记定位到实际物品模型。密集标签会避让，减少遮挡。",
        [3]="按类别筛选目标；切换类别会退出自动主线跟随。",
        [4]="切换到扫描范围内的下一个或上一个目标。",
        [5]="启用伤害免疫并自动恢复生命值；关闭后恢复角色原来的受伤设置。",
        [6]="保持体力充足，便于奔跑和攻击。",
        [7]="取得能量电池后可用；保持已解锁的能量槽充满。",
        [8]="取得风暴神石后可用；保持必杀能量充满。",
        [9]="调整移动速度；恢复到 1 倍即可回到原速度。",
        [10]="改变之后获得的角色与武器经验倍率。",
        [11]="改变之后拾取的古币数量。手动增加金币不会再次乘上倍率。",
        [12]="向背包增加 10000 古币；会随存档保存。",
        [13]="增加 10000 基础经验，应用当前经验倍率。",
        [14]="传送到目标附近。成功后记录返回位置；找不到站立空间时取消。",
        [15]="返回最近一次成功传送前的位置。切换角色或场景后会清除旧位置。",
        [24]="调整目标扫描范围。较大范围会增加可见目标数量。",
        [25]="根据背包和攻略选择当前主线目标；取得物品后自动更新。",
        [26]="跟随补给、武器或永久升级建议。",
        [27]="跟随附近未获得的收集物。",
        [28]="显示或隐藏攻略建议面板。靠近目标时面板会缩小。",
        [29]="轻量模式显示较少标签，降低更新频率；标准模式适合日常探索。",
        [30]="调整文字和面板大小；布局会随屏幕尺寸更新。",
        [31]="你的有效命中会击倒普通敌人并正常结算。女王与结局灵魂战保留原生伤害以累计结局武器伤害；战后跪地领奖者保留互动。",
        [32]="显示当前步骤的前置条件、具体操作、完成判据与易遗漏处。Ctrl+PgUp / PgDn 滚动。",
        [33]="自动装备背包中的苍焰火炬并切到手持，然后用副攻击发射火球点亮信标。",
        [34]="左 / 右查看各章主线、支线与结局步骤；选择“当前自动阶段”恢复实时说明。",
        [35]="为当前选中的攻略接上实际目标标记；前置条件仍按详细攻略核对。Ctrl+1 恢复自动主线。",
        [36]="把背包中的灵视面具加入装备；携带本阶段所需镜片后对准符印互动。",
        [37]="左 / 右选择主线、NPC、收集、机关、回忆或魔典口令分类。",
        [38]="左 / 右查看本类每项任务；F1关闭后显示具体路线、前置条件与领奖步骤。完成状态只按已读取证据显示。",
        [39]="跟随当前分类选中的任务。Ctrl+H显示具体步骤，Ctrl+1回到自动主线。",
        [40]="选择已载入、可交付或可领奖的任务；推荐支线不会阻挡主线。",
    }
    newRows[7].enabled=function()return (S.energyMax or 0)>0 end
    newRows[8].enabled=function()return S.progress and S.progress.has("/UltraGem/")end
    newRows[15].enabled=function()return S.returnPoint~=nil end
    newRows[33].enabled=function()return S.progress and S.progress.has("/Weapons/Torch/")end
    newRows[36].enabled=function()return S.progress and S.progress.has("/RuneVisionAccessory/RuneVisionCharm.")end
    for i,row in ipairs(newRows)do
        row.description=descriptions[i]
        local action=row[3]
        if i>=16 and i<=23 then
            row.permanent=true
            row.description="将批量发放物品或解锁进度，并随游戏存档保存。再次按 Enter 确认执行。"
        end
            row[3]=function(d,confirmed)
            if row.enabled and not row.enabled()then toast(row.description);return end
            if row.permanent and cfg.confirmBulkActions then
                if not S.pending or S.pending.row~=i or now()>S.pending.untilMs then
                    S.pending={row=i,untilMs=now()+8000};toast("再次按 Enter 确认："..row[1]);return
                end
                if not confirmed then toast("按 Enter 确认："..row[1]);return end
                S.pending=nil
            end
            action(d)
            if row[2]then toast(row[1]:gsub(" %[[^%]]+%]","").."："..row[2]())end
        end
    end
    local rows=S.rows or newRows
    if S.rows then for i,row in ipairs(newRows)do rows[i]=row end;for i=#newRows+1,#rows do rows[i]=nil end end
    S.rows=rows
    local function invoke(index,delta,confirmed)
        if not updatePawn() then toast("请先进入游戏") return end
        if S.pawn.IsDead then toast("角色已死亡，请先继续游戏")return end
        local ok,err=pcall(function()rows[index][3](delta or 1,confirmed)end)
        if not ok then toast("操作未完成："..tostring(err):match("[^\n]+")) end
    end
    S.invoke=invoke; S.scan=scan; S.buildRoute=buildRoute; S.teleport=teleport; S.grantCoins=grantCoins; S.activeSave=activeSave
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
    key(Key.F2,function()invoke(4,1)end)
    key(Key.F2,function()invoke(4,-1)end,{ModifierKey.SHIFT})
    -- Replace the old callbacks too when this file is hot-reloaded.
    if _G.QueensGuideBindings then
        _G.QueensGuideBindings[tostring(Key.F11)..":"]=function()end
        _G.QueensGuideBindings[tostring(Key.F12)..":"]=function()end
    end
    for k,index in pairs({[Key.F3]=3,[Key.F4]=1,[Key.F5]=5,[Key.F6]=6,[Key.F7]=7,[Key.F8]=9,[Key.F9]=12,[Key.F10]=13}) do
        local row=index;key(k,function()invoke(row,1)end)
    end
    key(Key.UP_ARROW,function()if S.menu then S.row=((S.row-2)%#rows)+1 end end)
    key(Key.DOWN_ARROW,function()if S.menu then S.row=(S.row%#rows)+1 end end)
    key(Key.LEFT_ARROW,function()if S.menu then invoke(S.row,-1)end end)
    key(Key.RIGHT_ARROW,function()if S.menu then invoke(S.row,1)end end)
    key(Key.RETURN,function()if S.menu then invoke(S.row,1,true)end end)
    key(Key.PAGE_UP,function()if S.menu then S.row=math.max(1,S.row-10);S.pending=nil end end)
    key(Key.PAGE_DOWN,function()if S.menu then S.row=math.min(#rows,S.row+10);S.pending=nil end end)
    key(Key.HOME,function()invoke(31)end)
    key(Key.G,function()invoke(28)end,{ModifierKey.CONTROL})
    key(Key.ONE,function()invoke(25)end,{ModifierKey.CONTROL})
    key(Key.TWO,function()invoke(26)end,{ModifierKey.CONTROL})
    key(Key.THREE,function()invoke(27)end,{ModifierKey.CONTROL})
    key(Key.T,function()invoke(14)end,{ModifierKey.CONTROL})
    key(Key.B,function()invoke(15)end,{ModifierKey.CONTROL})
    key(Key.H,function()invoke(32)end,{ModifierKey.CONTROL})
    key(Key.J,function()invoke(39)end,{ModifierKey.CONTROL})
    key(Key.K,function()invoke(40)end,{ModifierKey.CONTROL})
    key(Key.PAGE_UP,function()S.guideScroll=math.max(0,(S.guideScroll or 0)-4)end,{ModifierKey.CONTROL})
    key(Key.PAGE_DOWN,function()S.guideScroll=(S.guideScroll or 0)+4 end,{ModifierKey.CONTROL})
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
                attempt("progress",readProgress);S.energyMax=maxEnergy(S.pawn)
                if S.followMain==nil and S.guidance then S.followMain=true;S.followGoal=1 end
                if S.followGoal and S.guidance then trackGoal(S.followMain and 1 or S.followGoal,true)end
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
            if S.pending and(t>S.pending.untilMs or S.pending.row~=S.row)then S.pending=nil end
            if t>=(S.publishAt or 0)and ModRef then
                local ordered={};for i,v in ipairs(samples)do ordered[i]=v end;table.sort(ordered)
                local values={queryMs=scene.metrics.queryMs,stepMaxMs=scene.metrics.stepMaxMs,objects=scene.metrics.objects,
                    renderMaxMs=S.renderMaxMs or 0,frameP95=ordered[math.max(1,math.floor(#ordered*.95))]or 0,
                    frameMax=ordered[#ordered]or 0,completed=scene.metrics.completed,
                    renderAvgMs=(S.renderSumMs or 0)/math.max(S.renderCount or 0,1),oneHitKills=S.oneHitKills or 0,
                    sceneError=scene.metrics.lastError or "",combatError=S.combatError or "",
                    visible=#(S.visible or{}),worldTargets=#scene.objectives(),extraQueryMaxMs=scene.metrics.extraQueryMaxMs or 0,
                    guideGoal=S.guidance and S.guidance.main.id or "",
                    targetLabel=S.target and S.target.label or "",oneHitEnabled=S.oneHit}
                for key,value in pairs(values)do ModRef:SetSharedVariable("QueensGuide/metric/"..key,value)end
                S.publishAt=t+3000
            end
        end)
    end)
    if ModRef then ModRef.OnUnload=function()
        for _,field in ipairs({"god","stamina","energy","ultra","oneHit","speed","xpMult","coinMult","markers","routeEnabled","advice","guideDetails"})do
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
