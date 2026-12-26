local _, atlas = ...
local ui, L = atlas.ui, atlas.L
local headerHeight, rowHeight, bottomPadding = 47, 44, 11
local emptyHeight, inset, textX = 34, 14, 46
local minWidth, minHeight = 300, headerHeight + rowHeight + bottomPadding
local autoHeight = minHeight
atlas.expeditionDefaultWidth = 420
atlas.expeditionTransparencyMax = 100
local tracker, queued, statsQueued
local windows = {}
local events = CreateFrame("Frame")
local journalEvent = "MOUNT_JOURNAL_SEARCH_UPDATED"
local bagsEvent = "BAG_UPDATE_DELAYED"

local function settings(write)
    if write then
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
    end
    local saved = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(saved) == "table" and saved or nil
end

local function transparency(value)
    if type(value) ~= "number" or value ~= value then return 0 end
    return math.max(0, math.min(atlas.expeditionTransparencyMax, math.floor(value + .5)))
end

function atlas.expeditionSettings()
    local saved = settings()
    if not saved then return false, false, 0 end
    return saved.expeditionEnabled == true, saved.expeditionPinned == true, transparency(saved.expeditionTransparency)
end

local function shouldShowTracker()
    local saved = settings()
    if not saved or saved.expeditionEnabled ~= true then return false end
    if saved.expeditionHideCombat == true and InCombatLockdown and InCombatLockdown() then return false end
    if IsInInstance and (saved.expeditionHideRaid == true or saved.expeditionHideDungeon == true
        or saved.expeditionHideArena == true) then
        local _, kind = IsInInstance()
        if not (issecretvalue and issecretvalue(kind)) then
            if kind == "raid" and saved.expeditionHideRaid == true then return false end
            if kind == "party" and saved.expeditionHideDungeon == true then return false end
            if kind == "arena" and saved.expeditionHideArena == true then return false end
        end
    end
    return true
end

function atlas.setExpeditionEnabled(value)
    local enabled = value == true
    settings(true).expeditionEnabled = enabled
    if atlas.refreshExpeditionEnabledSetting then atlas.refreshExpeditionEnabledSetting(enabled) end
    atlas.refreshExpeditionTracker()
end

local function applyTransparency(frame, percent)
    frame.background:SetAlpha(1 - percent / 100)
end

function atlas.setExpeditionTransparency(value)
    local percent = transparency(value)
    settings(true).expeditionTransparency = percent
    for _, frame in ipairs(windows) do applyTransparency(frame, percent) end
end

local function applyPosition(frame)
    local saved = settings()
    local position = saved and saved.expeditionPosition
    local screenWidth, screenHeight = UIParent:GetSize()
    local x, y = 24, 168
    if type(position) == "table" and type(position.x) == "number" and position.x >= 0 and position.x <= 1
        and type(position.y) == "number" and position.y >= 0 and position.y <= 1 then
        x, y = position.x * screenWidth, position.y * screenHeight
    end
    x = math.max(0, math.min(x, screenWidth - frame:GetWidth()))
    y = math.max(0, math.min(y, screenHeight - frame:GetHeight()))
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x, -y)
end

function atlas.expeditionSizeLimits()
    local screenWidth, screenHeight = UIParent:GetSize()
    return minWidth, math.max(minWidth, math.floor(screenWidth - 16)),
        minHeight, math.max(minHeight, math.floor(screenHeight - 16))
end

local function dimension(value, default, minimum, maximum)
    if type(value) ~= "number" or value ~= value then value = default end
    return math.max(minimum, math.min(maximum, math.floor(value + .5)))
end

function atlas.expeditionSize()
    local saved = settings()
    local minimumW, maximumW, minimumH, maximumH = atlas.expeditionSizeLimits()
    return dimension(saved and saved.expeditionWidth, atlas.expeditionDefaultWidth, minimumW, maximumW),
        dimension(saved and saved.expeditionHeight, autoHeight, minimumH, maximumH)
end

local function applySize(frame, width, height)
    if frame.resizing then return end
    frame:SetSize(width, height)
    if frame == tracker then applyPosition(frame)
    elseif frame.position and frame:IsShown() and not frame.dragging then frame:position() end
