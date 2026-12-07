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
enemy.bDead=False;enemy.HP=50
lua.execute('enemy.Kill=function(self)self.phaseAdvanced=true end')
before=state.oneHitKills
hit(lua.globals().player,5)
assert state.oneHitKills==before, 'A phase transition was counted as a confirmed death'
print('One-hit statistics require an observed death, not just a successful Kill call.')
lua.execute('enemy.GetFullName=function()return "Queen_BP_C /Game/Queen_BP"end;enemy.phaseAdvanced=false')
hit(lua.globals().player,5)
assert not enemy.phaseAdvanced, 'Forced Kill bypassed the sword damage meter used to choose an ending'
lua.execute('enemy.GetFullName=function()return "JosamiKnight_Mace_Des_BP_C /Game/Templar"end;state.progress={flags={BloodAngelJosamiDefeated=1}}')
hit(lua.globals().player,5)
assert not enemy.phaseAdvanced, 'The kneeling reward NPC was forcibly killed after the group fight'
print('Ending damage meters and kneeling reward interactions are protected from forced Kill.')
source=(root/'core.lua').read_text(encoding='utf-8-sig')
start=source.index('    RegisterCustomEvent("Set Health Points"')
end=source.index('    for _,name in ipairs({"Interact"',start)
lua.execute('''
restores=0
S={god=true,pawn={Health=0,IsDead=true,IsValid=function()return true end}}
S.pawn["Set Health Points"]=function(self,hp)restores=restores+1;self.Health=hp end
function valid(o)return o and o:IsValid()end
function maxHP()return 100 end
function attempt(_,fn)return pcall(fn)end
function RegisterCustomEvent(_,fn)healthHandler=fn end
''')
lua.execute(source[start:end])
lua.execute('healthHandler(param(S.pawn));assert(restores==0);S.pawn.IsDead=false;healthHandler(param(S.pawn));assert(restores==1)')
print('God-mode health hooks preserve the game death/continue flow.')
