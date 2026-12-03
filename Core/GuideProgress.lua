local _, atlas = ...
local events = CreateFrame("Frame")
local pendingSteps, queued

function atlas.guideAutoMarksEnabled()
    local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(settings) == "table" and settings.guideAutoMarks == true
end

local function stepValue(field, mountID, section)
    local all = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB[field]
    local steps = type(all) == "table" and all[mountID]
    if type(steps) == "table" then return steps[section.key or section.englishTitle] end
end

local function saveStep(field, mountID, section, value)
    local key = section.key or section.englishTitle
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
function atlas.guideStepMarked(mountID, section)
    local manual = stepValue("guideSteps", mountID, section)
    if type(manual) == "boolean" then return manual, true end
    return atlas.guideAutoMarksEnabled() and stepValue("guideAutoSteps", mountID, section) == true, false
end

function atlas.setGuideStepMarked(mountID, section, marked)
    saveStep("guideSteps", mountID, section, marked)
end

local function observeSteps()
    queued = nil
    if not atlas.guideAutoMarksEnabled() then return end
    if not pendingSteps then
        pendingSteps = {}
        for id, guide in pairs(atlas.mountGuides or {}) do
            for _, section in ipairs(guide.sections or {}) do
                if (section.progressQuest or section.completionFlag or section.completionStep or section.countComplete)
                    and not stepValue("guideAutoSteps", id, section) then
                    pendingSteps[#pendingSteps + 1] = { id = id, section = section }
                end
            end
        end
    end
    local changed
    for i = #pendingSteps, 1, -1 do
        local entry = pendingSteps[i]
        if atlas.progressGuideSectionCompleted(entry.section) == true then
            saveStep("guideAutoSteps", entry.id, entry.section, true)
            table.remove(pendingSteps, i)
            changed = true
        end
    end
    if changed and atlas.refreshOpenGuideMarks then atlas.refreshOpenGuideMarks() end
end

local function queueObservation()
    if queued or (pendingSteps and #pendingSteps == 0) then return end
    queued = true
    C_Timer.After(0, observeSteps)
end

function atlas.applyGuideAutoMarks()
    if atlas.guideAutoMarksEnabled() then
        events:RegisterEvent("QUEST_LOG_UPDATE")
        events:RegisterEvent("QUEST_TURNED_IN")
        queueObservation()
    else
        events:UnregisterEvent("QUEST_LOG_UPDATE")
        events:UnregisterEvent("QUEST_TURNED_IN")
    end
    if atlas.refreshOpenGuideMarks then atlas.refreshOpenGuideMarks() end
end

events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_ENTERING_WORLD" then atlas.applyGuideAutoMarks()
    else queueObservation() end
end)
