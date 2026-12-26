-- Run from the repository root: lua5.1 tools/test_lifecycle.lua
assert(_VERSION == "Lua 5.1", "This test requires Lua 5.1")

local function equal(actual, expected, scenario)
    assert(actual == expected, ("%s: expected %s, got %s"):format(scenario, tostring(expected), tostring(actual)))
end

local frames, callbackErrors = {}, {}
local frame = {}
function frame:RegisterEvent(event) self.events[event] = true end
function frame:RegisterUnitEvent(event, unit)
    self.events[event] = true
    self.units = self.units or {}
    self.units[event] = unit
end
function frame:UnregisterEvent(event) self.events[event] = nil end
function frame:SetScript(script, handler)
    equal(script, "OnEvent", "frame script")
    self.onEvent = handler
end
function CreateFrame()
    local instance = setmetatable({ events = {} }, { __index = frame })
    frames[#frames + 1] = instance
    return instance
end
function geterrorhandler()
    return function(message) callbackErrors[#callbackErrors + 1] = tostring(message) end
end
function securecallfunction(callback, ...) return callback(...) end
local stockXpcall = xpcall
function xpcall(callback, onError, ...)
    -- Retail's xpcall forwards arguments. Stock Lua 5.1's xpcall only takes two.
    local args, count = { ... }, select("#", ...)
    return stockXpcall(function() return callback(unpack(args, 1, count)) end, onError)
end
local function fire(event, ...)
    for _, instance in ipairs(frames) do
        if instance.events[event] and (not instance.units or not instance.units[event] or instance.units[event] == (...)) then
            instance.onEvent(instance, event, ...)
        end
    end
    assert(#callbackErrors == 0, event .. ": " .. table.concat(callbackErrors, "\n"))
end

local loggedIn, lootGUID, statistic, raidRequests = false, nil, 11, 0
local massLoot
local now, player = 1000, "Player-test"
local playerClass
SlashCmdList = {}
function GetLocale() return "enUS" end
function IsLoggedIn() return loggedIn end
function UnitGUID(unit) if unit == "player" then return player end end
function UnitClass(unit) if unit == "player" then return "Localized class", playerClass end end
function GetTime() return now end
function GetServerTime() return now end
LOOT_ITEM_SELF = "You receive loot: %s."
function GetInstanceInfo() return "Raid", "raid", 16, nil, nil, nil, nil, 101 end
function GetStatistic(id)
    equal(id, 12763, "King Dazar kill statistic ID")
    return tostring(statistic)
end
function GetNumLootItems() return massLoot and #massLoot or 1 end
function GetLootSourceInfo(slot)
    if massLoot then return unpack(massLoot[slot]) end
    if lootGUID then return lootGUID, 1 end
end
function RequestRaidInfo() raidRequests = raidRequests + 1 end
C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 3600 end }
local refreshTimers = {}
C_Timer = { After = function(delay, callback)
    if delay == 0 then refreshTimers[#refreshTimers + 1] = callback end
end }

local boss = { id = 1, countKey = "boss", encounter = 401, map = 101, difficulties = { [16] = true } }
local oldBoss = { id = 2, countKey = "legacy", encounter = 402, difficulties = { [16] = true } }
local rare = { id = 3, countKey = "rare", npcs = { 601 } }
local stage = { key = "mount:4", method = "ENCOUNTER", encounters = { 401 } }
local stageRare = { key = "mount:6", method = "NPC", npcs = { 601 } }
local stageZone = { key = "mount:7", method = "ZONE", zones = { 1536 } }
local statisticCatalog = {}
local withLocale = dofile("tools/test_locale_fixture.lua")
withLocale(statisticCatalog)
assert(loadfile("Data/Rares.lua"))("PawAtlas", statisticCatalog)
assert(loadfile("Data/JournalData.lua"))("PawAtlas", statisticCatalog)
assert(loadfile("Data/ReferenceNames.lua"))("PawAtlas", statisticCatalog)
assert(loadfile("Data/LootSources.lua"))("PawAtlas", statisticCatalog)
assert(loadfile("Data/Mounts.lua"))("PawAtlas", statisticCatalog)
local gorespineStage = statisticCatalog.attemptStages[1373].reward
local gorespine = { id = 1373, countKey = "1373", name = gorespineStage.name, npcs = gorespineStage.npcs }
local bloodtusk = statisticCatalog.lootByNPC[162819][1]
local atlas = {
    mounts = { boss, oldBoss, rare, { id = 4, journalOnly = true }, gorespine, bloodtusk },
    attemptStages = { [478] = statisticCatalog.attemptStages[478], [4] = { reward = stage }, [6] = { reward = stageRare }, [7] = { reward = stageZone },
        [1372] = statisticCatalog.attemptStages[1372], [1373] = { reward = gorespineStage },
        [415] = statisticCatalog.attemptStages[415], [1219] = statisticCatalog.attemptStages[1219],
        [1481] = statisticCatalog.attemptStages[1481] },
    dropSourceInfo = { [415] = statisticCatalog.dropSourceInfo[415], [478] = statisticCatalog.dropSourceInfo[478],
        [1219] = statisticCatalog.dropSourceInfo[1219], [1481] = statisticCatalog.dropSourceInfo[1481] },
    challengeLootContainers = { [1481] = statisticCatalog.challengeLootContainers[1481] },
    killStatistics = { [1040] = { 12763 } },
    killStatisticSources = statisticCatalog.killStatisticSources,
    quantumCourser = statisticCatalog.quantumCourser,
    lootByNPC = { [601] = { rare }, [162690] = { gorespine }, [162819] = statisticCatalog.lootByNPC[162819] },
    lootFrequencies = { [1373] = "daily", [1372] = statisticCatalog.lootFrequencies[1372] },
    npcLootQuests = { [1372] = statisticCatalog.npcLootQuests[1372] },
    achievementSources = { [262] = statisticCatalog.achievementSources[262],
        [271] = statisticCatalog.achievementSources[271] },
    questMountRewards = { [186] = statisticCatalog.questMountRewards[186],
        [780] = statisticCatalog.questMountRewards[780], [1653] = statisticCatalog.questMountRewards[1653] },
    questAcquisitionChains = { [1391] = { spell = 333027, unlock = 61188, finalQuest = 62046, guaranteedReward = true } },
    lootItems = {},
    lootFrequency = function() return "weekly" end,
}
atlas.warfrontLoot = statisticCatalog.warfrontLoot
atlas.lootByNPC[142437] = statisticCatalog.lootByNPC[142437]
atlas.lootFrequencies[1183] = "warfront"
local planMigrations, detailRefreshes, snapshots = 0, 0, {}
function atlas.planTargets()
    planMigrations = planMigrations + 1
    equal(atlas.getLocale(), "enUS", "client locale before plan initialization")
    assert(MountAtlasDB.plan[1], "legacy planner data missing")
end
function atlas.capturePlanSnapshot(ready) snapshots[#snapshots + 1] = ready end
function atlas.refreshDetails() detailRefreshes = detailRefreshes + 1 end

-- LoadSavedVariablesFirst makes the preferred language available before Data and UI.
MountAtlasDB = {
    kills = { legacy = 4.9, broken = "4" },
    visits = { legacy = { kill = 1900 } },
    lastLoot = { expired = now },
    plan = { [1] = true },
}
MountAtlasAccountDB = {
    settings = { language = "ruRU", chatMessages = false },
    characters = { offline = { stageDaily = { legacy = 1800 } } },
}

-- Follow the production TOC order without loading the catalog or creating UI.
local coreFiles = {
    ["Core/Addon.lua"] = true, ["Core/Locale.lua"] = true,
    ["Core/Tracking.lua"] = true, ["Core/Dreamseed.lua"] = true, ["Core/AttemptStages.lua"] = true, ["Core/WarbandQuests.lua"] = true,
    ["Locales/enUS_Sources.lua"] = true,
}
local tocPaths, loaded = {}, {}
for path in io.lines("PawAtlas.toc") do
    path = path:match("^%s*(.-)%s*$"):gsub("\\", "/")
    tocPaths[#tocPaths + 1] = path
    if path == "Core/Locale.lua" then
        assert(table.concat(tocPaths, "\n"):find("## LoadSavedVariablesFirst: 1\n", 1, true), "load saved language before locale setup")
    end
    if coreFiles[path] or path:match("^Locales/") or path:match("^Libs/LibStub/.*%.lua$") or path:match("^Libs/CallbackHandler%-1%.0/.*%.lua$")
        or path:match("^Libs/Ace[%a]+%-3%.0/.*%.lua$") then
        assert(loadfile(path))("PawAtlas", atlas)
        loaded[path] = true
    end
end
for path in pairs(coreFiles) do assert(loaded[path], "missing TOC entry: " .. path) end

fire("ADDON_LOADED", "PawAtlas")
fire("ADDON_LOADED", "OtherAddon")
local character = assert(MountAtlasAccountDB.characters[player], "current character was not initialized")
equal(character.class, nil, "unavailable current class stays unknown")
equal(MountAtlasAccountDB.characters.offline.class, nil, "offline character class is not inferred")
equal(planMigrations, 1, "planner initialized once")
equal(MountAtlasAccountDB.settings.language, "ruRU", "legacy language setting left intact")
equal(character.kills.legacy, 4, "legacy attempts migrated")
equal(MountAtlasDB.kills.broken, nil, "invalid legacy attempt removed")
equal(MountAtlasDB.lastLoot.expired, nil, "expired corpse GUID removed")
equal(MountAtlasDB.lastAttempts["encounter:legacy:16"], 1900, "saved single-difficulty lock migrated")
equal(MountAtlasAccountDB.stageDaily.legacy, 1800, "legacy account stage lock migrated")
equal(atlas.stageAttemptDefinition(stage.key), stage, "native stages initialized")
for _, event in ipairs({ "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_SUCCEEDED",
    "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_FAILED_QUIET", "UNIT_SPELLCAST_INTERRUPTED" }) do
    local registered = false
    for _, instance in ipairs(frames) do
        if instance.events[event] then
            registered = true
            equal(instance.units and instance.units[event], "player", "spell events only observe player")
        end
    end
    assert(registered, "missing player spell event: " .. event)
end

loggedIn = true
playerClass = "MAGE"
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD", true, false)
equal(character.class, "MAGE", "login enriches the current character class")
for _, entry in ipairs(atlas.accountCharacters()) do
    equal(entry.class, entry.guid == player and "MAGE" or nil, "account roster exposes only known class tokens")
end
playerClass = nil
atlas.currentAttemptCharacter()
equal(character.class, "MAGE", "unavailable API preserves the last known class")
equal(raidRequests, 1, "first world entry requests lockouts")
equal(MountAtlasDB.visits.boss.visit, 4600, "first world entry records visit")
equal(character.statistics[1040], 11, "first world entry reads character statistic")
equal(snapshots[#snapshots], false, "first world snapshot waits for raid data")

fire("ENCOUNTER_END", 401, "Boss", 16, 20, 0)
equal(character.kills.boss, nil, "failed encounter leaves boss counter unchanged")
equal(atlas.rawStageAttempts(stage.key), 0, "failed encounter leaves stage counter unchanged")
fire("ENCOUNTER_END", 401, "Boss", 16, 20, 1)
equal(character.kills.boss, 1, "successful encounter counts the boss")
equal(atlas.rawStageAttempts(stage.key), 1, "successful encounter reaches native stages")
fire("BOSS_KILL", 401, "Boss")
fire("BOSS_KILL", 402, "Legacy boss")
equal(character.kills.boss, 1, "encounter and boss events count one kill")
equal(atlas.rawStageAttempts(stage.key), 1, "native stage counts the shared events once")
equal(character.kills.legacy, 4, "persisted lock prevents recount after reload")

fire("LOOT_READY")
equal(character.kills.rare, nil, "loot without a source GUID")
lootGUID = "Creature-0-1-2-3-601-000000001"
fire("LOOT_OPENED", false, false)
equal(character.kills.rare, 1, "loot opened resolves the late corpse GUID")
equal(atlas.rawStageAttempts(stageRare.key), 1, "late corpse GUID reaches the stage without a journal entry")
fire("LOOT_READY")
fire("LOOT_OPENED", false, false)
equal(character.kills.rare, 1, "late corpse GUID counts once across loot events")
lootGUID = "Creature-0-1-2-3-601-000000002"
fire("LOOT_OPENED", false, true)
equal(character.kills.rare, 1, "item-origin loot does not count as creature loot")
equal(atlas.rawStageAttempts(stageRare.key), 1, "item-origin loot does not count as a creature stage")

fire("LOOT_CLOSED")
massLoot = {}
for slot = 1, 8 do
    massLoot[slot] = { lootGUID, 1, "Creature-0-1-2-3-601-000000003", 1 }
end
local stagedCredits = 0
atlas.recordBrokerAttempt = function(credited)
    if credited[6] then stagedCredits = stagedCredits + 1 end
end
fire("LOOT_READY")
fire("LOOT_OPENED", false, false)
fire("LOOT_CLOSED")
massLoot = nil
atlas.recordBrokerAttempt = nil
equal(stagedCredits, 1, "a multi-corpse loot window sends one batch of stage credits")
equal(character.kills.rare, 3, "mass loot immediately tracks each distinct corpse once")
equal(atlas.rawStageAttempts(stageRare.key), 3, "mass loot immediately saves the matching stages")
equal(#refreshTimers, 1, "native and stage updates share one pending refresh")
equal(detailRefreshes, 1, "loot events do not redraw synchronously")
table.remove(refreshTimers, 1)()
equal(detailRefreshes, 2, "mass loot redraws once")
equal(#snapshots, 2, "mass loot captures one planner snapshot")

fire("UPDATE_INSTANCE_INFO")
equal(snapshots[#snapshots], true, "raid data marks snapshots ready")

do
    local chat, timers = {}, {}
    local previousTime = now
    local oldGUID, oldDead, oldAttack, oldIsPlayer = UnitGUID, UnitIsDead, UnitCanAttack, UnitIsPlayer
    local oldClassification, oldCanLoot, oldFishing = UnitClassification, CanLootUnit, IsFishingLoot
    local oldSecret = issecretvalue
    local oldJournal, oldFrame, oldAfter, oldDailyReset = C_MountJournal, DEFAULT_CHAT_FRAME, C_Timer.After, C_DateAndTime.GetSecondsUntilDailyReset
    local settings = MountAtlasAccountDB.settings
    local oldChat, oldFormat = settings.chatMessages, settings.chatMessageFormat
    local ownershipMount = gorespine.id
    local target, mouseover, dead, hostile, playerTarget, hasLoot, canLoot, ownership
    UnitGUID = function(unit)
        if unit == "target" then return target end
        if unit == "mouseover" then return mouseover end
        return oldGUID(unit)
    end
    UnitIsDead = function(unit) return (unit == "target" or unit == "mouseover") and dead end
    UnitCanAttack = function(unit, other) return unit == "player" and (other == "target" or other == "mouseover") and hostile end
    UnitIsPlayer = function(unit) return (unit == "target" or unit == "mouseover") and playerTarget end
    UnitClassification = function() return "rare" end
    IsFishingLoot = function() return false end
    local restrictedLoot = {}
    issecretvalue = function(value) return value == restrictedLoot or (oldSecret and oldSecret(value)) end
    CanLootUnit = function(guid)
        if guid == target or guid == mouseover then return hasLoot, canLoot end
    end
    C_MountJournal = { GetMountInfoByID = function(id)
        equal(id, ownershipMount, "only the attempted mount needs an ownership lookup")
        return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, ownership
    end }
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, line) chat[#chat + 1] = line end }
    C_Timer.After = function(delay, callback)
        if delay > 0 then timers[#timers + 1] = callback else oldAfter(delay, callback) end
    end
    C_DateAndTime.GetSecondsUntilDailyReset = function() return 3600 end
    settings.chatMessages, settings.chatMessageFormat = true, "{mount} #{attempts}"

    local first = "Creature-0-1-2-3-162690-000000001"
    local second = "Creature-0-1-2-3-162690-000000002"
    local other = "Creature-0-1-2-3-601-000000004"
    local function selectCorpse(guid)
        target, mouseover, dead, hostile, playerTarget = guid, guid, true, true, false
        hasLoot, canLoot = true, true
    end
    local function finishAutoloot(fromItem, slots)
        massLoot = slots or {}
        fire("LOOT_OPENED", true, fromItem)
        fire("LOOT_CLOSED")
    end
    local function autoloot(slots, fromItem, drained)
        massLoot = slots
        fire("LOOT_READY", true)
        if drained then hasLoot, canLoot = false, false end
        finishAutoloot(fromItem == true)
    end

    selectCorpse(first)
    autoloot({ {} })
    equal(atlas.rawKills(gorespine), 0, "matching target and cursor cannot credit another world loot window")

    massLoot = { {} }
    fire("LOOT_READY", true)
    hasLoot, canLoot = nil, nil
    finishAutoloot(false)
    equal(atlas.rawKills(gorespine), 0, "unavailable loot state cannot prove the selected corpse was looted")

    selectCorpse(first)
    massLoot = { {} }
    fire("LOOT_READY", true)
    hasLoot, canLoot = restrictedLoot, restrictedLoot
    fire("UNIT_LOOT", first, restrictedLoot)
    finishAutoloot(false)
    equal(atlas.rawKills(gorespine), 0, "restricted loot state cannot prove an attempt")

    selectCorpse(first)
    canLoot = restrictedLoot
    autoloot({ {} }, false, true)
    equal(atlas.rawKills(gorespine), 0, "depletion requires known personal loot access before it")

    selectCorpse(first)
    massLoot = { {} }
    fire("LOOT_READY", false)
    hasLoot, canLoot = false, false
    fire("UNIT_LOOT", first, false)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 0, "manual loot still needs a confirmed world loot window")

    selectCorpse(first)
    massLoot = { {}, {} }
    fire("LOOT_READY", true)
    fire("LOOT_READY", true)
    equal(atlas.rawKills(gorespine), 0, "fallback waits for confirmed world loot")
    hasLoot, canLoot = false, false
    finishAutoloot(false)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 1, "autoloot credits the target corpse when source GUIDs are missing and slots are already clear")
    equal(atlas.rawStageAttempts(gorespineStage.key), 0, "Gorespine keeps a single counter in Tracking")
    equal(#chat, 0, "cold ownership defers the attempt message")
    equal(#timers, 1, "the saved attempt schedules one chat retry")
    ownership = false
    timers[1]()
    equal(chat[1], "Кровоспин #1", "the saved attempt announces without opening the catalog")

    selectCorpse("Creature-0-1-2-3-162690-000000009")
    autoloot({ {} }, false, true)
    equal(atlas.rawKills(gorespine), 1, "a second corpse cannot bypass the daily limit")
    equal(#chat, 1, "repeat delivery and a locked opening produce no additional message")
    settings.chatMessages = false
    now = now + 3601
    selectCorpse(first)
    autoloot({ { first, 1 } })
    equal(atlas.rawKills(gorespine), 1, "the precise GUID cannot recredit the same corpse after the daily reset")

    selectCorpse(second)
    autoloot({ {} }, true, true)
    equal(atlas.rawKills(gorespine), 1, "a container from the bag cannot use the corpse fallback")
    selectCorpse(second)
    autoloot({}, false, true)
    equal(atlas.rawKills(gorespine), 1, "a loot window with no slots does not prove a corpse was looted")
    selectCorpse(second)
    massLoot = { {} }
    fire("LOOT_READY", true)
    hasLoot, canLoot = false, false
    finishAutoloot(false, { { "GameObject-0-1-2-3-354175-000000021", 1 } })
    equal(atlas.rawKills(gorespine), 1, "a different exact world source overrides a pending corpse fallback")

    selectCorpse(second)
    dead = false
    autoloot({ {} }, false, true)
    equal(atlas.rawKills(gorespine), 1, "pickpocketing a live target cannot count a corpse attempt")
    selectCorpse(second)
    dead, hostile = true, false
    autoloot({ {} }, false, true)
    equal(atlas.rawKills(gorespine), 1, "a non-attackable unit cannot stand in for a loot source")
    selectCorpse(second)
    canLoot = false
    autoloot({ {} }, false, true)
    equal(atlas.rawKills(gorespine), 1, "a corpse the player cannot loot is not evidence for the fallback")
    selectCorpse(second)
    mouseover = other
    autoloot({ {} }, false, true)
    equal(atlas.rawKills(gorespine), 1, "different target and mouseover GUIDs cannot identify one corpse")

    selectCorpse(second)
    massLoot = { {} }
    fire("LOOT_READY", true)
    selectCorpse(first)
    fire("PLAYER_TARGET_CHANGED")
    selectCorpse(second)
    fire("PLAYER_TARGET_CHANGED")
    hasLoot, canLoot = false, false
    finishAutoloot(false)
    equal(atlas.rawKills(gorespine), 1, "returning to a previous target cannot reuse stale loot evidence")

    target, mouseover = nil, nil
    autoloot({ {} })
    equal(atlas.rawKills(gorespine), 1, "an empty source list without a corpse cannot add an attempt")
    autoloot({ { second, 1, other, 1 }, { second, 1, other, 1 } })
    equal(atlas.rawKills(gorespine), 2, "precise area loot counts a new corpse once without a target")
    equal(atlas.rawStageAttempts(stageRare.key), 4, "the same area loot reaches stage-only mounts")

    selectCorpse("Creature-0-1-2-3-601-000000005")
    massLoot = {}
    fire("LOOT_OPENED", true, false)
    massLoot = { {} }
    fire("LOOT_READY", true)
    hasLoot, canLoot = false, false
    fire("LOOT_CLOSED")
    equal(atlas.rawStageAttempts(stageRare.key), 5, "stage-only mounts count when world confirmation arrives before the slots")

    now = now + 3601
    local third = "Creature-0-1-2-3-162690-000000003"
    selectCorpse(third)
    mouseover = nil
    autoloot({ {} })
    equal(atlas.rawKills(gorespine), 2, "a selected corpse alone does not identify the source of world loot")
    massLoot = { {} }
    fire("LOOT_READY", true)
    massLoot = {}
    fire("LOOT_OPENED", true, false)
    equal(atlas.rawKills(gorespine), 2, "keyboard interaction waits for the selected corpse to lose loot")
    hasLoot, canLoot = nil, nil
    fire("UNIT_LOOT", other, false)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 2, "another corpse losing loot cannot confirm the selected target")

    selectCorpse(third)
    mouseover = nil
    massLoot = { {} }
    fire("LOOT_READY", true)
    massLoot = {}
    fire("LOOT_OPENED", true, false)
    fire("UNIT_LOOT", third, false)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 2, "the selected corpse remaining lootable invalidates a depletion event")

    massLoot = { {} }
    fire("LOOT_READY", true)
    massLoot = {}
    fire("LOOT_OPENED", true, false)
    hasLoot, canLoot = nil, nil
    fire("UNIT_LOOT", third, false)
    fire("UNIT_LOOT", third, true)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 2, "a later native lootable update cancels an earlier depletion event")

    selectCorpse(third)
    mouseover = nil
    massLoot = { {} }
    fire("LOOT_READY", true)
    massLoot = {}
    fire("LOOT_OPENED", true, false)
    hasLoot, canLoot = nil, nil
    fire("UNIT_LOOT", third, false)
    fire("LOOT_CLOSED")
    fire("UNIT_LOOT", third, false)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 3, "keyboard interaction can confirm the same selected corpse")

    now = now + 3601
    local fourth = "Creature-0-1-2-3-162690-000000004"
    target, mouseover, dead, hostile, playerTarget = nil, fourth, true, true, false
    hasLoot, canLoot, massLoot = true, true, { {} }
    fire("LOOT_READY", true)
    massLoot = {}
    fire("LOOT_OPENED", true, false)
    mouseover, hasLoot, canLoot = nil, false, false
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 3, "moving away without a GUID-specific depletion event cannot count a mouseover corpse")

    local fifth = "Creature-0-1-2-3-162690-000000005"
    target, mouseover, dead, hostile, playerTarget = nil, fifth, true, true, false
    hasLoot, canLoot, massLoot = true, true, { {} }
    settings.chatMessages = true
    local beforeMouseoverMessage = #chat
    local beforeMouseoverRetry = #timers
    fire("LOOT_READY", true)
    equal(atlas.rawKills(gorespine), 3, "mouse-over identity alone does not count before loot depletion")
    massLoot = {}
    fire("LOOT_OPENED", true, false)
    fire("UNIT_LOOT", fifth, false)
    hasLoot, canLoot = false, false
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 4, "an empty-target mouseover corpse counts after its exact depletion event")
    equal(#timers, beforeMouseoverRetry + 1, "the confirmed mouseover kill schedules one ownership-aware notification")
    timers[#timers]()
    equal(#chat, beforeMouseoverMessage + 1, "a confirmed mouseover corpse announces exactly one attempt")
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 4, "duplicate close cannot recount a confirmed mouseover corpse")

    now = now + 3601
    local sixth = "Creature-0-1-2-3-162690-000000006"
    target, mouseover, hasLoot, canLoot = "Player-bystander", sixth, true, true
    massLoot = { {} }
    fire("LOOT_READY", true)
    hasLoot, canLoot = false, false
    fire("UNIT_LOOT", sixth, false)
    table.remove(refreshTimers)()
    equal(atlas.rawKills(gorespine), 5, "ready-only autoloot accepts a different selected target with the exact mouseover GUID")
    timers[#timers]()
    equal(#chat, beforeMouseoverMessage + 2, "ready-only autoloot announces one attempt")
    massLoot = { { sixth, 1 } }
    fire("LOOT_READY", true)
    finishAutoloot(false)
    equal(atlas.rawKills(gorespine), 5, "late loot source and close cannot recount the ready-only attempt")

    now = now + 3601
    local seventh = "Creature-0-1-2-3-162690-000000007"
    mouseover, hasLoot, canLoot, massLoot = seventh, true, true, { {} }
    fire("LOOT_READY", true)
    hasLoot, canLoot = false, false
    fire("UNIT_LOOT", seventh, false)
    fire("LOOT_OPENED", true, true)
    table.remove(refreshTimers)()
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(gorespine), 5, "a later bag window vetoes a pending ready-only corpse")

    local oldInstance, oldTap, oldThreat = IsInInstance, UnitIsTapDenied, UnitThreatSituation
    local oldInGroup, oldGroupCount = IsInGroup, GetNumGroupMembers
    local oldMap = C_Map
    local corpseGUID = UnitGUID
    local member, pet, petTarget = "Player-group-member", "Pet-test"
    local inInstance, denied, petThreat = false, false, nil
    IsInInstance = function() return inInstance end
    UnitIsTapDenied = function() return denied end
    UnitThreatSituation = function(unit, other)
        if unit == "pet" and other == "pettarget" then return petThreat end
    end
    IsInGroup = function() return true end
    GetNumGroupMembers = function() return 2 end
    C_Map = { GetBestMapForUnit = function() return 1536 end }
    UnitGUID = function(unit)
        if unit == "party1" then return member end
        if unit == "pet" then return pet end
        if unit == "pettarget" then return petTarget end
        return corpseGUID(unit)
    end
    settings.chatMessages = false
    local beforeRare, beforeStage = atlas.rawKills(rare), atlas.rawStageAttempts(stageRare.key)
    selectCorpse("Creature-0-1-2-3-601-000000011")
    fire("PARTY_KILL", member, target)
    equal(atlas.rawKills(rare), beforeRare + 1, "a known group kill counts before looting")
    equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 1, "a known group kill reaches compatible NPC stages")
    equal(atlas.rawStageAttempts(stageZone.key), 0, "a group kill alone does not advance a loot-only zone stage")
    fire("PARTY_KILL", member, target)
    autoloot({ { target, 1 } })
    equal(atlas.rawKills(rare), beforeRare + 1, "duplicate group kill and exact loot use the same kill count")
    equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 1, "duplicate group kill and exact loot use one NPC stage count")
    equal(atlas.rawStageAttempts(stageZone.key), 1, "the same corpse can still provide an independent zone loot attempt")

    selectCorpse("Creature-0-1-2-3-601-000000012")
    autoloot({ { target, 1 } })
    fire("PARTY_KILL", player, target)
    equal(atlas.rawKills(rare), beforeRare + 2, "exact loot arriving first prevents duplicate player kill credit")
    equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 2, "exact loot arriving first prevents duplicate NPC stage credit")

    selectCorpse("Creature-0-1-2-3-601-000000013")
    denied = true
    fire("PARTY_KILL", player, target)
    selectCorpse("Creature-0-1-2-3-601-000000014")
    denied = restrictedLoot
    fire("PARTY_KILL", member, target)
    selectCorpse("Creature-0-1-2-3-601-000000015")
    denied, inInstance = false, true
    fire("PARTY_KILL", member, target)
    inInstance = false
    fire("PARTY_KILL", restrictedLoot, target)
    fire("PARTY_KILL", player, restrictedLoot)
    fire("UNIT_DIED", target)
    equal(atlas.rawKills(rare), beforeRare + 2, "foreign taps, secret events, instance kills and unrelated deaths cannot award an outdoor attempt")

    selectCorpse("Creature-0-1-2-3-601-000000016")
    petTarget, petThreat, hasLoot, canLoot = target, 0, false, false
    fire("UNIT_TARGET", "pet")
    petTarget = nil
    fire("UNIT_DIED", target)
    fire("UNIT_DIED", target)
    timers[#timers]()
    equal(atlas.rawKills(rare), beforeRare + 3, "death of the pet's confirmed recent combat target counts once")
    equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 3, "the same pet kill reaches the NPC stage once")

    selectCorpse("Creature-0-1-2-3-601-000000017")
    petTarget, petThreat = target, 0
    fire("UNIT_DIED", target)
    fire("PARTY_KILL", "Player-stranger", target)
    timers[#timers]()
    equal(atlas.rawKills(rare), beforeRare + 3, "the exact attacker event can rule out an apparent pet kill")

    do
        local beforeZone = atlas.rawStageAttempts(stageZone.key)
        for i, event in ipairs({ "LOOT_SLOT_CHANGED", "LOOT_SLOT_CLEARED" }) do
            selectCorpse("Creature-0-1-2-3-601-00000003" .. i)
            massLoot = { {} }
            fire("LOOT_READY", i == 2)
            if i == 1 then fire("LOOT_OPENED", false, false) end
            massLoot[1] = { target, 1 }
            fire(event, 1)
            fire(event, 1)
            equal(atlas.rawKills(rare), beforeRare + 3 + i, event .. " identifies one ordinary rare attempt")
            equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 3 + i, event .. " identifies one NPC stage")
            equal(atlas.rawStageAttempts(stageZone.key), beforeZone + i, event .. " identifies one zone attempt")
            fire("LOOT_READY", true)
            fire("LOOT_CLOSED")
            equal(atlas.rawKills(rare), beforeRare + 3 + i, "a later window cannot duplicate the slot GUID")
            equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 3 + i, "a later window cannot duplicate the NPC stage")
        end
        massLoot = { {} }
        fire("LOOT_READY", false)
        fire("LOOT_OPENED", false, true)
        massLoot[1] = { "Creature-0-1-2-3-601-000000033", 1 }
        fire("LOOT_SLOT_CHANGED", 1)
        fire("LOOT_CLOSED")
        equal(atlas.rawKills(rare), beforeRare + 5, "bag loot cannot credit a late corpse")
        equal(atlas.rawStageAttempts(stageZone.key), beforeZone + 2, "bag loot cannot credit a late zone attempt")
    end

    do
        local oldHuntTarget, oldRecordHunt = atlas.huntKillTarget, atlas.recordHuntTarget
        local kills, hunt = {}, { id = 601 }
        atlas.huntKillTarget = function(id) if id == hunt.id then return hunt end end
        atlas.recordHuntTarget = function(entry, guid)
            assert(entry == hunt and guid == target)
            kills[guid] = (kills[guid] or 0) + 1
        end
        local function pendingPetDeath(spawn)
            selectCorpse("Creature-0-1-2-3-601-" .. spawn)
            petTarget, petThreat = target, 0
            fire("UNIT_DIED", target)
            return timers[#timers]
        end

        local settle = pendingPetDeath("000000019")
        equal(kills[target], nil, "pet attribution is still pending")
        fire("PLAYER_LOGOUT")
        equal(kills[target], 1, "logout commits the confirmed pet death to the hunt journal")
        equal(atlas.rawKills(rare), beforeRare + 6, "logout preserves the pending pet kill")
        equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 6, "logout preserves its stage")
        settle()
        equal(kills[target], 1, "the timer cannot log an already settled death")
        equal(atlas.rawKills(rare), beforeRare + 6, "the timer cannot count a settled kill twice")

        settle = pendingPetDeath("000000034")
        fire("PARTY_KILL", "Player-stranger", target)
        fire("PLAYER_LOGOUT")
        settle()
        equal(kills[target], nil, "logout honors the confirmed foreign killer")
        equal(atlas.rawStageAttempts(stageRare.key), beforeStage + 6, "a foreign killer cannot credit a stage on logout")

        settle = pendingPetDeath("000000018")
        atlas.clearAttemptStatistics()
        fire("PLAYER_LOGOUT")
        settle()
        equal(kills[target], 1, "clearing attempts keeps the confirmed hunt event")
        equal(atlas.rawKills(rare), 0, "a delayed pet kill cannot repopulate cleared kills")
        equal(atlas.rawStageAttempts(stageRare.key), 0, "a delayed pet kill cannot repopulate a cleared stage")
        atlas.huntKillTarget, atlas.recordHuntTarget = oldHuntTarget, oldRecordHunt
    end

    local oldQuestLog = C_QuestLog
    local completed = true
    C_QuestLog = { IsQuestFlaggedCompleted = function(id)
        equal(id, 58889, "Mal'Korak uses the real personal loot quest")
        return completed
    end }
    ownershipMount, settings.chatMessages = bloodtusk.id, true
    local beforeBloodtusk = #chat
    selectCorpse("Creature-0-1-2-3-162819-000000020")
    dead = false
    fire("PLAYER_TARGET_CHANGED")
    dead = true
    fire("PARTY_KILL", player, target)
    autoloot({ { target, 1 } })
    equal(atlas.rawKills(bloodtusk), 0, "Mal'Korak already locked before death earns no attempt, even with generic loot")

    now, completed = now + 3601, false
    local eligibleBloodtusk = "Creature-0-1-2-3-162819-000000021"
    selectCorpse(eligibleBloodtusk)
    dead = false
    fire("PLAYER_TARGET_CHANGED")
    dead, completed = true, true
    fire("PARTY_KILL", player, target)
    equal(atlas.rawKills(bloodtusk), 1, "Mal'Korak earns an attempt if the loot quest flips before the kill event")
    autoloot({ { target, 1 } })
    equal(atlas.rawKills(bloodtusk), 1, "the same Mal'Korak GUID is counted once across kill and loot")
    equal(chat[beforeBloodtusk + 1], "Обугленный кровобивень #1", "Mal'Korak announces with the catalog closed")
    equal(#chat, beforeBloodtusk + 1, "kill and loot send just one attempt message")

    selectCorpse("Creature-0-1-2-3-162819-000000022")
    completed = nil
    autoloot({ { target, 1 } })
    equal(atlas.rawKills(bloodtusk), 1, "Mal'Korak's local daily lock works with the quest flag unavailable")

    now, completed = now + 3601, false
    selectCorpse(eligibleBloodtusk)
    fire("PARTY_KILL", player, target)
    equal(atlas.rawKills(bloodtusk), 1, "daily reset does not make the former Mal'Korak GUID new")
    selectCorpse("Creature-0-1-2-3-162819-000000023")
    completed = true
    fire("PARTY_KILL", player, target)
    equal(atlas.rawKills(bloodtusk), 1, "Mal'Korak's completed flag without a live sample is ambiguous")
    autoloot({ { target, 1 } })
    timers[#timers]()
    equal(atlas.rawKills(bloodtusk), 2, "personal loot can confirm the next day's Mal'Korak attempt")
    equal(#chat, beforeBloodtusk + 2, "the next day's personal loot sends one attempt message")

    local oldFaction = UnitFactionGroup
    UnitFactionGroup = function() return "Horde" end
    local skull = atlas.lootByNPC[142437][1]
    C_QuestLog.IsQuestFlaggedCompleted = function(id)
        equal(id, 53526, "Horde Skullripper loot flag")
        return completed
    end
    for i, locked in ipairs({ true, false, true, false }) do
        completed = locked
        local otherSpawn = "Creature-0-1-2-3-142437-000000039"
        if i == 2 then
            selectCorpse(otherSpawn)
            dead = false
            fire("PLAYER_TARGET_CHANGED")
        end
        selectCorpse("Creature-0-1-2-3-142437-00000003" .. i)
        dead = false
        fire("PLAYER_TARGET_CHANGED")
        dead, completed = true, true
        fire("PARTY_KILL", player, target)
        autoloot({ { target, 1 } })
        equal(atlas.rawKills(skull), math.floor(i / 2), "one roll per unlocked warfront kill and loot")
        if i == 2 then
            selectCorpse(otherSpawn)
            fire("PARTY_KILL", player, target)
            autoloot({ { target, 1 } })
            equal(atlas.rawKills(skull), 1, "a second spawn cannot reuse the previous free roll")
        end
    end
    UnitFactionGroup = oldFaction
    do
        local cycle = { sourceWindowStatus = function(key)
            equal(key, "glimmerogg", "Karokta uses the card's area rotation")
            return true, 7200
        end }
        assert(loadfile("Core/WarbandPlan.lua"))("PawAtlas", cycle)
        atlas.rotationLoot, atlas.rotationLootReset = statisticCatalog.rotationLoot, cycle.rotationLootReset
        for id, rule in pairs(atlas.rotationLoot) do
            local npc = rule.npc
            atlas.lootByNPC[npc], atlas.lootFrequencies[id] = statisticCatalog.lootByNPC[npc], "rotation"
            local mount = atlas.lootByNPC[npc][1]
            local key = "npc:" .. npc .. ":rotation"
            local duration = id == 1732 and 7200 + 86400 or 3600
            C_QuestLog.IsQuestFlaggedCompleted = function(flag)
                equal(flag, rule.quest, "personal rotation flag")
                return completed
            end
            for i = 1, 4 do
                if i == 4 then now = now + duration end
                selectCorpse("Creature-0-1-2-3-" .. npc .. "-00000004" .. i)
                dead, completed = false, i == 1
                fire("PLAYER_TARGET_CHANGED")
                dead, completed = true, true
                fire("PARTY_KILL", player, target)
                autoloot({ { target, 1 } })
                equal(atlas.rawKills(mount), math.floor(i / 2), "rotation attempt with kill and loot " .. id)
                if i == 2 then equal(MountAtlasDB.lastAttempts[key], now + duration, "personal cycle boundary") end
            end
        end
        atlas.rotationLootReset, atlas.rotationLoot = nil, nil
    end
    C_QuestLog, C_Map = oldQuestLog, oldMap
    IsInInstance, UnitIsTapDenied, UnitThreatSituation = oldInstance, oldTap, oldThreat
    IsInGroup, GetNumGroupMembers = oldInGroup, oldGroupCount
    now, massLoot = previousTime, nil
    UnitGUID, UnitIsDead, UnitCanAttack, UnitIsPlayer = oldGUID, oldDead, oldAttack, oldIsPlayer
    UnitClassification, CanLootUnit, IsFishingLoot = oldClassification, oldCanLoot, oldFishing
    issecretvalue = oldSecret
    C_MountJournal, DEFAULT_CHAT_FRAME, C_Timer.After, C_DateAndTime.GetSecondsUntilDailyReset = oldJournal, oldFrame, oldAfter, oldDailyReset
    settings.chatMessages, settings.chatMessageFormat = oldChat, oldFormat
    print("PawAtlas creature loot passed: area loot, corpse fallback, deduplication, daily lock and chat")
end

do
    local chat, lookups, known = {}, 0, {}
    local settings = MountAtlasAccountDB.settings
    local oldChat, oldFormat = settings.chatMessages, settings.chatMessageFormat
    local oldFrame, oldAfter = DEFAULT_CHAT_FRAME, C_Timer.After
    settings.chatMessages, settings.chatMessageFormat = true, "{mount} #{attempts}"
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) chat[#chat + 1] = message end }
    atlas.mountByID = function(id) return known[id] end
    atlas.resolveJournalMount = function(id)
        equal(id, 1040, "only the mount for the changed statistic is requested")
        lookups = lookups + 1
        known[id] = { id = id, name = "Tomb Stalker", journalOnly = true }
        return known[id]
    end
    C_Timer.After = function(delay, callback)
        if delay >= 2 then callback() end
    end
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_ENABLED")
    equal(lookups, 0, "unchanged statistics leave the journal cold")
    local brokerCredits = 0
    atlas.recordBrokerAttempt = function(id)
        equal(id, 1040, "the Dazar statistic selects Tomb Stalker")
        brokerCredits = brokerCredits + 1
    end
    statistic = 12
    atlas.rawKills({ id = 1040 })
    equal(brokerCredits, 1, "a card reading a new boss attempt updates the bar immediately")
    fire("PLAYER_REGEN_ENABLED")
    fire("PLAYER_REGEN_ENABLED")
    equal(brokerCredits, 1, "post-combat scans cannot steal the bar back for the same attempt")
    now, statistic = now + 60, 40
    local history = atlas.planRarityStatistic(1040, {})
    atlas.notifyRarityStatistics({ [1040] = history })
    equal(brokerCredits, 1, "loading a historical total after the combat window cannot replace a live target")
    equal(history.total, 40, "historical totals can still be imported")
    statistic = 13
    fire("PLAYER_REGEN_DISABLED")
    equal(brokerCredits, 1, "the next fight first absorbs a total that loaded between fights")
    fire("PLAYER_REGEN_ENABLED")
    now, statistic = now - 60, 12
    atlas.recordBrokerAttempt = nil
    equal(character.statistics[1040], 13, "the saved Dazar total includes the late history")
    equal(chat[1], "Tomb Stalker #12", "a journal-only boss announces without opening the catalog")
    equal(#chat, 1, "post-combat retries announce the same increase once")
    equal(lookups, 1, "one exact journal lookup for the new attempt")
    atlas.mountByID, atlas.resolveJournalMount = nil, nil
    DEFAULT_CHAT_FRAME, C_Timer.After = oldFrame, oldAfter
    settings.chatMessages, settings.chatMessageFormat = oldChat, oldFormat
end
do
    local catalog = withLocale({})
    assert(loadfile("Data/JournalData.lua"))("PawAtlas", catalog)
    local totals = { [8146] = 20, [8147] = 17 }
    local namesReady, ownership = {}, { [542] = false }
    local messages, timers = {}, {}
    local oldStatistic, oldJournal, oldFrame, oldAfter = GetStatistic, C_MountJournal, DEFAULT_CHAT_FRAME, C_Timer.After
    local settings = MountAtlasAccountDB.settings
    local oldChat, oldFormat = settings.chatMessages, settings.chatMessageFormat
    settings.chatMessages, settings.chatMessageFormat = true, "{mount} #{attempts}"
    GetStatistic = function(id) return totals[id] and tostring(totals[id]) or oldStatistic(id) end
    C_MountJournal = { GetMountInfoByID = function(id)
        return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, ownership[id]
    end }
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) messages[message] = (messages[message] or 0) + 1 end }
    atlas.resolveJournalMount = function(id)
        if namesReady[id] then return { id = id, journalOnly = true, name = catalog.englishNames[id] } end
    end
    C_Timer.After = function(delay, callback)
        if delay == 2 then callback()
        elseif delay == 1 then timers[#timers + 1] = callback end
    end
    for _, id in ipairs({ 542, 533 }) do
        atlas.killStatistics[id] = catalog.killStatistics[id]
        atlas.attemptStages[id] = catalog.attemptStages[id]
        atlas.lootItems[id] = catalog.lootItems[id]
    end
    fire("PLAYER_REGEN_ENABLED")
    totals[8146], totals[8147] = 21, 18
    fire("PLAYER_REGEN_ENABLED")
    fire("PLAYER_REGEN_ENABLED")
    equal(character.statistics[542], 21, "Nalak's kill is saved before his mount name loads")
    equal(character.statistics[533], 18, "Oondasta's kill is saved before ownership loads")
    assert(not next(messages), "pending journal data must not print a guessed notification")
    equal(#timers, 2, "only the two missing journal responses need retries")
    namesReady[542], namesReady[533], ownership[533] = true, true, false
    for _, callback in ipairs(timers) do callback() end
    fire("PLAYER_REGEN_ENABLED")
    for id, count in pairs({ [542] = 21, [533] = 18 }) do
        equal(messages[catalog.englishNames[id] .. " #" .. count], 1, "one delayed world boss notification")
        equal(character.statistics[id], count, "chat retries do not increment the kill statistic")
    end
    timers, ownership[533] = {}, nil
    totals[8147] = 19
    fire("PLAYER_REGEN_ENABLED")
    ownership[533] = true
    equal(#timers, 1, "only Oondasta's ownership is pending")
    timers[1]()
    equal(character.statistics[533], 19, "the owned mount retains its kill statistic")
    equal(messages[catalog.englishNames[533] .. " #19"], nil, "acquisition suppresses the pending attempt line")
    for _, id in ipairs({ 542, 533 }) do
        atlas.killStatistics[id], atlas.attemptStages[id], atlas.lootItems[id] = nil, nil, nil
    end
    atlas.resolveJournalMount = nil
    GetStatistic, C_MountJournal, DEFAULT_CHAT_FRAME, C_Timer.After = oldStatistic, oldJournal, oldFrame, oldAfter
    settings.chatMessages, settings.chatMessageFormat = oldChat, oldFormat
end
do
    local id = 478 -- Astral Cloud Serpent
    local totals, chat, brokerCredits, importDelta = {}, {}, 0, 0
    local oldInfo, oldStatistic, oldAfter, oldFrame = GetInstanceInfo, GetStatistic, C_Timer.After, DEFAULT_CHAT_FRAME
    local oldChat, oldFormat = MountAtlasAccountDB.settings.chatMessages, MountAtlasAccountDB.settings.chatMessageFormat
    local oldCredit, oldImport = atlas.recordBrokerAttempt, atlas.recordImportedStatistic
    local mode, started = 3, now
    local scans = {}
    GetInstanceInfo = function() return "Vaults", "raid", mode, nil, nil, nil, nil, 1008 end
    for _, stat in ipairs(statisticCatalog.killStatistics[id]) do totals[stat] = "--" end
    GetStatistic = function(stat) return totals[stat] or oldStatistic(stat) end
    C_Timer.After = function(delay, callback) if delay == 2 then scans[#scans + 1] = callback end end
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, line) chat[#chat + 1] = line end }
    MountAtlasAccountDB.settings.chatMessages, MountAtlasAccountDB.settings.chatMessageFormat = true, "{mount} #{attempts}"
    atlas.killStatistics[id] = statisticCatalog.killStatistics[id]
    atlas.lootItems[id] = statisticCatalog.lootItems[id]
    atlas.attemptStages[id] = statisticCatalog.attemptStages[id]
    local mount = { id = id, name = statisticCatalog.englishNames[id], journalOnly = true }
    atlas.resolveJournalMount = function(mid) equal(mid, id, "only Elegon needs a journal lookup"); return mount end
    atlas.recordBrokerAttempt = function(ids)
        if ids == id or type(ids) == "table" and ids[id] then brokerCredits = brokerCredits + 1 end
    end
    atlas.recordImportedStatistic = function(mid, _, delta) if mid == id then importDelta = importDelta + delta end end
    local units = { { creatureID = 60410 } }
    local function flush()
        local pending = scans
        scans = {}
        for _, callback in ipairs(pending) do callback() end
    end
    C_Timer.After = function(delay, callback)
        if delay <= 2 then scans[#scans + 1] = callback end
    end
    character.statistics[id] = 5
    fire("ENCOUNTER_END", 1500, "Elegon", mode, 10, 1, units)
    fire("BOSS_KILL", 1500, "Elegon")
    totals[6797] = "12"
    fire("PLAYER_REGEN_ENABLED")
    flush()
    equal(atlas.rawKills(mount), 5, "a victory and its native statistic do not count before a cache opens")
    equal(#chat, 0, "killing Elegon does not announce opening his cache")
    equal(brokerCredits, 0, "a victory alone does not credit the broker")
    equal(importDelta, 0, "a victory alone does not increase imported history")
    local oldLoot = lootGUID
    lootGUID = "GameObject-0-1-1008-1-214383-00001"
    mode = 7
    fire("LOOT_READY", true)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(mount), 5, "an ineligible mode does not credit the reward chest")
    mode = 3
    lootGUID = "GameObject-0-1-1008-1-999999-00001"
    fire("LOOT_READY", true)
    fire("LOOT_CLOSED")
    equal(atlas.rawKills(mount), 5, "a different object in the raid is not the reward")
    fire("PLAYER_ENTERING_WORLD", false, true)
    lootGUID = "GameObject-0-1-1008-1-214383-00001"
    fire("LOOT_READY", true)
    fire("LOOT_OPENED", true)
    fire("LOOT_CLOSED")
    flush()
    fire("LOOT_READY", true)
    fire("LOOT_CLOSED")
    flush()
    equal(atlas.rawKills(mount), 6, "the first confirmed opening uses the victory saved before reload")
    equal(chat[1], "Astral Cloud Serpent #6", "autoloot announces the opening with the catalog closed")
    equal(#chat, 1, "a repeated loot event cannot repeat the message")
    equal(brokerCredits, 1, "the encounter and opening select one broker target")
    equal(importDelta, 1, "the encounter and opening add once to imported history")
    now = now + 7200
    local oldSpells = atlas.attemptSpells
    atlas.attemptSpells = { [3365] = "Opening" }
    lootGUID = nil
    fire("UNIT_SPELLCAST_SENT", "player", "Cache of Pure Energy", "Cast-Elegon", 3365)
    fire("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-Elegon", 3365)
    equal(atlas.rawKills(mount), 6, "a named cast alone cannot count as a chest opening")
    fire("LOOT_OPENED", false, false)
    flush()
    equal(atlas.rawKills(mount), 6, "a confirmed named cache opening alone does not increment attempts")
    equal(#chat, 1, "loot without a victory stays silent")
    lootGUID = "GameObject-0-1-1008-1-214383-00002"
    fire("LOOT_READY", true)
    fire("LOOT_CLOSED")
    fire("BOSS_KILL", 1500, "Elegon")
    fire("ENCOUNTER_END", 1500, "Elegon", mode, 10, 1, units)
    flush()
    equal(atlas.rawKills(mount), 7, "a late victory pairs with the named opening and its later GUID once")
    equal(chat[2], "Astral Cloud Serpent #7", "the paired events announce the new count once")
    equal(#chat, 2, "the late victory and its duplicate produce one notification")

    now = now + 7200
    local raidLock = atlas.raidLootLockKey and atlas.raidLootLockKey(1008, mode) or ("difficulty:" .. mode)
    character.stageLootGUIDs["bossvictory:" .. id .. ":" .. raidLock] = now + 3600
    local historyKey = "bossloot:" .. id
    character.stageAttempts[historyKey] = character.stageAttempts[historyKey] + 1
    fire("PLAYER_ENTERING_WORLD", false, true)
    lootGUID = "GameObject-0-1-1008-1-214383-00003"
    fire("LOOT_READY", true)
    fire("LOOT_CLOSED")
    flush()
    equal(atlas.rawKills(mount), 8, "a victory counted by the old format does not increment again on opening")
    equal(chat[3], "Astral Cloud Serpent #8", "a chest following a previously counted victory announces once")
    equal(#chat, 3, "the matching cache credits one message")
    atlas.attemptSpells = oldSpells
    lootGUID = oldLoot
    now = started
    atlas.resolveJournalMount = nil
    atlas.killStatistics[id], atlas.lootItems[id], atlas.attemptStages[id] = nil, nil, nil
    atlas.recordBrokerAttempt, atlas.recordImportedStatistic = oldCredit, oldImport
    GetInstanceInfo, GetStatistic, C_Timer.After, DEFAULT_CHAT_FRAME = oldInfo, oldStatistic, oldAfter, oldFrame
    MountAtlasAccountDB.settings.chatMessages, MountAtlasAccountDB.settings.chatMessageFormat = oldChat, oldFormat
end
do
    local event, expires = nil, now + 3600
    local saved = { map = 1712, encounter = 2092, lockID = 3, state = "boss", expires = expires }
    local offline = { planStatus = { ["954"] = { difficultyStates = { saved } } },
        raidSaves = { ["1712:16"] = { expires = expires } } }
    local env = setmetatable({
        MountAtlasDB = {}, MountAtlasAccountDB = { characters = { offline = offline } },
        GetInstanceInfo = function() return "Antorus", "raid", 16, nil, nil, nil, nil, 1712 end,
        CreateFrame = function() return setmetatable({ events = {} }, { __index = frame }) end,
        C_Timer = { After = function() end },
    }, { __index = _G })
    local probe = { mounts = {}, worldBossLocks = {}, addTranslations = function() end,
        RegisterEvent = function(_, name, callback) if name == "ENCOUNTER_END" then event = callback end end,
        raidDifficultyLocks = statisticCatalog.raidDifficultyLocks, dropSourceInfo = statisticCatalog.dropSourceInfo,
        attemptStages = { [954] = statisticCatalog.attemptStages[954] }, killStatistics = statisticCatalog.killStatistics }
    for _, path in ipairs({ "Core/Lockouts.lua", "Core/Tracking.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", probe)
    end
    probe.initializeTracking()
    local argus = { id = 954, kind = "Рейд", lootContainer = probe.dropSourceInfo[954].lootContainer }
    local row = probe.bossDifficultyLockouts(argus, nil, "offline")[1]
    assert(row.lockID == 354 and row.state == "boss" and saved.lockID == 3
        and probe.raidSaveForCharacter("offline", row) == offline.raidSaves["1712:16"],
        "Argus retains the offline Mythic kill and instance without rewriting the previous lock")
    local hounds = { id = 971, kind = "Рейд", map = 1712, encounter = 2074 }
    local houndKill = { map = 1712, encounter = 2074, state = "boss", expires = expires }
    offline.planStatus["971"] = { difficultyStates = { houndKill } }
    for i, current in ipairs({ 352, 353, 354, 355 }) do
        houndKill.lockID, houndKill.lockDifficultyID = i, i + 13
        local rows = probe.bossDifficultyLockouts(hounds, nil, "offline")
        assert(#rows == 4 and rows[i].independent and rows[i].lockID == current
            and probe.raidLootLockKey(1712, houndKill.lockDifficultyID) == "1712:lock:" .. i,
            "Antoran Charhound retains a distinct weekly key for each DB2 group")
        for j, mode in ipairs(rows) do
            equal(mode.state, i == j and "boss" or "unknown", "a Felhounds kill applies to one mode only")
        end
    end
    houndKill.lockID = 3
    equal(probe.bossDifficultyLockouts(hounds, nil, "offline")[3].state, "unknown",
        "a conflicting Raid Finder record cannot be restored as a Mythic kill")
    local record = probe.currentAttemptCharacter()
    for _, case in ipairs({ { "bossloot", expires, 5 }, { "bossvictory", expires, 5 }, { "bossloot", now, 6 } }) do
        local marker, expiry, expected = unpack(case)
        record.stageAttempts, record.pendingBossRewards = { ["bossloot:954"] = 5 }, nil
        record.stageLootGUIDs = { [marker .. ":954:1712:lock:3"] = expiry }
        for _ = 1, 2 do
            event("ENCOUNTER_END", 2092, "Argus", 16, 20, 1)
            probe.recordBossRewardLoot(record, { chest = 277355 }, {}, now)
        end
        equal(record.stageAttempts["bossloot:954"], expected,
            "Argus victory and chest respect the weekly " .. marker .. " marker across DB2 updates")
    end
end
do
    local reins = atlas.quantumCourser
    local oldInfo, oldBags, oldJournal, oldLocks, startTime = GetInstanceInfo, C_Item, C_MountJournal, C_RaidLocks, now
    local area, difficulty, held, banked, locked = reins.instanceID, 23, 0, 0, false
    local owned = {}
    for id in pairs(reins.mounts) do owned[id] = true end
    owned[995], owned[264] = false, false
    GetInstanceInfo = function() return "Dawn of the Infinite", "party", difficulty, nil, nil, nil, nil, area end
    C_Item = setmetatable({ GetItemCount = function(id, includeBank)
        return id == reins.item and held + (includeBank and banked or 0) or 0
    end }, { __index = oldBags })
    C_MountJournal = setmetatable({ GetMountInfoByID = function(id)
        return "Mount " .. id, reins.mounts[id], nil, nil, nil, nil, nil, nil, nil, nil, owned[id]
    end }, { __index = oldJournal })
    C_RaidLocks = setmetatable({ IsEncounterComplete = function(map, encounter, mode)
        return map == 2579 and encounter == 2673 and mode == 23 and locked
    end }, { __index = oldLocks })
    local function pull(success, duringFight)
        now = now + 40
        fire("ENCOUNTER_START", 2673, "Chrono-Lord Deios", difficulty, 5)
        if duringFight then duringFight() end
        fire("ENCOUNTER_END", 2673, "Chrono-Lord Deios", difficulty, 5, success)
    end
    local function count(expected)
        for id, spell in pairs(reins.mounts) do
            local stats = assert(atlas.quantumCourserAttemptProgress({ id = id, spell = spell }))
            equal(stats.attempts, expected, "each eligible card shows the same reins history")
            equal(stats.perAttempt, 1 / 50, "per-attempt chance belongs to the reins")
            equal(stats.cumulative, 1 - (1 - 1 / 50) ^ expected, "cumulative estimate uses the shared attempts")
        end
    end
    area = 2451
    pull(1)
    area, difficulty = reins.instanceID, 2
    pull(1)
    difficulty = 23
    pull(0)
    locked = true
    pull(1)
    count(0)
    locked = false
    pull(1, function()
        fire("PLAYER_ENTERING_WORLD", false, true)
        held, locked = 1, true
    end)
    fire("BOSS_KILL", 2673, "Chrono-Lord Deios")
    fire("PLAYER_ENTERING_WORLD", false, true)
    fire("ENCOUNTER_END", 2673, "Chrono-Lord Deios", 23, 5, 1)
    count(1)
    locked = false
    now = now + 604801
    pull(1)
    count(1)
    held, banked = 0, 1
    now = now + 604801
    pull(1)
    count(1)
    banked, owned[995] = 0, true
    now = now + 604801
    pull(1)
    count(2)
    pull(1)
    count(2)
    local primaryGUID, primaryDB = player, MountAtlasDB
    player, MountAtlasDB = "Player-CourserAlt", { lastAttempts = {} }
    pull(1)
    count(3)
    player, MountAtlasDB = primaryGUID, primaryDB
    pull(1)
    count(3)
    owned[264] = true
    now = now + 604801
    pull(1)
    count(3)
    owned[264] = nil
    now = now + 604801
    pull(1)
    count(3)
    now = now + 604801
    pull(1, function() owned[264], locked = false, true end)
    count(4)
    locked = false
    now = now + 604801
    pull(1, function() now, locked = now + 3600, true end)
    count(4)
    locked = false
    pull(1, function()
        area = 2451
        fire("PLAYER_ENTERING_WORLD", false, false)
        area, locked = reins.instanceID, true
    end)
    count(4)
    local oldLoot, oldLink, oldChallenge, oldRotation = lootGUID, GetLootSlotLink, C_ChallengeMode, atlas.isActiveKeystoneInstance
    local rotation, wing, completion, lootItem = true, 464, 464, nil
    C_ChallengeMode = {
        GetActiveChallengeMapID = function() return wing end,
        GetChallengeCompletionInfo = function() return { mapChallengeModeID = completion } end,
    }
    GetLootSlotLink = function() return lootItem and ("|Hitem:" .. lootItem .. "|h[loot]|h") end
    atlas.isActiveKeystoneInstance = function(map, mapChallengeID)
        return rotation and map == 2579 and mapChallengeID == 464
    end
    local function open(guid, object)
        lootGUID = "GameObject-0-1-2579-1-" .. (object or 407496) .. "-" .. guid
        fire("LOOT_READY", true)
        fire("LOOT_OPENED", true, false)
        fire("LOOT_CLOSED")
    end
    area, difficulty, held, banked, owned[264], locked = 2579, 8, 0, 0, false, false
    pull(1)
    fire("BOSS_KILL", 2673, "Chrono-Lord Deios")
    completion = 463
    fire("CHALLENGE_MODE_COMPLETED")
    assert(not MountAtlasDB.courserCompletion, "conflicting wing IDs cannot establish chest eligibility")
    completion = nil
    fire("CHALLENGE_MODE_COMPLETED")
    assert(MountAtlasDB.courserCompletion, "the active wing confirms completion while the summary loads")
    count(4)
    wing, completion, rotation = nil, nil, false -- The new UI can have cold challenge and rotation data.
    fire("PLAYER_ENTERING_WORLD", false, true)
    held, lootItem = 1, reins.item
    open("00001") -- Auto-loot already placed this chest's reins in the bags.
    count(5)
    rotation, wing, completion = true, 464, 464
    fire("PLAYER_ENTERING_WORLD", false, true)
    open("00001")
    held, lootItem = 0, nil
    open("00001")
    count(5)
    fire("CHALLENGE_MODE_COMPLETED")
    held = 1
    lootGUID = "GameObject-0-1-2579-1-407496-00002"
    fire("LOOT_READY", true) -- GUID is available before the winning slot's link.
    count(5)
    lootItem = reins.item
    fire("LOOT_OPENED", true, false)
    fire("LOOT_CLOSED")
    count(6)
    held, banked = 0, 1
    fire("CHALLENGE_MODE_COMPLETED") -- A previously banked unique item blocks even an exact receipt.
    open("00003")
    banked, lootItem = 0, nil
    open("00003")
    count(6)
    rotation = false
    open("00004")
    rotation, wing = true, 463
    open("00005")
    wing, completion = nil, 463
    open("00005B")
    completion = nil
    open("00005C")
    wing, difficulty = 464, 23
    open("00006")
    difficulty, area = 8, 2451
    open("00007")
    area = 2579
    open("00008", 999999)
    count(6)
    completion = 464
    fire("CHALLENGE_MODE_COMPLETED")
    held = 1 -- An unrelated receipt after completion gives no proof of a winning chest.
    open("00008B")
    held, lootItem = 0, reins.item
    open("00008B") -- A late link after the unresolved loot window closed is not another opening.
    count(6)
    for _, invalidate in ipairs({
        function() fire("CHALLENGE_MODE_START") end,
        function() fire("CHALLENGE_MODE_RESET") end,
        function() fire("PLAYER_ENTERING_WORLD", true, false) end,
        function() wing = 463; fire("PLAYER_ENTERING_WORLD", false, true); wing = 464 end,
        function() area = 2451; fire("PLAYER_ENTERING_WORLD", false, true); area = 2579 end,
        function() now = now + 1801; fire("PLAYER_ENTERING_WORLD", false, true) end,
    }) do
        fire("CHALLENGE_MODE_COMPLETED")
        invalidate()
        held = 1
        open("stale-" .. now)
        count(6)
        held = 0
        now = now + 1
    end
    owned[264] = true
    open("00009")
    count(6)
    owned[264] = nil
    open("00010")
    count(6)

    owned[264], completion, rotation = false, 464, false
    fire("CHALLENGE_MODE_COMPLETED") -- The completed wing is known before the seasonal map list arrives.
    count(6)
    held, lootItem, rotation = 1, reins.item, true
    fire("CHALLENGE_MODE_COMPLETED") -- A duplicate completion cannot overwrite pre-loot ownership.
    open("cold-season")
    open("cold-season")
    count(7)

    banked, held = 1, 0
    fire("CHALLENGE_MODE_COMPLETED")
    banked = 0 -- Using already-owned reins before the first opening gives no new roll.
    open("previously-held")
    count(7)

    lootGUID, lootItem = nil, reins.item
    fire("CHALLENGE_MODE_COMPLETED")
    held = 1
    fire("LOOT_READY", true)
    fire("LOOT_OPENED", true, false)
    count(7) -- An item without a source cannot identify this chest.
    lootGUID, lootItem = "GameObject-0-1-2579-1-407496-late-guid", nil
    fire("LOOT_SLOT_CHANGED", 1)
    fire("LOOT_SLOT_CLEARED", 1)
    fire("LOOT_CLOSED")
    count(8)

    held, lootItem = 0, nil
    fire("CHALLENGE_MODE_COMPLETED")
    lootGUID, held = "GameObject-0-1-2579-1-407496-late-link", 1
    fire("LOOT_READY", true)
    lootGUID, lootItem = nil, reins.item
    held, owned[264] = 0, true -- The winning item can already have taught the final missing mount.
    fire("LOOT_SLOT_CLEARED", 1)
    fire("LOOT_SLOT_CLEARED", 1)
    fire("LOOT_CLOSED")
    count(9)

    held, owned[264], lootItem = 0, false, nil
    fire("CHALLENGE_MODE_COMPLETED")
    lootGUID, held = "GameObject-0-1-2579-1-407496-wrong-slot", 1
    fire("LOOT_READY", true)
    lootItem = reins.item
    fire("LOOT_SLOT_CLEARED", 2) -- The chest was only observed in slot 1.
    lootGUID = "GameObject-0-1-2579-1-999999-other-source"
    fire("LOOT_SLOT_CHANGED", 1)
    lootGUID = nil
    fire("LOOT_SLOT_CLEARED", 1)
    fire("LOOT_CLOSED")
    count(9)
    equal(atlas.rawStageAttempts(reins.key), 4, "Rarity's compatible local Deios history counts only Mythic 0")
    equal(atlas.rawStageAttempts(reins.key .. ":keystone"), 5, "independent chest attempts add to the same visible counter")
    MountAtlasAccountDB.characters["Player-CourserAlt"] = nil
    lootGUID, GetLootSlotLink, C_ChallengeMode, atlas.isActiveKeystoneInstance = oldLoot, oldLink, oldChallenge, oldRotation
    GetInstanceInfo, C_Item, C_MountJournal, C_RaidLocks, now = oldInfo, oldBags, oldJournal, oldLocks, startTime
end
do
    local id = 1219 -- Glacial Tidestorm
    local oldInfo, oldCount, oldSave, oldLoot, started = GetInstanceInfo, GetNumSavedInstances, GetSavedInstanceInfo, lootGUID, now
    local oldNotify, notifications = atlas.notifyKillStatistic, 0
    atlas.notifyKillStatistic = function(mountID)
        if mountID == id then notifications = notifications + 1 end
    end
    local map, save, reset = 2070, nil, now + 3600
    GetInstanceInfo = function()
        return "Battle of Dazar'alor", map == 0 and "none" or "raid", map == 0 and 0 or 16, nil, nil, nil, nil, map
    end
    GetNumSavedInstances = function() return save and 1 or 0 end
    GetSavedInstanceInfo = function()
        return "Battle of Dazar'alor", save, reset - now, 16, true, false, 1, true, nil, nil, nil, nil, nil, 2070
    end
    atlas.killStatistics[id] = statisticCatalog.killStatistics[id]
    local function victory()
        fire("ENCOUNTER_END", 2281, "Jaina", 16, 20, 1)
    end
    local function loot(guid)
        lootGUID = "GameObject-0-1-2070-1-311563-" .. guid
        fire("LOOT_READY", true)
        fire("LOOT_CLOSED")
    end
    local mount = { id = id }
    victory()
    save = 321
    fire("UPDATE_INSTANCE_INFO")
    fire("PLAYER_ENTERING_WORLD", true, false)
    map = 0
    fire("PLAYER_ENTERING_WORLD", false, false)
    map, save = 2070, 654
    fire("PLAYER_ENTERING_WORLD", false, false)
    loot("00001")
    equal(atlas.rawKills(mount, true), 0, "another Mythic raid save cannot claim the recorded victory")
    save = nil
    fire("PLAYER_ENTERING_WORLD", false, false)
    fire("PLAYER_ENTERING_WORLD", false, true)
    loot("00002")
    equal(atlas.rawKills(mount, true), 0, "loot waits until the current Mythic save is available")
    save = 321
    fire("UPDATE_INSTANCE_INFO")
    equal(atlas.rawKills(mount, true), 1, "the current save reconciles the already-opened chest without another loot event")
    fire("UPDATE_INSTANCE_INFO")
    loot("00002")
    equal(atlas.rawKills(mount, true), 1, "returning to the same Mythic raid save matches the pending victory once")
    equal(notifications, 1, "the reconciled opening announces once")

    now = now + 7200
    save, reset = 654, now + 3600
    loot("00004")
    save = nil
    fire("PLAYER_ENTERING_WORLD", false, true)
    victory()
    equal(atlas.rawKills(mount, true), 1, "a late victory needs the current save before it can match")
    save = 654
    fire("UPDATE_INSTANCE_INFO")
    fire("UPDATE_INSTANCE_INFO")
    equal(atlas.rawKills(mount, true), 2, "the saved opening matches a victory observed while the save was loading")
    equal(notifications, 2, "the victory reconciles and announces once")

    now = now + 7200
    save, reset = 987, now + 3600
    victory()
    now = now + 7200
    reset = now + 3600
    fire("PLAYER_ENTERING_WORLD", true, false)
    loot("00003")
    equal(atlas.rawKills(mount, true), 2, "a weekly reset expires any pending victories or openings before reuse")
    atlas.notifyKillStatistic = oldNotify
    atlas.killStatistics[id] = nil
    GetInstanceInfo, GetNumSavedInstances, GetSavedInstanceInfo, lootGUID, now = oldInfo, oldCount, oldSave, oldLoot, started
end
do
    local oldInfo, oldLoot, started = GetInstanceInfo, lootGUID, now
    local mode, map = 2, 2441
    local key = "mount:1481"
    GetInstanceInfo = function() return "Tazavesh", map == 0 and "none" or "party", mode, nil, nil, nil, nil, map end
    local function reenter()
        local previousMap, previousMode = map, mode
        map, mode = 0, 0
        fire("PLAYER_ENTERING_WORLD", false, false)
        map, mode = previousMap, previousMode
        fire("PLAYER_ENTERING_WORLD", false, false)
    end
    local function start()
        fire("ENCOUNTER_START", 2442, "So'leah", mode, 5)
    end
    local function defeat(success)
        fire("ENCOUNTER_END", 2442, "So'leah", mode, 5, success)
        if success == 1 then fire("BOSS_KILL", 2442, "So'leah") end
    end
    local function loot(source)
        lootGUID = source
        fire("LOOT_READY", true)
        fire("LOOT_OPENED", true, false)
        fire("LOOT_CLOSED")
    end
    defeat(0)
    equal(atlas.rawStageAttempts(key), 0, "a failed dungeon encounter does not count")
    defeat(1)
    equal(atlas.rawStageAttempts(key), 0, "a dungeon victory alone does not count")
    now = now + 4500
    fire("PLAYER_ENTERING_WORLD", false, true)
    loot("Creature-0-1-2441-1-180863-00001")
    equal(atlas.rawStageAttempts(key), 1, "a victory and delayed corpse loot after reload count once")
    now = now + 60
    defeat(1)
    equal(atlas.rawStageAttempts(key), 1, "a late repeat defeat event after loot does not count")
    loot("Creature-0-1-2441-1-180863-00002")
    equal(atlas.rawStageAttempts(key), 1, "a distinct corpse cannot reuse a resolved victory")
    start()
    defeat(1)
    loot("Creature-0-1-2441-1-180863-00003")
    equal(atlas.rawStageAttempts(key), 2, "a new normal dungeon encounter and loot count")

    start()
    defeat(1)
    reenter()
    loot("Creature-0-1-2441-1-180863-00004")
    equal(atlas.rawStageAttempts(key), 2, "a new visit cannot pair loot with a victory from the prior visit")
    fire("PLAYER_ENTERING_WORLD", false, true)
    defeat(1)
    equal(atlas.rawStageAttempts(key), 3, "loot before a victory survives reload in the same visit")

    start()
    loot("Creature-0-1-2441-1-180863-00005")
    reenter()
    defeat(1)
    equal(atlas.rawStageAttempts(key), 3, "a new visit cannot pair a victory with loot from the prior visit")
    loot("Creature-0-1-2441-1-180863-00006")
    equal(atlas.rawStageAttempts(key), 4, "matching proof from the new visit counts once")

    mode = 23
    fire("PLAYER_ENTERING_WORLD", false, false)
    local oldSavedCount, oldSavedInfo = GetNumSavedInstances, GetSavedInstanceInfo
    local expiry = now + 7200
    GetNumSavedInstances = function() return 2 end
    GetSavedInstanceInfo = function(index)
        local instance = index == 1 and 998 or 2441
        return "Dungeon", index, expiry - now, 23, true, false, nil, false, nil, nil, nil, nil, nil, instance
    end
    defeat(1)
    equal(atlas.rawStageAttempts(key), 4, "baseline Mythic also waits for loot")
    now = now + 4500
    loot("Creature-0-1-2441-1-180863-00007")
    equal(atlas.rawStageAttempts(key), 5, "baseline Mythic pairs delayed loot within the instance lock")
    start()
    defeat(1)
    loot("Creature-0-1-2441-1-180863-00008")
    assert(not atlas.pendingBossReward(1481), "an active Mythic lock cannot leave a receipt waiting on a new pull")
    equal(atlas.rawStageAttempts(key), 5, "baseline Mythic cannot count another encounter before the instance lock expires")
    now = now + 2800
    start()
    defeat(1)
    loot("Creature-0-1-2441-1-180863-00009")
    equal(atlas.rawStageAttempts(key), 6, "baseline Mythic counts victory and loot in a new lock")
    GetNumSavedInstances, GetSavedInstanceInfo = oldSavedCount, oldSavedInfo
    do
        mode = 2
        start()
        local oldAfter, delayed, announced = C_Timer.After, nil, 0
        C_Timer.After = function(delay, callback)
            if delay == .1 then delayed = callback else oldAfter(delay, callback) end
        end
        atlas.announceMountLootAward = function(id, item)
            assert(id == 1481 and item == 186638)
            announced = announced + 1
        end
        local receipt = "You receive loot: |Hitem:186638|h[Gearglider]|h."
        loot("Creature-0-1-2441-1-180863-00010")
        fire("CHAT_MSG_LOOT", receipt)
        defeat(0)
        assert(not atlas.mountLootAttemptsPending(1481) and not atlas.pendingBossReward(1481),
            "a wipe releases the old receipt immediately")
        start()
        fire("CHAT_MSG_LOOT", receipt)
        now = now + 21
        assert(delayed)()
        assert(not atlas.mountLootAttemptsPending(1481) and not atlas.acquisitionAttempts(key),
            "an unmatched receipt expires without recording a winning roll")
        start()
        fire("CHAT_MSG_LOOT", receipt)
        now = now + .15
        assert(delayed)()
        assert(atlas.mountLootAttemptsPending(1481) and not atlas.acquisitionAttempts(key),
            "personal loot before the first loot window belongs to the active encounter")
        loot("Creature-0-1-2441-1-180863-00011")
        fire("CHAT_MSG_LOOT", receipt)
        assert(delayed)()
        assert(atlas.mountLootAttemptsPending(1481) and not atlas.acquisitionAttempts(key) and announced == 0,
            "a receipt with an unfinished boss pair must not freeze the previous roll")
        now = now + .2
        defeat(1)
        equal(atlas.acquisitionAttempts(key).attempts, 7, "the delayed victory settles the exact winning roll")
        assert(announced == 1 and not atlas.mountLootAttemptsPending(1481), "only one announcement for both victory events")
        C_Timer.After, atlas.announceMountLootAward = oldAfter, nil
    end
    mode = 8
    defeat(1)
    equal(atlas.rawStageAttempts(key), 7, "a keystone boss alone does not confirm a chest")
    loot("GameObject-0-1-2441-1-526977-0000a")
    loot("GameObject-0-1-2441-1-526977-0000a")
    equal(atlas.rawStageAttempts(key), 8, "a keystone reward chest counts exactly once")

    local legacyCorpse = "Creature-0-1-720-1-52409-00007"
    mode, map = 15, 720
    character.stageLootGUIDs["bossloot:415:15:" .. legacyCorpse] = now + 7200
    fire("PLAYER_ENTERING_WORLD", false, true)
    fire("BOSS_KILL", 1203, "Ragnaros")
    loot(legacyCorpse)
    equal(atlas.rawStageAttempts("mount:415"), 0, "a saved raid corpse marker prevents another credit after upgrade")
    GetInstanceInfo, lootGUID, now = oldInfo, oldLoot, started
    print("PawAtlas boss rewards passed: paired raid and dungeon loot, delayed events, native reset and legacy locks")
end
local snapshotCount = #snapshots
statistic = 13
fire("PLAYER_LOGOUT")
equal(character.statistics[1040], 13, "logout saves the latest character statistic")
equal(#snapshots, snapshotCount + 1, "logout saves a planner snapshot")
equal(snapshots[#snapshots], true, "logout preserves raid-data readiness")
print("PawAtlas lifecycle passed: saved data, first world entry, encounter and loot deduplication, logout")

do
    local getInstanceInfo, characterDB = GetInstanceInfo, MountAtlasDB
    local previousChatFrame, chat = DEFAULT_CHAT_FRAME, {}
    local settings = MountAtlasAccountDB.settings
    local previousChatSetting = settings.chatMessages
    local map, instanceType, cardRefreshes, brokerCredits = 1813, "scenario", 0, 0
    local previousBrokerRecord, previousIslandMounts = atlas.recordBrokerAttempt, atlas.islandSalvageMounts
    atlas.islandSalvageMounts = statisticCatalog.islandSalvageMounts
    atlas.recordBrokerAttempt = function(ids)
        assert(ids == atlas.islandSalvageMounts, "island completions credit the associated mounts together")
        brokerCredits = brokerCredits + 1
    end
    function GetInstanceInfo() return "Instance", instanceType, 38, nil, nil, nil, nil, map end
    function atlas.refreshIslandExpeditionDetails() cardRefreshes = cardRefreshes + 1 end
    local previousStageAttempts = atlas.rawStageAttempts(stage.key)
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) chat[#chat + 1] = message end }
    settings.chatMessages = true

    equal(atlas.islandExpeditionCompletions(), 0, "old saves do not imply island history")
    fire("PLAYER_ENTERING_WORLD")
    fire("LFG_COMPLETION_REWARD")
    fire("ISLAND_COMPLETED", 100, 1)
    fire("ISLAND_COMPLETED", 1897, 1)
    equal(atlas.islandExpeditionCompletions(), 0, "entry, rewards and nonmatching maps do not count")
    map = nil
    fire("ISLAND_COMPLETED", 1813, 0)
    equal(atlas.islandExpeditionCompletions(), 1, "the completion event identifies the island while instance data loads")
    map = 1813
    fire("ISLAND_COMPLETED", 1813, 0)
    equal(atlas.islandExpeditionCompletions(), 1, "completion counts once regardless of winner")
    equal(cardRefreshes, 1, "completion refreshes the island card immediately")
    equal(brokerCredits, 1, "the Broker receives only the credited expedition")
    equal(atlas.rawStageAttempts(stage.key), previousStageAttempts, "completion leaves mount attempts intact")
    equal(#chat, 1, "duplicate completion prints once")
    equal(chat[1], "PawAtlas: Expeditions completed: 1", "expedition message uses the shared localized label")

    fire("PLAYER_LOGOUT")
    MountAtlasDB = { completedIslandMap = characterDB.completedIslandMap }
    map = 0
    fire("PLAYER_ENTERING_WORLD", true, true)
    map = 1813
    fire("ISLAND_COMPLETED", 1813, 0)
    equal(atlas.islandExpeditionCompletions(), 1, "saved character marker survives a reload on the island")

    map, instanceType = 0, "none"
    fire("PLAYER_ENTERING_WORLD")
    fire("ISLAND_COMPLETED", 1813, 0)
    equal(atlas.islandExpeditionCompletions(), 1, "exit and off-map completion do not count")
    map, instanceType = 1813, "scenario"
    fire("PLAYER_ENTERING_WORLD")
    fire("ISLAND_COMPLETED", 1813, 1)
    equal(atlas.islandExpeditionCompletions(), 2, "another run of the same island counts")
    map = 2124
    fire("PLAYER_ENTERING_WORLD")
    fire("ISLAND_COMPLETED", 2124, 1)
    equal(atlas.islandExpeditionCompletions(), 3, "a different island adds to the same total")

    local mainIslandDB = MountAtlasDB
    MountAtlasDB = {}
    player = "Player-islands"
    settings.chatMessages = false
    fire("PLAYER_ENTERING_WORLD", true, false)
    fire("ISLAND_COMPLETED", 2124, 1)
    equal(atlas.islandExpeditionCompletions(), 4, "another character adds to the same account total")
    equal(cardRefreshes, 4, "only credited completions refresh the island card")
    equal(#chat, 3, "muting attempt chat still tracks completions")
    equal(chat[3], "PawAtlas: Expeditions completed: 3", "chat shows the running account total")

    assert(atlas.removeAccountCharacter(player), "remove current expedition character")
    equal(atlas.islandExpeditionCompletions(), 3, "removing one character subtracts their contribution")
    settings.chatMessages = true
    map = 1813
    fire("PLAYER_ENTERING_WORLD")
    fire("ISLAND_COMPLETED", 1813, 1)
    equal(MountAtlasAccountDB.characters[player], nil, "completion does not recreate a removed character")
    equal(atlas.islandExpeditionCompletions(), 3, "suppressed completion does not change the total")
    equal(#chat, 3, "suppressed completion does not announce")
    equal(cardRefreshes, 4, "suppressed completion does not redraw the card")
    equal(brokerCredits, 4, "login, duplicate and suppressed events leave the latest Broker target alone")

    player, MountAtlasDB, map = "Player-test", mainIslandDB, 2124
    MountAtlasAccountDB.characters.offline.islandExpeditionCompletions = 7
    MountAtlasAccountDB.characters.offline.dreamseedPlots = { [208443] = { id = 208443, startedAt = now, dew = true } }
    MountAtlasAccountDB.characters.offline.dreamseedRewards = { [210059] = { key = "node:old", attempts = 7, expires = now + 60 } }
    MountAtlasAccountDB.characters.offline.dreamseedNamedRolls = { [208443] = { items = {}, expires = now + 60 } }
    assert(atlas.clearAttemptStatistics(), "clear account-wide attempt statistics")
    equal(MountAtlasAccountDB.characters.offline.dreamseedPlots, nil, "reset clears offline Dreamseed contributions")
    equal(MountAtlasAccountDB.characters.offline.dreamseedRewards, nil, "reset discards unlooted winning rolls")
    equal(MountAtlasAccountDB.characters.offline.dreamseedNamedRolls, nil, "reset discards name-only rolls")
    equal(atlas.islandExpeditionCompletions(), 0, "reset clears current and offline character histories")
    fire("ISLAND_COMPLETED", 2124, 1)
    equal(atlas.islandExpeditionCompletions(), 0, "reset does not allow recounting the completed island")
    map = 1813
    fire("PLAYER_ENTERING_WORLD")
    fire("ISLAND_COMPLETED", 1813, 1)
    equal(atlas.islandExpeditionCompletions(), 1, "a new run starts the account total after reset")
    equal(chat[4], "PawAtlas: Expeditions completed: 1", "new completions announce the post-reset total")

    player, GetInstanceInfo, MountAtlasDB = "Player-test", getInstanceInfo, characterDB
    DEFAULT_CHAT_FRAME, settings.chatMessages = previousChatFrame, previousChatSetting
    atlas.refreshIslandExpeditionDetails = nil
    atlas.recordBrokerAttempt, atlas.islandSalvageMounts = previousBrokerRecord, previousIslandMounts
    print("PawAtlas island expeditions passed: completion, saved deduplication, account total, chat, deletion and reset")
end

do
    local credited, faction, replacement = {}, "Horde", true
    local previousStageAttempts = atlas.rawStageAttempts(stage.key)
    local previousFaction, previousJournal = UnitFactionGroup, C_MountJournal
    UnitFactionGroup = function() return faction end
    C_MountJournal = { GetMountInfoByID = function(id)
        if id == 186 and replacement then return "Different mount", 1 end
    end }
    atlas.recordBrokerAttempt = function(ids)
        credited[#credited + 1] = assert(next(ids))
    end
    fire("PLAYER_ENTERING_WORLD", true, true)
    fire("QUEST_LOG_UPDATE")
    fire("ACHIEVEMENT_EARNED", 2136, true)
    fire("ACHIEVEMENT_EARNED", 614, false)
    fire("QUEST_TURNED_IN", 72328) -- Choice of a mount.
    fire("QUEST_TURNED_IN", 40378) -- Optional interaction during the quest.
    fire("QUEST_TURNED_IN", 61188) -- Starter of a chain.
    fire("QUEST_TURNED_IN", 11111) -- Data references a different native spell.
    equal(#credited, 0, "baseline and uncertain reward events do not select a mount")
    fire("ACHIEVEMENT_EARNED", 2136, false)
    fire("ACHIEVEMENT_EARNED", 2136, false)
    equal(credited[1], 262, "fresh mount achievement selects its exact catalog mount")
    equal(#credited, 1, "duplicate achievement event does not replace the latest credit")
    faction, replacement = "Alliance", false
    fire("ACHIEVEMENT_EARNED", 614)
    fire("QUEST_TURNED_IN", 11111)
    fire("QUEST_TURNED_IN", 62046)
    equal(credited[2], 271, "faction-appropriate achievement counts")
    equal(credited[3], 186, "direct reward turn-in identifies a cold-journal mount")
    equal(credited[4], 1391, "final chain turn-in credits the reward")
    equal(atlas.rawStageAttempts(stage.key), previousStageAttempts, "completion credits do not invent numeric attempts")
    UnitFactionGroup, C_MountJournal, atlas.recordBrokerAttempt = previousFaction, previousJournal, nil
    print("PawAtlas Broker conditions passed: exact achievements and quest rewards, faction, deduplication and no history")
end

do
    local callback, modeFrame
    local active, desired, chromie, redraws = false, false, false, 0
    local record = {}
    local env = setmetatable({ MountAtlasAccountDB = { characters = { player = record } },
        UnitGUID = function() return "player" end }, { __index = _G })
    env.CreateFrame = function()
        modeFrame = { events={}, units={}, RegisterEvent=function(self,event) self.events[event]=true end,
            RegisterUnitEvent=function(self,event,unit) self.events[event]=true; self.units[event]=unit end,
            SetScript=function(_,_,fn) callback=fn end }
        return modeFrame
    end
    env.C_PvP = { IsWarModeActive=function() return active end, IsWarModeDesired=function() return desired end }
    env.C_PlayerInfo = { IsPlayerInChromieTime=function() return chromie end }
    env.UnitChromieTimeID = function(unit) equal(unit,"player","timeline uses current player"); return 6 end
    env.C_ChromieTime = { GetChromieTimeExpansionOption=function(id) return {id=id,name="Timeline"} end }
    local modes = { addTranslations=function() end, refreshCharacterModes=function() redraws=redraws+1 end }
    setfenv(assert(loadfile("Core/Tracking.lua")), env)("PawAtlas", modes)
    equal(modeFrame.units.UNIT_PHASE,"player","phase events only observe current player")
    assert(modeFrame.events.PLAYER_FLAGS_CHANGED,"native player flag event is registered")
    local state=modes.currentCharacterModes()
    equal(state.warModeActive,false,"confirmed disabled war mode")
    equal(state.warModeDesired,false,"confirmed opt-out stays distinct from unknown")
    equal(state.chromieTimeActive,false,"confirmed inactive Chromie time")
    equal(state.chromieTimeID,nil,"inactive Chromie time has no stale timeline")
    callback(nil,"PLAYER_ENTERING_WORLD")
    local before=redraws
    callback(nil,"WAR_MODE_STATUS_UPDATE")
    equal(redraws,before,"duplicate mode event avoids redraw")
    active,desired,chromie=true,false,true
    callback(nil,"PLAYER_FLAGS_CHANGED","target")
    equal(redraws,before,"another unit's flag event cannot refresh current modes")
    callback(nil,"UNIT_PHASE","player")
    state=modes.currentCharacterModes()
    equal(state.warModeActive,true,"active and desired states are distinct")
    equal(state.warModeDesired,false,"pending desired state remains distinct")
    equal(state.chromieTimeName,"Timeline","exact native timeline name")
    equal(record.warModeDesired,false,"planner records opt-out even while War Mode is active")
    active,desired=true,true
    callback(nil,"WAR_MODE_STATUS_UPDATE")
    before=redraws
    active=false
    callback(nil,"PLAYER_ENTERING_WORLD")
    equal(redraws,before+1,"entering the instance refreshes the current modes")
    state=modes.currentCharacterModes()
    equal(state.warModeDesired,true,"instance entrance preserves the character's War Mode opt-in")
    equal(state.warModeActive,false,"War Mode is inactive in the instance")
    equal(record.warModeDesired,true,"planner keeps the opt-in while War Mode is inactive")

    desired=nil
    state=modes.currentCharacterModes()
    equal(state.warModeDesired,nil,"unavailable preference does not reuse the previous opt-in")
    callback(nil,"WAR_MODE_STATUS_UPDATE")
    equal(record.warModeDesired,true,"unknown preference preserves the last confirmed planner snapshot")

    before=redraws
    active,desired=true,true
    callback(nil,"PLAYER_ENTERING_WORLD")
    equal(redraws,before+1,"leaving the instance refreshes the current modes")
    state=modes.currentCharacterModes()
    equal(state.warModeDesired,true,"selected War Mode persists outside the instance")
    equal(state.warModeActive,true,"active War Mode returns outside the instance")

    active,desired=false,true
    env.issecretvalue=function(value) return value==true end
    state=modes.currentCharacterModes()
    equal(state.warModeDesired,nil,"unreadable native preference stays unknown")
    env.issecretvalue=nil
    for _, event in ipairs({ "PLAYER_UPDATE_RESTING", "PLAYER_LEVEL_UP", "ZONE_CHANGED", "ZONE_CHANGED_NEW_AREA",
        "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do
        assert(modeFrame.events[event],"native tooltip context event is registered")
        before=redraws
        callback(nil,event)
        equal(redraws,before+1,"tooltip refreshes on "..event)
    end
    env.C_PvP,env.C_PlayerInfo={},{}
    state=modes.currentCharacterModes()
    equal(state.warModeActive,nil,"missing war mode API stays unknown")
    equal(state.chromieTimeActive,nil,"missing Chromie API stays unknown")
    print("PawAtlas current modes passed: current player, unknown data, planner preference and native tooltip refresh")
end

do
    local plants = statisticCatalog.dreamseedPlants
    local first, second = plants[208443], plants[208511]
    local current, other, secret = {}, {}, {}
    local set, remaining, time, seeds, drops = 869, 180, 1000, 3, 25
    local map, position, listener, timers, rewards = 2200, first, nil, {}, {}
    local probe = { dreamseedPlants = plants, currentAttemptCharacter = function() return current end }
    local env = setmetatable({
        CreateFrame = function()
            listener = setmetatable({ events = {} }, { __index = frame })
            return listener
        end,
        C_Map = { GetBestMapForUnit = function() return map end, GetPlayerMapPosition = function() return position end },
        C_PlayerChoice = { GetCurrentPlayerChoiceInfo = function() return { options = { { widgetSetID = set } } } end },
        C_Item = { GetItemCount = function(id, bank, _, reagents, account)
            assert(id == 208047 and bank and reagents and account, "observe the seed across storage")
            return seeds
        end },
        C_CurrencyInfo = { GetCurrencyInfo = function(id) assert(id == 2650); return { quantity = drops } end },
        C_UIWidgetManager = {
            GetStatusBarWidgetVisualizationInfo = function() return { barValue = remaining } end,
            GetItemDisplayVisualizationInfo = function(widget) return rewards[widget] end,
        },
        C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = time + delay, fn = fn } end },
        GetServerTime = function() return time end,
        issecretvalue = function(value) return value == secret end,
    }, { __index = _G })
    local function reload()
        timers = {}
        setfenv(assert(loadfile("Core/Dreamseed.lua")), env)("PawAtlas", probe)
    end
    local function advance(seconds)
        time = time + seconds
        for i = #timers, 1, -1 do
            if timers[i].at <= time then table.remove(timers, i).fn() end
        end
    end
    local function event(name, ...)
        if listener.events[name] then listener.onEvent(listener, name, ...) end
    end
    local function loot(object) return probe.dreamseedLoot(current, object) end
    local function reward(widget, item, earned)
        rewards[widget] = { shownState = 1, itemInfo = { itemID = item, showAsEarned = earned } }
        event("UPDATE_UI_WIDGET", { widgetID = widget })
    end
    reload()
    reward(5182, 210219, true)
    event("PLAYER_CHOICE_UPDATE")
    event("UPDATE_UI_WIDGET", { widgetID = 4994 }) -- shared nurture bar
    event("CURRENCY_DISPLAY_UPDATE", 2650, 25, 4)
    event("CURRENCY_DISPLAY_UPDATE", 2650, 25, secret)
    event("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 67)
    seeds = 2
    event("BAG_UPDATE_DELAYED")
    equal(current.dreamseedPlots, nil, "stale reward, shared growth and a bank interaction are not personal spends")
    event("UNIT_SPELLCAST_CHANNEL_START", "player", "try", 417508)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "try", 417508)
    event("UNIT_SPELLCAST_INTERRUPTED", "player", "try", 417508)
    equal(current.dreamseedPlots, nil, "starting the seed channel grants nothing")

    event("UNIT_SPELLCAST_CHANNEL_START", "player", "plant", 417508)
    event("UNIT_SPELLCAST_CHANNEL_STOP", "player", "plant", 417508)
    seeds = 1
    event("BAG_UPDATE_DELAYED")
    equal(loot(405303), nil, "the previous chest cannot spend an immature crop")
    advance(10)
    remaining, position, set = 45, second, 921
    event("PLAYER_CHOICE_UPDATE")
    event("PLAYER_CHOICE_CLOSE")
    drops = 20
    event("CURRENCY_DISPLAY_UPDATE", 2650, 20, -5)
    advance(180)
    reload()
    local seed, dew = loot(405303), loot(406117)
    assert(seed.seed and not seed.dew and dew.dew and not dew.seed, "separate plots survive reload")
    equal(loot(), dew, "a name-only opening uses this nearby plot")
    equal(loot(406106), nil, "a small chest cannot consume a gigantic seed")
    equal(loot(999999), nil, "an unrelated object cannot fall back to proximity")
    position = { x = secret, y = 0.6 }
    equal(loot(), nil, "unreadable coordinates cannot select a plot")
    current, other = other, current
    equal(loot(405303), nil, "another character cannot harvest this contribution")
    current, other = other, current
    probe.finishDreamseedLoot(current, dew)
    equal(loot(406117), nil, "a harvested plot is consumed once")
    equal(loot(405303), seed, "harvesting one plot preserves others")

    -- Check the active set's own bloom widget and a last-second spend.
    set, position, remaining = 869, first, 1
    env.C_UIWidgetManager.GetAllWidgetsBySetID = function()
        return { { widgetID = 5182, widgetType = 27 }, { widgetID = 5184, widgetType = 27 } }
    end
    reward(5184, 210224, false)
    event("PLAYER_CHOICE_UPDATE")
    reward(5184, 210225, true)
    event("PLAYER_CHOICE_UPDATE")
    local nextCrop = loot(405303)
    assert(nextCrop.dew and not nextCrop.seed, "a new growth cycle drops the old seed credit")
    probe.finishDreamseedLoot(current, seed)
    equal(loot(405303), nextCrop, "a late close cannot consume a newer crop")
    seeds = 0
    event("BAG_UPDATE_DELAYED")
    assert(nextCrop.seed and nextCrop.dew, "personal seed and bloom rewards combine within a single crop")
    probe.finishDreamseedLoot(current, nextCrop)
    event("UPDATE_UI_WIDGET", { widgetID = 5184 })
    equal(loot(405303), nil, "a late widget cannot restore a harvested contribution")
    set = secret
    event("PLAYER_CHOICE_UPDATE")
    event("CURRENCY_DISPLAY_UPDATE", 2650, 15, -5)
    equal(loot(405303), nil, "a hidden or unrelated choice cannot authorize credit")

    seeds, set = 3, 869
    event("UNIT_SPELLCAST_CHANNEL_START", "player", "fast", 417508)
    event("UNIT_SPELLCAST_CHANNEL_STOP", "player", "fast", 417508)
    seeds = 2
    event("PLAYER_CHOICE_UPDATE")
    event("BAG_UPDATE_DELAYED")
    event("CURRENCY_DISPLAY_UPDATE", 2650, 15, -5)
    local fast = loot(405303)
    assert(fast.seed and fast.dew, "opening the watering UI before the bag event preserves planting")
    probe.finishDreamseedLoot(current, fast)
    set = 918
    reward(5182, 210217, false)
    event("PLAYER_CHOICE_UPDATE")
    seeds = 1
    event("BAG_UPDATE_DELAYED")
    event("CURRENCY_DISPLAY_UPDATE", 2650, 10, -5)
    local small = loot(406106)
    assert(small.dew and not small.seed, "a small bounty can never accept a gigantic seed")
    probe.finishDreamseedLoot(current, small)
    event("PLAYER_CHOICE_UPDATE")
    event("PLAYER_CHOICE_CLOSE")
    probe.resetDreamseedInteraction()
    advance(3)
    event("CURRENCY_DISPLAY_UPDATE", 2650, 5, -5)
    equal(loot(406106), nil, "a cleared interaction cannot restore a previous contribution")

    local restricted = setmetatable({}, { __index = function() error("read a restricted table") end })
    env.canaccesstable = function(value) return value ~= restricted end
    env.C_PlayerChoice.GetCurrentPlayerChoiceInfo = function() return { options = { restricted } } end
    event("PLAYER_CHOICE_UPDATE")
    env.C_PlayerChoice.GetCurrentPlayerChoiceInfo = function() return { options = { { widgetSetID = 869 } } } end
    env.C_UIWidgetManager.GetAllWidgetsBySetID = function() return { restricted } end
    env.C_UIWidgetManager.GetStatusBarWidgetVisualizationInfo = function() return restricted end
    env.C_CurrencyInfo.GetCurrencyInfo = function() return restricted end
    rewards[5182], rewards[5184] = restricted, { shownState = 1, itemInfo = restricted }
    position, seeds = restricted, secret
    event("PLAYER_CHOICE_UPDATE")
    event("UPDATE_UI_WIDGET", restricted)
    event("CURRENCY_DISPLAY_UPDATE", 2650, 5, -5)
    equal(loot(), nil, "a restricted position cannot select a plot")
    assert(loot(405303).dew and not loot(405303).seed, "a public delta remains usable when nested API data is restricted")
    print("PawAtlas Dreamseed contributions passed: planting, bloom, reload, overlapping plots, cycles and secret values")
end

do
    local catalog = withLocale({})
    for _, path in ipairs({ "Data/Rares.lua", "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua" }) do
        assert(loadfile(path))("PawAtlas", catalog)
    end
    local handlers, messages, source, mouseover, tooltip = {}, {}, nil, nil, nil
    local registered = {}
    local lootSlotsWithoutSource = 0
    local sceneTime, covenant, currentMap = now, 0, 2413
    local bagCount, bagReads, requests, boxSpell = 3, 0, 0, nil
    local starterCount, starterReads = nil, 0
    local character = {}
    local account = { settings = {}, characters = { player = character } }
    local env = setmetatable({ MountAtlasAccountDB = account, MountAtlasDB = { lastAttempts = {} } }, { __index = _G })
    env._G, env.LOOT_ITEM_SELF = env, "You receive loot: %s."
    env.LOOT_ITEM_PUSHED_SELF = "You receive item: %s."
    env.CreateFrame = function()
        local events = {}
        return { RegisterEvent = function(_, name) events[name] = true end,
            RegisterUnitEvent = function() end, UnregisterEvent = function() end,
            SetScript = function(_, _, callback)
                handlers[#handlers + 1], registered[callback] = callback, events
            end }
    end
    env.UnitGUID = function(unit) if unit == "mouseover" then return mouseover else return "player" end end
    env.C_MountJournal = { GetMountInfoByID = function() return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, false end }
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) messages[#messages + 1] = message end }
    env.GameTooltipTextLeft1 = { GetText = function() return tooltip end }
    env.GetTime = function() return sceneTime end
    env.GetServerTime = env.GetTime
    env.C_Map = { GetBestMapForUnit = function() return currentMap end }
    local chatTimers = {}
    env.C_Timer = { After = function(delay, callback)
        if delay == .2 then chatTimers[#chatTimers + 1] = callback else C_Timer.After(delay, callback) end
    end }
    local function flushLootChat()
        while #chatTimers > 0 do table.remove(chatTimers, 1)() end
    end
    env.C_QuestLog = { IsQuestFlaggedCompletedOnAccount = function(id) return id == 90474 end }
    env.C_Covenants = { GetActiveCovenantID = function() return covenant end }
    env.C_Item = {
        GetItemCount = function(id, bank)
            if id == 900001 and not bank then bagReads = bagReads + 1; return bagCount end
            if id == 187282 and not bank then starterReads = starterReads + 1; return starterCount end
        end,
        GetItemSpell = function(id) if id == 900001 then return "Container spell", boxSpell end end,
        RequestLoadItemDataByID = function() requests = requests + 1 end,
    }
    env.GetNumLootItems = function() return source and 1 or lootSlotsWithoutSource end
    env.GetLootSourceInfo = function()
        if type(source) == "table" then return unpack(source) end
        return source, 1
    end
    env.IsFishingLoot = function() return false end
    env.C_DateAndTime = { GetSecondsUntilDailyReset = function() return 3600 end }
    local testAtlas = { mounts = {}, attemptStages = {}, killStatistics = {}, attemptSpells = catalog.attemptSpells,
        attemptNodeNames = catalog.attemptNodeNames, currentAttemptCharacter = function() return character end,
        addTranslations = function() end, usesKillAPI = function() return false end,
        L = catalog.L, getLocale = function() return "ruRU" end }
    local dreamseeds = { 1808, 1810, 1815, 1816, 1817, 1833, 1835 }
    for _, id in ipairs({ 400, 656, 1389, 1395, 1426, 1434, 1493, 1585, 1617, 2159, 2749, unpack(dreamseeds) }) do
        if id ~= 1426 then testAtlas.mounts[#testAtlas.mounts + 1] = { id = id } end
        testAtlas.attemptStages[id] = catalog.attemptStages[id]
    end
    testAtlas.attemptStages[900] = { reward = { key = "mount:900", method = "USE", items = { 900001 } } }
    testAtlas.planStageOpportunityKey = function(mount, definition)
        if mount.id == 1426 then return "stage:" .. definition.key .. ":daily", "daily" end
    end
    setfenv(assert(loadfile("Core/AttemptStages.lua")), env)("PawAtlas", testAtlas)
    testAtlas.initializeAttemptStages()
    local function event(name, ...) handlers[1](nil, name, ...) end

    local initialRequests = requests
    assert(initialRequests > 0, "initialization requests tracked item data")
    event("PLAYER_ENTERING_WORLD")
    equal(requests, initialRequests, "world entry reuses the static item index")
    equal(bagReads, 2, "initialization and world entry sample current inventory")
    event("LOOT_OPENED", false, false)
    event("LOOT_CLOSED")
    equal(bagReads, 2, "ordinary loot close does not rescan tracked boxes")
    event("LOOT_OPENED", false, true)
    bagCount = 2
    event("BAG_UPDATE_DELAYED")
    local readsAfterFirst = bagReads
    event("LOOT_CLOSED")
    equal(bagReads, readsAfterFirst, "loot close reuses confirmed bag-update result")
    equal(testAtlas.rawStageAttempts("mount:900"), 1, "first box counts once")
    event("LOOT_OPENED", false, true)
    bagCount = 1
    event("LOOT_CLOSED")
    equal(testAtlas.rawStageAttempts("mount:900"), 2, "second box counts immediately when close precedes the delayed event")
    event("BAG_UPDATE_DELAYED")
    equal(testAtlas.rawStageAttempts("mount:900"), 2, "late bag update cannot duplicate a box")
    event("LOOT_OPENED", false, true)
    event("LOOT_CLOSED")
    event("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 123)
    bagCount = 0
    event("LOOT_OPENED", false, true)
    event("BAG_UPDATE_DELAYED")
    event("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 123)
    event("BAG_UPDATE_DELAYED")
    equal(testAtlas.rawStageAttempts("mount:900"), 2, "bank transfers cannot use an old item-loot window")
    bagCount = 2
    event("BAG_UPDATE_DELAYED")
    event("LOOT_OPENED", false, true)
    event("LOOT_CLOSED")
    bagCount = 1
    event("BAG_UPDATE_DELAYED")
    equal(testAtlas.rawStageAttempts("mount:900"), 3, "unresolved close leaves the later bag decrease eligible")
    boxSpell = 900002
    event("ITEM_DATA_LOAD_RESULT", 900001, true)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-container", boxSpell)
    bagCount = 0
    event("BAG_UPDATE_DELAYED")
    equal(testAtlas.rawStageAttempts("mount:900"), 4, "late item metadata supports a container cast without a loot window")

    -- A zone corpse maintains the existing statistic but is not proof of a
    -- skyshard receipt, and must not emit an incomplete collection message.
    source = "Creature-0-1-2-3-12345-000000001"
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("item:255826"), 1, "skyshard zone statistic retained")
    equal(#messages, 0, "unknown collection rate stays silent")
    testAtlas.attemptStages[2749].item.rate = 100
    source = "Creature-0-1-2-3-12345-000000002"
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("item:255826"), 2, "known collection rate still counts")
    flushLootChat()
    equal(#messages, 1, "known collection rate still announces")
    testAtlas.attemptStages[2749].item.rate = nil
    testAtlas.attemptStages[2749].item.required = 1
    source = "Creature-0-1-2-3-12345-000000003"
    event("LOOT_READY")
    flushLootChat()
    equal(#messages, 2, "ordinary unknown-rate drop still announces")
    testAtlas.attemptStages[2749].item.required = 500

    -- Both figurines are encounters with a figurine, not Dormus kills.
    do
        local previous = testAtlas.currentAttemptCharacter
        testAtlas.currentAttemptCharacter = function() error("untracked mouseover read the attempt history") end
        mouseover = "Creature-0-1-2-3-12345-000000001"
        event("UPDATE_MOUSEOVER_UNIT")
        testAtlas.currentAttemptCharacter = previous
    end
    for i, npc in ipairs({ 50410, 50409 }) do
        mouseover = "Creature-0-1-2-3-" .. npc .. "-000000001"
        event("UPDATE_MOUSEOVER_UNIT")
        event("UPDATE_MOUSEOVER_UNIT")
        equal(testAtlas.rewardAttemptProgress({ id = 400 }).attempts, i, "one attempt per figurine GUID")
    end
    equal(testAtlas.rewardAttemptProgress({ id = 400 }).event, "MOUSEOVER", "figurine progress identifies its event")
    event("PLAYER_ENTERING_WORLD")
    event("UPDATE_MOUSEOVER_UNIT")
    equal(testAtlas.rawStageAttempts("mount:400"), 2, "figurine GUID survives world entry")

    local function openNamedNode(name, slots)
        source, tooltip, lootSlotsWithoutSource = nil, catalog.attemptNodeNames[name], slots or 1
        event("UNIT_SPELLCAST_START", "player", "Cast-node", 3365)
        event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-node", 3365)
        event("LOOT_READY")
    end
    local function closeNode()
        source, tooltip, lootSlotsWithoutSource = nil, nil, 0
        event("LOOT_CLOSED")
        flushLootChat()
    end
    local function receiveNodeItem(item, lineID)
        event("CHAT_MSG_LOOT", "You receive loot: |Hitem:" .. item .. "|h[test]|h.",
            nil, nil, nil, nil, nil, nil, nil, nil, nil, lineID)
    end
    local function collectNode(guid, name, slots)
        local object = guid and "GameObject-0-1-2-3-" .. guid
        source = object
        if name then openNamedNode(name, slots) else event("LOOT_READY") end
        event("LOOT_READY")
        if object then
            source = object
            event("LOOT_OPENED", true, false)
        end
        closeNode()
    end

    do
        local renown = 24
        env.C_MajorFactions = { GetMajorFactionData = function(id)
            if id == 2507 then return { renownLevel = renown } end
        end }
        local function pack(guid, expected, name)
            collectNode(guid, name)
            equal(testAtlas.rawStageAttempts("mount:1617"), expected, "Expedition Scout's Pack " .. guid)
        end
        pack("376587-000001", 0)
        renown = 25
        pack("999999-000002", 0)
        pack("376587-000003", 1, "Expedition Scout's Pack")
        pack("376587-000003", 1, "Expedition Scout's Pack")
        pack("999999-000009", 1, "Expedition Scout's Pack")
        env.C_MajorFactions = { GetCurrentRenownLevel = function(id) if id == 2507 then return renown end end }
        pack("376587-000004", 2)
        renown = nil
        pack("376587-000005", 2)
        renown = 25
        collectNode(nil, "Expedition Scout's Pack")
        equal(testAtlas.rawStageAttempts("mount:1617"), 3, "localized pack still works without a loot GUID")
        env.C_MajorFactions = nil
    end

    do
        local instance, currency, amounts = 1626, 1155, { 100 }
        local defaultSlots = env.GetNumLootItems
        env.GetInstanceInfo = function() return nil, "scenario", nil, nil, nil, nil, nil, instance end
        env.GetNumLootItems = function() return defaultSlots() > 0 and #amounts or 0 end
        env.GetLootSlotLink = function() return "|Hcurrency:" .. currency .. "|h[Mana]|h" end
        env.GetLootSlotInfo = function(slot) return 1, "Mana", amounts[slot] end
        local function invitation(guid, expected, name)
            collectNode(guid, name)
            equal(testAtlas.rawStageAttempts("item:140495"), expected, "Torn Invitation " .. (guid or name))
        end
        local chest = "Glimmering Treasure Chest"
        invitation("251953-000001", 0, chest)
        invitation("252451-000002", 0, chest)
        instance = 9999
        invitation("252452-000003", 0)
        invitation(nil, 0, chest)
        instance, currency = 1626, 1156
        invitation("252452-000004", 0)
        currency, amounts = 1155, { 101 }
        invitation("252452-000005", 0)
        amounts = { 50, 50 }
        invitation("252452-000006", 0)
        invitation(nil, 0, chest)
        amounts = { 100 }
        openNamedNode(chest)
        receiveNodeItem(140495, 101)
        source = "GameObject-0-1-2-3-252452-000007"
        event("LOOT_OPENED", true, false)
        equal(testAtlas.acquisitionAttempts("item:140495").attempts, 1, "the late chest ID confirms the first invitation roll")
        closeNode()
        invitation("252452-000007", 1)
        invitation(nil, 2, chest)
        env.GetInstanceInfo, env.GetNumLootItems = nil, defaultSlots
        env.GetLootSlotLink, env.GetLootSlotInfo = nil, nil
    end

    do
        currentMap = 942
        collectNode("351948-000002")
        equal(testAtlas.rawStageAttempts("mount:1389"), 0, "an exact chest ID still respects the excluded map")
        currentMap = 1525
        local chests = { 351948 }
        for id = 357228, 357238 do chests[#chests + 1] = id end
        for i, id in ipairs(chests) do
            collectNode(id .. "-000001")
            equal(testAtlas.rawStageAttempts("mount:1389"), i, "Forgotten Chest " .. id)
        end
        collectNode("357238-000001")
        equal(testAtlas.rawStageAttempts("mount:1389"), 12, "reopening the same Forgotten Chest")
        collectNode("999999-000003", "Forgotten Chest")
        equal(testAtlas.rawStageAttempts("mount:1389"), 12, "late unrelated GUID overrides the Forgotten Chest name")
        collectNode(nil, "Forgotten Chest")
        equal(testAtlas.rawStageAttempts("mount:1389"), 13, "Forgotten Chest without a loot GUID")
        sceneTime = sceneTime + .3
        tooltip = catalog.attemptNodeNames["Forgotten Chest"]
        event("UNIT_SPELLCAST_START", "player", "Cast-next", 3365)
        event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-next", 3365)
        receiveNodeItem(183798, 105)
        collectNode("351948-000008")
        equal(testAtlas.acquisitionAttempts("mount:1389").attempts, 14, "early autoloot chat belongs to the new cast")
        currentMap = 1970
        collectNode("375363-000001")
        equal(testAtlas.rawStageAttempts("mount:1585"), 1, "Mawsworn Supply Chest by GUID alone")
        lootSlotsWithoutSource = 1
        event("LOOT_READY", true)
        event("LOOT_OPENED", true, false)
        source = "GameObject-0-1-2-3-375363-000002"
        event("LOOT_SLOT_CLEARED", 1)
        event("LOOT_SLOT_CHANGED", 1)
        closeNode()
        equal(testAtlas.rawStageAttempts("mount:1585"), 2, "a late object source does not require an opening cast")
        source = { "GameObject-0-1-2-3-351948-000009", 1, "GameObject-0-1-2-3-351948-000010", 1,
            "GameObject-0-1-2-3-375363-000003", 1, "GameObject-0-1-2-3-999999-000011", 1 }
        event("LOOT_READY", true)
        event("LOOT_READY", true)
        flushLootChat()
        equal(testAtlas.rawStageAttempts("mount:1389"), 16, "same-stage chests with distinct GUIDs are independent")
        equal(testAtlas.rawStageAttempts("mount:1585"), 3, "a separate chest in the same slot retains its own attempt")
        assert(not character.stageLootGUIDs["node:GameObject-0-1-2-3-999999-000011"], "unrelated objects were not counted")
        collectNode("375363-000004")
        equal(testAtlas.rawStageAttempts("mount:1585"), 4, "a second autoloot without an intervening close still counts")
        openNamedNode("Mawsworn Supply Chest")
        flushLootChat()
        sceneTime = sceneTime + 9
        source = "GameObject-0-1-2-3-375363-000005"
        event("LOOT_READY", true)
        flushLootChat()
        equal(testAtlas.rawStageAttempts("mount:1585"), 6, "an expired named cast cannot absorb a different chest")
        source = nil
        env.IsFishingLoot = function() return true end
        event("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-fishing", 7620)
        event("LOOT_READY", true)
        event("LOOT_OPENED", true, false)
        closeNode()
        equal(testAtlas.rawStageAttempts("item:187662"), 1, "an unclosed object autoloot cannot suppress a new fishing cast")
        local refreshes = 0
        testAtlas.queueAttemptRefresh = function(capture)
            equal(capture, false, "fishing progress needs no new plan snapshot")
            refreshes = refreshes + 1
        end
        event("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-first", 7620)
        event("LOOT_READY", true)
        event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-first", 7620)
        event("LOOT_READY", true)
        equal(testAtlas.rawStageAttempts("item:187662"), 2, "a repeated cast and loot event cannot repeat a catch")
        event("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-next", 7620)
        event("LOOT_READY", false)
        event("LOOT_OPENED", false, false)
        closeNode()
        equal(testAtlas.rawStageAttempts("item:187662"), 3, "the next catch counts without a previous LOOT_CLOSED")
        equal(refreshes, 2, "each new catch still refreshes progress once")
        testAtlas.queueAttemptRefresh = nil
        event("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-unclosed", 7620)
        event("LOOT_READY", true)
        event("LOOT_READY", true)
        flushLootChat()
        local beforeZone = testAtlas.rawStageAttempts("item:255826")
        sceneTime, currentMap, lootSlotsWithoutSource = sceneTime + 12, 2413, 1
        source = "Creature-0-1-2-3-12345-000000004"
        event("LOOT_SLOT_CHANGED", 1)
        equal(testAtlas.rawStageAttempts("item:255826"), beforeZone, "the catch itself cannot become a zone attempt")
        source = nil
        env.IsFishingLoot = function() return false end
        event("LOOT_READY", false)
        event("LOOT_OPENED", false, false)
        source = "Creature-0-1-2-3-12345-000000005"
        event("LOOT_SLOT_CHANGED", 1)
        event("LOOT_SLOT_CLEARED", 1)
        closeNode()
        equal(testAtlas.rawStageAttempts("item:255826"), beforeZone + 1, "an unclosed catch cannot hide the next late corpse")
        currentMap = 1970
    end

    do
        local plot
        function testAtlas.dreamseedLoot(who, object)
            assert(who == character)
            if plot and (not plot.object or plot.object == object) then return plot end
        end
        function testAtlas.finishDreamseedLoot(who, consumed)
            assert(who == character)
            if consumed == plot then plot = nil end
        end
        local function contribute(seed, dew, object)
            plot = { seed = seed, dew = dew, object = object, startedAt = sceneTime }
        end
        local function seed(guid, large, winter, name, slots)
            collectNode(guid, name, slots)
            for _, id in ipairs(dreamseeds) do
                equal(testAtlas.rawStageAttempts("mount:" .. id), id == 1815 and winter or large,
                    "Dreamseed Cache " .. (guid or name) .. " for mount " .. id)
            end
        end
        currentMap = 2200
        local cache = "Dreamseed Cache"
        seed("406139-000000", 0, 0)
        seed(nil, 0, 0, cache)
        contribute(true, true)
        seed("406139-000001", 1, 1)
        assert(not plot, "the opening consumes both personal contributions once")
        seed("406139-000001", 1, 1)
        contribute(nil, true)
        seed("406147-000002", 1, 2)
        contribute(nil, true)
        seed("408107-000003", 1, 2)
        assert(plot, "an unrelated source does not consume a contribution")
        seed("406147-000004", 1, 3, cache)
        seed("406147-000004", 1, 3, cache)
        contribute(true, true)
        seed("408107-000005", 1, 3, cache)
        seed(nil, 1, 3, cache, 0)
        assert(plot, "an empty opening does not consume a contribution")
        seed(nil, 2, 4, cache, 1)

        -- All six shared rewards must agree on exactly 17 of the 51 cache IDs.
        local shared, large = {}, 0
        for _, id in ipairs(dreamseeds) do
            equal(#catalog.attemptStages[id].reward.objects, id == 1815 and 51 or 17, "Dreamseed variants for " .. id)
        end
        for _, object in ipairs(catalog.attemptStages[1808].reward.objects) do shared[object] = true end
        for i, object in ipairs(catalog.attemptStages[1815].reward.objects) do
            if shared[object] then large = large + 1 end
            contribute(shared[object], true, object)
            seed(object .. "-000006", 2 + large, 4 + i)
        end
        equal(large, 17, "all shared caches can grant a Winter Night Dreamsaber attempt for dew")
        local before, after, timers = testAtlas.rawStageAttempts("mount:1808"), env.C_Timer.After, {}
        env.C_Timer.After = function(delay, callback)
            if delay == .1 then timers[#timers + 1] = callback else after(delay, callback) end
        end
        local function flushReceipts()
            sceneTime = sceneTime + .2
            while #timers > 0 do table.remove(timers, 1)() end
        end
        contribute(true, true)
        openNamedNode(cache, 2)
        event("LOOT_OPENED", false, false)
        receiveNodeItem(209947, 102)
        flushReceipts()
        assert(testAtlas.hasPendingNodeLoot() and testAtlas.mountLootAttemptsPending(1808), "manual looting waits for the cache")
        equal(testAtlas.acquisitionAttempts("mount:1808"), nil, "the loot timer cannot save the previous roll")
        closeNode()
        assert(not testAtlas.hasPendingNodeLoot() and not testAtlas.mountLootAttemptsPending(1808), "closing settles the cache")
        equal(testAtlas.rawStageAttempts("mount:1808"), before + 1, "manual looting counts the cache once")
        equal(testAtlas.acquisitionAttempts("mount:1808").attempts, before + 1, "the personal award uses this opening")

        contribute(nil, true)
        openNamedNode(cache)
        receiveNodeItem(209950, 103)
        source = "GameObject-0-1-2-3-406147-000011"
        event("LOOT_SLOT_CHANGED", 1)
        assert(not testAtlas.hasPendingNodeLoot(), "the exact small cache resolves the pending name")
        closeNode()
        contribute(true, true)
        collectNode("406139-000012")
        flushReceipts()
        equal(testAtlas.captureMountAcquisition({ id = 1810 }), nil, "an incompatible receipt or a purchase cannot freeze a later roll")
        receiveNodeItem(209950, 104)
        equal(testAtlas.acquisitionAttempts("mount:1810").attempts, before + 2, "late chat uses the last exact cache without a cast")
        local journal = env.C_MountJournal.GetMountInfoByID
        env.C_MountJournal.GetMountInfoByID = function(id)
            return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, id == 1810
        end
        local printed = #messages
        contribute(true, true)
        collectNode("406139-000013")
        equal(#messages, printed + 6, "only uncollected shared rewards appear in chat")
        equal(testAtlas.rawStageAttempts("mount:1810"), before + 3, "the shared source retains its lifetime count")
        equal(testAtlas.acquisitionAttempts("mount:1810").attempts, before + 2, "the learned reward keeps the winning roll")
        env.C_MountJournal.GetMountInfoByID = journal
        local credits = {}
        function testAtlas.recordBrokerAttempt(ids) credits[#credits + 1] = ids end
        local function checkRoll(seedCount, dewCount, scenario)
            for _, id in ipairs(dreamseeds) do
                local expected = id == 1815 and dewCount or seedCount
                equal(testAtlas.rawStageAttempts("mount:" .. id), expected, scenario .. " raw " .. id)
                equal(testAtlas.rewardAttemptProgress({ id = id }).attempts, expected, scenario .. " card " .. id)
            end
        end
        local seeds, dew = testAtlas.rawStageAttempts("mount:1808"), testAtlas.rawStageAttempts("mount:1815")
        local prefix = "GameObject-0-1-2-3-406139-"
        local unread = prefix .. "000005"
        printed = #messages
        contribute(nil, true)
        lootSlotsWithoutSource = 0
        event("LOOT_READY", true)
        event("LOOT_OPENED", true, false)
        source = unread
        event("LOOT_SLOT_CHANGED", 1)
        event("LOOT_SLOT_CHANGED", 1)
        event("LOOT_SLOT_CLEARED", 1)
        event("LOOT_READY", true)
        event("LOOT_OPENED", true, false)
        closeNode()
        dew = dew + 1
        checkRoll(seeds, dew, "dew only, GUID first visible on a slot change")
        assert(#credits == 1 and credits[1][1815] and not credits[1][1808], "only Winter was credited to the broker")
        assert(#messages == printed + 1 and messages[#messages]:find(catalog.attemptStages[1815].reward.name, 1, true),
            "only Winter has a chat message for dew")
        assert(character.stageLootGUIDs["node:" .. unread] and not plot, "a credited GUID consumes the matching contribution")
        collectNode("406139-000005")
        checkRoll(seeds, dew, "same GUID with no new contribution")

        -- No LOOT_CLOSED between the two chests. The first autoloot also
        -- settles its chat before the next GUID appears.
        printed = #messages
        contribute(true, nil)
        source = prefix .. "000016"
        event("LOOT_READY", true)
        event("LOOT_READY", true)
        flushLootChat()
        seeds = seeds + 1
        checkRoll(seeds, dew, "purple seed only, ready-only autoloot")
        assert(not plot and #messages == printed + 6, "six seed rolls, no Winter message")
        assert(#credits == 2 and not credits[2][1815] and credits[2][1808], "broker excludes Winter without dew")
        contribute(true, true)
        source = prefix .. "000017"
        event("LOOT_READY", true)
        closeNode()
        seeds, dew = seeds + 1, dew + 1
        checkRoll(seeds, dew, "new GUID without a close counts both contributions")
        assert(#credits == 3 and credits[3][1815] and credits[3][1810] and #messages == printed + 13,
            "the second cache has a new broker credit and seven chat messages")
        collectNode("406139-000017")
        checkRoll(seeds, dew, "repeated second chest")
        sceneTime = sceneTime + 181
        contribute(nil, true)
        collectNode("406139-000017")
        dew = dew + 1
        checkRoll(seeds, dew, "a proven new growth cycle may reuse the same GUID")
        source = prefix .. "000018"
        event("LOOT_READY", true)
        assert(not character.stageLootGUIDs["node:" .. source], "no GUID reservation without an actual roll")
        event("LOOT_OPENED", true, false)
        contribute(true, true)
        closeNode()
        seeds, dew = seeds + 1, dew + 1
        checkRoll(seeds, dew, "personal evidence arrives after the slots disappear")

        contribute(true, nil)
        source = prefix .. "000019"
        event("LOOT_READY", true)
        plot.dew = true
        event("LOOT_OPENED", true, false)
        event("LOOT_SLOT_CLEARED", 1)
        closeNode()
        seeds, dew = seeds + 1, dew + 1
        checkRoll(seeds, dew, "a late second contribution adds only its own roll")
        contribute(nil, true)
        source = "GameObject-0-1-2-3-408107-000020"
        event("LOOT_READY", true)
        source = prefix .. "000020"
        event("LOOT_SLOT_CLEARED", 1)
        closeNode()
        dew = dew + 1
        checkRoll(seeds, dew, "a valid source can replace a foreign source on a cleared slot")

        -- The actual reward slot belongs to the first chest. Its delayed
        -- personal receipt must still name that roll after the second chest.
        env.GetLootSlotLink = function() return "|Hitem:210058|h[reins]|h" end
        source = prefix .. "000021"
        event("LOOT_READY", true)
        env.GetLootSlotLink = nil
        closeNode()
        equal(testAtlas.rawStageAttempts("mount:1816"), seeds + 1, "an identified pair of reins proves its own roll")
        equal(testAtlas.rawStageAttempts("mount:1817"), seeds, "a drop cannot prove the other five rolls")
        equal(testAtlas.acquisitionAttempts("mount:1816"), nil, "the item link alone cannot identify its recipient")
        contribute(true, nil)
        collectNode("406139-000022")
        receiveNodeItem(210058, 106)
        receiveNodeItem(210058, 106)
        equal(testAtlas.acquisitionAttempts("mount:1816").attempts, seeds + 1, "a delayed receipt finds its own cache")
        equal(testAtlas.rawStageAttempts("mount:1816"), seeds + 2, "the replay is not a third roll")
        source = prefix .. "000023"
        event("LOOT_READY", true)
        event("CHAT_MSG_LOOT", "You receive item: |Hitem:210057|h[purchase]|h.", nil, nil, nil, nil, nil, nil, nil, nil, nil, 107)
        closeNode()
        equal(testAtlas.acquisitionAttempts("mount:1817"), nil, "a purchase cannot win an unconfirmed opening")
        equal(testAtlas.rawStageAttempts("mount:1817"), seeds + 1, "a purchase cannot establish an attempt")
        receiveNodeItem(210057, 108)
        equal(testAtlas.acquisitionAttempts("mount:1817").attempts, seeds + 2, "a personal drop proves one missing roll")
        equal(testAtlas.rawStageAttempts("mount:1815"), dew, "the personal drop cannot also imply dew")
        source = prefix .. "000026"
        event("LOOT_READY", false)
        event("LOOT_OPENED", false, false)
        source = nil
        env.GetLootSlotLink = function() return "|Hitem:210769|h[reins]|h" end
        event("LOOT_SLOT_CHANGED", 1)
        env.GetLootSlotLink = nil
        closeNode()
        receiveNodeItem(210769, 109)
        equal(testAtlas.acquisitionAttempts("mount:1833").attempts, seeds + 2, "a late link keeps its original source")
        sceneTime = sceneTime + 4
        lootSlotsWithoutSource = 1
        event("LOOT_READY", false)
        event("LOOT_OPENED", false, false)
        receiveNodeItem(210775, 110)
        flushReceipts()
        source = prefix .. "000027"
        event("LOOT_SLOT_CHANGED", 1)
        closeNode()
        equal(testAtlas.acquisitionAttempts("mount:1835").attempts, seeds + 2, "manual receipt before a late source without a cast")
        contribute(nil, true)
        source = prefix .. "000028"
        event("LOOT_READY", true)
        contribute(nil, true)
        source = prefix .. "000029"
        event("LOOT_READY", true)
        closeNode()
        dew = dew + 2
        equal(testAtlas.rawStageAttempts("mount:1815"), dew, "back-to-back GUIDs before the first autoloot timer")
        testAtlas.dreamseedPlants = catalog.dreamseedPlants
        for i, elapsed in ipairs({ 9, 1 }) do
            contribute(nil, true)
            plot.id = 208443
            openNamedNode(cache)
            flushLootChat()
            sceneTime = sceneTime + elapsed
            contribute(nil, true, 406139)
            plot.id = 208607
            source = prefix .. "00003" .. i
            event("LOOT_READY", true)
            closeNode()
            dew = dew + 2
            equal(testAtlas.rawStageAttempts("mount:1815"), dew, "name-only autoloot and another plot after " .. elapsed .. "s")
        end
        do
            local counts = {}
            for _, id in ipairs(dreamseeds) do counts[id] = testAtlas.rawStageAttempts("mount:" .. id) end
            local function check(delta, scenario)
                for id, count in pairs(counts) do
                    equal(testAtlas.rawStageAttempts("mount:" .. id), count + (id == 1815 and delta or 0), scenario)
                end
            end
            contribute(nil, true)
            openNamedNode(cache)
            event("LOOT_READY", true)
            assert(testAtlas.hasPendingNodeLoot(), "the named cache is waiting for its source or autoloot timer")
            check(0, "before logout from a name-only cache")
            event("PLAYER_LOGOUT")
            check(1, "logout commits one confirmed name-only attempt")
            assert(not plot, "logout consumes the credited contribution")
            event("PLAYER_LOGOUT")
            closeNode()
            check(1, "repeated logout, close and timers do not re-credit the cache")

            openNamedNode(cache)
            event("PLAYER_LOGOUT")
            closeNode()
            check(1, "logout cannot credit a cache without a contribution or reward")

            contribute(nil, true)
            openNamedNode(cache)
            testAtlas.resetAttemptStageSession()
            event("PLAYER_LOGOUT")
            closeNode()
            check(1, "logout does not resurrect a cleared opening")
            dew = dew + 1
        end
        testAtlas.recordBrokerAttempt = nil

        local function showReins() return "|Hitem:210059|h[Winter Night Dreamsaber]|h" end
        for i, pickup in ipairs({ "manual", "delayed manual", "autoloot" }) do
            contribute(nil, true)
            source = "GameObject-0-1-2-3-405303-00004" .. i
            event("LOOT_READY", true)
            sceneTime = sceneTime + .3
            flushLootChat()
            if pickup ~= "manual" then sceneTime = sceneTime + 7.7 end
            env.GetLootSlotLink = showReins
            event("LOOT_SLOT_CHANGED", 1)
            local reserved = character.dreamseedRewards and character.dreamseedRewards[210059]
            dew = dew + 1
            equal(reserved and reserved.key, "node:" .. source, "the late link reserves the exact chest before LOOT_OPENED")
            equal(reserved.attempts, dew, "the late link retains the original roll")
            equal(testAtlas.acquisitionAttempts("mount:1815"), nil, "the delayed link is not a personal receipt")
            if pickup ~= "autoloot" then
                event("LOOT_OPENED", false, false)
                equal(character.dreamseedRewards[210059], reserved, "a repeated slot does not renew the reservation")
                sceneTime = sceneTime + 10
            end
            receiveNodeItem(210059, 120 + i)
            closeNode()
            env.GetLootSlotLink = nil
            equal(testAtlas.rawStageAttempts("mount:1815"), dew, pickup .. " counts the cache once")
            local award = testAtlas.acquisitionAttempts("mount:1815")
            equal(award and award.attempts, dew, pickup .. " retains the original roll")
            account.acquisitionAttempts["mount:1815"] = nil
        end
        for i, delay in ipairs({ 0, 900 }) do
            contribute(nil, true)
            local guid = "GameObject-0-1-2-3-405303-00005" .. i
            source = guid
            event("LOOT_READY", true)
            flushLootChat()
            if delay == 0 then closeNode() end
            sceneTime = sceneTime + delay
            source, env.GetLootSlotLink = guid, showReins
            event("LOOT_OPENED", false, false)
            closeNode()
            env.GetLootSlotLink = nil
            dew = dew + 1
            equal(testAtlas.rawStageAttempts("mount:1815"), dew, "a closed or expired cache does not roll again")
            equal(character.dreamseedRewards and character.dreamseedRewards[210059], nil,
                "a link after close or expiry cannot reserve an earlier roll")
        end

        -- Exercise the real contribution handler and the actual object mapping.
        env.C_PlayerChoice = { GetCurrentPlayerChoiceInfo = function() return { options = { { widgetSetID = 869 } } } end }
        local itemCount = env.C_Item.GetItemCount
        local remaining = 1
        env.C_Item.GetItemCount = function(id, ...)
            if id == 208047 then return remaining end
            return itemCount(id, ...)
        end
        setfenv(assert(loadfile("Core/Dreamseed.lua")), env)("PawAtlas", testAtlas)
        handlers[2](nil, "PLAYER_CHOICE_UPDATE")
        handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 12, -5)
        remaining = 0
        handlers[2](nil, "BAG_UPDATE_DELAYED")
        collectNode("406139-000024")
        assert(testAtlas.dreamseedLoot(character, 405303), "a different plot leaves the real contribution intact")
        collectNode("405303-000025")
        equal(testAtlas.rawStageAttempts("mount:1808"), seeds + 2, "the actual seed spend reaches the corresponding cache")
        equal(testAtlas.rawStageAttempts("mount:1815"), dew + 1, "the actual dew spend reaches the same cache")
        assert(not testAtlas.dreamseedLoot(character, 405303), "the actual personal evidence is spent once")
        local function reloadNodes()
            sceneTime = sceneTime + 12
            handlers, registered = {}, {}
            setfenv(assert(loadfile("Core/AttemptStages.lua")), env)("PawAtlas", testAtlas)
            setfenv(assert(loadfile("Core/Dreamseed.lua")), env)("PawAtlas", testAtlas)
            testAtlas.initializeAttemptStages()
            event("PLAYER_ENTERING_WORLD", false, true)
        end
        do
            -- The first opening exposes the name but no GUID and the reins
            -- stay in the chest. A later exact opening uses the first roll.
            env.C_Map.GetPlayerMapPosition = function() return { x = .5924, y = .5876 } end
            handlers[2](nil, "PLAYER_CHOICE_UPDATE")
            handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 7, -5)
            sceneTime = sceneTime + 181
            local winner = testAtlas.rawStageAttempts("mount:1815") + 1
            local home = "GameObject-0-1-2-3-405303-0000abc"
            env.GetLootSlotLink = showReins
            openNamedNode(cache)
            event("LOOT_OPENED", false, false)
            handlers[2](nil, "PLAYER_LEAVING_WORLD")
            event("PLAYER_LOGOUT")
            flushLootChat()
            local saved = assert(character.dreamseedNamedRolls[208443])
            equal(saved.items[210059].attempts, winner, "name-only logout saves the roll for its plot")
            equal(saved.expires, sceneTime + 900, "its original deadline is retained")
            assert(not saved.key and not testAtlas.dreamseedLoot(character, 405303), "the contribution is spent before a GUID is known")

            reloadNodes()
            collectNode("406139-0000abc")
            equal(testAtlas.rawStageAttempts("mount:1815"), winner + 1, "an independently linked drop at a different plot counts")
            assert(not saved.key, "another plot cannot adopt the saved roll")
            env.GetLootSlotLink = nil
            source = home
            event("LOOT_READY", false)
            flushLootChat()
            equal(saved.key, "node:" .. home, "the matching plot can bind before the item link arrives")
            reloadNodes()
            source = home
            event("LOOT_READY", false)
            event("LOOT_OPENED", false, false)
            receiveNodeItem(210059, 125)
            equal(testAtlas.acquisitionAttempts("mount:1815"), nil, "even an early receipt waits for the exact link")
            env.GetLootSlotLink = showReins
            event("LOOT_SLOT_CHANGED", 1)
            closeNode()
            equal(testAtlas.acquisitionAttempts("mount:1815").attempts, winner, "reopen after a second reload uses the original roll")
            assert(not saved.items[210059], "receipt spends the name-only reservation")
            equal(testAtlas.rawStageAttempts("mount:1815"), winner + 1, "the same GUID cannot increment the roll")
            account.acquisitionAttempts["mount:1815"], env.GetLootSlotLink = nil, nil

            handlers[2](nil, "PLAYER_CHOICE_UPDATE")
            handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 7, -5)
            sceneTime = sceneTime + 181
            collectNode("405303-0000abc")
            equal(testAtlas.rawStageAttempts("mount:1815"), winner + 2, "a new contribution at the same plot and GUID rolls again")
            dew = dew + 3

            sceneTime = sceneTime + 1
            handlers[2](nil, "PLAYER_CHOICE_UPDATE")
            handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 7, -5)
            sceneTime = sceneTime + 181
            openNamedNode(cache)
            closeNode()
            local later = assert(character.dreamseedNamedRolls[208443])
            env.GetLootSlotLink = showReins
            collectNode("405303-0000abc")
            assert(not later.key, "a link only seen after reopening cannot assign an older GUID")
            env.GetLootSlotLink = nil
            local intact = later.items
            for _, invalid in ipairs({ {}, { [210059] = { attempts = 0, expires = later.expires } },
                { [210059] = { attempts = 1, expires = sceneTime } } }) do
                later.items = invalid
                collectNode("405303-0000fee")
                assert(not later.key and not character.stageLootGUIDs["node:GameObject-0-1-2-3-405303-0000fee"],
                    "an unusable saved roll cannot lock a fresh cache")
            end
            later.items = intact
            sceneTime = sceneTime + 901
            collectNode("405303-0000def")
            assert(not character.dreamseedNamedRolls, "the expired name-only reservation is pruned")
            dew = dew + 1
            equal(testAtlas.rawStageAttempts("mount:1815"), dew + 1, "expiry without new roll evidence does not increment")

            handlers[2](nil, "PLAYER_CHOICE_UPDATE")
            handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 7, -5)
            sceneTime = sceneTime + 181
            env.GetLootSlotLink = showReins
            openNamedNode(cache)
            event("LOOT_OPENED", false, false)
            event("PLAYER_LOGOUT")
            flushLootChat()
            local fresh = assert(character.dreamseedNamedRolls[208443])
            local freshRoll = fresh.items[210059]
            local deadline = fresh.expires
            dew = dew + 1
            assert(freshRoll.shownAtOpen and not fresh.key, "visible reins identify the new name-only roll")
            equal(freshRoll.attempts, dew + 1, "only one attempt for the new crop")
            reloadNodes()
            collectNode("406139-0000abc")
            assert(not fresh.key, "identical reins from a different plot cannot claim the new roll")
            equal(testAtlas.rawStageAttempts("mount:1815"), freshRoll.attempts, "the other plot's earlier GUID stays locked")

            -- An existing exact reservation remains authoritative until the
            -- old reward is actually received or expires.
            local exact = { key = "node:" .. home, attempts = winner + 2, expires = sceneTime + 120 }
            character.dreamseedRewards = character.dreamseedRewards or {}
            character.dreamseedRewards[210059] = exact
            reloadNodes()
            source = home
            event("LOOT_OPENED", false, false)
            assert(not fresh.key and character.dreamseedRewards[210059] == exact, "old exact loot evidence blocks reassignment")
            receiveNodeItem(210059, 126)
            closeNode()
            equal(testAtlas.acquisitionAttempts("mount:1815").attempts, exact.attempts, "the old reward still gets its own roll")
            account.acquisitionAttempts["mount:1815"], env.GetLootSlotLink = nil, nil

            local oldLock = character.stageLootGUIDs["node:" .. home]
            for i, order in ipairs({ "before", "after", "close", "other", "mixed", "separate slots", "cleared", "stale slot" }) do
                -- Replay the same save with both orders of chat and source link.
                fresh.key, fresh.items[210059] = nil, freshRoll
                character.stageLootGUIDs["node:" .. home] = oldLock
                reloadNodes()
                source, lootSlotsWithoutSource = nil, 0
                event("LOOT_READY", false)
                source = home
                event("LOOT_READY", false)
                local readSource, readSlots = env.GetLootSourceInfo, env.GetNumLootItems
                if order == "mixed" then
                    env.GetLootSourceInfo = function() return home, 1, "GameObject-0-1-2-3-406139-0000abc", 1 end
                elseif order == "separate slots" then
                    env.GetNumLootItems = function() return 2 end
                    env.GetLootSourceInfo = function(slot)
                        return slot == 1 and home or "GameObject-0-1-2-3-406139-0000abc", 1
                    end
                elseif order == "stale slot" then
                    env.GetNumLootItems = function() return 2 end
                    event("LOOT_OPENED", false, false)
                    env.GetLootSourceInfo = function(slot) if slot == 1 then return home, 1 end end
                end
                event("LOOT_OPENED", false, false)
                if order == "separate slots" then event("LOOT_SLOT_CHANGED", 1) end
                env.GetLootSourceInfo, env.GetNumLootItems = readSource, readSlots
                assert(not fresh.key, "an empty READY and a bare old GUID are insufficient")
                if order ~= "after" then
                    receiveNodeItem(210059, 126 + i)
                    equal(testAtlas.acquisitionAttempts("mount:1815"), nil, "the early receipt without an exact link cannot award")
                end
                if order == "close" then
                    closeNode()
                    source = home
                    event("LOOT_OPENED", false, false)
                elseif order == "other" then
                    source = "GameObject-0-1-2-3-406139-0000abc"
                    event("LOOT_READY", false)
                    source = home
                end
                env.GetLootSlotLink = showReins
                if order == "stale slot" then
                    source = nil
                    event("LOOT_SLOT_CLEARED", 2)
                    assert(not fresh.key, "a second window cannot inherit the first window's slot without a close event")
                    source = home
                end
                if order == "cleared" then
                    source = nil
                    event("LOOT_SLOT_CLEARED", 1)
                else
                    event("LOOT_SLOT_CHANGED", 1)
                end
                equal(fresh.key, "node:" .. home, "the late exact link pairs identical reins with the reused GUID")
                equal(fresh.expires, deadline, "pairing does not renew the time limit")
                equal(testAtlas.rawStageAttempts("mount:1815"), freshRoll.attempts, "reuse never increments twice")
                if order == "after" then receiveNodeItem(210059, 126 + i) end
                closeNode()
                local award = testAtlas.acquisitionAttempts("mount:1815")
                equal(award and award.attempts, (order == "before" or order == "after" or order == "cleared") and freshRoll.attempts or nil,
                    "the original roll requires a matching link and receipt in the same window, " .. order)
                account.acquisitionAttempts["mount:1815"], env.GetLootSlotLink = nil, nil
            end
        end
        -- A reload can save the character while the full-bag window is still open.
        env.C_Map.GetPlayerMapPosition = function() return { x = .5924, y = .5876 } end
        handlers[2](nil, "PLAYER_CHOICE_UPDATE")
        handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 7, -5)
        sceneTime = sceneTime + 181
        local interrupted = "GameObject-0-1-2-3-405303-000032"
        source, env.GetLootSlotLink = interrupted, showReins
        event("LOOT_READY", false)
        event("LOOT_OPENED", false, false)
        flushLootChat()
        handlers[2](nil, "PLAYER_LEAVING_WORLD")
        if registered[handlers[1]].PLAYER_LOGOUT then event("PLAYER_LOGOUT") end
        env.GetLootSlotLink = nil
        reloadNodes()
        openNamedNode(cache)
        sceneTime = sceneTime + .3
        flushLootChat()
        source, env.GetLootSlotLink = interrupted, showReins
        event("LOOT_OPENED", false, false)
        dew = dew + 1
        equal(testAtlas.rawStageAttempts("mount:1815"), dew + 1, "the name after reload cannot reuse a spent contribution")
        equal(testAtlas.acquisitionAttempts("mount:1815"), nil, "reload with full bags cannot award the reins")
        receiveNodeItem(210059, 124)
        closeNode()
        equal(testAtlas.acquisitionAttempts("mount:1815").attempts, dew + 1, "reload before close preserves the winning roll")
        account.acquisitionAttempts["mount:1815"], env.GetLootSlotLink = nil, nil

        -- No room in the bags. Close without taking the reins, make another
        -- roll and reload the handler before returning to the same GUID.
        handlers[2](nil, "PLAYER_CHOICE_UPDATE")
        handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 7, -5)
        openNamedNode(cache)
        flushLootChat()
        local winning = dew + 2
        equal(testAtlas.rawStageAttempts("mount:1815"), winning, "name-only autoloot resolves before the GUID")
        local fullBags = "GameObject-0-1-2-3-405303-000033"
        env.GetLootSlotLink = showReins
        source = fullBags
        event("LOOT_OPENED", true, false)
        closeNode()
        env.GetLootSlotLink, env.C_Map.GetPlayerMapPosition = nil, nil
        equal(testAtlas.rawStageAttempts("mount:1815"), winning, "the later GUID and visible reins reuse the named roll")
        equal(testAtlas.acquisitionAttempts("mount:1815"), nil, "closing without taking the reins is not a win")
        handlers[2](nil, "PLAYER_CHOICE_UPDATE")
        handlers[2](nil, "CURRENCY_DISPLAY_UPDATE", 2650, 2, -5)
        collectNode("405303-000034")
        env.C_Item.GetItemCount, env.C_PlayerChoice = itemCount, nil
        flushReceipts()
        local saved = assert(character.dreamseedRewards[210059])
        for i, order in ipairs({ "missing", "after", "before", "between" }) do
            -- Replay the same pre-pickup save with different chat orders.
            account.acquisitionAttempts["mount:1815"] = nil
            character.dreamseedRewards[210059] = saved
            reloadNodes()
            printed = #messages
            if order == "before" then receiveNodeItem(210059, 110 + i) end
            source = fullBags
            event("LOOT_READY", true)
            if order == "between" or order == "missing" then receiveNodeItem(210059, 110 + i) end
            if order == "between" then
                sceneTime = sceneTime + .3
                flushLootChat()
            end
            equal(testAtlas.acquisitionAttempts("mount:1815"), nil, "reopening still needs the actual reward slot")
            if order ~= "missing" then env.GetLootSlotLink = showReins end
            event("LOOT_OPENED", true, false)
            if order == "after" then receiveNodeItem(210059, 110 + i) end
            closeNode()
            env.GetLootSlotLink = nil
            equal(testAtlas.rawStageAttempts("mount:1815"), winning + 1, "reopening after a reload adds no attempt")
            equal(#messages, printed, "reopening after a reload does not announce a second attempt")
            if order == "missing" then
                equal(testAtlas.acquisitionAttempts("mount:1815"), nil, "a receipt without the matching item slot cannot win a replay")
                equal(character.dreamseedRewards[210059], saved, "the unresolved item remains available for another look")
            else
                equal(testAtlas.acquisitionAttempts("mount:1815").attempts, winning, "reopened reins retain their roll, chat " .. order)
                assert(not character.dreamseedRewards[210059], "collection releases the temporary roll")
            end
        end
        env.C_Timer.After = after
        currentMap = 2413
    end

    local before = #messages
    tooltip = "Unrelated tooltip"
    event("CURSOR_CHANGED")
    source = "GameObject-0-1-2-3-354175-000000001"
    event("LOOT_READY")
    event("LOOT_READY")
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 1, "loot source identifies a cache without opening cast or tooltip")
    flushLootChat()
    equal(#messages, before, "cache chat waits while the loot window is open")
    event("LOOT_CLOSED")
    flushLootChat()
    equal(#messages, before + 1, "cache attempt announces once after collection")
    source = "GameObject-0-1-2-3-354175-000000002"
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 1, "the cache respects its daily limit before the catalog opens")
    event("LOOT_CLOSED")

    sceneTime = sceneTime + 3601
    source = nil -- This event sequence exposes only the localized tooltip and cast.
    lootSlotsWithoutSource = 1
    tooltip = catalog.attemptNodeNames["Cache of the Ascended"]
    event("CURSOR_CHANGED")
    event("UNIT_SPELLCAST_START", "player", "Cast-cache", 3365)
    tooltip = "Unrelated tooltip"
    event("CURSOR_CHANGED")
    tooltip = nil
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-cache", 3365)
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("mount:1426"), 2, "localized opening with no visible loot GUID records on LOOT_READY")
    source = "GameObject-0-1-2-3-354175-000000002"
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 2, "opening retains localized chest name across unrelated tooltips")
    event("LOOT_CLOSED")
    flushLootChat()
    equal(#messages, before + 2, "late exact GUID does not duplicate a tooltip-based notification")
    event("PLAYER_ENTERING_WORLD")
    env.MountAtlasDB.lastAttempts = {}
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 2, "late GUID prevents reopening after world entry")
    event("LOOT_CLOSED")

    source = nil
    tooltip = catalog.attemptNodeNames["Cache of the Ascended"]
    event("CURSOR_CHANGED")
    tooltip = "Other named chest"
    event("CURSOR_CHANGED")
    event("UNIT_SPELLCAST_START", "player", "Cast-untracked-chest", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-untracked-chest", 3365)
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("mount:1426"), 2, "a new cast over a different chest cannot reuse an earlier hover")
    event("LOOT_CLOSED")

    -- Neither an interrupted opening nor a later unrelated spell completion
    -- can retain an old cache identity.
    tooltip = catalog.attemptNodeNames["Cache of the Ascended"]
    event("UNIT_SPELLCAST_START", "player", "Cast-interrupted", 3365)
    event("UNIT_SPELLCAST_INTERRUPTED", "player", "Cast-interrupted", 3365)
    source = nil
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("mount:1426"), 2, "interrupted opening cannot count without loot identity")
    tooltip = nil
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-other", 3365)
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("mount:1426"), 2, "different cast cannot reuse old node")
    event("LOOT_CLOSED")

    tooltip = catalog.attemptNodeNames["Cache of the Ascended"]
    event("UNIT_SPELLCAST_START", "player", "Cast-other-object", 3365)
    source = "GameObject-0-1-2-3-465242-000000001"
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 2, "exact GUID overrides a misleading tooltip")
    equal(testAtlas.rawStageAttempts("mount:2159"), 1, "alternate Awakened Cache object shares the same attempt counter")
    event("LOOT_CLOSED")
    flushLootChat()

    account.settings.chatMessages = false
    source = "GameObject-0-1-2-3-354175-000000003"
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "turning chat off keeps recording attempts")
    equal(#messages, before + 3, "attempt chat opt-out applies to native chest loot")
    event("LOOT_CLOSED")

    source = "GameObject-0-1-2-3-356818-000000001"
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("mount:1395"), 0, "native chest identity does not bypass covenant eligibility")
    event("LOOT_CLOSED")
    covenant = 1
    local zoneKey = catalog.attemptStages[2749].item.key
    local previousZoneAttempts = testAtlas.rawStageAttempts(zoneKey)
    source = { source, 1, "Creature-0-1-2-3-12345-000000004", 1 }
    event("LOOT_READY")
    equal(testAtlas.rawStageAttempts("mount:1395"), 1, "eligible covenant can count the chest by GUID")
    equal(testAtlas.rawStageAttempts(zoneKey), previousZoneAttempts + 1, "separate corpse retains its zone attempt")

    local nearChest = catalog.attemptNodeNames["Cache of the Ascended"]
    local cursorType, cursorName = 4, nearChest
    local restrictedTitle = setmetatable({}, { __index = function() error("restricted tooltip title read") end })
    env.canaccesstable = function(value) return value ~= restrictedTitle end
    local hideCursorTitle
    env.Enum = { TooltipDataType = { Object = 4 } }
    env.C_TooltipInfo = { GetWorldCursor = function()
        return cursorName and { type = cursorType, lines = { hideCursorTitle and restrictedTitle or { leftText = cursorName } } }
    end }
    event("LOOT_CLOSED")
    source, tooltip = nil, nil
    env.MountAtlasDB.lastAttempts = {}

    event("UNIT_SPELLCAST_SENT", "player", "Other chest", "Cast-different-target", 3365)
    event("UNIT_SPELLCAST_START", "player", "Cast-different-target", 3365, 1)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-different-target", 3365)
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "a named cast target overrides the chest under the cursor")
    event("LOOT_CLOSED")

    event("UNIT_SPELLCAST_SENT", "player", nearChest, "Cast-item", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-item", 3365)
    event("LOOT_READY")
    event("LOOT_OPENED", true, true)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "bag loot cannot complete a cache attempt")
    event("LOOT_CLOSED")

    event("UNIT_SPELLCAST_SENT", "player", nearChest, "Cast-failed", 3365)
    event("LOOT_OPENED", false, false)
    event("UNIT_SPELLCAST_FAILED_QUIET", "player", "Cast-failed", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-other", 3365)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "another cast cannot complete a failed cache opening")
    event("LOOT_CLOSED")

    event("UNIT_SPELLCAST_SENT", "party1", nearChest, "Cast-party", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "party1", "Cast-party", 3365)
    tooltip = nearChest
    event("CURSOR_CHANGED")
    cursorType = 2
    event("UNIT_SPELLCAST_SENT", "player", "", "Cast-cursor-unit", 3365)
    cursorType = 4
    event("UNIT_SPELLCAST_START", "player", "Cast-cursor-unit", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-cursor-unit", 3365)
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "party casts, cached titles and current unit tooltips cannot identify a cache")
    event("LOOT_CLOSED")

    hideCursorTitle = true
    event("UNIT_SPELLCAST_SENT", "player", "", "Cast-restricted-title", 3365)
    event("UNIT_SPELLCAST_START", "player", "Cast-restricted-title", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-restricted-title", 3365)
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "a restricted object title cannot identify a cache")
    hideCursorTitle = false
    event("LOOT_CLOSED")

    event("UNIT_SPELLCAST_SENT", "player", nearChest, "Cast-corpse", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-corpse", 3365)
    source = "Creature-0-1-2-3-12345-000000006"
    event("LOOT_READY")
    source = nil
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "a corpse source observed before the window opens blocks the name fallback")
    event("LOOT_CLOSED")

    lootSlotsWithoutSource = 0
    event("UNIT_SPELLCAST_SENT", "player", nearChest, "Cast-empty", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-empty", 3365)
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "an empty window without an object identifier does not confirm personal loot")
    event("LOOT_CLOSED")

    lootSlotsWithoutSource = 1
    cursorName, tooltip = nil, nil
    event("UNIT_SPELLCAST_SENT", "player", nearChest, "Cast-exact-name", 3365)
    event("LOOT_READY")
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-exact-name", 3365)
    equal(testAtlas.rawStageAttempts("mount:1426"), 3, "a successful cast after loot readiness still needs the world loot window")
    lootSlotsWithoutSource = 0
    event("LOOT_OPENED", false, false)
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 4, "the exact localized cast target records one attempt without a tooltip or GUID")
    event("LOOT_CLOSED")

    env.MountAtlasDB.lastAttempts = {}
    lootSlotsWithoutSource = 1
    cursorType, cursorName = 4, nearChest
    event("UNIT_SPELLCAST_SENT", "player", "", "Cast-cursor-object", 3365)
    cursorName = nil
    event("UNIT_SPELLCAST_START", "player", "Cast-cursor-object", 3365, 2)
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 4, "world loot waits for success of the same pending cast")
    lootSlotsWithoutSource = 0
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-cursor-object", 3365)
    equal(testAtlas.rawStageAttempts("mount:1426"), 5, "a fresh world-object title is retained from spell dispatch to subsequent success")
    event("LOOT_CLOSED")

    env.MountAtlasDB.lastAttempts = {}
    event("UNIT_SPELLCAST_SENT", "player", nearChest, "Cast-late-object", 3365)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-late-object", 3365)
    event("LOOT_READY")
    source = "GameObject-0-1-2-3-465242-000000007"
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 5, "a different object revealed on loot open overrides the cast target")
    event("LOOT_CLOSED")

    source, cursorName, tooltip = nil, nil, nil
    lootSlotsWithoutSource = 1
    event("UNIT_SPELLCAST_SENT", "player", "", "Cast-name-on-start", 3365)
    tooltip = nearChest
    event("UNIT_SPELLCAST_START", "player", "Cast-name-on-start", 3365)
    tooltip = nil
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-name-on-start", 3365)
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts("mount:1426"), 6, "an empty dispatch can still capture the current tooltip on cast start")
    event("LOOT_CLOSED")

    for index, readyBeforeSuccess in ipairs({ false, true }) do
        env.MountAtlasDB.lastAttempts = {}
        local guid = "Cast-start-autoloot-" .. index
        lootSlotsWithoutSource = 1
        cursorName = nearChest
        event("UNIT_SPELLCAST_SENT", "player", nearChest, guid, 3365)
        event("UNIT_SPELLCAST_START", "player", guid, 3365)
        cursorName = nil
        if readyBeforeSuccess then
            event("LOOT_READY")
            equal(testAtlas.rawStageAttempts("mount:1426"), 5 + index, "early autoloot still waits for the successful cast")
            lootSlotsWithoutSource = 0
        end
        event("UNIT_SPELLCAST_SUCCEEDED", "player", guid, 3365)
        if not readyBeforeSuccess then event("LOOT_READY") end
        equal(testAtlas.rawStageAttempts("mount:1426"), 6 + index, "live START confirmation counts autoloot before LOOT_OPENED")
        event("LOOT_OPENED", true, false)
        equal(testAtlas.rawStageAttempts("mount:1426"), 6 + index, "a later LOOT_OPENED cannot recount confirmed autoloot")
        event("LOOT_CLOSED")
    end

    -- The world-cursor title can disappear as soon as the player clicks the chest.
    -- Start and loot events still arrive while the catalog is closed.
    account.settings.chatMessages = true
    env.GameTooltip = { IsShown = function() return tooltip ~= nil end }
    sceneTime = sceneTime + 3601
    local cacheKey = "mount:1426"
    local previousAttempts, previousMessages = testAtlas.rawStageAttempts(cacheKey), #messages
    local function hoverCache()
        cursorType, cursorName = env.Enum.TooltipDataType.Object, nearChest
        event("CURSOR_CHANGED")
    end
    local function startWithHiddenCursor(guid, castBarID)
        cursorName = nil
        event("UNIT_SPELLCAST_START", "player", guid, 3365, castBarID)
    end

    hoverCache()
    startWithHiddenCursor("Cast-cache-autoloot")
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-cache-autoloot", 3365)
    lootSlotsWithoutSource = 2
    event("LOOT_READY", true)
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts, "cursor fallback needs world-loot confirmation")
    lootSlotsWithoutSource = 0
    event("LOOT_OPENED", true, false)
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "cached object title identifies the chest when autoloot clears the slots")
    event("LOOT_READY", true)
    event("LOOT_OPENED", true, false)
    event("LOOT_CLOSED")
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "repeated events count the chest only once")
    flushLootChat()
    equal(#messages, previousMessages + 1, "the cached title path announces the attempt once")

    hoverCache()
    startWithHiddenCursor("Cast-cache-daily-lock")
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-cache-daily-lock", 3365)
    lootSlotsWithoutSource = 2
    event("LOOT_OPENED", false, false)
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "the cached title path respects the daily lock")
    event("LOOT_CLOSED")

    sceneTime = sceneTime + 3601
    hoverCache()
    startWithHiddenCursor("Cast-item-after-cache-hover")
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-item-after-cache-hover", 3365)
    event("LOOT_READY", true)
    event("LOOT_OPENED", true, true)
    event("LOOT_CLOSED")
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "item-container loot cannot use a recent chest title")

    for _, cursor in ipairs({ { 2, nearChest }, { env.Enum.TooltipDataType.Object, "Other chest" } }) do
        hoverCache()
        cursorType, cursorName = unpack(cursor)
        event("CURSOR_CHANGED")
        startWithHiddenCursor("Cast-after-cursor-change")
        event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-after-cursor-change", 3365)
        event("LOOT_OPENED", false, false)
        event("LOOT_CLOSED")
        equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "a newer cursor target replaces the cached chest title")
    end

    hoverCache()
    sceneTime = sceneTime + 30
    startWithHiddenCursor("Cast-after-old-cache-hover")
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-after-old-cache-hover", 3365)
    event("LOOT_OPENED", false, false)
    event("LOOT_CLOSED")
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "an old cursor title cannot identify the chest")

    hoverCache()
    startWithHiddenCursor("Cast-cache-with-other-source")
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-cache-with-other-source", 3365)
    event("LOOT_READY")
    source = "GameObject-0-1-2-3-465242-000000009"
    event("LOOT_OPENED", false, false)
    event("LOOT_CLOSED")
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "a different object GUID overrides the cached chest title")

    local restrictedGUID = {}
    env.issecretvalue = function(value) return value == restrictedGUID end
    source = nil
    hoverCache()
    startWithHiddenCursor(restrictedGUID, 7)
    event("LOOT_OPENED", false, false)
    event("UNIT_SPELLCAST_INTERRUPTED", "player", restrictedGUID, 3365, "Creature-0-1-2-3-12345-000000007", 8)
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 1, "world loot waits for a successful opening")
    event("UNIT_SPELLCAST_SUCCEEDED", "player", restrictedGUID, 3365, 7)
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 2, "cast bar ID confirms the same opening when the GUID is restricted")
    event("LOOT_CLOSED")

    sceneTime = sceneTime + 3601
    hoverCache()
    startWithHiddenCursor(restrictedGUID, 9)
    event("UNIT_SPELLCAST_INTERRUPTED", "player", restrictedGUID, 3365, "Creature-0-1-2-3-12345-000000007", 9)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", restrictedGUID, 3365, 9)
    event("LOOT_OPENED", false, false)
    event("LOOT_CLOSED")
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 2, "interruption clears an opening identified by cast bar ID")

    local restrictedTarget = {}
    env.issecretvalue = function(value) return value == restrictedTarget end
    local function openWithRestrictedTarget(guid)
        event("UNIT_SPELLCAST_SENT", "player", restrictedTarget, guid, 3365)
        startWithHiddenCursor(guid)
        event("UNIT_SPELLCAST_SUCCEEDED", "player", guid, 3365)
        event("LOOT_READY", true)
        equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 2, "a restricted cast target still needs world loot")
        event("LOOT_OPENED", true, false)
        event("LOOT_CLOSED")
    end
    tooltip = nearChest
    openWithRestrictedTarget("Cast-cache-untyped-cursor")
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 2, "an untyped tooltip cannot replace a restricted cast target")
    tooltip = nil
    hoverCache()
    openWithRestrictedTarget("Cast-cache-restricted-target")
    equal(testAtlas.rawStageAttempts(cacheKey), previousAttempts + 3, "a typed cursor sample identifies a chest when the cast target is restricted")

    local key = "item:187282"
    local target, lootable, sequence = nil, false, 0
    env.UnitGUID = function(unit)
        if unit == "target" then return target end
        if unit == "player" then return "player" end
    end
    env.UnitIsDead, env.UnitCanAttack = function() return true end, function() return true end
    env.UnitIsPlayer, env.UnitClassification = function() return false end, function() return "rare" end
    env.CanLootUnit = function(guid) return guid == target and lootable, guid == target and lootable end
    local receiptTimers = {}
    env.C_Timer.After = function(delay, callback)
        if delay == .1 then receiptTimers[#receiptTimers + 1] = callback
        elseif delay == .2 then chatTimers[#chatTimers + 1] = callback end
    end
    account.settings.chatMessages = false
    account.settings.mountCollectionMessageFormat = "{название} #{попытки}"
    local function openCorpse(held, knownSource, readyOnly, noTarget)
        sequence = sequence + 1
        account.acquisitionAttempts = nil
        character.stageAttempts[key] = 5
        covenant, starterCount, lootable = 1, held, true
        cursorName, tooltip, lootSlotsWithoutSource = nil, nil, 1
        target = ("Creature-0-1-2-3-180032-%09d"):format(sequence)
        if noTarget then target = nil end
        source = knownSource and target or nil
        event("LOOT_READY", true)
        if not readyOnly then event("LOOT_OPENED", true, false) end
    end
    local function receiveStarter()
        event("CHAT_MSG_LOOT", "You receive loot: |Hitem:187282|h[Intact Aquilon Core]|h.",
            nil, nil, nil, nil, nil, nil, nil, nil, nil, sequence)
        table.remove(receiptTimers, 1)()
    end
    local function closeCorpse(depleted)
        lootable = not depleted
        event("LOOT_CLOSED")
        flushLootChat()
    end
    openCorpse(0, false, true)
    starterCount = 1
    receiveStarter()
    source = "Creature-0-1-2-3-180032-000000994"
    event("LOOT_SLOT_CHANGED", 1)
    equal(testAtlas.rawStageAttempts(key), 6, "a late source supersedes the selected corpse without losing the bag snapshot")
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "an early personal receipt belongs to the confirmed source")
    closeCorpse(true)

    local beforeReads = starterReads
    openCorpse(0, false, true, true)
    event("LOOT_READY", true)
    equal(starterReads, beforeReads + 1, "an unresolved autoloot window samples each unique item only once")
    starterCount = 1
    receiveStarter()
    source = "Creature-0-1-2-3-180032-000000996"
    event("LOOT_SLOT_CLEARED", 1)
    equal(testAtlas.rawStageAttempts(key), 6, "autoloot without a target uses the pre-receipt bag count")
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "the late slot confirms the successful attempt without a target")
    closeCorpse(true)

    for i, noTarget in ipairs({ true, false }) do
        openCorpse(0, false, true, noTarget)
        starterCount = 1
        receiveStarter()
        source = "Creature-0-1-2-3-12345-00000097" .. i
        event("LOOT_SLOT_CHANGED", 1)
        source = "Creature-0-1-2-3-180032-00000098" .. i
        event("LOOT_SLOT_CHANGED", 1)
        closeCorpse(true)
        equal(testAtlas.rawStageAttempts(key), 5, "an unrelated source discards the unresolved inventory snapshot")
        equal(testAtlas.acquisitionAttempts(key), nil, "a different source cannot borrow the early personal receipt")
    end

    openCorpse(0)
    source = target
    event("LOOT_SLOT_CHANGED", 1)
    closeCorpse(false)
    sceneTime = sceneTime + 5
    testAtlas.resetAttemptStageSession()
    testAtlas.recordStageCreatureKill("Creature-0-1-2-3-180032-000000995", 180032)
    equal(testAtlas.rawStageAttempts(key), 7, "the next death has its own number while the first corpse still holds loot")
    event("LOOT_READY", false)
    event("LOOT_OPENED", false, false)
    starterCount = 1
    receiveStarter()
    closeCorpse(true)
    equal(testAtlas.rawStageAttempts(key), 7, "reopening the first corpse after full bags cannot count twice")
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "reopening after a session reset restores the exact original attempt")

    account.statisticsGeneration, account.acquisitionAttempts = 1, nil
    character.stageAttempts[key], starterCount, sequence = nil, 0, sequence + 1
    testAtlas.resetAttemptStageSession()
    event("LOOT_READY", true)
    starterCount = 1
    receiveStarter()
    closeCorpse(true)
    equal(testAtlas.rawStageAttempts(key), 0, "a statistics reset retains the corpse lock")
    equal(testAtlas.acquisitionAttempts(key), nil, "a previous statistics generation cannot supply a successful roll")

    openCorpse(0)
    starterCount = 1
    receiveStarter()
    equal(testAtlas.acquisitionAttempts(key), nil, "an early receipt waits for confirmation of the fallback corpse")
    closeCorpse(true)
    equal(testAtlas.rawStageAttempts(key), 6, "a unique starter received before close still credits the eligible attempt")
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "a successful receipt freezes the confirmed attempt")
    assert(messages[#messages]:find("#6", 1, true), "early receipt announces its confirmed count")
    event("LOOT_CLOSED")
    equal(testAtlas.rawStageAttempts(key), 6, "duplicate close cannot credit the same corpse twice")

    openCorpse(0)
    closeCorpse(true)
    starterCount = 1
    receiveStarter()
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "a receipt after close uses this corpse's recorded attempt")

    openCorpse(0, true)
    equal(testAtlas.rawStageAttempts(key), 6, "the exact GUID path still records before the loot window closes")
    starterCount = 1
    receiveStarter()
    closeCorpse(true)
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "the exact GUID and the receipt still settle once")

    openCorpse(1)
    starterCount = 0
    receiveStarter()
    closeCorpse(true)
    equal(testAtlas.rawStageAttempts(key), 5, "already holding a unique starter prevents the attempt even if bags change")
    equal(testAtlas.acquisitionAttempts(key), nil, "an ineligible attempt cannot freeze an old count")

    openCorpse(0)
    receiveStarter()
    closeCorpse(false)
    equal(testAtlas.rawStageAttempts(key), 5, "receipt cannot substitute for confirmed loot depletion")
    equal(testAtlas.acquisitionAttempts(key), nil, "a cancelled loot window cannot freeze an old count")
    assert(not messages[#messages]:find("#5", 1, true), "an unresolved receipt omits the old count")

    openCorpse(0)
    covenant = 2
    closeCorpse(true)
    receiveStarter()
    equal(testAtlas.rawStageAttempts(key), 5, "a stock snapshot cannot bypass the starter's covenant")
    equal(testAtlas.acquisitionAttempts(key), nil, "wrong-covenant loot cannot claim a count")

    openCorpse(0, true, true)
    sceneTime = sceneTime + 4
    receiveStarter()
    equal(testAtlas.acquisitionAttempts(key), nil, "a receipt beyond the source window cannot borrow an earlier count")
    openCorpse(0, true, true)
    starterCount = 1
    receiveStarter()
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "the next LOOT_READY-only attempt has its own receipt context")
    closeCorpse(true)

    openCorpse(0)
    receiveStarter()
    testAtlas.resetAttemptStageSession()
    closeCorpse(true)
    equal(testAtlas.rawStageAttempts(key), 5, "session reset clears a pending fallback corpse")
    equal(testAtlas.acquisitionAttempts(key), nil, "a receipt from a reset session cannot freeze history")

    sequence = sequence + 1
    target = ("Creature-0-1-2-3-180032-%09d"):format(sequence)
    testAtlas.recordStageCreatureKill(target, 180032)
    equal(testAtlas.rawStageAttempts(key), 6, "eligible starter NPC death counts before the item is looted")
    testAtlas.recordStageCreatureKill("Creature-0-1-2-3-180032-000001000", 180032)
    equal(testAtlas.rawStageAttempts(key), 7, "another eligible death has its own attempt number")
    equal(testAtlas.acquisitionAttempts(key), nil, "death alone cannot register a personal item receipt")
    testAtlas.resetAttemptStageSession()
    source = target
    event("LOOT_READY", true)
    event("LOOT_OPENED", true, false)
    starterCount = 1
    receiveStarter()
    closeCorpse(true)
    equal(testAtlas.rawStageAttempts(key), 7, "looting the starter does not credit the same NPC death again")
    equal(testAtlas.acquisitionAttempts(key).attempts, 6, "personal loot freezes the number of the exact corpse's attempt")
    print("PawAtlas attempt events passed: collection messages, figurines, cache identity, and unique NPC loot")
end

do
    local mount = { id = 1426, npcs = { 170832, 170833, 170834, 170835, 170836 } }
    local key, councilQuest, cacheQuest = "mount:1426", 60933, 60977
    local current, other = "Player-cache-1", "Player-cache-2"
    local character, now, source, unnamedLootSlots = current, 1000, nil, 0
    local restricted = {}
    local flags = { [current] = { [cacheQuest] = true }, [other] = { [cacheQuest] = false } }
    local account = { characters = { [current] = {}, [other] = {} }, plan = { ["1426"] = true },
        settings = { chatMessages = false } }
    local stageFrames = {}
    local env = setmetatable({
        MountAtlasAccountDB = account,
        MountAtlasDB = { lastAttempts = {}, planMigrated = true },
        IsLoggedIn = function() return true end,
        GetTime = function() return now end,
        GetServerTime = function() return now end,
        UnitGUID = function(unit) if unit == "player" then return character end end,
        IsFishingLoot = function() return false end,
        GetNumLootItems = function() return source and 1 or unnamedLootSlots end,
        GetLootSourceInfo = function() return source, 1 end,
        C_Map = { GetBestMapForUnit = function() return 1533 end },
        C_DateAndTime = { GetSecondsUntilDailyReset = function() return 3600 end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(id) return flags[character][id] end },
        C_Timer = { After = function(_, callback) callback() end },
        issecretvalue = function(value) return value == restricted end,
    }, { __index = _G })
    env._G = env
    env.CreateFrame = function()
        local instance = setmetatable({ events = {} }, { __index = frame })
        stageFrames[#stageFrames + 1] = instance
        return instance
    end
    local probe = { mounts = {}, killStatistics = {},
        addTranslations = function() end, getLocale = function() return "enUS" end,
        L = function(value) return value end, usesKillAPI = function() return false end,
        currentAttemptCharacter = function() return account.characters[character] end,
        mountByID = function(id) if id == mount.id then return mount end end,
        refreshBossLockouts = function() end, isWarbandCharacterHidden = function() return false end }
    withLocale(probe)
    for _, path in ipairs({ "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua", "Core/WarbandPlan.lua", "Core/AttemptStages.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", probe)
    end
    equal(probe.attemptStages[mount.id].reward.lootQuestID, cacheQuest, "the stage uses the cache's own loot quest")
    probe.initializeAttemptStages()
    local function event(name, ...)
        for _, instance in ipairs(stageFrames) do
            if instance.events[name] then instance.onEvent(instance, name, ...) end
        end
    end
    local function login(guid)
        character = guid
        env.MountAtlasDB = { lastAttempts = {}, planMigrated = true }
        event("PLAYER_ENTERING_WORLD", true, false)
    end
    local function nextDay()
        now = now + 3601
        flags[character][cacheQuest] = false
        event("QUEST_LOG_UPDATE")
    end
    local function count(expected, scenario)
        equal(probe.rawStageAttempts(key), expected, scenario)
    end

    local opportunity = probe.planOpportunityProgress(mount, current)
    equal(opportunity.totalAttempts, 1, "the five Council members share one cache opportunity")
    equal(opportunity.completedAttempts, 1, "the planner reads a completed cache without an opening event")
    login(current)
    count(0, "a cache looted before login is not a new attempt")
    equal(probe.planCharacterStatus(mount, current), "attempt", "an already-complete cache closes today's planner opportunity")
    probe.capturePlanSnapshot(true)
    login(other)
    flags[other][councilQuest] = true
    event("QUEST_TURNED_IN", councilQuest)
    event("QUEST_LOG_UPDATE")
    count(0, "completing the Council does not count opening the cache")
    equal(probe.planCharacterStatus(mount, other), "available", "the Council quest does not close the cache opportunity")
    equal(probe.planCharacterStatus(mount, current), "attempt", "the offline character retains its own cache lock")

    event("LOOT_OPENED", false, false)
    flags[other][cacheQuest] = true
    event("LOOT_CLOSED")
    event("QUEST_LOG_UPDATE")
    event("LOOT_CLOSED")
    count(1, "manual loot with unreadable source counts once from the cache quest")
    equal(probe.planCharacterStatus(mount, other), "attempt", "the cache quest closes this character's opportunity")
    equal((account.characters[current].stageAttempts or {})[key], nil, "the new attempt belongs only to the character who looted")

    nextDay()
    equal(probe.planCharacterStatus(mount, other), "available", "the reset opens today's cache opportunity")
    source = "GameObject-0-1-2-3-354175-000000001"
    event("LOOT_READY", true)
    count(2, "the exact GUID still records the opening before the cache quest arrives")
    flags[other][cacheQuest] = true
    event("QUEST_LOG_UPDATE")
    event("LOOT_OPENED", true, false)
    event("LOOT_CLOSED")
    count(2, "a quest update following a known GUID does not double-count the cache")

    nextDay()
    source = nil
    flags[other][cacheQuest] = true
    event("LOOT_READY", true)
    count(3, "early autoloot can confirm a cache with no visible GUID")
    source = "GameObject-0-1-2-3-354175-000000002"
    event("LOOT_OPENED", true, false)
    event("LOOT_CLOSED")
    event("QUEST_LOG_UPDATE")
    count(3, "a GUID revealed after quest confirmation does not duplicate autoloot")

    nextDay()
    source, flags[other][cacheQuest] = nil, true
    event("LOOT_OPENED", true, false)
    count(4, "a cache with no preceding loot-ready event is detected at loot opening")
    event("LOOT_CLOSED")

    nextDay()
    source, unnamedLootSlots = nil, 1
    local target = probe.attemptStages[mount.id].reward.nodes[1]
    event("UNIT_SPELLCAST_SENT", "player", target, "Cast-ascended-title", 3365)
    event("LOOT_READY", false)
    event("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-ascended-title", 3365)
    event("LOOT_OPENED", false, false)
    count(5, "the exact opening name still records a cache with no GUID")
    unnamedLootSlots, flags[other][cacheQuest] = 0, true
    event("LOOT_CLOSED")
    event("QUEST_LOG_UPDATE")
    count(5, "a flag following an opening identified by name does not duplicate it")

    nextDay()
    flags[other][cacheQuest] = true
    event("QUEST_LOG_UPDATE")
    event("QUEST_LOG_UPDATE")
    count(6, "a quest log transition alone counts once")

    nextDay()
    source, flags[other][cacheQuest] = nil, restricted
    event("PLAYER_ENTERING_WORLD", false, false)
    event("QUEST_LOG_UPDATE")
    equal(probe.planCharacterStatus(mount, other), "unknown", "restricted data do not promise an available cache")
    flags[other][cacheQuest] = true
    event("QUEST_LOG_UPDATE")
    count(6, "a restricted world-entry baseline cannot establish a new opening")
    equal(probe.planCharacterStatus(mount, other), "attempt", "a readable completed flag closes the opportunity without crediting an attempt")

    nextDay()
    flags[other][cacheQuest] = nil
    event("PLAYER_ENTERING_WORLD", false, false)
    flags[other][cacheQuest] = true
    event("LOOT_OPENED", true, false)
    event("LOOT_CLOSED")
    count(6, "unavailable quest data cannot stand in for an observed incomplete flag")

    nextDay()
    flags[other][cacheQuest] = true
    event("PLAYER_ENTERING_WORLD", false, false)
    event("QUEST_LOG_UPDATE")
    count(6, "re-entering the world with an already completed quest does not backfill an attempt")
    nextDay()
    flags[other][cacheQuest] = restricted
    event("QUEST_LOG_UPDATE")
    flags[other][cacheQuest] = true
    event("QUEST_LOG_UPDATE")
    count(7, "a brief unreadable result during play preserves the last known incomplete flag")

    nextDay()
    local daily = env.C_DateAndTime.GetSecondsUntilDailyReset
    local lockKey = "stage:" .. key .. ":daily"
    local oldExpiry = env.MountAtlasDB.lastAttempts[lockKey]
    env.C_DateAndTime.GetSecondsUntilDailyReset = nil
    env.C_DateAndTime.GetSecondsUntilWeeklyReset = function() return 604800 end
    source = "GameObject-0-1-2-3-354175-000000003"
    event("LOOT_READY", true)
    flags[other][cacheQuest] = true
    event("LOOT_CLOSED")
    count(8, "the exact opening and the flag share credit even with no daily reset time")
    equal(env.MountAtlasDB.lastAttempts[lockKey], oldExpiry, "a missing daily reset cannot install a weekly lock")
    env.C_DateAndTime.GetSecondsUntilDailyReset = daily
    event("QUEST_LOG_UPDATE")
    count(8, "delayed daily reset data cannot replay the opening")
    equal(env.MountAtlasDB.lastAttempts[lockKey], now + 3600, "late reset data completes the original daily lock")

    nextDay()
    local messages = {}
    account.characters[other].stageAttempts[key] = 10
    account.settings.chatMessages, account.settings.chatMessageFormat = true, "#{attempts} {probability}"
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, line) messages[#messages + 1] = line end }
    env.C_MountJournal = { GetMountInfoByID = function()
        return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, false
    end }
    source = nil
    event("LOOT_OPENED", true, false)
    flags[other][cacheQuest] = true
    event("QUEST_LOG_UPDATE")
    count(11, "the eleventh opening is already saved before loot chat")
    equal(#messages, 0, "the quest confirmation does not interrupt autoloot messages")
    event("LOOT_CLOSED")
    event("QUEST_LOG_UPDATE")
    equal(#messages, 1, "the flag-only opening announces once with a closed catalog")
    assert(messages[1]:find("#11", 1, true) and messages[1]:find("43.12%", 1, true))
    print("PawAtlas Ascended cache passed: personal quest, planner, both loot orders, reset and unavailable data")
end

do
    local loader, timers, active, opened, inserted, itemReady
    timers, opened, inserted = {}, {}, {}
    local function editor()
        return { text = "", focused = true, visible = true,
            HasFocus = function(self) return self.focused end,
            IsVisible = function(self) return self.visible end,
            GetText = function(self) return self.text end,
            Insert = function(self, text) self.text = self.text .. text end }
    end
    local whisper, other = editor(), editor()
    local env = setmetatable({ WIM = { EditBoxInFocus = whisper } }, { __index = _G })
    env.CreateFrame = function()
        return { RegisterEvent = function(self) loader = self end, UnregisterEvent = function() end,
            SetScript = function(self, name, callback) self[name] = callback end }
    end
    env.ChatFrameUtil = {
        GetActiveWindow = function() return active end,
        InsertLink = function(link) inserted[#inserted + 1] = link; return true end,
        OpenChat = function(link) opened[#opened + 1] = link end,
    }
    env.C_MountJournal = { GetMountInfoByID = function(id) return "Mount", id == 3175 and 1323203 or 88750 end }
    env.C_Spell = { GetSpellLink = function(id) return "|Hspell:" .. id .. "|h[Mount]|h" end }
    env.GetQuestLink = function(id)
        if id ~= 12687 then return "|Hquest:" .. id .. ":1|h[Quest]|h" end
    end
    env.C_Timer = { After = function(_, callback) timers[#timers + 1] = callback end }
    env.C_Item = { GetItemInfo = function() if itemReady then return "Item", "|Hitem:123|h[Item]|h" end end,
        RequestLoadItemDataByID = function() end }
    local links = { L = function(key) return key end }
    setfenv(assert(loadfile("Core/SourceDetails.lua")), env)("PawAtlas", links)
    setfenv(assert(loadfile("Core/Links.lua")), env)("PawAtlas", links)
    do
        local mountID, dressUpSucceeds = 3175, true
        local model, link, previewLink, journalMount, inCombat = nil, nil, nil, nil, false
        env.DressUpMount = function(id)
            equal(id, mountID, "the dressing room receives the selected mount ID")
            return dressUpSucceeds
        end
        env.C_MountJournal.GetMountAllCreatureDisplayInfoByID = function(id)
            equal(id, mountID, "the native fallback uses the same mount ID")
            return model and { { creatureDisplayID = model } } or {}
        end
        env.C_MountJournal.GetMountLink = function(spellID)
            equal(spellID, 1323203, "the display link uses the selected mount's spell ID")
            return link
        end
        env.DressUpMountLink = function(nativeLink)
            previewLink = nativeLink
            return true
        end
        env.InCombatLockdown = function() return inCombat end
        env.COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS = 1
        env.SetCollectionsJournalShown = function(shown, tab)
            assert(shown and tab == env.COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS)
            env.MountJournal = { IsVisible = function() return true end }
            env.MountJournal_SelectByMountID = function(id) journalMount = id end
        end
        assert(links.previewMount(mountID) and not journalMount, "normal previews use the dressing room")
        dressUpSucceeds = false
        link = "|Hmount:1323203:123|h[Mount]|h"
        assert(links.previewMount(mountID) and not journalMount, "a native display link works without a default display")
        equal(previewLink, link, "the preview receives the native link unchanged")
        link, previewLink = "|Hmount:1323203:0|h[Mount]|h", nil
        assert(not links.previewMount(mountID) and not journalMount, "missing models leave the journal closed")
        assert(not previewLink, "an empty display link leaves the dressing room closed")
        model, inCombat = 123, true
        assert(not links.previewMount(mountID) and not journalMount, "the journal fallback stays closed in combat")
        inCombat = false
        assert(links.previewMount({ id = mountID }), "the native journal uses the fallback display")
        equal(journalMount, mountID, "the fallback selects the mount that was clicked")
    end
    assert(links.linkMount(400), "mount link inserted in WIM")
    assert(whisper.text:find("|Hspell:88750", 1, true), "focused WIM receives mount link")
    equal(#opened, 0, "WIM does not open general chat")
    equal(#inserted, 0, "WIM bypasses unrelated Blizzard editor")
    assert(links.linkSource("quest:90474"), "quest source link supported")
    assert(whisper.text:find("|Hquest:90474:1", 1, true), "WIM receives native quest link")
    assert(links.linkSource("quest:12687:0", nil, "[Путь в Долину Теней]"), "cold inline quest can be inserted immediately")
    assert(whisper.text:find("|Hquest:12687:0|h[Путь в Долину Теней]|h", 1, true), "WIM receives the exact cold quest link")
    do
        local oldLink, oldLog, ready = env.GetQuestLink, env.C_QuestLog, false
        env.GetQuestLink = function() if ready then return "|Hquest:24549:0|h[Native title]|h" end end
        env.C_QuestLog = { RequestLoadQuestByID = function(id) assert(id == 24549) end }
        local before = whisper.text
        local pending = links.sourceInlineLinks("{quest:24549}")
        assert(links.linkSource(pending, whisper) and whisper.text == before, "the preview ID must not be sent to chat")
        ready = true
        loader:OnEvent("QUEST_DATA_LOAD_RESULT", 24548, true)
        equal(whisper.text, before, "an unrelated quest cannot complete a pending chat link")
        loader:OnEvent("QUEST_DATA_LOAD_RESULT", 24549, true)
        equal(whisper.text, before .. env.GetQuestLink(24549), "a cold quest node shares the loaded game link once")
        before, ready = whisper.text, false
        assert(links.linkSource("quest:24549", whisper))
        local clock = env.GetTime
        local later = clock() + 2
        env.GetTime = function() return later end
        ready = true
        loader:OnUpdate()
        loader:OnEvent("QUEST_DATA_LOAD_RESULT", 24549, true)
        equal(whisper.text, before .. env.GetQuestLink(24549), "a missing or late load event still inserts the quest exactly once")
        env.GetTime = clock
        env.GetQuestLink, env.C_QuestLog = oldLink, oldLog
    end
    local openedInstance
    links.openPlace = function(view) openedInstance = view.journalInstance end
    local raidMarkup = "{journal:1302:Манагорн Омега}"
    local fallbackRaid = "|cff66bbff|Hpawatlasjournal:1302|h[Манагорн Омега]|h|r"
    equal(links.sourceInlineLinks(raidMarkup), fallbackRaid, "an unavailable native link still permits opening the raid")
    assert(links.openSourceReference("pawatlasjournal:1302", whisper), "cold raid opens through the instance handler")
    equal(openedInstance, 1302, "the click opens exactly the raid's journal instance")
    assert(not links.openSourceReference("journal:1:1302:0", whisper), "an encounter link is not treated as an instance")
    local draft = whisper.text
    assert(not links.linkSource(fallbackRaid, whisper), "the internal raid link is never sent to chat")
    equal(whisper.text, draft, "missing native APIs leave the draft intact")

    local nativeRaid = "|cff66bbff|Hjournal:0:1302:0|h[Манагорн Омега]|h|r"
    env.Enum = { JournalLinkTypes = { Instance = 0 } }
    env.C_EncounterJournal = { GetEncounterJournalLink = function(kind, instance, label, difficulty)
        assert(kind == 0 and instance == 1302 and label == "Манагорн Омега" and difficulty == 0)
        return nativeRaid
    end }
    equal(links.sourceInlineLinks(raidMarkup), nativeRaid,
        "the native raid link keeps a single pair of clickable brackets")
    assert(links.linkSource(fallbackRaid, whisper), "an existing inline fallback can still share the native raid link")
    equal(whisper.text, draft .. nativeRaid, "chat preserves the native hyperlink exactly")
    env.EJ_GetInstanceInfo = function(instance)
        assert(instance == 1302)
        return "Манагорн Омега", nil, nil, nil, nil, nil, nil, nativeRaid
    end
    local englishRaid = links.sourceInlineLinks("{journal:1302:Manaforge Omega}")
    equal(englishRaid, "|cff66bbff|Hjournal:0:1302:0|h[Manaforge Omega]|h|r",
        "the alternate addon locale keeps its own inline caption")
    assert(links.openSourceReference("journal:0:1302:0", whisper), "the native link opens the same raid")
    assert(links.linkSource(englishRaid, whisper), "the warm client link can be shared")
    equal(whisper.text, draft .. nativeRaid .. nativeRaid, "chat keeps the client locale for a native link")
    local clicked, openedMission
    env.SetItemRef = function(payload, link, button, owner) clicked = { payload, link, button, owner } end
    local questRows = { [45020] = "Воссоединение кровоглядов", [44988] = "Воссоединение злобоклювов",
        [44969] = "Воссоединение снегоспинов", [45019] = "Воссоединение острокогтей", [85811] = "Трайир Очи Сирены" }
    local questReady, questCallbacks, activeQuest, popupQuest = {}, {}, nil, nil
    local itemRef = { lines = {} }
    function itemRef:IsShown() return self.shown == true end
    function itemRef:Show() self.shown = true end
    function itemRef:Hide() self.shown, self.primary, self.owner = false, nil, nil end
    function itemRef:SetOwner(owner) self.owner = owner end
    function itemRef:ClearLines() self.lines = {} end
    function itemRef:NumLines() return #self.lines end
    function itemRef:AddLine(text) self.lines[#self.lines + 1] = text end
    function itemRef:GetPrimaryTooltipInfo() return self.primary end
    function itemRef:GetLeftLine()
        return { GetText = function() return self.lines[1] end }
    end
    function itemRef:SetHyperlink(payload)
        local id = tonumber(payload:match("^quest:(%d+)"))
        if not questReady[id] or id == 44969 then self:Hide(); return false end
        self.payload = payload
        self.primary = { getterName = "GetHyperlink", getterArgs = { payload } }
        self:AddLine(questRows[id])
        self:Show()
        return true
    end
    env.ItemRefTooltip, env.UIParent = itemRef, {}
    env.C_QuestLog = {
        IsOnQuest = function(id) return id == activeQuest end,
        GetTitleForQuestID = function(id) if questReady[id] then return questRows[id] end end,
        GetQuestObjectives = function(id)
            if questReady[id] then return { { text = "Objective " .. id } } end
        end,
        RequestLoadQuestByID = function() end,
    }
    env.GetQuestLink = function(id)
        if questReady[id] then return ("|Hquest:%d:45|h[%s]|h"):format(id, questRows[id]) end
    end
    env.QuestUtil = {
        OpenQuestDetails = function(id) popupQuest = id ~= popupQuest and id or nil end,
        IsShowingQuestDetails = function(id) return popupQuest == id end,
    }
    env.QuestEventListener = { AddCallback = function(_, id, callback) questCallbacks[id] = callback end }
    for _, id in ipairs({ 45020, 44988, 44969, 45019, 85811 }) do
        local payload, label = "quest:" .. id .. ":0", "[" .. questRows[id] .. "]"
        assert(links.openSourceReference(payload, whisper, label), "cold quest pins its tooltip")
        equal(itemRef.lines[1], questRows[id], "cold tooltip retains the quest title")
        equal(itemRef.owner, env.UIParent, "tooltip reacquires its owner after a missing hyperlink")
        questReady[id] = true
        questCallbacks[id]()
        if id == 44969 then
            equal(itemRef.lines[2], "Objective 44969", "inactive quest with no native tooltip shows known objectives")
        else
            equal(itemRef.payload, "quest:" .. id .. ":45", "quest load replaces the synthetic link with a native payload")
        end
        equal(itemRef.lines[1], questRows[id], "loaded tooltip matches the selected quest")
    end
    questReady[85811] = nil
    assert(links.openSourceReference("quest:85811", whisper, questRows[85811]), "a bare quest ID uses the supplied title")
    itemRef.primary = { getterName = "GetHyperlink", getterArgs = { "item:232639" } }
    questReady[85811] = true
    questCallbacks[85811]() -- The quest and its item have the same title.
    equal(itemRef.primary.getterArgs[1], "item:232639", "late quest data cannot replace another pinned reference")
    activeQuest = 45019
    assert(links.openSourceReference("quest:45019:0", whisper), "an active quest opens the Blizzard log popup")
    equal(popupQuest, 45019, "quest popup selects the exact quest")
    assert(links.openSourceReference("quest:45019:0", whisper), "the native quest popup can be toggled")
    equal(popupQuest, nil, "second click closes the quest popup")
    assert(not clicked, "quest handling requires a visible panel or tooltip")

    local thrayir = "|Hitem:232639|h[Трайир Очи Сирены]|h"
    assert(links.openSourceReference("item:232639", whisper, thrayir), "source item opens its native reference")
    equal(clicked[1], "item:232639", "item click passes the exact item payload")
    equal(clicked[2], thrayir, "item click keeps the full display link")
    equal(clicked[4], whisper, "item click passes the source frame")
    assert(links.openSourceReference("spell:88750", whisper, "[Mount]"), "a guide spell opens its native reference")
    equal(clicked[1], "spell:88750", "the guide link opens the exact spell payload")
    equal(clicked[2], env.C_Spell.GetSpellLink(88750), "the Blizzard reference keeps its native link")
    local draft = whisper.text
    local objectLink = "|cff65dbba|Hpawatlasobject:369329|h[Invasive\194\160Mawshroom]|h|r"
    assert(links.linkSource("pawatlasobject:369329", whisper, objectLink))
    equal(whisper.text, draft .. "Invasive Mawshroom", "sharing a world object inserts its localized name into the active chat")
    draft = whisper.text
    assert(links.linkSource("spell:88750", whisper, "[Mount]"), "a guide spell can be shared")
    equal(whisper.text, draft .. env.C_Spell.GetSpellLink(88750), "the focused chat receives the native spell link")
    env.C_Garrison = {
        GetMissionLink = function(id) if id == 679 then return "|Hgarrmission:679:0123456789ABCDEF|h[Breaker Two]|h" end end,
        GetMissionName = function(id) if id == 615 then return "Riverbeast" end end,
    }
    env.FloatingGarrisonMission_Toggle = function(id) openedMission = id end
    assert(links.openSourceReference("pawatlasmission:679", whisper), "a native mission link opens normally")
    equal(clicked[1], "garrmission:679:0123456789ABCDEF", "native mission link keeps its instance ID")
    assert(links.linkSource("pawatlasmission:679", whisper, "[Breaker Two]"), "native mission link can be shared")
    assert(whisper.text:find("|Hgarrmission:679:0123456789ABCDEF", 1, true), "WIM receives the real native mission link")
    assert(links.openSourceReference("pawatlasmission:615", whisper, "[Riverbeast]"), "mission details can open without an offered instance")
    equal(openedMission, 615, "mission details open by Garrison mission ID")
    assert(links.linkSource("pawatlasmission:615", whisper, "[Riverbeast]"), "unoffered mission can be shared by title")
    assert(whisper.text:match("Riverbeast$"), "sharing uses the title when there is no native mission link")
    local previous = whisper.text
    local nativeAchievementLink = env.GetAchievementLink
    env.GetAchievementLink = function() return nil end
    assert(links.linkSource("achievement:15035", whisper), "a cold achievement can wait for the native link")
    env.GetAchievementLink = function() return "|Hachievement:15064:player|h[Other achievement]|h" end
    loader.OnEvent(loader, "RECEIVED_ACHIEVEMENT_LIST")
    equal(whisper.text, previous, "a native counterpart link does not replace the requested achievement")
    env.GetAchievementLink = function() return "|Hachievement:15035:player|h[On the Offensive]|h" end
    loader.OnEvent(loader, "RECEIVED_ACHIEVEMENT_LIST")
    equal(whisper.text, previous .. env.GetAchievementLink(), "a loaded achievement is inserted into the original draft")
    previous = whisper.text
    loader.OnEvent(loader, "RECEIVED_ACHIEVEMENT_LIST")
    equal(whisper.text, previous, "duplicate achievement data notifications do not repeat the link")
    env.GetAchievementLink = nativeAchievementLink
    assert(links.linkItem(123), "uncached item request accepted")
    env.WIM.EditBoxInFocus = other
    itemReady = true
    loader.OnEvent(loader, "ITEM_DATA_LOAD_RESULT", 123, true)
    equal(whisper.text, previous, "delayed link cannot target old WIM conversation")
    equal(other.text, "", "delayed link cannot target new WIM conversation")
    itemReady = false
    assert(links.linkItem(123), "second uncached item request accepted")
    other.text = "edited draft"
    itemReady = true
    loader.OnEvent(loader, "ITEM_DATA_LOAD_RESULT", 123, true)
    equal(other.text, "edited draft", "editing WIM cancels delayed insertion")
    env.WIM.EditBoxInFocus.focused = false
    active = editor()
    assert(links.linkMount(400), "Blizzard active draft remains supported")
    equal(active.text, env.C_Spell.GetSpellLink(88750), "the focused Blizzard editor receives the mount link")
    active.focused = false
    assert(not links.linkMount(400), "an unfocused native editor cannot accept a link")
    active.focused, active.visible = true, false
    assert(not links.linkMount(400), "a hidden native editor cannot accept a link")
    active = nil
    assert(not links.linkMount(400), "a closed chat stays closed")
    itemReady = false
    local queued = #timers
    assert(not links.linkItem(123) and #timers == queued, "a closed chat does not queue a future insertion")
    withLocale(links)
    active = editor()
    local message = "|Hspell:88750|h[Mount]|h · Попыток: 42"
    assert(links.shareMountAttempts({ id = 400 }, 42))
    equal(active.text, message, "the active channel receives the displayed attempt count")
    env.WIM.EditBoxInFocus = whisper
    local draft = whisper.text
    assert(links.shareMountAttempts({ id = 400 }, 42))
    equal(whisper.text, draft .. message, "attempt sharing preserves the current whisper and existing draft")
    assert(not links.shareMountAttempts({ id = 400 }, nil), "unknown attempts cannot be shared as zero")
    env.WIM.EditBoxInFocus, active, env.C_Spell.GetSpellLink = nil, nil, function() end
    assert(not links.shareMountAttempts({ id = 400, journalName = "Mount" }, 0))
    local core = { item = 187282, name = "Невредимый сердечник аквилона", attempts = 8, perAttempt = .01 }
    links.getLocale = function() return "ruRU" end
    env.C_Item.GetItemInfo = function() end
    assert(not links.shareItemAttempts(core), "sharing item attempts also leaves closed chat alone")
    active = editor()
    assert(links.shareMountAttempts({ id = 400, journalName = "Mount" }, 0))
    equal(active.text, "[Mount] · Попыток: 0", "a known zero is inserted into the open draft")
    active.text = "Look: "
    assert(links.shareItemAttempts(core))
    equal(active.text, "Look: |Hitem:187282|h[Невредимый сердечник аквилона]|h · Попыток: 8",
        "a cold starter shares its own item and attempts instead of the guaranteed mount")
    assert(not links.shareItemAttempts({ item = 187282, attempts = nil }))
    assert(not links.shareItemAttempts({ item = 94288, required = 9999, attempts = 0 }),
        "collection progress is not a shareable drop attempt")
    equal(#opened, 0, "link sharing never opens chat")
    equal(#inserted, 0, "link sharing never redirects to a non-chat edit box")
    print("PawAtlas chat links passed: focused chat drafts, WIM, native links and async context")
end

local function noRussian(text, where)
    if type(text) == "string" then
        assert(not text:find("[\208\209][\128-\191]"), where .. " shows unexpected Cyrillic: " .. text)
    end
end

local function checkCatalogLocale(catalog, reference)
    local function mapPlace(data, point)
        local names = data.sourceUiMaps[point.map]
        return names and point.place and point.englishPlace
            and data.searchKey(point.place) == data.searchKey(names[1])
            and data.searchKey(point.englishPlace) == data.searchKey(names[2])
    end
    local function points(rows, originals, path)
        for index, point in ipairs(rows or {}) do
            local where = path .. " point " .. index
            -- A translated field falls back to English in both slots. Plain map
            -- names must retain the reference pair for this specific UiMapID.
            if mapPlace(reference, originals[index]) then
                equal(point.map, originals[index].map, where .. " map ID")
                assert(not point.placeKey and mapPlace(catalog, point), where .. " must use sourceUiMaps for its map")
            end
            noRussian(catalog.pointTargetLabel(point), where .. " target")
            noRussian(catalog.sourcePlaceLabel(point.map, point.place, point.englishPlace, catalog.displayName), where .. " place")
            noRussian(catalog.guideNpcName(point), where .. " NPC")
            for field, english in pairs({ boss = "englishBoss", npcName = "englishNpcName", place = "englishPlace" }) do
                local name = originals[index][field]
                if name and name ~= point[field] and name ~= point[english] then
                    equal(catalog.fieldAlias(point[field], point[english], point[field .. "Key"]), name,
                        where .. " " .. field .. " search alias (use localizedPoint for ambiguous captions)")
                end
            end
        end
    end
    local function sections(guide, original, mount, path)
        points(guide.points, original.points, path)
        for index, step in ipairs(guide.sections or {}) do
            local where = path .. " step " .. index
            assert(step.key, "Missing saved key for " .. where)
            noRussian(catalog.mountGuideSectionTitle(step, guide.points), where .. " title")
            noRussian(catalog.mountGuideSectionText(mount, step), where .. " text")
            noRussian(step.hint, where .. " hint")
        end
        for _, field in ipairs({ "byFaction", "byCovenant" }) do
            for key, variant in pairs(guide[field] or {}) do
                sections(variant, original[field][key], mount, path .. " " .. key)
            end
        end
    end
    local function searchNames(data, mount)
        local names = {}
        data.forEachCatalogSearchReference(mount, function(_, _, ...)
            for i = 1, select("#", ...) do names[select(i, ...)] = true end
        end)
        return names
    end
    for id, guide in pairs(catalog.mountGuides) do
        local mount = { id = id, spell = guide.spell }
        sections(guide, reference.mountGuides[id], mount, "mount " .. id)
        -- Compare the per-mount index, including inflected captions embedded
        -- in assembled guide links. A name from another mount is also a bug.
        local expected, actual = searchNames(reference, mount), searchNames(catalog, mount)
        for name in pairs(expected) do assert(actual[name], "Missing search name for " .. id .. ": " .. name) end
        for name in pairs(actual) do
            if not expected[name] then noRussian(name, "Unexpected search name for " .. id) end
        end
    end
    for _, field in ipairs({ "navigationPoints", "questGiverWaypoints", "questInteractionWaypoints" }) do
        for id, rows in pairs(catalog[field] or {}) do points(rows, reference[field][id], field .. " " .. id) end
    end
    for id, note in pairs(catalog.acquisitionNotes) do
        points(note.points, reference.acquisitionNotes[id].points, "acquisition " .. id)
        noRussian(note.text, "acquisition " .. id)
    end
end

local function checkLocale(clientLocale, reference, preference)
    local dictionaries = {}
    local function placeholders(value)
        local list = {}
        for spec in value:gsub("%%%%", ""):gmatch("%%[%d.]*[sdif]") do list[#list + 1] = spec end
        return table.concat(list)
    end
    local environment = setmetatable({
        GetLocale = function() return clientLocale end,
        MountAtlasAccountDB = { settings = { language = "ruRU", addonLocale = preference } },
        geterrorhandler = function() return error end,
    }, {
        __index = function(_, key)
            if key ~= "LibStub" then return _G[key] end
        end,
    })
    environment._G = environment
    local localizedAtlas = {}
    for _, path in ipairs(tocPaths) do
        if path == "Core/Tracking.lua" then
            -- Another addon's registration changes AceLocale's shared write target.
            local library = environment.LibStub("AceLocale-3.0")
            library:NewLocale("OtherAddon", "enUS", true)["UI_ATTEMPT_COUNT"] = "Other: %s"
        end
        if path == "Libs/LibStub/LibStub.lua" or path == "Libs/AceLocale-3.0/AceLocale-3.0.lua"
            or path == "Core/Locale.lua" or path == "Core/Tracking.lua" or path:match("^Locales/.+%.lua$") then
            setfenv(assert(loadfile(path)), environment)("PawAtlas", localizedAtlas)
            if path == "Core/Locale.lua" and clientLocale == "enUS" then
                local register = localizedAtlas.addTranslations
                function localizedAtlas.addTranslations(locale, values)
                    local entries = dictionaries[locale] or {}
                    dictionaries[locale] = entries
                    for key, text in pairs(values) do
                        assert(key:match("^[A-Z][A-Z_0-9]*$"), "Invalid translation key " .. key)
                        assert(not entries[key], "Duplicate translation " .. locale .. " " .. key)
                        if locale == "enUS" then noRussian(text, "English fallback " .. key) end
                        entries[key] = placeholders(text)
                    end
                    register(locale, values)
                end
            end
        end
    end
    local automatic = clientLocale == "ruRU" and "ruRU" or "enUS"
    equal(localizedAtlas.automaticLocale(), automatic, "automatic language follows the client")
    local russian = preference == "ruRU" or preference ~= "enUS" and automatic == "ruRU"
    local L = localizedAtlas.L
    equal(localizedAtlas.getLocale(), russian and "ruRU" or "enUS", clientLocale .. " selected locale")
    equal(L("UI_REQUIREMENT"), russian and "Условие" or "Requirements", clientLocale .. " requirements label")
    equal(L("UI_ATTEMPT_COUNT", 3), russian and "Попыток: 3" or "Attempts: 3", clientLocale .. " late format string")
    equal(L("SETTINGS_ATTEMPTS_COUNT", 24, "100"), russian and "(24/100 попыток)" or "(24/100 attempts)", clientLocale .. " tooltip attempts")
    equal(L(localizedAtlas.labelKey("Арена")), russian and "Арена" or "Arena", clientLocale .. " arena label")
    equal(L(localizedAtlas.labelKey("Награда журнала путешественника")),
        russian and "Награда журнала путешественника" or "Traveler's Log reward", clientLocale .. " traveler's log label")

    if clientLocale == "enUS" then
        for key, format in pairs(dictionaries.enUS) do
            equal(dictionaries.ruRU[key], format, "ruRU " .. key)
        end
        for locale, entries in pairs(dictionaries) do
            for key, format in pairs(entries) do equal(dictionaries.enUS[key], format, locale .. " " .. key) end
        end
    elseif clientLocale == "xxXX" then
        localizedAtlas.addTranslations("xxXX", {
            UI_PLANNER = "Planer", CATALOG_TITLE_GETTING_STARTED = "Einstieg",
            UI_VENDOR = "Händler", SOURCE_COST = "Kosten", UI_LOCATION = "Ort", UI_ACHIEVEMENT = "Erfolg",
            UI_ALLIANCE = "Allianz", SOURCE_QUEST_LABEL = "Aufgabe",
            SOURCE_FACTION = "Fraktion", SOURCE_RENOWN = "Ruhm", SOURCE_COVENANT = "Pakt", SOURCE_KYRIAN = "Kyrianer",
            SOURCE_MIDNIGHT_RATING = "Wertung 3600", SOURCE_MIDNIGHT_SADDLE = "Bis zum Saisonende.",
            CATALOG_SALE_NOTE_UNTIL_END_OF_MIDNIGHT = "Bis zum Ende von Midnight.",
            UI_OTHER_SOURCES = "Andere Quellen", GUIDE_SECRET_PAGE_9 = "Seite 9",
            GUIDE_PLACE_GLIMMEROGG_RACETRACK = "Rennstrecke", GUIDE_LEGION_CLASS_BAN_LU = "Ban-Lu (Phase)",
            GUIDE_NPC_206864_ROASTED_RAM = "Gasthaus", GUIDE_EXPLORATION_DARKWAY = "Dunkelweg",
            GUIDE_EXPLORATION_ENTRANCE = "Eingang · %s", GUIDE_RECENT_GLOWING_MOTH = "Leuchtmotte %d",
            GUIDE_LEGACY_FILL_BUCKET = "Wasser holen", GUIDE_LEGACY_FILL_BUCKET_2 = "Wasser holen",
            GUIDE_LEGACY_MOLTEN_FLOW = "Lavastrom",
            OBJECT_355041 = "Mondtruhe", OBJECT_239828 = "Dimensionsspalt",
            HUNT_REAL_FIGURINE = "Echte Kamelfigur",
        })
        equal(localizedAtlas.getLocale(), "xxXX", "partial client locale")
        equal(L("UI_PLANNER"), "Planer", "translated UI")
        equal(localizedAtlas.localizedField("CATALOG_TITLE_GETTING_STARTED"), "Einstieg", "translated guide")
        equal(localizedAtlas.localeText("enUS", "CATALOG_TITLE_GETTING_STARTED"), "Getting started", "English title")
        equal(L("UI_ATTEMPT_COUNT", 7), "Attempts: 7", "partial locale uses English fallback")
    end
    if russian or clientLocale == "xxXX" or preference then
        local modules = { JournalIndex = true, SearchReferences = true, CatalogSearch = true, AttemptStages = true,
            Sources = true, SourceDetails = true, VendorSources = true, EventReminders = true,
            TreeReputations = true, CollectionTree = true, HuntTargets = true }
        environment.CreateFrame = function() return setmetatable({ events = {} }, { __index = frame }) end
        for _, path in ipairs(tocPaths) do
            if path:match("^Data/") or modules[path:match("^Core/(%w+)%.lua$")] then
                setfenv(assert(loadfile(path)), environment)("PawAtlas", localizedAtlas)
            end
        end
    end
    if preference then
        equal(localizedAtlas.russianSearchNames ~= nil, clientLocale ~= "ruRU", "keep aliases missing from the native journal")
        local native = clientLocale == "ruRU" and "Повелитель воронов" or "Raven Lord"
        environment.C_MountJournal = {
            GetMountInfoByID = function() return native, 41252, 132372, nil, nil, 1, nil, nil, nil, false, false end,
            GetMountInfoExtraByID = function() return nil, nil, "" end,
        }
        local mount = assert(localizedAtlas.resolveJournalMount(185))
        equal(localizedAtlas.displayMountName(mount), native, "client mount names are independent of the addon language")
        for _, name in ipairs({ "Повелитель воронов", "Raven Lord" }) do
            assert(localizedAtlas.matchesMountSearch(mount, localizedAtlas.searchQuery(name)), "missing mount alias " .. name)
        end
        local step = localizedAtlas.mountGuides[2119].sections[1]
        equal(localizedAtlas.fieldCaption(step.text, step.englishText), L("GUIDE_2119_FIND_MALFUNCTIONING_MECHSUIT_TEXT"),
            "authored guide text follows the selected language")
        local settings = environment.MountAtlasAccountDB.settings
        local reloads, prompt = 0
        environment.StaticPopupDialogs = {}
        environment.C_UI = { Reload = function() reloads = reloads + 1 end }
        localizedAtlas.ui = {}
        setfenv(assert(loadfile("UI/Settings.lua")), environment)("PawAtlas", localizedAtlas)
        local picker = localizedAtlas.ui.languageChoice(function(...) prompt = { ... } end)
        equal(picker.get().id, localizedAtlas.localeOverride() or "auto", "saved language shown in settings")
        local current = localizedAtlas.getLocale()
        picker.set(current)
        assert(not prompt and picker.get().id == current, "same effective language needs no reload")
        local nextLocale = current == "ruRU" and "enUS" or "ruRU"
        picker.set(nextLocale)
        assert(prompt and prompt[6] == "SETTINGS_LATER" and reloads == 0, "Later keeps the saved selection without reloading")
        equal(settings.addonLocale, nextLocale, "save before asking about the reload")
        equal(localizedAtlas.getLocale(), current, "the running UI keeps its original dictionary")
        prompt[4]()
        equal(reloads, 1, "only the confirmation requests a UI reload")
        prompt = nil
        picker.set("auto")
        assert(settings.addonLocale == nil and picker.get().id == "auto" and settings.language == "ruRU")
        equal(prompt ~= nil, current ~= automatic, "returning to automatic compares with the loaded language")
    end
    if clientLocale == "xxXX" then
        checkCatalogLocale(localizedAtlas, reference)
        local portal = localizedAtlas.huntTarget(239828)
        equal(localizedAtlas.huntTargetName(portal), "Dimensionsspalt", "localized hunt object")
        for _, name in ipairs({ "Dimensionsspalt", "Грань Реальности", "Edge of Reality" }) do
            equal(localizedAtlas.findHuntTargets(name)[1], portal, "hunt object alias " .. name)
        end
        equal(localizedAtlas.findHuntTargets("Echte Kamelfigur")[1], localizedAtlas.huntTarget(50409),
            "localized hunt label is searchable before opening the list")
        local objects = localizedAtlas.sourceGuideText({ id = 1397 },
            "{object:355041} {object:194618} {object:355041:bei der Truhe}")
        assert(objects:find("|Hpawatlasobject:355041|h[Mondtruhe]|h", 1, true))
        assert(objects:find("|Hpawatlasobject:194618|h[Lance Rack]|h", 1, true))
        assert(objects:find("|Hpawatlasobject:355041|h[bei der Truhe]|h", 1, true))
        for id, guide in pairs(localizedAtlas.mountGuides) do
            for _, step in ipairs(guide.sections) do
                equal(step.text, step.englishText, "guide fallback for mount " .. id)
                equal(step.hint, step.englishHint, "guide hint fallback for mount " .. id)
            end
        end
        for id, offer in pairs(localizedAtlas.reviewedVendorOffers) do
            noRussian(offer.condition, "vendor condition " .. id)
            if offer.englishCondition then
                local condition = offer.englishCondition:gsub("^Achievement: |Hachievement:", "Erfolg: |Hachievement:")
                equal(offer.condition, condition, "vendor fallback for mount " .. id)
            end
        end
        for id, detail in pairs(localizedAtlas.journalSourceDetails) do
            noRussian(detail.source, "journal source " .. id)
            if detail.englishSource then equal(detail.source, detail.englishSource, "journal fallback for mount " .. id) end
        end

        local warWolf = { id = 1776, spell = 414316, journalSourceRaw = "Horde\nHändler: Warden Krizzik\nZone: Tyrhold Reservoir"
            .. "\n\nAllianz\nItem: Gift of the White War Wolf" }
        local blocks = assert(localizedAtlas.factionSources(warWolf))
        equal(#blocks, 2, "translated standalone faction headings delimit both routes")
        equal(blocks[2].faction, "Alliance", "translated gift faction")
        environment.UnitFactionGroup = function() return "Horde" end
        equal(localizedAtlas.sourcePageIndex({ { condition = "Allianz" }, { condition = "Horde" } }, 0),
            2, "translated condition cannot hide the player's faction page")
        environment.UnitFactionGroup = nil
        local choices = localizedAtlas.mountSourceChoices(warWolf)
        equal(#choices, 3, "the faction gift retains both other routes")
        for i, method in ipairs({ "purchase", "gift", "loot" }) do
            equal(choices[i].classification.key, method, "faction route " .. i)
        end
        local lovebird = { id = 431, spell = 102350, journalSourceRaw = "World Event: Love is in the Air\n\n"
            .. "Händler: Lovely Merchant (Allianz)\nZone: Stormwind City\nKosten: 270|Hitem:49927|h[Love Token]|h\n\n"
            .. "Händler: Lovely Merchant (Horde)\nZone: Orgrimmar\nKosten: 270|Hitem:49927|h[Love Token]|h" }
        local sellers = assert(localizedAtlas.vendorSources(lovebird))
        equal(#sellers, 2, "both faction sellers")
        equal(sellers[1].faction, "Alliance", "translated vendor suffix")
        equal(sellers[1].npc, 211812, "translated vendor NPC")
        equal(sellers[1].map, 37, "translated vendor map")
        equal(sellers[2].faction, "Horde", "untranslated vendor suffix")

        local features = "Covenant Feature: The Ember Court\nPakt: Venthyr\n\n"
            .. "Covenant Feature: Queen's Conservatory\nPakt: Night Fae\n\n"
            .. "Covenant Feature: Path of Ascension\nPakt: Kyrianer\n\nCovenant Feature: Abomination Factory\nPakt: Necrolord"
        for _, id in ipairs({ 1376, 1392, 1408, 1413 }) do
            local mount = { id = id, spell = localizedAtlas.covenantVariantSources[id].spell,
                kind = "Торговец", journalSourceRaw = features }
            local pages = localizedAtlas.mountSourceChoices(mount)
            equal(#pages, 4, "translated covenant pages for " .. id)
            for index, covenant in ipairs({ 2, 3, 1, 4 }) do
                equal(pages[index].covenantVariant, covenant, "translated covenant order for " .. id)
                noRussian(pages[index].view.journalSourceRaw, "covenant source " .. id)
            end
            mount.journalSourceRaw = features .. "\nRenown: 60"
            equal(localizedAtlas.covenantVariantChoices(mount), nil, "extra native requirement must be retained")
        end

        environment.C_QuestLog = { GetTitleForQuestID = function(id)
            if id == 72512 then return "Ein leises Flüstern" end
        end }
        local quest = localizedAtlas.decorateSource({ id = 1545, spell = 395644, journalSourceRaw = "Aufgabe: Ein leises Flüstern" })
        assert(quest:find("|Hquest:72512", 1, true) and quest:find("Ruhm: 25", 1, true),
            "translated journal quest keeps its link and renown requirement")
        environment.C_QuestLog = nil

        local offers = localizedAtlas.reviewedVendorOffers
        environment.GetBuildInfo = function() return nil, nil, nil, 120107 end
        environment.C_MountJournal = {
            GetMountInfoByID = function(id)
                if id == 92008 then return "Mount", 92008, 1, nil, nil, 1, nil, false, nil, nil, false end
                return "Mount " .. id, offers[id].spell, 1, nil, nil, 3, nil, false, nil, nil, false
            end,
            GetMountInfoExtraByID = function(id)
                if id == 92008 then return nil, nil, "Drop: Rare\n\nHorde\nAchievement: One\n\nAllianz\nErfolg: Two" end
                return nil, nil, offers[id].native[2]
            end,
        }
        local alternatives = assert(localizedAtlas.resolveJournalMount(92008)).achievementSteps
        equal(alternatives[1].faction, "Horde", "fallback achievement faction")
        equal(alternatives[2].faction, "Alliance", "translated heading replaces the previous faction")
        local composite = localizedAtlas.mountSourceChoices({
            id = 92009, spell = 92009, kind = "Добыча", hasQuest = true,
            journalSourceRaw = "Drop: Rare\nAufgabe: Beispiel",
        })
        assert(composite[1].requirementText and composite[1].requirementText:find("Beispiel", 1, true),
            "a translated quest requirement stays attached to the drop")
        local purchase = assert(localizedAtlas.resolveJournalMount(488))
        equal(purchase.boss, offers[488].merchants[1].englishName, "translated vendor heading sets the target")
        local merchants = assert(localizedAtlas.vendorSources(purchase))
        equal(#merchants, 2, "translated vendor headings keep both merchants")
        for index, vendor in ipairs(merchants) do
            equal(vendor.place, offers[488].merchants[index].englishPlace, "translated vendor location")
            assert(vendor.conditions:find("Kosten: 100", 1, true), "translated shared vendor price")
            local reward = localizedAtlas.sourceGuaranteedReward(purchase, { vendor = vendor })
            equal(reward and reward.method, "purchase", "translated price preserves the guaranteed purchase")
        end
        -- Exact journal text identifies a reviewed offer even when UI headings are translated.
        assert(next(localizedAtlas.vendorTokenOffers))
        for id, offer in pairs(localizedAtlas.vendorTokenOffers) do
            local mount = { id = id, spell = offer.spell }
            local rule = localizedAtlas.vendorTokenRules[offer.rule]
            assert(offer.journalSource ~= offer.englishJournalSource, "both journal locales retained for " .. id)
            for _, raw in ipairs({ offer.journalSource, offer.englishJournalSource }) do
                mount.journalSourceRaw = raw
                local text, reviewed = localizedAtlas.vendorTokenSource(mount)
                equal(reviewed, offer, "native journal offer " .. id)
                assert(text:find("Händler: " .. rule.englishVendor, 1, true) and text:find("Kosten: " .. rule.amount, 1, true)
                    and text:find("Erfolg: |Hachievement:" .. rule.achievement .. "|h", 1, true)
                    and text:find("Wertung 3600\nBis zum Saisonende.", 1, true), "translated token offer " .. id)
            end
            mount.journalSourceRaw = offer.englishJournalSource .. " changed"
            equal(localizedAtlas.vendorTokenSource(mount), nil, "changed journal source rejected for " .. id)
        end
        local dirigible = assert(localizedAtlas.resolveJournalMount(2144))
        local limited = assert(localizedAtlas.resolveJournalMount(3137))
        local seller = assert(localizedAtlas.vendorSources(limited))[1]
        equal(seller.saleNote, "Bis zum Ende von Midnight.", "translated sale deadline")
        assert(seller.conditions:find(seller.saleNote, 1, true), "sale deadline is kept in vendor conditions")
        localizedAtlas.mounts, localizedAtlas.collection = { dirigible }, { byID = { [2144] = false } }
        local ready = localizedAtlas.collectionTreeData()[1]
        equal(ready.total, 1, "translated currency price keeps the available purchase")
        assert(ready.groups[1].mounts[1].price:find("|Hcurrency:2815|h|T", 1, true), "translated price keeps its icon")
        local renown = localizedAtlas.appendMajorRenown("", { faction = { id = 1, englishName = "Test" }, level = 5 })
        equal(localizedAtlas.treeReputationName({ id = 0, journalSource = renown }), "Test", "translated tree faction")
        equal(localizedAtlas.appendMajorRenown(renown), renown, "translated renown is not appended twice")
        environment.C_Covenants = { GetActiveCovenantID = function() return 1 end }
        environment.C_CovenantSanctumUI = { GetRenownLevel = function() return 10 end }
        local pakt = localizedAtlas.covenantRenownSource(1, 5)
        equal(pakt, "Pakt: Kyrianer\nRuhm: 5", "translated covenant fields")
        local decorated = localizedAtlas.decorateSource({ id = 0, journalSourceRaw = pakt })
        assert(decorated:find("UI_Sigil_Kyrian", 1, true) and decorated:find("Current renown: 10", 1, true),
            "translated covenant preserves its icon and native renown")
        local routes = localizedAtlas.achievementRouteChoices({ id = 1282, spell = 305182, kind = "Достижение" })
        for index, id in ipairs({ 13994, 41929 }) do
            local source = localizedAtlas.decorateSource(routes[index].view)
            assert(source:find("Erfolg:", 1, true) and source:find("|Hachievement:" .. id .. "|", 1, true),
                "translated achievement heading keeps the route link")
            assert(not localizedAtlas.rewardChanceEligible(routes[index].view), "translated achievement has no random drop chance")
        end

        local guides = localizedAtlas.mountGuides
        equal(localizedAtlas.sourcePlaceLabel(550, "Крепость Бурь · Око", nil, localizedAtlas.displayName),
            "Tempest Keep · The Eye", "raid and wing use the English fallback")
        local function checkStableTitles(loaded)
            for _, id in ipairs({ 621, 644 }) do
                local guide = guides[id]
                for index = 4, 9 do
                    local step = guide.sections[index]
                    local point = guide.points[step.point]
                    equal(localizedAtlas.mountGuideSectionTitle(step, guide.points),
                        loaded and "NPC " .. point.npc or point.englishNpcName, "stable target " .. id .. " step " .. index)
                end
            end
        end
        checkStableTitles(false)
        local delve = guides[2773].points
        equal(localizedAtlas.pointTargetLabel(delve[1]), "Eingang · Dunkelweg", "formatted delve entrance")
        equal(localizedAtlas.sourcePlaceLabel(delve[2].map, delve[2].place, delve[2].englishPlace),
            "Dunkelweg", "authored floor name without native map data")
        equal(localizedAtlas.catalogPointIndex(delve, localizedAtlas.searchQuery("Катакомбы тьмы · вход")), 1,
            "formatted entrance keeps its Russian alias")
        equal(localizedAtlas.pointTargetLabel(guides[2161].points[2]), "Leuchtmotte 1", "numbered guide point")
        local race = guides[1729].points[4]
        equal(localizedAtlas.sourcePlaceLabel(race.map, race.place, race.englishPlace), "Rennstrecke", "authored place")
        local function place(point)
            return localizedAtlas.sourcePlaceLabel(point.map, point.place, point.englishPlace, localizedAtlas.displayName)
        end
        local nazjatar, maps = guides[1260].points[1], {}
        local oceanus, maw = guides[802].sections[9], guides[1504].collection.groups[3]
        environment.C_Map = { GetMapInfo = function(id) return { mapID = id, name = maps[id] } end }
        equal(nazjatar.map, 1355, "Nazjatar map ID")
        equal(place(nazjatar), "Nazjatar", "English map fallback while the client has no name")
        equal(oceanus.key, "oceanus", "map titles keep their saved step keys")
        equal(maw.key, "collection:maw", "map titles keep their collection group keys")
        equal(localizedAtlas.mountGuideSectionTitle(oceanus), "Oceanus Cove", "cold section map title")
        equal(localizedAtlas.mountGuideSectionTitle(maw), "The Maw", "cold collection map title")
        maps[1355], maps[2525], maps[338] = "Name aus dem Spiel", "Instanz", "Gebiet"
        maps[632], maps[1543] = "Meeresbucht", "Schlund"
        equal(place(nazjatar), maps[1355], "map fallback yields to the client")
        equal(place(delve[2]), maps[2525], "translated floor fallback yields to the client")
        equal(place(guides[413].points[6]), "Lavastrom", "an authored subzone keeps its own name")
        equal(localizedAtlas.mountGuideSectionTitle(oceanus), maps[632], "native section map title")
        equal(localizedAtlas.mountGuideSectionTitle(maw), maps[1543], "native collection map title")
        local phased, tavern, npc = guides[864].points[1], guides[1813].points[1], guides[1612].points[1]
        equal(localizedAtlas.pointTargetLabel(npc), npc.englishNpcName, "cold NPC falls back to English")
        environment.C_TooltipInfo = { GetHyperlink = function(link)
            local id = assert(link:match("Creature%-0%-0%-0%-0%-(%d+)"))
            return { lines = { { leftText = "NPC " .. id } } }
        end }
        checkStableTitles(true)
        equal(localizedAtlas.pointTargetLabel(phased), "Ban-Lu (Phase)", "phased target takes priority")
        equal(localizedAtlas.guideNpcName(phased), "Ban-Lu (Phase)", "phased guide NPC takes priority")
        equal(localizedAtlas.pointTargetLabel(tavern), "Gasthaus", "authored tavern takes priority")
        equal(localizedAtlas.pointTargetLabel(npc), "NPC 188623", "ordinary NPC uses the client name")
        equal(localizedAtlas.mountClassName({ id = 864 }), "Monk", "cold class falls back to English")
        environment.C_CreatureInfo = { GetClassInfo = function(id)
            equal(id, 10, "monk class ID")
            return { className = "Mönch" }
        end }
        equal(localizedAtlas.mountClassName({ id = 864 }), "Mönch", "native class on a partial locale")

        for _, text in ipairs({ "Другие источники", "Other sources", "Andere Quellen" }) do
            equal(localizedAtlas.searchQuery(text).expansion, "Other", "expansion alias " .. text)
        end
        local worm = { id = 947, spell = guides[947].spell, key = "", name = "Riddler's Mind-Worm" }
        localizedAtlas.mounts = { worm }
        local indexed = {}
        for _, id in ipairs({ 55, 838, 1634, 2181, 1414, 1834, 802, 1504, 1943, 1397 }) do
            indexed[id] = { id = id, spell = guides[id].spell, key = "", name = "Mount " .. id }
            table.insert(localizedAtlas.mounts, indexed[id])
        end
        environment.C_Timer = { After = function(_, callback) callback() end }
        localizedAtlas.setCatalogSearchActive(localizedAtlas.searchQuery("Страница 9"))
        for _, name in ipairs({ "Mondtruhe", "Cache of the Moon", "Тайник луны", "object:355041" }) do
            assert(localizedAtlas.matchesMountSearch(indexed[1397], localizedAtlas.searchQuery(name)), "object search " .. name)
        end
        environment.C_Map = nil
        for _, name in ipairs({ "Кратер Ун’Горо", "Кратер Ун'Горо", "Un’Goro Crater", "Un'Goro Crater" }) do
            local query = localizedAtlas.searchQuery(name)
            assert(localizedAtlas.matchesMountSearch(indexed[1943], query), "catalog map alias " .. name)
            equal(localizedAtlas.catalogPointIndex(guides[1943].points, query), 10, "waypoint map alias " .. name)
        end
        for id, map in pairs({ [802] = 632, [1504] = 1543 }) do
            local names = localizedAtlas.sourceUiMaps[map]
            for _, name in ipairs({ names[1], names[2], maps[map], "zone:" .. map }) do
                assert(localizedAtlas.matchesMountSearch(indexed[id], localizedAtlas.searchQuery(name)), "map search " .. name)
            end
        end
        assert(localizedAtlas.matchesMountSearch(indexed[55], localizedAtlas.searchQuery("Зимних Ключах")),
            "inflected zone caption in Russian guide links")
        for _, test in ipairs({
            { 838, 11, "Затонувший корабль", "Shipwreck", 1634 },
            { 1634, 3, "Место кораблекрушения", "Shipwreck", 2181 },
            { 2181, 25, "Обломки судна", "Shipwreck", 1634 },
            { 1414, 16, "Набрать воду", "Wasser holen", 1834 },
            { 1834, 3, "Набрать воды", "Wasser holen", 1414 },
        }) do
            local id, index, name, caption, other = unpack(test)
            local query = localizedAtlas.searchQuery(name)
            equal(localizedAtlas.pointTargetLabel(guides[id].points[index]), caption, "caption for " .. name)
            equal(localizedAtlas.catalogPointIndex(guides[id].points, query), index, "waypoint for " .. name)
            assert(localizedAtlas.matchesMountSearch(indexed[id], query), "catalog match for " .. name)
            assert(not localizedAtlas.catalogPointIndex(guides[other].points, query), "unexpected waypoint for " .. name)
        end
        -- Free text may legitimately find words in different labels ("Набрать
        -- воду" and "Пустое ведро для воды"). A specific wreck must stay scoped.
        assert(not localizedAtlas.matchesMountSearch(indexed[1634], localizedAtlas.searchQuery("Обломки судна")))
        assert(not localizedAtlas.matchesMountSearch(indexed[838], localizedAtlas.searchQuery("Место кораблекрушения")))
        assert(not localizedAtlas.matchesMountSearch(indexed[1834], localizedAtlas.searchQuery("Набрать воду")))
        for _, pair in ipairs({ { "Страница 9", 1 }, { "Page 9", 1 }, { "Seite 9", 1 }, { "Страница 78", 2 } }) do
            local query = localizedAtlas.searchQuery(pair[1])
            assert(localizedAtlas.matchesMountSearch(worm, query), "catalog alias " .. pair[1])
            equal(localizedAtlas.catalogPointIndex(guides[947].points, query), pair[2], "waypoint alias " .. pair[1])
        end
        for _, text in ipairs({ "9", "#9", "item:9", "Страница 7", "Seite 655" }) do
            assert(not localizedAtlas.matchesMountSearch(worm, localizedAtlas.searchQuery(text)), "unrelated number " .. text)
        end
        assert(localizedAtlas.matchesMountSearch(worm, localizedAtlas.searchQuery("947")), "bare mount ID still matches")
    end

    local dynamic = "|Hitem:999999|h[Already localized]|h"
    equal(L(dynamic), dynamic, clientLocale .. " dynamic text remains unchanged")
    local library = environment.LibStub("AceLocale-3.0")
    equal(rawget(library:GetLocale("PawAtlas"), dynamic), nil, clientLocale .. " dynamic text is not cached")
    equal(library:GetLocale("OtherAddon")["UI_ATTEMPT_COUNT"], "Other: %s", clientLocale .. " other addon dictionary")
    return localizedAtlas
end

checkLocale("enUS")
checkLocale("xxXX", checkLocale("ruRU"))
checkLocale("ruRU", nil, "enUS")
checkLocale("enUS", nil, "ruRU")
checkLocale("deDE", nil, "unsupported")
print("PawAtlas locales passed: ruRU, enUS, partial translations, source routes and catalog aliases")

-- Exercise the real tooltip callbacks across native clear/reuse cycles.
do
    local callbacks, lines, hooks = {}, {}, {}
    local tooltip = {}
    local data, owner, collected, link = nil, nil, false, "|cffa335ee|Hitem:184062|h[Warhound reins]|h|r"
    local chance, attempts = .01, 24
    function tooltip:AddLine(text, r, g, b, wrap) lines[#lines + 1] = { text, r, g, b, wrap } end
    function tooltip:GetPrimaryTooltipData() return data end
    function tooltip:GetOwner() return owner end
    function tooltip:HookScript(event, callback) hooks[event] = callback end
    local mount = { id = 1437 }
    local activePlan, owned = 1, { [1] = true, [2] = true, [3] = true }
    local goals = { [1] = { [5] = true }, [2] = { [4] = true } }
    local seasonalCatalog = withLocale({ questMountRewards = {} })
    assert(loadfile("Data/JournalData.lua"))("PawAtlas", seasonalCatalog)
    assert(loadfile("Data/QuestSources.lua"))("PawAtlas", seasonalCatalog)
    local tooltipAtlas = {
        anniversaryRoutes = seasonalCatalog.anniversaryRoutes,
        characterFaction = function() return "Alliance" end,
        anniversaryAttempts = function(_, npc) return npc == 167749 and 7 or 2 end,
        L = function(text, ...) return text:format(...) end,
        mounts = { mount }, lootByNPC = { [162875] = { mount } },
        mountByID = function(id) return id == mount.id and mount end,
        lootItems = { [1437] = { item = 184062, items = { 902 } } },
        displayName = function(name) return name end,
        isExcludedJournalMount = function(id) return id == 6 end,
        activePlanID = function() return activePlan end,
        activePlanName = function() return activePlan == 1 and "Личный план" or "Рейды Запределья" end,
        isPlanned = function(value, plan)
            if value.planRoute == "anniversary" then return value.id == 286 end
            return value.id == mount.id or goals[plan][value.id]
        end,
        dropProbability = function(value)
            equal(value, mount, "tooltip uses catalog entry for statistics")
            return chance, nil, attempts
        end,
    }
    local environment = setmetatable({
        GameTooltip = tooltip, MountAtlasWindow = {},
        MountAtlasAccountDB = { settings = { gameTooltips = false } },
        Enum = { TooltipDataType = { Item = 0, Unit = 1 } },
        TooltipDataProcessor = { AddTooltipPostCall = function(kind, callback) callbacks[kind] = callback end },
        C_Item = { GetItemInfo = function(id) if id == 184062 then return nil, link end end },
        C_MountJournal = {
            GetMountFromItem = function(item) if item == 900 then return 2 end end,
            GetMountInfoByID = function(id)
                local route = seasonalCatalog.anniversaryRoutes[id]
                if route then return "Mount " .. id, route.spell, nil, nil, nil, nil, nil, nil, nil, nil, false end
                if id >= 1 and id <= 6 then
                    return "Mount " .. id, id, nil, nil, nil, nil, nil, nil, nil, nil, owned[id] == true
                end
                return "Mount · name", 344228, nil, nil, nil, nil, nil, nil, nil, nil, collected
            end,
        },
    }, { __index = _G })
    environment._G = environment
    withLocale(tooltipAtlas)
    tooltipAtlas.lootByNPC[77] = {}
    for id = 1, 6 do
        tooltipAtlas.lootByNPC[77][id] = { id = id }
        tooltipAtlas.lootItems[id] = { items = { 901 } }
    end
    tooltipAtlas.lootItems[2].items = { 900, 901 }
    for _, path in ipairs({ "UI/Theme.lua", "UI/GameTooltips.lua" }) do
        setfenv(assert(loadfile(path)), environment)("PawAtlas", tooltipAtlas)
    end
    tooltipAtlas.initializeGameTooltips()
    assert(next(hooks) == nil and next(callbacks) == nil, "disabled tooltips leave native callbacks unregistered")
    environment.MountAtlasAccountDB.settings.gameTooltips = true
    tooltipAtlas.initializeGameTooltips()
    local itemCallback, unitCallback, clearedHook = callbacks[0], callbacks[1], hooks.OnTooltipCleared
    assert(itemCallback and unitCallback and clearedHook, "enabling tooltips registers the native callbacks")
    tooltipAtlas.initializeGameTooltips()
    assert(callbacks[0] == itemCallback and callbacks[1] == unitCallback and hooks.OnTooltipCleared == clearedHook,
        "reinitializing tooltips preserves the native callbacks")
    local function hover(kind, sourceID)
        hooks.OnTooltipCleared(tooltip)
        lines = {}
        data = kind == 1 and { guid = ("Creature-0-1-2-3-%d-000000001"):format(sourceID or 162875) } or { id = sourceID or 902 }
        callbacks[kind](tooltip, data)
    end
    hover(1)
    equal(lines[1][1], " ", "creature tooltip separates the addon section from native lines")
    local function line(index)
        return (lines[index][1]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
    end
    equal(line(2), "PawAtlas:", "general tooltip has a single standalone heading")
    hover(1, 167749)
    equal(#lines, 5, "Doomwalker lists three eligible mounts including the faction mammoth")
    assert(line(3):find("Mount 286 (Попыток: 7)", 1, true))
    environment.MountAtlasAccountDB.settings.tooltipActivePlanOnly = true
    hover(1, 167749)
    equal(#lines, 3, "seasonal plan filtering uses the event target")
    environment.MountAtlasAccountDB.settings.tooltipActivePlanOnly = false
    hover(1, 227257)
    equal(#lines, 3, "anniversary Archavon shows the player's faction mammoth")
    assert(line(3):find("Mount 286 (Попыток: 2)", 1, true))
    hover(1, 226646)
    assert(line(3):find("Mount 473", 1, true), "anniversary Sha links the serpent")
    hooks.OnTooltipCleared(tooltip)
    lines, data = {}, {}
    tooltip.GetUnit = function() return "Doomwalker", "mouseover" end
    environment.UnitGUID = function(unit) if unit == "mouseover" then return "Creature-0-1-2-3-167749-01" end end
    callbacks[1](tooltip, data)
    equal(#lines, 5, "native tooltip unit resolves a missing payload GUID")
    tooltip.GetUnit = nil
    hover(1)
    assert(lines[3][1]:find(link, 1, true), "native item hyperlink remains intact")
    assert(line(3):find("(24/100 попыток) (Не получен)", 1, true), "attempts and status follow the reward")
    equal(lines[3][5], false, "native tooltip must not wrap a mount row")
    callbacks[1](tooltip, data)
    equal(#lines, 3, "repeated callback does not duplicate lines or spacing")
    hover(0, 184062)
    equal(#lines, 0, "the reward itself does not repeat the mount link")
    collected = true
    hover(0)
    equal(#lines, 3, "item has one mount row after the spacer and heading")
    assert(line(3):find("(В коллекции)", 1, true) and not line(3):find("попыток", 1, true), "collected item hides attempts")
    collected, link, attempts = false, nil, nil
    hover(1)
    equal(line(3), "Mount / name (Не получен)", "font-safe fallback and no speculative count")
    link, chance, attempts = "|Hitem:184062|h[Loaded]|h", 1 / 33, 0
    hover(1)
    assert(line(3):find("[Loaded]", 1, true), "next hover picks up loaded item data")
    assert(line(3):find("(0/33 попыток)", 1, true), "known zero attempts remains visible")
    hover(1, 77)
    equal(line(3), "Mount 5 (Не получен)", "active goal outranks lower IDs")
    equal(line(4), "Mount 4 (Не получен)", "other plans share the general heading")
    equal(line(5), "Mount 1 (В коллекции)", "unplanned reward with inline status")
    equal(line(6), "Mount 2 (В коллекции)", "no repeated heading for consecutive rewards")
    equal(line(7), "Mount 3 (В коллекции)", "all eligible rewards shown in stable order")
    equal(#lines, 7, "one heading for all five eligible mounts")
    activePlan = 2
    hover(0, 900)
    equal(#lines, 0, "direct teaching items never show the addon section even when indexed")
    hover(0, 901)
    equal(line(2), "PawAtlas:", "changing active plan does not relabel the general heading")
    equal(line(3), "Mount 4 (Не получен)", "source item reads the newly active plan")
    equal(line(4), "Mount 5 (Не получен)", "other plan remains visible")
    equal(line(5), "Mount 1 (В коллекции)", "collected source rewards follow uncollected goals")
    equal(line(6), "Mount 2 (В коллекции)", "source rewards remain in stable order")
    equal(#lines, 7, "source lists each indexed mount once")
    local options = environment.MountAtlasAccountDB.settings
    goals[1][4] = true
    options.tooltipActivePlanOnly = true
    options.tooltipBlankLine = false
    hover(0, 901)
    equal(line(1), "PawAtlas-Рейды Запределья:", "filtered heading names the active plan")
    equal(line(2), "Mount 4 (Не получен)", "separate heading does not repeat in reward row")
    equal(#lines, 2, "active plan filter excludes other goals in a shared container")
    owned[4] = true
    options.tooltipHideCollected = true
    hover(1, 77)
    equal(#lines, 0, "no heading or spacer for an empty filtered result")
    options.tooltipActivePlanOnly = false
    hover(1, 77)
    equal(line(1), "PawAtlas:", "disabling the plan filter restores the general heading")
    equal(line(2), "Mount 5 (Не получен)", "independent collection filter allows the other plan")
    equal(#lines, 2, "collection filter covers all owned rewards")
    options.tooltipShowAttempts = false
    hover(1)
    assert(not line(2):find("попыток", 1, true), "attempt counts can be disabled")
    collected = nil
    hover(0)
    equal(#lines, 2, "unknown collection state has no speculative status")
    hooks.OnTooltipCleared(tooltip)
    lines = {}
    data = { guid = "Creature-0-1-2-3-42-000000001" }
    local getOwner = tooltip.GetOwner
    tooltip.GetOwner = function() error("untracked creatures should not read the tooltip owner") end
    callbacks[1](tooltip, data)
    tooltip.GetOwner = getOwner
    equal(#lines, 0, "creatures without addon information add no spacing")
    owner = environment.MountAtlasWindow
    hover(0)
    equal(#lines, 0, "addon's own tooltips are not extended")
    owner = nil
    environment.MountAtlasAccountDB.settings.gameTooltips = false
    hover(1)
    equal(#lines, 0, "disabled tooltip integration adds nothing")
    print("PawAtlas game tooltips passed: links, counts, statuses, fallback and reuse")
end

do
    local callbacks, hooks, lines = {}, {}, {}
    local data, faction, map, difficulty = nil, "Alliance", 303, 16
    local unlocked, attackable, reagentCount = false, true, 4
    local creatureType, controlled = 7, false
    local function hyperlink(id) return ("|Hitem:%d|h[Item %d]|h"):format(id, id) end
    local tooltip = {
        AddLine = function(_, value) lines[#lines + 1] = value end,
        GetPrimaryTooltipData = function() return data end,
        GetUnit = function() return "NPC", "mouseover" end,
        HookScript = function(_, kind, callback) hooks[kind] = callback end,
    }
    local environment = setmetatable({
        GameTooltip = tooltip,
        MountAtlasAccountDB = { settings = { gameTooltips = true } },
        Enum = { TooltipDataType = { Item = 0, Unit = 1 } },
        TooltipDataProcessor = { AddTooltipPostCall = function(kind, callback) callbacks[kind] = callback end },
        C_Item = { GetItemInfo = function(id) return nil, hyperlink(id) end,
            GetItemCount = function(id) if id == 700 then return reagentCount end end },
        C_Map = { GetBestMapForUnit = function() return map end,
            GetMapInfo = function(id) if id == 302 then return { parentMapID = 301 } end end },
        C_QuestLog = { IsQuestFlaggedCompletedOnAccount = function(id) return id == 601 and unlocked end },
        C_MountJournal = {
            GetMountFromItem = function(id)
                if id == 701 or id == 702 or id == 703 or id == 707 or id == 999 then return 1 end
            end,
            GetMountInfoByID = function(id)
                return "Mount " .. id, id + 1000, nil, nil, nil, nil, nil, false, nil, nil, false
            end,
        },
        CreateFrame = function() return setmetatable({events = {}}, { __index = frame }) end,
        UnitCanAttack = function(_, unit) return unit == "mouseover" and attackable end,
        UnitCreatureType = function() return "", creatureType end,
        UnitPlayerControlled = function() return controlled end,
        UnitFactionGroup = function() return faction end,
        GetInstanceInfo = function() return "Instance", "raid", difficulty end,
    }, { __index = _G })
    environment._G = environment

    local alliance = { npcs = { 401 }, item = 701, requiresAlliance = true, difficulties = { [16] = true } }
    local horde = { npcs = { 402 }, item = 702, requiresHorde = true, difficulties = { [16] = true } }
    local sourceAtlas = {
        L = function(value, ...) return value:format(...) end,
        addTranslations = function() end,
        killStatistics = {},
        activePlanID = function() return 1 end,
        planProfiles = function() return { { id = 1, name = "Plan" } } end,
        isPlanned = function() return false end,
        isExcludedJournalMount = function() return false end,
        displayName = function(name) return name end,
        characterFaction = environment.UnitFactionGroup,
        mountByID = function(id) return { id = id } end,
        dropProbability = function() return .05, nil, 7 end,
        attemptStages = {
            [1] = { item = { method = "ZONE", key = "item:700", item = 700, required = 10,
                zones = { 301 }, includeChildMaps = true, requiresAccountQuest = 601 },
                reward = { item = 703, method = "SPECIAL" } },
            [2] = { reward = { variants = { alliance, horde } } },
            [6] = { reward = { item = 711, method = "NPC" },
                alternateReward = { item = 712, method = "NPC" } },
            [1391] = { reward = { item = 180583, method = "NPC" } },
        },
        lootItems = { [7] = { item = 710 }, [1391] = { item = 180583, basis = "drop" } },
        lootByNPC = { [401] = { { id = 2 } } },
        mountRewardItems = { [2] = { alliance, horde }, [8] = { { item = 713 } } },
        mountRewardContainerRewards = { [4] = { item = 706, contentsRate = 3 } },
        journalRespawnSources = { [2] = { spell = 1002, npc = 401 },
            [3] = { spell = 1003, npc = 403 }, [5] = { spell = 4444, npc = 405 } },
        guaranteedRewards = { [1] = { item = 703, reagent = { item = 700, useItem = 704 } },
            [4] = { item = 707 },
            [1391] = { item = 182589, reagent = { item = 180583, required = 1 } } },
    }
    withLocale(sourceAtlas)
    for _, path in ipairs({ "Core/AttemptStages.lua", "UI/Theme.lua", "UI/GameTooltips.lua" }) do
        setfenv(assert(loadfile(path)), environment)("PawAtlas", sourceAtlas)
    end
    sourceAtlas.initializeGameTooltips()
    local function hover(kind, id)
        hooks.OnTooltipCleared(tooltip)
        lines = {}
        data = kind == 0 and { id = id } or { guid = ("Creature-0-1-2-3-%d-1"):format(id) }
        callbacks[kind](tooltip, data)
    end
    local function has(value)
        return table.concat(lines, "\n"):find(value, 1, true) ~= nil
    end
    hover(1, 499)
    equal(#lines, 0, "unrelated maps do not add zone rewards")
    map = 302
    hover(1, 499)
    equal(#lines, 0, "zone rewards require the account unlock")
    unlocked, attackable = true, false
    hover(1, 499)
    equal(#lines, 0, "non-attackable creatures do not inherit zone rewards")
    attackable, controlled = true, true
    hover(1, 499)
    equal(#lines, 0, "player-controlled creatures do not inherit zone rewards")
    controlled, creatureType = false, 8
    hover(1, 499)
    equal(#lines, 0, "critters do not inherit zone rewards")
    creatureType = 7
    hover(1, 499)
    assert(has(hyperlink(703)) and has("Собрано: 4 / 10"), "unlocked child map links rewards and collection progress")
    assert(not has("7/20"), "collection does not use the mount roll")
    map, reagentCount = 303, 0
    hover(0, 700)
    assert(has(hyperlink(703)) and has("Собрано: 0 / 10"), "owned reagent remains useful outside the source zone")
    hover(0, 704)
    assert(has(hyperlink(703)) and not has("Собрано"), "assembled reagent links its reward after the shards are consumed")
    hover(0, 706)
    assert(has(hyperlink(707)) and not has("7/20"), "opened container does not inherit a different stage's counter")

    hover(1, 401)
    assert(has(hyperlink(701)) and has("7/20"), "NPC links the matching faction reward and its valid attempts")
    difficulty = 7
    hover(1, 401)
    equal(#lines, 0, "legacy loot link cannot bypass a known difficulty restriction")
    hover(0, 701)
    equal(#lines, 0, "teaching reward has no addon section outside the encounter difficulty")
    faction, difficulty = "Horde", 16
    hover(1, 401)
    equal(#lines, 0, "legacy loot link cannot bypass a faction restriction")
    hover(0, 701)
    equal(#lines, 0, "opposing faction teaching reward has no addon section")
    hover(1, 402)
    assert(has(hyperlink(702)), "the other faction receives its own reward link")
    hover(1, 403)
    assert(has("Mount 3"), "verified rare is included by exact creature ID")
    hover(1, 405)
    equal(#lines, 0, "an outdated mount spell invalidates its verified rare source")
    for _, id in ipairs({ 701, 702, 703, 707, 999 }) do
        hover(0, id)
        equal(#lines, 0, "direct teaching item " .. id .. " has no addon section")
    end
    environment.C_MountJournal.GetMountFromItem = nil
    for _, id in ipairs({ 701, 702, 703, 707, 710, 711, 712, 713, 182589 }) do
        hover(0, id)
        equal(#lines, 0, "catalog teaching item " .. id .. " is hidden without the API")
    end
    hover(0, 700)
    assert(has(hyperlink(703)) and has("Собрано: 0 / 10"), "reagent remains visible without the teaching API")
    hover(0, 706)
    assert(has(hyperlink(707)), "container remains visible without the teaching API")
    hover(0, 180583)
    assert(has(hyperlink(182589)) and not has(hyperlink(180583)), "the Loyal Gorger starter points to the final reward")
    print("PawAtlas game tooltip sources passed: zone unlock, collection, containers, faction, difficulty and spell identity")
end

do
    local environment = setmetatable({ StaticPopupDialogs = {}, CLOSE = "Close" }, { __index = _G })
    local settingsAtlas = { ui = {}, L = function(text) return text end }
    setfenv(assert(loadfile("UI/Settings.lua")), environment)("PawAtlas", settingsAtlas)
    local spec = assert(environment.StaticPopupDialogs.PAWATLAS_PROJECT_URL)
    local popup = { which = "PAWATLAS_PROJECT_URL", shown = true }
    local edit = { text = "" }
    function popup:IsShown() return self.shown end
    function popup:GetEditBox() return edit end
    function popup:Hide() self.shown = false; spec.OnHide(self) end
    function edit:GetParent() return popup end
    function edit:GetText() return self.text end
    function edit:SetText(value)
        self.text = value
        self.writes = (self.writes or 0) + 1
        assert(self.writes < 20, "copy-only field must not recurse indefinitely")
        spec.EditBoxOnTextChanged(self)
    end
    function edit:SetFocus() self.focused = true end
    function edit:ClearFocus() self.focused = false end
    function edit:HighlightText() self.highlighted = self.text end
    local url = "https://github.com/Zik/PawAtlas"
    spec.OnShow(popup)
    equal(edit.text, url, "project URL on open")
    equal(edit.highlighted, url, "project URL selected for native copy")
    assert(edit.focused, "copy field keeps keyboard focus")
    for _, value in ipairs({ "x", "", "https://example.invalid/pasted", url .. "x" }) do
        edit.writes = 0
        edit:SetText(value)
        equal(edit.text, url, "input cannot change project URL")
        equal(edit.highlighted, url, "restored URL stays selected")
        assert(edit.focused, "editing guard must not disable keyboard focus")
    end
    spec.EditBoxOnEscapePressed(edit)
    assert(not popup.shown and not edit.focused and edit.text == "", "Escape closes and clears copy field")
    popup.shown = true
    spec.OnShow(popup)
    equal(edit.text, url, "reopening restores project URL")
    popup.which = "OTHER_DIALOG"
    edit:SetText("other dialog value")
    equal(edit.text, "other dialog value", "reused native editbox is not forced to project URL")
    print("PawAtlas project popup passed: selection, copy-only editing, Escape and reuse")
end

do
    local mounted, loaded, chat, timers, handlers = {}, {}, {}, {}, {}
    local islandItems = { [166467] = 1212, [163583] = 1176, [163584] = 1175 }
    local pendingIslandMap, salvageCount = nil, 2
    local giftCount = 0
    local corpse, npcItemReady
    local bossCredits, brokerAwards = {}, {}
    local time = 0
    local settings = { rewardToast = false, chatMessages = false }
    local character = { stageAttempts = { ["mount:2"] = 5, ["mount:3"] = 8, ["mount:7"] = 60 } }
    local account = { settings = settings, characters = { player = character } }
    local env = setmetatable({ MountAtlasAccountDB = account }, { __index = _G })
    env._G, env.LOOT_ITEM_SELF = env, "You receive loot: %s."
    env.LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
    env.LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE = "You receive bonus loot: %sx%d."
    env.LOOT_ITEM_PUSHED_SELF = "You receive item: %s."
    env.GetTime = function() return time end
    local rewardSounds = 0
    env.PlaySound = function() rewardSounds = rewardSounds + 1 end
    env.LibStub = function(name)
        equal(name, "LibSharedMedia-3.0", "notification media library")
        return { List = function() return {} end }
    end
    env.CreateFrame = function()
        local instance = setmetatable({ events = {} }, { __index = frame })
        handlers[#handlers + 1] = instance
        return instance
    end
    env.C_Timer = { After = function(delay, callback)
        timers[#timers + 1] = { time = time + delay, callback = callback }
    end }
    env.C_MountJournal = {
        GetMountFromItem = function(item)
            if item > 1000 and item <= 1011 then return item - 1000 end
            if item == 186657 then return 1501 end
            if item == 223315 then return 2192 end
            return islandItems[item]
        end,
        GetMountInfoByID = function(id)
            if loaded[id] then return "Маунт " .. id, 99, 123, nil, nil, nil, nil, nil, nil, nil, mounted[id] end
        end,
    }
    local primalEggCount = 0
    env.C_Item = {
        GetItemIconByID = function(item) if item == 1002 then return 456 end end,
        GetItemCount = function(item)
            if item == 94295 then return primalEggCount end
            if item == 173989 then return salvageCount end
            if item == 187029 then return giftCount end
        end,
        GetItemInfo = function(item) if item == 8202 and npcItemReady then return "Rare reins" end end,
    }
    env.GetNumLootItems = function() return corpse and 1 or 0 end
    env.GetLootSourceInfo = function() return corpse, 1 end
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) chat[#chat + 1] = message end }
    local notifications = {
        ui = {}, mounts = {}, addTranslations = function() end, getLocale = function() return "ruRU" end,
        L = function(message, ...) return select("#", ...) > 0 and message:format(...) or message end,
        currentAttemptCharacter = function() return character end,
        isCharacterSuppressed = function() return false end,
        pendingIslandExpeditionMap = function() return pendingIslandMap end,
        recordBrokerAward = function(id, record)
            brokerAwards[#brokerAwards + 1] = { id = id, record = record }
        end,
        recordBrokerAttempt = function(mounts)
            for id in pairs(mounts) do
                if id == 8201 or id == 8202 then bossCredits[id] = (bossCredits[id] or 0) + 1 end
            end
        end,
        killStatistics = {},
        attemptStages = {
            [2] = { reward = { key = "mount:2", item = 1002, method = "ENCOUNTER", encounters = { 100 } } },
            [3] = { reward = { key = "mount:3", item = 1003, method = "ENCOUNTER", encounters = { 101 } } },
            [6] = { reward = { key = "mount:6", item = 1006, method = "ENCOUNTER", encounters = { 106 }, rate = 20 } },
            [7] = { reward = { key = "mount:7", item = 1007, method = "ENCOUNTER", encounters = { 102 } } },
            [9] = { reward = { key = "mount:9", item = 1009, method = "ENCOUNTER", encounters = { 109 } } },
            [10] = { reward = { key = "mount:10", item = 1010, method = "ENCOUNTER", encounters = { 110 }, rate = 20 } },
            [11] = { reward = { key = "mount:11", item = 1011, method = "ENCOUNTER", encounters = { 111 }, rate = 1 } },
            [8201] = { reward = { key = "mount:8201", name = "Dungeon reins", method = "ENCOUNTER", encounters = { 8201 } } },
            [8202] = { reward = { key = "mount:8202", item = 8202, method = "NPC", npcs = { 8202 } } },
        },
    }
    withLocale(notifications)
    local catalog = withLocale({})
    for _, path in ipairs({ "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua" }) do
        assert(loadfile(path))("PawAtlas", catalog)
    end
    for _, id in ipairs({ 16, 1313, 537, 538, 539, 540, 1501, 2119, 2192, 2786 }) do notifications.attemptStages[id] = catalog.attemptStages[id] end
    -- Statistic mounts enter the journal after the receipt index is built.
    for id, stats in pairs(catalog.killStatistics) do
        if type(id) == "number" then
            notifications.killStatistics[id] = stats
            notifications.attemptStages[id] = catalog.attemptStages[id]
        end
    end
    notifications.islandSalvageMounts = {}
    for _, id in pairs(islandItems) do
        notifications.attemptStages[id] = catalog.attemptStages[id]
        notifications.islandSalvageMounts[id] = catalog.islandSalvageMounts[id]
        loaded[id], mounted[id] = true, false
    end
    notifications.guaranteedRewards, notifications.lootItems = catalog.guaranteedRewards, catalog.lootItems
    notifications.mountRewardContainerRewards = catalog.mountRewardContainerRewards
    for _, path in ipairs({ "Core/AttemptStages.lua", "UI/Notifications.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", notifications)
    end
    notifications.initializeAttemptStages()
    equal(notifications.killStatistics["item:226683"][1], 40722, "the native boss statistic is keyed by the item stage")
    local statisticMounts = notifications.statisticStageMountIDs("item:226683")
    equal(next(statisticMounts), 2119, "the Stonevault prerequisite attempt can credit the Broker's numeric mount ID")
    do
        local targets, faction, messages = nil, nil, {}
        local handlers, sample, deltas, reads = {}, 10, {}, 0
        local probe = { mounts = {}, attemptStages = { [286] = catalog.attemptStages[286], [287] = catalog.attemptStages[287] },
            killStatistics = { [286] = catalog.killStatistics[286], [287] = catalog.killStatistics[287] },
            addTranslations = function() end,
            RegisterEvent = function(_, event, handler) handlers[event] = handler end,
            recordImportedStatistic = function(id, _, count) deltas[id] = (deltas[id] or 0) + count end,
            recordBrokerAttempt = function(ids) targets = ids end }
        local trackingEnv = setmetatable({ MountAtlasDB = {}, MountAtlasAccountDB = {},
            UnitGUID = function() return "player" end, UnitFactionGroup = function() return faction end,
            GetStatistic = function(id)
                if id == 1753 then reads = reads + 1; return sample end
                return 0
            end }, { __index = _G })
        setfenv(assert(loadfile("Core/AttemptStages.lua")), trackingEnv)("PawAtlas", probe)
        probe.statisticStageMountIDs = notifications.statisticStageMountIDs
        probe.notifyKillStatistic = function(id) messages[id] = true end
        setfenv(assert(loadfile("Core/Tracking.lua")), trackingEnv)("PawAtlas", probe)
        local live = { increase = 1, confirmed = true }
        for _, side in ipairs({ "Horde", "Alliance" }) do
            faction = side
            messages = {}
            probe.notifyRarityStatistics({ [286] = live, [287] = live, ["item:226683"] = live })
            assert(targets[2119] and targets[side == "Horde" and 287 or 286])
            assert(not targets[side == "Horde" and 286 or 287] and not targets["item:226683"])
            assert(messages[side == "Horde" and 287 or 286] and not messages[side == "Horde" and 286 or 287])
        end
        probe.initializeTracking()
        faction, messages = "Horde", {}
        handlers.PLAYER_REGEN_DISABLED("PLAYER_REGEN_DISABLED")
        equal(reads, 1, "both factions share one native reading within a scan")
        sample = sample + 1
        equal(probe.rawKills({ id = 286 }), 11, "the native account floor is shared, as in Rarity CE")
        equal(probe.rawKills({ id = 287 }), 11, "the current faction reads the same eight source statistics")
        probe.rawKills({ id = 287 })
        assert(deltas[286] == nil and deltas[287] == 1 and not messages[286] and messages[287],
            "only the eligible faction advances the imported delta and announces the new roll once")
        local observation = probe.planRarityStatistic(286, {})
        assert(observation.increase == 0 and not observation.confirmed and observation.total == 11,
            "an import keeps the cross-account floor without replaying the other faction's roll")
    end
    local function event(name, ...)
        for _, handler in ipairs(handlers) do
            if handler.events[name] then handler.onEvent(handler, name, ...) end
        end
    end
    local function advance(interval)
        local limit = time + interval
        while #timers > 0 do
            table.sort(timers, function(a, b) return a.time < b.time end)
            if timers[1].time > limit then break end
            local timer = table.remove(timers, 1)
            time = timer.time
            timer.callback()
        end
        time = limit
    end

    loaded[1], mounted[1] = true, true
    event("NEW_MOUNT_ADDED", 1)
    event("PLAYER_LOGIN")
    event("NEW_MOUNT_ADDED", 1)
    event("PLAYER_ENTERING_WORLD")
    event("NEW_MOUNT_ADDED", 1)
    advance(1)
    equal(#chat, 0, "login and an already-collected mount do not announce")

    loaded[2], mounted[2] = true, false
    do
        local link = "|Hitem:1002|h[Mount item]|h"
        local slots, plansCompleted = env.GetNumLootItems, 0
        env.GetNumLootItems = function() return 1 end
        env.GetLootSlotLink = function() return link end
        notifications.completePlanTarget = function() plansCompleted = plansCompleted + 1 end
        event("LOOT_READY", true)
        event("LOOT_OPENED", true, false)
        event("CHAT_MSG_LOOT", "You have selected Need for: " .. link)
        event("LOOT_CLOSED")
        event("CHAT_MSG_LOOT", "Another player receives loot: " .. link .. ".")
        event("CHAT_MSG_LOOT", "You receive loot: pending roll for " .. link .. ".")
        advance(.4)
        equal(plansCompleted, 0, "a group loot preview or another winner cannot complete the player's plan")
        equal(notifications.acquisitionAttempts("mount:2"), nil, "an unawarded roll cannot freeze a successful attempt")
        equal((account.mountLootNotifications or {})[2], nil, "losing a roll does not reserve the personal loot toast")
        equal(#chat, 0, "the player gets no collection message before a personal award")
        equal(#brokerAwards, 0, "login, learning and a loot slot do not establish a winning roll")
        env.GetNumLootItems, env.GetLootSlotLink = slots, nil
        notifications.completePlanTarget = nil
    end
    local beforeReward = rewardSounds
    event("CHAT_MSG_LOOT", "You receive loot: |Hitem:1002|h[Mount item]|h.")
    event("ENCOUNTER_END", 100, "First encounter", 16, 20, 1)
    advance(.22)
    equal(chat[1], "PawAtlas: |T456:16:16:0:0|t Маунт 2 получен! Попытка №6.", "personal loot uses the same item icon as attempts")
    equal(notifications.formatMountCollectionMessage("Mount", nil, nil, nil, nil, 123),
        "PawAtlas: |T123:16:16:0:0|t Mount получен!", "an unknown winning attempt still shows the icon")
    equal(notifications.formatMountCollectionMessage("Mount", 6, nil, nil, "{attempts} {mount}", 123),
        "6 |T123:16:16:0:0|t Mount", "the icon follows the name token in a custom template")
    equal(notifications.formatMountCollectionMessage("Mount", 6, nil, nil, "{mount}", 0),
        "Mount", "unavailable textures leave no extra space")
    equal(brokerAwards[1].record, notifications.acquisitionAttempts("mount:2"), "the broker receives the exact win before learning")
    assert(account.acquisitionAttempts["mount:2"].chatAnnounced, "the announcement follows the saved award across reloads")
    mounted[2] = true
    event("NEW_MOUNT_ADDED", 2)
    event("NEW_MOUNT_ADDED", 2)
    advance(.3)
    equal(#chat, 1, "same mount and spell only announce once")
    equal(rewardSounds, beforeReward + 1, "a hidden toast still plays one sound for loot and duplicate learn events")
    settings.rewardSoundEnabled = false
    loaded[8], mounted[8] = true, true
    notifications.rememberAcquisition("mount:8", 16, 1008, nil, true)
    event("NEW_MOUNT_ADDED", 8)
    advance(.3)
    equal(#chat, 1, "a journal addition alone must not announce even if an older receipt exists")
    equal(#brokerAwards, 1, "a duplicate learn or old confirmed receipt cannot replay a win")

    loaded[3], mounted[3] = true, true
    event("NEW_MOUNT_ADDED", 3)
    env.C_Timer.After(.2, function()
        event("CHAT_MSG_LOOT", "You receive loot: |Hitem:1003|h[Mount item]|h.")
        event("ENCOUNTER_END", 101, "Second encounter", 16, 20, 1)
    end)
    advance(.26)
    equal(#chat, 1, "ordinary loot already in flight blocks the collection message")
    advance(.3)
    equal(chat[2], "PawAtlas: |T123:16:16:0:0|t Маунт 3 получен! Попытка №9.", "collection before loot falls back to the journal icon")
    equal(brokerAwards[2].id, 3, "the receipt can settle after NEW_MOUNT_ADDED")
    equal(rewardSounds, beforeReward + 1, "disabling sound also works with hidden toasts")

    event("NEW_MOUNT_ADDED", 4)
    notifications.rememberAcquisition("mount:4", 20, 94295, nil, true)
    advance(.4)
    equal(#chat, 2, "wait for the collection journal to resolve")
    loaded[4], mounted[4] = true, true
    event("NEW_MOUNT_ADDED", 4)
    advance(.6)
    equal(#chat, 2, "a historical egg count does not duplicate the native mount announcement after a retry")

    settings.mountCollectionMessageFormat = "{mount} #{попытки} ({probability})"
    loaded[5], mounted[5] = true, true
    notifications.rememberAcquisition("mount:5", 14, 268730, nil, true)
    event("NEW_MOUNT_ADDED", 5)
    advance(.3)
    equal(#chat, 2, "a custom template cannot turn an unrelated receipt into a mount award")
    settings.mountCollectionChat, settings.chatMessages = false, true
    loaded[6], mounted[6] = true, true
    event("NEW_MOUNT_ADDED", 6)
    event("ENCOUNTER_END", 106, "Silent encounter", 16, 20, 1)
    event("CHAT_MSG_LOOT", "You receive loot: |Hitem:1006|h[Silent reins]|h.")
    advance(.3)
    equal(#chat, 2, "acquisition opt-out works independently of attempt chat")
    equal(brokerAwards[3].id, 6, "a real award reaches the broker with collection chat and toasts off")
    equal(settings.mountCollectionChat, false, "explicit opt-out is preserved")
    settings.chatMessages = false
    loaded[10], mounted[10], loaded[11], mounted[11] = true, false, true, false
    event("ENCOUNTER_END", 110, "Old encounter", 16, 20, 1)
    advance(21)
    event("CHAT_MSG_LOOT", "You receive loot: |Hitem:1010|h[Unmatched reins]|h.")
    event("ENCOUNTER_END", 111, "Guaranteed encounter", 16, 20, 1)
    event("CHAT_MSG_LOOT", "You receive loot: |Hitem:1011|h[Guaranteed reins]|h.")
    advance(.3)
    assert(notifications.acquisitionAttempts("mount:10").confirmedLoot and notifications.acquisitionAttempts("mount:11").confirmedLoot)
    equal(#brokerAwards, 3, "an old total and a guaranteed award do not claim a broker win")
    settings.chatMessages = true
    settings.mountCollectionChat, settings.mountCollectionMessageFormat = nil, nil
    loaded[7], mounted[7] = true, true
    event("CHAT_MSG_LOOT", "You receive item: |Hitem:1007|h[Purchased mount item]|h.")
    event("NEW_MOUNT_ADDED", 7)
    advance(.3)
    equal(notifications.acquisitionAttempts("mount:7").attempts, 60, "ordinary toast history remains compatible")
    equal(#chat, 2, "purchased teaching item leaves the collection announcement to Blizzard")
    equal(#brokerAwards, 3, "a purchase cannot win an old attempt")
    for _, id in ipairs({ 1313, 538, 539, 540 }) do
        loaded[id], mounted[id] = true, false
    end
    local scale = "|cnIQ2:|Hitem:174230|h[Scale]|h|r"
    local function receipt(text, line)
        event("CHAT_MSG_LOOT", text, nil, nil, nil, nil, nil, nil, nil, nil, nil, line)
    end
    loaded[537], mounted[537] = true, false
    local bones = "You receive loot: |Hitem:94288|h[Giant Dinosaur Bone]|h"
    receipt(bones .. "x12.", 1301)
    receipt(bones .. "x12.", 1301)
    receipt(bones .. ".", 1302)
    advance(.2)
    equal(#chat, 2, "single and stacked dinosaur bones leave only the native loot message")
    equal(notifications.itemCollectionCount({ id = 537 }), 13, "distinct bone receipts still advance collection by their quantity")
    local bonus = "You receive bonus loot: |Hitem:94288|h[Giant Dinosaur Bone]|hx2."
    receipt(bonus, 1303)
    receipt(bonus, 1303)
    equal(notifications.itemCollectionCount({ id = 537 }), 15, "a personal bonus award is counted once")
    loaded[2786], mounted[2786] = true, false
    local essence = "You receive loot: |Hitem:259361|h[Vile Essence]|h"
    receipt(essence .. ".", 1304)
    receipt(essence .. "x9.", 1305)
    receipt(essence .. "x9.", 1305)
    advance(.2)
    equal(#chat, 2, "bulk materials never add a PawAtlas collection message")
    equal(notifications.itemCollectionCount({ id = 2786 }), 10, "silent materials still advance collection by their quantity")
    settings.chatMessages = false
    settings.mountCollectionMessageFormat = "{название} #{попытки} ({вероятность})"
    character.stageAttempts["item:174230"] = 1
    corpse = "Creature-0-1-2-3-157162-000000001"
    event("LOOT_READY", true)
    receipt("You receive loot: " .. scale .. ".", 501)
    receipt("You receive loot: " .. scale .. ".", 501)
    event("LOOT_CLOSED")
    corpse = nil
    advance(.2)
    equal(chat[3], scale .. " #2 (3,96%)", "actual scale drop includes final attempt and shared custom format")
    equal(#chat, 3, "duplicate loot line announces only once")
    local egg = "|Hitem:94295|h[Primal Egg]|h"
    character.stageAttempts["item:94295"] = 7
    corpse = "Creature-0-1-2-3-69983-000000001"
    event("LOOT_READY", true)
    receipt("Another player receives loot: " .. egg .. ".", 502)
    receipt("You receive loot: " .. egg .. ".", 503)
    event("LOOT_CLOSED")
    corpse = nil
    advance(.2)
    equal(#chat, 4, "one egg for three mounts announces once and only for self loot")
    assert(chat[4]:find(egg .. " #8", 1, true))
    receipt("You receive item: " .. scale .. ".", 504)
    advance(.2)
    equal(chat[5], scale .. " #— (—)", "a pushed item has no proven drop attempt")
    settings.mountCollectionChat = false
    receipt("You receive loot: " .. scale .. ".", 505)
    advance(.2)
    equal(#chat, 5, "shared collection opt-out applies to item receipts")
    do
        local function lootDinosaur(serial)
            corpse = "Creature-0-1-2-3-69983-" .. serial
            event("LOOT_READY", true)
            event("LOOT_CLOSED")
            corpse = nil
            advance(.2)
        end
        loaded[538], mounted[538] = true, true
        primalEggCount = 1
        event("BAG_UPDATE_DELAYED")
        lootDinosaur("000000002")
        equal(notifications.rawStageAttempts("item:94295"), 8, "an unhatched egg pauses dinosaur attempts")
        primalEggCount = 0
        event("BAG_UPDATE_DELAYED")
        receipt("You receive loot: |Hitem:94291|h[Reins of the Red Primal Raptor]|h.", 53801)
        advance(.2)
        equal(notifications.rawStageAttempts("item:94295"), 8, "a duplicate color neither counts nor resets the hunt")
        lootDinosaur("000000003")
        for _, id in ipairs({539, 540}) do
            equal(notifications.itemAttemptProgress({id=id}).attempts, 9, "both missing colors resume the same hunt")
        end
        loaded[538], mounted[538] = nil, nil
    end
    -- Zenet's egg has a catalogued reward but no independent attempt stage.
    loaded[1672], mounted[1672] = true, false
    settings.mountCollectionChat = true
    local zenet = "|Hitem:200879|h[Zenet Egg]|h"
    receipt("You receive loot: " .. zenet .. ".", 506)
    mounted[1672] = true
    event("NEW_MOUNT_ADDED", 1672)
    receipt("You receive loot: " .. zenet .. ".", 506)
    advance(.5)
    equal(#chat, 6, "rapid learning keeps the single item receipt without duplicating Blizzard")
    equal(chat[6], zenet .. " #— (—)", "an uncounted egg never borrows mount attempts")
    equal(#brokerAwards, 3, "prerequisites and materials are not mount wins")
    print("PawAtlas collection chat passed: login, both loot orders, delayed data, deduplication, template and opt-out")

    settings.chatMessageFormat = "{mount} #{attempts}"
    pendingIslandMap = 1879
    receipt("You receive loot: |Hitem:166467|h[Island Thunderscale]|h.", 507)
    mounted[1212] = true
    event("NEW_MOUNT_ADDED", 1212)
    advance(.4)
    equal(notifications.acquisitionAttempts("mount:1212"), nil, "island receipt waits for the completion event")
    equal(#chat, 6, "early island receipt does not announce an incomplete total")
    notifications.settleIslandExpeditionAcquisitions(1813)
    equal(notifications.acquisitionAttempts("mount:1212"), nil, "a different map cannot settle the pending receipt")
    character.islandExpeditionCompletions, pendingIslandMap = 1, nil
    notifications.settleIslandExpeditionAcquisitions(1879)
    advance(.3)
    equal(notifications.acquisitionAttempts("mount:1212").attempts, 1, "loot-before-completion freezes the successful expedition")
    assert(chat[7]:find("Маунт 1212 #1", 1, true))

    character.islandExpeditionCompletions = 2
    notifications.settleIslandExpeditionAcquisitions(1813)
    receipt("You receive loot: |Hitem:163583|h[Craghorn Chasm-Leaper]|h.", 508)
    mounted[1176] = true
    event("NEW_MOUNT_ADDED", 1176)
    advance(.3)
    equal(notifications.acquisitionAttempts("mount:1176").attempts, 2, "completion-before-loot freezes the same combined counter")
    equal(brokerAwards[#brokerAwards].record, notifications.acquisitionAttempts("mount:1176"), "island awards keep the frozen total")
    assert(chat[8]:find("Маунт 1176 #2", 1, true))

    settings.chatMessages = true
    loaded[1501], mounted[1501] = true, false
    local giftLink = "|Hitem:187029|h[Mysterious Gift from Ve'nari]|h"
    giftCount = 2
    receipt("You receive item: " .. giftLink .. ".", 15011)
    receipt("You receive loot: " .. giftLink .. ".", 15012)
    receipt("You receive loot: |Hitem:94296|h[Cracked Primal Egg]|h.", 15013)
    receipt("You receive loot: |Hitem:173950|h[Rotting Mire Salvage]|h.", 15014)
    event("BAG_UPDATE_DELAYED")
    advance(.3)
    equal(#chat, 8, "receiving a gift, a mature egg or shared island salvage stays silent")
    equal(notifications.rawStageAttempts("mount:1501"), 0, "receiving the gift is not an opening")
    settings.chatMessageFormat = "{mount} #{attempts} ({probability})"
    event("LOOT_OPENED", true, true)
    giftCount = 1
    event("BAG_UPDATE_DELAYED")
    event("LOOT_CLOSED")
    event("BAG_UPDATE_DELAYED")
    advance(.3)
    equal(notifications.rawStageAttempts("mount:1501"), 1, "the gift was opened exactly once")
    assert(chat[9]:find("#1 (12,50%)", 1, true), "an unsuccessful gift reports its count and cumulative chance")
    equal(#chat, 9, "one gift opening produces one attempt message")
    settings.chatMessageFormat = "{mount} #{attempts}"
    receipt("You receive loot: |Hitem:163584|h[Twilight Avenger]|h.", 509)
    event("LOOT_OPENED", false, true)
    advance(.15)
    equal(notifications.acquisitionAttempts("mount:1175"), nil, "salvage receipt waits for verified consumption")
    salvageCount = 1
    event("BAG_UPDATE_DELAYED")
    event("LOOT_CLOSED")
    event("BAG_UPDATE_DELAYED")
    equal(notifications.rawStageAttempts("mount:1175"), 1, "the bag update and loot close count the same opening once")
    equal(notifications.acquisitionAttempts("mount:1175").attempts, 3, "salvage receipt freezes expeditions and the successful open")
    advance(.3)
    equal(#chat, 10, "successful salvage announces its frozen count before learning")
    mounted[1175] = true
    event("NEW_MOUNT_ADDED", 1175)
    advance(.3)
    assert(chat[10]:find("Маунт 1175 #3", 1, true), "reward chat reports the frozen combined total")

    event("LOOT_OPENED", false, true)
    salvageCount = 0
    event("LOOT_CLOSED")
    event("BAG_UPDATE_DELAYED")
    equal(notifications.islandExpeditionProgress({ id = 1175 }), 4, "salvage keeps counting after the mount is learned")
    equal(notifications.acquisitionAttempts("mount:1175").attempts, 3, "later farming does not change a frozen acquisition")
    equal(#chat, 10, "collected mounts stay out of routine attempt chat")
    print("PawAtlas island acquisition chat passed: both expedition orders, salvage deduplication and frozen totals")

    local function bossLoot(serial)
        corpse = "Creature-0-1-2-3-8202-00000000" .. serial
        event("LOOT_READY")
        event("LOOT_OPENED", false, false)
        event("LOOT_CLOSED")
    end
    event("ENCOUNTER_END", 8201, "Dungeon boss", 16, 20, 0)
    equal(notifications.rawStageAttempts("mount:8201"), 0, "failed encounters do not queue chat")
    event("ENCOUNTER_END", 8201, "Dungeon boss", 16, 20, 1)
    event("BOSS_KILL", 8201, "Dungeon boss")
    bossLoot(1)
    advance(.1)
    bossLoot(2)
    equal(notifications.rawStageAttempts("mount:8201"), 1, "staged encounter is saved once before ownership arrives")
    equal(notifications.rawStageAttempts("mount:8202"), 2, "different corpses save two staged attempts before ownership arrives")
    equal(bossCredits[8201], 1, "the staged encounter reaches the Broker exactly once")
    equal(bossCredits[8202], 2, "each staged boss corpse reaches the Broker exactly once")
    equal(#chat, 10, "unknown boss mount ownership defers chat")
    loaded[8201], loaded[8202], mounted[8201], mounted[8202] = true, true, false, false
    advance(1)
    equal(chat[11], "Dungeon reins #1", "a staged encounter announces without opening the catalog")
    equal(#chat, 11, "a cold staged item name still defers chat")
    npcItemReady = true
    event("ITEM_DATA_LOAD_RESULT", 8202, true)
    advance(2.3)
    equal(chat[12], "Rare reins #1", "first pending corpse keeps its own count")
    equal(chat[13], "Rare reins #2", "second pending corpse keeps its own count")
    equal(#chat, 13, "duplicate encounter and corpse events do not repeat chat")

    loaded[8202] = false
    bossLoot(3)
    loaded[8202], mounted[8202] = true, true
    advance(1)
    equal(notifications.rawStageAttempts("mount:8202"), 3, "a pending staged boss attempt remains saved after acquisition")
    equal(#chat, 13, "acquiring a staged mount suppresses its pending line")
    loaded[8202] = false
    bossLoot(4)
    settings.chatMessages = false
    advance(1)
    settings.chatMessages = true
    loaded[8202], mounted[8202] = true, false
    advance(20)
    equal(notifications.rawStageAttempts("mount:8202"), 4, "muting pending staged boss chat preserves the attempt")
    equal(#chat, 13, "reenabling attempt chat does not replay the canceled line")
    event("LOOT_OPENED", false, true)
    giftCount = 0
    event("BAG_UPDATE_DELAYED")
    advance(.4)
    receipt("You receive loot: |Hitem:186657|h[Soulbound Gloomcharger's Reins]|h.", 15015)
    event("LOOT_CLOSED")
    advance(.4)
    mounted[1501] = true
    event("NEW_MOUNT_ADDED", 1501)
    advance(.5)
    equal(notifications.acquisitionAttempts("mount:1501").attempts, 2, "the successful opening is included")
    equal(#chat, 14, "manual looting produces only the mount announcement for the successful gift")
    assert(chat[14]:find("Маунт 1501 #2", 1, true))
    loaded[2192], mounted[2192] = true, false
    character.stageAttempts["mount:2192"] = 15
    settings.chatMessages, settings.mountCollectionMessageFormat = false, nil
    corpse = "Creature-0-1-2-3-207802-0000000001"
    event("LOOT_READY", true)
    event("LOOT_OPENED", true, false)
    receipt("You receive loot: |Hitem:223315|h[Beledar's Spawn]|h.", 21921)
    event("LOOT_CLOSED")
    advance(.5)
    equal(chat[15], "PawAtlas: |T123:16:16:0:0|t Маунт 2192 получен! Попытка №16.", "Beledar's personal drop reports attempt 16 while unlearned")
    mounted[2192] = true
    event("NEW_MOUNT_ADDED", 2192)
    advance(.5)
    equal(#chat, 15, "learning Beledar's Spawn keeps the single loot announcement")
    equal(brokerAwards[#brokerAwards].record.attempts, 16, "the broker keeps the winning NPC roll after learning")
    print("PawAtlas staged boss chat passed: ownership and item retry, independent totals, event deduplication and opt-out")

    local rewardToast, tooltipOwner, openID, openFilter
    local canOpen = true
    local function noop() end
    local widget = {
        SetText = function(self, text) self.text = text end,
        GetCenter = function() return 400, 300 end,
        GetSize = function() return 800, 600 end,
        GetEffectiveScale = function() return 1 end,
        GetFrameLevel = function() return 0 end,
        GetHeight = function() return 116 end,
        GetLeft = function() return 0 end,
        GetBottom = function() return 0 end,
        SetScript = function(self, script, callback) self.scripts[script] = callback end,
        IsShown = function(self) return self.shown end,
        Show = function(self) self.shown = true end,
        Hide = function(self)
            self.shown = false
            if self.scripts.OnHide then self.scripts.OnHide(self) end
        end,
        StartMoving = function(self) self.moving = true end,
        StopMovingOrSizing = function(self) self.moving = false end,
    }
    local function createWidget()
        return setmetatable({ scripts = {} }, { __index = function(_, key)
            return widget[key] or (key:match("^[A-Z]") and noop)
        end })
    end
    widget.CreateTexture = createWidget
    env.UIParent = createWidget()
    env.UIParent.GetWidth = function() return 800 end
    env.UIParent.GetHeight = function() return 600 end
    env.CreateFrame = function(_, name)
        local instance = createWidget()
        if name == "MountAtlasRewardToast" then rewardToast = instance end
        return instance
    end
    env.GameTooltip = {
        SetOwner = function(_, owner) tooltipOwner = owner end,
        IsOwned = function(_, owner) return tooltipOwner == owner end,
        Show = noop,
        Hide = function() tooltipOwner = nil end,
    }
    notifications.ui.place = function(region) return region end
    notifications.ui.rewardFrame = noop
    notifications.ui.text = function()
        local label = createWidget()
        function label:SetText(value) widget.SetText(self, notifications.L(value)) end
        return label
    end
    notifications.ui.itemIcon = function() return createWidget(), nil, createWidget() end
    notifications.ui.muted = { .6, .6, .6 }
    notifications.openMountCard = function(id, _, filter)
        openID, openFilter = id, filter
        return canOpen
    end
    settings.rewardToast, settings.rewardSoundEnabled = true, false

    loaded[901], mounted[901] = true, true
    loaded[902], mounted[902] = true, true
    event("NEW_MOUNT_ADDED", 901)
    advance(.3)
    event("NEW_MOUNT_ADDED", 902)
    advance(.3)
    assert(rewardToast:IsShown())
    equal(rewardSounds, beforeReward + 1, "a visible toast respects muted sound")
    rewardToast.scripts.OnEnter(rewardToast)
    equal(tooltipOwner, nil, "hovering the reward does not open a tooltip")
    canOpen = false
    rewardToast.scripts.OnMouseUp(rewardToast, "LeftButton")
    equal(openID, 901, "left-click targets the newly learned mount")
    assert(rewardToast:IsShown(), "a missing card does not consume the current reward")
    canOpen = true
    rewardToast.scripts.OnMouseUp(rewardToast, "LeftButton")
    equal(tooltipOwner, nil, "opening the card clears the reward tooltip")
    equal(rewardToast.reward.mountID, 902, "opening a card advances to the next reward")
    rewardToast.scripts.OnMouseUp(rewardToast, "RightButton")
    equal(openID, 901, "right-click does not open the second reward")
    assert(not rewardToast:IsShown(), "right-click dismisses the last reward")

    do
        local oldItem, oldEnum = env.Item, env.Enum
        local oldInfo, oldCached = env.C_Item.GetItemInfoInstant, env.C_Item.IsItemDataCachedByID
        local oldMountFromItem = env.C_MountJournal.GetMountFromItem
        env.Enum = { ItemClass = { Miscellaneous = 15 }, ItemMiscellaneousSubclass = { Mount = 5 } }
        env.Item = { CreateFromItemID = function() error("the teaching item is already cached") end }
        env.C_Item.GetItemInfoInstant = function(item) return item, nil, nil, nil, nil, 15, 5 end
        env.C_Item.IsItemDataCachedByID = function() return true end
        env.C_MountJournal.GetMountFromItem = function(item) return item - 1000 end
        local function loot(id, line)
            loaded[id] = true
            receipt(("You receive loot: |Hitem:%d|h[Reins]|h."):format(1000 + id), line)
        end
        local function dismiss(id)
            assert(rewardToast:IsShown() and rewardToast.reward.mountID == id, "missing first-drop toast for mount " .. id)
            rewardToast.scripts.OnMouseUp(rewardToast, "RightButton")
            assert(not rewardToast:IsShown(), "only one toast for the personal loot receipt")
        end

        loot(903, 90301)
        loot(903, 90301)
        loot(903, 90302)
        advance(2)
        assert(not rewardToast:IsShown() and not account.mountLootNotifications[903], "wait for readable ownership")
        mounted[903] = false
        advance(2)
        dismiss(903)
        assert(account.mountLootNotifications[903], "the first drop survives reload before learning")
        mounted[903] = true
        event("NEW_MOUNT_ADDED", 903)
        advance(2)
        assert(not rewardToast:IsShown() and not account.mountLootNotifications[903], "learning consumes the saved award")

        loot(904, 90401)
        mounted[904] = true
        advance(2)
        assert(not rewardToast:IsShown() and not account.mountLootNotifications[904], "an already-owned drop stays silent")

        loot(905, 90501)
        mounted[905] = true
        event("NEW_MOUNT_ADDED", 905)
        advance(2)
        dismiss(905)
        assert(not account.mountLootNotifications[905], "learning before ownership resolves leaves no pending award")

        loot(906, 90601)
        advance(120)
        mounted[906] = false
        advance(2)
        assert(not rewardToast:IsShown() and not account.mountLootNotifications[906], "expired receipts stay silent")
        loot(906, 90602)
        advance(2)
        dismiss(906)

        loot(907, 90701)
        advance(29.8)
        event("NEW_MOUNT_ADDED", 907)
        advance(.7)
        mounted[907] = true
        advance(2)
        dismiss(907)
        assert(not account.mountLootNotifications[907], "late learning consumes the first-drop notification")

        loot(908, 90801)
        advance(10)
        event("NEW_MOUNT_ADDED", 908)
        advance(20)
        event("NEW_MOUNT_ADDED", 908)
        advance(12)
        mounted[908] = true
        advance(2)
        assert(not rewardToast:IsShown(), "duplicate learn events cannot extend the journal wait")
        env.Item, env.Enum = oldItem, oldEnum
        env.C_Item.GetItemInfoInstant, env.C_Item.IsItemDataCachedByID = oldInfo, oldCached
        env.C_MountJournal.GetMountFromItem = oldMountFromItem
    end

    notifications.mounts = { { id = 901, name = "Preview" } }
    notifications.setNotificationPositionUnlocked(true)
    rewardToast.scripts.OnEnter(rewardToast)
    equal(tooltipOwner, nil, "hovering the preview does not open a tooltip")
    rewardToast.scripts.OnDragStart(rewardToast)
    equal(rewardToast.moving, true, "preview can be dragged")
    rewardToast.scripts.OnDragStop(rewardToast)
    rewardToast.scripts.OnMouseUp(rewardToast, "LeftButton")
    assert(rewardToast:IsShown(), "releasing a drag keeps the preview visible")
    rewardToast.scripts.OnMouseUp(rewardToast, "RightButton")
    equal(openID, 901, "preview never opens a card")
    assert(not rewardToast:IsShown(), "right-click dismisses the preview")
    do
        settings.mountCollectionChat = false
        local chatBefore = #chat
        loaded[538], mounted[538] = true, true
        local originalMount = env.C_MountJournal.GetMountFromItem
        env.C_MountJournal.GetMountFromItem = function(item)
            if item == 94291 then return 538 end
            if item == 94292 then return 539 end
            return originalMount(item)
        end
        env.C_Item.GetItemIconByID = function(item) if item == 94295 then return 12345 end end
        receipt("Another player receives loot: " .. egg .. ".", 53802)
        receipt("You receive loot: |Hitem:94291|h[Red Raptor]|h.", 53803)
        receipt(bones .. "x3.", 53804)
        advance(.5)
        assert(not rewardToast:IsShown(), "other players, duplicate raptors and bulk materials never award a toast")
        local expected = notifications.rawStageAttempts("item:94295") + 1
        corpse = "Creature-0-1-2-3-69983-000000004"
        event("LOOT_READY", true)
        receipt("You receive loot: " .. egg .. ".", 53805)
        receipt("You receive loot: " .. egg .. ".", 53805)
        event("LOOT_CLOSED")
        corpse = nil
        advance(.5)
        equal(#chat, chatBefore, "item toasts are independent of collection chat")
        assert(rewardToast:IsShown())
        equal(rewardToast.heading.text, "Новый предмет для маунта", "the egg is not a learned mount")
        equal(rewardToast.name.text, "Primal Egg", "use the actual loot link label")
        equal(rewardToast.reward.icon, 12345, "use the egg icon")
        equal(rewardToast.attempts.text, ("Получен после %d попыток"):format(expected), "include the final drop")
        equal((account.mountLootNotifications or {})[539], nil, "an egg must not reserve the actual mount")
        rewardToast.scripts.OnMouseUp(rewardToast, "LeftButton")
        equal(openID, 539, "a shared egg starts on an uncollected color")
        equal(openFilter.name, "Primal Egg", "the search field names this egg")
        assert(openFilter.mounts[538] and openFilter.mounts[539] and openFilter.mounts[540],
            "a shared egg includes its collected and missing colors")
        equal(openFilter.mounts[16], nil, "a different egg stays outside this filter")
        assert(not rewardToast:IsShown(), "one shared egg yields one toast across duplicate events and colors")
        receipt("You receive loot: |Hitem:94292|h[Black Raptor]|h.", 53806)
        advance(.5)
        assert(rewardToast:IsShown())
        equal(rewardToast.heading.text, "Новый маунт в коллекции", "the mount keeps its own title after an egg")
        equal(rewardToast.reward.mountID, 539, "the new color receives its own award")
        openID = nil
        rewardToast.scripts.OnMouseUp(rewardToast, "LeftButton")
        equal(openID, 539, "the reins open their card while still in the bag")
        equal(openFilter, nil, "the reins open a single card")
        mounted[539] = true
        event("NEW_MOUNT_ADDED", 539)
        advance(.5)
        assert(not rewardToast:IsShown(), "learning the same drop does not replay it")
        mounted[540] = true
        receipt("You receive loot: " .. egg .. ".", 53807)
        advance(.5)
        assert(not rewardToast:IsShown(), "no item toast after collecting every possible color")
        loaded[16], mounted[16] = true, false
        character.stageAttempts["item:268730"] = 27
        receipt("You receive loot: |cnIQ3:|Hitem:268730|h[Nether-Warped Egg]|h|r.", 53808)
        advance(.5)
        assert(rewardToast:IsShown())
        equal(rewardToast.name.text, "Nether-Warped Egg", "the egg can also come from a treasure chest")
        equal(rewardToast.reward.attempts, nil, "a chest drop must not borrow the last fishing attempt")
        rewardToast.scripts.OnMouseUp(rewardToast, "LeftButton")
        equal(openID, 16, "a prerequisite with one reward opens that card")
        equal(openFilter, nil, "a single reward does not filter the catalog")
    end
    do
        setfenv(assert(loadfile("Core/WarbandPlan.lua")), env)("PawAtlas", notifications)
        notifications.refreshPlanSnapshot = nil
        local profile = { name = "Raid", plan = { ["9"] = true }, planOrder = { "9" } }
        account.plan, account.planOrder = { ["9"] = true }, { "9" }
        account.planProfiles = { version = 1, entries = { raid = profile }, order = { "raid" } }
        settings.mountCollectionChat, settings.chatMessages = true, false
        loaded[9], mounted[9], character.stageAttempts["mount:9"] = true, false, 5
        notifications.mountRewardItems = { [9] = { { item = 1009 } } }
        local imported = { attempts = 3, source = "rarity", item = 1009 }
        account.acquisitionAttempts["mount:9"] = imported
        local message, before = "You receive loot: |Hitem:1009|h[Raid reins]|h.", #chat
        local function encounter()
            advance(35)
            event("ENCOUNTER_END", 109, "Raid boss", 16, 20, 1)
        end
        local function award(attempt, count)
            advance(.5)
            equal(#chat, before + count, "one message per personal drop")
            equal(chat[#chat], "PawAtlas: |T123:16:16:0:0|t Маунт 9 получен! Попытка №" .. attempt .. ".", "latest raid drop in chat")
            assert(rewardToast:IsShown() and rewardToast.reward.mountID == 9)
            equal(rewardToast.reward.attempts, attempt, "latest raid drop on the toast")
            rewardToast.scripts.OnMouseUp(rewardToast, "LeftButton")
            assert(not rewardToast:IsShown(), "no duplicate queued toast")
        end
        encounter()
        receipt(message, 90001)
        equal(notifications.acquisitionAttempts("mount:9"), imported, "do not discard history before settlement")
        assert(brokerAwards[#brokerAwards].id ~= 9, "an imported success cannot be presented as a fresh drop")
        award(6, 1)
        equal(brokerAwards[#brokerAwards].record.attempts, 6, "a new personal win supersedes imported history")
        event("TRADE_CLOSED")
        event("BAG_UPDATE_DELAYED")
        receipt(message, 90001)
        receipt("You receive item: |Hitem:1009|h[Raid reins]|h.", 90002)
        advance(.5)
        assert(account.plan["9"] and profile.plan["9"], "trading away an unlearned drop keeps every plan")
        assert(not rewardToast:IsShown() and #chat == before + 1, "a replay or bag push is not a second win")
        encounter()
        advance(.5)
        equal(notifications.rawStageAttempts("mount:9"), 7, "the next eligible attempt still counts")
        encounter()
        local resolve = env.C_MountJournal.GetMountFromItem
        env.C_MountJournal.GetMountFromItem = function() return nil end
        loaded[9] = nil
        receipt(message, 90003)
        receipt(message, 90003)
        advance(.3)
        equal(notifications.acquisitionAttempts("mount:9").attempts, 6, "unknown ownership preserves the previous award")
        equal(#chat, before + 1, "wait for the journal before announcing a new drop")
        loaded[9] = true
        award(8, 2)
        env.C_MountJournal.GetMountFromItem = resolve
        assert(account.plan["9"] and profile.plan["9"], "a second drop still needs learning")

        -- Recreate the notification listener with only account data surviving.
        for _, handler in ipairs(handlers) do handler:UnregisterEvent("NEW_MOUNT_ADDED") end
        local create, listener = env.CreateFrame, setmetatable({ events = {} }, { __index = frame })
        env.CreateFrame = function() return listener end
        setfenv(assert(loadfile("UI/Notifications.lua")), env)("PawAtlas", notifications)
        env.CreateFrame = create
        listener.onEvent(listener, "PLAYER_LOGIN")
        mounted[9] = true
        listener.onEvent(listener, "NEW_MOUNT_ADDED", 9)
        listener.onEvent(listener, "NEW_MOUNT_ADDED", 9)
        advance(.5)
        assert(not account.plan["9"] and not profile.plan["9"], "learning completes every plan after reload")
        assert(not account.mountLootNotifications[9], "learning consumes the pending notification")
        encounter()
        receipt(message, 90004)
        advance(.5)
        equal(notifications.acquisitionAttempts("mount:9").attempts, 8, "learned success stays fixed")
        assert(not rewardToast:IsShown() and #chat == before + 2, "learning and learned duplicates stay silent")
    end
    do
        notifications.mountRewardItems = catalog.mountRewardItems
        for id in pairs(catalog.killStatistics) do
            local reward = catalog.attemptStages[id] and catalog.attemptStages[id].reward
            if reward and reward.item and not reward.historical and not reward.unverifiedEligibility then
                equal(notifications.mountDropID(reward.item), id, "resolve statistic loot before the journal loads " .. id)
            end
        end
        local count, before = 20, #chat
        notifications.savedStatisticAttempts = function() return count end
        settings.rewardToast, settings.chatMessages, settings.mountCollectionChat = false, false, true
        loaded[634], mounted[634] = true, false
        local link = "|cffa335ee|Hitem:116771::::::::90:::::::::|h[Solar Spirehawk]|h|r"
        receipt(env.LOOT_ITEM_PUSHED_SELF:format(link), 91001)
        event("BAG_UPDATE_DELAYED")
        event("SHOW_LOOT_TOAST", "item", link, 1, nil, nil, true)
        advance(1)
        equal(notifications.acquisitionAttempts("mount:634"), nil, "direct loot cannot freeze yesterday's statistic")
        count = 21
        notifications.notifyKillStatistic(634)
        advance(.5)
        equal(chat[before + 1], "PawAtlas: |T123:16:16:0:0|t Маунт 634 получен! Попытка №21.", "award before learning with attempt chat off")
        receipt(env.LOOT_ITEM_SELF:format(link), 91002)
        mounted[634] = true
        event("NEW_MOUNT_ADDED", 634)
        advance(.5)
        equal(#chat, before + 1, "push, personal toast, regular loot and learning settle one roll")
        equal(notifications.acquisitionAttempts("mount:634").attempts, 21, "the winning attempt stays frozen")
        equal(brokerAwards[#brokerAwards].record, notifications.acquisitionAttempts("mount:634"), "delayed statistics identify the successful roll")

        loaded[533], mounted[533] = true, false
        local reins = "|Hitem:" .. catalog.attemptStages[533].reward.item .. "|h[Reins]|h"
        notifications.notifyKillStatistic(533)
        count = 22
        receipt("Another player receives loot: " .. reins .. ".", 91003)
        event("SHOW_LOOT_TOAST", "item", reins, 1, nil, nil, false)
        advance(.5)
        equal(#chat, before + 1, "another player's reward cannot claim our kill")
        local activePrompt = {}
        notifications.pendingBonusRoll = function(id) if id == 533 then return activePrompt end end
        event("SHOW_LOOT_TOAST", "item", reins, 1, nil, nil, true)
        receipt(env.LOOT_ITEM_SELF:format(reins), 91004)
        advance(.5)
        equal(chat[before + 2], "PawAtlas: |T123:16:16:0:0|t Маунт 533 получен! Попытка №21.", "ordinary loot during a bonus roll keeps the base count")

        local function bossItem(id)
            return "|Hitem:" .. catalog.attemptStages[id].reward.item .. "|h[Mount]|h"
        end
        loaded[542], mounted[542] = true, true
        notifications.notifyKillStatistic(542)
        receipt(env.LOOT_ITEM_PUSHED_SELF:format(bossItem(542)), 91005)
        equal(notifications.acquisitionAttempts("mount:542"), nil, "a known mount without saved history is not a first win")

        loaded[515], mounted[515] = true, false
        notifications.notifyKillStatistic(515)
        local bonus = {}
        notifications.pendingBonusRoll = function(id) if id == 515 then return bonus end end
        event("SHOW_LOOT_TOAST", "item", bossItem(515), 1, nil, nil, true)
        receipt(env.LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE:format(bossItem(515), 1), 91006)
        equal(notifications.acquisitionAttempts("mount:515"), nil, "bonus receipt must not use the base kill")
        count = 23
        notifications.notifyKillStatistic(515, false, bonus, "item")
        equal(notifications.acquisitionAttempts("mount:515").attempts, 23, "the winning bonus roll uses its own number")

        loaded[473], mounted[473] = true, false
        notifications.notifyKillStatistic(473, false, {}, "item")
        count = 24
        notifications.notifyKillStatistic(473)
        event("SHOW_LOOT_TOAST", "item", bossItem(473), 1, nil, nil, true)
        equal(notifications.acquisitionAttempts("mount:473"), nil, "the toast alone cannot distinguish the two rolls")
        receipt(env.LOOT_ITEM_BONUS_ROLL_SELF_MULTIPLE:format(bossItem(473), 1), 91009)
        equal(notifications.acquisitionAttempts("mount:473").attempts, 23, "late base statistics cannot replace a bonus award")

        loaded[1040], mounted[1040] = true, false
        local pair = {}
        notifications.pendingBossReward = function(id) if id == 1040 then return pair end end
        receipt(env.LOOT_ITEM_SELF:format(bossItem(1040)), 91007)
        notifications.cancelBossRewardAcquisition(1040)
        notifications.notifyKillStatistic(1040, true)
        equal(notifications.acquisitionAttempts("mount:1040"), nil, "a wiped pull cannot claim another chest")
        pair = {}
        receipt(env.LOOT_ITEM_SELF:format(bossItem(1040)), 91008)
        notifications.settleBossRewardAcquisition(1040, {})
        notifications.notifyKillStatistic(1040, true)
        equal(notifications.acquisitionAttempts("mount:1040"), nil, "only the bound chest can release the receipt")
        notifications.settleBossRewardAcquisition(1040, pair)
        count = 25
        notifications.notifyKillStatistic(1040, true)
        equal(notifications.acquisitionAttempts("mount:1040").attempts, 25, "the matched chest supplies its own total")

        loaded[69], mounted[69] = true, false
        receipt(env.LOOT_ITEM_PUSHED_SELF:format(bossItem(69)), 91010)
        advance(22)
        notifications.notifyKillStatistic(69)
        assert(not notifications.acquisitionAttempts("mount:69") and not account.mountLootNotifications[69],
            "an unconfirmed push cannot reserve a toast or claim a later kill")
    end
    print("PawAtlas collection toast passed: card target, silent hover, queue, and preview dragging")
end

do
    local id = 533
    local mount = { id = id, journalOnly = true, name = statisticCatalog.englishNames[id] }
    local statisticID = statisticCatalog.killStatistics[id][1]
    local sample, ownership, resolved = 18, nil, nil
    local reads, lookups, chat, timers, handlers = 0, 0, {}, {}, {}
    local account = {
        settings = { chatMessageFormat = "{mount} #{attempts} ({probability})" },
        characters = { alt = { statistics = { [id] = 5 } } },
        rarityImport = { entries = { [id] = { total = 40 } } },
    }
    local env = setmetatable({ MountAtlasAccountDB = account, MountAtlasDB = {} }, { __index = _G })
    env.GetStatistic = function(key)
        equal(key, statisticID, "only the selected boss's statistic is read")
        reads = reads + 1
        return tostring(sample)
    end
    env.C_MountJournal = { GetMountInfoByID = function(key)
        equal(key, id, "only the selected boss mount's ownership is read")
        return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, ownership
    end }
    env.C_Timer = { After = function(delay, callback)
        equal(delay, 1, "a cold statistic notification only schedules its first retry")
        timers[#timers + 1] = callback
    end }
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) chat[#chat + 1] = message end }
    local probe = {
        mounts = {}, attemptStages = { [id] = statisticCatalog.attemptStages[id] },
        lootItems = { [id] = statisticCatalog.lootItems[id] }, killStatistics = { [id] = { statisticID } },
        addTranslations = function() end, getLocale = function() return "enUS" end,
        L = function(message) return message end,
        RegisterEvent = function(_, event, handler) handlers[event] = handler end,
        mountByID = function() return resolved end,
        resolveJournalMount = function(key)
            equal(key, id, "the retry only resolves the selected journal entry")
            lookups, resolved = lookups + 1, mount
            return resolved
        end,
    }
    for _, path in ipairs({ "Core/Tracking.lua", "Core/AttemptStages.lua", "Core/RarityImport.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", probe)
    end
    probe.initializeTracking()
    probe.initializeAttemptStages()
    handlers.PLAYER_REGEN_DISABLED("PLAYER_REGEN_DISABLED")
    sample = 19
    equal(probe.rawKills(mount), 24, "first rise includes the other character's saved total")
    equal(probe.rawKills(mount), 24, "an unchanged rescan retains the saved total")
    sample = 20
    equal(probe.rawKills(mount), 25, "second rise is also saved before loading the journal")
    equal(lookups, 0, "updating a statistic does not load the mount journal")
    equal(#chat, 0, "unknown ownership suppresses premature chat")
    equal(#timers, 2, "two rises queue separate messages while their duplicate scans queue none")
    equal(reads, 4, "saving and scheduling do not recursively sample the statistic")
    local readsBeforeRetry = reads
    ownership = false
    for _, retry in ipairs(timers) do retry() end
    equal(chat[1], "Cobalt Primordial Direhorn #41 (33.77%)", "first line retains the imported count and its probability")
    equal(chat[2], "Cobalt Primordial Direhorn #42 (34.43%)", "second line retains its own count and probability")
    equal(reads, readsBeforeRetry, "delivery does not resample the statistic")
    equal(#chat, 2, "each rise announces once")
    equal(lookups, 1, "both lines reuse the selected journal mount")
    equal(account.rarityImport.entries[id].deltaByGUID[player], 2, "each confirmed rise credits the import once")

    ownership, sample = nil, 21
    equal(probe.rawKills(mount), 26, "a later statistic rise is still saved")
    probe.resetAttemptStageSession()
    ownership = false
    timers[3]()
    equal(#chat, 2, "reset invalidates pending statistic chat")
    print("PawAtlas statistic chat passed: independent delayed totals, imported history, deduplication and reset")
end

do
    local worldBosses = { [473] = 870, [515] = 870, [533] = 870, [542] = 1064, [634] = 1116 }
    local rollSpells = { [473] = 132205, [515] = 132206, [533] = 137554, [542] = 136381 }
    for id, map in pairs(worldBosses) do
        local currentMap = map
        local stat = statisticCatalog.killStatistics[id][1]
        local source = statisticCatalog.killStatisticSources[stat][1]
        local mount = { id = id, name = statisticCatalog.englishNames[id], journalOnly = true }
        local time, sample, credits, imported, loot = 1000, "--", 0, 0, false
        local chat, timers, handlers = {}, {}, {}
        local account = { settings = { chatMessageFormat = "{mount} #{attempts}" } }
        local env = setmetatable({ MountAtlasAccountDB = account, MountAtlasDB = {} }, { __index = _G })
        env.GetTime = function() return time end
        env.GetInstanceInfo = function() return "World", "none", 0, nil, nil, nil, nil, currentMap end
        env.GetStatistic = function(key)
            equal(key, stat, "read targeted world boss statistic")
            return sample
        end
        local promptSpell, coin = rollSpells[id], id <= 515 and 697 or 752
        local pendingPrompts
        env.GetSpellConfirmationPromptsInfo = function() return pendingPrompts end
        env.BONUS_ROLL_REQUIRED_CURRENCY = 697
        env.BonusRollFrame = { CurrentCountFrame = {}, shown = true, IsShown = function(self) return self.shown end }
        env.C_MountJournal = { GetMountInfoByID = function(key)
            equal(key, id, "read targeted world boss mount ownership")
            return mount.name, nil, nil, nil, nil, nil, nil, nil, nil, nil, false
        end }
        local guid = "Creature-0-1-2-3-" .. source.npc .. "-00001"
        env.GetNumLootItems = function() return loot and 1 or 0 end
        env.GetLootSourceInfo = function() return guid, 1 end
        env.C_Timer = { After = function(delay, callback)
            timers[#timers + 1] = { time + delay, callback }
        end }
        local function advance(seconds)
            local untilTime = time + seconds
            while #timers > 0 do
                table.sort(timers, function(a, b) return a[1] < b[1] end)
                if timers[1][1] > untilTime then break end
                local timer = table.remove(timers, 1)
                time = timer[1]
                timer[2]()
            end
            time = untilTime
        end
        env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) chat[#chat + 1] = message end }
        local probe = {
            mounts = {}, lootByNPC = {}, killStatistics = { [id] = { stat } },
            killStatisticSources = { [stat] = { source } },
            bonusRollSources = statisticCatalog.bonusRollSources,
            worldBossLocks = { [id] = { frequency = "weekly" } },
            attemptStages = { [id] = statisticCatalog.attemptStages[id] },
            lootItems = { [id] = statisticCatalog.lootItems[id] },
            addTranslations = function() end, getLocale = function() return "enUS" end,
            L = function(message) return message end,
            RegisterEvent = function(_, event, handler) handlers[event] = handler end,
            resolveJournalMount = function(key)
                equal(key, id, "resolve a world boss mount without the catalog")
                return mount
            end,
            recordBrokerAttempt = function(key)
                if key == id or type(key) == "table" and key[id] then credits = credits + 1 end
            end,
            recordImportedStatistic = function(key, _, delta)
                equal(key, id, "world boss import target")
                imported = imported + delta
            end,
        }
        local boss = { id = source.npc, event = "kill", mountID = id }
        local weeklyVictory
        function probe.recordPlanBossVictory(mountID) weeklyVictory = mountID end
        function probe.huntTarget(npc) if npc == source.npc then return boss end end
        for _, path in ipairs({ "Core/Tracking.lua", "Core/AttemptStages.lua", "Core/HuntJournal.lua" }) do
            setfenv(assert(loadfile(path)), env)("PawAtlas", probe)
        end
        probe.initializeTracking()
        probe.initializeAttemptStages()
        local function signal(event, ...)
            assert(handlers[event], "missing tracking event " .. event)(event, ...)
        end
        signal("PLAYER_ENTERING_WORLD")
        sample = "7"
        advance(2)
        equal(#chat, 0, "late login history remains silent " .. id)
        sample = "8"
        signal("CRITERIA_UPDATE")
        advance(.5)
        equal(probe.savedStatisticAttempts(id), 8, "a cold statistic rise is saved " .. id)
        equal(#chat, 0, "a cold rise alone cannot announce a kill " .. id)
        equal(#probe.huntEntries(), 0, "statistics do not backfill the hunt log")
        local oldCorpse = "Creature-0-1-2-3-" .. source.npc .. "-00000"
        env.UnitGUID = function(unit) if unit == "target" then return oldCorpse end return UnitGUID(unit) end
        env.UnitIsDead = function(unit) return unit == "target" end
        signal("UNIT_DIED", guid)
        signal("BOSS_KILL", 999999)
        equal(#probe.huntEntries(), 0, "a nearby corpse or an unrelated encounter is insufficient")
        signal("BOSS_KILL", source.encounter)
        advance(2)
        equal(probe.huntEntries()[1].spawn, guid, "world boss victory ignores the old selected corpse " .. id)
        equal(weeklyVictory, nil, "BOSS_KILL and a nearby death alone do not close the weekly planner")
        signal("ENCOUNTER_END", source.encounter, nil, 0, 1, 1, { { creatureID = source.npc } })
        equal(weeklyVictory, id, "confirmed encounter marks the correct world boss " .. id)
        equal(#probe.huntEntries(), 1, "duplicate encounter events identify the same corpse")
        env.UnitGUID, env.UnitIsDead = nil, nil
        loot = true
        signal("LOOT_READY")
        signal("LOOT_OPENED", true, false)
        advance(2)
        equal(chat[1], mount.name .. " #8", "victory confirms the recent numeric rise " .. id)
        equal(credits, 1, "duplicates give one Broker credit " .. id)
        equal(imported, 1, "duplicates give one imported delta " .. id)
        advance(25)

        loot = false
        signal("LOOT_READY")
        loot = true
        guid = "Creature-0-1-2-3-" .. source.npc .. "-00002"
        currentMap = nil
        signal("LOOT_READY")
        currentMap = map
        signal("LOOT_OPENED", true, false)
        advance(6)
        equal(#chat, 1, "the loot event alone cannot confirm a second attempt " .. id)
        sample = "9"
        advance(16)
        equal(probe.savedStatisticAttempts(id), 9, "late statistic reaches the same character snapshot " .. id)
        equal(chat[2], mount.name .. " #9", "late statistic is announced without a catalog " .. id)
        equal(#chat, 2, "duplicate rescans do not replay old attempts " .. id)
        equal(credits, 2, "both attempts reach the Broker " .. id)
        equal(imported, 2, "both attempts contribute once to imported history " .. id)

        signal("LOOT_OPENED", true, false)
        sample = "10"
        signal("CRITERIA_UPDATE")
        advance(2)
        equal(probe.savedStatisticAttempts(id), 10, "a later statistic remains visible " .. id)
        equal(#chat, 2, "a previously counted corpse cannot confirm another rise " .. id)

        sample = "--"
        probe.clearAttemptStatistics()
        signal("PARTY_KILL", player, "Creature-0-1-2-3-" .. source.npc .. "-00003")
        advance(6)
        equal(#chat, 2, "the first victory waits for a readable count " .. id)
        sample = "1"
        advance(16)
        equal(chat[3], mount.name .. " #1", "a first kill announces after a delayed first statistic " .. id)
        equal(credits, 3, "the first kill credits Broker once " .. id)
        equal(imported, 3, "the first kill adds one imported delta " .. id)
        if promptSpell then
            local function prompt(spell, currency)
                env.BonusRollFrame.spellID = spell
                env.BonusRollFrame.CurrentCountFrame.currencyID = currency == 0 and env.BONUS_ROLL_REQUIRED_CURRENCY or currency
                signal("SPELL_CONFIRMATION_PROMPT", spell, 1, nil, 180, currency, 1)
            end
            local function result(kind, secondary)
                signal("BONUS_ROLL_RESULT", kind or "money", "", 1, 0, 0, true, nil, secondary == true)
            end

            -- The boss prompt can arrive before the statistic updates.
            signal("BOSS_KILL", source.encounter)
            prompt(promptSpell, id == 515 and 0 or coin)
            signal("BONUS_ROLL_STARTED")
            signal("BONUS_ROLL_STARTED")
            signal("SPELL_CONFIRMATION_TIMEOUT", promptSpell, 1)
            result("item", true)
            equal(#chat, 3, "secondary result does not complete the roll " .. id)
            result()
            result()
            signal("BONUS_ROLL_STARTED")
            result()
            equal(chat[4], mount.name .. " #2", "gold counts as one bonus attempt " .. id)
            equal(#chat, 4, "repeated bonus events do not add attempts " .. id)
            equal(account.characters[player].statistics[id], 1, "bonus does not change the base statistic " .. id)
            sample = "2"
            advance(3)
            equal(chat[5], mount.name .. " #3", "late base attempt follows the bonus attempt " .. id)
            equal(probe.kills(mount), 3, "base and bonus attempts share the account total " .. id)
            local rate, cumulative, attempts = probe.dropProbability(mount)
            equal(attempts, 3, "the probability uses the combined total " .. id)
            assert(math.abs(cumulative - (1 - (1 - rate) ^ 3)) < 1e-12)
            equal(imported, 5, "base and bonus add one imported delta each " .. id)
            equal(credits, 5, "base and bonus both credit Broker " .. id)

            advance(180)
            sample = "3"
            signal("BOSS_KILL", source.encounter)
            advance(3)
            equal(chat[6], mount.name .. " #4", "base attempt can arrive first " .. id)
            prompt(promptSpell, coin)
            env.BonusRollFrame.spellID = promptSpell + 1
            signal("BONUS_ROLL_STARTED")
            result()
            env.BonusRollFrame.spellID = promptSpell
            result()
            equal(#chat, 6, "another boss and unstarted prompts cannot count " .. id)
            env.BonusRollFrame.shown = false
            signal("BONUS_ROLL_STARTED")
            result()
            equal(#chat, 6, "an unrelated start cannot use a hidden stale frame " .. id)
            env.BonusRollFrame.shown = true
            signal("BONUS_ROLL_STARTED")
            signal("BONUS_ROLL_FAILED")
            result()
            equal(#chat, 6, "a failed roll cannot count " .. id)
            prompt(promptSpell, coin)
            signal("SPELL_CONFIRMATION_TIMEOUT", promptSpell, 1)
            signal("BONUS_ROLL_STARTED")
            result()
            prompt(promptSpell, coin + 1)
            signal("BONUS_ROLL_STARTED")
            result()
            equal(#chat, 6, "expired and wrong-currency prompts cannot count " .. id)
            prompt(promptSpell, coin)
            signal("BONUS_ROLL_STARTED")
            result("item")
            equal(chat[7], mount.name .. " #5", "a completed roll counts after the base attempt " .. id)

            advance(180)
            prompt(promptSpell, coin)
            signal("BONUS_ROLL_STARTED")
            result()
            equal(chat[8], mount.name .. " #6", "a confirmed roll can be used without a new base attempt " .. id)
            equal(account.characters[player].bonusRolls[id], 3, "only confirmed bonus history is stored " .. id)

            setfenv(assert(loadfile("Core/RarityImport.lua")), env)("PawAtlas", probe)
            account.rarityImport = { entries = { [id] = { total = 100 } } }
            advance(180)
            prompt(promptSpell, coin)
            signal("BONUS_ROLL_STARTED")
            result()
            equal(chat[9], mount.name .. " #101", "a new roll adds once above the Rarity import floor " .. id)
            equal(probe.rawKills(mount), 7, "Rarity history stays separate from local and Blizzard counts " .. id)
            equal(probe.kills(mount), 101, "Rarity history and the new roll reach the displayed total " .. id)

            advance(180)
            prompt(promptSpell, coin)
            signal("BONUS_ROLL_STARTED")
            probe.clearAttemptStatistics()
            result()
            equal(probe.kills(mount), 3, "reset preserves the Blizzard history and clears local bonus history " .. id)
            equal(#chat, 9, "result arriving after reset cannot count " .. id)

            pendingPrompts = { { spellID = promptSpell, confirmType = 1, duration = 1,
                currencyID = coin, currencyCost = 1 } }
            signal("PLAYER_ENTERING_WORLD", false, true)
            signal("BONUS_ROLL_STARTED")
            advance(2)
            pendingPrompts = nil
            signal("PLAYER_ENTERING_WORLD", false, false)
            result()
            result()
            equal(chat[10], mount.name .. " #4", "a restored offer can finish after an in-session zone transition " .. id)
            equal(#chat, 10, "zone changes do not allow a duplicate result " .. id)
        end
    end
    print("PawAtlas world boss attempts passed: five bosses, cold journal, both bonus orders and duplicate events")
end

do
    local id = 473
    local stat = statisticCatalog.killStatistics[id][1]
    local source = statisticCatalog.killStatisticSources[stat][1]
    local guid = "Creature-0-1-2-3-" .. source.npc .. "-00001"
    local function verify(first, interruption, expected, lateSample, coldSample)
        local time, sample = 1000, "7"
        local handlers, timers, credits, notices, imported = {}, {}, 0, 0, 0
        local account, character = {}, {}
        local env = setmetatable({ MountAtlasAccountDB = account, MountAtlasDB = character }, { __index = _G })
        env.GetTime = function() return time end
        env.GetServerTime = function() return math.floor(1700000000 + time) end
        env.GetStatistic = function() return sample end
        env.GetInstanceInfo = function() return "World", "none", 0, nil, nil, nil, nil, source.map end
        env.GetNumLootItems = function() return 1 end
        env.GetLootSourceInfo = function() return guid, 1 end
        env.C_Timer = { After = function(delay, callback) timers[#timers + 1] = { time + delay, callback } end }
        local function advance(seconds)
            local untilTime = time + seconds
            while #timers > 0 do
                table.sort(timers, function(a, b) return a[1] < b[1] end)
                if timers[1][1] > untilTime then break end
                local timer = table.remove(timers, 1)
                time = timer[1]
                timer[2]()
            end
            time = untilTime
        end
        local function signal(event, ...)
            handlers[event](event, ...)
        end
        local function boot(reloading)
            local probe = {
                mounts = {}, lootByNPC = {}, killStatistics = { [id] = { stat } },
                killStatisticSources = { [stat] = { source } },
                worldBossLocks = { [id] = { frequency = "weekly" } },
                RegisterEvent = function(_, event, handler) handlers[event] = handler end,
                recordBrokerAttempt = function() credits = credits + 1 end,
                notifyKillStatistic = function() notices = notices + 1 end,
                recordImportedStatistic = function(_, _, delta) imported = imported + delta end,
            }
            setfenv(assert(loadfile("Core/Tracking.lua")), env)("PawAtlas", probe)
            probe.initializeTracking()
            signal("PLAYER_ENTERING_WORLD", not reloading, reloading)
            return probe
        end
        local function victory()
            signal("ENCOUNTER_END", source.encounter, nil, 0, 1, 1, { { creatureID = source.npc } })
            signal("LOOT_READY")
            signal("LOOT_OPENED", true, false)
        end
        local function rise()
            sample = lateSample or "8"
            signal("CRITERIA_UPDATE")
        end
        local probe = boot(false)
        advance(25)
        if first == "victory" then victory() else rise() end
        advance(1)
        if interruption == "reset" then probe.clearAttemptStatistics() end
        signal("PLAYER_LOGOUT")
        handlers, timers = {}, {}
        time = time + (interruption == "expired" and 25 or 1)
        if coldSample then sample = coldSample end
        probe = boot(interruption ~= "login")
        if first == "victory" then rise() else victory() end
        if coldSample then
            advance(1)
            equal(credits, 0, "a stale count cannot confirm the pending rise")
            rise()
        end
        advance(2)
        equal(probe.savedStatisticAttempts(id), tonumber(sample), first .. " keeps the native lifetime total")
        equal(credits, expected, first .. " Broker credits after " .. interruption)
        equal(notices, expected, first .. " notifications after " .. interruption)
        equal(imported, expected, first .. " imported attempts after " .. interruption)
        if expected > 0 then victory() else signal("LOOT_OPENED", true, false) end
        signal("CRITERIA_UPDATE")
        advance(23)
        equal(credits, expected, first .. " repeated events cannot recount the same rise")
        equal(notices, expected, first .. " repeated events cannot replay chat")
        equal(imported, expected, first .. " repeated events cannot duplicate the import")
    end
    verify("victory", "reload", 1)
    verify("rise", "reload", 1)
    verify("rise", "reload", 1, nil, "0")
    verify("rise", "reload", 1, nil, "7")
    verify("victory", "expired", 0)
    verify("rise", "expired", 0)
    verify("rise", "reset", 0)
    verify("victory", "login", 0)
    verify("victory", "reload", 0, "10")
    print("PawAtlas world boss reload passed: both event orders, repeated events, expiry, reset and cold history")
end

do
    local catalog = withLocale({})
    for _, path in ipairs({ "Data/Rares.lua", "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua" }) do
        assert(loadfile(path))("PawAtlas", catalog)
    end
    local character = { islandExpeditionCompletions = 2 }
    local settings = { chatMessageFormat = "{mount} #{attempts}" }
    local map, fishing, bagCount, clock, bagReads = 1970, true, 2, 100, 0
    local ownership, messages, timers = {}, {}, {}
    -- Exercise the real container index, but only these three cards can emit chat.
    for id in pairs(catalog.attemptStages) do
        if id ~= 982 and id ~= 1434 and id ~= 1212 then ownership[id] = true end
    end
    local callback, containerHook, nameHook, cursorItem
    local registered = {}
    local env = setmetatable({ MountAtlasAccountDB = { characters = { player = character }, settings = settings } },
        { __index = _G })
    env.CreateFrame = function()
        return { RegisterEvent = function(_, name) registered[name] = true end, RegisterUnitEvent = function() end,
            SetScript = function(_, _, handler) callback = handler end }
    end
    env.GetTime = function() return clock end
    env.GetServerTime = env.GetTime
    env.GetNumLootItems = function() return 1 end
    env.GetLootSourceInfo = function() end
    env.IsFishingLoot = function() return fishing end
    env.C_Map = { GetBestMapForUnit = function() return map end }
    env.C_MountJournal = {
        GetMountInfoByID = function(id) return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, ownership[id] end,
    }
    local salvageItem, salvageSpell = 173989, nil
    local countReads = 0
    env.C_Item = {
        GetItemCount = function(item)
            countReads = countReads + 1
            if item == salvageItem then
                bagReads = bagReads + 1
                return bagCount
            end
            return 0
        end,
        GetItemSpell = function(item) if item == salvageItem then return "Open Salvage", salvageSpell end end,
    }
    env.GetCursorInfo = function() if cursorItem then return "item", cursorItem end end
    env.C_Container = {
        UseContainerItem = function() end,
        GetContainerItemID = function() return salvageItem end,
    }
    env.UseItemByName = function() end
    env.hooksecurefunc = function(owner, name, hook)
        if owner == env.C_Container and name == "UseContainerItem" then containerHook = hook
        elseif owner == "UseItemByName" then nameHook = name end
    end
    local settleTimers = {}
    env.C_Timer = { After = function(delay, fn)
        local queue = delay == .2 and settleTimers or timers
        queue[#queue + 1] = fn
    end }
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) messages[#messages + 1] = message end }
    local probe = { mounts = {}, killStatistics = {},
        attemptStages = catalog.attemptStages,
        islandSalvageMounts = { [1212] = catalog.islandSalvageMounts[1212] },
        dataName = function(data) return data.englishName end,
        currentAttemptCharacter = function() return character end,
        isCharacterSuppressed = function() return false end,
        getLocale = function() return "enUS" end,
        addTranslations = function() end, L = function(value) return value end }
    setfenv(assert(loadfile("Core/AttemptStages.lua")), env)("PawAtlas", probe)
    probe.initializeAttemptStages()
    local function event(name, ...) callback(nil, name, ...) end
    local function settle()
        while #settleTimers > 0 do table.remove(settleTimers, 1)() end
    end
    local function catch()
        event("LOOT_READY", true)
        event("LOOT_OPENED", true, false)
        event("LOOT_CLOSED")
        settle()
    end
    local function drainTimers()
        settle()
        local calls = 0
        while #timers > 0 and calls < 20 do
            calls = calls + 1
            table.remove(timers, 1)()
        end
        equal(#timers, 0, "attempt retries drain in finite time")
        return calls
    end

    event("PLAYER_ENTERING_WORLD")
    map = 100
    catch()
    equal(probe.rawStageAttempts("item:187662"), 0, "Strange Goop requires Zereth Mortis")
    map = 1970
    catch()
    equal(#messages, 0, "unknown ownership defers fishing chat")
    ownership[1434] = false
    catch()
    equal(probe.rawStageAttempts("item:187662"), 2, "two catches save before ownership without double-counting both loot events")
    equal(#messages, 0, "a newly resolved stage cannot overtake its pending first message")
    map, ownership[982] = 885, false
    catch()
    equal(messages[1], "Pond Nettle #1", "another stage does not wait for the pending fishing message")
    map = 1970
    drainTimers()
    equal(messages[2], "Strange Goop #1", "the first delayed fishing line keeps its own attempt")
    equal(messages[3], "Strange Goop #2", "the second delayed fishing line keeps its own attempt")

    ownership[1434] = nil
    catch()
    equal(drainTimers(), 4, "unavailable ownership exhausts the retry window")
    catch()
    ownership[1434] = true
    drainTimers()
    ownership[1434] = nil
    catch()
    settings.chatMessages = false
    drainTimers()
    settings.chatMessages = true
    catch()
    probe.resetAttemptStageSession()
    ownership[1434] = false
    drainTimers()
    equal(#messages, 3, "acquisition, muting and session reset cancel pending fishing lines")
    equal(probe.rawStageAttempts("item:187662"), 6, "canceled fishing lines leave every catch in saved history")

    fishing = false
    for remaining = 1, 0, -1 do
        event("LOOT_OPENED", false, true)
        bagCount = remaining
        event("BAG_UPDATE_DELAYED")
        event("LOOT_CLOSED")
    end
    equal(probe.rawStageAttempts("mount:1212"), 2, "verified Jorundall Salvage consumes two bags")
    equal(probe.islandExpeditionProgress({ id = 1212 }), 4, "expedition completions and bags share a displayed total")
    local _, islandBar, islandRate = probe.islandExpeditionProgress({ id = 1212 })
    local sortRate, sortBar = probe.catalogDropChances({ id = 1212 })
    equal(sortRate, islandRate, "catalog uses the island's common per-attempt rate")
    equal(sortBar, islandBar, "catalog uses the same expedition and salvage bar")
    equal(#messages, 3, "unknown ownership defers salvage chat")
    ownership[1212] = false
    drainTimers()
    equal(messages[4], "Island Thunderscale #3", "first delayed bag line freezes its own expedition total")
    equal(messages[5], "Island Thunderscale #4", "second delayed bag line freezes its own expedition total")
    equal(#messages, 5, "late ownership does not duplicate any attempt line")

    local function resetSalvage()
        bagCount, messages = 2, {}
        character.stageAttempts["mount:1212"], character.islandExpeditionCompletions = nil, 0
        probe.resetAttemptStageSession()
    end
    local function castSalvage(guid)
        event("UNIT_SPELLCAST_SUCCEEDED", "player", guid, salvageSpell)
    end
    local function confirmSalvage(remaining)
        bagCount = remaining
        event("BAG_UPDATE_DELAYED")
        event("BAG_UPDATE_DELAYED")
        event("LOOT_CLOSED")
        event("LOOT_CLOSED")
        drainTimers()
    end
    local function checkSalvage(count, scenario)
        equal(probe.rawStageAttempts("mount:1212"), count, scenario)
        equal(#messages, count, scenario .. " chat lines")
        for attempt = 1, count do
            equal(messages[attempt], "Island Thunderscale #" .. attempt, scenario .. " attempt order")
        end
    end

    settings.chatMessages = true
    resetSalvage()
    containerHook(0, 1)
    containerHook(0, 1)
    bagCount = 0
    event("BAG_UPDATE_DELAYED")
    drainTimers()
    checkSalvage(2, "two opens can share one bag update without a loot window")
    local readsAfterConfirm = bagReads
    event("LOOT_CLOSED")
    event("LOOT_CLOSED")
    equal(bagReads, readsAfterConfirm, "confirmed uses do not force another bag read on duplicate close")
    drainTimers()
    checkSalvage(2, "late close cannot add a line after auto-loot already announced both opens")

    do
        assert(registered.BAG_UPDATE and registered.BAG_UPDATE_DELAYED, "track changed bags until the delayed update")
        resetSalvage()
        bagCount, countReads = 0, 0
        event("BAG_UPDATE_DELAYED")
        local fullReads, slotReads = countReads, 0
        local restricted, slotItem, slots, free = {}, nil, 20, 20
        env.NUM_TOTAL_BAG_FRAMES = 5
        env.issecretvalue = function(value) return value == restricted end
        env.C_Container.GetContainerNumSlots = function() slotReads = slotReads + 1; return slots end
        env.C_Container.GetContainerNumFreeSlots = function(bag)
            slotReads = slotReads + 1
            return bag == 0 and free or slots
        end
        env.C_Container.GetContainerItemID = function(bag, slot)
            slotReads = slotReads + 1
            if bag == 0 and slot == 1 then return slotItem end
        end
        local function update(bag, expected, scenario)
            slotReads, countReads = 0, 0
            event("BAG_UPDATE", bag)
            event("BAG_UPDATE_DELAYED")
            equal(countReads, expected, scenario)
            if expected < fullReads then assert(slotReads + countReads < fullReads, scenario .. " including slot reads") end
        end

        update(0, 0, "an unrelated bag update skips absent containers")
        equal(slotReads, 22, "a 20-slot backpack needs only two size queries and one read per slot")
        event("BAG_UPDATE", 0)
        event("BAG_UPDATE", -2)
        update(0, fullReads, "a negative bag signal prevents a later backpack event from narrowing the scan")
        equal(slotReads, 0, "invalid bag indices never reach the slot APIs")
        update(1, fullReads, "an ambiguous batch gets one full recheck")
        slots, slotItem, free, bagCount = 36, salvageItem, 35, 7
        update(0, 1, "new boxes establish the baseline without a loot receipt")
        equal(slotReads + countReads, 39, "a 36-slot bag only checks the visible box's count")
        for i = 1, 7 do containerHook(0, 1) end
        slots, slotItem, free, bagCount = 20, nil, 20, 0
        event("BAG_UPDATE", 0)
        update(0, 1, "duplicate bag signals sample the consumed stack once")
        event("LOOT_CLOSED")
        drainTimers()
        checkSalvage(7, "seven consecutive opens share a single inventory update")

        slotItem, free, bagCount = salvageItem, 19, nil
        update(0, 1, "new item count is initially unavailable")
        bagCount = 1
        update(1, 1, "unknown counts are retried even when another bag changes")
        event("BAG_UPDATE", 1)
        containerHook(0, 1)
        slotItem, free, bagCount = nil, 20, 0
        update(0, fullReads, "an opening between two different bag updates uses the full inventory")
        equal(slotReads, 0, "multiple bags never trigger a slot walk")
        drainTimers()
        checkSalvage(8, "the later opening is counted once")

        slotItem, free, bagCount = restricted, 19, 1
        update(0, fullReads, "secret slot IDs disable the filter")
        slotItem = nil
        update(0, fullReads, "an occupied slot awaiting data disables the filter")
        event("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 123)
        free, bagCount = 20, 0
        update(0, 0, "bank moves wait for the closing baseline")
        equal(slotReads, 0, "blocked interactions skip the slot walk")
        event("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 123)
        checkSalvage(8, "bank moves are not openings")
        event("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 123)
        bagCount, salvageSpell = 1, 900003
        update(0, 0, "a vendor purchase waits for the closing baseline")
        event("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 123)
        castSalvage("Cast-purchased-salvage")
        bagCount = 0
        update(0, fullReads, "the first cast after purchase uses the new box and spell")
        drainTimers()
        checkSalvage(9, "a purchase can resolve the cast without an item data event")

        clock = clock + 1
        slotItem, free = salvageItem, 19
        update(0, 1, "the slot shows a new box before its count updates")
        update(1, 1, "a stale zero is retried when another bag changes")
        bagCount = 1
        update(2, 1, "a second unrelated bag update confirms the new box")
        checkSalvage(9, "discovering the box cannot count an opening")
        containerHook(0, 1)
        slotItem, free, bagCount = nil, 20, 0
        update(0, 1, "the confirmed box was consumed")
        drainTimers()
        checkSalvage(10, "a delayed count preserves the opening and its chat message")
        update(1, 0, "a consumed box no longer needs a count")

        slotItem, free = salvageItem, 19
        update(0, 1, "a second box is visible only in its slot")
        containerHook(0, 1)
        slotItem, free = nil, 20
        update(0, 1, "the slot clears without a confirmed count")
        update(1, 0, "the cleared slot no longer needs a count")
        drainTimers()
        checkSalvage(10, "a slot alone cannot prove a consumed box")

        local function confirmLateBox(attempt, scenario)
            slotItem, free, bagCount = salvageItem, 19, 1
            update(1, fullReads, scenario .. " is rechecked on an unrelated bag update")
            containerHook(0, 1)
            slotItem, free, bagCount = nil, 20, 0
            update(0, 1, scenario .. " returns to filtered scans")
            drainTimers()
            checkSalvage(attempt, scenario .. " preserves the next opening")
        end
        event("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 123)
        event("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 123)
        confirmLateBox(11, "a delayed purchase")
        event("BAG_UPDATE", 0)
        update(2, fullReads, "a multi-bag update sees a stale zero")
        confirmLateBox(12, "a multi-bag update")
        slotItem, free = restricted, 19
        update(0, fullReads, "a secret slot coincides with a stale zero")
        confirmLateBox(13, "an unreadable slot")
        env.C_Container.GetContainerItemID = function() return salvageItem end
    end

    resetSalvage()
    containerHook(0, 1)
    nameHook(salvageItem)
    castSalvage("Cast-salvage-one")
    containerHook(0, 1)
    nameHook(salvageItem)
    castSalvage("Cast-salvage-two")
    confirmSalvage(1)
    checkSalvage(1, "the first bag update spends only one of two observed uses")
    castSalvage("Cast-salvage-one")
    castSalvage("Cast-salvage-two")
    confirmSalvage(0)
    checkSalvage(2, "the second bag update spends the other use once despite duplicate signals")

    resetSalvage()
    containerHook(0, 1)
    nameHook(salvageItem)
    castSalvage("Cast-single-salvage")
    castSalvage("Cast-single-salvage")
    confirmSalvage(0)
    checkSalvage(1, "one use reported by multiple hooks and a repeated cast cannot prove two openings")

    resetSalvage()
    bagCount = 1
    event("BAG_UPDATE_DELAYED")
    containerHook(0, 1)
    containerHook(0, 1)
    confirmSalvage(0)
    checkSalvage(1, "a repeated hook with one available box cannot prove two uses")

    resetSalvage()
    event("LOOT_OPENED", false, true)
    bagCount = 1
    event("BAG_UPDATE_DELAYED")
    event("LOOT_OPENED", false, true)
    confirmSalvage(0)
    checkSalvage(1, "repeating the same item window cannot spend another passive opening")

    resetSalvage()
    containerHook(0, 1)
    event("UNIT_SPELLCAST_SENT", "player", "", "Cast-cancelled-salvage", salvageSpell)
    event("UNIT_SPELLCAST_INTERRUPTED", "player", "Cast-cancelled-salvage", salvageSpell)
    confirmSalvage(1)
    checkSalvage(0, "cancelled use cannot count a subsequent inventory decrease")

    resetSalvage()
    containerHook(0, 1)
    cursorItem = salvageItem
    confirmSalvage(1)
    cursorItem = nil
    confirmSalvage(2)
    checkSalvage(0, "moving a box with the cursor cannot confirm a use")

    resetSalvage()
    containerHook(0, 1)
    event("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 123)
    containerHook(0, 1)
    confirmSalvage(1)
    event("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 123)
    confirmSalvage(0)
    checkSalvage(0, "selling or moving a box during an interaction cannot confirm a use")

    resetSalvage()
    containerHook(0, 1)
    clock = clock + 9
    confirmSalvage(1)
    checkSalvage(0, "an expired use cannot count an unrelated inventory decrease")

    resetSalvage()
    setfenv(assert(loadfile("Core/RarityImport.lua")), env)("PawAtlas", probe)
    env.MountAtlasAccountDB.rarityImport = { entries = { ["mount:1212"] = { total = 25, source = 25 } } }
    probe.initializeIslandImports()
    nameHook(salvageItem)
    nameHook(salvageItem)
    confirmSalvage(0)
    equal(probe.rawStageAttempts("mount:1212"), 2, "imported expedition history leaves local openings separate")
    equal(probe.islandExpeditionProgress({ id = 1212 }), 27, "both openings advance the imported expedition total")
    equal(#messages, 2, "two box lines keep the imported attempt history")
    equal(messages[1], "Island Thunderscale #26", "first box line starts at the imported count")
    equal(messages[2], "Island Thunderscale #27", "second box line advances the imported count")
    setfenv(assert(loadfile("UI/ExpeditionTracker.lua")), env)("PawAtlas", probe)
    local summary = probe.planTargetSummary({ id = 1212 })
    local count, cumulative, chance = probe.islandExpeditionProgress({ id = 1212 })
    assert(summary.attempts == count and summary.cumulative == cumulative and summary.perAttempt == chance,
        "the plan row and Broker use the same expedition, salvage and import total as the card")
    print("PawAtlas fishing and salvage chat passed: cold ownership, rapid openings, exact totals, deduplication and cancellation")
end

do
    local catalog = withLocale({ addTranslations = function() end })
    assert(loadfile("Data/JournalData.lua"))("PawAtlas", catalog)
    local character = { stageAttempts = { ["mount:1776"] = 2, ["mount:1781"] = 4 } }
    local previousAward = { attempts = 4, item = 206678, confirmedLoot = true }
    local account = {
        characters = { player = character }, settings = { chatMessages = false },
        acquisitionAttempts = { ["mount:1781"] = previousAward },
        rarityImport = { entries = { [1781] = { attempts = 99 } } },
    }
    local clock, faction, instance, completed, bags = 100, "Alliance", 0, false, 0
    local source, slotLink, stageCallback, registered, useItem
    local roster = { [1776] = 206673, [1777] = 206674, [1778] = 206675, [1779] = 206676,
        [1781] = 206678, [1782] = 206679, [1783] = 206680 }
    local env = setmetatable({ MountAtlasAccountDB = account }, { __index = _G })
    env._G = env
    env.LOOT_ITEM_SELF, env.LOOT_ITEM_PUSHED_SELF = "You receive loot: %s.", "You receive item: %s."
    env.CreateFrame = function()
        registered = {}
        return { RegisterEvent = function(_, event) registered[event] = true end, RegisterUnitEvent = function() end,
            SetScript = function(_, _, handler) stageCallback = handler end }
    end
    env.GetTime = function() return clock end
    env.GetServerTime = env.GetTime
    env.GetInstanceInfo = function() return nil, "scenario", nil, nil, nil, nil, nil, instance end
    env.UnitFactionGroup = function() return faction end
    env.C_ScenarioInfo = { GetScenarioInfo = function() return { isComplete = completed } end }
    env.C_Item = { GetItemCount = function(item) if item == 207583 then return bags end end }
    env.C_Timer = { After = function(_, run) run() end }
    env.GetNumLootItems = function() return slotLink and 1 or 0 end
    env.GetLootSlotLink = function() return slotLink end
    env.GetLootSourceInfo = function() return source, 1 end
    env.UseItemByName = function() end
    env.hooksecurefunc = function(name, callback)
        equal(name, "UseItemByName", "box use hook")
        useItem = callback
    end
    local function restart()
        local probe = { mounts = {}, killStatistics = {}, attemptStages = {},
            timeRiftSources = catalog.timeRiftSources, addTranslations = function() end,
            currentAttemptCharacter = function() return character end,
            L = function(value) return value end, getLocale = function() return "enUS" end,
            withImportedAttempts = function(_, raw) return raw + 99 end }
        for id in pairs(roster) do probe.attemptStages[id] = catalog.attemptStages[id] end
        setfenv(assert(loadfile("Core/AttemptStages.lua")), env)("PawAtlas", probe)
        probe.initializeAttemptStages()
        assert(registered.CRITERIA_COMPLETE and registered.SCENARIO_UPDATE and registered.SCENARIO_COMPLETED)
        return probe
    end
    local function event(name, ...) stageCallback(nil, name, ...) end
    local function enter(map, isComplete)
        instance, completed = map, isComplete
        event("PLAYER_ENTERING_WORLD", false, false)
    end
    local function finish(criterion)
        completed = true
        event("SCENARIO_UPDATE")
        event("CRITERIA_COMPLETE", criterion)
        event("CRITERIA_COMPLETE", criterion)
    end
    local function link(id) return "|Hitem:" .. roster[id] .. "|h[mount]|h" end
    local function receipt(id, pushed)
        event("CHAT_MSG_LOOT", (pushed and env.LOOT_ITEM_PUSHED_SELF or env.LOOT_ITEM_SELF):format(link(id)))
    end
    local function toast(id) event("SHOW_LOOT_TOAST", "item", link(id), 1, 0, 0, true) end
    local probe = restart()
    local function progress(id) return probe.timeRiftAttemptProgress({ id = id }) end
    local function award(id) return probe.acquisitionAttempts("mount:" .. id) end

    enter(2634, true)
    finish(60692)
    event("SCENARIO_COMPLETED")
    equal(progress(1777).finals, 0, "joining a completed scenario does not backfill a finale")
    enter(0, false)
    event("CRITERIA_COMPLETE", 60692)
    equal(progress(1777).finals, 0, "the same criterion outside its instance is ignored")
    enter(2634, nil)
    completed = false
    event("SCENARIO_UPDATE")
    event("CRITERIA_COMPLETE", 60690)
    event("SCENARIO_CRITERIA_UPDATE", 60692)
    equal(progress(1777).finals, 0, "unrelated criteria and increment updates are ignored")
    finish(60692)
    equal(progress(1777).finals, 1, "the eligible Alliance reward gets a Warlands finale")
    equal(progress(1776).finals, 0, "the opposing faction does not get a Warlands attempt")
    equal(progress(1779).finals, 1, "the five shared counters advance even on another timeway")
    equal(progress(1776).boxes, 2, "existing box openings are preserved without the import floor")
    probe = restart()
    enter(2634, true)
    finish(60692)
    equal(progress(1777).finals, 1, "reload does not replay an already recorded finale")
    enter(2586, false)
    finish(60685)
    equal(progress(1777).finals, 2, "Azmerloth advances the shared history even without a mount in its loot")

    faction = "Horde"
    enter(2634, false)
    finish(60692)
    equal(progress(1776).finals, 1, "the next Warlands run credits the Horde reward")
    equal(progress(1777).finals, 2, "the Alliance counter is isolated")
    enter(2595, false)
    toast(1778)
    equal(probe.mountLootAttemptsPending(1778), false, "a shared counter does not confirm a drop from the wrong timeway")
    receipt(1779, true)
    equal(probe.mountLootAttemptsPending(1779), false, "a bare pushed item is no proof of a drop")
    toast(1779)
    equal(probe.mountLootAttemptsPending(1779), true, "personal toast can wait for the associated finale")
    finish(60690)
    equal(award(1779).source, "riftFinal", "a confirmed receipt may precede the finale")
    equal(award(1779).attempts, 4, "the successful event is included in the shared finale count")

    enter(2635, false)
    finish(60688)
    source, slotLink = "Creature-0-1-2-3-111111-000000001", link(1778)
    event("LOOT_READY")
    event("LOOT_OPENED", false, false)
    receipt(1778)
    event("LOOT_CLOSED")
    equal(award(1778), nil, "an unrelated corpse cannot be mistaken for a finale drop")
    source = "Creature-0-1-2-3-205304-000000002"
    event("LOOT_READY")
    event("LOOT_OPENED", false, false)
    receipt(1778, true)
    event("LOOT_CLOSED")
    equal(award(1778).source, "riftFinal", "a pushed receipt from the correct boss loot slot can follow the finale")

    enter(2593, false)
    finish(60691)
    equal(award(1781), nil, "an older receipt with no source cannot freeze legitimate Rift history")
    event("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", 5)
    receipt(1781, true)
    toast(1781)
    event("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", 5)
    equal(probe.captureMountAcquisition({ id = 1781 }), nil, "buying or learning the reward cannot freeze attempts")
    enter(0, false)
    receipt(1781)
    equal(award(1781), nil, "an unrelated self-receipt does not use old box history")
    equal(account.acquisitionAttempts["mount:1781"], previousAward, "the ambiguous historical record is preserved")

    source, slotLink, bags = nil, nil, 2
    event("BAG_UPDATE_DELAYED")
    equal(progress(1781).boxes, 4, "receiving a box does not record an opening")
    slotLink = link(1781)
    event("LOOT_OPENED", false, true)
    receipt(1781, true)
    equal(probe.mountLootAttemptsPending(1781), true, "a verified slot receipt may precede consuming the box")
    bags = 1
    event("BAG_UPDATE_DELAYED")
    event("LOOT_CLOSED")
    event("BAG_UPDATE_DELAYED")
    equal(progress(1781).boxes, 5, "the bag change and loot close count one opening")
    equal(progress(1781).finals, 6, "opening the box records no extra finale")
    equal(award(1781).source, "riftBox", "a genuine box receipt works despite the historical import")
    equal(award(1781).attempts, 5, "the frozen award shows only openings")
    equal(award(1781).totalAttempts, 11, "the same award stores the overall attempt number separately")
    equal(progress(1776).boxes, 3, "the box increments eligible Horde rewards")
    equal(progress(1777).boxes, 0, "the box does not increment conflicting faction rewards")
    local aggregate = probe.rewardAttemptProgress({ id = 1781, journalSource = "Vendor: example" })
    equal(aggregate.attempts, 11, "shared progress sums the two local counters")
    assert(aggregate.timeRift and not (aggregate.finals or aggregate.boxes), "the card receives one counter")
    equal(aggregate.perAttempt, nil, "unverified drop rates stay unknown")
    equal(aggregate.cumulative, nil, "shared progress never mixes probability across sources")
    equal(aggregate.referencePerAttempt, 1 / 500, "the Rift bar uses the Rarity reference rate")
    equal(aggregate.referenceCumulative, 1 - (1 - 1 / 500) ^ 11, "the Rift bar uses the total across both routes")

    slotLink = link(1783)
    event("LOOT_OPENED", true, true)
    bags = 0
    event("BAG_UPDATE_DELAYED")
    event("LOOT_OPENED", true, true)
    event("LOOT_CLOSED")
    clock = clock + 1
    receipt(1783)
    equal(award(1783).source, "riftBox", "a receipt can follow counting and closing the same box")
    equal(award(1783).attempts, 2, "duplicate loot open events do not inflate the box count")

    bags = 1
    event("BAG_UPDATE_DELAYED")
    useItem(207583)
    bags = 0
    event("BAG_UPDATE_DELAYED")
    slotLink = link(1782)
    event("LOOT_OPENED", false, true)
    receipt(1782, true)
    event("LOOT_CLOSED")
    equal(award(1782).attempts, 3, "the bag decrease may precede the item window after an explicit opening")
    equal(award(1782).source, "riftBox", "the same opening supplies the source of the reward")

    slotLink = nil
    enter(2587, false)
    event("SCENARIO_COMPLETED")
    equal(progress(1782).finals, 6, "scenario complete notifications require confirmed current completion")
    completed = true
    event("SCENARIO_COMPLETED")
    equal(progress(1782).finals, 7, "the native scenario completion is repeatable without an achievement update")
    event("CRITERIA_COMPLETE", 60693)
    enter(2639, false)
    finish(60689)
    equal(progress(1782).finals, 8, "duplicate signals count once, and the next finale advances the same counter")
    equal(progress(1783).finals, 8, "different shared mounts see the same finale history")

    enter(2634, false)
    bags = 1
    event("BAG_UPDATE_DELAYED")
    event("LOOT_OPENED", true, true)
    bags = 0
    event("BAG_UPDATE_DELAYED")
    finish(60692)
    toast(1776)
    equal(award(1776), nil, "overlapping openings and finales cannot prove the source of a personal toast")
    equal(progress(1776).finals, 7, "an ambiguous award preserves the confirmed finale")
    equal(progress(1776).boxes, 6, "an ambiguous award preserves the confirmed opening")
    event("LOOT_CLOSED")

    local chat, timers = {}, {}
    local ownership = { [1776] = false }
    for id in pairs(roster) do if id ~= 1776 and id ~= 1777 then ownership[id] = true end end
    env.C_MountJournal = {
        GetMountInfoByID = function(id) return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, ownership[id] end,
        GetMountFromItem = function(item) for id, reward in pairs(roster) do if reward == item then return id end end end,
    }
    env.DEFAULT_CHAT_FRAME = { AddMessage = function(_, message) chat[#chat + 1] = message end }
    env.C_Timer = { After = function(delay, callback)
        timers[#timers + 1] = { time = clock + delay, callback = callback }
    end }
    local function advance(seconds)
        local target = clock + seconds
        while true do
            local nextTimer
            for i, timer in ipairs(timers) do
                if timer.time <= target and (not nextTimer or timer.time < timers[nextTimer].time) then nextTimer = i end
            end
            if not nextTimer then break end
            local timer = table.remove(timers, nextTimer)
            clock = timer.time
            timer.callback()
        end
        clock = target
    end
    local function openBox()
        bags = 1
        event("BAG_UPDATE_DELAYED")
        event("LOOT_OPENED", true, true)
        bags = 0
        event("BAG_UPDATE_DELAYED")
    end
    local function chatCount(index, attempts)
        assert(chat[index] and chat[index]:find("#" .. attempts .. " [—]", 1, true), chat[index] or "missing Rift chat line")
    end
    probe.withImportedRiftAttempts = function(mount, raw) return raw + (mount.id == 1776 and 25 or 0) end
    local brokerAwards = {}
    probe.recordBrokerAward = function(id, record) brokerAwards[id] = record end

    local settings = account.settings
    settings.chatMessages, settings.chatMessageFormat = true, "{mount} #{attempts} [{probability}]"
    settings.mountCollectionMessageFormat = "{mount} #{attempts} [{probability}]"
    faction = "Alliance"
    enter(0, false)
    enter(2634, false)
    finish(60692)
    advance(3.3)
    equal(#chat, 0, "temporarily unreadable ownership defers chat from a cold catalog")
    ownership[1777] = false
    enter(0, false)
    openBox()
    event("BAG_UPDATE_DELAYED")
    event("LOOT_CLOSED")
    event("LOOT_CLOSED")
    advance(9)
    equal(#chat, 2, "one eligible message per ordinary finale and box, even after duplicate events")
    chatCount(1, 3)
    chatCount(2, 4)
    equal(progress(1776).boxes, 6, "opening a box on Alliance still does not change the Horde count")

    enter(2634, false)
    event("LOOT_OPENED", false, false)
    finish(60692)
    advance(2)
    equal(#chat, 2, "the finale does not interrupt the loot window")
    event("LOOT_CLOSED")
    advance(.5)
    equal(#chat, 2, "the finale still waits for late personal loot after the window closes")
    toast(1777)
    receipt(1777)
    probe.notifyMountCollected(1777, "Black Gryphon")
    advance(4)
    equal(#chat, 3, "the successful finale leaves exactly one collection line")
    chatCount(3, 5)
    equal(award(1777).attempts, 4, "the successful finale stores the route count")
    equal(award(1777).totalAttempts, 5, "the successful finale stores the overall count for chat and toast")
    equal(brokerAwards[1777], award(1777), "a confirmed finale with an unknown rate tells the broker its overall win")

    faction = "Horde"
    enter(0, false)
    openBox()
    event("LOOT_CLOSED")
    advance(1.5)
    equal(#chat, 3, "the box waits for delayed personal loot")
    receipt(1776)
    probe.notifyMountCollected(1776, "White War Wolf")
    advance(4)
    equal(#chat, 4, "the successful box leaves exactly one collection line")
    chatCount(4, 39)
    equal(award(1776).attempts, 7, "the successful box stores the route count")
    equal(award(1776).totalAttempts, 39, "the successful box stores the merged history for chat and toast")
    equal(brokerAwards[1776], award(1776), "the broker gets the box's overall count including imported attempts")

    enter(2634, false)
    finish(60692)
    settings.chatMessages = false
    advance(4)
    settings.chatMessages, settings.mountCollectionChat = true, false
    enter(0, false)
    openBox()
    event("LOOT_CLOSED")
    advance(.3)
    equal(#chat, 5, "a muted pending finale is not replayed and collection chat can be disabled separately")
    chatCount(5, 41)
    equal(award(1776).totalAttempts, 39, "later attempts cannot alter the frozen success snapshot")

    enter(2634, false)
    openBox()
    finish(60692)
    advance(.3)
    equal(#chat, 5, "an overlapping finale and opening both wait for the loot window")
    event("LOOT_CLOSED")
    advance(.3)
    equal(#chat, 7, "each confirmed route contributes one new total when its events overlap")
    chatCount(6, 42)
    chatCount(7, 43)

    enter(0, false)
    local previousBoxes = progress(1776).boxes
    bags = 2
    event("BAG_UPDATE_DELAYED")
    useItem(207583)
    useItem(207583)
    bags = 0
    event("BAG_UPDATE_DELAYED")
    event("BAG_UPDATE_DELAYED")
    event("LOOT_CLOSED")
    advance(.3)
    equal(progress(1776).boxes, previousBoxes + 2, "two Rift boxes can share one bag update")
    equal(#chat, 9, "each Rift box reports its own attempt")
    local sortRate, sortBar = probe.catalogDropChances({ id = 1776 })
    equal(sortRate, nil, "a reference rate is not a known drop chance")
    equal(sortBar, probe.rewardAttemptProgress({ id = 1776 }).referenceCumulative, "catalog sorts by the displayed rift bar")
    chatCount(8, 44)
    chatCount(9, 45)
    print("PawAtlas Time Rifts passed: timeline, faction, reload, proven acquisitions and ordered chat without duplicates")
end

do
    local turtle = { id = 312, spell = 64731, journalOnly = true, indexed = true, kind = "Рыбалка" }
    local fishingKey, garrisonKey, ridingKey = "mount:312", "mount:312:garrison", "mount:125"
    local character = { stageAttempts = { [fishingKey] = 7 } }
    local previousAward = { item = 46109, attempts = 7 }
    local account = { characters = { player = character }, settings = { chatMessages = false },
        acquisitionAttempts = { [fishingKey] = previousAward } }
    local env = setmetatable({ MountAtlasAccountDB = account, MountAtlasDB = {} }, { __index = _G })
    local callback, lootSource, itemLink, pool, nativeFishing, credit
    local lineID = 40
    local function link(item) return "|Hitem:" .. item .. ":0|h[Item]|h" end
    env._G = env
    env.LOOT_ITEM_SELF = "You receive loot: %s."
    env.CreateFrame = function()
        return { RegisterEvent = function() end, RegisterUnitEvent = function() end,
            SetScript = function(_, _, handler) callback = handler end }
    end
    env.UnitGUID = function(unit) if unit == "player" then return "player" end end
    env.GetLootSourceInfo = function()
        if type(lootSource) == "table" then return unpack(lootSource) end
        if lootSource then return lootSource, 1 end
    end
    env.GetNumLootItems = function() return 1 end
    env.GetLootSlotLink = function() return itemLink end
    env.IsFishingLoot = function() return nativeFishing == true end
    env.C_Map = { GetBestMapForUnit = function() return 116 end }
    env.C_Timer = { After = function(_, run) run() end }
    env.GameTooltipTextLeft1 = { GetText = function() return pool and "Floating Debris Pool" or "Water" end }
    local probe = { mounts = { turtle }, killStatistics = {},
        attemptStages = { [125] = statisticCatalog.attemptStages[125], [312] = statisticCatalog.attemptStages[312] },
        fishingPoolNames = statisticCatalog.fishingPoolNames, addTranslations = function() end,
        recordBrokerAttempt = function(targets) credit = targets end,
        verifiedRewardDropRoute = function() return statisticCatalog.rewardDropRoutes[312] end,
        currentAttemptCharacter = function() return character end,
        usesKillAPI = function() return false end }
    setfenv(assert(loadfile("Core/AttemptStages.lua")), env)("PawAtlas", probe)
    probe.initializeAttemptStages()
    local stageCallback = callback
    local function event(name, ...) stageCallback(nil, name, ...) end
    local function receipt(template)
        lineID = lineID + 1
        event("CHAT_MSG_LOOT", template:format(link(46109)), nil, nil, nil, nil, nil, nil, nil, nil, nil, lineID)
    end
    local function count(key) return probe.rawStageAttempts(key) end
    equal(probe.captureMountAcquisition(turtle), nil, "legacy acquisition without source is not evidence of fishing")
    equal(account.acquisitionAttempts[fishingKey], previousAward, "preserve the legacy acquisition record")

    for index, npc in ipairs({ 81171, 85715 }) do
        lootSource = "Creature-0-1-2-3-" .. npc .. "-00000000" .. index
        itemLink = link(123)
        probe.recordStageCreatureKill(lootSource, npc)
        equal(count(garrisonKey), index - 1, "a cavedweller kill alone gives Sea Turtle no attempt")
        equal(count(ridingKey), index - 1, "a cavedweller kill alone gives Riding Turtle no attempt")
        event("LOOT_READY")
        event("LOOT_OPENED", true, false)
        event("LOOT_CLOSED")
        event("LOOT_OPENED", false, false)
        event("LOOT_CLOSED")
        equal(count(garrisonKey), index, "each faction's cavedweller adds one garrison attempt")
        equal(count(ridingKey), index, "Riding Turtle gets its independent attempt on the same corpse")
        equal(count(fishingKey), 7, "looting cavedwellers never adds casts or alters fishing history")
        equal(credit[312], garrisonKey, "the corpse credit identifies the garrison counter")
    end
    local route = probe.rewardAttemptProgress(turtle, garrisonKey)
    equal(route.attempts, 2, "the garrison route exposes its own counter")
    equal(route.perAttempt, nil, "the garrison route does not inherit the fishing chance")
    equal(route.cumulative, nil, "unknown garrison drop rate has no cumulative chance")
    equal(probe.rewardAttemptProgress(turtle).perAttempt, 0.0001, "the fishing rate is preserved")

    -- The personal receipt arrives after the first read, with the matching
    -- item slot and corpse unchanged when the game publishes the source.
    lootSource = "Creature-0-1-2-3-81171-000000003"
    itemLink = nil
    event("LOOT_OPENED", true, false)
    receipt(env.LOOT_ITEM_SELF)
    itemLink = link(46109)
    event("LOOT_READY")
    event("LOOT_CLOSED")
    local award = assert(probe.acquisitionAttempts(fishingKey))
    equal(award.attempts, 3, "the confirmed garrison drop freezes the garrison count")
    equal(award.routeKey, garrisonKey, "the award retains the garrison source")

    lootSource, nativeFishing, pool = nil, true, false
    account.acquisitionAttempts[fishingKey] = nil
    event("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-open-water", 131474)
    event("LOOT_OPENED", true, false)
    receipt(env.LOOT_ITEM_SELF)
    event("LOOT_CLOSED")
    equal(count(fishingKey), 7, "open water adds no pool attempt")
    equal(probe.captureMountAcquisition(turtle), nil, "an unmatched receipt cannot be assigned to either route")
    pool = true
    event("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-northrend-pool", 131474)
    event("LOOT_READY")
    event("LOOT_OPENED", true, false)
    event("LOOT_CLOSED")
    receipt(env.LOOT_ITEM_SELF)
    equal(count(fishingKey), 8, "one pool catch counts despite two loot events")
    equal(credit[312], fishingKey, "the pool credit identifies the fishing counter")
    equal(count(garrisonKey), 3, "fishing does not increment garrison attempts")
    award = assert(probe.acquisitionAttempts(fishingKey))
    equal(award.attempts, 8, "a late fishing receipt uses only the fishing counter")
    equal(award.routeKey, fishingKey, "the fishing success retains the pool source")
    withLocale(probe)
    setfenv(assert(loadfile("UI/ExpeditionTracker.lua")), env)("PawAtlas", probe)
    local combined = probe.planTargetSummary(turtle)
    assert(combined.attempts == 11 and combined.perAttempt == nil and combined.cumulative == nil,
        "a manual target shows both histories without mixing their drop rates")
    local fishing, garrison = probe.planTargetSummary(turtle, fishingKey), probe.planTargetSummary(turtle, garrisonKey)
    assert(fishing.attempts == 8 and fishing.perAttempt == .0001 and probe.L(fishing.sourceLabel) == "Рыбалка")
    assert(garrison.attempts == 3 and garrison.perAttempt == nil and probe.L(garrison.sourceLabel) == "Гарнизон")

    local clock = env.GetTime()
    env.GetTime, env.GetServerTime = function() return clock end, function() return clock end
    local function expectAward(number, key)
        local saved = assert(probe.acquisitionAttempts(fishingKey), "missing personal Sea Turtle roll")
        equal(saved.attempts, number, "the exact source retains its original attempt")
        equal(saved.routeKey, key, "the exact item slot selects the confirmed route")
    end
    local first, second = "Creature-0-1-2-3-81171-", "Creature-0-1-2-3-85715-"
    nativeFishing = false
    for i, changed in ipairs({ "LOOT_SLOT_CHANGED", "LOOT_SLOT_CLEARED" }) do
        account.acquisitionAttempts, lootSource, itemLink = {}, nil, nil
        event("LOOT_READY", true)
        if i == 1 then receipt(env.LOOT_ITEM_SELF) end
        lootSource, itemLink = first .. "00000001" .. i, link(46109)
        event(changed, 1)
        event(changed, 1)
        if i == 2 then receipt(env.LOOT_ITEM_SELF) end
        equal(count(garrisonKey), 3 + i, "late cavedweller autoloot counts before any window or close")
        equal(count(ridingKey), 3 + i, "the same late corpse advances Riding Turtle once")
        expectAward(3 + i, garrisonKey)
        event("LOOT_CLOSED")
    end

    account.acquisitionAttempts, lootSource, itemLink = {}, first .. "000000013", link(100)
    event("LOOT_READY", true)
    lootSource, itemLink = second .. "000000014", link(46109)
    event("LOOT_SLOT_CHANGED", 1)
    receipt(env.LOOT_ITEM_SELF)
    equal(count(garrisonKey), 7, "two different cavedwellers supply independent attempts")
    expectAward(7, garrisonKey)
    event("LOOT_CLOSED")

    account.acquisitionAttempts, lootSource, itemLink = {}, first .. "000000015", nil
    event("LOOT_READY", true)
    lootSource, itemLink = nil, link(46109)
    event("LOOT_SLOT_CLEARED", 1)
    receipt(env.LOOT_ITEM_SELF)
    expectAward(8, garrisonKey)
    event("LOOT_CLOSED")

    account.acquisitionAttempts = {}
    lootSource = { first .. "000000016", 1, second .. "000000017", 1 }
    event("LOOT_READY", true)
    receipt(env.LOOT_ITEM_SELF)
    event("LOOT_CLOSED")
    equal(count(garrisonKey), 10, "two sources in one slot can still grant two attempts")
    equal(probe.acquisitionAttempts(fishingKey), nil, "a shared slot cannot identify the winning corpse")

    lootSource = first .. "000000018"
    event("LOOT_READY", true)
    lootSource = second .. "000000019"
    event("LOOT_SLOT_CHANGED", 1)
    receipt(env.LOOT_ITEM_SELF)
    event("LOOT_CLOSED")
    equal(probe.acquisitionAttempts(fishingKey), nil, "two matching item sources cannot select a winning corpse")

    lootSource = first .. "000000020"
    event("LOOT_READY", true)
    event("LOOT_CLOSED")
    local original = count(garrisonKey)
    lootSource, itemLink = second .. "000000021", link(100)
    event("LOOT_READY", true)
    event("LOOT_CLOSED")
    clock = clock + 5
    probe.resetAttemptStageSession()
    lootSource, itemLink = first .. "000000020", link(46109)
    event("LOOT_READY", true)
    receipt(env.LOOT_ITEM_SELF)
    equal(count(garrisonKey), original + 1, "reopening after full bags does not grant another roll")
    expectAward(original, garrisonKey)
    event("LOOT_CLOSED")

    account.acquisitionAttempts, lootSource, itemLink = {}, nil, nil
    event("LOOT_READY", true)
    receipt(env.LOOT_ITEM_SELF)
    clock = clock + 5
    lootSource, itemLink = first .. "000000022", link(46109)
    event("LOOT_SLOT_CHANGED", 1)
    event("LOOT_CLOSED")
    equal(probe.acquisitionAttempts(fishingKey), nil, "an expired personal receipt cannot be assigned to later autoloot")

    lootSource, itemLink, nativeFishing = nil, nil, true
    event("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-late-pool", 131474)
    event("LOOT_READY", true)
    itemLink = link(46109)
    event("LOOT_SLOT_CHANGED", 1)
    receipt(env.LOOT_ITEM_SELF)
    event("LOOT_CLOSED")
    expectAward(9, fishingKey)
    print("PawAtlas Sea Turtle passed: distinct sources, both cavedwellers, corpse deduplication and confirmed route receipts")
end

do
    local saved = { brokerAutoTargets = { personal = 1, shared = 2 } }
    local planned = { personal = { { id = 1, name = "Personal target" } }, shared = { { id = 2, name = "Shared target", indexed = true } } }
    local catalog = {
        [3] = { id = 3, name = "Collected mount", indexed = true },
        [5] = { id = 5, name = "Tracked reward", indexed = true },
        [6] = { id = 6, name = "Same event reward", indexed = true },
    }
    local rift = { [1777] = true, [1778] = true, [1779] = true, [1781] = true, [1782] = true, [1783] = true }
    for id in pairs(rift) do catalog[id] = { id = id, name = "Rift " .. id, indexed = true } end
    local owned, awards, clock = { [3] = true, [1777] = true }, {}, 1000
    local display, brokerFrame, popup, bossSource, bossSnapshot, journalRetry
    local active, cold, journalAttempts = "personal", true, 0
    local timers = {}
    local env = setmetatable({
        MountAtlasAccountDB = { settings = saved },
        GetServerTime = function() return clock end,
        C_MountJournal = { GetMountInfoByID = function(id)
            if owned[id] == "unknown" then return end
            return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, owned[id] == true
        end },
        LibStub = function()
            return { NewDataObject = function(_, _, data) display = data; return data end }
        end,
        CreateFrame = function()
            brokerFrame = setmetatable({ events = {} }, { __index = frame })
            return brokerFrame
        end,
        UIParent = {
            GetWidth = function() return 1280 end, GetEffectiveScale = function() return 1 end,
            CreateFontString = function()
                return { Hide = function() end, SetText = function() end, GetStringWidth = function() return 180 end }
            end,
        },
        GameTooltip = { IsOwned = function() return false end },
        C_Timer = { After = function(_, callback) timers[#timers + 1] = callback end,
            NewTimer = function(_, callback)
                journalRetry = callback
                return { Cancel = function() journalRetry = nil end }
            end },
        CreateColor = function() return { WrapTextInColorCode = function(_, value) return value end } end,
    }, { __index = _G })
    local function refresh()
        equal(#timers, 1, "a single Broker refresh is queued")
        table.remove(timers, 1)()
    end
    local probe = {
        ui = { safeText = function(value) return value end, paper = { 1, 1, 1 },
            coloredMountName = function(mount) return mount.name end },
        L = function(value, ...) return value:format(...) end,
        activePlanID = function() return active end,
        planTargets = function(_, id) return planned[id], false end,
        planTargetMount = function(id, route, base)
            if not route then return base end
            return { id = id, name = base.name, planRoute = route }
        end,
        refreshPlanSnapshot = function() bossSnapshot = bossSource ~= nil end,
        createExpeditionWindow = function(_, selectTarget)
            local function noop() end
            popup = { events = {}, selectTarget = selectTarget, SetFrameStrata = noop, ClearAllPoints = noop, SetPoint = noop,
                setResizeFromTop = noop, GetName = function() return "TestBroker" end,
                HookScript = function(self, event, callback) self[event] = callback end,
                SetScript = function(self, event, callback) self[event] = callback end,
                Hide = function(self) self.shown = false; self:OnHide() end,
                IsMouseOver = function(self) return self.hover end,
                IsShown = function(self) return self.shown end, Show = function(self) self.shown = true end,
                refresh = function(self, profileID, mounts)
                    self.profileID, self.checked = profileID, mounts[1].indexed and bossSnapshot
                end }
            return setmetatable(popup, { __index = frame })
        end,
        eventSourceForMount = function() end,
        eventSourcePlace = function() end,
        updateExpeditionAutoHeight = function() end,
        isPlanned = function(mount, id) return planned[id][1].id == mount.id end,
        mountByID = function(id) return catalog[id] end,
        acquisitionAttempts = function(key) return awards[key] end,
        resolveJournalMount = function(id)
            if id == 1 then return bossSource end
            equal(id, 4, "resolve only the credited journal-only mount")
            journalAttempts = journalAttempts + 1
            if not cold then
                catalog[id] = { id = id, name = "Late journal mount", indexed = true }
                return catalog[id]
            end
        end,
        islandExpeditionProgress = function() end,
        planTargetSummary = function(mount, stage)
            if mount.id == 312 then return { attempts = stage == "mount:312" and 7 or 10 } end
            if mount.id == 2 then return { collected = 2, required = 5 } end
            if mount.id == 3 or mount.id == 6 then return { attempts = 9, cumulative = .25 } end
            if mount.id == 4 and mount.indexed then return { attempts = 0 } end
        end,
    }
    probe.ui.mint = { 0, 1, 0 }
    probe.ui.gold, probe.ui.muted = { .92, .76, .44 }, { .635, .694, .737 }
    probe.sourceInlineLinks = function(text) return text end
    local function tooltipRows()
        local rows = {}
        display.OnTooltipShow({
            GetEffectiveScale = env.UIParent.GetEffectiveScale,
            AddLine = function(_, text, r) rows[#rows + 1] = { text = text, red = r } end,
        })
        return rows
    end
    probe.ui.probabilityColor = function() return probe.ui.paper end
    probe.ui.probabilityText = function(value) return ("%g %%"):format(value * 100) end
    local function login()
        withLocale(probe)
        setfenv(assert(loadfile("UI/Broker.lua")), env)("PawAtlas", probe)
        brokerFrame.onEvent(brokerFrame, "PLAYER_ENTERING_WORLD")
        refresh()
    end

    login()
    equal(display.text, "PawAtlas", "plan and legacy profile targets do not imply the latest event")
    equal(tooltipRows()[3].text, probe.L("UI_CHOOSE_TARGET_HINT"), "no mode or spacer without a target")
    local owner = { GetTop = function() end, GetBottom = function() end, GetLeft = function() end,
        IsMouseOver = function(self) return self.hover end }
    probe.openBrokerTargetMenu(owner)
    refresh()
    assert(not popup.checked and brokerFrame.events.MOUNT_JOURNAL_SEARCH_UPDATED)
    bossSource = { id = 1, name = "Personal target", indexed = true }
    probe.queuePlanBrokerStatsRefresh()
    refresh()
    assert(popup.checked and not journalRetry and not brokerFrame.events.MOUNT_JOURNAL_SEARCH_UPDATED,
        "late source data refreshes the defeated row in an already-open Broker without a planner")
    owner.hover = true
    popup:OnUpdate(2)
    owner.hover = false
    popup:OnUpdate(.4)
    popup.hover = true
    popup:OnUpdate(2)
    popup.hover = false
    popup:OnUpdate(.4)
    popup.resizing = true
    popup:OnUpdate(1)
    popup.resizing = nil
    popup:OnUpdate(.59)
    assert(popup.shown, "crossing the gap, hovering and resizing keep the plan open")
    popup:OnUpdate(.02)
    assert(not popup.shown and not popup.owner and not popup.events.GLOBAL_MOUSE_DOWN,
        "the plan closes after 0.6s away from both the bar and its popup")
    planned.personal[1] = bossSource
    local cardCredits
    probe.onCardAttempt = function(ids) cardCredits = ids end
    probe.recordBrokerAttempt({ [6] = true, [5] = true })
    assert(cardCredits[5] and cardCredits[6], "the open card receives all credited mounts, not just the Broker target")
    probe.onCardAttempt = nil
    refresh()
    equal(saved.brokerLastMountID, 5, "a shared credit selects by mount ID")
    equal(display.text, "PawAtlas", "a target without stats uses the neutral label")
    probe.recordBrokerAttempt(5)
    probe.recordBrokerAttempt(6)
    probe.recordBrokerAttempt(3)
    equal(saved.brokerLastMountID, 6, "same-frame credits keep the last missing mount before redraw")
    refresh()
    equal(display.text, "Попытки: 9  25 %", "the bar shows attempts and chance without the mount name")
    active = "shared"
    probe.queuePlanBrokerRefresh()
    refresh()
    equal(display.text, "Попытки: 9  25 %", "switching plans preserves the latest event")

    saved.brokerTargetMode, saved.brokerMountID = "manual", 2
    probe.recordBrokerAttempt(4)
    refresh()
    equal(display.text, "2 / 5", "manual selection displays item progress without the mount name")
    equal(journalAttempts, 0, "a manual override defers journal resolution")
    saved.brokerTargetMode, saved.brokerMountID = "auto", nil
    catalog[4] = { id = 4, name = "Partial journal row", journalOnly = true }
    login()
    equal(display.text, "PawAtlas", "a saved cold-journal target has a neutral display")
    equal(saved.brokerLastMountID, 4, "an unresolved journal target survives reload")
    assert(brokerFrame.events.MOUNT_JOURNAL_SEARCH_UPDATED, "wait for the credited mount's journal data")
    cold = false
    assert(journalRetry, "the cold journal has a bounded retry even without a search event")()
    refresh()
    equal(display.text, "Попытки: 0", "loaded journal data resolves the same credited target")
    equal(brokerFrame.events.MOUNT_JOURNAL_SEARCH_UPDATED, nil, "the resolved target does not poll the journal")
    equal(journalAttempts, 2, "only the missing target is retried")
    catalog[473] = { id = 473, name = "Serpent", indexed = true }
    probe.ui.planSourcePlace = function(mount)
        equal(mount.planRoute, "anniversary", "Sha credit selects the Tanaris source")
        return "Tanaris"
    end
    probe.planLootCompletion = function() end
    probe.anniversaryDropProgress = function(mount, entry)
        equal(mount.id, 473, "the seasonal target is the serpent")
        equal(entry.npc, 226646, "the broker uses the exact boss's seasonal counter")
        return { attempts = 2 }
    end
    probe.recordBrokerAttempt({ [473] = true }, nil, 226646)
    refresh()
    equal(display.text, "Попытки: 2", "the bar shows the anniversary attempt")
    login()
    equal(display.text, "Попытки: 2", "the seasonal source survives reload")
    probe.recordBrokerAttempt(5)
    refresh()
    equal(saved.brokerLastAnniversaryNPC, nil, "the next ordinary attempt clears the seasonal source")
    catalog[312] = { id = 312, indexed = true, name = "Sea Turtle" }
    probe.recordBrokerAttempt({ [312] = "mount:312" })
    refresh()
    equal(display.text, "Попытки: 7", "a stage credit displays its own route even with the planner closed")
    login()
    equal(display.text, "Попытки: 7", "the credited stage survives reload")
    planned.shared[1] = catalog[312]
    probe.queuePlanBrokerRefresh()
    refresh()
    probe.openBrokerTargetMenu(owner)
    popup:selectTarget(catalog[312])
    refresh()
    equal(display.text, "Попытки: 10", "manual selection uses the mount's combined count")
    local manual = tooltipRows()
    equal(manual[3].text, "Sea Turtle", "the mode follows the name")
    equal(manual[4].text:match("|t (.+)$"), "Цель закреплена", "pinning shows manual mode")
    equal(manual[4].red, probe.ui.gold[1], "the pinned mode is gold")
    equal(manual[6].text, "Попытки: 10", "the existing summary follows the spacer")
    popup:selectTarget(catalog[312])
    refresh()
    local automatic = tooltipRows()
    equal(automatic[3].text, manual[3].text, "the last credit can be the pinned mount itself")
    equal(automatic[4].text:match("|t (.+)$"), "Последняя попытка", "selecting again restores automatic mode")
    equal(automatic[4].red, probe.ui.muted[1], "the automatic mode is muted")
    equal(automatic[6].text, "Попытки: 7", "unpinning restores the credited stage")
    equal(#automatic, #manual, "switching modes does not append another label")
    probe.recordBrokerAttempt({ [3] = true, [6] = true }, "ACHIEVEMENT_EARNED")
    refresh()
    equal(saved.brokerLastAttemptStage, nil, "an unrelated credit clears the saved stage")
    equal(tooltipRows()[6].text, probe.L("UI_ACHIEVEMENT"), "the condition follows the missing reward")

    planned.shared[1] = catalog[1782]
    probe.queuePlanBrokerRefresh()
    probe.recordBrokerAttempt(rift)
    refresh()
    equal(saved.brokerLastMountID, 1778, "skip the owned Alliance gryphon without preferring the planned reward")
    owned[1778] = "unknown"
    probe.recordBrokerAttempt(rift)
    refresh()
    equal(saved.brokerLastMountID, 1779, "a missing mount takes precedence over a cold journal row")
    planned.shared[1] = catalog[312]
    probe.queuePlanBrokerRefresh()
    for id in pairs(rift) do owned[id] = true end
    probe.recordBrokerAttempt({ [312] = "mount:312" })
    probe.onCardAttempt = function(ids) cardCredits = ids end
    probe.recordBrokerAttempt(rift)
    refresh()
    equal(cardCredits, rift, "the card receives the complete batch even if every reward is owned")
    equal(display.text, "Попытки: 7", "an all-owned batch preserves the previous stage")

    owned[1777] = "unknown"
    probe.recordBrokerAttempt(1777)
    refresh()
    equal(saved.brokerLastMountID, 312, "an unknown candidate keeps the last confirmed target")
    owned[1777] = true
    assert(journalRetry, "the existing retry also checks ownership")()
    refresh()
    equal(display.text, "Попытки: 7", "a late owned result cannot erase the previous stage")
    for id in pairs(rift) do owned[id] = "unknown" end
    probe.recordBrokerAttempt(rift)
    refresh()
    equal(display.text, "Попытки: 7", "the whole cold batch waits without displacing the current target")
    owned[1777], owned[1778] = true, false
    brokerFrame.onEvent(brokerFrame, "MOUNT_JOURNAL_SEARCH_UPDATED")
    refresh()
    equal(saved.brokerLastMountID, 1778, "resolving a cold batch considers more than the lowest ID")
    owned[1778] = "unknown"
    probe.recordBrokerAttempt(rift)
    refresh()
    probe.recordBrokerAttempt({ [312] = "mount:312" })
    refresh()
    for id in pairs(rift) do owned[id] = true end
    owned[1778] = false
    probe.queuePlanBrokerRefresh()
    refresh()
    equal(display.text, "Попытки: 7", "a late journal response cannot override a newer credit")

    owned[1777] = "unknown"
    awards["mount:1777"] = { confirmedLoot = true, attempts = 8, time = clock }
    probe.recordBrokerAward(1777, awards["mount:1777"])
    probe.recordBrokerAttempt(1777)
    refresh()
    equal(display.text, "Попытки: 7", "unknown ownership alone cannot confirm a win")
    owned[1777] = true
    brokerFrame.onEvent(brokerFrame, "MOUNT_JOURNAL_SEARCH_UPDATED")
    refresh()
    equal(display.text, "Попытки: 7", "a repeat drop stays hidden after the journal confirms ownership")
    assert(not journalRetry and not brokerFrame.events.MOUNT_JOURNAL_SEARCH_UPDATED)
    owned[1778] = "unknown"
    awards["mount:1778"] = { confirmedLoot = true, attempts = 15, time = clock }
    probe.recordBrokerAward(1778, awards["mount:1778"])
    probe.recordBrokerAttempt(1778)
    refresh()
    owned[1778] = false
    brokerFrame.onEvent(brokerFrame, "MOUNT_JOURNAL_SEARCH_UPDATED")
    refresh()
    equal(display.text, "Получен с 15-й попытки", "a late missing result confirms the award before learning")

    popup:selectTarget(catalog[312])
    brokerFrame.onEvent(brokerFrame, "NEW_MOUNT_ADDED", 1782)
    refresh()
    clock = clock + 1
    local won = { confirmedLoot = true, source = "riftFinal", attempts = 14, totalAttempts = 16, time = clock }
    awards["mount:1782"] = won
    probe.recordBrokerAward(1782, won)
    cardCredits = nil
    probe.recordBrokerAttempt(rift)
    refresh()
    equal(cardCredits, rift, "a winning batch also reaches the open card")
    equal(display.text, "Попытки: 10", "a manual pin still takes precedence over the new award")
    popup:selectTarget(catalog[312])
    refresh()
    equal(display.text, "Получен с 16-й попытки", "unpinning restores the winning total even after a shared credit")
    local awarded = tooltipRows()
    equal(awarded[3].text, "Rift 1782", "the awarded mount can already be learned")
    equal(awarded[6].text, display.text, "the tooltip shows the same award instead of ordinary statistics")
    equal(awarded[7].text, " ", "no chance follows a winning attempt")
    login()
    equal(display.text, "Получен с 16-й попытки", "the last confirmed win survives reload")
    owned[1782] = false
    login()
    equal(display.text, "Получен с 16-й попытки", "a confirmed award also survives reload before learning")
    probe.recordBrokerAttempt({ [1777] = "mount:1777", [1778] = "mount:1778" })
    refresh()
    equal(saved.brokerLastAttemptStage, "mount:1778", "a later credit selects the missing reward's own stage")
    equal(tooltipRows()[3].text, "Rift 1778", "an earlier win cannot override the next credit")

    awards["mount:3"] = { confirmedLoot = true, attempts = 9, time = clock }
    saved.brokerLastMountID, saved.brokerLastAttemptStage = 3, nil
    login()
    equal(display.text, "PawAtlas", "old ownership and a historical receipt do not imply a new win")
    equal(saved.brokerLastMountID, 3, "hiding an old collected target preserves its saved history")
    brokerFrame.onEvent(brokerFrame, "NEW_MOUNT_ADDED", 3)
    refresh()
    clock = clock + 3600
    awards["mount:3"] = { confirmedLoot = true, attempts = 10, time = clock }
    probe.recordBrokerAward(3, awards["mount:3"])
    probe.recordBrokerAttempt(3)
    refresh()
    equal(display.text, "PawAtlas", "an old learn event cannot authorize a repeat drop")
    probe.recordBrokerAttempt(6)
    owned[6] = true
    awards["mount:6"] = { confirmedLoot = true, attempts = 9, time = clock }
    probe.recordBrokerAward(6, awards["mount:6"])
    brokerFrame.onEvent(brokerFrame, "NEW_MOUNT_ADDED", 6)
    refresh()
    equal(display.text, "Получен с 9-й попытки", "a delayed learn event confirms the winning roll after ownership flipped")
    awards["mount:6"] = nil
    probe.queuePlanBrokerStatsRefresh()
    refresh()
    equal(display.text, "PawAtlas", "clearing history also clears the winning display")
    equal(saved.brokerLastCondition, nil, "another receipt cannot revive the cleared award")
    brokerFrame.onEvent(brokerFrame, "NEW_MOUNT_ADDED", 5)
    owned[5] = true
    refresh()
    awards["mount:5"] = { confirmedLoot = true, attempts = 12, time = clock + 10 }
    probe.recordBrokerAward(5, awards["mount:5"], clock)
    refresh()
    equal(display.text, "Получен с 12-й попытки", "a delayed count uses the time of the personal receipt")
    owned[1777] = "unknown"
    probe.recordBrokerAttempt(1777)
    refresh()
    login()
    equal(display.text, "Получен с 12-й попытки", "reload keeps the last confirmed result during an unresolved credit")
    print("PawAtlas Broker passed: missing rewards, event order, wins, reload, cold journal and manual override")
end

do
    local main, alt = "Player-anniversary-1", "Player-anniversary-2"
    local playerGUID, map, kind, now, reset = main, 71, "none", 1000, 1300
    local active, loot, restricted = true, nil, {}
    local sha, mammothA, mammothH, hawk, drake = 226646, 227257, 227257, 167749, 167749
    local shaCredits = 0
    local flags = { [main] = { [84282] = true, [84256] = false, [60214] = false },
        [alt] = { [84282] = false, [84256] = false, [60214] = false } }
    local spells = { [286] = 61465, [287] = 61467, [293] = 62048, [473] = 127158, [1798] = 420097 }
    local owned, handlers, delayed = { [1798] = true }, {}, {}
    local messages = {}
    local account = { characters = {} }
    local env = setmetatable({
        MountAtlasAccountDB = account,
        MountAtlasDB = {},
        GetServerTime = function() return now end,
        GetTime = function() return now end,
        UnitGUID = function(unit) if unit == "player" then return playerGUID end end,
        UnitFactionGroup = function() return playerGUID == main and "Alliance" or "Horde" end,
        GetInstanceInfo = function() return "Zone", kind, 0, nil, nil, nil, nil, 1 end,
        IsInInstance = function() return kind ~= "none" end,
        IsLoggedIn = function() return true end,
        RequestRaidInfo = function() end,
        GetStatistic = function(id) if id == 6989 then return "41" end end,
        GetNumLootItems = function() return loot and 1 or 0 end,
        GetLootSourceInfo = function() return loot, 1 end,
        issecretvalue = function(value) return value == restricted end,
        C_Map = { GetBestMapForUnit = function() return map end,
            GetMapInfo = function(id) return { parentMapID = id == 74 and 71 or 0 } end },
        C_DateAndTime = { GetSecondsUntilDailyReset = function() return reset - now end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(quest) return flags[playerGUID][quest] end },
        C_MountJournal = { GetMountInfoByID = function(id)
            return "Mount " .. id, spells[id], nil, nil, nil, nil, nil, nil, nil, nil, owned[id] or false
        end },
        DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) messages[#messages + 1] = text end },
        C_Timer = { After = function(delay, fn)
            if delay == .1 or delay == .2 or delay == 0 then delayed[#delayed + 1] = fn end
        end },
    }, { __index = _G })
    local probe = { mounts = {}, lootByNPC = {}, questMountRewards = {},
        L = function(text) return text end, addTranslations = function() end,
        RegisterEvent = function(_, event, fn) handlers[event] = fn end,
        anniversaryActive = function() return active end,
        recordBrokerAttempt = function(rewards, condition, npc)
            if npc == sha then
                assert(rewards[473] and not condition)
                shaCredits = shaCredits + 1
            end
        end,
        getLocale = function() return "ruRU" end,
        recordImportedAttempt = function() error("anniversary attempts cannot debit Rarity imports") end }
    withLocale(probe)
    for _, file in ipairs({ "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua", "Data/QuestSources.lua",
        "Core/Tracking.lua", "Core/AttemptStages.lua" }) do
        setfenv(assert(loadfile(file)), env)("PawAtlas", probe)
    end
    -- Tracking rejects even an ordinary NPC registration for the exact seasonal NPC.
    probe.lootByNPC[hawk] = { { id = 293 } }
    probe.initializeTracking()
    local function event(name, ...) handlers[name](name, ...) end
    local function flush()
        while #delayed > 0 do table.remove(delayed, 1)() end
    end
    local function attempts(id, npc) return probe.anniversaryAttempts({ id = id }, npc) end
    local function login(guid)
        playerGUID = guid
        event("PLAYER_ENTERING_WORLD", true, false)
        flush()
    end
    local function day()
        now, reset = reset, reset + 86400
        flags[playerGUID] = { [84282] = false, [84256] = false, [60214] = false }
        probe.refreshAnniversaryAttemptBaseline()
    end
    login(main)
    event("QUEST_LOG_UPDATE"); flush()
    equal(attempts(473, sha), 0, "a completed flag on login cannot backfill history")
    equal(shaCredits, 0, "an old Sha lock cannot replace the last Broker target on login")
    local weekly = probe.rawKills({ id = 473 }, true)
    loot = "Creature-0-1-1-1-167749-00000001"
    event("PARTY_KILL", main, loot)
    event("LOOT_READY")
    equal(attempts(293, hawk), 0, "a corpse alone does not prove personal daily loot")
    event("QUEST_LOG_UPDATE")
    flags[main][60214], owned[293] = true, true
    flush()
    equal(attempts(293, hawk), 1, "delayed daily flag counts the successful mount attempt")
    equal(#messages, 1, "only an eligible uncollected reward announces the confirmed opportunity")
    assert(messages[1]:find("Mount 286 — попытка 1", 1, true))
    equal(attempts(286, hawk), 1, "Doomwalker credits eligible Alliance mammoth")
    equal(attempts(287, hawk), 0, "the shared Doomwalker row inherits Horde faction")
    equal(attempts(1798, drake), 0, "an already-collected reward has no attempt")
    equal(probe.rawKills({ id = 293 }, true), 0, "Doomwalker never increments the native mount count")
    event("LOOT_OPENED", false, false)
    event("QUEST_LOG_UPDATE"); flush()
    equal(attempts(293, hawk), 1, "loot, kill and quest events share the daily opportunity")
    equal(#messages, 1, "repeat loot events cannot repeat the announcement")
    flags[main][84256] = true
    event("QUEST_LOG_UPDATE"); flush()
    equal(attempts(286, mammothA), 1, "Archavon uses an independent daily roll")
    equal(attempts(286, hawk), 1, "Archavon cannot increment Doomwalker's total")

    flags[main][60214] = false
    event("PLAYER_ENTERING_WORLD", false, true)
    flags[main][60214] = true
    event("QUEST_LOG_UPDATE"); flush()
    equal(attempts(286, hawk), 1, "same-day replay after reload uses saved loot deduplication")
    login(alt)
    map = 74
    flags[alt][60214], flags[alt][84282], flags[alt][84256] = true, true, true
    event("QUEST_LOG_UPDATE"); flush()
    equal(attempts(287, hawk), 1, "each character has a separate daily opportunity")
    equal(attempts(287, mammothH), 1, "Archavon counts for the second character's faction")
    equal(attempts(473, sha), 1, "a child of the Tanaris map is eligible")
    assert(table.concat(messages, "\n"):find("Mount 473 — попытка 1 · вероятность за попытки: 1,00%", 1, true),
        "Sha announces the seasonal count and chance shown on its card")
    equal(probe.rawKills({ id = 473 }, true), weekly * 2, "the non-event statistic is character-local")

    local previousMessages = #messages
    account.settings = { chatMessages = false }
    day()
    flags[alt][84282] = restricted
    event("QUEST_LOG_UPDATE"); flush()
    flags[alt][84282] = true
    event("QUEST_LOG_UPDATE"); flush()
    equal(attempts(473, sha), 2, "a delayed readable flag preserves a known open opportunity after reset")
    equal(shaCredits, 2, "each confirmed daily Sha roll reaches the Broker once, even with muted chat")
    probe.ui = {}
    setfenv(assert(loadfile("UI/ExpeditionTracker.lua")), env)("PawAtlas", probe)
    local function planStats(id)
        return probe.planTargetSummary({ id = id, planRoute = "anniversary", planRouteData = probe.anniversaryRoutes[id] })
    end
    local seasonalStats = planStats(473)
    equal(seasonalStats.attempts, 2, "the Sha plan row and its tooltip use the Tanaris counter")
    equal(seasonalStats.perAttempt, .01, "the Sha row uses its seasonal source chance")
    equal(planStats(286).attempts, attempts(286, hawk) + attempts(286, mammothA), "multi-boss plan totals include both sources")
    for _, id in ipairs({ 286, 287 }) do
        local primary = probe.anniversaryDropProgress({ id = id }, { npc = mammothA })
        local other = probe.anniversaryDropProgress({ id = id }, { npc = hawk })
        assert(primary.perAttempt == .01 and other.perAttempt == nil and other.cumulative == nil
            and other.attempts == attempts(id, hawk), "a mammoth's ordinary reference rate applies only to Archavon")
    end
    equal(planStats(1285), nil, "a PvP route has no boss loot counter")
    equal(#messages, previousMessages, "muted chat still records seasonal attempts")
    day()
    map = 379
    event("ZONE_CHANGED_NEW_AREA")
    flags[alt][84282] = true
    event("QUEST_LOG_UPDATE"); flush()
    map = 71
    event("ZONE_CHANGED_NEW_AREA")
    equal(attempts(473, sha), 2, "a Kun-Lai transition does not become a Tanaris attempt")

    active = nil
    day()
    flags[alt][84282] = true
    event("QUEST_LOG_UPDATE"); flush()
    active = true
    probe.refreshAnniversaryAttemptBaseline()
    equal(attempts(473, sha), 2, "calendar readiness cannot retroactively count a completed flag")
    probe.clearAttemptStatistics()
    equal(attempts(473, sha), 0, "resetting attempt data clears the separate seasonal totals")
    assert(not account.rarityImport and not account.characters[alt].kills["473"])
    print("PawAtlas anniversary attempts passed: separate totals, maps, faction, asynchronous loot, resets and replays")
end

do
    local clock, credits, listener = 100, 0
    local env = setmetatable({ MountAtlasAccountDB = {}, GetServerTime = function() return clock end,
        GetUnitName = function() return "Player-Realm" end,
        C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 100 end },
        CreateFrame = function() listener = CreateFrame(); return listener end }, { __index = _G })
    local probe = { accountLootSources = statisticCatalog.accountLootSources, recordBrokerAttempt = function(id)
        equal(id, 2950, "Rotmire's weekly ingredient selects Luminous Sporeglider")
        credits = credits + 1
    end }
    setfenv(assert(loadfile("Core/Lockouts.lua")), env)("PawAtlas", probe)
    local function receipt(recipient)
        listener.onEvent(listener, "ENCOUNTER_LOOT_RECEIVED", 0, 269245, "", 1, recipient)
    end
    receipt("Other-Realm")
    equal(credits, 0, "another player's reward cannot switch the bar")
    receipt("Player-Realm")
    receipt("Player-Realm")
    equal(credits, 1, "the weekly account receipt switches the bar only once")
    clock = 201
    receipt("Player-Realm")
    equal(credits, 2, "a new weekly receipt can switch the bar again")
end

do
    local yasha = { quests = { 71196, 71197, 71198, 71199, 71195, 71209 }, finalQuest = 71209 }
    local account = { settings = {}, characters = {} }
    local characters = { "A", "B", "C", "D", "E" }
    for _, name in ipairs(characters) do account.characters[name] = { guid = name, name = name, realm = "Realm" } end
    account.characters.A.class, account.characters.A.realm = "MAGE", "Moon Guard"
    account.characters.B.class, account.characters.B.realm = "WARRIOR", "Silvermoon"
    local current, reads, shared, repeatable = "A", 0, 71001, 71002
    local unknownFlags, unknownTypes = {}, {}
    local deferred = {}
    local personal, warband = { [71196] = true, [shared] = true, [repeatable] = true }, { [71196] = true, [shared] = true, [repeatable] = true }
    local frequencies = { [71003] = 1, [71004] = 2, [71005] = 3 }
    local excluded = { repeatable, 71003, 71004, 71005, 71006, 71007, 71008, 85460, 89490 }
    for _, id in ipairs(excluded) do personal[id], warband[id] = true, true end
    personal[57651] = true
    local references = { getLocale = GetLocale }
    assert(loadfile("Core/SourceDetails.lua"))("PawAtlas", references)
    local english, lines
    local probe = {
        getLocale = function() return english and "enUS" or "ruRU" end,
        questAcquisitionChains = { [1639] = yasha },
        questMountRewards = { { quests = { { id = shared }, { id = repeatable } } } },
        forEachMountGuideReference = references.forEachMountGuideReference,
        guideAutoMarksEnabled = function() return account.settings.guideAutoMarks == true end,
        repeatableGuideQuests = { [89490] = true },
        mountGuides = { { sections = {
            { completionMount = 1639, englishText = "{quest:57651:Trouble in the Banks} {quest:89490} {quest:71003} "
                .. "{quest:71004} {quest:71005} {quest:71006} {quest:71007} |Hquest:71008:0|h[World Quest]|h" },
            { completionFlag = { id = 85460, weeklyFlag = 85460 }, englishText = "{quest:85460}" },
        } } },
        currentAttemptCharacter = function() return account.characters[current] end,
        isWarbandCharacterHidden = function(guid) return account.characters[guid] and account.characters[guid].hidden end,
        accountCharacters = function()
            local result = {}
            for _, name in ipairs(characters) do
                if not account.characters[name].hidden then result[#result + 1] = account.characters[name] end
            end
            return result
        end,
    }
    local listener = CreateFrame()
    local env = setmetatable({
        CreateFrame = function() return listener end, MountAtlasAccountDB = account,
        C_Timer = { After = function(_, callback) deferred[#deferred + 1] = callback end },
        UnitGUID = function() return current end,
        UnitFullName = function() return current, account.characters[current].realm end,
        UnitClass = function() return "Localized class", account.characters[current].class end,
        CLASS_ICON_TCOORDS = { MAGE = { 0, .25, 0, .25 } },
        RAID_CLASS_COLORS = { MAGE = { colorStr = "ff3fc7eb" }, WARRIOR = { colorStr = "ffc69b6d" } },
        GameTooltip = { AddLine = function(_, line) lines[#lines + 1] = line end },
        Enum = { QuestClassification = { Normal = 7, Recurring = 5, Calling = 3, WorldQuest = 10 },
            QuestFrequency = { Default = 0 } },
        C_QuestInfoSystem = { GetQuestClassification = function(id)
            if id == 71006 then return 5 end
            if id == 71007 then return 3 end
            return 7
        end },
        C_QuestLog = {
            IsQuestFlaggedCompleted = function(id)
                reads = reads + 1
                if not unknownFlags[id] then return personal[id] == true end
            end,
            IsQuestFlaggedCompletedOnAccount = function(id) return warband[id] == true end,
            IsAccountQuest = function(id) if not unknownTypes[id] then return id == shared end end,
            IsRepeatableQuest = function(id) return id == repeatable end,
            IsWorldQuest = function(id) return id == 71008 end,
            GetLogIndexForQuestID = function(id) if frequencies[id] then return id end end,
            GetInfo = function(index) return { frequency = frequencies[index] } end,
        },
    }, { __index = _G })
    local function loadObserver()
        setfenv(assert(loadfile("Core/WarbandQuests.lua")), env)("PawAtlas", probe)
    end
    local function event(name, ...)
        if listener.events[name] then listener.onEvent(listener, name, ...) end
    end
    withLocale(probe)
    for _, path in ipairs({ "UI/Theme.lua", "UI/MountGuide.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", probe)
    end
    local function markText(section, personalMark)
        lines = {}
        probe.ui.questMarkTooltipLines(section, personalMark)
        return #lines > 0 and table.concat(lines, "\n") or nil
    end
    local fallback = "Ваш отряд уже выполнял это задание."
    local mage = "|TInterface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES:14:14:0:0:256:256:0:64:0:64|t |cff3fc7ebA|r — Moon Guard"
    local warrior = "|A:classicon-warrior:14:14|a |cffc69b6dB|r — Silvermoon"
    local unknownClass = "|TInterface\\Icons\\INV_Misc_QuestionMark:14:14|t "
    local function named(names)
        return (env.ACCOUNT_COMPLETED_QUEST_NOTICE or fallback) .. "\n \nВыполнено:\n" .. names
    end
    loadObserver()
    event("PLAYER_ENTERING_WORLD", true, false)
    local function link(id) return probe.guideQuestLinkState(id, {}) end
    assert(not link(57651))
    equal(reads, 0, "opt-out login reads no mount quest flags")
    account.settings.guideAutoMarks = true
    equal(link(57651), "personal", "personal link without warband tracking or a matching section condition")
    assert(not link(shared), "a shared completion is never a personal tick")
    for _, id in ipairs(excluded) do assert(not link(id), "unexpected personal quest icon for " .. id) end
    account.settings.guideAutoMarks = false
    assert(not markText(71196))
    equal(markText(71196, true), named(mage), "a personal mark identifies the player before tracking is enabled")
    equal(markText(shared, true), fallback, "a shared flag alone cannot identify the player even with an ordinary mark")
    equal(markText(repeatable, true), named(mage), "live repeatable quest completion needs no permanent record")
    assert(not account.characters.A.completedMountQuests, "hovering does not record a completion")
    local function nodeState(section, existing, bright, muted)
        local complete, warband = probe.warbandQuestNodeState(section, existing, {})
        equal(complete, bright, "node uses the ordinary completion styling only for its personal state")
        equal(warband, muted, "node's separate warband mark")
    end
    nodeState(shared, false, false, false)
    account.settings.showWarbandQuestProgress = true
    probe.refreshWarbandQuestProgress()
    assert(not link(71196), "the player's own account completion cannot replace a disabled personal tick")
    equal(link(shared), "warband", "account-wide quests need only the warband setting")
    account.settings.guideAutoMarks = true
    equal(link(71196), "personal", "personal completion takes priority")
    for _, id in ipairs(excluded) do
        assert(not link(id) and not account.characters.A.completedMountQuests[id], "repeatable quest recorded or marked: " .. id)
    end
    do
        local classify = env.C_QuestInfoSystem.GetQuestClassification
        env.C_QuestInfoSystem.GetQuestClassification = function() error("quest unavailable") end
        assert(not link(71196), "unreadable classification cannot authorize either mark")
        env.C_QuestInfoSystem.GetQuestClassification = classify
    end
    account.settings.guideAutoMarks = false
    equal(markText(71196), named(mage), "enabling captures the current character")
    env.ACCOUNT_COMPLETED_QUEST_NOTICE = "Localized notice from the client"
    equal(markText(shared, false), env.ACCOUNT_COMPLETED_QUEST_NOTICE, "an anonymous Warband mark uses the client notice alone")
    nodeState(71196, true, true, false)
    nodeState(shared, true, false, true)
    nodeState(repeatable, true, true, false)
    nodeState(71198, false, false, false)
    assert(not markText(repeatable), "repeatable quest is not a permanent personal completion")
    personal[71197] = true
    event("QUEST_LOG_UPDATE")
    local before = reads
    event("QUEST_LOG_UPDATE")
    equal(reads, before, "later quest log events do not scan the catalog")
    personal, current = { [71198] = true, [71199] = true }, "B"
    loadObserver()
    event("PLAYER_ENTERING_WORLD", true, false)
    equal(link(57651), "warband", "an offline character completed a quest mentioned only in the guide text")
    local inline = { id = 57651, inlineQuest = true }
    account.characters.B.completedMountQuests[57651] = true
    equal(markText(inline, false), named(mage), "the inline campfire ignores the current player's stale snapshot")
    current = nil
    assert(not link(57651), "do not infer a different character from snapshots until the player's GUID is known")
    equal(markText(inline, false), env.ACCOUNT_COMPLETED_QUEST_NOTICE, "an anonymous campfire never names the wrong character during login")
    current = "B"
    account.characters.B.completedMountQuests[57651] = nil
    account.characters.A.hidden = true
    assert(not link(57651), "hidden characters are excluded from offline evidence")
    account.characters.A.hidden = nil
    equal(link(71196), "warband", "a native account flag does not require automatic guide marks")
    event("QUEST_TURNED_IN", 71195)
    local function chainText(chain, branch)
        return probe.warbandQuestChainText(chain, branch, probe.ui.classColoredName)
    end
    nodeState(71195, false, false, false)
    equal(markText(71195, false), env.ACCOUNT_COMPLETED_QUEST_NOTICE, "a pending turn-in cannot identify the player as another character")
    assert(not link(71195) and not chainText({ quests = { 71195 } }), "the player's own snapshot cannot override a late live flag")
    unknownFlags[71195] = true
    nodeState(71195, false, false, false)
    assert(not chainText({ quests = { 71195 } }), "no progress is inferred while the player's live flag is unknown")
    unknownFlags[71195], personal[71195] = nil, true
    nodeState(71195, true, true, false)
    equal(chainText(yasha), "Ближе всего: |cffc69b6dB|r — 3/6", "a single leader stays on one line after reload")
    assert(not chainText({ quests = { 71209 } }), "no leaders when everyone has zero progress")
    local tied = { quests = { 71196, 71198 } }
    equal(chainText(tied), "Ближе всего: 1/2\n|cff3fc7ebA|r\n|cffc69b6dB|r", "equal progress shows both classes in roster order")
    account.characters.B.name = "A"
    equal(chainText(tied), "Ближе всего: 1/2\n|cff3fc7ebA|r-Moon Guard\n|cffc69b6dA|r-Silvermoon",
        "same-name leaders retain their realms")
    account.characters.B.name = "B"
    local group = { completionAll = { 71196, 71198 } }
    assert(not markText(group), "required steps on different alts cannot be combined")
    nodeState(71197, false, false, true) -- Offline record only.
    nodeState(71196, false, false, true) -- Native account flag.
    nodeState(group, false, false, false)
    warband[71198] = true
    nodeState(group, true, false, false) -- Native flags on different characters cannot prove an AND step.
    warband[71198] = nil
    nodeState({ completionAll = { 71196, 71197 } }, false, false, true)
    nodeState({ completionStep = { 71198, 71197 } }, true, true, false)
    local alternatives = { completionStep = { 71196, 71198 } }
    equal(markText(alternatives, false), named(mage .. "\n" .. warrior), "either alternative can complete a step")
    equal(markText(alternatives, true), named(warrior .. "\n" .. mage), "a personal mark lists the player first and includes the alt once")
    local guide = { branches = { {}, {} }, sections = {
        { branch = 1, progressQuest = { id = 71196 } }, { branch = 2, completionAll = { 71198, 71199 } },
    } }
    equal(probe.warbandQuestChainText(guide, guide.branches[2]), "Ближе всего: B — 1/1", "count only the selected branch and require both of its flags")
    assert(not probe.warbandQuestChainText({ sections = { { completionMount = 1639, progressQuest = { id = 71196 } } } }),
        "a collected mount cannot be attributed to each character through its quest link")
    account.characters.B.hidden = true
    equal(markText(alternatives, true), named(mage), "a hidden player is excluded even when their live flag is complete")
    nodeState(71199, false, false, false) -- The only matching snapshot is hidden.
    equal(probe.warbandQuestChainText(yasha), "Ближе всего: A — 2/6", "hidden alt excluded from best progress")
    personal = { [71196] = true }
    for _, name in ipairs({ "C", "D", "E" }) do current = name; event("QUEST_TURNED_IN", 71196) end
    equal(chainText(guide, guide.branches[1]), "Ближе всего: 1/1\n|cff3fc7ebA|r\nC\nD\nЕщё 1 персонаж",
        "only three leaders are shown for the selected branch, even with missing class data")
    equal(chainText(tied), "Ближе всего: 1/2\n|cff3fc7ebA|r\nC\nD\nЕщё 1 персонаж",
        "a hidden leader counts toward neither the names nor the overflow")
    local firstThree = mage .. "\n" .. unknownClass .. "C — Realm\n" .. unknownClass .. "D — Realm"
    equal(markText(71196, false), named(firstThree .. "\nИ ещё 1"), "three visible names plus overflow")
    english = true
    equal(chainText(tied), "Furthest along: 1/2\n|cff3fc7ebA|r\nC\nD\n1 more character", "English tie and singular overflow")
    account.characters.B.hidden = false
    equal(chainText(tied), "Furthest along: 1/2\n|cff3fc7ebA|r\n|cffc69b6dB|r\nC\n2 more characters", "English plural overflow")
    account.characters.B.hidden = true
    equal(markText(71196, false), env.ACCOUNT_COMPLETED_QUEST_NOTICE .. "\n \nCompleted by:\n" .. firstThree .. "\nAnd 1 more",
        "English heading and overflow follow the localized client notice")
    local notice = env.ACCOUNT_COMPLETED_QUEST_NOTICE
    env.ACCOUNT_COMPLETED_QUEST_NOTICE = nil
    equal(markText(shared, false), "Your Warband previously completed this quest.", "English notice fallback has no empty roster")
    english, env.ACCOUNT_COMPLETED_QUEST_NOTICE = false, notice
    local endings = { [2] = "персонажа", [5] = "персонажей", [11] = "персонажей", [14] = "персонажей", [21] = "персонаж", [22] = "персонажа" }
    local rosterSize = #characters
    for extra = 2, 22 do
        local name = "Alt" .. extra
        characters[#characters + 1] = name
        account.characters[name] = { guid = name, name = name, completedMountQuests = { [71196] = true } }
        if endings[extra] then
            equal(chainText(tied):match("[^\n]+$"), "Ещё " .. extra .. " " .. endings[extra], "Russian character count")
        end
    end
    account.characters.Alt22.completedMountQuests[71198] = true
    equal(chainText(tied), "Ближе всего: Alt22 — 2/2", "a later higher score replaces the entire previous tie")
    for i = #characters, rosterSize + 1, -1 do account.characters[table.remove(characters)] = nil end
    account.settings.showWarbandQuestProgress = false
    probe.refreshWarbandQuestProgress()
    event("QUEST_TURNED_IN", 71209)
    personal[71198] = true
    equal(markText(71198, true), named(unknownClass .. "E — Realm"), "opt-out hides other known characters on personal marks")
    nodeState(71196, false, false, false)
    assert(not account.characters.E.completedMountQuests[71209] and not probe.warbandQuestChainText(yasha), "opt-out stops recording and hides hints")
    current, personal = "Cold", { [71209] = true }
    characters[#characters + 1] = current
    warband[71209], unknownFlags[71209], unknownTypes[71209] = true, true, true
    account.settings.showWarbandQuestProgress = true
    loadObserver()
    event("PLAYER_ENTERING_WORLD", true, false)
    event("QUEST_LOG_UPDATE") -- The character record is not available yet.
    account.characters.Cold = { guid = "Cold", name = "Cold", realm = "—" }
    event("QUEST_LOG_UPDATE") -- The record is ready before the flag.
    event("QUEST_LOG_UPDATE")
    assert(not link(71209), "an unknown personal flag cannot turn into a warband mark")
    equal(markText(71209), env.ACCOUNT_COMPLETED_QUEST_NOTICE, "no name while the flag is cold")
    before = reads
    unknownFlags[71209] = nil
    event("QUEST_LOG_UPDATE") -- Only the completion flag is readable.
    equal(reads - before, 1, "retry only the unreadable completion")
    assert(not link(71209), "an unknown account scope cannot turn into a warband mark")
    equal(markText(71209), env.ACCOUNT_COMPLETED_QUEST_NOTICE, "wait for personal classification")
    unknownTypes[71209] = nil
    event("QUEST_DATA_LOAD_RESULT", 71209, true)
    equal(markText(71209), named(unknownClass .. "Cold"), "late personal data repairs the current snapshot without inventing a realm")
    personal[71199] = true
    local bulkReads = 0
    env.C_QuestLog.GetAllCompletedQuestIDs = function()
        bulkReads = bulkReads + 1
        return { 71199 }
    end
    before = #deferred
    event("QUEST_LOG_UPDATE")
    event("QUEST_LOG_UPDATE")
    assert(#deferred <= before + 1, "a burst of quest log events needs at most one snapshot")
    for _, callback in ipairs(deferred) do callback() end
    assert(account.characters.Cold.completedMountQuests[71199], "a hidden completion is captured without a turn-in")
    assert(bulkReads > 0, "delayed hidden-flag reconciliation uses the native bulk list")
    local ready, requests = false, 0
    env.HaveQuestData = function(id) return id ~= shared or ready end
    env.C_QuestLog.IsAccountQuest = function(id) return id == shared and ready end
    env.C_QuestLog.RequestLoadQuestByID = function(id)
        equal(id, shared, "request only the cold scope")
        requests = requests + 1
    end
    account.characters.A.completedMountQuests[shared] = true -- Legacy misattribution.
    personal[shared] = true
    event("QUEST_TURNED_IN", shared)
    assert(not link(shared), "no inline icon until quest data loads")
    equal(markText(shared, true), env.ACCOUNT_COMPLETED_QUEST_NOTICE, "a cold false classification cannot identify a player")
    equal(requests, 1, "overlapping reads share the same scope request")
    ready = true
    event("QUEST_DATA_LOAD_RESULT", shared, true)
    equal(link(shared), "warband", "recheck a previously cold link")
    assert(not account.characters.Cold.completedMountQuests[shared], "a confirmed account quest is not personally recorded")
    equal(markText(shared, true), env.ACCOUNT_COMPLETED_QUEST_NOTICE, "a stale record cannot name an alt for an account quest")
    event("QUEST_LOG_UPDATE")
    personal[71195] = true
    event("PLAYER_LOGOUT")
    assert(account.characters.Cold.completedMountQuests[71195], "switching character flushes the latest hidden flags")
    personal[71196] = true
    account.settings.showWarbandQuestProgress = false
    probe.refreshWarbandQuestProgress()
    for _, callback in ipairs(deferred) do callback() end
    assert(not account.characters.Cold.completedMountQuests[71196], "queued snapshots respect opt-out")

    -- Ku'ma offers the mount again immediately, so the live flag can remain false.
    local catalog = withLocale({ questMountRewards = {} })
    assert(loadfile("Data/JournalData.lua"))("PawAtlas", catalog)
    assert(loadfile("Data/QuestSources.lua"))("PawAtlas", catalog)
    local reward = catalog.questMountRewards[537]
    local id = reward.quests[1].id
    equal(id, 32617, "Bone-White Primal Raptor turn-in")
    equal(reward.quests[1].item, 94290, "Ku'ma awards the reins")
    probe.questMountRewards[537] = reward
    probe.repeatableMountRewards = catalog.repeatableMountRewards
    env.C_QuestLog.IsRepeatableQuest = function(q) return q == id or q == repeatable end
    env.C_MountJournal = { GetMountInfoByID = function() return "Raptor", reward.spell, 0, nil, nil, nil, nil, nil, nil, nil, true end }
    setfenv(assert(loadfile("Core/Sources.lua")), env)("PawAtlas", probe)
    local view = probe.questProgressGuide({ id = 537, spell = reward.spell }, reward)
    local section = view.sections[1]
    local function raptorProgress(expected)
        local done, total = probe.questRewardChainProgress(reward, probe.questRewardProgressSteps(reward))
        equal(total, 1, "one turn-in on the card")
        equal(done, expected, "character-specific turn-in count")
        equal(probe.progressGuideSectionCompleted(section, {}, true), expected == 1, "quest node agrees with card")
    end
    current, personal, warband = "B", {}, { [id] = true }
    account.characters.B.hidden = nil
    loadObserver()
    event("PLAYER_ENTERING_WORLD", true, false)
    raptorProgress(0)
    event("QUEST_TURNED_IN", repeatable)
    event("QUEST_TURNED_IN", 85460)
    event("QUEST_TURNED_IN", id)
    event("QUEST_TURNED_IN", id)
    raptorProgress(1)
    equal(markText(section, true), named(warrior), "personal turn-in works with warband hints off")
    assert(not account.characters.B.completedMountQuests[repeatable] and not account.characters.B.completedMountQuests[85460])
    account.settings.showWarbandQuestProgress = true
    probe.refreshWarbandQuestProgress()
    event("PLAYER_LOGOUT")
    loadObserver()
    event("PLAYER_ENTERING_WORLD", false, true)
    raptorProgress(1)
    nodeState(section, true, true, false)
    current = "A"
    event("PLAYER_ENTERING_WORLD", true, false)
    raptorProgress(0)
    nodeState(section, false, false, true)
    equal(markText(section, false), named(warrior), "only the character who turned it in is listed")
    equal(probe.warbandQuestChainText(view), "Ближе всего: B — 1/1", "the offline quest finisher leads the chain")
    personal[id] = true
    event("PLAYER_LOGOUT")
    personal[id] = false
    raptorProgress(0)
    event("QUEST_TURNED_IN", id)
    raptorProgress(1)
    nodeState(section, true, true, false)
end
