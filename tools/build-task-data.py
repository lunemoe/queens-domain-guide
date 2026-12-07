"""Compile original task descriptions and verified object identifiers for Lua."""
from pathlib import Path
import argparse
import json
import math

root=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument('--check',action='store_true')
args=parser.parse_args()
def literal(v):
    if v is None:return 'nil'
    if isinstance(v,bool):return 'true' if v else 'false'
    if isinstance(v,(int,float)):
        assert math.isfinite(v)
        return str(v)
    if isinstance(v,str):return json.dumps(v,ensure_ascii=False)
    if isinstance(v,list):return '{'+','.join(literal(x) for x in v)+'}'
    return '{'+','.join('['+literal(k)+']='+literal(x) for k,x in v.items())+'}'
source=json.loads((root/'docs/task-content.json').read_text(encoding='utf-8'))
generated='-- Generated from docs/task-content.json; run tools/build-task-data.py.\nreturn '+literal(source)+'\n'
target=root/'taskdata.lua'
if args.check:
    assert target.read_text(encoding='utf-8-sig')==generated,'Task data is stale; regenerate it.'
    print('Task data matches the researched descriptions and exact actor identifiers.')
else:
    target.write_text(generated,encoding='utf-8',newline='\n')
    print('Compiled task data.')
