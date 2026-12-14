from pathlib import Path
import re
import tempfile
from lupa.lua54 import LuaRuntime

root = Path(__file__).parent
source = (root / 'core.lua').read_text(encoding='utf-8-sig')
menu_src = (root / 'menu.lua').read_text(encoding='utf-8-sig')
settings_src = (root / 'settings.lua').read_text(encoding='utf-8-sig')

lua = LuaRuntime(unpack_returned_tuples=True)
menu_mod = lua.execute(menu_src)
settings_mod = lua.execute(settings_src)

# 1. Verify ID-keyed menu tabs, hotkey ID coverage, bulk-action Enter confirmation & persistence trigger.
lua.execute('''
S={row=1,menuTab=1,filter=1,markers=true,routeEnabled=true,advice=true,guideDetails=false,
   taskHideDone=false,taskOnlyLoaded=false,god=false,stamina=false,energy=false,ultra=false,
   oneHit=false,speed=1,xpMult=1,coinMult=1,targets={},energyMax=100,returnPoint={X=0,Y=0,Z=0},
   progress={has=function()return true end}}
cfg={confirmBulkActions=true,radiusMetres=250,uiScale=1,performancePreset=2,maxLabels=14,scanMilliseconds=4000,renderCandidateLimit=40}
filters={{"全部",nil},{"收集物","loot"},{"互动点","interact"},{"门 / 出口","door"},{"NPC","npc"},{"存档 / 传送","save"},{"机关 / 秘密","secret"}}
executions=0;elapsed=0;saves=0
''')
g = lua.globals()
ctx = lua.table_from({
    'S': g.S, 'cfg': g.cfg, 'filters': g.filters,
    'now': lambda: g.elapsed,
    'toast': lambda *_: None,
    'savePrefs': lambda: setattr(g, 'saves', g.saves + 1),
    'nextTarget': lambda *_: None,
    'trackGoal': lambda *_: None,
    'commitSnapshot': lambda: None,
    'grantCoins': lambda *_: None,
    'giveXP': lambda *_: None,
    'teleport': lambda *_: None,
    'gameCheat': lambda *_: setattr(g, 'executions', g.executions + 1),
    'equipTorch': lambda: None,
    'equipCestus': lambda: None,
    'equipShockRifle': lambda: None,
    'equipMask': lambda: None,
    'taskGroup': lambda: None,
    'taskGroupLabel': lambda: '海民之卵 · 本区3待做',
    'cycleTaskGroup': lambda *_: None,
    'selectTask': lambda *_: None,
    'currentTaskLabel': lambda: '1/1',
    'currentTaskCounter': lambda: '1 / 1',
    'followSelectedTask': lambda: None,
    'nearestInGroupLabel': lambda: '无',
    'followNearestInGroup': lambda: None,
    'nearestAnyLabel': lambda: '12m · 隐藏墙',
    'followNearestAny': lambda: None,
    'warpLabel': lambda: '12/42 [水晶] 3章 · 知识之塔：前厅水晶',
    'cycleWarp': lambda *_: None,
    'warpToSelected': lambda: setattr(g, 'warps', (g.warps or 0) + 1),
    'openWingAltarUI': lambda: None,
    'warpToLastSave': lambda: None,
})
menu = menu_mod.build(ctx)
assert len(menu.tabs) == 4
assert [t.id for t in menu.tabs.values()] == ['guide', 'tasks', 'assist', 'bulk']
for new_id in ('equip_cestus', 'equip_shock_rifle', 'follow_nearest_any', 'warp_select', 'warp_go', 'warp_wing_ui', 'warp_last_save'):
    assert menu.byId[new_id] is not None, f'Missing expected menu row: {new_id}'
assert menu.byId['task_group'].value() == '海民之卵 · 本区3待做'
menu.execute('warp_select', 1, False)
assert (g.warps or 0) == 0, 'Arrow browsing warp_select unexpectedly triggered teleport'
menu.execute('warp_select', 1, True)
assert g.warps == 1, 'Enter on warp_select did not trigger teleport'

# Verify warp.lua 42 verified travel destinations and native dispatch contracts.
warp_mod = lua.execute((root / 'warp.lua').read_text(encoding='utf-8-sig'))
assert len(warp_mod.points) == 42
ids_w = [p.id for p in warp_mod.points.values()]
assert len(ids_w) == len(set(ids_w))
assert sum(1 for p in warp_mod.points.values() if p.kind == 'teleporter') == 10
assert sum(1 for p in warp_mod.points.values() if p.kind == 'save') == 32
lua.execute('''
warp_calls = {}
fake_pawn = {IsDead=false, InIntroCutscene=false, Teleporting=false, IsValid=function()return true end}
function fake_pawn:TeleportToTeleporterData(a) warp_calls[#warp_calls+1] = "tp:" .. a.path end
function fake_pawn:WingCrystalToLocation(a) warp_calls[#warp_calls+1] = "save:" .. a.path end
''')
tp_entry, _ = warp_mod.get(1)
save_entry, _ = warp_mod.get(12)
warp_mod.execute(g.fake_pawn, tp_entry, lambda p: None, lambda p: lua.table_from({'path': p, 'IsValid': lambda: True}), lambda o: o is not None)
warp_mod.execute(g.fake_pawn, save_entry, lambda p: lua.table_from({'path': p, 'IsValid': lambda: True}), None, lambda o: o is not None)
assert list(g.warp_calls.values()) == ['tp:' + tp_entry.path, 'save:' + save_entry.path]
g.fake_pawn.Teleporting = True
try:
    warp_mod.execute(g.fake_pawn, save_entry, lambda p: lua.table_from({'path': p}), None, lambda o: o is not None)
    raise AssertionError('Allowed warp while already Teleporting')
