local _, atlas = ...
local events = CreateFrame("Frame")
local watched, repeatableFlags
local retryLogin, nextRetry, scheduledSnapshot
local pending = {}
local scopeRequests = {}
local repeatableRewards = atlas.repeatableMountRewards or {}

function atlas.warbandQuestProgressEnabled()
    local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(settings) == "table" and settings.showWarbandQuestProgress == true
end

local function questBoolean(api, id)
    if not api then return end
    local ok, value = pcall(api, id)
    if ok and not (issecretvalue and issecretvalue(value)) and type(value) == "boolean" then return value end
end

function atlas.questScopeReady(id)
    if not HaveQuestData or questBoolean(HaveQuestData, id) == true then
        scopeRequests[id] = nil
        return true
    end
    local now = GetTime()
    if (not scopeRequests[id] or now - scopeRequests[id] >= 30) and C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        scopeRequests[id] = now
        pcall(C_QuestLog.RequestLoadQuestByID, id)
    end
    return false
end

-- These are the quest-only conditions used by progressGuideSectionCompleted.
local function questCondition(section)
    if type(section) ~= "table" or section.id then return section end
    if section.completionMount or section.completionToy or section.completionPet or section.completionCriterion
        or section.completionAchievement or section.completionAllAchievements
        or section.completionTradingPost or section.completionGarrisonTalent
        or section.completionFriendship or section.completionStanding or section.countComplete then return end
    if section.completionAll then return section.completionAll, true end
    return section.completionStep or section.progressQuest or section.completionFlag
end

local function indexStep(step)
    if type(step) == "number" then
        watched[step] = true
    elseif type(step) == "table" then
        if step.weeklyFlag then
            repeatableFlags[step.weeklyFlag] = true
        elseif step.id then
            indexStep(step.finalQuest or step.id)
        else
            for _, alternative in ipairs(step) do indexStep(alternative) end
        end
    end
end

local function indexGuideLink(kind, id)
    if kind == "quest" and not watched[id] and not (atlas.repeatableGuideQuests and atlas.repeatableGuideQuests[id]) then
        watched[id] = "link"
    end
end

local function indexQuests()
    watched, repeatableFlags = {}, {}
    for _, chain in pairs(atlas.questAcquisitionChains or {}) do
        indexStep(chain.quests)
        indexStep(chain.firstQuest)
        indexStep(chain.finalQuest)
        indexStep(chain.prerequisite)
    end
    for _, reward in pairs(atlas.questMountRewards or {}) do
        indexStep(reward.progressQuests)
        indexStep(reward.prerequisites)
        for _, quest in ipairs(reward.quests) do
            indexStep(quest)
            indexStep(quest.progressQuests)
        end
    end
    for _, chain in pairs(atlas.periodicQuestChains or {}) do
        indexStep(chain.quests)
        for _, variant in pairs(chain.variants or {}) do indexStep(variant.quests) end
    end
    for _, guide in pairs(atlas.mountGuides or {}) do
        for _, list in ipairs({ guide.sections or {}, guide.progressSections or {}, guide.questRoutes and guide.questRoutes.sections or {} }) do
            for _, section in ipairs(list) do
                indexStep(questCondition(section))
                atlas.forEachMountGuideReference(section, nil, indexGuideLink)
            end
        end
    end
end

local function trackedQuest(id)
    return watched and watched[id] and not repeatableFlags[id]
end

