# 通关验收账本

验收范围：主线通关并验证四个结局。状态截至 2026-12-08；尚未完成整局验收。

历史实时读取到第 2 章三次风冲，两把三叉戟钥匙已插入底座。用户继续游玩后应重新读取当前状态。最新原生样本处于最小化/死亡状态，不是完整游玩验收。

| 章节 | 已有证据 | 下一项实机验收 |
| --- | --- | --- |
| 1 营地、神殿与信标 | 匕首模型、火炬装备与信标交互原生检查；用户取得基础能力 | 新流程或变更按对应步骤补查 |
| 2 水域与海王 | 蓝/绿钥匙与三名卫士目标确认；钥匙插入状态读取；传送/返回测试 | 回收两钥匙 → 三卫士 → 海王 → 出口信标，逐步确认保存状态 |
| 3 知识塔、档案馆 | 门、鬼魂排除及物品路径核对 | III/VII → 风暴神石 → 档案馆首领 → 再次交谈取酸瓶 |
| 4 陵墓 | 风息地图、面具/镜片资产核对；状态模拟 | 第四风息 → 六符印 → 双恶魔 → 吉乌斯残骸及重载 |
| 5 远古与电塔 | 波动炮真实资产纠正；电塔未知/未激活状态回归检查 | 起始宝箱 → 奥西 → 19/13/10 灯实际解题、关闭及重载 |
| 6 城堡 | 组战及钥匙判定模拟 | 各组首领、门和女王前存档的实际状态 |
| 7 第一次女王 | Ending1/2 标识资产核对 | 实际第一结局、片尾、Continue 回海滩 |
| 8 秘录与沃达索 | 镜片、宝珠/首领判定模拟 | 三种宝珠、传令官与深绿血天使流程 |
| 9 监牢 | 钥匙资产与步骤 | 两钥匙及捷径保存恢复 |
| 10 吉格基 | 钥匙与镜片资产 | 上/中层、腐朽通道及镜片 |
| 11 庭院 | 三叉戟型号分离 | 五钥匙、门/梯、首领及收集顺序 |
| 12 神像封印 | RuneButton 分组模拟 | 八座实际符印、镜片条件及重载 |
| 13 真圣剑与后续结局 | 回忆/祭坛/武器资产核对及回归检查 | 锻造、八 NPC 任务、69 骷髅、仪式与其余结局 |

| 结局 | 完整实机证据 | 必需证据 |
| --- | --- | --- |
| 1 | 待验证 | 规定战斗 → 结局/片尾 → Continue 后状态 |
| 2 | 待验证 | 阿昆拉两阶段 → 结局/片尾 → Continue 后状态 |
| 3 God Slayer | 待验证 | 审判武器 → 西佩哈灵魂 → Banish → 结局/片尾 → 重载 |
| 4 Eat | 待验证 | 69 骷髅奖励 → 实际仪式 → 灵魂战 → Eat → 结局/片尾 → 重载 |

Ending3Complete / Ending4Complete 已于 2026-12-08 在 `FS_ChallengeData.uasset` 中完成资产核对（`cha_Endings_3` / `cha_Endings_4`），但在未取得实机通关及 Continue/重载证据前，代码仍不据 `Ending3Complete` 自动跳过 `ending-3`；结局三完成后可通过 Ctrl+2 跟随结局四准备路线，最终完成仍按片尾及重载证据记录。

每条实测追加以下字段：日期、版本/提交、步骤 ID、开始条件、实际操作、前后状态、Continue/重载结果、证据位置、临时设置恢复结果。阶段的目标匹配成功不能替代阶段完成；整个流程的完成必须四个结局均有完整记录。


## 2026-12-08 本次复审记录

状态：游戏原PID50472/窗口23069582已不存在，UE4SS日志最后为Event loop end；不以历史坐标代替当前进度。本次仅改代码、读取原始资产与运行模拟检查，未重启、传送或修改用户存档。

模拟通过：可选门与插入钥匙继续皇家卫士；书槽与献入回忆不重复要求收集；准确NPC计数/后续首领；血姐妹战后对话；塔内外分组；主线八PTSeal；长攻略测量量；女王结局计量保护；764条分类目录与生成攻略。

资产核对：三槽通向AquaGate_00_BP10可选宝箱门；III/VII实际开Lib_MidDoor_BP1；八PTSeal位于700_SZ_GR两处、710_SZ_AQ、720_SZ_LIB、740_SZ_Prison、750_SZ_MAUS2、760_SZ_AUT、770_SZ_Swamp；六书槽SpecifiedKeys；电塔Finished与付费同路径；祭坛材料身份与数量。保存的摘要见verified-task-actors.json与native-contracts.md。

下一次实机：用户下次启动后先确认Ctrl+1不再强制三槽支线，回收蓝绿走皇家卫士与海王；再确认F1分类/Ctrl+J及攻略长页不卡顿。塔内III/VII、手解/付费电塔、战后领奖、八封印保存与四结局继续逐项待验收。

## 2026-12-08 架构增强与 PAK 资产深化核对记录