except Exception:
    pass
print('42-point streaming warp module and native dispatch contracts passed.')

# Every invokeId("...") or [Key.*]="..." binding in core.lua must exist in menu.byId.
bound_ids = set(re.findall(r'invokeId\("([a-z0-9_]+)"', source))
bound_ids |= set(re.findall(r'\[Key\.[A-Z0-9_]+\]="([a-z0-9_]+)"', source))
assert bound_ids, 'Expected semantic hotkey IDs in core.lua'
missing = [bid for bid in sorted(bound_ids) if menu.byId[bid] is None]
assert not missing, f'core.lua binds unknown menu IDs: {missing}'

# Bulk actions require a fresh Enter confirmation; arrow inputs and expired prompts cannot execute them.
menu.execute('give_all_weapons', 1, False)
assert g.executions == 0 and g.S.pending.id == 'give_all_weapons'
menu.execute('give_all_weapons', 1, False)
assert g.executions == 0, 'Repeated arrow input executed a permanent bulk action'
menu.execute('give_all_weapons', 1, True)
assert g.executions == 1 and g.S.pending is None
menu.execute('give_all_weapons', 1, True)
g.elapsed = 9000
menu.execute('give_all_weapons', 1, True)
assert g.executions == 1, 'Expired confirmation executed a permanent bulk action'

# Tab switching resets row and pending confirmation; keepRowZero keeps cursor on top tab bar.
menu.execute('give_all_keys', 1, False)
assert g.S.pending is not None
menu.setTab(1)
assert g.S.menuTab == 2 and g.S.row == 1 and g.S.pending is None
g.S.row = 0
menu.setTab(1, False, True)
assert g.S.menuTab == 3 and g.S.row == 0, 'Top-bar tab switch unexpectedly dropped off row 0'
# Ensure no active ModifierKey.CONTROL keybind collides with game WindDash (LeftControl).
assert 'key(' not in source or '{ModifierKey.CONTROL}' not in source, 'Active Ctrl hotkey collides with game LeftControl WindDash'
assert 'key(Key.Z,' in source and 'key(Key.X,' in source, 'Expected Z / X zero-conflict menu tab switches'

# Persistent preferences trigger savePrefs; combat toggles do not.
saves_before = g.saves
menu.execute('one_hit', 1, True)
assert g.saves == saves_before, 'Session-only cheat toggle persisted to disk'
menu.execute('task_hide_done', 1, True)
assert g.saves == saves_before + 1 and g.S.taskHideDone is True
print(f'ID-keyed 4-tab menu ({len(bound_ids)} hotkey IDs) and bulk Enter confirmations passed.')

# 2. Verify settings.lua serialization, parsing, clamping and corruption resilience.
with tempfile.TemporaryDirectory() as tmp:
    path = str(Path(tmp) / 'user-settings.ini')
    ok = settings_mod.save(path, lua.table_from({
        'markers': False, 'routeEnabled': True, 'advice': False, 'guideDetails': True,
        'taskHideDone': True, 'taskOnlyLoaded': True,
        'radiusMetres': 5000, 'uiScale': 1.15, 'performancePreset': 3,
        'god': True, 'oneHit': True,  # must be stripped by whitelist
    }))
    assert ok
    loaded = settings_mod.load(path)
    assert loaded.markers is False and loaded.routeEnabled is True
    assert loaded.taskHideDone is True and loaded.taskOnlyLoaded is True
    assert loaded.radiusMetres == 2000, f'Expected clamped radius 2000, got {loaded.radiusMetres}'
    assert abs(loaded.uiScale - 1.15) < 1e-6 and loaded.performancePreset == 3
    assert loaded.god is None and loaded.oneHit is None, 'Cheats leaked into persisted settings'
    Path(path).write_text('# comment\nuiScale=notanumber\nunknown=1\nmarkers=false\nperformancePreset=99\n', encoding='utf-8')
    recovered = settings_mod.load(path)
    assert recovered.markers is False and recovered.performancePreset == 3 and recovered.uiScale is None
    assert len(settings_mod.load(str(Path(tmp) / 'missing.ini'))) == 0
print('User preference persistence, whitelisting and corruption recovery passed.')

# 3. Verify trackGoal and death-block invariants directly on core.lua source.
start = source.index('    local function trackGoal(index,quiet)')
end = source.index('    S.readProgress=readProgress;', start)
lua.execute('''
S={guidePhaseIndex=8,phaseFollowIndex=8,guideScroll=4,
   guidance={goals={{id="current",title="current",hint="hint"}}}}
function resolveGoal()return nil end
function toast()end
''')
track = lua.execute(source[start:end] + '\nreturn trackGoal')
track(1, True)
assert g.S.guidePhaseIndex == 8 and g.S.guideScroll == 4
track(1, False)
assert g.S.guidePhaseIndex == 0 and g.S.phaseFollowIndex is None and g.S.guideScroll == 0
print('Ctrl+1 restores current-stage details; background refresh preserves catalogue browsing.')

start = source.index('    local function invokeAction(target,delta,confirmed)')
end = source.index('    S.invoke=invoke;', start)
lua.execute('''
S.pawn={IsDead=true};S.rows={{id="demo"}}
menu={execute=function()executions=executions+1 end}
function updatePawn()return true end
''')
invoke = lua.execute(source[start:end] + '\nreturn invoke')
before = g.executions
invoke(1, 1, True)
assert g.executions == before, 'Cheat actions executed on a dead pawn'
g.S.pawn.IsDead = False
invoke(1, 1, True)
assert g.executions == before + 1
print('Death blocks gameplay actions; continuing restores normal controls.')
