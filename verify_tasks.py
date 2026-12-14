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

def run(items=(), flags=None, kills=None, puzzles=None, records=(), history=None, energy_capacity=0, shop_purchases=None):
    f = table({'inventory': [{'path': p, 'count': n} for p,n in items],
               'flags': flags or {}, 'kills': kills or {}, 'puzzles': puzzles or {},
               'objectStates': {}, 'equipped': {}, 'beacons': {}, 'energyCapacity': energy_capacity,
               'shopPurchases': shop_purchases})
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
# Unlocking base energy capacity in the ventilation shaft must not mark Umbada's shop cell purchased.
g=run([('/Upgrades/EnergyCell/EnergyCell.',1)], energy_capacity=100, shop_purchases={})
assert not card(g,'npc_umbada_energy').completed, 'Base energy capacity falsely completed Umbada shop cell'
assert '尚未购买' in card(g,'npc_umbada_energy').progressText
g=run([('/Upgrades/EnergyCell/EnergyCell.',1)], energy_capacity=100, shop_purchases={'upgrade_energycap_half':1})
assert card(g,'npc_umbada_energy').completed, 'ShopPurchases[upgrade_energycap_half] did not complete Umbada shop cell'
# Native FS_ChallengeData / NPC fine-grained progress fields.
g=run(flags={
    'ShopUnlockFinished':1,'ShopkeepUnlock1':1,'ShopkeepUnlock2':1,'ShopkeepUnlock3':1,'ShopkeepUnlock4':1,
    'ShopAmountSpent':640,'LibrarianBestiaryCompletionPercent':100,'TotalWeaponsUpgraded':63,
    'SkullsTurnedIn':69,'SkullDoorQuestDone':1,'KnightGhostsActive':6,
})
assert card(g,'npc_umbada_ducks').completed and '5/5' in card(g,'npc_umbada_ducks').progressText
assert '640/1000' in card(g,'npc_umbada_merchandise').progressText
assert not card(g,'npc_wourha').completed and card(g,'npc_wourha').actionKind=='mirror' and '100%' in card(g,'npc_wourha').progressText
assert card(g,'npc_ossi_upgrades').completed and '63/63' in card(g,'npc_ossi_upgrades').progressText
assert card(g,'garden_skull_door').completed and not card(g,'npc_strange_voices').completed, 'Opening the 69-skull door must not certify the Call From Beyond ritual'
assert '6' in card(g,'npc_ekonta').progressText and not card(g,'npc_ekonta').completed
g=run(flags={'SkullsTurnedIn':69,'SkullDoorQuestDone':1,'SkullRitualCompleted':1})
assert card(g,'npc_strange_voices').completed, 'SkullRitualCompleted did not complete npc_strange_voices'
# Every verified map prefix must resolve to a Chinese area name, and task filters / nearest lookup must work.
import json
verified_maps=sorted({k.split(':')[0] for k in json.loads((root/'docs/verified-task-actors.json').read_text(encoding='utf-8'))})
for m in verified_maps:
    assert g.mapAreas[m] is not None, f'Missing Chinese area mapping for map {m}'
egg_routes=[d for d in data.routes.values() if d.group=='orbewa_eggs'][:2]
egg_records=[
    {'worldName':egg_routes[0].map,'instanceName':egg_routes[0].instance,'distance':45,'category':'loot','matchText':egg_routes[0].patterns[1].lower(),'itemPaths':[],'available':True,'completed':True},
    {'worldName':egg_routes[1].map,'instanceName':egg_routes[1].instance,'distance':18,'category':'loot','matchText':egg_routes[1].patterns[1].lower(),'itemPaths':[],'available':True,'completed':False},
]
g=run(records=egg_records)
egg_group=next(gr for gr in g.taskGroups.values() if gr.id=='orbewa_eggs')
loaded_only=list(g.filterTaskIndices(egg_group, False, True).values())
unfinished_loaded=list(g.filterTaskIndices(egg_group, True, True).values())
assert len(loaded_only)==2 and len(unfinished_loaded)==1
nearest_idx, nearest_dist = g.nearestUnfinishedIndex(egg_group)
assert nearest_idx==unfinished_loaded[0] and nearest_dist==18
assert g.catalogue[nearest_idx].areaLabel is not None
# Regression guard: cross-zone main stages carry Chinese areaLabel and travelHint without narrowing target matching.
g_ch3 = run(flags={'WindGemsAcquired': 3, 'WhaleKingIsDead': 1, 'LibDoorLock1': 1, 'LibDoorLock2': 1, 'LibDoorLock3': 1})
assert g_ch3.main.id == 'tower-executioner'
assert g_ch3.main.areaLabel == '知识之塔（内部）' and g_ch3.main.travelHint and '知识之塔' in g_ch3.main.travelHint