状态：本次延续本地开发与只读 PAK 资产核对，未启动游戏、未传送或修改任何存档。实现已交付并通过全部 12 项本地模拟与生成攻略检查（14 个生产模块，764 条目，571 个核对实体），**实机验收尚未完成**。

- **模拟通过**：
  - `menu.lua` 四分区 ID 驱动菜单（`Tab`/`Shift+Tab` 切分区、19 个快捷键语义 ID 与菜单项绑定、批量发放 8 秒内 Enter 二次确认）与 `settings.lua` 白名单偏好持久化（仅保存 UI/导航/任务筛选到 `user-settings.ini`，作弊开关保持会话级，损坏/超界自动回退）；
  - `tasks.lua` + `ui.lua` 补齐 31 张地图中文区名（`MAP_AREAS`）、任务筛选（隐藏已完成 / 仅已载入）与同组最近未完成一键跟踪；
  - `core.lua` 读取 `FS_SaveSlot.ShopPurchases`，修复 `npc_umbada_energy` 误判（仅在 `ShopPurchases["upgrade_energycap_half"] >= 1` 时判为已购，不再由基础能量槽误报），并接入 5 鸭子、商店消费、沃尔哈图鉴%、63 武器升级、69 骷髅门/仪式与埃孔塔到场骑士计数；
  - `phases.lua` + `guidance.lua` 彻底清除 `GarglerDecoy` 与 `tower-gargoyles` 噪声模式，并补齐 9 处后期路线修正（`record-orbs`、`verdant-blood-angel`、`jigeki-upper-key`、`jigeki-lens`、`sipeha-lens`、`garden-trident-keys`、`forge-akunra`、`eight-mementos`、`ending-4`）。
- **资产核对（只读 PAK）**：
  - `FS_ChallengeData.uasset` 63 项挑战定义（含 `Ending1Complete`–`Ending4Complete`、`SkullRitualCompleted`、`TotalWeaponsUpgraded=63`、`LibrarianBestiaryCompletionPercent=100`、`ShopAmountSpent=1000`、`ShopUnlockFinished` + `ShopkeepUnlock1..4`、`BridgeLordDead`、`DemonBossesKilled` 等）；
  - `Shop.uasset` 全部 74 项库存定义（确认 `upgrade_energycap_half` 35 古币 3 阶、`key_tridentkey_3` 15 古币 2 阶）；
  - `Queen_Data`（2600 HP）与 `Queen_Nude_Data`（5000 HP）确认 `SecretSwordHP% = 0.25`、`SpectralSwordHP% = 0.25`（650 / 1250）；
  - `Sipeha_Base`（9999 HP）确认 `DoNotCountForBestiaryTotal = True`；
  - `CurseFountain_BP` 确认初始护盾仅吃 `Damage.Data.MagicFireDamage`，破盾后 100 HP。
- **待实机验证项与下一步**：
  1. ~~重新运行安装器同步 14 个模块并校验 SHA-256，进游戏后核对当前角色位置、四分区菜单与切页、任务筛选/最近未完成、以及 `user-settings.ini` 重启恢复~~（已在下方实机验证完成，并将切页按键改为无冲突的 `[` / `]`）；
  2. 实机验证 `ShopPurchases` 在购买 `upgrade_energycap_half` 后的状态切换（未购态已在下方实机确认无异常）；
  3. 按上表顺序继续主线与四结局实机验收（第 2 章回收双钥匙 → 三卫士 → 海王 → 知识塔 III/VII → 陵墓 → 远古三电塔 → 城堡 → 结局 1/2/3/4 片尾及 Continue/重载状态）。

## 2026-12-08 实机目标确认、性能优化与交互验收记录

状态：安装全部 14 个生产模块（全部 SHA-256 一致），备份用户真实存档至 `debug/save-backup-20261208-pre-run/` 后启动 Queen's Domain v1.01.07，加载存档槽 0（第 2 章：`神圣蓄水池 / 奥穆尔神庙`，`WindGemsAcquired=3`，`slates=4`，`hp=160`，`inv=28`，`flags=47`）执行自动与交互实机核对；测试结束后已卸载临时探测模组 `QueensGuideProbe`、还原 `mods.txt` 仅留 `QueensGuide : 1`，并核对 6 个核心存档文件（`World0.sav`、`World0_backup.sav`、`World0_backup_1.sav`、`System0.sav`、`Challenges`、`Challenges_Backup`）SHA-256 与测前备份完全一致。

- **实机目标确认与原生字段核对**：
  - 活跃世界共载入 `1,326` 对象 / `1,080` 世界目标，主线准确锁定 `royal-wami`（`奥贝瓦王室卫士瓦米`，`36.1–36.4m`），路线引导与 `Ctrl+H` 详细步骤正常；
  - `764` 条任务目录在当前第 2 章实时载入 `178` 项、跨 `15/18` 个分类，中文区域名（如 `奥布穆尔地下圣池与囚廊`、`腐烂通路（奥布穆尔侧）`、`乌姆巴达商贸小岛（失货箱）`）正确解析；
  - `FS_SaveSlot.ShopPurchases` 与 `KilledEnemyCounts` 实机反射读取零错误（`sceneError=""`、`combatError=""`）；当前未购状态下 `npc_umbada_energy` 正确判定未完成，`npc_umbada_ducks` 读取 `ShopUnlockFinished=1`（1/5），`npc_umbada_merchandise` 读取 `ShopAmountSpent=0`。
