# QueensGuide

Queen’s Domain v1.01.07 的中文游戏内路线、收集/互动标记、分阶段攻略与作弊菜单。目标为主线通关并验证四个结局；当前尚未完成整局实机通关验收。

F1 打开菜单，Ctrl+H 查看当前步骤，Ctrl+1 恢复自动主线，Ctrl+T 传送、Ctrl+B 返回，Home切换一击必杀；女王结局战保留原生伤害。F1可浏览任务分类，Ctrl+J跟随所选任务，Ctrl+K跟随推荐任务。路线会区分可用导航与方向参考；锁门、跨层和未载入区域需要按攻略推进。

[攻略与使用说明](攻略与使用说明.md) · [自审结果](docs/self-review.md) · [通关验收账本](docs/validation-ledger.md) · [验证与性能](验证与性能.md)

## 本地检查

安装 Python 3.12 和 uv 后运行：

```sh
uv sync --locked
uv run --locked python tools/verify.py
```

修改`docs/task-content.json`或阶段描述后，运行`uv run --locked python tools/build-task-data.py`和`uv run --locked python tools/generate-guide.py`。CI 会在 Windows 和 Linux 检查 Lua 语法、实际判定代码、目标匹配、交互/战斗、模块清单和生成攻略。

## 安装

先在自己持有的游戏副本安装 [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0)，再从仓库根目录运行：

```powershell
pwsh -File tools/install.ps1 -GameDirectory 'D:\Games\Queens.Domain.v1.01.07'
```

安装器先备份已有模组脚本，依据模块清单复制并检查哈希，保留其他模组配置。游戏正在运行时，源文件已同步；重启游戏后加载更新。游戏内热重载仅在 UE4SS 已启用该功能时可用。

启用/停用脚本也接受 `-GameDirectory`。它们在游戏运行时拒绝切换加载器；路径或加载器缺失时报告错误。

仓库不包含游戏 EXE、PAK、存档、UE4SS 二进制或临时验证桥。攻略基于 [Steam 社区全流程攻略](https://steamcommunity.com/sharedfiles/filedetails?id=3834454334)，中文步骤与原生判定另行整理。当前有764个阶段与任务条目；571个独立地图实体的标识已核对。位置资料与实机完成证据分别记录。
