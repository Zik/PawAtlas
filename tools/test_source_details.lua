-- Run from PawAtlas: lua5.1 tools/test_source_details.lua
assert(_VERSION == "Lua 5.1")
local atlas = { rares = {} }
local timers, frames, calls, elapsed, categoryQueries, countQueries = {}, {}, 0, 0, 0, 0
function CreateFrame()
    local frame = { RegisterEvent = function() end, SetScript = function(self, _, callback) self.callback = callback end }
    frames[#frames + 1] = frame
    return frame
end
C_Timer = { After = function(delay, callback) timers[#timers + 1] = { delay, callback } end }
function debugprofilestop() return elapsed end
function GetTime() return 0 end
function atlas.L(value, ...) return select('#', ...) > 0 and value:format(...) or value end
function atlas.getLocale() return "enUS" end
function atlas.displayName(value) return value end
function atlas.normalizeSource(value) return value or "" end
-- Keep Russian card labels while exercising both native journal languages.
dofile("tools/test_locale_fixture.lua")(atlas, "ruRU")
assert(loadfile("Data/Mounts.lua"))("PawAtlas", atlas)
assert(loadfile("Data/JournalData.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ReferenceNames.lua"))("PawAtlas", atlas)
assert(loadfile("Data/QuestNames.lua"))("PawAtlas", atlas)
assert(loadfile("Data/QuestSources.lua"))("PawAtlas", atlas)
assert(loadfile("Data/SecretMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/DragonIslesMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/LootSources.lua"))("PawAtlas", atlas)
assert(loadfile("Data/DreamseedMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/IslandExpeditionMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/RevisitedVisionMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ArdenwealdAndRevendrethMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ShadowlandsEventMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/SilverwindMountGuide.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ProtoformMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/LegacyMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/StormPeaksMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/CovenantMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/NetherwingMountGuide.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ArgentTournamentMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/LegionClassMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/FalcosaurMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/GarrisonStablesMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/GarrisonInvasionMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/CloudSerpentMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/UndermineMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/PuzzleMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/RecentMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/MidnightTreasureMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/AtalUtekMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ChallengeMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/RegionalAchievementMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Data/ExplorationMountGuides.lua"))("PawAtlas", atlas)
assert(loadfile("Core/SourceDetails.lua"))("PawAtlas", atlas)

do
    local oldTimer, oldItem, oldQuest, oldSpell, oldTooltip = C_Timer, C_Item, C_QuestLog, C_Spell, C_TooltipInfo
    local oldMount, oldCurrency, oldAchievement, oldQuestLink = C_MountJournal, C_CurrencyInfo, GetAchievementInfo, GetQuestLink
    local oldMap, oldLoaded = atlas.mapName, atlas.guideEntityLoaded
    local onLoad = frames[#frames].callback
    local pending, calls, perTick, loaded = {}, {}, 0, {}
    local function record(kind, id)
        local key = kind .. id
        calls[key], perTick = (calls[key] or 0) + 1, perTick + 1
        return calls[key]
    end
    C_Timer = { After = function(delay, callback) pending[#pending + 1] = { delay, callback } end }
    C_Item = { RequestLoadItemDataByID = function(id) record("item", id) end }
    C_QuestLog = { RequestLoadQuestByID = function(id) record("quest", id) end }
    C_Spell = { RequestLoadSpellData = function(id) record("spell", id) end }
    C_TooltipInfo = { GetHyperlink = function(link)
        local id = tonumber(link:match("%-(%d+)%-0000000000$"))
        if record("npc", id) == 2 then return { lines = { { leftText = "Retail name" } } } end
    end }
    C_MountJournal = { GetMountInfoByID = function(id) record("mount", id); return "Mount", 92007 end }
    C_CurrencyInfo = { GetCurrencyInfo = function(id) record("currency", id) end }
    GetAchievementInfo = function(id) record("achievement", id) end
    GetQuestLink = nil
    atlas.mapName = function(id) record("zone", id) end
    atlas.guideEntityLoaded = function(kind, id) assert(kind == "npc"); loaded[id] = true end

    local function tick()
        local nextTimer = table.remove(pending, 1)
        assert(nextTimer and nextTimer[1] > 0)
        perTick = 0
        nextTimer[2]()
        assert(perTick <= 4, "prefetch must limit the number of references processed per slice")
    end
    local mount, other = { id = 92001, spell = 92001 }, { id = 92002, spell = 92002 }
    atlas.mountGuides[mount.id] = { spell = mount.spell, points = {
        { npc = 92010 }, { npc = 92011, phasedNpcName = true, englishNpcName = "Phase name" },
    }, collection = { introText = "{item:92016}", englishIntroText = "{item:92018} {achievement:92019} {item:92005}" },
    sections = {
        { englishText = "{item:92005} {item:92005:Item} {quest:92006} {spellName:92007} {mount:92008} "
            .. "{npc:1} {npc:2} {npcIDs:92010,92012:NPC} {zone:92013} |Hachievement:92014|h[Name]|h {currency:92015:Token}",
            text = "{item:92016}" },
    } }
    atlas.mountGuides[other.id] = { spell = other.spell, sections = { { englishText = "{npcID:92017}" } } }
    local progress = { sections = { { progressQuest = { id = 92003 }, progressAlternatives = {
        { progressQuest = { id = 92003 } }, { progressQuest = { id = 92004 } },
    } } } }

    atlas.prefetchMountGuide(other)
    atlas.prefetchMountGuide(mount, progress)
    atlas.prefetchMountGuide(mount, progress)
    assert(#pending == 1 and next(calls) == nil)
    tick()
    assert(calls.quest92003 == 1 and calls.quest92004 == 1 and not calls.npc92017)
    atlas.sourceQuestReference(92003, "Quest")
    assert(calls.quest92003 == 1, "foreground quest access must join the pending background request")
    local count = #pending
    onLoad(nil, "QUEST_DATA_LOAD_RESULT", 92004, true)
    assert(#pending == count, "a background-only response must not queue a card refresh")
    for _ = 1, 25 do if #pending > 0 then tick() end end
    assert(#pending == 0)
    for _, key in ipairs({ "item92005", "quest92006", "spell92007", "mount92008", "zone92013", "achievement92014",
        "currency92015", "item92018", "achievement92019" }) do
        assert(calls[key] == 1, key .. " must be prefetched once")
    end
    assert(calls.npc92010 == 2 and calls.npc92012 == 2 and loaded[92010] and loaded[92012])
    assert(not calls.npc92011 and not calls.item92016)
    atlas.sourceItemReference(92005, "Item")
    atlas.sourceSpellReference(92007, "Spell")
    assert(calls.item92005 == 1 and calls.spell92007 == 1)
    atlas.prefetchMountGuide(mount, progress)
    assert(#pending == 0, "rerendering a completed selection must not enqueue new work")

    atlas.prefetchMountGuide(other)
    tick()
    assert(calls.npc92017 == 1 and #pending == 1)
    atlas.prefetchMountGuide(nil)
    tick()
    assert(calls.npc92017 == 1 and #pending == 0 and not loaded[92017])

    C_Timer, C_Item, C_QuestLog, C_Spell, C_TooltipInfo = oldTimer, oldItem, oldQuest, oldSpell, oldTooltip
    C_MountJournal, C_CurrencyInfo, GetAchievementInfo, GetQuestLink = oldMount, oldCurrency, oldAchievement, oldQuestLink
    atlas.mapName, atlas.guideEntityLoaded = oldMap, oldLoaded
    atlas.mountGuides[mount.id], atlas.mountGuides[other.id] = nil, nil
end

do
    local original = MountAtlasAccountDB
    MountAtlasAccountDB = { existing = true }
    local step = { englishTitle = "First step", completionFlag = { id = 123 } }
    local hidden = { englishTitle = "Hidden flags", completionAll = { { 456, 457 }, 458 } }
    local active = { englishTitle = "Open guide", completionStep = { 555, 556 } }
    local logout = { englishTitle = "Last hidden flag", completionFlag = { id = 777 } }
    local logoutDone = false
    local sweep, hiddenQueries, hiddenDone, activeDone = nil, 0, false, false
    local manualOnly = { englishTitle = "Read the directions" }
    local mountStep = { englishTitle = "Collect the mount", completionMount = 100 }
    local confirmed, pending, eventHandler, subscriptions, queries = nil, nil, nil, {}, 0
    local owned, mountQueries = false, 0
    local fragments, countQueries = 599, 0
    local bagStep = { englishTitle = "Collect the bone fragments", countComplete = function() return fragments >= 600 end }
    local token = atlas.mountGuides[2778].sections[2]
    local probe = { mountGuides = { [100] = { sections = { step, manualOnly, mountStep, bagStep } },
            [102] = { sections = { hidden, logout } }, [103] = { sections = { active } },
            [2778] = { sections = { token } } },
        progressGuideSectionCompleted = function(section)
            if section == hidden then hiddenQueries = hiddenQueries + 1; return hiddenDone end
            if section == active then return activeDone end
            if section == logout then return logoutDone end
            if section == token then return fragments > 0 end
            if section == bagStep then countQueries = countQueries + 1; return section.countComplete() end
            if section == mountStep then mountQueries = mountQueries + 1; return owned end
            assert(section == step)
            queries = queries + 1
            return confirmed
        end }
    local env = setmetatable({
        CreateFrame = function() return {
            RegisterEvent = function(_, event) subscriptions[event] = true end,
            UnregisterEvent = function(_, event) subscriptions[event] = nil end,
            SetScript = function(_, _, handler) eventHandler = handler end,
        } end,
        C_Timer = { After = function(delay, callback)
            if delay > 0 then assert(not sweep); sweep = callback
            else assert(not pending); pending = callback end
        end },
    }, { __index = _G })
    setfenv(assert(loadfile("Core/GuideProgress.lua")), env)("PawAtlas", probe)
    local function flush()
        local callback = pending
        pending = nil
        callback()
    end
    for _, guide in pairs(atlas.mountGuides) do
        local keys = {}
        for _, section in ipairs(guide.sections) do
            local key = section.key or section.englishTitle
            assert(type(key) == "string" and key ~= "" and not keys[key], "manual guide marks need distinct stable keys")
            keys[key] = true
        end
    end
    eventHandler(nil, "PLAYER_ENTERING_WORLD")
    assert(not subscriptions.QUEST_LOG_UPDATE and not pending and not probe.guideStepMarked(100, step))
    MountAtlasAccountDB.guideSteps = { [101] = { [step.englishTitle] = true } }
    assert(probe.guideStepMarked(101, { title = "Первый шаг", englishTitle = step.englishTitle }))
    MountAtlasAccountDB.settings = { guideAutoMarks = true }
    probe.applyGuideAutoMarks()
    assert(subscriptions.QUEST_LOG_UPDATE and subscriptions.QUEST_TURNED_IN)
    flush()
    assert(not MountAtlasAccountDB.guideAutoSteps and queries == 1 and mountQueries == 1)
    assert(subscriptions.BAG_UPDATE_DELAYED and countQueries == 1 and not probe.guideStepMarked(100, bagStep))
    fragments = 600
    eventHandler(nil, "BAG_UPDATE_DELAYED")
    flush()
    assert(probe.guideStepMarked(100, bagStep) and countQueries == 2 and queries == 1)
    assert(probe.guideStepMarked(2778, token) and not MountAtlasAccountDB.guideAutoSteps[2778])
    fragments = 0
    assert(not probe.guideStepMarked(2778, token), "a different character must not inherit another's trophy")
    probe.setGuideStepMarked(2778, token, true)
    assert(probe.guideStepMarked(2778, token), "manual marks take priority over live progress")
    probe.setGuideStepMarked(2778, token, nil)
    assert(not probe.guideStepMarked(2778, token))
    probe.setGuideStepMarked(100, step, false)
    confirmed = true
    eventHandler(nil, "QUEST_TURNED_IN", 123)
    eventHandler(nil, "QUEST_LOG_UPDATE")
    flush()
    assert(MountAtlasAccountDB.guideAutoSteps[100][step.englishTitle] and queries == 2 and mountQueries == 1)
    assert(hiddenQueries == 1 and sweep, "the turn-in inspects only its indexed steps")
    eventHandler(nil, "QUEST_TURNED_IN", 457)
    flush()
    assert(hiddenQueries == 2, "nested alternatives are indexed for immediate turn-ins")
    activeDone, hiddenDone = true, true
    for _ = 1, 10 do eventHandler(nil, "QUEST_LOG_UPDATE") end
    assert(not pending and hiddenQueries == 2, "quest log bursts share one delayed sweep")
    assert(probe.observeGuideQuests(103) and probe.guideStepMarked(103, active), "the visible guide refreshes immediately")
    assert(hiddenQueries == 2, "a visible guide does not query other mounts")
    sweep()
    sweep = nil
    flush()
    assert(hiddenQueries == 3 and probe.guideStepMarked(102, hidden), "a hidden flag is saved without a turn-in")
    owned = true
    eventHandler(nil, "NEW_MOUNT_ADDED")
    eventHandler(nil, "MOUNT_JOURNAL_SEARCH_UPDATED")
    flush()
    assert(probe.guideStepMarked(100, mountStep) and queries == 2 and mountQueries == 2)
    local marked, manual = probe.guideStepMarked(100, step)
    assert(marked == false and manual)
    probe.setGuideStepMarked(100, step, nil)
    marked, manual = probe.guideStepMarked(100, step)
    assert(marked and not manual and not probe.guideStepMarked(100, manualOnly))
    confirmed = false
    eventHandler(nil, "QUEST_LOG_UPDATE")
    assert(sweep and not pending and probe.guideStepMarked(100, step))
    logoutDone = true
    eventHandler(nil, "PLAYER_LOGOUT")
    sweep()
    assert(not pending and probe.guideStepMarked(102, logout), "switching characters flushes the last delayed observation once")
    MountAtlasAccountDB.settings.guideAutoMarks = false
    probe.applyGuideAutoMarks()
    assert(not subscriptions.QUEST_TURNED_IN and not subscriptions.BAG_UPDATE_DELAYED)
    assert(not probe.guideStepMarked(100, step) and probe.guideStepMarked(101, step))
    probe.setGuideStepMarked(100, manualOnly, true)
    assert(probe.guideStepMarked(100, manualOnly))
    probe.setGuideStepMarked(100, manualOnly, nil)
    probe.setGuideStepMarked(101, step, nil)
    assert(MountAtlasAccountDB.existing and not MountAtlasAccountDB.guideSteps)
    MountAtlasAccountDB.settings.guideAutoMarks = true
    eventHandler(nil, "PLAYER_ENTERING_WORLD")
    assert(probe.guideStepMarked(100, step) and not pending)
    local revised = { englishTitle = step.englishTitle, autoKey = "revised-condition" }
    assert(not probe.guideStepMarked(100, revised), "old automatic proof cannot satisfy a stricter condition")
    probe.setGuideStepMarked(100, revised, true)
    local priorMarked, priorManual = probe.guideStepMarked(100, step)
    assert(priorMarked and priorManual, "manual evidence keeps its original key")
    MountAtlasAccountDB = original
end

do
    local function checkPortrait(npc)
        assert((atlas.sourceNpcDisplayIDs[npc] or 0) > 0, "missing vendor portrait for NPC " .. npc)
    end
    for _, row in ipairs(atlas.journalVendorWaypoints) do
        for _, point in ipairs(row[5]) do checkPortrait(point[1]) end
    end
    local function checkMerchants(entry)
        if entry.npc then checkPortrait(entry.npc) end
        for _, child in pairs(entry) do
            if type(child) == "table" then checkMerchants(child) end
        end
    end
    checkMerchants(atlas.islandSalvage.merchants)
    checkMerchants(atlas.reviewedVendorOffers)
    checkMerchants(atlas.journalVendorCorrections)
    checkMerchants(atlas.saddlePurchases)
    checkMerchants(atlas.questRewardVendors)
    checkMerchants(atlas.covenantVariantVendors)
    checkMerchants(atlas.covenantPurchaseAlternatives)
    checkMerchants(atlas.vendorAlternatives)
    checkMerchants(atlas.vendorTokenRules)
end

do
    local oldTooltipInfo, oldTimer, oldSecret = C_TooltipInfo, C_Timer, issecretvalue
    local oldLocale, oldLoaded = atlas.getLocale, atlas.guideEntityLoaded
    local oldEventReady, eventRefreshes = atlas.eventSourceNamesReady, 0
    local mount = { id = 91001, spell = 91001 }
    local npc = { npc = 91002, x = 0.25, y = 0.5, npcName = "Запасное имя", englishNpcName = "Fallback name" }
    local unnamed = { npc = 91003, x = 0.25, y = 0.5 }
    local guide = { spell = mount.spell, points = { npc, unnamed } }
    local section = {
        npcTitle = true, point = 1,
        text = "{npc:1} {point:1} {npc:2} {npcID:91002}",
        englishText = "{npc:1} {point:1} {npc:2} {npcID:91002:Name without coordinates}",
    }
    atlas.mountGuides[mount.id] = guide
    local requests, loaded, pending, title = {}, {}, {}, "Restricted name"
    C_Timer = { After = function(_, callback) pending[#pending + 1] = callback end }
    issecretvalue = function(value) return value == "Restricted name" end
    C_TooltipInfo = { GetHyperlink = function(link)
        local id = tonumber(link:match("^unit:Creature%-0%-0%-0%-0%-(%d+)%-0000000000$"))
        assert(id == npc.npc or id == unnamed.npc)
        requests[id] = (requests[id] or 0) + 1
        if id == npc.npc then return { lines = { { leftText = title } } } end
        return { lines = {} }
    end }
    atlas.guideEntityLoaded = function(kind, id)
        assert(kind == "npc")
        loaded[#loaded + 1] = id
    end
    atlas.eventSourceNamesReady = function() eventRefreshes = eventRefreshes + 1 end

    local text = atlas.mountGuideSectionText(mount, section)
    assert(atlas.mountGuideSectionTitle(section, guide.points) == "Fallback name")
    assert(select(2, atlas.eventCreatureName(npc.npc)) and select(2, atlas.eventCreatureName(unnamed.npc)))
    assert(text:find("|Hpawatlasnpc:91001:1|hFallback name|h", 1, true))
    assert(text:find("|Hpawatlasnpcid:91001:91002|hName without coordinates|h", 1, true))
    local _, markers = text:gsub("|Hpawatlaspoint:91001:1|h", "")
    assert(markers == 1 and text:find("|Hpawatlaspoint:91001:2|h", 1, true))
    assert(not text:find("|Hpawatlasnpc:91001:2|h", 1, true))
    assert(not text:find("Restricted name", 1, true))
    atlas.getLocale = function() return "ruRU" end
    assert(atlas.guideNpcName(npc) == "Запасное имя")
    assert(atlas.pointTargetLabel(npc, npc.npcName) == npc.npcName)
    assert(requests[npc.npc] == 1 and requests[unnamed.npc] == 1 and #pending == 1)

    title = "Имя Retail"
    while #pending > 0 do table.remove(pending, 1)() end
    assert(#loaded == 1 and loaded[1] == npc.npc)
    assert(atlas.mountGuideSectionTitle(section, guide.points) == title)
    assert(eventRefreshes == 2 and atlas.eventCreatureName(npc.npc) == title
        and not select(2, atlas.eventCreatureName(unnamed.npc)), "both a successful load and exhausted retries release event consumers")
    local variants = { text = "{npcIDs:91003,91002:Общее имя}" }
    assert(atlas.mountGuideSectionText(mount, variants):find("|Hpawatlasnpcid:91001:91002|hИмя Retail|h", 1, true))
    text = atlas.mountGuideSectionText(mount, section)
    assert(text:find("|Hpawatlasnpc:91001:1|hИмя Retail|h", 1, true))
    assert(atlas.pointTargetLabel(npc, npc.npcName) == title)
    assert(atlas.pointTargetLabel({ npc = npc.npc, boss = npc.npcName, kind = "caveEntrance" }) == title)
    assert(atlas.pointTargetLabel({ npc = npc.npc, boss = "Таверна", npcName = npc.npcName }) == "Таверна")
    npc.phasedNpcName = true
    assert(atlas.mountGuideSectionTitle(section, guide.points) == "Запасное имя")
    assert(atlas.pointTargetLabel(npc, npc.npcName) == npc.npcName)
    assert(atlas.guideNpcName(npc) == "Запасное имя", "a verified quest-phase name takes precedence over the generic creature tooltip")
    npc.phasedNpcName = nil
    assert(text:find("|Hpawatlasnpcid:91001:91002|hИмя Retail|h", 1, true))
    assert(requests[npc.npc] == 2 and requests[unnamed.npc] == 7 and #pending == 0)

    guide.points = nil
    local noPoint = { text = "{npc:0:Рассказчик}", englishText = "{npc:0:Narrator}" }
    assert(atlas.mountGuideSectionText(mount, noPoint):find("|Hpawatlasnpc:91001:0|hРассказчик|h", 1, true))
    atlas.mountGuides[mount.id] = nil
    C_TooltipInfo, C_Timer, issecretvalue = oldTooltipInfo, oldTimer, oldSecret
    atlas.getLocale, atlas.guideEntityLoaded = oldLocale, oldLoaded
    atlas.eventSourceNamesReady = oldEventReady
end

do
    local oldTooltip, oldTimer, oldLocale, oldRefresh = C_TooltipInfo, C_Timer, atlas.getLocale, atlas.refreshDetails
    local npc = atlas.dropSourceInfo[393]
    local ready, refreshes, retry = false, 0, nil
    assert(npc.npc == 50062 and npc.map == 207)
    atlas.getLocale = function() return "ruRU" end
    atlas.refreshDetails = function(cardOnly)
        assert(cardOnly == true)
        refreshes = refreshes + 1
    end
    C_TooltipInfo = { GetHyperlink = function(link)
        assert(link == "unit:Creature-0-0-0-0-50062-0000000000")
        return { lines = ready and { { leftText = "имя Эонакса из клиента" } } or {} }
    end }
    C_Timer = { After = function(_, callback) retry = callback end }
    assert(atlas.pointTargetLabel(npc, npc.boss) == "Эонакс" and retry)
    ready = true
    retry()
    assert(refreshes == 1 and atlas.pointTargetLabel(npc, npc.boss) == "имя Эонакса из клиента")
    C_TooltipInfo, C_Timer, atlas.getLocale, atlas.refreshDetails = oldTooltip, oldTimer, oldLocale, oldRefresh
end

local reward, purchaseInfo, directInfo = 168055, false, true
local offensiveID, offensiveDone
local vendorAchievements = { [15035]=true, [62563]=true, [62873]=true, [62874]=true, [63264]=true }
function GetAchievementInfo(id, index)
    calls, elapsed = calls + 1, elapsed + 1
    if index then
        local names = { [91] = "Shared Season", [92] = "Shared Season", [93] = "Double Meaning!", [94] = "Double Meaning?" }
        return index, names[index] or "Achievement " .. index
    end
    if id == 63690 and not purchaseInfo then return end
    if id == 13517 and not directInfo then return end
    if vendorAchievements[id] then
        if id == 15035 and offensiveID then return offensiveID, "On the Offensive", 15, offensiveDone end
        return
    end
    return id, id == 13517 and "Two Sides to Every Tale" or "Achievement " .. id
end
function GetAchievementCategory() return 1 end
function GetCategoryInfo() return "Achievements", -1 end
function GetCategoryList() categoryQueries = categoryQueries + 1; return { 1 } end
function GetCategoryNumAchievements() countQueries = countQueries + 1; return 100 end
C_AchievementInfo = { GetRewardItemID = function(id) return id == 13517 and reward end }
C_MountJournal = {
    GetMountFromItem = function(item) return ({ [168055] = 1245, [168056] = 1246 })[item] end,
    GetMountInfoByID = function(id) return "Mount", ({ [1245] = 295387, [1246] = 295386, [1600] = 370620 })[id] end,
}
local function has(text, expected) assert(text:find(expected, 1, true), expected .. " missing in " .. text) end
do
    local links = { openPlace = function(view) assert(view.journalInstance == 1012) end }
    assert(loadfile("Core/Links.lua"))("PawAtlas", links)
    local originalLocale, originalInstanceLink, originalInstanceInfo = atlas.getLocale, atlas.sourceJournalInstanceLink, EJ_GetInstanceInfo
    atlas.sourceJournalInstanceLink = links.sourceJournalInstanceLink
    local guide = assert(atlas.mountGuides[1028])
    local mount = { id = 1028, spell = guide.spell }
    for locale, title in pairs({ ruRU = "ЗОЛОТАЯ ЖИЛА!!!", enUS = "The MOTHERLODE!!" }) do
        atlas.getLocale = function() return locale end
        EJ_GetInstanceInfo = nil
        local fallback = atlas.mountGuideSectionText(mount, guide.sections[2])
        has(fallback, "|Hpawatlasjournal:1012|h[" .. title .. "]|h")
        has(fallback, "|Hitem:161135")
        has(fallback, "|Hpawatlaspoint:1028:1|h")
        has(fallback, "|Hpawatlaspoint:1028:2|h")
        assert(links.openSourceReference(fallback:match("|H(pawatlasjournal:1012)|h")))
        EJ_GetInstanceInfo = function(id)
            assert(id == 1012)
            return title, nil, nil, nil, nil, nil, nil, "|cff66bbff|Hjournal:0:1012:0|h[The MOTHERLODE!!]|h|r"
        end
        local native = atlas.mountGuideSectionText(mount, guide.sections[2])
        has(native, "|Hjournal:0:1012:0|h[" .. title .. "]|h")
        has(atlas.sourceInlineLinks("{journal:1012:в шахте}"), "|Hjournal:0:1012:0|h[в шахте]|h")
        assert(links.openSourceReference(native:match("|H(journal:0:1012:0)|h")))
    end
    atlas.getLocale, atlas.sourceJournalInstanceLink, EJ_GetInstanceInfo = originalLocale, originalInstanceLink, originalInstanceInfo
end
do
    local oldCurrency, oldFaction, oldCovenant = C_CurrencyInfo, C_Reputation, C_Covenants
    local function render()
        return atlas.sourceGuideText({ id = 331 }, "{currency:241} {faction:1094} {covenant:1} {covenant:1:Кирий} {object:194618}")
    end
    C_CurrencyInfo, C_Reputation, C_Covenants = nil, nil, nil
    local cold = render()
    has(cold, "Champion's Seal")
    has(cold, "The Silver Covenant")
    has(cold, "Lance Rack")
    has(atlas.sourceInlineLinks(atlas.guaranteedRewards[2713].condition), "|Hpawatlasobject:614483|h")
    has(atlas.sourceInlineLinks(atlas.guaranteedRewards[2786].condition), "|Hpawatlasobject:539047|h")
    C_CurrencyInfo = { GetCurrencyInfo = function(id) if id == 241 then return { name = "Live currency" } end end }
    C_Reputation = { GetFactionDataByID = function(id) if id == 1094 then return { name = "Live faction" } end end }
    C_Covenants = { GetCovenantData = function(id) if id == 1 then return { name = "LiveCovenant" } end end }
    local live = render()
    has(live, "Live currency")
    has(live, "Live faction")
    has(live, "LiveCovenant")
    has(live, "Кирий")
    C_CurrencyInfo, C_Reputation, C_Covenants = oldCurrency, oldFaction, oldCovenant
end
do
    local coin = "|TInterface\\MoneyFrame\\UI-GoldIcon:0|t"
    local gold = " |TInterface\\MoneyFrame\\UI-GoldIcon:0:0|t"
    local function coinLink(amount, caption)
        return "|Hpawatlascoin:" .. (amount * 10000) .. "|h" .. caption .. gold .. "|h"
    end
    local guideGold = " |TInterface\\MoneyFrame\\UI-GoldIcon:14:14|t|h"
    local guide = atlas.sourceGuideText({ id = 1313 }, "{gold:3000} / {gold:500000}")
    has(guide, "|Hpawatlascoin:30000000|h3000" .. guideGold)
    has(guide, "|Hpawatlascoin:5000000000|h500000" .. guideGold)
    local locale = atlas.getLocale
    atlas.getLocale = function() return "ruRU" end
    local expected = "Цена: " .. coinLink(500000, "500 000") .. " (Не хватает: " .. coinLink(484517, "484 517") .. ")"
    for _, price in ipairs({ "500000", "500 000", "500 000" }) do
        assert(atlas.displaySourceText("Цена: " .. price .. coin .. " (Не хватает: 484517" .. coin .. ")", true) == expected)
    end
    assert(atlas.displaySourceText(expected, true) == expected, "price and shortage links survive redraw")
    local colored = "Цена: |cffff0000500" .. coin .. "|r"
    local coloredResult = atlas.displaySourceText(colored, true)
    has(coloredResult, "|cffff0000" .. coinLink(500, "500") .. "|r")
    assert(atlas.displaySourceText(coloredResult, true) == coloredResult, "colored gold links survive redraw")
    local silver, copper = coin:gsub("Gold", "Silver"), coin:gsub("Gold", "Copper")
    local oldMoney, oldLabel = GetMoney, atlas.L
    local price = "2" .. coin .. " 88" .. silver .. " 26" .. copper
    for _, language in ipairs({ "ruRU", "enUS" }) do
        atlas.getLocale = function() return language end
        atlas.L = function(key, ...) return atlas.localeText(language, key, ...) end
        local function card(balance)
            GetMoney = function() return balance end
            return atlas.decorateSource({ id = 1313, journalSourceRaw = atlas.L("SOURCE_COST") .. ": " .. price })
        end
        local missing = language == "ruRU" and "(Не хватает: " or "(Missing: "
        local oneCopperShort = card(28825)
        has(oneCopperShort, coinLink(2, "2") .. " 88" .. gold:gsub("Gold", "Silver") .. " 26" .. gold:gsub("Gold", "Copper"))
        has(oneCopperShort, missing .. coinLink(1, "1") .. ")")
        has(card(18826), missing .. coinLink(1, "1") .. ")")
        has(card(18825), missing .. coinLink(2, "2") .. ")")
        local exact = card(28826)
        assert(not exact:find(missing, 1, true) and exact:find("ui-questtracker-tracker-check", 1, true))
    end
    GetMoney, atlas.L = oldMoney, oldLabel
    atlas.getLocale = locale
    has(atlas.displaySourceText("Цена: 1000000" .. coin), "1,000,000" .. gold)
    for _, row in ipairs({ {864, 229385, "Испытание Бань Лу", 46350}, {1545, 395644, '"Шепот ветра"', 72512} }) do
        has(atlas.decorateSource({id=row[1], spell=row[2], journalSourceRaw="Задание: " .. row[3]}), "|Hquest:" .. row[4] .. ":")
        assert(not atlas.decorateSource({id=row[1], spell=row[2], journalSourceRaw="Задание: Другое"}):find("|Hquest:"))
    end
end
do
    local previousItems, locale, held, other = C_Item, atlas.getLocale
    C_Item = { GetItemCount = function(id, bank, uses, reagents, account)
        if bank or uses or reagents or account then return 10 end
        return (id == held or id == other) and 1 or 0
    end }
    local current = { classification = { key = "loot", state = "current" } }
    local eggs = { [16] = 268730, [1407] = 184104, [1672] = 200879,
        [906] = 153190, [974] = 153190, [975] = 153190, [976] = 153190,
        [1438] = 184159, [1439] = 184159, [1440] = 184159 }
    local function checkBag(id, item, pauses)
        local mount = { id = id }
        held = nil
        assert(not atlas.heldAttemptItem(mount, current))
        held = item
        for _, language in ipairs({ "ruRU", "enUS" }) do
            atlas.getLocale = function() return language end
            local stage, note, _, paused = atlas.heldAttemptItem(mount, current)
            assert(stage.item == held and atlas.dataName(stage) and (paused == true) == pauses)
            assert(note == atlas.heldItemNotes[held][language == "ruRU" and "text" or "englishText"])
            assert(note == nil or note ~= "")
        end
    end
    for _, id in ipairs({ 538, 539, 540, 1043, 1311, 1313, 803, 1449, 1493 }) do
        checkBag(id, atlas.attemptStages[id].item.item, true)
    end
    for id, item in pairs(eggs) do checkBag(id, item, false) end
    checkBag(2119, 226683, false)
    checkBag(278, 39883, false)
    checkBag(278, 39878, false)
    local incubating, _, row = atlas.heldAttemptItem({id=278}, current)
    assert(incubating.item == 39878 and row == 39883, "the bag links the actual egg beside the opening target")
    other = 39883
    assert(atlas.heldAttemptItem({id=278}, current).item == 39883, "prefer the egg ready to open")
    assert(atlas.heldAttemptItem({id=278}, current, 39878).item == 39878, "the purchase row links the unhatched egg")
    assert(atlas.heldAttemptItem({id=278}, current, 39883).item == 39883, "the opening row links the cracked egg")
    other = nil
    assert(not atlas.heldAttemptItem({id=278}, current, 39883), "the opening row has no badge until the egg hatches")
    checkBag(1510, 187054, false)
    checkBag(1487, 187281, false)
    for _, pair in ipairs({
        { 94295, 94296, 538, 539, 540 }, { 153190, 153191, 906, 974, 975, 976 },
        { 184159, 184158, 1438, 1439, 1440 }, { 184104, 184103, 1407 },
        { 187181, 187182, 1449 }, { 268730, 260916, 16 }, { 200879, 198825, 1672 },
    }) do
        for i = 3, #pair do
            local mount = { id = pair[i] }
            held, other = pair[2], nil
            local ready, note, original, paused = atlas.heldAttemptItem(mount, current)
            assert(ready.item == held and original == pair[1] and ready.name and ready.englishName)
            assert(not paused and not note, "a mature egg alone does not pause another attempt")
            assert(not atlas.heldAttemptItem(mount, current, original), "the original row must not claim a mature egg")
            other = pair[1]
            local fresh, _, _, freshPaused = atlas.heldAttemptItem(mount, current, original)
            local hatched, _, _, readyPaused = atlas.heldAttemptItem(mount, current, held)
            assert(fresh.item == original and hatched.item == held and not readyPaused)
            assert((freshPaused == true) == (original == 94295 or original == 187181))
            local preferred, _, _, bothPaused = atlas.heldAttemptItem(mount, current)
            assert(preferred == ready and (bothPaused == true) == (other == 94295 or other == 187181))
            held = nil
            assert(not atlas.heldAttemptItem(mount, current, ready.item), "an unhatched egg does not light the mature row")
            held, other = nil, nil
            assert(not atlas.heldAttemptItem(mount, current))
        end
    end
    held = 174230
    assert(atlas.heldAttemptItem({id=1313}, {classification=current.classification, vendor=true}))
    assert(not atlas.heldAttemptItem({id=1313}, {classification=current.classification, blackMarket=true}))
    C_Item, atlas.getLocale = previousItems, locale
end
do
    local oldItem, inventory = C_Item, {}
    local names = { [169939] = "Ankoan Supplies", [169940] = "Unshackled Supplies" }
    C_Item = {
        GetItemCount = function(id, bank, charges, reagents, warbank)
            assert(bank == false and charges == false and reagents == false and warbank == false)
            return inventory[id] or 0
        end,
        GetItemInfo = function(id) return names[id] or ("Item " .. id) end,
    }
    local current = { classification = { key = "loot", state = "current" } }
    for id, row in pairs(atlas.lootItems) do
        if (row.basis == "open" or row.basis == "cage") and not atlas.islandSalvageMounts[id] then
            inventory[row.item] = 2
            assert(atlas.heldSourceContainer({ id = id }, current, row) == row)
            inventory[row.item] = 0
            assert(not atlas.heldSourceContainer({ id = id }, current, row))
        end
    end
    for id, stages in pairs(atlas.attemptStages) do
        local reward = stages.reward
        if reward and reward.method == "USE" and #reward.items > 1 then
            local choice = { classification = current.classification, islandSalvage = atlas.islandSalvageMounts[id] }
            for _, item in ipairs(reward.items) do
                inventory[item] = 1
                local rows = assert(atlas.heldSourceContainers({ id = id }, choice))
                assert(#rows == 1 and rows[1].item == item, "only the carried item of this source is shown")
                assert(not atlas.heldSourceContainers({ id = id }, choice, item), "already visible in the lower row")
                inventory[item] = nil
            end
        end
    end
    local mount = { id = 1477 }
    local row = atlas.lootItems[mount.id]
    inventory[185992] = 1
    assert(row.item == 185992 and atlas.heldSourceContainer(mount, current, row) == row)
    for _, choice in ipairs({
        { vendor = {} }, { blackMarket = true }, { contextOnly = true }, { keystoneChest = true },
        { view = { lootContainer = { objectIDs = { 185992 } } } }, { islandExpedition = true },
        { classification = { key = "quest", state = "current" } }, { separateSource = true },
        { classification = { state = "historical" } },
    }) do
        choice.classification = choice.classification or current.classification
        assert(not atlas.heldSourceContainer(mount, choice, row), "another source cannot gain the carried chest")
    end
    assert(not atlas.heldSourceContainer(mount, current, { item = 185992, basis = "teaching" }))
    assert(not atlas.heldSourceContainer({ id = 1476 }, current, row))
    inventory[169939], inventory[169940] = 1, 1
    for id, name in pairs(names) do
        local choice = { classification = current.classification, view = { journalSourceRaw = "Drop: " .. name } }
        local rows = assert(atlas.heldSourceContainers({ id = 1237 }, choice))
        assert(#rows == 1 and rows[1].item == id, "the current faction block owns only its supply item")
    end
    inventory[169430], inventory[97565] = 1, 1
    local market = { classification = { state = "current", subtype = "Чёрный рынок" } }
    for _, id in ipairs({ 111, 1039 }) do
        local rows = atlas.heldSourceContainers({ id = id, availability = atlas.legacySources[id] }, market)
        assert(#rows == 1 and rows[1].item == 169430)
    end
    assert(not atlas.heldSourceContainers({ id = 266, availability = atlas.legacySources[266] }, market))
    C_Item = oldItem
end
do
    local previousItems, previousCurrencies, previousMoney = C_Item, C_CurrencyInfo, GetMoney
    local held, currency, gold = 0, 5, 10000
    C_Item = { GetItemCount = function(id) assert(id == 174230); return held end }
    C_CurrencyInfo = { GetCurrencyInfo = function() return { quantity = currency } end }
    GetMoney = function() return gold end
    local scale = "1|Hitem:174230|h|Tscale:0|t|h"
    local function checked(price)
        local text = atlas.decorateSource({ id = 1313, journalSourceRaw = "Cost: " .. price })
        return text:find("ui-questtracker-tracker-check", 1, true) ~= nil
    end
    assert(not checked(scale))
    held = 1
    assert(checked(scale) and not checked(scale .. " + " .. scale))
    local mixed = scale .. " + 5|Hcurrency:1885|h[Offering]|h + 1|TInterface\\MoneyFrame\\UI-GoldIcon:0|t"
    assert(checked(mixed) and not checked(scale .. " or " .. scale))
    currency = 4
    assert(not checked(mixed))
    held = 0
    assert(not checked(scale), "consuming the scale removes the check")
    C_Item, C_CurrencyInfo, GetMoney = previousItems, previousCurrencies, previousMoney
end
for _, factionReward in ipairs({168055,168056}) do
    reward = factionReward
    for _, pair in ipairs({ {1245,295387}, {1246,295386} }) do
        local text = atlas.decorateSource({ id=pair[1], spell=pair[2], journalSourceRaw="Achievement: Two Sides to Every Tale" })
        has(text, "|Hachievement:13517|")
    end
end
assert(#timers == 0 and calls == 4, "exact candidates reuse their native row without beginning a catalog scan")
do
    directInfo = false
    has(atlas.decorateSource({ id=1245, spell=295387, journalSourceRaw="Achievement: Two Sides to Every Tale" }),
        '|Hachievement:13517|h"Two Sides to Every Tale"|h')
    directInfo = true
    local check = "ui-questtracker-tracker-check"
    for mountID, achievementID in pairs({ [1436]=15035, [1486]=15035, [1491]=15035, [1497]=15035,
        [2915]=62563, [2988]=62873, [2990]=62874, [3033]=63264 }) do
        local record = atlas.achievementSources[mountID]
        for _, locale in ipairs({ "name", "englishName" }) do
            local title = record.candidates[1][locale]
            local source = atlas.decorateSource({ id=mountID, spell=record.spell, vendorName="Merchant",
                journalSourceRaw="Achievement: " .. title })
            has(source, '|Hachievement:' .. achievementID .. '|h"' .. title .. '"|h')
            assert(not source:find(check, 1, true), "a cold verified link has no completion check")
        end
    end
    local function seller(spell, title)
        return { id=1491, spell=spell, purchaseRequirement=true, journalSourceRaw="Achievement: " .. title }
    end
    local purchase = seller(353873, '"On the Offensive"')
    offensiveID, offensiveDone = 15035, false
    has(atlas.decorateSource(purchase), "|cffffd200|Hachievement:15035|")
    offensiveID, offensiveDone = 15064, true
    assert(not atlas.decorateSource(purchase):find(check, 1, true), "completion from a different ID is ignored")
    offensiveID = 15035
    local completed = atlas.decorateSource(purchase)
    has(completed, "|cff999999")
    has(completed, '|Hachievement:15035|h"On the Offensive"|h')
    has(completed, check)
    assert(not atlas.decorateSource(seller(1, "On the Offensive")):find("|Hachievement:", 1, true))
    assert(not atlas.decorateSource(seller(353873, "Other purchase condition")):find("|Hachievement:", 1, true))
    assert(not atlas.sourceAchievementReward(purchase, purchase), "purchase criteria do not confirm a direct reward")
    offensiveID, offensiveDone = nil, nil
end
do
    local oldFaction, oldAchievementInfo, oldAPI, oldJournal = UnitFactionGroup, GetAchievementInfo, C_AchievementInfo, C_MountJournal
    local oldSourceLabel, oldCategories = atlas.isAchievementSourceLabel, GetCategoryList
    local rewards = { [62096] = 265656, [62103] = 265656, [15833] = 198654, [15834] = 198654,
        [8302] = 98104, [8304] = 98259, [5823] = 70909, [5824] = 70910, [64207] = 287513 }
    local rewardMounts = { [265656] = 2917, [198654] = 1654, [98104] = 548, [98259] = 549,
        [70909] = 422, [70910] = 423, [287513] = 3175 }
    local requirements = { [62096] = 600, [62103] = 600, [15833] = 500, [15834] = 500,
        [8302] = 200, [8304] = 200, [5823] = 150, [5824] = 150, [64207] = 4, [6] = 1 }
    local wins = { [5823] = 37, [5824] = 58 }
    local faction, quantity, criteriaLoaded, timewaysWeeks = "Neutral", 426, true, 0
    UnitFactionGroup = function(unit) assert(unit == "player"); return faction end
    GetCategoryList = nil
    GetAchievementInfo = function() end
    atlas.isAchievementSourceLabel = function(label) return label == "Achievement" end
    C_AchievementInfo = { GetRewardItemID = function(id) return rewards[id] end,
        IsValidAchievement = function(id) return criteriaLoaded and (requirements[id] ~= nil or id == 2136 or id == 12866) end }
    C_MountJournal = { GetMountFromItem = function(item) return rewardMounts[item] end }
    function GetAchievementNumCriteria(id)
        if id == 12866 then return 5 end
        if criteriaLoaded then return id == 2136 and 3 or 1 end
    end
    function GetAchievementCriteriaInfo(id, index)
        if id == 12866 then return "Visible faction group", 46, index == 2 end
        if id == 2136 then return "Meta objective", 8, index == 2 end
        if id == 64207 then return "Gain Mastery of Timeways", 27, timewaysWeeks == 4, timewaysWeeks, 4 end
        if wins[id] then return "Win ranked battlegrounds", 130, false, wins[id], requirements[id] end
        return "Obtain mounts", 75, nil, quantity, requirements[id]
    end
    local function progress(id, value, target)
        local current, required = atlas.achievementProgress(id)
        assert(current == value and required == target, "unexpected progress for achievement " .. id)
    end
    local factionCount, requiredFactions, reputationReady = atlas.achievementProgress(12866)
    assert(factionCount == nil and requiredFactions == nil and reputationReady,
        "visible faction groups cannot measure the 100 exalted reputations required by achievement 12866")
    local function verifyLink(mountID, title, id, routeFaction)
        local mount = { id = mountID, spell = atlas.achievementSources[mountID].spell }
        local route = { id = mount.id, spell = mount.spell, faction = routeFaction, journalSourceRaw = "Achievement: " .. title }
        local link = atlas.decorateSource(route)
        has(link, "|Hachievement:" .. id .. "|")
        assert(atlas.sourceAchievementReward(mount, route) == rewards[id])
        return tonumber(link:match("|Hachievement:(%d+)"))
    end
    local owl = { id = 2917, spell = 1276650, journalSourceRaw = "Achievement: Insurmountable Collection" }
    assert(not atlas.decorateSource(owl):find("|Hachievement:", 1, true))
    local oldRefresh, refreshed = atlas.refreshSourceDetails
    atlas.refreshSourceDetails = function() refreshed = atlas.decorateSource(owl) end
    faction = "Alliance"
    frames[1].callback(nil, "NEUTRAL_FACTION_SELECT_RESULT")
    assert(#timers == 1, "choosing a faction refreshes the already open achievement card")
    table.remove(timers, 1)[2]()
    has(refreshed, "|Hachievement:62103|")
    atlas.refreshSourceDetails = oldRefresh
    for _, row in ipairs({ { "Alliance", 62103, 15834, 423, "Veteran of the Horde II", 5824, "Horde" },
            { "Horde", 62096, 15833, 422, "Veteran of the Alliance II", 5823, "Alliance" } }) do
        faction = row[1]
        has(atlas.decorateSource(owl), "|Hachievement:" .. row[2] .. "|")
        progress(verifyLink(2917, "Insurmountable Collection", row[2]), 426, 600)
        progress(verifyLink(1654, "Приятной поездки!", row[3]), 426, 500)
        progress(verifyLink(row[4], row[5], row[6], row[7]), wins[row[6]], 150)
    end
    progress(verifyLink(2917, "Страховка на коллекцию", 62103, "Alliance"), 426, 600)
    progress(verifyLink(549, "Mount Parade", 8304), 200, 200)
    local timeways = verifyLink(3175, "Master of the Turbulent Timeways VI", 64207)
    has(atlas.decorateSource({ id = 3175, spell = 1323203,
        journalSourceRaw = 'Достижение: "Укротитель бурных потоков времени VI"' }), "|Hachievement:64207|")
    progress(timeways, 0, 4)
    timewaysWeeks = 2
    progress(timeways, 2, 4)
    timewaysWeeks = 4
    progress(timeways, 4, 4)
    progress(2136, 1, 3)
    progress(6)
    progress(999999)
    quantity = 0
    progress(62096, 0, 600)
    quantity = nil
    progress(62096)
    criteriaLoaded = false
    progress(62096)
    has(atlas.decorateSource(owl), "|Hachievement:62096|")
    assert(not atlas.sourceAchievementReward(owl, owl), "the retained identity alone does not establish a reward")
    local parade = { id = 549, spell = 142478, journalSourceRaw = 'Достижение: "Парад ездовых животных"' }
    C_MountJournal.GetMountInfoByID = function() return "Mount", 142478, nil, nil, nil, nil, nil, true, 1 end
    has(atlas.decorateSource(parade), "|Hachievement:8304|")
    parade.faction = "Орда"
    has(atlas.decorateSource(parade), "|Hachievement:8302|")
    parade.faction = nil
    has(atlas.decorateSource(parade), "|Hachievement:8304|")
    UnitFactionGroup, GetAchievementInfo, C_AchievementInfo, C_MountJournal = oldFaction, oldAchievementInfo, oldAPI, oldJournal
    GetAchievementNumCriteria, GetAchievementCriteriaInfo = nil, nil
    atlas.isAchievementSourceLabel, GetCategoryList = oldSourceLabel, oldCategories
end
assert(#timers == 0 and categoryQueries == 0, "verified claims stay outside category discovery")
local beforeUnknown = calls
local unknown = atlas.decorateSource({ id=999999, journalSourceRaw="Achievement: Unresolved" })
assert(not unknown:find("|Hachievement:"), "unknown achievement must not acquire an invented ID")
assert(calls == beforeUnknown and categoryQueries == 0, "cold rendering does not synchronously request or enumerate categories")
local purchase = { id=3005, purchaseRequirement=true,
    journalSourceRaw="Achievement: |Hachievement:63690|hMidnight Keystone Myth: Season 2|h" }
local cold = atlas.decorateSource(purchase)
has(cold, '|Hachievement:63690|h"Midnight Keystone Myth: Season 2"|h')
assert(categoryQueries == 0 and #timers == 1, "the exact link opens before the deferred global index")
local timer = table.remove(timers, 1)
local beforeScan = calls
timer[2]()
assert(categoryQueries == 1 and calls - beforeScan <= 2, "first scan tick exceeds the elapsed time budget")
assert(#timers > 0, "scan must yield before finishing the catalog")
purchaseInfo = true
local warm = atlas.decorateSource(purchase)
has(warm, '|Hachievement:63690|h"Achievement 63690"|h')
assert(#timers > 0, "the direct link is available on repeat while the full index still runs")
local unlinked = atlas.decorateSource({ id=3005, purchaseRequirement=true, journalSourceRaw="Achievement: Unresolved" })
assert(not unlinked:find("|Hachievement:",1,true), "plain purchase requirement does not resolve loosely by name")
while #timers > 0 do table.remove(timers, 1)[2]() end
assert(countQueries == 1, "a complete category count persists between scan ticks")
local fallbackAchievement = { id=999999, journalSourceRaw="Achievement: Achievement 100" }
has(atlas.decorateSource(fallbackAchievement), "|Hachievement:100|")
for _, title in ipairs({ "Shared Season", "Double Meaning." }) do
    local unresolved = atlas.decorateSource({ id=999999, journalSourceRaw = "Achievement: " .. title })
    assert(not unresolved:find("|Hachievement:", 1, true), "ambiguous name must not resolve: " .. title)
end
atlas.decorateSource({ id=999999, journalSourceRaw="Achievement: Unresolved" })
assert(#timers == 0, "an unresolved name does not repeat a completed scan")
frames[1].callback(nil, "ACHIEVEMENT_EARNED", 100, false)
has(atlas.decorateSource(fallbackAchievement), "|Hachievement:100|")
assert(categoryQueries == 1 and #timers == 1, "completion refreshes the card without rebuilding the achievement index")

do
    local oldInfo, oldLocale = GetAchievementInfo, atlas.getLocale
    local phase, language, queried = "cold", "enUS", 0
    function GetAchievementInfo(id)
        queried = queried + 1
        if phase == "warm" and id == 9713 then return id, "Awake the Drakes", 10, true end
    end
    function atlas.getLocale() return language end
    local beforeTimers = #timers
    for _, row in ipairs({
        { 664, 175700, 9713, "Drake Collector", "Коллекционер драконов" },
        { 1416, 339956, 15089, "Flawless Master", "Безупречное мастерство" },
        { 3021, 1297220, 63254, "Glory of the Venomous Abyss Raider", "Слава рейдеру Отравленной бездны" },
    }) do
        local mountID, spell, achievementID, english, russian = unpack(row)
        for _, entry in ipairs({ { "enUS", english }, { "ruRU", russian } }) do
            language = entry[1]
            local view = { id = mountID, spell = spell, journalSourceRaw = "Achievement: " .. entry[2] }
            has(atlas.decorateSource(view), "|Hachievement:" .. achievementID .. "|")
            assert(not atlas.sourceAchievementReward(view, view), "matching an exact ID leaves the live reward undecided")
        end
    end
    for _, entry in ipairs({ { "enUS", "Umbral Champion: Midnight Season One" }, { "ruRU", "Теневой защитник: 1-й сезон Midnight" } }) do
        language = entry[1]
        local archived = { id = 3069, spell = 1301775, unavailable = true, journalSourceRaw = "Achievement: " .. entry[2] }
        has(atlas.historicalAchievementSource(archived), "|Hachievement:63104|")
        assert(not atlas.decorateSource(archived):find("|Hachievement:", 1, true), "retired achievements belong in the source tooltip")
    end
    assert(queried == 8, "exact mount/spell and caption skip native title discovery and read live display data once")
    language, phase = "enUS", "warm"
    local drake = { id = 664, spell = 175700, journalSourceRaw = "Achievement: Drake Collector" }
    has(atlas.decorateSource(drake), '|Hachievement:9713|h"Awake the Drakes"|h')
    has(atlas.decorateSource(drake), "ui-questtracker-tracker-check")
    GetAchievementInfo = function(id)
        queried = queried + 1
        return id, "Renamed native title", 10, true
    end
    drake.journalSourceRaw = "Achievement: Renamed native title"
    has(atlas.decorateSource(drake), "|Hachievement:9713|")
    local beforeRevisit = queried
    has(atlas.decorateSource(drake), "|Hachievement:9713|")
    assert(queried == beforeRevisit + 1, "revisit reads current achievement state without resolving its ID again")
    drake.purchaseRequirement = true
    assert(not atlas.decorateSource(drake):find("|Hachievement:", 1, true), "an acquisition ID must stay out of purchase conditions")
    drake.purchaseRequirement, drake.spell = nil, 1
    assert(not atlas.decorateSource(drake):find("|Hachievement:", 1, true), "a reused mount ID must resolve its own spell")
    local wolf = { id = 558, spell = 148396, unavailable = true,
        journalSourceRaw = "Achievement: Ahead of the Curve: Garrosh Hellscream (10/25 player)" }
    local combined = atlas.historicalAchievementSource(wolf)
    has(combined, "|Hachievement:8398|")
    has(combined, "|Hachievement:8399|")
    local serpent = { id = 1282, spell = 305182, kind = "Достижение" }
    local choices = assert(atlas.achievementRouteChoices(serpent))
    assert(#choices == 2, "both verified routes are available with cold title and reward data")
    has(atlas.decorateSource(choices[1].view), "|Hachievement:13994|")
    has(atlas.decorateSource(choices[2].view), "|Hachievement:41929|")
    assert(not atlas.sourceAchievementReward(serpent, choices[1].view))
    assert(#timers == beforeTimers, "verified or explicitly disambiguated routes do not start the global scan")
    GetAchievementInfo, atlas.getLocale = oldInfo, oldLocale
end

do
    local previousAchievementInfo, previousFaction, previousAPI = GetAchievementInfo, UnitFactionGroup, C_AchievementInfo
    C_AchievementInfo = nil
    local infoLoaded, completed = false, false
    function GetAchievementInfo(id)
        if id == 5823 or id == 5824 then
            if infoLoaded then
                return id, id == 5823 and "Veteran of the Alliance II" or "Veteran of the Horde II", 10, completed
            end
        end
    end
    for _, row in ipairs({ { 422, 100332, 5823, "Horde", "Ветеран Альянса II", "Veteran of the Alliance II" },
            { 423, 100333, 5824, "Alliance", "Ветеран Орды II", "Veteran of the Horde II" } }) do
        local mountID, spell, id, faction, russian, english = unpack(row)
        UnitFactionGroup = function() return faction end
        for _, title in ipairs({ russian, english }) do
            local view = { id = mountID, spell = spell, journalSourceRaw = 'Achievement: "' .. title .. '"' }
            has(atlas.decorateSource(view), "|Hachievement:" .. id .. "|")
            assert(not atlas.sourceAchievementReward(view, view), "a known link alone does not confirm an item reward")
        end
    end
    infoLoaded, completed = true, true
    local done = atlas.decorateSource({ id = 423, spell = 100333, journalSourceRaw = 'Achievement: "Ветеран Орды II"' })
    has(done, "|Hachievement:5824|")
    has(done, "ui-questtracker-tracker-check")
    local unrelated = atlas.decorateSource({ id = 423, spell = 100333, journalSourceRaw = "Achievement: Something else" })
    assert(not unrelated:find("|Hachievement:", 1, true), "a different journal caption does not inherit the faction achievement")
    GetAchievementInfo, UnitFactionGroup, C_AchievementInfo = previousAchievementInfo, previousFaction, previousAPI
end

function GetQuestLink(id) return "|cffffff00|Hquest:"..id..":80|h[Quest "..id.."]|h|r" end
local quests = atlas.decorateSource({ id=1600, spell=370620,
    journalSourceRaw=atlas.journalSourceDetails[1600].source })
has(quests, "|Hquest:63490:")
has(quests, "|Hquest:65653:")
has(quests, "— для паладинов")
local newRoute = atlas.decorateSource({ id=1600, spell=370620, journalSourceRaw="Quest: New native route" })
assert(not newRoute:find("|Hquest:"), "changed source must not inherit old quest IDs")
local changed = atlas.decorateSource({ id=1600, spell=1, journalSourceRaw="Quest: Different quest" })
assert(not changed:find("|Hquest:"), "reused mount ID must not inherit quest IDs")
assert(changed == "Задание: Different quest", "an unidentified quest name is plain text")
assert(not quests:find("Controls\\Quest.tga",1,true), "quest names have no duplicate inline source icon")
local punctuation = atlas.decorateSource({ id=999999, journalSourceRaw="Quest: Look out!" })
assert(punctuation == "Задание: Look out!", "plain quest names retain punctuation")
assert(not punctuation:find("Controls\\Quest.tga",1,true), "ordinary quest prefix has no inline icon")
local mission = atlas.decorateSource({ id=1600, spell=370620, journalSourceRaw="Garrison Mission: Mission" })
assert(not mission:find("|Hquest:"), "a mission must not be treated as a normal quest")
assert(not mission:find("Controls\\Quest.tga",1,true), "garrison mission prefix has no duplicate inline icon")
local riverbeast = atlas.decorateSource({ id=631, spell=171826, journalSourceRaw=atlas.directMountGrants[631].englishText })
has(riverbeast, "|Hpawatlasmission:615|h[It's a Boat, It's a Plane, It's... Just a Riverbeast.]|h")
assert(not riverbeast:find("|Hquest:", 1, true), "a verified mission retains its own reference type")
do
    local requested, loaded, current, refreshed = {}, {}, 1600, nil
    local originalLocale = atlas.getLocale
    atlas.getLocale = function() return "ruRU" end
    C_QuestLog = { RequestLoadQuestByID=function(id) requested[id]=(requested[id] or 0)+1 end }
    GetQuestLink = function(id) if loaded[id] then return "|Hquest:"..id..":80|h[Loaded quest]|h" end end
    atlas.refreshSourceDetails=function() refreshed=current end
    local pending=atlas.decorateSource({id=1600,spell=370620,journalSourceRaw=atlas.journalSourceDetails[1600].source})
    for _, id in ipairs({ 63490, 65653 }) do
        local title = assert(atlas.referenceNames.quest[id])[1]
        has(pending, ("|Hquest:%d:0|h[%s]|h"):format(id, title))
    end
    assert(pending:find("— для паладинов", 1, true), "source qualifiers stay outside the link")
    atlas.decorateSource({id=1600,spell=370620,journalSourceRaw=atlas.journalSourceDetails[1600].source})
    assert(requested[63490]==1 and requested[65653]==1,"pending quest requests coalesce by exact ID")
    current=999999
    loaded[63490]=true
    frames[1].callback(nil,"QUEST_DATA_LOAD_RESULT",63490,true)
    local remaining=500
    while #timers>0 and remaining>0 do table.remove(timers,1)[2](); remaining=remaining-1 end
    assert(refreshed==current,"late quest response refreshes the current card, not its old owner")
    has(atlas.sourceQuestLink(63490),"|Hquest:63490:")
    frames[1].callback(nil,"QUEST_DATA_LOAD_RESULT",65653,false)
    atlas.sourceQuestLink(65653)
    assert(requested[65653]==1,"failed quest load does not create a retry loop")
    local retry = table.remove(timers)
    assert(retry and retry[1] > 0)
    retry[2]()
    assert(requested[65653] == 2, "one delayed retry after a transient quest load failure")
    frames[1].callback(nil,"QUEST_DATA_LOAD_RESULT",65653,false)
    atlas.sourceQuestLink(65653)
    assert(requested[65653] == 2, "a second failure does not schedule another request")
    local oldRefresh = atlas.refreshPendingCard
    local visible
    local function renderLateQuest() visible = atlas.sourceQuestReference(65653) end
    local dependencies = atlas.collectCardDependencies(renderLateQuest)
    has(visible, "|Hquest:65653:0|h[" .. assert(atlas.referenceNames.quest[65653])[1] .. "]|h")
    assert(dependencies.quest[65653], "the fallback stays visible and subscribed after the last retry")
    atlas.refreshPendingCard = function(kind, loadedID)
        if kind == "quest" and dependencies.quest[loadedID] then renderLateQuest() end
    end
    loaded[65653] = true
    frames[1].callback(nil, "QUEST_DATA_LOAD_RESULT", 65653, true)
    has(visible, "|Hquest:65653:80|h[Loaded quest]|h")
    assert(requested[65653] == 2, "a late success does not restart the retry budget")
    while #timers > 0 and timers[1][1] == 0 do table.remove(timers, 1)[2]() end
    atlas.refreshPendingCard = oldRefresh
    assert(atlas.sourceQuestLink(-1)==nil and requested[-1]==nil,"invalid quest ID is never requested")
    local grant = atlas.directMountGrants[221]
    local names, savedLocale = assert(atlas.referenceNames.quest[12687]), atlas.getLocale
    local russian = atlas.sourceInlineLinks(grant.text)
    atlas.getLocale = function() return "enUS" end
    local english = atlas.sourceInlineLinks(grant.englishText)
    atlas.getLocale = function() return "deDE" end
    has(atlas.sourceInlineLinks("{quest:12687}"), "|Hquest:12687:0|h[" .. names[2] .. "]|h")
    atlas.getLocale = savedLocale
    has(russian, "|Hquest:12687:0|h[" .. names[1] .. "]|h")
    has(english, "|Hquest:12687:0|h[" .. names[2] .. "]|h")
    assert(requested[12687] == 1, "cold inline references share one request")
    local oldTask = C_TaskQuest
    local oldAccount, oldLocale = MountAtlasAccountDB, GetLocale
    MountAtlasAccountDB = {}
    GetLocale = function() return "enUS" end
    C_TaskQuest = { GetQuestInfoByQuestID = function(id)
        if id == 42922 then return "World quest from the client", 123 end
    end }
    has(atlas.sourceInlineLinks("{quest:42922}"), "|Hquest:42922:0|h[World quest from the client]|h")
    C_TaskQuest = oldTask
    local saved = assert(MountAtlasAccountDB.questTitles, "remember a client title missing from the static data")
    MountAtlasAccountDB = { questTitles = saved }
    local cached, native = atlas.sourceQuestReference(42922)
    has(cached, "[World quest from the client]")
    assert(not native, "saved data must not prevent a later live update")
    GetLocale = function() return "deDE" end
    assert(not atlas.questTitleBackup(42922), "do not leak the cached client language")
    GetLocale = function() return "enUS" end
    loaded[42922] = true
    atlas.sourceQuestLink(42922)
    loaded[42922] = nil
    assert(atlas.questTitleBackup(42922) == "Loaded quest", "new native links replace the cached title")
    C_QuestLog.GetTitleForQuestID = function() return "Current title" end
    for _, id in ipairs({ 42922, 12687, 990007 }) do atlas.sourceQuestReference(id) end
    assert(saved.enUS[42922] == "Current title" and not saved.enUS[12687] and not saved.enUS[990007],
        "only catalog gaps can be saved")
    frames[1].callback(nil, "QUEST_DATA_LOAD_RESULT", 63953, true)
    assert(saved.enUS[63953] == "Current title" and not requested[63953],
        "a successful client load can fill a catalog gap without requesting the quest")
    C_QuestLog.GetTitleForQuestID = nil
    saved.enUS[42922] = "|Hitem:1|h[Bad link]|h"
    assert(not atlas.questTitleBackup(42922), "corrupted cache entries cannot inject links")
    MountAtlasAccountDB, GetLocale = oldAccount, oldLocale
    local raw = "Фраза «в кавычках» и {quest:0:неверный ID}."
    assert(atlas.sourceInlineLinks(raw) == "Фраза «в кавычках» и неверный ID.", "arbitrary quotation stays plain")

    local titles = { [71209] = "Beast of the Plains" }
    C_QuestLog.GetTitleForQuestID = function(id) return titles[id] end
    for _, row in ipairs({
        { 1545, 395644, 72512, "Ein leises Flüstern", 25 },
        { 1729, 408313, 75598, "Schneckenrennen", 7 },
        { 1639, 374247, 71196, "Einen Donnerrücken zähmen", 9 },
    }) do
        local mountID, spell, id, title, level = unpack(row)
        local mount = { id = mountID, spell = spell, journalSourceRaw = "Quest: " .. title }
        local body
        local function render() body = atlas.decorateSource(mount) end
        local dependencies = atlas.collectCardDependencies(render)
        assert(dependencies.quest[id] and requested[id] == 1 and not body:find("|Hquest:", 1, true))
        atlas.refreshPendingCard = function(kind, loadedID)
            if kind == "quest" and dependencies.quest[loadedID] then render() end
        end
        titles[id] = title
        frames[1].callback(nil, "QUEST_DATA_LOAD_RESULT", id, true)
        has(body, "|Hquest:" .. id .. ":0|h[" .. title .. "]|h")
        has(body, "Известность: " .. level)
        mount.spell = spell + 1
        render()
        assert(not body:find("|Hquest:", 1, true) and not body:find("Известность:", 1, true))
    end
    C_QuestLog.GetTitleForQuestID, atlas.refreshPendingCard, atlas.getLocale = nil, oldRefresh, originalLocale
end
do
    local requested, loaded = {}, {}
    C_Item = {
        GetItemInfo = function(id)
            if loaded[id] then return "Real item " .. id, "|cffa335ee|Hitem:" .. id .. ":0|h[Real item " .. id .. "]|h|r", loaded[id] end
        end,
        RequestLoadItemDataByID = function(id) requested[id] = (requested[id] or 0) + 1 end,
    }
    local source = "Bring {item:10:First item} and {item:20:Second item}; |Hitem:30|h[Existing link]|h."
    local formatted = atlas.sourceItemLinks(source)
    has(formatted, "Bring |Hitem:10|h[First item]|h and |Hitem:20|h[Second item]|h; |Hitem:30|h[Existing link]|h.")
    has(atlas.sourceItemLinks("Reward: {Item:10:First item}"), "Reward: |Hitem:10|h[First item]|h")
    atlas.sourceItemLinks(source)
    assert(requested[10] == 1 and requested[20] == 1 and requested[30] == nil, "exact item markup requests once")
    loaded[20] = 4
    frames[1].callback(nil, "ITEM_DATA_LOAD_RESULT", 20, true)
    has(atlas.sourceItemLinks(source), "|cffa335ee|Hitem:20:0|h[Real item 20]|h|r")
    assert(requested[20] == 1, "source links use the native cached quality link")
    C_Item.GetItemIconByID = function(id) if loaded[id] then return 1000 + id end end
    local decorated = atlas.cardItemIcons(atlas.sourceItemLinks(source))
    has(decorated, "|cffa335ee|Hitem:20:0|h|T1020:16:16|t [Real item 20]|h|r")
    has(decorated, "|Hitem:10|h[First item]|h")
    assert(atlas.cardItemIcons(decorated) == decorated and requested[10] == 1 and requested[30] == 1)
    C_Item.GetItemInfoInstant = function(id)
        if id == 10 then return id, nil, nil, nil, 1010 end
    end
    has(atlas.cardItemIcons(formatted), "|Hitem:10|h|T1010:16:16|t [First item]|h")
    local priced = "2 |Hitem:20|h|T1020:18:18|t|h"
    local withIcon = "|T1020:18:18|t |cffffffff|Hitem:20|h[Existing icon]|h|r"
    assert(atlas.cardItemIcons(priced) == priced)
    assert(atlas.cardItemIcons(withIcon) == "|T1020:18:18|t |cffa335ee|Hitem:20|h[Existing icon]|h|r")
    has(atlas.cardItemIcons("|T123:16:16|t |Hitem:20|h[Named item]|h"), "|Hitem:20|h|T1020:16:16|t [Named item]|h")
    local name, _, quality = atlas.sourceItemInfo(224025)
    assert(name == nil and quality == nil and requested[224025] == 1)
    assert(atlas.qualityText("Crackling Shard", quality) == "Crackling Shard")
    loaded[224025] = 4
    frames[1].callback(nil, "ITEM_DATA_LOAD_RESULT", 224025, true)
    quality = select(3, atlas.sourceItemInfo(224025))
    assert(atlas.qualityText("Crackling Shard", quality) .. " ×10" == "|cffa335eeCrackling Shard|r ×10")
    assert(atlas.mountDisplayQuality(2176) == 4 and requested[224025] == 1)
end
do
    local locale = "ruRU"
    local savedLocale = atlas.getLocale
    atlas.getLocale = function() return locale end
    local entry = atlas.lootItems[2779]
    assert(entry.item == 257225 and entry.name == "Упряжь боевой медведицы Сухокожих")
    assert(atlas.itemDisplayName(entry) == entry.name)
    assert(atlas.itemDisplayName(entry, "[Witherbark Warbear Harness]") == entry.name)
    assert(atlas.itemDisplayName(entry, "Witherbark Warbear Harness") == entry.name)
    assert(atlas.itemDisplayName(entry, "Имя из текущего клиента") == "Имя из текущего клиента")
    assert(atlas.itemDisplayName({ name = "[Untranslated]", englishName = "Untranslated" }) == nil)
    C_Item.GetItemInfo = function()
        return "[Witherbark Warbear Harness]", "|cffa335ee|Hitem:257225:0|h[Witherbark Warbear Harness]|h|r"
    end
    has(atlas.sourceItemLinks("{item:257225:" .. entry.name .. "}"),
        "|cffa335ee|Hitem:257225:0|h[" .. entry.name .. "]|h|r")
    local oldLocale, oldCurrency = GetLocale, C_CurrencyInfo
    GetLocale = function() return "enUS" end
    local title, native = atlas.itemDisplayName(entry, "Witherbark Warbear Harness")
    assert(native and title == "Witherbark Warbear Harness", "Russian UI keeps the English client's item name")
    has(atlas.sourceItemLinks("{item:257225:" .. entry.name .. "}"),
        "|cffa335ee|Hitem:257225:0|h[Witherbark Warbear Harness]|h|r")
    C_CurrencyInfo = { GetCurrencyInfo = function() return { name = "Champion's Seal" } end }
    has(atlas.sourceGuideText({ id = 331 }, "{currency:241:Печать чемпиона}"), "[Champion's Seal]")
    GetLocale, C_CurrencyInfo = oldLocale, oldCurrency
    local requests = 0
    local requestItem, itemIcon = C_Item.RequestLoadItemDataByID, C_Item.GetItemIconByID
    C_Item.RequestLoadItemDataByID = function(id) assert(id == 242708); requests = requests + 1 end
    C_Item.GetItemInfo = function() end
    local token = "{item:242708}"
    local placeholder = "|Hitem:242708|h[" .. atlas.itemReferenceName(242708) .. "]|h"
    for i = 1, 2 do
        assert(atlas.sourceItemLinks(token) == placeholder)
    end
    assert(requests == 1)
    local timerCount = #timers
    frames[1].callback(nil, "ITEM_DATA_LOAD_RESULT", 242708, false)
    frames[1].callback(nil, "ITEM_DATA_LOAD_RESULT", 242708, false)
    assert(atlas.sourceItemLinks(token) == placeholder and requests == 1 and #timers == timerCount + 1)
    local retry = table.remove(timers)
    assert(retry[1] > 0)
    retry[2]()
    assert(atlas.sourceItemLinks(token) == placeholder and requests == 2)
    frames[1].callback(nil, "ITEM_DATA_LOAD_RESULT", 242708, false)
    assert(atlas.sourceItemLinks(token) == placeholder and requests == 2 and #timers == timerCount)

    local russian = "|cnIQ1:|Hitem:242708:0|h[Коробка печенья]|h|r"
    local english = "|cffffffff|Hitem:242708:0|h[Box of Cookies]|h|r"
    C_Item.GetItemInfo = function(id)
        assert(id == 242708)
        if locale == "ruRU" then return "Коробка печенья", russian, 1 end
        return "Box of Cookies", english, 1
    end
    C_Item.GetItemIconByID = function(id) if id == 242708 then return 123456 end end
    assert(atlas.sourceItemLinks(token) == russian)
    assert(atlas.cardItemIcons(russian) == "|cnIQ1:|Hitem:242708:0|h|T123456:16:16|t [Коробка печенья]|h|r")
    C_Item.RequestLoadItemDataByID = requestItem
    locale = "enUS"
    assert(atlas.sourceItemLinks(token) == english)
    assert(atlas.cardItemIcons(english) == "|cffffffff|Hitem:242708:0|h|T123456:16:16|t [Box of Cookies]|h|r")
    C_Item.GetItemIconByID = itemIcon
    assert(atlas.itemDisplayName(entry) == entry.englishName)
    assert(atlas.itemDisplayName(entry, "Witherbark Warbear Harness") == entry.englishName)
    C_Item.GetItemInfo = function() end
    has(atlas.sourceItemLinks("{item:257225:Witherbark Warbear Harness}"), "|Hitem:257225|h[Witherbark Warbear Harness]|h")
    atlas.getLocale = savedLocale
end
do
    assert(loadfile("Core/Sources.lua"))("PawAtlas", atlas)
    do
        local oldPOI, oldDate, oldServer = C_AreaPoiInfo, C_DateAndTime, GetServerTime
        local pins, reads, now, reset = { [2025] = { 7602 } }, 0, 360300, 367300
        GetServerTime = function() return now end
        C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return reset - now end }
        C_AreaPoiInfo = { GetAreaPOIForMap = function(map)
            reads = reads + 1
            return pins[map]
        end }
        local hover = {}
        local function surge() return atlas.zoneRotationInfo("dreamsurge", hover) end
        assert(surge()[1].map == 2025)
        for tick = 1, 10 do
            now = now + 1
            local info = surge()[1]
            assert(info.remaining == 7000 - tick and info.portal == 1500 - tick)
        end
        assert(reads == 5, "a steady Dreamsurge tooltip scans the five maps once")
        pins = { [2022] = { 7556 } }
        assert(atlas.zoneRotationInfo("dreamsurge")[1].map == 2022, "waypoints always read live pins")
        hover = {} -- new hover or AREA_POIS_UPDATED
        assert(surge()[1].map == 2022)
        reset, pins[2025] = now + 604800, { 7602 }
        assert(surge() == nil, "conflicting hubs at reset invalidate the tooltip")
        pins[2022] = nil
        assert(surge()[1].map == 2025, "unknown zones are retried on the next tick")
        now, pins = now + 15, {}
        assert(surge() == nil, "a missed POI event cannot keep a stale hub indefinitely")
        C_AreaPoiInfo, C_DateAndTime, GetServerTime = oldPOI, oldDate, oldServer
    end
    do
        local original = GetAchievementInfo
        local earned = {}
        GetAchievementInfo = function(id) return id, "Title", 10, earned[id] end
        local mount, first, second = 2332, 41042, 41046
        local combined
        for _, section in ipairs(atlas.mountGuides[mount].sections) do
            if section.completionAllAchievements then combined = section; break end
        end
        assert(combined and combined.liveProgress)
        local done = atlas.progressGuideSectionCompleted
        earned[first], earned[second] = true, nil
        assert(done(combined) == nil, "missing achievement data is inconclusive")
        earned[second] = false
        assert(done(combined) == false, "the first achievement alone is not enough")
        earned[first], earned[second] = false, true
        assert(done(combined) == false, "the second achievement alone is not enough")
        earned[first] = true
        assert(done(combined) == true, "the combined step requires both achievements")
        GetAchievementInfo = original
    end
    do
        local oldCount, oldInfo = GetAchievementNumCriteria, GetAchievementCriteriaInfo
        local entrances = 0
        for _, mount in ipairs({ 2230, 2773 }) do
            local guide = atlas.mountGuides[mount]
            for _, group in ipairs(guide.collection.groups) do
                local entrance = guide.sections[group.first]
                assert(entrance.storyAchievement == entrance.completionCriterion.asset)
                for i = group.first + 1, group.last do assert(not guide.sections[i].storyAchievement) end
                entrances = entrances + 1
            end
        end
        assert(entrances == 27)
        local id = atlas.mountGuides[2230].sections[1].storyAchievement
        local remaining, loaded = 2, false
        GetAchievementNumCriteria = function(a) assert(a == id); return 4 end
        GetAchievementCriteriaInfo = function(_, i)
            if not loaded and i == 4 then return end
            return "Story " .. i, 73, i > remaining, nil, nil, nil, nil, 91886, nil, 68759 - i
        end
        assert(not atlas.delveStoryProgress(id), "an incomplete response is not zero progress")
        loaded = true
        local stories = atlas.delveStoryProgress(id)
        assert(stories.completed == 2 and #stories.lines == 4, "shared assets must not collapse story variants")
        assert(not stories.lines[1]:find("tracker%-check") and stories.lines[3]:find("tracker%-check"))
        assert(atlas.sourceGuideText({ id = 2230 }, "{story:40526:68755}") == "Story 4",
            "hints match the client criterion ID even if the order changes")
        remaining = 0
        assert(atlas.delveStoryProgress(id).completed == 4, "refresh story flags without reopening the guide")
        GetAchievementNumCriteria, GetAchievementCriteriaInfo = oldCount, oldInfo
    end
    do
        local oldID, oldCount, oldInfo = GetAchievementCriteriaInfoByID, GetAchievementNumCriteria, GetAchievementCriteriaInfo
        local done = atlas.progressGuideSectionCompleted
        for _, case in ipairs({
            { 1504, 15099, 52244, 64261, 369224, 10 },
            { 1551, 15331, 52969, 65441, 375272, 27 },
        }) do
            local id, achievement, criterion, quest, object, count = unpack(case)
            local guide, target = atlas.mountGuides[id]
            local assets = {}
            for i = 1, count do
                local section = guide.sections[i]
                local row = section.completionCriterion
                assert(row.achievement == achievement and not assets[row.asset])
                assets[row.asset] = true
                if row.id == criterion then target = section end
            end
            assert(target and target.completionCriterion.asset == quest)
            has(target.text, "{object:" .. object .. "}")
            has(target.englishText, "{object:" .. object .. "}")
            GetAchievementCriteriaInfoByID = function(a, c)
                assert(a == achievement)
                return "Treasure", 27, c == criterion, nil, nil, nil, nil, nil, nil, c
            end
            local value, total = atlas.guideCollectionProgress(guide)
            assert(value == 1 and total == count and done(target), "only the requested chest should count")
            GetAchievementCriteriaInfoByID = nil
            GetAchievementNumCriteria = function() return count end
            GetAchievementCriteriaInfo = function(a, i)
                assert(a == achievement)
                local asset = guide.sections[count - i + 1].completionCriterion.asset
                return "Treasure", 27, asset == quest, nil, nil, nil, nil, asset
            end
            assert(done(target) and atlas.guideCollectionProgress(guide) == 1,
                "fallback must use the hidden quest even when criteria are reordered")
        end
        local alternate
        for _, section in ipairs(atlas.mountGuides[2773].sections) do
            if section.completionCriterion and section.completionCriterion.assets then alternate = section end
        end
        local completed, count = false, 2
        GetAchievementNumCriteria = function() return count end
        GetAchievementCriteriaInfo = function(_, i)
            return "Nemesis", 8, i == 2 and completed, nil, nil, nil, nil, i == 1 and 61797 or 63326
        end
        assert(done(alternate) == false)
        completed = true
        assert(done(alternate) == true, "either seasonal victory satisfies this step")
        count = 1
        assert(done(alternate) == nil, "missing seasonal criteria must not count as a defeat")
        GetAchievementCriteriaInfoByID, GetAchievementNumCriteria, GetAchievementCriteriaInfo = oldID, oldCount, oldInfo
    end
    do
        local oldItems, oldLog, oldCurrency = C_Item, C_QuestLog, C_CurrencyInfo
        local held, opened, marl = {}, false, 5999
        C_Item = { GetItemCount = function(id, bank) assert(not bank); return held[id] or 0 end }
        C_QuestLog = { IsQuestFlaggedCompleted = function(id) return opened and id == 90793 end }
        C_CurrencyInfo = { GetCurrencyInfo = function(id) if id == 3316 then return { quantity = marl } end end }
        local bear = atlas.mountGuides[2778].sections
        local done = atlas.progressGuideSectionCompleted
        for index, item in ipairs({ 259219, 259223, 259220, 259221 }) do
            held = { [item] = 1 }
            for n = 2, 5 do assert(done(bear[n]) == (n == index + 1), "only the held trophy is complete") end
        end
        held, opened = {}, true
        for n = 2, 6 do assert(done(bear[n]), "opening the cache consumes the trophies") end
        for _, id in ipairs({ 2791, 2792 }) do
            local cost = atlas.mountGuides[id].sections[2]
            assert(cost.liveProgress and not done(cost))
            marl = 6000
            assert(done(cost))
            marl = 0
            assert(not done(cost), "spent marl cannot buy a second shredclaw")
        end
        C_Item, C_QuestLog, C_CurrencyInfo = oldItems, oldLog, oldCurrency
    end
    function atlas.sourceAvailableToCharacter(npc, guid) return not (npc == 3 and guid == "other") end
    local function point(map, npc, x, y, condition)
        return { map = map, npc = npc, x = x, y = y, boss = "Same name", condition = condition }
    end
    local base = point(1, 1, .3, .4)
    local rounded = point(1, 1, .3001, .4001)
    local differentMap = point(2, 1, .3, .4)
    local differentNPC = point(1, 3, .3, .4)
    local condition = point(1, 1, .3, .4, { mode = 16 })
    local noX = point(1, nil, nil, .5)
    local noY = point(1, nil, .5, nil)
    local duplicateNoX = point(1, nil, nil, .5)
    noX.boss, noY.boss, duplicateNoX.boss = "Object", "Object", "Object"
    atlas.navigationPoints[900001] = { rounded, differentMap, differentNPC, condition, point(1, 1, .3, .4, { mode = 16 }),
        noX, noY, duplicateNoX }
    local mount = { id = 900001, npcs = { 1 }, locations = { base } }
    local points = atlas.mountLocations(mount, "other", true)
    assert(#points == 5 and points[1] == base and points[2] == differentMap and points[3] == condition
        and points[4] == noX and points[5] == noY, "preserve order, context, map, and each missing coordinate independently")
    points = atlas.mountLocations(mount, "player", true)
    assert(#points == 6 and points[3] == differentNPC, "identical coordinates preserve a different NPC when eligible")

    local anotherRounded = point(1, 1, .3002, .4002)
    atlas.navigationPoints[mount.id] = { rounded, anotherRounded }
    points = atlas.mountLocations(mount, "player", true)
    assert(#points == 1 and points[1] == base, "nearby sightings of the same NPC keep the first destination")
    local nearby = point(1, 1, .301, .4)
    local separate = point(1, 1, .302, .4)
    local otherFaction = point(1, 1, .301, .4)
    otherFaction.faction = "Horde"
    local compact = atlas.compactSourceWaypoints({ base, nearby, separate, otherFaction, differentMap, differentNPC, condition })
    assert(#compact == 6 and compact[1] == base and compact[2] == separate and compact[3] == otherFaction,
        "nearby locations keep map, identity, faction and purchase conditions; chains do not erase destinations")
    local function sighting(x, npc)
        local result = point(1961, npc or 179472, x, .294)
        result.kind = "sighting"
        return result
    end
    local first, nearbyReport, nextArea = sighting(.444), sighting(.450), sighting(.459)
    local otherNPC, cave = sighting(.445, 179684), sighting(.444)
    cave.kind = "caveEntrance"
    atlas.navigationPoints[mount.id] = { first, nearbyReport, nextArea, otherNPC, cave }
    points = atlas.mountLocations({ id = mount.id }, "player", true)
    assert(#points == 4 and points[1] == cave and points[2] == first and points[3] == nextArea and points[4] == otherNPC,
        "adjacent sightings retain a real coordinate per area, distinct NPCs and the cave entrance")
    assert(#atlas.mountLocations({ id = 802 }, "player", true) == 120, "all reviewed crystal positions remain accessible")

    local faction = atlas.sourcePointFaction
    local savedFactions = atlas.npcSourceFactions
    atlas.npcSourceFactions = { [1] = "Horde" }
    assert(faction(point(1, 1, .3, .4)) == "Horde")
    assert(faction(point(1, 3, .3, .4)) == nil, "same position and name must not leak eligibility to another NPC")
    assert(faction(point(1, 1, .3, .4, "Альянс")) == "Alliance", "the specific point takes priority")
    assert(faction(point(1, 1, .3, .4, "Альянс\nОрда")) == nil, "ambiguous point metadata has no fixed faction")
    local explicit = point(1, 1, .3, .4, { mode = 16 })
    explicit.faction = "Alliance"
    assert(faction(explicit) == "Alliance", "explicit point faction works with structured conditions")
    atlas.npcSourceFactions = savedFactions
end
do
    local calls, disabled = {}, false
    local waypoint, tracking = { mapID = 1 }, true
    C_Map = {
        GetMapInfo = function(id)
            local row = atlas.sourceUiMaps[id]
            if row then return { mapID = id, name = row[2], parentMapID = row[3] } end
        end,
        SetUserWaypoint = function() error("opening the map must not write a waypoint") end,
        GetUserWaypoint = function() return waypoint end,
    }
    C_SuperTrack = {
        SetSuperTrackedUserWaypoint = function() error("opening the map must keep supertracking") end,
        IsSuperTrackingUserWaypoint = function() return tracking end,
    }
    Enum = { GameRule = { WorldMapDisabled = 9 } }
    C_GameRules = { IsGameRuleActive = function(rule) assert(rule == 9); return disabled end }
    OpenWorldMap = function(id) calls[#calls + 1] = id end
    local function source(place, map, mount)
        return atlas.sourceMapID(place, map and { map = map }, mount)
    end

    assert(source("Вневременный остров") == 554 and source("Timeless Isle") == 554, "verified names work without coordinates")
    assert(source("Oceanus Cove", 632, { sourceMap = 630 }) == 632, "active cave is distinct from its parent")
    assert(source("Azsuna", 632) == 630, "an unmatching active map must not replace the visible zone")
    assert(source("Азсуна · Бухта Океания") == 632, "resolve a confirmed generic parent/child address")
    assert(source("Isle of Dorn · Dornogal", 2248) == 2339, "confirmed child city overrides the parent")
    assert(source("Аз-Кахет · Город Нитей") == 2213, "child city is identified by the full address")
    assert(source("Ardenweald · Mistveil Tangle") == 1565, "reviewed subzone can fall back to its actual parent")
    assert(source("Расколотые острова · Даларан") == 627 and source("Broken Isles · Dalaran") == 627,
        "the Legion vendor address selects the Broken Isles Dalaran")
    assert(source("Шаттрат (Запределье)", 111) == 111 and source("Shattrath City (Outland)", 594) == 111
        and source("Shattrath City, Outland", 594) == 111,
        "qualified Shattrath selects the quest city in both locales")
    assert(source("Nagrand (Outland)") == 107 and source("Nagrand (Draenor)") == 550,
        "the parent distinguishes zones with the same name")
    assert(source("Nagrand (Northrend)", 107) == nil, "an unrelated parent must not match the active zone")
    assert(source("Karazhan") == nil and source("Karazhan", nil, { map = 532 }) == nil, "ambiguous name and instance ID are insufficient")
    assert(source("Karazhan", nil, { id = 168 }) == 350 and source("Return to Karazhan", 794) == 794, "distinct route maps retain the right instance")
    assert(source("Sethekk Halls", nil, { id = 185 }) == 258, "a curated route can identify a dungeon floor")
    assert(source("Крепость Бурь · Око") == 334 and source("Tempest Keep · The Eye") == 334,
        "both names open The Eye's instance map and not Netherstorm")
    assert(source("A place never seen", 554) == nil and source("Revendreth", nil, { id = 1391 }) == 1525, "avoid inventing a location")
    for place, id in pairs({ ["Изумрудный Сон"] = 2200, ["Stormsong"] = 942,
        ["Eye of Eternity"] = 141, ["The Isle of Dorn"] = 2248, ["Заралек"] = 2133, ["Обитель Света"] = 24 }) do
        assert(source(place) == id, "reviewed map alias drift: " .. place)
    end
    local prowler = { id = 1949, spell = 430225 }
    assert(source("Гилнеас") == nil and source("Гилнеас", nil, prowler) == 217 and source("Gilneas", nil, prowler) == 217,
        "the quest-specific route goes to the Ruins of Gilneas in both locales")
    assert(atlas.mapName(1565) == "Ardenweald", "tooltip names the actual fallback destination")
    local mapInfo = C_Map.GetMapInfo
    C_Map.GetMapInfo = function(id) return { mapID = id, name = "Current client map name" } end
    assert(atlas.mapName(1565) == "Current client map name", "a cached map label must not override the client")
    C_Map.GetMapInfo = mapInfo

    for _, id in ipairs({ 554, 632, 630 }) do assert(atlas.openMap(id)) end
    assert(not atlas.openMap(nil) and not atlas.openMap(-1) and not atlas.openMap(900001), "invalid and unconfirmed IDs cannot open a map")
    disabled = true
    assert(not atlas.openMap(2339), "native disabled-map rule is respected")
    OpenWorldMap = nil
    assert(not atlas.openMap(2339), "a missing native API does not throw")
    assert(#calls == 3 and calls[1] == 554 and calls[2] == 632 and calls[3] == 630, "world map receives the exact click sequence")
    assert(C_Map.GetUserWaypoint() == waypoint and C_SuperTrack.IsSuperTrackingUserWaypoint(), "existing user waypoint stays tracked")
end
do
    local journal, faction = C_EncounterJournal, UnitFactionGroup
    local configured, delves = atlas.instanceEntranceWaypoints, atlas.delveEntranceWaypoints
    local instanceForMap, instanceInfo = EJ_GetInstanceForMap, EJ_GetInstanceInfo
    atlas.instanceEntranceWaypoints = { [9001] = {
        { map = 630, x = .6, y = .7 },
        { map = 554, x = .5, y = .6, faction = "Alliance", specific = true },
    } }
    atlas.delveEntranceWaypoints = { [9002] = { { map = 630, x = .7, y = .8 } } }
    local requested = {}
    C_EncounterJournal = { GetDungeonEntrancesForMap = function(map)
        requested[#requested + 1] = map
        return {
            { journalInstanceID = 123, position = { GetXY = function() return .1, .2 end } },
            { journalInstanceID = 9001, position = { GetXY = function() return .3, .4 end } },
        }
    end }
    UnitFactionGroup = function() return "Alliance" end
    EJ_GetInstanceForMap = function(map) if map == 632 then return 9001 end end
    EJ_GetInstanceInfo = function(id) if id == 9001 then return "Dungeon" end end
    local view = { sourcePlaceKind = "Подземелье", sourceMap = 632, place = "Dungeon" }
    atlas.resolveSourceInstance(view)
    assert(view.journalInstance == 9001, "the native UiMap lookup identifies the verified instance without encounter pins")
    local points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 2 and #requested == 1 and requested[1] == 630, "the service entrance and faction scope restrict native map queries")
    assert(points[1].entrance and points[1].map == 630 and points[1].x == .3 and not points[1].npc,
        "the exact native journal entrance replaces a single fallback on its map")
    assert(points[2].entrance and points[2].map == 554 and points[2].x == .5, "a specific portal preserves verified coordinates")
    UnitFactionGroup = function() return "Horde" end
    points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 1 and points[1].map == 630, "another faction does not inherit the restricted entrance")
    view.journalInstance = 9002
    assert(atlas.instanceEntrancePoints(view) == nil, "another JournalInstanceID does not inherit the native point")
    view.sourcePlaceKind, view.journalInstance, view.sourceMap = "Вылазка", nil, 9002
    points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 1 and points[1].map == 630 and points[1].x == .7, "a confirmed delve entrance uses its UiMapID")
    atlas.instanceEntranceWaypoints, atlas.delveEntranceWaypoints = configured, delves
    C_EncounterJournal, UnitFactionGroup = journal, faction
    EJ_GetInstanceForMap, EJ_GetInstanceInfo = instanceForMap, instanceInfo
end
do
    local journal, bestMap = C_EncounterJournal, C_Map.GetBestMapForUnit
    local secretValue = issecretvalue
    local current = 84
    C_Map.GetBestMapForUnit = function() return current end
    C_EncounterJournal = nil
    local view = { journalInstance = 369 }
    local points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 1 and points[1].map == 390 and points[1].x == .723 and points[1].y == .443,
        "Siege of Orgrimmar shows one canonical Vale entrance from outside both phases")
    current = "invalid map"
    points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 1 and points[1].map == 390, "an invalid active map uses the canonical phase")
    current = 1530
    issecretvalue = function(value) return value == current end
    points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 1 and points[1].map == 390, "a secret active map uses the canonical phase")
    issecretvalue = secretValue
    points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 1 and points[1].map == 1530, "the active Vale phase selects the corresponding waypoint map")
    current = 390
    points = assert(atlas.instanceEntrancePoints(view))
    assert(#points == 1 and points[1].map == 390, "the original Vale phase still gets its local waypoint")

    current = 1530
    local requested = {}
    C_EncounterJournal = { GetDungeonEntrancesForMap = function(map)
        requested[#requested + 1] = map
        return { { journalInstanceID = 369, position = { GetXY = function() return .724, .443 end } } }
    end }
    points = assert(atlas.instanceEntrancePoints(view))
    assert(#requested == 1 and requested[1] == 1530 and #points == 1 and points[1].map == 1530 and points[1].x == .724,
        "the native entrance replaces only the waypoint on the active phase map")

    C_EncounterJournal = nil
    points = assert(atlas.instanceEntrancePoints({ journalInstance = 1180 }))
    assert(#points == 2 and points[1].map == 1527 and points[2].map == 1530,
        "Ny'alotha retains the distinct Uldum and Vale entrances")
    C_EncounterJournal, C_Map.GetBestMapForUnit = journal, bestMap
end
do
    local locale = "ruRU"
    atlas.getLocale = function() return locale end
    GetLocale = function() return "ruRU" end
    C_CreatureInfo = { GetClassInfo = function(id) if id == 10 then return { className = "Native monk" } end end }
    local count = 0
    for id in pairs(atlas.mountClassRequirements) do
        locale = "ruRU"
        assert(atlas.mountClassName({ id = id }), "Russian class is visible with incomplete native API")
        locale = "enUS"
        assert(atlas.mountClassName({ id = id }), "English class is visible with a Russian native API")
        count = count + 1
    end
    assert(count >= 40 and atlas.mountClassName({ id = 893 }) == "Paladin", "Vigilant Charger requires Paladin")
    locale = "ruRU"
    assert(atlas.mountClassName({ id = 893 }) == "Паладин" and atlas.mountClassName({ id = 864 }) == "Native monk")
    assert(atlas.mountClassName({ id = 990 }) == nil, "Divine Steed movement appearance is not a class mount")
end
do
    local nativeCount, tomTomCount, tracking = 0, 0, false
    local nativePoint, tomTomTitle
    local function waypoint(map, x, y) return { map = map, x = x, y = y, name = "Vendor", place = "Zone" } end
    local first, second = waypoint(554, .4, .5), waypoint(554, .5, .6)
    local points = { first, second }
    C_Map = { CanSetUserWaypointOnMap = function() return true end,
        SetUserWaypoint = function(point) nativePoint = point; nativeCount = nativeCount + 1; return true end }
    UiMapPoint = { CreateFromCoordinates = waypoint }
    C_SuperTrack = { SetSuperTrackedUserWaypoint = function(on) tracking = on end }
    local installed = { AddWaypoint = function(_, _, _, _, options)
        tomTomTitle = options.title
        tomTomCount = tomTomCount + 1
        return {}
    end }
    TomTom, MountAtlasAccountDB = installed, { settings = { other = true } }
    assert(atlas.waypointPreference() == nil and atlas.waypointProvider() == "tomtom", "legacy auto-pick prefers available TomTom")
    assert(atlas.addSourceWaypoints(points) == 2 and tomTomCount == 2 and nativeCount == 0)
    assert(atlas.setWaypointProvider("wow") and not atlas.hasTomTomWaypoints() and atlas.addSourceWaypoints(points) == 0)
    assert(nativeCount == 0 and tomTomCount == 2, "changing provider and disabled bulk action preserve existing waypoints")
    atlas.openSource({}, first)
    assert(nativeCount == 1 and tomTomCount == 2 and tracking, "explicit WoW adds one tracked marker")
    assert(nativePoint.x == first.x and nativePoint.y == first.y, "WoW receives the selected marker")
    assert(atlas.setWaypointProvider("tomtom"))
    TomTom = nil
    assert(atlas.waypointPreference() == "tomtom" and atlas.waypointProvider() == "wow", "missing addon falls back without rewriting settings")
    atlas.openSource({}, second)
    assert(nativeCount == 2 and atlas.addSourceWaypoints(points) == 0, "WoW fallback is still a single waypoint only")
    TomTom = installed
    atlas.openSource({}, second)
    assert(atlas.waypointProvider() == "tomtom" and tomTomCount == 3 and nativeCount == 2 and MountAtlasAccountDB.settings.other,
        "reappearing TomTom restores the preference and preserves sibling settings")
    assert(tomTomTitle == "Vendor", "a single vendor marker keeps the seller's name")
end
do
    local originalTomTom, originalLocale = TomTom, atlas.getLocale
    local guide = atlas.mountGuides[1404]
    local mount = { id = 1404, spell = guide.spell }
    local sizes = { 45, 2, 3 }
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        atlas.getLocale = function() return locale end
        local added = {}
        TomTom = {
            AddWaypoint = function(_, map, x, y, options)
                added[#added + 1] = { map, x, y, options.title }
                return added[#added]
            end,
            WaypointExists = function(_, map, x, y, title)
                for _, point in ipairs(added) do
                    if point[1] == map and point[2] == x and point[3] == y and point[4] == title then return true end
                end
            end,
        }
        for g, group in ipairs(guide.collection.groups) do
            local points = {}
            for i = group.first, group.last do
                local section = guide.sections[i]
                local point = assert(guide.points[section.point])
                assert(point.boss == section.title and point.englishBoss == section.englishTitle,
                    "the group selects the named shard, including shards with separate approach markers")
                points[#points + 1] = point
            end
            assert(#points == sizes[g] and atlas.addSourceWaypoints(points, mount) == sizes[g])
            assert(atlas.addSourceWaypoints(points, mount) == 0, "placing a region again reuses its markers")
        end
        assert(#added == 50, "only shard locations belong in the regional lists")
        for i, marker in ipairs(added) do
            local section = guide.sections[i]
            local point = guide.points[section.point]
            local floor = i <= 45 and 1533 or i <= 47 and 1666 or i <= 49 and 1693 or 1694
            assert(marker[1] == floor and marker[2] == point.x and marker[3] == point.y)
            assert(marker[4] == (locale == "ruRU" and section.title or section.englishTitle))
        end
    end
    TomTom, atlas.getLocale = originalTomTom, originalLocale
end
do
    C_Reputation = nil
    local levels = { [2736] = 11, [2507] = 27, [2792] = 8 }
    local names = { [2736] = "Manaforge Vandals", [2507] = "Dragonscale Expedition", [2792] = "Ritual Sites" }
    C_MajorFactions = {
        GetMajorFactionIDs = function() return { 2736, 2507, 2792 } end,
        GetMajorFactionData = function(id)
            return names[id] and { name = names[id], isUnlocked = levels[id] ~= nil, renownLevel = levels[id] or 0 }
        end,
    }
    frames[1].callback(nil, "MAJOR_FACTION_UNLOCKED", 2736)
    local vandals = { id = 2555, journalSourceRaw = "Faction: Manaforge Vandals\nRenown: 14" }
    local expedition = { id = 1615, journalSourceRaw = "Faction: Dragonscale Expedition\nRenown: 25" }
    local ritual = { id = 2935, journalSourceRaw = "Renown: Ritual Sites Rank 8" }
    has(atlas.decorateSource(vandals), "14  (Текущая известность: 11)")
    local completed = atlas.decorateSource(expedition)
    has(completed, "25  (Текущая известность: 27)")
    has(completed, "ui-questtracker-tracker-check")
    has(atlas.decorateSource(ritual), "Ritual Sites Rank 8  (Текущая известность: 8)")
    levels[2736] = 0
    has(atlas.decorateSource(vandals), "14  (Текущая известность: 0)")
    levels[2736] = nil
    local unknown = atlas.decorateSource(vandals)
    has(unknown, "14  (Текущая известность: —)")
    assert(not unknown:find("ui-questtracker-tracker-check", 1, true))
    has(atlas.decorateSource(expedition), "25  (Текущая известность: 27)")
    C_MajorFactions = nil
    has(atlas.decorateSource(expedition), "25  (Текущая известность: —)")
end
do
    local active, level = 3, 45
    C_Covenants = { GetActiveCovenantID = function() return active end }
    C_CovenantSanctumUI = { GetRenownLevel = function() return level end }
    local nightFae = { id = 1484, journalSourceRaw = "Covenant: Night Fae\nRenown: 45" }
    local kyrian = { id = 1492, journalSourceRaw = "Ковенант: кирии\nИзвестность: 45" }
    has(atlas.decorateSource(nightFae), "45  (Текущая известность: 45)")
    has(atlas.decorateSource(nightFae), "ui-questtracker-tracker-check")
    has(atlas.decorateSource(kyrian), "45  (Текущая известность: —)")
    active, level = 1, 31
    has(atlas.decorateSource(kyrian), "45  (Текущая известность: 31)")
    assert(not atlas.decorateSource(kyrian):find("ui-questtracker-tracker-check", 1, true))
    has(atlas.decorateSource(nightFae), "45  (Текущая известность: —)")
    C_Covenants, C_CovenantSanctumUI = nil, nil
end
do
    local oldEnum, oldGarrison, oldItem, oldCurrency = Enum, C_Garrison, C_Item, C_CurrencyInfo
    local active, rank, trees = 4, 0, {}
    Enum = { GarrTalentFeatureType = { SanctumUnique = 10, TravelPortals = 11, AnimaDiversion = 12 },
        GarrisonTalentAvailability = { UnavailableAlreadyHave = 7 } }
    C_Covenants = { GetActiveCovenantID = function() return active end }
    C_CovenantSanctumUI = { GetFeatures = function() return {
        { featureType = 11, garrTalentTreeID = 30 }, { featureType = 12, garrTalentTreeID = 40 },
        { featureType = 10, garrTalentTreeID = 50 },
    } end }
    C_Garrison = { GetTalentTreeInfo = function(id)
        if id ~= 50 then return trees[id] end
        local talents = {}
        for i = 1, 5 do talents[i] = { talentAvailability = i <= rank and 7 or 1, isBeingResearched = i == rank + 1 } end
        return { talents = talents }
    end }
    local mount, choice = { id = 1409, spell = 336041 }, { classification = { key = "profession" } }
    for _, value in ipairs({ 0, 3, 5, 2 }) do
        rank = value
        local _, current, required = atlas.sanctumProgress(mount, choice)
        assert(current == rank and required == 5, "read the current rank without counting pending research")
    end
    C_Item = { GetItemIconByID = function(id) return id end }
    C_CurrencyInfo = { GetCurrencyInfo = function(id) assert(id == 1813); return { iconFileID = 3528288, quantity = 2100 } end }
    local reagents = "Реагенты: 50 |Hitem:178061|h|T178061:0:0|t|h + 5 |Hitem:183744|h|T183744:0:0|t|h"
        .. " + 3500 |Hcurrency:1813|h|T3528288:0:0|t|h"
    assert(atlas.mountCraftReagentText(182078) == reagents, "show only required amounts and linked icons")
    active = 2
    assert(select(2, atlas.sanctumProgress(mount, choice)) == nil)
    assert(atlas.mountCraftReagentText(182078) == reagents, "the recipe is independent of the active covenant")
    C_CurrencyInfo = nil
    has(atlas.mountCraftReagentText(182078), " + 3500 |Hcurrency:1813|h|TInterface\\Icons\\Spell_AnimaBastion_Orb.BLP:0:0|t|h")
    local mirror, route = { id = 1389, spell = 333023 }, { covenantVariant = 2 }
    assert(select(2, atlas.sanctumProgress(mirror, route)) == nil)
    trees[30] = { talents = { { talentAvailability = 7 }, { talentAvailability = 1 }, { talentAvailability = 1 } } }
    assert(select(2, atlas.sanctumProgress(mirror, route)) == 1)
    local rare = { id = 1310, spell = 332882 }
    assert(not atlas.sanctumProgress(rare, { classification = { key = "purchase" } }))
    trees[40] = { talents = { { talentAvailability = 7 }, { talentAvailability = 7 }, { talentAvailability = 1 } } }
    local _, current, required = atlas.sanctumProgress(rare, { classification = { key = "loot" } })
    assert(current == 1 and required == 1, "cap conductor progress at the summon threshold")
    C_CovenantSanctumUI.GetFeatures = function() error("unavailable") end
    assert(select(2, atlas.sanctumProgress(mirror, route)) == nil)
    C_Covenants, C_CovenantSanctumUI = nil, nil
    Enum, C_Garrison, C_Item, C_CurrencyInfo = oldEnum, oldGarrison, oldItem, oldCurrency
end
do
    local oldEncounter, oldInfo, oldMap = EJ_GetCreatureInfo, EJ_GetEncounterInfo, C_EncounterJournal
    local oldIndex, oldInstance = EJ_GetEncounterInfoByIndex, EJ_GetInstanceInfo
    local oldGUID, oldSecret = UnitGUID, issecretvalue
    local oldPortrait, oldDisplay = SetPortraitTexture, SetPortraitTextureFromCreatureDisplayID
    local oldDisplays, oldFaction, oldSuffix = atlas.sourceNpcDisplayIDs, atlas.characterFaction, atlas.sourceDifficultySuffix
    atlas.sourceNpcDisplayIDs = { [73167] = 51161, [142423] = 87654 }
    atlas.sourceDifficultySuffix = function(place) return place:match("^(.*) · Mythic$") end
    SetPortraitTexture, SetPortraitTextureFromCreatureDisplayID = function() end, function() end
    local units = { target = "Creature-0-0-0-0-314-0001" }
    UnitGUID = function(unit) return units[unit] end
    local function portrait(npc) return select(2, atlas.sourcePortrait(nil, { npc = npc })) end
    assert(portrait(73167) == 51161 and portrait(142423) == 87654)
    local fleshwing = { npc = 180042 }
    local fleshwingFile = "Interface\\AddOns\\PawAtlas\\Media\\Illustrations\\Fleshwing.tga"
    assert(atlas.sourcePortrait(nil, {}, fleshwing) == fleshwingFile)
    units.focus = "Creature-0-0-0-0-180042-0001"
    assert(atlas.sourcePortrait(nil, fleshwing) == fleshwingFile, "a live unit must not restore the blank Fleshwing portrait")
    units.focus = nil
    local _, _, _, unit, guid = atlas.sourcePortrait(nil, { npc = 314 })
    assert(unit == "target" and guid == units.target)
    units.target = "Creature-0-0-0-0-271-0002"
    assert(portrait(314) == nil and select(4, atlas.sourcePortrait(nil, { npc = 314 })) == nil,
        "an unverified NPC never inherits the previous unit's face")
    local function modelNpc(view, point) return select(6, atlas.sourcePortrait(nil, view, point)) end
    assert(modelNpc({ npc = 314 }) == 314, "an exact NPC without a texture can be loaded by the client")
    assert(modelNpc({ npc = 314 }, { npc = 152290, boss = "Soundless" }) == 152290)
    assert(modelNpc({ npcs = { 245692 } }) == 245692 and modelNpc({ npcs = { 245692, 152290 } }) == nil)
    assert(modelNpc({ npc = 314 }, { boss = "Different target" }) == nil,
        "an unrelated point never uses the previous NPC model")
    issecretvalue = function(value) return value == 9003 end
    assert(modelNpc({ npc = 9003 }) == nil and modelNpc({ npc = 3.5 }) == nil)
    local delayedPortrait
    function EJ_GetCreatureInfo(index, encounter)
        if encounter == 123 and index == 1 then return 1, "Anzu", nil, 18036, 607544 end
        if encounter == 456 and index <= 2 then return index, "Guardian", nil, 3000 + index end
        if encounter == 2343 and index == 1 then return 4982, "Lady Jaina Proudmoore", nil, 87892, 2497785 end
        if encounter == 2343 and index == 2 then return 8080, "Tide Elemental", nil, 9004, 9002 end
        if encounter == 457 and index == 1 then return 314, "Armor", nil, 9003, 9003 end
        if encounter == 458 and index == 1 then
            return 315, delayedPortrait and "Delayed boss", nil, delayedPortrait
        end
        if encounter == 459 and index == 1 then return 316, "No portrait", nil, 0, 0 end
        if encounter == 460 and index == 1 then return 317, "Placeholder", nil, 9900, 521744 end
        if encounter == 461 and index == 1 then return 318, "Placeholder", nil, 9900, 134400 end
        if encounter == 462 and index == 1 then return 319, "Placeholder", nil, 9900, "Interface\\Icons\\INV_Misc_QuestionMark.blp" end
        if encounter == 2439 and index == 1 then return 5265, "Kyra", nil, 100852, 4071445 end
        if encounter == 2439 and index == 2 then return 5263, "Skyja", nil, 100851, 0 end
    end
    local view = { npc = 73167, boss = "Anzu", journalEncounter = 123 }
    local file, display = atlas.sourcePortrait(nil, view, { npc = 142423, boss = "Anzu" })
    assert(file == nil and display == 87654, "the current point's NPC wins over the view and journal names")
    assert(atlas.sourcePortrait(nil, view) == 607544, "the matching journal icon wins over a local model display")
    units.target = "Creature-0-0-0-0-73167-0003"
    assert(select(4, atlas.sourcePortrait(nil, view)) == "target", "the exact live NPC wins over the journal")
    units.target = nil
    file, display = atlas.sourcePortrait(nil, view, { boss = "Different target" })
    assert(file == nil and display == nil, "a point without an NPC cannot inherit an unrelated portrait")
    assert(atlas.sourcePortrait(nil, { boss = "Anzu", journalEncounter = 123 }) == 607544)
    assert(atlas.sourcePortrait(nil, { boss = "Different target", journalEncounter = 123 }) == nil,
        "a lone journal creature is not a substitute for a differently named target")
    assert(select(2, atlas.sourcePortrait(nil, { boss = "Guardian", journalEncounter = 456 })) == nil,
        "ambiguous journal names do not select a portrait")
    assert(modelNpc({ npc = 9005, boss = "Armor", journalEncounter = 457 }) == 9005,
        "secret display and file IDs do not prevent exact NPC fallback")
    assert(modelNpc({ npc = 9005, boss = "Different target", journalEncounter = 457 }) == 9005,
        "the journal creature row ID is never passed to the NPC model API")
    local delayed = { boss = "Delayed boss", journalEncounter = 458 }
    assert(select(2, atlas.sourcePortrait(nil, delayed)) == nil)
    delayedPortrait = 9100
    assert(select(2, atlas.sourcePortrait(nil, delayed)) == 9100, "an incomplete journal creature is retried")
    file, display = atlas.sourcePortrait(nil, { boss = "No portrait", journalEncounter = 459 })
    assert(file == nil and display == nil, "zero file and display IDs produce the category fallback")
    for encounter = 460, 462 do
        file, display = atlas.sourcePortrait(nil, { boss = "Placeholder", journalEncounter = encounter })
        assert(file == nil and display == 9900, "a placeholder journal file does not replace a valid creature display")
    end

    C_EncounterJournal = { GetEncountersOnMap = function(map)
        return map == 1352 and { { encounterID = 2343 } } or {}
    end }
    EJ_GetEncounterInfo = function(id)
        if id == 2343 then return "Lady Jaina Proudmoore", nil, id, nil, nil, 1176 end
        if id == 2439 then return "The Nine", nil, id, nil, nil, 1193 end
        if id == 1997 then return "Antoran High Command", nil, id, nil, nil, 946 end
    end
    for _, name in ipairs({ "Джайна Праудмур", "Jaina Proudmoore" }) do
        local jaina = { id = 1219, boss = name, hasSourcePanels = true, sourceKind = "Босс", sourceMap = 1352 }
        atlas.resolveSourceEncounter(jaina)
        assert(jaina.journalEncounter == 2343 and jaina.journalInstance == 1176 and jaina.journalDifficulty == 16)
        file, display = atlas.sourcePortrait(nil, jaina)
        assert(file == 2497785 and display == 87892, "the named raid boss is selected separately from the other journal creatures")
    end
    local otherMap = { id = 1, boss = "Jaina Proudmoore", hasSourcePanels = true, sourceKind = "Босс", sourceMap = 1 }
    atlas.resolveSourceEncounter(otherMap)
    assert(otherMap.journalEncounter == nil, "the encounter alias is only used on a source map containing that encounter")
    assert(atlas.sourcePortrait(nil, { boss = "Different target", journalEncounter = 2343 }) == nil)
    assert(atlas.sourcePortrait(nil, { boss = "Jaina Proudmoore", journalEncounter = 2343 }, { boss = "Jaina Proudmoore" }) == nil,
        "an independently selected point does not inherit the encounter-title alias")
    assert(atlas.sourcePortrait(nil, { boss = "The Nine", journalEncounter = 2439 }) == 4071445,
        "the exact named encounter uses its native first creature portrait")
    assert(select(2, atlas.sourcePortrait(nil, { boss = "Skyja", journalEncounter = 2439 })) == 100851,
        "an explicitly named council member keeps its own display")

    C_EncounterJournal.GetEncountersOnMap = function(map) return map == 910 and { { encounterID = 1997 } } or {} end
    EJ_GetInstanceInfo = function(id)
        if id == 946 then return "Antorus", nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, true end
    end
    local duplicate = false
    EJ_GetEncounterInfoByIndex = function(index, instance)
        assert(instance == 946, "the scan is restricted to the source map's verified journal instance")
        if index == 1 then return "Argus the Unmaker", nil, 8766, nil, nil, 947 end
        if index == 2 then return "Argus the Unmaker", nil, 2031, nil, nil, 946 end
        if index == 3 and duplicate then return "Argus the Unmaker", nil, 8767, nil, nil, 946 end
    end
    local function argus()
        return { id = 954, boss = "Argus the Unmaker", sourceKind = "Босс", sourcePlaceKind = "Рейд", hasSourcePanels = true, sourceMap = 910 }
    end
    local offFloor = argus()
    atlas.resolveSourceEncounter(offFloor)
    assert(offFloor.journalEncounter == 2031 and offFloor.journalInstance == 946, "an encounter can be on another floor of the instance")
    duplicate, offFloor = true, argus()
    atlas.resolveSourceEncounter(offFloor)
    assert(offFloor.journalEncounter == nil, "two same-named encounters remain ambiguous")

    local function reviewed(mountID, boss, place, map)
        local route = { sourceKind = "Босс", boss = boss, place = place, sourceMap = map }
        local mount = { id = mountID, sourceGroups = { route } }
        return select(6, atlas.sourcePortrait(mount, route))
    end
    assert(reviewed(883, "Nightbane", "Return to Karazhan", 814) == 114895)
    local fabious = { id = 1258, sourceKind = "Добыча", boss = "Fabious", place = "Nazjatar", sourceMap = 1355 }
    assert(select(6, atlas.sourcePortrait(fabious, fabious)) == 65090)
    assert(not atlas.sourceCreatureID(fabious, fabious), "the photo subject does not become a kill target")
    assert(reviewed(883, "Nightbane", "Return to Karazhan · Mythic", 814) == 114895)
    assert(reviewed(883, "Nightbane", "Karazhan", 814) == nil and reviewed(883, "Attumen", "Return to Karazhan", 814) == nil)
    local journalQueries = 0
    C_EncounterJournal.GetEncountersOnMap = function() journalQueries = journalQueries + 1; return {} end
    local nightbane = { id = 883, boss = "Nightbane", place = "Return to Karazhan", sourceMap = 814,
        sourceKind = "Босс", hasSourcePanels = true }
    atlas.resolveSourceEncounter(nightbane)
    assert(journalQueries == 0, "the reviewed seasonal or hidden boss route does not scan the guide")
    nightbane.boss = "Different target"
    atlas.resolveSourceEncounter(nightbane)
    assert(journalQueries == 1, "the no-journal fact belongs to the reviewed target only")
    local side = "Alliance"
    atlas.characterFaction = function() return side end
    assert(reviewed(2023, "Daetan Swiftplume", "Durotar · Elwynn Forest") == 213665)
    assert(reviewed(2023, "Daetan Swiftplume", "Durotar · Elwynn Forest", 1) == nil)
    side = "Horde"
    assert(reviewed(2023, "Daetan Swiftplume", "Durotar · Elwynn Forest") == 218738)
    side = nil
    assert(reviewed(2023, "Daetan Swiftplume", "Durotar · Elwynn Forest") == nil)

    atlas.sourceNpcDisplayIDs = oldDisplays
    atlas.characterFaction, atlas.sourceDifficultySuffix = oldFaction, oldSuffix
    EJ_GetCreatureInfo, EJ_GetEncounterInfo, C_EncounterJournal = oldEncounter, oldInfo, oldMap
    EJ_GetEncounterInfoByIndex, EJ_GetInstanceInfo = oldIndex, oldInstance
    UnitGUID, issecretvalue = oldGUID, oldSecret
    SetPortraitTexture, SetPortraitTextureFromCreatureDisplayID = oldPortrait, oldDisplay
end
do
    local savedMapName, savedFaction = atlas.mapName, UnitFactionGroup
    atlas.mapName = function(id) return "Map " .. id end
    local faction = "Alliance"
    UnitFactionGroup = function() return faction end
    local function waypoints(id, existing, properties)
        local mount = { id = id, spell = atlas.questMountRewards[id].spell }
        local choice = properties or { classification = { key = "quest", state = "current" } }
        return atlas.questRewardWaypoints(mount, choice, existing)
    end
    local cobalt = assert(waypoints(188))[1]
    local letter = assert(waypoints(865))[1]
    assert(letter.map == 739 and letter.x == .429 and letter.y == .457 and letter.npc == 119943)
    assert(letter.boss == atlas.dataName(atlas.questGiverNames[119943]))
    has(letter.condition, "|Hquest:46337:")
    assert(cobalt.map == 111 and cobalt.npc == 23462 and cobalt.quest == 11109 and cobalt.x == .678 and cobalt.y == .172)
    local original = { map = 124, x = .5259, y = .3449, quest = 12687, npc = 28653 }
    local knight = assert(waypoints(221, { original }))[1]
    assert(knight.x == original.x and knight.y == original.y and original.questNavigation == nil,
        "preserve verified existing precision without modifying the base point")
    local gorgon = assert(waypoints(1385))[1]
    assert(gorgon.map == 1525 and gorgon.quest == 58440 and gorgon.npc == 160941)
    assert(waypoints(55)[1].quest == 29034 and waypoints(311) == nil,
        "Rivern Frostwind is Alliance-only, Mor'vek is Horde-only")
    assert(waypoints(1683, nil, { classification = { key = "purchase", state = "current" }, vendor = {} }) == nil)
    assert(waypoints(1385, nil, { classification = { key = "quest", state = "current" }, questChain = {} }) == nil)
    local otto = assert(waypoints(1656))[1]
    assert(otto.npc == 199563 and otto.map == 2022 and otto.x == .20 and otto.y == .40 and not atlas.questGiverWaypoints[72738],
        "the hidden Otto trigger remains a final interaction, not an ordinary quest giver")
    has(otto.condition, "Финальное взаимодействие")
    local sameGiver = assert(waypoints(861))
    assert(#sameGiver == 2 and sameGiver[1].quest == 45789 and sameGiver[1].npc == sameGiver[2].npc)
    assert(waypoints(1043) == nil, "a restricted quest waypoint stays on its confirmed faction")
    do
        local log = C_QuestLog
        for _, spec in ipairs({ { 1043, 18, 50944 }, { 1249, 30, 55798 } }) do
            local id, count, final = unpack(spec)
            local chain = atlas.periodicQuestChains[id]
            local mount = { id = id, spell = chain.spell, kind = "Квест" }
            local choice = { classification = { key = "quest", state = "current" } }
            for _, side in ipairs({ "Alliance", "Horde" }) do
                faction = side
                C_QuestLog = {
                    IsQuestFlaggedCompleted = function(q) return q == chain.quests[1] end,
                    IsQuestFlaggedCompletedOnAccount = function() return true end,
                }
                local view = assert(atlas.periodicProgressGuide(mount, choice))
                local done, total = atlas.periodicQuestProgress(mount, choice)
                assert(#view.sections == count and total == count and done == 1, "both factions see the personal route")
                assert(view.sections[count].progressQuest.id == final and atlas.questRewardFaction(mount) == "Horde")
                assert(view.displayFaction == (side == "Alliance" and "Horde" or nil))
                if side == "Alliance" then assert(not waypoints(id)) end
                for i, section in ipairs(view.sections) do
                    assert(section.progressQuest.id == chain.quests[i])
                    assert(atlas.progressGuideSectionCompleted(section, nil, true) == (i == 1))
                end
                C_QuestLog.IsQuestFlaggedCompleted = function(q) if q ~= final then return false end end
                assert(atlas.periodicQuestProgress(mount, choice) == nil, "an unreadable flag leaves the count unknown")
                assert(#atlas.periodicProgressGuide(mount, choice).sections == count)
            end
        end
        C_QuestLog = log
    end
    faction = "Horde"
    assert(waypoints(311)[1].quest == 13906 and waypoints(55) == nil)
    local kuafon = assert(waypoints(1043))[1]
    assert(kuafon.quest == 50944 and kuafon.npc == 135744 and kuafon.x == .706 and kuafon.y == .506,
        "the two Kua'fon spawns have different known coordinates")
    assert(waypoints(656) == nil, "the invitation starts the quest without a fixed map point")
    local deathlord = assert(waypoints(866))[1]
    assert(deathlord.quest == 46719 and deathlord.map == 646 and deathlord.npc == 117573
        and deathlord.x == .44 and deathlord.y == .626, "Thalanor gives the first quest on the Broken Shore")
    local questChoice = { classification = { key = "quest", state = "current" } }
    do
        local mount = { id = 947, spell = 243025 }
        local choice = { classification = { key = "loot", state = "current" } }
        local body = atlas.acquisitionNoteText(mount, choice)
        has(body, "|Hpawatlaspoint:947:1|h|A:Waypoint-MapPin-Untracked:16:16|a 48.7, 41.8|h")
        has(body, "|Hpawatlaspoint:947:2|h|A:Waypoint-MapPin-Untracked:16:16|a 30.5, 28.0|h")
        local points = atlas.acquisitionNote(mount, choice).points
        assert(points[1].map == 627 and points[2].map == 52, "page and chest use different maps")
        local recipeLocale = locale
        for _, language in ipairs({ "ruRU", "enUS" }) do
            locale = language
            local recipe = atlas.acquisitionNoteText({ id = 1239, spell = 294143 },
                { classification = { key = "purchase", state = "current" } })
            has(recipe, "|Hpawatlaszone:1462|h")
            has(recipe, "|Hpawatlaspoint:1239:1")
            has(recipe, "|Hitem:167787")
            for id, amount in pairs({ [169610] = 8, [166970] = 5, [168327] = 4 }) do
                has(recipe, amount .. " × |Hitem:" .. id)
            end
        end
        locale = recipeLocale
        local note = atlas.acquisitionNoteText({ id = 961, spell = 247402 }, choice)
        has(note, "|Hpawatlaspoint:961:1|h|A:Waypoint-MapPin-Untracked:16:16|a 50.8, 54.0")
        local mossy = atlas.acquisitionNoteText({ id = 1634, spell = 374194 }, choice)
        local position = 0
        for _, id in ipairs({ 204360, 204369, 204371, 204375, 204372, 204374 }) do
            position = assert(mossy:find("|Hitem:" .. id, position + 1, true), "missing or out-of-order vault material")
        end
        local harness = atlas.acquisitionNoteText({ id = 1612, spell = 373859 },
            { classification = { key = "purchase", state = "current" } })
        local condition = atlas.sourceInlineLinks(atlas.acquisitionNotes[1612].condition)
        for _, id in ipairs({ 2517, 2518 }) do has(condition, "|Hpawatlasfaction:" .. id) end
        for _, link in ipairs({ "item:201840", "item:201839", "item:201837" }) do
            has(harness, "|H" .. link)
        end
        assert(not atlas.mountGuides[1239], "the Mechanocat recipe stays on the card")
    end
    do
        local source = atlas.journalSourceDetails[2261]
        local tempest = { id = 2261, spell = source.spell, journalSourceOverride = source.englishSource }
        has(atlas.decorateSource(tempest), "|Hachievement:40976")
        local item, learned = atlas.sourceAchievementReward(tempest, tempest)
        assert(not item and learned and not atlas.mountGuides[2261], "the anniversary meta directly teaches the mount")
        local event = atlas.eventReminderSources[2261]
        assert(event.spell == tempest.spell and event.item == 228760 and #event.holidays == 1 and event.holidays[1] == 1808)
    end
    do
        for _, id in ipairs({ 55, 125, 186, 187, 188, 189, 190, 191, 311, 312, 488, 1043, 1249, 1310, 1320, 1329, 1366, 1370, 1414, 1569, 1639, 2560,
            2274, 2281, 2283, 2288, 2289, 2290, 2291, 2292, 2293, 2294, 2295, 2303, 2334,
            993, 1169, 1175, 1176, 1178, 1209, 1211, 1212, 1213,
            1808, 1810, 1815, 1816, 1817, 1833, 1835,
            682, 838, 883, 947, 961, 1025, 1260, 1367, 1371, 1376, 1392, 1401, 1402, 1408, 1409, 1413,
            1430, 1434, 1441, 1482, 1503, 1545, 517, 1507, 1510, 2176,
            1612, 1634, 1656, 1729, 1774, 1813, 1943, 1948, 2161, 2222, 2322, 2749, 2779, 2913, 2961, 2965 }) do
            assert(atlas.mountGuides[id], "missing guide " .. id)
        end
        local originalLocale, requestItem = atlas.getLocale, C_Item.RequestLoadItemDataByID
        for _, locale in ipairs({ "ruRU", "enUS" }) do
            atlas.getLocale = function() return locale end
            local dredwing = { id = 1376, spell = atlas.mountGuides[1376].spell }
            for id, kit in ipairs({ "Kyrian", "Venthyr", "NightFae", "Necrolord" }) do
                local route = atlas.sourceMountGuide(dredwing, { covenantVariant = id })
                local text = atlas.mountGuideSectionText(dredwing, route.sections[1])
                has(text, "|TInterface\\Icons\\UI_Sigil_" .. kit .. ":0:0|t\194\160")
                assert(not text:find("{covenant:", 1, true))
            end
            local ring = atlas.mountGuides[1503].sections[2]
            assert(ring.key == "Stone Ring · Necrolord Assault", "the sigil must preserve existing marks")
            has(atlas.covenantLabels(locale == "ruRU" and ring.title or ring.englishTitle), "UI_Sigil_Necrolord")
            local gloomhoof = { id = 1306, spell = 312767 }
            local soulwebSteps = atlas.mountGuides[gloomhoof.id].sections
            has(atlas.mountGuideSectionText(gloomhoof, soulwebSteps[2]), "|Hitem:181243|h")
            has(atlas.mountGuideSectionText(gloomhoof, soulwebSteps[3]), "|Hitem:181242|h")
            local sundancer = { id = 1307, spell = 312765 }
            local duel = atlas.mountGuideSectionText(sundancer, atlas.mountGuides[sundancer.id].sections[3])
            has(assert(duel:match("[^\n]*100%%[^\n]*"), "missing conditional reward"), "|Hspell:332461|h")
            local mawshroom = atlas.mountGuideSectionText({ id = 1507, spell = 354358 }, atlas.mountGuides[1507].sections[1])
            local name = locale == "ruRU" and "Инвазивный гриб Утробы" or "Invasive Mawshroom"
            has(mawshroom, "|Hpawatlasobject:369329|h[" .. name .. "]|h")
            has(mawshroom, "|Hitem:187153")
            has(mawshroom, "|Hpawatlaszone:1961|h")
            local portal = atlas.mountGuides[682]
            local portalName = locale == "ruRU" and "Грань Реальности" or "Edge of Reality"
            local note = atlas.acquisitionNotes[682]
            local card = atlas.sourceInlineLinks(locale == "ruRU" and note.text or note.englishText)
            has(card, "|Hpawatlasobject:239828|h[" .. portalName .. "]|h")
            has(card, "|Hpawatlasobject:239901|h")
            for _, step in ipairs({ 1, 5 }) do
                local text = atlas.mountGuideSectionText({ id = 682, spell = portal.spell }, portal.sections[step])
                has(text, "|Hpawatlasobject:239828|h[" .. portalName .. "]|h")
                if step == 5 then
                    has(text, "|Hpawatlasobject:239901|h")
                    has(text, "|Hitem:121815")
                end
            end
            -- The two ottuks have different barter lists. Other captures require a specific
            -- item in the field, which should remain an actionable link in both languages.
            for _, row in ipairs({
                { 1057, 275623, 161344, 161345 }, { 1258, 300150, 122637, 122674 },
                { 1311, 315014, 174927 }, { 1324, 316493, 161128 }, { 1469, 350219, 201883 },
                { 1546, 359409, 195502, 195496 }, { 1658, 376879, 193696, 193633, 193708 },
                { 1629, 374162, 199215, 202173 }, { 1674, 385738, 201420, 201421, 201422 },
            }) do
                local mount = { id = row[1], spell = row[2] }
                local guide = assert(atlas.sourceMountGuide(mount), "missing guide " .. mount.id)
                local body = {}
                for _, section in ipairs(guide.sections) do
                    body[#body + 1] = atlas.mountGuideSectionText(mount, section)
                end
                local text = table.concat(body, "\n")
                for i = 3, #row do has(text, "|Hitem:" .. row[i] .. "|h") end
                has(text, "|Hpawatlaspoint:" .. mount.id .. ":")
                assert(guide.sections[#guide.sections].completionMount == mount.id)
            end
            -- The identical note names refer to different world objects at each puzzle.
            local nightmare = atlas.mountGuides[961]
            local mount = { id = 961, spell = nightmare.spell }
            for stage, objectID in ipairs({ 270855, 272039, 272061, 272165, 272172, 272181, 272220, 272270 }) do
                has(atlas.mountGuideSectionText(mount, nightmare.sections[stage]), "|Hpawatlasobject:" .. objectID .. "|h")
            end
            for _, row in ipairs({
                { 2178, 447189, 223265, "не требуются", "no Faceless Masks" },
                { 2496, 1218229, 235700, "хотя бы две маски", "at least two Faceless Masks" },
                { 2497, 1218305, 235705, "хотя бы одну маску", "at least one Faceless Mask" },
                { 2498, 1218306, 235706, "хотя бы одну маску", "at least one Faceless Mask" },
                { 2499, 1218307, 235707, "хотя бы две маски", "at least two Faceless Masks" },
                { 2502, 1218317, 235712, "хотя бы одну маску", "at least one Faceless Mask" },
            }) do
                local mount = { id = row[1], spell = row[2] }
                local guide = assert(atlas.sourceMountGuide(mount))
                local route = { classification = { key = "loot", state = "current" } }
                local note = atlas.acquisitionNotes[mount.id]
                if note and note.sourceNames then mount.journalSourceRaw = "Drop: " .. note.sourceNames[2] end
                local reward = atlas.sourceGuaranteedReward(mount, route)
                if mount.id == 2178 or mount.id == 2502 then
                    assert(not reward, "searching a pile or collecting crafting reagents cannot guarantee the mount")
                else
                    assert(reward and reward.item == row[3], "defeating the summoned enemy guarantees the group's mount")
                    has(atlas.acquisitionNoteText(mount, route), locale == "ruRU" and "на всю группу" or "entire party")
                end
                local entrance = guide.sections[mount.id == 2496 and 2 or 1]
                local text = atlas.mountGuideSectionText(mount, entrance)
                has(text, locale == "ruRU" and row[4] or row[5])
                has(text, "|Hquest:86706")
                local body = {}
                for _, section in ipairs(guide.sections) do
                    body[#body + 1] = atlas.mountGuideSectionText(mount, section)
                end
                has(table.concat(body, "\n"), "|Hitem:" .. row[3])
            end
            for _, id in ipairs({ 1808, 1810, 1815, 1816, 1817, 1833, 1835 }) do
                local spell = id == 1815 and 424476 or atlas.vendorRenownRequirements[id].spell
                local mount = { id = id, spell = spell }
                local guide = assert(atlas.sourceMountGuide(mount))
                local body = {}
                for _, section in ipairs(guide.sections) do
                    body[#body + 1] = atlas.mountGuideSectionText(mount, section)
                end
                local text = table.concat(body, "\n")
                has(text, "|Hitem:" .. atlas.mountRewardItems[id][1].item)
                if id == 1815 then
                    has(text, "|Hcurrency:2650")
                    assert(not text:find("|Hitem:211376", 1, true), "Winter Night is a dewdrop reward")
                else
                    has(text, "|Hitem:208047")
                    has(text, "|Hitem:211376")
                    has(text, "|Hquest:78821")
                end
            end
        end
        atlas.getLocale = originalLocale
        for id, costs in pairs({ [151] = { 100, 20 }, [171] = { 70, 15 } }) do
            local buy = atlas.mountGuides[id].sections[4]
            for _, body in ipairs({ buy.text, buy.englishText }) do
                has(body, costs[1] .. " × {item:26045}")
                has(body, costs[2] .. " × {item:26044}")
            end
            local mission = atlas.mountGuides[id].sections[3]
            for _, body in ipairs({ mission.text, mission.englishText }) do
                has(body, "100 × {item:26045}")
                has(body, "40 × {item:26044}")
                has(body, "170 × {item:26045}")
                has(body, "35 × {item:26044}")
            end
        end
        for id, quests in pairs({ [1255] = { 57006, 56217, 56777, 2375 }, [1256] = { 57005, 56214, 56813, 2389 } }) do
            local sections = atlas.mountGuides[id].sections
            local start, train = sections[1].completionAll, sections[2].completionFriendship
            assert(start[1] == quests[1] and start[2][1] == quests[3] and sections[3].completionFlag.id == quests[2],
                "Nazjatar intro and personal gift must identify the correct combat ally")
            assert(train.factionID == quests[4] and train.threshold == 5700)
        end
        for id, vendor in pairs({ [618] = 85427, [645] = 87015 }) do
            local buy = atlas.mountGuides[id].sections[3]
            for _, body in ipairs({ buy.text, buy.englishText }) do
                has(body, "{npcID:" .. vendor .. "}")
                has(body, "{gold:5000}")
                has(body, "{currency:823}")
            end
        end
        local bowl = atlas.mountGuides[2496].points[3]
        assert(bowl.map == 2404 and bowl.x == .682 and bowl.y == .734 and bowl.npc == 237918, "gryphon bowl")
        local swarmite = atlas.mountGuides[2178]
        for _, city in ipairs({ { 3, 2403 }, { 4, 2404 } }) do
            local visited = {}
            for index in swarmite.sections[city[1]].text:gmatch("{point:(%d+)}") do
                local location = swarmite.points[tonumber(index)]
                assert(location.map == city[2] and not visited[index], "incorrect trash pile")
                visited[index] = true
            end
            local count = 0
            for _ in pairs(visited) do count = count + 1 end
            assert(count == 5, "incomplete trash pile route")
        end
        C_Item.RequestLoadItemDataByID = nil
        for id, expected in pairs({ [400] = 50, [802] = 120 }) do
            local guide, found, seen = atlas.mountGuides[id], 0, {}
            for _, section in ipairs(guide.sections) do
                if section.text:match("^{point:") then
                    for index in section.text:gmatch("{point:(%d+)}") do
                        local point = guide.points[tonumber(index)]
                        local key = table.concat({ point.map, point.x, point.y }, ":")
                        assert(not point.npc and not seen[key], "repeated or invalid search location for " .. id)
                        seen[key], found = true, found + 1
                    end
                    assert(section.text == section.englishText, "search routes differ between locales")
                end
            end
            assert(found == expected, "incomplete search route for " .. id)
        end
        -- Declined labels and reordered sentences must preserve every object link.
        local function objectIDs(text, pattern)
            local ids = {}
            for id in (text or ""):gmatch(pattern) do ids[#ids + 1] = id end
            table.sort(ids)
            return table.concat(ids, ",")
        end
        for id, guide in pairs(atlas.mountGuides) do
            local mount = { id = id, spell = guide.spell }
            local points = atlas.mountGuidePoints(mount) or {}
            for index, point in ipairs(points) do
                assert(not point.map or atlas.sourceUiMaps[point.map],
                    ("missing map %s in guide %d, point %d"):format(tostring(point.map), id, index))
            end
            for _, locale in ipairs({ "ruRU", "enUS" }) do
                atlas.getLocale = function() return locale end
                if guide.collection then
                    local intro = atlas.mountGuideSectionText(mount, guide.collection)
                    assert(objectIDs(intro, "|Hpawatlasobject:(%d+)|h") == objectIDs(guide.collection.englishIntroText, "{object:(%d+)"),
                        ("world object links differ in %s guide %d intro"):format(locale, id))
                end
                for step, section in ipairs(guide.sections) do
                    local body = locale == "ruRU" and section.text or section.englishText
                    for kind, token in (body or ""):gmatch("{(%a+):([^{}]*)}") do
                        if kind == "quest" or kind == "item" or kind == "achievement" or kind == "mount" then
                            assert(token:match("^[1-9]%d*$"), "guide " .. id .. " requires " .. kind .. " ID: " .. token)
                        end
                        local ref = tonumber(kind == "object" and token:match("^(%d+)") or token)
                        if ref and (kind == "object" or kind == "currency" or kind == "journal" or kind == "faction") then
                            local pair = atlas.referenceNames[kind][ref]
                            assert(pair and pair[1] and pair[2], "missing " .. kind .. " labels in guide " .. id .. ": " .. token)
                        elseif ref and kind == "npcID" then
                            assert(atlas.referenceNames.npc[ref] or atlas.questGiverNames[ref] or atlas.sourceNpcNames[ref],
                                "missing NPC fallback in guide " .. id .. ": " .. token)
                        elseif ref and kind == "zone" then
                            assert(atlas.sourceUiMaps[ref], "missing zone in guide " .. id .. ": " .. token)
                        end
                    end
                    for index in (body or ""):gmatch("{npc:(%d+)") do
                        index = tonumber(index)
                        if index > 0 then
                            assert(points[index] and points[index].npc and points[index].npc > 0,
                                "NPC waypoint without a creature ID in guide " .. id .. ", point " .. index)
                        end
                    end
                    local text = atlas.mountGuideSectionText(mount, section)
                    assert(#text > 0 and not text:match("{%a+:%d+"), "unresolved link in guide " .. id)
                    assert(objectIDs(text, "|Hpawatlasobject:(%d+)|h") == objectIDs(section.englishText, "{object:(%d+)"),
                        ("world object links differ in %s guide %d, step %d"):format(locale, id, step))
                    for index, caption in text:gmatch("|Hpawatlasnpc:%d+:(%d+)|h(.-)|h") do
                        local name = atlas.guideNpcName(points[tonumber(index)])
                        assert(not name or caption == name, "NPC in " .. locale .. " guide " .. id .. ": " .. caption .. " / " .. tostring(name))
                    end
                end
            end
        end
        local oldMap = atlas.mapName
        atlas.mapName = function(id) return "Map " .. id end
        local function place(point)
            return atlas.sourcePlaceLabel(point.map, point.place, point.englishPlace)
        end
        local front = atlas.mountGuides[413].points
        assert(place(front[3]) == "Map 338" and place(front[6]) == "The Molten Flow")
        local maps = { [2613] = true, [2636] = true, [2638] = true }
        for _, point in ipairs(atlas.mountGuides[3062].points) do
            if maps[point.map] then
                assert(place(point) == "Map " .. point.map)
                maps[point.map] = nil
            end
        end
        assert(not next(maps), "all Atal'Utek vaults have waypoints")
        atlas.mapName = oldMap
        atlas.getLocale, C_Item.RequestLoadItemDataByID = originalLocale, requestItem
        local gearglider = { id = 1482, spell = 353264 }
        local tidestallion = { id = 1260, spell = 300153 }
        local barter = atlas.mountGuides[1260].sections
        local savedCurrency = C_CurrencyInfo
        C_CurrencyInfo = { GetCurrencyInfo = function(id)
            assert(id == 1721)
            return { name = "Prismatic Manapearl", iconFileID = 123456, quality = 3 }
        end }
        local stock = atlas.mountGuideSectionText(tidestallion, barter[3])
        has(stock, "|Hcurrency:1721|h|T123456:16:16|t [Радужная манажемчужина]|h")
        local price = atlas.mountGuideSectionText(tidestallion, barter[4])
        has(price, "|Hpawatlascoin:6660000|h666 |TInterface\\MoneyFrame\\UI-GoldIcon:")
        local trade = atlas.mountGuideSectionText(tidestallion, barter[#barter])
        for _, id in ipairs({ 169783, 169780, 170100 }) do
            has(stock, "|Hitem:" .. id)
            has(trade, "|Hitem:" .. id)
        end
        C_CurrencyInfo = savedCurrency
        local reward = atlas.questMountRewards[gearglider.id]
        assert(#reward.quests == 1 and not atlas.questProgressGuide(gearglider, reward))
        assert(not atlas.questRewardProgressSteps(reward))
        for i, flag in ipairs({ 92080, 92079, 92081, 92082 }) do
            local section = atlas.mountGuides[gearglider.id].sections[i + 1]
            assert(section.completionFlag.id == flag and section.completionFlag.account)
        end
        for id, expected in pairs({
            [1253] = { 55608, 54086, 54929, 55373, 55697, 54922, 56168, 54083, 56175, 55696, 55753, 55622 },
            [1729] = { 74787, 75598 },
            [1545] = { 65901, 65907, 65770, 65761, 65711, 66676, 72512 },
            [1834] = { 77677, 78398, 77697, 77711, 77762 },
            [2222] = { 83627, 83719, 83720, 83721, 84246, 83722 },
            -- Feeding daily 86486 resets and cannot be a permanent quest milestone.
            [2469] = { 86482, 86483, 86484, 86485 },
        }) do
            local guide = atlas.mountGuides[id]
            local mount = { id = id, spell = guide.spell }
            local view = assert(atlas.questProgressGuide(mount, atlas.questMountRewards[id]))
            assert(view ~= guide and #view.sections == #expected)
            for i, questID in ipairs(expected) do
                local section = view.sections[i]
                local step = section.progressQuest
                assert(step.id == questID and atlas.hasSourceCoordinates(view.points[step.point]))
                if questID == 56168 then
                    for _, item in ipairs({ 168215, 168216, 168217 }) do
                        has(section.text, "{item:" .. item .. "}")
                        has(section.englishText, "{item:" .. item .. "}")
                    end
                end
            end
        end
        do
            local savedLog, savedClass, savedRace = C_QuestLog, UnitClass, UnitRace
            local savedFaction = faction
            local flags = {}
            C_QuestLog = { IsQuestFlaggedCompleted = function(id) return flags[id] == true end }
            local serpent = atlas.questMountRewards[448]
            local serpentView = assert(atlas.questProgressGuide({ id = 448, spell = serpent.spell }, serpent))
            local egg = serpentView.sections[6]
            assert(#egg.progressAlternatives == 3 and not atlas.progressGuideSectionCompleted(egg))
            local activeQuests = {}
            C_QuestLog.IsOnQuest = function(id) return activeQuests[id] end
            activeQuests[30139], activeQuests[30141] = false, false
            assert(atlas.progressGuideSectionActive(egg) == nil, "one unreadable egg keeps the activity unknown")
            activeQuests[30140] = true
            assert(atlas.progressGuideSectionActive(egg), "accepting the second egg starts the same checkpoint")
            activeQuests[30140] = false
            assert(atlas.progressGuideSectionActive(egg) == false, "all egg alternatives are inactive")
            flags[30140], flags[30141] = true, true
            assert(atlas.progressGuideSectionCompleted(egg))
            local done, total = atlas.questRewardChainProgress(serpent, atlas.questRewardProgressSteps(serpent))
            assert(done == 1 and total == #serpentView.sections, "two eggs complete the same step")

            local gilneas = atlas.questMountRewards[1949]
            local gilneasMount = { id = 1949, spell = gilneas.spell }
            local azmerloth = atlas.questMountRewards[1591]
            local azmerlothMount = { id = 1591, spell = azmerloth.spell }
            local theme = setmetatable({}, { __index = atlas })
            assert(loadfile("UI/Theme.lua"))("PawAtlas", theme)
            do
                local mount = { id = 3161 }
                local detail = { tradingPost = true, history = "Past offer" }
                theme.legacySourceDetails = function() return detail end
                theme.tradingPostOffer = function() return { unknown = true } end
                assert(not theme.ui.sourceAlternatives(mount, true), "Trading Post is already on the card")
                assert(theme.ui.sourceAlternatives(mount, false).offer.unknown, "keep Trading Post as an alternate source")
                detail.alternatives = "Another source"
                assert(theme.ui.sourceAlternatives(mount, true).text == detail.alternatives)
                theme.legacySourceDetails, theme.tradingPostOffer = nil, nil
            end
            do
                local savedTooltip, savedParent, savedCursor = GameTooltip, UIParent, GetCursorPosition
                local anchor, left, top
                UIParent = { GetEffectiveScale = function() return .75 end, GetSize = function() return 1600, 1000 end }
                GameTooltip = {
                    SetOwner = function(_, _, value) anchor = value end,
                    GetEffectiveScale = function() return .5 end, GetSize = function() return 380, 320 end,
                    Show = function() end, ClearAllPoints = function() end,
                    SetPoint = function(_, point, parent, relative, x, y)
                        assert(point == "TOPLEFT" and parent == UIParent and relative == "BOTTOMLEFT")
                        left, top = x, y
                    end,
                }
                GetCursorPosition = function() return 360, 300 end
                local button = { GetHyperlinksEnabled = function() return false end }
                local card = { GetHyperlinksEnabled = function() return true end }
                local scroll = { atlasMountGuide = true }
                theme.ui.setTooltipOwner(button)
                theme.ui.showTooltip(button)
                assert(anchor == "ANCHOR_TOP" and not left, "ordinary controls keep their owner anchor")
                local label = { atlasCursorTooltip = true, GetHyperlinksEnabled = button.GetHyperlinksEnabled }
                theme.ui.setTooltipOwner(label)
                theme.ui.showTooltip(label)
                assert(anchor == "ANCHOR_NONE" and left == 732 and top - 320 == 612, "text labels can opt into cursor placement")
                left, top = nil, nil
                theme.ui.setTooltipOwner(card)
                theme.ui.showTooltip(card)
                assert(anchor == "ANCHOR_NONE" and left == 732 and top - 320 == 612, "card links anchor at the cursor, not the center of the price row")
                left, top = nil, nil
                theme.ui.setTooltipOwner(scroll)
                theme.ui.showTooltip(scroll)
                assert(anchor == "ANCHOR_NONE" and left == 732 and top - 320 == 612, "guide tooltips clear the scaled cursor by their bottom edge")
                GetCursorPosition = function() return 1190, 740 end
                theme.ui.showTooltip(scroll)
                assert(left == 2016 and top == 1468, "guide tooltip moves below near the top and stays inside the right edge")
                GetCursorPosition = function() return 1190, 10 end
                theme.ui.showTooltip(scroll)
                assert(left == 2016 and top == 352, "refresh near the bottom right fits the tooltip above the cursor")
                GameTooltip, UIParent, GetCursorPosition = savedTooltip, savedParent, savedCursor
            end
            local savedLocale, savedQuestLink = atlas.getLocale, GetQuestLink
            local requested, loaded = {}, {}
            local titles = { ruRU = "В Гилнеас", enUS = "To Gilneas" }
            GetQuestLink = function() end
            C_QuestLog.RequestLoadQuestByID = function(id) requested[id] = true end
            C_QuestLog.GetTitleForQuestID = function(id) return loaded[id] and titles[atlas.getLocale()] end

            -- The same open node must recover even if the request or the title arrives late.
            -- Synthetic IDs stay cold even after all the guide links above have been resolved.
            local coldID, requests, nativeTitle = 990001, 0, nil
            local request, readTitle = C_QuestLog.RequestLoadQuestByID, C_QuestLog.GetTitleForQuestID
            C_QuestLog.RequestLoadQuestByID = function(id) assert(id == coldID); requests = requests + 1 end
            C_QuestLog.GetTitleForQuestID = function(id) if id == coldID then return nativeTitle end end
            local section = { title = "Walkthrough heading", englishTitle = "Walkthrough heading",
                progressQuest = { id = coldID, name = "Reward name", englishName = "Reward name" } }
            local missing = {}
            local placeholder = atlas.L("SOURCE_QUEST_LABEL") .. " #" .. coldID
            assert(not atlas.referenceNames.quest[coldID], "an unlisted quest must still exercise the ID fallback")
            assert(theme.ui.questProgressHeading(section, missing) == placeholder)
            has(atlas.sourceInlineLinks("{quest:" .. coldID .. "}"), "|Hquest:" .. coldID .. ":0|h[" .. placeholder .. "]|h")
            has(atlas.sourceInlineLinks("{quest:" .. coldID .. ":Author title}"), "|Hquest:" .. coldID .. ":0|h[Author title]|h")
            assert(missing[coldID] and requests == 1)
            frames[1].callback(nil, "QUEST_DATA_LOAD_RESULT", coldID, true)
            assert(theme.ui.questProgressHeading(section, missing):find("#" .. coldID, 1, true))
            local retry = table.remove(timers)
            assert(retry and retry[1] == 1, "an empty successful response schedules a retry")
            retry[2]()
            atlas.retryMissingQuestTitle(coldID)
            atlas.retryMissingQuestTitle(coldID)
            assert(requests == 2, "an empty successful response permits a single recovery request")
            nativeTitle, missing = "Title from the client...", {}
            assert(theme.ui.questProgressHeading(section, missing) == nativeTitle and not next(missing))
            has(atlas.sourceInlineLinks("{quest:" .. coldID .. "}"), "|h[" .. nativeTitle .. "]|h")
            atlas.retryMissingQuestTitle(coldID)
            assert(requests == 2, "a ready title needs no further requests")
            coldID, nativeTitle, requests = 990002, nil, 0
            section = { progressQuest = { id = coldID } }
            assert(theme.ui.questProgressHeading(section):find("#" .. coldID, 1, true))
            atlas.retryMissingQuestTitle(coldID)
            assert(requests == 2, "a missing load event cannot block a visible node's recovery request")
            nativeTitle = "Late native name"
            assert(theme.ui.questProgressHeading(section) == nativeTitle)
            C_QuestLog.RequestLoadQuestByID, C_QuestLog.GetTitleForQuestID = request, readTitle

            for _, data in ipairs({ { "Alliance", 78177, 78178, 66036, 70373 }, { "Horde", 78178, 78177, 66704, 70371 } }) do
                local questID, otherID, firstAzmerloth, secondAzmerloth = unpack(data, 2)
                faction = data[1]
                local view = assert(atlas.questProgressGuide(gilneasMount, gilneas))
                local section = view.sections[1]
                assert(#view.sections == 11 and section.progressQuest.id == questID and not section.progressAlternatives)
                activeQuests[questID], activeQuests[otherID] = false, true
                assert(atlas.progressGuideSectionActive(section) == false, "only the visible faction's quest can be active")
                assert(not section.progressQuest.name and not section.progressQuest.englishName)
                local names = assert(atlas.referenceNames.quest[questID])
                local headingMissing = {}
                assert(theme.ui.questProgressHeading(section, headingMissing) == names[atlas.getLocale() == "ruRU" and 1 or 2]
                    and requested[questID] and headingMissing[questID], "the cold heading shows its exact title and awaits the native result")
                loaded[questID] = true
                frames[1].callback(nil, "QUEST_DATA_LOAD_RESULT", questID, true)
                for locale, name in pairs(titles) do
                    atlas.getLocale = function() return locale end
                    assert(theme.ui.questProgressHeading(section) == name, "the selected quest uses Retail data when it arrives")
                    has(atlas.sourceQuestReference(section.progressQuest.id, name), "|Hquest:" .. questID .. ":0|")
                end
                flags[questID], flags[otherID] = nil, true
                assert(atlas.progressGuideSectionCompleted(section), "either faction can complete the checkpoint")
                local azmerlothView = assert(atlas.questProgressGuide(azmerlothMount, azmerloth))
                local byID = {}
                for _, node in ipairs(azmerlothView.sections) do byID[node.progressQuest.id] = node end
                assert(byID[firstAzmerloth] and not byID[firstAzmerloth].progressAlternatives)
                assert(byID[secondAzmerloth] and not byID[secondAzmerloth].progressAlternatives)
                assert(byID[firstAzmerloth].parallelPeers == byID[66035].parallelPeers and byID[66035].parallelPeers == 66035)
                assert(byID[66029].parallelGroup == 66660 and byID[66029].parallelLane ~= byID[66037].parallelLane)
                assert(view.sections[2].parallelGroup == 78182 and view.sections[3].parallelGroup == 78182)
                assert(view.sections[2].parallelLane ~= view.sections[3].parallelLane and not view.sections[4].parallelGroup)
            end
            faction = "Neutral"
            atlas.getLocale = function() return "ruRU" end
            local neutralGilneas = atlas.questProgressGuide(gilneasMount, gilneas).sections[1]
            local gilneasAlternatives = neutralGilneas.progressAlternatives
            assert(#gilneasAlternatives == 2 and gilneasAlternatives[1].progressQuest.id == 78177
                and gilneasAlternatives[2].progressQuest.id == 78178, "an unknown faction can see both quests")
            assert(theme.ui.questProgressHeading(neutralGilneas) == "В Гилнеас (Альянс) / В Гилнеас (Орда)")
            flags[78178] = true
            local gilneasDone, gilneasTotal = atlas.questRewardChainProgress(gilneas, atlas.questRewardProgressSteps(gilneas))
            assert(gilneasDone == 1 and gilneasTotal == 11, "completing both versions counts once")
            atlas.getLocale, GetQuestLink = savedLocale, savedQuestLink

            local rogue = atlas.questMountRewards[884]
            local rogueMount = { id = 884, spell = rogue.spell }
            for playerFaction, questID in pairs({ Alliance = 46089, Horde = 46178 }) do
                faction = playerFaction
                local view = assert(atlas.questProgressGuide(rogueMount, rogue))
                assert(#view.sections == 2 and view.sections[2].progressQuest.id == questID)
            end
            faction = "Horde"
            local hawkstrider = atlas.questMountRewards[1600]
            local hawkMount = { id = 1600, spell = hawkstrider.spell }
            UnitRace = function() return "Blood Elf", "BloodElf", 10 end
            for classID, questID in pairs({ [1] = 65653, [2] = 63490 }) do
                UnitClass = function() return "Class", "CLASS", classID end
                local view = assert(atlas.questProgressGuide(hawkMount, hawkstrider))
                assert(#view.sections == 14 and view.sections[14].progressQuest.id == questID)
                local summons = view.sections[1].progressAlternatives
                assert(#summons == 2 and summons[1].progressQuest.id == 63479 and summons[2].progressQuest.id == 65652)
            end
            UnitClass = function() end
            assert(not atlas.questProgressGuide(hawkMount, hawkstrider), "unknown class cannot select an ending")
            C_QuestLog, UnitClass, UnitRace = savedLog, savedClass, savedRace
            faction = savedFaction
        end
        for id, final in pairs({ [1503] = 64202, [1656] = 72738, [2322] = 85811, [2913] = 96502, [2161] = 96510 }) do
            local reward = atlas.questMountRewards[id]
            local view = assert(atlas.questProgressGuide({ id = id, spell = reward.spell }, reward))
            assert(view.entry == "questProgress" and view.sections[#view.sections].progressQuest.id == final)
            for _, section in ipairs(view.sections) do assert(section.progressQuest and not section.completionFlag) end
        end
        for id, note in pairs(atlas.acquisitionNotes) do
            if note.finalRewardItem or note.directUnlock then
                local mount = { id = id, spell = note.spell }
                if note.sourceNames then mount.journalSourceRaw = "Drop: " .. note.sourceNames[2] end
                if note.sourcePlaces then mount.journalSourceRaw = mount.journalSourceRaw .. "\nМесто: " .. note.sourcePlaces[2] end
                local choice = { classification = { key = note.route, state = "current" },
                    vendor = note.vendorNPC and { npc = note.vendorNPC } }
                local reward = assert(atlas.sourceGuaranteedReward(mount, choice))
                assert(reward.item == note.finalRewardItem and reward.method == "completion")
                choice.separateSource = true
                assert(not atlas.sourceGuaranteedReward(mount, choice))
                if note.sourceNames then
                    choice.separateSource = nil
                    mount.journalSourceRaw = "Drop: Another source"
                    assert(not atlas.sourceGuaranteedReward(mount, choice), "changed loot source must not inherit a guarantee")
                end
            end
        end
        local oldTask, oldCount, oldReward, oldLoaded = C_TaskQuest, GetNumQuestLogRewards, GetQuestLogRewardInfo, HaveQuestRewardData
        local active, item, loaded, requests = false, 138201, false, 0
        C_TaskQuest = { IsActive = function(id) return active and id == 43798 end,
            RequestPreloadRewardData = function(id) assert(id == 43798); requests = requests + 1 end }
        HaveQuestRewardData = function() return loaded end
        GetNumQuestLogRewards = function() return 1 end
        GetQuestLogRewardInfo = function() return nil, nil, nil, nil, nil, item end
        local kosumoth = { id = 838, spell = 223018, journalSourceRaw = "Drop: Kosumoth the Hungering" }
        local route = { classification = { key = "loot", state = "current" } }
        assert(not atlas.sourceGuaranteedReward(kosumoth, route))
        active = true
        assert(not atlas.sourceGuaranteedReward(kosumoth, route) and requests == 1)
        assert(not atlas.sourceGuaranteedReward(kosumoth, route) and requests == 1)
        loaded = true
        assert(atlas.sourceGuaranteedReward(kosumoth, route).item == 138201)
        item = 140261
        assert(not atlas.sourceGuaranteedReward(kosumoth, route), "the pet rotation cannot guarantee the mount")
        C_TaskQuest, GetNumQuestLogRewards, GetQuestLogRewardInfo, HaveQuestRewardData = oldTask, oldCount, oldReward, oldLoaded
    end
    do
        local mount = { id = 1025, spell = 261395 }
        local expected = { 27944, 156724, 156725, 156726, 156727, 156791, 156780, 156786, 156783, 156782,
            156790, 156775, 156776, 156773, 156774, 156789, 156793, 156771, 156770, 156767, 156788, 156761,
            156758, 156764, 156787, 156798 }
        local originalLocale = atlas.getLocale
        for _, locale in ipairs({ "enUS", "ruRU" }) do
            atlas.getLocale = function() return locale end
            local items, points = {}, {}
            for _, section in ipairs(atlas.mountGuides[mount.id].sections) do
                local body = assert(atlas.mountGuideSectionText(mount, section))
                assert(not body:find("{item:", 1, true) and not body:find("{point:", 1, true))
                for id in body:gmatch("|Hitem:(%d+)") do items[tonumber(id)] = true end
                for index in body:gmatch("|Hpawatlaspoint:1025:(%d+)|h") do points[tonumber(index)] = true end
            end
            for _, id in ipairs(expected) do assert(items[id], "missing guide item " .. id .. " in " .. locale) end
            for i in ipairs(atlas.acquisitionNotes[mount.id].points) do
                assert(points[i], "missing guide waypoint " .. i .. " in " .. locale)
            end
        end
        atlas.getLocale = originalLocale
    end
    do
        local log = C_QuestLog
        local mount = { id = 1813, spell = 424082 }
        local eventChoice = { classification = { key = "event", state = "current" } }
        C_QuestLog = { IsQuestFlaggedCompleted = function() return false end }
        local quest = assert(atlas.sourceCardQuest(mount, eventChoice))
        assert(quest.id == 77282 and not atlas.cardQuestCompleted(quest))
        assert(not atlas.acquisitionNoteText(mount, eventChoice):find("|Hquest:", 1, true))
        C_QuestLog.IsQuestFlaggedCompletedOnAccount = function(id) return id == 77282 end
        assert(atlas.cardQuestCompleted(quest) and not atlas.cardQuestCompleted({ id = 77282 }))
        assert(not atlas.sourceCardQuest(mount, questChoice))
        C_QuestLog = log
    end
    do
        local log, currency, traits = C_QuestLog, C_CurrencyInfo, C_Traits
        local weekly, balance = 86447, 7
        C_QuestLog = {
            IsQuestFlaggedCompleted = function(id) return id == 92405 or id == 84998 end,
            IsQuestFlaggedCompletedOnAccount = function(id) return id == weekly or id == 85001 end,
        }
        local swiftwing = { id = 2550, spell = 1233516 }
        local reward = assert(atlas.directQuestReward(swiftwing, questChoice))
        local steps = atlas.questProgressGuide(swiftwing, reward).sections
        local done, count = atlas.questRewardChainProgress(reward, atlas.questRewardProgressSteps(reward))
        assert(done == 2 and count == 16 and #steps == count, "the prologue counts only this character's quests")
        assert(steps[1].progressQuest.id == 92405 and steps[count].progressQuest.id == 85213)
        assert(steps[4].parallelGroup == 85002 and steps[5].parallelGroup == 85002
            and steps[11].parallelGroup == 85186 and steps[12].parallelGroup == 85186)
        local start = atlas.questRewardWaypoints(swiftwing, questChoice)[1]
        assert(start.map == 2339 and start.npc == 250839 and atlas.sourceNpcDisplayIDs[start.npc] == 140019)
        for _, section in ipairs(steps) do assert(atlas.questGiverWaypoints[section.progressQuest.id]) end

        local invasions = atlas.mountGuides[2602].sections
        for i = 2, 5 do
            assert(invasions[i].liveProgress and atlas.progressGuideSectionCompleted(invasions[i]) == (i == 3))
        end
        weekly = nil
        assert(not atlas.progressGuideSectionCompleted(invasions[3]), "the previous week's pod is not permanent")
        local items, journal = C_Item, C_MountJournal
        local pods, mountItem, learned = 20, 0, false
        C_Item = { GetItemCount = function(id) return id == 246240 and pods or id == 246159 and mountItem or 0 end }
        C_MountJournal = { GetMountInfoByID = function(id)
            return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, id == 2602 and learned
        end }
        assert(atlas.progressGuideSectionCompleted(invasions[6]) and not atlas.progressGuideSectionCompleted(invasions[7]))
        pods, mountItem = 0, 1
        assert(atlas.progressGuideSectionCompleted(invasions[6]) and atlas.progressGuideSectionCompleted(invasions[7]))
        mountItem, learned = 0, true
        assert(atlas.progressGuideSectionCompleted(invasions[6]) and atlas.progressGuideSectionCompleted(invasions[7]))
        C_Item, C_MountJournal = items, journal
        C_CurrencyInfo = { GetCurrencyInfo = function(id) if id == 3303 then return { quantity = balance } end end }
        local cheap, costly = atlas.mountGuides[2557].sections[2], atlas.mountGuides[2552].sections[2]
        assert(cheap.liveProgress and costly.liveProgress and atlas.progressGuideSectionCompleted(cheap)
            and not atlas.progressGuideSectionCompleted(costly))
        balance = 10
        assert(atlas.progressGuideSectionCompleted(costly))
        balance = 0
        assert(not atlas.progressGuideSectionCompleted(cheap))
        local orbs = atlas.mountGuides[2655].sections[2]
        C_Traits = { GetConfigIDByTreeID = function(id) if id == 1115 then return 42 end end,
            GetNodeInfo = function(id, node) if id == 42 and node == 105872 then return { ranksPurchased = 1 } end end }
        assert(atlas.progressGuideSectionCompleted(orbs))
        C_Traits.GetNodeInfo = function() error("unavailable trait tree") end
        assert(atlas.progressGuideSectionCompleted(orbs) == nil)
        C_QuestLog, C_CurrencyInfo, C_Traits = log, currency, traits
    end
    do
        local log, items = C_QuestLog, C_Item
        local flags = { [64313] = true, [64338] = true, [83333] = true, [84642] = true, [84644] = true, [84646] = true }
        local held, active
        C_QuestLog = {
            IsQuestFlaggedCompleted = function(id) return flags[id] == true end,
            IsQuestFlaggedCompletedOnAccount = function(id) return id == 82998 or id == 84647 end,
            IsOnQuest = function(id) return id == active end,
        }
        C_Item = { GetItemCount = function(id) return id == held and 1 or 0 end }
        local done = atlas.progressGuideSectionCompleted
        local caches = atlas.mountGuides[2159].sections[3]
        for _, step in ipairs(caches.completionAll) do
            assert(step.weeklyFlag == step.id, "weekly caches must stay out of permanent Warband history")
        end
        assert(caches.liveProgress and not done(caches), "the weekly quest and other characters' caches do not open all four")
        flags[84647] = true
        assert(done(caches))
        flags[84642] = nil
        assert(not done(caches), "cache progress must clear with the weekly flags")
        assert(done(atlas.mountGuides[2192].sections[1]), "Beledar's map marker is a Warband unlock")
        for id, item in pairs({ [803] = 187283, [1493] = 187282 }) do
            local steps = atlas.mountGuides[id].sections
            local loot, turnIn = steps[#steps - 1], steps[#steps]
            local quest = atlas.questAcquisitionChains[id].finalQuest
            assert(loot.liveProgress and not done(loot) and not done(turnIn), "a daily kill is not a quest starter")
            held = item
            assert(done(loot) and not done(turnIn))
            held, active = nil, quest
            assert(done(loot) and not done(turnIn), "accepting the quest can consume the starter")
            active, flags[quest] = nil, true
            assert(done(loot) and done(turnIn))
        end
        C_QuestLog, C_Item = log, items
    end
    local invitation = { id = 656, spell = 171850 }
    local reward = assert(atlas.directQuestReward(invitation, questChoice))
    assert(reward.starter == 140495 and reward.prerequisites[1].id == 44057 and reward.quests[1].id == 44058)
    assert(atlas.questRouteGuide(invitation, questChoice).starter.englishText:find("Paragon", 1, true))
    assert(atlas.questRouteGuide(invitation, { classification = questChoice.classification, contextOnly = true }) == nil)
    assert(atlas.sourceNavigationHidden({ id = 1441, spell = 344577 }))
    local deathcycle = { id = 1948, spell = 428068, kind = "Квест" }
    assert(not atlas.sourceNavigationHidden(deathcycle, questChoice) and atlas.questRouteGuide(deathcycle, questChoice),
        "the confirmed Deathcycle waypoints supplement the multi-stage guide")
    local anchors = atlas.mountLocations(deathcycle, nil, true)
    assert(#anchors == 2 and anchors[1].npc == 242602 and anchors[1].map == 2404
        and anchors[2].npc == 242545 and anchors[2].map == 2339,
        "only the initial Deathcycle and final assembly frame are pinpointed")
    local deathcycleGuide = atlas.mountGuides[deathcycle.id]
    local originalLocale = atlas.getLocale
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        atlas.getLocale = function() return locale end
        local final = atlas.mountGuideSectionText(deathcycle, deathcycleGuide.sections[#deathcycleGuide.sections])
        for _, item in ipairs({ 240188, 240190, 240182, 240185, 240181, 240179, 211089 }) do
            has(final, "|Hitem:" .. item)
        end
        local reagents = atlas.mountGuideSectionText(deathcycle, deathcycleGuide.sections[#deathcycleGuide.sections - 1])
        has(reagents, "|Hpawatlasnpc:1948:6|h")
        has(reagents, "|Hpawatlasnpc:1948:7|h")
    end
    atlas.getLocale = originalLocale
    assert(deathcycleGuide.points[6].npc == 31247 and deathcycleGuide.points[6].displayID == 27533)
    assert(deathcycleGuide.points[7].npc == 61650 and deathcycleGuide.points[7].displayID == 42183)
    assert(atlas.sourceNavigationHidden({ id = 2561, spell = 1233561 }))
    assert(atlas.sourceNavigationHidden({ id = 2749, spell = 1260356 }))
    local humility = { id = 1395, spell = 334386, kind = "Добыча" }
    assert(atlas.sourceNavigationHidden(humility) and not atlas.navigationPoints[humility.id])
    assert(loadfile("Core/VendorSources.lua"))("PawAtlas", atlas)
    local vendor = assert(atlas.extraCovenantPurchase(humility))
    assert(vendor.npc == 174937 and vendor.map == 1708 and vendor.x == .6291 and vendor.y == .3090)
    assert(not atlas.sourceNavigationHidden(humility, { vendor = vendor }))
    assert(atlas.classifyMountSource(humility).key == "loot")
    assert(atlas.classifyMountSource(humility, { vendor = vendor }).key == "purchase")
    has(vendor.conditions, "5000 |Hcurrency:1813|h")
    has(vendor.conditions, "100 |Hcurrency:1885|h")
    assert(not vendor.conditions:find("Известность", 1, true) and not vendor.conditions:find("Renown", 1, true))
    local dugal = assert(waypoints(2980))[1]
    assert(dugal.map == 2509 and dugal.quest == 96305 and dugal.npc == 264611,
        "the vault waypoint refers only to Du'gal")
    faction = nil
    assert(waypoints(55) == nil and waypoints(311) == nil and waypoints(188)[1].quest == 11109,
        "unknown player faction may only see unrestricted quest waypoints")
    atlas.mapName, UnitFactionGroup = savedMapName, savedFaction
end
do
    local guildOffer = atlas.reviewedVendorOffers[619]
    local boar = { id = 619, spell = guildOffer.spell, journalSourceRaw = guildOffer.native[2] }
    boar.journalSourceOverride, boar.reviewedVendorOffer = atlas.reviewedVendorSource(boar)
    local guildVendors = assert(atlas.vendorSources(boar))
    assert(#guildVendors == 2 and guildVendors[1].faction == "Alliance" and guildVendors[2].faction == "Horde")
    local terms = guildVendors[1].conditions
    has(terms, "|Hachievement:9669|h")
    has(terms, "4000|TInterface")
    local savedReputation, standing = C_Reputation, 7
    C_Reputation = { GetGuildFactionData = function() return standing and { reaction = standing } end }
    local function standingText()
        return atlas.decorateSource({ id = 619, journalSourceRaw = terms, purchaseRequirement = true })
    end
    has(standingText(), "Почтение")
    standing = 8
    has(standingText(), "ui-questtracker-tracker-check")
    standing = nil
    has(standingText(), "Текущая репутация: —")
    C_Reputation = { GetFactionDataByID = function(id)
        assert(id == 1105)
        return standing and { reaction = standing }
    end }
    local function oracleText()
        return atlas.acquisitionNoteText({ id = 278, spell = 61294 }, { classification = { key = "loot", state = "current" } })
    end
    has(oracleText(), "Текущая репутация: —")
    has(oracleText(), "|Hitem:39878")
    has(oracleText(), "Цена: |Hpawatlascoin:30000|h3 |T")
    has(oracleText(), "|Hpawatlasfaction:1105|h")
    standing = 6
    has(oracleText(), "Текущая репутация: Уважение")
    assert(not oracleText():match("Уважение.*ui%-questtracker%-tracker%-check"))
    standing = 7
    has(oracleText(), "Текущая репутация: Почтение")
    assert(oracleText():match("Текущая репутация: Почтение.*ui%-questtracker%-tracker%-check"))
    standing = 8
    has(oracleText(), "Текущая репутация: Превознесение")
    C_Reputation = savedReputation
end
do
    local savedLocale, savedItem, savedTradeSkill = atlas.getLocale, C_Item, C_TradeSkillUI
    local craftText = atlas.mountCraftReagentText
    local recipes = atlas.protoformMountRecipes
    C_Item, C_TradeSkillUI = nil, nil
    atlas.getLocale = function() return "enUS" end
    local function slotText(count, id)
        local reagent = assert(atlas.protoformReagentNames[id])
        return ("%d |Hitem:%d|h|TInterface\\Icons\\%s:0:0|t|h"):format(count, id, reagent.icon)
    end
    local known = 0
    for itemID, recipe in pairs(recipes) do
        local text = assert(craftText(itemID))
        known = known + 1
        assert(atlas.mountCraftRecipes[itemID] == recipe.spell and #recipe.slots == 3)
        local slots = {}
        for _, slot in ipairs(recipe.slots) do
            slots[#slots + 1] = slotText(slot[1], slot[2])
        end
        assert(text == "Реагенты: " .. table.concat(slots, " + "), "each ingredient has a separate icon link")
    end
    assert(known == 24 and not craftText(188808), "the quest reward Patient Bufonid has no crafting recipe")
    local guided = {}
    for mountID, rewards in pairs(atlas.mountRewardItems) do
        local itemID = rewards[1].item
        local recipe = recipes[itemID]
        if recipe then
            local guide = assert(atlas.mountGuides[mountID], "missing synthesis guide for " .. mountID)
            assert(not guided[itemID] and #guide.sections == 4)
            guided[itemID] = true
            local mount = { id = mountID, spell = guide.spell }
            for _, locale in ipairs({ "ruRU", "enUS" }) do
                atlas.getLocale = function() return locale end
                local rendered = {}
                for i, section in ipairs(guide.sections) do
                    rendered[i] = atlas.mountGuideSectionText(mount, section)
                    assert(not rendered[i]:find("{%a+:"), "unresolved link in " .. mountID .. "/" .. locale)
                end
                assert(rendered[1]:find("|Hquest:65427:", 1, true))
                assert(rendered[2]:find("|Hitem:", 1, true) and rendered[4]:find("|Hquest:", 1, true))
                assert(rendered[4]:find("|Hitem:" .. itemID .. "|", 1, true))
                for _, slot in ipairs(recipe.slots) do
                    assert(rendered[3]:find("|Hitem:" .. slot[2] .. "|", 1, true))
                end
            end
        end
    end
    for itemID in pairs(recipes) do assert(guided[itemID], "missing guide for crafted item " .. itemID) end
    for itemID, slots in pairs(atlas.mountCraftFallbackSlots) do
        local text = assert(craftText(itemID))
        for _, slot in ipairs(slots) do
            local id = slot[2]
            local info = assert(atlas.craftReagentInfo[id])
            has(text, ("%d |Hitem:%d|h|TInterface\\Icons\\%s:0:0|t|h"):format(slot[1], id, info.icon))
        end
    end
    atlas.getLocale = function() return "ruRU" end
    has(craftText(188809), table.concat({ slotText(350, 188957), slotText(1, 189178), slotText(1, 187633) }, " + "))

    local output, slots = 188808, {}
    C_TradeSkillUI = { GetRecipeSchematic = function(id, recraft)
        assert(id == 365062 and recraft == false)
        return { outputItemID = output, reagentSlotSchematics = slots }
    end }
    has(craftText(188809), slotText(350, 188957))
    output = 188809
    for _, slot in ipairs(recipes[188809].slots) do
        slots[#slots + 1] = {
            required = true, quantityRequired = slot[1] + 1, reagents = { { itemID = slot[2] } },
        }
        if #slots < 3 then has(craftText(188809), slotText(350, 188957)) end
    end
    has(craftText(188809), slotText(351, 188957))
    local requested = {}
    C_Item = {
        GetItemIconByID = function(id) return id == 188957 and 123456 or nil end,
        GetItemInfo = function(id)
            if id == 188957 then return "Частица творения", "|cffffffff|Hitem:188957:0:0|h[Частица творения]|h|r" end
        end,
        RequestLoadItemDataByID = function(id) requested[id] = (requested[id] or 0) + 1 end,
    }
    has(craftText(188809), "351 |cffffffff|Hitem:188957:0:0|h|T123456:0:0|t|h|r")
    has(craftText(188809), slotText(2, 189178))
    assert(requested[189178] == 1 and requested[187633] == 1 and requested[188957] == nil)
    atlas.getLocale, C_Item, C_TradeSkillUI = savedLocale, savedItem, savedTradeSkill
end
do
    local craftText = atlas.mountCraftReagentText
    local savedSlots, savedInfo = atlas.mountCraftFallbackSlots, atlas.craftReagentInfo
    local savedItem, savedTradeSkill = C_Item, C_TradeSkillUI
    atlas.mountCraftFallbackSlots = { [65891] = { { 1, 65892 }, { 8, 65893, 65894 } } }
    atlas.craftReagentInfo = {
        [65892] = { icon = "inv_alchemy_enchantedvial" },
        [65893] = { icon = "inv_misc_dust_06" },
        [65894] = { icon = "inv_misc_truegold" },
    }
    C_Item, C_TradeSkillUI = nil, nil
    local fallback = assert(craftText(65891))
    has(fallback, "1 |Hitem:65892|h|TInterface\\Icons\\inv_alchemy_enchantedvial:0:0|t|h + "
        .. "8 |Hitem:65893|h|TInterface\\Icons\\inv_misc_dust_06:0:0|t|h/|Hitem:65894|h|TInterface\\Icons\\inv_misc_truegold:0:0|t|h")
    local slots = { { required = true, quantityRequired = 2, reagents = { { itemID = 65892 } } } }
    C_TradeSkillUI = { GetRecipeSchematic = function(id, recraft)
        assert(id == 93328 and recraft == false)
        return { outputItemID = 65891, reagentSlotSchematics = slots }
    end }
    assert(craftText(65891) == fallback, "partial recipe schematics preserve all verified fallback slots")
    slots[2] = { required = true, quantityRequired = 11, reagents = { {} } }
    assert(craftText(65891) == fallback, "a required reagent without an item ID is incomplete")
    slots[2].reagents = { { itemID = 65893 }, { itemID = 65894 } }
    slots[3] = { required = true, hiddenInCraftingForm = true, quantityRequired = 20, reagents = { { itemID = 65894 } } }
    local live = assert(craftText(65891))
    has(live, "2 |Hitem:65892")
    has(live, " + 11 |Hitem:65893")
    assert(not live:find("20 |Hitem:", 1, true), "hidden slots are excluded from the reagent row")
    atlas.mountCraftFallbackSlots, atlas.craftReagentInfo = savedSlots, savedInfo
    C_Item, C_TradeSkillUI = savedItem, savedTradeSkill
end
do
    local mount = { id = 1834, spell = 427041, kind = "Квест" }
    local direct = assert(atlas.directQuestReward(mount, {}))
    assert(direct.quests[1].id == 77762 and direct.quests[1].item == 210774)
    local item = assert(atlas.questRewardItem(mount, direct))
    assert(item.item == 210774 and item.quality == 4 and item.icon)
    assert(item.name == "Поводья охряного ящера из Сна" and item.englishName == "Reins of the Ochre Dreamtalon")
    assert(not atlas.questRewardItem(mount, atlas.directQuestReward(mount, { separateSource = true })))
    assert(not atlas.questRewardItem({ id = mount.id, spell = mount.spell + 1 }, direct))

    local gearglider = { id = 1482, spell = 353264, kind = "Квест" }
    local geargliderReward = assert(atlas.directQuestReward(gearglider, {}))
    local geargliderItem = assert(atlas.questRewardItem(gearglider, geargliderReward, geargliderReward.journalDetail.source))
    assert(geargliderItem.item == 186639 and geargliderItem.quality == 4)
    assert(geargliderItem.icon == "Interface\\Icons\\inv_brokermount_light")
    assert(geargliderItem.name == "Техноглайдер попечителя картеля Зи"
        and geargliderItem.englishName == "Xy Trustee's Gearglider")
    assert(atlas.questRewardItem(gearglider, geargliderReward, geargliderReward.journalDetail.englishSource))
    local factionLevels = { [2736] = 9, [2564] = 6 }
    local previousMajor = C_MajorFactions
    C_MajorFactions = {
        GetMajorFactionData = function(id)
            return { isUnlocked = true, renownLevel = factionLevels[id] }
        end,
    }
    gearglider.journalSourceOverride = geargliderReward.journalDetail.source
    has(atlas.decorateSource(gearglider), "Известность: 8  (Текущая известность: 9)")
    local snail = { id = 1729, spell = 408313, journalSourceRaw = 'Задание: "Улитколепно"' }
    has(atlas.decorateSource(snail), "Известность: 7  (Текущая известность: 6)")
    C_MajorFactions = previousMajor
    assert(not atlas.questRewardItem(gearglider, geargliderReward, "|Hitem:186639:0|h[Reward]|h"))

    local beforeFaction, faction = UnitFactionGroup, nil
    function UnitFactionGroup() return faction end
    local branches = { spell = mount.spell, quests = {
        { id = 1, item = 210774, faction = "Alliance" }, { id = 2, item = 100, faction = "Horde" },
    } }
    assert(not atlas.questRewardItem(mount, branches), "different rewards do not pick an arbitrary branch")
    faction = "Alliance"
    assert(atlas.questRewardItem(mount, branches).item == 210774)
    faction = "Horde"
    assert(atlas.questRewardItem(mount, branches).item == 100)
    assert(not atlas.questRewardItem(mount, { spell = mount.spell, quests = { branches.quests[1] } }))
    UnitFactionGroup = beforeFaction
end
do
    local oldFaction, oldLog = UnitFactionGroup, C_QuestLog
    local records = { { 1255, "Alliance", 56217, 149804, 92032, 169200 },
        { 1256, "Horde", 56214, 150209, 91373, 169199 } }
    for _, player in ipairs({ "Alliance", "Horde" }) do
        UnitFactionGroup = function() return player end
        for _, record in ipairs(records) do
            local id, side, final, npc, display, item = unpack(record)
            local source = atlas.questMountRewards[id]
            local mount = { id = id, spell = source.spell, kind = "Квест" }
            local choice = { classification = { key = "quest", state = "current" }, questReward = source }
            local reward = assert(atlas.directQuestReward(mount, choice))
            local target = assert(atlas.questRewardTarget(reward))
            assert(target.npc == npc and atlas.sourceNpcDisplayIDs[npc] == display and target.quest == final)
            local result = assert(atlas.questRewardItem(mount, reward))
            assert(result.item == item and result.name and result.englishName and result.icon and result.quality == 4)
            assert(atlas.questRewardFaction(mount) == side)
            local steps = atlas.questRewardProgressSteps(reward)
            for _, completedQuest in ipairs({ 56214, 56217 }) do
                C_QuestLog = { IsQuestFlaggedCompleted = function(q) return q == completedQuest end }
                local done, count = atlas.questRewardChainProgress(reward, steps)
                assert(count == 1 and done == (completedQuest == final and 1 or 0))
                local view = assert(atlas.questProgressGuide(mount, reward))
                assert(view.sections[1].progressQuest.id == final)
            end
        end
    end
    UnitFactionGroup, C_QuestLog = oldFaction, oldLog
end
do
    local oldFaction = UnitFactionGroup
    local records = { { 1043, "Horde", 50944, 135744, 89375, 159146 },
        { 1772, "Horde", 75874, 122696, 79372, 206566 }, { 1773, "Alliance", 75877, 142073, 87599, 206567 } }
    for _, player in ipairs({ "Alliance", "Horde" }) do
        UnitFactionGroup = function() return player end
        for _, record in ipairs(records) do
            local id, side, final, npc, display, item = unpack(record)
            local source = atlas.questMountRewards[id]
            local mount = { id = id, spell = source.spell, kind = "Квест" }
            local choice = { classification = { key = "quest", state = "current" }, questReward = source }
            local reward = assert(atlas.directQuestReward(mount, choice))
            local points = atlas.questRewardWaypoints(mount, choice)
            assert((points ~= nil) == (side == player))
            local target = assert(atlas.questRewardTarget(reward, points and points[1]))
            assert(target.quest == final and target.npc == npc and atlas.sourceNpcDisplayIDs[npc] == display)
            assert(atlas.questRewardFaction(mount) == side and atlas.questRewardItem(mount, reward).item == item)
        end
    end
    UnitFactionGroup = oldFaction
end
do
    local oldQuest, oldQuestLink, oldSpell, oldMount, oldMap = C_QuestLog, GetQuestLink, C_Spell, C_MountJournal, C_Map
    local oldAchievement, oldAchievementLink, oldLocale = GetAchievementInfo, atlas.nativeAchievementLink, atlas.getLocale
    local oldRefresh = atlas.refreshSourceDetails
    local warm, refreshed, requested = false, 0, {}
    local spellNames = { [366670] = "Live spell", [97560] = "Live fire hawk", [72808] = "Live frostbrood mount" }
    GetQuestLink = function() end
    C_QuestLog = { GetTitleForQuestID = function(id) if warm and id == 47137 then return "Живое название задания" end end }
    C_Spell = {
        GetSpellName = function(id) if warm then return spellNames[id] end end,
        GetSpellLink = function(id)
            if warm and spellNames[id] then return ("|Hspell:%d:0|h[%s]|h"):format(id, spellNames[id]) end
        end,
        RequestLoadSpellData = function(id) requested[id] = (requested[id] or 0) + 1 end,
    }
    C_MountJournal = { GetMountInfoByID = function(id)
        if id == 417 then return warm and "Имя маунта из журнала" or nil, 97560 end
        if id == 365 then return nil, 72808 end
    end }
    C_Map = { GetMapInfo = function(id) if warm and id == 2472 then return { mapID = id, name = "Живое имя карты" } end end }
    GetAchievementInfo = function(id) if warm and id == 40870 then return id, "Живое достижение" end end
    atlas.nativeAchievementLink = function(id)
        if warm and id == 40870 then return "|Hachievement:40870:0:1|h[Живое достижение]|h" end
    end
    local mount = { id = 1943, spell = 428013 }
    local body = "{quest:47137:Квест из данных} {spellName:366670:Заклинание из данных} {spell:366670:Ссылка из данных} "
        .. "{achievement:40870:Достижение из данных} |cffffff00|Hachievement:40870|h[Старая ссылка]|h|r "
        .. "{zone:2472} {zone:2472:Тазавеш} в {zone:2472:открытом Тазавеше}"
    atlas.getLocale = function() return "ruRU" end
    local function render() return atlas.mountGuideSectionText(mount, { text = body }) end
    local cold = render()
    has(cold, "|Hquest:47137:0|h[" .. assert(atlas.referenceNames.quest[47137])[1] .. "]|h")
    has(cold, "Заклинание из данных")
    has(cold, "|Hspell:366670|h[Ссылка из данных]|h")
    has(cold, "|Hachievement:40870|h[Достижение из данных]|h")
    has(cold, "|Hachievement:40870|h[Старая ссылка]|h")
    has(cold, "|Hpawatlaszone:2472|hТазавеш|h")
    render()
    assert(requested[366670] == 1, "spell names and links share one pending request")

    local sections = atlas.mountGuides[mount.id].sections
    local puzzle
    for _, section in ipairs(sections) do
        if section.englishText:find("{mount:417}", 1, true) then puzzle = section; break end
    end
    assert(puzzle, "the bilingual puzzle uses the mount journal IDs")
    local coldPuzzle = atlas.mountGuideSectionText(mount, puzzle)
    has(coldPuzzle, "|Hspell:97560|h[…]|h")
    has(coldPuzzle, "|Hspell:72808|h[…]|h")
    while #timers > 0 do table.remove(timers, 1)[2]() end
    atlas.refreshSourceDetails = function() refreshed = refreshed + 1 end
    frames[1].callback(nil, "SPELL_DATA_LOAD_RESULT", 100, true)
    frames[1].callback(nil, "SPELL_DATA_LOAD_RESULT", 366670, false)
    assert(#timers == 0, "unrelated and failed results do not refresh the scroll")
    warm = true
    frames[1].callback(nil, "SPELL_DATA_LOAD_RESULT", 366670, true)
    frames[1].callback(nil, "SPELL_DATA_LOAD_RESULT", 97560, true)
    assert(#timers == 1, "successful spell results share one refresh")
    table.remove(timers, 1)[2]()
    assert(refreshed == 1)
    local live = render()
    has(live, "|Hquest:47137:0|h[Живое название задания]|h")
    has(live, "Live spell |Hspell:366670:0|h[Live spell]|h")
    assert(select(2, live:gsub("|Hachievement:40870:0:1|h%[Живое достижение%]|h", "")) == 2)
    assert(select(2, live:gsub("|Hpawatlaszone:2472|hЖивое имя карты|h", "")) == 2)
    has(live, "|Hpawatlaszone:2472|hоткрытом Тазавеше|h")
    assert(atlas.guideZoneName(2472) == "Живое имя карты")
    local zone = atlas.sourceUiMaps[2472][1]
    assert(atlas.sourcePlaceLabel(2472, zone .. " · таверна") == "Живое имя карты · таверна")
    assert(atlas.sourcePlaceLabel(2472, "У входа в таверну") == "У входа в таверну")
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        atlas.getLocale = function() return locale end
        local livePuzzle = atlas.mountGuideSectionText(mount, puzzle)
        has(livePuzzle, "|Hspell:97560:0|h[Имя маунта из журнала]|h")
        has(livePuzzle, "|Hspell:72808:0|h[Live frostbrood mount]|h")
        for _, spec in ipairs({ { 2912, "item", 263579 }, { 3023, "item", 275656 }, { 1404, "achievement", 14339 } }) do
            local id, kind, reference = unpack(spec)
            local guide, indexed = atlas.mountGuides[id], false
            atlas.forEachMountGuideReference(guide.collection, guide.points, function(key, value)
                if key == kind and value == reference then indexed = true end
            end)
            assert(indexed, "a collection introduction must track its own links")
            local intro = atlas.mountGuideSectionText({ id = id, spell = guide.spell }, guide.collection)
            has(intro, "|H" .. kind .. ":" .. reference)
        end
    end

    C_QuestLog, GetQuestLink, C_Spell, C_MountJournal, C_Map = oldQuest, oldQuestLink, oldSpell, oldMount, oldMap
    GetAchievementInfo, atlas.nativeAchievementLink, atlas.getLocale = oldAchievement, oldAchievementLink, oldLocale
    atlas.refreshSourceDetails = oldRefresh
end
do
    local oldItem, oldQuest, oldQuestLink, oldSpell = C_Item, C_QuestLog, GetQuestLink, C_Spell
    local oldRefresh, oldPendingRefresh, oldTimers = atlas.refreshSourceDetails, atlas.refreshPendingCard, timers
    local oldAchievement, oldCount, oldCriteria = C_AchievementInfo, GetAchievementNumCriteria, GetAchievementCriteriaInfo
    local oldLocale = atlas.getLocale
    atlas.getLocale = function() return "enUS" end
    local ready, requested = {}, {}
    local first = { item = 900001, quest = 900002, spell = 900003 }
    local second = { item = 900004 }
    local absent = { spell = 900005 }
    local success = { item = 900006, achievement = 900007 }
    local selected, pending, shown, paints
    local function request(id) requested[id] = (requested[id] or 0) + 1 end
    local function link(kind, id)
        return ready[id] and ("|H%s:%d:0|h[%s]|h"):format(kind, id, ready[id]) or nil
    end
    C_Item = {
        RequestLoadItemDataByID = request,
        GetItemInfo = function(id) return ready[id], link("item", id), ready[id] and 1 end,
    }
    do
        local read = C_Item.GetItemInfo
        C_Item.GetItemInfo = function(id)
            return "Known container", ("|Hitem:%d|h[Known container]|h"):format(id), nil
        end
        for _, id in ipairs({ 180646, 237133 }) do
            local dependencies = atlas.collectCardDependencies(atlas.sourceItemInfo, id)
            assert(not next(dependencies), "a known container with pending quality cannot hide the card")
        end
        C_Item.GetItemInfo = read
    end
    C_QuestLog = { RequestLoadQuestByID = request }
    GetQuestLink = function(id) return link("quest", id) end
    C_Spell = { RequestLoadSpellData = request, GetSpellLink = function(id) return link("spell", id) end }
    C_AchievementInfo = { IsValidAchievement = function(id) return id == success.achievement end }
    GetAchievementNumCriteria = function() return 1 end
    GetAchievementCriteriaInfo = function(id)
        if ready[id] then return "Live criterion", nil, false, 3, 4 end
    end
    timers, atlas.refreshSourceDetails = {}, nil

    local function render(selection)
        selected = selection
        local parts = {}
        pending = atlas.collectCardDependencies(function()
            if selection.item then parts[#parts + 1] = atlas.sourceItemReference(selection.item, "Stored item") end
            if selection.quest then parts[#parts + 1] = atlas.sourceQuestReference(selection.quest, "Stored quest") end
            if selection.spell then parts[#parts + 1] = atlas.sourceSpellReference(selection.spell, "Stored spell") end
            if selection.achievement then
                local completed, total = atlas.achievementProgress(selection.achievement)
                if completed then parts[#parts + 1] = completed .. "/" .. total end
            end
        end)
        if not next(pending) then
            shown = table.concat(parts, " ")
            paints = (paints or 0) + 1
        else
            shown = nil
        end
    end
    atlas.refreshPendingCard = function(kind, id)
        if pending[kind] and (id == nil or pending[kind][id]) then render(selected) end
    end
    local function fire(event, id, success)
        frames[1].callback(nil, event, id, success)
        while #timers > 0 and timers[1][1] == 0 do table.remove(timers, 1)[2]() end
    end

    render(first)
    assert(not shown and pending.item[first.item] and pending.quest[first.quest] and pending.spell[first.spell])
    render(first)
    assert(requested[first.item] == 1 and requested[first.quest] == 1 and requested[first.spell] == 1)

    ready[first.item], ready[first.quest] = "Live item", "Live quest"
    fire("ITEM_DATA_LOAD_RESULT", first.item, true)
    fire("QUEST_DATA_LOAD_RESULT", first.quest, true)
    assert(not shown and not pending.item and not pending.quest and pending.spell[first.spell])

    render(second)
    assert(not shown and pending.item[second.item] and not pending.spell)
    ready[first.spell] = "Live spell"
    fire("SPELL_DATA_LOAD_RESULT", first.spell, true)
    assert(selected == second and not shown and not paints, "a late response belongs to the previous selection")

    fire("ITEM_DATA_LOAD_RESULT", second.item, false)
    assert(not shown and pending.item[second.item] and requested[second.item] == 1)
    local retry = table.remove(timers, 1)
    assert(retry and retry[1] > 0)
    retry[2]()
    assert(not shown and requested[second.item] == 2)
    fire("ITEM_DATA_LOAD_RESULT", second.item, false)
    assert(shown and not next(pending), "a terminal failure releases the selected card to its stored data")
    has(shown, "|Hitem:900004|h[Stored item]|h")

    render(success)
    assert(not shown and pending.item[success.item] and pending.achievement[success.achievement])
    ready[success.item] = "Loaded on selection"
    fire("ITEM_DATA_LOAD_RESULT", success.item, true)
    assert(not shown and not pending.item and pending.achievement[success.achievement])
    ready[success.achievement] = true
    fire("CRITERIA_UPDATE")
    assert(not next(pending))
    has(shown, "|Hitem:900006:0|h[Loaded on selection]|h")
    has(shown, "3/4")

    render(first)
    has(shown, "|Hitem:900001:0|h[Live item]|h")
    has(shown, "|Hquest:900002:0|h[Live quest]|h")
    has(shown, "|Hspell:900003:0|h[Live spell]|h")
    C_Spell.RequestLoadSpellData = nil
    render(absent)
    assert(not next(pending) and not requested[absent.spell], "an unavailable request cannot block the card")
    has(shown, "|Hspell:900005|h[Stored spell]|h")

    C_Item, C_QuestLog, GetQuestLink, C_Spell = oldItem, oldQuest, oldQuestLink, oldSpell
    C_AchievementInfo, GetAchievementNumCriteria, GetAchievementCriteriaInfo = oldAchievement, oldCount, oldCriteria
    atlas.refreshSourceDetails, atlas.refreshPendingCard, timers = oldRefresh, oldPendingRefresh, oldTimers
    atlas.getLocale = oldLocale
end
print("passed: achievement counterparts, source links, waypoint identity, world map routing, class labels, renown, NPC portrait identity, quest givers, quest reward items, protoform recipes and card dependency loading")