end

local function applySharedSize()
    local width, height = atlas.expeditionSize()
    for _, frame in ipairs(windows) do applySize(frame, width, height) end
    if atlas.refreshExpeditionSizeSettings then atlas.refreshExpeditionSizeSettings(width, height) end
end

function atlas.setExpeditionSize(width, height)
    local currentWidth, currentHeight = atlas.expeditionSize()
    local minimumW, maximumW, minimumH, maximumH = atlas.expeditionSizeLimits()
    local saved = settings(true)
    if width ~= nil then saved.expeditionWidth = dimension(width, currentWidth, minimumW, maximumW) end
    if height ~= nil then saved.expeditionHeight = dimension(height, currentHeight, minimumH, maximumH) end
    applySharedSize()
end

-- A profile can target a larger screen. Only the displayed size is clamped.
function atlas.restoreExpeditionSize(width, height)
    local saved = settings()
    if saved then saved.expeditionWidth, saved.expeditionHeight = width, height end
    applySharedSize()
end

function atlas.resetExpeditionSize()
    atlas.restoreExpeditionSize(nil, nil)
end

function atlas.updateExpeditionAutoHeight(count)
    local newHeight = headerHeight + math.max(1, count) * rowHeight + bottomPadding
    if newHeight == autoHeight then return end
    local _, previousHeight = atlas.expeditionSize()
    autoHeight = newHeight
    local _, height = atlas.expeditionSize()
    if height ~= previousHeight then applySharedSize() end
end

local function stopMoving(frame)
    if not frame.dragging then return end
    frame:StopMovingOrSizing()
    frame:SetUserPlaced(false)
    frame.dragging = nil
    if frame ~= tracker then return end
    local x, y = frame:GetLeft(), frame:GetTop()
    local screenWidth, screenHeight = UIParent:GetSize()
    if not x or not y or screenWidth <= 0 or screenHeight <= 0 then return end
    settings(true).expeditionPosition = {
        x = math.max(0, math.min(1, (x - (UIParent:GetLeft() or 0)) / screenWidth)),
        y = math.max(0, math.min(1, ((UIParent:GetTop() or screenHeight) - y) / screenHeight)),
    }
    applyPosition(frame)
end

local function stopResizing(frame)
    local initialSize = frame.resizing
    if not initialSize then return end
    frame:StopMovingOrSizing()
    frame:SetUserPlaced(false)
    local width, height = frame:GetSize()
    local newWidth = math.abs(width - initialSize.width) >= .5 and width or nil
    local newHeight = math.abs(height - initialSize.height) >= .5 and height or nil
    if newWidth or newHeight then atlas.setExpeditionSize(newWidth, newHeight) end
    frame.resizing = nil
    frame:SetSize(atlas.expeditionSize())
end

local function setupResizeHandle(frame)
    local handle = CreateFrame("Button", nil, frame)
    frame.resizeHandle = handle
    handle:SetSize(14, 14)
    handle:SetFrameLevel(frame:GetFrameLevel() + 5)
    local marks = {}
    for i = 1, 3 do
        local stroke = handle:CreateTexture(nil, "OVERLAY")
        stroke:SetSize(16 - i * 4, 1)
        stroke:SetColorTexture(unpack(ui.muted))
        marks[i] = stroke
    end
    function frame:setResizeFromTop(fromTop)
        if self.resizeFromTop == fromTop then return end
        self.resizeFromTop = fromTop
        local corner = fromTop and "TOPRIGHT" or "BOTTOMRIGHT"
        handle:ClearAllPoints()
        handle:SetPoint(corner, self, corner, -2, fromTop and -2 or 2)
        for i, stroke in ipairs(marks) do
            stroke:ClearAllPoints()
            stroke:SetPoint("CENTER", handle, corner, -8 + i * 2, (fromTop and -1 or 1) * (9 - i * 2))
            stroke:SetRotation((fromTop and -1 or 1) * math.pi / 4)
        end
    end
    frame:setResizeFromTop(false)
    handle:SetScript("OnEnter", function()
        for _, stroke in ipairs(marks) do stroke:SetColorTexture(unpack(ui.gold)) end
    end)
    local function clearHover()
        for _, stroke in ipairs(marks) do stroke:SetColorTexture(unpack(ui.muted)) end
    end
    handle:SetScript("OnLeave", clearHover)
    handle:SetScript("OnHide", clearHover)
    handle:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" or not frame:IsResizable() or frame.dragging or frame.resizing then return end
        local left, top, bottom = frame:GetLeft(), frame:GetTop(), frame:GetBottom()
        if not (left and top and bottom) then return end
        local minimumW, maximumW, minimumH, maximumH = atlas.expeditionSizeLimits()
        local screenBottom = UIParent:GetBottom() or 0
        local screenWidth, screenHeight = UIParent:GetSize()
        local horizontalSpace = (UIParent:GetLeft() or 0) + screenWidth - left
        local verticalSpace = frame.resizeFromTop and (screenBottom + screenHeight - bottom) or (top - screenBottom)
        frame:SetResizeBounds(minimumW, minimumH, math.max(minimumW, math.min(maximumW, horizontalSpace)),
            math.max(minimumH, math.min(maximumH, verticalSpace)))
        frame.resizing = { width = frame:GetWidth(), height = frame:GetHeight() }
        frame:StartSizing(frame.resizeFromTop and "TOPRIGHT" or "BOTTOMRIGHT")
    end)
    handle:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then stopResizing(frame) end
    end)
