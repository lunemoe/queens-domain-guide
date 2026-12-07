# 后期路线核查：主线、镜片、神像与四结局

日期：2026-12-08。适用目标：Queen's Domain v1.01.07，QueensGuide 的可执行中文路线。本文是原创摘要，不是实机验收记录。编写时读取了 AGENTS.md、通关验收账本、现有 phases.lua、缓存 Steam 全攻略及本地资产名称表；没有修改 Lua、安装模组或存档。

## 来源与可信边界

- [S1：Digitol 的完整 Steam 攻略](https://steamcommunity.com/sharedfiles/filedetails?id=3834454334)：缓存完整正文，作者称从自己的通关整理；具体地标、方向与顺序主要来自正文第 5–13 章及 NPC / Skulls 章节。属于玩家第一手攻略，不是开发者说明。
- [S2：Jigeki 镜片专门攻略](https://steamcommunity.com/sharedfiles/filedetails?id=3832277126)：独立玩家给出三钥匙位置、四石冠顺序；评论补充启动陵墓移动柱的拉杆。
- [S3：Ending 1 后推进讨论](https://steamcommunity.com/app/1799840/discussions/0/563672718158875116)：玩家逐步解释腐烂洞穴→西佩哈镜片、陵墓隐藏柱→吉格基上钥匙、奥布穆尔石冠门。
- [S4：八座 Sipeha 神像讨论](https://steamcommunity.com/app/1799840/discussions/0/563672611395025081)：独立验证腐烂泉后神像和三钥匙来源。
- [S5：仪式与第四结局讨论](https://steamcommunity.com/app/1799840/discussions/0/563672356459134001)：69 骷髅开门后需再走第三结局战斗。
- [S6：v1.01.07 数据参考——四结局](https://queensdomain.wikitactics.com/guides/endings/)：作者称直接从该版本游戏文件读取，提供隐藏 sword meter、实体 ID 与前置关系；数值机制尚未在本地反编译控制流核实，不能把该网页当成本地实测。
- [S7：v1.01.07 数据参考——主线](https://queensdomain.wikitactics.com/guides/walkthrough/)：可用于将文字路线的物品、首领、门对应到地图实体。
- [S8：v1.01.07 数据参考——69 骷髅](https://queensdomain.wikitactics.com/silver-skulls/)：各骷髅地图实体、附近存档点和高度。它的编号与 S1 的行走顺序编号不同，不能直接互换。
- [S9：结局要求玩家讨论](https://steamcommunity.com/app/1799840/discussions/0/563672611395041280)：搜索读到玩家对“最后一击 / 多数伤害必须来自结局剑”的争议；全文 extract 失败，作为线索，数值结论以 S6 和未来本地核查为准。

S6/S7/S8 的 [About 页面](https://queensdomain.wikitactics.com/about/) 说明它是独立参考，AI 工具参与整理，计算不代表实际游玩测试；因此该站的数值和实体定位应视为待本地核查的数据线索，不能覆盖与第一手玩家路线的分歧。

本地资产的直接证据在 docs/runtime-assets.json 与 debug/phase-asset-names.json、audit-asset-names.json、extra-asset-names.json。它们能确认物品、实体类及事件名称存在；单靠名称不能确认机关激活、通关或完整条件。新网页缓存放在 debug/late-*.json，供实施者重读来源；本文件只保留摘要。

## 必须纠正的现有任务描述

| 当前阶段 | 核查结果 | 实现建议 |
| --- | --- | --- |
| jigeki-upper-key | 上钥匙在陵墓蜘蛛洞的移动石柱内；不是遗忘地牢深处。S1 §11.2、S2、S3 一致。 | 移到陵墓回访，拆成启柱→进入左侧隐室→下行→取钥匙 / Bound Spiker。 |
| sipeha-lens | 西佩哈镜片在腐烂洞穴上层通往普维玛神殿的残雕宝箱，庭院之前即可取。S1 §10.3、S3、S6 一致。 | 独立于五三叉戟钥匙和庭院首领。 |
| jigeki-lens | 从奥布穆尔地表四石冠神像开启地洞，三片钥匙开门，Muagyo 战后与 Irdunuub 对话取镜片。S1 §11.3、S2、S3。 | 不要用“完成腐烂洞穴后段”代替石冠收集与地洞门。 |
| garden-trident-keys | 缟玛瑙需要实际击败 Lost King Ojjama 并靠近交谈 / 收奖。紫水晶是商店 tier2。 | 石鸭开店，银鸭升级 tier1，金鸭升级 tier2，再花 15 古币购买紫钥匙。 |
| verdant-blood-angel | 战斗是四位 Blood Angel Sisterhood；跪地 Templar 是红钥匙发放者。 | 战后停止攻击，交谈领奖；不要把捡钥匙等同击杀任一血天使。 |
| record-orbs | 三球均为 Ros_Orb_Item 同一种数据物品，世界有三个实体。 | 按三个实体拾取 / 背包数量＋三碗插入情况判定；不得按不同物品型号 distinct 统计。 |
| forge-akunra | 必须有 Lv10 Soul Bound Endu、Unok 残骸、五颗 Wind Gem、Storm Gem，并过八封印门与双守门人。 | 增补恩杜 Lv10 进化、灵魂恩杜再 Lv10、神殿组战和锻造领取。 |
| eight-mementos | 八位为 Ekonta、Aganmi、Erma、Wourha、Peha、Gagi、Gius、Ossi。每位都要镜子唤灵→对话→领取。 | 每位独立任务 / 进度；回忆物品可能已交祭坛，不能仅看背包。 |
| ending-4 | 鸽子化石、69 骷髅、仪式并非同一完成状态。 | 分开记录交付、奖励、开门、化石、实际仪式和 Eat 片尾。 |

## 第 5 章：缺失的前置通道与电塔步骤

以下路径来自 S1 第 5 章；主线实体对应可参照 S7。当前存档若已持有对应物品，跳过拾取，仍保留门、梯和电塔的实际状态核对。

1. **通风竖井→远眺点**：从 Gius 身后金属通道前进，第一金属房宝箱取 Wind Blaster 和完整 Energy Cell。南墙瀑布处拉红柄；向西跳到大管旁降下的格栅，再风冲进蓝光风道。穿过机械敌人、两次落坑与低管，Ancient Mecha Knight 后到 Overlook 水晶。
2. **远眺点→Ossi**：走沿海岛链，红树石柱落地补冲，再到倾斜圆环下的石沿；顺左侧上塔、外围管道与浅水推进。圆形中继房外拉杆；面对控制台上的两个骷髅，选右隧道。出到大管中继房后沿路到发亮圆顶，Ossi's Lab 存档并对话取 Orange Ocre Seal Breaker。
3. **实验室→波动炮地堡 / 电击枪路线**：激活实验室东北 Wing Altar。祭坛左拱→右隧道→三箱大厅；出门走左洞，沿右侧上坡过白光圆柱、犀牛和魔像。站洞口向外，向左风冲到断桥栈道，沿电缆过弯管进圆顶。用橙赭破印器启动升降梯，下到黄灯金属厅。紫封印拱前，在短肋管旁右转方洞，清理后落入机器房，再走蓝拱。水边格栅拉红柄，乘向黄灯圆门，风冲落到门沿。
4. **Shock Rifle→五蓝灯→Cobalt Blue**：拉出三台 Ancient Pail Chopper，过抓挠骷髅，暗显示器旁铁红宝箱取 Shock Rifle 和 Small Energy Cell。五蓝灯用普通电击各射一次：左下、右上、最右。过蓝厅与钻机车间；蓝灯下箱子旁红柄启动第一格栅梯。第一落地沿左墙、右栏到尽头宝箱可取 Training Band；回跨轴到上墙蓝灯下第二红柄，乘第二梯。向东风冲到高格栅骷髅旁取 Cobalt Blue Seal Breaker。
5. **19 灯塔**：实验室对面亮拱用橙赭，乘下再用一次；沿电缆经鱼塘、窄桥，到蓝钴金门。清理机器，爬管到红光骷髅平台，穿藤并沿管到箱子，绕到砖台右拱；蓝球上方斜管到圆梯内柄。顶层 Power Terminal 重置。面北站灯16位置，用普通电击射 18、15、14、12、11、10、9、7、4、1。终端补能或付 15 古币完成关闭；观察实际熄灭。
6. **第五 Wind Gem**：从 Ossi 中继房选左隧道，到双骷髅控制台；出门找大管旁升降梯。上下两门均用橙赭。穿洞击败两只 Ghost Manticore，爬弯阶，到石像上方祭坛取第五宝石。它是远跳的实际前置。向东分配五次风冲到 Wave Gun 塔低裂口。
7. **13 灯塔**：从 Wave Gun 落地平台，左侧贴墙绕圆形残骸，跨绿叶石沿断口，穿管后在方箱左转。蓝钴开金门，爬箱到管端再风冲格栅，圆梯拉柄。顶层清敌、终端重置，普通电击射 12、9、2、11、7，确认关闭。
8. **Scrap Yard**：回第五宝石升降梯下层，面对双骷髅控制台走右隧道。蓝灯中继房从外向内看，走左门；三箱房出门走左边格栅阶下洞，穿魔像上坡。直接风冲到圆门上红叶沿，沿石沿到断口，在浅色树桩右方风冲到 Scrap Yard 水晶。
9. **Besom Cutter→10 灯塔**：过横置圆柱，爬红色山脊与蓝肋，过钻机和切割机。蓝钴开金门，落圆厅打 Ancient Besom Cutter（斩击有效，抗穿刺）。战后对停机红灯位置互动取机械鸭。绕场柱到墙梯，乘上；箱后有 Soldier's Shock Blade。箱处右转跨格栅，圆舱拉柄到十灯。重置后面北站灯1，射 1、6、4、9，终端实际关闭。
10. **三塔→城堡桥**：三塔都熄灭后，从 Ancient World Wing Altar 沿金属墙外悬崖向红叶台，下到广场；清机械敌人，过 Sepiicanis 桥拱。桥下洞先取 Jigeki Key Bottom，再上桥。玻璃顶廊尽头 Josami Lord Saijha，侧闪红横扫后蓄力反击。击败后跨桥到城堡 Foyer 存档。

完成判据：Orange、Shock Rifle、Cobalt 分别取得，第五 Wind Gem 取得，19/13/10 三塔分别实开并关闭，桥实际能穿过，Saijha 战后城堡前厅可存档。付费停塔是攻略支持的解法，不代表未解灯必然失败；状态未知时不能宣称关塔。

## 第 6 章：四破印器、三组首领与女王门

来源 S1 第 6 章，S7 提供门 / 组战实体对应。

1. **Foyer→机器房→Cups**：前厅水晶地面左通道过 Mecha Knights，岔路右转激活 Wing Altar。祭坛另一出口进入红长廊，封印拱前左转大圆口。过弯风管，栏边看红粗管，落水旁干地。向左前红灯石沿风冲；从该平台跳向南侧宽沿爬坡，再跨北高沿。红墙灯下、低控制台与方箱之间绿色杆启动定时梯；乘八角梯，沿坡跨粗红管和格栅继续。青箱 Iron Fist 旁绿杆再上梯，清 Wheel Dancer 后向北；过 Besom Cutter 上红阶，书库楼上角箱取 Seal Breaker of Cups。
2. **Cups→Wands**：杯印开书库南门，绿地毯公寓通往前厅，返祭坛通道；在休眠机器对面杯印门内清两钻机，取 Seal Breaker of Wands。回绿毯走廊右端用杖印进餐厅。从餐厅原路出，过 Auger Impaler，走廊尽头杯印开床帘房。
3. **Castle Lords→Swords**：Obetda 抗打击弱斩、Ubhaer 抗穿刺弱打击，围支柱分开打。组战完成后回餐厅，吧台后宝箱取 Seal Breaker of Swords。吧台左侧格栅梯乘上，风冲到 Josami Sentinel 石沿，用剑印进，控制台取 Piercing Beam Cannon。
4. **Swords→Pentacles / Lift Room**：青缸之间用 Cestus 上勾拳爬高，抓墙骷髅旁隐藏墙可取 Mystic's Mirror；角落宝箱取 Seal Breaker of Pentacles，在 Lift Room 水晶存档。
5. **Pentacles→Halls of Disrepair**：回前厅，面对红阶，右侧水缸旁下门用星币开。下到肋管尽头，看通风口后落到肋柱石板；右方跨倒机左侧干台，再上西南坡、 raised tanks 和红管，西门沿废料坡到 Halls of Disrepair。
6. **Halls→Dekanima**：从水晶走面板廊、蓝缸废料旁窄拱；倾斜管到红管高门，沿圆廊穿右侧缸拱，北红格栅可到 Data Module 路线。红灯南端沿缸与黑根之间轨道，左弯过箱进淹水大厅，爬红管后在倒风管处向左踏格栅，到红门。Dekanima Ritual Blood Tauropod 弱打击，Stalker 弱穿刺；大圈走位拉开两者。
7. **回杖印区→High Spec Automatons**：Dekanima 后南口过青缸实验室，南拱与棕管到餐厅阳台；落红毯、桌旁东拱、绿毯左转、西红拱回上前厅。前厅红阶左拱过栅栏、再圆拱到机器与杖印区。保持初次落坑的大红管在右手；东北剑印门可取小电池。杖印区南方控制台旁菱形剑印门开后左转打 Drilling Unit X 与 Besom Cutter Pro。前者弱穿刺抗斩，后者弱斩抗穿刺。
8. **女王门**：三组首领全部完成，返 Foyer 存档。宽西阶到中拱，沿红长廊风冲到绿色高台，普通武器装备后与 Queen Siraatsu 交谈选择 No。打败第一形态，观察失败片尾，Continue 回海滩保留装备与探索进度。

完成判据：四种破印器分别已获得 / 对应门已开，三组首领每组全员完成，女王门实际开启。三组首领无需强制此顺序，路线采用能取得各破印器的顺序。

## Wodaso 镜片：屋顶岛链与青绿破印器

来源 S1 §4.2、§7.1、The Four God Lenses，S2/S3 支持。Wodaso 镜片不要求先拿庭院钥匙。

1. 缺 Teal Green Seal Breaker 时：四次风冲，乘陵墓西北入口升降梯，从石棺跳进高开口，向左绕崖风冲到东屋顶。清屋顶骷髅，击败 Noble Sentinel，**互动它的残骸**取得青绿破印器。
2. 起点陵墓屋顶火盆：面南跨三个岛，逐岛落地补风冲。第一岛落在独树左侧。
3. 去镜片采用下路线：从第一岛向第二岛边缘下方楔形石沿冲；海保持左手，落下一层，Cestus 上勾拳到草地，再经平石冲向东南沙岸。
4. 清 Sapphire Rhino，沿沙岸前行，海转到右手；经过独棕榈和橙蘑菇之间苔石钱袋，到圆屋。
5. 青绿破印器开圆屋，低宝箱取 Wodaso's Lens。镜片放背包、佩戴 Mask 即自动生效；无需另装备镜片。

完成判据：RuneVisionUnlock2 已实际拾取；青绿屋门和宝箱状态可作为辅助，不可仅因走到屋外就完成。S6 参考实体 `510_AUT_droptunnel:RuneVisionUnlock2_Pickup_2`。

## Record of Sin：入口、同种三球、五梯与传令官

来源 S1 §7.1–7.4。迷宫方位按固定罗盘方向；每个方向代表穿一个开放拱口进入下一方形房。栏后看见球时仍按路径绕到球台，不攻击栏杆。

### 进入与建立共同起点

1. Ancient World 的 Wave Gun 塔二楼营火，面对裂口对面的红石沿，助跑跳、间隔用五风冲落到红台；沿红脊到外露屋顶梁。
2. 梁间落下，过内石拱到三大厅交汇。先直行激活 Wing Altar，再回交汇走大树左侧 Before Okbujo's Tree 水晶存档。
3. 从大树水晶过拱返交汇，面对 Wing Altar 大厅，走右 / 东书库。经过圆黄玻璃窗、圆桌，沿书架到朝东砖拱。进入第一间方室停下，此处是迷宫起点。

### 三球路线

| 球 | 从哪个地标开始 | 逐拱方向与动作 | 最后核对 |
| --- | --- | --- | --- |
| 北球 | 第一方室 | 北→东→北→北→东，近乎透明 Stalker 十字口。继续北→北→西→西→南→东；第一个西拱之后的北岩洞先不进，继续第二个西拱。 | 蓝球在坐骷髅旁石台。 |
| 西球 | 北球石台 | 从原入口离台，西→北→东→北，进此前跳过的北岩洞。洞内向左绕西边，叉路走西上坡，洞沿先看敌再落；短旧石阶过砖拱，重新到砖室时面东。随后从该室走南拱。 | 石台在高书架 / 铁栏前；先清紫传送门的 Champion＋两 Vigilant Keepers。 |
| 南球 | 西球石台 | 原路北回铁栏与蛤蜊室，走西拱下旧阶，洞中过红瓶叉路回北洞口。上砖地时面南；东→南→东→北→北，第二个北拱进裸岩。沿岩洞向右绕东边，回砖地时面西。从东洞进入的第一砖室，南→南→西→西。 | 书架前球；两个西拱之间南墙坐骷髅指秘密补给。 |

返大树最稳妥方式：先在 Before Okbujo's Tree 存档后使用 Travel Crystal Fragment。步行返法：南球→东→东→北→北→东进入东岩洞，穿回北入口，面南后南→西→南→西→南→南→西→南→西出书库，返三厅交汇走西大厅到树。

每球放入树边一只碗，三碗各一，树旁门开。实体为 `760_SZ_AUT:Ros_Orb_BP`、`Ros_Orb_BP2`、`Ros_Orb_BP3`，数据物品均 `/KeyItems/Ros_Orb/Ros_Orb_Item`。S6 也列三个同名球。

### 五梯与 Herald

1. 树门后清 Lost Book Bugs 和 Keepers，乘第一梯，跳裂口到上书库。主线路过大厅、桌群与下一拱；格纹绿接缝秘密墙和食物可分支处理。
2. 乘第二梯，清 Book Bugs / Keepers；桌群拱后第三梯。第三梯侧紫边隐藏墙为石像宝箱，不是必须梯机关。
3. 高黄窗下圆形第四梯，顶层 Pinnacle Anteroom 存档，读树根骷髅旁日志。第五圆梯进入 Herald of Okbujo 场地。
4. 围外圈躲紫波，绿核心张开后反击，或用电击枪保持距离。战后**与倒地 Herald 对话领 Memento Mirror**。
5. 首领场地根覆盖开口返回前室存档。圆梯下到 4F，再下到 3F；找两只低橙火盆的通道，沿根系出 Verdant Hollow。

完成判据：树门实际开、Herald 完整战斗结束、回忆镜实际取得、3F 出口到 Cliff Edge 可达。首领倒下不自动替代领镜。

## Verdant Hollow 与 Blood Angel Sisterhood

来源 S1 §8.1。当前任务应同时说明下层湖泊探索与血天使的上层战斗路径。

1. 从 Record 的橙火盆通道沿根到 Cliff Edge。断桥右前方冲到 Verdant Wing Altar，避 Vespula；跨到远半岛再到 mossy door 右侧 Lakeside 水晶。
2. Lakeside 桥绕树干可以进树洞；蓝湖 Ghost Coelacanth 从岸上斩击处理。它属于 Wourha 研究，不能只当环境效果。
3. 回 Cliff Edge，沿桥蓝藤上爬，中途 Bone Blade；藤顶冲对面台可取 Bipoum。湿阶穿暗拱，先击败 Blood Angel Sentinel，再进入血池。
4. 血池有四姐妹战斗，避青白冲刺痕迹与 Ritual Blood Chromobula 的光束。保持外侧空间，冲刺结束再蓄力。
5. 她们败后 Templar 跪地时停止攻击；交谈取 Blood Angel Josami Key。红箱白晶和坐骷髅旁为 Josami Greatsword，坡左箱为 Josami Egg。**保留红钥匙**，后续遗忘地牢红门和城堡机械锤箱仍需它。

完成判据：四姐妹组战完成＋Templar 对话领钥匙。来源要求饶过跪地者，但未找到杀死她以后能否补救的明确证据，因此提示“跪地即停手、领奖后再离开”，不能声称已证明永久锁档。

## Forgotten Dungeon：两把牢房钥匙与支路

来源 S1 §9.2–9.4；吉格基上钥匙另见下一节。

1. Cliff Edge 面向橙火盆，两侧任一楼梯上暗拱，内梯乘上。出口宝箱取 Rusted Cell Key 和四古币。
2. 亮拱出岩沿，沿火柱左侧岩脊到圆坑；高处先清 Black Skeletal Gunner。看准方形石板上的烛群，落到该沿，坐骷髅旁 Sin Keeper's Spear。
3. 右手金锁门用 Rusted 打开。圆厅横过地板到烛边打 Black Skeletal Witch Husipo；让她召唤 Cursed Skull 并登记 / 清理，再击败 Husipo，用打击武器。
4. **Husipo 战利品是 Tarnished Cell Key**，不是靠继续随机搜房获得。中文可沿用“侵蚀牢房钥匙”，但 detail 应带英文 Tarnished 防止与另一钥匙混淆。
5. 出 Husipo 房，左牢房用 Tarnished，可取蛋；Husipo 对面红火盆栏同样用 Tarnished，左箱 Vampire's Mirror、右箱白枝护符。走红洞后跨裂口、上坡到火盆，右叉继续下层牢廊。
6. 下层左牢用 Rusted，橙赭隐墙后 Common Data Module；第一右牢蛋、第二右牢 Unholy Bone。第二拱之后右转 Pit of Despair 水晶。
7. 两钥匙功能：Rusted 下层，Tarnished 上层。Sparkle Bug 牢没有能从走廊开它的钥匙；从 Cliff Edge 梯出口附近岩沿向下火盆，冲岩洞，找到横粗根上的 Gunner；在其右侧落进烛牢。
8. 红门组战：回 Husipo 对面红火盆栏、过两箱，内门两红火盆之间用 Blood Angel Josami Key。击败 Yuumed 和 Woyeki，收 Blood Angel Pendant。Woyeki 抗穿刺 / 打击，用斩；Yuumed 抗斩，用打击或穿刺。
9. 离开办法：从 Pit of Despair 过两牢区到火盆，左上坡贴左墙跨枪手裂口，再右转桌上取 Wing Stone Fragment；或回已开捷径 / 水晶旅行。

完成判据：两钥匙分别实际取得 / 已开对应牢房；Yuumed/Woyeki 属于全图鉴路线，不是取得上吉格基钥匙的前置。Husipo 的召唤 Skull 漏登能否在另一处补登记暂未核实，先让她召唤的路线可避免此缺口。

## 三片 Jigeki 钥匙、Rotting Cavern 四板与两镜片

### 钥匙上 / 中 / 下

| 部位 | 具体路径 | 地图实体参考 |
| --- | --- | --- |
| 上 | Deimpo Crumbling Stairwell 附近蜘蛛洞。等石柱升至最高，从左侧开口进柱内小梯，乘到底，祭坛拾取，打 Bound Spiker 后乘回。柱不动时先开陵墓入口大厅左下拉杆；从入口面朝神殿，杆在左下。 | `400_MAUS_entrance:JIgeki_Key_1_BP_2` |
| 中 | Rotting 湖岸远程打 Gigantic Serf，战后涉水到它嘴里坐骷髅处拾取。不是仍留在普维玛神殿下古祭坛；那里的便条说明已被带走吞掉。 | `770_SZ_Swamp:JIgeki_Key_2_BP_2` |
| 下 | Ancient World 城堡桥下岩洞；从城堡侧可以落电缆看洞，从远古桥门前也能下去。祭坛拾取后回桥。 | `500_AUT:JIgeki_Key_3_BP_2` |

证据 S1 §5.6 / §10.1 / §11.2，S2、S3 一致；S6 实体名可供本地核查。石柱启动属于确定前置，不能把柱不动默认判断为 bug。

### Rotting Cavern 入口到 Crumbling Fortress

来源 S1 §10.1–10.3，S3。

1. Obmuer 失事船对面洞进入，右叉到空心巨树；下落穿树，底部 Decaying Great Tree 存档。
2. 出到湖边石建筑坡，右下可取 Vigor Lamp；沿岸过 Warped Flesh / Glaucusion，打 Gigantic Serf 收中钥匙。湖中 Gem Curse 会减少空中风冲，起跳前看状态；Panacea 能清 Magic Rot。
3. 返干岸绕到圆 Wing Altar。圆格栅和粉红流水口进下水道，走相连圆隧道与彩色拉杆区；第一轮无需 Jigeki 镜片也可通过主通路。
4. **四块 Dark Triangular Slate**：① Wing Altar 台阶背后浅色植物旁；②亭柱之间低石；③运河闸后右侧烛台沿；④第一圆洞右侧粉色柄→过圆洞到门右侧紫色区→过花石到黄色区→黄区左圆洞到门左侧青绿区。在该连通路线按地标找第四板，拉杆路径任意完成顺序可行。
5. 从最初石块，跨低洞右侧已升栅门到祭台，贝壳旁 Temple Entrance 存档，四黑板插近门。与 Obmuer 早期四普通三角板分开追踪。
6. 门后 Huge Rotting Bat，穿蛇像房，从洞口右侧冲蛋桥方向，进入 Crumbling Fortress 存档；左侧隐墙和下层可开启环形铁门捷径，主线走右上坡。

来源对第四黑板的文字没有给出完全独立拾取石台位置，只给出彩色柄连通路线；实现宜用真实板实体线条定位补足，不能编造“某色雕像手上”。

### Sipeha 镜片（此时可取得）

从 Crumbling Fortress **右上坡，树处左转**。清根旁 Manticore Occultist 与火盆阶下 Occultist Josami Warden，残破中央雕像下宝箱取 Sipeha's Lens。神殿门左箱 Puwema's Blessing；八绿灯门此时可仍关闭。开启神殿 / Lakeside 升降梯快捷回路再离开。S1 §10.3、S3、S6 一致，实体 `780_SZ_Depths:RuneVisionUnlock3_Pickup_2`。

### 奥布穆尔四石冠→Jigeki 镜片

来源 S1 §11.3、S2；四石冠不属于庭院五喷泉。

1. 第一冠：Obmuer Wing Altar 左阶，Cestus 上勾拳越右栏，崖石旁蓝台。
2. 第二冠：跨石蛋台露台，冲方塔凹拱；草岛海侧石旁。
3. 第三冠：过 Homopiscium，悬崖低台取 Stone Tiara；旁箱为 Gold Scallop Tiara，不要将普通宝物当任务冠。
4. 第四冠：神像露台火盆往下看双棕榈，经低平石冲小岛，远端石上。
5. 面对四像，左到右插入花序：**红白白、白红白、白白白、白红红**。光束交汇，中央方形地板开洞，落到 Jigeki's Temple。
6. 食物支路后雕门中央金菱形，放上 / 中 / 下三钥匙。门后 Muagyo's Congregation，先清 Homopiscium Priests，再绕柱打 Irdunuub。
7. **战后与花纹地板上的 Irdunuub 交谈领 Jigeki's Lens**。四镜片齐全时 Magic Eyes；藏门 / 梯可连回 Rotting–Verdant 下层。

完成判据：四冠位置/花序正确、地洞已开、三片插门、组战完成、RuneVisionUnlock4 实际获得；不能把三钥匙“已找到”当镜片完成。

## Petrified Garden：五钥匙、五喷泉、四鱼人、Strange Voices

来源 S1 §11.1 / §11.4，S6。进入没有需要先见四结局的证据。

1. 任一 Wing Altar 选旅行目的地；星海出现、传送尚未结束时，走下石台外缘。进入庭院，过雕像可取 Wing Stone Fragment；Stone Hut 水晶存档，激活对面 Wing Altar。
2. **五钥匙来源**：Sapphire / Emerald 在 Obmuer 收回插过的底座；Ruby 来自 Trident Lv5 的断头进化；Amethyst 商店 tier2、15币（石鸭开店，银鸭、金鸭后）；Onyx 在庭院 Ojjama。
3. 西北小屋面向水对面四青灯圆台，从雕栏起跳四风冲到 Lost King Ojjama（少冲需 Cestus 高跳）。绕扫击反击，倒地后靠近 / 对话收 Onyx。
4. 对应喷泉像插钥匙：**Amethyst→Ratty Bug、Sapphire→Pus Bag、Emerald→Giant Bat、Onyx→Ungulacrita、Ruby→Homopiscium**。五像都正确后小屋打开、石化敌人苏醒，Living Stone 完成。离开前取回 Hollow Trident Keys；它们变空心是机关结果，不等于缺少原钥匙。
5. 为 Wourha 图鉴登记所有苏醒的 Living Stone 敌人。祭坛旁西南屋 Epha Sword，起跳去 Ojjama 的屋子箱为 Epha Mimic，开后退到屋外打。
6. **四镜片路径**：四镜片放背包，Mask 装备。四个戴冠鱼人先攻击唤醒，击败后**再互动其标记**。两只在弯曲高台阶旁、一只在 Stone Hut 凉亭后，最后一只在出口阶前右侧。
7. 四标记完成后，Stone Hut 凉亭两火盆之间爬上，落穿圆地板；过绿垫进洞。洞口隐藏墙石床为 Skull38；继续到 Strange Voices 门。
8. 向 Voices 累计交银刻骷髅并领阶段奖励：10 古石鸭、20 鱼化石、30 Flying Mushroom Fossil、40 海葵化石、50 Sonic Crystal Fossil。先做到 30 装飞蘑菇，跳后空中按住 Jump 上升；每段上升间等待化石回复。

完成判据：庭院五钥匙机关实际启动 / 空心钥匙回收，四鱼人标记各完成、Strange Voices 到达和 30 飞行化石领取。五钥匙没有证据是八 Sipeha 封印的硬前置；它是全图鉴 / 骷髅 / 第三四结局路线所需。

紫钥匙的最少鸭交付次数有来源歧义：S1 商店段写“After 2 Duck Figurines”，S6 写石鸭开店、银鸭 tier1、金鸭 tier2。推荐路线交石 / 银 / 金后买紫钥匙，可满足两种记法；在核对本地商店代码前，不把“总计两只必定不够”写成已验证事实。

## 八座 Sipeha 神像封印

来源 S1 §12.1–12.8、S4，S6。八座全部为 **Sipeha 像手持圆盘封印**，不是四种神镜片各自两像。用 Mask＋Sipeha's Lens；其中腐烂泉先需 Jigeki's Lens 解三个金菱形。八座任意顺序可完成。

| 序号 | 确切起点与路线 | 动作 / 完成地标 |
| --- | --- | --- |
| 1 腐烂瀑布下 | Rotting Wing Altar 绕柱，落浅色植物、绿灯干台。对面粉水渠后双层小神殿。 | 先下述三金印→毁蛇泉→等粉水退。从下层拱进瀑布下坐像，互动手盘。 |
| 2 陵墓 Gagi 下隐路 | Deimpo Wing Altar / 厨房下宽白阶，沿墙过靠岩木台。岩道橙光旁绿边隐藏墙开。沿石沿到深沟，爬本岸高台，冲绿光对岸。 | Mask 装备着互动该像圆盘。 |
| 3 墓地升降梯底 | Cemetery Precipice 水晶对面的暗洞，过 Occultist Josami Templar 到 Underworld Halls Shrouded in Darkness。附近梯乘到底，左转烛室后部。 | 烛群间坐像手盘。 |
| 4 圆栏窗后 | 从上座像向右过柱厅，高路到圆铁栏窗旁 Agate Link Charm 红箱。背向箱爬坡，五次风冲绕弯跨黑裂口，跟绿记号到像。 | 互动第二下界像圆盘。 |
| 5 Husipo 后 | Forgotten Dungeon Rusted 金门进入 Black Skeletal Witch Husipo 房，经过她战斗位置。 | 后方坐像圆盘。 |
| 6 知识塔陷阱底 | Tower Foyer 左门过金门到 Pus Bag 房，Wind Rapier 房旁落地板陷阱；底部右门，过 Dappled Bats / Thorny Gapes。 | 坐像圆盘；对面隐藏墙低台 Egg50 可同时取。 |
| 7 Obmuer 沉船右洞 | Cave Entrance 沿水向 Sapphire 水池，水池前先冲沉船，右洞进入。过低火盆 Putrid Chicket、红滴洞 Shrouded Crawler 和 Warden；上短阶到绿色墙板宝库。出宝库沿石道到绿植 / 蜡烛壁龛。 | 坐像圆盘。宝库 NoteIII 是 Blood Key Stone 商店前置，可顺读。 |
| 8 Record 地面裂口 | Before Okbujo's Tree 的三球门，过书桌，第一升降梯下层沿地面到裂口。 | 冲对侧壁龛，互动坐像圆盘。 |

腐烂泉三金印：Mask＋Jigeki's Lens。①沿右墙冲到神殿近处，向左跨到水线浅石上的金印；②从刺贝壳冲神殿右侧暗雕平台，平台右缘角落；③从该台冲进上拱，过放板的棕低石，跟柱间最后牵线到坑粉岩后金印。回暗雕台，从上拱瞄蛇口，用 Azure Torch 火球攻击，**观察泉被破坏与水位变化**，随后才能下层取封印。

S6 把该步骤写成“破坏 cursed fountain，打击额外伤害”，S1 写火球打蛇口；二者可一致解释为攻击有生命的泉口，尚未在本地蓝图核对是否任意伤害均可。不要写“互动蛇口”或“一定只需一发火球”。

完成判据：八实际封印已解除、普维玛神殿八灯都绿且门开。镜片数量、已到像旁和传送到门后均不替代机关状态。

## 阿昆拉：完整锻造路线与结局二

来源 S1 §13.2–13.5、S6。神殿入口地理上在 Verdant Hollow 上层，经 Rotting Crumbling Fortress 可走到。

1. 保留 Holy Sword Endu，练到 Lv10 进化 Soul Bound Endu，再把 Soul Bound Endu 练到 Lv10。保留 Unok's Remains、五 Wind Gems、Storm Gem；不要出售剧情武器 / 残骸。
2. 八封印全部完成，Crumbling Fortress 右上坡、树处左转，再走右火盆阶，穿已开的八绿灯门。
3. Usunha 与 Wujomiod 组战共享一血条；避绿光爆发，优先处理龙 Wujomiod 减少 Azure Flame。
4. 苔石座 / Altar of Purification 互动锻造，等待流程后**领取 True Holy Sword Akunra**。旁边 Skull37。S6 称锻造消耗 Soul Bound Endu、残骸、五 Wind Gems、Storm Gem，奖励 Akunra 和 Holy Storm Gem；旧物消失可正常，不能误退回早期阶段。
5. Foyer 存档，红毯阶到绿色高窗走廊。战前装备 Akunra，采用全程阿昆拉的可靠路线打两形态，观结局二片尾，Continue 海滩再核对。

未找到普通 Unok Replica 能代替 Unok's Remains 的证据。复制剑是商店商品，不能替代锻造材料。

## 八份回忆：每位 NPC 的完整前置

来源 S1 NPC Quests & Mementos、Mementos & Shop Progression、§11.4 / §12.9；S6 End3 支持。共八种回忆，按下表分别核对，使用镜子后必须跟鬼魂交谈并拿到物品。

| NPC | 前置 | 使用回忆镜的准确位置 |
| --- | --- | --- |
| Ekonta | 全八骑士灵魂到营地：神殿钥匙使 Ekonta / Arjaot / Ippibi；向 Budaen 取档案钥匙；Gagi 路后取 Knights Expedition Chest Key 使 Daon / Imba / Nu；桥上击败 Ujji Reanimated Corpse。 | Knight's Encampment 水晶面向左 / 东，穿断木柱沿石路返旧营地；面苔阶右手树旁营火环 / 装备箱。八灵到场后找 Ekonta。 |
| Aganmi | 四 Fallen Raider Necklaces 全交，领项链与 Iryupe Raiders Treasure Key。 | Aganmi's Camp 水晶旁遮篷，离开重返后镜子。 |
| Erma | 50 Orbewa Eggs 全交，离区后返洞，击败 Treacherous Sea Prince。 | Obmuer 出口 Erma 洞，战后原位置。 |
| Wourha | 报告完整研究 100%，领奖 Extravagant Hourglass；研究含 Enraged Queen，排除 Soul of Sipeha（entry121）。 | Tower Wing Altar 廊边研究室，完成报告后镜子。 |
| Peha | 领取 Puwema's Lens，人物已离去。 | Deimpo Puwema's Rest Room，原见面石棺旁。 |
| Gagi | 累计60餐券，领第六披萨、Magic Pot，若仍哼歌先离区 / 回来；等他离开。 | Deimpo 厨房烹饪炉旁。 |
| Gius | 双恶魔后交谈并拾 Unok's Remains。即使已锻阿昆拉仍可收回忆。 | Poenir / Duenir 场地后倾斜结构旁，国王原坐处。 |
| Ossi | 全10 Data Modules 交付，完成对话、离区 / 休息，再到实验室内击败 Strange Explorer，领 Explorer's Cudgel。 | Ossi's Lab 外 Ossi 原位置，镜子。 |

餐券数量是累计交付；食物强化和旁边票是两个交互。普通已揭开的散食（Gagi 炉上、城堡宴席、Erma 奖励）不带票。Wourha 的 100% 不要求预先打 Sipeha，仍需第二形态女王、所有苏醒庭院敌人与特殊隐藏敌人；因此正常路线先完成结局二再补八回忆。

这里是路线建议，不是 `Ending2Complete` 旗标作为回忆门硬条件的证据。准确前置是 Enraged Queen 的图鉴登记 / 击败与研究完成；若游戏允许提前登记该敌人，应该按实际研究状态继续。

四项链路径：① Mossy Golem 岭下朝海沿冲小草台树下；② Cemetery Precipice 右前墓角，带菱框高方碑背后按钮→火盆→冲开口，罐边；③ Obmuer 岩墙右 / 海左三风冲到掌树窄沿石旁；④ Dagoom 后表面升降梯，爬裂柱落圆洞，宝箱和苔废料旁。S1 Aganmi 章节。

### Ossi 的十模块定位补充

以下为 S1 第5/6/7/9/10章与 Data Module 表的原创地点摘要；可分别创建交付前拾取任务，已有历史拾取不应重复要求。

| 模块 | 起点、地标与操作 |
| --- | --- |
| Holy | Cemetery Precipice 沿石路过残墓棚，圆碑右墙用 Orange Breaker，控制台取。 |
| Magic | Sacred Cistern 跨水到火炬拱，两火盆 / 根缠柱之间低墙橙封印，开后控制台。 |
| Ancient | Tower Wing Altar 过 Wourha 廊，远阶到 Manticore / Storm Gem 阳台；金双门内白蛋台旁暗墙橙封印。 |
| Dark | Deimpo Crumbling Stairwell 东拱进高墓室，跨蓝光祭坛裂口，橙封印后控制台。 |
| High Tech | 第五 Wind Gem 东侧五冲到 Wave Gun 塔，低裂口后落阳台，橙印进控制台房。 |
| Siraatsu | Halls of Disrepair 倾管上门，圆廊右缸拱，橙印面板后控制台。 |
| Otherworldly | Record 二层藤上食物台，盘左墙 C 型橙印；左藤上还有小电池。 |
| House Abraon | Verdant Cliff Edge 外建筑墙橙印，桥 / 湖泊路线侧。 |
| Common | Pit of Despair 牢廊火盆右叉，下层左牢用 Rusted，内橙印。 |
| Mundane | Crumbling Fortress 水晶左浅植物旁橙印，开后控制台右手。 |

### Wourha 研究的隐藏遭遇清单

S1 的 Unique Enemy Locations 明列这些容易漏的遭遇。普通路上敌人仍要按图鉴逐种击败；下表不代替全部图鉴，只把“100%研究”展开为能执行的隐藏遭遇路线。所有种类是否已登记以游戏实际研究 / kills 状态为准。

| 遭遇 | 地点、触发与动作 |
| --- | --- |
| Mimic | Isle 中央塔底宝箱，开箱后退再战。 |
| Grave Guardian | 墓地墓室后破墙进，拉杆再绕前门下楼。 |
| Mossy Golem | 起始海滩上方山脊，中间土堆攻击三次唤醒。 |
| White Tree Guardian | 第一地牢右捷径，双虫 / 双眼树旁灌木隐墙；第一门插三三叉戟钥匙、内门另外两把，战后回收。 |
| Forgotten Sentinel | 阿昆拉 / 飞行到 Umbada 岛，商店桥前击败。 |
| Homopiscium Priest | 奥布穆尔屋顶，内侧捷径开后回访；吉格基门战也出现。 |
| Rotten Thorny Gape | 淹水皇家卫士洞，出水坡前右隐藏门。 |
| Flesh Gargoyle | Erma 洞上方，裹布尖岩旁。 |
| Treacherous Sea Prince | Erma 50蛋全交，离区再返回洞。 |
| Iron Star Lizard | Tower 中途落到烛群平台，追击。 |
| Docile Gargoyle | Tower Wing Altar 食物处，书堆左边单眼镜石像鬼，攻击到唤醒。 |
| Bones of Archivist Inha | Tower 陷阱上层，返身冲到双罐间秘密门。 |
| Brass Drilling Unit | 飞蘑菇到 Tower 屋顶大钟下房，击败并拾 Brass Key。 |
| Wandering Stalker | Deimpo 受伤骑士装备箱下落，Grave Star Lizard 邻。 |
| Ujji Reanimated Corpse | 取 Knights Expedition Chest Key 后，返 Puwema's Rest Room 上烛桥击败。 |
| Noble Sentinel | 四冲 / 入口梯到陵墓东屋顶。 |
| Bound Spiker | 蜘蛛洞石柱左隐梯到底。 |
| Wodaso's Temple Keeper | Deimpo 菱门旁三个方槽，各投一次 Strange Stone Block，紫焰确认后进门。 |
| Metallic Pus Bag | 高拱 Egg18 回头，过柱冲银水池。 |
| Bone Machine | Puwema's Rest Room 石棺女神像旁，飞入破圆窗进入飞船。 |
| Raging Star Lizard | Castle 桥左 Sepiicanis 崖，或高鱼塘下落到。 |
| King Upobna | Ancient 高鱼塘，两鱼人海报间隐门。 |
| Strange Explorer | Ossi 10模块，完成对话，离开休息再返实验室内。 |
| Arch Sepiicanis | Shock Rifle 地堡肋管落机器房，食物盘箱后红墙秘密门，开前留退路。 |
| Furtive Nautigallus | Scrap Yard 水晶附近废机器堆旁爬崖。 |
| Aureate Ratty Bug | Ancient 第一个入口上方悬崖。 |
| Enraged Queen | Akunra / 审判打够第一形态进入第二形态并击败。 |
| Albino Bookbug | Castle 餐桌旁角门用 Cups，击中箱旁桌上的白书。 |
| Gilded Pus Bag | 城堡楼上 Drilling Units / 控制台宝箱房对面秘密墙。 |
| Cosmic Bones | 城堡第二次落淹水垃圾区，向右跨空平台，斜肋间秘密墙开后打击。 |
| Stygian Barnacle | Gagi 阶梯第一平台隐墙，Sipeha 像对面坑道。 |
| Obsidian Golem | Crimson Grotto 跨红水，鱼盘后洞末烛群内。 |
| Sparkle Bug | Cliff Edge 地牢入口横粗根 Gunner 右边落牢；走廊没钥匙能开。 |
| Scarlet Mimic | Tower–Deimpo 桥冲无顶圆塔，圆栏窗旁落地洞进上 Dungeon。 |
| Cursed Skull / Husipo | Husipo 战斗先留召唤、击败 Skull，再击败巫师。 |
| Yuumed / Woyeki | 地牢 Husipo 对面两箱后红门，Blood Angel Josami Key。 |
| Ghost Coelacanth | Lakeside 蓝光湖，岸上斩击。 |
| Huge Rotting Bat | 腐烂四 Dark Slate 门后蛇像房。 |
| Usunha / Wujomiod | 八 Sipeha 神像封印后的普维玛八灯门。 |
| Vespula Ungulacrita | Verdant 中央 Cliff Edge 断桥附近。 |
| Depraved Mass of Charred Flesh | 粉水圆格栅进入下水道，第一个大房。 |
| Rotting Eye | 青绿 turtle-switch 隧道东墙秘密门，用 Jigeki 镜片识别。 |
| Jejano the Forgotten | Rotting 中央岛废墟，投掷武器打钟开门。 |
| Gigantic Serf | 腐烂湖左废墟涉水诱出，远程打完取嘴内中钥匙。 |
| Irdunuub | 吉格基三片门后的 Muagyo 战。 |
| Raw Glaucusion | Record 左 Stalker 岩洞破墙后，蓝根左秘密门。 |
| Epha Mimic | 五喷泉唤醒庭院后，去 Ojjama 起跳小屋的宝箱。 |

Soul of Sipeha 是第三 / 四结局遭遇，S1明确排除于 Wourha 研究，不能让 Wourha 任务等待这项而制造循环依赖。

## 八回忆祭坛→God Slayer

来源 S1 §7.1 / §13.6、S6 End3。不得把回忆总数与八槽已插入混为一谈。

1. 带八种回忆、四镜片、Mask；Deimpo Crumbling Stairwell 水晶东门两橙墙炬进入高墓厅，Mask＋Wodaso 可开上平台和红水边标记。
2. 大拱右侧两紫炬之间窄石门，食物盘侧秘密墙开。火盆壁龛右边四标记分别用四神镜片互动。
3. 转身进蓝光拱，Cestus 上勾拳后风冲越火到最右长鼻像头顶，落地补冲，再冲前方高拱。
4. 对八个回忆槽逐个互动献回忆，等待锻造，领取 Okbujo's Judgement / SpectralSword。
5. 回 Foyer 战前装备审判剑，可靠路线全程审判打女王两形态；转场后再打 Soul of Sipeha。
6. Sipeha 倒下后互动。仪式未做时自动 Banish；仪式已做时主动选 **Banish** 可得 God Slayer。

完成判据：八槽实际填完、SpectralSword 实际取得、Sipeha 战斗和 Banish 片尾出现、Continue / 重载后对应证据保留。

## 69 骷髅交付与 The Call From Beyond→Eat

来源 S1 §11.4 / §13.7，S5，S6 / S8。

1. 推荐在 God Slayer 后 Continue 重返庭院。五喷泉启动、四冠鱼人标记已解除后走 Stone Hut 凉亭圆洞、绿垫、洞道到 Strange Voices。
2. 累计交 69 个银刻骷髅，按10/20/30/40/50分别领取所有奖励。门仍不开时去水晶 Rest 再返门。S8 说明69是开仪式门，69本身不是一件奖励。
3. 进门后右侧电视取 Pigeon Fossil。它提供水晶传送，**取得化石不等于完成仪式**。
4. 沿电视伸出的丝线找到圈，站圈内等待 The Call From Beyond（攻略约三分钟），观察实际过场 / 成就。S6 参考 `800_FinalZone:EndPathEventManager_BP_2`。
5. 再以审判剑打女王两形态与 Sipeha，倒下后互动选 **Eat**，看第四结局 / 片尾，Continue 或重载核对。

未找到仪式必须先达 God Slayer 才能触发的硬证据；S1 把 God Slayer→仪式→Eat 作为稳妥收齐路线，S6 说仪式前自动 Banish、仪式后可选 Banish/Eat。实现可推荐顺序，不要宣称顺序违背就永久软锁。

## 69 骷髅的中文行走索引

下表**编号采用 S1 玩家路线**（Silver Skull Locations 1–30、31–53、54–69），不是 S8 的资产排序号。需要精确地图实体时必须用地点核对 S8，不能拿编号直接 join。每行到达后互动拾取，世界拾取状态 / 实际库存增加为完成证据；高处41以后通常先拿30奖励 Flying Mushroom Fossil。

| 号 | 区域、起点与拾取地标 |
| --- | --- |
| 1 | Obmuer Prison Corridor，高 Piercing Needle 箱房隐墙，Cestus 上勾拳到通道台。 |
| 2 | 皇家卫士洞入口红宝像上层，Cestus＋两风冲到跪像上石沿。 |
| 3 | Dagoom Lift Room，大梯送上自己留底，走进轴下取。 |
| 4 | Obmuer 出口 Wing Altar 上信标路线，上勾拳到邻台，左转落崖。 |
| 5 | Tower 陷阱底，弯石管爬到三石像鬼上平台（两只弩），或上层隐墙连房落地洞，左像背后。 |
| 6 | Tower Wing Altar 下方，Docile Gargoyle 附近看沿，落拾取台。 |
| 7 | Tower 屋外去 Skull Rod 的最后斜坡下草丛。 |
| 8 | Tower 屋顶面 Deimpo，落并冲到 Tower 端桥拱上沿。 |
| 9 | Deimpo 入口屋顶路线窗口外石沿。 |
| 10 | Deimpo 屋顶下方断柱顶部。 |
| 11 | Deimpo 屋顶起跳，到从陵墓数第二桥拱上。 |
| 12 | Wodaso 岛链第二岛烟囱顶，高石 Cestus＋四冲；少冲可用 Pandora 最后突刺。 |
| 13 | Deimpo 入门长落轴蛋台附近角落隐墙，先别继续落。 |
| 14 | 第四风息厅底，宝石蝙蝠像旁隐墙后石棺。 |
| 15 | Gagi 厨房，厨师背后高架上勾拳。 |
| 16 | Deimpo 双恶魔后中央棺顶上勾拳，棺里。 |
| 17 | 通风竖井第二长落，骷髅台隐墙，矮控制台。 |
| 18 | 19灯塔电源房裂口→Wing Altar建筑屋顶→附近站顶浅石。 |
| 19 | Skull18 屋顶管道，上勾拳向悬崖窄沿，隐藏面板。 |
| 20 | 城堡桥 Raging Star Lizard 上悬崖，宝石像旁 Cestus 起跳。 |
| 21 | 10灯 / 城堡接近塔，电源房裂口爬到屋顶。 |
| 22 | High Tech Data Module 阳台起跳，到远古入口上方机械悬沿。 |
| 23 | Record 入门屋顶梁洞保持右手，过细树到红崖，Cestus＋五冲到右崖叶沿后坐骷髅。 |
| 24 | 城堡餐厅 Albino Bookbug 旁仓库，高金属圆柱顶部。 |
| 25 | 城堡淹水废料厅北尽头，大垃圾堆 Cestus 到绿缸旁碎片。 |
| 26 | Tower 高隐墙通往 Dungeon 梯，下行第三圆环出。 |
| 27 | 上层地牢 Josami Warden 房，上勾拳穿大顶洞，前祭坛后。 |
| 28 | 同一上层房远处蛇像顶，风冲到。 |
| 29 | 同上层房背向深入地牢路，冲对面食物窄台。 |
| 30 | Cliff Edge 上梯锈钥匙出口，火盆宽沿外缘下石唇。 |
| 31 | Halls Shrouded in Darkness 长梯近顶，倒数第二外环废料。 |
| 32 | Crumbling Fortress 右坡上、左跨回原上坡上方，Egg41 残拱左墙裂口。 |
| 33 | Deimpo Gagi 大阶下隐墙到 Verdant，Sipeha 像下方树枝，Josami Warden 邻。 |
| 34 | 普维玛上路径俯看苔分叉树枝，落叉点坐骷髅。 |
| 35 | 同树枝下方桥壁薄石沿，暗壁龛。 |
| 36 | 回树枝面树尖，左下两橙火间断柱，浅石顶部。 |
| 37 | 八封印开的普维玛锻造祭坛旁。 |
| 38 | 庭院四镜片圆洞后洞口假墙，石床上。 |
| 39 | 回 Obmuer Skull1 隐路，箱后门→食物台→对柱起跳远沿；飞化石 / 阿昆拉可补距离。 |
| 40 | 陵墓海侧火盆→Umbada 岛，店外壁走到坐骷髅与橙蘑菇后。 |
| 41 | Skull Rod 房外飞上屋顶、断边，最后飞钟塔顶。 |
| 42 | 最初 Endu 神殿屋顶，飞行化石上升。 |
| 43 | Isle Wing Altar 邻金字塔顶。 |
| 44 | Wodaso 镜片圆屋屋顶。 |
| 45 | 第四风息房最高石沿。 |
| 46 | Deimpo 通风大管顶部开口，抬头飞进去。 |
| 47 | Ossi 外工作间大空树桩，飞沿后落桩内。 |
| 48 | 远古第一解开的 warp 隧道后入门小岛，建筑屋顶。 |
| 49 | Wing Altar 最近电站旁高崖。 |
| 50 | 同站门外顺上升电缆到末端建筑上。 |
| 51 | 第五宝石洞祭台正上顶洞，飞出去。 |
| 52 | 同洞外邻屋屋顶，再上洞顶。 |
| 53 | Shock Rifle 箱前传送带机器房，高搁台飞上。 |
| 54 | Ancient 侧面城堡，外墙飞到正面右高屋顶。 |
| 55 | 横过同城堡屋顶到另一侧。 |
| 56 | Foyer 上层落台逐层飞到最高层，顶上。 |
| 57 | 城堡垃圾房悬空平台起飞，到废料堆上方高沿。 |
| 58 | Husipo 金门战斗房柱顶。 |
| 59 | 蓝石 Velvet 宝库外面正对门，门上高沿。 |
| 60 | Decaying Great Tree 背向水晶，根旁右岩壁飞斜沿，顺右炬，左越落口到裸红沿方石。 |
| 61 | Skull60 方石右转，跨洞到三圆栏窗上岩沿，石饰上红平石。 |
| 62 | Crumbling Fortress 右坡过 Lost Sentinel，顶左沿厚根，回望斜拱，飞旁裂缝。 |
| 63 | Skull62 望废墟飞双绿灯红沿，爬高拱左断脊，跨到刺贝石，沿根岩之间路到蘑菇圈中央。 |
| 64 | Cliff Edge Data Module 壁龛上高沿。 |
| 65 | Sipeha 镜片房屋顶。 |
| 66 | 庭院五喷泉中央结构上缝，飞到机关上柱。 |
| 67 | Record 最低层食物盘上突出砖沿。 |
| 68 | Herald 战场上粗青绿根，战后飞取。 |
| 69 | Record 4F 靠首领梯的 Verdant 通道上方高沿。 |

## 四结局条件与防漏流程

| 结局 | 可靠动作路线 | 所需进度 |
| --- | --- | --- |
| 1 Most Unfortunate | 普通武器打女王第一形态；No→战斗→失败片尾→Continue。 | 三城堡组战、女王门。 |
| 2 A Kingdom Free From Darkness | Akunra 从首击开始打满两形态，片尾后Continue。 | 八神像、门人、Lv10 Soul Bound Endu＋全部材料锻造。 |
| 3 God Slayer | 审判剑打满两女王形态、Soul of Sipeha；互动 Banish。 | 满研究含 Enraged Queen、八回忆、四镜片、隐藏祭坛。 |
| 4 Eat | 69骷髅＋实际仪式后再走审判剑两女王 / Sipeha，互动 Eat。 | 庭院五喷泉、四鱼人标记、Strange Voices、仪式。 |

S6 的更精确机制：第一形态基准 HP2600、剑计量650，Akunra 或 SpectralSword 的伤害扣剑计量；死时计量**严格小于0**才进入第二形态。第二形态 HP5000、剑计量1250，只有 SpectralSword 扣该计量；死时未破计量得结局2，破计量进 Sipeha。计量恰为0仍不破。杀死形态的最后一击可来自其它武器。当前本地名称表存在 `Queen_SecretSwordHit`、`Queen_SpectralSwordHit` 与 `Damage.Tags.SpectralSword`，但尚未读取数值 / 分支。对玩家可保留全程所需剑的确定打法，避免声称最后一击一定是规则。

四结局一存档可收；不必重新开局。锻造消耗旧物、祭坛献回忆、底座留钥匙、NPC收走收藏品都是合法离开背包，判定应追踪历史拾取 / 真机关 / 累计交付。Continue 后保持原探索、重新活女王，不把历史 kill count 当这次结局完成。

目前只证实这些漏项约束：Templar 跪地后须交谈取红钥匙；Husipo 先留一次 Cursed Skull 召唤登记；Nu 活着的额外对话应在拿 Expedition Key 前，**这只影响活人对白的证据，不影响已确认的八回忆路线**。没有找到 v1.01.07 某一结局选择使另一结局永久不可取的证据；God Slayer 后再仪式是推荐顺序。

## 仍需本地 / 实机证据的事项

- 所有新路线目前为资料核查，尚无此次角色的实际通关、片尾、Continue 或重载证据。
- S6 隐藏计量650/1250、严格小于0、伤害标签需核对 Queen 蓝图控制流；相关数值不能仅凭网页写进“已验证”。
- 现有资料没有给每个任务本地实时坐标；网页实体 ID 可在游戏当前世界核对，不能把不同地图实例坐标混用。
- 第四 Dark Slate 文字定位只有连通的四彩色柄路线，应用真实拾取实体补足地标。
- 腐烂泉接受何种伤害、是否需要多次火球，资料有“火球蛇口”和“打击额外伤害”两种写法，实机观察泉破坏 / 水退即可裁决。
- 杀死跪地 Templar、遗漏 Husipo 召唤的永久影响未证实；不得在模组中擅自标成锁档。
- 商店“After 2 ducks”与“tier2”所指总交付次数未本地核实；交石 / 银 / 金后购买的路线有充分材料来源，但最小次数保持未知。
- 69骷髅全部交付、鸽化石持有、仪式完成分别需要真实状态；仪式时长约三分钟来自玩家路线，应以实际过场 / 事件完成为准。
