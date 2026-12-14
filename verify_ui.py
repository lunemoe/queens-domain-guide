from pathlib import Path
from lupa.lua54 import LuaRuntime
root=Path(__file__).parent
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
Key=setmetatable({}, {__index=function(t,k)local n=0;for _ in pairs(t)do n=n+1 end;rawset(t,k,n+1);return n+1 end})
ModifierKey={CONTROL=17,SHIFT=16}
function RegisterCustomEvent()end
function UnregisterCustomEvent()end
function RegisterKeyBind()end
function IsKeyBindRegistered()return false end
function LoopInGameThreadWithDelay()return 1 end
function CancelDelayedAction()end
local function valid()return true end
local p={IsValid=valid,IsDead=false,InIntroCutscene=false,InteractionDistance=175}
function p:K2_GetActorLocation()return {X=0,Y=0,Z=100}end
local pc={IsValid=valid,Pawn=p}
function pc:ProjectWorldLocationToScreen(q,out)out.X=640;out.Y=620;return true end
local a={IsValid=valid,Acquired=false,bHidden=false}
function a:IsActorBeingDestroyed()return false end
function a:K2_GetActorLocation()return {X=160,Y=0,Z=100}end
local t={actor=a,loc={X=160,Y=0,Z=100},distance=1.6,label="匕首腰带",category="loot",pickup=true}
QueensGuide={pawn=p,controller=pc,menu=false,row=1,filter=1,markers=true,
 routeEnabled=true,routeMode="导航路线",target=t,targets={t},actors={},points={},
 errors={},classCache={},labelCache={},toastUntil=0,coinGuard=false,speed=1,
 xpMult=1,coinMult=1,advice=false,god=false,stamina=false,energy=false,ultra=false}
