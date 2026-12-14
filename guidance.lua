-- Original summaries based on the cited walkthroughs; conditions use live game data.
-- Sources and the full route are recorded in 攻略与使用说明.md.
return function(f)
    local function goal(id,title,hint,patterns)
        return {id=id,title=title,hint=hint,patterns=patterns,kind="主线推进"}
    end
    local has=f.has
    local wind=f.flags.WindGemsAcquired or 0
    local beacons=f.beacons or{}
    local function beacon(index,title,hint)
        local g=goal("isle-beacon-"..index,title,hint,{})
        g.beaconIndex=index;g.actionKind="fire"
        return g
    end
    local main
    if not has("/RustedSword/") and (f.flags.RustySwordKnightGaveSword or 0)==0 then
        main=goal("rusty-sword","向营地骑士领取锈剑","先与篝火旁的骑士交谈，再打破木板到第一个水晶存档。",{"RustySwordKnight","Knight_Ujji","Knight_Arjaot"})
    elseif not has("/KnifeBelt/") and not has("/Daggers/Default/DefaultDagger.") then
        main=goal("dagger-belt","去沉船取得投掷匕首","沿营地上坡，穿过右侧岩隙，再右转去海边小岛。匕首能打掉眼球花并启动远处机关。",{"Knifebelt","KnifeBelt"})
    elseif wind<1 then
        if not has("/SwordShrineKey/") then
            main=goal("shrine-key","进入地下墓室，取神殿钥匙","用匕首击中入口菱形机关；下到柱厅取钥匙，顺路拿木棍，再乘升降梯返回。",{"SwordShrineKey","SwordShrine_Key","ShrineKey"})
        else
            main=goal("first-wind","打开神殿并击败守护者","先在营地存档。守护者弱打击，木棍更合适；战后收取圣剑恩杜和第一颗风息宝石。",{"SwordShrineGate","FlyingSwordChargeRelic","FlyingSword_Pickup"})
        end
    elseif not has("/Weapons/Torch/") and not has("/AcidVial/") then
        main=goal("azure-torch","前往知识之塔外取得苍焰火炬","用风冲跨过通往塔区的桥，取火炬。它可点燃石像鬼信标，随后再推进水域。",{"Torch_Weapon","Torch_Pickup","Torch_Item"})
    elseif wind<2 then
        main=goal("second-wind","取得第二颗风息宝石","从营地上坡跨到高处存档点，沿柱子间的岩坡前进；两次风冲才能越过后面的断桥。",{"FlyingSwordChargeRelic","DashGem","WindGem"})
    elseif beacons[1]~=true and not has("/UltraGem/") and not has("/AcidVial/") then
        main=beacon(1,"点亮断阶顶部的第一处信标","从墓地高崖沿风息宝石坡道上行，右转越过蓝灯到断阶。装备苍焰火炬，对准石像鬼嘴部，用副攻击发射火球；点亮后有火焰和钟声。")
    elseif beacons[2]~=true and not has("/UltraGem/") and not has("/AcidVial/") then
        main=beacon(2,"点亮港口长阶的第二处信标","在升降梯北侧绕到港口长满青苔的阶梯，上到高处壁龛。装备苍焰火炬，对准低处石像鬼嘴部，用副攻击发射火球；附近锁门要稍后再开。")
    elseif not has("/UltraGem/") and not has("/AcidVial/") then
        local inserted=(f.puzzles and f.puzzles.slatesInserted)or 0
        local slates=math.min(4,f.count("/AquaDoorKey/AquaDoorKey_")+inserted)
        if wind<3 then
            if slates<4 and not(f.puzzles and f.puzzles.aquaDoorOpen)then
                main=goal("water-slates","前往奥布穆尔神殿，寻找四块石板","双风冲到水域的 Aganmi 营地。四块三角石板分布在外侧废墟。背包加门上已找到 "..slates.." / 4；门上已放入 "..inserted.." 块。",{"/KeyItems/AquaDoorKey/AquaDoorKey_"})
            elseif f.puzzles and f.puzzles.aquaDoorOpen==false then
                main=goal("open-water-door","将四块石板放入神殿大门","已找到四块不同的石板。对准神殿大门互动，把剩余石板插入对应槽位；门上已放入 "..inserted.." / 4。",{"AquaDoor_00"})
            else
                main=goal("third-wind","开神殿大门，寻找第三颗风息宝石","将四块石板放入大门，继续寻找蓝宝石、祖母绿三叉戟钥匙；先完成水域路线。",{"FlyingSwordChargeRelic","TridentKey_00","TridentKey_01","AquaGate_00"})
            end
        else
            if beacons[3]~=true then
                main=beacon(3,"清理水域首领，点亮出口第三信标","取得蓝宝石与祖母绿三叉戟钥匙，击败三名皇家守卫和海王。出 Erma 洞穴左转上石阶，到出口信标，用火炬副攻击击中嘴部。")
            else
                main=goal("water-to-tower","返回知识之塔，解开 III / VII 机关","三处外部信标已点亮。用羽翼祭坛回尼亚希德岛，沿路线进塔；阳台上只点亮编号 III（3）和 VII（7），其他编号会召唤书虫。",{"Gargler_TabletPose8","Gargler_TabletPose9"})
                main.map="300_LIB";main.instances={"Gargler_TabletPose8","Gargler_TabletPose9"}
            end
        end
    elseif not has("/ArchivesKey/") and not has("/AcidVial/") then
        main=goal("archives-key","寻找禁忌档案馆钥匙","从风暴神石附近下方跨到开关，转动楼梯，乘升降梯去找骑士布达恩。",{"Knight_Budaen","Knight_Budaen","ArchivesKey"})
    elseif not has("/AcidVial/") then
        main=goal("necronomicon","挑战死灵之书，取得酸液瓶","在档案馆存档后向上推进。酸液瓶会强化普通匕首，能清除塔内肉瘤并打开通向陵墓的路。",{"Necronomicon_Boss","AcidVial","Lib_BossDoor"})
    elseif not has("/KingSword_Remnant/") then
        main=goal("mausoleum","打开戴姆波陵墓，寻找父亲","用酸匕首清除布达恩附近的肉瘤。陵墓中依次处理绿色符印、取得灵视面具并推进首领路线。",{"RuneVisionCharm_Pickup","KingSword_Remnant","Boner_Shrineboss","Mausoleum"})
    elseif not has("OfficeDoor_Key_Data") then
        main=goal("ancient-ossi","沿通风竖井进入远古世界，寻找奥西","沿主路逐个开启水晶存档，前往奥西的实验室领取橙赭破印器。",{"Scientist","Ossi","OfficeDoor_Key"})
    elseif not has("/ElecGun/") or not has("TowerDoor_Key_Data") then
        main=goal("shock-rifle","寻找电击步枪与钴蓝破印器","从传送小屋进入隐藏实验室。步枪用于电力机关，钴蓝破印器用于塔门。",{"ElecGun","TowerDoor_Key"})
    elseif wind<5 then
        main=goal("fifth-wind","取得第五颗风息宝石","远古世界的远处电力塔需要更多风冲次数；顺路找未收取的风息宝石。",{"FlyingSwordChargeRelic","DashGem","WindGem"})
    else
        main=goal("castle-route","关闭三座电力塔，推进西拉特苏城堡","关闭电力塔后跨桥挑战守卫，进入城堡逐个击败三名首领，再前往女王。此阶段建议结合完整攻略核对机关状态。",{"TowerDoor_00","Josami","Queen_Door"})
    end
    main.source="Steam 完整攻略 / Output Lag 推进路线"
    local details={
        ["rusty-sword"]={need="无需钥匙；先准备基础武器。",steps={"与篝火旁骑士交谈，领取锈剑。","装备锈剑，打破营地出口的木板。","触碰第一个水晶存档；沿右侧岩隙下到海岸。"},done="背包出现锈剑，营地木板打开。",tip="交谈后要在装备菜单装上武器，拿到物品不会自动切到手中。"},
        ["dagger-belt"]={need="已拿到锈剑；沿海岸到沉船。",steps={"从营地上坡穿过右侧岩隙，右转到海边小岛。","抬头寻找挂在高处的匕首腰带，对准模型按互动键。","取得腰带与普通匕首后，用投掷键打掉眼球花并启动远处菱形机关。"},done="背包有匕首腰带和普通匕首。",tip="腰带挂在头顶；路线终点标记对准实际模型。"},
        ["shrine-key"]={need="匕首腰带与普通投掷匕首。",steps={"回到地下墓室入口，对准门上菱形机关投掷匕首。","下楼到柱厅拿恩杜神殿大门钥匙。","右侧房间宝箱里取木棍；乘升降梯回到营地并存档。"},done="背包有恩杜神殿大门钥匙。",tip="远程机关需要投掷命中；贴近按互动键不会启动它。"},
        ["first-wind"]={need="恩杜神殿大门钥匙；推荐装备木棍。",steps={"从营地开启神殿大门，下到首领房间。","守护者弱打击；蓄力木棍攻击后退开。","战胜后拿圣剑恩杜，并收取第一颗风息宝石。"},done="风息宝石数量至少 1，已拿到圣剑恩杜。",tip="击败守护者后仍要收取奖励，主线按实际背包与进度更新。"},
        ["azure-torch"]={need="圣剑恩杜与至少一次风冲。",steps={"向知识之塔外围推进，在高处墓地与蓝灯附近寻找路线。","越过石柱间岩坡和北侧断口，到塔的高木门。","从木门左侧发光石像鬼处取苍焰火炬，在装备菜单装到武器栏。"},done="背包出现苍焰火炬。",tip="火炬有近战和副攻击；点亮信标使用蓝色火球。"},
        ["second-wind"]={need="圣剑恩杜；沿高处岩坡继续找永久升级。",steps={"从第二处存档点向石柱间岩坡上行。","经平岩、长平台和断柱，到第二颗风息宝石处。","收取后确认拥有两次空中风冲；再去点亮信标。"},done="风息宝石数量至少 2。",tip="每颗宝石增加一次空中风冲；落地后再开始下一次跨越。"},
        ["water-slates"]={need="两次风冲；前两处信标已点亮。",steps={"跨过断桥到奥布穆尔神殿的 Aganmi 营地并存档。","石板一：小红鱼圆区后向东，骷髅看守的岩石。","石板二：第一块西侧断柱，沿破墙攀登。","石板三：三叉戟附近主平台下方的西角。","石板四：水域中央大型破平台或石柱，需风冲跨越。","把四块不同的三角石板放到神殿门对应槽位。"},done="神殿大门打开；放入槽位的石板可能已离开背包。",tip="水中小红鱼危险；从平台规划落点。已放入的石板按门上槽位计算，不能只看背包。"},
        ["third-wind"]={need="四块三角石板已找到或已插入大门。",steps={"将缺少的石板补入大门，进入神殿。","收取第三颗风息宝石。","继续找蓝宝石与祖母绿三叉戟钥匙，用它们开门和升降梯。"},done="风息宝石数量至少 3。",tip="三叉戟钥匙能回收；离开机关前检查台阶下的返还位置。"},
        ["water-to-tower"]={need="三处外部信标完成；已走通水域路线。",steps={"在羽翼祭坛选择尼亚希德岛港口，打开落地旁的捷径拉杆。","进入知识之塔；前厅上方两张张开的石像鬼嘴可用火球开启秘密。","阳台编号机关只点亮 III 与 VII。","继续取得风暴神石，寻找可旋转楼梯和骑士布达恩。"},done="编号门打开，背包出现风暴神石。",tip="其他编号会召唤书虫；完成某个谜题不代表其他同类石像鬼也已点亮。"},
        ["archives-key"]={need="已取得风暴神石，塔内楼梯机关可达。",steps={"从风暴神石附近下方向开关跨越，转动大楼梯。","沿升降梯上行，寻找靠近肉墙和书槽房间的骑士布达恩。","与布达恩交谈拿禁忌档案馆钥匙，回风暴神石附近金门。"},done="背包有档案馆钥匙，或档案馆金门已打开。",tip="塔内六书顺序：I Rubedo、II History of Dragons、III Dams and Weirs、IV Upim's Fairy Tales、V The Old Ones Beyond、VI Koko's Sapphic Adventure。"},
        ["necronomicon"]={need="禁忌档案馆金门已打开；先在水晶处存档。",steps={"乘档案馆升降梯向上，经书架与肉坡到首领区域。","击败死灵之书，收取酸液瓶。","用强化后的普通匕首打破布达恩附近肉瘤，打开陵墓出口。"},done="背包有酸液瓶，肉瘤通道打开。",tip="使用普通匕首的酸液强化；其他投掷物不一定能清理肉瘤。"},
        ["mausoleum"]={need="酸液瓶与强化普通匕首。",steps={"清除塔外肉瘤，跨桥进入戴姆波陵墓。","沿移动石柱与墓室找普韦玛透镜和灵视面具。","装备灵视面具寻找并清除六个绿色符印。","打开首领门，击败 Poenir / Duenir，继续寻找父亲与残剑。"},done="背包有父亲的残剑，后续通风竖井路线开启。",tip="绿色符印需要灵视；盲目追直线可能被上下层与锁门挡住。"},
        ["ancient-ossi"]={need="陵墓主线完成，通风竖井可进入。",steps={"经 Gius 后方通风竖井进入远古世界。","逐个开启水晶存档，沿主路到奥西实验室。","与奥西交谈领取橙赭破印器，用对应封印门推进。"},done="背包有橙赭破印器。",tip="按照颜色与门上封印配对；橙赭和钴蓝破印器用途不同。"},
        ["shock-rifle"]={need="远古世界主线与橙赭破印器。",steps={"探索传送小屋和隐藏实验室。","收取电击步枪与钴蓝破印器。","用步枪命中电力机关，用钴蓝破印器开塔门。"},done="背包同时有电击步枪与钴蓝破印器。",tip="电力机关要用电属性命中；普通匕首或火球不等效。"},
        ["fifth-wind"]={need="远古世界可探索；当前风冲次数尚不足。",steps={"优先寻找未收取的风息宝石。","每次跨越前落地刷新空中风冲次数。","取得第五颗后再跨远处电力塔的长距离断口。"},done="风息宝石数量至少 5。",tip="路线线条表示方向；它不能代替对跳跃落点和剩余风冲次数的判断。"},
        ["castle-route"]={need="电击步枪、对应破印器及足够风冲。",steps={"逐座关闭三处电力塔，确认桥梁路线已开启。","跨桥挑战守卫，进入西拉特苏城堡。","沿存档点推进三名首领，再前往女王。"},done="三座塔已关闭，城堡主线可继续。",tip="后期多个结局与可选钥匙另有条件；详细清单请对照文档中完整攻略。"},
    }
    if main.actionKind=="fire"then
        main.detail={need="背包有苍焰火炬，且已切换到手持火炬。",steps={main.hint,"站在有视线的位置，对准绿色嘴部标记。","按火炬副攻击发射蓝色火球；有遮挡时调整站位。","火焰出现并响钟后，面板会更新已点亮数量和下一目标。"},done="该石像鬼的点亮状态变为已点亮。",tip="这是攻击触发机关。近战挥舞、普通匕首和按互动键都不是火球副攻击。"}
    else main.detail=details[main.id]end
    if main.id=="open-water-door"then
        main.detail={need="四块不同的三角石板都已找到。",steps={"把准星对准神殿大门，按互动键。","选择尚未插入槽位的石板，逐块补入。","四槽填满后确认大门打开，再进入神殿寻找第三颗风息宝石。"},done="大门四槽填满，门已打开。",tip="插入后的石板可能从背包消失；面板同时读取门上槽位。"}
    end
    local side
    if wind<1 and not has("/KnifeBelt/") and not has("/Daggers/Default/DefaultDagger.") then
        side={id="starter-supplies",title="补充药草与古币，再沿海岸探索",hint="先准备补给；地下墓室的木棍要在取得投掷匕首、打开入口机关后再去拿。",patterns={"Herb","Coin"},kind="能力提升"}
    elseif wind<1 and not has("/WoodClub/") then
        side={id="wooden-club",title="取得木棍，为神殿首领做准备",hint="地下墓室右侧房间的宝箱有木棍；打击伤害适合对付骷髅和神殿守护者。",patterns={"WoodClub_Pickup","WoodClub"},kind="能力提升"}
    else
        side={id="permanent-upgrade",title="寻找附近的永久升级",hint="优先收取尚未获得的食物升级、能量电池或风息宝石；等级之外，能力升级也能打开新路线。",patterns={"Upgrade_Pickup","UpgradePickup","EnergyCell","FlyingSwordChargeRelic"},kind="能力提升"}
    end
    local collect={id="nearby-loot",title="收取最近的未获得物品",hint="暂时不想推进主线时，可以清理附近宝箱、药草和古币；拾取后会自动更新。",category="loot",kind="附近收集"}
    side.scope="nearby"
    local milestone=wind<1 and "尚未取得飞行能力" or ("风息宝石 "..wind.." 颗")
    if has("/Weapons/Torch/")then
        local lit,known=0,0;for i=1,3 do if beacons[i]~=nil then known=known+1;if beacons[i]then lit=lit+1 end end end
        milestone=milestone.." · 信标 "..lit.." / 3"..(known<3 and "（部分待核对）"or "")
    end
    return {main=main,goals={main,side,collect},summary=milestone,source=main.source}
end