# Regression guard: Four God Books, Weapon Evolutions, groupStats and nearestUnfinishedAny.
assert g.mapAreas['760_Dekanima'] == '罪业秘录（笼室与高台）'
god_book = next(d for d in data.routes.values() if d.group == 'four_god_books' and d.bookItem)
g_gb = run([(god_book.bookItem, 1)])
gb_card = card(g_gb, god_book.id)
assert gb_card.map == '760_SZ_AUT' and gb_card.instance == god_book.bookSlot.instance and not gb_card.completed
assert '达吉' in gb_card.hint
g_gb_done = run(puzzles={'insertedItems': {god_book.bookItem: True}})
assert card(g_gb_done, god_book.id).completed, 'Inserted Record of Sin god book was not marked complete'
g_daji = run([('/Game/Items/Weapons/OtherWorldSpear/OtherWorldSpear_Item.OtherWorldSpear_Item', 1)])
assert card(g_daji, 'collect:four_god_books:760_Dekanima:OtherWorldSpear_Pickup_2').completed

# Weapon evolution 3-state progression: pickup -> base held (level up) -> evolved (completed).
g_evo0 = run()
club0 = card(g_evo0, 'evo:wooden_club')
assert not club0.completed and not club0.noWorldTarget and club0.instance == 'WoodClub_Pickup_4'
g_evo1 = run([('/Game/Items/Weapons/WoodClub/WoodClub_Item.WoodClub_Item', 1)])
club1 = card(g_evo1, 'evo:wooden_club')
assert not club1.completed and club1.noWorldTarget and 'Lv.10' in club1.progressText
g_evo2 = run([('/Game/Items/Weapons/WoodClubEvolved/WoodClubEvolved_Item.WoodClubEvolved_Item', 1)])
assert card(g_evo2, 'evo:wooden_club').completed
g_endu_true = run([('/Game/Items/Weapons/FlyingSwordTrue/SecretSword.SecretSword', 1)])
assert card(g_endu_true, 'evo:holy_sword_endu').completed

# groupStats and nearestUnfinishedAny across categories.
g_stats = run(records=egg_records)
egg_group = next(gr for gr in g_stats.taskGroups.values() if gr.id == 'orbewa_eggs')
st = g_stats.groupStats(egg_group)
assert st.total == 50 and st.done == 1 and st.loaded == 2 and st.loadedUnfinished == 1
any_idx, any_dist, any_gi = g_stats.nearestUnfinishedAny()
assert any_idx == unfinished_loaded[0] and any_dist == 18 and g_stats.taskGroups[any_gi].id == 'orbewa_eggs'

# Regression guard: evaluating 782 entries against 1,080 world records must stay O(N), never O(N*M).
import time
bulk_records=lua.table()
for i in range(1,1081):
    bulk_records[i]=lua.table_from({
        'worldName':'210_AQ_underground' if i%4==0 else '200_AQ',
        'instanceName':f'Actor_Pickup_{i}','distance':float(i%250),
        'category':'npc' if i%40==0 else ('enemy' if i%30==0 else 'loot'),
        'role':'spawner' if i%30==0 else None,
        'matchText':f'actor_pickup_{i} some_bp_c /game/items/generic/item_{i}',
        'itemPaths':lua.table_from([f'/game/items/generic/item_{i}']),
        'available':True,'completed':(i%7==0),
    })
f_perf=table({'inventory':[],'flags':{'WindGemsAcquired':3},'kills':{},'puzzles':{},'objectStates':{},'equipped':{},'beacons':{},'energyCapacity':0,'shopPurchases':{}})
progress(f_perf,lua.table())
t0=time.perf_counter()
tasks(f_perf,phases(f_perf,base(f_perf),data),bulk_records)
perf_ms=(time.perf_counter()-t0)*1000
assert perf_ms<80, f'tasks() regressed to O(N*M) scanning: {perf_ms:.1f} ms for 1,080 records'
print(f'Task delivery, rewards, exact bosses, inserted memories, area mappings, filters, performance ({perf_ms:.1f}ms/1080rec) and {len(ids)} browser entries passed.')
