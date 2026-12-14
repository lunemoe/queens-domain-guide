-- Safe key=value persistence for UI, navigation and task-filter preferences.
-- Combat/cheat toggles stay session-only so restarting the game keeps defaults safe.
local Settings = {}

local SCHEMA = {
    markers = { kind = "bool" },
    routeEnabled = { kind = "bool" },
    advice = { kind = "bool" },
    guideDetails = { kind = "bool" },
    taskHideDone = { kind = "bool" },
    taskOnlyLoaded = { kind = "bool" },
    radiusMetres = { kind = "number", min = 50, max = 2000, integer = true },
    uiScale = { kind = "number", min = 0.75, max = 1.25 },
    performancePreset = { kind = "number", min = 1, max = 3, integer = true },
}

local ORDERED_KEYS = {
    "markers",
    "routeEnabled",
    "advice",
    "guideDetails",
    "taskHideDone",
    "taskOnlyLoaded",
    "radiusMetres",
    "uiScale",
    "performancePreset",
}

local function sanitize(key, raw)
    local spec = SCHEMA[key]
    if not spec then return nil end
    if spec.kind == "bool" then
        if raw == true or raw == "true" then return true end
        if raw == false or raw == "false" then return false end
        return nil
    end
    local num = tonumber(raw)
    if not num or num ~= num then return nil end
    if spec.min then num = math.max(spec.min, num) end
    if spec.max then num = math.min(spec.max, num) end
    if spec.integer then num = math.floor(num + 0.5) end
    return num
end

function Settings.serialize(values)
    local lines = { "# QueensGuide user preferences (auto-generated)" }
    for _, key in ipairs(ORDERED_KEYS) do
        local v = sanitize(key, values[key])
        if v ~= nil then
            lines[#lines + 1] = key .. "=" .. tostring(v)
        end
    end
    return table.concat(lines, "\n") .. "\n"
end

function Settings.parse(text)
    local parsed = {}
    if type(text) ~= "string" then return parsed end
    for line in text:gmatch("[^\r\n]+") do
        local trimmed = line:match("^%s*(.-)%s*$")
        if trimmed ~= "" and trimmed:sub(1, 1) ~= "#" then
            local k, v = trimmed:match("^([%w_]+)%s*=%s*(.-)$")
            if k then
                local clean = sanitize(k, v)
                if clean ~= nil then parsed[k] = clean end
            end
        end
    end
    return parsed
end

function Settings.load(path)
    if type(path) ~= "string" or path == "" then return {} end
    local ok, text = pcall(function()
        local f = io.open(path, "r")
        if not f then return nil end
        local data = f:read("*a")
        f:close()
        return data
    end)
    if not ok or not text then return {} end
    return Settings.parse(text)
end

function Settings.save(path, values)
    if type(path) ~= "string" or path == "" then return false end
    local payload = Settings.serialize(values or {})
    local ok = pcall(function()
        local f = assert(io.open(path, "w"))
        f:write(payload)
        f:close()
    end)
    return ok
end

Settings.keys = ORDERED_KEYS
Settings.sanitize = sanitize
return Settings
