from pathlib import Path
from lupa.lua54 import LuaRuntime
root=Path(__file__).parent
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
local function valid()return true end
player={IsValid=valid}
enemy={IsValid=valid,HP=50,bDead=false,rewards=0}
function enemy:IsA(path)return path=="/Script/QueensDomain.FS_EnemyCharacterBase"end
function enemy:Kill(noRewards,suppressSound)
 assert(noRewards==false and suppressSound==false)
 self.HP=0;self.bDead=true;self.rewards=self.rewards+1
end
other={IsValid=valid,IsA=function()return true end,GetInstigator=function()return nil end,GetOwner=function()return nil end}
projectile={IsValid=valid,IsA=function()return true end,GetInstigator=function()return player end}
state={pawn=player,oneHit=false}
function param(value)return {get=function()return value end}end
''')
state=lua.globals().state
handler=lua.execute((root/'combat.lua').read_text(encoding='utf-8-sig'))(state)
def hit(source,damage):
    g=lua.globals()
    handler(g.param(g.enemy),None,None,g.param(source),g.param(lua.table_from({'DamageAmount':damage})))
enemy=lua.globals().enemy
hit(lua.globals().player,5)
assert enemy.HP==50
state.oneHit=True
hit(lua.globals().other,5)
assert enemy.HP==50
hit(lua.globals().player,0)
assert enemy.HP==50
hit(lua.globals().projectile,5)
assert enemy.bDead and enemy.rewards==1 and state.oneHitKills==1
hit(lua.globals().player,5)
assert enemy.rewards==1
print('One-hit toggle, ownership, zero-damage, death flow and repeat-hit guards passed.')
