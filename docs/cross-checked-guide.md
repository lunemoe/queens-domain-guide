# 多源攻略交叉核对与最佳体验摘要

核对日期：2026-12-08。目标版本：Queen’s Domain v1.01.07。本文通过 TavilyPlus 交叉检索并提取多个独立社区攻略与讨论，再逐项对照本地 v1.01.07 原始 PAK 地图导出表与 `items.tsv` 资产路径形成。社区报告不能替代实机验收证据，仍待实机确认的项目均保留标注。

## 交叉核对来源

- [S1：Digitol 的 100% 全流程攻略（Steam 社区）](https://steamcommunity.com/sharedfiles/filedetails?id=3834454334)
- [S2：Output Lag — 全书籍谜题攻略](https://outputlag.com/guides/queens-domain-book-puzzle-solutions)
- [S3：Output Lag — 武器进化、等级、潘多拉之刃与强势武器](https://outputlag.com/guides/queens-domain-weapon-evolutions-levels-pandora-blade-best-weapons)
- [S4：Output Lag — 关键物品、魂油、银刻骷髅与武器复刻](https://outputlag.com/guides/queens-domain-key-items-upgrades)
- [S5：Output Lag — 全首领顺序与机制](https://outputlag.com/guides/queens-domain-bosses-in-order)
- [S6：Output Lag — 全 53 项成就与版本修复记录（1.01.04–1.01.07）](https://outputlag.com/guides/queens-domain-achievements-guide)
- [S7：Output Lag — 全 13 处谜题速查](https://outputlag.com/guides/queens-domain-puzzle-solutions)
- [S8：thequeensdomain.wiki — 全星蜥变体、位置与掉落恢复](https://thequeensdomain.wiki/star-lizard)
- [S9：queens-domain.pro — 四轨成长与属性说明](https://queens-domain.pro/leveling-guide)
- [S10：navgame.org — 探索与隐藏墙习惯](https://navgame.org/en/games/queens-domain/exploration-and-secrets)
- [S11：Steam 讨论区 — 城堡双领主（Obetda & Ubhaer）卡死回报](https://steamcommunity.com/app/1799840/discussions/0/563672718158921334)
- [S12：巴哈姆特玩家通关实测心得（结局 1/2 与双领主床上穿模卡死）](https://home.gamer.com.tw/artwork.php?sn=6426265)

## 本轮交叉核对后落地到 QueensGuide 的改进

### 1. 新增「四神古籍」独立任务分类（5 项，全部 PAK 核对）

此前 `docs/task-content.json` 仅存有四个书槽数据，玩家任务浏览器中无法直接追踪四神古籍与奖励长矛。本轮结合 S1/S2 与本地 PAK 地图导出表补齐全部 5 项：

| 书名 / 奖励 | 拾取实体（v1.01.07 PAK） | 目标书槽（`760_SZ_AUT`） |
| --- | --- | --- |
| 《碧绿女神》 | `750_SZ_MAUS2:BookKey_00_Puwema_BP_2` | `LIB_BookRecepticle_BP4`（普维玛） |
| 《腐朽之神》 | `210_AQ_underground:BookKey_00_Jigeki_BP` | `LIB_BookRecepticle_BP3`（吉格基） |
| 《沃达索的拥抱》 | `300_LIB:BookKey_00_Wodaso_BP`（六书珍稀文物库推车） | `LIB_BookRecepticle_BP2`（沃达索） |
| 《虚空君王》 | `720_SZ_LIB:BookKey_00_Sipeha_BP` | `LIB_BookRecepticle_BP_2`（西佩哈） |
| 《贪婪的达吉》 | `760_Dekanima:OtherWorldSpear_Pickup_2` | 放齐四书且击败奥布乔使者后现身于笼中 |

**重要地图修正**：PAK 核对确认 `760_Dekanima` 子图包含 `OtherWorldSpear_Pickup_2` 及两处秘录骷髅（坐标与 `760_SZ_AUT` 笼室重合），已将 `tasks.lua` 中 `760_Dekanima` 的中文区域名由误标的城堡竞技场修正为**「罪业秘录（笼室与高台）」**。

### 2. 新增「武器进化与神器」实时追踪分类（13 项，全部资产核对）

交叉核对 S1/S3/S4 与 `items.tsv` 后，整理出全部 9 把 Lv.10 进化武器、2 把 Lv.5 断裂武器、古怪石块投掷进化以及第 1 章隐藏墙神器潘多拉之刃，并在 `tasks.lua` 中实现三段实时状态：

- **未拾取底胚** → 导航到 PAK 精确拾取实体（含血红 / 丝绒 / 翡翠三枚宝库钥匙石获取顺序）；
- **已持底胚未进化** → 切换为菜单/练级提示（含刷级地点、魂油提示与 `Preservation Asanawa` 检查）；
- **已进化 / 已产出** → 自动标为完成。

### 3. 防卡死与高价值体验提示同步至游戏内面板

- **城堡双领主防卡死（S11/S12 独立一致回报）**：进房前先存档，触发战斗后务必等 Obetda 与 Ubhaer 完全下床进入场地后再攻击，避免在床上抢攻导致 Ubhaer 穿模掉出场景。
- **第 1 章墓室潘多拉之刃（S3/S6）**：在 `shrine-key` 阶段直接提醒拿神殿钥匙房间的右侧隐藏墙，兼顾早期跳高探索与 89 隐墙计数（v1.01.04 已修复计数）。
- **星蜥战利品袋与防卡 92/93（S1/S8）**：补充 7 种区域星蜥掉落袋与掉崖后的回点找回办法。
- **详细面板高对比显示与滚动进度**：`Alt+H` 详细面板将「易遗漏处」改以琥珀色高亮显示，补齐「当前状态」行与精确滚动行数指示（展开后直接按 `PgUp / PgDn` 滚动）；任务浏览器新增「分类本区待做数」实时统计与 `Alt+N` 跨分类一键跟踪本区最近未完成任务；F1 指引区新增「拳套（上勾跳）」与「电击步枪」一键快捷装备；菜单切分区改用 `Z / X` 与顶部分区栏 `← / →`，全局组合键统一由易撞 `LeftControl=风冲` 的 `Ctrl+...` 改为零冲突的 `Alt+...`。

## 仍需实机验证的边界

- 城堡双领主床上抢攻触发卡死的具体版本复现率来自社区实测报告（S11/S12），本仓未在实机复现该故障，仅以预防性提示写入攻略。
- 一键装备拳套与电击步枪沿用已实机验证的 `AutoEquipItem + EquipItemWeapon` 接口，待下次进游戏持有对应武器时做实机一键切换确认。
- 主线逐章推进与四结局片尾/Continue/重载证据仍以 [通关验收账本](validation-ledger.md) 为准。