-- Classification also works for quests no longer in the log. When present, the
-- log's frequency catches scheduled resets even for other classifications.
local function oneTimeGuideQuest(id)
    local log = C_QuestLog
    if log.IsWorldQuest then
        local world = questBoolean(log.IsWorldQuest, id)
        if world == nil then return end
        if world then return false end
    end
    local classes = Enum and Enum.QuestClassification
    if classes and C_QuestInfoSystem and C_QuestInfoSystem.GetQuestClassification then
        local ok, class = pcall(C_QuestInfoSystem.GetQuestClassification, id)
        if not ok or (issecretvalue and issecretvalue(class)) or type(class) ~= "number" then return end
        if class == classes.Recurring or class == classes.Calling or class == classes.WorldQuest then return false end
    end
    if log.GetLogIndexForQuestID and log.GetInfo then
        local ok, index = pcall(log.GetLogIndexForQuestID, id)
        if not ok or (issecretvalue and issecretvalue(index)) or index ~= nil and type(index) ~= "number" then return end
        if index and index > 0 then
            local ok, info = pcall(log.GetInfo, index)
            if not ok or (issecretvalue and issecretvalue(info)) or type(info) ~= "table"
                or (canaccesstable and not canaccesstable(info)) then return end
            local frequency = info.frequency
            if issecretvalue and issecretvalue(frequency) then return end
            if frequency ~= nil and frequency ~= (Enum and Enum.QuestFrequency and Enum.QuestFrequency.Default or 0) then return false end
        end
    end
    return true
end

local function personalQuest(id)
    if not trackedQuest(id) then return false end
    if repeatableRewards[id] then return true end
    if not atlas.questScopeReady(id) then return end
    local account = C_QuestLog and questBoolean(C_QuestLog.IsAccountQuest, id)
    if account then return false end
    local repeatable = C_QuestLog and questBoolean(C_QuestLog.IsRepeatableQuest, id)
    if repeatable then return false end
    if account == false and repeatable == false then
        if watched[id] == "link" then return oneTimeGuideQuest(id) end
        return true
    end
end

local function saveCompletion(character, id)
    if type(character.completedMountQuests) ~= "table" then character.completedMountQuests = {} end
    if character.completedMountQuests[id] == true then return end
    character.completedMountQuests[id] = true
    return true
end

local function observe(character, id, listedComplete)
    -- Repeatable rewards are written only by QUEST_TURNED_IN, never by snapshots.
    if repeatableRewards[id] then return end
    local completed = character.completedMountQuests
    local recorded = type(completed) == "table" and completed[id]
    local done = recorded or listedComplete or pending[id]
    pending[id] = nil
    if repeatableFlags[id] then return end
    if not done then done = C_QuestLog and questBoolean(C_QuestLog.IsQuestFlaggedCompleted, id) end
    if done == nil then
        pending[id] = false -- Still waiting for the completion flag.
    elseif done then
        local personal = personalQuest(id)
        if personal == nil then
            pending[id] = true -- Completion is known, but its scope is not.
        elseif personal and not recorded then
            return saveCompletion(character, id)
        elseif not personal and recorded then
            completed[id] = nil
            return true
        end
    end
end

local function snapshot(character)
    local changed
    for id in pairs(watched) do
        if observe(character, id) then changed = true end
    end
    return changed
end

local function snapshotHiddenFlags(character)
    if not (C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs) then return snapshot(character) end
    local ok, ids = pcall(C_QuestLog.GetAllCompletedQuestIDs)
    if not ok or (issecretvalue and issecretvalue(ids)) or type(ids) ~= "table"
        or (canaccesstable and not canaccesstable(ids)) then return end
    local completed, changed = character.completedMountQuests
    for _, id in ipairs(ids) do
        if not (issecretvalue and issecretvalue(id)) and trackedQuest(id)
            and not (type(completed) == "table" and completed[id]) and observe(character, id, true) then changed = true end
    end
    return changed
end

-- Hidden flags can change without a turn-in. Coalesce noisy quest-log events.
local function queueSnapshot()
    if scheduledSnapshot then return end
    local function run()
        if scheduledSnapshot ~= run then return end
        scheduledSnapshot = nil
        local character = atlas.currentAttemptCharacter()
        if character and snapshotHiddenFlags(character) and atlas.refreshOpenWarbandQuestNodes then atlas.refreshOpenWarbandQuestNodes() end
    end
    scheduledSnapshot = run
    C_Timer.After(10, run)
