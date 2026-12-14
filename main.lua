local source = debug.getinfo(1, "S").source:gsub("^@", "")
local dir = source:match("^(.*[/\\])")
assert(dir, "QueensGuide: cannot locate Scripts directory")
local config = dofile(dir .. "config.lua")
local settings = dofile(dir .. "settings.lua")
config.scriptsDir = dir
config.settingsPath = dir .. "user-settings.ini"
config.settings = settings
local saved = settings.load(config.settingsPath)
for _, key in ipairs({ "radiusMetres", "uiScale", "performancePreset", "markers" }) do
    if saved[key] ~= nil then config[key] = saved[key] end
end
if saved.routeEnabled ~= nil then config.route = saved.routeEnabled end
if saved.advice ~= nil then config.adviceOnStart = saved.advice end
config.savedPrefs = saved
local limits={radiusMetres={50,2000,250},maxLabels={4,32,14},scanMilliseconds={1500,20000,4000},
    scanBudgetMs={.5,4,1.5},scanBatchSize={4,64,24},renderCandidateLimit={8,80,40},
    routeMilliseconds={400,10000,900},progressMilliseconds={500,10000,2000},
    lineWidth={1,8,3},uiScale={.75,1.25,1},performancePreset={1,3,2}}
for key,range in pairs(limits)do
    local value=tonumber(config[key])or range[3]
    if value~=value then value=range[3]end
    config[key]=math.max(range[1],math.min(range[2],value))
end
for _,key in ipairs({"maxLabels","scanBatchSize","renderCandidateLimit","performancePreset"})do config[key]=math.floor(config[key])end
local presetSettings = ({ { 8, 6000, 24 }, { 14, 4000, 40 }, { 24, 3000, 60 } })[config.performancePreset]
if presetSettings then
    config.maxLabels, config.scanMilliseconds, config.renderCandidateLimit = presetSettings[1], presetSettings[2], presetSettings[3]
end
config.guidanceBuilder = dofile(dir .. "guidance.lua")
config.sceneBuilder = dofile(dir .. "scene.lua")
config.uiBuilder = dofile(dir .. "ui.lua")
config.combatBuilder = dofile(dir .. "combat.lua")
config.phaseBuilder = dofile(dir .. "phases.lua")
config.targetMatcher = dofile(dir .. "targets.lua")
config.progressBuilder = dofile(dir .. "progress.lua")
config.taskData = dofile(dir .. "taskdata.lua")
config.tasksBuilder = dofile(dir .. "tasks.lua")(config.taskData,config.targetMatcher)
config.menuBuilder = dofile(dir .. "menu.lua")
config.warp = dofile(dir .. "warp.lua")
dofile(dir .. "core.lua")(config)
