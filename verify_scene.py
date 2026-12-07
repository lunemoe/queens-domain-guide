from pathlib import Path
from lupa.lua54 import LuaRuntime
root=Path(__file__).parent
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
local function valid()return true end
local function name(s)return {ToString=function()return s end}end
local function class(id,props,n)
 return {IsValid=valid,GetAddress=function()return id end,GetFName=function()return name(n)end,GetFullName=function()return "/Game/"..n end,props=props}
end
local function reflect(o)return {GetProperty=function(_,k)return {IsValid=function()return o.cl.props[k]or false end}end}end
local itemClass=class(10,{Name=true},"FS_ItemData_C")
local function item(label)return {IsValid=valid,cl=itemClass,GetClass=function()return itemClass end,Reflection=reflect,Name=name(label)}end
local assets={belt=item("匕首腰带"),dagger=item("投掷匕首")}
local mesh={IsValid=valid,IsA=function()return true end,K2_GetComponentLocation=function()return {X=160,Y=0,Z=360}end}
local actorClass=class(20,{ItemsToGrant=true,PickupGraphics=true},"Knifebelt_Pickup_C")
local function soft(path)return {GetObjectID=function()return {GetAssetPathName=function()return name(path)end}end}end
local a={IsValid=valid,cl=actorClass,Acquired=false,bHidden=false,PickupGraphics=mesh}
function a:GetClass()return self.cl end
a.Reflection=reflect
function a:GetAddress()return 100 end
function a:GetFullName()return "/Game/Knifebelt_Pickup_C"end
function a:IsA()return true end
function a:IsActorBeingDestroyed()return false end
function a:K2_GetActorLocation()return {X=160,Y=0,Z=100}end
function a:GetInteractInfo(_,can,override)can.IsInteractible=true;override.EnableInteractDistanceOverride=false end
a.ItemsToGrant={ForEach=function(_,cb)
 cb({get=function()return soft("dagger")end});cb({get=function()return soft("belt")end})
end}
local b={};for k,v in pairs(a)do b[k]=v end
function b:GetAddress()return 101 end
function b:K2_GetActorLocation()return {X=300,Y=0,Z=100}end
local far={};for k,v in pairs(b)do far[k]=v end
function far:GetAddress()return 103 end
function far:K2_GetActorLocation()return {X=30000,Y=0,Z=100}end
local interactionClass=class(30,{["Current Interact Actor"]=true},"Interaction")
local interaction={IsValid=valid,cl=interactionClass,["Current Interact Actor"]=a,Reflection=reflect,GetClass=function()return interactionClass end}
local playerClass=class(40,{PlayerInteractionComponent=true},"Player")
player={IsValid=valid,cl=playerClass,InteractionDistance=175,PlayerInteractionComponent=interaction,Reflection=reflect,GetClass=function()return playerClass end,K2_GetActorLocation=function()return {X=0,Y=0,Z=100}end}
local function param(actor)return {type=function()return "RemoteUnrealParam"end,get=function()return actor end}end
local beaconClass=class(50,{Lit=true,Gargoyle_Switch_Fire=true},"Gargoyle_Switch_C")
local beacon={};for k,v in pairs(a)do beacon[k]=v end
beacon.cl=beaconClass;beacon.Lit=false;beacon.SwitchIndex=0;beacon.Gargoyle_Switch_Fire=mesh
function beacon:IsA()return false end
function beacon:GetAddress()return 102 end
function beacon:GetFullName()return "/Game/Gargoyle_Switch_C"end
local gs={IsValid=valid,GetAllActorsWithInterface=function(_,p,i,out)out[1]=param(a);out[2]=param(b);out[3]=param(far)end,
 GetAllActorsOfClass=function(_,p,i,out)out[1]=param(beacon)end}
local ks={IsValid=valid,GetComponentBounds=function(_,m,out,ext)
 out.X=160;out.Y=0;out.Z=360;ext.X=10;ext.Y=10;ext.Z=20
end}
local keyClass=class(60,{ContainedKey=true,KeyMesh=true},"AQR_KeyRecepticle_BP_C")
local key=item("三叉戟钥匙（祖母绿）")
function key:GetFullName()return "/Game/Items/KeyItems/TridentKeys/TridentKey_01_Data.TridentKey_01_Data"end
local station={};for k,v in pairs(a)do station[k]=v end
station.cl=keyClass;station.ContainedKey=key;station.KeyMesh=mesh;station.PickupGraphics=nil
function station:IsA()return false end
function station:GetAddress()return 110 end
function station:GetFullName()return "/Game/AQR_KeyRecepticle_BP_C"end
testStation=station;testGameplay=gs;testParam=param
testMemoryClass=class(61,{ContainedKey=true,KeyMesh=true},"MementoRecepticle_C")
testMemory=item("骑士回忆")
function testMemory:GetFullName()return "/Game/Items/KeyItems/Memento_Content/Knight_Memento_Item.Knight_Memento_Item"end
function StaticFindObject(path)
 if path:find("AquaDoor_00")then return {IsValid=function()return false end}end
 if path:match("_C$")and not path:find("InteractibleInterface")and not path:find("Gargoyle_Switch")then return {IsValid=function()return false end}end
 if path:find("GameplayStatics")then return gs end
 if path:find("KismetSystemLibrary")then return ks end
 return assets[path]or {IsValid=valid}
