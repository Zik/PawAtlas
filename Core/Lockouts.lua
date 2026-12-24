local _, atlas = ...

-- Current loot eligibility only. Never manufacture lifetime attempts from a save.
local ready, worlds, worldsValid, instances = false, {}, false, {}
local raidLocks = atlas.raidDifficultyLocks or {}
local function readable(value) return not (issecretvalue and issecretvalue(value)) end
local function number(value)
    return readable(value) and type(value) == "number" and value >= 0 and value < math.huge
end
local function lockDifficulty(map, difficulty, isRaid)
    if not number(difficulty) then return end
    if not isRaid then return difficulty end
    if difficulty <= 0 then return end
    if C_RaidLocks and C_RaidLocks.GetRedirectedDifficultyID then
        local ok, redirected = pcall(C_RaidLocks.GetRedirectedDifficultyID, map, difficulty)
        if not ok or not number(redirected) or redirected <= 0 then return end
        return redirected
    end
    return difficulty
end
local function resetAt(frequency)
    local getter = C_DateAndTime and (frequency == "weekly" and C_DateAndTime.GetSecondsUntilWeeklyReset
        or frequency == "daily" and C_DateAndTime.GetSecondsUntilDailyReset)
    if not getter then return end
    local ok, seconds = pcall(getter)
    if ok and number(seconds) and seconds > 0 then return GetServerTime() + seconds end
end

local accountLootSources = atlas.accountLootSources or {}
local accountLootByItem = {}
for id, rule in pairs(accountLootSources) do accountLootByItem[rule.item] = id end

local function accountLootRecord(itemID)
    local records = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.accountLootLocks
    local record = type(records) == "table" and records[itemID]
    return type(record) == "table" and record or nil
end

function atlas.accountLootLockout(mount)
    local rule = accountLootSources[mount.id]
    if not rule then return end
    local record = accountLootRecord(rule.item)
    if record and number(record.expires) and record.expires > GetServerTime() then
        return "attempt", record.updated, record.expires
    end
    -- No current receipt can also mean the item dropped while the addon was disabled.
    return "unknown"
end

if next(accountLootByItem) then
    local loot = CreateFrame("Frame")
    loot:RegisterEvent("ENCOUNTER_LOOT_RECEIVED")
    -- Blizzard_FrameXML/BossBannerToast.lua consumes argument 5 as playerName;
    -- LootDocumentation's itemName/fileName labels do not describe that usage.
    loot:SetScript("OnEvent", function(_, _, _, itemID, _, quantity, recipient)
        local mountID = number(itemID) and accountLootByItem[itemID]
        local rule = accountLootSources[mountID]
        if not rule or not number(quantity) or quantity <= 0 or not readable(recipient)
            or type(recipient) ~= "string" or recipient == "" then return end
        local player = GetUnitName and GetUnitName("player", true)
        if not readable(player) or recipient ~= player then return end
        local now, previous = GetServerTime(), accountLootRecord(itemID)
        if previous and number(previous.expires) and previous.expires > now then return end
        local expires = resetAt(rule.frequency)
        if not expires then return end
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        if type(MountAtlasAccountDB.accountLootLocks) ~= "table" then MountAtlasAccountDB.accountLootLocks = {} end
        MountAtlasAccountDB.accountLootLocks[itemID] = { expires = expires, updated = now }
        if atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(mountID) end
        if atlas.refreshPlanSnapshot then atlas.refreshPlanSnapshot() end
        if atlas.refreshDetails then atlas.refreshDetails() end
    end)
end

local function raidKey(map, difficulty)
    return tostring(map) .. ":" .. tostring(difficulty)
end

local function raidLockID(map, difficulty, redirected)
    local modes = raidLocks[map]
    return modes and (modes[difficulty] or modes[redirected])
end

