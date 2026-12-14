-- ID-keyed, tabbed menu definition. Eliminates fragile numeric row indices across
-- hotkeys, descriptions, enablement checks and bulk-action confirmations.
local Menu = {}

local BULK_DESCRIPTION = "将批量发放物品或解锁进度，并随游戏存档保存。再次按 Enter 确认执行。"

function Menu.build(ctx)
    local S = ctx.S
    local cfg = ctx.cfg
    local filters = ctx.filters
    local now = ctx.now
    local toast = ctx.toast
    local savePrefs = ctx.savePrefs or function() end

    local function onOff(v) return v and "开启" or "关闭" end
    local function toggle(field) S[field] = not S[field] end
    local function cycle(value, choices, delta)
        local i = 1
        for n, v in ipairs(choices) do if v == value then i = n; break end end
        return choices[((i - 1 + delta) % #choices) + 1]
    end

    local presetLabels = { "轻量", "标准", "详细" }
    local presetValues = {
        { 8, 6000, 24 },
        { 14, 4000, 40 },
        { 24, 3000, 60 },
    }

    local tabs = {
        {
            id = "guide",
            title = "指引与攻略",
            rows = {
                {
                    id = "route_toggle",
                    label = "路线指引 [F4]",
                    value = function() return onOff(S.routeEnabled) end,
                    action = function() toggle("routeEnabled"); S.routeAt = 0 end,
                    persist = true,
                    description = "导航路线沿地形显示；方向参考仅指示目标方向。靠近物品后会显示拾取提示。",
                },
                {
                    id = "markers_toggle",
                    label = "物品 / 互动标记",
                    value = function() return onOff(S.markers) end,
                    action = function() toggle("markers") end,
                    persist = true,
                    description = "标记定位到实际物品模型。密集标签会避让，减少遮挡。",
                },
                {
                    id = "target_filter",
                    label = "目标类别 [F3]",
                    value = function() return filters[S.filter][1] end,
                    action = function(d)
                        S.filter = cycle(S.filter, { 1, 2, 3, 4, 5, 6, 7 }, d)
                        S.target = nil; S.followMain = false; S.followGoal = nil; S.scanAt = 0
                    end,
                    description = "按类别筛选目标；切换类别会退出自动主线跟随。",
                },
                {
                    id = "next_target",
                    label = "切换目标 [F2 / Shift+F2]",
                    value = function() return (#(S.targets or {})) .. " 个目标" end,
                    action = function(d) ctx.nextTarget(d) end,
                    description = "切换到扫描范围内的下一个或上一个目标。",
                },
                {
                    id = "follow_main",
                    label = "跟随当前主线建议 [Alt+1]",
                    action = function() ctx.trackGoal(1) end,
                    description = "根据背包和攻略选择当前主线目标；取得物品后自动更新。",
                },
                {
                    id = "follow_upgrade",
                    label = "跟随能力提升建议 [Alt+2]",
                    action = function() ctx.trackGoal(2) end,
                    description = "跟随补给、武器或永久升级建议。",
                },
                {
                    id = "follow_collect",
                    label = "跟随附近收集建议 [Alt+3]",
                    action = function() ctx.trackGoal(3) end,
                    description = "跟随附近未获得的收集物。",
                },
                {
                    id = "advice_toggle",
                    label = "当前可做的事 [Alt+G]",
                    value = function() return onOff(S.advice) end,
                    action = function() toggle("advice") end,
                    persist = true,
                    description = "显示或隐藏攻略建议面板。靠近目标时面板会缩小。",
                },
                {
                    id = "guide_details",
                    label = "当前步骤详细攻略 [Alt+H]",
                    value = function() return onOff(S.guideDetails) end,
                    action = function() toggle("guideDetails"); S.guideScroll = 0 end,
                    persist = true,
                    description = "显示当前步骤的前置条件、具体操作、完成判据与易遗漏处。展开后按 PgUp / PgDn 滚动。",
                },
                {
                    id = "browse_phase",
                    label = "查看攻略阶段",
                    value = function()
                        local n = S.guidePhaseIndex or 0
                        return n == 0 and "当前自动阶段"
                            or (S.guidance and S.guidance.catalogue[n] and S.guidance.catalogue[n].title)
                            or "正在读取"
                    end,
                    action = function(d)
                        if not S.guidance or not S.guidance.catalogue then toast("攻略正在读取"); return end
                        S.guidePhaseIndex = ((S.guidePhaseIndex or 0) + d) % (#S.guidance.catalogue + 1)
                        S.guideDetails = true; S.guideScroll = 0
                    end,
                    description = "左 / 右查看各章主线、支线与结局步骤；选择“当前自动阶段”恢复实时说明。",
                },
                {
                    id = "follow_phase",
                    label = "跟随所选攻略阶段",
                    action = function()
                        if not S.guidePhaseIndex or S.guidePhaseIndex == 0 then ctx.trackGoal(1); return end
                        S.phaseFollowIndex = S.guidePhaseIndex; ctx.trackGoal(4)
                    end,
                    description = "为当前选中的攻略接上实际目标标记；前置条件仍按详细攻略核对。Alt+1 恢复自动主线。",
                },
                {
                    id = "equip_torch",
                    label = "切换到已持有的苍焰火炬",
                    enabled = function() return S.progress and S.progress.has("/Weapons/Torch/") end,
                    action = function() ctx.equipTorch() end,
                    description = "自动装备背包中的苍焰火炬并切到手持，然后用副攻击发射火球点亮信标。",
                },
                {
                    id = "equip_cestus",
                    label = "切换到已持有的拳套（上勾跳）",
                    enabled = function() return S.progress and S.progress.has("/Weapons/Cestus/Cestus_Item.") end,
                    action = function() ctx.equipCestus() end,
                    description = "自动装备并切到拳套；跳起后按副攻击施放上勾拳，可登上高台与隐藏路线。",
                },
                {
                    id = "equip_shock_rifle",
                    label = "切换到已持有的电击步枪",
                    enabled = function() return S.progress and S.progress.has("/Weapons/ElecGun/ElecGun_item.") end,
                    action = function() ctx.equipShockRifle() end,
                    description = "自动装备并切到电击步枪，用于远古世界五灯锁与三座电力塔（使用普通射击）。",
                },
                {
                    id = "equip_mask",
                    label = "装备已持有的灵视面具",
                    enabled = function() return S.progress and S.progress.has("/RuneVisionAccessory/RuneVisionCharm.") end,
                    action = function() ctx.equipMask() end,
                    description = "把背包中的灵视面具加入装备；携带本阶段所需镜片后对准符印互动。",
                },
                {
                    id = "density",
                    label = "显示密度",
                    value = function() return presetLabels[cfg.performancePreset] or "标准" end,
                    action = function(d)
                        cfg.performancePreset = cycle(cfg.performancePreset, { 1, 2, 3 }, d)
                        local s = presetValues[cfg.performancePreset]
                        cfg.maxLabels, cfg.scanMilliseconds, cfg.renderCandidateLimit = s[1], s[2], s[3]
                        ctx.commitSnapshot()
                    end,
                    persist = true,
                    description = "轻量模式显示较少标签，降低更新频率；标准模式适合日常探索。",
                },
                {
                    id = "ui_scale",
                    label = "界面大小",
                    value = function() return string.format("%.0f%%", cfg.uiScale * 100) end,
                    action = function(d)
                        cfg.uiScale = cycle(cfg.uiScale, { 0.85, 1, 1.15 }, d)
                    end,
                    persist = true,
                    description = "调整文字和面板大小；布局会随屏幕尺寸更新。",
                },
                {
                    id = "scan_radius",
                    label = "扫描距离",
                    value = function() return cfg.radiusMetres .. " 米" end,
                    action = function(d)
                        cfg.radiusMetres = cycle(cfg.radiusMetres, { 100, 250, 500, 1000 }, d)
                        S.scanAt = 0
                    end,
                    persist = true,
                    description = "调整目标扫描范围。较大范围会增加可见目标数量。",
                },
            },
        },
        {
            id = "tasks",
            title = "任务浏览",
            rows = {
                {
                    id = "task_group",
                    label = "任务分类",
                    value = function()
                        if ctx.taskGroupLabel then return ctx.taskGroupLabel() end
                        local group = ctx.taskGroup()
                        return group and group.title or "正在读取"
                    end,
                    action = function(d) ctx.cycleTaskGroup(d) end,
                    description = "左 / 右选择主线、NPC、武器进化、四神古籍、收集、机关、回忆或魔典口令；括号显示本区待完成数。",
                },
                {
                    id = "task_hide_done",
                    label = "筛选：隐藏已完成任务",
                    value = function() return onOff(S.taskHideDone) end,
                    action = function() toggle("taskHideDone"); S.taskIndex = 1; ctx.selectTask(0) end,
                    persist = true,
                    description = "隐藏已有完成证据的条目，更快定位剩余目标。",
                },
                {
                    id = "task_only_loaded",
                    label = "筛选：仅看当前已载入目标",
                    value = function() return onOff(S.taskOnlyLoaded) end,
                    action = function() toggle("taskOnlyLoaded"); S.taskIndex = 1; ctx.selectTask(0) end,
                    persist = true,
                    description = "只列出已在当前流式地图中载入的条目，适合原地清图。",
                },
                {
                    id = "task_browse",
                    label = "查看本类任务",
                    value = function() return ctx.currentTaskLabel() end,
                    action = function(d) ctx.selectTask(d) end,
                    description = "左 / 右逐条查看本类任务；关闭 F1 后显示详细攻略与所属区域。",
                },
                {
                    id = "task_jump_ten",
                    label = "快速翻页（每次 ±10 条）",
                    value = function() return ctx.currentTaskCounter() end,
                    action = function(d) ctx.selectTask((d or 1) * 10) end,
                    description = "在宝箱、头骨、餐食、隐墙等长列表中按 10 条快速跳转。",
                },
                {
                    id = "follow_task",
                    label = "跟随本类任务 [Alt+J]",
                    action = function() ctx.followSelectedTask() end,
                    description = "跟随当前分类选中的任务。Alt+H 显示具体步骤，Alt+1 回到自动主线。",
                },
                {
                    id = "follow_nearest_in_group",
                    label = "跟随本类最近未完成目标",
                    value = function() return ctx.nearestInGroupLabel() end,
                    action = function() ctx.followNearestInGroup() end,
                    description = "自动选中当前分类中已载入且距离最近的未完成目标并开始指引。",
                },
                {
                    id = "follow_nearest_any",
                    label = "跟随本区最近未完成任务 [Alt+N]",
                    value = function() return ctx.nearestAnyLabel and ctx.nearestAnyLabel() or "未载入" end,
                    action = function() if ctx.followNearestAny then ctx.followNearestAny() end end,
                    description = "跨全部分类定位当前区域距离最近的未完成收集、隐墙、机关或支线，适合原地高效清图。",
                },
                {
                    id = "follow_recommended",
                    label = "跟随推荐任务 [Alt+K]",
                    value = function()
                        return S.guidance and S.guidance.taskRecommendation and S.guidance.taskRecommendation.title
                            or "请在分类中查看任务"
                    end,
                    action = function() ctx.trackGoal(6); S.guideDetails = true end,
                    description = "选择已载入、可交付或可领奖的任务；推荐支线不会阻挡主线。",
                },
            },
        },
        {
            id = "assist",
            title = "辅助功能",
            rows = {
                {
                    id = "god_mode",
                    label = "无敌 / 自动满血 [F5]",
                    value = function() return onOff(S.god) end,
                    action = function() toggle("god") end,
                    description = "启用伤害免疫并自动恢复生命值；关闭后恢复角色原来的受伤设置。",
                },
                {
                    id = "inf_stamina",
                    label = "无限体力 [F6]",
                    value = function() return onOff(S.stamina) end,
                    action = function() toggle("stamina") end,
                    description = "保持体力充足，便于奔跑和攻击。",
                },
                {
                    id = "inf_energy",
                    label = "无限法力 / 能量 [F7]",
                    value = function() return onOff(S.energy) .. ((S.energyMax or 0) <= 0 and " · 尚未解锁" or "") end,
                    enabled = function() return (S.energyMax or 0) > 0 end,
                    action = function() toggle("energy") end,
                    description = "取得能量电池后可用；保持已解锁的能量槽充满。",
                },
                {
                    id = "inf_ultra",
                    label = "无限必杀能量",
                    value = function() return onOff(S.ultra) .. ((S.progress and not S.progress.has("/UltraGem/")) and " · 尚未解锁" or "") end,
                    enabled = function() return S.progress and S.progress.has("/UltraGem/") end,
                    action = function() toggle("ultra") end,
                    description = "取得风暴神石后可用；保持必杀能量充满。",
                },
                {
                    id = "one_hit",
                    label = "一击必杀 [Home]",
                    value = function() return onOff(S.oneHit) end,
                    action = function() toggle("oneHit") end,
                    description = "你的有效命中会击倒普通敌人并正常结算。女王与结局灵魂战保留原生伤害以累计结局武器伤害；战后跪地领奖者保留互动。",
                },
                {
                    id = "move_speed",
                    label = "移动速度 [F8]",
                    value = function() return S.speed .. " 倍" end,
                    action = function(d) S.speed = cycle(S.speed, { 1, 1.5, 2, 3, 5 }, d) end,
                    description = "调整移动速度；恢复到 1 倍即可回到原速度。",
                },
                {
                    id = "xp_mult",
                    label = "经验 / 武器经验倍率",
                    value = function() return S.xpMult .. " 倍" end,
                    action = function(d) S.xpMult = cycle(S.xpMult, { 1, 2, 5, 10, 50 }, d) end,
                    description = "改变之后获得的角色与武器经验倍率。",
                },
                {
                    id = "coin_mult",
                    label = "金币拾取倍率",
                    value = function() return S.coinMult .. " 倍" end,
                    action = function(d) S.coinMult = cycle(S.coinMult, { 1, 2, 5, 10, 50 }, d) end,
                    description = "改变之后拾取的古币数量。手动增加金币不会再次乘上倍率。",
                },
                {
                    id = "add_coins",
                    label = "增加 10000 金币 [F9]",
                    action = function() ctx.grantCoins(10000); toast("已增加 10000 金币") end,
                    description = "向背包增加 10000 古币；会随存档保存。",
                },
                {
                    id = "add_xp",
                    label = "增加 10000 经验 [F10]",
                    action = function() ctx.giveXP(10000); toast("已增加经验（应用当前倍率）") end,
                    description = "增加 10000 基础经验，应用当前经验倍率。",
                },
                {
                    id = "teleport_target",
                    label = "传送到目标 [Alt+T]",
                    action = function() ctx.teleport(false) end,
                    description = "传送到当前已载入目标附近。成功后记录返回位置；找不到站立空间时取消。",
                },
                {
                    id = "teleport_back",
                    label = "返回传送前的位置 [Alt+B]",
                    enabled = function() return S.returnPoint ~= nil end,
                    action = function() ctx.teleport(true) end,
                    description = "返回最近一次成功传送前的位置。切换角色或场景后会清除旧位置。",
                },
                {
                    id = "warp_select",
                    label = "选择任意传送点（←→ 选，Enter 传）",
                    value = function() return ctx.warpLabel and ctx.warpLabel() or "正在读取" end,
                    action = function(d, confirmed)
                        if confirmed and ctx.warpToSelected then ctx.warpToSelected()
                        elseif ctx.cycleWarp then ctx.cycleWarp(d) end
                    end,
                    description = "左右浏览全图 42 个传送点（10 座羽翼祭坛 + 32 处水晶），按 Enter 走游戏原生流式切图安全传送！",
                },
                {
                    id = "warp_go",
                    label = "传送至所选传送点 [Alt+M]",
                    action = function() if ctx.warpToSelected then ctx.warpToSelected() end end,
                    description = "立刻调用游戏原生流式切图前往上面选中的羽翼祭坛或水晶存档点，自动加载目标地图。",
                },
                {
                    id = "warp_wing_ui",
                    label = "打开原生羽翼祭坛传送界面",
                    action = function() if ctx.openWingAltarUI then ctx.openWingAltarUI() end end,
                    description = "随时呼出游戏自带的羽翼祭坛传送菜单（不消耗羽翼石），自由选择已解锁祭坛。",
                },
                {
                    id = "warp_last_save",
                    label = "免费回到上次存档水晶",
                    action = function() if ctx.warpToLastSave then ctx.warpToLastSave() end end,
                    description = "直接传回最近使用过的存档水晶（不消耗旅行水晶碎片）。",
                },
            },
        },
        {
            id = "bulk",
            title = "批量发放",
            rows = {
                { id = "give_all_weapons", label = "获得全部武器", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("GiveAllWeapons"); toast("已获得全部武器") end },
                { id = "give_all_accessories", label = "获得全部饰品", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("GiveAllAccessories"); toast("已获得全部饰品") end },
                { id = "give_all_throwing", label = "获得全部投掷武器", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("GiveAllThrowingWeapons"); toast("已获得全部投掷武器") end },
                { id = "give_all_consumables", label = "获得全部消耗品", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("GiveAllConsumables"); toast("已获得全部消耗品") end },
                { id = "give_all_keys", label = "获得全部钥匙", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("GiveAllKeys"); toast("已获得全部钥匙") end },
                { id = "unlock_all_teleporters", label = "解锁全部传送点", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("UnlockAllTeleporters"); toast("已解锁全部传送点") end },
                { id = "unlock_all_checkpoints", label = "解锁全部检查点", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("UnlockAllCheckpoints"); toast("已解锁全部检查点") end },
                { id = "give_all_guides", label = "获得全部游戏指南", permanent = true, description = BULK_DESCRIPTION, action = function() ctx.gameCheat("GiveAllGuides"); toast("已获得全部游戏指南") end },
            },
        },
    }

    local byId, allRows = {}, {}
    for tabIndex, tab in ipairs(tabs) do
        for rowIndex, row in ipairs(tab.rows) do
            assert(not byId[row.id], "Duplicate menu row id: " .. tostring(row.id))
            row.tabIndex = tabIndex
            row.tabId = tab.id
            row.rowIndex = rowIndex
            -- Keep [1]/[2]/[3] tuple aliases so UI and legacy callers stay uniform.
            row[1] = row.label
            row[2] = row.value
            byId[row.id] = row
            allRows[#allRows + 1] = row
        end
    end

    local api = { tabs = tabs, byId = byId, allRows = allRows }

    function api.activeTab()
        local idx = S.menuTab or 1
        if idx < 1 or idx > #tabs then idx = 1; S.menuTab = 1 end
        return tabs[idx], idx
    end

    function api.activeRows()
        return api.activeTab().rows
    end

    function api.setTab(deltaOrIndex, absolute, keepRowZero)
        local current = S.menuTab or 1
        local nextIdx = absolute and deltaOrIndex or (((current - 1 + (deltaOrIndex or 1)) % #tabs) + 1)
        nextIdx = math.max(1, math.min(#tabs, nextIdx))
        S.menuTab = nextIdx
        S.row = (keepRowZero and S.row == 0) and 0 or 1
        S.pending = nil
        S.rows = tabs[nextIdx].rows
        return tabs[nextIdx]
    end

    function api.execute(idOrRow, delta, confirmed)
        local row = type(idOrRow) == "string" and byId[idOrRow] or idOrRow
        if not row then return false end
        if row.enabled and not row.enabled() then
            toast(row.description or "当前条件未满足")
            return false
        end
        if row.permanent and cfg.confirmBulkActions then
            if not S.pending or S.pending.id ~= row.id or now() > S.pending.untilMs then
                S.pending = { id = row.id, row = row.rowIndex, tab = row.tabIndex, untilMs = now() + 8000 }
                toast("再次按 Enter 确认：" .. row.label)
                return false
            end
            if not confirmed then
                toast("按 Enter 确认：" .. row.label)
                return false
            end
            S.pending = nil
        end
        row.action(delta or 1, confirmed)
        if row.persist then savePrefs() end
        if row.value and not (row.id == "warp_select" and confirmed) then
            toast(row.label:gsub(" %[[^%]]+%]", "") .. "：" .. row.value())
        end
        return true
    end

    for _, row in ipairs(allRows) do
        row[3] = function(d, confirmed) return api.execute(row, d, confirmed) end
    end

    S.menuTabs = tabs
    S.menuTab = S.menuTab or 1
    S.rows = api.activeRows()
    S.row = math.max(1, math.min(S.row or 1, #S.rows))
    return api
end

return Menu
