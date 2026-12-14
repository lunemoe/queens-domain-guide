"""Keep walkthrough descriptions derived from the production stage catalogue."""
from pathlib import Path
import argparse
from lupa.lua54 import LuaRuntime

root=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument('--check',action='store_true')
args=parser.parse_args()
path=root/'攻略与使用说明.md'
original=path.read_text(encoding='utf-8-sig')
intro=original.split('## 各阶段详细步骤',1)[0].rstrip()
lua=LuaRuntime(unpack_returned_tuples=True)
build=lua.execute((root/'phases.lua').read_text(encoding='utf-8-sig'))
data=lua.execute((root/'taskdata.lua').read_text(encoding='utf-8-sig'))
tasks=lua.execute((root/'tasks.lua').read_text(encoding='utf-8-sig'))(data,lambda *_:None)
facts=lua.table_from({'flags':lua.table(),'inventory':lua.table(),'puzzles':lua.table(),
    'has':lambda _:False,'found':lambda _:False,'count':lambda _:0})
guide=lua.table_from({'main':lua.table_from({'id':'initial'}),'goals':lua.table(),'summary':''})
guide=tasks(facts,build(facts,guide,data),lua.table())
catalogue=guide.catalogue
lines=[intro,'','## 各阶段详细步骤','']
chapter=0
for i in range(1,len(catalogue)+1):
    stage=catalogue[i]
    if not stage.chapter:continue
    if chapter!=stage.chapter:
        chapter=stage.chapter;lines.extend([f'### 第 {chapter} 章',''])
    lines.extend([f'#### {stage.title}','',f'前置条件：{stage.detail.need}',''])
    for j in range(1,len(stage.detail.steps)+1):
        lines.append(f'{j}. {stage.detail.steps[j]}')
    lines.extend(['',f'完成判据：{stage.detail.done}','',f'易遗漏处：{stage.detail.tip}',''])
lines.extend(['## 任务与收集路线','',
    'F1 → 任务浏览 → 任务分类；Alt+J 跟随所选任务，Alt+K 跟随推荐任务，Alt+N 跨分类跟随本区最近未完成，Alt+1 恢复主线。',
    '状态显示来自背包、交付计数与已载入机关。资料位置核对不能代替实机任务完成。',''])
for group in guide.taskGroups.values():
    entries=[catalogue[index] for index in group.indices.values() if not catalogue[index].chapter]
    if not entries:continue
    lines.extend([f'### {group.title}',''])
    for stage in entries:
        lines.extend([f'#### {stage.title}','',f'前置条件：{stage.detail.need.split(chr(10)+"当前：",1)[0]}',''])
        for j,step in enumerate(stage.detail.steps.values(),1):lines.append(f'{j}. {step}')
        lines.extend(['',f'完成判据：{stage.detail.done}','',f'易遗漏处：{stage.detail.tip}',''])
lines.extend(['## 攻略来源','',
    '[Steam 社区全流程攻略](https://steamcommunity.com/sharedfiles/filedetails?id=3834454334)。中文步骤经整理，阶段判定另与 v1.01.07 的物品、生成点和机关数据核对。',''])
generated='\n'.join(lines)
if args.check:
    if generated!=original:
        raise SystemExit('Walkthrough is stale. Run uv run python tools/generate-guide.py')
    print(f'Generated walkthrough matches {len(catalogue)} production stages and tasks.')
else:
    path.write_text(generated,encoding='utf-8')
    print(f'Generated {len(catalogue)} walkthrough stages.')