end

local function applyPin(frame, pinned)
    if pinned then
        stopResizing(frame)
        stopMoving(frame)
    end
    frame:SetResizable(not pinned)
    frame.resizeHandle:SetShown(not pinned)
    ui.setIcon(frame.lockIcon, pinned and "Settings\\locked" or "Settings\\unlocked")
    frame.lockIcon:SetAlpha(pinned and 1 or .8)
end

function atlas.setExpeditionPinned(value)
    local pinned = value == true
    settings(true).expeditionPinned = pinned
    for _, frame in ipairs(windows) do applyPin(frame, pinned) end
    if atlas.refreshExpeditionPinSetting then atlas.refreshExpeditionPinSetting(pinned) end
end

local function alternateRewardSummary(mount, stages, stageKey)
    local progress, label
    if stageKey == stages.reward.key then
        progress = atlas.rewardAttemptProgress(mount)
        if stages.reward.method == "FISHING" then label = "UI_FISHING" end
    elseif stageKey == stages.alternateReward.key then
        progress = atlas.rewardAttemptProgress(mount, stageKey)
        local route = atlas.verifiedRewardDropRoute(mount)
        local source = route and route.routes and route.routes[1]
        label = source and atlas.labelKey(source.placeKind or source.sourceKind)
    else
        local primary = atlas.rewardAttemptProgress(mount)
        local alternate = atlas.rewardAttemptProgress(mount, stages.alternateReward.key)
        if primary and primary.attempts ~= nil and alternate and alternate.attempts ~= nil then
            return { attempts = primary.attempts + alternate.attempts }
        end
    end
    if progress then
        return { attempts = progress.attempts, perAttempt = progress.perAttempt,
            cumulative = progress.cumulative, sourceLabel = label }
    end
end

-- A plan row has no selected card tab. Only show a conditional guarantee
-- when the source is unambiguous and the card confirms the final reward.
local function conditionalSummary(mount, attempts)
    local choices = atlas.mountSourceChoices(mount)
    if #choices ~= 1 then return end
    local choice = choices[1]
    local route = choice.classification
    if route.state ~= "current" or route.requirement then return end
    local view = choice.view or mount
    local reward = not choice.vendor and view.sourceRequirements and view.sourceRequirements.guarantee
        or atlas.questChainGuaranteedReward(choice) or atlas.sourceGuaranteedReward(mount, choice)
    if not reward then return end
    local condition = atlas.sourcePointCondition(reward)
    return { perAttempt = 1, attempts = attempts,
        condition = condition and atlas.covenantLabels(condition) or L("UI_SOURCE_REQUIREMENTS_HINT") }
end