package.loaded.UEHelpers={GetPlayerController=function()return pc end}
hud={Canvas={IsValid=valid,SizeX=1280,SizeY=720},texts={}}
function hud:DrawText(s)self.texts[#self.texts+1]=s end
function hud:DrawRect()end
function hud:DrawLine()end
''')
cfg=lua.execute((root/'config.lua').read_text(encoding='utf-8-sig'))
ui=lua.execute((root/'ui.lua').read_text(encoding='utf-8-sig'))
state=lua.globals().QueensGuide
state.targetInfo=lua.table_from({'heightMetres':2.5,'canInteract':True,'reachMetres':1.75,'distance':1.6})
renderer=ui.create(cfg)
renderer.draw(renderer,lua.globals().hud,state)
texts=list(lua.globals().hud.texts.values())
assert any('已到达' in s for s in texts),f'Near an uncollected item (1.6m), arrival instructions are missing: {texts}'
assert any('拾取' in s or '互动' in s for s in texts),'The arrival state must explain how to collect the item.'
assert any('抬头' in s for s in texts),'The target is above the player; the arrival hint must say to look up.'
print('Nearby-item arrival guidance passed.')
def measure(value):
    return sum(7 if ord(ch)<128 else 14 for ch in value)
for width in (140,220,320):
    lines=ui.wrap('匕首腰带挂在上方，靠近后对准模型按 E 拾取。',width,measure)
    assert all(measure(value)<=width for value in lines.values())
    assert measure(ui.fit('匕首腰带（获得后可投掷匕首）',width,measure))<=width
assert ui.clip(-100,50,200,50,1280,720)==(0,50,200,50)
assert ui.clip(-100,-100,-20,-20,1280,720) is None
print('Chinese wrapping, clipping and ellipsis checks passed.')

# Count measured glyphs instead of relying on noisy timing: long instructions must scale linearly.
sample = '沿走廊上楼，打开机关后返回人物处交谈。' * 160
measured = 0
def counted(value):
    global measured
    measured += len(value)
    return measure(value)
lines = ui.wrap(sample, 420, counted)
assert ''.join(lines.values()) == sample
assert all(measure(value) <= 420 for value in lines.values())
assert measured <= len(sample)*5, f'Long guide wrapping repeatedly measured growing prefixes: {measured} glyphs'
print('Long guide layout has linear text-measurement work.')
lua.globals().hud.texts=lua.table()
state.targetInfo=lua.table_from({'actionKind':'mirror','hint':'使用回忆镜，再与鬼魂交谈领取回忆。', 'reachMetres':4,'distance':1.6})
renderer.draw(renderer,lua.globals().hud,state)
assert any('交谈' in s for s in lua.globals().hud.texts.values()), 'A mirror task was displayed as an ordinary pickup'
state.target=None;state.scanning=False
state.activeGoal=lua.table_from({'noWorldTarget':True,'hint':'装备并升级当前武器。'})
lua.globals().hud.texts=lua.table()
renderer.draw(renderer,lua.globals().hud,state)
assert any('武器升级' in s for s in lua.globals().hud.texts.values()), 'A menu operation was described as an unloaded world target'
state.activeGoal=lua.table_from({'noWorldTarget':False,'areaLabel':'戴姆波陵墓（中层大厅）','travelHint':'在知识之塔用酸匕首破肉瘤过桥进入','hint':'前往中层大厅。'})
lua.globals().hud.texts=lua.table()
renderer.draw(renderer,lua.globals().hud,state)
unloaded_texts=list(lua.globals().hud.texts.values())
assert any('戴姆波陵墓（中层大厅）' in s for s in unloaded_texts), 'Unloaded target did not show its Chinese area label'
assert any('酸匕首' in s for s in unloaded_texts), 'Unloaded target did not show its travelHint'
state.menu=True;state.menuTab=1;state.row=1
tab1_rows=lua.table_from([lua.table_from({'id':'r1',1:'路线指引',2:lambda:'开启','description':'说明'})])
tab2_rows=lua.table_from([lua.table_from({'id':'b1',1:'获得全部武器','permanent':True,'description':'写入存档'})])
state.menuTabs=lua.table_from([
    lua.table_from({'id':'guide','title':'指引与攻略','rows':tab1_rows}),
    lua.table_from({'id':'bulk','title':'批量发放','rows':tab2_rows}),
])
state.rows=tab1_rows
lua.globals().hud.texts=lua.table()
renderer.draw(renderer,lua.globals().hud,state)
menu_texts=list(lua.globals().hud.texts.values())
assert any('指引与攻略' in s for s in menu_texts) and any('批量发放' in s for s in menu_texts), f'Menu tabs not rendered: {menu_texts}'
# Verify top-bar focus (row=0) clearly indicates Left/Right tab switching.
state.row=0
lua.globals().hud.texts=lua.table()
renderer.draw(renderer,lua.globals().hud,state)
topbar_texts=list(lua.globals().hud.texts.values())
assert any('顶部分区栏' in s for s in topbar_texts) and any('« 1 指引与攻略 »' in s for s in topbar_texts), f'Top-bar focus not rendered: {topbar_texts}'
state.row=1
# Verify Ctrl+H detail panel renders progressText, high-visibility tip, and scroll range footer.
state.menu=False;state.guideDetails=True;state.guideScroll=0
state.activeGoal=lua.table_from({
    'id':'evo:wooden_club','title':'进化 03 · 木棒 → 普维玛的祝福宝珠','areaLabel':'尼亚希德地下墓室',
    'loaded':False,'completed':False,'progressText':'已持有木棒 · 命中敌人练至 Lv.10 进化',
    'detail':lua.table_from({
        'need':'打开地下墓室。',
        'steps':lua.table_from([f'详细步骤 {i}：沿路线前进并确认机关状态，留意周围隐藏通道与补给点。' for i in range(1,14)]),
        'done':'已获得进化成品。','tip':'千万别卖掉木棒。',
    }),
})
lua.globals().hud.texts=lua.table()
renderer.draw(renderer,lua.globals().hud,state)
detail_texts=list(lua.globals().hud.texts.values())
assert any('当前状态：' in s for s in detail_texts), f'Detail panel missing progressText: {detail_texts}'
assert any('第 1–' in s and '行' in s for s in detail_texts), f'Long detail panel missing scroll range indicator: {detail_texts}'
print('Mirror follow-up, area hints, tabbed menu, detail scroll indicator and menu-only task prompts passed.')