- **实机发现并当场修复的 3 个真实问题**：
  1. **O(N×M) 周期性卡顿**：实机 1,080 世界目标下 `tasks.lua` 未载入路由回落至全表扫描导致 `frameP95 = 1,860 ms`、`frameMax = 2,327 ms`。通过 O(1) `recordMap` 索引、按 `enemyType` 去重 `liveSpawners`、元表轻量继承与移除 `scene.lua` 每对象闭包分配，实机指标降至 **`frameP95 = 13–15 ms`、`frameMax = 34–37 ms`、`progressMs = 21–29 ms`、`stepMaxMs = 5–7 ms`、`extraQueryMaxMs = 3–4 ms`、`renderAvgMs = 1.05–1.31 ms`**；
  2. **`Tab` 切分区与游戏原生 `Status=Tab` 物品栏冲突**：首次实机截图发现按 `Tab` 同时呼出游戏「状态与物品栏」覆盖模组菜单。核对 `InputSettings` 后改用无冲突的 **`[` / `]`**（`OEM_FOUR` / `OEM_SIX`），并将菜单纵向起点由 `195` 调至 `225` 避开左上血条装饰框；复测全部 4 个分区（`指引与攻略`、`任务浏览`、`辅助功能`、`批量发放`）均无物品栏冲突与遮挡；
  3. **动态图鉴目标缺少中文区域名**：实机发现 `bestiary` 动态目标 `areaLabel` 为 `nil`，已改为从 `live.worldName` 映射中文区名。
- **实机交互与安全守卫确认（截图复核）**：
  - Tab 2 筛选（`隐藏已完成` + `仅看当前已载入`）实时将 `NPC 任务` 过滤为 `1/10`，同组最近未完成显示 `49m · 厄玛：50海民之卵`；
  - `user-settings.ini` 自动仅写入 9 个白名单 UI/筛选键（零作弊开关），并经完整重启游戏确认持久化恢复；
  - Tab 4 `获得全部武器` 单次 Enter 正确触发 8 秒二次确认提示（`再次按 Enter 确认：获得全部武器`）且未发放任何物品（`inv=28` 不变）；按 `[` 切页取消确认、关闭 `F1` 后 `IsMoveInputIgnored=false`、`IsLookInputIgnored=false`。
- **仍待实机阶段完成（按验收口径如实保留）**：
  - 本次验证层级为**实机目标确认 + 交互/性能实机回归**，不替代主线连续通关与四结局片尾/Continue/重载证据；从第 2 章击败瓦米/海王起至第 8 章及四个结局的实机阶段完成记录继续待逐章推进。

## 2026-12-08 多源攻略交叉核对与体验升级记录

状态：通过 TavilyPlus 交叉核对 12 篇社区攻略/讨论与本地 v1.01.07 PAK 导出表（摘要见 [cross-checked-guide.md](cross-checked-guide.md)），更新攻略数据、Lua 模块与文档并同步安装检查；本次未启动游戏、未传送或改动存档，**验证层级为模拟通过 + 资产核对，实机验收未完成**。

- **资产核对（只读 PAK）**：新增 17 个精确地图实体至 `docs/verified-task-actors.json`（合计 588 实体），覆盖 4 本四神古籍、`760_Dekanima:OtherWorldSpear_Pickup_2`（确认 `760_Dekanima` 属罪业秘录笼室与高台子图）以及 12 处进化/神器武器拾取点。
- **模拟通过**：全部 12 项本地校验脚本与生成攻略检查通过（15 个生产模块含 `warp.lua`、782 条目、21 个语义快捷键 ID、1,080 世界目标性能守卫 < 15 ms），覆盖四神古籍持书切槽、武器进化三态判定、`groupStats`、`nearestUnfinishedAny` / `Alt+N`、拳套/电击步枪快捷装备菜单项、详情面板滚动进度、`Z / X` 与顶栏 `← / →` 切分区、全量 `Alt+...` 零风冲冲突守卫、全主线 `areaMap`/`travelHint`、全图 42 处原生流式传送点（10 羽翼祭坛 + 32 存档水晶）调度合约与 `SkullRitualCompleted` 推进 `ending-4`。
- **下一步实机验收**：
  1. 重启游戏进存档后，按 `F1 → X → X`（辅助功能）实测「选择任意传送点」跨图传送（如传至 `3章 · 知识之塔：前厅水晶` 或 `1章 · 尼亚希德岛：港口羽翼祭坛`）、「打开原生羽翼祭坛传送界面」与「免费回到上次存档水晶」；
  2. 核对 `Z / X` 与顶部分区栏 `← / →` 切页、`Alt+1/G/H/J/K/N/T/B/M` 不再误触发风冲或日志、展开详细攻略后直接 `PgUp / PgDn` 滚动；
  3. 从第 3 章知识之塔骷髅刽子手继续推进至主线通关与四个结局片尾/Continue/重载实机验收。


