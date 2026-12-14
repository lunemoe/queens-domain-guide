-- The renderer consumes cached scene snapshots; it never enumerates game actors.
local UI={}
function UI.clip(x1,y1,x2,y2,w,h)
    if x1>=0 and x1<=w and x2>=0 and x2<=w and y1>=0 and y1<=h and y2>=0 and y2<=h then return x1,y1,x2,y2 end
    local dx,dy=x2-x1,y2-y1;local low,high=0,1
    for _,e in ipairs({{-dx,x1},{dx,w-x1},{-dy,y1},{dy,h-y1}})do
        local p,q=e[1],e[2]
        if p==0 then if q<0 then return end
        else local r=q/p;if p<0 then low=math.max(low,r)else high=math.min(high,r)end;if low>high then return end end
    end
    return x1+dx*low,y1+dy*low,x1+dx*high,y1+dy*high
end
function UI.overlap(a,b,padding)
    padding=padding or 0
    return a.x<b.x+b.w+padding and b.x<a.x+a.w+padding and a.y<b.y+b.h+padding and b.y<a.y+a.h+padding
end
function UI.fit(text,width,measure)
    if measure(text)<=width then return text end
    if measure("…")>width then return ""end
    local chars={};for _,cp in utf8.codes(text)do chars[#chars+1]=utf8.char(cp)end
    local low,high=0,#chars
    while low<high do
        local mid=math.ceil((low+high)/2)
        if measure(table.concat(chars,"",1,mid).."…")<=width then low=mid else high=mid-1 end
    end
    return table.concat(chars,"",1,low).."…"
end
function UI.wrap(text,width,measure)
    local lines,current,length,widths={},{},0,{}
    local function flush()
        local value=table.concat(current)
        -- Verify actual font kerning once per line. Split only if measured glyph widths underestimated it.
        while #current>1 and measure(value)>width do
            local low,high=1,#current-1
            while low<high do
                local mid=math.ceil((low+high)/2)
                if measure(table.concat(current,"",1,mid))<=width then low=mid else high=mid-1 end
            end
            lines[#lines+1]=table.concat(current,"",1,low)
            local rest={};for i=low+1,#current do rest[#rest+1]=current[i]end
            current=rest;value=table.concat(current)
        end
        lines[#lines+1]=value;current={};length=0
    end
    for _,cp in utf8.codes(text)do
        local ch=utf8.char(cp)
        if ch=="\n"then flush()
        else
            if not widths[ch]then widths[ch]=measure(ch)end
            local size=widths[ch]
            if #current>0 and length+size>width then flush()end
            current[#current+1]=ch;length=length+size
        end
    end
    if #current>0 then flush()end
    return lines
end
local C={
    white={R=.93,G=.96,B=1,A=1},muted={R=.58,G=.66,B=.72,A=1},
    green={R=.2,G=1,B=.75,A=1},amber={R=1,G=.72,B=.3,A=1},
    panel={R=.015,G=.03,B=.045,A=.94},selected={R=.04,G=.19,B=.17,A=.97},
    shadow={R=0,G=0,B=0,A=.8},loot={R=1,G=.8,B=.25,A=1},
    npc={R=1,G=.5,B=.72,A=1},save={R=.2,G=1,B=.75,A=1},
    secret={R=.78,G=.55,B=1,A=1},door={R=1,G=.62,B=.25,A=1},interact={R=.4,G=.78,B=1,A=1},
}
function UI.create(cfg)
    local widths,entries={},0
    local layouts,layoutEntries={},0
    local widthKeys,layoutKeys={},{}
    local detailCache
    local renderer={}
    function renderer:draw(hud,s)
        if not s.pawn or not s.controller or s.dead or s.intro then return end
        local canvas=hud.Canvas
        if not canvas or not canvas:IsValid()then return end
        local w,h=canvas.SizeX,canvas.SizeY
        if w<200 or h<200 then return end
        local scale=math.max(.55,math.min(1.5,math.min(w/1600,h/900)))*(cfg.uiScale or 1)
        local margin=20*scale
        local occupied={}
        local function measure(value,size)
            local k=tostring(scale)..":"..tostring(size)..":"..value
            if widths[k]then return widths[k]end
            local xx,yy={},{}
            local ok=pcall(function()hud:GetTextSize(value,xx,yy,nil,size*scale)end)
            local width=ok and xx.OutWidth or nil
            if not width or width<=0 then
                width=0;for _,cp in utf8.codes(value)do width=width+(cp<128 and 7 or 14)*size*scale end
            end
            entries=entries%2048+1
            if widthKeys[entries]then widths[widthKeys[entries]]=nil end
            widthKeys[entries]=k
            widths[k]=width;return width
        end
        local function text(value,x,y,color,size,maxWidth)
            size=size or 1.15;value=tostring(value)
            if maxWidth then value=UI.fit(value,maxWidth,function(v)return measure(v,size)end)end
            hud:DrawText(value,color or C.white,x,y,nil,size*scale,false)
        end
        local function wrap(value,width,size)
            local key=tostring(scale)..":"..tostring(size)..":"..tostring(width)..":"..value
            if layouts[key]then return layouts[key]end
            local result=UI.wrap(value,width,function(v)return measure(v,size)end)
            layoutEntries=layoutEntries%512+1
            if layoutKeys[layoutEntries]then layouts[layoutKeys[layoutEntries]]=nil end
            layoutKeys[layoutEntries]=key
            layouts[key]=result;return result
        end
        local function box(x,y,ww,hh,color,reserve)
            hud:DrawRect(color or C.panel,x,y,ww,hh)
            if reserve then occupied[#occupied+1]={x=x,y=y,w=ww,h=hh}end
        end
        local function line(x1,y1,x2,y2,color,width)
            local a,b,c,d=UI.clip(x1,y1,x2,y2,w,h)
            if a then hud:DrawLine(a,b,c,d,color,width or 2);return true end
        end
        local function arrow(x,y,angle,color,size)
            size=size or 12*scale
            line(x,y,x-math.cos(angle-.55)*size,y-math.sin(angle-.55)*size,color,3)
            line(x,y,x-math.cos(angle+.55)*size,y-math.sin(angle+.55)*size,color,3)
        end
        local function project(q,z)
            local out={}
            if s.controller:ProjectWorldLocationToScreen({X=q.X,Y=q.Y,Z=q.Z+(z or 0)},out,false)then return out end
        end
        local target=s.target
        local info=s.targetInfo or{}
        local distance=target and (info.distance or target.distance)or 0
        local near=target and distance<=(info.reachMetres or 1.75)
        local routeColor=s.routeMode=="导航路线"and C.green or C.amber
        local routeDrawn=false
        if target and s.routeEnabled and not near then
            local last={X=w/2,Y=h*.91}
            local arrows=0
            for i,q in ipairs(s.points or{})do if i>1 then
                if i>33 then break end
                local projected=project(q,22)
                if projected and last then
                    line(last.X,last.Y,projected.X,projected.Y,C.shadow,(cfg.lineWidth or 3)+3)
                    routeDrawn=line(last.X,last.Y,projected.X,projected.Y,routeColor,cfg.lineWidth or 3)or routeDrawn
                    local dx,dy=projected.X-last.X,projected.Y-last.Y;local len=math.sqrt(dx*dx+dy*dy)
                    local n=math.min(3,16-arrows,math.floor(len/180))
                    for j=1,n do local f=j/(n+1);arrow(last.X+dx*f,last.Y+dy*f,math.atan(dy,dx),routeColor,9*scale);arrows=arrows+1 end
                end
                last=projected
            end end
        end
        occupied[#occupied+1]={x=0,y=0,w=350*scale,h=105*scale}
        occupied[#occupied+1]={x=0,y=h-140*scale,w=300*scale,h=140*scale}
        occupied[#occupied+1]={x=w/2-40*scale,y=h/2-40*scale,w=80*scale,h=80*scale}
        local bw=math.min(620*scale,w*.54);local bx=(w-bw)/2;local by=105*scale
        box(bx,by,bw,72*scale,nil,true)
        box(bx,by,3*scale,72*scale,target and routeColor or C.muted)
        if target then
            text(target.label,bx+14*scale,by+9*scale,C.white,1.35,bw-115*scale)
            text(string.format("%.1f 米",distance),bx+bw-95*scale,by+11*scale,routeColor,1.1,85*scale)
            local mode=not s.routeEnabled and "路线已关闭"or s.routeMode=="导航路线"and "沿线前进"or "方向参考 · 地形需自行绕行"
            local height=info.heightMetres or 0
            if math.abs(height)>1 then mode=mode..string.format(" · %s %.1f 米",height>0 and "上方"or "下方",math.abs(height))end
            text(mode,bx+14*scale,by+40*scale,routeColor,1,bw-28*scale)
        else
            local action=s.activeGoal and s.activeGoal.noWorldTarget
            local area=s.activeGoal and s.activeGoal.areaLabel
            local travel=s.activeGoal and s.activeGoal.travelHint
            local heading=action and "当前步骤：物品栏 / 武器升级"
                or s.scanning and "正在更新附近目标…"
                or area and ("请前往："..area.."（当前区域未载入）")
                or "目标所在区域尚未载入或互动状态待确认"
            local sub=action and s.activeGoal.hint
                or travel and (travel.." · Alt+H 详看")
                or area and ("请先抵达"..area.." · Alt+H 查看路线")
                or s.followGoal and "Alt+H 查看具体路线与前置条件"
                or "F3 切换类别 · Alt+1 跟随主线"
            text(heading,bx+14*scale,by+10*scale,C.white,1.3,bw-28*scale)
            text(sub,bx+14*scale,by+40*scale,C.muted,1,bw-28*scale)
        end
        local detailGoal=s.detailTaskIndex and s.guidance and s.guidance.catalogue[s.detailTaskIndex]
            or s.activeGoal or s.guidance and s.guidance.main
        if s.guidance and s.guidance.catalogue then
            local n=(s.guidePhaseIndex or 0)>0 and s.guidePhaseIndex or s.followGoal==4 and s.phaseFollowIndex or 0
            if n>0 then detailGoal=s.guidance.catalogue[n]or detailGoal end
        end
        if s.guideDetails and detailGoal and detailGoal.detail and not s.menu then
            local goal=detailGoal;local detail=goal.detail
            local aw=math.min(500*scale,w*.39);local ax=w-aw-margin;local ay=195*scale
            local ah=math.min(565*scale,h-ay-80*scale)
            local content={}
            local function append(value,color)
                for _,v in ipairs(wrap(value,aw-28*scale,1))do content[#content+1]={text=v,color=color}end
                content[#content+1]={text="",color=C.muted}
            end
            if detailCache and detailCache.detail==detail and detailCache.area==goal.areaLabel and detailCache.loaded==goal.loaded and detailCache.progress==goal.progressText and detailCache.width==aw and detailCache.scale==scale then content=detailCache.content
            else
                append(goal.title,C.white)
                if goal.areaLabel then append("所在区域："..goal.areaLabel..(goal.loaded and "（已载入）"or "（未载入）"),C.interact)end
                if goal.progressText and not(detail.need and detail.need:find(goal.progressText,1,true))then
                    append("当前状态："..goal.progressText,goal.completed and C.green or C.interact)
                end
                append("前置条件："..detail.need,C.amber)
                for i,step in ipairs(detail.steps)do append(i..". "..step,C.white)end
                append("完成判据："..detail.done,C.green);append("易遗漏处："..detail.tip,C.amber)
                detailCache={detail=detail,area=goal.areaLabel,loaded=goal.loaded,progress=goal.progressText,width=aw,scale=scale,content=content}
            end
            local count=math.max(1,math.floor((ah-90*scale)/(23*scale)))
            s.guideScroll=math.max(0,math.min(s.guideScroll or 0,math.max(0,#content-count)))
            if s.guideLayoutId~=goal.id then s.guideScroll=0;s.guideLayoutId=goal.id end
            box(ax,ay,aw,ah,nil,true);box(ax,ay,aw,3*scale,C.green)
            text("当前步骤详细攻略",ax+14*scale,ay+13*scale,C.green,1.35,aw-28*scale)
            local ry=ay+52*scale
            local firstLine=s.guideScroll+1
            local lastLine=math.min(#content,s.guideScroll+count)
            for i=firstLine,lastLine do
                text(content[i].text,ax+14*scale,ry,content[i].color,1,aw-28*scale);ry=ry+23*scale
            end
            local footer=#content>count
                and string.format("第 %d–%d / %d 行 · PgUp/PgDn 滚动 · Alt+H 收起",firstLine,lastLine,#content)
                or "Alt+H 收起 · Alt+N 本区最近未完成"
            text(footer,ax+14*scale,ay+ah-27*scale,C.muted,.9,aw-28*scale)
        elseif s.advice and s.guidance and not s.menu then
            local aw=math.min(465*scale,w*.36);local ax=w-aw-margin;local ay=195*scale
            local content={};local ah=75*scale
            for i,goal in ipairs(s.guidance.goals)do
                if near and i>1 then break end
                local titles=wrap(goal.title,aw-28*scale,1.12)
                local hint=wrap(goal.hint,aw-28*scale,.98)
                local expand=not near and(i==1 or s.followGoal==i)
                content[#content+1]={goal=goal,titles=titles,hint=hint,expand=expand,index=i}
                ah=ah+(26+#titles*24+8)*scale+(expand and math.min(4,#hint)*22*scale or 0)
            end
            ah=math.min(ah+38*scale,h-ay-80*scale)
            box(ax,ay,aw,ah,nil,true);box(ax,ay,aw,3*scale,C.green)
            text("现在可以做什么",ax+14*scale,ay+13*scale,C.green,1.4,aw-28*scale)
            text(s.guidance.summary.." · Alt+G 收起",ax+14*scale,ay+45*scale,C.muted,.95,aw-28*scale)
            local ry=ay+77*scale
            for _,entry in ipairs(content)do
                if ry+50*scale>ay+ah-32*scale then break end
                text("Alt+"..entry.index.."  "..entry.goal.kind..(s.followGoal==entry.index and " · 正在跟随"or""),ax+14*scale,ry,C.green,1.03,aw-28*scale);ry=ry+25*scale
                for _,v in ipairs(entry.titles)do text(v,ax+14*scale,ry,C.white,1.12);ry=ry+24*scale end
                if entry.expand then
                    for i=1,math.min(4,#entry.hint)do
                        if ry+22*scale>ay+ah-32*scale then break end
                        local v=entry.hint[i];if i==4 and #entry.hint>4 then v=v.."…"end
                        text(v,ax+14*scale,ry,C.muted,.98,aw-28*scale);ry=ry+22*scale
                    end
                end
                ry=ry+10*scale
            end
            text("Alt+H 查看本步骤详细攻略",ax+14*scale,ay+ah-26*scale,C.muted,.85,aw-28*scale)
        end
        if s.menu then
            local x,y=margin,225*scale;local mw=math.min(690*scale,w-margin*2)
            local tabs=s.menuTabs
            local tabIndex=s.menuTab or 1
            local hasTabs=tabs and #tabs>1
            local headerH=hasTabs and 108 or 80
            local rowH=32*scale;local count=math.max(5,math.min(13,math.floor((h-y-(headerH+100)*scale)/rowH)))
            local rows=s.rows or{}
            local onTabBar=hasTabs and s.row==0
            local currentRow=onTabBar and 0 or math.max(1,math.min(s.row or 1,math.max(1,#rows)))
            local first=onTabBar and 1 or math.max(1,math.min(currentRow-4,math.max(1,#rows-count+1)))
            local mh=(count*32+headerH+72)*scale
            local activeTab=hasTabs and tabs[tabIndex]or nil
            local accent=activeTab and activeTab.id=="bulk"and C.amber or C.green
            box(x,y,mw,mh,nil,true);box(x,y,mw,3*scale,accent)
            text("QUEENS GUIDE",x+16*scale,y+12*scale,accent,1.55,mw-32*scale)
            text(hasTabs and "Z / X 切分区 · ↑↓ 选择（顶栏 ←→ 切页）· Enter 操作 · F1 关闭"or "↑↓ 选择 · ←→ 调整 · Enter 操作 · F1 关闭",x+16*scale,y+44*scale,C.muted,.95,mw-32*scale)
            if hasTabs then
                local tw=(mw-32*scale)/#tabs
                for ti,tab in ipairs(tabs)do
                    local tx=x+16*scale+(ti-1)*tw
                    local ty=y+70*scale
                    local active=ti==tabIndex
                    local tabColor=tab.id=="bulk"and C.amber or C.green
                    if active then
                        box(tx,ty,tw-6*scale,26*scale,C.selected)
                        if onTabBar then box(tx,ty,tw-6*scale,3*scale,tabColor)end
                    end
                    local prefix=active and(onTabBar and "« "..ti.." "or "["..ti.."] ")or(ti.." ")
                    local suffix=active and onTabBar and " »"or ""
                    text(prefix..tab.title..suffix,tx+8*scale,ty+4*scale,active and tabColor or C.muted,.96,tw-18*scale)
                end
            end
            local valueW=270*scale
            for i=first,math.min(#rows,first+count-1)do
                local row=rows[i];local ry=y+(headerH+(i-first)*32)*scale
                if not onTabBar and i==currentRow then box(x+8*scale,ry-3*scale,mw-16*scale,30*scale,C.selected)end
                local enabled=not row.enabled or row.enabled()
                local c=not enabled and C.muted or(not onTabBar and i==currentRow)and accent or C.white
                text(((not onTabBar and i==currentRow)and "> "or "  ")..row[1],x+14*scale,ry,c,1.1,mw-valueW-36*scale)
                local value=row[2]and row[2]()or row.permanent and "写入存档"or "执行"
                text(value,x+mw-valueW,ry,row.permanent and C.amber or C.muted,.97,valueW-16*scale)
            end
            local selected=not onTabBar and rows[currentRow]or nil
            local detail=onTabBar and "顶部分区栏：按 ← / → 切换分区，按 ↓ 或 Enter 进入下方列表（随时也可按 Z / X 切分区）。"
                or selected and selected.description or "按左 / 右或 Enter 操作当前项目。"
            local isPending=selected and s.pending and(s.pending.id and s.pending.id==selected.id or not s.pending.id and s.pending.row==currentRow)
            if isPending then detail="再次按 Enter 确认："..selected[1]end
            local ry=y+(headerH+count*32+10)*scale
            local lines=wrap(detail,mw-32*scale,.95)
            for i=1,math.min(2,#lines)do text(lines[i],x+16*scale,ry+(i-1)*21*scale,(isPending or onTabBar)and accent or C.muted,.95,mw-32*scale)end
            local footerMenu=onTabBar and "顶部分区栏 · ← / → 切页 · ↓ 进入列表"or string.format("%d / %d · Z/X 切分区 · PgUp/PgDn 翻页",currentRow,#rows)
            text(footerMenu,x+16*scale,y+mh-24*scale,C.muted,.85,mw-32*scale)
        end
        local function label(value,px,py,color)
            local lw=math.min(245*scale,measure(value,.94)+18*scale);local lh=23*scale
            for _,offset in ipairs({0,-26,26,-52,52})do
                local r={x=math.max(margin,math.min(w-lw-margin,px+13*scale)),y=math.max(85*scale,math.min(h-lh-55*scale,py+offset*scale-11*scale)),w=lw,h=lh}
                local clear=true;for _,other in ipairs(occupied)do if UI.overlap(r,other,5*scale)then clear=false;break end end
                if clear then box(r.x,r.y,r.w,r.h,nil,true);text(value,r.x+7*scale,r.y+3*scale,color,.94,r.w-14*scale);return end
            end
        end
        if s.markers and not s.menu then
            local drawn=0
            for _,t in ipairs(s.drawTargets or s.targets or{})do
                if t~=target and t.available~=false and drawn<(cfg.maxLabels or 14)then
                    local p=project(t.markerLoc or t.loc)
                    if p and p.X>margin and p.X<w-margin and p.Y>85*scale and p.Y<h-50*scale then
                        local c=C[t.category]or C.interact
                        line(p.X-4*scale,p.Y,p.X,p.Y-4*scale,c);line(p.X,p.Y-4*scale,p.X+4*scale,p.Y,c)
                        line(p.X+4*scale,p.Y,p.X,p.Y+4*scale,c);line(p.X,p.Y+4*scale,p.X-4*scale,p.Y,c)
                        label(t.label..string.format(" · %.0fm",t.distance),p.X,p.Y,c);drawn=drawn+1
                    end
                end
            end
        end
        if target then
            local p=project(target.markerLoc or target.loc)
            if p and p.X>margin and p.X<w-margin and p.Y>margin and p.Y<h-margin then
                local radius=(near and 18 or 11)*scale
                for i=0,7 do local a=i*math.pi/4;local b=(i+1)*math.pi/4;line(p.X+math.cos(a)*radius,p.Y+math.sin(a)*radius,p.X+math.cos(b)*radius,p.Y+math.sin(b)*radius,C.green,2)end
                line(p.X,p.Y-radius-20*scale,p.X,p.Y-radius-4*scale,C.green,2)
                arrow(p.X,p.Y-radius-4*scale,math.pi/2,C.green,9*scale)
                label(target.label,p.X,p.Y,C.green)
            else
                local center={X=w/2,Y=h/2};local dx,dy
                if p then dx,dy=p.X-center.X,p.Y-center.Y
                else
                    local q=target.markerLoc or target.loc;local pos=s.playerLoc or s.pawn:K2_GetActorLocation();local rot=s.controller:GetControlRotation()
                    local angle=math.atan(q.Y-pos.Y,q.X-pos.X)-rot.Yaw*math.pi/180
                    dx,dy=math.sin(angle),-.55*math.cos(angle)
                    if info.heightMetres and info.heightMetres>1 and distance<5 then dx,dy=0,-1 end
                end
                local factor=math.min((w/2-45*scale)/math.max(math.abs(dx),.001),(h/2-65*scale)/math.max(math.abs(dy),.001))
                local x,y=center.X+dx*factor,center.Y+dy*factor
                arrow(x,y,math.atan(dy,dx),C.green,20*scale)
                label((info.heightMetres or 0)>1 and "目标在上方"or "转向标记方向",x,y,C.green)
                if s.routeEnabled and not near and not routeDrawn then line(w/2,h*.91,x,y,routeColor,cfg.lineWidth or 3)end
            end
        end
        if near and not s.menu then
            local ww=math.min(620*scale,w-2*margin);local x=(w-ww)/2;local y=h-145*scale
            box(x,y,ww,72*scale,nil,true);box(x,y,3*scale,72*scale,C.green)
            local title=info.actionKind=="mirror"and "回忆任务 · 使用镜子后交谈"
                or info.actionKind=="fight"and "战斗目标 · "..target.label
                or info.actionKind=="vision"and(info.maskEquipped and "对准灵视标记互动"or "先装备灵视面具")
                or info.actionKind=="fire"and(info.completed and "信标已点亮"or info.torchEquipped and "对准石像鬼嘴部"or "先装备苍焰火炬")or info.canInteract==false and "已靠近 · 当前互动条件未满足"or "已到达 · "..target.label
            text(title,x+14*scale,y+9*scale,C.green,1.3,ww-28*scale)
            local hint
            if info.actionKind=="fight"or info.actionKind=="mirror"then hint=info.hint
            elseif info.actionKind=="vision"then hint=info.maskEquipped and("携带对应神镜片，对准标记按 "..(s.interactKey or "E").."；Alt+H 查看位置。")or "F1 菜单可装备已持有的面具；携带本阶段所需镜片。"
            elseif info.actionKind=="fire"then
                hint=info.completed and "已出现火焰，主线将切换到下一步。"or info.torchEquipped and ("按 "..(s.altAttackKey or "鼠标右键").." 发射火球击中嘴部；点亮后会响钟。")or "打开装备菜单装上火炬，再切到手持；Alt+H 查看步骤。"
            elseif info.hint then hint=info.hint
            elseif info.canInteract==false then hint="检查钥匙、机关或任务条件；Alt+H 查看当前步骤。"
            else
                local look=(info.heightMetres or 0)>1 and "抬头对准物品标记"or "将准星对准物品标记"
                hint=(info.focused and "对准目标后"or look).."，按 "..(s.interactKey or "E")..(target.category=="loot"and " 拾取。"or " 互动。")
                if target.label=="匕首腰带"then hint=hint.." 获得后按 "..(s.throwKey or "Q").." 投掷匕首。"end
            end
            text(hint,x+14*scale,y+41*scale,C.white,1.02,ww-28*scale)
        end
        if s.toast and (not s.toastUntil or os.clock()*1000<s.toastUntil)then
            local ww=math.min(700*scale,w-2*margin);local x=(w-ww)/2
            box(x,h-65*scale,ww,34*scale)
            text(s.toast,x+12*scale,h-58*scale,C.green,1.03,ww-24*scale)
        end
        text("F1 菜单 · Alt+G 建议 · Alt+N 近处任务",w-325*scale,h-27*scale,C.muted,.92,305*scale)
    end
    return renderer
end
return UI
