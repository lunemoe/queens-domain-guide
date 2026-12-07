# 原生接口约定

目标环境：UE4.27、UE4SS v4.0.0、Queen’s Domain v1.01.07。

- `GetAllActorsWithInterface` 使用当前玩家作为世界上下文；补扫特定类型，每帧最多执行一次附加查询。
- 原生 out-array 元素可能是 RemoteUnrealParam / LocalUnrealParam，读取时立即 `get()`，缓存实际 UObject。
- 反射先确认属性存在。字段有效不代表其类型是 SceneComponent；组件定位先检查 `IsA`，失败时尝试下一字段或 Actor 位置。
- 镜头位置使用 PlayerCameraManager；Pawn 使用控制器的 `Pawn` 属性。当前环境未暴露 `GetPlayerViewPoint` 和 `GetPawn` 调用。
- 三叉戟拾取共用蓝图，按 ItemsToGrant 的物品路径识别颜色。底座使用 ContainedKey；MementoRecepticle 同样保存交入的回忆。
- 完整 UObject 名带类型前缀，资产路径不带；进度索引先规范化，再去重。
- 敌人的 `DamageHP` 是 out 参数读取，不能当 setter。一击使用正伤害及玩家归属检查后调用正常 Kill 流程；`bDead` 决定是否计入已击杀。
- 电塔节点字段名 Power、网络 AllNodes 和终端 Activated 已由资产核对。完整解题、关闭后的节点保留状态和重载恢复仍需在实际塔内验证。
- RuneButton 的 ToggledOn 已核对。普维玛/神像分组及保存恢复仍需实测。
- SpectralSword 是“奥怖绝的审判”，Shotgun 是“波动炮”；相关物品路径见 [资产标识](runtime-assets.json)。
- 已找到物品、已击败首领、已操作机关和已经观看结局是不同事实，分别读取并记录。未知状态不能推导为完成。
- 原始 native 检查产物置于本地 debug/；提交可复查的摘要，清理执行桥和临时模组。
