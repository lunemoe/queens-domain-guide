from pathlib import Path
from lupa.lua54 import LuaRuntime

root = Path(__file__).parent
lua = LuaRuntime(unpack_returned_tuples=True)
plan = lua.execute((root / 'guidance.lua').read_text(encoding='utf-8-sig'))
items = ['/RustedSword/', '/KnifeBelt/', '/Weapons/Torch/']

def progress(lit, slates=0, inserted=None, opened=None):
    facts = lua.table()
    facts.flags = lua.table_from({'WindGemsAcquired': 2})
    facts.has = lambda part: any(part in item for item in items)
    facts.count = lambda _: slates
    facts.beacons = lua.table_from({i: value for i, value in enumerate(lit, 1)})
    facts.puzzles = lua.table_from({'slatesInserted': inserted, 'aquaDoorOpen': opened})
    return plan(facts).main

first = progress([False, False, False])
assert first.id == 'isle-beacon-1', f'Unlit beacon skipped: {first.id}'
assert '嘴' in first.hint
second = progress([True, False, False])
assert second.id == 'isle-beacon-2', f'Second beacon skipped: {second.id}'
assert progress([True, True, False]).id == 'water-slates'
assert progress([True, True, False],slates=1,inserted=3,opened=False).id=='open-water-door'
assert progress([True, True, False],slates=0,inserted=4,opened=True).id=='third-wind'
print('Beacon progression and firing instructions passed.')
