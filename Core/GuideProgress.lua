local _, atlas = ...
local events = CreateFrame("Frame")
local pendingSteps, queued, questSweep
local byQuest, byGuide = {}, {}
local requested = {}
local eventKinds = {
    QUEST_LOG_UPDATE = "quest", QUEST_TURNED_IN = "quest", BAG_UPDATE_DELAYED = "bag",
    NEW_MOUNT_ADDED = "mount", MOUNT_JOURNAL_SEARCH_UPDATED = "mount",
    ACHIEVEMENT_EARNED = "achievement", RECEIVED_ACHIEVEMENT_LIST = "achievement", UPDATE_FACTION = "standing",
    CRITERIA_UPDATE = "criterion",
    PET_JOURNAL_LIST_UPDATE = "pet",
    NEW_TOY_ADDED = "toy", TOYS_UPDATED = "toy",
    GARRISON_TALENT_COMPLETE = "talent", GARRISON_TALENT_UPDATE = "talent",
    GARRISON_BUILDING_ACTIVATED = "building", GARRISON_BUILDING_LIST_UPDATE = "building",
}

function atlas.guideAutoMarksEnabled()
    local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(settings) == "table" and settings.guideAutoMarks == true
end

local function stepKey(field, section)
    if field == "guideAutoSteps" and section.autoKey then return section.autoKey end
    return section.key or section.englishTitle
end

local function stepValue(field, mountID, section)
    local all = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB[field]
    local steps = type(all) == "table" and all[mountID]
    if type(steps) == "table" then return steps[stepKey(field, section)] end
end

local function saveStep(field, mountID, section, value)
    local key = stepKey(field, section)
    if not key or stepValue(field, mountID, section) == value then return end
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    local all = MountAtlasAccountDB[field]
    if type(all) ~= "table" then all = {}; MountAtlasAccountDB[field] = all end
    if type(all[mountID]) ~= "table" then all[mountID] = {} end
    all[mountID][key] = value
    if not next(all[mountID]) then all[mountID] = nil end
    if not next(all) then MountAtlasAccountDB[field] = nil end
end

-- Existing true marks remain manual. False is an explicit override, nil releases it.
function atlas.guideStepMarked(mountID, section, observation)
    local manual = stepValue("guideSteps", mountID, section)
    if type(manual) == "boolean" then return manual, true end
    if not atlas.guideAutoMarksEnabled() then return false, false end
    -- Personal flags and spendable materials must still be present on this character.
    if section.liveProgress then return atlas.progressGuideSectionCompleted(section, observation) == true, false end
    return stepValue("guideAutoSteps", mountID, section) == true, false
end

function atlas.setGuideStepMarked(mountID, section, marked)
    saveStep("guideSteps", mountID, section, marked)
end

local function indexEntry(index, id, entry)
    if type(id) ~= "number" then return end
    local entries = index[id] or {}
    entries[entry] = true
    index[id] = entries
end

local function indexQuest(step, entry)
    if type(step) == "table" and not step.id then
        for _, option in ipairs(step) do indexQuest(option, entry) end
    else
        local id = type(step) == "table" and (step.weeklyFlag or step.finalQuest or step.id) or step
        indexEntry(byQuest, id, entry)
    end
end

local function indexPendingSteps()
    pendingSteps = { quest = {}, mount = {}, achievement = {}, criterion = {}, standing = {},
        pet = {}, toy = {}, talent = {}, building = {}, bag = {} }
    for id, guide in pairs(atlas.mountGuides or {}) do
        for _, section in ipairs(guide.sections or {}) do
            local kind
            if section.completionMount then kind = "mount"
            elseif section.completionPet then kind = "pet"
            elseif section.completionToy then kind = "toy"
            elseif section.completionGarrisonTalent then kind = "talent"
            elseif section.completionTradingPost then kind = "building"
            elseif section.completionAchievement or section.completionAllAchievements then kind = "achievement"
            elseif section.completionCriterion then kind = "criterion"
            elseif section.completionStanding or section.completionFriendship then kind = "standing"
            elseif section.progressQuest or section.completionFlag or section.completionStep
                or section.completionAll then kind = "quest"
            elseif section.countComplete then kind = "bag" end
            if kind and not section.liveProgress and not stepValue("guideAutoSteps", id, section) then
                local entry = { id = id, section = section }
                pendingSteps[kind][entry] = true
                if kind == "quest" then
                    indexEntry(byGuide, id, entry)
                    indexQuest(section.completionAll or section.completionStep or section.progressQuest or section.completionFlag, entry)
                end
            end
        end
    end