function atlas.planTargetSummary(mount, stageKey)
    if mount.planRoute then
        local route = mount.planRouteData
        if not route or route.kind ~= "loot" or not route.npc then return end
        local progress = atlas.anniversaryDropProgress(mount, route)
        local seen = { [route.npc] = true }
        for _, other in ipairs(route.alternatives or {}) do
            if other.kind == "loot" and other.npc and not seen[other.npc] then
                -- The row covers both bosses. Their drop rates can differ.
                progress = { attempts = progress.attempts + atlas.anniversaryAttempts(mount, other.npc) }
                seen[other.npc] = true
            end
        end
        return progress
    end
    if mount.unavailable or mount.trackingCompatible == false then return end
    if mount.availability then
        if mount.availability.state == "available" then return conditionalSummary(mount) end
        return
    end
    if atlas.islandSalvageMounts and atlas.islandSalvageMounts[mount.id] then
        local attempts, cumulative, perAttempt = atlas.islandExpeditionProgress(mount)
        return { attempts = attempts, cumulative = cumulative, perAttempt = perAttempt }
    end
    if not mount.kind or (mount.journalOnly and not mount.indexed) then return end
    local stages = atlas.attemptStages and atlas.attemptStages[mount.id]
    if stages and stages.alternateReward then return alternateRewardSummary(mount, stages, stageKey) end
    local vendor = mount.kind == "Торговец" and not atlas.verifiedRewardDropRoute(mount)
    local perAttempt, cumulative, attempts
    if not vendor then perAttempt, cumulative, attempts = atlas.dropProbability(mount) end
    local reward = atlas.guaranteedRewards and atlas.guaranteedRewards[mount.id]
    local condition = reward and atlas.sourcePointCondition(reward)
    if condition then condition = atlas.covenantLabels(condition) end
    local item = atlas.itemAttemptProgress(mount)
    local itemStats = item and (item.attempts ~= nil or item.perAttempt ~= nil)
    if item and (item.collection or item.collected ~= nil or (itemStats and (reward or not perAttempt))) then
        return {
            attempts = item.attempts, perAttempt = item.perAttempt, cumulative = item.cumulative,
            collected = item.collected, required = item.required, item = item.name,
            itemChance = true, watchBags = item.collection or item.collected ~= nil,
            rewardCondition = condition,
        }
    end
    if vendor then return conditionalSummary(mount) end
    if reward then return { perAttempt = 1, condition = condition } end
    if attempts == nil and perAttempt == nil and atlas.rewardChanceEligible(mount) then
        local progress = atlas.rewardAttemptProgress(mount)
        if progress then attempts = progress.attempts
        elseif atlas.usesKillAPI(mount) or (not mount.journalOnly and (mount.npcs or mount.encounter)) then
            attempts = atlas.kills(mount)
        end
    end
    if perAttempt == nil then
        local guaranteed = conditionalSummary(mount, attempts)
        if guaranteed then return guaranteed end
    end
    if attempts ~= nil or perAttempt ~= nil then
        return { attempts = attempts, perAttempt = perAttempt, cumulative = cumulative }
    end
end

local function formatStats(stats)
    if not stats then return "", "", ui.muted end
    local attempts = stats.attempts ~= nil and L("UI_ATTEMPTS_VALUE", stats.attempts) or ""
    if stats.collected ~= nil and stats.required and stats.required > 0 then
        return attempts, ("%d / %d"):format(stats.collected, stats.required), ui.mint
    end
    local cumulative = stats.attempts and stats.attempts > 0 and stats.cumulative
    local probability = cumulative or stats.perAttempt
    if probability == nil then return attempts, "", ui.muted end
    return attempts, ui.probabilityText(probability, stats.perAttempt == 1), ui.probabilityColor(probability)
end

function atlas.planLootCompletion(mount, guid, characters)
    if not mount.kind or (mount.journalOnly and not mount.indexed) then return end
    local accountState, _, accountExpires
    if not mount.planRoute then accountState, _, accountExpires = atlas.accountLootLockout(mount) end
    if accountState then
        if accountState == "attempt" then return L("UI_ATTEMPT_USED"), true, accountExpires end
        return
    end
    if guid then
        local state, _, expires, progress = atlas.planCharacterStatus(mount, guid)
        if progress and progress.totalAttempts > 1 then
            local done, total = progress.completedAttempts, progress.totalAttempts
            if done > 0 then return L("UI_COMPLETED_COUNT", done, total), done == total, expires end
            return
        end
        if state == "boss" then return L("UI_BOSS_DEFEATED"), true, expires end
        if state == "attempt" then return L("UI_ATTEMPT_USED"), true, expires end
        return
    end
    local done, total, expires = atlas.planDisplayProgress(mount, characters)
    if done > 0 then
        return L("UI_COMPLETED_COUNT", done, total), done == total, expires
    end
