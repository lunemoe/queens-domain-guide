from pathlib import Path
import json
import re
from lupa.lua54 import LuaRuntime

root=Path(__file__).parent
modules=json.loads((root/'tools/modules.json').read_text(encoding='utf-8'))
assert len(modules)==len(set(modules))
assert all(re.fullmatch(r'[a-z]+\.lua',name) and (root/name).is_file() for name in modules)
loaded=set(re.findall(r'dofile\(dir\s*\.\.\s*"([a-z]+\.lua)"\)',(root/'main.lua').read_text(encoding='utf-8-sig')))
assert loaded|{'main.lua'}==set(modules), 'Installer manifest differs from the production loader'
assets=json.loads((root/'docs/runtime-assets.json').read_text(encoding='utf-8'))
lua=LuaRuntime(unpack_returned_tuples=True)
build=lua.execute((root/'phases.lua').read_text(encoding='utf-8-sig'))
facts=lua.table_from({'flags':lua.table(),'has':lambda _:False,'count':lambda _:0})
guide=lua.table_from({'main':lua.table(),'goals':lua.table(),'summary':''})
catalogue=build(facts,guide).catalogue
for i in range(1,len(catalogue)+1):
    stage=catalogue[i]
    for pattern in stage.itemPatterns.values():
        assert any(pattern.lower() in p.lower() for p in assets['itemPaths']), f'{stage.id}: unverified item path {pattern}'
    for pattern in (stage.worldPatterns or lua.table()).values():
        assert pattern in assets['worldPatterns'], f'{stage.id}: unverified world {pattern}'
print(f'{len(modules)} loader/installer modules and {len(catalogue)} stage asset references match verified metadata.')

data=lua.execute((root/'taskdata.lua').read_text(encoding='utf-8-sig'))
tasks=lua.execute((root/'tasks.lua').read_text(encoding='utf-8-sig'))(data,lambda *_:None)
facts.found=lambda _:False;facts.inventory=lua.table();facts.puzzles=lua.table()
guide.main=lua.table_from({'id':'initial'})
catalogue=tasks(facts,build(facts,guide,data),lua.table()).catalogue
references=json.loads((root/'docs/verified-task-actors.json').read_text(encoding='utf-8'))
ids=set()
for stage in catalogue.values():
    assert stage.id not in ids;ids.add(stage.id)
    assert stage.title and stage.detail.need and stage.detail.done and stage.detail.tip
    assert len(stage.detail.steps)>=2 and stage.source.startswith('https://')
    if stage.assetVerified:
        instances=list(stage.instances.values()) if stage.instances else [stage.instance]
        for actor in instances:
            verified=references[f'{stage.map}:{actor}']
            assert verified['class'].split('.')[-1] in stage.actorPatterns.values()
    if stage.group=='bestiary':
        assert stage.id!='bestiary:121', 'Sipeha soul introduces a circular 100% bestiary prerequisite'
    if stage.noWorldTarget:
        assert not stage.assetVerified, 'A menu operation was misrepresented as a world actor'
assert len([s for s in catalogue.values() if s.group=='sipeha_seals'])==8
assert len([s for s in catalogue.values() if s.group=='memory_tasks'])==8
assert len([s for s in catalogue.values() if s.group=='other_secret_walls'])==35
print(f'{len(catalogue)} complete descriptions and {len(references)} exact primary actor references passed.')
