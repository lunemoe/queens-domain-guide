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
