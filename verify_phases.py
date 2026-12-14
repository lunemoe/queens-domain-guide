from pathlib import Path
from lupa.lua54 import LuaRuntime

root=Path(__file__).parent
lua=LuaRuntime(unpack_returned_tuples=True)
phase=lua.execute((root/'phases.lua').read_text(encoding='utf-8-sig'))
base=lua.execute((root/'guidance.lua').read_text(encoding='utf-8-sig'))
starter=['/RustedSword/','/KnifeBelt/','/Weapons/Torch/']
keys=['/TridentKeys/TridentKey_00','/TridentKeys/TridentKey_01']

def run(items=starter,wind=2,flags=None,puzzles=None,kills=None,beacons=(True,False,False),count=0):
    f=lua.table()
    f.flags=lua.table_from({'WindGemsAcquired':wind,**(flags or {})})
    f.puzzles=lua.table_from(puzzles or {})
    if puzzles and isinstance(puzzles.get('towers'),dict):f.puzzles.towers=lua.table_from(puzzles['towers'])
    f.kills=lua.table_from(kills or {})
    f.beacons=lua.table_from(dict(enumerate(beacons,1)))
    f.has=lambda s:any(s in item for item in items)
    f.found=f.has
    f.count=lambda _:count
    f.foundCount=f.count
    return phase(f,base(f))

def field_texts(value):
    if not value:return []
    return [str(value[i]) for i in range(1,len(value)+1)]

def stage_patterns(stage):
    values=[]
    for field in ('patterns','actorPatterns','itemPatterns','instances','excludePatterns'):
        values.extend(field_texts(stage[field]))
    return values