end

function atlas.refreshWarbandQuestProgress()
    pending, nextRetry, scheduledSnapshot = {}, nil, nil
    if atlas.warbandQuestProgressEnabled() then
        if not watched then indexQuests() end
        local character = atlas.currentAttemptCharacter()
        if character then snapshot(character) end
        retryLogin = true
        events:RegisterEvent("QUEST_LOG_UPDATE")
        events:RegisterEvent("QUEST_DATA_LOAD_RESULT")
        events:RegisterEvent("PLAYER_LOGOUT")
    else
        retryLogin = nil
        events:UnregisterEvent("QUEST_LOG_UPDATE")
        events:UnregisterEvent("QUEST_DATA_LOAD_RESULT")
        events:UnregisterEvent("PLAYER_LOGOUT")
    end
    if atlas.refreshOpenWarbandQuestNodes then atlas.refreshOpenWarbandQuestNodes() end
end

events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("QUEST_TURNED_IN")
events:SetScript("OnEvent", function(_, event, id, reloading)
    if event == "PLAYER_ENTERING_WORLD" then
        if id or reloading then atlas.refreshWarbandQuestProgress() end
    elseif event == "QUEST_TURNED_IN" then
        if (issecretvalue and issecretvalue(id)) or type(id) ~= "number" then return end
        if repeatableRewards[id] then
            local character = atlas.currentAttemptCharacter()
            if character and saveCompletion(character, id) and atlas.refreshOpenWarbandQuestNodes then
                atlas.refreshOpenWarbandQuestNodes()
            end
            return
        end
        if not atlas.warbandQuestProgressEnabled() or not watched or not watched[id] then return end
        pending[id] = true
        local character = atlas.currentAttemptCharacter()
        if character then observe(character, id) end
    elseif event == "QUEST_DATA_LOAD_RESULT" then
        if (issecretvalue and (issecretvalue(id) or issecretvalue(reloading))) or reloading ~= true or pending[id] == nil then return end
        local character = atlas.currentAttemptCharacter()
        if character and observe(character, id) and atlas.refreshOpenWarbandQuestNodes then atlas.refreshOpenWarbandQuestNodes() end
    elseif event == "PLAYER_LOGOUT" then
        scheduledSnapshot = nil
        local character = atlas.currentAttemptCharacter()
        if character then snapshot(character) end
    elseif event == "QUEST_LOG_UPDATE" then
        local character = atlas.currentAttemptCharacter()
        if not character then return end
        if retryLogin then
            -- The initial quest log can contain false flags before it finishes loading.
            retryLogin = nil
            snapshot(character)
        else
            queueSnapshot()
            local quest = nextRetry and pending[nextRetry] ~= nil and nextRetry or next(pending)
            for _ = 1, 64 do
                if not quest then break end
                nextRetry = next(pending, quest)
                observe(character, quest)
                quest = nextRetry
            end
        end
    end
end)

local function matches(step, all, predicate, record)
    if type(step) == "number" then return predicate(step, record) end
    if type(step) ~= "table" then return false end
    if step.id then return predicate(step.weeklyFlag or step.finalQuest or step.id, record) end
    for _, option in ipairs(step) do
        local done = matches(option, false, predicate, record)
        if all and not done then return false end
        if not all and done then return true end
    end
    return all and #step > 0
end

local function recorded(id, record)
    return record[id] == true and personalQuest(id) == true
end

local function accountCompleted(id)
    return trackedQuest(id) and C_QuestLog and questBoolean(C_QuestLog.IsQuestFlaggedCompletedOnAccount, id) == true
        and atlas.questScopeReady(id) and questBoolean(C_QuestLog.IsRepeatableQuest, id) == false
end

local function playerGUID()
    local guid = UnitGUID("player")
    if not (issecretvalue and issecretvalue(guid)) and type(guid) == "string" and guid ~= "" then return guid end
