local _, atlas = ...

-- Rarity CE: Core/Detection.lua, Options_Defaults.lua and DB/SharedConstants.lua.
-- Read only the active profile. Different profiles can contain the same history.
-- "attempts" is lifetime history; "lastAttempts" is not an additional counter.
local function number(value)
    if issecretvalue and issecretvalue(value) then return nil end
    if type(value) == "number" and value >= 0 and value < math.huge then return math.floor(value) end
end

local function identifier(value)
    local id = number(value)
    if id and id > 0 and id == value then return id end
end

local function idList(values)
    if type(values) ~= "table" then values = { values } end
    local ids = {}
    for _, value in pairs(values) do
        local id = identifier(tonumber(value))
        if not id then return end
        ids[#ids + 1] = id
    end
    if #ids == 0 then return end
    table.sort(ids)
    return table.concat(ids, ",")
end

local function activeProfile()
    local name = UnitName and UnitName("player")
    local realm = GetRealmName and GetRealmName()
    local key = type(RarityDB) == "table" and type(RarityDB.profileKeys) == "table"
        and name and realm and RarityDB.profileKeys[name .. " - " .. realm]
    local runtime = type(Rarity) == "table" and Rarity.db
    local profile = type(runtime) == "table" and rawget(runtime, "profile")
    if type(profile) == "table" then
        if type(runtime.GetCurrentProfile) == "function" then key = runtime:GetCurrentProfile() end
        return profile, type(key) == "string" and key or nil
    end
    -- Saved data may be visible without the runtime's default tables. Only use
    -- the exact active character profile, never combine every saved profile.
    if type(key) == "string" and type(RarityDB.profiles) == "table" then return RarityDB.profiles[key], key end
end

local function importData()
    local db = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.rarityImport
    return type(db) == "table" and db or nil
end

local function importedEntries()
    local db = importData()
    return db and type(db.entries) == "table" and db.entries or nil
end

local function isIslandMount(id)
    return atlas.islandSalvageMounts and atlas.islandSalvageMounts[id] ~= nil
end

local function isTimeRiftMount(id)
    return atlas.timeRiftSources and atlas.timeRiftSources[id] ~= nil
end

local function legacyIslandHistory(entry)
    -- Only the incoming Rarity snapshot is available independently of PawAtlas.
    return type(entry) == "table" and number(entry.source) or 0
end

local function islandImport(db, id)
    if not db then return nil, 0 end
    local history = type(db.islandHistory) == "table" and db.islandHistory[id]
    if type(history) == "table" and number(history.source) and type(history.baseline) == "table" then
        return history, number(history.source)
    end
    local entries = type(db.entries) == "table" and db.entries or {}
    return nil, math.max(number(history) or 0, legacyIslandHistory(entries[id]), legacyIslandHistory(entries["mount:" .. id]))
end

local function sharedAttemptTotal(raw, source, delta, overlap)
    return math.max(raw, source + math.max(0, delta - overlap))
end

local initializeOverlap
function atlas.initializeIslandImports()
    local db = importData()
    if not db then return end
    local history = type(db.islandHistory) == "table" and db.islandHistory or {}
    for id in pairs(atlas.islandSalvageMounts or {}) do
        local entry, source = islandImport(db, id)
        if not entry and source > 0 then
            -- Legacy snapshots provide no reliable split between imported and local attempts.
            local _, _, baseline = atlas.localIslandAttempts({ id = id }, nil, true)
            history[id] = { source = source, baseline = baseline }
        end
    end
    if next(history) then db.islandHistory = history end
    initializeOverlap(db)
end

function atlas.withImportedIslandAttempts(mount, rawTotal)
    if not isIslandMount(mount.id) then return rawTotal end
    local entry, source = islandImport(importData(), mount.id)
    if not entry then return math.max(rawTotal or atlas.localIslandAttempts(mount), source) end
    local raw, delta = atlas.localIslandAttempts(mount, entry.baseline)
    return sharedAttemptTotal(raw, source, delta, number(entry.overlap) or 0)
end

local function riftImport(db, id)
    local entry = db and type(db.riftHistory) == "table" and db.riftHistory[id]
    if type(entry) == "table" and number(entry.source) and type(entry.baseline) == "table" then
        return entry, entry.source
    end
    return nil, 0
end

function atlas.withImportedRiftAttempts(mount, rawTotal)
    local entry, source = riftImport(importData(), mount.id)
    if not entry then return rawTotal or atlas.localRiftAttempts(mount) end
    local raw, delta = atlas.localRiftAttempts(mount, entry.baseline)
    return sharedAttemptTotal(rawTotal or raw, source, delta, number(entry.overlap) or 0)
end

local function collectionID(definition)
    if not definition or not identifier(definition.required) then return end
    return idList(definition.collectedItems or definition.item)
end

function atlas.rarityImportedCollection(mount)
    local db = importData()
    local entry = db and type(db.collections) == "table" and db.collections[mount.id]
    if type(entry) ~= "table" then return end
    local definitions = atlas.attemptStages and atlas.attemptStages[mount.id]
    local items = definitions and collectionID(definitions.item)
    if items and entry.items == items then return number(entry.quantity), entry.baseline end
end

local function incompatibleCounter(key)
    local id = type(key) == "number" and key
        or type(key) == "string" and tonumber(key:match("^mount:(%d+)$")
            or key:match("^mount:(%d+):") or key:match("^rift:(%d+)$"))
    local definitions = id and atlas.attemptStages and atlas.attemptStages[id]
    local alternate = definitions and definitions.alternateReward
    if alternate and alternate.key == key then return true, id, alternate end
    local reward = definitions and definitions.reward
    return isIslandMount(id) or isTimeRiftMount(id) or reward and (reward.rarityIncompatible or reward.unverifiedEligibility), id, reward
end

local function reviewedEncounter(reward)
    return reward and reward.rarityEncounterEstimate
        and not reward.historical and not reward.rarityIncompatible
end

function atlas.rarityEncounterEstimate(id, total)
    local entries = importedEntries()
    local entry = entries and entries[id]
    if type(entry) == "table" and entry.encounterEstimate
        and total > atlas.rawStageAttempts("mount:" .. id) then return number(entry.source or entry.total) end
end

function atlas.rarityFactionRewardVariants(id)
    local definitions = atlas.attemptStages and atlas.attemptStages[id]
    local reward = definitions and definitions.reward
    local variants = reward and reward.variants
    if not variants or #variants ~= 2 or reward.method ~= "NPC" or reward.historical then return end
    local alliance, horde
    for _, variant in ipairs(variants) do
        if variant.method ~= "NPC" or variant.historical or not identifier(variant.item)
            or not variant.npcs or #variant.npcs ~= 1 then return end
        if variant.requiresAlliance and not variant.requiresHorde then alliance = variant
        elseif variant.requiresHorde and not variant.requiresAlliance then horde = variant end
    end
    if alliance and horde and alliance.item ~= horde.item and alliance.npcs[1] ~= horde.npcs[1] then return variants end
end

local function sumCounts(counts)
    local delta = 0
    for _, value in pairs(type(counts) == "table" and counts or {}) do
        delta = delta + (number(value) or 0)
    end
    return delta
end

local function unmergedDelta(entry)
    return math.max(0, sumCounts(entry.deltaByGUID) - (number(entry.overlap) or 0))
end

local function factionLocalCounts(variants, snapshot)
    local counts = { [variants[1].item] = 0, [variants[2].item] = 0 }
    local byItem = snapshot and { [variants[1].item] = {}, [variants[2].item] = {} }
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    for guid, character in pairs(type(characters) == "table" and characters or {}) do
        local attempts = type(character) == "table" and character.factionRewardAttempts
        if type(attempts) == "table" and not atlas.isCharacterSuppressed(guid) then
            for item, count in pairs(counts) do
                local value = number(attempts[item]) or 0
                counts[item] = count + value
                if byItem and value > 0 then byItem[item][guid] = value end
            end
        end
    end
    return counts, byItem
end

-- Rarity gives an account total. Record only how much each character could
-- have contributed when it rose, without assigning ambiguous rolls to anyone.
local function overlapLimits(counts, baseline, previous, increase)
    local limits = {}
    for guid, count in pairs(type(counts) == "table" and counts or {}) do
        local delta = (number(count) or 0) - (baseline and number(baseline[guid]) or 0)
        if type(previous) == "table" then delta = math.min(delta, (number(previous[guid]) or 0) + increase) end
        if delta > 0 then limits[guid] = delta end
    end
    return limits
end

-- Each snapshot can cover only rolls that already existed, plus subsequent
-- growth of the source. Keep a bound only if a subset of characters could
-- exceed it: a fully covered period, or growth no larger than Rarity's,
-- needs no extra snapshot. Never mutate the saved bounds during preview.
local function advanceOverlap(entry, previous, source, delta, counts, baseline)
    local increase = source - previous
    local overlap = math.min(delta, (number(entry.overlap) or 0) + increase)
    local limits = overlap > 0 and overlapLimits(counts, baseline, entry.overlapLimits, increase) or nil
    local bounds
    local function retain(at, earlier)
        local growth = source - at
        if growth >= overlap or type(earlier) ~= "table" then return end
        local extra = 0
        for guid, count in pairs(limits) do
            local before = number(earlier[guid]) or 0
            if before + growth < overlap then extra = extra + math.max(0, count - before) end
        end
        if extra > growth then
            bounds = bounds or {}
            bounds[#bounds + 1] = { source = at, limits = earlier }
        end
    end
    if overlap < delta then
        for _, bound in ipairs(entry.overlapBounds or {}) do retain(bound.source, bound.limits) end
        retain(previous, entry.overlapLimits)
    end
    entry.source, entry.overlap, entry.overlapLimits, entry.overlapBounds = source, overlap, limits, bounds
end

initializeOverlap = function(db)
    -- Older saves have only the aggregate. Keep it intact and prevent later
    -- attempts from being attributed to that earlier import.
    local function needsLimits(entry)
        return type(entry) == "table" and (number(entry.overlap) or 0) > 0 and type(entry.overlapLimits) ~= "table"
    end
    for id, entry in pairs(importedEntries() or {}) do
        if needsLimits(entry) then entry.overlapLimits = overlapLimits(entry.deltaByGUID) end
        local variants = type(entry) == "table" and type(entry.factionHistory) == "table" and atlas.rarityFactionRewardVariants(id)
        if variants then
            for item, history in pairs(entry.factionHistory) do
                if needsLimits(history) then
                    local _, byItem = factionLocalCounts(variants, true)
                    history.overlapLimits = byItem[item]
                end
            end
        end
    end
    local function shared(history, hasMount, localAttempts)
        for id, entry in pairs(type(history) == "table" and history or {}) do
            if hasMount(id) and needsLimits(entry) and type(entry.baseline) == "table" then
                local _, _, counts = localAttempts({ id = id }, entry.baseline, true)
                entry.overlapLimits = overlapLimits(counts, entry.baseline)
            end
        end
    end
    shared(db.islandHistory, isIslandMount, atlas.localIslandAttempts)
    shared(db.riftHistory, isTimeRiftMount, atlas.localRiftAttempts)
end

local function factionAttempts(entry, raw, counts)
    local saved = type(entry) == "table" and entry or {}
    local histories = type(saved.factionHistory) == "table" and saved.factionHistory or {}
    local total, localAttempts = 0, 0
    for item, count in pairs(counts) do
        local history = histories[item]
        local source = history and number(history.source) or 0
        local overlap = history and number(history.overlap) or 0
        total = total + source + math.max(0, count - overlap)
        localAttempts = localAttempts + count
    end
    -- Older imports retained only one floor. Keep the previous known total and
    -- later local attempts without assigning the old count to either faction.
    local legacy = number(saved.total)
    return math.max(raw or 0, total, legacy and legacy + unmergedDelta(saved) + localAttempts or 0)
end

function atlas.withImportedAttempts(mount, raw)
    local entries = importedEntries()
    if not entries then return raw end
    local incompatible, id, reward = incompatibleCounter(mount.id)
    local estimate = reviewedEncounter(reward)
    local entry = entries[estimate and id or mount.id]
    if type(entry) ~= "table" then return raw end
    local imported = number(entry.total)
    if (entry.encounterEstimate == true) ~= (estimate == true) then return raw end
    if incompatible then return raw end
    local variants = atlas.rarityFactionRewardVariants(mount.id)
    if variants then return factionAttempts(entry, number(raw), factionLocalCounts(variants)) end
    if not imported then return raw end
    -- Keep old history as a floor, then add only newly observed attempts.
    -- First-login API history must never become an incremental attempt.
    return math.max(number(raw) or 0, imported + unmergedDelta(entry))
end

function atlas.bossImportOffset(id)
    local entries = importedEntries()
    if not entries then return 0 end
    local mount = { id = id }
    local raw
    if atlas.usesKillAPI(mount) then
        if not entries[id] then return 0 end
        raw = atlas.rawKills(mount, true)
    else
        mount.id = "mount:" .. id
        if not entries[mount.id] then return 0 end
        raw = atlas.rawStageAttempts(mount.id)
    end
    raw = raw or 0
    return atlas.withImportedAttempts(mount, raw) - raw
end

local function addImportedDelta(entry, guid, increase)
    if type(entry.deltaByGUID) ~= "table" then entry.deltaByGUID = {} end
    entry.deltaByGUID[guid] = (number(entry.deltaByGUID[guid]) or 0) + increase
end

function atlas.recordImportedStatistic(id, guid, increase)
    if type(guid) ~= "string" or not number(increase) or increase <= 0 or atlas.isCharacterSuppressed(guid) then return end
    local entries = importedEntries()
    if not entries then return end
    local _, mountID, reward = incompatibleCounter(id)
    if reviewedEncounter(reward) then
        -- Only the stage is an actual cache opening. The boss kill is never an increment.
        if id ~= reward.key then return end
        id = mountID
    end
    local entry = entries[id]
    if type(entry) ~= "table" or not number(entry.total) or incompatibleCounter(id) then return end
    addImportedDelta(entry, guid, increase)
end

function atlas.recordImportedAttempt(mount, guid, npc)
    if atlas.usesKillAPI(mount) then return end
    local variants = atlas.rarityFactionRewardVariants(mount.id)
    if not variants then
        atlas.recordImportedStatistic(mount.id, guid, 1)
        return
    end
    if type(guid) ~= "string" or atlas.isCharacterSuppressed(guid) or incompatibleCounter(mount.id) then return end
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local character = type(characters) == "table" and characters[guid]
    if type(character) ~= "table" then return end
    for _, variant in ipairs(variants) do
        if variant.npcs[1] == npc then
            -- Local evidence must survive clearing Rarity and may precede any import.
            if type(character.factionRewardAttempts) ~= "table" then character.factionRewardAttempts = {} end
            local attempts = character.factionRewardAttempts
            attempts[variant.item] = (number(attempts[variant.item]) or 0) + 1
            return
        end
    end
end

function atlas.removeImportedCharacterDelta(guid)
    local function removeOverlap(entry, remaining)
        local limits = entry.overlapLimits
        if type(limits) == "table" then
            limits[guid] = nil
            remaining = math.min(remaining, sumCounts(limits))
        end
        local overlap = math.min(remaining, number(entry.overlap) or 0)
        local bounds = entry.overlapBounds
        if type(bounds) == "table" then
            for i = #bounds, 1, -1 do
                local bound = bounds[i]
                bound.limits[guid] = nil
                local growth = entry.source - bound.source
                overlap = math.min(overlap, sumCounts(bound.limits) + growth)
                if growth >= overlap then table.remove(bounds, i) end
            end
            if #bounds == 0 then entry.overlapBounds = nil end
        end
        entry.overlap = overlap
    end
    for id, entry in pairs(importedEntries() or {}) do
        if type(entry) == "table" then
            if type(entry.deltaByGUID) == "table" and entry.deltaByGUID[guid] then
                entry.deltaByGUID[guid] = nil
                if number(entry.overlap) then removeOverlap(entry, sumCounts(entry.deltaByGUID)) end
            end
            local variants = type(entry.factionHistory) == "table" and atlas.rarityFactionRewardVariants(id)
            if variants then
                local counts = factionLocalCounts(variants)
                for item, history in pairs(entry.factionHistory) do
                    removeOverlap(history, counts[item] or 0)
                end
            end
        end
    end
    local db = importData()
    local collections = db and type(db.collections) == "table" and db.collections or {}
    for _, entry in pairs(collections) do
        if type(entry) == "table" and type(entry.baseline) == "table" then entry.baseline[guid] = nil end
    end
    local function removeSharedBaseline(history, hasMount, localAttempts)
        for id, entry in pairs(type(history) == "table" and history or {}) do
            if hasMount(id) and type(entry) == "table" and type(entry.baseline) == "table" then
                entry.baseline[guid] = nil
                local overlap = number(entry.overlap) or 0
                if overlap > 0 then
                    local _, delta = localAttempts({ id = id }, entry.baseline)
                    removeOverlap(entry, delta)
                end
            end
        end
    end
    if db then
        removeSharedBaseline(db.islandHistory, isIslandMount, atlas.localIslandAttempts)
        removeSharedBaseline(db.riftHistory, isTimeRiftMount, atlas.localRiftAttempts)
    end
end

-- Older summaries attached the same reins change to every eligible mount.
-- Keep any independent mount changes and leave the saved history untouched.
local previousChanges, previousSummary
local function summaryChanges(changes)
    local reins = atlas.quantumCourser
    if not reins or not changes then return changes end
    -- The settings dialog tracks the last completed import by table identity.
    if changes == previousChanges then return previousSummary end
    local rows, shared = {}, nil
    for _, row in ipairs(changes) do
        if reins.mounts[row.id] then
            local kept = {}
            for _, value in ipairs(row.values) do
                if value.key == reins.key then
                    shared = shared or value
                else kept[#kept + 1] = value end
            end
            if #kept > 0 then rows[#rows + 1] = { id = row.id, name = row.name, values = kept } end
        else
            rows[#rows + 1] = row
        end
    end
    if shared then rows[#rows + 1] = { id = reins.key, values = { shared } } end
    previousChanges, previousSummary = changes, shared and rows or changes
    return previousSummary
end

function atlas.rarityImportSummary()
    local db = importData()
    if not db then return { count = 0, skipped = 0, unattributed = 0 } end
    local count, seen = 0, {}
    for key, entry in pairs(importedEntries() or {}) do
        local incompatible, _, reward = incompatibleCounter(key)
        local estimate = type(entry) == "table" and entry.encounterEstimate
        if (estimate and reviewedEncounter(reward)) or (not estimate and not incompatible) then
            local ids = type(entry) == "table" and entry.mountIDs or nil
            for _, id in ipairs(ids or (tonumber(key) and { tonumber(key) } or {})) do
                if not seen[id] then seen[id] = true; count = count + 1 end
            end
        end
    end
    for id in pairs(type(db.collections) == "table" and db.collections or {}) do
        if not seen[id] and atlas.rarityImportedCollection({ id = id }) then seen[id] = true; count = count + 1 end
    end
    for id in pairs(atlas.islandSalvageMounts or {}) do
        local _, source = islandImport(db, id)
        if not seen[id] and source > 0 then count = count + 1 end
    end
    for id in pairs(atlas.timeRiftSources or {}) do
        local _, source = riftImport(db, id)
        if not seen[id] and source > 0 then count = count + 1 end
    end
    local changes = summaryChanges(db.changes)
    local updated, total = db.updated, db.count or count
    if changes ~= db.changes then
        updated, total = #changes, #changes + (db.unchanged or 0)
    end
    return { status = db.status, count = total, skipped = db.skipped or 0,
        unattributed = db.unattributed or 0, time = db.time,
        profile = db.profile, updated = updated, unchanged = db.unchanged, skipReasons = db.skipReasons,
        skipEntries = db.skipEntries, changes = changes }
end

local function isBossLootCounter(key)
    local id = type(key) == "number" and key
        or type(key) == "string" and tonumber(key:match("^mount:(%d+)$"))
    return id and atlas.tracksBossLoot and atlas.tracksBossLoot(id)
end

local function collectStatistics(snapshots)
    local characters = {}
    for guid, source in pairs(type(snapshots) == "table" and snapshots or {}) do
        if type(guid) == "string" and guid:match("^Player%-") and type(source) == "table"
            and type(source.statistics) == "table" and not atlas.isCharacterSuppressed(guid) then
            local values, samples = {}, {}
            for id, statistics in pairs(atlas.killStatistics) do
                -- Defeating a boss does not establish that its reward was opened.
                if not isBossLootCounter(id) then
                    local sum, complete = 0, true
                    for _, statID in ipairs(statistics) do
                        local value = number(source.statistics[statID])
                        if value == nil then complete = false
                        else sum = sum + value; samples[statID] = value end
                    end
                    if complete then values[id] = sum end
                end
            end
            if next(values) then
                characters[guid] = { values = values, statistics = samples,
                    name = source.playerName, realm = source.server, level = number(source.level) }
            end
        end
    end
    return characters
end

local function savedStatistics(characters, key)
    local total
    for _, record in pairs(characters) do
        local value = type(record) == "table" and type(record.statistics) == "table" and number(record.statistics[key])
        if value then total = (total or 0) + value end
    end
    return total
end

local function planStatistics(plan, characters)
    local merged = {}
    for guid, source in pairs(plan.snapshots) do
        local record = characters[guid]
        local statistics = type(record) == "table" and record.statistics
        for id, value in pairs(source.values) do
            local previous = type(statistics) == "table" and number(statistics[id]) or nil
            local total = math.max(previous or 0, value)
            local snapshot = merged[id]
            if not snapshot then
                local before = savedStatistics(characters, id)
                snapshot = { before = before, after = before }
                if plan.candidates[id] or plan.stages[id] then
                    snapshot.beforeAttempts = atlas.withImportedAttempts({ id = id }, atlas.savedStatisticAttempts(id))
                end
                merged[id] = snapshot
            end
            snapshot.after = (snapshot.after or 0) + total - (previous or 0)
            snapshot.changed = snapshot.changed or previous ~= total
        end
    end
    return merged
end

local function applyStatistics(snapshots, characters)
    for guid, source in pairs(snapshots) do
        local record = characters[guid]
        if type(record) ~= "table" then record = {}; characters[guid] = record end
        if type(record.statistics) ~= "table" then record.statistics = {} end
        if type(record.kills) ~= "table" then record.kills = {} end
        for id, value in pairs(source.values) do
            record.statistics[id] = math.max(number(record.statistics[id]) or 0, value)
        end
        if not record.name and type(source.name) == "string" then record.name = source.name end
        if not record.realm and type(source.realm) == "string" then record.realm = source.realm end
        if not record.level and source.level and source.level > 0 then record.level = source.level end
        if atlas.seedImportedStatistics then atlas.seedImportedStatistics(guid, source.statistics) end
    end
end

local methods = { NPC = true, BOSS = true, ENCOUNTER = true, ZONE = true }
local function successAttempts(source)
    if source.found ~= true or source.repeatable == true then return end
    local count = number(source.realAttempts)
    return count and count > 0 and count or nil
end

local function needsMultiple(definition)
    local required = type(definition) == "table" and number(definition.required)
    return required and required > 1 or false
end

local function matchesNPCs(values, expected)
    -- Older profiles can omit NPCs or cover only some eligible spawns.
    if values == nil or not expected then return true end
    local npcs = type(values) == "table" and values or { values }
    for _, value in pairs(npcs) do
        local npc, matched = identifier(tonumber(value)), false
        for _, allowed in ipairs(expected) do
            if npc == allowed then matched = true; break end
        end
        if not matched then return false end
    end
    return next(npcs) ~= nil
end

local function matchesVariant(source, definition, variant)
    variant = variant or definition
    if (variant.method or definition.method) ~= source.method then return false end
    if source.method == "NPC" then return matchesNPCs(source.npcs, variant.npcs or definition.npcs) end
    -- Older profiles omit the container list. When present, it identifies
    -- which openings produced the attempts and the recorded success.
    local items = variant.items or definition.items
    if source.method == "USE" and items and source.items ~= nil then
        local expected = idList(items)
        return expected ~= nil and idList(source.items) == expected
    end
    return true
end

local function matchesRewardCounter(source, definition)
    if type(definition) ~= "table" or definition.historical or definition.rarityIncompatible
        or definition.unverifiedEligibility or not number(source.itemId)
        or definition.item ~= source.itemId then return false end
    for _, variant in ipairs(definition.variants or { definition }) do
        if not variant.historical and matchesVariant(source, definition, variant) then return true end
    end
    return false
end

local function matchesQuantumCourser(source, reins)
    if source.type ~= "ITEM" or source.method ~= reins.method or source.spellId ~= nil
        or idList(source.encounters) ~= idList(reins.encounters)
        or (source.npcs ~= nil and idList(source.npcs) ~= idList(reins.npc))
        or type(source.instanceDifficulties) ~= "table" then return false end
    for mode in pairs(reins.difficulties) do
        if source.instanceDifficulties[mode] ~= true then return false end
    end
    for mode, enabled in pairs(source.instanceDifficulties) do
        if enabled and not reins.difficulties[mode] then return false end
    end
    return true
end

local function matchesBossCounter(source, id, reward, spellMount, mount)
    if not reward or reward.historical or reward.rarityIncompatible
        or source.type ~= "MOUNT" or source.itemId ~= reward.item
        or (source.spellId ~= nil and spellMount ~= mount) then return false end
    if source.statisticId ~= nil then
        -- Legacy raid mode IDs can differ even when both add-ons use the same statistics.
        local statistics = idList(atlas.killStatistics[id])
        return (source.method == "BOSS" or source.method == "NPC") and statistics and idList(source.statisticId) == statistics
    end
    local info = atlas.dropSourceInfo and atlas.dropSourceInfo[id]
    local modes = info and info.difficulties or reward.difficulties
    if type(source.instanceDifficulties) == "table" and modes then
        for mode, enabled in pairs(source.instanceDifficulties) do
            if enabled and not modes[mode] then return false end
        end
    end
    if source.method == "ENCOUNTER" then
        local chest = info and info.lootContainer
        local encounters = idList(reward.encounters or (chest and chest.encounter))
        return encounters and idList(source.encounters) == encounters
    end
    if source.method == "NPC" then
        local npcs = idList(reward.npcs or (info and info.npc))
        return npcs and idList(source.npcs) == npcs
    end
    return false
end

local function buildIndex(step)
    if atlas.ensureJournal then
        local _, ready = atlas.ensureJournal()
        if not ready then return end
    end
    local revision = atlas.journalSourceRevision
    -- Journal events can update the catalog while the import coroutine yields.
    local mounts = {}
    for i, mount in ipairs(atlas.mounts) do mounts[i] = mount end
    local processed, total = 0, #mounts
    for _ in pairs(atlas.attemptStages or {}) do total = total + 1 end
    local function nextEntry()
        processed = processed + 1
        if step then step(processed, total) end
    end
    if step then step(0, total, true) end
    local bySpell, byItem, known, names = {}, {}, {}, {}
    local getMountInfo = C_MountJournal and C_MountJournal.GetMountInfoByID
    for _, mount in ipairs(mounts) do
        known[mount.id] = mount
        -- Only the journal index populates journalName alongside its live spell.
        local spell = type(mount.journalName) == "string" and mount.journalName ~= "" and identifier(mount.spell)
        local journalName
        if not spell and getMountInfo then journalName, spell = getMountInfo(mount.id) end
        names[mount.id] = mount.journalName or mount.name
            or (not (issecretvalue and issecretvalue(journalName)) and type(journalName) == "string" and journalName or nil)
        if identifier(spell) then bySpell[spell] = mount end
        local loot = atlas.lootItems[mount.id]
        if loot and loot.basis == "drop" and number(loot.item) then byItem[loot.item] = mount end
        nextEntry()
    end
    local stagesByItem, stageOwners, relatedItems = {}, {}, {}
    local reins = atlas.quantumCourser
    if reins then
        for id, spell in pairs(reins.mounts) do
            if known[id] and bySpell[spell] == known[id] then
                stageOwners[reins.key] = stageOwners[reins.key] or {}
                stageOwners[reins.key][id] = true
            end
        end
    end
    for id, definitions in pairs(atlas.attemptStages or {}) do
        if known[id] then
            local reward = definitions.reward
            if reward and identifier(reward.item)
                and (reward.overall or reward.dreamseed or isTimeRiftMount(id) or isBossLootCounter(id)) then
                byItem[reward.item] = known[id]
            end
            local factions = atlas.rarityFactionRewardVariants(id)
            if factions then
                for _, variant in ipairs(factions) do byItem[variant.item] = known[id] end
            end
            for _, role in ipairs({ "reward", "item" }) do
                local definition = definitions[role]
                if definition and number(definition.item) then relatedItems[definition.item] = true end
                local stage = definition and atlas.stageAttemptDefinition and atlas.stageAttemptDefinition(definition.key)
                if stage and number(stage.item) and stage.method ~= "COLLECTION" then
                    local entries = stagesByItem[stage.item] or {}
                    stagesByItem[stage.item] = entries
                    local entry = entries[stage.key] or { definition = stage, role = role }
                    -- A shared stage uses its first definition. Preserve the
                    -- strictest requirement from every raw owning definition.
                    entry.multiple = entry.multiple or needsMultiple(stage) or needsMultiple(definition)
                    entries[stage.key] = entry
                    local owners = stageOwners[stage.key] or {}
                    stageOwners[stage.key] = owners; owners[id] = true
                end
            end
        end
        nextEntry()
    end
    return known, bySpell, byItem, stagesByItem, stageOwners, relatedItems, names, revision
end

local function sortedIDs(owners)
    local ids = {}
    for id in pairs(owners) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

local function matchesFactionReward(source, variants, itemID, spellMount, mount)
    if source.type ~= "MOUNT" or source.method ~= "NPC" or not itemID
        or (source.spellId ~= nil and spellMount ~= mount) then return false end
    for _, variant in ipairs(variants) do
        if variant.item == itemID and (source.npcs == nil or idList(source.npcs) == idList(variant.npcs)) then return true end
    end
    return false
end

local function collectCandidates(groups, known, bySpell, byItem, stagesByItem, stageOwners, relatedItems)
    local candidates, stageCandidates, foundAttempts, collections = {}, {}, {}, {}
    local islandHistory, riftHistory = {}, {}
    local skipped, skipReasons, skipEntries = 0, {}, {}
    local function skip(reason, name)
        skipped = skipped + 1
        skipReasons[reason] = (skipReasons[reason] or 0) + 1
        if #skipEntries < 50 then
            skipEntries[#skipEntries + 1] = { name = type(name) == "string" and name or nil, reason = reason }
        end
    end
    local function considerSource(source, group)
        local incoming = type(source) == "table" and number(source.attempts)
        incoming = incoming and incoming > 0 and incoming or nil
        local success = type(source) == "table" and successAttempts(source)
        if incoming or success then
            local itemID = identifier(source.itemId)
            local reins = atlas.quantumCourser
            if reins and itemID == reins.item then
                -- Finding the container establishes no particular mount acquisition.
                if group == "items" and incoming and stageOwners[reins.key] and matchesQuantumCourser(source, reins) then
                    stageCandidates[reins.key] = math.max(stageCandidates[reins.key] or 0, incoming)
                else skip("unit_mismatch", source.name) end
                return
            end
            local spellMount = bySpell[identifier(source.spellId)]
            local itemMount = byItem[itemID]
            -- An explicit mount spell must resolve, even if the item identifies a
            -- stage. ITEM rows can carry unrelated spells or a list of outcomes.
            if source.type == "MOUNT" and (source.spellId ~= nil and not spellMount
                or source.itemId ~= nil and not itemID) then
                return skip("unit_mismatch", source.name)
            end
            if source.type == "MOUNT" and spellMount and itemID then
                -- A prerequisite item can be shared by several mounts. Only an
                -- owner of that stage may supply a mount-specific counter.
                if itemMount and itemMount ~= spellMount then return skip("unit_mismatch", source.name) end
                for key in pairs(stagesByItem[itemID] or {}) do
                    if not stageOwners[key][spellMount.id] then return skip("unit_mismatch", source.name) end
                end
            end
            local strictlyMapped = itemMount and (atlas.rarityFactionRewardVariants(itemMount.id) or isTimeRiftMount(itemMount.id))
            local mount = strictlyMapped and itemMount or spellMount or itemMount
            if not mount and itemID and C_MountJournal and C_MountJournal.GetMountFromItem then
                local ok, id = pcall(C_MountJournal.GetMountFromItem, itemID)
                if ok then mount = known[identifier(id)] end
            end
            local loot = mount and atlas.lootItems[mount.id]
            local definitions = mount and atlas.attemptStages and atlas.attemptStages[mount.id]
            -- A cage/egg can use the mount's existing NPC counter. Its displayed
            -- loot basis is not the unit of the verified reward attempt.
            local reward = definitions and definitions.reward
            -- Rarity CE's OnDreamseedCacheOpened increments all seven rewards.
            -- Reject new totals and successes without hiding already imported history.
            if reward and reward.dreamseed then
                return skip("incompatible", mount.journalName or mount.name or source.name)
            end
            local factions = mount and atlas.rarityFactionRewardVariants(mount.id)
            local award = success and not needsMultiple(reward) and not (reward and reward.unverifiedEligibility)
                and not reviewedEncounter(reward)
            local collection = source.type == "MOUNT" and source.method == "COLLECTION"
            local itemSet = collection and definitions and collectionID(definitions.item)
            local encounters = reviewedEncounter(reward) and idList(reward.encounters)
            local estimate = incoming and encounters and source.type == "MOUNT"
                and source.method == "ENCOUNTER" and itemID == reward.item
                and idList(source.encounters) == encounters
            -- Rarity increments the same attempt total on ISLAND_COMPLETED and salvage use.
            local mixedIsland = incoming and mount and isIslandMount(mount.id) and reward
                and source.type == "MOUNT" and source.method == "USE" and itemID == reward.item
            local rift = mount and isTimeRiftMount(mount.id)
            local bossCounter = mount and isBossLootCounter(mount.id)
            local reason
            if not mount then reason = relatedItems[itemID] and "unit_mismatch" or "unmapped"
            elseif mixedIsland then islandHistory[mount.id] = math.max(islandHistory[mount.id] or 0, incoming)
            elseif rift then
                local items = reward and idList(reward.items)
                if incoming and items and source.type == "MOUNT" and source.method == "USE"
                    and itemID == reward.item and idList(source.items) == items
                    and (source.spellId == nil or spellMount == mount) then
                    riftHistory[mount.id] = math.max(riftHistory[mount.id] or 0, incoming)
                else reason = "incompatible" end
            elseif reviewedEncounter(reward) or reward and reward.unverifiedEligibility then
                if not estimate then reason = "unverified" end
            elseif bossCounter then
                if not incoming or not matchesBossCounter(source, mount.id, reward, spellMount, mount) then
                    reason = "unit_mismatch"
                elseif atlas.usesKillAPI(mount) then
                    candidates[mount.id] = math.max(candidates[mount.id] or 0, incoming)
                else
                    stageCandidates[reward.key] = math.max(stageCandidates[reward.key] or 0, incoming)
                    stageOwners[reward.key] = stageOwners[reward.key] or { [mount.id] = true }
                end
            elseif incompatibleCounter(mount.id) then reason = "incompatible"
            elseif factions then
                if not matchesFactionReward(source, factions, itemID, spellMount, mount) then reason = "unit_mismatch"
                elseif not incoming then reason = "unverified" end
            elseif collection then
                if not incoming or not itemSet or itemSet ~= idList(source.collectedItemId) then reason = "unit_mismatch" end
            elseif definitions and definitions.alternateReward then
                -- Match the upstream method to the existing stage key. The
                -- mount-wide import must not be shared by distinct routes.
                reason = matchesRewardCounter(source, reward) and "untracked" or "unit_mismatch"
            elseif mount.journalOnly and not atlas.usesKillAPI(mount) then reason = "untracked"
            elseif source.type ~= "MOUNT" or not methods[source.method] then reason = "unsupported"
            elseif loot and loot.basis == "drop" and (
                source.itemId ~= nil and loot.item and itemID ~= loot.item
                or reward and reward.method == "NPC" and not atlas.usesKillAPI(mount) and not matchesVariant(source, reward)
            ) then
                -- A conflicting source must not fall through to a stage or a successful roll.
                return skip("unit_mismatch", source.name)
            elseif loot and loot.basis ~= "drop" and not matchesRewardCounter(source, reward) then reason = "unit_mismatch"
            elseif not incoming and not award then reason = "multiple_items" end
            local accepted = not reason
            if accepted and not (mixedIsland or rift or (bossCounter and not estimate)) then
                if factions then
                    -- Both Rarity records teach the same spell, but each has its
                    -- own creature and item. Copies of one record share a counter.
                    local counts = candidates[mount.id] or {}
                    candidates[mount.id] = counts
                    counts[itemID] = math.max(counts[itemID] or 0, incoming)
                elseif collection then
                    -- These counts measure items held, including a historical maximum
                    -- for aggregate collections. A collection completion is not a drop.
                    local previous = collections[mount.id]
                    if not previous or incoming > previous.quantity then
                        collections[mount.id] = { items = itemSet, quantity = incoming }
                    end
                else
                    if incoming then candidates[mount.id] = math.max(candidates[mount.id] or 0, incoming) end
                    if award then
                        foundAttempts["mount:" .. mount.id] = { attempts = success,
                            counterKey = mount.id, owners = { [mount.id] = true } }
                    end
                end
            end
            local compatibleStageSource = not factions and not rift and not bossCounter
            for key, entry in pairs(compatibleStageSource and stagesByItem[itemID] or {}) do
                if not incompatibleCounter(key) and not isBossLootCounter(key)
                    and (source.type == "MOUNT" or (entry.role == "item" and source.type == "ITEM")) then
                    for _, variant in ipairs(entry.definition.variants or { entry.definition }) do
                        if matchesVariant(source, entry.definition, variant) then
                            if incoming then stageCandidates[key] = math.max(stageCandidates[key] or 0, incoming) end
                            if success and not entry.multiple then
                                foundAttempts[key] = { attempts = success, item = itemID,
                                    counterKey = key, owners = stageOwners[key],
                                    routeKey = entry.definition.requiresLootSource and key or nil }
                            end
                            accepted = accepted or incoming ~= nil or (success ~= nil and not entry.multiple)
                            if not accepted then reason = "multiple_items" end
                            break
                        end
                    end
                end
            end
            -- Rarity's items group also contains toys, pets and unrelated loot.
            -- Only report incompatible mount counters or known prerequisites.
            if not accepted and (source.type == "MOUNT" or mount or relatedItems[itemID]) then
                skip(reason, mount and mount.name or source.name)
            end
        end
    end
    for _, group in ipairs({ "mounts", "items" }) do
        local items = rawget(groups, group)
        for _, source in pairs(type(items) == "table" and items or {}) do considerSource(source, group) end
    end
    return candidates, stageCandidates, foundAttempts, collections, islandHistory, riftHistory, skipped, skipReasons, skipEntries
end

local function collectImport(checkpoint)
    if not activeProfile() then return end
    local known, bySpell, byItem, stagesByItem, stageOwners, relatedItems, names
    local revision
    repeat
        known, bySpell, byItem, stagesByItem, stageOwners, relatedItems, names, revision = buildIndex(checkpoint)
    until not known or revision == atlas.journalSourceRevision
    if not known then return end
    -- Capture the current profile after the last yield. Neither a profile
    -- switch nor an attempt during indexing can commit a stale snapshot.
    local profile, name = activeProfile()
    local groups = type(profile) == "table" and rawget(profile, "groups")
    if type(groups) ~= "table"
        or (type(rawget(groups, "mounts")) ~= "table" and type(rawget(groups, "items")) ~= "table") then return end
    local candidates, stages, awards, collections, islandHistory, riftHistory, skipped, reasons, details =
        collectCandidates(groups, known, bySpell, byItem, stagesByItem, stageOwners, relatedItems)
    return { profile = name, profileData = profile, snapshots = collectStatistics(rawget(profile, "accountWideStatistics")),
        known = known, names = names, candidates = candidates, stages = stages, stageOwners = stageOwners, awards = awards,
        collections = collections, islandHistory = islandHistory, riftHistory = riftHistory,
        skipped = skipped, skipReasons = reasons, skipEntries = details }
end

local function emptyResult(status)
    return { status = status, count = 0, updated = 0, unchanged = 0, skipped = 0,
        unattributed = 0, skipReasons = {}, skipEntries = {}, changes = {} }
end

local function stageDetails(id, key)
    local reins = atlas.quantumCourser
    if reins and key == reins.key then return reins.item, "item" end
    local definitions = atlas.attemptStages and atlas.attemptStages[id]
    if not definitions then return end
    for _, role in ipairs({ "reward", "item" }) do
        local definition = definitions[role]
        if definition and definition.key == key then return definition.item, role end
    end
end

local function recordChange(imported, id, changed, kind, before, after, key, item)
    local row = imported[id]
    if not changed then
        imported[id] = row or false
        return
    end
    if not row then
        row = { id = id, values = {} }
        imported[id] = row
    end
    local stageItem, role
    if key then stageItem, role = stageDetails(id, key) end
    local value = { kind = kind, before = before, after = after, key = key, item = item or stageItem, role = role }
    row.values[#row.values + 1] = value
    return value
end

local function beforeImport(statistic, previous)
    if statistic and statistic.changed then return statistic.beforeAttempts end
    return previous
end

local changeOrder = { reward = 1, island = 2, stage = 3, collection = 4, acquisition = 5, statistics = 6, coverage = 7 }

local function copyFields(source)
    local result = {}
    for key, value in pairs(type(source) == "table" and source or {}) do result[key] = value end
    return result
end

local function mergeFactionHistory(entry, incoming, localCounts, byItem)
    local replacement = copyFields(entry)
    local changed = false
    local histories = {}
    for item, history in pairs(type(replacement.factionHistory) == "table" and replacement.factionHistory or {}) do
        histories[item] = copyFields(history)
    end
    replacement.factionHistory = histories
    if type(replacement.deltaByGUID) == "table" then replacement.deltaByGUID = copyFields(replacement.deltaByGUID) end
    for item, count in pairs(incoming) do
        local history = histories[item] or {}
        local source = number(history.source) or 0
        if count > source then
            -- A higher snapshot can include new local kills of this creature.
            -- Keep the coverage for repeats and leave the other faction untouched.
            advanceOverlap(history, source, count, localCounts[item], byItem[item])
            changed = true
        end
        histories[item] = history
    end
    return replacement, changed
end

local function projectedStatistic(id, plan, raw)
    local snapshot = plan.statistics[id]
    local observation, samples
    if atlas.planRarityStatistic then observation, samples = atlas.planRarityStatistic(id, plan.snapshots, plan.statisticScan) end
    if snapshot then
        raw = (raw or 0) + snapshot.after - (snapshot.before or 0)
    end
    if observation then
        plan.observations[id], plan.samples[id] = observation, samples
        raw = (raw or 0) + observation.total - (observation.baseline or 0)
    end
    return raw, observation
end

local function mergeCounterHistory(entry, incoming, raw, observation, estimate)
    local compatible = type(entry) == "table" and (entry.encounterEstimate == true) == (estimate == true)
    local floor = compatible and number(entry.total)
    local increase = observation and observation.increase or 0
    local delta = floor and sumCounts(entry.deltaByGUID) + increase or 0
    local overlap = floor and number(entry.overlap) or 0
    local history = floor and floor + math.max(0, delta - overlap)
    local previous = history and math.max(number(raw) or 0, history) or raw
    if incoming <= (floor or previous or 0) then return nil, previous, previous end

    -- An unchanged source leaves all existing local attribution in place.
    -- A raised Rarity floor can cover part of the local growth without
    -- attributing that overlap to a specific character.
    local replacement = { total = incoming, source = incoming, deltaByGUID = {}, encounterEstimate = estimate or nil }
    if history and incoming < history then
        replacement = copyFields(entry)
        replacement.deltaByGUID = copyFields(entry.deltaByGUID)
        if increase > 0 then addImportedDelta(replacement, observation.guid, increase) end
        advanceOverlap(replacement, floor, incoming, delta, replacement.deltaByGUID)
        replacement.total = incoming
    end
    return replacement, previous, math.max(previous or 0, incoming)
end

local function prepareImport(checkpoint)
    local plan = collectImport(checkpoint)
    if not plan then return end
    local db = importData() or {}
    local entries = type(db.entries) == "table" and db.entries or {}
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local imported, replacements, collections, islandHistory, acquisitions, unattributed = {}, {}, {}, {}, {}, 0
    plan.replacements, plan.collectionPatch, plan.islandPatch, plan.acquisitionPatch = replacements, collections, islandHistory, acquisitions
    plan.observations, plan.samples, plan.statisticScan = {}, {}, {}
    local localInputs = { island = {}, rift = {}, reward = {}, collection = {}, stage = {} }
    plan.localInputs = localInputs

    -- Read the local counters in the same frame and keep proposed writes
    -- separate from the account tables, even for shared and inherited counters.
    local statistics = planStatistics(plan, type(characters) == "table" and characters or {})
    plan.statistics = statistics
    local function prepareSharedHistory(sources, savedImport, localAttempts, inputs, patch, changeKind)
        for id, incoming in pairs(sources) do
            local entry, source = savedImport(db, id)
            local raw, delta, baseline = localAttempts(plan.known[id], entry and entry.baseline, not entry or incoming > source)
            if entry then
                entry = copyFields(entry)
                entry.baseline = copyFields(entry.baseline)
            else
                entry = { source = source, baseline = baseline }
            end
            local overlap = number(entry.overlap) or 0
            local previous = sharedAttemptTotal(raw, source, delta, overlap)
            inputs[id] = { raw = raw, delta = delta }
            if incoming > source then
                -- Both add-ons can observe the same new attempts.
                advanceOverlap(entry, source, incoming, delta, baseline, entry.baseline)
            end
            patch[id] = entry
            local total = sharedAttemptTotal(raw, entry.source, delta, number(entry.overlap) or 0)
            local kind = total > previous and changeKind or "coverage"
            recordChange(imported, id, incoming > source, kind, previous, total)
        end
    end
    plan.riftPatch = {}
    prepareSharedHistory(plan.islandHistory, islandImport, atlas.localIslandAttempts, localInputs.island, islandHistory, "island")
    prepareSharedHistory(plan.riftHistory, riftImport, atlas.localRiftAttempts, localInputs.rift, plan.riftPatch, "reward")
    for id, incoming in pairs(plan.candidates) do
        local mount = plan.known[id]
        local _, _, reward = incompatibleCounter(id)
        local estimate = reviewedEncounter(reward)
        local raw = estimate and atlas.rawStageAttempts(reward.key) or atlas.rawKills(mount, true)
        local observation
        if not estimate and atlas.usesKillAPI(mount) and not isBossLootCounter(id) then
            raw, observation = projectedStatistic(id, plan, raw)
        end
        local previous, total, localCounts, coverage
        if type(incoming) == "table" then
            local byItem
            localCounts, byItem = factionLocalCounts(atlas.rarityFactionRewardVariants(id), true)
            previous = factionAttempts(entries[id], number(raw), localCounts)
            replacements[id], coverage = mergeFactionHistory(entries[id], incoming, localCounts, byItem)
            total = factionAttempts(replacements[id], number(raw), localCounts)
        else
            replacements[id], previous, total = mergeCounterHistory(entries[id], incoming, raw, observation, estimate)
            coverage = replacements[id] ~= nil and total == previous
        end
        localInputs.reward[id] = { raw = raw, previous = previous, localCounts = localCounts }
        if atlas.usesKillAPI(mount) and total > (raw or 0) then unattributed = unattributed + 1 end
        local kind = coverage and previous == total and "coverage" or "reward"
        local value = recordChange(imported, id, previous ~= total or coverage, kind, beforeImport(statistics[id], previous), total)
        if value and estimate then value.estimate = true end
    end
    for id, incoming in pairs(plan.collections) do
        local mount = plan.known[id]
        local quantity, baseline = atlas.rarityImportedCollection(mount)
        local raw, delta, current = atlas.rawItemCollection(mount, baseline, true)
        local previous = quantity and math.max(raw or 0, quantity + delta) or raw
        local total = previous
        localInputs.collection[id] = { raw = raw, delta = delta }
        -- Rarity's latest bag snapshot may already contain our new receipts.
        -- Rebase only when it raises the existing imported floor plus receipts.
        local changed = not quantity or incoming.quantity > quantity + delta
        if changed then
            collections[id] = { items = incoming.items, quantity = incoming.quantity, baseline = current }
            total = math.max(raw or 0, incoming.quantity)
        end
        local definition = atlas.attemptStages[id].item
        recordChange(imported, id, changed, "collection", previous, total, definition.key, definition.item)
    end
    for key, incoming in pairs(plan.stages) do
        local stage = { id = key }
        local raw, observation
        if atlas.usesKillAPI(stage) then
            raw, observation = projectedStatistic(key, plan, atlas.rawKills(stage, true))
        else
            raw = atlas.rawStageAttempts(key)
        end
        local replacement, previous, total = mergeCounterHistory(entries[key], incoming, raw, observation)
        localInputs.stage[key] = { raw = raw, previous = previous }
        local before, after = beforeImport(statistics[key], previous), total
        local reins = atlas.quantumCourser
        if reins and key == reins.key then
            -- The preview shows the same total as the card, including local Mythic+ openings.
            local chests = atlas.rawStageAttempts(reins.keystoneChest.key)
            localInputs.stage[key].chests = chests
            before, after = (before or 0) + chests, after + chests
        end
        local ids = sortedIDs(plan.stageOwners[key])
        if replacement then replacement.mountIDs, replacements[key] = ids, replacement end
        -- All cards still own the counter, but the report concerns one item.
        local reportIDs = reins and key == reins.key and { key } or ids
        local kind = previous ~= total and "stage" or "coverage"
        for _, id in ipairs(reportIDs) do
            recordChange(imported, id, replacement ~= nil, kind, before, after, key)
        end
    end
    for key, found in pairs(plan.awards) do
        local replacement, attempts
        if atlas.planRarityAcquisition then replacement, attempts = atlas.planRarityAcquisition(key, found) end
        acquisitions[key] = replacement
        local ids = sortedIDs(found.owners)
        for _, id in ipairs(ids) do
            recordChange(imported, id, attempts ~= nil, "acquisition", nil, attempts, key, found.item)
        end
        -- A confirmed award can survive a reset of Rarity's lifetime counter.
        -- Retain it in the summary without inventing a lifetime attempt total.
        if attempts and not entries[found.counterKey] and not replacements[found.counterKey] then
            replacements[found.counterKey] = { acquisitionOnly = true, mountIDs = ids }
        end
    end
    for key, snapshot in pairs(statistics) do
        local observation = plan.observations[key]
        local after = observation and snapshot.after + observation.total - (observation.baseline or 0) or snapshot.after
        if plan.known[key] then
            recordChange(imported, key, snapshot.changed, "statistics", snapshot.before, after, key)
        end
        for id in pairs(plan.stageOwners[key] or {}) do
            recordChange(imported, id, snapshot.changed, "statistics", snapshot.before, after, key)
        end
    end

    local result = emptyResult("empty")
    for _, row in pairs(imported) do
        if row then
            table.sort(row.values, function(a, b)
                if a.kind ~= b.kind then return changeOrder[a.kind] < changeOrder[b.kind] end
                return tostring(a.key or "") < tostring(b.key or "")
            end)
            row.name = plan.names[row.id]
            result.changes[#result.changes + 1] = row
        else
            result.unchanged = result.unchanged + 1
        end
    end
    table.sort(result.changes, function(a, b)
        if type(a.id) ~= type(b.id) then return type(a.id) == "number" end
        return a.id < b.id
    end)
    result.updated = #result.changes
    result.count = result.updated + result.unchanged
    if result.count > 0 then result.status = "imported" end
    result.profile = plan.profile
    result.skipped, result.unattributed = plan.skipped, unattributed
    result.skipReasons, result.skipEntries = plan.skipReasons, plan.skipEntries
    plan.result = result
    return plan
end

local function commitImport(plan)
    if not plan then return emptyResult("unavailable") end
    local result = plan.result
    result.time = GetServerTime()
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    local account = MountAtlasAccountDB
    if type(account.characters) ~= "table" then account.characters = {} end
    applyStatistics(plan.snapshots, account.characters)
    if next(plan.observations) then atlas.applyRarityStatistics(account.characters, plan.observations, plan.samples) end
    if next(plan.acquisitionPatch) then
        if type(account.acquisitionAttempts) ~= "table" then account.acquisitionAttempts = {} end
        for key, record in pairs(plan.acquisitionPatch) do
            record.time = result.time
            account.acquisitionAttempts[key] = record
        end
    end
    local db = importData() or {}
    if type(db.entries) ~= "table" then db.entries = {} end
    if type(db.collections) ~= "table" then db.collections = {} end
    if type(db.islandHistory) ~= "table" then db.islandHistory = {} end
    if type(db.riftHistory) ~= "table" then db.riftHistory = {} end
    for id, observation in pairs(plan.observations) do
        if observation.increase > 0 and not plan.replacements[id] then
            atlas.recordImportedStatistic(id, observation.guid, observation.increase)
        end
    end
    for key, entry in pairs(plan.replacements) do db.entries[key] = entry end
    for id, entry in pairs(plan.collectionPatch) do db.collections[id] = entry end
    for id, entry in pairs(plan.islandPatch) do db.islandHistory[id] = entry end
    for id, entry in pairs(plan.riftPatch) do db.riftHistory[id] = entry end
    db.time, db.profile, db.skipped, db.unattributed = result.time, result.profile, result.skipped, result.unattributed
    db.updated, db.unchanged = result.updated, result.unchanged
    db.status, db.count = result.status, result.count
    db.skipReasons, db.skipEntries = result.skipReasons, result.skipEntries
    db.changes = result.changes
    previousChanges, previousSummary = result.changes, result.changes
    account.rarityImport = db
    return result
end

local function refreshImportViews()
    if atlas.invalidateCatalogAttemptOrder then atlas.invalidateCatalogAttemptOrder() end
    if atlas.refreshDetails then atlas.refreshDetails() end
    if atlas.refreshAccountSettings then atlas.refreshAccountSettings() end
end

local importState, approval
function atlas.rarityImportProgress() return importState end

function atlas.cancelRarityImport()
    if importState then importState.running, importState.waiting = false, false end
    importState, approval = nil, nil
end

function atlas.clearRarityImport()
    atlas.cancelRarityImport()
    previousChanges, previousSummary = nil, nil
    if type(MountAtlasAccountDB) == "table" then
        local entries = importedEntries()
        local acquisitions = MountAtlasAccountDB.acquisitionAttempts
        for key, record in pairs(type(acquisitions) == "table" and acquisitions or {}) do
            if type(record) == "table" then
                if record.source == "rarity" then acquisitions[key] = nil
                elseif not record.source and entries then
                    local incompatible, id = incompatibleCounter(key)
                    -- Keep the original record without resurfacing a potentially mixed count.
                    if incompatible and (entries[key] or entries[id]) then record.source = "unverified" end
                end
            end
        end
        MountAtlasAccountDB.rarityImport = nil
    end
    -- Import deltas also live in the normal character counters. Keep those,
    -- and API snapshots whose history cannot be separated from native kills.
    refreshImportViews()
    return true
end

local function sameValues(left, right)
    if left == right then return true end
    if type(left) ~= "table" or type(right) ~= "table" then return false end
    for key, value in pairs(left) do
        if not sameValues(value, right[key]) then return false end
    end
    for key in pairs(right) do
        if left[key] == nil then return false end
    end
    return true
end

local function planValues(plan)
    return { result = plan.result, candidates = plan.candidates, stages = plan.stages, awards = plan.awards,
        collections = plan.collections, islands = plan.islandHistory, rifts = plan.riftHistory, snapshots = plan.snapshots,
        replacements = plan.replacements, collectionPatch = plan.collectionPatch, islandPatch = plan.islandPatch,
        riftPatch = plan.riftPatch, acquisitionPatch = plan.acquisitionPatch,
        localInputs = plan.localInputs, observations = plan.observations }
end

local function runImport(onProgress, confirmation)
    if importState and importState.running then return false end
    local state = { running = true, processed = 0, total = 0, confirming = confirmation ~= nil }
    importState, approval = state, nil
    local operations = 0
    local worker = coroutine.create(function()
        local plan = prepareImport(function(processed, total, force)
            state.processed, state.total = processed, total
            operations = operations + 1
            if force or operations >= 64 then
                operations = 0
                coroutine.yield()
            end
        end)
        if not plan then return emptyResult("unavailable") end
        local values = planValues(plan)
        if confirmation and confirmation.profile == plan.profileData and sameValues(confirmation.values, values) then
            return commitImport(plan), plan.observations
        end
        if plan.result.updated > 0 then approval = { profile = plan.profileData, values = values } end
        state.preview, state.changed = plan.result, confirmation ~= nil
    end)
    local function notify()
        if onProgress then
            local ok, err = pcall(onProgress, state)
            if not ok then state.callbackError = err end
        end
    end
    local waits = 0
    local function resume()
        if importState ~= state or not state.running then return end
        -- Rarity can count at LOOT_READY while the local name fallback still
        -- awaits LOOT_CLOSED. Check every resume, including mid-index opens.
        -- The final resume reads the active profile and all local counters.
        if confirmation and atlas.hasPendingNodeLoot and atlas.hasPendingNodeLoot() then
            if waits >= 60 then
                -- A lost close event must neither commit stale data nor lock the dialog.
                state.running, state.waiting, state.result = false, false, emptyResult("error")
                notify()
                return
            end
            waits = waits + 1
            if not state.waiting then
                state.waiting = true
                notify()
            end
            C_Timer.After(.5, resume)
            return
        end
        state.waiting = false
        local ok, result, observations = coroutine.resume(worker)
        if not ok then
            state.running = false
            state.error = result
            state.result = emptyResult("error")
        elseif coroutine.status(worker) == "dead" then
            state.running, state.result = false, result
        end
        notify()
        if importState ~= state then return end
        if state.running then
            C_Timer.After(0, resume)
        elseif observations then
            if next(observations) then atlas.notifyRarityStatistics(observations) end
            refreshImportViews()
        end
    end
    resume()
    return true
end

function atlas.startRarityImport(onProgress)
    return runImport(onProgress)
end

function atlas.confirmRarityImport(onProgress)
    if not approval then return false end
    return runImport(onProgress, approval)
end
