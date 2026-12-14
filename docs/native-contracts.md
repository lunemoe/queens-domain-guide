# 原生接口约定

目标环境：UE4.27、UE4SS v4.0.0、Queen’s Domain v1.01.07。

- `GetAllActorsWithInterface` 使用当前玩家作为世界上下文；补扫特定类型，每帧最多执行一次附加查询。
- 原生 out-array 元素可能是 RemoteUnrealParam / LocalUnrealParam，读取时立即 `get()`，缓存实际 UObject。
- 反射先确认属性存在。字段有效不代表其类型是 SceneComponent；组件定位先检查 `IsA`，失败时尝试下一字段或 Actor 位置。
- 镜头位置使用 PlayerCameraManager；Pawn 使用控制器的 `Pawn` 属性。当前环境未暴露 `GetPlayerViewPoint` 和 `GetPawn` 调用。
- 三叉戟拾取共用蓝图，按 ItemsToGrant 的物品路径识别颜色。底座使用 ContainedKey；MementoRecepticle 同样保存交入的回忆。
- 完整 UObject 名带类型前缀，资产路径不带；进度索引先规范化，再去重。
- 敌人的 `DamageHP` 是 out 参数读取，不能当 setter。一击使用正伤害及玩家归属检查后调用正常 Kill 流程；`bDead` 决定是否计入已击杀。
- 电塔完成字段为`PuzzleController.Finished`；`Activated=true`为完成后的终端状态。Power仅确认为Niagara参数名。付费与手解走同一Finished保存流程；实际解题与重载仍待实测。
- 主线八神像使用`PTSeal_SipehaRune_BP_C`，与庭院四神镜片标记分开。`ToggledOn`读取单点状态，`SipehaRunesActivated`为原始类出现的累计字段；保存恢复仍待实测。
- SpectralSword 是“奥怖绝的审判”，Shotgun 是“波动炮”；相关物品路径见 [资产标识](runtime-assets.json)。
- 已找到物品、已击败首领、已操作机关和已经观看结局是不同事实，分别读取并记录。未知状态不能推导为完成。
- 原始 native 检查产物置于本地 debug/；提交可复查的摘要，清理执行桥和临时模组。

- 知识塔III/VII实例为Gargler_TabletPose8和9，仅这对连接Lib_MidDoor_BP1；不参与塔外信标计数。
- 陵墓六个绿色符印在450_MAUS_darkmaze，真实类为Puwema_Rune_BP_C；基础RuneButton与其它地图同类标记不能替代这六处目标。
- LIB_BookRecepticle继承AQR_KeyRecepticle的ContainedKey；六书按原始SpecifiedKeys放入I–VI槽。
- 原始Chest和SecretWall类均有Opened。只在字段实际可读且为true时记为完成；隐藏或目标未载入不代表已完成。
- 原始普维玛祭坛完整字节码核对了缚魂恩杜、残骸、五风息与风暴神石的物品数量，未发现单独的WeaponLevels满级判断；导航不能据未知等级阻挡锻造。
- `FS_SaveSlot` 含 `ShopPurchases`（Map，`FName -> int32`）记录一次性商店商品购买次数。`Shop.uasset` 中商店小能量电池键为 `upgrade_energycap_half`（35 古币，`RequiredProgression=3`），紫水晶三叉戟钥匙键为 `key_tridentkey_3`（15 古币，`RequiredProgression=2`），红门钥匙键为 `key_sz_door_red`（前置 `ReadNote_AQR_SZ_GreenRoomNote_1`）。不得用基础能量上限 `energyCapacity > 0` 推断商店电池已购。
- `FS_ChallengeData.uasset`（63 项官方挑战定义）确认的精确 `NamedSaveData` 键包括：`Ending1Complete`、`Ending2Complete`、`Ending3Complete`、`Ending4Complete`、`EndingSeen`、`ShopUnlockFinished` + `ShopkeepUnlock1..4`（5 鸭子）、`ShopAmountSpent`（1000 古币）、`LibrarianBestiaryCompletionPercent`（100%）、`TotalWeaponsUpgraded`（63）、`ScientistDataGiven`（10）、`RaiderNeckacesTurnedIn`（4，游戏原拼写）、`FishWifeTotalEggs`（50）、`MealTicketsCollected`（60）、`SkullRitualCompleted`（1，`SecretSkullRitual_BP` 写入）、`BridgeLordDead`、`DemonBossesKilled`、`NecronimiconDefeated`（游戏原拼写）、`FullEnergyCellsCount`（4）、`TotalAchievementTreasures`（93）。另从 NPC 蓝图核对：`SkullsTurnedIn`、`SkullDoorQuestDone`、`KnightGhostsActive`。其中 `Ending3Complete`/`Ending4Complete` 仅完成资产核对，实机写入时机与 Continue/重载行为仍待实测前不自动跳过 `ending-3`。
- `Queen_Data`（HP 2600）与 `Queen_Nude_Data`（HP 5000）的 `CustomData` 均含 `SecretSwordHP% = 0.25` 与 `SpectralSwordHP% = 0.25`（对应 650 / 1250）；`Sipeha_Base`（HP 9999）标记 `DoNotCountForBestiaryTotal = True`，不计入沃尔哈图鉴 100% 总分母。
- `CurseFountain_BP` 初始 `ShieldIsActive = True`、`Health = 100.0`，护盾仅吃 `Damage.Data.MagicFireDamage`（魔火伤害），其余伤害返回 `ImmuneToDamage`，完成后写入 `Jigeki_CurseFountain_` 前缀 `NamedSaveData`。
- 跨图流式传送接口（核对自 `FS_PlayerChar.uasset` 与 42 项 `/Game/Blueprints/Areas/**` DataAsset）：10 座羽翼祭坛为 `TeleporterData_C`、32 处存档水晶为 `AreaName_C`，二者均继承 `FS_LocationData` 并携带 `LevelList` 与 `TeleportDestTransform`；`FS_PlayerChar:TeleportToTeleporterData(FS_LocationData*)` 经 `BeginTeleport` 切往羽翼祭坛，`WingCrystalToLocation(FS_LocationData*)` 经 `QueueTeleportLevelLoad` + `TeleportCrystalGoToTarget` 切往存档水晶，`DoTeleporterWingStone(false)` 打开原生羽翼祭坛界面而不消耗道具，`TryTeleportingBackToLastSave(false)` 免费回上次存档水晶。远端未载入资产在游戏线程通过 `LoadAsset(path)` 载入；调用前须检查 `not IsDead and not InIntroCutscene and not Teleporting` 并解除 F1 菜单锁。实机跨图切入效果待下次启动游戏后验证。