local function lockModes(map, lockID)
    local result = {}
    for id, lock in pairs(raidLocks[map]) do
        if lock == lockID then result[#result + 1] = id end
    end
    table.sort(result)
    return result
end

function atlas.raidSaveForCharacter(guid, mode)
    if not mode or not mode.map or not mode.lockDifficultyID then return end
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local record = characters and characters[guid]
    local saves = record and record.raidSaves
    if type(saves) ~= "table" then return end
    local function currentSave(difficulty)
        local save = saves[raidKey(mode.map, difficulty)]
        if type(save) == "table" and number(save.expires) and save.expires > GetServerTime() then return save end
    end
    local save = currentSave(mode.lockDifficultyID)
    if not save then
        for _, difficulty in ipairs(mode.lockDifficultyIDs or {}) do
            save = currentSave(difficulty)
            if save then break end
        end
    end
    if not save then return end
    if UnitGUID and guid == UnitGUID("player") then
        for _, instance in ipairs(instances) do
            if instance.detail == save then return save, instance.index end
        end
    end
    return save
end

function atlas.refreshBossLockouts(isReady)
    ready, worlds, worldsValid, instances = isReady == true, {}, false, {}
    if not ready then return end
    if GetNumSavedWorldBosses and GetSavedWorldBossInfo then
        local ok, count = pcall(GetNumSavedWorldBosses)
        if ok and number(count) then
            worldsValid = true
            for index = 1, count do
                local valid, _, id, reset = pcall(GetSavedWorldBossInfo, index)
                if valid and number(id) and number(reset) then
                    if reset > 0 then worlds[id] = GetServerTime() + reset end
                else worldsValid = false end
            end
        end
    end
    if not GetNumSavedInstances or not GetSavedInstanceInfo then return end
    local ok, count = pcall(GetNumSavedInstances)
    if not ok or not number(count) then return end
    local raidSaves, completeList = {}, true
    for index = 1, count do
        local valid, name, id, reset, difficulty, locked, extended, _, isRaid, _, difficultyName, bosses, progress, _, map = pcall(GetSavedInstanceInfo, index)
        if not valid or not number(map) or map <= 0 or not number(difficulty) or not number(reset)
            or not readable(locked) or not readable(extended) or not readable(isRaid) then completeList = false end
        if valid and number(map) and map > 0 and number(difficulty) and number(reset) and reset > 0
            and readable(locked) and readable(extended) and (locked == true or extended == true) then
            local raid = readable(isRaid) and isRaid == true
            local redirected = lockDifficulty(map, difficulty, raid)
            local ownLockID = raid and raidLockID(map, difficulty) or nil
            local lockID = ownLockID or (raid and raidLockID(map, redirected) or nil)
            local instance = { index = index, map = map, lockID = lockID,
                difficulty = ownLockID ~= nil and difficulty or redirected,
                expires = GetServerTime() + reset, bosses = number(bosses) and bosses or 0 }
            instances[#instances + 1] = instance
            if readable(isRaid) and isRaid and instance.difficulty then
                local save = { name = readable(name) and type(name) == "string" and name or nil,
                    id = number(id) and id > 0 and id or nil, expires = instance.expires,
                    difficultyID = difficulty,
                    difficulty = readable(difficultyName) and type(difficultyName) == "string" and difficultyName or nil,
                    total = number(bosses) and bosses or nil, defeated = number(progress) and progress or nil, encounters = {} }
                if GetSavedInstanceChatLink then
                    local success, link = pcall(GetSavedInstanceChatLink, index)
                    if success and readable(link) and type(link) == "string" then
                        save.link = link:match("|H(instancelock:[^|]+)|h")
                    end
                end
                for slot = 1, instance.bosses do
                    if not GetSavedInstanceEncounterInfo then break end
                    local success, boss, _, killed = pcall(GetSavedInstanceEncounterInfo, index, slot)
                    if success and readable(boss) and type(boss) == "string" and boss ~= "" then
                        local entry = { name = boss }
                        if readable(killed) and type(killed) == "boolean" then entry.killed = killed end
                        save.encounters[#save.encounters + 1] = entry
                    end
                end
                instance.detail = save
                raidSaves[raidKey(map, instance.difficulty)] = save
            end
        end
    end
    local guid = UnitGUID and UnitGUID("player")
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local record = characters and readable(guid) and characters[guid]
    if type(record) == "table" then
        if not completeList and type(record.raidSaves) == "table" then
            for key, save in pairs(record.raidSaves) do
                if not raidSaves[key] and type(save) == "table" and number(save.expires) and save.expires > GetServerTime() then
                    raidSaves[key] = save
                end
            end
        end
        record.raidSaves = next(raidSaves) and raidSaves or nil
    end
end

local function worldState(rule)
    if not ready then return "unknown" end
    local expires = rule.id and worlds[rule.id]
    if number(expires) and expires > GetServerTime() then return "boss", expires end
    local ok, complete
    if rule.quest and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        ok, complete = pcall(C_QuestLog.IsQuestFlaggedCompleted, rule.quest)
    end
    expires = resetAt(rule.frequency)
    if expires and ok and readable(complete) and complete == true then return "boss", expires, true end
    -- Completing the world quest is positive evidence only. Characters
    -- without world quests can still defeat the boss and receive loot.
    if expires and rule.worldQuest and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local valid, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, rule.worldQuest)
        if valid and readable(done) and done == true then return "boss", expires, true end
    end
    if expires and ((rule.id and worldsValid) or (ok and readable(complete) and complete == false)) then
        return "available", expires
    end
    return "unknown"
end

local function isRaidView(mount, view)
    if view.sourcePlaceKind == "Подземелье" then return false end
    return view.isRaid == true or view.sourcePlaceKind == "Рейд" or view == mount and mount.kind == "Рейд"
end

local function eligibleDifficulties(mount, view)
    local info = mount.sourceOverride or (atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id])
    local shared = atlas.raidLootReward and atlas.raidLootReward(mount)
    if shared and shared.difficultyID then return { [shared.difficultyID] = true } end
    if info and info.difficultyID then return { [info.difficultyID] = true } end
    local reward = atlas.attemptStages and atlas.attemptStages[mount.id]
    reward = reward and reward.reward
    for _, ids in ipairs({ view.difficulties or false, mount.difficulties or false, (info and info.difficulties) or false,
        (reward and not reward.historical and reward.difficulties) or false }) do
        if type(ids) == "table" and next(ids) then return ids end
    end
    -- A precise Mythic raid label has one numeric mode. Other display kinds
    -- merge different IDs (Heroic/Timewalking, Normal/LFR), so don't guess them.
    if atlas.sourceDifficulty and isRaidView(mount, view) then
        local modes = atlas.sourceDifficulty(view)
        if #modes == 1 and modes[1].kind == "mythic" then return { [16] = true } end
    end
end

local function encounterRoute(mount, view)
    local container = view.lootContainer
    local journalEncounter = container and container.journalEncounter or view.journalEncounter
    if not journalEncounter and atlas.resolveSourceEncounter then
        atlas.resolveSourceEncounter(view)
        journalEncounter = view.journalEncounter
    end
    local name, encounter, map
    if journalEncounter and EJ_GetEncounterInfo then
        local ok, n, _, _, _, _, _, e, m = pcall(EJ_GetEncounterInfo, journalEncounter)
        if ok then name, encounter, map = n, e, m end
    end
    if container then
        -- A boss chest uses the game map for lockouts and the UiMap for its pin.
        if not number(encounter) or encounter ~= container.encounter
            or not number(map) or map ~= container.instanceMap then name = nil end
        encounter, map = container.encounter, container.instanceMap
    elseif view == mount and mount.encounter and mount.map then
        encounter, map = mount.encounter, mount.map
    end
    if not number(encounter) or encounter <= 0 or not number(map) or map <= 0 then return end
    return { encounter = encounter, map = map, name = readable(name) and name or nil,
        isRaid = isRaidView(mount, view),
        difficulties = eligibleDifficulties(mount, view) }
end

local function encounterState(route, difficulty, fallbackExpiry, mode)
    local complete, expires
    if C_RaidLocks and C_RaidLocks.IsEncounterComplete then
        local allKnown = true
        for _, id in ipairs(mode and mode.lockDifficultyIDs or { difficulty }) do
            local ok, value = pcall(C_RaidLocks.IsEncounterComplete, route.map, route.encounter, id)
            if not ok or not readable(value) or type(value) ~= "boolean" then allKnown = false
            elseif value then complete = true; break end
        end
        if complete == nil and allKnown then complete = false end
    end
    -- Same saved-instance list as Blizzard's Raid Info. Match the game map,
    -- difficulty and the localized name resolved from this exact journal ID.
    for _, saved in ipairs(instances) do
        local sameLock
        if mode and mode.lockID ~= nil and saved.lockID ~= nil then sameLock = mode.lockID == saved.lockID
        else sameLock = saved.difficulty == difficulty end
        if saved.map == route.map and sameLock and saved.expires > GetServerTime() then
            expires = saved.expires
            if route.name and saved.detail then
                for _, entry in ipairs(saved.detail.encounters) do
                    if entry.name == route.name and type(entry.killed) == "boolean" then complete = complete == true or entry.killed end
                end
            elseif route.name and GetSavedInstanceEncounterInfo then
                for index = 1, saved.bosses do
                    local ok, name, _, killed = pcall(GetSavedInstanceEncounterInfo, saved.index, index)
                    if ok and readable(name) and name == route.name and readable(killed) and type(killed) == "boolean" then
                        complete = complete == true or killed
                    end
                end
            end
        end
    end
    return complete, expires or fallbackExpiry
end

function atlas.isBossLockoutSource(mount)
    if accountLootSources[mount.id] then return false end
    if atlas.worldBossLocks[mount.id] or mount.encounter or mount.lootContainer then return true end
    for _, view in ipairs(mount.sourceGroups or {}) do
        if view.lootContainer or view.sourceKind == "Босс" and (view.isRaid or view.sourcePlaceKind == "Подземелье") then
            return true
        end
    end
    return false
end

function atlas.isBossLockoutEligibilityUnverified(mount)
    local stages = (atlas.attemptStages or {})[mount.id]
    return stages and stages.reward and stages.reward.unverifiedEligibility == true
        and atlas.isBossLockoutSource(mount)
end

local function raidMode(map, difficulty)
    if not map then return end
    local redirected = C_RaidLocks and C_RaidLocks.GetRedirectedDifficultyID and lockDifficulty(map, difficulty, true)
    local modes = raidLocks[map]
    local lockID = raidLockID(map, difficulty, redirected)
    if lockID ~= nil then
        if redirected and modes[redirected] ~= nil and modes[redirected] ~= lockID then return end
        local ids = lockModes(map, lockID)
        return "lock:" .. lockID, lockID, ids[1], ids, modes[difficulty] ~= nil and difficulty or redirected
    end
    if modes then return end
    if redirected then return "difficulty:" .. redirected, nil, redirected, { redirected } end
end

-- Antorus was renumbered without changing the four independent weekly resets.
-- Keep persisted loot keys stable while live rows and new snapshots use DB2 IDs.
local antorusPreviousLocks = {
    [14] = { [352] = 1 }, [15] = { [353] = 2 }, [16] = { [354] = 3 }, [17] = { [355] = 4 },
}
local function previousAntorusLock(map, difficulty, lockID)
    if map ~= 1712 then return end
    local ids = antorusPreviousLocks[difficulty]
    return ids and ids[lockID]
end

function atlas.raidLootLockKey(map, difficulty)
    if not number(map) or map <= 0 or not number(difficulty) or difficulty <= 0 then return end
    local group, lockID, lockDifficultyID = raidMode(map, difficulty)
    if lockID ~= nil then
        local previous = previousAntorusLock(map, lockDifficultyID, lockID)
        return raidKey(map, previous and "lock:" .. previous or group)
    end
end

local function restoreMode(row, status)
    local modes = type(status) == "table" and type(status.difficultyStates) == "table" and status.difficultyStates or {}
    local previous = previousAntorusLock(row.map, row.lockDifficultyID, row.lockID)
    for _, saved in ipairs(modes) do
        if saved.map == row.map and saved.encounter == row.encounter then
            local savedMode = saved.lockDifficultyID or saved.difficultyID
            local sameLock = row.lockID ~= nil and saved.lockID == row.lockID
                or previous and saved.lockID == previous and (savedMode == nil or savedMode == row.lockDifficultyID)
            local oldMode = saved.lockID == nil and saved.lockDifficultyID == row.lockDifficultyID
            local oldKill = saved.lockID == nil and saved.state == "boss"
            if oldKill then
                oldKill = false
                for _, difficulty in ipairs(row.lockDifficultyIDs) do
                    if saved.lockDifficultyID == difficulty then oldKill = true; break end
                end
            end
            if sameLock or oldKill or oldMode and #row.lockDifficultyIDs == 1 then
                row.updated = status.updated
                if number(saved.expires) and saved.expires > GetServerTime()
                    and (saved.state == "boss" or saved.state == "available") then
                    row.state, row.expires, row.stale = saved.state, saved.expires, nil
                    if saved.state == "boss" or sameLock then return end
                elseif number(saved.expires) and row.state == "unknown" then
                    row.stale = true
                end
            end
        end
    end
end

function atlas.bossDifficultyLockouts(mount, selectedView, guid)
    if accountLootSources[mount.id] or atlas.worldBossLocks[mount.id] or not atlas.isBossLockoutSource(mount) then return {} end
    local current = UnitGUID and UnitGUID("player")
    local offline = guid ~= nil and guid ~= current
    local status
    if offline then
        local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
        local record = type(characters) == "table" and characters[guid]
        status = type(record) == "table" and type(record.planStatus) == "table" and record.planStatus[tostring(mount.id)]
    end
    local rows, byKey, eligibleRoutes, comparable = {}, {}, {}, {}
    local eligibilityUnknown = atlas.isBossLockoutEligibilityUnverified(mount)
    local fallbackExpiry = not offline and resetAt(atlas.lootFrequency(mount))
    local views = selectedView and { selectedView } or (mount.encounter or mount.lootContainer) and { mount } or mount.sourceGroups or {}
    for _, view in ipairs(views) do
        local route = encounterRoute(mount, view)
        local isRaid = isRaidView(mount, view)
        local difficulties = route and route.difficulties or eligibleDifficulties(mount, view)
        if isRaid and (route or view == mount or view.sourceKind == "Босс") and type(difficulties) == "table" then
            local ids = {}
            for id, enabled in pairs(difficulties) do if enabled and number(id) and id > 0 then ids[#ids + 1] = id end end
            table.sort(ids)
            for _, id in ipairs(ids) do
                local map, encounter = route and route.map, route and route.encounter
                local group, lockID, lockDifficultyID, lockDifficultyIDs, displayMode = raidMode(map, id)
                displayMode = displayMode or id
                local encounterKey = raidKey(map, encounter)
                local key = encounterKey .. ":" .. (group or ("mode:" .. id))
                local row = byKey[key]
                if not row then
                    row = { difficultyID = displayMode, difficultyIDs = {}, lockDifficultyID = lockDifficultyID,
                        lockID = lockID, lockDifficultyIDs = lockDifficultyIDs,
                        map = map, encounter = encounter,
                        state = "unknown", eligibilityUnknown = eligibilityUnknown,
                        updated = GetServerTime() }
                    rows[#rows + 1], byKey[key] = row, row
                    local groups = comparable[encounterKey] or { count = 0 }
                    groups.count = groups.count + 1
                    groups.unknown = groups.unknown or lockID == nil
                    comparable[encounterKey] = groups
                end
                if route and (view.lootContainer or view.trackingCompatible ~= false) then
                    eligibleRoutes[row] = route
                end
                local seen
                for _, alias in ipairs(row.difficultyIDs) do if alias == displayMode then seen = true end end
                if not seen then row.difficultyIDs[#row.difficultyIDs + 1] = displayMode end
            end
        end
    end
    for _, row in ipairs(rows) do
        local groups = comparable[raidKey(row.map, row.encounter)]
        row.shared = row.lockDifficultyID ~= nil and #row.difficultyIDs > 1
        if row.shared then row.independent = false
        elseif groups.count > 1 and not groups.unknown then row.independent = true end
        local route = eligibleRoutes[row]
        if row.lockDifficultyID and route and not eligibilityUnknown then
            if offline then
                restoreMode(row, status)
            elseif ready then
                local complete, expires = encounterState(route, row.lockDifficultyID, fallbackExpiry, row)
                row.expires = expires
                if expires and type(complete) == "boolean" then row.state = complete and "boss" or "available" end
            end
        end
    end
    table.sort(rows, function(a, b) return a.difficultyID < b.difficultyID end)
    return rows
end

function atlas.bossLockout(mount, selectedView)
    if accountLootSources[mount.id] then return end
    local world = atlas.worldBossLocks[mount.id]
    if world then
        local expires = atlas.worldBossVictoryExpiry and atlas.worldBossVictoryExpiry(mount.id)
        if expires then return "boss", expires end
        local state, reset, questFlag = worldState(world)
        if atlas.samplePlanWorldBoss then return atlas.samplePlanWorldBoss(mount.id, state, reset, questFlag) end
        return state, reset
    end
    if not atlas.isBossLockoutSource(mount) then return end
    if not ready then return "unknown" end
    local modes = atlas.bossDifficultyLockouts(mount, selectedView)
    if #modes > 0 then
        local available, unknown, expires
        for _, row in ipairs(modes) do
            if row.state == "available" then available = true
            elseif row.state ~= "boss" then unknown = true end
            if row.expires then expires = expires and math.min(expires, row.expires) or row.expires
            else unknown = true end
        end
        if available and expires then return "available", expires, modes end
        if not unknown and expires then return "boss", expires, modes end
        return "unknown", nil, modes
    end
    if atlas.isBossLockoutEligibilityUnverified(mount) then return "unknown" end
    local fallbackExpiry = resetAt(atlas.lootFrequency(mount))
    local expires
    local views = selectedView and { selectedView } or mount.encounter and { mount } or mount.sourceGroups or {}
    local unknown, available, checked = false, false, false
    for _, view in ipairs(views) do
        local route = encounterRoute(mount, view)
        if not route or not route.difficulties or view.trackingCompatible == false and not view.lootContainer then unknown = true
        else
            local seen = {}
            for difficulty, enabled in pairs(route.difficulties) do
                if enabled then
                    difficulty = lockDifficulty(route.map, difficulty, route.isRaid)
                    if not difficulty then unknown = true
                    elseif not seen[difficulty] then
                        seen[difficulty] = true
                        local complete, untilTime = encounterState(route, difficulty, fallbackExpiry)
                        checked = true
                        if complete == false and untilTime then available = true
                        elseif complete ~= true then unknown = true end
                        if untilTime then expires = expires and math.min(expires, untilTime) or untilTime
                        else unknown = true end
                    end
                end
            end
        end
    end
    if available and expires then return "available", expires end
    if checked and not unknown and expires then return "boss", expires end
    return "unknown"
end