end

function atlas.hasMountRewardTurnIn(id)
    if not repeatableRewards[id] then return false end
    local characters = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.characters
    local character = type(characters) == "table" and characters[playerGUID()]
    local completed = type(character) == "table" and character.completedMountQuests
    return type(completed) == "table" and completed[id] == true
end

local function personallyCompleted(id)
    return atlas.hasMountRewardTurnIn(id) or personalQuest(id) and questBoolean(C_QuestLog.IsQuestFlaggedCompleted, id) == true
end

local function characterCompletedStep(character, step, all, player)
    if not player or character.name == "—" then return false end
    -- For ordinary quests the current character still needs a live flag.
    if character.guid == player then return matches(step, all, personallyCompleted) end
    local completed = MountAtlasAccountDB.characters[character.guid].completedMountQuests
    return type(completed) == "table" and matches(step, all, recorded, completed)
end

function atlas.guideQuestLinkState(id, observation)
    local auto, warband = atlas.guideAutoMarksEnabled(), atlas.warbandQuestProgressEnabled()
    if not (auto or warband) or not C_QuestLog or (issecretvalue and issecretvalue(id))
        or type(id) ~= "number" or id <= 0 or id % 1 ~= 0 or atlas.repeatableGuideQuests and atlas.repeatableGuideQuests[id] then return end
    if not watched then indexQuests() end
    if repeatableFlags[id] or not atlas.questScopeReady(id)
        or questBoolean(C_QuestLog.IsRepeatableQuest, id) ~= false or not oneTimeGuideQuest(id) then return end
    local shared = questBoolean(C_QuestLog.IsAccountQuest, id)
    local done = questBoolean(C_QuestLog.IsQuestFlaggedCompleted, id)
    if shared == nil or done == nil then return end
    if done and not shared then
        if auto then return "personal" end
        return -- The account flag also includes this character.
    end
    if not warband then return end
    if done or questBoolean(C_QuestLog.IsQuestFlaggedCompletedOnAccount, id) then return "warband" end
    if shared or not trackedQuest(id) then return end
    local player = playerGUID()
    if not player then return end
    if not observation.characters then observation.characters = atlas.accountCharacters() end
    for _, character in ipairs(observation.characters) do
        if character.guid ~= player and characterCompletedStep(character, id, false, player) then return "warband" end
    end
end

function atlas.warbandQuestNodeState(section, complete, observation)
    if not atlas.warbandQuestProgressEnabled() or not watched then return complete, false end
    local step, all = questCondition(section)
    if not step or complete and matches(step, all, personallyCompleted) then return complete, false end

    -- For a single quest or alternatives the account flag proves the whole step.
    -- Required quests together need a single character's snapshot.
    if not all and matches(step, false, accountCompleted) then return false, true end
    local player = playerGUID()
    if not observation.characters then observation.characters = atlas.accountCharacters() end
    for _, character in ipairs(observation.characters) do
        if character.guid ~= player and characterCompletedStep(character, step, all, player) then return false, true end
    end
    if complete and all and matches(step, true, accountCompleted) then return false, false end
    return complete, false
end

local function characterName(characters, character, colorName)
    local name = colorName and colorName(character.name, character.class) or character.name
    for _, other in ipairs(characters) do
        if other.guid ~= character.guid and other.name == character.name and character.realm and character.realm ~= "—" then
            return name .. "-" .. character.realm
        end
    end
    return name
end

-- The live character flag can identify a finisher without recording anything, even for repeatable quests.
local function livePersonalCompletion(id)
    if atlas.hasMountRewardTurnIn(id) then return true end
    return C_QuestLog and atlas.questScopeReady(id) and questBoolean(C_QuestLog.IsAccountQuest, id) == false
        and questBoolean(C_QuestLog.IsQuestFlaggedCompleted, id) == true
end

