local _, atlas = ...
local broker = LibStub("LibDataBroker-1.1")
local ui, L = atlas.ui, atlas.L
local title = L("PawAtlas")
local target
local popup
local tooltipLines = {}
local tooltipMeasure = UIParent:CreateFontString(nil, "ARTWORK", "GameTooltipText")
tooltipMeasure:Hide()
local function brokerTooltip(tooltip, heading, lines, controls)
    local available = UIParent:GetWidth() * UIParent:GetEffectiveScale() / tooltip:GetEffectiveScale() - 40
    local maximum = math.max(1, math.min(340, available))
    local rows, width = {}, 1
    local function add(text, color)
        text = ui.safeText(atlas.sourceInlineLinks(text)):gsub("(%d) %%", "%1\194\160%%")
        tooltipMeasure:SetText(text)
        local measured = tooltipMeasure:GetStringWidth()
        width = math.max(width, math.min(measured, maximum))
        rows[#rows + 1] = { text = text, color = color, wrap = measured > maximum }
    end
    if heading then add(heading, ui.paper) end
    if #lines > 0 then
        add(" ", ui.muted)
        for _, line in ipairs(lines) do add(line, ui.muted) end
    end
    if controls then
        if #rows > 0 then add(" ", ui.muted) end
        for _, line in ipairs(controls) do add(L(line), ui.muted) end
    end
    tooltip:AddLine(title, unpack(ui.gold))
    tooltip:AddLine(("|TInterface\\Buttons\\WHITE8X8:1:%d:0:0:8:8:0:8:0:8:104:86:54|t"):format(math.ceil(width)))
    for _, row in ipairs(rows) do
        tooltip:AddLine(row.text, row.color[1], row.color[2], row.color[3], row.wrap)
        if row.wrap then
            local name = tooltip:GetName()
            local line = name and _G[name .. "TextLeft" .. tooltip:NumLines()]
            if line then line:SetWidth(maximum) end
        end
    end
end
local display = broker:NewDataObject("MountAtlas", {
    type = "data source",
    tocname = "PawAtlas",
    label = title,
    text = title,
    icon = "Interface\\AddOns\\PawAtlas\\Media\\Brand\\MountAtlasMinimap.tga",
    OnClick = function(owner, button)
        if button == "RightButton" then
            if popup then popup:Hide() end
            atlas.toggleWindow()
        elseif button == "LeftButton" then
            if IsShiftKeyDown() then
                if popup then popup:Hide() end
                atlas.setExpeditionEnabled(not atlas.expeditionSettings())
            else
                atlas.openBrokerTargetMenu(owner)
            end
        end
    end,
    OnTooltipShow = function(tooltip)
        brokerTooltip(tooltip, target and ui.coloredMountName(target), tooltipLines, {
            "ЛКМ — выбрать цель", "ПКМ — открыть атлас", "Shift + ЛКМ — окно слежения",
        })
    end,
})
if not display then return end

local events = CreateFrame("Frame")
local journalEvent, bagsEvent = "MOUNT_JOURNAL_SEARCH_UPDATED", "BAG_UPDATE_DELAYED"
local conditionLabels = { ACHIEVEMENT_EARNED = "Достижение", QUEST_TURNED_IN = "Квест" }
local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function validID(id)
    return readable(id) and type(id) == "number" and id > 0 and id <= 2147483647 and id % 1 == 0
end

local function settings(write)
    if write then
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
    end
    local saved = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(saved) == "table" and saved or nil
end

local function isCollected(id)
    local journal = C_MountJournal
    if not journal or not journal.GetMountInfoByID then return false end
    local collected = select(11, journal.GetMountInfoByID(id))
    return readable(collected) and collected == true
end

local indexedTargets = {}
local function currentTargets(planID)
    local mounts, pending = atlas.planTargets(true, planID)
    if planID == atlas.activePlanID() then atlas.updateExpeditionAutoHeight(#mounts) end
    local ordered, byKey, indexed = {}, {}, {}
    local sourcesLoaded
    for _, option in ipairs(mounts) do
        local mount = option
        if not mount.unavailable and not isCollected(mount.id) then
            -- A cold plan may contain only the journal ID and name.
            if not mount.indexed then
                local base = atlas.resolveJournalMount(mount.id)
                if base then mount = atlas.planTargetMount(mount.id, mount.planRoute, base) end
            end
            if mount and not mount.unavailable then
                local key = mount.planKey or mount.id
                ordered[#ordered + 1], byKey[key] = mount, mount
                if mount.indexed then
                    indexed[key] = true
                    if not indexedTargets[key] then sourcesLoaded = true end
                else
                    pending = true
                end
            end
        end
    end
    indexedTargets = indexed
    if sourcesLoaded then atlas.refreshPlanSnapshot() end
    return ordered, byKey, pending
end

local function isPlanTarget(mount, planID)
    return validID(mount.id) and atlas.isPlanned(mount, planID) and not isCollected(mount.id)
end

local function manualTarget(saved)
    if saved and saved.brokerTargetMode == "manual" and validID(saved.brokerMountID) then
        local mount = { id = saved.brokerMountID }
        if saved.brokerMountRoute == "anniversary" then
            mount.planRoute = "anniversary"
            mount.planKey = atlas.planTargetKey(mount)
        end
        return mount
    end
end

local function manualKey(saved)
    local mount = manualTarget(saved)
    return mount and (mount.planKey or mount.id)
end

local function colored(value, color)
    return CreateColor(unpack(color)):WrapTextInColorCode(tostring(value))
end

local function targetDisplay(mount, lines, anniversaryNPC, stageKey)
    if not mount then return title end
    local source = atlas.eventSourceForMount(mount)
    local place = atlas.eventSourcePlace(source)
    local stats, status
    if mount.planRoute then
        place = ui.planSourcePlace(mount, nil, source)
        if place == "" then place = nil end
        if place then lines[#lines + 1] = place end
        status = atlas.planLootCompletion(mount)
        if status then lines[#lines + 1] = status end
        stats = anniversaryNPC and atlas.anniversaryDropProgress(mount, { npc = anniversaryNPC })
            or atlas.planTargetSummary(mount)
        if not stats then return status or place or title end
    else
        if place then lines[#lines + 1] = place end
        stats = atlas.planTargetSummary(mount, stageKey)
    end
    if stats and stats.sourceLabel then lines[#lines + 1] = L(stats.sourceLabel) end
    local attemptText = stats and stats.attempts ~= nil and L("Попытки: %s", stats.attempts)
    if attemptText then lines[#lines + 1] = L("Попытки: %s", colored(stats.attempts, ui.paper)) end
    if not stats then return title end
    local progress = stats.collected ~= nil and stats.required and stats.required > 0
        and ("%d / %d"):format(stats.collected, stats.required)
    if stats.item then lines[#lines + 1] = atlas.displayName(stats.item)
    elseif progress then lines[#lines + 1] = L("Предмет маунта") end
    if progress then lines[#lines + 1] = colored(progress, ui.mint) end
    local cumulative = stats.attempts and stats.attempts > 0 and stats.cumulative
    local baseChance = stats.perAttempt ~= nil and ui.probabilityText(stats.perAttempt, stats.perAttempt == 1)
    local chance = cumulative and ui.probabilityText(cumulative, stats.perAttempt == 1) or baseChance
    if stats.condition then
        if chance then
            local value = colored(chance, ui.probabilityColor(cumulative or stats.perAttempt))
            lines[#lines + 1] = value .. " / " .. L("При выполнении условий")
        end
        lines[#lines + 1] = L(stats.condition)
    elseif baseChance then
        lines[#lines + 1] = L("За одну попытку: %s", colored(baseChance, ui.probabilityColor(stats.perAttempt)))
    elseif not progress then
        lines[#lines + 1] = L("За одну попытку: %s", L("Неизвестен"))
    end
    if cumulative then
        lines[#lines + 1] = L("Вероятность за все попытки: %s", colored(chance, ui.probabilityColor(cumulative)))
    end
    if stats.rewardCondition then lines[#lines + 1] = L(stats.rewardCondition) end
    local value = progress or chance
    local text = attemptText and value and attemptText .. "  " .. value or attemptText or value
    return text or title, stats.watchBags
end

local queued, resolveQueued
local planID, ordered, byKey, pending
local watchTargetBags
local journalRetry, retryStep = nil, 1
local retryDelays = { .5, 2, 5 }

local function awaitJournal(waiting)
    if waiting then
        events:RegisterEvent(journalEvent)
        if not journalRetry and retryStep <= #retryDelays then
            journalRetry = C_Timer.NewTimer(retryDelays[retryStep], function()
                journalRetry = nil
                atlas.queuePlanBrokerRefresh()
            end)
            retryStep = retryStep + 1
        end
    else
        events:UnregisterEvent(journalEvent)
        if journalRetry then journalRetry:Cancel(); journalRetry = nil end
        retryStep = 1
    end
end

local function updateBagEvent()
    if watchTargetBags or (popup and popup:IsShown()) then events:RegisterEvent(bagsEvent)
    else events:UnregisterEvent(bagsEvent) end
end

local function chooseTarget(saved)
    local manual = manualTarget(saved)
    if manual then
        local mount = byKey[manual.planKey or manual.id]
        if mount then return mount end
        if not pending or not isPlanTarget(manual, planID) then
            saved.brokerTargetMode, saved.brokerMountID, saved.brokerMountRoute = "auto", nil, nil
        end
    end
    local last = saved and saved.brokerLastMountID
    if validID(last) then
        local mount = atlas.mountByID(last)
        if not mount or not mount.indexed then mount = atlas.resolveJournalMount(last) or mount end
        local waiting = not mount or not mount.indexed
        if mount and validID(saved.brokerLastAnniversaryNPC) then
            local seasonal = atlas.planTargetMount(last, "anniversary", mount)
            if seasonal then return seasonal, waiting, nil, saved.brokerLastAnniversaryNPC end
        end
        return mount, waiting, conditionLabels[saved.brokerLastCondition], nil, saved.brokerLastAttemptStage
    end
end

function atlas.queuePlanBrokerStatsRefresh()
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = nil
        local active = atlas.activePlanID()
        if active ~= planID then retryStep = 1 end
        if resolveQueued or pending or active ~= planID or not ordered then
            resolveQueued = nil
            planID = active
            ordered, byKey, pending = currentTargets(active)
        end
        local waiting, condition, anniversaryNPC, stageKey
        target, waiting, condition, anniversaryNPC, stageKey = chooseTarget(settings())
        awaitJournal(pending or waiting)
        tooltipLines = {}
        if target and condition then tooltipLines[1] = L(condition) end
        local text
        text, watchTargetBags = targetDisplay(target, tooltipLines, anniversaryNPC, stageKey)
        updateBagEvent()
        display.text = ui.safeText(text)
        if popup and popup:IsShown() then popup:refresh(planID, ordered, manualKey(settings())) end
    end)
end

function atlas.queuePlanBrokerRefresh()
    resolveQueued = true
    atlas.queuePlanBrokerStatsRefresh()
end

function atlas.recordBrokerAttempt(mountIDs, condition, anniversaryNPC)
    local winner
    if type(mountIDs) == "table" then
        for id in pairs(mountIDs) do
            if validID(id) and (not winner or id < winner) then winner = id end
        end
    elseif validID(mountIDs) then
        winner = mountIDs
    end
    if not winner then return end
    -- Keep event order when multiple credits precede the same display refresh.
    local saved = settings(true)
    saved.brokerLastMountID, saved.brokerLastCondition = winner, condition
    saved.brokerLastAnniversaryNPC = anniversaryNPC
    local stage = type(mountIDs) == "table" and mountIDs[winner]
    saved.brokerLastAttemptStage = type(stage) == "string" and stage or nil
    atlas.queuePlanBrokerStatsRefresh()
    if atlas.onCardAttempt then atlas.onCardAttempt(mountIDs, anniversaryNPC) end
end

local function selectBrokerTarget(frame, mount)
    if frame.profileID ~= atlas.activePlanID() or not isPlanTarget(mount, frame.profileID) then return end
    local saved = settings(true)
    if manualKey(saved) == (mount.planKey or mount.id) then
        saved.brokerTargetMode, saved.brokerMountID, saved.brokerMountRoute = "auto", nil, nil
    else
        saved.brokerTargetMode, saved.brokerMountID, saved.brokerMountRoute = "manual", mount.id, mount.planRoute
    end
    atlas.queuePlanBrokerStatsRefresh()
end

local function makePopup()
    local frame = atlas.createExpeditionWindow("MountAtlasBrokerTargets", selectBrokerTarget)
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    local function inUse(self)
        if self.resizing or self.dragging or self:IsMouseOver() then return true end
        local owner = self.owner
        return owner and (not owner.IsVisible or owner:IsVisible()) and owner:IsMouseOver()
    end
    function frame:position()
        self:ClearAllPoints()
        local owner = self.owner
        local top = owner and owner:GetTop()
        local bottom = owner and owner:GetBottom()
        local left = owner and owner:GetLeft()
        if not (top and bottom and left) then
            self:setResizeFromTop(false)
            self:SetPoint("CENTER", UIParent, "CENTER")
            return
        end
        local scale = owner:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local screenWidth, screenHeight = UIParent:GetSize()
        local width, height = self:GetSize()
        local x = left * scale - (UIParent:GetLeft() or 0)
        local screenBottom = UIParent:GetBottom() or 0
        x = math.max(0, math.min(x, screenWidth - width))
        local above = top * scale - screenBottom + 6
        local below = bottom * scale - screenBottom - 6
        local spaceAbove = screenHeight - above
        local fromTop = spaceAbove >= height or (below < height and spaceAbove >= below)
        self:setResizeFromTop(fromTop)
        if fromTop then
            self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, math.max(0, math.min(above, screenHeight - height)))
        else
            self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, math.max(height, math.min(below, screenHeight)))
        end
    end
    frame:SetScript("OnEvent", function(self)
        if not inUse(self) then self:Hide() end
    end)
    -- Allow crossing the gap between the broker button and the plan in either direction.
    frame:SetScript("OnUpdate", function(self, elapsed)
        if inUse(self) then self.away = 0; return end
        self.away = self.away + elapsed
        if self.away >= .6 then self:Hide() end
    end)
    frame:HookScript("OnHide", function(self)
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        self.owner = nil
        updateBagEvent()
    end)
    if UISpecialFrames then table.insert(UISpecialFrames, frame:GetName()) end
    return frame
end

function atlas.openBrokerTargetMenu(owner)
    if popup and popup:IsShown() then popup:Hide(); return end
    local profileID = atlas.activePlanID()
    if pending or resolveQueued or planID ~= profileID or not ordered then
        retryStep = 1
        resolveQueued = nil
        planID = profileID
        ordered, byKey, pending = currentTargets(profileID)
        atlas.queuePlanBrokerStatsRefresh()
    end
    if #ordered > 0 or pending then RequestRaidInfo() end
    if not popup then popup = makePopup() end
    popup:refresh(profileID, ordered, manualKey(settings()))
    if owner and owner.GetTop and owner.IsMouseOver then
        popup.owner = owner
        if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
    end
    popup.away = 0
    popup:position()
    popup:Show()
    popup:RegisterEvent("GLOBAL_MOUSE_DOWN")
    updateBagEvent()
end

events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("NEW_MOUNT_ADDED")
events:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent(event)
        atlas.queuePlanBrokerRefresh()
    elseif event == journalEvent or event == "NEW_MOUNT_ADDED" then
        atlas.queuePlanBrokerRefresh()
    else
        atlas.queuePlanBrokerStatsRefresh()
    end
end)
