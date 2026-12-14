-- Task decisions use plain progress facts and cached records only.
local MAP_AREAS = {
    ["100_GR"] = "尼亚希德岛（地表）",
    ["110_GR_dungeon"] = "尼亚希德地下墓室",
    ["125_GR_CubeHall"] = "尼亚希德红化洞室",
    ["130_GR_outerisles"] = "尼亚希德外围海岛",
    ["140_GR_ShopIsleOnly"] = "乌姆巴达商贸小岛",
    ["200_AQ"] = "奥布穆尔神殿（外围）",
    ["210_AQ_underground"] = "奥布穆尔地下圣池与囚廊",
    ["300_LIB"] = "知识之塔（内部）",
    ["310_LIB_exterior"] = "知识之塔（外围与屋顶）",
    ["320_LIB_basement"] = "知识之塔（地下陷阱层）",
    ["400_MAUS_entrance"] = "戴姆波陵墓（入口与蜘蛛洞）",
    ["420_MAUS_mid"] = "戴姆波陵墓（中层大厅）",
    ["450_MAUS_darkmaze"] = "戴姆波陵墓（符印深层迷宫）",
    ["500_AUT"] = "远古世界（主岛与电塔）",
    ["510_AUT_droptunnel"] = "远古世界（通风竖井与沃达索岛链）",
    ["600_Castle"] = "西拉特苏城堡（内部）",
    ["610_Castle_Ext"] = "西拉特苏城堡（外墙与桥梁）",
    ["700_SZ_GR"] = "幽暗下界（尼亚希德侧）",
    ["710_SZ_AQ"] = "腐烂通路（奥布穆尔侧）",
    ["720_SZ_LIB"] = "知识塔下界隐域",
    ["730_HOD"] = "失修大厅（城堡下层）",
    ["740_SZ_Prison"] = "遗忘地牢",
    ["750_SZ_MAUS2"] = "戴姆波深渊（加吉通道侧）",
    ["760_Dekanima"] = "罪业秘录（笼室与高台）",
    ["760_SZ_AUT"] = "罪业秘录",
    ["770_SZ_Swamp"] = "腐烂洞穴与腐水湖",
    ["775_JigekiTemple"] = "吉格基神殿",
    ["780_SZ_Depths"] = "翠绿洼地与普维玛神殿",
    ["790_SG"] = "石化庭院",
    ["800_FinalZone"] = "终焉仪式圣域",
    ["VideoConfigMap"] = "乌姆巴达商贸小岛（失货箱）",
}

local function areaName(mapId)
    if not mapId or mapId == "" then return nil end
    return MAP_AREAS[mapId] or mapId
end

