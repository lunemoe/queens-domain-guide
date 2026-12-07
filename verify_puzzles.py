from pathlib import Path
from lupa.lua54 import LuaRuntime

source=Path(__file__).with_name('scene.lua').read_text(encoding='utf-8-sig')
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
function valid(o)return o~=nil end
function property(o,key)return o and o[key]end
function refreshKey()end
aquaDoors={};objectives={}
nodes={};for i=1,19 do nodes[i]={Power=false}end
network={AllNodes={ForEach=function(_,cb)for _,n in ipairs(nodes)do
 cb({type=function()return "RemoteUnrealParam"end,get=function()return n end})end end}}
actor={Activated=false,PuzzleController={ElecNodeNetworkScript=network}}
objectives[1]={actor=actor,role="terminal",nodeCount=19}
scene={}
''')
if '    local function terminalInfo(a)' in source:
    start=source.index('    local function terminalInfo(a)')
    end=source.index('    local function describe(',start)
    lua.execute(source[start:end].replace('local function terminalInfo','function terminalInfo',1))
start=source.index('    function scene.puzzles()')
end=source.index('    function scene.inspect(',start)
lua.execute(source[start:end])
read=lua.globals().scene.puzzles
assert read().towers[19] is not True, 'An inactive terminal with unpowered nodes is not a solved tower'
lua.execute('for _,n in ipairs(nodes)do n.Power=true end')
assert read().towers[19] is True
lua.globals().nodes[1].Power=None
assert read().towers[19] is None, 'Unreadable node states must remain unknown'
print('Tower completion requires both terminal shutdown and all readable nodes powered.')
