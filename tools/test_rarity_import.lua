-- Run from the repository root: lua5.1 tools/test_rarity_import.lua
assert(_VERSION == "Lua 5.1", "This test requires Lua 5.1")

local function equal(actual, expected, scenario)
    assert(actual == expected, ("%s: expected %s, got %s"):format(scenario, tostring(expected), tostring(actual)))
end

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, entry in pairs(value) do result[key] = copy(entry) end
    return result
end

local function same(left, right)
    if type(left) ~= "table" or type(right) ~= "table" then return left == right end
    for key, value in pairs(left) do if not same(value, right[key]) then return false end end
    for key in pairs(right) do if left[key] == nil then return false end end
    return true
end

local function change(result, id, kind, before, after, key)
    equal(#result.changes, result.updated, "one row per updated reward")
    for _, row in ipairs(result.changes) do
        if row.id == id then
            for _, value in ipairs(row.values) do
                if value.kind == kind and value.key == key then
                    equal(value.before, before, "change before import for " .. id .. " (" .. kind .. ")")
                    equal(value.after, after, "change after import for " .. id .. " (" .. kind .. ")")
                    return value, row
                end
            end
        end
    end
    error("missing change for " .. id .. " (" .. kind .. ")")
end

local player, offline = "Player-current", "Player-offline"
local time, timers = 1000, {}
local trackingEvents, stageEvent, dreamseedEvent, lootSource = {}
local availableItems = {}
function GetTime() return time end
function GetServerTime() return time end
function GetRealmName() return "Realm" end
function UnitName() return "Tester" end
function UnitGUID() return player end
function GetStatistic(id) if id == 504 then return "4" end end
function GetNumLootItems() return lootSource and 1 or 0 end
function GetLootSourceInfo() return lootSource, 1 end
function RequestRaidInfo() end
function CreateFrame()
    return { SetScript = function(self, _, handler) stageEvent = function(...) handler(self, ...) end end,
        RegisterEvent = function() end, RegisterUnitEvent = function() end, UnregisterEvent = function() end }
end
C_Timer = { After = function(delay, callback) timers[#timers + 1] = { delay = delay, callback = callback } end }
C_DateAndTime = { GetSecondsUntilDailyReset = function() return 3600 end }
C_Item = { GetItemCount = function(id, bank, uses, reagentBank, accountBank)
    if bank and not uses and reagentBank and accountBank then return availableItems[id] end
end }
LOOT_ITEM_SELF = "You receive loot: %s."
LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %1$s ×%2$d."
LOOT_ITEM_PUSHED_SELF = "You receive item: %s."
local cageSpells = { [611] = 171619, [622] = 171630, [643] = 171837 }
local rareSpells = { [1372] = 332478, [1373] = 332480, [1229] = 291492, [2708] = 1253927 }
local reportedSpells = { [304] = 63796, [1507] = 354358, [2176] = 447213 }
local eggSpells = { [538] = 138641, [539] = 138642, [540] = 138643 }
local islandSpells = { [993] = 254811, [1169] = 278979, [1175] = 279466, [1176] = 279467, [1178] = 279469,
    [1209] = 288712, [1211] = 288720, [1212] = 288721, [1213] = 288722 }
C_MountJournal = { GetMountInfoByID = function(id)
    return "Mount " .. id, rareSpells[id] or cageSpells[id] or reportedSpells[id] or eggSpells[id] or islandSpells[id] or 100 + id
end }

local function nextTimer()
    local timer = table.remove(timers, 1)
    timer.callback()
    return timer.delay
end
local function drain()
    while #timers > 0 do nextTimer() end
end

local rare = { id = 1, name = "Rare", countKey = "rare" }
local stage = { key = "stage:shared", item = 702, method = "ENCOUNTER", encounters = { 902 } }
local incompatible = { key = "mount:3", item = 703, method = "ENCOUNTER",
    encounters = { 903 }, rarityIncompatible = true }
local mechsuit = { key = "item:226683", item = 226683, method = "BOSS", statisticId = { 40722 } }
local atlas = {
    mounts = { rare, { id = 2, journalOnly = true }, { id = 3, name = "Incompatible" },
        { id = 4 }, { id = 5 }, { id = 6 }, { id = 7, journalOnly = true }, { id = 2119, journalOnly = true } },
    attemptStages = { [2] = { item = stage }, [3] = { reward = incompatible }, [7] = { item = stage },
        [2119] = { item = mechsuit } },
    killStatistics = { [4] = { 504 }, [6] = { 506, 507 } },
    lootItems = {},
    lootByNPC = {},
    lootFrequencies = {},
    addTranslations = function() end,
    RegisterEvent = function(_, event, handler) trackingEvents[event] = handler end,
}
local cageMounts, catalog = {}, {}
dofile("tools/test_locale_fixture.lua")(catalog)
dofile("tools/test_locale_fixture.lua")(atlas)
for _, file in ipairs({ "Data/Rares.lua", "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua" }) do
    assert(loadfile(file))("PawAtlas", catalog)
end
for _, mount in ipairs(catalog.rares) do
    local id = mount.id
    if cageSpells[id] or rareSpells[id] then
        if cageSpells[id] then cageMounts[#cageMounts + 1] = mount end
        atlas.mounts[#atlas.mounts + 1] = mount
        atlas.lootItems[id] = catalog.lootItems[id]
        atlas.attemptStages[id] = catalog.attemptStages[id]
        atlas.lootFrequencies[id] = catalog.lootFrequencies[id]
        for _, npc in ipairs(mount.npcs) do
            atlas.lootByNPC[npc] = atlas.lootByNPC[npc] or {}
            table.insert(atlas.lootByNPC[npc], mount)
        end
    end
end
local reportedMounts = {}
for id in pairs(reportedSpells) do
    local definitions = catalog.attemptStages[id]
    local mount = { id = id, name = definitions.reward.name, journalOnly = id ~= 2176 }
    reportedMounts[id] = mount
    atlas.mounts[#atlas.mounts + 1] = mount
    atlas.lootItems[id] = catalog.lootItems[id]
    atlas.attemptStages[id] = definitions
end
for _, id in ipairs({ 488, 624, 765, 1389, 1438 }) do
    atlas.mounts[#atlas.mounts + 1] = { id = id, journalOnly = true }
    atlas.attemptStages[id] = catalog.attemptStages[id]
end
atlas.mounts[#atlas.mounts + 1] = { id = 16, journalOnly = true, journalName = catalog.englishNames[16], spell = 3363 }
atlas.attemptStages[16], atlas.lootItems[16] = catalog.attemptStages[16], catalog.lootItems[16]
atlas.mounts[#atlas.mounts + 1] = { id = 312, journalOnly = true, journalName = "Sea Turtle", spell = 64731 }
atlas.attemptStages[312] = catalog.attemptStages[312]
atlas.islandSalvageMounts = catalog.islandSalvageMounts
for id in pairs(atlas.islandSalvageMounts) do
    atlas.mounts[#atlas.mounts + 1] = { id = id, journalOnly = true }
    atlas.attemptStages[id] = catalog.attemptStages[id]
    atlas.lootItems[id] = catalog.lootItems[id]
end
local eggMounts = {}
for _, id in ipairs({ 538, 539, 540 }) do
    local mount = { id = id, journalOnly = true }
    eggMounts[#eggMounts + 1] = mount
    atlas.mounts[#atlas.mounts + 1] = mount
    atlas.attemptStages[id] = catalog.attemptStages[id]
end
local eventSpells = { [769] = 191314, [781] = 201098, [1735] = 408651, [2328] = 472479, [3172] = 1321944 }
local eventMounts = {}
for id in pairs(eventSpells) do
    local mount = { id = id, journalOnly = true, journalSourceRaw = "World Event: Event" }
    eventMounts[id] = mount
    atlas.mounts[#atlas.mounts + 1] = mount
    atlas.attemptStages[id] = catalog.attemptStages[id]
end
local ascendedID, ascendedKey = 1426, "mount:1426"
local ascended = { id = ascendedID, name = "Ascended Skymane", npcs = { 170832, 170833, 170834, 170835, 170836 } }
atlas.mounts[#atlas.mounts + 1] = ascended
atlas.attemptStages[ascendedID], atlas.lootItems[ascendedID] = catalog.attemptStages[ascendedID], catalog.lootItems[ascendedID]
atlas.attemptSpells = catalog.attemptSpells
atlas.dreamseedPlants = catalog.dreamseedPlants
local dreamSpells = { [1808] = 423871, [1810] = 423877, [1815] = 424476, [1816] = 424479,
    [1817] = 424482, [1833] = 426955, [1835] = 427043 }
for id, spell in pairs(dreamSpells) do
    local definitions = catalog.attemptStages[id]
    atlas.mounts[#atlas.mounts + 1] = { id = id, journalOnly = true, journalName = definitions.reward.name, spell = spell }
    atlas.attemptStages[id] = definitions
end
for id = 20, 100 do atlas.mounts[#atlas.mounts + 1] = { id = id } end
local azure, northWind = { id = 246, journalOnly = true }, { id = 395, journalOnly = true }
atlas.dropSourceInfo = catalog.dropSourceInfo
atlas.challengeLootContainers = catalog.challengeLootContainers
for _, mount in ipairs({ azure, northWind }) do
    local id = mount.id
    local source = catalog.dropSourceInfo[id]
    mount.journalName, mount.spell = source.englishBoss, source.spell
    atlas.mounts[#atlas.mounts + 1] = mount
    atlas.attemptStages[id] = catalog.attemptStages[id]
    atlas.killStatistics[id] = catalog.killStatistics[id]
end
for _, file in ipairs({ "Core/Tracking.lua", "Core/Dreamseed.lua", "Core/AttemptStages.lua", "Core/RarityImport.lua" }) do
    assert(loadfile(file))("PawAtlas", atlas)
    if file == "Core/Dreamseed.lua" then dreamseedEvent = stageEvent end
end
MountAtlasDB = { kills = { rare = 2 } }
MountAtlasAccountDB = { characters = { [player] = { stageAttempts = { [stage.key] = 1 } } } }
atlas.initializeTracking()
atlas.initializeAttemptStages()

local alpha = { groups = {
    mounts = {
        { type = "MOUNT", method = "NPC", spellId = 101, attempts = 8, lastAttempts = 90 },
        { type = "MOUNT", method = "NPC", spellId = 101, attempts = 5 },
        { type = "MOUNT", method = "ENCOUNTER", spellId = 103, itemId = 703, attempts = 40, name = "Wrong unit" },
        { type = "MOUNT", method = "BOSS", spellId = 104, attempts = 18 },
        { type = "MOUNT", method = "NPC", spellId = 105, found = true, realAttempts = 3 },
    },
    items = {
        { type = "ITEM", method = "ENCOUNTER", itemId = 702, attempts = 10 },
        { type = "ITEM", method = "NPC", itemId = 999, attempts = 1000 },
    },
}, accountWideStatistics = {
    [offline] = { statistics = { [504] = 12, [506] = 5 } },
} }
local beta = { groups = { mounts = {
    { type = "MOUNT", method = "NPC", spellId = 101, attempts = 4 },
} } }
RarityDB = { profileKeys = { ["Tester - Realm"] = "Alpha" }, profiles = { Alpha = alpha, Beta = beta } }

equal(atlas.kills({ id = 4 }), 4, "current character statistics were observed before importing")
local accountBefore, characterBefore, rarityBefore = copy(MountAtlasAccountDB), copy(MountAtlasDB), copy(RarityDB)
assert(atlas.startRarityImport())
assert(not atlas.startRarityImport(), "second concurrent import started")
nextTimer()
assert(atlas.rarityImportProgress().running, "index should yield before applying")
atlas.cancelRarityImport()
drain()
assert(same(accountBefore, MountAtlasAccountDB) and same(characterBefore, MountAtlasDB),
    "cancelled preparation changed PawAtlas saved data")
assert(same(rarityBefore, RarityDB), "cancelled preparation changed Rarity saved data")

local getMountInfo = C_MountJournal.GetMountInfoByID
C_MountJournal.GetMountInfoByID = function() error("test journal failure") end
assert(atlas.startRarityImport())
drain()
equal(atlas.rarityImportProgress().result.status, "error", "preparation failure status")
assert(same(accountBefore, MountAtlasAccountDB) and same(characterBefore, MountAtlasDB),
    "failed preparation changed PawAtlas saved data")
C_MountJournal.GetMountInfoByID = getMountInfo

local function run()
    assert(atlas.startRarityImport())
    drain()
    local state = atlas.rarityImportProgress()
    assert(not state.error, state.error)
    if state.preview then
        local preview = state.preview
        if preview.updated == 0 then
            assert(not atlas.confirmRarityImport(), "a no-change preview cannot be committed")
            return preview
        end
        assert(atlas.confirmRarityImport())
        drain()
        state = atlas.rarityImportProgress()
        assert(not state.error, state.error)
        assert(not state.changed, "unchanged inputs require only one confirmation")
        assert(same(state.result.changes, preview.changes), "confirmed changes match the preview")
    end
    return state.result
end

do
    assert(atlas.startRarityImport())
    drain()
    local preview = assert(atlas.rarityImportProgress().preview)
    equal(preview.updated, 5, "preview includes every updated mount")
    equal(preview.unchanged, 0, "preview includes unchanged count")
    equal(preview.skipped, 1, "preview includes skipped count")
    local _, mount = change(preview, 1, "reward", 2, 8)
    equal(mount.name, "Rare", "preview includes the mount name")
    change(preview, 2, "stage", 1, 10, stage.key)
    change(preview, 4, "statistics", 4, 16, 4)
    change(preview, 5, "acquisition", nil, 3, "mount:5")
    assert(same(accountBefore, MountAtlasAccountDB) and same(characterBefore, MountAtlasDB),
        "completed preview changed PawAtlas saved data")
    assert(same(rarityBefore, RarityDB), "completed preview changed Rarity saved data")
    equal(atlas.kills(rare), 2, "completed preview changed the active attempt count")

    alpha.groups.mounts[1].attempts = 9
    assert(atlas.confirmRarityImport())
    drain()
    local revised = atlas.rarityImportProgress()
    assert(revised.changed and not revised.result, "Rarity changes require a second approval")
    change(revised.preview, 1, "reward", 2, 9)

    local getStatistic = GetStatistic
    GetStatistic = function(id) if id == 504 then return "5" end end
    assert(atlas.confirmRarityImport())
    drain()
    revised = atlas.rarityImportProgress()
    assert(revised.changed and not revised.result, "a new live statistic requires a second approval")
    assert(same(accountBefore, MountAtlasAccountDB) and same(characterBefore, MountAtlasDB),
        "revalidating changed input changed PawAtlas saved data")
    change(revised.preview, 4, "statistics", 4, 17, 4)
    GetStatistic = getStatistic

    local kills = MountAtlasAccountDB.characters[player].kills
    kills.rare = 3
    assert(atlas.confirmRarityImport())
    drain()
    revised = atlas.rarityImportProgress()
    assert(revised.changed and not revised.result, "a new local attempt requires a second approval")
    change(revised.preview, 1, "reward", 3, 9)
    kills.rare = 2

    RarityDB.profileKeys["Tester - Realm"] = "Beta"
    assert(atlas.confirmRarityImport())
    drain()
    revised = atlas.rarityImportProgress()
    assert(revised.changed and not revised.result, "a profile switch requires a second approval")
    equal(revised.preview.profile, "Beta", "the changed preview uses the active profile")
    atlas.cancelRarityImport()
    assert(not atlas.confirmRarityImport(), "a cancelled preview cannot be committed")
    RarityDB.profileKeys["Tester - Realm"] = "Alpha"
    alpha.groups.mounts[1].attempts = 8
end

local first = run()
equal(first.status, "imported", "initial import status")
equal(first.updated, 5, "unique updates including both stage owners, snapshot and award")
equal(first.unchanged, 0, "initial unchanged mounts")
equal(first.skipped, 1, "only relevant incompatibilities counted")
equal(first.skipEntries[1].name, "Incompatible", "skipped mount display name")
equal(first.skipEntries[1].reason, "incompatible", "skip reason")
equal(atlas.kills(rare), 8, "duplicate Rarity records use the larger lifetime count")
equal(atlas.withImportedAttempts({ id = stage.key }, atlas.rawStageAttempts(stage.key)), 10, "shared stage total")
equal(atlas.rawKills({ id = 4 }), 16, "current and offline game-stat snapshots")
equal(atlas.kills({ id = 4 }), 18, "the same mount can import additional unassigned history")
equal(atlas.rawKills({ id = 6 }), nil, "incomplete game-stat snapshot remains unknown")
equal(atlas.acquisitionAttempts("mount:5").attempts, 3, "frozen award count")
change(first, 1, "reward", 2, 8)
local prerequisite = change(first, 2, "stage", 1, 10, stage.key)
equal(prerequisite.item, stage.item, "attempt source includes its item")
equal(prerequisite.role, "item", "attempt source is a prerequisite")
change(first, 7, "stage", 1, 10, stage.key)
local _, statisticMount = change(first, 4, "statistics", 4, 16, 4)
change(first, 4, "reward", 4, 18)
equal(#statisticMount.values, 2, "statistics and lifetime history share one mount row")
change(first, 5, "acquisition", nil, 3, "mount:5")
equal(atlas.rarityImportSummary().profile, "Alpha", "stored profile")
equal(atlas.rarityImportSummary().time, time, "stored import date")
assert(same(atlas.rarityImportSummary().changes, first.changes), "the complete import details are saved")
assert(same(rarityBefore, RarityDB), "import changed Rarity saved data")

local again = run()
equal(again.updated, 0, "same snapshot has no updates")
equal(again.unchanged, 5, "same snapshot matches all previous mounts")
assert(same(atlas.rarityImportSummary().changes, first.changes), "a no-change preview preserves the last completed import")
assert(atlas.startRarityImport())
local character = MountAtlasAccountDB.characters[player]
character.kills.rare = character.kills.rare + 1
atlas.recordImportedAttempt(rare, player)
RarityDB.profileKeys["Tester - Realm"] = "Beta"
drain()
local switched = atlas.rarityImportProgress().preview
equal(switched.profile, "Beta", "profile switch during indexing uses the active profile")
equal(switched.count, 1, "different profiles are not combined")
equal(switched.updated, 0, "smaller Rarity counter leaves existing history intact")
equal(atlas.kills(rare), 9, "new attempt survives reimport without double counting")

Rarity = { db = { profile = beta, GetCurrentProfile = function() return "Runtime profile" end } }
beta.groups.mounts[1].attempts = 14
local localAward = atlas.rememberAcquisition("mount:6", 7)
beta.groups.mounts[2] = { type = "MOUNT", method = "NPC", spellId = 106, found = true, realAttempts = 10 }
local larger = run()
equal(larger.profile, "Runtime profile", "runtime profile is preferred")
equal(larger.updated, 1, "existing award does not count as an update")
equal(larger.unchanged, 1, "existing award is preserved")
equal(atlas.kills(rare), 14, "larger compatible Rarity count increases the total")
change(larger, 1, "reward", 9, 14)
do
    local expected = copy(atlas.rarityImportSummary())
    MountAtlasAccountDB.rarityImport = copy(MountAtlasAccountDB.rarityImport)
    assert(loadfile("Core/RarityImport.lua"))("PawAtlas", atlas)
    assert(same(atlas.rarityImportSummary(), expected), "reloading restores the last completed import details")

    local saved = MountAtlasAccountDB.rarityImport
    local details = saved.changes
    saved.changes = nil
    equal(atlas.rarityImportSummary().changes, nil, "old saves have no reconstructed changes")
    equal(atlas.rarityImportSummary().updated, expected.updated, "old saves keep their import totals")
    saved.changes = details

    Rarity.db.profile = { groups = {} }
    equal(run().status, "unavailable", "the profile can become unavailable after an import")
    Rarity.db.profile = beta
    assert(same(atlas.rarityImportSummary(), expected), "an unavailable import preserves the last completed details")

    assert(atlas.startRarityImport())
    atlas.cancelRarityImport()
    drain()
    assert(same(atlas.rarityImportSummary(), expected), "a cancelled import preserves the last completed details")

    C_MountJournal.GetMountInfoByID = function() error("test journal failure") end
    assert(atlas.startRarityImport())
    drain()
    C_MountJournal.GetMountInfoByID = getMountInfo
    equal(atlas.rarityImportProgress().result.status, "error", "a later import can fail during preparation")
    assert(same(atlas.rarityImportSummary(), expected), "a failed import preserves the last completed details")
end
assert(atlas.clearRarityImport())
equal(atlas.kills(rare), 3, "clear keeps locally recorded attempts")
equal(atlas.rawStageAttempts(stage.key), 1, "clear keeps locally recorded stage attempts")
equal(atlas.rawKills({ id = 4 }), 16, "clear retains merged game-stat snapshots")
equal(atlas.acquisitionAttempts("mount:5"), nil, "clear removes Rarity-only award")
equal(atlas.acquisitionAttempts("mount:6"), localAward, "clear preserves PawAtlas award")
equal(atlas.rarityImportSummary().time, nil, "clear removes import metadata")
equal(atlas.rarityImportSummary().changes, nil, "clear removes the last import details")

Rarity.db.profile = { groups = { items = {} }, accountWideStatistics = { [offline] = { statistics = { [40722] = 6 } } } }
local stageOnly = run()
equal(stageOnly.status, "imported", "stats-only stage snapshot is importable")
equal(stageOnly.updated, 1, "stats-only prerequisite updates its owning mount")
equal(atlas.rawStageAttempts(mechsuit.key), 6, "stats-only prerequisite attempt total")
equal(change(stageOnly, 2119, "statistics", nil, 6, mechsuit.key).item, mechsuit.item,
    "a statistic can be associated with a prerequisite item")
stageOnly = run()
equal(stageOnly.updated, 0, "reimporting the prerequisite snapshot does not update the mount")
equal(stageOnly.unchanged, 1, "reimporting the prerequisite snapshot still matches the mount")

Rarity.db.profile = beta
local lastSuccessfulImport = copy(atlas.rarityImportSummary())
beta.groups.mounts = {}
for id = 1, 51 do
    beta.groups.mounts[id] = { type = "MOUNT", method = "NPC", attempts = 1, name = "Unknown " .. id }
end
beta.groups.mounts[1].spellId = 101.9
local empty = run()
equal(empty.status, "empty", "unmatched sources produce empty status")
equal(empty.skipped, 51, "every incompatible source is counted")
equal(#empty.skipEntries, 50, "saved skip details are bounded")
equal(atlas.kills(rare), 3, "fractional spell ID does not match the mount")
assert(same(atlas.rarityImportSummary(), lastSuccessfulImport), "an empty preview preserves the last completed import")

do
    local mounts = {}
    for id = 20, 100 do mounts[id] = { type = "MOUNT", method = "NPC", spellId = 100 + id, attempts = 2 } end
    Rarity.db.profile = { groups = { mounts = mounts } }
    local many = run()
    equal(many.updated, 81, "import more than 50 changed mounts")
    for index, row in ipairs(many.changes) do equal(row.id, index + 19, "unique stable mount order") end
    change(many, 100, "reward", 0, 2)
    equal(#atlas.rarityImportSummary().changes, 81, "saved changes include every updated mount")
end

do
    local rows = {
        { type = "MOUNT", method = "NPC", spellId = 332480, itemId = 182085, npcs = { 162819 },
            attempts = 42, found = true, realAttempts = 34 },
        { type = "MOUNT", method = "NPC", spellId = 332480, itemId = 999999, attempts = 43 },
        { type = "MOUNT", method = "ZONE", spellId = 332480, itemId = 182084, attempts = 44 },
        { type = "MOUNT", method = "NPC", spellId = 332480, itemId = 182084, npcs = { 162819 }, attempts = 45 },
        { type = "MOUNT", method = "NPC", spellId = 332480, attempts = 7 },
        { type = "MOUNT", method = "NPC", itemId = 182085, attempts = 8 },
        { type = "MOUNT", method = "NPC", itemId = 168823, npcs = { 151934 }, attempts = 9 },
    }
    Rarity.db.profile = { groups = { mounts = rows } }
    local imported = run()
    equal(imported.skipReasons.unit_mismatch, 4, "conflicting reward, method or NPC cannot import a rare attempt")
    change(imported, 1373, "reward", 0, 7)
    change(imported, 1372, "reward", 0, 8)
    change(imported, 1229, "reward", 0, 9)
    equal(atlas.acquisitionAttempts("mount:1373"), nil, "another reward cannot set Gorespine's successful roll")
    equal(atlas.acquisitionAttempts("mount:1372"), nil, "a conflicting spell cannot set the item's successful roll")

    local gorespine = { type = "MOUNT", method = "NPC", itemId = 182084, npcs = { 162690 },
        attempts = 88, found = true, realAttempts = 85 }
    Rarity.db.profile.groups.mounts = { gorespine }
    for _, spell in ipairs({ 332480.1, 999999 }) do
        gorespine.spellId = spell
        equal(run().skipReasons.unit_mismatch, 1, "an invalid or unrelated spell cannot fall back to the reward item")
    end
    gorespine.spellId = 332480
    C_MountJournal.GetMountInfoByID = nil
    equal(run().skipReasons.unit_mismatch, 1, "an explicit spell cannot be verified without a journal identity")
    equal(atlas.kills({ id = 1373 }), 7, "an unverifiable spell preserves prior history")
    equal(atlas.acquisitionAttempts("mount:1373"), nil, "an unverifiable spell cannot establish success")
    gorespine.spellId, gorespine.found, gorespine.attempts = nil, nil, 7
    equal(run().unchanged, 1, "a profile without a spell can still use the verified item")
    C_MountJournal.GetMountInfoByID = getMountInfo

    -- Rarity CE v0.4.2 adds 246735 to the 15 eligible Harandar rares.
    local petalwing = { type = "MOUNT", method = "NPC", spellId = 1253927, itemId = 252012,
        npcs = copy(catalog.attemptStages[2708].reward.npcs), attempts = 29 }
    Rarity.db.profile = { groups = { mounts = { petalwing } } }
    change(run(), 2708, "reward", 0, 29)
    table.insert(petalwing.npcs, 246735)
    petalwing.attempts = 48
    equal(run().skipReasons.unit_mismatch, 1, "a mixed NPC list cannot replace a known reward counter")
    equal(atlas.kills({ id = 2708 }), 29, "a skipped import preserves the previous total")
end

do
    Rarity.db.profile = { groups = { mounts = {
        { type = "MOUNT", method = "FISHING", spellId = 3363, itemId = 268730, attempts = 51 },
        { type = "MOUNT", method = "FISHING", spellId = 332480, itemId = 268730, attempts = 150,
            found = true, realAttempts = 149 },
        { type = "MOUNT", method = "NPC", spellId = 138643, itemId = 94295, npcs = { 69983 }, attempts = 8 },
    } } }
    local imported = run()
    equal(imported.skipReasons.unit_mismatch, 1, "a foreign mount spell cannot update a prerequisite")
    change(imported, 16, "stage", 0, 51, "item:268730")
    equal(atlas.acquisitionAttempts("item:268730"), nil, "the foreign spell cannot establish item success")
    for _, mount in ipairs(eggMounts) do
        change(imported, mount.id, "stage", 0, 8, "item:94295")
    end
end

equal(#cageMounts, 3, "all three Rattling Iron Cage mounts are available")
local cageHistory = { [611] = 18, [622] = 24, [643] = 31 }
local cageProfile = { groups = { mounts = {} } }
for _, mount in ipairs(cageMounts) do
    local reward = atlas.attemptStages[mount.id].reward
    table.insert(cageProfile.groups.mounts, { type = "MOUNT", method = "NPC", spellId = cageSpells[mount.id],
        itemId = reward.item, attempts = cageHistory[mount.id] })
end
Rarity.db.profile = cageProfile
local function checkCageAttempts(extra)
    for _, mount in ipairs(cageMounts) do
        local attempts = cageHistory[mount.id] + extra
        equal(atlas.kills(mount), attempts, "imported cage mount kills " .. mount.id)
        local rate, _, rewardAttempts = atlas.dropProbability(mount)
        equal(rate, 1 / 30, "mount chance per eligible kill " .. mount.id)
        equal(rewardAttempts, attempts, "reward probability uses imported kills " .. mount.id)
        local progress = atlas.itemAttemptProgress(mount)
        equal(progress.item, 128025, "separate cage item " .. mount.id)
        equal(progress.attempts, attempts, "cage probability reuses the same kills " .. mount.id)
        equal(progress.perAttempt, 1 / 10, "cage chance per eligible kill " .. mount.id)
        equal(progress.contentsPerOpening, 1 / 3, "mount chance per cage " .. mount.id)
        equal(progress.rateEstimated, true, "cage odds are explicitly estimated " .. mount.id)
    end
    equal(atlas.stageAttemptDefinition("item:128025"), nil, "no separate cage attempt counter")
end
equal(run().updated, 3, "all three cage mount histories are imported")
checkCageAttempts(0)
do
    local icehoof = { type = "MOUNT", method = "NPC", spellId = 171619, itemId = 116658, npcs = { 123456 },
        attempts = 88, found = true, realAttempts = 85 }
    Rarity.db.profile = { groups = { mounts = { icehoof } } }
    equal(run().skipReasons.unit_mismatch, 1, "a foreign NPC cannot count towards a cage reward")
    equal(atlas.acquisitionAttempts("mount:611"), nil, "a foreign cage source cannot establish success")
    icehoof.spellId, icehoof.npcs, icehoof.found, icehoof.attempts = nil, { 95044, 95053 }, nil, cageHistory[611]
    equal(run().unchanged, 1, "the mount item and a subset of eligible NPCs identify the correct cage reward")
    checkCageAttempts(0)
    Rarity.db.profile = cageProfile
end
equal(run().updated, 0, "cage mount reimport does not increase any count")
checkCageAttempts(0)
lootSource = "Creature-0-1-2-3-95044-001"
trackingEvents.LOOT_OPENED("LOOT_OPENED", false, false)
stageEvent("LOOT_OPENED", false, false)
checkCageAttempts(1)
lootSource = "Item-0-1-2-3-128025-002"
trackingEvents.LOOT_OPENED("LOOT_OPENED", false, true)
stageEvent("LOOT_OPENED", false, true)
checkCageAttempts(1)

local reportedProfile = { groups = { mounts = {
    { type = "MOUNT", method = "ENCOUNTER", spellId = 63796, itemId = 45693,
        encounters = { 1143 }, attempts = 51, found = true, realAttempts = 51 },
    { type = "MOUNT", method = "COLLECTION", spellId = 354358, itemId = 186646,
        collectedItemId = { 187153 }, attempts = 10, found = true, realAttempts = 10 },
    { type = "MOUNT", method = "COLLECTION", spellId = 447213, itemId = 223270,
        collectedItemId = { 224025 }, attempts = 10, found = true, realAttempts = 10 },
}, items = {} } }
Rarity.db.profile = reportedProfile
local function itemLink(id)
    return ("|cff1eff00|Hitem:%d::::::::|h[Item %d]|h|r"):format(id, id)
end
local function lootMessage(message, lineID)
    stageEvent("CHAT_MSG_LOOT", message, nil, nil, nil, nil, nil, nil, nil, nil, nil, lineID)
end
local shardLink = itemLink(224025)
local oneShard = LOOT_ITEM_SELF:format((shardLink:gsub("^|cff1eff00", "|cnIQ3:")))
equal(atlas.itemCollectionCount(reportedMounts[2176]), nil, "item receipt history is unknown at first")
lootMessage("You receive loot: " .. shardLink .. " ×2.", 100)
equal(atlas.itemCollectionCount(reportedMounts[2176]), 2, "stack quantity from a localized self-loot template")
local reported = run()
equal(reported.count, 3, "both collection histories and the reviewed Rarity estimate import")
equal(reported.skipped, 0, "matching imported counters are not skipped")
equal(change(reported, 304, "reward", 0, 51).estimate, true, "the reviewed Rarity tally is an estimate")
change(reported, 1507, "collection", nil, 10, catalog.attemptStages[1507].item.key)
change(reported, 2176, "collection", 2, 10, catalog.attemptStages[2176].item.key)
equal(atlas.rarityImportedCollection(reportedMounts[2176]), 10, "Alunira's imported item quantity")
equal(atlas.itemCollectionCount(reportedMounts[2176]), 10, "native loot predating import is not added twice")
equal(atlas.rarityImportedCollection(reportedMounts[1507]), 10, "Darkmaul's imported item quantity")
equal(atlas.kills(reportedMounts[304]), 51, "Mimiron's Head displays the Rarity tally")
equal(atlas.rawKills(reportedMounts[304]), 0, "the Rarity tally does not enter native kills")
equal(atlas.isMountAttemptEligible(reportedMounts[304], 33288), false, "the native zero-Keeper safeguard remains")
local _, mimironProbability = atlas.dropProbability(reportedMounts[304])
equal(mimironProbability, nil, "the unverified tally never enters cumulative probability")
atlas.recordImportedStatistic(304, player, 1)
stageEvent("ENCOUNTER_END", 1143, "Yogg-Saron", 4, 25, 1)
equal(atlas.kills(reportedMounts[304]), 51, "a generic Yogg-Saron kill cannot increase the Rarity tally")
do
    local oldInfo = GetInstanceInfo
    local mode = 14
    GetInstanceInfo = function() return "Ulduar", "raid", mode, nil, nil, nil, nil, 603 end
    local function openCache(object)
        lootSource = "GameObject-0-1-603-1-" .. object .. "-00001"
        stageEvent("LOOT_READY", true)
        stageEvent("LOOT_OPENED", true, false)
        stageEvent("LOOT_CLOSED")
    end
    openCache(297872)
    mode = 33
    openCache(297873)
    mode = 14
    atlas.recordBossRewardLoot(MountAtlasAccountDB.characters[player], {}, {}, time, "Titan's Cache")
    equal(atlas.rawStageAttempts("mount:304"), 0, "unmatched cache, mode and ambiguous name give no credit")
    openCache(297873)
    openCache(297877)
    equal(atlas.rawStageAttempts("mount:304"), 1, "the eligible cache types share a single weekly opportunity")
    equal(atlas.rewardAttemptProgress(reportedMounts[304]).attempts, 52, "confirmed opening advances the imported estimate once")
    equal(run().updated, 0, "reimport after a cache opening preserves the merged total")
    equal(atlas.kills(reportedMounts[304]), 52, "the cache opening was not added twice")
    lootSource, GetInstanceInfo = nil, oldInfo
end
equal(MountAtlasAccountDB.rarityImport.entries["item:224025"], nil, "collection does not provide a shard attempt history")

local shard = { type = "ITEM", method = "NPC", itemId = 224025, spellId = 450842,
    zones = { "2248" }, attempts = 450, repeatable = true }
reportedProfile.groups.items[1] = shard
reportedProfile.groups.mounts[2].collectedItemId = 187153
reported = run()
equal(reported.updated, 0, "matching item without matching detection method does not update history")
equal(reported.count, 3, "scalar and single-item array collection definitions both match")
equal(reported.skipReasons.unit_mismatch, 1, "incompatible item history is reported separately")

shard.method = "ZONE"
reported = run()
equal(reported.updated, 1, "separate Crackling Shard history imports for Alunira")
equal(reported.skipped, 0, "both Alunira item histories import")
change(reported, 2176, "stage", 0, 450, catalog.attemptStages[2176].item.key)
equal(atlas.rarityImportedCollection(reportedMounts[2176]), 10, "item attempts do not replace the item quantity")
equal(atlas.itemAttemptProgress(reportedMounts[2176]).attempts, 450, "shard attempts use the zone counter")
equal(atlas.kills(reportedMounts[2176]), 0, "shard and inventory counts are separate from mount kills")
equal(atlas.itemAttemptProgress(reportedMounts[1507]).attempts, nil, "mushroom counts are not historical rolls")
for id in pairs(reportedMounts) do
    equal(atlas.acquisitionAttempts("mount:" .. id), nil, "no imported acquisition for " .. id)
end
equal(run().updated, 0, "reimporting the shard history is idempotent")

lootMessage(oneShard, 101)
equal(atlas.itemCollectionCount(reportedMounts[2176]), 11, "self-loot with a named item quality color counts")
lootMessage(oneShard, 101)
equal(atlas.itemCollectionCount(reportedMounts[2176]), 11, "repeated chat event does not add the same receipt twice")
lootMessage(oneShard, 102)
equal(atlas.itemCollectionCount(reportedMounts[2176]), 12, "same text with a new chat line counts as new loot")
lootMessage(oneShard)
lootMessage(LOOT_ITEM_PUSHED_SELF:format(shardLink), 103)
availableItems[224025] = 4
stageEvent("BAG_UPDATE_DELAYED")
equal(atlas.itemCollectionCount(reportedMounts[2176]), 12, "missing line IDs and inventory movements do not add history")
equal(atlas.itemAttemptProgress(reportedMounts[2176]).collected, 4, "current inventory uses the game API")
reportedProfile.groups.mounts[3].attempts = 12
equal(run().updated, 0, "Rarity can already include the same native receipts")
reportedProfile.groups.mounts[3].attempts = 14
local raisedCollection = run()
equal(raisedCollection.updated, 1, "larger Rarity item snapshot replaces the floor")
change(raisedCollection, 2176, "collection", 12, 14, catalog.attemptStages[2176].item.key)
equal(atlas.itemCollectionCount(reportedMounts[2176]), 14, "larger snapshot does not add the same native receipts")
lootMessage(oneShard, 104)
equal(atlas.itemCollectionCount(reportedMounts[2176]), 15, "loot advances the rebased item history")

local claw = catalog.attemptStages[624].item.item
lootMessage(LOOT_ITEM_SELF:format(itemLink(claw)), 105)
equal(atlas.itemCollectionCount({ id = 624 }), 1, "shared reagent receipt is tracked for the first mount")
equal(atlas.itemCollectionCount({ id = 765 }), 1, "shared reagent receipt is tracked once for both mounts")
equal(MountAtlasAccountDB.characters[player].collectionItems[claw], 1, "the native receipt is keyed by reagent ID")
do
    local definitions = catalog.attemptStages[624]
    table.insert(reportedProfile.groups.mounts, { type = "MOUNT", method = "COLLECTION", spellId = 724,
        itemId = definitions.reward.item, collectedItemId = claw, attempts = 1 })
    local confirmed = run()
    equal(confirmed.updated, 1, "the first matching collection snapshot is saved")
    change(confirmed, 624, "collection", 1, 1, definitions.item.key)
    equal(run().updated, 0, "reimport does not report the same collection confirmation again")
end

local aggregate = catalog.attemptStages[488]
local components = copy(aggregate.item.collectedItems)
local firstComponent = table.remove(components, 1)
components[#components + 1] = tostring(firstComponent)
local aggregateSource = { type = "MOUNT", method = "COLLECTION", spellId = 588, itemId = aggregate.reward.item,
    collectedItemId = components, attempts = 27 }
table.insert(reportedProfile.groups.mounts, aggregateSource)
equal(run().updated, 1, "the same collection set matches regardless of ID order and number representation")
equal(atlas.itemCollectionCount({ id = 488 }), 27, "aggregate collections import as item quantities")
table.remove(components, 1)
aggregateSource.attempts = 99
reported = run()
equal(reported.skipReasons.unit_mismatch, 1, "an incomplete item set is incompatible")
equal(atlas.itemCollectionCount({ id = 488 }), 27, "a different collection cannot overwrite the saved quantity")

assert(atlas.clearRarityImport())
equal(atlas.itemCollectionCount(reportedMounts[2176]), 5, "clearing Rarity preserves native receipts")
equal(atlas.kills(reportedMounts[304]), 1, "clearing Rarity retains the confirmed cache opening")
equal(atlas.rewardAttemptProgress(reportedMounts[304]).encounterEstimate, nil, "native cache history has no estimate label")
assert(atlas.rewardAttemptProgress(reportedMounts[304]).cumulative > 0, "native cache history supports a cumulative probability")
assert(atlas.clearAttemptStatistics())
equal(atlas.itemCollectionCount(reportedMounts[2176]), nil, "clearing all statistics clears native receipts")
equal(atlas.itemAttemptProgress(reportedMounts[2176]).collected, 4, "clearing statistics keeps current inventory")

Rarity, RarityDB = nil, nil
equal(run().status, "unavailable", "missing active profile is unavailable")

atlas.mountRewardContainerRewards = catalog.mountRewardContainerRewards
local function checkEggProbability(count)
    for _, mount in ipairs(eggMounts) do
        local perAttempt, cumulative, attempts = atlas.dropProbability(mount)
        equal(perAttempt, 1 / 300, "egg and selected colour per eligible loot attempt")
        equal(attempts, count, "all three colours reuse the egg farm history")
        equal(cumulative, 1 - (1 - 1 / 300) ^ count, "raptor chance across recorded attempts")
        equal(atlas.itemAttemptProgress(mount).perAttempt, .01, "egg drop chance is separate")
    end
end
local eggKey = "item:94295"
for _, count in ipairs({ 0, 1 }) do
    MountAtlasAccountDB.characters[player].stageAttempts[eggKey] = count
    checkEggProbability(count)
end

-- Rarity CE DB/Toys/MistsOfPandaria.lua: one egg source lists all three spells.
Rarity = { db = { profile = { groups = { items = { ["Primal Egg"] = {
    type = "ITEM", method = "NPC", itemId = 94295, spellId = { 138642, 138643, 138641 },
    unique = true, attempts = 100,
} } } } } }
do
    local egg = Rarity.db.profile.groups.items["Primal Egg"]
    egg.npcs, egg.found, egg.realAttempts = { 69983, 123456 }, true, 85
    equal(run().skipReasons.unit_mismatch, 1, "mixed NPCs cannot establish a shared prerequisite counter")
    equal(atlas.acquisitionAttempts(eggKey), nil, "a rejected shared prerequisite has no winning attempt")
    egg.npcs, egg.found, egg.realAttempts = { 69983 }, nil, nil
end
local eggResult = run()
equal(eggResult.updated, 3, "one egg source updates every raptor")
equal(eggResult.skipped, 0, "the shared egg source is not skipped")
local eggEntries = MountAtlasAccountDB.rarityImport.entries
assert(same(eggEntries, { [eggKey] = { total = 100, source = 100, deltaByGUID = {}, mountIDs = { 538, 539, 540 } } }),
    "Rarity egg history must be stored only once, under the prerequisite item")
equal(atlas.rawStageAttempts(eggKey), 1, "the local egg counter is preserved")
checkEggProbability(100)

eggResult = run()
equal(eggResult.updated, 0, "the same egg source adds no attempts on reimport")
equal(eggResult.unchanged, 3, "reimport recognizes all three raptors")
checkEggProbability(100)

C_MountJournal.GetMountInfoByID = function(id)
    if eventSpells[id] then return "Event mount " .. id, eventSpells[id] end
    return getMountInfo(id)
end

local bagCounts = { [128670] = 1, [205368] = 1, [205374] = 1, [54537] = 3, [173989] = 0 }
bagCounts[116762] = 0
local getItemCount = C_Item.GetItemCount
C_Item.GetItemCount = function(id, bank, uses, reagentBank, accountBank)
    if not bank and bagCounts[id] then return bagCounts[id] end
    return getItemCount(id, bank, uses, reagentBank, accountBank)
end
GetTime = GetServerTime
lootSource = nil
stageEvent("PLAYER_ENTERING_WORLD")

local function checkEventAttempts(id, count)
    local perAttempt, cumulative, attempts = atlas.dropProbability(eventMounts[id])
    equal(attempts, count, "tracked attempts for event mount " .. id)
    equal(cumulative, count == 0 and 0 or 1 - (1 - perAttempt) ^ count, "event cumulative probability " .. id)
end
for id in pairs(eventMounts) do checkEventAttempts(id, 0) end
local present = atlas.rewardAttemptProgress(eventMounts[3172])
equal(present.perAttempt, .01, "one percent per Stolen Present opened")
equal(present.rateEstimated, true, "the gift drop rate is an estimate")
equal(atlas.rewardAttemptProgress(eventMounts[1735]).rateEstimated, true, "researcher gifts have an averaged rate")

local function openContainer(item)
    stageEvent("LOOT_OPENED", false, true)
    bagCounts[item] = bagCounts[item] - 1
    stageEvent("BAG_UPDATE_DELAYED")
    stageEvent("LOOT_CLOSED")
    stageEvent("BAG_UPDATE_DELAYED")
end
do
    local entries = MountAtlasAccountDB.rarityImport.entries
    local key = "mount:1212"
    -- Rarity's older history counts expedition completions alongside bag openings.
    entries[key] = { total = 25, deltaByGUID = {}, mountIDs = { 1212 } }
    local function openings(id)
        return atlas.rewardAttemptProgress({ id = id, journalOnly = true, journalSourceRaw = "Drop: Island Expeditions" })
    end
    equal(openings(1212).attempts, 0, "mixed imported history cannot count as salvage openings")
    bagCounts[173989] = 1
    stageEvent("BAG_UPDATE_DELAYED")
    equal(openings(1212).attempts, 0, "buying salvage does not roll a reward")
    openContainer(173989)
    equal(openings(1212).attempts, 1, "a Jorundall opening counts once for the thunderscale")
    equal(openings(1176).attempts, 1, "the same opening counts once for the chasm-leaper")
    equal(openings(1212).perAttempt, nil, "a salvage attempt has no published drop rate")
    equal(openings(1212).cumulative, nil, "there is no cumulative chance without a drop rate")
    entries[key] = nil
end
do
    local entries = MountAtlasAccountDB.rarityImport.entries
    local legacyKey = "mount:1212"
    entries[legacyKey] = { total = 60, source = 25, deltaByGUID = { [player] = 2 }, mountIDs = { 1212 } }
    entries[1175] = { total = 300, source = 8, deltaByGUID = {} }
    MountAtlasAccountDB.rarityImport.islandHistory = { [1176] = 30 }
    MountAtlasAccountDB.characters[player].islandExpeditionCompletions = 4
    local function attempts(id)
        return atlas.islandExpeditionProgress({ id = id })
    end
    atlas.initializeIslandImports()
    equal(attempts(1212), 25, "legacy stage snapshot keeps its original Rarity value")
    equal(attempts(1175), 8, "legacy mount snapshot keeps its original Rarity value")
    equal(attempts(1176), 30, "a legacy numeric history is not added to previous local attempts")
    local function openJorundall()
        bagCounts[173989] = 1
        stageEvent("BAG_UPDATE_DELAYED")
        openContainer(173989)
    end
    openJorundall()
    equal(attempts(1212), 26, "a fresh opening increases a migrated stage snapshot immediately")
    equal(attempts(1176), 31, "a fresh opening increases a migrated numeric history immediately")
    equal(attempts(1175), 9, "a fresh opening increases a migrated mount snapshot immediately")
    local sources = {}
    for id, spell in pairs(islandSpells) do
        local reward = catalog.attemptStages[id].reward
        sources[id] = setmetatable({ attempts = 20, found = true, realAttempts = 18 }, {
            __index = { type = "MOUNT", method = "USE", itemId = reward.item, spellId = spell },
        })
    end
    -- Rarity also counts expedition completions, and its salvage lists can be shorter.
    sources[1169].items = { 173996, 173997, 173990, 173992 }
    sources[1176].items = { 173992, 173950, 173949, 173993 }
    sources[1211].items = { 173997, 173990, 173988, 173992, 173989, 173993, 173950 }
    sources.duplicate = { type = "MOUNT", method = "USE", itemId = 166467, spellId = 288721, attempts = 24 }
    sources.wrongItem = { type = "MOUNT", method = "USE", itemId = 166466, spellId = 288721, attempts = 100 }
    Rarity.db.profile.groups = { mounts = sources }
    local firstIslands = run()
    equal(firstIslands.count, 9, "all nine Island Expedition mounts can import their Rarity history")
    equal(firstIslands.updated, 7, "smaller snapshots preserve the previously imported history")
    equal(firstIslands.skipped, 1, "a mismatched reward item is skipped")
    for id in pairs(islandSpells) do
        local expected = id == 1212 and 26 or id == 1176 and 31 or 20
        local count, cumulative, perAttempt = attempts(id)
        equal(count, expected, "shared island history for mount " .. id)
        equal(perAttempt, 0.01, "shared chance follows the mount's Rarity rate")
        assert(math.abs(cumulative - (1 - 0.99 ^ expected)) < 0.000000001, "chance follows the shared count")
        equal(atlas.acquisitionAttempts("mount:" .. id), nil, "mixed history cannot supply acquisition attempts")
    end
    equal(attempts(1208), nil, "buying a mount for dubloons has no shared count")
    local replay = run()
    equal(replay.updated, 0, "the same mixed snapshots do not add attempts")
    equal(replay.unchanged, 9, "the same mixed snapshots match all nine mounts")

    local previousInstance = GetInstanceInfo
    local function finishIsland(map)
        GetInstanceInfo = function() return "Island", "scenario", 0, nil, nil, nil, nil, map end
        trackingEvents.ISLAND_COMPLETED("ISLAND_COMPLETED", map)
    end
    finishIsland(1879)
    equal(attempts(1212), 27, "a new completion adds to Rarity history for the thunderscale")
    equal(attempts(1178), 21, "the same completion adds to the hound's history")
    openJorundall()
    equal(attempts(1212), 28, "a new eligible salvage opening adds to the same count")
    equal(attempts(1178), 21, "an unrelated salvage opening does not increase the hound's count")
    sources[1212].attempts = 27
    change(run(), 1212, "coverage", 28, 28)
    equal(attempts(1212), 28, "a partially overlapping snapshot preserves the extra local attempt")
    sources[1212].attempts = 32
    local raisedIsland = run()
    equal(raisedIsland.updated, 1, "a larger snapshot updates only its mount")
    change(raisedIsland, 1212, "island", 28, 32)
    equal(attempts(1212), 32, "larger Rarity snapshots reconcile by their maximum possible overlap")

    local removed = "Player-island-alt"
    MountAtlasAccountDB.characters[removed] = { islandExpeditionCompletions = 2 }
    equal(attempts(1178), 23, "a second character adds to the shared account total")
    sources[1178].attempts = 23
    change(run(), 1178, "coverage", 23, 23)
    equal(run().updated, 0, "the same coverage is unchanged on reimport")
    finishIsland(1813)
    local other = "Player-other-island"
    MountAtlasAccountDB.characters[other] = { islandExpeditionCompletions = 1 }
    sources[1178].attempts = 24
    change(run(), 1178, "coverage", 25, 25)
    assert(atlas.removeAccountCharacter(removed))
    equal(attempts(1178), 25, "one later snapshot cannot absorb both fresh island runs")
    assert(atlas.removeAccountCharacter(other))
    GetInstanceInfo = previousInstance
    equal(attempts(1178), 24, "removing a covered character preserves the other character's later run")
    equal(attempts(1212), 33, "another completion adds to the updated Rarity snapshot")
    equal(atlas.islandExpeditionCompletions(), 6, "mixed history does not increase the raw expedition count")
    equal(atlas.rawStageAttempts(legacyKey), 3, "mixed history does not increase the raw salvage count")
    assert(atlas.clearRarityImport())
    equal(attempts(1212), 9, "clearing Rarity retains only local expeditions and eligible openings")
    equal(attempts(1178), 6, "clearing Rarity retains the hound's local expeditions")
end
stageEvent("QUEST_TURNED_IN", 74905)
checkEventAttempts(1735, 0)
openContainer(205368)
checkEventAttempts(1735, 1)
openContainer(128670)
checkEventAttempts(769, 1)
do
    local previous = Rarity.db.profile.groups
    Rarity.db.profile.groups = { mounts = { greench = { type = "MOUNT", method = "NPC",
        itemId = 287092, spellId = 1321944, npcs = { 54499 }, attempts = 8 } } }
    equal(run().updated, 0, "Greench kills are not gift openings")
    stageEvent("QUEST_TURNED_IN", 7043)
    bagCounts[116762] = 2
    stageEvent("BAG_UPDATE_DELAYED")
    checkEventAttempts(3172, 0)
    openContainer(116762)
    checkEventAttempts(3172, 1)
    openContainer(116762)
    checkEventAttempts(3172, 2)
    checkEventAttempts(769, 1)
    local gift = { type = "MOUNT", method = "USE", itemId = 287092, spellId = 1321944, items = { 116762 }, attempts = 8 }
    local wrong = copy(gift)
    wrong.items, wrong.attempts, wrong.found, wrong.realAttempts = { 123456 }, 99, true, 12
    local egg = { type = "ITEM", method = "USE", itemId = 184159, items = { 181732, 123456 },
        attempts = 15, found = true, realAttempts = 6 }
    local wrongSpell = copy(gift)
    wrongSpell.spellId, wrongSpell.attempts, wrongSpell.found, wrongSpell.realAttempts = 999999, 88, true, 85
    Rarity.db.profile.groups = { mounts = { wrong, wrongSpell }, items = { egg } }
    local rejected = run()
    equal(rejected.updated, 0, "other containers cannot supply attempts or awards for a mount or prerequisite")
    equal(rejected.skipped, 3, "wrong containers and an unknown spell cannot reach the stage fallback")
    Rarity.db.profile.groups.mounts[3] = gift
    change(run(), 3172, "stage", 2, 8, "mount:3172")
    checkEventAttempts(3172, 8)
    equal(MountAtlasAccountDB.rarityImport.entries[3172], nil, "no duplicate mount counter for gift openings")
    equal(atlas.acquisitionAttempts("mount:3172"), nil, "a different container cannot establish a gift award")
    Rarity.db.profile.groups = previous
end
openContainer(54537)
openContainer(54537)
checkEventAttempts(2328, 1)
time = time + 3600
openContainer(54537)
checkEventAttempts(2328, 2)

local difficulty = 1
function GetInstanceInfo() return "Dungeon", "party", difficulty end
stageEvent("ENCOUNTER_END", 343, "Timewalking boss", 1, 5, 1)
difficulty = 24
stageEvent("ENCOUNTER_END", 343, "Timewalking boss", 24, 5, 0)
checkEventAttempts(781, 0)
stageEvent("ENCOUNTER_END", 343, "Timewalking boss", 24, 5, 1)
stageEvent("BOSS_KILL", 343, "Timewalking boss")
checkEventAttempts(781, 1)

local shalewing = { type = "MOUNT", method = "USE", spellId = 408651, itemId = 205204, attempts = 8 }
Rarity.db.profile.groups = { mounts = { shalewing } }
equal(run().updated, 1, "Rarity container openings import into the event counter")
checkEventAttempts(1735, 8)
openContainer(205374)
checkEventAttempts(1735, 9)
shalewing.attempts = 9
shalewing.items = { "205367", 205368, 205369, 205370, 205372, 205374 }
change(run(), 1735, "coverage", 9, 9, atlas.attemptStages[1735].reward.key)
checkEventAttempts(1735, 9)

local previousMountInfo = C_MountJournal.GetMountInfoByID
C_MountJournal.GetMountInfoByID = function(id)
    if id == ascendedID then return ascended.name, 342335, nil, nil, nil, nil, nil, nil, nil, nil, false end
    if id == 1389 then return "Silessa", 333023 end
    return previousMountInfo(id)
end
atlas.getLocale = function() return "enUS" end
local cacheMessages = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) cacheMessages[#cacheMessages + 1] = message end }
stageEvent("PLAYER_ENTERING_WORLD")

-- Rarity CE DB/Mounts/Shadowlands.lua and LOOT_READY SPECIAL handler.
local cache = { type = "MOUNT", method = "SPECIAL", spellId = 342335, itemId = 183741, attempts = 3 }
Rarity.db.profile.groups = { mounts = { [ascended.name] = cache } }
local function afterNativeCache(instance)
    local previousMessages = #cacheMessages
    lootSource = "GameObject-0-1-2-3-354175-" .. instance
    stageEvent("LOOT_READY")
    stageEvent("LOOT_OPENED", true, false)
    equal(#cacheMessages, previousMessages, "recording an opening does not print over its loot")
    stageEvent("LOOT_CLOSED")
    drain()
end
local function cacheAttempts(raw, expected, message)
    equal(atlas.rawStageAttempts(ascendedKey), raw, "local cache attempts")
    local rate, chance, attempts = atlas.dropProbability(ascended)
    equal(rate, .05, "cache per-attempt chance")
    equal(chance, 1 - .95 ^ expected, "cache cumulative probability")
    equal(attempts, expected, "merged cache attempts")
    if message then assert(cacheMessages[#cacheMessages]:find(message, 1, true), "incorrect cache chat message") end
end

afterNativeCache("000000001")
cacheAttempts(1, 1, "5.00%")
equal(#cacheMessages, 1, "a Rarity profile does not implicitly install its older attempts")
equal(cache.attempts, 3, "native attempt leaves Rarity alone")
assert(MountAtlasAccountDB.rarityImport.entries[ascendedKey] == nil, "cache history is opt-in")

equal(run().updated, 1, "manually importing adds the shared history floor for the chest stage")
equal(MountAtlasAccountDB.rarityImport.entries[ascendedID], nil, "SPECIAL import only updates the stage key")
cacheAttempts(1, 3)
equal(#cacheMessages, 1, "history import emits no attempt chat message")
cache.attempts = 4 -- Rarity may observe this opening before PawAtlas.
afterNativeCache("000000002")
cacheAttempts(2, 4, "18.55%")
change(run(), ascendedID, "coverage", 4, 4, ascendedKey)

afterNativeCache("000000003")
cache.attempts = 5 -- Rarity may also observe this opening after PawAtlas.
cacheAttempts(3, 5, "22.62%")
change(run(), ascendedID, "coverage", 5, 5, ascendedKey)
equal(#cacheMessages, 3, "each opening writes its own PawAtlas message once")

do
    local sources = {}
    for id, spell in pairs(dreamSpells) do
        sources[id] = { type = "MOUNT", method = "SPECIAL", spellId = spell,
            itemId = atlas.attemptStages[id].reward.item, attempts = 10 }
    end
    local conflicting = copy(sources[1815])
    conflicting.spellId, conflicting.attempts = dreamSpells[1816], 18
    Rarity.db.profile = { groups = { mounts = { conflicting } } }
    local rejected = run()
    assert(rejected.updated == 0 and rejected.skipReasons.unit_mismatch == 1,
        "known mount spell and Dreamseed reward item identify different mounts")
    -- Rarity CE's SPECIAL handler counts every cache towards every mount.
    -- It cannot identify either the seed contribution or the dewdrop roll.
    Rarity.db.profile = { groups = { mounts = sources } }
    for _, source in pairs(sources) do source.attempts = 0 end
    local empty = run()
    assert(empty.status == "empty" and empty.skipped == 0 and not next(empty.skipReasons),
        "unused Dreamseed counters do not produce skip warnings")
    for _, source in pairs(sources) do source.attempts = 10 end
    sources[1815].found, sources[1815].realAttempts = true, 9
    sources[1816].spellId = nil
    local skipped = run()
    assert(skipped.status == "empty" and skipped.updated == 0 and skipped.unchanged == 0 and skipped.skipped == 7,
        "combined Dreamseed totals and successes cannot become personal rolls")
    equal(skipped.skipReasons.incompatible, 7, "all seven combined histories are incompatible, including item-only rows")
    sources[ascendedID] = copy(cache)
    sources[ascendedID].attempts = 6
    local mixed = run()
    assert(mixed.status == "imported" and mixed.updated == 1 and mixed.unchanged == 0 and mixed.skipped == 7,
        "incompatible Dreamseed histories do not block import of a compatible cache")
    change(mixed, ascendedID, "stage", 5, 6, ascendedKey)
    local report = atlas.rarityImportSummary()
    equal(report.skipReasons.incompatible, 7, "the saved import details retain the incompatible counter reason")
    equal(#report.skipEntries, 7, "one detail per skipped Dreamseed history")
    for _, entry in ipairs(report.skipEntries) do
        assert(entry.reason == "incompatible" and entry.name, "each skipped entry identifies the affected mount")
    end
    sources[ascendedID] = nil
    local entries = MountAtlasAccountDB.rarityImport.entries
    local key = "mount:1815"
    for id in pairs(dreamSpells) do
        local stageKey = atlas.attemptStages[id].reward.key
        assert(not entries[stageKey], "a skipped Dreamseed history must not establish an import baseline")
        entries[stageKey] = { total = 10, source = 10, deltaByGUID = {} }
        sources[id].attempts = 12
    end
    local previousMap, previousChoice = C_Map, C_PlayerChoice
    C_Map = { GetBestMapForUnit = function() return 2200 end }
    C_PlayerChoice = { GetCurrentPlayerChoiceInfo = function() return { options = { { widgetSetID = 869 } } } end }
    dreamseedEvent("PLAYER_CHOICE_UPDATE")
    dreamseedEvent("CURRENCY_DISPLAY_UPDATE", 2650, 12, -5)
    dreamseedEvent("PLAYER_CHOICE_CLOSE")
    lootSource = "GameObject-0-1-2-3-405303-000001"
    stageEvent("LOOT_READY", false)
    stageEvent("LOOT_OPENED", false, false)
    stageEvent("LOOT_CLOSED")
    drain()
    C_Map, C_PlayerChoice, lootSource = previousMap, previousChoice, nil
    equal(run().updated, 0, "repeat imports cannot raise historical Dreamseed baselines")
    for id in pairs(dreamSpells) do
        local stageKey = atlas.attemptStages[id].reward.key
        local raw = atlas.rawStageAttempts(stageKey)
        equal(raw, stageKey == key and 1 or 0, "only the personal dewdrop roll is credited")
        equal(atlas.withImportedAttempts({ id = stageKey }, raw), stageKey == key and 11 or 10,
            "personal rolls add to existing history without rewriting it")
        equal(entries[stageKey].total, 10, "the previous import baseline is retained")
    end
end

do
    -- Silessa's Battle Harness has the same deferred node-name fallback and
    -- a compatible Rarity CE SPECIAL counter, including overlap on LOOT_READY.
    local id = 1389
    local key = atlas.attemptStages[id].reward.key
    local source = { type = "MOUNT", method = "SPECIAL", spellId = 333023, itemId = 183798, attempts = 10 }
    Rarity.db.profile = { groups = { mounts = { source } } }
    equal(run().updated, 1, "the Forgotten Chest history remains importable")
    local function attempts()
        return atlas.withImportedAttempts({ id = key }, atlas.rawStageAttempts(key))
    end
    local previousSlots = GetNumLootItems
    GetNumLootItems = function() return 1 end
    local function openChest()
        lootSource = nil
        stageEvent("UNIT_SPELLCAST_SENT", "player", "Forgotten Chest", "Cast-chest", 3365)
        stageEvent("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-chest", 3365)
        stageEvent("LOOT_READY", false)
        stageEvent("LOOT_OPENED", false, false)
        assert(atlas.hasPendingNodeLoot(), "visible loot without a GUID needs to settle")
    end
    openChest()
    source.attempts = 11
    local function confirmPending()
        assert(atlas.startRarityImport())
        drain()
        change(atlas.rarityImportProgress().preview, id, "stage", 10, 11, key)
        local waiting
        assert(atlas.confirmRarityImport(function(state) waiting = state.waiting end))
        assert(waiting, "confirmation immediately reports the pending loot window")
        local state = atlas.rarityImportProgress()
        assert(nextTimer() > 0 and state.running and state.waiting, "confirmation waits without polling every frame")
        equal(attempts(), 10, "no import while the local attempt is pending")
        return state
    end
    local cancelled = confirmPending()
    atlas.cancelRarityImport()
    drain()
    assert(not cancelled.waiting, "cancelling clears the loot prompt")
    equal(atlas.rarityImportProgress(), nil, "a delayed confirmation cannot reopen a cancelled dialog")
    local timedOut = confirmPending()
    for i = 1, 100 do
        if #timers == 0 then break end
        nextTimer()
    end
    equal(timedOut.result.status, "error", "a lost LOOT_CLOSED cannot lock the importer")
    assert(not timedOut.waiting and not timedOut.running, "the timeout clears the loot prompt")
    equal(attempts(), 10, "a timeout leaves the previous history untouched")

    confirmPending()
    stageEvent("LOOT_CLOSED")
    drain()
    local revised = atlas.rarityImportProgress()
    assert(revised.changed and not revised.result, "the settled attempt requires a new approval")
    change(revised.preview, id, "coverage", 11, 11, key)
    assert(atlas.confirmRarityImport())
    drain()
    equal(atlas.rarityImportProgress().result.updated, 1, "the revised coverage can be saved")
    equal(atlas.rawStageAttempts(key), 1, "the native cache opening remains recorded")
    equal(attempts(), 11, "the pending opening and Rarity history count only once")

    source.attempts = 12
    assert(atlas.startRarityImport())
    drain()
    local pauses, waiting = 0, false
    assert(atlas.confirmRarityImport(function(state)
        waiting = state.waiting
        if waiting then pauses = pauses + 1 end
    end))
    for i = 1, 2 do
        openChest() -- The window can open while the confirmation builds the journal index.
        nextTimer()
        assert(nextTimer() > 0 and waiting, "an opening during confirmation pauses the next index step")
        equal(pauses, i, "show the loot prompt once per pause")
        if i == 2 then Rarity.db.profile = copy(Rarity.db.profile) end
        lootSource = "GameObject-0-1-2-3-408107-000005"
        stageEvent("LOOT_SLOT_CHANGED", 1)
        stageEvent("LOOT_CLOSED")
        nextTimer()
        assert(not waiting, "the next progress update restores the import status")
    end
    drain()
    revised = atlas.rarityImportProgress()
    assert(revised.changed and not revised.result, "a new profile with identical counters still needs approval")
    change(revised.preview, id, "stage", 11, 12, key)
    equal(attempts(), 11, "neither the rejected source nor the changed profile adds a local attempt")
    atlas.cancelRarityImport()
    GetNumLootItems, lootSource = previousSlots, nil
end

do
    local spells = { [1199] = 288438, [1203] = 288503, [1205] = 288505 }
    local previousGetMountInfo = C_MountJournal.GetMountInfoByID
    C_MountJournal.GetMountInfoByID = function(id)
        if spells[id] then return "Mount " .. id, spells[id] end
        return previousGetMountInfo(id)
    end
    local previousFaction = UnitFactionGroup
    local faction = "Alliance"
    UnitFactionGroup = function() return faction end
    local mounts, sources, rows = {}, {}, {}
    for _, mount in ipairs(catalog.rares) do
        local id = mount.id
        if spells[id] then
            atlas.mounts[#atlas.mounts + 1] = mount
            atlas.attemptStages[id] = catalog.attemptStages[id]
            atlas.lootItems[id] = catalog.lootItems[id]
            mounts[id] = mount
            local variants = assert(atlas.rarityFactionRewardVariants(id))
            local first = { type = "MOUNT", method = "NPC", spellId = spells[id], itemId = variants[1].item,
                npcs = variants[1].npcs, attempts = 8, found = true, realAttempts = 7 }
            local second = { type = "MOUNT", method = "NPC", itemId = variants[2].item,
                npcs = variants[2].npcs, attempts = 5 }
            local duplicate = copy(first)
            duplicate.attempts = 6
            duplicate.spellId = nil
            sources[id] = { first, second }
            for _, row in ipairs({ first, second, duplicate }) do rows[#rows + 1] = row end
            for _, variant in ipairs(variants) do atlas.lootByNPC[variant.npcs[1]] = { mount } end
        end
    end
    local entries = MountAtlasAccountDB.rarityImport.entries
    local acquisitions = MountAtlasAccountDB.acquisitionAttempts or {}
    MountAtlasAccountDB.acquisitionAttempts = acquisitions
    entries[1199] = { total = 8, source = 8, deltaByGUID = {} }
    acquisitions["mount:1199"] = { attempts = 7, source = "rarity" }
    entries[1203] = { total = 17, source = 9, deltaByGUID = { [player] = 1 } }
    local wrongNPC = copy(sources[1199][1])
    wrongNPC.npcs, wrongNPC.attempts = sources[1199][2].npcs, 90
    rows[#rows + 1] = wrongNPC
    rows[#rows + 1] = { type = "MOUNT", method = "NPC", spellId = spells[1199], attempts = 80 }
    rows[#rows + 1] = { type = "MOUNT", method = "NPC", spellId = 101, itemId = sources[1199][1].itemId, attempts = 120 }

    Rarity.db.profile = { groups = { mounts = rows } }
    local merged = run()
    equal(merged.count, 3, "one result per faction mount")
    equal(merged.skipReasons.unit_mismatch, 3, "skip spell-only, wrong spell and mismatched NPC records")
    change(merged, 1199, "reward", 8, 13)
    change(merged, 1205, "reward", 0, 13)
    equal(atlas.kills(mounts[1203]), 18, "an older, larger max-floor and delta are still valid lower bounds")
    equal(atlas.acquisitionAttempts("mount:1199"), nil, "the old Rarity award is a faction-specific count")
    equal(atlas.acquisitionAttempts("mount:1205"), nil, "one faction's successful roll does not freeze account attempts")
    equal(run().updated, 0, "the two faction histories and duplicates reimport without growth")

    local kill = sources[1199][1]
    lootSource = "Creature-0-1-2-3-" .. kill.npcs[1] .. "-201"
    trackingEvents.LOOT_OPENED("LOOT_OPENED", false, false)
    equal(atlas.rawKills(mounts[1199]), 1, "creature loot increments the normal local counter")
    equal(atlas.kills(mounts[1199]), 14, "new eligible local loot is added to both imported histories")
    Rarity.db.profile.groups.mounts = { sources[1199][2] }
    equal(run().updated, 0, "a partial import keeps the absent faction and its local attempt")
    equal(atlas.kills(mounts[1199]), 14, "partial snapshot total")
    kill.attempts = 9
    Rarity.db.profile.groups.mounts = { kill, sources[1199][2] }
    change(run(), 1199, "coverage", 14, 14)
    equal(atlas.kills(mounts[1199]), 14, "same-faction overlap and reimport are idempotent")
    equal(run().updated, 0, "repeated coverage does not consume a future kill")

    lootSource = "Creature-0-1-2-3-" .. kill.npcs[1] .. "-202"
    trackingEvents.LOOT_OPENED("LOOT_OPENED", false, false)
    equal(atlas.kills(mounts[1199]), 15, "subsequent local loot is still counted")
    sources[1199][2].attempts = 6
    Rarity.db.profile.groups.mounts = { sources[1199][2] }
    change(run(), 1199, "reward", 15, 16)
    equal(atlas.kills(mounts[1199]), 16, "growth in the other faction cannot consume the local kill")
    equal(run().updated, 0, "the changed partial snapshot is stable when repeated")
    kill.attempts = 10
    Rarity.db.profile.groups.mounts = { kill }
    change(run(), 1199, "coverage", 16, 16)
    equal(atlas.kills(mounts[1199]), 16, "reconciled faction total")

    local largeFloor = sources[1203][1]
    faction = "Horde"
    lootSource = "Creature-0-1-2-3-" .. largeFloor.npcs[1] .. "-203"
    trackingEvents.LOOT_OPENED("LOOT_OPENED", false, false)
    equal(atlas.kills(mounts[1203]), 19, "new loot advances even a historical max floor")
    largeFloor.attempts = 9
    Rarity.db.profile.groups.mounts = { largeFloor }
    change(run(), 1203, "coverage", 19, 19)
    equal(atlas.kills(mounts[1203]), 19, "no local kill is lost when Rarity catches up")

    local alt = "Player-faction-alt"
    MountAtlasAccountDB.characters[alt] = { kills = { [mounts[1205].countKey or "1205"] = 1 } }
    atlas.recordImportedAttempt(mounts[1205], alt, sources[1205][2].npcs[1])
    equal(atlas.kills(mounts[1205]), 14, "a local character contributes to its faction history")
    assert(atlas.removeAccountCharacter(alt))
    equal(atlas.kills(mounts[1205]), 13, "removing the character leaves the imported history intact")

    assert(atlas.clearRarityImport())
    local function lootRare(npc, instance)
        lootSource = "Creature-0-1-2-3-" .. npc .. "-" .. instance
        trackingEvents.LOOT_OPENED("LOOT_OPENED", false, false)
    end
    faction = "Alliance"
    local kaldoreiAlliance, kaldoreiHorde = unpack(sources[1205])
    for instance = 301, 303 do lootRare(kaldoreiAlliance.npcs[1], instance) end
    equal(atlas.rawKills(mounts[1205]), 3, "local kills accumulate before any import")
    equal(MountAtlasAccountDB.rarityImport, nil, "local kills do not create a Rarity import")
    Rarity.db.profile.groups.mounts = { kaldoreiHorde }
    change(run(), 1205, "reward", 3, 8)
    equal(atlas.kills(mounts[1205]), 8, "three proven Alliance kills and five Horde kills are independent")
    equal(run().updated, 0, "the same partial snapshot stays at eight")
    assert(atlas.clearRarityImport())
    equal(atlas.kills(mounts[1205]), 3, "clearing the import leaves the local attempts intact")
    change(run(), 1205, "reward", 3, 8)
    equal(atlas.rawKills(mounts[1205]), 3, "reimport leaves the raw counter intact")

    local coveredAlt = "Player-faction-covered-alt"
    local countKey = mounts[1205].countKey or "1205"
    MountAtlasAccountDB.characters[coveredAlt] = { kills = { [countKey] = 1 } }
    atlas.recordImportedAttempt(mounts[1205], coveredAlt, kaldoreiHorde.npcs[1])
    kaldoreiHorde.attempts = 6
    change(run(), 1205, "coverage", 9, 9)
    faction = "Horde"
    lootRare(kaldoreiHorde.npcs[1], 304)
    local other = "Player-other-horde"
    MountAtlasAccountDB.characters[other] = { kills = { [countKey] = 1 } }
    atlas.recordImportedAttempt(mounts[1205], other, kaldoreiHorde.npcs[1])
    kaldoreiHorde.attempts = 7
    change(run(), 1205, "coverage", 11, 11)
    assert(atlas.removeAccountCharacter(coveredAlt))
    equal(atlas.kills(mounts[1205]), 11, "one increase cannot absorb two later same-faction kills")
    assert(atlas.removeAccountCharacter(other))
    equal(atlas.kills(mounts[1205]), 10, "removing the covered alt cannot consume a newer same-faction kill")
    local localKills = MountAtlasAccountDB.characters[player].kills
    localKills[countKey] = localKills[countKey] + 8
    equal(atlas.kills(mounts[1205]), 12, "unattributed older local kills remain an independent lower bound")
    equal(atlas.rawKills(mounts[1205]), 12, "the old raw history remains intact")

    faction = "Alliance"
    local umberHorde, umberAlliance = unpack(sources[1203])
    umberHorde.attempts, umberAlliance.attempts = 5, 10
    Rarity.db.profile.groups.mounts = { umberHorde }
    change(run(), 1203, "reward", 1, 5)
    lootRare(umberAlliance.npcs[1], 305)
    equal(atlas.kills(mounts[1203]), 6, "a new Alliance kill is beyond the Horde-only import")
    Rarity.db.profile.groups.mounts = { umberAlliance }
    change(run(), 1203, "reward", 6, 15)
    equal(atlas.kills(mounts[1203]), 15, "the first Alliance snapshot can already cover the Alliance kill")
    equal(run().updated, 0, "reimporting the first Alliance snapshot keeps its overlap")
    UnitFactionGroup = previousFaction
end

do
    local ids = { 1776, 1777, 1778, 1779, 1781, 1782, 1783 }
    local rows, entries, original = {}, MountAtlasAccountDB.rarityImport.entries, {}
    local records, character = MountAtlasAccountDB.acquisitionAttempts, MountAtlasAccountDB.characters[player]
    atlas.timeRiftSources = catalog.timeRiftSources
    for _, id in ipairs(ids) do
        local definitions = catalog.attemptStages[id]
        local reward = definitions.reward
        atlas.mounts[#atlas.mounts + 1] = { id = id, journalOnly = true }
        atlas.attemptStages[id], atlas.lootItems[id] = definitions, catalog.lootItems[id]
        rows[#rows + 1] = { type = "MOUNT", method = "USE", itemId = reward.item, items = { 207583 },
            attempts = 44, realAttempts = 34, found = true }
        local legacy = { total = 36, source = 36, deltaByGUID = { [player] = 3 } }
        local receipt = { attempts = 35, source = "rarity", item = reward.item }
        entries[reward.key], entries[id], records[reward.key] = legacy, copy(legacy), receipt
        original[id] = { legacy = copy(legacy), receipt = copy(receipt) }
        character.stageAttempts[reward.key], character.stageAttempts["rift:" .. id] = 2, 1
    end

    rows[#rows + 1] = { type = "MOUNT", method = "USE", itemId = rows[1].itemId, items = { 999999 }, attempts = 80 }
    Rarity.db.profile.groups.mounts = rows
    local rifts = run()
    equal(rifts.count, #ids, "the mixed rift mount histories transfer to the shared counter")
    equal(rifts.skipReasons.incompatible, 1, "a different container cannot contribute to rift history")
    for _, id in ipairs(ids) do
        local mount = { id = id }
        local reward = atlas.attemptStages[id].reward
        local progress = atlas.timeRiftAttemptProgress(mount)
        equal(progress.finals, 1, "preserve independent local finals")
        equal(progress.boxes, 2, "preserve independently recorded box openings")
        equal(atlas.withImportedRiftAttempts(mount), 44, "initial foreign and local rift histories may overlap")
        equal(atlas.withImportedAttempts({ id = reward.key }, 2), 2, "ignore an old imported stage floor")
        equal(atlas.kills(mount), 0, "ignore the old imported mount floor")
        equal(atlas.acquisitionAttempts(reward.key), nil, "skip the mixed success counter")
        assert(same(original[id].legacy, entries[reward.key]), "the old stage entry remains saved")
        assert(same(original[id].legacy, entries[id]), "the old mount entry remains saved")
        assert(same(original[id].receipt, records[reward.key]), "the old reward result remains saved")
        atlas.rememberAcquisition(reward.key, 1, reward.item, nil, true, nil, "riftFinal", 3)
        equal(atlas.acquisitionAttempts(reward.key).attempts, 1, "the old mixed history does not hide verified local loot")
    end
    equal(run().updated, 0, "re-importing the same rift history is idempotent")
    local id = ids[1]
    character.stageAttempts["rift:" .. id] = 2
    character.stageAttempts["mount:" .. id] = 3
    equal(atlas.withImportedRiftAttempts({ id = id }), 46, "new local finale and box each advance the shared history")
    rows[1].attempts = 45
    change(run(), id, "coverage", 46, 46)
    rows[1].attempts = 48
    change(run(), id, "reward", 46, 48)
    local lateAlt = "Player-rift-alt"
    MountAtlasAccountDB.characters[lateAlt] = { stageAttempts = { ["rift:" .. id] = 2 } }
    rows[1].attempts = 50
    change(run(), id, "coverage", 50, 50)
    character.stageAttempts["mount:" .. id] = 4
    local other = "Player-other-rift"
    MountAtlasAccountDB.characters[other] = { stageAttempts = { ["rift:" .. id] = 1 } }
    rows[1].attempts = 51
    change(run(), id, "coverage", 52, 52)
    assert(atlas.removeAccountCharacter(lateAlt))
    equal(atlas.withImportedRiftAttempts({ id = id }), 52, "only one of two later rift attempts can be covered")
    assert(atlas.removeAccountCharacter(other))
    equal(atlas.withImportedRiftAttempts({ id = id }), 51, "a later box cannot overlap the removed alt's rifts")
    assert(atlas.clearRarityImport())
    for _, id in ipairs(ids) do
        local reward = atlas.attemptStages[id].reward
        equal(atlas.withImportedRiftAttempts({ id = id }), id == ids[1] and 6 or 3, "clearing imports preserves native totals")
        equal(atlas.acquisitionAttempts(reward.key).attempts, 1, "clearing imports preserves verified rift loot")
        equal(atlas.timeRiftAttemptProgress({ id = id }).boxes, id == ids[1] and 4 or 2, "clearing imports preserves local box openings")
    end
    assert(atlas.clearAttemptStatistics())
    equal(character.factionRewardAttempts, nil, "an explicit full statistics reset clears native source attribution")
end

do
    local turtle = { id = 312, journalOnly = true }
    local fishingKey, garrisonKey = "mount:312", "mount:312:garrison"
    local character = assert(atlas.currentAttemptCharacter())
    character.stageAttempts[fishingKey], character.stageAttempts[garrisonKey] = 5, 2
    local fishing = { type = "MOUNT", method = "FISHING", spellId = 64731, itemId = 46109,
        attempts = 24, found = true, realAttempts = 23 }
    local npc = { type = "MOUNT", method = "NPC", spellId = 64731, itemId = 46109, attempts = 100,
        npcs = { 81171, 85715 } }
    Rarity.db.profile = { groups = { mounts = { fishing, npc } } }
    local imported = run()
    equal(imported.updated, 1, "Rarity imports only the turtle's original fishing stage")
    equal(imported.skipReasons.unit_mismatch, 1, "Rarity NPC history cannot become a fishing attempt")
    equal(atlas.rewardAttemptProgress(turtle).attempts, 24, "Rarity keeps the fishing floor in its stage")
    equal(atlas.rewardAttemptProgress(turtle, garrisonKey).attempts, 2, "local garrison attempts stay independent")
    local award = assert(atlas.acquisitionAttempts(fishingKey))
    equal(award.attempts, 23, "the upstream fishing success keeps its original count")
    equal(award.routeKey, fishingKey, "the imported success belongs only to the matching fishing route")
    equal(run().updated, 0, "the turtle's fishing floor is idempotent")
end

do
    local stageKey = "mount:395"
    assert(atlas.tracksBossLoot(azure.id) and atlas.tracksBossLoot(northWind.id))
    assert(atlas.stageAttemptDefinition(stageKey), "the keystone reward also has a fall-through stage")

    local chest = { type = "MOUNT", method = "BOSS", spellId = azure.spell, itemId = 43952,
        attempts = 60, found = true, realAttempts = 50 }
    local kill = { type = "MOUNT", method = "ENCOUNTER", itemId = 63040,
        attempts = 30, found = true, realAttempts = 25 }
    Rarity.db.profile = { groups = { mounts = { chest, kill } },
        accountWideStatistics = { [offline] = { statistics = { [1391] = 10, [1394] = 20 } } } }
    local blocked = run()
    equal(blocked.count, 0, "kill-only counters and awards do not import as reward openings")
    equal(blocked.skipReasons.unit_mismatch, 2, "both boss rows report the mismatched unit")
    local entries = MountAtlasAccountDB.rarityImport.entries
    equal(entries[azure.id], nil, "no numeric floor from Rarity kills")
    equal(entries[stageKey], nil, "no floor through the item-only stage fallback")
    equal(atlas.acquisitionAttempts("mount:246"), nil, "no numeric-counter award")
    equal(atlas.acquisitionAttempts(stageKey), nil, "no fallback stage award")
    equal(atlas.savedStatisticAttempts(azure.id), 0, "no character statistics from kill snapshots")

    local character = assert(atlas.currentAttemptCharacter())
    character.statistics[azure.id] = 3
    local priorHistory = { total = 15, source = 14, deltaByGUID = { [player] = 2 } }
    local priorStage = { total = 8, source = 8, mountIDs = { northWind.id }, deltaByGUID = {} }
    entries[azure.id], entries[stageKey] = priorHistory, priorStage
    local award = assert(atlas.rememberAcquisition(stageKey, 7, 63040))
    award.source = "rarity"
    equal(run().updated, 0, "reimport leaves older boss history in place")
    equal(atlas.kills(azure), 17, "keep the historical numeric floor and prior delta")
    equal(atlas.rewardAttemptProgress(northWind).attempts, 8, "keep the historical stage floor")
    equal(atlas.acquisitionAttempts(stageKey), award, "keep the earlier saved award")

    local previousInstance = GetInstanceInfo
    GetInstanceInfo = function() return "Eye of Eternity", "raid", 3, nil, nil, nil, nil, 616 end
    trackingEvents.ENCOUNTER_END("ENCOUNTER_END", 1094, "Malygos", 3, 10, 1)
    atlas.recordBossRewardLoot(character, { ["GameObject-0-1-2-3-193905-201"] = 193905 }, {}, time)
    GetInstanceInfo = function() return "Vortex Pinnacle", "party", 8, nil, nil, nil, nil, 657 end
    atlas.recordBossRewardLoot(character, { ["GameObject-0-1-2-3-389539-202"] = 389539 }, {}, time)
    GetInstanceInfo = previousInstance
    equal(run().updated, 0, "the same Rarity kills do not absorb the new local opening")
    equal(entries[azure.id], priorHistory, "the numeric floor has not been rebased")
    equal(entries[stageKey], priorStage, "the stage floor has not been rebased")
    equal(atlas.kills(azure), 18, "one local opening advances the legacy numeric total")
    equal(atlas.rewardAttemptProgress(northWind).attempts, 9, "one local opening advances the legacy stage total")

    chest.statisticId = { 1391, 1394 }
    kill.encounters, kill.npcs = { 1041 }, { 43873 }
    local approved = run()
    change(approved, azure.id, "reward", 18, 60)
    change(approved, northWind.id, "stage", 9, 30, stageKey)
    equal(approved.skipped, 0, "matching boss identities allow history on both counter types")
    equal(atlas.acquisitionAttempts("mount:246"), nil, "lifetime statistics cannot confirm acquisition")
    equal(atlas.acquisitionAttempts(stageKey), award, "import does not replace the existing receipt")
    equal(atlas.savedStatisticAttempts(azure.id), 4, "Rarity character snapshots are separate from the shared attempt total")
    equal(run().updated, 0, "verified boss history is idempotent")
end

do
    assert(atlas.clearAttemptStatistics())
    local ids = { 445, 247, 442, 995, 1293, 1053, 1040, 1471, 415, 1406, 478, 1481, 444, 246, 3058 }
    local rows, known = {}, {}
    for _, mount in ipairs(atlas.mounts) do known[mount.id] = mount end
    for _, id in ipairs(ids) do
        local reward = catalog.attemptStages[id].reward
        if not known[id] then atlas.mounts[#atlas.mounts + 1] = { id = id, journalOnly = true } end
        atlas.attemptStages[id], atlas.lootItems[id] = catalog.attemptStages[id], catalog.lootItems[id]
        atlas.killStatistics[id] = catalog.killStatistics[id]
        local method = id == 1481 and "ENCOUNTER" or ((id == 995 or id == 3058) and "NPC" or "BOSS")
        rows[#rows + 1] = { type = "MOUNT", method = method, itemId = reward.item, attempts = 26,
            statisticId = catalog.killStatistics[id], encounters = reward.encounters,
            instanceDifficulties = id == 415 and { [3] = true, [4] = true, [5] = true, [6] = true } or nil }
        assert(atlas.tracksBossLoot(id), "test fixture must have a loot-based boss route")
    end
    Rarity.db.profile = { groups = { mounts = rows } }
    local allBosses = run()
    equal(allBosses.updated, #ids, "all exact Rarity boss records reach their corresponding counters")
    equal(allBosses.skipped, 0, "no exact boss record is rejected")
    equal(run().updated, 0, "all exact Rarity boss records are unchanged on repeat")
    rows[#rows + 1] = { type = "MOUNT", method = "BOSS", itemId = 78919, attempts = 100, statisticId = { 6161 } }
    local mismatch = run()
    equal(mismatch.updated, 0, "an incomplete set of boss statistics cannot raise a verified counter")
    equal(mismatch.skipReasons.unit_mismatch, 1, "an incomplete set of boss statistics is reported")
end

do
    local previousInstance = GetInstanceInfo
    local function verifyPendingLoot(source, mode, encounter, loot, raw, count)
        assert(atlas.clearAttemptStatistics())
        local character = assert(atlas.currentAttemptCharacter())
        source.attempts = 30
        Rarity.db.profile = { groups = { mounts = { source } } }
        equal(run().updated, 1, "Rarity establishes the boss history")
        equal(count(), 30, "the imported total is displayed")
        trackingEvents.ENCOUNTER_END("ENCOUNTER_END", encounter, "Boss", mode, 5, 1)
        trackingEvents.BOSS_KILL("BOSS_KILL", encounter, "Boss")
        equal(count(), 30, "winning the encounter defers the local attempt")
        equal(raw(), 0, "no local attempt is confirmed before opening loot")
        source.attempts = 31
        equal(run().updated, 1, "Rarity imports the pending encounter")
        equal(count(), 31, "Rarity advances the shared total")
        equal(run().updated, 0, "a repeated import does not consume the pending loot confirmation")
        atlas.recordBossRewardLoot(character, loot.objects or {}, loot.creatures or {}, time)
        atlas.recordBossRewardLoot(character, loot.objects or {}, loot.creatures or {}, time)
        equal(count(), 31, "opening loot does not count the imported encounter twice")
        equal(raw(), 1, "the opening remains independently confirmed")
        assert(atlas.clearRarityImport())
        equal(count(), 1, "clearing Rarity retains the confirmed opening")
    end

    GetInstanceInfo = function() return "Eye of Eternity", "raid", 4, nil, nil, nil, nil, 616 end
    verifyPendingLoot({ type = "MOUNT", method = "BOSS", spellId = azure.spell, itemId = 43952,
        statisticId = { 1391, 1394 } }, 4, 1094,
        { objects = { ["GameObject-0-1-616-1-193967-203"] = 193967 } },
        function() return atlas.rawKills(azure, true) end, function() return atlas.kills(azure) end)

    GetInstanceInfo = function() return "Vortex Pinnacle", "party", 2, nil, nil, nil, nil, 657 end
    verifyPendingLoot({ type = "MOUNT", method = "ENCOUNTER", itemId = 63040,
        encounters = { 1041 }, npcs = { 43873 } }, 2, 1041,
        { creatures = { ["Creature-0-1-657-1-43873-204"] = 43873 } },
        function() return atlas.rawStageAttempts("mount:395") end,
        function() return atlas.rewardAttemptProgress(northWind).attempts end)
    GetInstanceInfo = previousInstance
end

do
    assert(atlas.clearAttemptStatistics())
    local native = { type = "MOUNT", method = "NPC", spellId = 101, attempts = 8 }
    local boss = { type = "MOUNT", method = "BOSS", spellId = 104, attempts = 10 }
    local prerequisite = { type = "ITEM", method = "ENCOUNTER", itemId = stage.item, attempts = 8 }
    local profile = { groups = { mounts = { native, boss }, items = { prerequisite } } }
    Rarity.db.profile = profile
    run()

    local guid = "Player-import-alt"
    MountAtlasAccountDB.characters[guid] = { kills = { rare = 1 }, stageAttempts = { [stage.key] = 1 } }
    atlas.recordImportedAttempt(rare, guid)
    atlas.recordImportedStatistic(stage.key, guid, 1)
    boss.attempts = 11
    equal(run().updated, 1, "a different changed source does not rebase unchanged import history")
    equal(atlas.kills(rare), 9, "the unchanged imported mount keeps the new attempt")
    equal(atlas.withImportedAttempts({ id = stage.key }, atlas.rawStageAttempts(stage.key)), 9,
        "the unchanged imported prerequisite keeps the new attempt")
    assert(atlas.removeAccountCharacter(guid))
    equal(atlas.kills(rare), 8, "removing an alt still removes its local mount attempt")
    equal(atlas.withImportedAttempts({ id = stage.key }, atlas.rawStageAttempts(stage.key)), 8,
        "removing an alt still removes its local prerequisite attempt")

    local secondAlt = "Player-covered-import-alt"
    MountAtlasAccountDB.characters[secondAlt] = { kills = { rare = 2 } }
    atlas.recordImportedAttempt(rare, secondAlt)
    atlas.recordImportedAttempt(rare, secondAlt)
    native.attempts = 9
    change(run(), 1, "coverage", 10, 10)
    equal(run().updated, 0, "matched ordinary history is unchanged after confirming coverage")
    local entry = MountAtlasAccountDB.rarityImport.entries[rare.id]
    equal(entry.overlapLimits[secondAlt], 2, "only attempts known at import could overlap")
    entry.overlapLimits = nil
    atlas.initializeIslandImports()
    equal(atlas.kills(rare), 10, "loading a legacy aggregate does not invent attempts")
    local later = "Player-later-alt"
    MountAtlasAccountDB.characters[later] = { kills = { rare = 1 } }
    atlas.recordImportedAttempt(rare, later)
    equal(atlas.kills(rare), 11, "a new character advances the merged total")
    atlas.initializeIslandImports()
    assert(atlas.removeAccountCharacter(secondAlt))
    equal(atlas.kills(rare), 10, "removing the covered character preserves a later attempt from another GUID")
    equal(run().updated, 0, "reimport cannot reassign old coverage")
    equal(atlas.kills(rare), 10, "the later attempt survives repeated imports")
    assert(atlas.removeAccountCharacter(later))
    equal(atlas.kills(rare), 9, "only the Rarity-backed share survives removing the covered alt")

    trackingEvents.PLAYER_REGEN_DISABLED("PLAYER_REGEN_DISABLED")
    local getStatistic = GetStatistic
    GetStatistic = function(id) if id == 504 then return "5" end end
    profile.accountWideStatistics = { [player] = { statistics = { [504] = 5 } } }
    equal(run().updated, 1, "a simultaneous Rarity snapshot does not hide a native kill")
    equal(atlas.rawKills({ id = 4 }), 5, "the native statistic is saved")
    equal(atlas.kills({ id = 4 }), 12, "the native kill is credited once above the Rarity floor")
    GetStatistic = getStatistic
end

do
    assert(atlas.clearAttemptStatistics())
    local source = { type = "MOUNT", method = "NPC", spellId = 101, attempts = 8 }
    Rarity.db.profile = { groups = { mounts = { source } } }
    run()
    local function add(guid, count)
        MountAtlasAccountDB.characters[guid] = { kills = { rare = count } }
        for i = 1, count do atlas.recordImportedAttempt(rare, guid) end
    end
    local a, b, c = "Player-early", "Player-later-b", "Player-later-c"
    add(a, 2)
    source.attempts = 9
    change(run(), 1, "coverage", 10, 10)
    add(b, 1)
    add(c, 1)
    source.attempts = 10
    change(run(), 1, "coverage", 12, 12)
    assert(atlas.removeAccountCharacter(a))
    equal(atlas.kills(rare), 11, "only the second increase could cover B and C together")
    equal(run().updated, 0, "reimport after deletion preserves both time boundaries")
    assert(atlas.removeAccountCharacter(b))
    equal(atlas.kills(rare), 10, "the remaining C roll can still be covered")
    atlas.recordImportedAttempt(rare, c)
    equal(atlas.kills(rare), 11, "the next roll on C is independent")
    source.attempts = 11
    change(run(), 1, "coverage", 11, 11)
    assert(not MountAtlasAccountDB.rarityImport.entries[rare.id].overlapBounds,
        "fully covered periods do not accumulate snapshots")
    assert(atlas.removeAccountCharacter(c))
    equal(atlas.kills(rare), 11, "removing the final character preserves only the source")
    MountAtlasAccountDB.rarityImport.entries[rare.id] = { total = 15, source = 14, deltaByGUID = { [player] = 2 } }
    source.attempts = 16
    change(run(), 1, "coverage", 17, 17)
    equal(atlas.kills(rare), 17, "legacy coverage grows from the saved floor even when source was smaller")
end

do
    local reins = assert(catalog.quantumCourser)
    atlas.quantumCourser = reins
    local owners = {}
    for id, spell in pairs(reins.mounts) do
        owners[#owners + 1] = id
        atlas.mounts[#atlas.mounts + 1] = { id = id, journalName = "Mount " .. id, spell = spell }
    end
    table.sort(owners)
    local source = { type = "ITEM", method = "ENCOUNTER", itemId = 208216, encounters = { 2673 }, npcs = { 199000 },
        instanceDifficulties = { [23] = true }, attempts = 12, found = true, realAttempts = 7 }
    local items = { ["Reins of the Quantum Courser"] = source, copy = copy(source) }
    local profile = { groups = { items = items, mounts = { copy(source) } } }
    MountAtlasAccountDB = { characters = { [player] = { stageAttempts = {} } } }
    -- Rarity uses AceDB defaults. A saved-only profile can lack the item and encounter IDs.
    Rarity = nil
    RarityDB = { profileKeys = { ["Tester - Realm"] = "Active" }, profiles = {
        Active = { groups = { items = { ["Reins of the Quantum Courser"] = { attempts = 99 } } } },
        Other = profile,
    } }
    equal(run().updated, 0, "a name-only active profile and inactive histories cannot seed the reins")

    Rarity = { db = { profile = profile } }
    for name, patch in pairs({ wrongMode = { instanceDifficulties = { [2] = true } },
        extraMode = { instanceDifficulties = { [23] = true, [8] = true } },
        missingMode = { instanceDifficulties = {} }, wrongBoss = { encounters = { 1822 } },
        wrongNPC = { npcs = { 184125 } }, wrongUnit = { method = "NPC" },
        mount = { type = "MOUNT", spellId = reins.mounts[69] } }) do
        local invalid = copy(source)
        invalid.attempts = 800
        for key, value in pairs(patch) do invalid[key] = value end
        items[name] = invalid
    end
    local result = run()
    equal(result.updated, 1, "the shared reins appear once across all eligible mounts")
    equal(result.count, 1, "the reins count as one imported reward")
    equal(result.skipped, 8, "incompatible groups, encounter, creature, method and modes are skipped")
    local value = change(result, reins.key, "stage", 0, 12, reins.key)
    equal(#result.changes[1].values, 1, "duplicate Rarity records do not repeat the reins metric")
    equal(value.item, reins.item, "the preview labels the reins")
    equal(value.role, "item", "the preview marks the shared item stage")
    local entries = MountAtlasAccountDB.rarityImport.entries
    assert(same(entries, { [reins.key] = { total = 12, source = 12, deltaByGUID = {}, mountIDs = owners } }),
        "all cards share one imported counter and no mount-specific acquisition")
    assert(not next(MountAtlasAccountDB.acquisitionAttempts or {}), "finding reins cannot identify the mount")
    local repeated = run()
    equal(repeated.updated, 0, "a repeated reins import is idempotent")
    equal(repeated.unchanged, 1, "the unchanged reins count once")

    local function attempts()
        return atlas.withImportedAttempts({ id = reins.key }, atlas.rawStageAttempts(reins.key))
    end
    MountAtlasAccountDB.characters[player].stageAttempts[reins.key] = 1
    atlas.recordImportedStatistic(reins.key, player, 1)
    equal(attempts(), 13, "eligible kills after an imported find still count")
    source.attempts = 13
    local covered = run()
    equal(covered.updated, 1, "Rarity can cover the same local kill")
    change(covered, reins.key, "coverage", 13, 13, reins.key)
    equal(attempts(), 13, "the same Deios kill is counted once")
    Rarity.db.profile = { groups = { items = { older = items.copy } } }
    equal(run().updated, 0, "a smaller profile cannot reset the lifetime total")
    equal(attempts(), 13, "switching profiles retains already covered attempts")

    -- This profile tracks Deios on Mythic only. A raised import can never cover a keystone chest.
    MountAtlasAccountDB.characters[player].stageAttempts[reins.key .. ":keystone"] = 2
    local mount = { id = owners[1], spell = reins.mounts[owners[1]] }
    equal(atlas.quantumCourserAttemptProgress(mount).attempts, 15, "the shared counter adds the two chest openings")
    items.copy.attempts = 14
    local raised = run()
    change(raised, reins.key, "stage", 15, 16, reins.key)
    equal(atlas.quantumCourserAttemptProgress(mount).attempts, 16, "both openings survive a higher boss import")
    equal(run().updated, 0, "reimporting the boss neither duplicates nor replaces the chest history")

    local id = owners[1]
    Rarity.db.profile.groups.mounts = { { type = "MOUNT", method = "NPC", spellId = reins.mounts[id], attempts = 4 } }
    items.copy.attempts = 15
    local mixed = run()
    equal(mixed.updated, 2, "an independent mount drop and the reins both appear")
    change(mixed, id, "reward", 0, 4)
    local shared = change(mixed, reins.key, "stage", 16, 17, reins.key)
    local saved = MountAtlasAccountDB.rarityImport
    saved.changes = {
        { id = id, values = { shared, mixed.changes[1].values[1] } },
        { id = owners[2], values = { shared } },
        { id = owners[3], values = { shared } },
    }
    saved.updated, saved.count = 3, 3
    local before = copy(saved)
    local summary = atlas.rarityImportSummary()
    equal(summary.updated, 2, "old summaries group only the shared item")
    equal(summary.count, 2, "the saved summary totals agree with its list")
    assert(summary.changes == atlas.rarityImportSummary().changes, "refreshing settings keeps the same summary open")
    change(summary, id, "reward", 0, 4)
    change(summary, reins.key, "stage", 16, 17, reins.key)
    assert(same(before, saved), "displaying an old summary does not rewrite it")
end

print("PawAtlas Rarity import passed: account history, faction history, time rifts, idempotence, profile changes, skips, reset, cages, eggs, collections, events, chest attempts and Quantum Courser reins")
