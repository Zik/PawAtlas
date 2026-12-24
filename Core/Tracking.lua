local _, atlas = ...
local recent = {}
local lockoutsReady = false
local suppressedCharacters = {}
local statisticCombatUntil
local statisticSamples = {}
local statisticVictories = {}
local npcStatistics, encounterStatistics = {}, {}
local questRefreshPending = false
local raidRefreshPending = false
local encounterTargets, visitTargets = {}, {}
local lastLootPrune
local pendingAttemptRefresh
local bonusRollPrompts, activeBonusRoll = {}, nil
local worldCreatureEvidence, nextWorldCreaturePrune = {}, 0
local bossHunts = {}
local npcLootQuestIndex = {}
local anniversaryLootByQuest, anniversaryLootByNPC = {}, {}
local anniversarySamples, anniversaryGUID = {}, nil
local rewardObjects, rewardCorpses, raidChestNames = {}, {}, {}
local rewardVictories, rewardVictoryMounts, legacyRaidCorpseRoutes = {}, {}, {}
local activeRewardEncounters = {}
local completionMounts = { ACHIEVEMENT_EARNED = {}, QUEST_TURNED_IN = {} }
local enteredWorld
-- BfA expedition Map.db2 IDs tracked by Rarity: Collector's Edition.
local islandMaps = {
    [1813] = true, [1814] = true, [1879] = true, [1882] = true, [1883] = true, [1892] = true,
    [1893] = true, [1897] = true, [1898] = true, [1907] = true, [2124] = true,
}

local function requestLockoutsAfterKill()
    if raidRefreshPending then return end
    raidRefreshPending = true
    C_Timer.After(1, function()
        raidRefreshPending = false
        RequestRaidInfo()
    end)
end

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function inCombat()
    local combat = InCombatLockdown and InCombatLockdown()
    return readable(combat) and combat == true
end

local function validNumber(value)
    return readable(value) and type(value) == "number" and value >= 0 and value < math.huge
end

local function modeBoolean(getter, ...)
    local value = getter and getter(...)
    if readable(value) and type(value) == "boolean" then return value end
end

function atlas.currentCharacterModes()
    local api = C_PvP
    local result = {
        warModeActive = modeBoolean(api and api.IsWarModeActive),
        warModeDesired = modeBoolean(api and api.IsWarModeDesired),
        chromieTimeActive = modeBoolean(C_PlayerInfo and C_PlayerInfo.IsPlayerInChromieTime),
    }
    if result.chromieTimeActive == true and UnitChromieTimeID then
        local id = UnitChromieTimeID("player")
        if validNumber(id) and id > 0 then
            result.chromieTimeID = id
            local option = C_ChromieTime and C_ChromieTime.GetChromieTimeExpansionOption
                and C_ChromieTime.GetChromieTimeExpansionOption(id)
            if option and option.id == id and readable(option.name) and type(option.name) == "string" and option.name ~= "" then
                result.chromieTimeName = option.name
            end
        end
    end
    return result
end

local previousModes
local modeEvents = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "WAR_MODE_STATUS_UPDATE", "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_UPDATE_RESTING", "PLAYER_LEVEL_UP" }) do
    modeEvents:RegisterEvent(event)
end
modeEvents:RegisterUnitEvent("UNIT_PHASE", "player")
modeEvents:RegisterEvent("PLAYER_FLAGS_CHANGED")
modeEvents:SetScript("OnEvent", function(_, event, unit)
    if (event == "UNIT_PHASE" or event == "PLAYER_FLAGS_CHANGED") and unit ~= "player" then return end
    local current = atlas.currentCharacterModes()
    -- Zone, combat, resting and level changes can affect Blizzard's open tooltip by themselves.
    local changed = previousModes == nil or (event ~= "WAR_MODE_STATUS_UPDATE" and event ~= "PLAYER_FLAGS_CHANGED" and event ~= "UNIT_PHASE")
    for _, key in ipairs({ "warModeActive", "warModeDesired", "chromieTimeActive", "chromieTimeID", "chromieTimeName" }) do
        if previousModes and current[key] ~= previousModes[key] then changed = true end
    end
    previousModes = current
    local guid = UnitGUID and UnitGUID("player")
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local record = readable(guid) and type(characters) == "table" and characters[guid]
    if type(record) == "table" and current.warModeDesired ~= nil then
        record.warModeDesired = current.warModeDesired
    end
    if changed and atlas.refreshCharacterModes then atlas.refreshCharacterModes() end
end)

local function active(expires, now)
    return validNumber(expires) and expires > (now or GetServerTime())
end

local function refresh()
    pendingAttemptRefresh = nil
    if atlas.capturePlanSnapshot then atlas.capturePlanSnapshot(lockoutsReady) end
    if atlas.refreshDetails then atlas.refreshDetails() end
end

function atlas.queueAttemptRefresh(planChanged)
    if atlas.invalidateCatalogAttemptOrder then atlas.invalidateCatalogAttemptOrder() end
    local pending = pendingAttemptRefresh
    if pending then
        if planChanged then pending.capture = true end
        return
    end
    pending = { capture = planChanged }
    pendingAttemptRefresh = pending
    C_Timer.After(0, function()
        if pendingAttemptRefresh ~= pending then return end
        pendingAttemptRefresh = nil
        if pending.capture then refresh()
        elseif atlas.refreshDetails then atlas.refreshDetails() end
    end)
end

local function localKills(mount)
    local counts = type(MountAtlasDB) == "table" and MountAtlasDB.kills
    local count = type(counts) == "table" and counts[mount.countKey or tostring(mount.id)]
    return validNumber(count) and math.floor(count) or 0
end

function atlas.usesKillAPI(mount)
    return atlas.killStatistics[mount.id] ~= nil
end

function atlas.tracksBossLoot(id)
    local source = atlas.dropSourceInfo and atlas.dropSourceInfo[id]
    if not (source and source.lootContainer or atlas.challengeLootContainers and atlas.challengeLootContainers[id]) then return false end
    local stages = atlas.attemptStages and atlas.attemptStages[id]
    return stages and stages.reward and not stages.reward.unverifiedEligibility
end

local function readStatistic(id)
    -- Some historical statistic IDs are unavailable in the current client.
    local ok, value = pcall(GetStatistic, id)
    if not ok or not readable(value) then return end
    if type(value) == "string" then
        if value:match("^%s*%-%-?%s*$") then return false end
        value = value:gsub(" ", ""):gsub(" ", ""):gsub("[%s,%.]", "")
        value = value:match("^%d+$") and tonumber(value) or nil
    end
    if validNumber(value) then return math.floor(value) end
end

local unavailableStatistic = {}
local function readStatistics(ids, observed, scan)
    if not GetStatistic then return end
    local total, samples = 0, {}
    for _, id in ipairs(ids) do
        local value = scan and scan[id]
        if value == nil then
            value = readStatistic(id)
            if scan then scan[id] = value == nil and unavailableStatistic or value end
        elseif value == unavailableStatistic then value = nil end
        samples[id] = value
        -- One difficulty can still be loading while another records a kill.
        total = total + math.max(value or 0, observed and observed[id] or 0)
    end
    if next(samples) then return total, samples end
end

-- Account totals retain one contribution per character GUID. Local attempts and
-- API snapshots are separate: API history already includes observed encounters.
local function activeCharacterGUID()
    local guid = UnitGUID and UnitGUID("player")
    if not readable(guid) or type(guid) ~= "string" or guid == "" then return nil end
    if suppressedCharacters[guid] then return nil end
    return guid
end

local function characterCounts()
    local guid = activeCharacterGUID()
    if not guid then return end
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    if type(MountAtlasAccountDB.characters) ~= "table" then MountAtlasAccountDB.characters = {} end
    local record = MountAtlasAccountDB.characters[guid]
    if type(record) ~= "table" then
        record = {}
        MountAtlasAccountDB.characters[guid] = record
    end
    if type(record.kills) ~= "table" then record.kills = {} end
    if type(record.statistics) ~= "table" then record.statistics = {} end
    -- Offline alts still have their own saved kill cache. A shared reset must
    -- invalidate that cache before a later login can migrate or increment it.
    if type(MountAtlasDB) == "table" then
        local generation = validNumber(MountAtlasAccountDB.statisticsGeneration)
            and math.floor(MountAtlasAccountDB.statisticsGeneration) or 0
        local localGeneration = validNumber(MountAtlasDB.statisticsGeneration)
            and math.floor(MountAtlasDB.statisticsGeneration) or 0
        if localGeneration ~= generation then MountAtlasDB.kills = {} end
        MountAtlasDB.statisticsGeneration = generation
    end
    local name, realm
    if UnitFullName then name, realm = UnitFullName("player") end
    if readable(name) and type(name) == "string" and name ~= "" then record.name = name end
    if not realm or realm == "" then realm = GetRealmName and GetRealmName() end
    if readable(realm) and type(realm) == "string" and realm ~= "" then record.realm = realm end
    local level = UnitLevel and UnitLevel("player")
    if validNumber(level) and level > 0 then record.level = math.floor(level) end
    if previousModes and previousModes.warModeDesired ~= nil then record.warModeDesired = previousModes.warModeDesired end
    local class
    if UnitClass then class = select(2, UnitClass("player")) end
    if readable(class) and type(class) == "string" and class ~= "" then record.class = class end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if readable(faction) and (faction == "Horde" or faction == "Alliance") then record.faction = faction end
    if not record.migrated and type(MountAtlasDB) == "table" and type(MountAtlasDB.kills) == "table" then
        for key, count in pairs(MountAtlasDB.kills) do
            if validNumber(count) then record.kills[key] = math.floor(count) end
        end
        record.migrated = true
    end
    return record
end

function atlas.islandExpeditionCompletions()
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local total = 0
    for guid, character in pairs(type(characters) == "table" and characters or {}) do
        local count = type(character) == "table" and character.islandExpeditionCompletions
        if not suppressedCharacters[guid] and validNumber(count) then total = total + math.floor(count) end
    end
    return total
end

local function onDifferentMap(map, instanceType, island)
    return validNumber(map) and map ~= island and (map > 0 or (readable(instanceType) and instanceType == "none"))
end

function atlas.pendingIslandExpeditionMap()
    local map = select(8, GetInstanceInfo())
    if validNumber(map) and islandMaps[map] and MountAtlasDB.completedIslandMap ~= map then return map end
end

local function recordIslandCompletion(map)
    if not validNumber(map) or not islandMaps[map] or MountAtlasDB.completedIslandMap == map then return end
    -- ISLAND_COMPLETED is synchronous and only identifies the map and winner.
    -- Ignore a replay after zoning out, but trust the event while instance data loads.
    local _, instanceType, _, _, _, _, _, instanceMap = GetInstanceInfo()
    if onDifferentMap(instanceMap, instanceType, map) then return end
    local character = characterCounts()
    if not character then return end
    MountAtlasDB.completedIslandMap = map
    local count = character.islandExpeditionCompletions
    character.islandExpeditionCompletions = (validNumber(count) and math.floor(count) or 0) + 1
    if atlas.recordBrokerAttempt and atlas.islandSalvageMounts then
        atlas.recordBrokerAttempt(atlas.islandSalvageMounts)
    end
    if atlas.invalidateCatalogAttemptOrder then atlas.invalidateCatalogAttemptOrder() end
    if atlas.settleIslandExpeditionAcquisitions then atlas.settleIslandExpeditionAcquisitions(map) end
    local settings = MountAtlasAccountDB.settings
    if (not settings or settings.chatMessages ~= false) and DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage("PawAtlas: " .. atlas.L("SOURCE_EXPEDITIONS_COMPLETED", atlas.islandExpeditionCompletions()))
    end
    if atlas.refreshIslandExpeditionDetails then atlas.refreshIslandExpeditionDetails() end
end

-- Stage attempts share character identity/removal with boss statistics, but
-- never inherit a kill count as fishing casts or opened containers.
function atlas.currentAttemptCharacter()
    return characterCounts()
end

function atlas.characterFaction(guid)
    local current = UnitGUID and UnitGUID("player")
    if not readable(current) then current = nil end
    local faction
    if not guid or guid == current then
        faction = UnitFactionGroup and UnitFactionGroup("player")
    else
        local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
        local record = type(characters) == "table" and characters[guid]
        faction = type(record) == "table" and record.faction
    end
    if readable(faction) and (faction == "Horde" or faction == "Alliance") then return faction end
end

function atlas.sourceAvailableToCharacter(npc, guid)
    local required = atlas.npcSourceFactions and atlas.npcSourceFactions[npc]
    if not required then return true end
    local faction = atlas.characterFaction(guid)
    if faction then return required == faction end
end

function atlas.isCharacterSuppressed(guid)
    return suppressedCharacters[guid] == true
end

local function accountCharacterPins(account)
    local settings = account and account.settings
    local pins = type(settings) == "table" and settings.plannerPinnedCharacters
    if type(pins) == "table" then return pins end
end