return function(data,match)
    local function copy(d)local r={};for k,v in pairs(d)do r[k]=v end;return r end
    local function goal(d)
        local r=copy(d);r.kind=r.kind or "任务指引";r.patterns=r.patterns or{}
        r.actorPatterns={};r.itemPatterns={};r.lowerActorPatterns={};r.actionKind=r.actionKind or "interact"
        for _,p in ipairs(r.patterns)do
            if p:sub(1,1)=="/"then
                r.itemPatterns[#r.itemPatterns+1]=p
            else
                r.actorPatterns[#r.actorPatterns+1]=p
                r.lowerActorPatterns[#r.lowerActorPatterns+1]=p:lower()
            end
        end
        r.hint=r.detail and r.detail.steps[1]or "Alt+H 查看具体任务步骤。"
        r.areaLabel=areaName(r.map)
        r.key=r.map and r.instance and (r.map..":"..r.instance) or nil
        r.keyLower=r.key and r.key:lower() or nil
        r.mapLower=r.map and r.map:lower() or nil
        r.unloadedProgressText=r.areaLabel and ("位于 "..r.areaLabel.."（尚未载入或待核对）") or "位置未载入或状态未读取"
        r.meta={__index=r}
        return r
    end
    local routes,byGroup={},{}
    for _,d in ipairs(data.routes or{})do
        local g=goal(d);routes[#routes+1]=g
        byGroup[d.group]=byGroup[d.group]or{};table.insert(byGroup[d.group],g)
    end
    local npcSpecs={
        npc_ekonta={actor="Knight_Ekonta",ghost="Knight_Ekonta_NPC_Ghost",memory="Knight_Memento_Item"},
        npc_aganmi={actor="Raider_NPC_BP",ghost="Raider_Ghost_NPC_BP",memory="Raider_Memento_Item",item="/RaiderNecklaceKey/",group="crew_necklaces",counter="RaiderNeckacesTurnedIn",total=4,batch=4,done="GaveRaiderCaptainNecklaces"},
        npc_gagi={actor="Chef_NPC_BP",ghost="Chef_Ghost_BP",memory="Chef_Memento_Item",item="/Mealticket/",group="meal_tickets",counter="MealTicketsCollected",total=60,batch=10,done="ChefQuestDone"},
        npc_erma={actor="Fishwife_NPC_BP",ghost="Fishwife_Ghost_BP",memory="Fish_Memento_Item",item="/KeyItems/Egg/",group="orbewa_eggs",counter="FishWifeTotalEggs",total=50,batch=1,done="FishWifeQuestDone",bossAlias="erma_treacherous_sea_prince"},
        npc_ossi={actor="Scientist_NPC_BP",ghost="Scientist_Ghost_NPC_BP",memory="Scientist_Memento_Item",item="/ScientistUpgrades/WeaponUpgradeUnlock_",group="data_modules",counter="ScientistDataGiven",total=10,batch=1,done="ScientistQuestFinished",bossAlias="ossi_strange_explorer"},
        npc_wourha={actor="Librarian_NPC_BP",ghost="Librarian_Ghost_NPC_BP",memory="Librarian_Memento_Item",done="LibrarianQuestDone"},
        npc_peha={actor="BMMC_NPC_BP",ghost="BMMC_Ghost_NPC_BP",memory="BMMC_Memento_Item",done="BMMC_RewardCount"},
        npc_gius={actor="King_NPC_BP",ghost="King_Ghost_NPC_BP",memory="King_Memento_Item"},
        npc_umbada_ducks={actor="Merchant_NPC_BP",group="merchant_ducks",batch=1},
        npc_umbada_energy={actor="Merchant_NPC_BP"},
        npc_umbada_merchandise={actor="Merchant_NPC_BP",group="umbada_lost_merchandise"},
        npc_strange_voices={actor="SecretSkullDoor_NPC_BP",item="/SecretRelicKey/",group="silver_skulls",counter="SkullsTurnedIn",total=69,batch=1},
        npc_ossi_upgrades={actor="Scientist_NPC_BP"},
        npc_wourha_books={actor="Librarian_NPC_BP",group="six_lost_books"},
        npc_aganmi_wreck={actor="Raider_NPC_BP"},
        garden_fountain={actor="AQR_KeyRecepticle",map="790_SG"},
        garden_skull_door={actor="SecretSkullDoor_NPC_BP",map="790_SG"},
        memento_forge={actor="MementoRecepticle"},
    }
    local function known(f,key)local n=key and f.flags[key];if type(n)=="number"then return n end end
    local function dead(f,pattern)
        for path,n in pairs(f.kills or{})do if n>0 and path:lower():find(pattern:lower(),1,true)then return true end end
        return false
    end
    return function(f,g,records)
        local catalogue=g.catalogue;local indexes={}
        for i,d in ipairs(catalogue)do indexes[d.id]=i end
        local function append(d)
            if indexes[d.id]then catalogue[indexes[d.id]]=d
            else catalogue[#catalogue+1]=d;indexes[d.id]=#catalogue end
        end
        local recordMap,recordsByMap,npcs,spawners,liveSpawners,spawnerByType={},{},{},{},{},{}
        for _,r in ipairs(records or{})do
            if r.worldName then
                local wl=r.worldName:lower()
                local bucket=recordsByMap[wl];if not bucket then bucket={};recordsByMap[wl]=bucket end
                bucket[#bucket+1]=r
                if r.instanceName then recordMap[wl..":"..r.instanceName:lower()]=r end
            end
            if r.category=="npc"then npcs[#npcs+1]=r end
            if r.role=="spawner"or r.category=="enemy"then
                spawners[#spawners+1]=r
                if r.available~=false and not r.completed then
                    local et=r.enemyType
                    if et then
                        local prev=spawnerByType[et]
                        if not prev then
                            local entry={rec=r,mt=r.matchText or ""}
                            spawnerByType[et]=entry;liveSpawners[#liveSpawners+1]=entry
                        elseif (r.distance or math.huge)<(prev.rec.distance or math.huge)then
                            prev.rec=r;prev.mt=r.matchText or ""
                        end
                    else
                        liveSpawners[#liveSpawners+1]={rec=r,mt=(r.matchText or ""):lower()}
                    end
                end
            end
        end
        local nearest={}
        local objectStates=f.objectStates or{}
        local insertedItems=f.puzzles and f.puzzles.insertedItems or{}
        for _,definition in ipairs(routes)do
            local key=definition.key
            local live
            if definition.keyLower then
                live=recordMap[definition.keyLower]
            elseif not definition.noWorldTarget then
                if definition.group=="bestiary"then
                    local pats=definition.lowerActorPatterns
                    if pats and #pats>0 and #liveSpawners>0 then
                        for si=1,#liveSpawners do
                            local s=liveSpawners[si]
                            if not live or s.rec.distance<live.distance then
                                for pi=1,#pats do
                                    if s.mt:find(pats[pi],1,true)then live=s.rec;break end
                                end
                            end
                        end
                    end
                else
                    local pool=definition.mapLower and recordsByMap[definition.mapLower] or records
                    if pool and #pool>0 then live=match(definition,pool)end
                end
            end
            local state=key and objectStates[key]
            local completed=state and state.completed==true or live and live.completed==true or false
            local r=setmetatable({completed=completed,loaded=live~=nil,liveDistance=live and live.distance or nil},definition.meta)
            if not definition.areaLabel and live and live.worldName then r.areaLabel=areaName(live.worldName)end
            if definition.bookItem then
                r.completed=false
                for path,value in pairs(insertedItems)do
                    if value and path:find(definition.bookItem,1,true)then r.completed=true;break end
                end
                if f.found(definition.bookItem)then
                    r.map=definition.bookSlot.map;r.instance=definition.bookSlot.instance
                    r.actorPatterns=definition.bookSlot.patterns;r.itemPatterns={};r.targetRole="book-receptacle"
                    r.hint=definition.bookSlot.map=="760_SZ_AUT"
                        and "书已找到，回罪业秘录按四神徽记放入对应书槽（击败奥布乔使者后笼中才出现《贪婪的达吉》）。"
                        or "书已找到，回知识塔放入详细攻略注明的编号书槽；已放入的书不再要求背包持有。"
                    r.areaLabel=areaName(r.map)
                    key=r.map..":"..r.instance;live=recordMap[key:lower()]
                    r.loaded=live~=nil;r.liveDistance=live and live.distance or nil
                    if live and live.completed then r.completed=true end
                end
            end
            if definition.evolvedItem or definition.collectItem or definition.baseItem then
                local doneByItem=definition.evolvedItem and f.found(definition.evolvedItem)
                    or definition.id=="evo:holy_sword_endu" and f.found("/Weapons/FlyingSwordTrue/")
                    or definition.collectItem and f.found(definition.collectItem)
                if doneByItem then
                    r.completed=true;r.noWorldTarget=true;r.loaded=false;r.liveDistance=nil
                    r.progressText=definition.evolvedItem and "已完成进化 / 取得最终成品" or "已获得此武器"
                    r.hint="已完成此项武器目标，可继续推进其余收集或升级。"
                elseif definition.baseItem and f.found(definition.baseItem) then
                    r.completed=false;r.noWorldTarget=true;r.loaded=false;r.liveDistance=nil
                    r.progressText=definition.evolveStatusText or "已持有底胚 · 命中敌人练级进化"
                    r.hint=definition.evolveHint or "已持有底胚武器，命中敌人练级即可触发进化或断裂（检查未装备 Preservation Asanawa）。"
                end
            end
            if not r.progressText then
                r.progressText=r.completed and "已确认完成此处互动"
                    or live and "目标已载入；完成状态需核对"
                    or definition.unloadedProgressText
            end
            if live and live.available~=false and not live.completed and not r.completed and not r.noWorldTarget then
                local old=nearest[definition.group]
                if not old or live.distance<old.distance then nearest[definition.group]={goal=r,distance=live.distance}end
            end
            append(r)
        end
        local cards,best={},nil
        for _,d in ipairs(data.quests or{})do
            local spec=npcSpecs[d.id]or{};local card=goal(d)
            card.actorPatterns={spec.actor or ""};card.itemPatterns={};card.map=spec.map
            card.actorCategory="npc";card.excludePatterns={"ghost"}
            if d.id=="garden_fountain"or d.id=="garden_skull_door"or d.id=="memento_forge"then card.actorCategory=nil end
            local held=spec.item and f.count(spec.item)or 0
            if d.id=="npc_umbada_ducks"then
                for _,item in ipairs(f.inventory or{})do
                    if item.path:lower():find("/shopprogressionkey/",1,true)and item.path:lower():find("duck",1,true)then held=held+math.max(item.count,0)end
                end
            end
            local delivered=known(f,spec.counter)
            local finished=(known(f,spec.done)or 0)>0
            if d.id=="npc_peha"then finished=finished or f.found("/RuneVisionAccessory/RuneVisionUnlock1.")end
            if d.id=="npc_gius"then finished=f.found("/KingSword_Remnant/")or f.found("/FlyingSwordTrue/")end
            if d.id=="npc_wourha"then
                local pct=known(f,"LibrarianBestiaryCompletionPercent")
                if pct and pct>=100 then finished=true end
            end
            local memory=spec.memory and f.found("/Memento_Content/"..spec.memory)
            card.completed=memory==true
            if d.id=="garden_fountain"then card.completed=f.found("/TridentKeys/TridentKey_Consumed")end
            if d.id=="garden_skull_door"then card.completed=(known(f,"SkullDoorQuestDone")or 0)>0 end
            if d.id=="npc_strange_voices"then
                finished=finished or (known(f,"SkullDoorQuestDone")or 0)>0 or (delivered or 0)>=69
                card.completed=(known(f,"SkullRitualCompleted")or 0)>0
            end
            local ducksUnlocked
            if d.id=="npc_umbada_ducks"then
                ducksUnlocked=0
                for _,dk in ipairs({"ShopUnlockFinished","ShopkeepUnlock1","ShopkeepUnlock2","ShopkeepUnlock3","ShopkeepUnlock4"})do
                    if (known(f,dk)or 0)>0 then ducksUnlocked=ducksUnlocked+1 end
                end
                if ducksUnlocked>=5 then finished=true;card.completed=true end
            end
            local weaponsUpgraded
            if d.id=="npc_ossi_upgrades"then
                weaponsUpgraded=known(f,"TotalWeaponsUpgraded")
                if weaponsUpgraded and weaponsUpgraded>=63 then finished=true;card.completed=true end
            end
            if d.id=="npc_umbada_energy"then
                -- Read exact ShopPurchases["upgrade_energycap_half"]; never infer from field EnergyCell / energyCapacity.
                local sp=f.shopPurchases
                card.completed=type(sp)=="table" and (sp.upgrade_energycap_half or 0)>=1 or false
            end
            if d.id=="memento_forge"then card.completed=f.found("/Weapons/SpectralSword/")end
            local status=card.completed and (spec.memory and "回忆已取得"or "已完成")or finished and "已交付，继续领奖 / 回访"or held>0 and "有物品可交付"or "按步骤推进"
            if d.id=="npc_umbada_energy"then
                status=card.completed and "已购买商店小能量电池"
                    or (type(f.shopPurchases)=="table" and "尚未购买（需 3 阶商店解锁，35 古币）" or "待核对商店小能量电池购买状态")
            elseif d.id=="npc_umbada_ducks"then
                status=(card.completed and "五只鸭子全部解锁" or status).." · 已解锁 "..tostring(ducksUnlocked).."/5 · 背包 "..held
            elseif d.id=="npc_umbada_merchandise"then
                local spent=known(f,"ShopAmountSpent")
                if spent~=nil then status=status.." · 商店累计消费 "..tostring(spent).."/1000" end
            elseif d.id=="npc_wourha"then
                local pct=known(f,"LibrarianBestiaryCompletionPercent")
                if pct~=nil then status=status.." · 图鉴 "..tostring(pct).."%" end
            elseif d.id=="npc_ossi_upgrades"then
                status=(card.completed and "全部 63 项武器升级已完成" or status).." · 已升级 "..(weaponsUpgraded~=nil and tostring(weaponsUpgraded) or "待读取").."/63"
            elseif d.id=="npc_ekonta"then
                local activeKnights=known(f,"KnightGhostsActive")
                if activeKnights~=nil then status=status.." · 已到场骑士 "..tostring(activeKnights) end
            end
            if spec.total then status=status.." · 已交 "..(delivered~=nil and tostring(delivered)or "待读取").."/"..spec.total.." · 背包 "..held end
            if spec.memory and not card.completed and finished then
                local boss=spec.bossAlias and data.aliases.anchors[spec.bossAlias]
                if boss and not dead(f,boss.enemy_data)then
                    card.map=boss.map;card.instance=boss.actor
                    card.actorPatterns=boss.classPatterns;card.actorCategory=nil;card.excludePatterns=nil
                    card.targetRole="spawner";card.actionKind="fight";card.hint="交付后离开再返回，先完成任务后的战斗；之后使用回忆镜。"
                else
                    card.actorPatterns={spec.ghost or spec.actor};card.excludePatterns=nil;card.actionKind="mirror"
                    card.hint=f.has("/Consumables/MementoMirror/")and "离开再回到人物原处，使用回忆镜显现鬼魂，再交谈领取回忆。"or "先从奥布乔使者战后对话领取回忆镜，再回人物原位置使用并交谈。"
                end
            elseif spec.group and not finished and(not delivered or not spec.total or delivered<spec.total)and held<(spec.batch or 1)and nearest[spec.group]then
                local collect=nearest[spec.group].goal
                card.map=collect.map;card.instance=collect.instance;card.actorCategory=nil
                card.actorPatterns=collect.actorPatterns;card.itemPatterns=collect.itemPatterns
                card.hint="先收集任务物品，已达到交付数量后再回对应人物。"
            end
            if d.id=="npc_gius"and not card.completed and f.has("/Consumables/MementoMirror/")and(f.found("/KingSword_Remnant/")or f.has("/FlyingSwordTrue/"))then
                card.actorPatterns={spec.ghost};card.excludePatterns=nil;card.actionKind="mirror";finished=true
            end
            if card.completed then card.noWorldTarget=true;card.hint="此任务已取得完成证据，继续其他尚未完成的任务。"end
            card.areaLabel=areaName(card.map)
            card.progressText=status
            local detail=copy(card.detail);detail.need=detail.need.."\n当前："..status;card.detail=detail
            local live
            if not card.noWorldTarget then
                if card.map and card.instance then
                    live=recordMap[(card.map..":"..card.instance):lower()]
                else
                    local pool=card.actorCategory=="npc"and npcs
                        or (card.targetRole=="spawner" and spawners)
                        or (card.map and recordsByMap[card.map:lower()])
                        or records
                    if pool and #pool>0 then live=match(card,pool)end
                end
            end
            card.loaded=live~=nil
            card.liveDistance=live and live.distance or nil
            append(card);cards[#cards+1]=card
            if spec.memory then
                local memoryCard=copy(card);memoryCard.id="memory:"..d.id;memoryCard.group="memory_tasks"
                memoryCard.title="回忆 · "..card.title;append(memoryCard)
            end
            if not card.completed and live then
                local score=(finished and 200 or held>=(spec.batch or math.huge)and 100 or 10)-math.min(live.distance or 9999,9999)/10000
                if not best or score>best.score then best={goal=card,score=score}end
            end
        end
        for _,d in ipairs(catalogue)do
            if not d.areaLabel and (d.map or d.areaMap) then d.areaLabel=areaName(d.map or d.areaMap)end
        end
        if g.main and not g.main.areaLabel and (g.main.map or g.main.areaMap) then
            g.main.areaLabel=areaName(g.main.map or g.main.areaMap)
        end
        g.tasks=cards;g.taskRecommendation=best and best.goal or nil;g.mapAreas=MAP_AREAS
        g.taskGroups={{id="main",title="主线步骤",indices={}}, {id="npc",title="NPC 任务",indices={}}}
        local groupIndex={main=1,npc=2}
        for id,title in pairs(data.groups or{})do
            g.taskGroups[#g.taskGroups+1]={id=id,title=title,indices={}};groupIndex[id]=#g.taskGroups
        end
        table.sort(g.taskGroups,function(a,b)
            local ar=a.id=="main"and 1 or a.id=="npc"and 2 or 3
            local br=b.id=="main"and 1 or b.id=="npc"and 2 or 3
            if ar~=br then return ar<br end;return a.title<b.title
        end)
        groupIndex={};for i,d in ipairs(g.taskGroups)do groupIndex[d.id]=i end
        for i,d in ipairs(catalogue)do
            local group=d.group or(d.optional and "npc"or "main")
            local list=g.taskGroups[groupIndex[group]or 1].indices;list[#list+1]=i
        end
        local filterCache,nearestCache,statsCache,nearestAnyCache={},{},{},nil
        g.groupStats=function(group)
            if not group then return {total=0,done=0,loaded=0,loadedUnfinished=0}end
            local cached=statsCache[group.id]
            if cached then return cached end
            local total,done,loaded,loadedUnfinished=0,0,0,0
            for _,idx in ipairs(group.indices or{})do
                local item=catalogue[idx]
                if item then
                    total=total+1
                    if item.completed then done=done+1 end
                    if item.loaded then
                        loaded=loaded+1
                        if not item.completed then loadedUnfinished=loadedUnfinished+1 end
                    end
                end
            end
            local result={total=total,done=done,loaded=loaded,loadedUnfinished=loadedUnfinished}
            statsCache[group.id]=result
            return result
        end
        g.filterTaskIndices=function(group,hideDone,onlyLoaded)
            if not group then return {}end
            local ck=group.id..":"..(hideDone and "1"or "0")..(onlyLoaded and "1"or "0")
            local cached=filterCache[ck]
            if cached then return cached end
            local out={}
            for _,idx in ipairs(group.indices or{})do
                local item=catalogue[idx]
                if item and (not hideDone or not item.completed) and (not onlyLoaded or item.loaded) then
                    out[#out+1]=idx
                end
            end
            filterCache[ck]=out
            return out
        end
        g.nearestUnfinishedIndex=function(group)
            if not group then return nil end
            local cached=nearestCache[group.id]
            if cached~=nil then return cached.idx,cached.dist end
            local bestIdx,bestDist
            for _,idx in ipairs(group.indices or{})do
                local item=catalogue[idx]
                if item and not item.completed and not item.noWorldTarget and item.loaded and item.liveDistance then
                    if not bestDist or item.liveDistance<bestDist then
                        bestIdx,bestDist=idx,item.liveDistance
                    end
                end
            end
            nearestCache[group.id]={idx=bestIdx,dist=bestDist}
            return bestIdx,bestDist
        end
        g.nearestUnfinishedAny=function()
            if nearestAnyCache~=nil then return nearestAnyCache.idx,nearestAnyCache.dist,nearestAnyCache.groupIndex end
            local bestIdx,bestDist,bestGroup,bestGroupId
            for gi,group in ipairs(g.taskGroups)do
                if group.id~="main"and group.id~="memory_tasks"and group.id~="grimoire_codes"then
                    local idx,d=g.nearestUnfinishedIndex(group)
                    local preferSpecific=bestDist and d==bestDist and bestGroupId=="npc"and group.id~="npc"
                    if idx and d and (not bestDist or d<bestDist or preferSpecific) then
                        bestIdx,bestDist,bestGroup,bestGroupId=idx,d,gi,group.id
                    end
                end
            end
            nearestAnyCache={idx=bestIdx,dist=bestDist,groupIndex=bestGroup}
            return bestIdx,bestDist,bestGroup
        end
        if g.main.id=="eight-mementos"and best and best.goal.actionKind=="mirror"then
            g.main=best.goal;g.goals[1]=g.main
        end
        return g
    end
end
