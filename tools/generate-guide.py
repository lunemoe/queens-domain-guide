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
facts=lua.table_from({'flags':lua.table(),'has':lambda _:False,'count':lambda _:0})
guide=lua.table_from({'main':lua.table_from({'id':'initial'}),'goals':lua.table(),'summary':''})
catalogue=build(facts,guide).catalogue
lines=[intro,'','## 各阶段详细步骤','']
chapter=0
for i in range(1,len(catalogue)+1):
    stage=catalogue[i]
    if chapter!=stage.chapter:
        chapter=stage.chapter;lines.extend([f'### 第 {chapter} 章',''])
    lines.extend([f'#### {stage.title}','',f'前置条件：{stage.detail.need}',''])
    for j in range(1,len(stage.detail.steps)+1):
        lines.append(f'{j}. {stage.detail.steps[j]}')
    lines.extend(['',f'完成判据：{stage.detail.done}','',f'易遗漏处：{stage.detail.tip}',''])
lines.extend(['## 攻略来源','',
    '[Steam 社区全流程攻略](https://steamcommunity.com/sharedfiles/filedetails?id=3834454334)。中文步骤经整理，阶段判定另与 v1.01.07 的物品、生成点和机关数据核对。',''])
generated='\n'.join(lines)
if args.check:
    if generated!=original:
        raise SystemExit('Walkthrough is stale. Run uv run python tools/generate-guide.py')
    print(f'Generated walkthrough matches {len(catalogue)} production stages.')
else:
    path.write_text(generated,encoding='utf-8')
    print(f'Generated {len(catalogue)} walkthrough stages.')
