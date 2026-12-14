from pathlib import Path
from lupa.lua54 import LuaRuntime

root = Path(__file__).parent
lua = LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
function valid(o)return o and o:IsValid()end
function param(v)return {get=function()return v end}end
local function map(values)
 return {ForEach=function(_,cb)for k,v in pairs(values)do cb(param(k),param(v))end end}
end
S={pawn={GetFullName=function()return "player"end},seenSave=1,itemSeen={}}
save={address=1,IsValid=function()return true end,GetAddress=function(self)return self.address end,
 InventoryContents=map({}),NamedSaveData=map({}),Equipment=map({}),
 ShopPurchases=map({[{ToString=function()return "upgrade_energycap_half"end}]=1})}
save.Reflection=function()return {GetProperty=function()return {IsValid=function()return true end}end}end
local enemy={IsValid=function()return true end,GetFullName=function()return "boss"end}
save.KilledEnemyCounts=map({[enemy]=1})
function activeSave()return save end
local knight="/KeyItems/Memento_Content/Knight_Memento_Item"
local chef="/KeyItems/Memento_Content/Chef_Memento_Item"
scene={progress=function()return {}end,
 puzzles=function()return {insertedItems={[knight]=true,[chef]=true}}end,
 kills=function()return {boss=3}end,history=function()return {[knight]=1}end,
 clear=function()scene.clearCalls=(scene.clearCalls or 0)+1 end,states=function()return {}end}
cfg={}
''')
if (root/'progress.lua').exists():
    lua.globals().cfg.progressBuilder=lua.execute((root/'progress.lua').read_text(encoding='utf-8-sig'))
source=(root/'core.lua').read_text(encoding='utf-8-sig')
start=source.index('    local function readProgress()')
end=source.index('    local function resolveGoal(goal)',start)
read=lua.execute(source[start:end]+'\nreturn readProgress')
read()
facts=lua.globals().S.progress
assert facts.foundCount('/Memento_Content/')==2, 'Inserted memories are lost or double-counted'
assert facts.kills.boss==3, 'Stale saved kill counts overwrite current kills'
assert facts.shopPurchases['upgrade_energycap_half']==1, 'ShopPurchases was not read from active save'
lua.globals().save.address=2
read()
assert lua.globals().scene.clearCalls==1, 'Changing saves retains the previous save world/history'
print('Production progress reads preserve inserted memories, fresh kills and save isolation.')
build=lua.execute((root/'progress.lua').read_text(encoding='utf-8-sig'))
path='/Game/Items/KeyItems/Memento_Content/Knight_Memento_Item.Knight_Memento_Item'
f=lua.table_from({'puzzles':lua.table(), 'inventory':lua.table_from([
    lua.table_from({'path':'FS_ItemData_C '+path,'label':'memory','count':9})])})
build(f,lua.table_from({path:1}))
assert f.foundDistinctCount('/Memento_Content/')==1, 'Object class prefixes double-count the same asset'
assert f.foundCount('/Memento_Content/')==9 and f.hasNamed('memory')
print('Full object names and asset paths are canonicalized; duplicate copies cannot replace distinct keys.')
f.flags=lua.table_from({'WindGemsAcquired':2})
f.beacons=lua.table_from({1:True,2:False,3:False})
f.inventory=lua.table_from([
    lua.table_from({'path':'/Weapons/Torch/Torch_Item','count':1}),
    lua.table_from({'path':'/AquaDoorKey/AquaDoorKey_00','count':4})])
build(f,lua.table())
base=lua.execute((root/'guidance.lua').read_text(encoding='utf-8-sig'))
phase=lua.execute((root/'phases.lua').read_text(encoding='utf-8-sig'))
assert phase(f,base(f)).main.id=='water-slates', 'Four copies of one slate bypassed the four distinct-key requirement'
print('The production planner requires four different slates, not four copies.')
f.flags=lua.table_from({'WindGemsAcquired':5,'Ending1Complete':1})
f.inventory=lua.table_from([
    lua.table_from({'path':'/RuneVisionAccessory/RuneVisionUnlock2.','count':1}),
    lua.table_from({'path':'/KeyItems/Ros_Orb/Ros_Orb_Item.Ros_Orb_Item','count':3})])
build(f,lua.table())
assert phase(f,base(f)).main.id=='record-herald', 'Three record orbs share one item asset and must be counted by quantity'
print('Shared-asset record orbs use quantities; three collected orbs advance to the herald.')
f.flags=lua.table_from({'WindGemsAcquired':3})
f.inventory=lua.table()
f.puzzles=lua.table_from({'threeKeyVaultNear':True,'threeKeyVaultOpen':False,
    'insertedItems':lua.table_from({'/TridentKeys/TridentKey_00':True,'/TridentKeys/TridentKey_01':True})})
build(f,lua.table())
assert phase(f,base(f)).main.id=='royal-yepo', 'An optional vault or inserted keys blocked mandatory royal guards'
print('Optional three-key vaults and temporarily inserted keys never block the royal-guard main route.')
