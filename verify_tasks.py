"""Exercise task decisions with real catalogue data and persisted progress facts."""
from pathlib import Path
from lupa.lua54 import LuaRuntime

root = Path(__file__).parent
lua = LuaRuntime(unpack_returned_tuples=True)
data = lua.execute((root / 'taskdata.lua').read_text(encoding='utf-8-sig'))
match = lua.execute((root / 'targets.lua').read_text(encoding='utf-8-sig'))
progress = lua.execute((root / 'progress.lua').read_text(encoding='utf-8-sig'))
phases = lua.execute((root / 'phases.lua').read_text(encoding='utf-8-sig'))
base = lua.execute((root / 'guidance.lua').read_text(encoding='utf-8-sig'))
tasks = lua.execute((root / 'tasks.lua').read_text(encoding='utf-8-sig'))(data, match)

def table(v):
    if isinstance(v, dict): return lua.table_from({k: table(x) for k, x in v.items()})
    if isinstance(v, list): return lua.table_from([table(x) for x in v])
    return v

def run(items=(), flags=None, kills=None, puzzles=None, records=(), history=None):
    f = table({'inventory': [{'path': p, 'count': n} for p,n in items],
               'flags': flags or {}, 'kills': kills or {}, 'puzzles': puzzles or {},
               'objectStates': {}, 'equipped': {}, 'beacons': {}})
    progress(f, table(history or {}))
    return tasks(f, phases(f, base(f), data), table(list(records)))

def card(g, key):
    return next(d for d in g.catalogue.values() if d.id == key)

# Consumed/inserted memories remain complete. A reward flag alone does not.
g = run(puzzles={'insertedItems': {'/KeyItems/Memento_Content/Chef_Memento_Item': True}})
assert card(g, 'npc_gagi').completed, 'Inserted memories sent the player back to an already completed NPC quest'
g = run(flags={'ChefQuestDone': 1, 'MealTicketsCollected': 60})
assert not card(g, 'npc_gagi').completed
assert card(g, 'npc_gagi').actionKind == 'mirror', 'Final delivery must lead to acquiring/using the mirror, not collecting more tickets'

mirror = [('/Consumables/MementoMirror/MementoMirror', 1)]
g = run(mirror, {'ScientistQuestFinished': 1, 'ScientistDataGiven': 10,
                 'OrbiterHasDoneBigKick': 1}, {'/Enemies/Orbiter_00/Orbiter_Decoy_Data': 1})
assert card(g, 'npc_ossi').actionKind == 'fight', 'A kick event or unrelated Orbiter asset skipped the required boss'
g = run(mirror, {'ScientistQuestFinished': 1}, {'/Game/Enemies/Orbiter_00/Orbiter_Data.Orbiter_Data': 1})
assert card(g, 'npc_ossi').actionKind == 'mirror'
assert card(g, 'npc_ossi').actorPatterns[1] == 'Scientist_Ghost_NPC_BP'
g = run(mirror, {'FishWifeQuestDone': 1}, {'/Game/Enemies/WhaleKing/WhaleKing_Data': 1})
assert card(g, 'npc_erma').actionKind == 'fight', 'Sea King death skipped the distinct Sea Prince fight'
g = run(flags={'RaiderNeckacesTurnedIn': 4, 'GaveRaiderCaptainNecklaces': 1})
assert '已交 4/4' in card(g, 'npc_aganmi').progressText

# A nearby optional vault cannot replace mandatory guardians, even with an empty third slot.
g = run(flags={'WindGemsAcquired': 3}, puzzles={'threeKeyVaultNear': True,
    'insertedItems': {'/TridentKeys/TridentKey_00': True, '/TridentKeys/TridentKey_01': True}})
assert g.main.id == 'royal-yepo'
vault = card(g, 'water-three-key-vault')
assert vault.optional and '紫水晶' in ' '.join(vault.detail.steps.values())

# Loaded objects are exact map/instance pairs; similar instances in other maps cannot steal a task.
route = next(d for d in data.routes.values() if d.group == 'orbewa_eggs')
records = [{'worldName': route.map, 'instanceName': route.instance, 'distance': 20,
    'category': 'loot', 'matchText': route.patterns[1].lower(), 'itemPaths': [], 'available': True},
    {'worldName': 'wrong_map', 'instanceName': route.instance, 'distance': 1,
    'category': 'loot', 'matchText': route.patterns[1].lower(), 'itemPaths': [], 'available': True}]
g = run(records=records)
egg = card(g, 'npc_erma')
assert egg.map == route.map and egg.instance == route.instance
assert match(egg, table(records)).worldName == route.map
ids = [d.id for d in g.catalogue.values()]
assert len(ids) == len(set(ids)), 'Catalogue IDs are unstable or duplicated'
groups = [index for group in g.taskGroups.values() for index in group.indices.values()]
assert sorted(groups) == list(range(1, len(ids)+1)), 'Task browser loses or duplicates a catalogue entry'
assert len(g.tasks) == 18
# Optional prison keys and five garden keys cannot block the Akunra main route.
lenses=[('/RuneVisionAccessory/RuneVisionUnlock2.',1),('/RuneVisionAccessory/RuneVisionUnlock3.',1),('/RuneVisionAccessory/RuneVisionUnlock4.',1)]
g=run(lenses,{'Ending1Complete':1})
assert g.main.id=='eight-seals', 'Optional prison or garden keys blocked the eight-seal main route'
g=run(lenses,{'Ending1Complete':1,'DragonLordDead':1})
assert g.main.id=='endu-evolve', 'Completed gatekeepers sent the player back to unloaded seals'
g=run(lenses,{'Ending1Complete':1,'SecretSwordForged':1})
assert g.main.id=='forge-akunra' and g.main.instance=='SecretSword_ItemPickup_5'
g=run(mirror+[('/KeyItems/Ros_Orb/',3),('/RuneVisionAccessory/RuneVisionUnlock2.',1)],
      {'Ending1Complete':1,'ROSDragonDead':1,'BloodAngelJosamiDefeated':1})
assert g.main.actionKind=='interact' and g.main.instance=='JosamiKnight_mace_Des_Spawner_2'
assert g.main.includeCompleted and '跪地' in g.main.hint
book=next(d for d in data.routes.values() if d.bookItem)
g=run([(book.bookItem,1)])
assert card(g,book.id).instance==book.bookSlot.instance and not card(g,book.id).completed
g=run(puzzles={'insertedItems':{book.bookItem:True}})
assert card(g,book.id).completed, 'Placed library books were requested again'
g=run(puzzles={'insertedItems':{'FS_ItemData_C '+book.bookItem:True}})
assert card(g,book.id).completed, 'Native full object names hid an inserted library book'
print(f'Task delivery, rewards, exact bosses, inserted memories, optional vault and {len(ids)} browser entries passed.')
