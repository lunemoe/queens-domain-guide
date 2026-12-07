# 收集任务的真实目标映射

调查日期：2026-12-08。游戏版本：1.01.07。交付数据：[collectible-targets.json](../debug/collectible-targets.json)。这是资产核对与路线研究，没有读取或改变当前游戏、安装文件或存档，也没有把资产存在解释成实机任务完成。

所有 50 卵、69 刻银头骨、4 阵亡劫掠者项链、93 罩盘餐食、10 数据模块、108 宝箱／拟态怪、89 计数隐秘墙、6 本指定图书的路线对象，都已逐个核对原始 PAK 的地图 export table。每条 JSON 记录保留 `map`、`actor`、`class_path`、来源、原始根组件坐标和行动类型。路线中文简述用于指明行动；精细地标仍保留原来源文本与地图链接。[本地提取器](../debug/research_collectible_assets.py)、[生成器](../debug/build_collectible_targets.py)、[地图资产证据](../debug/collectible-map-actors.json)

## 卵、刻银头骨与项链

这些任务是同一物品的数量，不能按不同显示名或不同实例类数计数。各 pickup 的 CDO `ItemsToGrant` 确认每次授予对应唯一数据资产 1 个；JSON 的 `primary_default_grants` 保留了解码结果。[items.tsv](../items.tsv)、[PAK 文件清单](../debug/pak-files.txt)

| 任务 | 精确物品数据资产 | 放置类 | 路线数量 |
| --- | --- | --- | --- |
| 奥贝瓦海民之卵 | `/Game/Items/KeyItems/Egg/FishWifeEgg.FishWifeEgg` | `FishWife_Egg_Item_Bp_C` | 50 |
| 刻银头骨 | `/Game/Items/KeyItems/SecretRelicKey/SkullKeyRelic_Data.SkullKeyRelic_Data` | `SkullKeyRelic_BP_C` | 69 |
| 阵亡劫掠者项链 | `/Game/Items/KeyItems/RaiderNecklaceKey/RaiderNecklace.RaiderNecklace` | `RaiderNecklace_Pickup_C` | 4 |

