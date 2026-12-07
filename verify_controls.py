from pathlib import Path
from lupa.lua54 import LuaRuntime

source = Path(__file__).with_name('core.lua').read_text(encoding='utf-8-sig')
start = source.index('    for i,row in ipairs(newRows)do')
end = source.index('    local rows=S.rows or newRows', start)
lua = LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
S={row=16};cfg={confirmBulkActions=true};descriptions={};newRows={}
executions=0;elapsed=0
function now()return elapsed end
function toast()end
for i=1,33 do newRows[i]={"action",nil,function()executions=executions+1 end}end
''')
lua.execute(source[start:end])
g = lua.globals()
action = g.newRows[16][3]
action(1,False)
assert g.executions==0 and g.S.pending.row==16
action(1,False)
assert g.executions==0, 'Repeated arrow input executed a permanent bulk action'
action(1,True)
assert g.executions==1 and g.S.pending is None
action(1,True)
g.elapsed=9000
action(1,True)
assert g.executions==1, 'Expired confirmation executed a permanent bulk action'
print('Bulk actions require a fresh Enter confirmation; arrows and expiry are safe.')
start=source.index('    local function trackGoal(index,quiet)')
end=source.index('    S.readProgress=readProgress;',start)
lua.execute('''
S={guidePhaseIndex=8,phaseFollowIndex=8,guideScroll=4,
   guidance={goals={{id="current",title="current",hint="hint"}}}}
function resolveGoal()return nil end
''')
track=lua.execute(source[start:end]+'\nreturn trackGoal')
track(1,True)
assert g.S.guidePhaseIndex==8 and g.S.guideScroll==4
track(1,False)
assert g.S.guidePhaseIndex==0 and g.S.phaseFollowIndex is None and g.S.guideScroll==0
print('Ctrl+1 restores current-stage details; background refresh preserves catalogue browsing.')
start=source.index('    local function invoke(index,delta,confirmed)')
end=source.index('    S.invoke=invoke;',start)
lua.execute('S.pawn={IsDead=true};rows={{nil,nil,function()executions=executions+1 end}};function updatePawn()return true end')
invoke=lua.execute(source[start:end]+'\nreturn invoke')
before=g.executions
invoke(1,1,True)
assert g.executions==before, 'Cheat actions executed on a dead pawn'
g.S.pawn.IsDead=False
invoke(1,1,True)
assert g.executions==before+1
print('Death blocks gameplay actions; continuing restores normal controls.')