function atlas.removeAccountCharacter(guid)
    if type(guid) ~= "string" or type(MountAtlasAccountDB) ~= "table"
        or type(MountAtlasAccountDB.characters) ~= "table" then return false end
    local character = MountAtlasAccountDB.characters[guid]
    if not character then return false end
    if atlas.preserveStageDailyLocks then atlas.preserveStageDailyLocks(character) end
    MountAtlasAccountDB.characters[guid] = nil
    local pins = accountCharacterPins(MountAtlasAccountDB)
    if pins then pins[guid] = nil end
    local order = MountAtlasAccountDB.characterOrder
    if type(order) == "table" then
        for i = #order, 1, -1 do
            if order[i] == guid then table.remove(order, i) end
        end
    end
    if atlas.removeImportedCharacterDelta then atlas.removeImportedCharacterDelta(guid) end
    -- Current-character reads happen during UI refresh; wait for a new login
    -- before allowing them to recreate an explicitly removed record.
    suppressedCharacters[guid] = true
    if atlas.invalidateCatalogAttemptOrder then atlas.invalidateCatalogAttemptOrder() end
    refresh()
    if atlas.refreshAccountSettings then atlas.refreshAccountSettings() end
    return true
end

local statisticRetryDelays = { 2, 5, 8, 10, 15, 20 }
-- After() runs on the next available frame, including the last scheduled scan.
local statisticConfirmationWindow = statisticRetryDelays[#statisticRetryDelays] + 0.5

-- Either half of a world-boss confirmation can arrive just before /reload.
local function savePendingWorldBossStatistics(record)
    if not record then return end
    local now, server = GetTime(), GetServerTime()
    local saved = {}
    for id in pairs(atlas.worldBossLocks or {}) do
        local ids, observed = atlas.killStatistics[id], statisticSamples[id]
        if ids and #ids == 1 and observed then
            local stat = ids[1]
            local rise = observed.pending and observed.pending[stat]
            local victory = statisticVictories[stat]
            if rise and rise.expires > now then
                saved[id] = { rise = rise.value, expires = server + (rise.expires - now) }
            elseif victory and victory.expires > now and observed.usedVictory ~= victory then
                local baseline = observed[stat]
                local expected = victory.expected or (baseline ~= nil and (baseline or 0) + 1)
                if expected then saved[id] = { expected = expected, expires = server + (victory.expires - now) } end
            end
        end
    end
    record.pendingWorldBossStatistics = next(saved) and saved or nil
end

local function restorePendingWorldBossStatistics(record, reloading)
    if not record then return end
    local saved = record.pendingWorldBossStatistics
    record.pendingWorldBossStatistics = nil
    if not readable(reloading) or reloading ~= true or type(saved) ~= "table" then return end
    local now, server = GetTime(), GetServerTime()
    for id in pairs(atlas.worldBossLocks or {}) do
        local ids, entry = atlas.killStatistics[id], saved[id]
        if ids and #ids == 1 and type(entry) == "table" and validNumber(entry.expires)
            and entry.expires > server and entry.expires <= server + statisticConfirmationWindow then
            local stat, expires = ids[1], now + (entry.expires - server)
            if validNumber(entry.rise) and entry.rise > 0 then
                statisticSamples[id] = { [stat] = entry.rise, pending = { [stat] = { value = entry.rise, expires = expires } } }
            elseif validNumber(entry.expected) and entry.expected > 0 then
                statisticSamples[id] = { [stat] = entry.expected - 1 }
                statisticVictories[stat] = { expected = entry.expected, expires = expires }
            end
        end
    end
end

-- A statistic can update before an encounter or loot event confirms its source.
local function confirmStatisticRise(observed, stat, value, candidate, victory, time)
    if candidate then
        observed.pending = observed.pending or {}
        observed.pending[stat] = { value = value, expires = time + statisticConfirmationWindow }
    end
    local pending = observed.pending and observed.pending[stat]
    if not pending then return false end
    -- A cold client can briefly report zero or an older cumulative count
    -- after /reload. Wait for the exact pending value without extending it.
    if value > pending.value or pending.expires < time then
        observed.pending[stat] = nil
    elseif victory and value == pending.value then
        observed.pending[stat] = nil
        return true
    end
    return false
end

local function statisticFactionEligible(id)
    local stages = atlas.attemptStages and atlas.attemptStages[id]
    local reward = stages and stages.reward
    if not reward or not (reward.requiresHorde or reward.requiresAlliance) then return true end
    local faction = atlas.characterFaction()
    return (reward.requiresHorde and faction == "Horde") or (reward.requiresAlliance and faction == "Alliance")
end

local function observeStatistic(id, previous, count, samples, observed)
    local increase, confirmed = 0, false
    local time = GetTime()
    local duringGameplay = statisticCombatUntil and time <= statisticCombatUntil
    local singleStatistic = #atlas.killStatistics[id] == 1
    local worldBoss = singleStatistic and atlas.worldBossLocks and atlas.worldBossLocks[id]
    for statisticID, value in pairs(samples or {}) do
        local baseline = observed[statisticID]
        if value == false then
            if baseline == nil then observed[statisticID] = false end
        else
            local sampledBaseline = baseline
            -- Only a single-statistic mount has an unambiguous saved baseline.
            if singleStatistic and validNumber(previous) and previous > 0 then
                baseline = math.max(baseline or 0, previous)
            end
            local evidence = statisticVictories[statisticID]
            -- Restored evidence can only confirm the next expected value once.
            local victory = evidence and evidence.expires >= time
                and (not evidence.expected or (value == evidence.expected and observed.usedVictory ~= evidence))
            -- Outside combat, world bosses can update an already sampled total
            -- while the same kill's encounter or corpse is still being reported.
            local candidate = count > (previous or 0) and (baseline == false and value == 1
                or worldBoss and not duringGameplay and validNumber(sampledBaseline) and value == baseline + 1)
            if confirmStatisticRise(observed, statisticID, value, candidate, victory, time) then
                increase, confirmed = increase + 1, true
                if worldBoss then observed.usedVictory = evidence end
            elseif validNumber(baseline) and value > baseline and (duringGameplay or victory) then
                increase = increase + value - baseline
                -- A live rise can first be read by a card or an import, before the event scan.
                if victory or validNumber(sampledBaseline) then confirmed = true end
                if worldBoss and victory then observed.usedVictory = evidence end
            end
            observed[statisticID] = math.max(baseline or 0, value)
        end
    end
    -- Rarity keeps the account statistic floor for both faction variants, but
    -- only the current faction receives a new attempt on top of imported history.
    if increase > 0 and not statisticFactionEligible(id) then return 0, false end
    return increase, confirmed
end

local function statisticTotal(previous, count)
    -- The API can briefly return zero before loading the cumulative value.
    return validNumber(previous) and math.max(math.floor(previous), count) or count
end

local function statisticBrokerTargets(id)
    if type(id) == "string" then return atlas.statisticStageMountIDs and atlas.statisticStageMountIDs(id) end
    return id
end

local function notifyStatistic(id, grew, confirmed, changed, credited)
    local eligible = (grew or confirmed) and statisticFactionEligible(id)
    local targets = eligible and confirmed and atlas.recordBrokerAttempt and statisticBrokerTargets(id)
    if targets then
        if not credited then
            atlas.recordBrokerAttempt(targets)
        elseif type(targets) == "table" then
            for mountID in pairs(targets) do credited[mountID] = true end
        else
            credited[targets] = true
        end
    end
    if eligible and grew and atlas.notifyKillStatistic then atlas.notifyKillStatistic(id) end
    if changed and atlas.invalidateCatalogAttemptOrder then atlas.invalidateCatalogAttemptOrder() end
end

local function saveStatistic(record, id, count, samples, credited)
    if count == nil then return end
    local previous = record.statistics[id]
    local observed = statisticSamples[id] or {}
    statisticSamples[id] = observed
    local increase, confirmed = observeStatistic(id, previous, count, samples, observed)
    local grew = increase > 0
    if grew and atlas.recordImportedStatistic then
        atlas.recordImportedStatistic(id, UnitGUID("player"), increase)
    end
    record.statistics[id] = statisticTotal(previous, count)
    local changed = grew or record.statistics[id] ~= previous
    notifyStatistic(id, grew, confirmed, changed, credited)
    return changed
end

local function seedStatisticSamples(samples, ids, statistics)
    for _, statisticID in ipairs(ids) do
        local value = statistics[statisticID]
        if validNumber(value) then samples[statisticID] = math.max(samples[statisticID] or 0, math.floor(value)) end
    end
end

function atlas.seedImportedStatistics(guid, statistics)
    local current = UnitGUID and UnitGUID("player")
    if not readable(current) or guid ~= current or suppressedCharacters[guid] or type(statistics) ~= "table" then return end
    for id, ids in pairs(atlas.killStatistics) do
        local samples = statisticSamples[id] or {}
        statisticSamples[id] = samples
        seedStatisticSamples(samples, ids, statistics)
    end
end

function atlas.planRarityStatistic(id, snapshot, scan)
    local guid = activeCharacterGUID()
    if not guid or atlas.tracksBossLoot(id) then return end
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local record = type(characters) == "table" and characters[guid]
    local previous = type(record) == "table" and type(record.statistics) == "table" and record.statistics[id]
    previous = validNumber(previous) and math.floor(previous) or nil
    local source = snapshot[guid]
    local supplied = source and source.values[id]
    local baseline = supplied and statisticTotal(previous, supplied) or previous
    local ids = atlas.killStatistics[id]
    local observed = {}
    for key, value in pairs(statisticSamples[id] or {}) do observed[key] = value end
    if observed.pending then
        local pending = {}
        for key, value in pairs(observed.pending) do pending[key] = value end
        observed.pending = pending
    end
    local count, samples = readStatistics(ids, observed, scan)
    if count == nil then return end
    -- Read native growth against its own baseline. Rarity may already have
    -- sampled the same victory in accountWideStatistics.
    local increase, confirmed = observeStatistic(id, previous, count, samples, observed)
    if source then
        seedStatisticSamples(observed, ids, source.statistics)
        count = 0
        for _, statisticID in ipairs(ids) do count = count + (observed[statisticID] or 0) end
    end
    return { guid = guid, previous = previous, baseline = baseline, total = statisticTotal(baseline, count),
        increase = increase, confirmed = confirmed }, observed
end

function atlas.applyRarityStatistics(characters, observations, samples)
    for id, observation in pairs(observations) do
        local guid = observation.guid
        local record = characters[guid]
        if type(record) ~= "table" then
            record = {}
            characters[guid] = record
        end
        if type(record.statistics) ~= "table" then record.statistics = {} end
        statisticSamples[id] = samples[id]
        record.statistics[id] = observation.total
    end
end

function atlas.notifyRarityStatistics(observations)
    local credited = {}
    for id, observation in pairs(observations) do
        local grew = observation.increase > 0
        notifyStatistic(id, grew, observation.confirmed, grew or observation.total ~= observation.baseline, credited)
    end
    if next(credited) then atlas.recordBrokerAttempt(credited) end
end

local function syncStatistics()
    local record = characterCounts()
    if not record then return end
    -- Several rewards can use the same statistic. Only the API reading is
    -- shared within a scan; each reward keeps its own history and eligibility.
    local changed, credited, scan = false, {}, {}
    for id, statistics in pairs(atlas.killStatistics) do
        local count, samples
        if not atlas.tracksBossLoot(id) then count, samples = readStatistics(statistics, statisticSamples[id], scan) end
        -- An unavailable API must not erase the last valid character snapshot.
        if saveStatistic(record, id, count, samples, credited) then changed = true end
    end
    if next(credited) and atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(credited) end
    return changed
end

function atlas.accountCharacterCount()
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local count = 0
    for _, record in pairs(type(characters) == "table" and characters or {}) do
        if type(record) == "table" then count = count + 1 end
    end
    return count
end

local function warbandCharacter(guid)
    if not readable(guid) or type(guid) ~= "string" then return end
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local record = type(characters) == "table" and characters[guid]
    if type(record) == "table" then return record end
end

function atlas.isWarbandCharacterHidden(guid)
    local record = warbandCharacter(guid)
    return record ~= nil and record.hiddenFromWarband == true
end

function atlas.setWarbandCharacterHidden(guid, hidden)
    local record = warbandCharacter(guid)
    if not record or type(hidden) ~= "boolean" then return false end
    if (record.hiddenFromWarband == true) == hidden then return true end
    record.hiddenFromWarband = hidden and true or nil
    local saved = MountAtlasAccountDB.settings
    if hidden and type(saved) == "table" and saved.plannerCharacterGUID == guid then
        atlas.selectPlanCharacter(nil)
    end
    if atlas.refreshOpenWarbandQuestNodes then atlas.refreshOpenWarbandQuestNodes() end
    if atlas.refreshDetails then atlas.refreshDetails() end
    return true
end

local function orderedAccountCharacters(includeHidden, ignorePins)
    local account = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB
    local characters = account and account.characters
    local order = account and account.characterOrder
    local pins = accountCharacterPins(account)
    local positions = {}
    if type(order) == "table" then
        for i, guid in ipairs(order) do
            if type(guid) == "string" and not positions[guid] then positions[guid] = i end
        end
    end
    local result = {}
    for guid, record in pairs(type(characters) == "table" and characters or {}) do
        if type(record) == "table" and (includeHidden or record.hiddenFromWarband ~= true) then
            result[#result + 1] = { guid = guid, name = record.name or "—", realm = record.realm or "—",
                level = record.level, class = record.class, warModeDesired = record.warModeDesired,
                pinned = pins ~= nil and pins[guid] == true }
        end
    end
    table.sort(result, function(a, b)
        if not ignorePins and a.pinned ~= b.pinned then return a.pinned end
        local first, second = positions[a.guid], positions[b.guid]
        if first ~= second then return (first or math.huge) < (second or math.huge) end
        if a.realm ~= b.realm then return a.realm < b.realm end
        if a.name ~= b.name then return a.name < b.name end
        return tostring(a.guid) < tostring(b.guid)
    end)
    return result
end

function atlas.accountCharacters(includeHidden)
    return orderedAccountCharacters(includeHidden)
end

local function refreshCharacterOrder()
    if atlas.refreshAccountSettings then atlas.refreshAccountSettings() end
    if atlas.refreshDetails then atlas.refreshDetails() end
end

function atlas.setAccountCharacterPinned(guid, pinned)
    if not warbandCharacter(guid) or type(pinned) ~= "boolean" then return false end
    local account = MountAtlasAccountDB
    local pins = accountCharacterPins(account)
    if (pins ~= nil and pins[guid] == true) == pinned then return false end
    if not pins then
        if type(account.settings) ~= "table" then account.settings = {} end
        pins = {}
        account.settings.plannerPinnedCharacters = pins
    end
    pins[guid] = pinned and true or nil
    refreshCharacterOrder()
    return true
end

function atlas.moveAccountCharacter(guid, anchorGUID, after)
    if not warbandCharacter(guid) or not warbandCharacter(anchorGUID) or guid == anchorGUID then return false end
    local account = MountAtlasAccountDB
    local pins = accountCharacterPins(account)
    local pinned = pins ~= nil and pins[guid] == true
    if pinned ~= (pins ~= nil and pins[anchorGUID] == true) then return false end

    local order, group, slots = {}, {}, {}
    local sourceIndex, anchorIndex
    for i, character in ipairs(orderedAccountCharacters(true, true)) do
        local id = character.guid
        order[i] = id
        if character.pinned == pinned then
            group[#group + 1], slots[#slots + 1] = id, i
            if id == guid then sourceIndex = #group end
            if id == anchorGUID then anchorIndex = #group end
        end
    end
    if not sourceIndex or not anchorIndex or sourceIndex == anchorIndex + (after and 1 or -1) then return false end

    table.remove(group, sourceIndex)
    if sourceIndex < anchorIndex then anchorIndex = anchorIndex - 1 end
    table.insert(group, anchorIndex + (after and 1 or 0), guid)
    -- Keep the other group's slots while writing the shared manual order.
    for i, id in ipairs(group) do order[slots[i]] = id end
    account.characterOrder = order
    refreshCharacterOrder()
    return true
end

local scanGeneration = 0
local statisticRetryGeneration = 0
local pendingStatisticScans = {}

local function refreshChangedStatistics()
    if not syncStatistics() then return end
    refresh()
end

local function queueStatisticScan(delay)
    local generation = scanGeneration
    local pending = pendingStatisticScans[delay]
    if pending == generation then return end
    pendingStatisticScans[delay] = generation
    C_Timer.After(delay, function()
        if generation ~= scanGeneration then return end
        pendingStatisticScans[delay] = nil
        refreshChangedStatistics()
    end)
end

local function queueStatisticRetries()
    -- Journal-only bosses and prerequisite items may have no encounter/NPC
    -- mapping. Keep Rarity's post-combat retries for delayed API statistics.
    queueStatisticScan(.25)
    statisticRetryGeneration = statisticRetryGeneration + 1
    local generation, retryGeneration = scanGeneration, statisticRetryGeneration
    for _, delay in ipairs(statisticRetryDelays) do
        C_Timer.After(delay, function()
            if generation ~= scanGeneration or retryGeneration ~= statisticRetryGeneration then return end
            refreshChangedStatistics()
        end)
    end
end

local function indexStatisticSource(index, key, stat, source)
    if not key then return end
    local entries = index[key] or {}
    index[key] = entries
    entries[#entries + 1] = { stat = stat, source = source }
end

local function markStatisticVictory(entries, difficulty, map)
    if not entries then return false end
    local time, changed, matched = GetTime(), false, false
    for _, entry in ipairs(entries) do
        local source = entry.source
        if (not source.map or (validNumber(map) and map == source.map))
            and (not source.difficulties or (validNumber(difficulty) and source.difficulties[difficulty])) then
            matched = true
            local expires = time + statisticConfirmationWindow
            local evidence = statisticVictories[entry.stat]
            if not evidence or evidence.expires < time then
                statisticVictories[entry.stat] = { expires = expires }
                changed = true
            elseif not evidence.expected then
                if expires > evidence.expires + 1 then changed = true end
                evidence.expires = expires
            end
        end
    end
    return changed, matched
end

local function readableTable(value)
    return readable(value) and type(value) == "table" and (not canaccesstable or canaccesstable(value))
end

local function confirmBossStatistics(encounter, difficulty, units)
    local _, _, instanceDifficulty, _, _, _, _, map = GetInstanceInfo()
    if not validNumber(difficulty) then difficulty = instanceDifficulty end
    local matched = validNumber(encounter) and markStatisticVictory(encounterStatistics[encounter], difficulty, map)
    if readableTable(units) then
        for _, unit in ipairs(units) do
            if readableTable(unit) and validNumber(unit.creatureID) then
                matched = markStatisticVictory(npcStatistics[unit.creatureID], difficulty, map) or matched
            end
        end
    end
    if matched then queueStatisticRetries() end
end

local function creatureID(guid)
    if not readable(guid) or type(guid) ~= "string" then return end
    local kind, npc = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    if kind == "Creature" or kind == "Vehicle" then return tonumber(npc) end
end

local function confirmCreatureStatistics(entries)
    if not entries then return end
    local _, _, difficulty, _, _, _, _, map = GetInstanceInfo()
    local changed, matched = markStatisticVictory(entries, difficulty, map)
    if changed then queueStatisticRetries() end
    return matched
end

function atlas.refreshAccountStatistics()
    scanGeneration = scanGeneration + 1
    syncStatistics()
    if atlas.refreshAccountSettings then atlas.refreshAccountSettings() end
    -- Like Rarity, re-read while login statistics reach the client.
    -- Only the current character is queryable; other GUIDs retain their snapshot.
    for _, delay in ipairs(statisticRetryDelays) do queueStatisticScan(delay) end
end

function atlas.clearAttemptStatistics()
    if atlas.cancelRarityImport then atlas.cancelRarityImport() end
    activeRewardEncounters = {}
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    local account = MountAtlasAccountDB
    account.statisticsGeneration = (validNumber(account.statisticsGeneration)
        and math.floor(account.statisticsGeneration) or 0) + 1
    for _, character in pairs(type(account.characters) == "table" and account.characters or {}) do
        if type(character) == "table" then
            character.kills, character.statistics, character.stageAttempts = {}, {}, {}
            character.anniversaryAttempts = nil
            character.pendingBossRewards = nil
            character.pendingWorldBossStatistics = nil
            character.dreamseedPlots, character.dreamseedRewards, character.dreamseedNamedRolls = nil, nil, nil
            character.collectionItems = nil
            character.factionRewardAttempts = nil
            character.islandExpeditionCompletions = nil
            character.bonusRolls = nil
            character.migrated = true
        end
    end
    account.rarityImport = nil
    account.acquisitionAttempts = nil
    if type(MountAtlasDB) == "table" then
        MountAtlasDB.kills = {}
        MountAtlasDB.statisticsGeneration = account.statisticsGeneration
    end
    -- Drop pending imports/messages and delayed statistic refreshes. Eligibility
    -- locks and loot GUIDs remain intact so one loot window cannot count twice.
    scanGeneration = scanGeneration + 1
    statisticSamples, statisticVictories = {}, {}
    -- Cancel only attempt credit. A pending pet death still belongs in the
    -- hunt journal unless a more specific event identifies a foreign killer.
    for _, evidence in pairs(worldCreatureEvidence) do
        if evidence.petPending then evidence.attemptCancelled = true end
    end
    bonusRollPrompts, activeBonusRoll = {}, nil
    local combatUntil = statisticCombatUntil
    statisticCombatUntil = nil
    if atlas.resetDreamseedInteraction then atlas.resetDreamseedInteraction() end
    if atlas.resetAttemptStageSession then atlas.resetAttemptStageSession() end
    if atlas.invalidateCatalogAttemptOrder then atlas.invalidateCatalogAttemptOrder() end
    -- Blizzard's lifetime history cannot be erased. Reload the current character
    -- silently; other character snapshots return when those characters log in.
    syncStatistics()
    refresh()
    statisticCombatUntil = combatUntil
    if atlas.refreshAccountSettings then atlas.refreshAccountSettings() end
    return true
end

local function savedCount(field, key, additionalField)
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local total, found = 0, false
    if type(characters) == "table" then
        for _, character in pairs(characters) do
            if type(character) == "table" then
                local counts = character[field]
                local count = type(counts) == "table" and counts[key]
                if validNumber(count) then total, found = total + math.floor(count), true end
                local additional = additionalField and character[additionalField]
                local extra = type(additional) == "table" and additional[key]
                if validNumber(extra) then total, found = total + math.floor(extra), true end
            end
        end
    end
    return found and total or nil
end

local function anniversaryAttemptKey(id, npc)
    return id .. ":" .. npc
end

function atlas.anniversaryAttempts(mount, npc)
    if not mount or not validNumber(mount.id) or not validNumber(npc) then return 0 end
    return savedCount("anniversaryAttempts", anniversaryAttemptKey(mount.id, npc)) or 0
end

function atlas.savedStatisticAttempts(id)
    local historical = savedCount("statistics", id, "bonusRolls")
    if atlas.tracksBossLoot(id) then
        return (historical or 0) + (savedCount("stageAttempts", "bossloot:" .. id) or 0)
    end
    return historical
end

function atlas.rawKills(mount, savedOnly)
    local record
    if not savedOnly then record = characterCounts() end
    if atlas.usesKillAPI(mount) then
        if record and not atlas.tracksBossLoot(mount.id) then
            local count, samples = readStatistics(atlas.killStatistics[mount.id], statisticSamples[mount.id])
            saveStatistic(record, mount.id, count, samples)
        end
        return atlas.savedStatisticAttempts(mount.id)
    end
    local total = savedCount("kills", mount.countKey or tostring(mount.id)) or 0
    -- At login the player's GUID can be unavailable until entering the world.
    local guid = UnitGUID and UnitGUID("player")
    local suppressed = readable(guid) and suppressedCharacters[guid]
    if savedOnly and activeCharacterGUID() then
        local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
        local current = type(characters) == "table" and characters[guid]
        if type(current) == "table" and current.migrated then return total end
        local generation = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.statisticsGeneration
        local localGeneration = type(MountAtlasDB) == "table" and MountAtlasDB.statisticsGeneration
        generation = validNumber(generation) and math.floor(generation) or 0
        localGeneration = validNumber(localGeneration) and math.floor(localGeneration) or 0
        local countKey = mount.countKey or tostring(mount.id)
        local legacyCounts = type(MountAtlasDB) == "table" and MountAtlasDB.kills
        local legacyCount = type(legacyCounts) == "table" and legacyCounts[countKey]
        if generation == localGeneration and validNumber(legacyCount) then
            local kills = type(current) == "table" and current.kills
            local previous = type(kills) == "table" and kills[countKey]
            return total + math.floor(legacyCount) - (validNumber(previous) and math.floor(previous) or 0)
        end
        return total
    end
    return total + (not record and not suppressed and localKills(mount) or 0)
end

function atlas.kills(mount, savedStatisticsOnly)
    local definitions = atlas.attemptStages and atlas.attemptStages[mount.id]
    local reward = definitions and definitions.reward
    if reward and reward.method == "BOSS_CHEST" then
        local count = atlas.rawStageAttempts(reward.key)
        return atlas.withImportedAttempts and atlas.withImportedAttempts(mount, count) or count
    end
    if reward and reward.unverifiedEligibility then
        if reward.rarityEncounterEstimate and atlas.withImportedAttempts then return atlas.withImportedAttempts(mount) end
        return
    end
    local count
    if savedStatisticsOnly and atlas.usesKillAPI(mount) then
        count = atlas.savedStatisticAttempts(mount.id)
    else
        count = atlas.rawKills(mount)
    end
    if atlas.withImportedAttempts then return atlas.withImportedAttempts(mount, count) end
    return count
end

-- Independent eligible attempts: the historical probability is not the chance
-- of the next drop. Container/ingredient rates must not use NPC kill counts.
function atlas.dropProbability(mount, savedAttempts, forCatalog)
    if atlas.raidLootRewards and atlas.raidLootRewards[mount.id] then return nil end
    if atlas.rewardChanceEligible and not atlas.rewardChanceEligible(mount) then return nil end
    local progress = atlas.rewardAttemptProgress and atlas.rewardAttemptProgress(mount, nil, forCatalog)
    if progress then return progress.perAttempt, progress.cumulative, progress.attempts end
    local definitions = atlas.attemptStages and atlas.attemptStages[mount.id]
    local reward = definitions and definitions.reward
    -- An overall reward rate is already expressed per tracked attempt, even
    -- when the reward is delivered through a container.
    local overall = reward and reward.overall
    local item = atlas.lootItems[mount.id]
    local rate = mount.odds or (item and item.rate)
    if overall then rate = reward.rate end
    if not validNumber(rate) or rate < 1 then return nil end
    local perAttempt = 1 / rate
    if reward and reward.unverifiedEligibility then return perAttempt end
    local tracked = not mount.journalOnly or atlas.usesKillAPI(mount)
    local attempts = tracked and (savedAttempts or atlas.kills(mount, forCatalog))
    if not validNumber(attempts) or (not overall and item and item.basis ~= "drop") then return perAttempt end
    attempts = math.floor(attempts)
    local cumulative = attempts == 0 and 0 or (1 - (1 - perAttempt) ^ attempts)
    return perAttempt, math.max(0, math.min(1, cumulative)), attempts
end

local function incrementLocal(mount, credited, lootNPC, fromLoot)
    local record = characterCounts()
    local key = mount.countKey or tostring(mount.id)
    local count = record and record.kills[key]
    count = validNumber(count) and math.floor(count) or localKills(mount)
    MountAtlasDB.kills[key] = count + 1
    if record then
        record.kills[key] = count + 1
        credited[mount.id] = true
        if atlas.recordImportedAttempt then atlas.recordImportedAttempt(mount, UnitGUID("player"), lootNPC) end
    end
    if record and atlas.notifyMountAttempt then atlas.notifyMountAttempt(mount, fromLoot == true) end
end

local function resetAt(frequency)
    local method = frequency == "weekly" and "GetSecondsUntilWeeklyReset"
        or frequency == "daily" and "GetSecondsUntilDailyReset"
    local getter = method and C_DateAndTime and C_DateAndTime[method]
    local seconds = getter and getter()
    if validNumber(seconds) then return GetServerTime() + seconds end
end

local function encounterKey(mount, difficulty)
    return "encounter:" .. mount.countKey .. ":" .. difficulty
end

function atlas.isKilled(mount)
    return atlas.bossLockout(mount) == "boss"
end

function atlas.status(mount)
    if mount.journalOnly then
        local owned = select(11, C_MountJournal.GetMountInfoByID(mount.id))
        return atlas.L(readable(owned) and owned and "UI_COLLECTED" or "TRACKING_PLANNED")
    end
    if mount.npcs then return atlas.L("UI_ATTEMPT_COUNT", atlas.kills(mount) or "—") end
    if atlas.isKilled(mount) then return atlas.L("UI_BOSS_DEFEATED") end
    local visits = MountAtlasDB.visits[mount.countKey]
    if visits and active(visits.visit) then return atlas.L("TRACKING_VISIT_RECORDED") end
    return atlas.L(lockoutsReady and "UI_AVAILABLE" or "TRACKING_WAITING_FOR_RAID_DATA")
end

local function markVisit(mount)
    local expires = resetAt(atlas.lootFrequency(mount))
    if not expires then return end
    local visit = MountAtlasDB.visits[mount.countKey] or {}
    visit.visit = expires
    MountAtlasDB.visits[mount.countKey] = visit
end

local function countEncounter(encounter, difficulty)
    if not validNumber(encounter) or not validNumber(difficulty) then return end
    local targets = encounterTargets[encounter]
    if not targets then return end
    targets = targets[difficulty]
    if not targets then return end
    local changed, retryStatistics, credited = false, false, {}
    for _, mount in ipairs(targets) do
        if atlas.usesKillAPI(mount) then
            retryStatistics = true
        else
            local key = encounterKey(mount, difficulty)
            local now = GetTime()
            -- BOSS_KILL and ENCOUNTER_END describe the same kill. Persist known
            -- reset limits so a reload or another locked run cannot add an attempt.
            -- The post-kill raid API already includes this kill.
            if not active(MountAtlasDB.lastAttempts[key]) and not (recent[key] and now - recent[key] < 30) then
                recent[key] = now
                incrementLocal(mount, credited)
                MountAtlasDB.lastAttempts[key] = resetAt(atlas.lootFrequency(mount))
                markVisit(mount)
                changed = true
            end
        end
    end
    if retryStatistics then
        RequestRaidInfo()
        queueStatisticRetries()
    end
    if next(credited) and atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(credited) end
    if changed or retryStatistics then atlas.queueAttemptRefresh(true) end
end

local function lootQuestComplete(quest)
    return modeBoolean(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, quest)
end

local function inOpenWorld()
    if IsInInstance then return modeBoolean(IsInInstance) == false end
    local _, kind = GetInstanceInfo()
    return readable(kind) and kind == "none"
end

local function sampleHuntCouncil(event, quest)
    if not atlas.huntCouncilQuest or not atlas.sampleHuntCouncil then return end
    if event == "PLAYER_ENTERING_WORLD" or inOpenWorld() then
        atlas.sampleHuntCouncil(event, lootQuestComplete(atlas.huntCouncilQuest), quest)
    end
end

local function anniversaryLootMap()
    if not C_Map or not C_Map.GetBestMapForUnit then return end
    local map = C_Map.GetBestMapForUnit("player")
    for _ = 1, 5 do
        if not validNumber(map) or map <= 0 then return end
        if map == 71 then return map end
        local info = C_Map.GetMapInfo and C_Map.GetMapInfo(map)
        local parent = readableTable(info) and info.parentMapID
        if not validNumber(parent) or parent == map then return end
        map = parent
    end
end

local function anniversaryEligibleRewards(boss)
    local rewards = {}
    local getter = C_MountJournal and C_MountJournal.GetMountInfoByID
    if not getter then return rewards end
    local faction = atlas.characterFaction()
    for id, reward in pairs(boss.rewards) do
        if not reward.faction or reward.faction == faction then
            local ok, _, spell, _, _, _, _, _, _, _, _, owned = pcall(getter, id)
            if ok and readable(spell) and spell == reward.spell and readable(owned) and owned == false then
                rewards[id] = true
            end
        end
    end
    return rewards
end

local function saveAnniversaryLoot(boss, rewards, now, expires)
    local character = characterCounts()
    if not character then return end
    local locks = character.anniversaryLootLocks
    if type(locks) ~= "table" then locks = {}; character.anniversaryLootLocks = locks end
    if active(locks[boss.quest], now) then return end
    locks[boss.quest] = expires
    if not next(rewards) then return end
    local attempts = character.anniversaryAttempts
    if type(attempts) ~= "table" then attempts = {}; character.anniversaryAttempts = attempts end
    for id in pairs(rewards) do
        local key = anniversaryAttemptKey(id, boss.npc)
        attempts[key] = (validNumber(attempts[key]) and math.floor(attempts[key]) or 0) + 1
    end
    for id in pairs(rewards) do
        atlas.notifyAnniversaryAttempt(id, boss)
    end
    if atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(rewards, nil, boss.npc) end
    return true
end

local function sampleAnniversaryLoot(credit, npc)
    if not next(anniversaryLootByQuest) then return end
    local guid = activeCharacterGUID()
    if not enteredWorld or not guid or not atlas.anniversaryActive or atlas.anniversaryActive() ~= true
        or not inOpenWorld() or not anniversaryLootMap() then
        anniversarySamples, anniversaryGUID = {}, nil
        return
    end
    if anniversaryGUID ~= guid then anniversarySamples, anniversaryGUID = {}, guid end
    local expires, now = resetAt("daily"), GetServerTime()
    if not active(expires, now) then return end
    local changed
    for quest, boss in pairs(anniversaryLootByQuest) do
        if not npc or boss.npc == npc then
            local complete, before = lootQuestComplete(quest), anniversarySamples[quest]
            if not before or not active(before.expires, now) then before = nil end
            if complete == false and (not before or not before.completed) then
                -- Read collection eligibility before the reward. Learning the
                -- mount from this very kill must still count the successful roll.
                anniversarySamples[quest] = { expires = expires, rewards = anniversaryEligibleRewards(boss) }
            elseif complete == true and (credit or not before) then
                anniversarySamples[quest] = { expires = expires, completed = true }
                if before and not before.completed and saveAnniversaryLoot(boss, before.rewards, now, expires) then changed = true end
            end
        end
    end
    if changed then atlas.queueAttemptRefresh(true) end
end

function atlas.refreshAnniversaryAttemptBaseline()
    sampleAnniversaryLoot(false)
end

local function cycleLootFlag(mount, npc)
    local rotation = atlas.rotationLoot and atlas.rotationLoot[mount.id]
    if rotation and rotation.npc == npc then return rotation.quest end
    local front = atlas.warfrontLoot and atlas.warfrontLoot[mount.id]
    if front then return front[atlas.characterFaction()] end
end

local function creatureOpportunityAvailable(mount, npc, guid, fromKill)
    local frequency = atlas.lootFrequencies[mount.id]
    if frequency == "warfront" or frequency == "rotation" then
        local flag = cycleLootFlag(mount, npc)
        if not flag or atlas.sourceAvailableToCharacter(npc) ~= true then return false end
        local evidence = worldCreatureEvidence[guid]
        if evidence and evidence.expires > GetTime() and evidence.cycleFlag == flag then
            return not evidence.cycleLocked
        end
        return not fromKill or lootQuestComplete(flag) == false
    end
    local quests = atlas.npcLootQuests and atlas.npcLootQuests[mount.id]
    local quest = quests and quests[npc]
    if not quest or not (npcLootQuestIndex[npc] and npcLootQuestIndex[npc][quest]) then return true end
    local evidence = worldCreatureEvidence[guid]
    local before = evidence and evidence.expires > GetTime() and evidence.quests and evidence.quests[quest]
    if before and active(before.reset) then return not before.complete end
    -- At death, a completed flag without a pre-kill sample can belong to this
    -- kill or to an earlier lockout. Let exact personal loot resolve that case.
    return not fromKill or lootQuestComplete(quest) == false
end

local function unitGUID(unit)
    local guid = UnitGUID and UnitGUID(unit)
    if not readable(guid) then return nil, true end
    if type(guid) == "string" and guid ~= "" then return guid end
end

local function liveCreatureUnit(guid)
    local unit = UnitTokenFromGUID and UnitTokenFromGUID(guid)
    if readable(unit) and type(unit) == "string" and unitGUID(unit) == guid then return unit end
    if unitGUID("target") == guid then return "target" end
    if unitGUID("pettarget") == guid then return "pettarget" end
    if unitGUID("mouseover") == guid then return "mouseover" end
end

local function creatureEvidence(guid)
    local time = GetTime()
    if time >= nextWorldCreaturePrune then
        for key, evidence in pairs(worldCreatureEvidence) do
            if evidence.expires <= time then worldCreatureEvidence[key] = nil end
        end
        nextWorldCreaturePrune = time + 60
    end
    local evidence = worldCreatureEvidence[guid]
    if not evidence or evidence.expires <= time then
        evidence = {}
        worldCreatureEvidence[guid] = evidence
    end
    evidence.expires = time + 300
    return evidence
end

local function confirmBossPlan(hunt, guid, at)
    if hunt and atlas.recordPlanBossVictory and atlas.worldBossLocks and atlas.worldBossLocks[hunt.mountID] then
        atlas.recordPlanBossVictory(hunt.mountID, guid, at)
    end
end

local function personalHuntKill(hunt, guid, evidence)
    confirmBossPlan(hunt, guid, evidence.diedAt)
    atlas.recordHuntTarget(hunt, guid, nil, evidence.diedAt)
end

local function confirmHuntLoot(hunt, guid, evidence)
    if evidence.foreignKill or evidence.minor or evidence.pendingHuntLoot then return end
    evidence.diedAt = evidence.diedAt or GetServerTime()
    if evidence.partyKill then
        personalHuntKill(hunt, guid, evidence)
        return
    end
    -- As with pet kills, allow a late PARTY_KILL to identify a foreign
    -- attacker before committing the weaker corpse + loot evidence.
    local function finish()
        if not evidence.pendingHuntLoot then return end
        evidence.pendingHuntLoot = nil
        if not evidence.foreignKill and not evidence.minor then
            personalHuntKill(hunt, guid, evidence)
        end
    end
    evidence.pendingHuntLoot = finish
    C_Timer.After(.5, finish)
end

-- World boss victory events carry no spawn GUID. Wait briefly for a unique
-- death in either order, never relying on a previously selected corpse.
local function finishBossHunt(pending)
    local id = pending.hunt.id
    if bossHunts[id] ~= pending then return end
    bossHunts[id] = nil
    local evidence = worldCreatureEvidence[pending.spawn]
    if pending.victory and not pending.ambiguous and evidence and not evidence.foreignKill then
        atlas.recordHuntTarget(pending.hunt, pending.spawn, nil, evidence.diedAt)
    end
end

local function matchBossHunt(hunt, guid, encounterWon)
    if not hunt or not atlas.worldBossLocks or not atlas.worldBossLocks[hunt.mountID] then return end
    local pending = bossHunts[hunt.id]
    if not pending then
        pending = { hunt = hunt, at = GetServerTime() }
        bossHunts[hunt.id] = pending
        C_Timer.After(2, function() finishBossHunt(pending) end)
    end
    if not guid then
        -- BOSS_KILL helps match a journal spawn but by itself does not
        -- establish personal participation for the weekly planner.
        if encounterWon then
            confirmBossPlan(hunt, not pending.ambiguous and pending.spawn or nil, pending.at)
        end
        pending.victory = true
    elseif pending.spawn and pending.spawn ~= guid then pending.ambiguous = true
    else pending.spawn = guid end
end

local function confirmHuntDeath(hunt, guid, evidence)
    evidence.diedAt = evidence.diedAt or GetServerTime()
    matchBossHunt(hunt, guid)
    if evidence.huntLootAt and GetTime() - evidence.huntLootAt <= 2 then
        confirmHuntLoot(hunt, guid, evidence)
    end
    evidence.huntLootAt = nil
end

local function recordHuntLoot(npc, guid)
    local hunt = atlas.huntKillTarget and atlas.huntKillTarget(npc)
    if not hunt or not inOpenWorld() then return end
    -- A personal source alone can also be a pickpocket. Require this exact
    -- corpse or its recent death when the unit token has already gone away.
    local evidence = creatureEvidence(guid)
    if evidence.foreignKill or evidence.minor then return end
    local unit = liveCreatureUnit(guid)
    local dead = modeBoolean(unit and UnitIsDead, unit)
    if dead == false then
        evidence.huntLootAt = nil
        return
    end
    if not dead and not evidence.diedAt then
        -- Loot and death events can arrive in either order for the same GUID.
        evidence.huntLootAt = GetTime()
        return
    end
    confirmHuntLoot(hunt, guid, evidence)
end

local function recordLoot(fallbackGUID, fromKill)
    if not fromKill and atlas.shouldCountCreatureLoot and not atlas.shouldCountCreatureLoot() then return end
    if not readable(fallbackGUID) then return end
    local slots
    if not fallbackGUID then
        slots = GetNumLootItems()
        if not validNumber(slots) or slots == 0 then return end
    end
    local now = GetServerTime()
    if not lastLootPrune or now - lastLootPrune >= 60 then
        for guid, expires in pairs(MountAtlasDB.lastLoot) do
            if not active(expires, now) then MountAtlasDB.lastLoot[guid] = nil end
        end
        lastLootPrune = now
    end
    local changed, retryStatistics, credited = false, false, {}
    local function recordCorpse(guid)
        -- Vehicles can award the same creature loot (for example Felsiege).
        local npc = creatureID(guid)
        if npc and anniversaryLootByNPC[npc] then sampleAnniversaryLoot(true, npc); return end
        if not npc then return end
        if not fromKill then recordHuntLoot(npc, guid) end
        if active(MountAtlasDB.lastLoot[guid], now) then return end
        local statisticKey = "stat:" .. guid
        local alreadyConfirmed = active(MountAtlasDB.lastLoot[statisticKey], now)
        local confirmed = alreadyConfirmed or confirmCreatureStatistics(npcStatistics[npc])
        local targets = atlas.lootByNPC[npc]
        if fromKill then
            if confirmed then MountAtlasDB.lastLoot[statisticKey] = now + 86400 end
        elseif confirmed or targets then
            MountAtlasDB.lastLoot[guid] = now + 86400
        end
        if targets then
            local limits = {}
            for _, mount in ipairs(targets) do
                local killKey = "kill:" .. mount.id .. ":" .. guid
                local frequency = atlas.lootFrequencies[mount.id]
                local expires = resetAt(frequency)
                local rotation = atlas.rotationLoot and atlas.rotationLoot[mount.id]
                if rotation and atlas.rotationLootReset then expires = atlas.rotationLootReset(rotation, now) end
                local group = atlas.sharedLootLockouts and atlas.sharedLootLockouts[mount.id]
                local key = atlas.lootOpportunityKey and atlas.lootOpportunityKey(mount, npc, frequency or "unknown")
                    or "npc:" .. (group or npc) .. ":" .. (frequency or "unknown")
                local previous = atlas.lootOpportunityExpires and atlas.lootOpportunityExpires(mount, npc, frequency or "unknown")
                    or MountAtlasDB.lastAttempts[key]
                if atlas.usesKillAPI(mount) then
                    retryStatistics = retryStatistics or not alreadyConfirmed
                elseif not active(MountAtlasDB.lastLoot[killKey], now)
                    and creatureOpportunityAvailable(mount, npc, guid, fromKill)
                    and (not atlas.isMountAttemptEligible or atlas.isMountAttemptEligible(mount, npc))
                    and (not expires or not active(previous, now)) then
                    incrementLocal(mount, credited, npc, not fromKill)
                    local flag = cycleLootFlag(mount, npc)
                    if flag then
                        -- A second spawn seen on another shard can still hold
                        -- an old pre-kill sample for the same personal flag.
                        for _, sample in pairs(worldCreatureEvidence) do
                            if sample.cycleFlag == flag then sample.cycleLocked = true end
                        end
                    end
                    if fromKill then MountAtlasDB.lastLoot[killKey] = now + 86400 end
                    if expires then limits[key] = expires end
                    changed = true
                end
            end
            -- Commit after all mounts sharing this corpse have been counted.
            for key, expires in pairs(limits) do MountAtlasDB.lastAttempts[key] = expires end
        end
    end
    if fallbackGUID then recordCorpse(fallbackGUID)
    elseif GetLootSourceInfo then
        for slot = 1, slots do
            local sources = { GetLootSourceInfo(slot) }
            for i = 1, #sources, 2 do recordCorpse(sources[i]) end
        end
    end
    if retryStatistics then queueStatisticRetries() end
    if next(credited) and atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(credited) end
    if changed then atlas.queueAttemptRefresh(true) end
end

function atlas.recordCreatureLoot(guid)
    recordLoot(guid)
end

local function tracksCreatureKill(npc)
    return npc and not anniversaryLootByNPC[npc] and (atlas.lootByNPC[npc] or npcStatistics[npc]
        or (atlas.hasCreatureKillStage and atlas.hasCreatureKillStage(npc)))
end

local function readCreatureEvidence(unit, evidence)
    evidence.tapDenied = modeBoolean(UnitIsTapDenied, unit)
    local classification = UnitClassification and UnitClassification(unit)
    if readable(classification) and type(classification) == "string" then evidence.minor = classification == "minus" end
end

local function observeCreature(unit)
    if not readable(unit) or type(unit) ~= "string" then return end
    local guid = unitGUID(unit)
    local npc = creatureID(guid)
    if not tracksCreatureKill(npc) and not (unit == "pettarget" and atlas.huntKillTarget and atlas.huntKillTarget(npc)) then return end
    local evidence = creatureEvidence(guid)
    readCreatureEvidence(unit, evidence)
    local quests = npcLootQuestIndex[npc]
    -- Sample before death because a personal flag can flip before PARTY_KILL.
    for _, mount in ipairs(atlas.lootByNPC[npc] or {}) do
        local flag = cycleLootFlag(mount, npc)
        if flag and modeBoolean(UnitIsDead, unit) == false then
            local locked = lootQuestComplete(flag)
            if locked ~= nil then evidence.cycleFlag, evidence.cycleLocked = flag, locked end
        end
    end
    if quests and modeBoolean(UnitIsDead, unit) == false then
        local samples = evidence.quests or {}
        evidence.quests = samples
        for quest, frequency in pairs(quests) do
            if not samples[quest] or not active(samples[quest].reset) then
                local complete, expires = lootQuestComplete(quest), resetAt(frequency)
                if complete ~= nil and expires then samples[quest] = { complete = complete, reset = expires } end
            end
        end
    end
    return guid, evidence
end

local function isOurKiller(guid, checkGroupPets)
    if not readable(guid) or type(guid) ~= "string" or guid == "" then return end
    -- A restricted roster cannot prove that the attacker was a stranger.
    -- Only a positive match can grant kill credit without personal loot.
    local unknown, playerAttacker = nil, guid:match("^Player%-")
    local function matches(unit, pet)
        local candidate, hidden = unitGUID(unit)
        if not candidate and ((not pet and playerAttacker) or (pet and hidden and not playerAttacker)) then
            unknown = true
        end
        return candidate == guid
    end
    if matches("player") or matches("pet", true) then return true, nil, true end
    local raid = modeBoolean(IsInRaid)
    if not raid then
        local grouped = modeBoolean(IsInGroup)
        if IsInRaid and raid == nil then unknown = true end
        if not grouped then
            if not unknown then return grouped end
            return
        end
    end
    local count = GetNumGroupMembers and GetNumGroupMembers()
    if not validNumber(count) then return end
    local prefix = raid and "raid" or "party"
    for index = 1, math.min(raid and 40 or 4, raid and count or count - 1) do
        if matches(prefix .. index) then return true end
        -- Group pets can identify a hunt participant, independently of the
        -- existing personal-loot rules for attempts.
        if checkGroupPets and matches(prefix .. "pet" .. index, true) then return false, true end
    end
    if not unknown then return false end
end

local function recordWorldCreature(guid, npc, evidence)
    if evidence.recorded or evidence.rejected or evidence.attemptCancelled then return end
    evidence.recorded = true
    if atlas.sourceAvailableToCharacter(npc) ~= true then return end
    recordLoot(guid, true)
    if atlas.recordStageCreatureKill then
        atlas.recordStageCreatureKill(guid, npc, function(mount)
            return creatureOpportunityAvailable(mount, npc, guid, true)
        end)
    end
end

local function onPartyKill(attacker, guid)
    local npc = creatureID(guid)
    if not npc then return end
    if anniversaryLootByNPC[npc] then sampleAnniversaryLoot(true, npc); return end
    if not inOpenWorld() then
        confirmCreatureStatistics(npcStatistics[npc])
        return
    end
    local tracked = tracksCreatureKill(npc)
    local hunt = atlas.huntKillTarget and atlas.huntKillTarget(npc)
    if not tracked and not hunt then return end
    local ours, groupPet, personal = isOurKiller(attacker, hunt)
    local evidence = creatureEvidence(guid)
    if hunt then
        -- An unreadable attacker cannot establish participation, but later
        -- personal loot from this corpse can still confirm it.
        evidence.partyKill = true
        evidence.diedAt = evidence.diedAt or GetServerTime()
        if ours or groupPet then
            if personal and atlas.worldBossLocks and atlas.worldBossLocks[hunt.mountID] then
                local unit = liveCreatureUnit(guid)
                if not evidence.tapDenied and not evidence.minor
                    and not (unit and modeBoolean(UnitIsTapDenied, unit)) then
                    confirmBossPlan(hunt, guid, evidence.diedAt)
                end
            end
            atlas.recordHuntTarget(hunt, guid, nil, evidence.diedAt)
        elseif ours == false then
            evidence.foreignKill = true
        end
        if evidence.pendingHuntLoot then evidence.pendingHuntLoot() end
        confirmHuntDeath(hunt, guid, evidence)
    end
    -- For hunt-only targets this conclusive event supersedes any pending
    -- pet inference. Do not enter the attempt or loot paths for them.
    if not tracked then evidence.rejected = true; return end
    local unit = liveCreatureUnit(guid)
    if unit then readCreatureEvidence(unit, evidence) end
    if not ours or evidence.tapDenied == true or evidence.minor then
        evidence.rejected = true
        return
    end
    if evidence.tapDenied ~= false then
        -- A native lifetime statistic can still prove a victory while the
        -- corpse is out of view. Local counters need known loot eligibility.
        if not unit and npcStatistics[npc] then
            local time, key = GetServerTime(), "stat:" .. guid
            if not active(MountAtlasDB.lastLoot[guid], time) and not active(MountAtlasDB.lastLoot[key], time)
                and confirmCreatureStatistics(npcStatistics[npc]) then
                MountAtlasDB.lastLoot[key] = time + 86400
            end
        end
        return
    end
    recordWorldCreature(guid, npc, evidence)
end

local function observePetTarget()
    local guid, evidence = observeCreature("pettarget")
    if not guid or evidence.tapDenied ~= false then return end
    local threat = UnitThreatSituation and UnitThreatSituation("pet", "pettarget")
    if validNumber(threat) then evidence.petEngaged = GetTime() end
end

local function onCreatureDeath(guid)
    local npc = creatureID(guid)
    local tracked = tracksCreatureKill(npc)
    local hunt = atlas.huntKillTarget and atlas.huntKillTarget(npc)
    if not tracked and not hunt then return end
    local evidence = creatureEvidence(guid)
    if hunt then confirmHuntDeath(hunt, guid, evidence) end
    local worldBoss = hunt and atlas.worldBossLocks and atlas.worldBossLocks[hunt.mountID]
    local petTarget = unitGUID("pettarget") == guid
    local entitled = false
    if (worldBoss or petTarget) and CanLootUnit then
        local ok, hasLoot, canLoot = pcall(CanLootUnit, guid)
        entitled = ok and readable(hasLoot) and hasLoot == true and readable(canLoot) and canLoot == true
        -- Loot entitlement for this exact dead boss remains useful after
        -- the unit token disappears. It must not grant an extra attempt.
        if worldBoss and entitled then personalHuntKill(hunt, guid, evidence) end
    end
    if evidence.recorded or evidence.rejected or evidence.petPending then return end
    if petTarget then observePetTarget() end
    local unit = liveCreatureUnit(guid)
    if unit then readCreatureEvidence(unit, evidence) end
    if evidence.tapDenied ~= false or evidence.minor then return end
    local engaged = evidence.petEngaged and GetTime() - evidence.petEngaged <= 5
    if not engaged and not (petTarget and entitled) then return end
    -- UNIT_DIED reports nearby deaths. Leave the more specific PARTY_KILL a
    -- chance to identify the attacker before crediting the pet's target.
    local function finishPetKill()
        if evidence.petPending ~= finishPetKill then return end
        evidence.petPending = true
        if worldCreatureEvidence[guid] == evidence and inOpenWorld() then
            if hunt and not evidence.rejected then personalHuntKill(hunt, guid, evidence) end
            if tracked then recordWorldCreature(guid, npc, evidence) end
        end
    end
    evidence.petPending = finishPetKill
    C_Timer.After(.5, finishPetKill)
end

local function rememberBonusRollPrompt(spell, promptType, _, duration, currency, cost)
    if not atlas.bonusRollSources then return end
    local bonusType = Enum and Enum.ConfirmationPromptUIType and Enum.ConfirmationPromptUIType.BonusRoll or 1
    if not validNumber(spell) or not validNumber(promptType) or promptType ~= bonusType
        or not validNumber(duration) or duration == 0
        or not validNumber(currency) or not validNumber(cost) or cost ~= 1 then return end
    local source = atlas.bonusRollSources[spell]
    if currency == 0 then currency = BONUS_ROLL_REQUIRED_CURRENCY end
    if not source or not validNumber(currency) or source.currency ~= currency or not atlas.killStatistics[source.mount] then return end
    local time = GetTime()
    local previous = bonusRollPrompts[spell]
    if not previous or (previous ~= activeBonusRoll and previous.expires <= time) then
        bonusRollPrompts[spell] = { source = source, expires = time + duration }
    end
end

local function restoreBonusRollPrompts(initialLogin, reloadingUI)
    if initialLogin == true or reloadingUI == true then
        bonusRollPrompts, activeBonusRoll = {}, nil
    else
        local time = GetTime()
        for spell, prompt in pairs(bonusRollPrompts) do
            if prompt ~= activeBonusRoll and (not prompt.started or prompt.expires <= time) then
                bonusRollPrompts[spell] = nil
            end
        end
    end
    -- Blizzard rebuilds the native roll window from this same pending list.
    local prompts = GetSpellConfirmationPromptsInfo and GetSpellConfirmationPromptsInfo()
    if not readableTable(prompts) then return end
    for _, prompt in ipairs(prompts) do
        if readableTable(prompt) then
            rememberBonusRollPrompt(prompt.spellID, prompt.confirmType, nil, prompt.duration, prompt.currencyID, prompt.currencyCost)
        end
    end
end

local function startBonusRoll()
    -- STARTED has no spell payload. Blizzard keeps the selected spell and its
    -- cost currency on the single bonus roll frame throughout the roll.
    local frame = BonusRollFrame
    local spell = frame and frame:IsShown() and frame.spellID
    local currency = frame and frame.CurrentCountFrame and frame.CurrentCountFrame.currencyID
    local prompt = validNumber(spell) and bonusRollPrompts[spell]
    if prompt and activeBonusRoll == prompt then return end
    activeBonusRoll = nil
    if not prompt or prompt.started or prompt.expires <= GetTime()
        or not validNumber(currency) or prompt.source.currency ~= currency then return end
    prompt.started, prompt.spell = true, spell
    activeBonusRoll = prompt
end

function atlas.pendingBonusRoll(id)
    if activeBonusRoll and activeBonusRoll.source.mount == id then return activeBonusRoll end
end

local function finishBonusRoll(rewardType, _, _, _, _, _, _, secondary)
    if not activeBonusRoll or not readable(secondary) or secondary ~= false or not readable(rewardType)
        or (rewardType ~= "item" and rewardType ~= "money" and rewardType ~= "currency") then return end
    local roll, id = activeBonusRoll, activeBonusRoll.source.mount
    activeBonusRoll = nil
    local record = characterCounts()
    if not record then return end
    if type(record.bonusRolls) ~= "table" then record.bonusRolls = {} end
    local previous = record.bonusRolls[id]
    record.bonusRolls[id] = (validNumber(previous) and math.floor(previous) or 0) + 1
    if atlas.recordImportedStatistic then atlas.recordImportedStatistic(id, UnitGUID("player"), 1) end
    if atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(id) end
    if atlas.notifyKillStatistic then atlas.notifyKillStatistic(id, false, roll, rewardType) end
    atlas.queueAttemptRefresh(true)
end

local function indexCompletion(event, id, mountID, spell, faction)
    local index = completionMounts[event]
    local sources = index[id] or {}
    sources[mountID] = { spell = spell, faction = faction }
    index[id] = sources
end

local function indexCompletions()
    for mountID, source in pairs(atlas.achievementSources or {}) do
        for _, achievement in ipairs(source.candidates) do
            indexCompletion("ACHIEVEMENT_EARNED", achievement.id, mountID, source.spell, achievement.faction)
        end
    end
    for mountID, reward in pairs(atlas.questMountRewards or {}) do
        for _, quest in ipairs(reward.quests) do
            -- A turn-in does not identify a chosen reward or an optional action during the quest.
            if quest.mode ~= "choice" and quest.mode ~= "during" then
                indexCompletion("QUEST_TURNED_IN", quest.id, mountID, reward.spell, quest.faction)
            end
        end
    end
    for mountID, chain in pairs(atlas.questAcquisitionChains or {}) do
        if not (atlas.questMountRewards or {})[mountID] and chain.guaranteedReward then
            indexCompletion("QUEST_TURNED_IN", chain.finalQuest, mountID, chain.spell)
        end
    end
end

local function recordCompletion(event, id)
    if not enteredWorld or not atlas.recordBrokerAttempt or not validNumber(id) then return end
    local sources = completionMounts[event][id]
    if not sources then return end
    local key, time = event .. ":" .. id, GetTime()
    if recent[key] and time - recent[key] < 5 then return end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if not readable(faction) then faction = nil end
    local journal, credited = C_MountJournal, {}
    for mountID, source in pairs(sources) do
        local mount = atlas.mountByID and atlas.mountByID(mountID)
        local spell, restricted, factionIndex
        if journal and journal.GetMountInfoByID then
            local _, nativeSpell, _, _, _, _, _, nativeRestricted, nativeFaction = journal.GetMountInfoByID(mountID)
            spell, restricted, factionIndex = nativeSpell, nativeRestricted, nativeFaction
        end
        if not validNumber(spell) then spell = mount and mount.spell end
        local mountFaction
        if readable(restricted) and restricted == true and validNumber(factionIndex) then
            mountFaction = factionIndex == 0 and "Horde" or factionIndex == 1 and "Alliance" or nil
        end
        if (not mount or not mount.unavailable) and (not validNumber(spell) or spell == source.spell)
            and (not source.faction or source.faction == faction) and (not mountFaction or mountFaction == faction) then
            credited[mountID] = true
        end
    end
    if next(credited) then
        recent[key] = time
        atlas.recordBrokerAttempt(credited, event)
    end
end

local function rewardRaidKey(map, mode)
    return atlas.raidLootLockKey and atlas.raidLootLockKey(map, mode) or ("difficulty:" .. mode)
end

local function rewardLootKey(id, map, mode, raid, guid)
    return "bossloot:" .. id .. ":" .. (raid and rewardRaidKey(map, mode) or (mode .. ":" .. guid))
end

local function rewardVictoryKey(id, map, mode, raid)
    return "bossvictory:" .. id .. ":" .. (raid and rewardRaidKey(map, mode) or (map .. ":" .. mode))
end

local function strictRaidSave(map, mode)
    -- Mythic raids bind the character to one specific instance.
    if mode ~= 16 or not GetNumSavedInstances or not GetSavedInstanceInfo then return end
    local count = GetNumSavedInstances()
    if not validNumber(count) then return end
    local save
    for index = 1, count do
        local _, id, reset, difficulty, locked, _, high, raid, _, _, _, _, _, instance = GetSavedInstanceInfo(index)
        if validNumber(instance) and instance == map and validNumber(difficulty) and difficulty == mode
            and readable(raid) and raid == true and readable(locked) and locked == true
            and validNumber(id) and id > 0 and validNumber(reset) and reset > 0 then
            local key = (validNumber(high) and high or 0) .. ":" .. id
            if save and save ~= key then return end
            save = key
        end
    end
    return save
end

local function pendingRewardKey(id, map, mode, save)
    if save then return id .. ":" .. map .. ":" .. mode .. ":" .. save end
    return id
end

local function activeRewardEncounter(id, map, mode, save)
    local encounter = activeRewardEncounters[id]
    if encounter and encounter.map == map and encounter.mode == mode
        and (not encounter.save or not save or encounter.save == save) then return encounter end
end

-- Only wait for an unfinished pair in this visit. A different raid save or
-- another difficulty (including a keystone chest) has its own reward.
function atlas.pendingBossReward(id)
    if not rewardVictoryMounts[id] then return end
    local character = characterCounts()
    local pending = character and character.pendingBossRewards
    local _, _, mode, _, _, _, _, map = GetInstanceInfo()
    if not validNumber(mode) or not validNumber(map) then return end
    local save = strictRaidSave(map, mode)
    local key = pendingRewardKey(id, map, mode, save)
    local pair = type(pending) == "table" and (pending[key] or pending[id])
    if type(pair) == "table" and pair.map == map and pair.mode == mode
        and not pair.complete and active(pair.expires, GetServerTime()) then return pair end
    return activeRewardEncounter(id, map, mode, save)
end

local function restorePendingBossRewards(character, reloadingUI)
    local pending = character and character.pendingBossRewards
    if type(pending) ~= "table" then return end
    local time = GetServerTime()
    for key, pair in pairs(pending) do
        if type(pair) ~= "table" or not active(pair.expires, time) or (type(key) ~= "string" and not reloadingUI) then
            pending[key] = nil
        end
    end
end

function atlas.savedDungeonExpiry(map, mode, time)
    if not GetNumSavedInstances or not GetSavedInstanceInfo then return end
    local count = GetNumSavedInstances()
    if not validNumber(count) then return end
    for index = 1, count do
        local _, _, seconds, difficulty, locked, extended, _, raid, _, _, _, _, _, instance = GetSavedInstanceInfo(index)
        if validNumber(instance) and instance == map and validNumber(difficulty) and difficulty == mode
            and validNumber(seconds) and seconds > 0 and readable(raid) and raid == false
            and ((readable(locked) and locked == true) or (readable(extended) and extended == true)) then
            return time + seconds
        end
    end
end

local function rewardLockExpiry(map, mode, raid, time, previous)
    if raid then return resetAt("weekly") or time + 604800 end
    if mode == 23 then
        -- Baseline Mythic uses a daily reset during Midnight Season 2.
        -- https://worldofwarcraft.blizzard.com/en-us/news/24294369/
        return atlas.savedDungeonExpiry(map, mode, time) or previous or resetAt("daily") or time + 86400
    end
    return previous or time + 604800
end

local function restoreRaidCorpseLocks(character)
    local seen = character and character.stageLootGUIDs
    if type(seen) ~= "table" then return end
    local additions, time = {}, GetServerTime()
    for key, expiry in pairs(seen) do
        if type(key) == "string" and active(expiry, time) then
            local id, mode, kind = key:match("^bossloot:(%d+):(%d+):(%a+)-")
            local route = legacyRaidCorpseRoutes[tonumber(id)]
            mode = tonumber(mode)
            if route and (kind == "Creature" or kind == "Vehicle") and route.modes[mode] then
                local canonical = rewardLootKey(tonumber(id), route.map, mode, true)
                additions[canonical] = math.max(additions[canonical] or 0, active(seen[canonical], time) and seen[canonical] or 0, expiry)
            end
        end
    end
    for key, expiry in pairs(additions) do seen[key] = expiry end
end

function atlas.tracksBossVictory(id, encounter, difficulty)
    if not encounter then return rewardVictoryMounts[id] == true end
    if not validNumber(encounter) or not validNumber(difficulty) then return false end
    local map = select(8, GetInstanceInfo())
    for _, route in ipairs(rewardVictories[encounter] or {}) do
        if route.id == id and validNumber(map) and map == route.map and route.modes[difficulty] then return true end
    end
    return false
end

local function notifyRewardLoot(id)
    if atlas.killStatistics[id] then
        if atlas.notifyKillStatistic then atlas.notifyKillStatistic(id, true) end
    elseif atlas.notifyBossLootStage then
        atlas.notifyBossLootStage(id)
    end
end

local function countRewardAttempt(id, character, credited, covered)
    if atlas.killStatistics[id] then
        local key = "bossloot:" .. id
        local count = character.stageAttempts[key]
        character.stageAttempts[key] = (validNumber(count) and math.floor(count) or 0) + 1
        if not covered and atlas.recordImportedStatistic then atlas.recordImportedStatistic(id, UnitGUID("player"), 1) end
        credited[id] = true
        return true
    end
    return atlas.recordBossLootStage and atlas.recordBossLootStage(id, character, credited, true, covered)
end

-- Persist the two signals across a UI reload. Only a matched pair changes the
-- local total. The imported share may have advanced while the chest was pending.
local function observeBossReward(character, route, mode, save, time, lootKey, credited)
    local id, map, raid = route.id, route.map, route.raidChest
    local seen = character.stageLootGUIDs
    local victoryKey = rewardVictoryKey(id, map, mode, raid)
    local lockKey = raid and rewardLootKey(id, map, mode, true) or (victoryKey .. ":loot")
    if type(character.pendingBossRewards) ~= "table" then character.pendingBossRewards = {} end
    local pending = character.pendingBossRewards
    local key = pendingRewardKey(id, map, mode, save)
    local pair = pending[key]
    if type(pair) ~= "table" or pair.map ~= map or pair.mode ~= mode or not active(pair.expires, time) then pair = nil end
    local unbound
    if save then
        local candidate = pending[id]
        if type(candidate) == "table" and candidate.map == map and candidate.mode == mode then
            pending[id] = nil
            if active(candidate.expires, time) then unbound = candidate end
        end
    end
    if active(seen[lockKey], time) then
        activeRewardEncounters[id] = nil
        if atlas.cancelBossRewardAcquisition then atlas.cancelBossRewardAcquisition(id) end
        return
    end
    if lootKey and active(seen[lootKey], time) then return end
    if pair and unbound and not pair.complete then
        pair.victory = pair.victory or unbound.victory
        pair.loot = pair.loot or unbound.loot
        pair.expires = math.min(pair.expires, unbound.expires)
        if validNumber(unbound.importOffset) then
            pair.importOffset = validNumber(pair.importOffset) and math.min(pair.importOffset, unbound.importOffset) or unbound.importOffset
        end
    else
        pair = pair or unbound
    end
    if not pair then
        -- An early personal receipt may already refer to the pull. Persist
        -- it only once the first loot or victory signal actually arrives.
        pair = activeRewardEncounter(id, map, mode, save) or { map = map, mode = mode }
        pair.save, pair.expires = nil, rewardLockExpiry(map, mode, raid, time)
        pair.importOffset = atlas.bossImportOffset and atlas.bossImportOffset(id) or 0
    end
    activeRewardEncounters[id] = nil
    pending[key] = pair
    if pair.complete then return end
    -- A missing loot key just binds the signals already observed in this visit.
    if lootKey then pair.loot = lootKey
    elseif lootKey == false then pair.victory = true end
    -- An active victory marker from an older save already contributed to raw.
    local alreadyCounted = active(seen[victoryKey], time)
    if not pair.loot or not (pair.victory or alreadyCounted) then return end
    local covered = validNumber(pair.importOffset) and atlas.bossImportOffset and atlas.bossImportOffset(id) > pair.importOffset
    if not alreadyCounted and not countRewardAttempt(id, character, credited, covered) then return end
    seen[pair.loot] = resetAt("weekly") or time + 604800
    if raid or mode == 23 then seen[lockKey] = pair.expires end
    seen[victoryKey] = nil
    pair.complete = true
    if atlas.settleBossRewardAcquisition then atlas.settleBossRewardAcquisition(id, pair, unbound) end
    notifyRewardLoot(id)
end

local function bindPendingBossRewards()
    local _, kind, mode, _, _, _, _, map = GetInstanceInfo()
    if not readable(kind) or kind ~= "raid" or not validNumber(map) or not validNumber(mode) then return end
    local save = strictRaidSave(map, mode)
    if not save then return end
    local character = characterCounts()
    local pending = character and character.pendingBossRewards
    if type(pending) ~= "table" then return end
    local time, ids, credited = GetServerTime(), {}, {}
    for id, pair in pairs(pending) do
        if type(id) == "number" and type(pair) == "table" and pair.map == map and pair.mode == mode and active(pair.expires, time) then
            ids[#ids + 1] = id
        end
    end
    for _, id in ipairs(ids) do
        observeBossReward(character, { id = id, map = map, raidChest = true }, mode, save, time, nil, credited)
    end
    if next(credited) then
        if atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(credited) end
        atlas.queueAttemptRefresh(true)
    end
end

local function recordRewardVictory(encounter, difficulty, state)
    if not validNumber(encounter) or not validNumber(difficulty) then return end
    local routes = rewardVictories[encounter]
    if not routes then return end
    local map = select(8, GetInstanceInfo())
    if not validNumber(map) then return end
    local save = strictRaidSave(map, difficulty)
    local character, credited, time = nil, {}, GetServerTime()
    for _, route in ipairs(routes) do
        if map == route.map and route.modes[difficulty] then
            character = character or characterCounts()
            if not character then return end
            if type(character.stageAttempts) ~= "table" then character.stageAttempts = {} end
            if type(character.stageLootGUIDs) ~= "table" then character.stageLootGUIDs = {} end
            if state then
                if atlas.cancelBossRewardAcquisition then atlas.cancelBossRewardAcquisition(route.id) end
                activeRewardEncounters[route.id] = state == "start" and { map = map, mode = difficulty, save = save } or nil
                if type(character.pendingBossRewards) == "table" then
                    local pending = character.pendingBossRewards
                    pending[pendingRewardKey(route.id, map, difficulty, save)] = nil
                    pending[route.id] = nil
                end
                if state == "start" and not route.raidChest and difficulty ~= 23 then
                    local key = rewardVictoryKey(route.id, map, difficulty, false)
                    character.stageLootGUIDs[key], character.stageLootGUIDs[key .. ":loot"] = nil, nil
                end
            else
                observeBossReward(character, route, difficulty, save, time, false, credited)
            end
        end
    end
    if next(credited) then
        if atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(credited) end
        atlas.queueAttemptRefresh(true)
    end
end

local function recordHuntBoss(encounter, units, encounterWon)
    if not atlas.huntKillTarget or not atlas.worldBossLocks or not inOpenWorld() then return end
    if readableTable(units) then
        for _, unit in ipairs(units) do
            if readableTable(unit) and validNumber(unit.creatureID) then
                matchBossHunt(atlas.huntKillTarget(unit.creatureID), nil, encounterWon)
            end
        end
    end
    local sources = validNumber(encounter) and encounterStatistics[encounter]
    for _, entry in ipairs(sources or {}) do
        matchBossHunt(atlas.huntKillTarget(entry.source.npc), nil, encounterWon)
    end
end

local function onEvent(event, ...)
    if event == "ENCOUNTER_END" then
        local encounter, _, difficulty, _, success, units = ...
        if readable(success) and success == 1 then
            confirmBossStatistics(encounter, difficulty, units)
            recordRewardVictory(encounter, difficulty)
            countEncounter(encounter, difficulty)
            requestLockoutsAfterKill()
            recordHuntBoss(encounter, units, true)
        elseif readable(success) and success == 0 then
            recordRewardVictory(encounter, difficulty, "failed")
        end
    elseif event == "BOSS_KILL" then
        local encounter, difficulty = ..., select(3, GetInstanceInfo())
        confirmBossStatistics(encounter)
        recordRewardVictory(encounter, difficulty)
        countEncounter(encounter, difficulty)
        requestLockoutsAfterKill()
        recordHuntBoss(encounter)
    elseif event == "ENCOUNTER_START" then
        local encounter, _, difficulty = ...
        recordRewardVictory(encounter, difficulty, "start")
    elseif event == "PARTY_KILL" then
        onPartyKill(...)
    elseif event == "UNIT_DIED" then
        if inOpenWorld() then onCreatureDeath(...) end
    elseif event == "UNIT_TARGET" or event == "UNIT_THREAT_SITUATION_UPDATE" then
        local unit = ...
        if readable(unit) and unit == "pet" and inOpenWorld() then observePetTarget() end
    elseif event == "VIGNETTE_MINIMAP_UPDATED" or event == "VIGNETTES_UPDATED" then
        if atlas.scanHuntSightings then atlas.scanHuntSightings(event, ...) end
    elseif event == "NAME_PLATE_UNIT_ADDED" or event == "NAME_PLATE_UNIT_REMOVED" then
        local unit = ...
        if readable(unit) and type(unit) == "string" and inOpenWorld() then
            local guid = unitGUID(unit)
            local npc = creatureID(guid)
            if npc and event == "NAME_PLATE_UNIT_ADDED" and atlas.observeHuntUnit then atlas.observeHuntUnit(unit, guid) end
            if npc and anniversaryLootByNPC[npc] then sampleAnniversaryLoot(false, npc)
            else observeCreature(unit) end
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        if inOpenWorld() then
            local guid = unitGUID("target")
            local npc = creatureID(guid)
            if atlas.observeHuntFind then atlas.observeHuntFind(npc, guid, "target") end
            if npc and anniversaryLootByNPC[npc] then sampleAnniversaryLoot(false, npc)
            else observeCreature("target") end
        end
    elseif event == "ZONE_CHANGED" or event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED_INDOORS" then
        sampleAnniversaryLoot(false)
    elseif event == "SPELL_CONFIRMATION_PROMPT" then
        rememberBonusRollPrompt(...)
    elseif event == "SPELL_CONFIRMATION_TIMEOUT" then
        local spell = ...
        local prompt = validNumber(spell) and bonusRollPrompts[spell]
        if prompt and not prompt.started then bonusRollPrompts[spell] = nil end
    elseif event == "BONUS_ROLL_STARTED" then
        startBonusRoll()
    elseif event == "BONUS_ROLL_FAILED" then
        if activeBonusRoll and bonusRollPrompts[activeBonusRoll.spell] == activeBonusRoll then
            bonusRollPrompts[activeBonusRoll.spell] = nil
        end
        activeBonusRoll = nil
    elseif event == "BONUS_ROLL_RESULT" then
        finishBonusRoll(...)
    elseif event == "ISLAND_COMPLETED" then
        recordIslandCompletion(...)
    elseif event == "LOOT_READY" then
        recordLoot()
    elseif event == "LOOT_OPENED" then
        -- Source GUIDs can become available only when the loot window opens.
        -- The saved corpse GUID prevents recounting a successful LOOT_READY.
        local _, fromItem = ...
        if readable(fromItem) and not fromItem then recordLoot() end
    elseif event == "PLAYER_REGEN_DISABLED" then
        sampleAnniversaryLoot(false)
        -- Pick up late history before opening a fresh combat observation window.
        if not statisticCombatUntil or GetTime() > statisticCombatUntil then
            refreshChangedStatistics()
        end
        statisticCombatUntil = math.huge
    elseif event == "PLAYER_REGEN_ENABLED" then
        if statisticCombatUntil then statisticCombatUntil = GetTime() + statisticConfirmationWindow end
        queueStatisticRetries()
    elseif event == "PLAYER_ENTERING_WORLD" then
        enteredWorld = true
        sampleHuntCouncil(event)
        anniversarySamples, anniversaryGUID = {}, nil
        sampleAnniversaryLoot(false)
        local _, reloadingUI = ...
        activeRewardEncounters = {}
        if not reloadingUI and atlas.cancelBossRewardAcquisition then atlas.cancelBossRewardAcquisition() end
        local character = characterCounts()
        restorePendingWorldBossStatistics(character, reloadingUI)
        restorePendingBossRewards(character, reloadingUI)
        restoreRaidCorpseLocks(character)
        worldCreatureEvidence, nextWorldCreaturePrune = {}, 0
        bossHunts = {}
        if atlas.scanHuntSightings then atlas.scanHuntSightings() end
        if inOpenWorld() then observeCreature("target") end
        if atlas.bonusRollSources then restoreBonusRollPrompts(...) end
        atlas.refreshAccountStatistics()
        -- Reloading during a fight has no PLAYER_REGEN_DISABLED event. The
        -- initial scan above establishes available baselines; unknown samples
        -- still cannot contribute growth until a real value has been observed.
        if inCombat() then statisticCombatUntil = math.huge
        elseif statisticCombatUntil == math.huge then statisticCombatUntil = GetTime() + statisticConfirmationWindow end
        local _, instanceType, difficulty, _, _, _, _, map = GetInstanceInfo()
        -- A reload on the completed island preserves its marker. A confirmed
        -- map change lets the character count another run on that same island.
        if MountAtlasDB.completedIslandMap and onDifferentMap(map, instanceType, MountAtlasDB.completedIslandMap) then
            MountAtlasDB.completedIslandMap = nil
        end
        if validNumber(map) and validNumber(difficulty) then
            local targets = visitTargets[map]
            if targets then
                for _, mount in ipairs(targets[difficulty] or {}) do markVisit(mount) end
            end
        end
        RequestRaidInfo()
        refresh()
    elseif event == "UPDATE_INSTANCE_INFO" then
        lockoutsReady = true
        bindPendingBossRewards()
        refresh()
    elseif event == "CRITERIA_UPDATE" then
        queueStatisticScan(.25)
    elseif event == "ACHIEVEMENT_EARNED" then
        local id, alreadyEarned = ...
        if readable(alreadyEarned) and alreadyEarned ~= true then recordCompletion(event, id) end
    elseif event == "CONTRIBUTION_COLLECTOR_UPDATE" or event == "CONTRIBUTION_COLLECTOR_UPDATE_SINGLE" then
        atlas.queueAttemptRefresh(true)
    elseif event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN" then
        sampleHuntCouncil(event, (...))
        sampleAnniversaryLoot(true)
        if event == "QUEST_TURNED_IN" then
            local quest = ...
            if validNumber(quest) and atlas.recordPlanBossVictory and atlas.worldBossLocks then
                for id, rule in pairs(atlas.worldBossLocks) do
                    if rule.worldQuest == quest or rule.quest == quest then atlas.recordPlanBossVictory(id) end
                end
            end
            recordCompletion(event, quest)
        end
        if not questRefreshPending then
            questRefreshPending = true
            C_Timer.After(.1, function()
                questRefreshPending = false
                sampleAnniversaryLoot(true)
                if atlas.refreshQuestPlanSnapshot then atlas.refreshQuestPlanSnapshot() end
                if atlas.refreshDetails then atlas.refreshDetails() end
            end)
        end
    elseif event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_LOGOUT" then
        -- A transfer or /reload can happen before the attribution timer fires.
        for _, pending in pairs(bossHunts) do finishBossHunt(pending) end
        if event == "PLAYER_LEAVING_WORLD" then return end
        if atlas.sampleHuntCouncil then atlas.sampleHuntCouncil("PLAYER_LOGOUT") end
        for _, evidence in pairs(worldCreatureEvidence) do
            if evidence.pendingHuntLoot then evidence.pendingHuntLoot() end
            if type(evidence.petPending) == "function" then evidence.petPending() end
        end
        sampleAnniversaryLoot(true)
        syncStatistics()
        savePendingWorldBossStatistics(characterCounts())
        if atlas.capturePlanSnapshot then atlas.capturePlanSnapshot(lockoutsReady) end
    end
end

local function indexTarget(index, key, difficulty, mount)
    local byDifficulty = index[key]
    if not byDifficulty then byDifficulty = {}; index[key] = byDifficulty end
    local targets = byDifficulty[difficulty]
    if not targets then targets = {}; byDifficulty[difficulty] = targets end
    targets[#targets + 1] = mount
end

local function indexRewardSource(index, sourceID, id, map, modes, raidChest)
    local rows = index[sourceID] or {}
    index[sourceID] = rows
    rows[#rows + 1] = { id = id, map = map, modes = modes, raidChest = raidChest }
end

local function indexRewardLoot()
    rewardObjects, rewardCorpses, raidChestNames = {}, {}, {}
    rewardVictories, rewardVictoryMounts, legacyRaidCorpseRoutes = {}, {}, {}
    for id, info in pairs(atlas.dropSourceInfo or {}) do
        local chest = info.lootContainer
        local challenge = atlas.challengeLootContainers and atlas.challengeLootContainers[id]
        local reward = atlas.attemptStages and atlas.attemptStages[id] and atlas.attemptStages[id].reward
        if reward and not reward.unverifiedEligibility and (chest or challenge) then
            local raid = info.placeKind == "Рейд"
            if chest then
                local modes = chest.difficulties or info.difficulties
                for _, object in ipairs(chest.objectIDs) do
                    indexRewardSource(rewardObjects, object, id, chest.instanceMap, modes, raid)
                end
                if raid and reward.method ~= "BOSS_CHEST" then
                    for _, name in ipairs({ chest.name, chest.englishName }) do
                        indexRewardSource(raidChestNames, name, id, chest.instanceMap, modes, true)
                    end
                end
                if chest.difficulties then
                    local corpseModes = {}
                    for mode, enabled in pairs(info.difficulties) do
                        if enabled and not chest.difficulties[mode] then corpseModes[mode] = true end
                    end
                    indexRewardSource(rewardCorpses, info.npc, id, chest.instanceMap, corpseModes, raid)
                    if raid then legacyRaidCorpseRoutes[id] = { map = chest.instanceMap, modes = corpseModes } end
                end
            end
            local challengeIDs = chest and chest.challengeObjectIDs or challenge and challenge.objectIDs
            if challengeIDs then
                local map = chest and chest.instanceMap or challenge.instanceMap
                for _, object in ipairs(challengeIDs) do indexRewardSource(rewardObjects, object, id, map, { [8] = true }) end
            end
            if challenge and not chest then
                for _, npc in ipairs(challenge.npcs or reward.npcs or { info.npc }) do
                    indexRewardSource(rewardCorpses, npc, id, challenge.instanceMap, info.difficulties)
                end
            end
            if reward.method ~= "BOSS_CHEST" and not reward.historical then
                local modes, encounters = {}, {}
                local map = chest and chest.instanceMap or challenge.instanceMap
                for mode, enabled in pairs(info.difficulties or reward.difficulties or {}) do
                    if enabled and mode ~= 8 and (not reward.difficulties or reward.difficulties[mode]) then
                        modes[mode] = true
                    end
                end
                if chest then encounters[chest.encounter] = modes
                else
                    for _, encounter in ipairs(reward.encounters or {}) do encounters[encounter] = modes end
                    for _, stat in ipairs(atlas.killStatistics[id] or {}) do
                        for _, source in ipairs((atlas.killStatisticSources or {})[stat] or {}) do
                            if source.encounter and source.map == map and source.difficulties then
                                local sourceModes = encounters[source.encounter] or {}
                                for mode in pairs(modes) do
                                    if source.difficulties[mode] then sourceModes[mode] = true end
                                end
                                encounters[source.encounter] = sourceModes
                            end
                        end
                    end
                end
                for encounter, encounterModes in pairs(encounters) do
                    if next(encounterModes) then
                        indexRewardSource(rewardVictories, encounter, id, map, encounterModes, raid)
                        rewardVictoryMounts[id] = true
                    end
                end
            end
        end
    end
end

function atlas.recordBossRewardLoot(character, objects, creatures, time, openingName)
    local credited, mode, map, save
    local function credit(rows, guid)
        if not credited then
            local _, _, difficulty, _, _, _, _, instance = GetInstanceInfo()
            if not validNumber(difficulty) or not validNumber(instance) then return end
            credited, mode, map, save = {}, difficulty, instance, strictRaidSave(instance, difficulty)
        end
        for _, route in ipairs(rows) do
            local id = route.id
            if map == route.map and route.modes and route.modes[mode] then
                -- An exact successful opening cast and a later loot GUID refer to
                -- the same weekly raid reward. Keystone chests require a spawn GUID.
                local seen = character.stageLootGUIDs
                local key = rewardLootKey(id, map, mode, route.raidChest, guid)
                if mode ~= 8 and rewardVictoryMounts[id] then
                    observeBossReward(character, route, mode, save, time, key, credited)
                elseif not active(seen[key], time) and countRewardAttempt(id, character, credited) then
                    seen[key] = resetAt("weekly") or time + 604800
                    notifyRewardLoot(id)
                end
            end
        end
    end
    for guid, object in pairs(objects) do if rewardObjects[object] then credit(rewardObjects[object], guid) end end
    for guid, npc in pairs(creatures) do if rewardCorpses[npc] then credit(rewardCorpses[npc], guid) end end
    if openingName and raidChestNames[openingName] then credit(raidChestNames[openingName]) end
    if credited and next(credited) then
        if atlas.recordBrokerAttempt then atlas.recordBrokerAttempt(credited) end
        atlas.queueAttemptRefresh(true)
    end
end

local function indexAnniversaryLoot()
    anniversaryLootByQuest, anniversaryLootByNPC = {}, {}
    for id, route in pairs(atlas.anniversaryRoutes or {}) do
        local function add(source)
            local npc, quest = source.npc, source.quest
            if source.kind ~= "loot" or source.map ~= 71 or source.frequency ~= "daily"
                or not validNumber(npc) or npc <= 0 or not validNumber(quest) or quest <= 0 then return end
            local boss = anniversaryLootByQuest[quest]
            if not boss then
                boss = { npc = npc, quest = quest, rewards = {} }
                anniversaryLootByQuest[quest], anniversaryLootByNPC[npc] = boss, boss
            end
            if boss.npc == npc then boss.rewards[id] = { spell = route.spell, faction = source.faction or route.faction } end
        end
        add(route)
        for _, source in ipairs(route.alternatives or {}) do add(source) end
    end
end

function atlas.initializeTracking()
    indexRewardLoot()
    indexAnniversaryLoot()
    if type(MountAtlasDB) ~= "table" then MountAtlasDB = {} end
    for _, key in ipairs({ "kills", "visits", "lastLoot", "lastAttempts", "plan", "minimap" }) do
        if type(MountAtlasDB[key]) ~= "table" then MountAtlasDB[key] = {} end
    end
    for key, value in pairs(MountAtlasDB.kills) do
        MountAtlasDB.kills[key] = validNumber(value) and math.floor(value) or nil
    end
    for _, name in ipairs({ "lastLoot", "lastAttempts" }) do
        for key, expires in pairs(MountAtlasDB[name]) do
            if not active(expires) then MountAtlasDB[name][key] = nil end
        end
    end
    for key, visit in pairs(MountAtlasDB.visits) do
        if type(visit) ~= "table" then MountAtlasDB.visits[key] = nil
        else
            if not validNumber(visit.visit) then visit.visit = nil end
            if not validNumber(visit.kill) then visit.kill = nil end
        end
    end
    -- Preserve existing single-difficulty kill markers without assigning them
    -- to every difficulty of a target that may gain more sources later.
    for _, mount in ipairs(atlas.mounts) do
        if mount.encounter or mount.map then
            for difficulty, enabled in pairs(mount.difficulties or {}) do
                if enabled then
                    if mount.encounter then indexTarget(encounterTargets, mount.encounter, difficulty, mount) end
                    if mount.map then indexTarget(visitTargets, mount.map, difficulty, mount) end
                end
            end
        end
        if mount.encounter then
            local difficulty = next(mount.difficulties)
            local visit = MountAtlasDB.visits[mount.countKey]
            if difficulty and not next(mount.difficulties, difficulty) and visit and active(visit.kill) then
                local key = encounterKey(mount, difficulty)
                MountAtlasDB.lastAttempts[key] = math.max(MountAtlasDB.lastAttempts[key] or 0, visit.kill)
            end
        end
    end
    restoreRaidCorpseLocks(characterCounts())
    for stat, sources in pairs(atlas.killStatisticSources or {}) do
        for _, source in ipairs(sources) do
            indexStatisticSource(npcStatistics, source.npc, stat, source)
            indexStatisticSource(encounterStatistics, source.encounter, stat, source)
        end
    end
    for id, quests in pairs(atlas.npcLootQuests or {}) do
        local frequency = atlas.lootFrequencies[id]
        if frequency == "daily" or frequency == "weekly" then
            for npc, quest in pairs(quests) do
                if validNumber(npc) and validNumber(quest) and quest > 0 then
                    local index = npcLootQuestIndex[npc] or {}
                    npcLootQuestIndex[npc] = index
                    if not index[quest] or frequency == "daily" then index[quest] = frequency end
                end
            end
        end
    end
    if atlas.planTargets then atlas.planTargets() end
    indexCompletions()
    for _, name in ipairs({ "ENCOUNTER_START", "ENCOUNTER_END", "BOSS_KILL", "LOOT_READY", "LOOT_OPENED", "PLAYER_ENTERING_WORLD",
        "PLAYER_LEAVING_WORLD", "PLAYER_LOGOUT", "UPDATE_INSTANCE_INFO", "CRITERIA_UPDATE", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
        "ACHIEVEMENT_EARNED", "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "ISLAND_COMPLETED",
        "CONTRIBUTION_COLLECTOR_UPDATE", "CONTRIBUTION_COLLECTOR_UPDATE_SINGLE" }) do
        atlas:RegisterEvent(name, onEvent)
    end
    if next(anniversaryLootByQuest) then
        for _, name in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED_INDOORS" }) do
            atlas:RegisterEvent(name, onEvent)
        end
    end
    for _, name in ipairs({ "PARTY_KILL", "UNIT_DIED", "UNIT_TARGET", "UNIT_THREAT_SITUATION_UPDATE",
        "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_TARGET_CHANGED",
        "VIGNETTE_MINIMAP_UPDATED", "VIGNETTES_UPDATED" }) do
        if not C_EventUtils or not C_EventUtils.IsEventValid or C_EventUtils.IsEventValid(name) then
            atlas:RegisterEvent(name, onEvent)
        end
    end
    if atlas.bonusRollSources then
        for _, name in ipairs({ "SPELL_CONFIRMATION_PROMPT", "SPELL_CONFIRMATION_TIMEOUT", "BONUS_ROLL_STARTED",
            "BONUS_ROLL_FAILED", "BONUS_ROLL_RESULT" }) do
            if not C_EventUtils or not C_EventUtils.IsEventValid or C_EventUtils.IsEventValid(name) then
                atlas:RegisterEvent(name, onEvent)
            end
        end
    end
end
