# NPC 支线、遗物与收集路线核对

研究日期：2026-12-08。目标版本：Queen’s Domain v1.01.07。本文是原创中文路线摘要；地点保留英文存档点名，物品中文名优先采用本地 `items.tsv`。没有执行游戏操作，也没有把资产名称或攻略文字当作实机完成证据。

来源：

- [S1：Digitol 的实玩全收集指南](https://steamcommunity.com/sharedfiles/filedetails?id=3834454334)，缓存为 `walkthrough-sources.json` 的 `results[].raw_content`。它是玩家亲自游玩记录，不是开发商官方规格；下述路线均为攻略证据。
- [S2：TechRaptor 作者实玩 Obmuer 路线](https://techraptor.net/gaming/guides/queens-domain-obmuer-temple-walkthrough)，2026-12-08 重新提取，缓存 `debug/npc-corroboration-source.json`。交叉确认厄玛位于出口左洞、港口加吉放餐盘及烤鱼属性；没有提供厄玛各份食物的奖励门槛。
- [A1：v1.01.07 本地物品资产名称](../items.tsv)：核对八件遗物、五鸭、十类数据模块、餐券、海民之卵、三叉戟钥匙及化石的实际名称和路径；不能由此证明任务门槛、位置或保存状态。
- [A2：本地资产名称审计](../debug/audit-asset-names.json)：`Blueprints/SpectralSwordAltar/MementoRecepticle` 引用了八件不同遗物；不是交付成功证据。

## 完成链总览

所有八件遗物都要先取得**记忆之镜**（击败 Record of Sin 的 Herald of Okbujo 后拾取），在 `Use Items` 使用镜子，再与出现的灵魂交谈、拾取遗物。只有持有镜子或完成收集并不等于取得遗物。八件遗物与四枚神之镜片用于陵墓隐藏锻炉，奖励 Okbujo’s Judgement（奥克布乔的审判），继而开启结局三、四路线。[S1：NPC Quests & Mementos / Mementos & Shop Progression / §13.6]

| NPC | 前置与交付 | 后续操作 | 最终遗物地点 |
| --- | --- | --- | --- |
| 艾孔塔 Ekonta | 取得 Endu Shrine Gate Key；向 Budaen 取得 Forbidden Archives Key；在加吉之后取得 Knights Expedition Chest Key；击败 Ujji’s Reanimated Corpse | 回旧营地火圈用镜，八名骑士灵魂齐集后与艾孔塔交谈 | Isle of Neasied — Knight’s Encampment，石阶旁大树下火圈 |
| 阿伽密 Aganmi | 四枚阵亡劫掠者项链 | 领取项链饰品与劫掠者宝库钥匙；回营用镜 | Obmuer Temple — Aganmi’s Camp，遮棚下 |
| 厄玛 Erma | 累计 50 枚奥贝瓦海民之卵 | 离开区域、再返洞穴，击败 Treacherous Sea Prince；用镜 | 海王出口路线左侧厄玛洞穴 |
| 沃尔哈 Wourha | 汇报图鉴到研究 100%，**不要求第 121 项 Soul of Sipeha** | 领取奢华沙漏，再在书房用镜 | Tower of Knowledge，Wing Altar 走廊侧书房 |
| 佩哈 Peha | 在 Puwema’s Rest Room 与她交谈，取得 Puwema’s Lens | 后来在棺木处用镜 | Deimpo Mausoleum — Puwema’s Rest Room，佩哈棺木 |
| 加吉 Gagi | 累计 60 餐券，每 10 张领取披萨 | 领取第六份披萨和魔法锅；等他离开厨房后用镜 | Deimpo Mausoleum，第二视界面具所在大厅旁厨房 |
| 吉乌斯 Gius | 六枚普维玛符印解除，击败 Poenir、Duenir；与王交谈取得 Unok’s Remains | 在王原先休息处用镜；已锻造真圣剑仍能取得 | 双恶魔竞技场之后 |
| 奥西 Ossi | 十种不同数据模块全部交付 | 离开、休息、返实验室击败 Strange Explorer；领取 Explorer’s Cudgel；在室外用镜 | Ancient World — Ossi’s Lab，室外奥西旁 |

艾孔塔的八名骑士是 Ekonta、Arjaot、Ippibi、Budaen、Daon、Imba、Nu、Ujji。钥匙分别推进前三人、Budaen、后三名受伤骑士的返回条件，Ujji 则须实际击败。Nu 的生前对话在投掷斧宝箱附近塌方处，应在取远征宝箱钥匙前交谈。返回营地时，可从翼坛去 Neasied 港口，走已开启的升降机捷径回 Knight’s Encampment；面对水晶转左（东），穿过断木柱沿石路回大树旁火圈。所有条件仅据 S1，尚无 v1.01.07 对话脚本逐项实测。

隐藏锻炉路线：到 Deimpo 的紫火把走廊，戴面具、携带四镜片，开启餐盘旁假墙，解除火盆凹室右侧四个标记；转身进入蓝光拱道，用 Cestus 上勾拳加风冲越过火焰，落到最右长鼻雕像头上补充风冲，再飞向前方高拱门。交付八件遗物，**从祭坛实际拾取审判剑**。[S1：§13.6]

## 阿伽密：寻找四名船员

触发：在 Aganmi’s Camp 水晶旁遮棚下交谈。对每具船员遗体使用交互，拾取阵亡劫掠者项链。无需按下表顺序寻找。[S1：Aganmi’s Missing Crew；A1：`RaiderNecklaceKey/RaiderNecklace`]

| 地点 | 具体路线与条件 |
| --- | --- |
| Neasied，Mossy Golem 山脊下方 | 从山脊靠海一侧下方平台，风冲到小片草地，检查树下船员。山脊战斗本身不是领取条件 |
| Neasied，Cemetery Precipice | 从水晶向前右走到 Chicket 从灌木后出现的墓园角落；找顶端有菱形框的高方墓碑，按墓碑背后的凹钮；爬到点燃的火盆，风冲进洞口，检查罐子旁遗体 |
| Obmuer，棕榈窄平台 | 地标为右侧积水岩壁、左侧大海；从岸边跳出，用空中三次风冲跨水到远岛，在棕榈窄平台巨石旁检查遗体。需要三枚 Wind Gem |
| Obmuer，击败海王后的出口 | 乘升降机到地表，爬裂柱，从圆孔落下；到有宝箱的平台，检查苔藓碎石旁遗体 |

累计交四枚，领取**阿伽密的项链**与 **Iryupe Raiders Treasure Key**，完成 `Fate of the Iryupe Raiders`。之后从神殿入口三叉戟坡道附近船员平台越过灌木看向近海沉船，先风冲到小岛再到沉船；落脚处下方箱用同一钥匙取 **Wraith Blade**，向上爬到第二箱取 **Elegant Compass**。回营地用镜取阿伽密遗物。[S1：Aganmi’s Missing Crew / Open Both Shipwreck Chests]

## 加吉：60 餐券与六份披萨

先在 Obmuer 海王之后的 Neasied 港口翼坛遇见加吉；交券地点在 Deimpo 深处厨房。由 Peha 水晶沿暗出口、升降石柱路线到面具大厅，蓝色石像上的第二视界面具正对厨房。**吃完带盖餐盘后再拾取餐券**，券是单独拾取物；食物能力加成不能替代券交付。[S1：§2.5 / §4.4 / Meals & Meal Tickets]

| 累计交付 | 奖励与操作 |
| --- | --- |
| 10 / 20 / 30 / 40 / 50 | 每档一份至尊披萨；再访厨房领取下一档 |
| 60 | 第六份至尊披萨、加吉的魔法锅、`Birds of a Feather` |
| 交满之后 | 若仍在灶边哼歌，离开后再回来；等加吉离开厨房，在厨房用镜、与灵魂交谈领取加吉遗物 |

至尊披萨每份增加治疗收益 10%。加吉灶上烤肉、城堡无盖宴席五道菜、厄玛奖励三道菜明确不给券。**餐券总数有源文内部矛盾**：指南称 93 个带盖盘和 11 份散餐，而其五类食物编号合计 107（25+22+22+20+18）。故此处把 60 作为确定任务门槛，附录列全部 107 处编号餐点；不能将“食物拾取107”直接当“餐券107”或全盘验收。港口加吉菜及后期高楼五菜的券属性还应实测。[S1：Meals & Meal Tickets — Parts 1–8 / Permanent Upgrades]

## 厄玛：50 枚海民之卵

海王 Dagoom 死后，沿升降机出口路线上到地表、爬裂柱落圆孔，在有宝箱与船员尸体的平台取**左侧洞口**到厄玛；右路继续出口。与她交谈解锁卵的交付。[S1：§2.5 / Orbewa Eggs — 1–24]

| 累计交付 | 已确认奖励 |
| --- | --- |
| 12 | Gold Fish Treasure（金鱼宝物） |
| 34 | Orbewa Holy Amulet |
| 50 | Crown of the Sea King（Ultra charge rate +100%）与 `Sacred Waters` |
| 三份食物 | 烤鱼21、蒸蛤19、烤龙虾16；均无餐券。各自具体交付门槛在缓存文字中未写明，保留未知 |

交满 50 后离开区域，再回同洞穴击败 **Treacherous Sea Prince**（图鉴35；2000生命、127攻击、无列明弱点，掉 Spirit Oil）。接着在洞内用镜取得厄玛遗物。50蛋交付和海王子战是两个独立完成步骤。[S1：§12.8 / Bestiary — Isle & Obmuer — Part 2]

下表是 S1 `Orbewa Eggs — 1–24 / 25–42 / 43–50` 的逐枚原创摘要；编号用于和该指南对照，不是游戏内显示编号。

| 卵 | 区域与路线 |
| --- | --- |
| 1 | Neasied 墓园：有地板活门的墓室左侧跳下，Rubedo 洞外海边石台 |
| 2 | Obmuer：由 Piercing Needle 高台跨到圆窗；补足三次风冲，转左沿崖飞到突出平台 |
| 3 | Obmuer：中央楼梯背后 Gold Conch Necklace 宝箱处，风冲到对面凹处；先取再落向卫士区 |
| 4 | Neasied：Cemetery Precipice 风冲到倾斜高塔旁断桥石台，两次足够 |
| 5 | Tower Foyer：蓝水晶左侧书架背后 |
| 6 | Tower：二至三楼螺旋楼梯跳上书架顶部 |
| 7 | Tower：Throwing Dagger 宝箱平台向右风冲，经过 Wind Rapier 拉杆室外的凸岩 |
| 8 | Tower：酸匕首清吊灯肉瘤后，到原肉瘤下方楼梯底 |
| 9 | Tower：清 Storm Gem 楼梯阳台旁肉瘤，进入新房间 |
| 10 | Tower：清高层肉瘤，穿顶楼门，绕外墙风冲到屋顶斜坡下沿 |
| 11 | Tower：清肉瘤后经过 Budaen 出门，跳下桥入口左侧台阶 |
| 12 | Deimpo：从室外 Tower 桥右侧落下；坐骷髅左边打破最右木桶 |
| 13 | Deimpo：袍雕像桥下岔路直走，落到深坑内岩台石座 |
| 14 | Deimpo：坑内最后一段楼梯，开铁栏左侧石假墙，过蜡烛再开第二假门；圆牢房石座 |
| 15 | Deimpo：第四风息宝石石座处，风冲到对面围栏间高石台 |
| 16 | Deimpo：Peha 水晶上方弧形楼梯，风冲到绿色彩窗旁有植物平台 |
| 17 | Deimpo：Peha 上方烛光桥，取右侧入口，再风冲落到岩台石座 |
| 18 | Deimpo：蓝火墓厅向南风冲，落到两拱门中较高的拱门 |
| 19 | Deimpo：Cestus 上勾拳登厨房上方草台；也可由中间 Wodaso 小岛落下 |
| 20 | Ventilation Shaft：第二风管之前，从管下平台跳到对面箱堆 |
| 21 | Ancient World：Overlook 对面爬断管，Cestus 上勾拳登岩台 |
| 22 | Ancient World：大岛走左路到绿封印 Plasma Spear 塔，跨外部管道 |
| 23 | Ancient World：实验室之前沿台到 Deep Star Lizard，再回头取带箱子的屋顶 |
| 24 | Ancient World：Scrap Yard 直走再左转到 Silver Bell of Frost 宝箱，爬塔左侧 |
| 25 | Castle：翼坛红光走廊，封印拱门之前左进圆洞落机械坑；限时升降机→坡道→红管→东南平台，东墙三根高管背后 |
| 26 | Castle：吧台后宝箱附近，进入吧台区域的角落房 |
| 27 | Castle：控制台紧邻右侧的隐藏墙 |
| 28 | Castle：Halls of Disrepair 到红管房，水槽旁支房，废机械背后 |
| 29 | Record of Sin：Stalker 十字路爬黑根，风冲到有浅色石座的橙色高台 |
| 30 | Verdant：陵墓台阶左侧带屋顶井，落井后风冲进洞 |
| 31 | Verdant：Cliff Edge 石门洞出口，向左风冲到三条狭缝窗外 |
| 32 | Verdant：Cliff Edge 断桥右侧落到下方贴墙平台 |
| 33 | Verdant：断桥下残骸处跳向对面树上的石座 |
| 34 | Verdant：Lakeside 近处断桥跳树枝，绕树干风冲进树洞，经过烤肉后到洞深处 |
| 35 | Forgotten：击败 Husipo 取 Tarnished Cell Key，离她房间后开左侧牢房 |
| 36 | Forgotten：红洞风冲过隙，上坡到转弯，交互左侧假墙 |
| 37 | Forgotten：火盆右岔，过第一拱后用 Rusted Cell Key 开第一间右牢房 |
| 38 | Rotting：Obmuer 搁浅沉船对面洞口取右岔，落空心树底；面对 Decaying Great Tree 水晶，交互紧邻左侧假岩壁 |
| 39 | Rotting：初见腐水湖处沿崖树枝下攀，风冲到对面凹台 |
| 40 | Rotting：神殿内洞口向前右跳石桥 |
| 41 | Rotting：Crumbling Fortress 走右上坡，向左跨入口到石墙背后平台 |
| 42 | Garden：屋外面对 Stone Hut 蓝水晶，右门柱根部地上 |
| 43 | Neasied：五枚 Wind Gem，从 Mossy Golem 山脊飞 Star Lizard 小岛，再飞有烟囱的下一岛 |
| 44 | Obmuer：翼坛左阶，Cestus 上勾到屋顶上第一冠饰石座；沿建筑外沿风冲到棕榈岩 |
| 45 | Obmuer：回翼坛屋顶，从另一边外沿到起跳岩，Cestus 上勾＋风冲至塔顶 |
| 46 | Obmuer：第四冠饰宝箱之后到岛边，Cestus 上勾＋风冲到棕榈旁岩石 |
| 47 | Rotting 入口：沉船对面洞，十字路取左，开三骷髅对面秘密门 |
| 48 | Obmuer 地下 Jigeki Temple：四冠饰配对开地板，落下；食物凹室旁假墙，绿色铁栏窗下石座 |
| 49 | Verdant：有铁栏窗的房间，Agate Link Charm 宝箱前右方秘密门，巨石旁 |
| 50 | Underworld：Tower 活门下路线，开雕像对面假墙；Thorny Gape 通道之前低石座 |

## 奥西：十种数据模块、升级与实验

实验室位于 Ancient World — Ossi’s Lab。首次交谈取得 **Orange Ocre Seal Breaker**，用它打开橙色封印再从控制台拾模块。每种模块只对应一组可升级武器，交了某种不等于交齐十种。[S1：§5.1 / Ossi’s Data Module Upgrades；A1：`ScientistUpgrades/WeaponUpgradeUnlock_*_Item`]

| 模块（英文对照） | 拾取路线 | 每次升级古币 |
| --- | --- | --- |
| 神圣 Holy | Cemetery Precipice 沿石路过破墓棚，在圆墓碑右侧墙开橙印，检查控制台 | 8 |
| 魔法 Magic | Sacred Cistern 跨水到火把拱门；双火盆与缠根石柱之间矮墙橙印，进去取控制台 | 7 |
| 上古 Ancient | Tower 翼坛过 Wourha 书房，远阶上 Manticore/Storm Gem 阳台，进镶金双门；白卵石台旁暗墙橙印 | 6 |
| 黑暗 Dark | Deimpo — Crumbling Stairwell 东拱进高墓室，跨隙到蓝光祭坛，开橙印取控制台 | 7 |
| 高科技 High Tech | 第五风息宝石洞向东五冲进塔下破口取 Wave Gun，落阳台，开控制台房橙印 | 9 |
| 希拉苏 Siraatsu’s | Castle 二楼红管路线，倾斜风管至高门，过 Besom Cutter，沿圆走道取水槽右拱，开面板橙印 | 7 |
| 异界 Otherworldly | Record of Sin 二层升降机树藤回程；蒸蛤12左侧砖墙 C 形橙印，开后取模块 | 9 |
| 阿布拉昂家族 House Abraon | Verdant Cliff Edge 石门洞往回、悬崖假墙 Ancient Yellow Bottle 宝箱路线；对面蒸蛤14平台建筑外墙橙印（靠近翼坛） | 7 |
| 普通 Common（资产114） | Forgotten：火盆右岔，Rusted Cell Key 开左牢房，再以橙破印器开控制台 | 5 |
| 一般 Mundane（资产107） | Rotting — Crumbling Fortress：面向水晶，左侧浅色植物旁橙印；进入后检查控制台右侧 | 5 |

**中文易混**：A1 把 Common 对应 `WeaponUpgradeUnlock_10_Item` 译为“普通”，Mundane 对应 `WeaponUpgradeUnlock_7_Item` 译为“一般”；不得因英文词义把两个模块合并或对换。

交齐十种后，离开区域、休息再回实验室，进室内触发 **Strange Explorer**；击败后取 Explorer’s Cudgel，完成 `Wise Work`，在室外奥西旁用镜取奥西遗物。指南某段把交十种直接写作 Wise Work，成就段要求“return to see the result”；稳妥完成判定应覆盖返回与战斗。[S1：§12.8 / NPC Quests & Mementos / Achievements — Part 2]

武器升级：先交对应模块，再把武器练到 MAX，到实验室内终端选择武器并支付表中费用；**加吉魔法锅可在 MAX 前升级**，魔典代码武器不计。`Perfected Weaponry` 要实际购买 63 次主武器升级，十模块交付不替代这 63 次购买。每次购买使计数加一。[S1：Ossi’s Data Module Upgrades / Achievements — Part 3]

## 沃尔哈：图鉴研究、六本失书

位置：Tower of Knowledge 的 Wing Altar 走廊侧书房。从 Foyer 升降机到翼坛，进书房交谈、汇报图鉴；不要只在菜单里看百分比而漏掉汇报和奖励领取。[S1：§3.4 / NPC Quests & Mementos]

| 汇报研究进度 | 奖励 |
| --- | --- |
| 25% | 《龙族史》The History of Dragons，六本失书之一 |
| 50% | Epha Dagger（Absolute，倍率0.8，慢速，15秒充能，施加 Heavy） |
| 75% | 撕裂利爪 Ripping Talon |
| 100% | 奢华沙漏 Extravagant Hourglass（角色与武器经验 +50%）、`A Lifetime’s Work` |

100% 汇报后在书房用镜取沃尔哈遗物。图鉴第121条 Soul of Sipeha **不列入她的任务要求**，不会形成“先要审判剑才能取最后遗物”的循环。图鉴总表编号1–188，任务精确百分比计算公式、注册条目是看到还是击杀触发，在现有文字与 A1/A2 中未确定；应以实际图鉴和沃尔哈的汇报结果确认。特别补查第二阶段女王120、Bone Machine77和庭院苏醒后的182–187。[S1：Final 100% Checklist / Bestiary / §11.4]

下表收录 S1 `Unique Enemy Locations` 的全部特殊路线，供100%研究补漏；常规怪随各区域主线检查图鉴。怪物英文名是原始识别名。

| 图鉴 | 特殊敌人 | 寻找 / 激活办法 |
| --- | --- | --- |
| 9 | Mimic | Neasied 港口中央塔底宝箱 |
| 12 | Grave Guardian | 墓室背面破墙跳入拉杆，再绕正面下楼 |
| 13 | Mossy Golem | 起始海滩上方山脊，中间土丘攻击三次 |
| 14 | White Tree Guardian | 首个地下城右側两鼠虫两森林眼灌木后假墙；先三把、再两把三叉戟钥匙开内门 |
| 15 | Forgotten Sentinel | Deimpo 屋顶火盆跨到 Umbada’s Islet，商店桥上 |
| 32 | Homopiscium Priest | 从内部打开路线后重返 Obmuer 屋顶 |
| 33 | Rotten Thorny Gape | 皇家卫士积水洞，上干地坡道之前右侧秘密门 |
| 34 | Flesh Gargoyle | 厄玛洞上方，缠布尖石旁 |
| 35 | Treacherous Sea Prince | 交厄玛50蛋，离开再返 |
| 46 | Iron Star Lizard | Tower 中层烛光环绕的平台，从高处落下 |
| 54 | Docile Gargoyle | Tower 翼坛餐盘左边书旁单片眼镜石像，连续攻击唤醒 |
| 55 | Bones of Archivist Inha | Tower 活门上方回头风冲到陶罐之间秘密门 |
| 56 | Brass Drilling Unit | 飞行蘑菇化石飞到 Tower 屋顶大钟下房間 |
| 68 | Wandering Stalker | Deimpo 受伤骑士补给箱下方，Grave Star Lizard 附近 |
| 69 | Ujji’s Reanimated Corpse | 取 Knights Expedition Chest Key 后回 Puwema’s Rest Room 上方烛光桥 |
| 73 | Noble Sentinel | Deimpo 入口升降机，四次风冲沿左崖绕到东侧屋顶 |
| 74 | Bound Spiker | 蜘蛛洞石柱完全升起时进左洞，乘柱下到祭坛 |
| 75 | Wodaso’s Temple Keeper | Strange Stone Block 投入菱形门旁三个方槽，每槽紫焰表示命中 |
| 76 | Metallic Pus Bag | 卵18高拱门回头，跨石柱到银色水池 |
| 77 | Bone Machine | Puwema’s Rest Room 用飞行蘑菇化石飞到飞船，进破圆窗 |
| 92 | Raging Star Lizard | Castle 桥左侧 Sepiicanis 崖上攀，或上层鱼池落下 |
| 96 | King Upobna | Ancient World 上层鱼池，两张鱼人海报之间秘密门 |
| 97 | Strange Explorer | 奥西交十模块，离开、休息、返实验室 |
| 98 | Arch Sepiicanis | Shock Rifle 地堡带肋管道处落下，餐盘箱堆后的秘密门 |
| 99 | Furtive Nautigallus | Scrap Yard 水晶附近，废机器堆旁崖壁上攀 |
| 100 | Aureate Ratty Bug | Ancient World 最初入口上方高崖 |
| 120 | Enraged Queen Siraatsu | 真圣剑 Akunra 或审判剑参与女王战，进入第二阶段 |
| 121 | Soul of Sipeha | 审判剑击败两阶段女王之后；供结局三四，沃尔哈研究不要求 |
| 122 | Albino Bookbug | Castle 餐桌角门用 Cups 破印器，攻击箱边书本 |
| 123 | Gilded Pus Bag | Castle 上层，Drilling Units 与控制台宝箱对面的秘密门 |
| 124 | Cosmic Bones | Castle 积水废料场第二次落下后，向右跨空平台开假墙 |
| 130 | Stygian Barnacle | Deimpo 去加吉楼梯第一平台假墙，Sipeha 雕像对面坑缘 |
| 134 | Obsidian Golem | Crimson Grotto 跨红水，过鱼盘沿洞到蜡烛 |
| 135 | Sparkle Bug | 从 Black Skeletal Gunner 所在粗树根右边落入牢房，无需钥匙 |
| 136 | Scarlet Mimic | Tower–Deimpo 桥跳屋顶破开的圆塔，铁栏窗旁地板落下 |
| 142 | Black Skeletal Witch Husipo | Forgotten，留她召唤 Cursed Skull，先击败骷髅再杀女巫，避免漏召唤怪条目 |
| 144–145 | Yuumed / Woyeki | Rotting 取得 Blood Angel Josami Key，开 Forgotten 两红火盆间内红门，击败两天使 |
| 151 | Ghost Coelacanth | Verdant 湖中发蓝光的鱼 |
| 152 | Huge Rotting Bat | 四枚 Dark Triangular Slate 插齐，进入蛇雕像房 |
| 153–154 | Usunha / Wujomiod | 四镜片路线解除八个 Sipeha 符印，回 Temple Puwema 八火把门 |
| 155 | Vespula Ungulacrita | Verdant 中央断桥崖侧 |
| 162 | Depraved Mass of Charred Flesh | 粉色污水旁圆栅栏，下水道第一大房间 |
| 163 | Rotting Eye | 青绿色龟开关洞东壁秘密门，Jigeki’s Lens 可显现 |
| 164 | Jejano The Forgotten | 中岛遗迹，用投掷物击钟开门 |
| 165 | Gigantic Serf | 腐湖左侧废墟处下水；击败后检查口内骨架取 Jigeki Key Middle |
| 171 | Irdunuub / Muagyo’s Congregation | Jigeki 三钥匙片插入雕门，击败教团后交谈 |
| 180 | Raw Glaucusion | Record 左侧 Stalker 洞过破墙，蓝根左边秘密面板 |
| 187 | Epha Mimic | 庭院五钥匙唤醒后，去原先起跳找 Ojjama 的石屋开箱 |

庭院182–186依次为 Living Stone Skeleton、Chilopoda、Homopiscium、Spider、Crawler；五钥匙喷泉苏醒后全部出现，均弱 Impact。第188条 Ojjama 在五钥匙之前就可战斗。[S1：Bestiary — Verdant to Garden — Part 2]

六本失书是沃尔哈奖励的延伸，但不是八遗物交付替代品。在 Budaen 附近图书馆长桌读黄色 Missing Books 提示，把书按罗马数字归位；若库存缺书，先检查门槽并回收。六书齐后进 Rare Artifact Storage，石像取 Crushing Lance，右边推车取 Wodaso’s Embrace，后者用于 Record of Sin 四神书谜题。[S1：Lost Books]

| 书架槽 | 书 | 来源 |
| --- | --- | --- |
| I | The Great Work IV — Rubedo | Neasied 卵1旁洞，中央 Strange Stone Block 柱右侧祭坛 |
| II | The History of Dragons | 沃尔哈研究25%奖励 |
| III | Dams and Weirs | Tower Stairwell 升上后第一左转至翼坛，翼坛旁书架底层 |
| IV | Upim’s Fairy Tales | Obmuer 沉船对面洞，空心树下降中风冲到上环台，过 Putrid Chicket 至餐盘与骨架 |
| V | The Old Ones Beyond | 击败 Tower 的 Bones of Archivist Inha 后 |
| VI | Koko’s Sapphic Adventure | 进入沃尔哈书房左侧桌 |

## 乌姆巴达：五鸭、商店、失货与小能量电池

在水晶选 Shop 进入 Umbada 的商店，用古币交易；五鸭按石、银、金、机械、上古石鸭的进度顺序交付。**拾到鸭子后还须实际交付**；完成五鸭是 `A Fine Collection`。[S1：Mementos & Shop Progression]

| 鸭子 | 获得办法 | 店铺新增关键内容 |
| --- | --- | --- |
| 石鸭 | Endu Shrine 击败 Shrine Guardian，拾取掉落 | Cestus20币；一鸭库存有 Elixer4、Orda Bud10、Diamond Blade25、Spiked Buckler33等 |
| 银鸭 | 击败 Dagoom the Sea King，拾取掉落 | 二鸭：紫水晶三叉戟钥匙15、Lantern22、Large Elixer7、Occult Warhammer30、Silver Bangle35等 |
| 金鸭 | Forbidden Archives 击败 The Necronomicon，拾取掉落 | 三鸭：小型能量电池35、Grand Elixer13、Heavy Rifle40、Plasma Sword35、Berserker’s Brew12 |
| 机械鸭 | Ancient Besom Cutter 死后，**交互红灯下停机机器** | 四鸭：Rejuvenating Water25、Spirit Oil15，收集定位护符条件见下 |
| 上古石鸭 | Strange Voices 累计10骷髅奖励 | 五鸭成就；独立第五档完整库存现有文字未列明 |

Spirit Oil 四鸭才解锁。小型能量电池是三鸭后一次性35古币购买，需从商店实际买到；不属于野外拾取点。所有升级合计为一个完整能量电池、五个野外小电池、一个商店小电池，最终四能量条。[S1：Umbada’s Small Energy Cell / Energy Cell Locations]

收集定位：持有第二视界面具并交四鸭后，六个护符每个20古币；装备面具并装相应护符才显示附近目标。卵形、美食、数据护符还分别要求遇见 Erma、Gagi、Ossi；星形要求拾过 Star Lizard 宝物；宝藏标未开箱，头骨标附近银骷髅。来源的银骷髅段建议交上古石鸭后查看头骨护符，完整清单却写四鸭门槛，故应以实际商店出现情况为准。[S1：Final 100% Checklist / Silver Skull Locations — 1–30；A1：RuneVisionAccessory/Charms]

累计在 Umbada’s Trading Outpost 消费1000古币完成 `Let’s Make a Deal`，随后与乌姆巴达交谈拿 **Umbada’s Lost Merchandise Key**。来源称累计消费，不是同时携带1000币；具体是否计全部水晶商店购买需实测。该钥匙开两个亮黄色箱。[S1：Umbada’s Lost Merchandise]

| 黄箱 | 路线 | 奖励 |
| --- | --- | --- |
| Neasied 营地北侧封板井 | 打破井口木板落入，井底通 Verdant，风冲到黄色箱平台 | Stone Duck Smasher |
| Umbada’s Islet 高草台 | 从 Deimpo 屋顶长距离跨岛，建议 Akunra；Familiar Location 水晶走洞，首箱取 Lilly/Ginger Pendant，继续上攀至草台黄箱 | Mr Quackers 投掷武器 |

另一个钥匙 **Umbada’s Trading Outpost Key** 是岛桥 Forgotten Sentinel 掉落，只开木制商店门；不要与失货钥匙混用。岛后侧墙坐骷髅与橙蘑菇旁可取骷髅40。[S1：§13.3 / Umbada’s Lost Merchandise]

## 石化庭院五钥匙与 Strange Voices

进入：在任意已激活 Wing Altar 选目的地；星空出现、传送尚未完成时，**走出石平台外缘**进入 Petrified Garden。沿石像到 Stone Hut 保存，并激活对面翼坛。[S1：§11.1]

| 三叉戟钥匙 | 来源 | 喷泉对应雕像 |
| --- | --- | --- |
| 蓝宝石 Sapphire | Obmuer 第一批积水房，门/升降机用后回收 | Pus Bag |
| 祖母绿 Emerald | Obmuer 第三风息之前骷髅平台，机关用后回收 | Giant Bat |
| 红宝石 Ruby | 普通 Trident 武器练到Lv.5破碎，释放钥匙；并非“坚固的三叉戟” | Homopiscium |
| 紫水晶 Amethyst | 交二鸭后乌姆巴达15古币购买 | Ratty Bug |
| 缟玛瑙 Onyx | Garden 的 Lost King Ojjama 战后靠近尸身取 | Ungulacrita |

找 Ojjama：西北石屋面向水上四青灯圆台，从雕刻栏杆起跳四次风冲；只有三冲时用 Cestus 上勾增加起跳高度。击败王取缟玛瑙。五钥匙按表插喷泉，石屋门开启、石敌苏醒，完成 `Living Stone`。回收得到的是 **Hollow Trident Keys**（空洞钥匙），不会替代原有钥匙状态；不能把回收前插入或库存“空洞钥匙”当作谜题尚未做。[S1：§11.1；A1：TridentKey_Consumed_Data]

四镜片来源：Peha 交谈→Puwema；Deimpo 屋顶 Noble Sentinel 取 Teal Green Seal Breaker，跨南侧三岛开圆屋箱→Wodaso；Rotting Crumbling Fortress 上坡神殿中央破雕像下箱→Sipeha；Obmuer 地下 Jigeki 神殿，三钥片开门、打教团并交谈→Jigeki。镜片放库存、面具戴上，作用自动生效。[S1：The Four God Lenses]

通往 Jigeki 的四冠饰：Obmuer 翼坛左阶右栏用 Cestus 登蓝石座；再跨卵石台到方塔凹拱旁草岛海侧石；过 Homopiscium 取低崖石台冠饰；从雕像台点火盆下看两棕榈，经低岩跨远岛取第四冠饰。面对四雕像，从左到右放 **红白白 / 白红白 / 白白白 / 白红红**。光束汇聚后落方地板，食物凹室旁假墙有卵48；雕门中央金菱形插 Jigeki Top/Middle/Bottom 三片。Top 在 Deimpo 蜘蛛洞升降柱底祭坛、Middle 在 Gigantic Serf 口内骨架、Bottom 在 Castle 桥下洞。教团战后和 Irdunuub 交谈取镜片。[S1：§11.2–11.3]

五钥匙苏醒后，带四镜片和面具，攻击并击败四尊戴冠鱼人，再交互每尊留下的标记：弧形台阶旁两尊，Stone Hut 亭后一尊，出口阶梯前右侧一尊。四标记齐后爬亭中双火盆间，从圆地板落下，过绿传送台进入洞，洞出口旁假墙有骷髅38；到 Strange Voices 的门交骷髅。[S1：§11.4]

| 累计骷髅 | 奖励与作用 |
| --- | --- |
| 10 | 上古石鸭，交乌姆巴达完成五鸭 |
| 20 | 鱼类化石，所有状态抗性+15%、幸运+25 |
| 30 | 飞行蘑菇化石，`Oh the Places You’ll Go`；装备后跳起，空中按住跳跃上升，约34秒充能 |
| 40 | 海葵化石，掉进危险水域时保护 |
| 50 | Sonic Crystal Fossil，移动速度翻倍 |
| 69 | 门开启；若未开，休息再返。右边电视上拾鸽子化石，可去任意访问过的水晶 |

69之后仍须沿电视红线到圈内站定，约三分钟完成 **The Call From Beyond** 仪式。仪式后审判剑打两阶段女王和西佩哈灵魂，交互选择 **Eat** 才是结局四。做过仪式后仍可选择 **Banish** 看结局三；仪式前 Banish 自动触发。推荐先完成结局三再做69仪式，可减少选项误操作。[S1：§13.6–13.7 / Silver Skull Locations]

### 69 枚银蚀头骨逐枚路线

下表全部据 S1 `Silver Skull Locations — 1–30 / 31–53 / 54–69`，编号为攻略编号。1–38可先选容易的凑30，不要求先取满1–30；41之后大多需要飞行蘑菇化石，39–40可用 Akunra/化石补距离。高台风冲前先落稳补次数。

| 头骨 | 区域与路线 |
| --- | --- |
| 1 | Obmuer Prison Corridor：三冲跨隙后 Piercing Needle 高箱房秘密墙，Cestus 上勾取通道高处 |
| 2 | Obmuer 皇家卫士下降楼梯前，红宝石跪像上方，Cestus＋两冲登台 |
| 3 | 海王 Lift Room：留在下方把升降机送上，走井底取平台下头骨 |
| 4 | Obmuer 地表出口翼坛，上灯塔石像附近高台，左转落下沿崖 |
| 5 | Tower 活门地下：曲石管登三石像上沿；或活门室楼梯回头跨秘密墙，穿后房落地板，左雕像背后 |
| 6 | Tower Wing Altar：Docile Gargoyle 附近，往翼坛下看，落到小台 |
| 7 | Tower 室外往 Skull Rod 的最后屋顶坡道底 |
| 8 | Tower 屋顶面向 Deimpo，落下风冲到桥 Tower 端拱门正上方平台 |
| 9 | Deimpo 入口，屋顶路线经过的窗外沿 |
| 10 | Deimpo 屋顶下方断石柱顶 |
| 11 | Deimpo 屋顶跳到桥拱，按陵墓端起第二座拱 |
| 12 | Wodaso 第二小岛烟囱顶，高岩起跳Cestus＋四冲；三冲可用Pandora冲刺延伸或晚回 |
| 13 | Deimpo 入口竖井，卵附近下降前角落假墙 |
| 14 | 第四风息大房间底，带宝石蝙蝠雕像旁假墙，后方棺木 |
| 15 | 加吉厨房背后高架，Cestus 登高看大开口罐内 |
| 16 | 双恶魔首领房，Cestus 登中央棺木检查内部 |
| 17 | Ventilation Shaft 第二长落，骨架平台所面向秘密门 |
| 18 | Ancient World 翼坛侧电塔，电房破口跨邻楼屋顶，再跨电站顶部 |
| 19 | 18之后跳管道，Cestus 回窄崖台，面板上 |
| 20 | Raging Star Lizard 旁带宝石雕像，Cestus 登高再风冲高崖 |
| 21 | Castle 桥方向电站，首领后电房破口登屋顶 |
| 22 | High Tech Data Module 阳台起跳到 Ancient World 入口上方悬崖 |
| 23 | Record 入口，屋顶洞在右手，过细高树到沟边，Cestus＋五冲穿隙到右方叶台，后方坐骨架 |
| 24 | Castle 餐厅储藏，Albino Bookbug 附近高金属圆桶上 |
| 25 | Castle 积水废料场北端，Cestus 爬大垃圾堆 |
| 26 | Tower 活门高假墙进入，下落后走低岔，监牢升降机下降第三环退出 |
| 27 | Forgotten 前置 Josami Warden 上房，Cestus 进头上大孔，前方祭坛背后 |
| 28 | 同上房，风冲到深处蛇像顶部 |
| 29 | 同上房，背向监牢深路，风冲到食物旁小台 |
| 30 | Rusted Cell Key 上层升降机出口，风冲火盆边缘，顶面外沿下侧 |
| 31 | Underworld 长升降机近顶，从顶向下数第二环，废石中 |
| 32 | Rotting Crumbling Fortress 右上神殿路，顶左跨回卵41废拱台，左墙隙 |
| 33 | Deimpo 翼坛大阶，Jade 宝库低一层假墙到 Verdant，Josami Warden 旁 Sipeha 像下枝 |
| 34 | Temple Puwema 上路往下看苔分叉树枝，落到岔口坐骨架 |
| 35 | 从34树枝往下薄台，贴桥墙暗石凹处 |
| 36 | 回34树枝朝枝尖，下左两橙火之间断柱，落白岩取顶端 |
| 37 | 四镜片解除八Sipeha封印后 Temple Puwema，Akunra 锻造祭坛旁 |
| 38 | Garden 四镜片通路下，头骨门旁低洞出口假墙后石棺台 |
| 39 | Obmuer 1号头骨假墙洞继续过箱后门，落食物台，从对面柱起跳远台，化石/Akunra |
| 40 | Umbada’s Islet，商店外墙背后坐骨架与蘑菇旁 |
| 41 | Tower Skull Rod 房外，飞上屋顶、破屋沿，补充再升钟楼顶 |
| 42 | Neasied Endu Shrine 屋顶 |
| 43 | Neasied 港口翼坛旁金字塔顶；Akunra 可从 Tower–Deimpo 桥顶起跳 |
| 44 | Wodaso’s Lens 圆屋屋顶，岛链远端 |
| 45 | Deimpo 第四风息大房间高台 |
| 46 | 大风管横越途中向上看，从高开口飞入 |
| 47 | Ossi 上方巨大空心树桩，飞到树桩顶再落内部 |
| 48 | Ancient World 最初可开传送洞之后返回入口小岛，飞建筑屋顶 |
| 49 | Ancient World 靠翼坛电站旁高崖 |
| 50 | 同电站入口外上升电缆，沿线到末端结构顶 |
| 51 | 第五风息洞内，石座正上方屋顶孔，飞进去 |
| 52 | 同洞外飞邻楼屋顶，再飞风息洞顶部 |
| 53 | Shock Rifle 地堡，宝箱之前传送带房的高架 |
| 54 | 从 Ancient World 看 Castle，外墙右上屋顶（东侧） |
| 55 | Castle 同屋顶另一边（西侧） |
| 56 | Castle Foyer，逐层上平台，到最后平台上方天花沿 |
| 57 | Castle 垃圾房，从悬浮平台到垃圾堆后上沿 |
| 58 | Forgotten Husipo 圆战斗室柱顶 |
| 59 | Underworld 蓝石 Velvet 宝库入口正上方沿墙高台 |
| 60 | Rotting Decaying Great Tree 根旁右墙飞上，沿台到右火把，再左转跨落差到方石块 |
| 61 | 60向右，跨至三圆栏窗上岩台，红色扁岩顶 |
| 62 | Crumbling Fortress 右路过 Lost Sentinels，顶左转，再跨回斜拱旁墙隙，橙岩间往下看 |
| 63 | 62飞到绿灯拱边山脊，跨到带刺壳独岩，过浅色植物沿粗根与岩墙之间到蘑菇圈 |
| 64 | Verdant Cliff Edge 家族模块凹室正上方平台 |
| 65 | Sipeha 镜片神殿房正上方屋顶 |
| 66 | Garden 五钥匙喷泉中央高结构孔，落谜题上方柱顶；30化石后推荐第一站 |
| 67 | Record 最底层食物上方凸砖沿 |
| 68 | Herald 战后，竞技场正上方粗青根 |
| 69 | Record 四层去 Verdant 通道上沿，首领升降机路外 |

## 全部编号餐点的位置附录

这里覆盖 S1 `Meals & Meal Tickets — Parts 1–8` 的107个编号食物地点。烤禽＝Roasted Poultry（25），烤肉＝Broiled Meat（22），烤鱼＝Grilled Fish（22），蒸蛤＝Steamed Clams（20），龙虾＝Baked Lobster（18）。已明确无券的9处写“无券”；只写食物而未明确券属性的条目写“券待核对”。其余带盖盘需要吃后拾券。全部107处已经编号去重，至尊披萨六份在加吉奖励表，不在这107之内。

食物效果：烤禽每份最大生命+4，烤肉基础伤害+0.75，烤鱼幸运+1及通常状态抗性+2%；S2 对实际面板补充 Magic Rot 抗性只+1%、伤害抗性不增加。蒸蛤首次攻击速度约+3.7%、后续增量递减，龙虾首次魔法速率约+6.1%、后续递减。[S1：Permanent Upgrades；S2：Meeting Chef Gagi]

| 餐点 | 区域 / 路线 |
| --- | --- |
| 烤禽1 | Neasied 地下城入口，Knight’s Encampment 门右侧灌木秘密门 |
| 烤肉1 | Neasied 地下城底层钥匙大厅，楼梯旁骨架指向秘密门 |
| 烤鱼1 | Neasied 到 Endu Shrine 桥之前，坐骷髅指向秘密门 |
| 蒸蛤1 | 带 Endu 回初始海滩，沿右岸风冲到盘 |
| 烤肉2 | 营地北阶起跳，越过水晶到台 |
| 烤禽2 | 地下城入口上方崖跨隙，到废屋中层平台 |
| 烤禽3 | 墓园路线高阶跳向洞 |
| 烤禽4 | 两次风冲至铁门右侧废屋，中层灌木 |
| 烤肉3 | 第一信标断阶，向西跨石柱到营火 |
| 烤鱼2 | Obmuer 四石板使用之前，正对神殿秘密门 |
| 烤肉4 | Sacred Cistern 分出的黑暗神殿，隐藏墙后 |
| 烤鱼3 | 离开黑暗神殿隐藏室，落下后沿路到上平台 |
| 烤肉5 | Dagoom Lift Room，水晶左侧秘密门 |
| 烤禽5 | 升降机半途风冲出开口，到两把三叉戟钥匙门 |
| 烤禽6 | Obmuer 地表翼坛左转过灌木，角落秘密门 |
| 烤禽7 | Obmuer 翼坛附近外崖下平台 |
| 烤鱼4 | 海王后 Neasied 港口翼坛加吉菜，拉港口捷径杆之前；券待核对 |
| 烤肉6 | 回营地附近灌木秘密室，用一把三叉戟钥匙开内门 |
| 烤肉7 | Tower 入口厅上方两尊张嘴石像，均射 Azure Torch 显凹室 |
| 烤禽8 | Tower III/VII 门上方，骷髅窗跳出，面向塔往左风冲进下一窗 |
| 烤禽9 | Tower Wing Altar 右边平台 |
| 烤禽10 | Forbidden Archives 上升路线，餐门槽放备用书，取餐后回收书 |
| 烤肉8 | Necronomicon 肉坡下书架后 |
| 龙虾1 | 酸清高层肉瘤，顶楼门风冲卵10，爬屋顶斜坡左走到树 |
| 烤鱼5 | Necronomicon 后清 Storm Gem 阳台旁肉瘤，进入房間 |
| 烤禽11 | Deimpo 屋顶右侧第三圆窗落下 |
| 龙虾2 | Tower–Deimpo 桥向左跨圆围墙落坑 |
| 烤禽12 | Deimpo 移动柱之后向上过埋伏蜈蚣，铁栏门前带盖盘，之后拉捷径杆 |
| 烤鱼6 | 同移动柱位置转右沿同层斜坡到橙洞 |
| 龙虾3 | Deimpo 宝石石像右墙秘密门 |
| 蒸蛤2 | Deimpo 蜘蛛洞移动石柱左侧秘密门 |
| 烤肉9 | 蓝灯石像右岔上蜡烛 |
| 烤肉10 | Poisoned Dirks 宝箱旁假墙 |
| 烤肉11 | 加吉厨房灶上；无券 |
| 烤鱼7 | 加吉厨房后螺旋楼梯底支柱后 |
| 烤禽13 | 第二风管落下后，低坑管旁岩墙秘密门 |
| 蒸蛤3 | Ancient World 室外拱门爬坡后回头看 |
| 烤肉12 | 连续跨岛之前左侧岩墙秘密门 |
| 烤禽14 | 主岛入口角房隐藏墙 |
| 蒸蛤4 | 主岛建筑爬上层，隐藏墙 |
| 龙虾4 | 大岛破印器房内隐藏墙 |
| 烤肉13 | Ossi 实验室对面建筑走升降机，出口右手 |
| 烤鱼8 | 实验室路线坑边肋纹升降机上层，骨架伸手所指面板，另有古币 |
| 烤鱼9 | 两骨架继电站下瓷砖道，High Performance Blades 箱沿栏到下弯管，再过斜箱到树与火盆 |
| 龙虾5 | 翼坛左传送→右道→洞外崖走道→升降机下→低处右岔，铁箱后落下 |
| 烤鱼10 | 龙虾5房蓝拱离开，右侧肋箱旁假面板 |
| 烤禽15 | Ossi 实验室东南五餐集群 |
| 烤肉14 | 同东南五餐集群 |
| 烤鱼11 | 同东南五餐集群 |
| 蒸蛤5 | 同东南五餐集群东南边缘 |
| 龙虾6 | 同东南五餐集群西边缘 |
| 烤禽16 | Scrap Yard 水晶平台西南边 |
| 蒸蛤6 | 19灯电塔外管上爬，蓝肋下方两火盆之间 |
| 龙虾7 | Scrap Yard 塔坡回头，经 Furtive Nautigallus 岩到巨树开假面板 |
| 蒸蛤7 | 大桥下祭坛紧右秘密门 |
| 龙虾8 | Castle 翼坛红厅，封印拱前左圆洞落机械坑，向前左风冲两大管弯之间红台 |
| 烤禽17 | Castle 楼上绿地毯门用 Wands，无盖宴席；无券 |
| 烤鱼12 | 同无盖宴席靠内；无券 |
| 烤肉15 | 同无盖宴席中间；无券 |
| 蒸蛤8 | 同无盖宴席较深处；无券 |
| 龙虾9 | 同无盖宴席末端；无券 |
| 蒸蛤9 | 废弃培养室高玻璃槽北岔，短红栅坡，铁栏边带盖盘 |
| 烤鱼13 | 携 Wodaso’s Lens 回 Deimpo Crumbling Stairwell，紫火把门后第一盘 |
| 蒸蛤10 | 同紫火把门后第二盘 |
| 蒸蛤11 | Record West Orb 路线，岩洞爬砖拱左转，锈铁栏旁 |
| 烤鱼14 | Record 三宝珠插齐，门后路上 |
| 烤肉16 | Record 第二升降机左转石桌，长书架右侧窄面板，隐藏房双盘左侧 |
| 龙虾10 | 同双盘房，木桶旁右侧盘 |
| 烤禽18 | Record 回第二层，爬树藤跨铁栅 |
| 蒸蛤12 | Record 第二层升降机，藤爬正前方书架顶 |
| 龙虾11 | Verdant 崖洞之后路中孔落下 |
| 烤禽19 | Cliff Edge 背向断桥，右坡跳向对面台 |
| 烤鱼15 | 完整桥下面平台，秘密门 |
| 烤肉17 | Cliff Edge 去升降机建筑，建筑背后 |
| 龙虾12 | Cliff Edge 暗洞深处进石门，内侧小房 |
| 蒸蛤13 | Cliff Edge 洞内宝箱紧右秘密门 |
| 蒸蛤14 | Cliff Edge 崖侧秘密墙宝箱回头，跨对面台 |
| 烤禽20 | Verdant Wing Altar 旁步道 |
| 烤鱼16 | Lakeside 沿左岸走尽头崖壁 |
| 烤肉18 | Lakeside 断桥跳枝，绕树干风冲树洞 |
| 蒸蛤15 | 断桥树枝下地面 |
| 烤肉19 | Forgotten 火焰柱右侧假墙 |
| 烤禽21 | Forgotten 卵35旁紧右秘密门 |
| 蒸蛤16 | Forgotten 火盆岔路左边暗洞到底 |
| 龙虾13 | 从蒸蛤16检查左侧牢房内假墙 |
| 蒸蛤17 | Underworld Crimson Grotto 水晶右转崖边巨石，沿左凸壁风冲后转左小台 |
| 烤鱼18 | Crimson Grotto 水晶跨洞，攀上出口再跳火把台 |
| 龙虾14 | Underworld 假墙后斜坡滑到半途，再冲对面台 |
| 烤禽22 | Obmuer 沉船对面空心树下降，风冲到点火骨架台；Upim’s Fairy Tales 旁 |
| 烤鱼19 | Rotting 水晶前右上坡，高地末端火把 |
| 烤肉20 | Rotting 入口分路宝箱背后假墙 |
| 蒸蛤18 | 腐水湖下降，绕前左废屋背后 |
| 龙虾15 | Rotting Wing Altar 基座下假墙 |
| 烤禽23 | Crumbling Fortress 左岔到铁门，门右绿开关与柱之间假墙 |
| 烤鱼17 | Obmuer 四冠饰雕像解开地板后落坑 |
| 烤肉21 | Garden 长厅左侧紫色假墙后三餐房，戴面具 |
| 烤禽24 | 同三餐房 |
| 烤鱼20 | 同三餐房 |
| 烤鱼21 | 厄玛交卵奖励；具体门槛未知，无券 |
| 蒸蛤19 | 厄玛交卵奖励；具体门槛未知，无券 |
| 龙虾16 | 厄玛交卵奖励；具体门槛未知，无券 |
| 烤禽25 | Ancient World Plasma Spear 塔二层，经大管跨高处隐藏楼，化石/Akunra；券待核对 |
| 烤肉22 | 同高楼五餐排；券待核对 |
| 烤鱼22 | 同高楼五餐排；券待核对 |
| 龙虾17 | 同高楼五餐排；券待核对 |
| 蒸蛤20 | 同高楼五餐排；券待核对 |
| 龙虾18 | Akunra 回 Obmuer 第三风息亭，跨祭坛背后 Gold Nautilus Crown 棺，再到水边火把 |

## 实现建议与未确认事项

- 八件遗物、四项链、十模块、五鸭、五钥匙、50蛋、69骷髅都应分开“拾到”“累计交付”“奖励已取”“后续首领/灵魂交互”。库存物品消失可能是交付、插槽或消费，不能单凭不在背包判定完成。
- 加吉每10券、厄玛12/34/50蛋、沃尔哈25/50/75/100研究、Strange Voices10/20/30/40/50/69均应有独立目标与已领取奖励提示。69骷髅不等于仪式或Eat结局完成。
- 目前所有路线是攻略证据、名称是资产证据；不存在本次实机目标确认或阶段完成证据。坐标、镜子有效半径、具体对话旗标、真实累计计数的存档字段仍未核对。
- 厄玛三份食物各自的交付门槛、全部散餐/餐券总数、港口加吉菜和Ancient高楼菜是否给券、定位护符的精确库存触发、消费1000是否统计全部水晶购买，均应显示未知而非推断完成。
- Wourha 的图鉴注册规则及任务百分比公式需原生读数或实测；不能用188条表的资产存在代替图鉴研究100%。

这些未确认项不影响提供全部位置指引；它们影响自动完成判定和实机验收，需要保留为下一步验证目标。