assert run(starter[:-1],1).main.id=='second-wind'
assert run().main.id=='water-slates'
assert run(count=4).main.id=='open-water-door'
assert run(puzzles={'aquaDoorOpen':True,'slatesInserted':4}).main.id=='water-sapphire'
assert run(starter+[keys[0]],puzzles={'aquaDoorOpen':True}).main.id=='water-emerald'
assert run(starter+keys,puzzles={'aquaDoorOpen':True}).main.id=='third-wind'
assert run(starter+keys,3).main.id=='royal-yepo'
assert run(starter+keys,3,kills={'RoyalCocker':1}).main.id=='royal-erda'
assert run(starter+keys,3,kills={'RoyalCocker':1,'fishmaner_boss_00':1}).main.id=='royal-wami'
guards={'RoyalCocker':1,'fishmaner_boss_00':1,'RoyalRibber':1}
assert run(starter+keys,3,kills=guards).main.id=='dagoom-door'
assert run(starter+keys,3,kills=guards,puzzles={'aquaBossDoorOpen':True}).main.id=='dagoom'
assert run(starter+keys,3,flags={'WhaleKingIsDead':1}).main.id=='isle-beacon-3'
assert run(starter+keys,3,flags={'WhaleKingIsDead':1},beacons=(True,False,True)).main.id=='isle-beacon-2'
assert run(starter+keys,3,flags={'WhaleKingIsDead':1},beacons=(True,True,True)).main.id=='tower-executioner'
assert run(flags={'NecronimiconDefeated':1}).main.id=='necro-acid-reward'
storm=starter+['/UltraGem/','/ArchivesKey/']
assert run(storm,3).main.id=='archives-door'
assert run(storm,3,puzzles={'archivesDoorOpen':True}).main.id=='necronomicon'
acid=starter+['/AcidVial/']
assert run(acid,3).main.id=='mausoleum-wind-4'
assert run(acid,4).main.id=='mausoleum-mask'
mask=acid+['/RuneVisionAccessory/RuneVisionCharm.','/RuneVisionAccessory/RuneVisionUnlock1.']
assert run(mask,4).main.id=='puwema-sigils'
assert run(mask,4,puzzles={'puwemaSigils':6}).main.id=='mausoleum-demons'
assert run(mask,4,kills={'Hellbat':1,'Hellbull':1}).main.id=='gius-remains'
ancient=mask+['/KeyItems/KingSword_Remnant/','OfficeDoor_Key_Data','/Weapons/ElecGun/','TowerDoor_Key_Data']
assert run(ancient,4).main.id=='tower-19'
assert run(ancient,4,puzzles={'towers':{19:True}}).main.id=='fifth-wind'
assert run(ancient,5,puzzles={'towers':{19:True}}).main.id=='tower-13'
assert run(ancient,5,puzzles={'towers':{19:True,13:True}}).main.id=='tower-10'
assert run(ancient,5,puzzles={'towers':{19:True,13:True,10:True}}).main.id=='saijha'
castle=ancient+['Castle_Key_Cup','Castle_Key_Wand','Castle_Key_Sword','Castle_Key_Pentacle']
assert run(castle,5).main.id=='castle-lords'
assert run(castle,5,flags={'RoyalDuoDefeated':1}).main.id=='castle-dekanima'
assert run(castle,5,flags={'RoyalDuoDefeated':1,'BloodDuoDefeated':1}).main.id=='castle-automatons'
assert run(castle,5,flags={'RoyalDuoDefeated':1,'BloodDuoDefeated':1,'BlackRobotsDefeated':1}).main.id=='queen-first'
assert run(castle,5,flags={'Ending1Complete':1}).main.id=='wodaso-lens'
assert run(castle+['/Weapons/FlyingSwordTrue/'],5,flags={'Ending1Complete':1}).main.id=='ending-2'
assert run(castle+['/Weapons/FlyingSwordTrue/'],5,flags={'Ending2Complete':1}).main.id=='eight-mementos'
assert run(castle+['/Weapons/FlyingSwordTrue/'],5,flags={'Ending2Complete':1},count=8).main.id=='okbujo-judgement'
assert run(starter,3,puzzles={'aquaBossDoorOpen':True},kills=guards).main.id=='dagoom'
assert run(starter+['/Weapons/SpectralSword/SpectralSword_Item'],5,flags={'Ending2Complete':1}).main.id=='ending-3'
assert run(starter+['/Weapons/SpectralSword/SpectralSword_Item','/Artifacts/Pigeon_Fossil/'],5,flags={'Ending2Complete':1}).main.id=='ending-4'
assert run(starter+['/Weapons/SpectralSword/SpectralSword_Item'],5,flags={'Ending2Complete':1,'SkullRitualCompleted':1}).main.id=='ending-4'
recovery=run(starter+[keys[0]],3).main
assert recovery.id=='water-emerald', 'An unobserved emerald should point to its pickup rather than an empty receptacle'
assert run(starter+keys,3,beacons=(True,True,True)).main.id=='royal-yepo', 'Lighting beacons cannot prove the sea king was killed'
assert run(castle,5,flags={'Ending2Complete':1,'SpectralSwordForged':1}).main.id=='okbujo-judgement', 'Forged sword reward must not require recollecting consumed memories'
assert run(starter+['/Weapons/SpectralSword/'],5,flags={'Ending3Complete':1}).main.id=='ending-3', 'An unconfirmed flag must not certify ending three'
assert run(starter+['/KeyItems/KingSword_Remnant/','/Weapons/Shotgun/','/Upgrades/EnergyCell/EnergyCell.'],4).main.id=='ancient-ossi', 'The actual wave cannon must advance the ventilation stage'
assert run(starter,3,kills={'enemydata /Game/Enemies/WhaleKing/WhaleKing_Data':1}).main.id=='isle-beacon-3', 'Recorded boss deaths must advance even when the named flag is unavailable'
catalogue=run().catalogue
assert len(catalogue)>=60
assert {catalogue[i].chapter for i in range(1,len(catalogue)+1)}==set(range(1,14))
ids=set()
stages={}
for i in range(1,len(catalogue)+1):
    d=catalogue[i]
    assert d.id not in ids
    ids.add(d.id)
    stages[d.id]=d
    assert d.title and d.detail.need and len(d.detail.steps)>=2 and d.detail.done and d.source.startswith('https://')
    for text in stage_patterns(d):
        assert 'GarglerDecoy' not in text,(d.id,text)
tower=stage_patterns(stages['tower-gargoyles'])
assert any('Gargler_TabletPose8' in text for text in tower)
assert any('Gargler_TabletPose9' in text for text in tower)
assert any('Gargoyle_Switch' in text for text in tower)
for bad in ('Lib_Gargoyle','Gargler_Posed','UltraGem'):
    assert not any(bad in text for text in tower),(bad,tower)
print(f'Stage transitions, recovery constraints and {len(catalogue)} complete stage descriptions passed.')
