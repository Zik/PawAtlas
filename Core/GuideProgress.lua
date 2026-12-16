local _, atlas = ...
local events = CreateFrame("Frame")
local pendingSteps, queued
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
                local list = pendingSteps[kind]
                list[#list + 1] = { id = id, section = section }
            end
        end
    end
end

local function observeSteps()
    queued = nil
    local changed
    for kind in pairs(requested) do
        requested[kind] = nil
        if atlas.guideAutoMarksEnabled() then
            local list = pendingSteps[kind]
            local observation = kind == "quest" and { character = {}, account = {} } or kind == "criterion" and {} or nil
            for i = #list, 1, -1 do
                local entry = list[i]
                if atlas.progressGuideSectionCompleted(entry.section, observation) == true then
                    saveStep("guideAutoSteps", entry.id, entry.section, true)
                    table.remove(list, i)
                    changed = true
                end
            end
        end
    end
    if changed and atlas.refreshOpenGuideMarks then atlas.refreshOpenGuideMarks() end
end

local function queueObservation(kind)
    if #pendingSteps[kind] == 0 then return end
    requested[kind] = true
    if queued then return end
    queued = true
    C_Timer.After(0, observeSteps)
end

function atlas.applyGuideAutoMarks()
    if atlas.guideAutoMarksEnabled() then
        if not pendingSteps then indexPendingSteps() end
        for event in pairs(eventKinds) do events:RegisterEvent(event) end
        for kind in pairs(pendingSteps) do queueObservation(kind) end
    else
        for event in pairs(eventKinds) do events:UnregisterEvent(event) end
    end
    if atlas.refreshOpenGuideMarks then atlas.refreshOpenGuideMarks() end
end

events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then atlas.applyGuideAutoMarks()
    elseif pendingSteps and eventKinds[event] then
        local kind = eventKinds[event]
        queueObservation(kind)
        if kind == "achievement" then queueObservation("criterion") end
        if kind == "quest" then queueObservation("bag") end
    end
end)