end
function FindAllOf()error("Global object enumeration is forbidden in scene discovery")end
testActor=a
testBeacon=beacon
''')
cfg=lua.table_from({'radiusMetres':250,'scanBudgetMs':1000,'scanBatchSize':1,'includeHidden':False})
scene=lua.execute((root/'scene.lua').read_text(encoding='utf-8-sig'))(cfg)
assert scene.request(lua.globals().player)
assert scene.step() is False
assert scene.step() is False
assert scene.step() is False
assert scene.step() is True
records,pending=scene.snapshot()
assert len(records)==3 and not pending
assert len(scene.objectives())==4
assert any(scene.objectives()[i].distance==300 for i in range(1,5))
assert records[1].label=='匕首腰带'
assert records[1].markerLoc.Z==360
info=scene.inspect(lua.globals().player,records[1])
assert info.heightMetres==2.6 and info.focused and info.canInteract
beacon_record=next(records[i] for i in range(1,len(records)+1) if records[i].beacon)
assert beacon_record.actionKind=='fire' and beacon_record.beaconIndex==1
assert scene.progress()[1] is False
assert scene.inspect(lua.globals().player,beacon_record).actionKind=='fire'
lua.globals().testBeacon.Lit=True
assert scene.progress()[1] is True
lua.globals().testActor.Acquired=True
scene.invalidate(lua.globals().testActor)
assert records[1].available is False
assert scene.request(lua.globals().player)
while not scene.step():pass
records,pending=scene.snapshot()
assert len(records)==2
print('Scene batches, actual-model anchors, stable item names and pickup invalidation passed.')
lua.execute('testActor.GetAddress=function()return 200 end')
assert scene.request(lua.globals().player)
while not scene.step():pass
assert scene.history().belt==1, 'Recreating the same placed pickup inflated acquired-item quantities'
print('Placed-pickup history is stable across UObject address changes.')
lua.execute('testGameplay.GetAllActorsWithInterface=function(_,p,i,out)out[1]=testParam(testStation)end')
scene.clear()
assert scene.request(lua.globals().player)
while not scene.step():pass
records,_=scene.snapshot()
station=next(records[i] for i in range(1,len(records)+1) if records[i].role=='key-receptacle')
path='/Game/Items/KeyItems/TridentKeys/TridentKey_01_Data.TridentKey_01_Data'
assert station.keyPath==path and '祖母绿' in station.label
assert scene.puzzles().insertedTridentKeys[path] is True
assert '取回' in scene.inspect(lua.globals().player,station).hint
lua.globals().testStation.ContainedKey=None
assert scene.puzzles().insertedTridentKeys[path] is None
assert station.keyPath is None and station.label.endswith('空')
print('Native ContainedKey mapping, inserted-key progress and empty-station invalidation passed.')
lua.execute('testStation.KeyMesh={IsValid=function()return true end}')
scene.clear()
assert scene.request(lua.globals().player)
while not scene.step():pass
records,_=scene.snapshot()
assert scene.metrics.lastError is None
assert any(records[i].role=='key-receptacle' for i in range(1,len(records)+1))
print('Valid non-component KeyMesh values cannot abort objective discovery.')
lua.execute('testStation.cl=testMemoryClass;testStation.ContainedKey=testMemory;testStation.bHidden=true')
scene.clear()
assert scene.request(lua.globals().player)
while not scene.step():pass
assert scene.history()['/Game/Items/KeyItems/Memento_Content/Knight_Memento_Item.Knight_Memento_Item']==1
print('Already-filled hidden memory slots are observed before render eligibility filtering.')

# The two tower interior switches share the exterior beacon class and switch indices.
lua.execute('''
testGameplay.GetAllActorsWithInterface=function()end
testBeacon.GetFullName=function()return "Gargoyle_Switch_C /Game/RuinsLevel/Maps/300_LIB.300_LIB:PersistentLevel.Gargler_TabletPose8"end
testBeacon.Lit=true
''')
scene.clear()
assert scene.request(lua.globals().player)
while not scene.step(): pass
assert scene.progress()[1] is None, 'An interior III/VII switch falsely lit an exterior story beacon'
interior=scene.objectives()[1]
assert interior.role=='tower-switch' and interior.actionKind=='fire'
assert scene.puzzles().towerLit==1
print('Interior III/VII switches cannot satisfy exterior beacon progress.')
lua.execute('''
local oldFind=StaticFindObject
testRuneClass={IsValid=function()return true end,GetAddress=function()return 62 end,
 GetFName=function()return {ToString=function()return "Puwema_Rune_BP_C"end}end,
 GetFullName=function()return "/Game/Puwema_Rune_BP_C"end,props={ToggledOn=true}}
function StaticFindObject(path)
 if path:find("/RuneButton.",1,true)then return testRuneClass end
 return oldFind(path)
end
testStation.cl=testRuneClass;testStation.ToggledOn=true;testStation.bHidden=false
testStation.GetFullName=function()return "Puwema_Rune_BP_C /Game/RuinsLevel/Maps/450_MAUS_darkmaze.450_MAUS_darkmaze:PersistentLevel.Puwema_Rune"end
testGameplay.GetAllActorsOfClass=function(_,p,cl,out)if cl==testRuneClass then out[1]=testParam(testStation)end end
''')
scene=lua.execute((root/'scene.lua').read_text(encoding='utf-8-sig'))(cfg)
assert scene.request(lua.globals().player)
while not scene.step():pass
assert scene.objectives()[1].runeGroup=='puwema', 'The actual six Puwema subclasses were excluded from the early temple sigils'
print('Actual Puwema sigil subclasses in the dark maze remain on the early main route.')
