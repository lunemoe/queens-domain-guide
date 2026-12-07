-- Task decisions use plain progress facts and cached records only.
return function(data,match)
    local function copy(d)local r={};for k,v in pairs(d)do r[k]=v end;return r end
    local function goal(d)
        local r=copy(d);r.kind=r.kind or "任务指引";r.patterns=r.patterns or{}
        r.actorPatterns={};r.itemPatterns={};r.actionKind=r.actionKind or "interact"
        for _,p in ipairs(r.patterns)do local list=p:sub(1,1)=="/"and r.itemPatterns or r.actorPatterns;list[#list+1]=p end
        r.hint=r.detail and r.detail.steps[1]or "Ctrl+H 查看具体任务步骤。"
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
        local recordMap,npcs={},{}
        for _,r in ipairs(records or{})do
            if r.worldName and r.instanceName then recordMap[(r.worldName..":"..r.instanceName):lower()]=r end
            if r.category=="npc"or r.role=="spawner"then npcs[#npcs+1]=r end
        end
        local nearest={}
        for _,definition in ipairs(routes)do
            local r=copy(definition)
            local key=r.map and r.instance and(r.map..":"..r.instance)
            local live=key and recordMap[key:lower()]or not r.noWorldTarget and match(r,records)
            local state=key and(f.objectStates or{})[key]
            r.completed=state and state.completed==true or live and live.completed==true or false
            if r.bookItem then
                r.completed=false
                for path,value in pairs(f.puzzles.insertedItems or{})do
                    if value and path:find(r.bookItem,1,true)then r.completed=true;break end
                end
                if f.found(r.bookItem)then
                    r.map=r.bookSlot.map;r.instance=r.bookSlot.instance
                    r.actorPatterns=r.bookSlot.patterns;r.itemPatterns={};r.targetRole="book-receptacle"
                    r.hint="书已找到，回知识塔放入详细攻略注明的编号书槽；已放入的书不再要求背包持有。"
                    key=r.map..":"..r.instance;live=recordMap[key:lower()]
                    if live and live.completed then r.completed=true end
                end
            end
            r.progressText=r.completed and "已确认完成此处互动"or live and "目标已载入；完成状态需核对"or "位置未载入或状态未读取"
            if live and live.available~=false and not live.completed then
                local old=nearest[r.group]
                if not old or live.distance<old.distance then nearest[r.group]={goal=r,distance=live.distance}end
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
            local memory=spec.memory and f.found("/Memento_Content/"..spec.memory)
            card.completed=memory==true
            if d.id=="garden_fountain"then card.completed=f.found("/TridentKeys/TridentKey_Consumed")end
            if d.id=="npc_umbada_energy"then card.completed=f.has("/Upgrades/EnergyCell/EnergyCell.")or(f.energyCapacity or 0)>0 end
            if d.id=="memento_forge"then card.completed=f.found("/Weapons/SpectralSword/")end
            local status=card.completed and "回忆已取得"or finished and "已交付，继续领奖 / 回访"or held>0 and "有物品可交付"or "按步骤推进"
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
            card.progressText=status
            local detail=copy(card.detail);detail.need=detail.need.."\n当前："..status;card.detail=detail
            append(card);cards[#cards+1]=card
            if spec.memory then
                local memoryCard=copy(card);memoryCard.id="memory:"..d.id;memoryCard.group="memory_tasks"
                memoryCard.title="回忆 · "..card.title;append(memoryCard)
            end
            local live=not card.noWorldTarget and match(card,card.actorCategory=="npc"and npcs or records)
            if not card.completed and live then
                local score=(finished and 200 or held>=(spec.batch or math.huge)and 100 or 10)-math.min(live.distance or 9999,9999)/10000
                if not best or score>best.score then best={goal=card,score=score}end
            end
        end
        g.tasks=cards;g.taskRecommendation=best and best.goal or nil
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
        if g.main.id=="eight-mementos"and best and best.goal.actionKind=="mirror"then
            g.main=best.goal;g.goals[1]=g.main
        end
        return g
    end
end
