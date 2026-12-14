-- Stage descriptions are original Chinese summaries of the cited Steam guide.
-- Runtime selection uses inventory, actual switch states and saved kill counts.
local source="https://steamcommunity.com/sharedfiles/filedetails?id=3834454334"
local stages,byId={},{}
local function add(chapter,id,title,need,steps,done,patterns,action,tip,extra)
    local d={id=id,chapter=chapter,title=title,kind="主线推进",patterns=patterns or{},
        actionKind=action or "interact",source=source,hint=steps[1],
        detail={need=need,steps=steps,done=done,tip=tip or "完成操作后，按 Alt+1 重新核对当前主线。"}}
    for k,v in pairs(extra or{})do d[k]=v end
    d.itemPatterns={};d.actorPatterns={}
    for _,p in ipairs(d.patterns)do
        local target=p:sub(1,1)=="/"and d.itemPatterns or d.actorPatterns
        target[#target+1]=p
    end
    if d.actionKind=="fight"and id~="first-wind"then d.targetRole="spawner"end
    if d.actionKind=="dialogue"then d.actorCategory="npc"end
    if id=="archives-key"then d.excludePatterns={"ghost"}end
    if id=="puwema-sigils"then
        d.targetRole="rune";d.runeGroup="puwema";d.map="450_MAUS_darkmaze"
        d.actorPatterns={"Puwema_Rune_BP"};d.itemPatterns={}
    end
    if id=="eight-seals"then
        d.targetRole="rune";d.runeGroup="sipeha-seal"
        d.actorPatterns={"PTSeal_SipehaRune_BP"};d.itemPatterns={}
    end
    stages[#stages+1]=d;byId[id]=d
end
add(1,"rusty-sword","营地：领取锈剑并打开出口","从海滩进入骑士营地。",
    {"与篝火旁骑士交谈领取锈剑，在装备菜单装备。","打破营地出口木板，触碰第一处水晶存档。"},"已取得基础武器并打开木板。",{"RustySwordKnight","锈剑"},"dialogue")
add(1,"dagger-belt","沉船：取得匕首腰带","营地出口已打开。",
    {"上坡穿过右侧岩隙，右转到海岸沉船。","抬头寻找悬挂的腰带，对准模型按互动键。","取得后用普通匕首投掷键（默认 Q）打掉眼球花、命中远处菱形机关。"},"已取得匕首腰带与普通匕首。",{"Knifebelt","KnifeBelt"},"interact","腰带在头顶，圆圈标记定位到实际模型。")
add(1,"shrine-key","地下墓室：取钥匙和木棍","匕首腰带与普通匕首。",
    {"用普通匕首命中入口菱形机关，打开墓室入口。","下楼到柱厅取恩杜神殿大门钥匙。","右侧房间宝箱取木棍；乘升降梯回营地存档。"},"已取得恩杜神殿钥匙。",{"/KeyItems/SwordShrineKey/"})
add(1,"first-wind","恩杜神殿：击败守护者","神殿钥匙；推荐木棍。",
    {"开神殿大门，进入守护者房间。","守护者弱打击，用蓄力木棍攻击后退开。","战后收取圣剑恩杜和第一颗风息宝石。"},"风息宝石至少 1 颗。",{"Boner_Shrineboss","SwordShrineGate"},"fight")
add(1,"shrine-rewards","守护者战后：收取圣剑与风息宝石","守护者已击败。",
    {"回守护者房间，收取圣剑恩杜及风息宝石。","确认风冲能力已解锁，再离开神殿。"},"风息宝石至少 1 颗。",{"/Weapons/FlyingSword/FlyingSword.","FlyingSword_Pickup"})
add(1,"second-wind","墓地高崖：取得第二颗风息宝石","至少一次风冲。",
    {"从高处存档沿石柱间岩坡上行，经平岩、长平台和断柱。","收取第二颗风息宝石，落地刷新风冲次数。"},"风息宝石至少 2 颗。",{"gem_02"})
add(1,"azure-torch","塔外木门：取得苍焰火炬","先走通墓地高崖；推荐两次风冲。",
    {"从墓地高崖向北跨到塔的大木门。","从木门左侧发光石像鬼处取苍焰火炬。","在 F1 菜单使用“切换到已持有的苍焰火炬”，准备副攻击火球。"},"背包有苍焰火炬。",{"/Weapons/Torch/"})
add(1,"isle-beacon-1","断阶顶部：点亮第一处信标","两次风冲与手持苍焰火炬。",
    {"从墓地高崖沿风息宝石坡道上行，右转越过蓝灯和断阶。","对准石像鬼嘴部，用火炬副攻击（默认鼠标右键）发射火球。","出现蓝焰并响钟后，往水域断桥推进。"},"第一处信标已点亮。",{},"fire","点火是攻击触发；按 E 或投普通匕首不能代替火球。",{beaconIndex=1})
add(2,"water-slates","奥布穆尔外围：寻找四块三角石板","两次风冲，先在 Aganmi 营地存档。",
    {"从断桥双风冲进入水域，到 Aganmi 营地存档。","石板一：小红鱼圆区后向东，骷髅看守的岩石。","石板二：第一块西侧断柱，沿破墙攀登。","石板三：三叉戟附近主平台下方的西角。","石板四：水域中央大型破平台或石柱，需风冲跨越。"},"背包与门上共找到四块不同的三角石板。",{"/KeyItems/AquaDoorKey/AquaDoorKey_"},"interact","黑暗三角石板属于另一处谜题，不用于这扇门。")
add(2,"open-water-door","四槽大门：插入石板","四块不同的三角石板已找到。",
    {"对准神殿大门按互动键，把剩余石板补入对应槽位。","四槽填满后进入神殿，前往洞穴入口存档。"},"门上四槽填满。",{"AquaDoor_00"},"interact","插入后的石板可能离开背包；按门上槽位核对。")
add(2,"water-sapphire","神殿内部：取得蓝宝石三叉戟钥匙","四槽神殿门已打开。",
    {"清理第一批水域敌人，在瀑布右侧下落。","沿瀑布浅水绕行，取蓝宝石三叉戟钥匙。","放入圆形栅门左侧钥匙台，进入圣池存档。"},"蓝宝石三叉戟钥匙已找到。",{"/TridentKeys/TridentKey_00"})
add(2,"water-emerald","圣池：取得祖母绿三叉戟钥匙","已开蓝宝石钥匙门。",
    {"从圣池水晶边缘向左下圆形开口双风冲。","清理入口藤壶、蜈蚣与水域敌人，再上右侧石阶。","跃到平台取祖母绿三叉戟钥匙，继续左行到石亭。"},"祖母绿三叉戟钥匙已找到。",{"/TridentKeys/TridentKey_01"})
add(2,"third-wind","石亭：取得第三颗风息宝石","走通圣池与祖母绿钥匙路线。",
    {"从祖母绿钥匙处继续上行并向左，风冲到石亭。","收取第三颗风息宝石，开启上坡左侧捷径开关。"},"风息宝石至少 3 颗。",{"gem_03"})
add(2,"recover-trident-keys","圣池与升降梯：回收钥匙","已找到蓝宝石、祖母绿两把钥匙。",
    {"经捷径回第一扇圆门，从钥匙台回收蓝宝石钥匙。","圣池对面的升降梯用另一把钥匙启动；乘上去后也要回收。","路线优先指向插有缺失钥匙的底座；对准底座按互动键取回。","准备两把可用钥匙，再进暗色通道和囚廊。"},"背包持有蓝宝石与祖母绿钥匙。",{"AQR_KeyRecepticle"},"interact","空底座不会被选为回收目标。回收时门或升降梯可能复位，先站到需要前往的一侧。",{targetRole="key-receptacle",keyPatterns={"/TridentKeys/TridentKey_00","/TridentKeys/TridentKey_01"}})
add(2,"water-three-key-vault","三钥匙支线门：任选第三把可用钥匙","已取得蓝宝石、祖母绿钥匙；这扇门不是主线前置。",
    {"这组三个底座是可选奖励门，不需要现在打开，主线可继续沿囚廊挑战三名王室卫士和海王。","已有蓝宝石、祖母绿时，第三把可用红宝石或紫水晶；不强制练三叉戟。","紫水晶在乌姆巴达商店上架后花 15 古币购买；未上架时先完成相应商店扩店条件。","红宝石来自普通三叉戟武器 Lv.5；三叉戟会断裂并从装备栏消失，转化为钥匙。武器经验需要实际命中敌人。","三把钥匙插齐后进入宝箱房取雕纹战戟；离开前回收钥匙，后续仍要使用。"},"可选三槽门已开、奖励已取得、钥匙已回收。",{"AquaGate_00_BP"},"interact","红宝石不是唯一解。不要为这扇支线门停住主线；五钥匙庭院谜题才要最终收齐全部型号。",{optional=true,map="210_AQ_underground",instance="AquaGate_00_BP10"})
add(2,"royal-yepo","皇家守卫：Yepo","已走通囚廊，三次风冲。",
    {"从地下大洞穴左侧下到浅水，先清理骷髅。","对付第一名皇家守卫 Yepo，绕开挥击后蓄力反击。"},"第一名皇家守卫已击败。",{"Cocker_Boss_00","RoyalCocker","Yepo"},"fight")
add(2,"royal-erda","皇家守卫：Erda","从 Yepo 房间继续穿过低拱。",
    {"清理瀑布浅池红鱼，沿左侧水域找到 Erda。","Erda 弱穿刺；保持开阔站位，挥击结束后反击。","战后西侧两道瀑布间壁龛宝箱有溅射锤。"},"第二名皇家守卫已击败。",{"fishmaner_boss_00","厄达","Erda"},"fight")
add(2,"royal-wami","皇家守卫：Wami","瀑布路线已走通。",
    {"走瀑布左侧火炬照明的上坡通道，逐只引出红土堆蜈蚣。","到尽头平台击败 Wami，使用穿刺并留出风冲空间。"},"第三名皇家守卫已击败。",{"Ribber_Boss_00","RoyalRibber","Wami"},"fight")
add(2,"dagoom-door","海王大门：核对三名守卫","三名皇家守卫已击败。",
    {"回囚廊水晶存档，再从 Wami 岔路右转到圆门。","靠近圆门等待三尊雕像碎裂；仍受阻时对准门互动核对条件。"},"海王大门打开。",{"AquaBossDoor_BP"})
add(2,"dagoom","海王 Dagoom","三名守卫路线与海王大门完成。",
    {"沿淹水通道进入圆形首领场地。","留出风冲空间，躲紫色水面和绿光；潜水后先清理召唤鱼群。","战后从场地另一端的大升降梯离开，在升降梯房存档。"},"海王已击败。",{"Whaleking_Boss","WhaleKing_Spawner"},"fight")
add(2,"isle-beacon-3","Erma 洞穴出口：点亮第三信标","海王已击败，升降梯可用。",
    {"乘大升降梯到上层，沿洞穴到 Erma 的房间。","离开洞穴左转上石阶，找到出口石像鬼信标。","用火炬副攻击击中嘴部，确认蓝焰和钟声。"},"水域出口信标已点亮。",{},"fire",nil,{beaconIndex=3})
add(2,"isle-beacon-2","港口青苔长阶：点亮剩余信标","完成水域后可用羽翼祭坛返回港口。",
    {"从水域羽翼祭坛选择尼亚希德岛港口，拉落地旁右侧火盆的捷径杆。","绕中央建筑登青苔长阶，在上方壁龛寻找低处石像鬼。","用火炬副攻击命中嘴部；三处外部信标共同打开塔门。"},"港口信标已点亮，三处外部信标完成。",{},"fire","若高处升降梯北侧绕行受锁门阻挡，先走水域再经祭坛返回。",{beaconIndex=2})
add(3,"tower-executioner","知识之塔前厅：骷髅刽子手","三处外部信标已点亮。",
    {"进入塔前厅，对付双斧骷髅刽子手，使用打击武器。","绕地毯躲投斧，风冲避开旋转，跃击结束后反击。","战后在前厅水晶存档；高处两张石像鬼嘴可用火球开秘密。"},"刽子手已击败并走通前厅。",{"Boner_ExecutionerMiniboss","ExecutionerMiniboss"},"fight")
add(3,"tower-gargoyles","塔内阳台：只点亮 III 与 VII","已走通前厅、书库和陷阱地板路线。",
    {"从前厅楼梯上行；陷阱地板可下去拿匕首并开升降梯捷径。","到编号阳台，手持苍焰火炬，只点亮 III（3）与 VII（7）。","开门后继续到楼梯间和羽翼祭坛。"},"编号门打开。",{"Gargler_TabletPose8","Gargler_TabletPose9","Gargoyle_Switch"},"fire","其它编号会召唤书虫；编号谜题与塔外三个信标分别核对。")
add(3,"tower-storm","楼梯间与羽翼祭坛：取得风暴神石","III / VII 机关路线已走通。",
    {"转动楼梯，经楼梯间水晶和升降梯到羽翼祭坛。","与知识守护者 Wourha 交谈，沿回来的走廊继续到远处楼梯。","击败拦路曼提柯，取风暴神石；圣剑满能量后可用必杀。"},"背包有风暴神石。",{"/Upgrades/UltraGem/"})
add(3,"archives-key","旋转上层楼梯：找布达恩","已取得风暴神石。",
    {"从风暴神石附近锁门处向下跨到开关平台，转动上层大楼梯。","乘升降梯上行，在肉墙和书槽房外寻找骑士布达恩。","交谈取得禁忌档案馆钥匙，返回风暴神石附近金门。"},"钥匙已取得或档案馆门已解锁。",{"布达恩","Budaen","/ArchivesKey/"},"dialogue")
add(3,"necronomicon","禁忌档案馆：挑战死灵之书","档案馆钥匙；进金门后先存档。",
    {"乘档案馆升降梯向上，经书架与肉坡进入首领区域。","击败死灵之书。战斗结束后继续与它对话领取酸液瓶。"},"死灵之书已击败。",{"Necronomicon_Boss_Spawner","Necronomicon_BP"},"fight")
add(3,"archives-door","风暴神石附近：打开档案馆金门","禁忌档案馆钥匙已取得。",
    {"回风暴神石附近的金色门，对准门互动并使用档案馆钥匙。","金门解锁后在档案馆水晶存档，再乘升降梯向上。"},"档案馆金门已解锁。",{"Lib_BossDoor_BP"})
add(3,"necro-acid-reward","死灵之书战后：再次对话领酸液瓶","死灵之书已击败。",
    {"回首领位置，再次与战后的死灵之书对话。","取得酸液瓶，确认普通匕首已强化。","用酸匕首打破布达恩附近肉瘤，走新出口进入陵墓。"},"背包有酸液瓶。",{"Necronomicon_DummyNPC","/AcidVial/","死灵之书"},"dialogue","酸液瓶不是只击败首领就自动完成，战后还要对话。")
add(3,"tower-books","支线：六本古籍与书架顺序","可探索塔、旧区域与 Wourha 研究奖励。",
    {"按书架顺序摆放：I《伟业的第四阶段：红化》、II《龙之历史》、III《堤坝与堰》。","继续：IV《乌皮姆童话集》、V《外来凡物》、VI《空空的百合冒险》。","借书开门后可回收；缺书时追踪尚未找到的古籍。"},"六本古籍找齐并摆放正确。",{"/BookKeys/Alchemy/","/BookKeys/Dragons/","/BookKeys/DamsAndWeirs/","/BookKeys/FairyTales/","/BookKeys/Eldritch/","/BookKeys/QueerRomance/"},"interact",nil,{optional=true})
add(4,"mausoleum-wind-4","陵墓红水大厅：取得第四颗风息宝石","酸匕首已打开布达恩出口；三次风冲。",
    {"跨桥拉陵墓门旁杆，在摇摇欲坠的楼梯间存档。","经东侧石门、红水大厅与青灯墓室启动成对石柱。","乘移动石柱穿过大厅，拉蓝焰落地处杆，再到橙色火盆和白晶旁取风息宝石。"},"风息宝石至少 4 颗。",{"FlyingSwordChargeRelic"},"interact",nil,{worldPatterns={"/Maps/420_MAUS_mid."}})
add(4,"mausoleum-mask","下层陵墓：取得灵视面具","四次风冲；已到 Peha 附近与下层墓室。",
    {"从 Peha 房间走暗出口，经过 Imba、蓝灯庭院和两侧洞穴拉杆。","上行进入面具路线，找到并收取灵视面具。","面具用于显示隐藏符印；收取后要在装备菜单装备。"},"背包有灵视面具。",{"RuneVisionCharm_Pickup","/RuneVisionAccessory/RuneVisionCharm."})
add(4,"puwema-lens","Peha 与厨师路线：取得普维玛镜片","灵视面具与下层陵墓路线。",
    {"完成 Peha 附近对话与厨师 Gagi 路线，取得普维玛的镜片。","装备灵视面具并携带镜片，寻找淡绿色符印粒子。"},"背包有普维玛的镜片。",{"/RuneVisionAccessory/RuneVisionUnlock1.","Peha","普维玛"},"dialogue")
add(4,"puwema-sigils","陵墓：驱散六个绿色符印","装备灵视面具，携带普维玛镜片；第三处推荐拳套上勾拳。",
    {"一：炉厅的弯曲右墙，圆形雕刻上方。","二：普维玛休息室南侧烛光棺房，立起的刻纹石板。","三：同一南侧路线的高处方柱旁石碑，先上勾拳再风冲上平台。","四：下层庭院树旁大阶梯上，烛台下的石棺。","五：跨过 Ujji 的尖顶石桥，蓝灯平台右侧蛛网石板边缘。","六：宽阔魔像大厅右转攀碎岩坡，到上层石沿。","靠近每个绿色标记，对准后按互动键驱散，再回六灯棺厅。"},"六个绿色符印都已驱散。",{"RuneButton_C"},"vision","普通攻击不用于驱散；先确认面具已装备、镜片已取得。")
add(4,"mausoleum-demons","六灯棺厅：Poenir 与 Duenir","六个绿色符印完成。",
    {"在六灯棺厅补给，从远处雕像右侧开口进入红色场地。","应对 Poenir 与 Duenir 两名恶魔，等冲刺结束后蓄力反击并侧移。","战后继续到斜面建筑旁的父亲位置。"},"两名恶魔已击败。",{"Hellbat_Spawner","Hellbull","HellBull","Poenir","Duenir"},"fight")
add(4,"gius-remains","父亲处：交谈并保留乌诺克残骸","陵墓恶魔双首领已击败。",
    {"与斜面建筑旁的国王 Gius Abraon 交谈。","拾取他身旁乌诺克的残骸并保留，后续用于锻造真圣剑。","从旁边金属通道与通风竖井进入远古世界。"},"背包有乌诺克的残骸。",{"/KeyItems/KingSword_Remnant/","KingGius","GiusAbraon"},"dialogue")
add(5,"ancient-entry","通风竖井：波动炮与能量电池","从父亲旁通道进入远古世界。",
    {"沿通风竖井到第一间金属房，开宝箱取波动炮与能量电池。","取得能量电池后使用或装备对应升级，确认已解锁能量槽。","沿南侧瀑布拉红柄，跃到放下的栅格，再进入蓝光风道。","清理机械敌人，在远眺点水晶存档。"},"波动炮已取得，能量电池已找到或能量槽已解锁。",{"/Weapons/Shotgun/","/Upgrades/EnergyCell/EnergyCell."})
add(5,"ancient-ossi","奥西实验室：领取橙赭破印器","远眺点与沿海岛链路线。",
    {"沿岛链到圆形中继房，拉入口杆，在双骷髅控制台选右通道。","到亮顶圆屋实验室存档，与奥西交谈领橙赭破印器。","后续数据模块可交给奥西换升级。"},"背包有橙赭破印器。",{"Ossi","奥西","OfficeDoor_Key_Data"},"dialogue")
add(5,"shock-rifle","地堡：取得电击步枪","橙赭破印器；走通奥西实验室外洞穴与破栈道。",
    {"从实验室东北祭坛、三箱门厅左洞上坡，经破栈道进圆顶。","用橙赭破印器启动升降梯，到黄灯金属走廊与机械房。","经过蓝拱和水边红柄升降梯；锈红宝箱中取电击步枪与小能量电池。"},"背包有电击步枪。",{"/Weapons/ElecGun/","ElecGun"})
add(5,"five-lamp-lock","钻机工坊入口：五灯电力锁","手持电击步枪。",
    {"对五灯面板分别普通射击左下、右上、最右。","开门清理机械翼，再到钻机工坊拉蓝灯下红柄升降梯。"},"五灯门打开并进入工坊。",{"OW_ElecNode","ElecNodeNetwork"},"shock","使用普通电击射击；充能射击可能改变不止一个灯。")
add(5,"cobalt-breaker","工坊高栅格：取得钴蓝破印器","电击步枪已开五灯门。",
    {"乘第一段栅格升降梯，沿墙侧平台到上层蓝灯拉杆。","拉杆启动第二段升降梯，上去后向东风冲到骷髅高栅格。","取钴蓝破印器，之后可开三座电力塔金门。"},"背包有钴蓝破印器。",{"TowerDoor_Key_Data"})
add(5,"tower-19","第一座电力塔：19 灯谜题","电击步枪与钴蓝破印器。",
    {"从奥西对面橙封拱门乘梯，经鱼池和窄桥到第一座蓝塔。","用钴蓝破印器开金门，攀管道到电力终端，先重置谜题。","面朝北侧第 16 灯，用普通电击依次射击：18、15、14、12、11、10、9、7、4、1。","确认塔熄灭；终端还可补能量，或付 15 古币代为关闭。"},"19 灯塔已关闭。",{"ElecPuzzleTerminal"},"shock","重置后再按序普通射击；不要用充能范围攻击。",{nodeCount=19})
add(5,"fifth-wind","双幽灵曼提柯洞穴：第五颗风息宝石","橙赭破印器与工坊路线。",
    {"从奥西中继双骷髅左通道到巨管升降梯，用橙赭破印器开两道门。","清理洞中两只幽灵曼提柯，沿弯阶取第五颗风息宝石。","可用五次风冲越到波动枪塔低层破口和数据模块阳台。"},"风息宝石至少 5 颗。",{"FlyingSwordChargeRelic"},"interact",nil,{worldPatterns={"/Maps/500_AUT."}})
add(5,"tower-13","崖沿第二座塔：13 灯谜题","五次风冲、钴蓝破印器、电击步枪。",
    {"从波动枪落地处沿左墙绕圆形残骸，跨树叶平台和管道。","开金门，攀箱和管道到栅格，拉圆梯柄上楼。","先重置，普通电击射击：12、9、2、11、7。确认塔熄灭。"},"13 灯塔已关闭。",{"ElecPuzzleTerminal"},"shock",nil,{nodeCount=13})
add(5,"ancient-besom","废料场：远古扫帚切割机","钴蓝破印器；废料场水晶存档。",
    {"从废料场穿过横向圆筒，沿红色岩脊和蓝色支架到金门。","进圆厅挑战远古扫帚切割机，使用斩击，避开横扫并利用机器掩体。","战后互动停机取机械鸭，绕柱乘壁梯进入第三座塔控制室。"},"远古扫帚切割机首领已击败。",{"BesomCutter_Boss","Besom_Cutter_Boss","BesomCutterMiniboss","远古扫帚切割机"},"fight")
add(5,"tower-10","首领控制室：10 灯谜题","第三塔首领路线已走通，手持电击步枪。",
    {"绕首领场地立柱乘壁梯上行，拉圆舱门内柄。","终端重置，面朝北侧第 1 灯，用普通电击射击：1、6、4、9。","确认三座塔都熄灭，再去城堡桥。"},"10 灯塔已关闭，三塔路线完成。",{"ElecPuzzleTerminal"},"shock",nil,{nodeCount=10})
add(5,"saijha","城堡桥：领主 Saijha","三座电力塔已关闭。",
    {"从远古祭坛沿金属墙、红叶平台下行到城堡桥。","桥下洞穴可取吉格基钥匙下部；随后走玻璃顶长厅到 Saijha。","侧移躲红色能量横扫，蓄力反击。战后跨桥到城堡前厅存档。"},"Saijha 已击败，城堡前厅可进入。",{"Saijha","赛吉哈","JosamiLord"},"fight")
add(6,"castle-cups","城堡机械房：圣杯破印器","从城堡前厅左翼推进。",
    {"前厅左侧地面通道右岔激活祭坛，再走另一出口的红光长廊。","圆拱前左转，经机械房红管与箱后绿杆启动定时升降梯。","乘梯上行，到角落宝箱取圣杯破印器。"},"背包有圣杯破印器。",{"Castle_Key_Cup"})
add(6,"castle-wands","上层公寓：权杖破印器","圣杯破印器。",
    {"用圣杯开图书馆南门，沿绿地毯进入上层公寓。","回祭坛路线，在休眠机器对面用圣杯开门，清理两台钻机取权杖破印器。","用权杖开绿地毯右端门进入餐厅。"},"背包有权杖破印器。",{"Castle_Key_Wand"})
add(6,"castle-lords","粉色帷幔卧室：Obetda 与 Ubhaer","圣杯与权杖破印器。",
    {"从餐厅回走，经过螺旋穿刺者，在走廊尽头用圣杯开门。","粉色帷幔床旁挑战城堡双领主；务必等两人完全下床进入场地后再攻击。","Obetda 弱斩击、抗打击；Ubhaer 弱打击、抗穿刺。"},"城堡双领主已击败。",{"Lordly_Spiker","Fated_Wheeler","Obetda","Ubhaer"},"fight","【防卡死提醒】先在水晶存档，等双领主下床再攻，切勿在床上抢攻导致穿模卡死。")
add(6,"castle-swords","餐厅吧台：宝剑破印器","城堡双领主已击败。",
    {"回餐厅吧台，开后方宝箱取宝剑破印器。","乘吧台左侧栅格升降梯，用宝剑门推进到控制台和吊机路线。"},"背包有宝剑破印器。",{"Castle_Key_Sword"})
add(6,"castle-pentacles","吊机控制台：星币破印器","宝剑破印器。",
    {"从上层哨兵平台用宝剑开门，控制台取穿刺光束炮。","穿过青色圆筒与骷髅指向的秘密墙，在角落宝箱取星币破印器。","在升降梯房水晶存档，回前厅走下层星币门。"},"背包有星币破印器。",{"Castle_Key_Pentacle"})
add(6,"castle-dekanima","失修大厅：德卡尼玛仪式双敌","星币破印器，下层前厅与废料路线。",
    {"从前厅红阶下右側星币门下降，经废料堆攀红管，西门到失修大厅存档。","沿高管道、圆环平台与黑根通道到红光战斗门。","仪式血牛弱打击，仪式潜猎者弱穿刺；绕开爆发把它们分开。","战后从南侧实验室和餐厅阳台回前厅。"},"德卡尼玛仪式双敌已击败。",{"BloodPool_EnemySpawner","SnailBull_Miniboss","Stalker_Miniboss"},"fight")
add(6,"castle-automatons","权杖房南门：高规格自动机双敌","宝剑破印器；城堡双领主与仪式路线完成。",
    {"回大红管附近，用宝剑开东北门取小能量电池。","再到权杖房，用宝剑开控制台南侧菱形门，左转进入双自动机场地。","钻机 X 弱穿刺、抗斩击；扫帚切割机 Pro 弱斩击、抗穿刺。"},"高规格自动机双敌已击败。",{"LargeRobot_Miniboss","DrillRobot_Miniboss"},"fight")
add(6,"queen-first","首次女王战：梦境与海滩返回","城堡三组首领全部完成。",
    {"回城堡前厅存档，走西侧大楼梯中拱到红厅绿色台座。","装备常用武器，与女王对话选择拒绝，进行首次战斗。","剧情结束选择 Continue；会带着装备回海滩，继续追寻真正圣剑。"},"已看到首次女王结局并回到海滩。",{"Queen_Spawner_BP","Queen_Throne_BP","Queen_BP"},"fight","首次战后回海滩是后续主线，不代表全部流程结束。")
add(7,"wodaso-lens","陵墓屋顶外：沃达索镜片","首次女王战后；四次以上风冲。",
    {"回陵墓屋顶，从海边高处越过石柱到屋顶外圆屋路线。","完成沃达索神像路线，取得沃达索镜片。","装备灵视面具，再沿线索进入罪之记录。"},"背包有沃达索镜片。",{"/RuneVisionAccessory/RuneVisionUnlock2."},"vision")
add(7,"record-orbs","罪之记录迷宫：北、西、南三颗宝珠","沃达索镜片与灵视面具；五次风冲可进入罪之记录。",
    {"从树水晶返交汇，走进东书库，沿书架进入朝东砖拱；按固定方向穿拱寻找北、西、南三球。","三颗都是同一个 Ros_Orb_Item 的三个世界实体；北球、西球、南球分别拾取。","把三颗宝珠分别放入树旁三只碗，一碗一颗；确认树旁门打开再进升降梯书库。","宝珠可能离开背包；用三个世界实体拾取状态加三碗插入情况核对，不能按不同物品型号去重。"},"三个宝珠实体已取得并分别放入三碗，树旁门实际打开。",{"/KeyItems/Ros_Orb/"},"vision","三球同名；不能只按 distinct 物品型号统计，否则三颗会被算成一颗。")
add(7,"record-herald","绿色核心：奥布乔使者","罪之记录三珠与升降梯路线。",
    {"到绿色核心展开根系的场地挑战奥布乔使者。","战后返回记录里的橙色火盆门，沿根系进入苍翠空洞。"},"奥布乔使者已击败并打开后续路线。",{"Herald","Okbujo","奥布乔"},"fight")
add(7,"herald-reward","使者战后：对话领取回忆镜","奥布乔使者已击败。",
    {"靠近倒地使者的核心，与其交谈。","完整对话后领取回忆镜；战斗结束不等于奖励已领取。","回顶峰前室存档，乘梯下到三层橙火盆通道，再进苍翠空洞。"},"回忆镜已取得。",{"ROSDragon_Spawner","Dragon_Ros_BP","Dragon_ROS_DummyNPC"},"interact",nil,{includeCompleted=true})
add(8,"verdant-blood-angel","苍翠空洞：四位血天使与跪地圣殿骑士","已从罪之记录三层橙火盆通道抵达苍翠空洞。",
    {"沿根系到悬崖边缘水晶；经断桥蓝藤与湖边路线到血池前补给。","血池中应对四位 Blood Angel Sisterhood，避开青白冲刺痕迹和血光束，离墙留空间。","战后见 Templar 跪地立即停手，与她交谈领取血天使乔萨米钥匙。","用钥匙取乔萨米大剑与蛋，保留钥匙，再回悬崖边缘乘上层升降梯。"},"四姐妹组战完成，跪地 Templar 对话已给血天使乔萨米钥匙。",{"/KeyItems/JosamiKey_Red/","Josami_Des","BloodAngel"},"fight","不要把捡到钥匙等同击杀任一血天使；战后停止攻击跪地者，交谈才发红钥匙。")
add(9,"dungeon-rusted-key","遗忘地牢入口：锈蚀牢房钥匙","苍翠空洞悬崖边缘存档。",
    {"面朝橙色火盆，走两侧任一楼梯到上方暗拱，乘内侧升降梯。","上层出口宝箱取锈蚀牢房钥匙，沿岩脊绕火柱到圆坑。","先从高处清理黑色骷髅枪手，再降到方形烛光石沿。"},"背包有锈蚀牢房钥匙。",{"/PrisonKeys/Prison_key_1F"})
add(9,"dungeon-corroded-key","绝望之坑与牢房：侵蚀牢房钥匙","锈蚀牢房钥匙；推荐先在地牢存档。",
    {"在烛光石沿用锈蚀钥匙开金锁门，沿牢房与上下层通道推进。","寻找侵蚀牢房钥匙，打开更深的牢房路线。","地牢困难敌人较多，按房间清理并利用捷径返回水晶。"},"背包有侵蚀牢房钥匙。",{"/PrisonKeys/Prison_key_2F"})
add(9,"jigeki-upper-key","回陵墓蜘蛛洞：移动石柱内的吉格基上钥匙","可返回陵墓摇摇欲坠的楼梯间；入口移动石柱需启动。",
    {"回陵墓摇摇欲坠的楼梯间，进入附近蜘蛛洞，找到上下移动的方形石柱。","柱不动时回陵墓入口大厅，面向神殿入口下左侧拉杆启动回路。","等石柱升到最高，走进它左侧露出的开口，踏上柱内小升降梯。","乘到底，在隐藏祭坛拾吉格基钥匙上部，击败 Bound Spiker 后乘同梯返回。"},"吉格基钥匙上部已从陵墓移动柱底祭坛取得。",{"/JigekiKeys/JIgeki_Key_1"},"interact","钥匙在陵墓蜘蛛洞，不在遗忘地牢；柱顶才露出左侧入口，先启柱再等它升起。")
add(10,"rotting-middle-key","腐烂洞穴湖区：吉格基钥匙中部","从水域沉船对面洞穴进入腐烂巨树。",
    {"在腐烂巨树下存档，经湖畔与石建筑外通道到巨大仆从。","从岸上对付巨大仆从，战后到它嘴里的骷髅处取吉格基钥匙中部。","注意宝石诅咒会减少空中风冲，跨水前先解除状态。"},"已找到吉格基钥匙中部。",{"/JigekiKeys/JIgeki_Key_2"},"interact")
add(10,"jigeki-lens","奥布穆尔四冠地洞：吉格基神殿与镜片","上、中、下三钥匙；四块礼仪石冠已取得并开启奥布穆尔地洞。",
    {"缺下部时回远古城堡桥下岩洞祭坛取；缺上部回陵墓移动柱底；缺中部击败腐烂湖巨大仆从。","回奥布穆尔地表高台，四神像左到右按花序插礼仪石冠：红白白、白红白、白白白、白红红。","光束交汇后中央方地板打开，落入吉格基神殿；雕刻门中央金菱形放入上、中、下三把钥匙。","清 Homopiscium Priests 后绕柱击败 Irdunuub；战后与花纹地板上的 Irdunuub 对话领取吉格基镜片。"},"三钥匙门已打开，会众战后对话已取得吉格基镜片。",{"/RuneVisionAccessory/RuneVisionUnlock4.","/JigekiKeys/JIgeki_Key_3"},"vision","镜片由 Irdunuub 战后交谈领取；不要用“完成腐烂洞穴后段”代替四石冠与地洞门。")
add(10,"sipeha-lens","腐烂堡垒上坡：普维玛神殿外西佩哈镜片","已通过腐烂洞穴四黑暗三角石板门，抵达摇摇欲坠的堡垒水晶。",
    {"从摇摇欲坠的堡垒水晶走右上坡，到树处左转。","清根系旁秘术曼提柯与火盆石阶下的乔萨米看守，继续到残破中央雕像。","雕像下方宝箱领取西佩哈镜片；神殿门左箱可取普维玛祝福。","镜片留背包并装备灵视面具；它不依赖庭院五钥匙或石王路线。"},"已在普维玛神殿外残雕宝箱取得西佩哈镜片。",{"/RuneVisionAccessory/RuneVisionUnlock3."},"vision","镜片在上坡神殿外；不需要先打庭院石王或完成五喷泉。")
add(11,"garden-entry","石化庭院：从祭坛星海进入","灵视面具；准备回收水域两把钥匙。",
    {"在任意羽翼祭坛选择目的地，星海出现时，在传送结束前走下石台外缘。","到石化庭院石屋水晶存档，激活对面祭坛。","继续探索石王和神像路线；带齐五种三叉戟钥匙。"},"已进入石化庭院并开启石屋存档。",{"StoneHut","Petrified","石屋"},"travel")
add(11,"garden-trident-keys","庭院五钥匙：补齐红、紫、黑钥匙","蓝宝石与祖母绿可从水域钥匙台回收。",
    {"红宝石：用三叉戟实际命中敌人升到 5 级，剑断后取得红宝石钥匙。","紫水晶：交石鸭开店、银鸭升 tier1、金鸭升 tier2，在 Umbada 商店花 15 古币购买。","缟玛瑙：从西北小屋四次风冲到石王 Ojjama，击败后靠近并交谈领取。","五种不同钥匙用于庭院喷泉谜题，不要只统计同种钥匙的重复数量。"},"五种不同三叉戟钥匙均已取得，石王战后缟玛瑙奖励已领取。",{"/TridentKeys/TridentKey_02","/TridentKeys/TridentKey_03","/TridentKeys/TridentKey_04"},"interact","缟玛瑙必须实际击败 Lost King Ojjama 并在倒地后交谈领取；只到圆台或只击败都不算领奖。")
add(12,"eight-seals","最终回访：解除八座神像封印","灵视面具，四种镜片，五次风冲。",
    {"八座封印可按任意顺序处理；按标记追踪尚未解除的神像。","腐烂洞穴瀑布路线：用吉格基镜片处理三个金菱形，再用苍焰火炬等魔火伤害打破腐烂泉护盾并击毁泉体排水。","佩戴面具并携带对应镜片，靠近神像圆盘按互动键。","继续回访苍翠空洞、陵墓、庭院等旧区域，把八座封印补齐。"},"八座神像封印全部解除。",{"Wodaso_Rune_BP","Puwema_Rune_BP","SipehaRune_BP","Jigeki_Rune_BP"},"vision","CurseFountain_BP 初始护盾仅吃魔火伤害（MagicFireDamage），破盾后再打完 100 HP 即可排水。")
add(13,"forge-akunra","普维玛净化祭坛：锻造并领取阿昆拉","八封印与神殿守门人完成；持有缚魂恩杜、乌诺克残骸、五颗风息宝石和风暴神石。",
    {"若恩杜尚未进化，用圣剑恩杜实际命中敌人升到 10 级变为灵魂恩杜，再把灵魂恩杜练到 10 级。","确认保留乌诺克残骸、五颗风息宝石与风暴神石；从腐烂堡垒右上坡到普维玛神殿。","八绿灯门内先击败 Usunha 与 Wujomiod，进入苔覆盖的净化祭坛。","对苔石座互动献上材料，等待流程结束后领取真圣剑阿昆拉。"},"净化锻造完成，真圣剑阿昆拉已实际领取。",{"/Weapons/FlyingSwordTrue/","SecretSword","FlyingSwordTrue","普维玛"},"dialogue","普通恩杜须先进化为缚魂恩杜；原始祭坛未发现单独满级判定，等级不明时保留未知，不用未读等级阻挡路线。")
add(13,"ending-2","结局二：驱散王国黑暗","真圣剑阿昆拉已锻造。",
    {"在城堡前厅存档，进入女王前装备真圣剑阿昆拉。","从第一次命中开始，两阶段都使用阿昆拉（资产核对：P1 2600 HP / P2 5000 HP 均设 25% 专用剑阈值，即 650 / 1250）。","片尾后 Continue 返回海滩，可继续其它结局与收集。"},"完成结局二。",{"Queen_Spawner_BP","Queen_Throne_BP","Queen_BP"},"fight","战前装备结局武器；战斗期间持续使用同一武器以免未达专用剑阈值。")
add(13,"eight-mementos","回忆镜八人回访：完整任务与领取回忆","Herald 战后回忆镜；可完成四神镜片、收集交付与图鉴研究。",
    {"到每位 NPC 原位置使用回忆镜；见鬼魂后完整交谈并拾取回忆，镜子不会自动给回忆。","八位为 Ekonta、Aganmi、Erma、Wourha、Peha、Gagi、Gius、Ossi；每位独立完成唤灵→对话→领取。","Ekonta 需先完成八骑士灵魂到营地；Aganmi 交四船员项链；Peha 领普维玛镜片。","Gagi 累计 60 餐券；Erma 累计 50 奥尔贝瓦蛋并处理海王子；Ossi 交 10 数据模块。","Wourha 逐档报告 25/50/75/100% 图鉴（资产核对：西佩哈之魂标记 DoNotCountForBestiaryTotal，不计入 100% 分母）；Gius 在双恶魔战后回原坐处。","回忆物品可能已交祭坛；不能只按背包缺少判定未完成，也不要重复召同一鬼魂。"},"八位 NPC 的八份回忆均已领取或交付到对应祭坛。",{"/KeyItems/Memento_Content/","Memento_Pickup"},"interact","八位独立进度；已交付祭坛的回忆不留在背包，不能据此重复寻找。")
add(13,"okbujo-judgement","四镜片隐藏祭坛：奥怖绝的审判","八份 NPC 回忆，四种镜片，灵视面具。",
    {"回紫色火炬通道，佩戴面具开食物盘旁秘密墙。","使用火盆壁龛右侧四个标记，经蓝拱、火焰和长鼻神像头顶风冲进高拱。","对准祭坛的回忆槽，分别献上八份回忆。","锻造结束后领取奥怖绝的审判（SpectralSword）；线条指向回忆槽或武器。"},"背包有奥怖绝的审判。",{"MementoRecepticle","/Weapons/SpectralSword/"},"interact")
add(13,"ending-3","结局三：God Slayer","奥怖绝的审判。",
    {"用奥怖绝的审判贯穿女王两阶段（资产核对：P1 / P2 均设 25% 专用剑阈值，即 650 / 1250）。","随后仍使用这把武器挑战西佩哈的灵魂。","战后与西佩哈互动，选择 Banish（放逐）；未完成特殊仪式时会自动放逐。"},"完成 God Slayer 结局。",{"Queen_Spawner_BP","SoulOfSipeha","Sipeha"},"fight")
add(13,"garden-69-skulls","结局四准备：69 个银刻骷髅","God Slayer 后 Continue；庭院五钥匙与四种镜片。",
    {"重返石化庭院，完成五钥匙喷泉和四镜片隐路，到 Strange Voices。","累计交付 69 个银刻骷髅，领取 40 与 50 数量奖励；门没开时休息后再查。","69 个完成后，从右侧电视取鸽子化石。"},"已取得鸽子化石并开启仪式路线。",{"Skull","StrangeVoices","Pigeon","银刻"},"dialogue")
add(13,"ending-4","结局四：The Call From Beyond 与 Eat","69 骷髅门已开；奥怖绝的审判，电视房路线已到。",
    {"若尚未进行仪式，进入 69 骷髅电视房，领取右侧电视鸽子化石，沿丝线走到地面圆圈。","站在圈内等待 The Call From Beyond 实际触发，攻略约三分钟；看实际过场与成就。","回城堡前厅保存进度，战前装备奥怖绝的审判，击败女王两形态与西佩哈灵魂。","战后与西佩哈互动，选择 Eat（吞噬）。","观看第四结局与片尾，Continue 或重载后核对实际结局证据。"},"The Call From Beyond 仪式已实际触发，Eat 结局与片尾已出现。",{"Sipeha","Queen_Spawner_BP","Pigeon"},"fight","交付、奖励、开门、化石、仪式和片尾是不同事实；鸽子化石到手不能证明仪式或结局完成。")
add(13,"quest-crew","收集支线：Aganmi 四条船员项链","已见到水域营地 Aganmi。",
    {"沿沉船、断崖与水域路线找四名失散船员的项链。","取得后回 Aganmi 对话交付，缺少项链时追踪未获得物品。"},"四条船员项链已交付。",{"/RaiderNecklaceKey/","Aganmi"},"dialogue",nil,{optional=true})
add(13,"quest-meals","收集支线：Gagi 60 张餐券","在各区域吃永久食物并拿餐券。",
    {"每次收取食物升级后检查旁边餐券。","在陵墓厨房向 Gagi 分批交付，累计 60 张后领取最终奖励。","完成任务、Gagi 离去后，用回忆镜在炉旁收取他的回忆。"},"60 张餐券完成。",{"Mealticket","Chef","Gagi"},"dialogue",nil,{optional=true})
add(13,"quest-eggs","收集支线：Erma 50 个奥尔贝瓦蛋","水域出口洞穴已见到 Erma。",
    {"探索各区域蛋台与隐藏平台，拾取后标记会更新。","回 Erma 分批交付蛋，核对累计数量和阶段奖励。"},"50 个蛋完成。",{"Orbewa","Egg_Pickup","FishWife","Erma"},"dialogue",nil,{optional=true})
add(13,"quest-data","收集支线：奥西 10 个数据模块","已见到奥西实验室。",
    {"从旧岛、远古建筑、电力塔、城堡与隐区收取数据模块。","交给奥西领取阶段升级；能量电池和枪械升级继续按当前能力解锁。"},"10 个数据模块完成。",{"DataModule","Ossi","奥西"},"dialogue",nil,{optional=true})

local STAGE_AREA = {
    ["rusty-sword"]="100_GR", ["dagger-belt"]="100_GR", ["shrine-key"]="110_GR_dungeon",
    ["first-wind"]="100_GR", ["shrine-rewards"]="100_GR", ["second-wind"]="100_GR",
    ["azure-torch"]="310_LIB_exterior", ["isle-beacon-1"]="100_GR",
    ["water-slates"]="200_AQ", ["open-water-door"]="200_AQ",
    ["water-sapphire"]="210_AQ_underground", ["water-emerald"]="210_AQ_underground",
    ["third-wind"]="210_AQ_underground", ["recover-trident-keys"]="210_AQ_underground",
    ["water-three-key-vault"]="210_AQ_underground",
    ["royal-yepo"]="210_AQ_underground", ["royal-erda"]="210_AQ_underground",
    ["royal-wami"]="210_AQ_underground", ["dagoom-door"]="210_AQ_underground",
    ["dagoom"]="210_AQ_underground", ["isle-beacon-3"]="200_AQ", ["isle-beacon-2"]="100_GR",
    ["tower-executioner"]="300_LIB", ["tower-gargoyles"]="300_LIB", ["tower-storm"]="300_LIB",
    ["archives-key"]="300_LIB", ["archives-door"]="300_LIB", ["necronomicon"]="300_LIB",
    ["necro-acid-reward"]="300_LIB", ["tower-books"]="300_LIB",
    ["mausoleum-wind-4"]="420_MAUS_mid", ["mausoleum-mask"]="420_MAUS_mid",
    ["puwema-lens"]="420_MAUS_mid", ["puwema-sigils"]="450_MAUS_darkmaze",
    ["mausoleum-demons"]="450_MAUS_darkmaze", ["gius-remains"]="450_MAUS_darkmaze",
    ["ancient-entry"]="510_AUT_droptunnel", ["ancient-ossi"]="500_AUT",
    ["shock-rifle"]="500_AUT", ["five-lamp-lock"]="500_AUT", ["cobalt-breaker"]="500_AUT",
    ["tower-19"]="500_AUT", ["fifth-wind"]="500_AUT", ["tower-13"]="500_AUT",
    ["ancient-besom"]="500_AUT", ["tower-10"]="500_AUT", ["saijha"]="610_Castle_Ext",
    ["castle-cups"]="600_Castle", ["castle-wands"]="600_Castle", ["castle-lords"]="600_Castle",
    ["castle-swords"]="600_Castle", ["castle-pentacles"]="600_Castle",
    ["castle-dekanima"]="730_HOD", ["castle-automatons"]="600_Castle", ["queen-first"]="600_Castle",
    ["wodaso-lens"]="510_AUT_droptunnel", ["record-entry"]="760_SZ_AUT",
    ["record-orbs"]="760_SZ_AUT", ["record-herald"]="760_SZ_AUT", ["herald-reward"]="760_SZ_AUT",
    ["verdant-blood-angel"]="780_SZ_Depths", ["dungeon-rusted-key"]="740_SZ_Prison",
    ["dungeon-corroded-key"]="740_SZ_Prison", ["jigeki-upper-key"]="400_MAUS_entrance",
    ["rotting-middle-key"]="770_SZ_Swamp", ["jigeki-bottom-key"]="500_AUT",
    ["rotting-dark-slates"]="770_SZ_Swamp", ["obmuer-tiaras"]="200_AQ",
    ["jigeki-lens"]="775_JigekiTemple", ["sipeha-lens"]="780_SZ_Depths",
    ["garden-entry"]="790_SG", ["garden-trident-keys"]="790_SG",
    ["garden-fountain"]="790_SG", ["garden-four-marks"]="790_SG",
    ["eight-seals"]="780_SZ_Depths", ["temple-guardians"]="780_SZ_Depths",
    ["forge-akunra"]="780_SZ_Depths", ["ending-2"]="600_Castle",
    ["okbujo-judgement"]="420_MAUS_mid", ["ending-3"]="600_Castle",
    ["garden-69-skulls"]="790_SG", ["call-from-beyond"]="800_FinalZone", ["ending-4"]="600_Castle",
}
local CHAPTER_TRAVEL = {
    [1]="步行探索尼亚希德岛（按 F3 切「存档 / 传送」可找附近水晶或羽翼祭坛）",
    [2]="从尼亚希德断桥双风冲进入奥布穆尔神殿，或用羽翼祭坛前往",
    [3]="用羽翼祭坛回尼亚希德岛，从墓地高崖向北过桥进知识之塔大木门（三信标已开）",
    [4]="在知识之塔布达恩旁用酸匕首破开肉瘤，过桥进入戴姆波陵墓",
    [5]="从戴姆波陵墓父亲吉乌斯身后的金属通风竖井进入远古世界",
    [6]="关闭三座电力塔后从远古世界跨城堡桥进入西拉特苏城堡前厅",
    [7]="从戴姆波陵墓屋顶取沃达索镜片，再从远古波动枪塔二楼五风冲进罪业秘录",
    [8]="从罪业秘录三层双橙火盆通道沿根系进入苍翠空洞",
    [9]="从苍翠空洞悬崖边缘橙火盆上阶梯、乘升降梯进入遗忘地牢",
    [10]="从奥布穆尔沉船对面洞穴进腐烂洞穴；四冠地洞在奥布穆尔地表高台",
    [11]="在任意羽翼祭坛选目的地，星海出现传送结束前走下石台外缘进石化庭院",
    [12]="按 Alt+H 查看八座封印所在区域，用羽翼祭坛逐个回访",
    [13]="用羽翼祭坛前往对应神殿、陵墓隐藏祭坛、石化庭院或城堡前厅",
}
local function copy(d)
    local r={};for k,v in pairs(d)do r[k]=v end;return r
end
local descriptionData
return function(f,g,data)
    if data and descriptionData~=data then
        for _,d in ipairs(data.extraMain or{})do if not byId[d.id]then
            add(d.chapter,d.id,d.title,d.need,d.steps,d.done,d.patterns,d.actionKind,d.tip,d)
        end end
        for _,d in ipairs(data.main or{})do if byId[d.id]then
            local target=byId[d.id]
            target.title=d.title;target.hint=d.steps[1]
            target.detail={need=d.need,steps=d.steps,done=d.done,tip=d.tip}
        end end
        descriptionData=data
    end
    local has=f.has
    local flags=f.flags or{}
    local p=f.puzzles or{}
    local wind=flags.WindGemsAcquired or 0
    local function flag(name)return (flags[name]or 0)>0 end
    local function found(part)return has(part)or(f.found and f.found(part))end
    local function dead(patterns)
        for name,n in pairs(f.kills or{})do if n>0 then
            for _,part in ipairs(patterns)do if name:lower():find(part:lower(),1,true)then return true end end
        end end
        return false
    end
    local b={}
    for i=1,3 do
        b[i]=f.beacons and f.beacons[i]
        if b[i]==nil then b[i]=flag("LibDoorLock"..i)end
    end
    local function choose()
        local judgement=has("/Weapons/SpectralSword/")or(f.hasNamed and(f.hasNamed("奥怖绝的审判")or f.hasNamed("Okbujo's Judgement")))
        if judgement then
            if has("/Artifacts/Pigeon_Fossil/")or flag("SkullRitualCompleted")then return "ending-4"end
            return "ending-3"
        end
        if flag("Ending2Complete")then
            local memories=f.foundDistinctCount and f.foundDistinctCount("/Memento_Content/")or f.foundCount and f.foundCount("/Memento_Content/")or f.count("/Memento_Content/")
            return (memories>=8 or flag("SpectralSwordForged"))and "okbujo-judgement"or "eight-mementos"
        end
        if has("/Weapons/FlyingSwordTrue/")and(flag("Ending1Complete")or flag("EndingSeen"))then return "ending-2"end
        if flag("Ending1Complete")or flag("EndingWakeOnBeach")or flag("EndingSeen")then
            if not found("/RuneVisionAccessory/RuneVisionUnlock2.")then return "wodaso-lens"end
            local verdantPassed=found("/RuneVisionAccessory/RuneVisionUnlock3.")or found("/RuneVisionAccessory/RuneVisionUnlock4.")or flag("DesJosamiRewardCount")
            if not found("/KeyItems/JosamiKey_Red/")and not verdantPassed then
                local orbs=f.foundCount and f.foundCount("/KeyItems/Ros_Orb/")or f.count("/KeyItems/Ros_Orb/")
                local heraldDone=flag("ROSDragonDead")or dead({"/Enemies/Dragon/Dragon_ROS/ROSDragon_Data"})
                if orbs<3 and not p.recordOrbDoorOpen and not heraldDone then return "record-orbs"end
                if not heraldDone then return "record-herald"end
                if not found("/Consumables/MementoMirror/")and not flag("ROSDragonRewardCount")then return "herald-reward"end
                return "verdant-blood-angel"
            end
            if not found("/RuneVisionAccessory/RuneVisionUnlock4.")then
                if not found("/JigekiKeys/JIgeki_Key_1")then return "jigeki-upper-key"end
                if not found("/JigekiKeys/JIgeki_Key_2")then return "rotting-middle-key"end
                if data and not found("/JigekiKeys/JIgeki_Key_3")then return "jigeki-bottom-key"end
                return "jigeki-lens"
            end
            if not found("/RuneVisionAccessory/RuneVisionUnlock3.")then return "sipeha-lens"end
            if not flag("DragonLordDead")and (p.statueSeals or 0)<8 and not flag("SecretSwordForged")then return "eight-seals"end
            if data and not flag("SecretSwordForged")then
                if not flag("DragonLordDead")then return "temple-guardians"end
                if not found("/Weapons/FlyingSwordEvolved/")then return "endu-evolve"end
            end
            return "forge-akunra"
        end
        local castle=found("Castle_Key_Cup")or found("Castle_Key_Wand")or found("Castle_Key_Sword")or found("Castle_Key_Pentacle")or flag("RoyalDuoDefeated")or flag("BloodDuoDefeated")or flag("BlackRobotsDefeated")
        if castle then
            if not found("Castle_Key_Cup")then return "castle-cups"end
            if not found("Castle_Key_Wand")then return "castle-wands"end
            if not flag("RoyalDuoDefeated")then return "castle-lords"end
            if not found("Castle_Key_Sword")then return "castle-swords"end
            if not found("Castle_Key_Pentacle")then return "castle-pentacles"end
            if not flag("BloodDuoDefeated")then return "castle-dekanima"end
            if not flag("BlackRobotsDefeated")then return "castle-automatons"end
            return "queen-first"
        end
        if found("OfficeDoor_Key_Data")then
            if not found("/Weapons/ElecGun/")then return "shock-rifle"end
            if not found("TowerDoor_Key_Data")then return "cobalt-breaker"end
            local towers=p.towers or{}
            if towers[19]~=true then return "tower-19"end
            if wind<5 then return "fifth-wind"end
            if towers[13]~=true then return "tower-13"end
            if towers[10]~=true then return "tower-10"end
            if not flag("BridgeLordDead")and not dead({"Saijha","赛吉哈"})then return "saijha"end
            return "castle-cups"
        end
        if found("/KeyItems/KingSword_Remnant/")then
            if not found("/Weapons/Shotgun/")or(not found("/Upgrades/EnergyCell/EnergyCell.")and(f.energyCapacity or 0)<=0)then return "ancient-entry"end
            return "ancient-ossi"
        end
        if found("/AcidVial/")then
            if wind<4 then return "mausoleum-wind-4"end
            if not found("/RuneVisionAccessory/RuneVisionCharm.")then return "mausoleum-mask"end
            if not found("/RuneVisionAccessory/RuneVisionUnlock1.")then return "puwema-lens"end
            local demons=flag("DemonBossesKilled")or(dead({"Hellbat","Poenir"})and dead({"Hellbull","HellBull","Duenir"}))
            if (p.puwemaSigils or 0)<6 and not demons then return "puwema-sigils"end
            if not demons then return "mausoleum-demons"end
            return "gius-remains"
        end
        if flag("NecronimiconDefeated")or flag("NecronomiconDefeated")then return "necro-acid-reward"end
        if found("/UltraGem/")then
            if not found("/ArchivesKey/")and not p.archivesDoorOpen then return "archives-key"end
            if p.archivesDoorOpen~=true then return "archives-door"end
            return "necronomicon"
        end
        if flag("WhaleKingIsDead")or dead({"/Enemies/WhaleKing/"})then
            if not b[3]then return "isle-beacon-3"end
            if not b[2]then return "isle-beacon-2"end
            if not dead({"ExecutionerMiniboss","Boner_Executioner"})then return "tower-executioner"end
            if p.towerMidDoorOpen==true or p.towerLit==2 then return "tower-storm"end
            return "tower-gargoyles"
        end
        if wind>=3 then
            if p.aquaBossDoorOpen==true then return "dagoom"end
            if not found("/TridentKeys/TridentKey_00")then return "water-sapphire"end
            if not found("/TridentKeys/TridentKey_01")then return "water-emerald"end
            if not dead({"Cocker_Boss_00","RoyalCocker","Yepo"})then return "royal-yepo"end
            if not dead({"fishmaner_boss_00","厄达","Erda"})then return "royal-erda"end
            if not dead({"Ribber_Boss_00","RoyalRibber","Wami"})then return "royal-wami"end
            if p.aquaBossDoorOpen~=true then return "dagoom-door"end
            return "dagoom"
        end
        if wind>=1 then
            if wind<2 then return "second-wind"end
            if not found("/Weapons/Torch/")then return "azure-torch"end
            if not b[1]then return "isle-beacon-1"end
            local count=math.min(4,(f.distinctCount or f.count)("/AquaDoorKey/AquaDoorKey_")+(p.slatesInserted or 0))
            if count<4 and not p.aquaDoorOpen then return "water-slates"end
            if p.aquaDoorOpen~=true then return "open-water-door"end
            if not found("/TridentKeys/TridentKey_00")then return "water-sapphire"end
            if not found("/TridentKeys/TridentKey_01")then return "water-emerald"end
            return "third-wind"
        end
        if flag("ShrineBossKilled")then return "shrine-rewards"end
    end
    local id=choose()
    if id then g.main=copy(assert(byId[id]));g.goals[1]=g.main end
    g.catalogue={}
    for i,d in ipairs(stages)do g.catalogue[i]=copy(d)end
    g.main.source=source
    if g.main.id=="water-slates"then
        g.main.hint="背包加门上已找到 "..math.min(4,(f.distinctCount or f.count)("/AquaDoorKey/AquaDoorKey_")+(p.slatesInserted or 0)).." / 4 块；Alt+H 查看四块位置。"
    elseif g.main.id=="recover-trident-keys"then
        g.main.keyPatterns={}
        for _,path in ipairs({"/TridentKeys/TridentKey_00","/TridentKeys/TridentKey_01"})do
            if not has(path)then g.main.keyPatterns[#g.main.keyPatterns+1]=path end
        end
        g.main.hint="跟随线条找到插有缺失钥匙的底座，互动取回；空底座和栅门不会作为回收目标。"
    elseif g.main.nodeCount then
        g.main.hint="可手解 "..g.main.nodeCount.." 灯谜题，或在终端支付 15 古币；以网络实际完成为准。"
    end
    if has("/Weapons/SpectralSword/")and not has("/Artifacts/Pigeon_Fossil/")then
        g.goals[2]=copy(byId["garden-69-skulls"]);g.goals[2].kind="结局四准备"
    end
    if g.main.id=="tower-gargoyles"then
        g.main.map="300_LIB";g.main.instances={"Gargler_TabletPose8","Gargler_TabletPose9"}
        g.main.actorPatterns={"Gargoyle_Switch"};g.main.itemPatterns={}
    elseif g.main.id=="verdant-blood-angel"and data then
        local defeated=flag("BloodAngelJosamiDefeated")
        local anchor=data.aliases.anchors[defeated and "kneeling_blood_angel_templar"or "blood_angel_sisterhood_group"]
        g.main.map=anchor.map;g.main.instance=anchor.actor;g.main.actorPatterns=anchor.classPatterns
        g.main.actorCategory=nil;g.main.itemPatterns={};g.main.targetRole="spawner"
        g.main.actionKind=defeated and "interact"or "fight";g.main.includeCompleted=defeated
        if defeated then g.main.title="血姐妹战后：饶过跪地者并交谈领红钥匙";g.main.hint="停止攻击跪地圣殿骑士，对准并交谈领取红钥匙。战斗完成不等于已经领奖。"end
    elseif g.main.id=="herald-reward"and data then
        local anchor=data.aliases.anchors.herald_corpse_mirror
        g.main.map=anchor.map;g.main.instance=anchor.actor;g.main.actorPatterns=anchor.classPatterns
        g.main.actorCategory=nil;g.main.targetRole="spawner";g.main.includeCompleted=true
    elseif g.main.id=="forge-akunra"then
        g.main.actorCategory=nil;g.main.actionKind="interact"
        g.main.map="780_SZ_Depths";g.main.instance="SecretSword_Altar_BP_2"
        g.main.actorPatterns={"SecretSword_Altar_BP"};g.main.itemPatterns={}
        if flag("SecretSwordForged")then
            g.main.instance="SecretSword_ItemPickup_5";g.main.actorPatterns={"SecretSword_ItemPickup"}
            g.main.hint="锻造已完成；检查祭坛中央的阿昆拉拾取物。消耗掉的旧剑和材料不需要重新收集。"
        end
    elseif g.main.id=="sipeha-lens"then
        g.main.map="780_SZ_Depths";g.main.instance="RuneVisionUnlock3_Pickup_2"
    end
    for _,d in ipairs(g.catalogue)do
        if d.id=="garden-trident-keys"or d.id=="dungeon-rusted-key"or d.id=="dungeon-corroded-key"then d.optional=true end
        if not d.areaMap and STAGE_AREA[d.id]then d.areaMap=STAGE_AREA[d.id]end
        if not d.travelHint and d.chapter and CHAPTER_TRAVEL[d.chapter]then d.travelHint=CHAPTER_TRAVEL[d.chapter]end
    end
    if not g.main.areaMap and STAGE_AREA[g.main.id]then g.main.areaMap=STAGE_AREA[g.main.id]end
    if not g.main.travelHint and g.main.chapter and CHAPTER_TRAVEL[g.main.chapter]then g.main.travelHint=CHAPTER_TRAVEL[g.main.chapter]end
    g.summary=g.summary.." · 第 "..tostring(g.main.chapter or 1).." 章"
    return g
end
