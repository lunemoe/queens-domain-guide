local source = debug.getinfo(1, "S").source:gsub("^@", "")
local dir = source:match("^(.*[/\\])")
assert(dir, "QueensGuide: cannot locate Scripts directory")
local config = dofile(dir .. "config.lua")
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
config.guidanceBuilder = dofile(dir .. "guidance.lua")
config.sceneBuilder = dofile(dir .. "scene.lua")
config.uiBuilder = dofile(dir .. "ui.lua")
config.combatBuilder = dofile(dir .. "combat.lua")
config.phaseBuilder = dofile(dir .. "phases.lua")
config.targetMatcher = dofile(dir .. "targets.lua")
config.progressBuilder = dofile(dir .. "progress.lua")
config.taskData = dofile(dir .. "taskdata.lua")
config.tasksBuilder = dofile(dir .. "tasks.lua")(config.taskData,config.targetMatcher)
dofile(dir .. "core.lua")(config)