Erma 要累计上交 50 卵；Aganmi 要累计上交 4 项链；Strange Voices 要累计上交 69 头骨。奖励项链 `Accessories/RaidersFineNecklace` 和财宝 `Treasure/ChickenBossNecklace` 不是阵亡劫掠者项链。[50 卵](https://queensdomain.wikitactics.com/orbewa-eggs/)、[69 头骨](https://queensdomain.wikitactics.com/silver-skulls/)、[4 项链](https://queensdomain.wikitactics.com/collectibles/#fallen-raiders-necklaces-4)

四条项链精确实例是 `100_GR:RaiderNecklace_Pickup2`、`100_GR:RaiderNecklace_Pickup3_8`、`200_AQ:RaiderNecklace_Pickup_2`、`210_AQ_underground:RaiderNecklace_Pickup4`。这些名字包括 UE FName 的实例编号，不能仅从地图字符串表推断后缀。[原始地图 export 核对](../debug/collectible-map-actors.json)

## 餐食与餐券

餐券物品是 `/Game/Items/KeyItems/Mealticket/mealticket_Item.mealticket_Item`，生成的餐券 actor 类是 `/Game/Items/KeyItems/Mealticket/mealticket_BP.mealticket_BP_C`。地图放置的是五种罩盘底座，不是独立预放置餐券。吃完罩盘中的食物后，还要拾取留下的餐券。Gagi 消耗背包中的券，任务读取累计上交数量 60。[餐券路线与计数](https://queensdomain.wikitactics.com/meal-tickets/)、[物品身份](../items.tsv)

| 罩盘类 | 数据资产名 | 实际罩盘数 |
| --- | --- | --- |
| `Chicken_Upgrade_Pedestal_C` | `Chicken_Upgrade` | 23 |
| `Meat_Upgrade_Pedestal_C` | `Meat_Upgrade` | 19 |
| `Fish_UpgradePedestal_C` | `Fish_Upgrade_Data` | 19 |
| `Clams_Upgrade_Pedestal_C` | `Clam_Upgrade` | 17 |
| `Lobster_Upgrade_Pedestal_C` | `Lobster_Upgrade` | 15 |

合计 93。父类资产是 `/Game/Items/Upgrades/SharedContent/Food_Pedestal_Base.Food_Pedestal_Base_C`。11 份散放餐食没有餐券；对应 `*_Pickup_C` 与底座类必须区分。披萨是 Gagi 的奖励，也不应当作为放置餐券目标。[原始类／放置实例核对](../debug/collectible-map-actors.json)、[Steam 攻略缓存：Meals & Meal Tickets](../debug/walkthrough-full.txt)

## 十种数据模块

模块是十个不同的 `WeaponUpgradeUnlock_N_Item` 数据资产，N 为 1–10，各有自己的 `WeaponUpgradeUnlock_N_PickupBP_C` 类。上交一个模块解锁一组武器升级。路径中出现 `ScientistUpgrades` 只表明类别，不能证明十种已完成。[模块路线](https://queensdomain.wikitactics.com/data-modules/)、[资产清单](../debug/pak-files.txt)

| 模块 ID | 名称 | 精确实例 |
| --- | --- | --- |
| 1 | Holy／神圣 | `100_GR:WeaponUpgradeUnlock_1_PickupBP_2` |
| 2 | Magic／魔法 | `210_AQ_underground:WeaponUpgradeUnlock_2_PickupBP_2` |
| 3 | Ancient／上古 | `300_LIB:WeaponUpgradeUnlock_3_PickupBP_2` |
| 4 | Dark／黑暗 | `420_MAUS_mid:WeaponUpgradeUnlock_4_PickupBP_2` |
| 5 | High Tech／高科技 | `500_AUT:WeaponUpgradeUnlock_5_PickupBP_2` |
| 6 | Siraatsu／希拉苏 | `600_Castle:WeaponUpgradeUnlock_6_PickupBP_2` |
| 7 | Common／一般 | `740_SZ_Prison:WeaponUpgradeUnlock_7_PickupBP_2` |
| 8 | Otherworldly／异界 | `760_SZ_AUT:WeaponUpgradeUnlock_8_PickupBP_2` |
| 9 | House Abraon／阿布拉昂家族 | `780_SZ_Depths:WeaponUpgradeUnlock_9_PickupBP_2` |
| 10 | Mundane／普通 | `770_SZ_Swamp:WeaponUpgradeUnlock_10_PickupBP_2` |

路线清单编号 9 是模块 ID 10，编号 10 是模块 ID 9。JSON 分别记录 `number` 与 `module_id`，每个模块的 CDO grant 指向同 ID 的数据资产。[生成数据](../debug/collectible-targets.json)

## 六本图书与指定书槽

游戏有 14 个 BookKeys 数据资产；知识塔珍稀文物库只要求下列六本。原始 `300_LIB` 中书槽的 `SpecifiedKeys` 和 `ActivationTarget` 已解码，六个目标都指向 `Lib_TreasureGate_BP`。背包缺书也可能是书已经插入其他普通书门，应检查并取回，而不是重复寻找已消失的 pickup。[资产证据](../debug/research_collectible_assets.py)、[所有图书来源](https://queensdomain.wikitactics.com/key-items/)、[Steam 六书谜题](../debug/walkthrough-full.txt)

| 槽位 | BookKeys 子目录 | 精确指定书槽 | 取得来源 |
| --- | --- | --- | --- |
| I | Alchemy | `300_LIB:LIB_BookRecepticle_BP2` | `125_GR_CubeHall:BookKey_00_Alchemy_BP_2` |
| II | Dragons | `300_LIB:LIB_BookRecepticle_BP3` | `300_LIB:Librarian_NPC_BP`，图鉴 25% 奖励 |
| III | DamsAndWeirs | `300_LIB:LIB_BookRecepticle_BP4` | `300_LIB:BookKey_00_DamsAndWeirs_BP` |
| IV | FairyTales | `300_LIB:LIB_BookRecepticle_BP5` | `710_SZ_AQ:BookKey_00_FairyTales_BP_2` |
| V | Eldritch | `300_LIB:LIB_BookRecepticle_BP6` | `300_LIB:LostLibrarian_Spawner_BP`，击败 Inha 的一次性掉落 |
| VI | QueerRomance | `300_LIB:LIB_BookRecepticle_BP7` | `300_LIB:BookKey_00_QueerRomance_BP` |

其余知识塔 `LIB_BookRecepticle` 实例并非六书指定槽。秘录四神书槽另列在 JSON `four_god_book_receptacles`：`760_SZ_AUT` 的 BP2→Wodaso、BP3→Jigeki、BP4→Puwema、BP_2→Sipeha，均激活 `Ros_Cage_Gate_BP_2`。[原始 SpecifiedKeys 核对](../debug/build_collectible_targets.py)

## 知识塔 III／VII 的目标纠正

正确的一对是 `300_LIB:Gargler_TabletPose8` 和 `300_LIB:Gargler_TabletPose9`，实际类为 `/Game/Enemies/Gargler_00/Gargoyle_Switch.Gargoyle_Switch_C`。两者的地图属性 `ThingsToActivate` 都明确指向 `300_LIB.PersistentLevel.Lib_MidDoor_BP1`。`GarglerDecoy_*` 是另一种装饰／错误目标类，不具有这个激活连线。[原始 300_LIB 地图与类资产](../debug/build_collectible_targets.py)、[III／VII 火炬行动的攻略来源](../debug/walkthrough-full.txt)

两座正确实例的数值标号各自对应 III 还是 VII 尚未单独证明；这一对都应点燃。可读取的真实字段名包括 switch 的 `Lit`，门的 `Lock1Open`、`Lock2Open`、`Unlocked`，以及继承自 `Door_Base` 的 `Opened`、`CurrentActivationCount`、`ActivationsNeededForOpen`。本研究没有读取这些字段的当前实机值，默认 false 不能作为当前未完成证据。JSON 在 `puzzle_targets.tower_iii_vii` 保留精确实例、坐标、激活连线和字段清单。[类资产名核对](../debug/build_collectible_targets.py)

## 魔导书密码

魔导书数据资产为 `/Game/Items/Consumables/Grimoire/Grimoire_Item.Grimoire_Item`，放置目标 `100_GR:Grimoire_Pickup_BP_2`，墨水强化剂是 `760_SZ_AUT:GrimoireInk_Pickup_2`。[密码页](https://queensdomain.wikitactics.com/guides/grimoire-codes/)、[原始放置对象](../debug/collectible-map-actors.json)

`Grimoire_Logic` CDO 的 `Passwords` 是 33 个 SHA-256 键的映射，`ReplacerPasswords` 是 3 个替代键映射。来源列出的 33 组奖励、34 个已知输入，都已对照其大写字符串 SHA-256 核对存在于这两个原始映射。`BOBARLEY` 的字母 O 替代键指向 `B0BARLEY` 的零字符键，两种写法都有效。JSON 给出每个密码的哈希证据、奖励文字和已知别名关系。[原始哈希核对生成器](../debug/build_collectible_targets.py)、[34 个输入](../debug/collectible-targets.json)

Witchcraft 要真正使用一个有效铭文，只有持有书不够。初始可用 3 次；成功消耗一次，错误密码不消耗；重复奖励每项只能领取一次。大小写不敏感。[魔导书行为来源](https://queensdomain.wikitactics.com/guides/grimoire-codes/)

## 翁巴达货物、宝箱、隐秘墙与财宝

黄色货物箱类为 `/Game/Props/Chest_00/Chest_Merchant.Chest_Merchant_C`，CDO `RequiredKey` 指向 `Merchant_Chest_Key_Item`。只有两个真实放置实例：`780_SZ_Depths:Chest_Merchant_2` 与 `VideoConfigMap:Chest_Merchant2`。后者确实位于 `Content/UI/Menus/OptionsMenu/VideoConfigMap.umap`，来源地图将该位置归于翁巴达小岛；不能把包名改写成 `140_GR_ShopIsleOnly`。钥匙据来源要求累计消费**超过** 1,000 古币，消费成就本身目标为 1,000。[宝箱清单](https://queensdomain.wikitactics.com/chests/)、[货物钥匙来源](https://queensdomain.wikitactics.com/key-items/#umbadas-lost-merchandise-key)、[CDO RequiredKey 核对](../debug/collectible-class-defaults.json)

Emptied Coffers 的 108 个目标是 105 宝箱和 3 拟态怪；击败拟态怪也加 1。JSON 对三条特殊目标标记 `completion_action=defeat_mimic`，其余是开箱。普通箱、科技箱、城堡箱、Josami 箱、庭院箱、骑士箱、劫掠者箱、商人箱与三种拟态怪都有精确类。[108 宝箱](https://queensdomain.wikitactics.com/chests/)、[本地 108 实例核对](../debug/collectible-targets.json)

Concealed Passages 只要求 89 个特定实例；另有 35 面同样会移动的墙不计数。89 条计数路线全部为 `SecretWall_C`，JSON 另存全部 35 条不计数路线。`ScienceSecretWall` CDO 明确有 `Don'tCountForAchievement=true`，普通 `SecretWall` 中也有不计数实例，因此不能用类名数量冒充完成进度。[89 与 35 的清单](https://queensdomain.wikitactics.com/secret-doors/)、[CDO 不计数标志](../debug/collectible-class-defaults.json)

财宝页提供 91 个有效地图来源，包括直接 pickup 和一次性敌人掉落；Gold Fish Treasure 来自 Erma，Symbol of Jigeki 来自 Jar Club 演化，另存为无地图 pickup 的来源说明。只匹配 `/Items/Treasure/` 漏掉敌人、奖励和演化。已排除 Silver Ratty Bug Figurine 与 Demonic Ritual Skull 的 0% 拟态怪掉落槽作为指引目标。[财宝来源](https://queensdomain.wikitactics.com/treasure/)

财宝计数仍有需实机确认的边界：页面说目标 93，架子是 59 单件＋34 袋，其中 Cursed 袋架子数 9，但另列 11 个不会复活的 Cursed 来源；两种单件只有 0% 掉落槽。剔除这两槽后的架子／来源算术并不充分证明每种袋的成就上限。JSON 保留 `shop_pedestal_counts`，没有把九个 Cursed 袋当成已验证的成就 cap。进度应优先使用原生累计标量。[同一来源的计数与来源描述](https://queensdomain.wikitactics.com/treasure/)

## 核对方法与数据边界

只读 `repak get` 读取 PAK 中 `.umap/.uasset` 与对应 `.uexp`。先解码 cooked UE4 summary、FName 表、imports 与 exports，恢复 FName 实例编号，再解析 tagged properties，包括根组件位置、Object/Interface 数组、SpecifiedKeys 对象集合、软物品数量映射和哈希密码映射。地图 strings 只有基础 FName，不能证明完整实例后缀；本次使用 export 中的 FName number 得到精确后缀。[提取器](../debug/research_collectible_assets.py)

`asset_root_location` 以 Unreal 厘米表示地图原始根组件坐标。运行时流式关卡变换或 AttachParent 会改变世界位置；JSON 明确标注坐标空间。实际追踪与传送应使用实时 actor 位置，不应把这些资产坐标当成已验证的安全落脚点。[数据字段](../debug/collectible-targets.json)

复现：运行 `uv run --locked python debug/research_collectible_assets.py`，再运行 `uv run --locked python debug/build_collectible_targets.py`。生成器断言主要类别路线数量为 50／69／4／93／10／108／89／6，并核对六个指定书槽的数据资产；所有导出的路线对象都存在于对应原始地图。验证层级是资产核对，实机激活、任务完成与重载仍由根任务按验收账本执行。

## 运行时别名与电塔补录

补录日期同上。交付：[quest-runtime-aliases.json](../debug/quest-runtime-aliases.json)。本补录仍是原始 cooked 数据、属性和 Kismet 字节码证据，没有当前实机字段读取或流程验收。

| 操作 | 精确地图锚点 | 真正的敌人数据／交互类 |
| --- | --- | --- |
| 普维玛／阿昆拉锻造 | `780_SZ_Depths:SecretSword_Altar_BP_2`；完成后 `SecretSword_ItemPickup_5` | `SecretSword_Altar_BP_C`，NPC Data 为 `Blueprints/SecretSwordAltar/Puwema_NPC_Data` |
| 龙王乌孙哈 | `780_SZ_Depths:JosamiLord_Green_Spawner_2` | `JosamiLord_Green_Data` |
| 孔雀石龙乌乔米奥德 | `780_SZ_Depths:GreenDragon_Spawner_2` | `GreenDragon_Data`；两首领组数据为 `JosamiDragonTeam_Data` |
| 使者尸体与记忆之镜 | `760_SZ_AUT:ROSDragon_Spawner` | `ROSDragon_Data`／`Dragon_Ros_BP_C`；尸体互动临时生成 `Dragon_ROS_DummyNPC_C` |
| 跪下的血天使圣堂骑士 | `780_SZ_Depths:JosamiKnight_mace_Des_Spawner_2` | `JosamiKnight_Mace_Des_Data`，import key `josami_deserter_4`；对话 helper 为 `Des_JosamiKnight_DummyNPC_C` |
| 奇异探索者 | `500_AUT:Orbiter_Spawner_2` | `Orbiter_Data`／`Orbiter_BP_C`，import key `orbiter` |
| 狡诈海王子 | `200_AQ:WhalePrince_Spawner_2` | `WhalePrince_Data`／`WhalePrince_BP_C`，import key `whale_prince` |

使者死亡写 `ROSDragonDead=1`；尸体对话 helper 的 `RewardCountNamedData=ROSDragonRewardCount`，RewardList 明确授予 `MementoMirror_Pickup_C`。这个 helper 以临时零坐标生成，标记 `DestroyOnEndTalk=true`，不能把它的临时位置当作路线锚点。[使者完整字节码](../debug/quest-bytecode-research.json)、[奖励 CDO 解码](../debug/quest-dialogue-primary-values.json)

圣堂骑士的红钥匙是 `JosamiKey_Red/Josami_Key_Red_Item`。`JosamiKnight_Base` 的已解析代码前段生成 `Josami_Key_Red_BP_C` 并放入 `HeldItem`；`DesJosamiGiveKey` 对 `knight.HeldItem` 执行 `Pickup(true)`。血池组控制器写 `BloodAngelJosamiDefeated=1` 并登记 Mace 数据的一次击杀；这项登记不能解释为应当杀死跪下的给钥匙者。该组战完成标志与 `DesJosamiRewardCount`／实际红钥匙取得是不同阶段。[圣堂骑士代码证据](../debug/templar-bytecode-research.json)、[给钥匙动作](../debug/quest-bytecode-research.json)

NPC 的累计交付键和最终对话标志已按原数据解码：

| NPC | 累计键 | 最终对话标志 |
| --- | --- | --- |
| 加吉 | `MealTicketsCollected`，60 | `ChefQuestDone` |
| 厄玛 | `FishWifeTotalEggs`，50 | `FishWifeQuestDone` |
| 阿伽密 | `RaiderNeckacesTurnedIn`，4 | `GaveRaiderCaptainNecklaces` |
| 沃尔哈 | 使用原生图鉴进度 | `LibrarianQuestDone` |
| 奥西 | `ScientistDataGiven`，10 | `ScientistQuestFinished` |

`RaiderNeckacesTurnedIn` 的拼写确实少了 Necklaces 中的 l。奥西十个单件标志为 `WeaponUpgradeUnlock_01` 至 `_10`；每份对应对话把该键设为 1，并向 `ScientistDataGiven` 加 1。最终对话标志在领取奖励的对话内写入，不代替实际物品拾取或后续灵魂步骤。`OrbiterHasDoneBigKick` 只表示奥西被踢的事件；`FishWifeQuestDone` 只开放海王子剧情，都不能用来证明对应后续敌人已死。[累计动作字节码](../debug/quest-bytecode-research.json)、[最终对话与模块数值](../debug/quest-dialogue-primary-values.json)

阿昆拉祭坛在 pickup 交互之后写 `SecretSwordForged=1`；祭坛可交互判定检查该键小于 1。Endu 武器数据的 `Evolution` 明确指向 `FlyingSwordEvolved.FlyingSwordEvolved`。未验证到专用的 NamedSaveData 武器演化键；完整 `WeaponEvoAnimation` 流程消耗原武器并 pickup 演化结果，所以应读取真实物品身份与原生武器状态。[祭坛字节码](../debug/quest-bytecode-research.json)、[演化字节码](../debug/quest-finish-bytecode-research.json)

电塔的精确映射不按 terminal 后缀推断，而按每个节点的 `OwningNetwork` 清点：

| 节点数 | Terminal | Controller |
| --- | --- | --- |
| 19 | `500_AUT:ElecPuzzleTerminal2_2` | `ElecNodeNetwork_5` |
| 13 | `500_AUT:ElecPuzzleTerminal_5` | `ElecNodeNetwork4_5` |
| 10 | `500_AUT:ElecPuzzleTerminal3_5` | `ElecNodeNetwork3_2` |

另有五节点 `ElecNodeNetwork2_2`，没有付费 terminal，不是三座电塔之一。[地图控制器引用](../debug/electric-map-controllers.json)、[节点归属计数](../debug/electric-node-groups.json)

完成判定应优先读取 **terminal.PuzzleController.Finished=true**。完整 cooked 字节码显示：AllActive 事件设置 `Finished=true`、保存该 controller 的 actor data index 0 为 1，再锁定各节点并激活 `ActivateOnPuzzleSolve` 的目标。terminal 的 `Activate` 把 **Activated 设为 true**，`GetInteractInfo` 则返回 `!Activated`。付费 UI 消耗 15 古币后调用 `CheatPuzzle`，依次 `SetStateDirectly(true)`，走同一正常解题完成事件。[完整电塔字节码](../debug/electric-bytecode-research.json)

`allPower AND !Activated` 与真实流程不符。`Power` 在此次资产中只确认为 Niagara 参数名；节点 `IsOvercharged()` 实际读取 `SavableActorStates[GUID]>0`。`LockNode` 设置 `Lock=true`，再以未赋值的默认零整数临时变量覆盖节点保存值，因此成功完成后过载值可以归零。`Finished` 及其保存索引才是持久完成证据，`Activated=true`、`Lock=true` 可作辅助，不能要求各节点继续过载。本次 decoder 将 terminal、UI、network 与 node 的完整图分别解到声明的 3668/2736、2325/1813、6052/4192、2719/2203 字节／VM 长度，全部一致；这验证了资产解释，不代替实机解题或重载验收。[长度与指令记录](../debug/electric-bytecode-research.json)
