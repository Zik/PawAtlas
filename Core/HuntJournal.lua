local _, atlas = ...
atlas.huntLimits = { 100, 250, 500, 1000, 2000 }
atlas.defaultHuntLimit = 500
local entries, seen
local councilFight, councilComplete, pendingCouncil
local councilReloadLifetime = 60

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

local function sightingTarget(target)
    return target and target.event == "kill" and not target.group and not target.manualOnly
        and not (atlas.worldBossLocks and atlas.worldBossLocks[target.mountID])
end

local function sightingsEnabled()
    local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(settings) == "table" and settings.huntSightings == true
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
    elseif row.manual ~= nil or target.manualOnly then
        return
    elseif target.members then
        -- Quest credit can arrive without deaths. For a full fight the same
        -- designated defender identifies the encounter in any kill order.
        if not entry.guid or (row.spawn ~= nil and spawnID(row.spawn) ~= target.anchor) then return end
        entry.spawn = row.spawn
    elseif spawnID(row.spawn) == row.id then
        entry.spawn = row.spawn
        if row.sighted == true then
            if not sightingTarget(target) then return end
            entry.sighted, entry.sightedAt = true, entry.at
        elseif positiveInteger(row.sightedAt) and row.sightedAt <= row.at and sightingTarget(target) then
            entry.sightedAt = row.sightedAt
        end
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
                if entry.spawn then seen[entry.spawn] = entry end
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
    if not journal() then return false end
    local account = MountAtlasAccountDB
    local hasRecords = #entries > 0 or pendingCouncil ~= nil or account.pendingHuntCouncil ~= nil
    councilFight, pendingCouncil = nil, nil
    account.pendingHuntCouncil = nil
    if not hasRecords then return false end
    trim(0)
    changed()
    return true
end

local function insertionIndex(at)
    local index = 1
    while entries[index] and entries[index].at > at do index = index + 1 end
    return index
end

local function insert(entry)
    local index, limit = insertionIndex(entry.at), atlas.huntLimit()
    if index > limit then return nil, "limit" end
    table.insert(entries, index, entry)
    if entry.spawn then seen[entry.spawn] = entry end
    trim(limit)
    changed()
    return entry
end

local function validateManualEntry(id, at, warMode, chromie, previous)
    local target = positiveInteger(id) and atlas.huntTarget(id)
    if not target then return nil, "target" end
    -- Older reports can describe one Council member, not the group victory.
    if not previous or previous.id ~= id then id = (target.group or target).id end
    local now = GetServerTime()
    if not positiveInteger(now) then return nil, "unavailable" end
    if not positiveInteger(at) or at > now then return nil, "time" end
    if not validMode(warMode) or not validMode(chromie) then return nil, "modes" end
    if not journal(now) then return nil, "unavailable" end
    -- The manual form has minute precision. Distinct automatic spawns are
    -- always accepted even if their timestamps round to the same minute.
    local index, duplicate
    local minute = math.floor(at / 60)
    for i, entry in ipairs(entries) do
        if entry == previous then
            -- A later automatic kill can share this minute without invalidating the original report.
            if entry.id == id and entry.at == at and entry.warMode == warMode and entry.chromie == chromie then
                return id, nil, i
            end
            index = i
        elseif not entry.sighted and entry.id == id and math.floor(entry.at / 60) == minute
            and entry.warMode == warMode and entry.chromie == chromie then
            duplicate = true
        end
    end
    if previous and not index then return nil, "missing" end
    if duplicate then return nil, "duplicate" end
    return id, nil, index
end

function atlas.addHuntEntry(id, at, warMode, chromie)
    local targetID, reason = validateManualEntry(id, at, warMode, chromie)
    if not targetID then return nil, reason end
    return insert({ id = targetID, at = at, guid = characterGUID(UnitGUID("player")),
        warMode = warMode, chromie = chromie, manual = true })
end

local function isManualEntry(entry)
    return type(entry) == "table" and entry.manual == true and not entry.spawn
end

function atlas.updateManualHuntEntry(entry, id, at, warMode, chromie)
    if not isManualEntry(entry) then return nil, "missing" end
    local targetID, reason, index = validateManualEntry(id, at, warMode, chromie, entry)
    if not targetID then return nil, reason end
    local oldTime = entry.at
    entry.id, entry.at, entry.warMode, entry.chromie = targetID, at, warMode, chromie
    if oldTime ~= at then
        table.remove(entries, index)
        table.insert(entries, insertionIndex(at), entry)
    end
    changed()
    return entry