local function currentPlayer()
    local name, realm = UnitFullName("player")
    local guid = UnitGUID("player")
    if issecretvalue and (issecretvalue(name) or issecretvalue(guid) or issecretvalue(realm)) then return end
    if type(name) ~= "string" or name == "" or name == "—" or type(guid) ~= "string" or atlas.isWarbandCharacterHidden(guid) then return end
    if not realm or realm == "" then realm = GetRealmName() end
    if issecretvalue and issecretvalue(realm) then realm = nil end
    local _, class = UnitClass("player")
    if issecretvalue and issecretvalue(class) then class = nil end
    return { name = name, realm = realm, guid = guid, class = class }
end

function atlas.warbandQuestFinishers(section, personalMark)
    local includeWarband = atlas.warbandQuestProgressEnabled() and watched
    if personalMark == nil and not includeWarband then return end
    local step, all = questCondition(section)
    local player = personalMark and matches(step, all, livePersonalCompletion) and currentPlayer()
    local guid = player and player.guid or playerGUID()
    local exclude = player and player.guid
    if type(section) == "table" and section.inlineQuest then
        -- An inline campfire already ruled out personal completion using the live flag.
        exclude = guid
        if not exclude then return {}, 0 end
    end
    local characters = includeWarband and step and atlas.accountCharacters() or {}
    local finishers, count = {}, 0
    if player then
        finishers[1], count = player, 1
    end
    for _, character in ipairs(characters) do
        if character.guid ~= exclude and character.name and character.name ~= "" and characterCompletedStep(character, step, all, guid) then
            count = count + 1
            if count <= 3 then finishers[count] = character end
        end
    end
    -- For several required quests, the account API cannot prove a single character did them all.
    if count > 0 or personalMark ~= nil or includeWarband and not all and matches(step, false, accountCompleted) then
        return finishers, count
    end
end

local function moreCharactersText(count)
    if count == 1 then return atlas.L("UI_ONE_MORE_CHARACTER") end
    local last, pair = count % 10, count % 100
    if last == 1 and pair ~= 11 then return atlas.L("UI_MORE_CHARACTERS_ONE", count) end
    if last >= 2 and last <= 4 and (pair < 12 or pair > 14) then return atlas.L("UI_MORE_CHARACTERS_FEW", count) end
    return atlas.L("UI_MORE_CHARACTERS_MANY", count)
end

function atlas.warbandQuestChainText(chain, branch, colorName)
    if not atlas.warbandQuestProgressEnabled() or not watched or not chain then return end
    local rows = chain.sections or chain.quests or { chain.finalQuest }
    local steps = {}
    for _, row in ipairs(rows) do
        if not chain.sections or not row.branch or chain.branches[row.branch] == branch then
            local step, all
            if chain.sections then step, all = questCondition(row) else step = row end
            if not step or not matches(step, all, personalQuest) then return end
            steps[#steps + 1] = { step, all }
        end
    end
    local player = playerGUID()
    if not player then return end
    local characters = atlas.accountCharacters()
    local leaders, total, most = {}, 0, 0
    for _, character in ipairs(characters) do
        if character.name ~= "—" then
            local count = 0
            for _, step in ipairs(steps) do
                if characterCompletedStep(character, step[1], step[2], player) then count = count + 1 end
            end
            if count > most then
                leaders, total, most = { character }, 1, count
            elseif count == most and count > 0 then
                total = total + 1
                if total <= 3 then leaders[total] = character end
            end
        end
    end
    if total == 0 then return end
    if total == 1 then
        return atlas.L("UI_FURTHEST_CHARACTER", characterName(characters, leaders[1], colorName), most, #steps)
    end
    local lines = { atlas.L("UI_FURTHEST_PROGRESS", most, #steps) }
    for _, character in ipairs(leaders) do
        lines[#lines + 1] = characterName(characters, character, colorName)
    end
    if total > #leaders then lines[#lines + 1] = moreCharactersText(total - #leaders) end
    return table.concat(lines, "\n")
end