end

local function observe(kind, entries)
    local pending = pendingSteps[kind]
    local observation = kind == "quest" and { character = {}, account = {}, questScope = {} } or kind == "criterion" and {} or nil
    local changed
    for entry in pairs(entries) do
        if pending[entry] and atlas.progressGuideSectionCompleted(entry.section, observation) == true then
            saveStep("guideAutoSteps", entry.id, entry.section, true)
            pending[entry] = nil
            changed = true
        end
    end
    return changed
end

function atlas.observeGuideQuests(mountID)
    if byGuide[mountID] and atlas.guideAutoMarksEnabled() then
        return observe("quest", byGuide[mountID])
    end
end

local function observeSteps()
    queued = nil
    local changed
    for kind, entries in pairs(requested) do
        requested[kind] = nil
        if atlas.guideAutoMarksEnabled() and observe(kind, entries) then changed = true end
    end
    if changed and atlas.refreshOpenGuideMarks then atlas.refreshOpenGuideMarks() end
end

local function queueObservation(kind, subset)
    local pending = pendingSteps[kind]
    if not next(pending) then return end
    if not subset then
        requested[kind] = pending
    elseif requested[kind] ~= pending then
        local entries = requested[kind] or {}
        for entry in pairs(subset) do entries[entry] = true end
        requested[kind] = entries
    end
    if queued then return end
    queued = true
    C_Timer.After(0, observeSteps)
end

-- Hidden flags can change without a turn-in. Keep one trailing check during
-- a burst of log updates, even when the journal never becomes quiet.
local function queueQuestSweep()
    if questSweep or not next(pendingSteps.quest) then return end
    local function run()
        if questSweep ~= run then return end
        questSweep = nil
        queueObservation("quest")
    end
    questSweep = run
    C_Timer.After(3, run)
end

function atlas.applyGuideAutoMarks()
    questSweep = nil
    if atlas.guideAutoMarksEnabled() then
        if not pendingSteps then indexPendingSteps() end
        events:RegisterEvent("PLAYER_LOGOUT")
        for event in pairs(eventKinds) do events:RegisterEvent(event) end
        for kind in pairs(pendingSteps) do queueObservation(kind) end
    else
        events:UnregisterEvent("PLAYER_LOGOUT")
        for event in pairs(eventKinds) do events:UnregisterEvent(event) end
    end
    if atlas.refreshOpenGuideMarks then atlas.refreshOpenGuideMarks() end
end

events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function(_, event, id)
    if event == "PLAYER_ENTERING_WORLD" then atlas.applyGuideAutoMarks()
    elseif event == "PLAYER_LOGOUT" then
        if (questSweep or requested.quest) and atlas.guideAutoMarksEnabled() then
            questSweep, requested.quest = nil, nil
            observe("quest", pendingSteps.quest)
        end
    elseif pendingSteps and eventKinds[event] then
        local kind = eventKinds[event]
        if kind == "quest" then
            if event == "QUEST_TURNED_IN" and not (issecretvalue and issecretvalue(id)) and byQuest[id] then
                queueObservation("quest", byQuest[id])
            end
            queueQuestSweep()
            queueObservation("bag")
        else
            queueObservation(kind)
            if kind == "achievement" then queueObservation("criterion") end
        end
    end
end)
