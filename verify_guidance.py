from pathlib import Path
from lupa.lua54 import LuaRuntime
root=Path(__file__).parent
lua=LuaRuntime(unpack_returned_tuples=True)
for name in ('main.lua','core.lua','config.lua','guidance.lua','scene.lua','ui.lua','combat.lua','phases.lua','targets.lua'):
    lua.execute('assert(load(...))',(root/name).read_text(encoding='utf-8-sig'))
plan=lua.execute((root/'guidance.lua').read_text(encoding='utf-8-sig'))
def scenario(items,wind=0,slates=0):
    f=lua.table()
    f.flags=lua.table_from({'WindGemsAcquired':wind})
    f.has=lambda fragment:any(fragment in item for item in items)
    f.count=lambda fragment:slates if fragment=='/AquaDoorKey/AquaDoorKey_' else 0
    f.beacons=lua.table_from({1:True,2:True,3:True})
    return plan(f).main.id
rust='/RustedSword/'
belt='/KnifeBelt/'
key='/SwordShrineKey/'
torch='/Weapons/Torch/'
storm='/UltraGem/'
cases=[
    ([],0,0,'rusty-sword'),
    ([rust],0,0,'dagger-belt'),
    ([rust,belt],0,0,'shrine-key'),
    ([rust,belt,key],0,0,'first-wind'),
    ([rust,belt],1,0,'azure-torch'),
    ([rust,belt,torch],1,0,'second-wind'),
    ([rust,belt,torch],2,0,'water-slates'),
    ([rust,belt,torch],2,4,'third-wind'),
    ([rust,belt,torch],3,0,'water-to-tower'),
    ([rust,belt,torch,storm],3,0,'archives-key'),
    ([rust,belt,torch,storm,'/ArchivesKey/'],3,0,'necronomicon'),
    ([rust,belt,torch,'/AcidVial/'],3,0,'mausoleum'),
    ([rust,belt,torch,'/AcidVial/','/KingSword_Remnant/'],4,0,'ancient-ossi'),
]
for items,wind,slates,expected in cases:
    actual=scenario(items,wind,slates)
    assert actual==expected,(expected,actual)
print(f'Lua 5.4 syntax checks and {len(cases)} progression scenarios passed.')