end

function atlas.removeManualHuntEntry(entry)
    if not isManualEntry(entry) or not journal() then return false end
    for index, row in ipairs(entries) do
        if row == entry then
            table.remove(entries, index)
            changed()
            return true
        end
    end
    return false
end

local function automatic(id, at, player, spawn, sighted, firstSeen, modes)
    modes = modes or atlas.currentCharacterModes()
    return insert({ id = id, spawn = spawn, at = at, guid = player,
        sighted = sighted, sightedAt = firstSeen,
        warMode = modes.warModeActive, chromie = modes.chromieTimeActive })
end

local function councilVictory(group, at, player, spawn, modes)
    if not player or not journal() then return end
    if spawn and seen[spawn] then return end
    -- The final death and personal quest credit can arrive in either order,
    -- including across a reload. Manual reports never suppress personal credit.
    for _, entry in ipairs(entries) do
        if at - entry.at > 60 then break end
        if entry.at - at <= 60 and entry.id == group.id and entry.guid == player and not entry.manual then
            if not spawn then return end
            if not entry.spawn then
                entry.spawn, seen[spawn] = spawn, entry
                return
            end
        end
    end
    return automatic(group.id, at, player, spawn, nil, nil, modes)
end

local function validCouncilCredit(credit, player, now)
    return type(credit) == "table" and player and credit.player == player
        and positiveInteger(now) and positiveInteger(credit.at)
        and credit.at <= now and now - credit.at <= councilReloadLifetime
        and validMode(credit.warModeActive) and validMode(credit.chromieTimeActive)
end

function atlas.sampleHuntCouncil(event, complete, quest)
    local account = MountAtlasAccountDB
    local logout = event == "PLAYER_LOGOUT"
    if logout then
        if type(account) ~= "table" or not pendingCouncil then return end
        account.pendingHuntCouncil = nil
    elseif event == "PLAYER_ENTERING_WORLD" then
        councilFight, councilComplete, pendingCouncil = nil, complete, nil
        if type(account) ~= "table" then return end
        local saved = account.pendingHuntCouncil
        account.pendingHuntCouncil = nil
        if not validCouncilCredit(saved, characterGUID(UnitGUID("player")), GetServerTime()) then return end
        saved.restored = true
        pendingCouncil = saved
    end
    local turnedIn = event == "QUEST_TURNED_IN" and readable(quest) and quest == atlas.huntCouncilQuest
    local credited = complete == true and councilComplete == false
    if complete ~= nil then councilComplete = complete end
    if not turnedIn and not credited and not pendingCouncil then return end
    local now, player = GetServerTime(), characterGUID(UnitGUID("player"))
    if not positiveInteger(now) or not player then
        if logout then pendingCouncil = nil end
        return
    end
    if not pendingCouncil then
        local modes = atlas.currentCharacterModes()
        pendingCouncil = { at = now, player = player,
            warModeActive = modes.warModeActive, chromieTimeActive = modes.chromieTimeActive }
    end
    local credit = pendingCouncil
    local lifetime = credit.restored and councilReloadLifetime or 10
    if credit.player ~= player or now < credit.at or now - credit.at > lifetime then
        pendingCouncil = nil
        return
    end
    -- The map may be unavailable on the exact update granting quest credit.
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    if not positiveInteger(map) then
        if logout then
            account.pendingHuntCouncil = { at = credit.at, player = credit.player,
                warModeActive = credit.warModeActive, chromieTimeActive = credit.chromieTimeActive }
            pendingCouncil = nil
        elseif not credit.retry then
            credit.retry = true
            C_Timer.After(1, function()
                if pendingCouncil ~= credit then return end
                credit.retry = nil
                atlas.sampleHuntCouncil("retry")
            end)
        end
        return
    end
    pendingCouncil = nil
    local group = atlas.huntTarget(atlas.huntCouncilQuest)
    if group and map == group.mapID then
        return councilVictory(group, credit.at, player, nil, credit)
    end
end

function atlas.huntSpawnTime(spawn)
    if not spawnID(spawn) or not journal() then return end
    local entry = seen[spawn]
    if entry and not entry.sighted then
        local target = atlas.huntTarget(entry.id)
        if target and (target.event == "kill" or target.members) then return entry.at end
    end
end

