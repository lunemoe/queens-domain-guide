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
