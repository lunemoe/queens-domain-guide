from pathlib import Path
from lupa.lua54 import LuaRuntime

root=Path(__file__).parent
lua=LuaRuntime(unpack_returned_tuples=True)
match=lua.execute((root/'targets.lua').read_text(encoding='utf-8-sig'))
def table(value):
    if isinstance(value,dict):return lua.table_from({k:table(v) for k,v in value.items()})
    if isinstance(value,list):return lua.table_from([table(v) for v in value])
    return value
emerald={'label':'emerald','distance':3,'matchText':'TridentKey_00_BP_C','itemPaths':['/TridentKeys/TridentKey_01_Data']}
sapphire={'label':'sapphire','distance':12,'matchText':'TridentKey_00_BP_C','itemPaths':['/TridentKeys/TridentKey_00_Data']}
g={'itemPatterns':['/TridentKeys/TridentKey_00'],'actorPatterns':[]}
assert match(table(g),table([emerald,sapphire])).label=='sapphire'
assert match(table(g),table([emerald])) is None
priest={'label':'priest','distance':2,'role':'spawner','matchText':'guardian_fishman_spawner /PoisonFishMan/Guardian_Fishman_Data'}
erda={'label':'Erda','distance':30,'role':'spawner','matchText':'enemydata /Fishmaner_00/fishmaner_boss_00_data 奥贝瓦王室卫士厄达'}
g={'targetRole':'spawner','actorPatterns':['fishmaner_boss_00','Erda'],'itemPatterns':[]}
assert match(table(g),table([priest,erda])).label=='Erda'
ghost={'label':'ghost','category':'npc','distance':1,'matchText':'knight_budaen_npc_ghost'}
knight={'label':'Budaen','category':'npc','distance':40,'matchText':'knight_budaen_npc'}
g={'actorCategory':'npc','actorPatterns':['Budaen'],'itemPatterns':[],'excludePatterns':['ghost']}
assert match(table(g),table([ghost,knight])).label=='Budaen'
g={'actorPatterns':['Peha'],'itemPatterns':[]}
assert match(table(g),table([{'distance':1,'matchText':'SipehaRune'}])) is None
g={'actorPatterns':['ElecPuzzleTerminal'],'itemPatterns':[],'nodeCount':19}
assert match(table(g),table([{'label':'13','distance':1,'matchText':'ElecPuzzleTerminal','nodeCount':13},{'label':'19','distance':8,'matchText':'ElecPuzzleTerminal','nodeCount':19}])).label=='19'
g={'actorPatterns':['AQR_KeyRecepticle'],'itemPatterns':[],'targetRole':'key-receptacle',
   'keyPatterns':['/TridentKeys/TridentKey_01']}
stations=[{'label':'empty','distance':1,'matchText':'AQR_KeyRecepticle_BP_C','role':'key-receptacle'},
          {'label':'sapphire station','distance':2,'matchText':'AQR_KeyRecepticle_BP_C','role':'key-receptacle','keyPath':'/TridentKeys/TridentKey_00_Data'},
          {'label':'emerald station','distance':8,'matchText':'AQR_KeyRecepticle_BP_C','role':'key-receptacle','keyPath':'/TridentKeys/TridentKey_01_Data'}]
assert match(table(g),table(stations)).label=='emerald station'
assert match(table(g),table(stations[:2])) is None
g={'actorPatterns':['FlyingSwordChargeRelic'],'itemPatterns':[],'worldPatterns':['/Maps/420_MAUS_mid.']}
gems=[{'label':'third','distance':1,'matchText':'/Maps/210_AQ_underground.FlyingSwordChargeRelic_BP_C'},
      {'label':'fourth','distance':20,'matchText':'/Maps/420_MAUS_mid.FlyingSwordChargeRelic_BP_C'}]
assert match(table(g),table(gems)).label=='fourth'
builder=lua.execute((root/'phases.lua').read_text(encoding='utf-8-sig'))
facts=lua.table_from({'flags':lua.table(),'has':lambda _:False,'count':lambda _:0})
catalogue=builder(facts,table({'main':{'id':'initial'},'goals':[{}],'summary':''})).catalogue
stages={catalogue[i].id:catalogue[i] for i in range(1,len(catalogue)+1)}
memory={'label':'memory','distance':10,'category':'loot','matchText':'Chef_Memento_Pickup_C',
        'itemPaths':['/KeyItems/Memento_Content/Chef_Memento_Item']}
assert match(stages['eight-mementos'],table([memory])).label=='memory'
altar={'label':'altar','distance':20,'category':'interact','matchText':'MementoRecepticle_C'}
assert match(stages['okbujo-judgement'],table([altar])).label=='altar'
def field_texts(value):
    if not value:return []
    return [str(value[i]) for i in range(1,len(value)+1)]
def goal_patterns(goal):
    values=[]
    for field in ('patterns','actorPatterns','itemPatterns','instances','excludePatterns'):
        values.extend(field_texts(goal[field]))
    return values
plan=lua.execute((root/'guidance.lua').read_text(encoding='utf-8-sig'))
facts=lua.table()
facts.flags=lua.table_from({'WindGemsAcquired':3})
facts.has=lambda fragment:fragment in ('/RustedSword/','/KnifeBelt/','/Weapons/Torch/')
facts.count=lambda _:0
facts.beacons=lua.table_from({1:True,2:True,3:True})
guide=plan(facts)
assert guide.main.id=='water-to-tower'
for goal in (guide.main,guide.goals[1],guide.goals[2],guide.goals[3]):
    assert not any('GarglerDecoy' in text for text in goal_patterns(goal)),goal.id
assert any('Gargler_TabletPose8' in text for text in goal_patterns(guide.main))
assert any('Gargler_TabletPose9' in text for text in goal_patterns(guide.main))
for i in range(1,len(catalogue)+1):
    stage=catalogue[i]
    assert not any('GarglerDecoy' in text for text in goal_patterns(stage)),stage.id
print('Actual key, inserted-key recovery, royal-guard, ghost-NPC, name-boundary, gem-world and tower matching regressions passed.')