function atlas.recordHuntTarget(target, spawn, sighted, eventTime)
    if target.manualOnly or target.members or spawnID(spawn) ~= target.id then return end
    if sighted and (not sightingsEnabled() or not sightingTarget(target)) then return end
    local now = GetServerTime()
    local at = eventTime or now
    if not positiveInteger(at) or not positiveInteger(now) or at > now then return end
    if not journal(now) then return end
    local player = characterGUID(UnitGUID("player"))
    if not target.group then
        local previous = seen[spawn]
        if not previous then return automatic(target.id, at, player, spawn, sighted, sighted and at) end
        if sighted or not previous.sighted then return end
        -- Only confirmed kill paths reach here. Reinsert by kill time even
        -- if the player has since disabled sightings or reloaded the UI.
        for i, row in ipairs(entries) do
            if row == previous then
                table.remove(entries, i)
                seen[spawn] = nil
                local firstSeen = player == row.guid and row.at <= at and row.at or nil
                return automatic(target.id, at, player, spawn, nil, firstSeen)
            end
        end
        return
    end
    -- The daily quest may already be complete. Only combine distinct members
    -- of one recent encounter on the same shard, never partial saved history.
    if not player then return end
    local shard = spawn:match("^(.+)%-%d+%-%w+$")
    local fight = councilFight
    if not fight or fight.player ~= player or fight.shard ~= shard or now - fight.at > 300
        or (fight[target.id] and fight[target.id] ~= spawn) then
        fight = { at = now, player = player, shard = shard }
        councilFight = fight
    end
    fight[target.id] = spawn
    for member in pairs(target.group.members) do
        if not fight[member] then return end
    end
    councilFight = nil
    return councilVictory(target.group, at, player, fight[target.group.anchor])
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
    if target and target.event == "kill" then
        if unit == "target" or unit == "mouseover" then atlas.observeHuntUnit(unit, guid) end
        return
    end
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

-- Only nearby, living creatures with a real spawn GUID can be promoted to a
-- confirmed kill. A map pin ID, NPC name or distant world-map marker is not enough.
local function nearbyRare(guid)
    local target = atlas.huntKillTarget(spawnID(guid))
    if not sightingTarget(target) then return end
    local inside = IsInInstance and IsInInstance()
    if readable(inside) and inside == false then return target end
end

function atlas.observeHuntUnit(unit, guid)
    if not sightingsEnabled() or not readable(unit) or type(unit) ~= "string" then return end
    if not readable(guid) then return end
    if guid == nil then guid = UnitGUID(unit) end
    local target = nearbyRare(guid)
    if not target then return end
    local dead = UnitIsDead and UnitIsDead(unit)
    if readable(dead) and dead == false then return atlas.recordHuntTarget(target, guid, true) end
end

local function observePin(pin)
    if not readable(pin) or type(pin) ~= "string" then return end
    local info = C_VignetteInfo.GetVignetteInfo(pin)
    if not readable(info) or type(info) ~= "table" or not readable(info.onMinimap) or info.onMinimap ~= true
        or not readable(info.isDead) or info.isDead ~= false then return end
    local target = nearbyRare(info.objectGUID)
    if target then return atlas.recordHuntTarget(target, info.objectGUID, true) end
end

function atlas.scanHuntSightings(event, pin, visible)
    if not sightingsEnabled() then return end
    if not event then
        atlas.observeHuntUnit("target")
        atlas.observeHuntUnit("mouseover")
        -- Enabling the option doesn't replay NAME_PLATE_UNIT_ADDED for the
        -- units already in view. Only inspect non-forbidden plates once.
        local plates = C_NamePlate and C_NamePlate.GetNamePlates and C_NamePlate.GetNamePlates(false)
        if readable(plates) and type(plates) == "table" then
            for _, plate in pairs(plates) do
                if readable(plate) and not (plate.IsForbidden and plate:IsForbidden()) and plate.GetUnit then
                    atlas.observeHuntUnit(plate:GetUnit())
                end
            end
        end
    end
    local api = C_VignetteInfo
    if not api or not api.GetVignetteInfo then return end
    if event == "VIGNETTE_MINIMAP_UPDATED" then
        if readable(visible) and visible == true then observePin(pin) end
        return
    end
    local pins = api.GetVignettes and api.GetVignettes()
    if not readable(pins) or type(pins) ~= "table" then return end
    for _, guid in ipairs(pins) do observePin(guid) end
end