end

local function tooltipStat(label, value, color)
    GameTooltip:AddDoubleLine(L(label), ui.safeText(value), ui.muted[1], ui.muted[2], ui.muted[3], unpack(color))
end

local function showRowTooltip(row)
    if not row.item then return end
    if not GameTooltip:IsOwned(row) then GameTooltip:SetOwner(row, "ANCHOR_RIGHT") end
    ui.tooltipTitle(ui.coloredMountName(row.item), unpack(ui.paper))
    if row.routePlace then ui.tooltipLine(row.routePlace, unpack(ui.muted)) end
    if row.lootStatus then
        ui.tooltipLine(row.lootStatus, unpack(row.lootStatusColor or row.complete and ui.mint or ui.muted))
    end
    local stats = row.stats
    if stats then
        if stats.item then ui.tooltipLine(atlas.displayName(stats.item), unpack(ui.muted)) end
        if stats.attempts ~= nil then tooltipStat("UI_ATTEMPTS", tostring(stats.attempts), ui.paper) end
        if stats.condition then ui.tooltipSourceText(atlas.sourceInlineLinks(stats.condition))
        elseif stats.perAttempt ~= nil then
            tooltipStat("UI_PER_ATTEMPT", ui.probabilityText(stats.perAttempt, stats.perAttempt == 1), ui.probabilityColor(stats.perAttempt))
        end
        if stats.attempts and stats.attempts > 0 and stats.cumulative ~= nil then
            tooltipStat("UI_CHANCE_ACROSS_ALL_ATTEMPTS", ui.probabilityText(stats.cumulative, stats.perAttempt == 1), ui.probabilityColor(stats.cumulative))
        end
        if stats.collected ~= nil and stats.required and stats.required > 0 then
            ui.tooltipLine(("%d / %d"):format(stats.collected, stats.required), unpack(ui.mint))
        end
        if stats.rewardCondition then ui.tooltipSourceText(atlas.sourceInlineLinks(stats.rewardCondition)) end
    end
    if row.feedback then ui.tooltipLine(row.feedback, unpack(ui.muted)) end
    GameTooltip:Show()
end

local function hideRowTooltip(row)
    row.feedback = nil
    if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
end

local function fitRowName(label, name)
    label:SetText(name)
    local width = label:GetWidth()
    if label:GetUnboundedStringWidth() <= width then return end
    local length = #name
    repeat
        local byte = name:byte(length)
        while byte and byte >= 128 and byte < 192 do
            length = length - 1
            byte = name:byte(length)
        end
        length = math.max(0, length - 1)
        label:SetText(name:sub(1, length):gsub("%s+$", "") .. "…")
    until length == 0 or label:GetUnboundedStringWidth() <= width
end

local function selectedCharacter()
    local saved = settings()
    local selected = saved and saved.plannerCharacterGUID
    local characters = atlas.accountCharacters()
    local guid = #characters == 1 and characters[1].guid or nil
    if selected then
        for _, character in ipairs(characters) do
            if character.guid == selected then guid = selected; break end
        end
    end
    return guid, characters
end

function atlas.queueExpeditionStatsRefresh()
    if statsQueued or queued or not tracker or not tracker:IsShown() then return end
    statsQueued = true
    C_Timer.After(0, function()
        statsQueued = nil
        if not queued and tracker:IsShown() and atlas.expeditionSettings() then tracker:refreshRows() end
    end)
end

