local _, atlas = ...
atlas.huntLimits = { 100, 250, 500, 1000, 2000 }
atlas.defaultHuntLimit = 500
local entries, seen

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function positiveInteger(value)
    return readable(value) and type(value) == "number" and value > 0 and value < math.huge and value % 1 == 0
end

local function validLimit(value)
    if not positiveInteger(value) then return false end
    for _, limit in ipairs(atlas.huntLimits) do
        if limit == value then return true end
    end
    return false
end

function atlas.huntLimit()
    local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    local value = type(settings) == "table" and settings.huntLimit
    return validLimit(value) and value or atlas.defaultHuntLimit
end

local function validMode(value)
    return readable(value) and (value == nil or type(value) == "boolean")
end

local function characterGUID(value)
    if readable(value) and type(value) == "string" and value:match("^Player%-%S+$") then return value end
end

local function spawnID(guid)
    if not readable(guid) or type(guid) ~= "string" then return end
    local kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%w+$")
    if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

-- A saved spawn is the deduplication key across characters and reloads. Keep
-- it with the event so the index can never outlive the retained entries.
local function restore(row, now)
    local target = positiveInteger(row.id) and atlas.huntTarget(row.id)
    if not target or row.at > now or not validMode(row.warMode) or not validMode(row.chromie) then return end
    local entry = { id = row.id, at = row.at, guid = characterGUID(row.guid),
        warMode = row.warMode, chromie = row.chromie }
    if row.manual == true then
        entry.manual = true
    elseif row.manual == nil and not target.manualOnly and spawnID(row.spawn) == row.id then
        entry.spawn = row.spawn
    else
        return
    end
    return entry
end

local function journal(now)
    local account = MountAtlasAccountDB
    if type(account) ~= "table" then return end
    if entries and entries == account.huntJournal then return entries end
    now = now or GetServerTime()
    if not positiveInteger(now) then return end
    local saved, indices = account.huntJournal, {}
    entries, seen = {}, {}
    if type(saved) == "table" then
        for i, row in pairs(saved) do
            if positiveInteger(i) and type(row) == "table" and positiveInteger(row.at) then
                indices[#indices + 1] = i
            end
        end
        table.sort(indices, function(a, b)
            if saved[a].at == saved[b].at then return a < b end
            return saved[a].at > saved[b].at
        end)
        local limit = atlas.huntLimit()
        for _, i in ipairs(indices) do
            local entry = restore(saved[i], now)
            if entry and not seen[entry.spawn] then
                entries[#entries + 1] = entry
                if entry.spawn then seen[entry.spawn] = true end
                if #entries == limit then break end
            end
        end
    end
    account.huntJournal = entries
    return entries
end

function atlas.huntEntries()
    return journal() or {}
end

local function changed()
    if atlas.refreshHuntJournal then atlas.refreshHuntJournal() end
    if atlas.refreshAccountSettings then atlas.refreshAccountSettings() end
end

local function trim(limit)
    while #entries > limit do
        local expired = table.remove(entries)
        if expired.spawn then seen[expired.spawn] = nil end
    end
end

function atlas.setHuntLimit(limit, expected)
    if not validLimit(limit) or not journal() or (expected and entries ~= expected) then return false end
    local account = MountAtlasAccountDB
    if type(account.settings) ~= "table" then account.settings = {} end
    account.settings.huntLimit = limit
    trim(limit)
    changed()
    return true
end

function atlas.clearHuntJournal()
    if not journal() or #entries == 0 then return false end
    trim(0)
    changed()
    return true
end

local function insert(entry)
    local index, limit = 1, atlas.huntLimit()
    while entries[index] and entries[index].at > entry.at do index = index + 1 end
    if index > limit then return nil, "limit" end
    table.insert(entries, index, entry)
    if entry.spawn then seen[entry.spawn] = true end
    trim(limit)
    changed()
    return entry
end

function atlas.addHuntEntry(id, at, warMode, chromie)
    if not positiveInteger(id) or not atlas.huntTarget(id) then return nil, "target" end
    local now = GetServerTime()
    if not positiveInteger(now) then return nil, "unavailable" end
    if not positiveInteger(at) or at > now then return nil, "time" end
    if not validMode(warMode) or not validMode(chromie) then return nil, "modes" end
    if not journal(now) then return nil, "unavailable" end
    -- The manual form has minute precision. Distinct automatic spawns are
    -- always accepted even if their timestamps round to the same minute.
    for _, entry in ipairs(entries) do
        if entry.id == id and math.floor(entry.at / 60) == math.floor(at / 60)
            and entry.warMode == warMode and entry.chromie == chromie then return nil, "duplicate" end
    end
    return insert({ id = id, at = at, guid = characterGUID(UnitGUID("player")),
        warMode = warMode, chromie = chromie, manual = true })
end

function atlas.removeManualHuntEntry(entry)
    if type(entry) ~= "table" or entry.manual ~= true or entry.spawn or not journal() then return false end
    for index, row in ipairs(entries) do
        if row == entry then
            table.remove(entries, index)
            changed()
            return true
        end
    end
    return false
end

function atlas.recordHuntTarget(target, spawn)
    if target.manualOnly or spawnID(spawn) ~= target.id then return end
    local now = GetServerTime()
    if not positiveInteger(now) or not journal(now) or seen[spawn] then return end
    local modes = atlas.currentCharacterModes()
    return insert({ id = target.id, spawn = spawn, at = now, guid = characterGUID(UnitGUID("player")),
        warMode = modes.warModeActive, chromie = modes.chromieTimeActive })
end

-- Tracking checks participation separately, before applying any loot locks.
function atlas.huntKillTarget(npc)
    if not npc then return end
    local target = atlas.huntTarget(npc)
    if not target or target.event ~= "kill" or target.manualOnly then return end
    -- Blood Seeker also occurs outside Deepholm, unrelated to Aeonaxx there.
    if npc == 3868 then
        local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
        if not positiveInteger(map) or map ~= target.mapID then return end
    end
    return target
end

function atlas.observeHuntFind(npc, guid, unit)
    if not npc then return end
    local target = atlas.huntTarget(npc)
    if not target or target.event ~= "found" or target.manualOnly then return end
    if npc == 50409 or npc == 50410 then
        if unit ~= "mouseover" then return end
    else
        local dead = UnitIsDead and UnitIsDead(unit)
        if not readable(dead) or dead ~= false then return end
    end
    local inside = IsInInstance and IsInInstance()
    if not readable(inside) or inside ~= false then return end
    return atlas.recordHuntTarget(target, guid)
end
