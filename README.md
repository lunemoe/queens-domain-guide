# QueensGuide

Queen’s Domain v1.01.07 的中文游戏内路线、收集/互动标记、分阶段攻略与作弊菜单。目标为主线通关并验证四个结局；当前尚未完成整局实机通关验收。

F1 打开四分区菜单（`Z` / `X` 随时切分区，或按 `↑` 到顶部分区栏后用 `←` / `→` 切页，静默兼容 `[` / `]`，完全避开游戏原生 `Tab` 物品栏与 `LeftControl` 风冲），支持一键装备已持有的苍焰火炬 / 拳套（上勾跳）/ 电击步枪 / 灵视面具；`Alt+H` 查看当前步骤详细攻略（含当前状态、琥珀色防坑提醒与精确滚动行数，展开后直接按 `PgUp` / `PgDn` 滚动），`Alt+1` 恢复自动主线，`Alt+T` 传送到附近目标、`Alt+B` 返回，**`Alt+M` / F1 辅助区支持全图 42 处任意羽翼祭坛与存档水晶的原生流式跨图传送**（以及免费打开原生羽翼祭坛界面、免费回上次水晶），`Home` 切换一击必杀；女王结局战保留原生伤害。F1 任务区支持按分类浏览（实时显示本区待完成数）、隐藏已完成、仅看当前已载入、一键跟踪同组最近未完成，以及 `Alt+N` 跨分类一键跟踪本区最近未完成任务；`Alt+J` 跟随所选任务，`Alt+K` 跟随推荐任务。UI/导航/筛选偏好自动持久化至 `user-settings.ini`（战斗/作弊开关保持仅本次生效）。路线会区分可用导航与方向参考；锁门、跨层和未载入区域会提示所在中文区域并引导按攻略推进。

[攻略与使用说明](攻略与使用说明.md) · [多源攻略交叉核对](docs/cross-checked-guide.md) · [自审结果](docs/self-review.md) · [通关验收账本](docs/validation-ledger.md) · [验证与性能](验证与性能.md)

## 本地检查

安装 Python 3.12 和 uv 后运行：

```sh
uv sync --locked
uv run --locked python tools/verify.py
```

修改`docs/task-content.json`或阶段描述后，运行`uv run --locked python tools/build-task-data.py`和`uv run --locked python tools/generate-guide.py`。本地统一检查覆盖Lua语法、实际判定代码、目标匹配、交互/战斗、模块清单和生成攻略。

## 安装

先在自己持有的游戏副本安装 [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0)，再从仓库根目录运行：

```powershell
pwsh -File tools/install.ps1 -GameDirectory 'D:\Games\Queens.Domain.v1.01.07'
```

安装器先备份已有模组脚本，依据模块清单复制并检查哈希，保留其他模组配置。游戏正在运行时，源文件已同步；重启游戏后加载更新。游戏内热重载仅在 UE4SS 已启用该功能时可用。

启用/停用脚本也接受 `-GameDirectory`。它们在游戏运行时拒绝切换加载器；路径或加载器缺失时报告错误。

仓库不包含游戏 EXE、PAK、存档、UE4SS 二进制或临时验证桥。攻略基于 [Steam 社区全流程攻略](https://steamcommunity.com/sharedfiles/filedetails?id=3834454334) 与多源社区攻略交叉核对（见 [多源攻略交叉核对](docs/cross-checked-guide.md)），中文步骤与原生判定另行整理。当前有 782 个阶段与任务条目（含四神古籍与 13 项武器进化追踪）；588 个独立地图实体的标识已核对。位置资料与实机完成证据分别记录。