function atlas.createExpeditionWindow(name, onTargetClick)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:Hide()
    local width, height = atlas.expeditionSize()
    local rowWidth = width - 2 * inset
    frame:SetSize(width, height)
    frame:SetFrameStrata("LOW")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    ui.captureWindowMouse(frame)
    frame.background = CreateFrame("Frame", nil, frame)
    frame.background:SetAllPoints(frame)
    frame.background:SetFrameLevel(frame:GetFrameLevel())
    ui.journalPanel(frame.background, 0)
    local divider = ui.fill(frame, inset, headerHeight - 6, rowWidth, 1, ui.rule)
    divider:SetDrawLayer("ARTWORK")

    local grip = ui.place(CreateFrame("Frame", nil, frame), frame, 0, 0, width - 34, headerHeight)
    grip:EnableMouse(true)
    grip:RegisterForDrag("LeftButton")
    local paw = ui.place(CreateFrame("Button", nil, grip), grip, 11, 6, 31, 31)
    paw:RegisterForClicks("LeftButtonUp")
    local icon = ui.brandIcon(paw, 5, 5, 21)
    paw:SetHighlightTexture(icon:GetTexture(), "ADD")
    local highlight = paw:GetHighlightTexture()
    highlight:ClearAllPoints()
    highlight:SetAllPoints(icon)
    highlight:SetAlpha(.3)
    paw:SetScript("OnClick", function(_, button)
        if button ~= "LeftButton" then return end
        if frame ~= tracker then frame:Hide() end
        atlas.showWindow()
    end)
    frame.title = ui.text(grip, 45, 6, width - 91, 31, 17, "", ui.gold)
    frame.title.atlasGameText = true
    frame.title:SetMaxLines(1)
    local function hideTitleTooltip()
        if GameTooltip:IsOwned(grip) then GameTooltip:Hide() end
    end
    local function showTitleTooltip()
        if frame.dragging or not (frame.title:IsTruncated() or frame.title:GetStringWidth() > frame.title:GetWidth()) then
            hideTitleTooltip()
            return
        end
        if not GameTooltip:IsOwned(grip) then GameTooltip:SetOwner(grip, "ANCHOR_TOP") end
        ui.tooltipTitle(frame.title:GetText())
        GameTooltip:Show()
    end
    grip:SetScript("OnEnter", showTitleTooltip)
    grip:SetScript("OnLeave", hideTitleTooltip)
    grip:SetScript("OnHide", hideTitleTooltip)
    grip:SetScript("OnDragStart", function()
        local _, pinned = atlas.expeditionSettings()
        if pinned or frame.resizing then return end
        hideTitleTooltip()
        frame.dragging = true
        frame:StartMoving()
    end)
    grip:SetScript("OnDragStop", function() stopMoving(frame) end)
    local lock = CreateFrame("Button", nil, frame)
    lock:SetSize(26, 26)
    lock:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -11, -9)
    frame.lockIcon = ui.icon(lock, 4, 4, 18, "Settings\\unlocked")
    lock:SetScript("OnClick", function()
        local _, pinned = atlas.expeditionSettings()
        atlas.setExpeditionPinned(not pinned)
    end)
    lock:SetScript("OnEnter", function(self)
        frame.lockIcon:SetAlpha(1)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(L("SETTINGS_LOCK_POSITION"))
        GameTooltip:Show()
    end)
    local function leaveLock(self)
        local _, pinned = atlas.expeditionSettings()
        frame.lockIcon:SetAlpha(pinned and 1 or .8)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    lock:SetScript("OnLeave", leaveLock)
    lock:SetScript("OnHide", leaveLock)
    setupResizeHandle(frame)
    frame:SetScript("OnHide", function(self)
        stopResizing(self)
        stopMoving(self)
    end)
    function frame:setTitle(name)
        self.title:SetText(name)
        if GameTooltip:IsShown() and GameTooltip:IsOwned(grip) then showTitleTooltip() end
    end
    frame.empty = ui.text(frame, 22, headerHeight, width - 44, emptyHeight, 15, L("UI_PLANNED", 0), ui.muted)
    local list = ui.scrollingList(frame, inset, headerHeight, rowWidth, rowHeight, 1, true)
    frame.list = list
    function list:setupRow(row)
        local contentWidth = row:GetWidth()
        row:SetScript("OnClick", function(self)
            if not self.item then return end
            if onTargetClick then onTargetClick(frame, self.item); return end
            self.feedback = nil
            if not atlas.openMountCard(self.item.id, self.item.planRoute) then
                self.feedback = L("UI_NO_DATA")
                showRowTooltip(self)
            end
        end)
        local icon, _, iconSlot = ui.itemIcon(row, 5, 5, 34)
        row.icon = icon
        row.check = ui.icon(iconSlot, 22, 22, 14, "ObjectiveComplete")
        row.check:SetDrawLayer("OVERLAY")
        row.check:Hide()
        row.name = ui.text(row, textX, 3, contentWidth - textX - 8, 20, 15, "", ui.paper)
        row.name.atlasGameText = true
        row.name:SetMaxLines(1)
        row.name:SetWordWrap(false)
        row.attempts = ui.text(row, textX, 23, contentWidth - textX - 8, 14, 12, "", ui.muted)
        row.attempts:SetMaxLines(1)
        row.value = ui.text(row, 0, 3, 1, 23, 17, "", ui.gold)
        row.value:ClearAllPoints()
        row.value:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -3)
        row.value:SetJustifyH("RIGHT")
        row.value:SetMaxLines(1)
        row.value:SetWordWrap(false)
        row.status = ui.text(row, 0, 25, 1, 15, 11, "", ui.muted)
        row.status:ClearAllPoints()
        row.status:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -25)
        row.status:SetJustifyH("RIGHT")
        row.status:SetMaxLines(1)
        row.status:SetWordWrap(false)
        function row:resize()
            local available = self:GetWidth() - textX - 8
            local valueWidth = math.min(available - 9, math.ceil(self.value:GetUnboundedStringWidth()) + 2)
            local statusWidth = math.min(available - 9, math.ceil(self.status:GetUnboundedStringWidth()) + 2)
            self.value:SetWidth(valueWidth)
            self.status:SetWidth(statusWidth)
            self.name:SetWidth(available - ((self.value:GetText() or "") ~= "" and valueWidth + 8 or 0))
            self.attempts:SetWidth(available - ((self.status:GetText() or "") ~= "" and statusWidth + 8 or 0))
            if self.item then fitRowName(self.name, self.displayName) end
        end
        row:SetScript("OnEnter", showRowTooltip)
        row:SetScript("OnLeave", hideRowTooltip)
        row:SetScript("OnHide", hideRowTooltip)
    end
    for _, row in ipairs(list.rows) do list:setupRow(row) end
    local resetTimer, refreshAt
    local function cancelResetTimer()
        if resetTimer then resetTimer:Cancel() end
        resetTimer, refreshAt = nil, nil
    end
    local function refreshAtReset(expires)
        if not expires or (refreshAt and refreshAt <= expires) then return end
        cancelResetTimer()
        refreshAt = expires
        resetTimer = C_Timer.NewTimer(math.max(1, expires - GetServerTime()), function()
            resetTimer, refreshAt = nil, nil
            if frame:IsShown() then frame:refreshRows() end
        end)
    end
    frame:HookScript("OnHide", cancelResetTimer)
    function list:render(row, mount)
        local icon = mount.icon
        if issecretvalue and issecretvalue(icon) then icon = nil end
        if not icon and C_MountJournal and C_MountJournal.GetMountInfoByID then
            icon = select(3, C_MountJournal.GetMountInfoByID(mount.id))
            if issecretvalue and issecretvalue(icon) then icon = nil end
        end
        local stats = atlas.planTargetSummary(mount)
        local attempts, value, color = formatStats(stats)
        local status, complete, expires = atlas.planLootCompletion(mount, frame.characterGUID, frame.characters)
        row.stats, row.lootStatus, row.complete = stats, status, complete
        row.lootStatusColor = ui.completedPlanStatusColor(status)
        row.displayName = atlas.displayMountName(mount)
        local source = atlas.eventSourceForMount(mount)
        local place = mount.planRoute and ui.planSourcePlace(mount, nil, source) or atlas.eventSourcePlace(source)
        if place == "" then place = nil end
        row.routePlace = place
        row.name:SetTextColor(unpack(frame.pinnedKey == (mount.planKey or mount.id) and ui.gold or ui.paper))
        local textAlpha = complete and .7 or 1
        row.name:SetAlpha(textAlpha)
        row.attempts:SetText(attempts)
        row.attempts:SetAlpha(textAlpha)
        row.value:SetText(value)
        row.value:SetTextColor(unpack(complete and ui.muted or color))
        row.value:SetAlpha(textAlpha)
        row.status:SetText(status or "")
        row.status:SetTextColor(unpack(row.lootStatusColor or ui.muted))
        row.status:SetAlpha(row.lootStatusColor and 1 or textAlpha)
        row.icon:SetTexture(icon or 132261)
        row.icon:SetDesaturated(complete == true)
        row.check:SetShown(complete == true)
        row:resize()
        refreshAtReset(expires)
        if GameTooltip:IsShown() and GameTooltip:IsOwned(row) then showRowTooltip(row) end
    end
    function frame:refreshRows()
        self.characterGUID, self.characters = selectedCharacter()
        list:redraw()
    end
    function frame:refresh(profileID, mounts, pinnedKey)
        if self.profileID ~= profileID then list:resetScroll() end
        if self.profileID ~= profileID or list.items ~= mounts then
            for _, profile in ipairs(atlas.planProfiles()) do
                if profile.id == profileID then self:setTitle(profile.name); break end
            end
        end
        self.profileID, self.pinnedKey = profileID, pinnedKey
        list.items = mounts
        list:SetShown(#mounts > 0)
        self.empty:SetShown(#mounts == 0)
        self:refreshRows()
    end
    local function updateLayout(_, newWidth, newHeight)
        divider:SetWidth(newWidth - 2 * inset)
        grip:SetWidth(newWidth - 34)
        frame.title:SetWidth(newWidth - 91)
        frame.empty:SetWidth(newWidth - 44)
        list:resizeViewport(newWidth - 2 * inset, newHeight - headerHeight - bottomPadding)
    end
    updateLayout(frame, width, height)
    frame:SetScript("OnSizeChanged", updateLayout)
    windows[#windows + 1] = frame
    local _, pinned, percent = atlas.expeditionSettings()
    applyPin(frame, pinned)
    applyTransparency(frame, percent)
    return frame
end

function atlas.refreshExpeditionTracker()
    if not shouldShowTracker() then
        events:UnregisterEvent(journalEvent)
        events:UnregisterEvent(bagsEvent)
        if tracker then tracker:Hide() end
        return
    end
    local planID = atlas.activePlanID()
    local targets, pendingJournal = atlas.planTargets(true, planID)
    atlas.updateExpeditionAutoHeight(#targets)
    if not tracker then
        tracker = atlas.createExpeditionWindow("MountAtlasExpeditionTracker")
        applyPosition(tracker)
    end
    if pendingJournal then events:RegisterEvent(journalEvent)
    else events:UnregisterEvent(journalEvent) end
    if #targets > 0 then events:RegisterEvent(bagsEvent)
    else events:UnregisterEvent(bagsEvent) end
    tracker:refresh(planID, targets)
    tracker:Show()
end

function atlas.refreshExpeditionVisibility()
    if shouldShowTracker() ~= (tracker and tracker:IsShown() or false) then
        atlas.refreshExpeditionTracker()
    end
end

function atlas.queueExpeditionTrackerRefresh()
    if queued or not atlas.expeditionSettings() then return end
    queued = true
    C_Timer.After(0, function()
        queued = nil
        atlas.refreshExpeditionTracker()
    end)
end

events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:RegisterEvent("UI_SCALE_CHANGED")
events:SetScript("OnEvent", function(_, event)
    if event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" then
        for _, frame in ipairs(windows) do
            stopResizing(frame)
            stopMoving(frame)
        end
        applySharedSize()
    elseif event == bagsEvent then
        for _, row in ipairs(tracker.list.rows) do
            if row.item and row.stats and row.stats.watchBags then
                atlas.queueExpeditionStatsRefresh()
                break
            end
        end
    elseif event == journalEvent or (event == "PLAYER_ENTERING_WORLD" and not tracker) then
        atlas.queueExpeditionTrackerRefresh()
    else
        atlas.refreshExpeditionVisibility()
    end
end)
