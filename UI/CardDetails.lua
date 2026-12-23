local _, atlas = ...
local ui = atlas.ui
local L = atlas.L
local controls = "Interface\\AddOns\\PawAtlas\\Media\\Controls\\"

local function collectionWithoutChance(progress)
    return progress and type(progress.required) == "number" and progress.required > 1 and progress.perAttempt == nil
end

local function hideShareHint(owner)
    if owner.guideShareHint then owner.guideShareHint:Hide()
    else ui.journalShareHint:hideFor(owner) end
end

local function hideTooltip(owner)
    hideShareHint(owner)
    atlas.cancelPendingLink(owner)
    owner.hoveredAchievement, owner.hoveredAchievementText = nil, nil
    owner.achievementNeedsData, owner.achievementTooltipRetry = nil, nil
    owner.pendingItem = nil
    owner:UnregisterEvent("ITEM_DATA_LOAD_RESULT")
    if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end

local function showShareHint(owner)
    if owner.guideShareHint then
        owner.guideShareHint:SetText(ui.shareHintText)
        owner.guideShareHint:Show()
    else
        ui.journalShareHint:showFor(owner)
    end
end

local function showLinkTooltip(owner)
    showShareHint(owner)
    ui.showTooltip(owner)
end

-- Keep the owner and request together: a late item response must never reopen a
-- tooltip after leaving its region or selecting a different mount.
local function showItemTooltip(owner, itemID, fallback, link, append, fallbackQuality)
    owner.pendingItem = nil
    owner:UnregisterEvent("ITEM_DATA_LOAD_RESULT")
    local function render()
        ui.setTooltipOwner(owner)
        GameTooltip:ClearLines()
        if C_Item.IsItemDataCachedByID(itemID) then
            if link and not link:match("^item:%d+$") then GameTooltip:SetHyperlink(link)
            else GameTooltip:SetItemByID(itemID) end
        end
        if not GameTooltip:IsOwned(owner) then ui.setTooltipOwner(owner) end
        if GameTooltip:NumLines() == 0 then
            local quality = select(3, atlas.sourceItemInfo(itemID))
            ui.tooltipTitle(atlas.qualityText(fallback and fallback ~= "" and fallback or RETRIEVING_ITEM_INFO, quality or fallbackQuality))
            if append then append() end
        end
        showLinkTooltip(owner)
    end
    render()
    if not C_Item.IsItemDataCachedByID(itemID) then
        owner.pendingItem = itemID
        owner:SetScript("OnEvent", function(self, _, loadedID, success)
            if self.pendingItem ~= loadedID then return end
            self.pendingItem = nil
            self:UnregisterEvent("ITEM_DATA_LOAD_RESULT")
            if success and self:IsVisible() and GameTooltip:IsOwned(self) then render() end
        end)
        owner:RegisterEvent("ITEM_DATA_LOAD_RESULT")
        C_Item.RequestLoadItemDataByID(itemID)
    end
end

local function showAchievementTooltip(owner, id, text)
    ui.setTooltipOwner(owner)
    GameTooltip:ClearLines()
    -- The player's Blizzard link carries the completion bits for individual criteria.
    local link = atlas.nativeAchievementLink(id)
    if link then GameTooltip:SetHyperlink(link) end
    owner.achievementNeedsData = GameTooltip:NumLines() == 0
    if GameTooltip:NumLines() == 0 then
        local actualID, name, _, _, _, _, _, description
        if GetAchievementInfo then actualID, name, _, _, _, _, _, description = GetAchievementInfo(id) end
        local exact = not (issecretvalue and (issecretvalue(actualID) or issecretvalue(name) or issecretvalue(description)))
            and actualID == id
        local title = type(text) == "string" and (text:match("|h(.-)|h") or text)
        ui.tooltipTitle(exact and name or title)
        if exact and description and description ~= "" then ui.tooltipLine(description, 1, 1, 1, true) end
    end
    owner.hoveredAchievement = id
    owner.hoveredAchievementText = text
    showLinkTooltip(owner)
    if owner.achievementNeedsData and not owner.achievementTooltipRetry then
        local request = {}
        owner.achievementTooltipRetry = request
        C_Timer.After(.25, function()
            if owner.achievementTooltipRetry == request and owner.hoveredAchievement == id and owner.achievementNeedsData
                and owner:IsVisible() and owner:IsMouseOver() and GameTooltip:IsShown() and GameTooltip:IsOwned(owner) then
                showAchievementTooltip(owner, id, owner.hoveredAchievementText)
            end
        end)
    end
end

function ui.bindAttemptProgress(counter, track, summary)
    local countX, countWidth, countSize = 110, 83, 22
    local current = ui.text(counter, countX, 3, countWidth, 28, countSize, "")
    local incoming = ui.text(counter, countX, 3, countWidth, 28, countSize, "")
    current:SetJustifyH("RIGHT")
    incoming:SetJustifyH("RIGHT")
    current:SetWordWrap(false)
    incoming:SetWordWrap(false)
    incoming:Hide()
    local shownCount, shownChance, targetCount, animating

    local function setCountText(label, count)
        ui.setFont(label, countSize)
        label:SetText(tostring(summary:attemptCountText(count) or "—"))
        local width = label:GetUnboundedStringWidth()
        if width > countWidth then ui.setFont(label, math.floor(countSize * countWidth / width)) end
    end

    local function draw(count, chance, guaranteed)
        shownCount, shownChance = count, chance
        local whole = count and math.floor(count)
        local fraction = count and count - whole or 0
        setCountText(current, whole)
        current:SetPoint("TOPLEFT", counter, "TOPLEFT", countX, -3 + 10 * fraction)
        current:SetAlpha(1 - fraction)
        incoming:SetShown(fraction > 0)
        if fraction > 0 then
            setCountText(incoming, whole + 1)
            incoming:SetPoint("TOPLEFT", counter, "TOPLEFT", countX, -13 + 10 * fraction)
            incoming:SetAlpha(fraction)
        end
        local text = chance and ui.probabilityText(chance, guaranteed) or ""
        if track.islandMode then text = text:gsub("^≈ ", "") end
        track.value:SetText(text)
        track:setFill(chance, guaranteed)
    end

    function counter:resetProgress()
        if animating then
            ui.stopTransition(self)
            draw(targetCount, track.probability, false)
        end
        animating, targetCount, self.credited = nil, nil, nil
    end
    counter:HookScript("OnHide", counter.resetProgress)

    function counter:setProgress(count, chance, guaranteed)
        local credited = self.credited
        self.credited = nil
        if animating and targetCount == count and track.probability == chance and not guaranteed then return end
        local animate = credited and self:IsVisible() and not guaranteed and targetCount and count and count > targetCount
        -- Tooltips and sharing use the confirmed totals throughout the transition.
        targetCount, track.probability = count, chance
        if not animate then
            if animating then ui.stopTransition(self) end
            animating = nil
            draw(count, chance, guaranteed)
            return
        end
        local startCount, startChance = shownCount, shownChance
        animating = true
        ui.transition(self, .3, function(t)
            if t == 1 then
                animating = nil
                draw(count, chance, false)
                return
            end
            local value = startChance and chance and startChance + (chance - startChance) * t or chance
            draw(startCount + (count - startCount) * t, value, false)
        end)
    end
end

function ui.sanctumProgressLine(mount, choice)
    local name, current, required = atlas.sanctumProgress(mount, choice)
    if not name then return end
    local segments = {}
    for i = 1, required do
        local color = not current and "94:100:107" or i > current and "68:82:92"
            or current == required and "101:193:132" or "235:188:98"
        segments[i] = "|TInterface\\Buttons\\WHITE8X8:5:13:0:1:8:8:0:8:0:8:" .. color .. "|t"
    end
    local count = (current or "—") .. " / " .. required
    return name .. "  " .. table.concat(segments, " ") .. "  " .. count
        .. (current == required and " |A:ui-questtracker-tracker-check:14:14:0:2|a" or "")
end

function ui.criteriaProgressBar(parent, x, y)
    local bar = ui.place(CreateFrame("Button", nil, parent), parent, x, y, 158, 39)
    ui.fill(bar, -9, 1, 1, 32, { .30, .38, .42, .55 })
    local questIcon = ui.icon(bar, 0, 3, 15, "Quest")
    local label = ui.text(bar, 0, 0, 158, 21, 12, "", ui.paper)
    label:SetMaxLines(1)
    local track = ui.fill(bar, 0, 25, 149, 4, ui.rule)
    local fill = ui.fill(bar, 0, 25, 1, 4, ui.mint)
    fill:SetDrawLayer("ARTWORK", 1)
    local function showChain(self)
        if self.guide then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:ClearLines()
            local toy = self.guide.toy
            if toy then
                ui.tooltipTitle(L("SOURCE_REWARD"))
                local name, _, quality = atlas.sourceItemInfo(toy.item)
                local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(toy.item) or toy.icon
                local label = atlas.qualityText("[" .. (atlas.itemDisplayName(toy, name) or atlas.itemReferenceName(toy.item)) .. "]", quality or toy.quality)
                local reward = ui.inlineName(("|T%s:16:16|t %s"):format(icon, label))
                    .. " |cffffff00(" .. L("UI_TOY") .. ")|r"
                if self.toyOwned == true then
                    reward = reward .. " |cff00ff00(" .. L("UI_REWARD_COLLECTED") .. ")|r"
                elseif self.toyOwned == false then
                    reward = reward .. " |cffff2020(" .. L("UI_MISSING_REWARD") .. ")|r"
                end
                ui.tooltipLine(reward)
                if self.branch then ui.tooltipLine(atlas.dataName(self.branch), unpack(ui.muted)) end
            end
            local tracked = self.guide.entry == "questProgress"
            if tracked then
                if not toy then ui.tooltipTitle(L("UI_QUESTS")) end
                local index, observation = 0, { character = {}, questScope = {} }
                for _, section in ipairs(self.guide.sections) do
                    if not section.branch or self.guide.branches[section.branch] == self.branch then
                        index = index + 1
                        local done = atlas.progressGuideSectionCompleted(section, observation, true)
                        local active = not done and atlas.progressGuideSectionActive(section)
                        local status = done and L("SOURCE_COMPLETED") or active and L("SOURCE_IN_PROGRESS")
                            or done == false and active == false and L("SOURCE_INCOMPLETE") or "—"
                        local color = done and ui.mint or active and ui.paper or ui.muted
                        GameTooltip:AddDoubleLine(("%d. %s"):format(index, ui.questProgressHeading(section)),
                            ui.safeText(status), ui.gold[1], ui.gold[2], ui.gold[3], unpack(color))
                    end
                end
                ui.tooltipSourceText(atlas.warbandQuestChainText(self.guide, self.branch, ui.classColoredName))
            end
            ui.tooltipLine(L(tracked and "UI_QUEST_STEPS_HINT" or "UI_OPEN_GUIDE_HINT"), unpack(ui.muted))
            GameTooltip:Show()
            return
        end
        if not self.chain then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(atlas.dataName(self.chain))
        ui.tooltipSourceText(ui.questChainTooltip(self.chain, self.grant, self.chain.finalQuest))
        ui.tooltipSourceText(atlas.warbandQuestChainText(self.chain, nil, ui.classColoredName))
        GameTooltip:Show()
    end
    bar:SetScript("OnEnter", function(self)
        if self.guide or self.chain then self:RegisterEvent("QUEST_DATA_LOAD_RESULT") end
        showChain(self)
    end)
    bar:SetScript("OnEvent", function(self, _, id, success)
        if issecretvalue and (issecretvalue(id) or issecretvalue(success)) then return end
        if not success or self.tooltipRefreshQueued or not GameTooltip:IsOwned(self) then return end
        local matches = self.chain and not self.guide
        for _, section in ipairs(self.guide and self.guide.sections or {}) do
            matches = section.progressQuest and section.progressQuest.id == id
            for _, alt in ipairs(section.progressAlternatives or {}) do
                if alt.progressQuest.id == id then matches = true; break end
            end
            if matches then break end
        end
        if not matches then return end
        self.tooltipRefreshQueued = true
        C_Timer.After(0, function()
            self.tooltipRefreshQueued = nil
            if self:IsVisible() and GameTooltip:IsOwned(self) then showChain(self) end
        end)
    end)
    bar:SetScript("OnClick", function(self)
        if self.guide then self.details:openGuide(self.details.mount, self.guide) end
    end)
    local function leave(self)
        self:UnregisterEvent("QUEST_DATA_LOAD_RESULT")
        hideTooltip(self)
    end
    bar:SetScript("OnLeave", leave)
    bar:SetScript("OnHide", leave)
    function bar:update(value, total, chain, grant, showUnknown)
        local visible = (value ~= nil or self.guide ~= nil or self.collectionGuide ~= nil or showUnknown == true)
            and total ~= nil and (total > 1 or total == 1 and self.guide and self.guide.entry == "questProgress")
        self.chain, self.grant = chain, grant
        self:EnableMouse(visible and (self.guide ~= nil or chain ~= nil and grant ~= nil))
        self:SetShown(visible)
        if not visible then return false end
        local questProgress = chain ~= nil or (self.guide and self.guide.entry == "questProgress")
        questIcon:SetShown(questProgress == true)
        local labelLeft = questProgress and 18 or 0
        ui.place(label, self, labelLeft, 0, 158 - labelLeft, 21)
        local fraction = math.max(0, math.min(1, (value or 0) / total))
        local collection = self.collectionGuide and self.collectionGuide.collection
        if collection then
            local title = atlas.getLocale() == "enUS" and collection.englishTitle or collection.title
            label:SetText(("%s: %s/%d"):format(title, value or "?", total))
        else
            label:SetText(value and L("UI_COMPLETED_COUNT", value, total) or L("UI_COMPLETION_UNKNOWN", total))
        end
        fill:SetShown(fraction > 0)
        fill:SetWidth(math.max(.01, track:GetWidth() * fraction))
        fill:SetColorTexture(ui.gold[1] + (.33 - ui.gold[1]) * fraction,
            ui.gold[2] + (.78 - ui.gold[2]) * fraction, ui.gold[3])
        if GameTooltip:IsOwned(self) then
            if self.guide or chain and grant then showChain(self) else hideTooltip(self) end
        end
        return true
    end
    bar:Hide()
    return bar
end

local function heldItemSlot(item)
    local _, slot = ui.visibleInventory(item)
    return slot
end

local function createHeldItemFlash()
    -- Keep the highlight independent of Blizzard's pooled item buttons and their mouse handlers.
    local flash = CreateFrame("Frame", nil, UIParent)
    flash:EnableMouse(false)
    flash:Hide()
    local gold, clear = CreateColor(1, .72, .16, 1), CreateColor(1, .5, .05, 0)
    for _, edge in ipairs({
        { "TOPLEFT", "TOPRIGHT", "VERTICAL", clear, gold },
        { "BOTTOMLEFT", "BOTTOMRIGHT", "VERTICAL", gold, clear },
        { "TOPLEFT", "BOTTOMLEFT", "HORIZONTAL", gold, clear },
        { "TOPRIGHT", "BOTTOMRIGHT", "HORIZONTAL", clear, gold },
    }) do
        for _, size in ipairs({ 7, 2 }) do
            local line = flash:CreateTexture(nil, "OVERLAY")
            line:SetPoint(edge[1], flash, edge[1])
            line:SetPoint(edge[2], flash, edge[2])
            if edge[3] == "VERTICAL" then line:SetHeight(size) else line:SetWidth(size) end
            line:SetColorTexture(1, .9, .49)
            if size == 7 then line:SetGradient(edge[3], edge[4], edge[5]) end
            line:SetBlendMode("ADD")
        end
    end
    local function locate(self)
        local _, slot, native = ui.visibleInventory(self.item)
        if self.native then
            if not native or self.slot ~= slot then self:Hide() end
            return
        end
        if not slot then self:Hide(); return end
        local strata, level = slot:GetFrameStrata(), slot:GetFrameLevel() + 3
        if self:GetFrameStrata() ~= strata then self:SetFrameStrata(strata) end
        if self:GetFrameLevel() ~= level then self:SetFrameLevel(level) end
        if self.slot == slot then return end
        self.slot = slot
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", slot, "TOPLEFT", -1, 1)
        self:SetPoint("BOTTOMRIGHT", slot, "BOTTOMRIGHT", 1, -1)
    end
    flash:SetScript("OnEvent", locate)
    flash:SetScript("OnHide", function(self)
        self:UnregisterEvent("BAG_UPDATE_DELAYED")
        self:ClearAllPoints()
        if self.nativeAnimation then self.nativeAnimation:Stop() end
        self.slot, self.item, self.native, self.nativeAnimation = nil, nil, nil, nil
    end)
    flash:SetScript("OnUpdate", function(self, elapsed)
        self.age = self.age + elapsed
        if self.age >= (self.native and 2.1 or 3) then
            self.nativeAnimation = nil -- Baganator owns the animation's expiry.
            self:Hide()
            return
        end
        -- Recheck recycled buttons after sorting, scrolling or switching characters.
        if self.age >= self.nextCheck or self.slot and not self.slot:IsVisible() then
            self.nextCheck = self.age + .1
            locate(self)
            if not self.slot then return end
        end
        if not self.native then
            local pulse = ui.reduceMotion and 1 or .62 + .38 * math.cos(2 * math.pi * self.age)
            self:SetAlpha(pulse * math.min(1, (3 - self.age) * 5))
        end
    end)
    local function startNative(slot)
        local running = slot.BaganatorFlashAnim
        if running and running:IsPlaying() then return end
        slot:BGRStartFlashing()
        return slot.BaganatorFlashAnim
    end
    function flash:start(item, slot, native)
        self:Hide()
        self.item, self.age, self.nextCheck = item, 0, 0
        if native and type(slot.BGRStartFlashing) == "function" then
            local ok, animation = pcall(startNative, slot)
            if ok then self.slot, self.native, self.nativeAnimation = slot, true, animation end
        end
        self:SetAlpha(self.native and 0 or 1)
        self:RegisterEvent("BAG_UPDATE_DELAYED")
        self:Show()
    end
    return flash
end

function ui.heldItemBadge(card, bags)
    local bag = CreateFrame("Button", nil, card)
    bag:SetSize(34, 34)
    bag:SetFrameLevel(card:GetFrameLevel() + 6)
    bag:Hide()
    local opened = ui.icon(bag, 2, 2, 30, "HeldItemBagOpen")
    opened:ClearAllPoints()
    opened:SetPoint("BOTTOM", bag, "BOTTOM", 0, 2)
    -- Keep the base still while the leather flap lifts to reveal the contents.
    local base = ui.icon(bag, 2, 20, 30, "HeldItemBag")
    base:SetHeight(12)
    base:SetTexCoord(0, 1, .6, 1)
    local flap = ui.icon(bag, 2, 2, 30, "HeldItemBag")
    flap:ClearAllPoints()
    flap:SetPoint("TOP", opened, "TOP")
    flap:SetTexCoord(0, 1, 0, .6)
    -- The clasp catches the light without moving the hover target.
    local glow = ui.icon(bag, 4, 3, 26, "SoftGlow")
    glow:SetVertexColor(1, .78, .34)
    glow:SetBlendMode("ADD")
    local pulse = glow:CreateAnimationGroup()
    pulse:SetLooping("REPEAT")
    for i = 1, 2 do
        local fade = pulse:CreateAnimation("Alpha")
        fade:SetFromAlpha(i == 1 and 0 or .85)
        fade:SetToAlpha(i == 1 and .85 or 0)
        fade:SetDuration(1.2)
        fade:SetSmoothing("IN_OUT")
        fade:SetOrder(i)
    end
    local progress, target, missingSlot = 0, nil, false
    local function clearHighlight()
        if bags.active ~= bag then return end
        bags.active = nil
        bags.flash:Hide()
    end
    local function draw(value)
        progress = value
        opened:SetHeight(30 + 4 * value)
        opened:SetAlpha(math.min(1, value * 5))
        base:SetAlpha(1 - value)
        flap:SetHeight(18 - 12 * value)
        flap:SetAlpha(math.min(1, (1 - value) * 2))
    end
    local function syncBags(finish)
        if not bag:IsVisible() then return end
        if finish == 0 then
            clearHighlight()
            missingSlot = false
        end
        if target == finish then
            -- Recheck a filtered slot only while its warning is on screen.
            if missingSlot and GameTooltip:IsOwned(bag) and GameTooltip:IsShown() and heldItemSlot(bag.stage.item) then
                missingSlot = false
                bag:GetScript("OnEnter")(bag)
            end
            return
        end
        local start = progress
        target = finish
        if ui.reduceMotion or start == finish then
            ui.stopTransition(bag)
            draw(finish)
        else
            local duration = math.max(.08, math.abs(finish - start) * (finish == 1 and .44 or .34))
            ui.transition(bag, duration, function(t) draw(start + (finish - start) * t) end)
        end
        if GameTooltip:IsOwned(bag) and GameTooltip:IsShown() then bag:GetScript("OnEnter")(bag) end
    end
    -- Replacement inventories need not emit ContainerFrame.OpenBag/CloseBag.
    -- Share one visibility check between the badges on the current card.
    if not bags.visible then
        bags.visible = {}
        function bags:sync()
            local finish = ui.inventoryOpen() and 1 or 0
            for _, update in pairs(self.visible) do update(finish) end
        end
    end
    local elapsed = 0
    bag:SetScript("OnUpdate", function(self, dt)
        if next(bags.visible) ~= self then return end
        elapsed = elapsed + dt
        if elapsed < .15 then return end
        elapsed = 0
        bags:sync()
    end)
    bag:SetScript("OnShow", function(self)
        bags.visible[self] = syncBags
        target = ui.inventoryOpen() and 1 or 0
        draw(target)
        if not ui.reduceMotion then pulse:Play() else glow:SetAlpha(0) end
    end)
    bag:SetScript("OnHide", function(self)
        bags.visible[self] = nil
        missingSlot = false
        if bags.pending and bags.pending.badge == self then bags.pending = nil end
        pulse:Stop()
        clearHighlight()
        ui.stopTransition(self)
        hideTooltip(self)
    end)
    bag:SetScript("OnEnter", function(self)
        if missingSlot and (not ui.inventoryOpen() or heldItemSlot(self.stage.item)) then missingSlot = false end
        local item = ("{item:%d:%s}"):format(self.stage.item, atlas.dataName(self.stage))
        ui.setTooltipOwner(self)
        ui.tooltipTitle(L("UI_ITEM_IN_BAGS", atlas.sourceGuideText(self.mount, item)), unpack(ui.mint))
        if self.paused then
            ui.tooltipLine(L("UI_ATTEMPTS_PAUSED"), unpack(ui.gold))
        end
        if self.note then
            ui.tooltipLine(" ")
            ui.tooltipSourceText(atlas.sourceGuideText(self.mount, self.note))
        end
        if missingSlot then
            ui.tooltipLine(" ")
            ui.tooltipLine(L("UI_ITEM_SLOT_NOT_FOUND"), unpack(ui.gold))
            ui.tooltipLine(L("UI_ITEM_SLOT_HINT"), unpack(ui.muted))
        end
        ui.tooltipLine(" ")
        local action = bags.active and bags.active ~= self and heldItemSlot(self.stage.item)
            and L("UI_HIGHLIGHT_ITEM_HINT")
            or L("SETTINGS_TOGGLE_ADDON_HINT")
        ui.tooltipLine(action, unpack(ui.muted))
        showLinkTooltip(self)
    end)
    bag:SetScript("OnLeave", hideTooltip)
    local function highlight(self, item, slot, native)
        bags.flash = bags.flash or createHeldItemFlash()
        bags.active = self
        bags.flash:start(item, slot, native)
    end
    bag:SetScript("OnClick", function(self, button)
        if button ~= "LeftButton" then return end
        if IsShiftKeyDown() then atlas.linkItem(self.stage.item, self); return end
        hideTooltip(self)
        missingSlot = false
        local item = self.stage.item
        bags.pending = nil
        local switch = bags.active and bags.active ~= self and heldItemSlot(item)
        if not switch then
            local wasOpen = ui.visibleInventory()
            if bags.active then
                bags.active = nil
                bags.flash:Hide()
            end
            -- OPENALLBAGS invokes this global, which replacement inventories can hook or override.
            ToggleAllBags()
            -- A partial set of separate bags may expand instead of closing.
            if wasOpen and not ui.visibleInventory() then bags:sync(); return end
        end
        local request = { badge = self }
        bags.pending = request
        local retry = 0
        local function locate()
            if bags.pending ~= request then return end
            bags.pending = nil
            if not self:IsVisible() or self.stage.item ~= item then return end
            local window, slot, native = ui.visibleInventory(item)
            if request.window and not window then bags:sync(); return end
            -- A delayed slot can belong to a different visible bag.
            local firstWindow = window and request.window ~= window
            if firstWindow then
                request.window = window
                if window.Raise and not (InCombatLockdown and InCombatLockdown()) and not window:IsProtected() then
                    window:Raise()
                end
            end
            if slot and not (native and firstWindow) then
                highlight(self, item, slot, native)
            elseif retry < (native and 7 or 5) then
                -- Give Baganator's next-frame auto-sort time to start before flashing a pooled button.
                bags.pending = request
                retry = retry + 1
                local delay = native and firstWindow and .05 or retry == 1 and 0 or .025 * 2 ^ (retry - 1)
                C_Timer.After(delay, locate)
            elseif not slot and (window or ui.inventoryOpen()) and atlas.hasBagItem(item) then
                missingSlot = true
                local tooltipShown = GameTooltip:IsShown()
                if tooltipShown and GameTooltip:IsOwned(self) or not tooltipShown and self:IsMouseOver() then
                    self:GetScript("OnEnter")(self)
                end
            end
            bags:sync()
        end
        locate()
    end)
    function bag:setItem(mount, stage, note, paused)
        if self.stage and self.stage.item ~= stage.item then
            clearHighlight()
            missingSlot = false
            if bags.pending and bags.pending.badge == self then bags.pending = nil end
            atlas.cancelPendingLink(self)
        end
        self.mount, self.stage, self.note, self.paused = mount, stage, note, paused
        self:ClearAllPoints()
        self:Show()
        if GameTooltip:IsOwned(self) then self:GetScript("OnEnter")(self) end
    end
    function bag:update(panel, sourceItem, egg)
        local stage, note, rowItem, paused
        if not panel.collected or egg or (panel.progressChoice and panel.progressChoice.quantumCourser) then
            stage, note, rowItem, paused = atlas.heldAttemptItem(panel.mount, panel.progressChoice)
        end
        if not stage and not egg and sourceItem then
            stage, note, rowItem = atlas.heldSourceContainer(panel.mount, panel.progressChoice, sourceItem)
        end
        if not stage then self:Hide(); return end
        self:setItem(panel.mount, stage, note, paused)
        return rowItem, stage
    end
    return bag
end

function ui.eggItemForRow(source, stages, held)
    local ready = stages.ready or source
    local fresh = stages.incubating and atlas.heldItemNotes[stages.incubating] or source
    local hatched = held and held.item == ready.item
    local item = hatched and ready or fresh
    local basis = hatched and (ready.basis == "drop" and "teaching" or "open")
        or stages.incubating and "purchase" or "egg"
    return { item = item.item, name = item.name, englishName = item.englishName, quality = item.quality,
        icon = item.icon, basis = basis, rate = item.rate }
end

function ui.showItemAttemptProgress(progress, collected, egg)
    return progress ~= nil and not collected and (egg ~= nil or not progress.acquired)
end

-- A button follows its own line in the scrollable source, including vendor prices.
function ui.heldContainerLines(text, rows)
    if not rows then return text end
    local lines, occupied = {}, {}
    if text ~= "" then
        for line in (text .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = line end
    end
    for _, row in ipairs(rows) do
        local target
        for i, line in ipairs(lines) do
            if not occupied[i] and (line:find("|Hitem:" .. row.item .. "%D")
                or ui.sourceItemMatches(line:match(":%s*(.+)") or line, row)) then
                target = i
                break
            end
        end
        if not target then
            target = #lines + 1
            lines[target] = atlas.cardItemIcons(atlas.sourceItemReference(row.item, row.name))
        end
        occupied[target] = row
    end
    return table.concat(lines, "\n"), occupied
end

-- Additional card areas use Blizzard's full source text in the tooltip when it
-- exceeds the available rows. Item quality comes from the mount-teaching item.
function atlas.cardDetails(card, pagerArrow, setFooter)
    local bags = {}
    local heldBag = ui.heldItemBadge(card, bags)
    local containerBadges = {}
    local panel = {}
    function panel:openGuide(mount, guide, toggle)
        if not self.noteWindow then
            self.noteWindow = atlas.makeMountGuide(card, self, function()
                if self.updateGuideGlow then self.updateGuideGlow() end
            end, setFooter)
        end
        if self.noteWindow:IsShown() and self.noteWindow.guide == guide then
            if toggle then self.noteWindow:Hide()
            else
                if self.noteWindow.folded then self.noteWindow:expand() end
                self.noteWindow:Raise()
            end
            return
        end
        self.noteWindow:open(mount, guide)
    end
    local width = card:GetWidth()
    local journal = ui.place(CreateFrame("Frame", nil, card), card, 0, 196, width, 64)
    journal:EnableMouse(true)
    journal:SetHyperlinksEnabled(true)
    local sourceBodyRule = ui.fill(journal, 16, 0, width - 36, 1, { .30, .38, .42, .55 })
    local progressLeft = width - 178
    local progressBar = ui.criteriaProgressBar(journal, progressLeft, 8)
    progressBar.details = panel
    local collectionRefreshQueued
    function panel:queueCollectionProgress()
        if collectionRefreshQueued or not progressBar.collectionGuide or not progressBar:IsVisible() then return end
        collectionRefreshQueued = true
        C_Timer.After(0, function()
            collectionRefreshQueued = nil
            local current = progressBar.collectionGuide
            if current and progressBar:IsVisible() then
                progressBar:update(atlas.guideCollectionProgress(current))
            end
        end)
    end
    local journalIcon = ui.icon(journal, 11, 10, 18, "Scroll")
    local journalHeading = ui.text(journal, 38, 8, 610, 18, 12, "", ui.gold)
    journalHeading:SetWordWrap(false)
    journalHeading:SetMaxLines(1)
    local journalScroll = ui.place(CreateFrame("ScrollFrame", nil, journal), journal, 65, 32, 582, 84)
    local journalContent = ui.place(CreateFrame("Frame", nil, journalScroll), journalScroll, 0, 0, 582, 84)
    journalContent:EnableMouse(true)
    journalContent:SetHyperlinksEnabled(true)
    journalScroll:SetScrollChild(journalContent)
    local journalText = ui.text(journalContent, 0, 0, 582, 84, 15, "")
    panel.sourceFontString = journalText
    journalText.atlasGameText = true
    journalText.atlasWrapLinks = true
    journalText:SetMaxLines(0)
    journalText:SetJustifyV("TOP")
    local separatorMeasure = ui.text(journalContent, 0, 0, 582, 0, 15, "")
    separatorMeasure.atlasGameText, separatorMeasure.atlasWrapLinks = true, true
    separatorMeasure:SetMaxLines(0)
    separatorMeasure:Hide()
    local vendorSeparators = {}
    local sourceSlider = ui.place(CreateFrame("Slider", nil, journal), journal, 651, 32, 10, 84)
    local sourceRail = sourceSlider:CreateTexture(nil, "ARTWORK")
    sourceRail:SetPoint("TOP", sourceSlider, "TOP")
    sourceRail:SetPoint("BOTTOM", sourceSlider, "BOTTOM")
    sourceRail:SetWidth(2)
    sourceRail:SetColorTexture(unpack(ui.rule))
    sourceRail:SetAlpha(.6)
    local sourceThumb = sourceSlider:CreateTexture(nil, "OVERLAY")
    sourceThumb:SetColorTexture(unpack(ui.gold))
    sourceThumb:SetAlpha(.5)
    sourceThumb:SetSize(2, 20)
    sourceSlider:SetThumbTexture(sourceThumb)
    sourceSlider:SetOrientation("VERTICAL")
    sourceSlider:SetValueStep(1)
    sourceSlider:SetObeyStepOnDrag(true)
    sourceSlider:EnableMouse(true)
    sourceSlider:SetScript("OnValueChanged", function(_, value)
        journalScroll:SetVerticalScroll(value)
    end)
    local function scrollSource(_, delta)
        hideTooltip(journal)
        hideTooltip(journalContent)
        sourceSlider:SetValue(math.max(0, math.min(panel.sourceRange or 0, journalScroll:GetVerticalScroll() - delta * 36)))
    end
    for _, owner in ipairs({ journal, journalScroll, journalContent, sourceSlider }) do
        owner:EnableMouseWheel(true)
        owner:SetScript("OnMouseWheel", scrollSource)
    end
    local function guideText(guide)
        local text = guide and (atlas.getLocale() == "enUS" and guide.englishText or guide.text)
        return text and atlas.sourceGuideText(panel.mount, text, guide.points)
    end
    local function showSource(self)
        if self ~= journalContent then return end
        -- Achievement previews belong to their name links, not the surrounding
        -- source panel, including while the achievement index is loading.
        if panel.sourceHasAchievement then return end
        local mount = panel.mount
        if not mount then return end
        local legacy = mount.availability or (atlas.legacySourceDetails and atlas.legacySourceDetails(mount))
        local english = atlas.getLocale() == "enUS"
        local event = mount.unavailable and legacy and ((english and legacy.englishEvent) or legacy.event)
        local historical = panel.sourceClassification and panel.sourceClassification.state == "historical"
        local historicalAchievements = historical and atlas.historicalAchievementSource(mount)
        local alternatives = ui.sourceAlternatives(mount, panel.sourceClassification and panel.sourceClassification.stock ~= nil
            or panel.sourceView and panel.sourceView.tradingPost)
        local guide = panel.routeGuide
        local clipped = panel.sourceTruncated or journalText:IsTruncated()
        guide = ui.extraCardText(panel, guideText(guide and (guide.quest or guide)))
        historicalAchievements = ui.extraCardText(panel, historicalAchievements)
        if guide or clipped or alternatives or historicalAchievements then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(L(historical and "SOURCE_HISTORY" or event or ui.sourceAppearance(panel.sourceClassification) or atlas.labelKey(mount.kind)))
            if guide or clipped then
                ui.tooltipSourceText(guide or panel.sourceText or mount.journalSource, mount.unavailable and { 1, .67, .39 })
            end
            if historicalAchievements then ui.tooltipSourceText(historicalAchievements) end
            ui.tooltipSourceAlternatives(alternatives)
            GameTooltip:Show()
        end
    end
    journal:SetScript("OnLeave", hideTooltip)
    journal:SetScript("OnHide", hideTooltip)
    local function inlinePoint(owner, link)
        local id, index, section = link:match("^pawatlaspoint:(%d+):(%d+):(%d+)$")
        if not id then id, index = link:match("^pawatlaspoint:(%d+):(%d+)$") end
        local mount = owner.guideMount or panel.mount
        if not id or not mount or mount.id ~= tonumber(id) then return end
        local group
        if section then
            group = owner.guideSectionPoints and owner:guideSectionPoints(tonumber(section), tonumber(index))
            if not group then return end
        end
        local points
        if owner.atlasMountGuide then
            points = atlas.mountGuidePoints(mount)
        else
            local note = atlas.acquisitionNote(panel.mount, panel.progressChoice)
            points = note and note.points
        end
        return points and points[tonumber(index)], mount, group
    end
    local function inlineNPC(owner, link, text)
        local id, index = link:match("^pawatlasnpc:(%d+):(%d+)$")
        if not id then id = link:match("^pawatlasnpcid:(%d+):%d+$") end
        local mount = owner.guideMount or panel.mount
        if not id or not mount or tonumber(id) ~= mount.id then return end
        local point = index and inlinePoint(owner, "pawatlaspoint:" .. id .. ":" .. index)
        local name = text and (text:match("|h(.-)|h") or text):gsub("\194\160", " ")
        return name, point
    end
    local function inlineZone(link)
        local id = tonumber(link:match("^pawatlaszone:(%d+)$"))
        if id and id > 0 and id % 1 == 0 then return id end
    end
    journal:SetScript("OnHyperlinkEnter", function(self, link, text)
        text = ui.sourceLinkText(text)
        hideShareHint(self)
        local zone = inlineZone(link)
        if zone then
            hideTooltip(self)
            ui.setTooltipOwner(self)
            ui.tooltipTitle(atlas.guideZoneName(zone) or text and (text:match("|h(.-)|h") or text))
            ui.tooltipLine(L("UI_OPEN_MAP_HINT"), unpack(ui.muted))
            ui.showTooltip(self)
            return
        end
        local npcName, npcPoint = inlineNPC(self, link, text)
        local point, _, group = inlinePoint(self, link)
        if point or npcName then
            hideTooltip(self)
            ui.setTooltipOwner(self)
            GameTooltip:ClearLines()
            point = point or npcPoint or {}
            local guideName = self.atlasMountGuide and point.npc and atlas.guideNpcName(point)
            ui.tooltipTitle(npcName or guideName or atlas.pointTargetLabel(point))
            local place = atlas.sourcePlaceLabel(point.map, point.place, point.englishPlace)
            if place then ui.tooltipLine(place, unpack(ui.paper)) end
            local display = point.displayID or point.npc and (atlas.sourceNpcDisplayIDs or {})[point.npc]
            if not npcName and not self.atlasMountGuide and display and SetPortraitTextureFromCreatureDisplayID then
                if not panel.pointPortrait then
                    local portrait = GameTooltip:CreateTexture(nil, "ARTWORK")
                    portrait:SetSize(32, 32)
                    portrait:SetPoint("TOPRIGHT", GameTooltip, "TOPLEFT", -1, 0)
                    panel.pointPortrait = portrait
                    GameTooltip:HookScript("OnHide", function() portrait:Hide() end)
                    GameTooltip:HookScript("OnTooltipCleared", function() portrait:Hide() end)
                end
                SetPortraitTextureFromCreatureDisplayID(panel.pointPortrait, display)
                panel.pointPortrait:Show()
            end
            if npcName then
                showShareHint(self)
            elseif atlas.hasTomTomWaypoints() or not C_Map or not C_Map.CanSetUserWaypointOnMap or C_Map.CanSetUserWaypointOnMap(point.map) then
                ui.tooltipLine(L("UI_SET_SELECTED_WAYPOINT_HINT"), unpack(ui.muted))
            else
                ui.tooltipLine(L("UI_OPEN_MAP_HINT"), unpack(ui.muted))
            end
            if group and ui.waypointGroupSize(group) > 1 then
                ui.tooltipLine(atlas.hasTomTomWaypoints() and L("UI_SET_STEP_WAYPOINTS_HINT") or atlas.bulkWaypointUnavailableText(), unpack(ui.muted))
            end
            ui.showTooltip(self)
            return
        end
        local instanceID = atlas.sourceJournalInstanceID(link)
        if instanceID then
            local title, description
            if EJ_GetInstanceInfo then title, description = EJ_GetInstanceInfo(instanceID) end
            title = title or (text and (text:match("|h(.-)|h") or text))
            if title and title ~= "" then
                hideTooltip(self)
                ui.setTooltipOwner(self)
                ui.tooltipTitle(title)
                if description and description ~= "" then ui.tooltipSourceText(description) end
                showLinkTooltip(self)
            end
            return
        end
        local kind, id = link:match("^(%a+):(%d+)")
        id = tonumber(id)
        if kind == "pawatlascost" or kind == "pawatlascoin" then
            local caption = link:match("^pawatlascost:0:(.+)$")
            if kind == "pawatlascoin" then
                local coinText = C_CurrencyInfo and C_CurrencyInfo.GetCoinText or GetCoinText
                caption = coinText and coinText(id)
            end
            hideTooltip(self)
            ui.setTooltipOwner(self)
            ui.tooltipTitle(caption or RETRIEVING_ITEM_INFO)
            ui.showTooltip(self)
            return
        end
        if not id or id <= 0 then return end
        if kind == "pawatlasquestmark" and self.atlasMountGuide then
            hideTooltip(self)
            ui.setTooltipOwner(self)
            GameTooltip:ClearLines()
            if link:match(":personal$") then
                ui.tooltipLine(L("UI_CHARACTER_QUEST_COMPLETE"), 1, 1, 1)
            else
                ui.questMarkTooltipLines({ id = id, inlineQuest = true }, false)
            end
            ui.showTooltip(self)
        elseif kind == "item" then
            self.hoveredAchievement, self.hoveredAchievementText = nil, nil
            local reagent = atlas.protoformReagentNames[id] or atlas.craftReagentInfo[id]
            local caption = text and (text:match("|h(.-)|h") or text):gsub("|T.-|t", ""):gsub("|A.-|a", "")
                :match("^%s*(.-)%s*$")
            local fallback = reagent and atlas.itemDisplayName(reagent) or caption ~= "" and caption or atlas.itemReferenceName(id)
            showItemTooltip(self, id, fallback, link)
        elseif kind == "currency" then
            hideTooltip(self)
            ui.setTooltipOwner(self)
            GameTooltip:ClearLines()
            GameTooltip:SetCurrencyByID(id)
            if GameTooltip:NumLines() == 0 then
                local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(id)
                ui.tooltipTitle(info and info.name or RETRIEVING_DATA or RETRIEVING_ITEM_INFO)
            end
            showLinkTooltip(self)
        elseif kind == "quest" or kind == "spell" then
            hideTooltip(self)
            ui.setTooltipOwner(self)
            GameTooltip:ClearLines()
            GameTooltip:SetHyperlink(link)
            if not GameTooltip:IsOwned(self) then ui.setTooltipOwner(self) end
            if GameTooltip:NumLines() == 0 then
                local title = text and (text:match("|h(.-)|h") or text)
                if kind == "quest" then
                    title = title or atlas.guideQuestName(id)
                    if title and title ~= "" then ui.tooltipTitle(title, 1, .82, 0) end
                elseif title and title ~= "" then
                    ui.tooltipTitle(title)
                end
            end
            showLinkTooltip(self)
        elseif kind == "pawatlasfaction" then
            local name, rank = atlas.sourceFriendship(id)
            local caption = text and (text:match("|h(.-)|h") or text)
            name = name or caption and (caption:match("^%[(.*)%]$") or caption)
            if name and name ~= "" then
                hideTooltip(self)
                ui.setTooltipOwner(self)
                ui.tooltipTitle(name)
                ui.tooltipLine(rank or RETRIEVING_DATA or RETRIEVING_ITEM_INFO, 1, 1, 1)
                showLinkTooltip(self)
            end
        elseif kind == "pawatlasobject" then
            hideTooltip(self)
            ui.setTooltipOwner(self)
            local label = text and (text:match("|h(.-)|h") or text)
            if label then ui.tooltipTitle(label:match("^%[(.*)%]$") or label) end
            ui.tooltipLine(L("UI_WORLD_OBJECT"), unpack(ui.muted))
            showLinkTooltip(self)
        elseif kind == "pawatlasmission" then
            hideTooltip(self)
            ui.setTooltipOwner(self)
            local title = C_Garrison and C_Garrison.GetMissionName and C_Garrison.GetMissionName(id)
            title = title or (text and (text:match("|h(.-)|h") or text))
            if title and title ~= "" then
                ui.tooltipTitle(title)
                showLinkTooltip(self)
            end
        elseif kind == "achievement" then
            hideTooltip(self)
            showAchievementTooltip(self, id, text)
        end
    end)
    journal:SetScript("OnHyperlinkClick", function(self, link, text, button)
        if link:match("^pawatlasquestmark:") or link:match("^pawatlascoin:") then return end
        text = ui.sourceLinkText(text)
        local zone = inlineZone(link)
        if zone then
            if button == "LeftButton" and not IsModifierKeyDown() then
                hideTooltip(self)
                atlas.openMap(zone)
            end
            return
        end
        local point, mount, group = inlinePoint(self, link)
        if point then
            if button == "LeftButton" or (button == "RightButton" and group and ui.waypointGroupSize(group) > 1) then
                hideTooltip(self)
                local message = ui.waypointAction({ id = mount.id, inlineWaypoint = true }, point, group, button)
                if message then setFooter(message) end
            end
            return
        end
        if button ~= "LeftButton" then return end
        local npcName = inlineNPC(self, link, text)
        if npcName then
            if IsShiftKeyDown() then atlas.linkSourceName(nil, npcName) end
            return
        end
        local questID = tonumber(link:match("^quest:(%d+)"))
        if questID and panel.questChain then text = atlas.guideQuestName(questID) end
        if IsShiftKeyDown() then atlas.linkSource(link, self, text); return end
        -- Only guide steps navigate to their waypoint. Card links open the quest itself.
        if questID and self.guideMount then
            local sourceMount = self.guideMount
            local guide = atlas.mountGuides[sourceMount.id]
            if guide and guide.spell == sourceMount.spell then
                local sections = guide.questRoutes and guide.questRoutes.sections or guide.progressSections or guide.sections
                for _, section in ipairs(sections) do
                    local quest = section.progressQuest or section.completionFlag
                    if quest and quest.id == questID and quest.point then
                        local location = atlas.mountGuidePoints(sourceMount)[quest.point]
                        if location then
                            hideTooltip(self)
                            setFooter(ui.waypointAction({ id = sourceMount.id, inlineWaypoint = true }, location, nil, button))
                            return
                        end
                    end
                end
            end
        end
        local id = tonumber(link:match("^achievement:(%d+)"))
        if id then atlas.openAchievement(id)
        else
            local _, err = atlas.openSourceReference(link, self, text)
            if err and UIErrorsFrame then UIErrorsFrame:AddMessage(err, 1, .1, .1) end
        end
    end)
    journal:SetScript("OnHyperlinkLeave", function(self)
        hideTooltip(self)
        if not self.atlasMountGuide and self:IsVisible() and self:IsMouseOver() then showSource(self) end
    end)
    for _, script in ipairs({ "OnEnter", "OnLeave", "OnHide", "OnHyperlinkEnter", "OnHyperlinkClick", "OnHyperlinkLeave" }) do
        journalContent:SetScript(script, journal:GetScript(script))
    end
    journalContent.atlasTradingPostSource = true
    journalContent:SetScript("OnEnter", showSource)
    function panel:bindSourceLinks(owner, mountGuide)
        owner.atlasMountGuide = mountGuide
        owner:EnableMouse(true)
        owner:SetHyperlinksEnabled(true)
        for _, script in ipairs({ "OnLeave", "OnHide", "OnHyperlinkEnter", "OnHyperlinkLeave", "OnHyperlinkClick" }) do
            owner:SetScript(script, journal:GetScript(script))
        end
    end


    local itemBox = ui.place(CreateFrame("Frame", nil, card), card, 0, 265, width, 60)
    -- Center the tooltip over the artwork and labels without making the gaps interactive.
    local itemAnchor = ui.place(CreateFrame("Frame", nil, itemBox), itemBox, 16, 0, 1, 42)
    itemBox.rule = ui.fill(itemBox, 16, 0, card:GetWidth() - 36, 1, { .30, .38, .42, .55 })
    local itemIcon, itemBorder = ui.squareIcon(itemBox, 16, 16, 23)
    local itemGlyph = ui.icon(itemBox, 16, 16, 23, "Loot")
    itemBorder:ClearAllPoints()
    itemBorder:SetPoint("LEFT", itemBox, "LEFT", 16, 0)
    itemGlyph:ClearAllPoints()
    itemGlyph:SetPoint("LEFT", itemBox, "LEFT", 16, 0)
    local iconTarget = CreateFrame("Frame", nil, itemBox)
    iconTarget:SetAllPoints(itemBorder)
    local itemHeading = ui.place(CreateFrame("Frame", nil, itemBox), itemBox, 49, 5, 594, 17)
    panel:bindSourceLinks(itemHeading)
    local heading = ui.text(itemHeading, 0, 0, 594, 17, 11, "", ui.muted)
    heading:ClearAllPoints()
    heading:SetAllPoints(itemHeading)
    heading:SetMaxLines(1)
    local itemName = ui.text(itemBox, 49, 22, 594, 22, 16, "", ui.gold)
    itemName.atlasGameText = true
    itemName:SetMaxLines(1)
    local nameTarget = ui.place(CreateFrame("Frame", nil, itemBox), itemBox, 49, 22, 1, 20)
    local itemCheck = ui.icon(itemBox, 628, 22, 20, "ObjectiveComplete")
    itemCheck:Hide()
    local itemAttempts = ui.text(itemBox, width - 318, 5, 302, 21, 14, "", ui.muted)
    itemAttempts:SetJustifyH("RIGHT")
    itemAttempts:SetMaxLines(1)
    local itemChanceHelp = CreateFrame("Frame", nil, itemBox)
    itemChanceHelp:SetPoint("TOPRIGHT", itemBox, "TOPRIGHT", -12, -5)
    itemChanceHelp:SetHeight(17)
    itemChanceHelp:EnableMouse(true)
    local function showItemChance(self)
        local progress = panel.itemProgress
        if not progress then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        if progress.item and panel.item and progress.item ~= panel.item.item then
            ui.tooltipTitle(atlas.sourceItemReference(progress.item, progress.name))
        end
        if self.hasAttempts then
            ui.attemptTooltip(progress.attempts)
            showShareHint(self)
        elseif self.showChance then
            hideShareHint(self)
            local step = math.max(1, math.min(#ui.chanceFlavors, math.ceil(progress.cumulative * 10)))
            ui.tooltipTitle(L(ui.chanceFlavors[step]), itemAttempts:GetTextColor())
        end
        if self.showChance then
            ui.tooltipChanceNotes(progress.perAttempt,
                panel.starterFixedRate or not panel.starterChance and not progress.rateEstimated)
        end
        GameTooltip:Show()
    end
    itemChanceHelp:SetScript("OnMouseUp", function(self, button)
        if self.hasAttempts and button == "LeftButton" and IsShiftKeyDown() then
            atlas.shareItemAttempts(panel.itemProgress)
        end
    end)
    itemChanceHelp:SetScript("OnEnter", showItemChance)
    itemChanceHelp:SetScript("OnLeave", hideTooltip)
    itemChanceHelp:SetScript("OnHide", hideTooltip)
    itemChanceHelp:Hide()
    local itemTrack = ui.fill(itemBox, 58, 53, 594, 3, ui.rule)
    itemTrack:SetAlpha(.65)
    local itemFill = ui.fill(itemBox, 58, 53, 1, 3, ui.mint)
    itemAttempts:Hide(); itemTrack:Hide(); itemFill:Hide()
    local function updateItemName()
        local item = panel.item
        if not item then return end
        local name = atlas.qualityText(item.name or RETRIEVING_ITEM_INFO, item.quality)
        itemName:SetText(name .. (item.required and ("  ×" .. item.required) or ""))
        local icon = item.item and C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(item.item)
        local hasIcon = not (issecretvalue and issecretvalue(icon))
            and (type(icon) == "number" and icon > 0 or type(icon) == "string" and icon ~= "")
        if not hasIcon and item.icon then icon, hasIcon = item.icon, true end
        if hasIcon then
            itemIcon:SetTexture(icon)
            itemIcon:SetTexCoord(.07, .93, .07, .93)
        end
        itemIcon:SetShown(hasIcon)
        itemBorder:SetShown(hasIcon)
        itemGlyph:SetShown(not hasIcon)
    end
    local function appendItemContext()
        if panel.progressChoice and panel.progressChoice.factionGift then return end
        local item = panel.item
        local progress = panel.itemProgress
        local collectionOnly = collectionWithoutChance(progress)
        local hasStats = progress and not collectionOnly
            and (progress.attempts ~= nil or progress.perAttempt ~= nil or not progress.collection)
            or not progress and item.basis ~= "drop" and item.basis ~= "teaching" and item.basis ~= "purchase"
        local chainStarter = panel.questChain and panel.chainGrant and item.item == panel.questChain.starter
        local starterID = panel.directQuestReward and panel.directQuestReward.starter
        local itemStarter = starterID and item.item == starterID
        local quest = not (chainStarter or itemStarter) and panel.mount.quest
        if quest or (panel.covenants and #panel.covenants > 0) or hasStats then ui.tooltipLine(" ") end
        if quest then ui.tooltipLine(L("UI_QUEST_NAME", quest)) end
        if panel.covenants and #panel.covenants > 0 then
            local names = {}
            for _, covenant in ipairs(panel.covenants) do
                names[#names + 1] = atlas.covenantLabel(covenant, atlas.displayName(covenant.name))
            end
            ui.tooltipLine(L("UI_COVENANT", table.concat(names, ", ")), 1, 1, 1, true)
        end
        if progress then
            if progress.item and progress.item ~= item.item then
                ui.tooltipLine(atlas.sourceItemReference(progress.item, progress.name))
            end
            if not collectionOnly and progress.collected ~= nil and progress.required then
                ui.tooltipLine(L("UI_AVAILABLE_COUNT", progress.collected, progress.required), 1, 1, 1)
                ui.tooltipLine(L("UI_INVENTORY_LOCATIONS"), ui.muted[1], ui.muted[2], ui.muted[3], true)
                if progress.attempts ~= nil or progress.perAttempt ~= nil then ui.tooltipLine(" ") end
            end
            if not collectionOnly and progress.attempts ~= nil then ui.tooltipLine(L("UI_ATTEMPTS_VALUE", progress.attempts), 1, 1, 1) end
            if progress.perAttempt ~= nil then
                local chanceLabel = item.basis == "cage" and "UI_CAGE_DROP_CHANCE" or "UI_PER_ATTEMPT_VALUE"
                local guaranteed = progress.perAttempt == 1 and not progress.rateEstimated
                ui.tooltipChanceLine(chanceLabel, progress.perAttempt, guaranteed)
                if progress.contentsPerOpening then
                    ui.tooltipChanceLine("UI_MOUNT_FROM_THE_CAGE", progress.contentsPerOpening)
                end
                local cumulative = not guaranteed and progress.attempts and progress.attempts > 0 and progress.cumulative or nil
                if cumulative ~= nil then
                    ui.tooltipChanceLine("UI_CHANCE_ACROSS_ALL_ATTEMPTS_VALUE", cumulative)
                end
                ui.tooltipChanceNotes(progress.perAttempt,
                    panel.starterFixedRate or not panel.starterChance and not progress.rateEstimated)
            elseif not progress.collection and not collectionOnly then ui.tooltipLine(L("UI_ITEM_CHANCE_UNKNOWN")) end
        elseif hasStats then
            if item.rate then
                ui.tooltipLine(L("UI_CHANCE_VALUE", ui.probabilityText(1 / item.rate, item.rate == 1)), 1, 1, 1)
            else ui.tooltipLine(L("UI_ITEM_CHANCE_UNKNOWN")) end
        end
        local reward = atlas.guaranteedRewards and atlas.guaranteedRewards[panel.mount.id]
        local raidLoot = panel.raidLoot
        local seen, separated = {}, false
        local function instruction(text)
            if text and text:find("{%a+:%d+") then text = atlas.sourceGuideText(panel.mount, text) end
            text = ui.extraCardText(panel, text, seen)
            if not text then return end
            if not separated then ui.tooltipLine(" "); separated = true end
            ui.tooltipSourceText(text, ui.gold)
        end
        if not chainStarter then
            instruction(atlas.sourcePointCondition(reward))
        end
        if not chainStarter or panel.mount.note ~= panel.chainGrant.condition then
            instruction(panel.mount.note)
        end
        instruction(panel.sourceView and panel.sourceView.conditions and atlas.displaySourceText(panel.sourceView.conditions))
        instruction(raidLoot and atlas.raidLootGuaranteeCondition(raidLoot))
        local guide = panel.routeGuide
        instruction(guideText(guide and (itemStarter and guide.starter or guide.quest or guide)))
    end
    -- Retail can rebuild native item lines asynchronously; append context on
    -- each rebuild, restricted to this card's tooltip rather than all items.
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
        if tooltip == GameTooltip and tooltip:IsOwned(itemAnchor) and itemAnchor:IsVisible() and panel.item then
            appendItemContext()
        end
    end)
    local function showItemBox(target)
        local item = panel.item
        if not item or target.overLink then return end
        itemAnchor.hoveredPart = target
        if item.item then
            showItemTooltip(itemAnchor, item.item, item.name, nil, appendItemContext, item.quality)
        else
            ui.setTooltipOwner(itemAnchor)
            ui.tooltipTitle(item.name)
            appendItemContext()
            ui.showTooltip(itemAnchor)
        end
    end
    local function leaveItem(target)
        if itemAnchor.hoveredPart == target then
            itemAnchor.hoveredPart = nil
            hideTooltip(itemAnchor)
        end
        target.overLink = nil
    end
    local function clickItem(self, button)
        if self.overLink or button ~= "LeftButton" or not panel.item or not panel.item.item then return end
        atlas.cancelPendingLink(itemAnchor)
        if IsModifiedClick and IsModifiedClick("DRESSUP") then
            local mount = atlas.itemPreviewMount(panel.item.item)
            if mount then atlas.previewMount(mount) end
        elseif IsShiftKeyDown() then atlas.linkItem(panel.item.item, itemAnchor) end
    end
    for _, target in ipairs({ iconTarget, itemHeading, nameTarget }) do
        target:EnableMouse(true)
        target:SetScript("OnEnter", showItemBox)
        target:HookScript("OnLeave", leaveItem)
        target:HookScript("OnHide", leaveItem)
        target:SetScript("OnMouseUp", clickItem)
        atlas.bindMountPreviewCursor(target, function()
            return not target.overLink and panel.item and atlas.itemPreviewMount(panel.item.item)
        end)
    end
    itemHeading:SetScript("OnHyperlinkEnter", function(self, ...)
        leaveItem(self)
        self.overLink = true
        atlas.refreshMountPreviewCursor(self)
        journal:GetScript("OnHyperlinkEnter")(self, ...)
    end)
    itemHeading:SetScript("OnHyperlinkLeave", function(self)
        hideTooltip(self)
        self.overLink = nil
        atlas.refreshMountPreviewCursor(self)
        if self:IsVisible() and self:IsMouseOver() then showItemBox(self) end
    end)
    local sourceEmblem = card:CreateTexture(nil, "BACKGROUND", nil, 3)
    local journalEmblem = journal:CreateTexture(nil, "BACKGROUND", nil, 3)
    local function hideFactionBackgrounds()
        sourceEmblem:Hide()
        journalEmblem:Hide()
    end
    local factionAtlasNames = {
        Alliance = "MountJournalIcons-Alliance", Horde = "MountJournalIcons-Horde",
        ["Альянс"] = "MountJournalIcons-Alliance", ["Орда"] = "MountJournalIcons-Horde",
    }
    local function resolveFactionAtlas(mount, loc, vendor, view)
        local route = view and factionAtlasNames[view.faction]
        if vendor then
            local side = (loc and factionAtlasNames[loc.faction]) or factionAtlasNames[vendor.faction] or route
            if side then return side end
        end
        local point = factionAtlasNames[atlas.sourcePointFaction(loc)]
        local quest = panel.directQuestReward and factionAtlasNames[atlas.questRewardFaction(mount)]
        if point or route or quest or (loc and loc.npc and not vendor) then return point or route or quest end
        if factionAtlasNames[mount.faction] then return factionAtlasNames[mount.faction] end
        local _, _, _, _, _, _, _, restricted, faction = C_MountJournal.GetMountInfoByID(mount.id)
        if restricted and faction == 0 then return factionAtlasNames.Horde end
        if restricted and faction == 1 then return factionAtlasNames.Alliance end
    end
    local function placeFactionEmblem(texture, owner, name, aspect, right, top, height, widthLimit)
        local emblemHeight = math.min(height - 8, widthLimit / aspect)
        local emblemWidth = emblemHeight * aspect
        texture:SetAtlas(name, false)
        texture:ClearAllPoints()
        ui.place(texture, owner, right - emblemWidth, top + (height - emblemHeight) / 2, emblemWidth, emblemHeight)
        texture:Show()
        return emblemWidth
    end

    local sourcePager = ui.place(CreateFrame("Frame", nil, journal), journal, 546, 7, 108, 24)
    sourcePager:SetFrameLevel(journalContent:GetFrameLevel() + 2)
    local pageNumber = ui.text(sourcePager, 29, 0, 50, 24, 12, "", ui.muted)
    pageNumber:SetJustifyH("CENTER")
    local function turnPage(delta)
        if panel.sourcePageCount > 1 then
            panel.sourcePage = (panel.sourcePage - 1 + delta) % panel.sourcePageCount + 1
        else return end
        panel:update(panel.mount, panel.location, panel.vendor, panel.sourceView)
        if panel.refreshLayout then panel:refreshLayout() end
    end
    pagerArrow(sourcePager, 0, 25, 24, -1, turnPage)
    pagerArrow(sourcePager, 83, 25, 24, 1, turnPage)
    sourcePager:Hide()

    function panel:deduplicatePlace(body)
        if body == "" then return body end
        local place = self.activeSummaryPlace
        local view, point = self.sourceMapView, self.summaryPoint
        local mapID = place and atlas.sourceMapID(place, point, view)
        body = ui.deduplicateSourceFields(body, place, self.visibleCovenant, self.addressSource, mapID)
        if not mapID or body == "" then return body end
        local lines, removed = {}, false
        for line in (body .. "\n"):gmatch("(.-)\n") do
            local name = ui.singleSourcePlace(line)
            if name and atlas.sourceMapID(name, point, view) == mapID then removed = true
            else lines[#lines + 1] = line end
        end
        return removed and table.concat(lines, "\n"):match("^%s*(.-)%s*$") or body
    end

    function panel:update(mount, loc, vendor, sourceView)
        self.periodicDone, self.periodicTotal, self.directQuestSteps = nil, nil, nil
        if self.progressChoice then
            if atlas.periodicQuestChains[mount.id] then
                self.periodicDone, self.periodicTotal = atlas.periodicQuestProgress(mount, self.progressChoice)
            else
                self.directQuestSteps = atlas.questRewardProgressSteps(self.directQuestReward)
                self.periodicDone, self.periodicTotal = atlas.questRewardChainProgress(self.directQuestReward, self.directQuestSteps)
            end
        end
        if self.mount ~= mount then self.sourcePage = 1 end
        local vendorKey = vendor and table.concat({ vendor.name or "", vendor.place or "", vendor.conditions or "", vendor.faction or "" }, "\001")
        local sourceKey = sourceView and table.concat({ sourceView.boss or "", sourceView.place or "",
            sourceView.decoratedSource or sourceView.journalSourceRaw or "", sourceView.conditions or "", sourceView.faction or "" }, "\001")
        local locationCondition = atlas.sourcePointCondition(loc)
        local locationKey = loc and table.concat({ loc.map or "", loc.npc or "", loc.boss or "", loc.place or "",
            loc.x or "", loc.y or "", locationCondition or "", loc.faction or "" }, "\001")
        if self.vendorKey ~= vendorKey or self.sourceKey ~= sourceKey then self.sourcePage = 1 end
        local changed = self.mount ~= mount or self.locationKey ~= locationKey or self.vendorKey ~= vendorKey or self.sourceKey ~= sourceKey
            or self.lastSourcePage ~= self.sourcePage
        if changed then
            local owner = GameTooltip:GetOwner()
            if owner and owner.hoveredAchievement then hideTooltip(owner) end
            self.achievementRefresh = nil
            hideTooltip(journal)
            hideTooltip(journalContent)
            hideTooltip(itemAnchor)
            -- Hide the previous source before resolving the next one. A failed
            -- data lookup must not leave an old achievement over a new vendor.
            journal:Hide()
            itemBox:Hide()
            hideFactionBackgrounds()
        end
        local previousItem = self.item and self.item.item
        self.mount, self.item, self.location, self.vendor, self.vendorKey = mount, nil, loc, vendor, vendorKey
        self.sourceView = sourceView
        self.locationKey = locationKey
        self.sourceText, self.sourceHasAchievement = nil, false
        self.routeGuide = atlas.questRouteGuide(mount, self.progressChoice)
        self.sourceKey = sourceKey
        self.lastSourcePage = self.sourcePage
        self.covenants = atlas.mountCovenantRequirements and atlas.mountCovenantRequirements(sourceView or mount) or {}
        local requirements = self.sourceRequirements
        local condition = atlas.sourcePointCondition(requirements)
        local note = atlas.acquisitionNote(mount, self.progressChoice)
        if note and note.condition then condition = atlas.sourcePointCondition(note) end
        local contextOnly = sourceView and sourceView.contextOnly
        local route = self.sourceClassification
        local raidLoot = atlas.raidLootReward and atlas.raidLootReward(mount)
        if raidLoot and raidLoot.groupRate and not atlas.raidLootGuaranteeForSource(mount,
            { view = sourceView, classification = route, vendor = vendor }) then raidLoot = nil end
        self.raidLoot = raidLoot
        local ownReward = not contextOnly and not (sourceView and (sourceView.tradingPost or sourceView.separateReward))
        local choice = self.progressChoice
        local barter = vendor and vendor.redemption == "barter" and atlas.sourceGuaranteedReward(mount, choice)
        local questView = sourceView or mount
        local questItem = not vendor and not self.interaction and ownReward and atlas.questRewardItem(mount, self.directQuestReward,
            questView.decoratedSource or questView.journalSourceOverride or questView.journalSourceRaw or questView.journalSource)
        local loot = not vendor and not self.interaction and ownReward and atlas.lootItems[mount.id]
        if self.directQuestReward and loot and (not loot.basis or loot.basis == "drop" or loot.basis == "teaching") then loot = nil end
        local rewardItem = choice and (choice.factionGift or choice.quantumCourser) or requirements and requirements.reward
            or barter and barter.reward or loot or questItem
        if choice and choice.islandExpedition and rewardItem and rewardItem.basis == "open" then
            rewardItem = atlas.rewardItem(mount, loc, true)
        end
        local progress
        if not self.interaction and not mount.availability and not (sourceView and sourceView.trackingCompatible == false) then
            if ownReward and not self.collected then progress = atlas.cardCollectionProgress(mount, choice, route) end
            if not progress and not vendor and atlas.itemAttemptProgress then progress = atlas.itemAttemptProgress(mount) end
        end
        local missingRewardItem = not rewardItem or (not rewardItem.item and (not rewardItem.basis or rewardItem.basis == "drop"))
        local displayItem = not self.interaction and ownReward and missingRewardItem and not (progress and progress.item) and not vendor
            and not self.directQuestReward
            and atlas.rewardItem and atlas.rewardItem(mount, loc,
                not mount.availability and (mount.kind == "Квест" or mount.covenantSourceOnly))
        if displayItem or rewardItem then
            self.item = {}
            for key, value in pairs(displayItem or {}) do self.item[key] = value end
            for key, value in pairs(rewardItem or {}) do self.item[key] = value end
        end
        self.itemProgress = progress
        if progress and progress.item then
            -- This box describes the tracked reagent/container stage; the
            -- reward's own odds and item metadata stay separate for the main card.
            local item = {}
            for key, value in pairs(rewardItem or {}) do item[key] = value end
            item.item = progress.item
            item.required = progress.required or (rewardItem and rewardItem.item == progress.item and rewardItem.required) or nil
            item.name = progress.name or (rewardItem and rewardItem.item == progress.item and rewardItem.name)
            item.englishName = progress.englishName or (rewardItem and rewardItem.item == progress.item and rewardItem.englishName) or nil
            item.rate = progress.perAttempt and progress.perAttempt > 0 and 1 / progress.perAttempt or nil
            if progress.collection then item.basis = "ingredient" end
            -- A container roll can be tracked separately from the egg that drops.
            if item.basis == "open" and rewardItem.item ~= progress.item then
                local held = atlas.heldItemNotes[progress.item]
                if held and held.ready and held.ready.item == rewardItem.item then item.basis = "egg" end
            end
            self.item = item
        end
        local starterID = self.questChain and self.questChain.starter or self.directQuestReward and self.directQuestReward.starter
        local stage = starterID and atlas.attemptStages[mount.id]
        local starter = stage and stage.item
        if starter and starter.item == starterID and (not self.item or self.item.item ~= starter.item) then
            self.item = { item = starter.item, name = starter.name, englishName = starter.englishName }
        end
        self.starterChance, self.starterRateEstimated, self.starterFixedRate = nil, false, false
        if self.finalQuest then
            self.starterChance, self.starterRateEstimated, self.starterFixedRate = ui.starterLootChance(
                starter or (stage and stage.reward), self.finalQuest.starter)
        end
        local sourceItem = self.item
        local egg = sourceItem and atlas.heldItemNotes[sourceItem.item]
        if egg and not (egg.ready or egg.incubating) then egg = nil end
        local rowItem, held = heldBag:update(self, sourceItem, egg)
        if egg then self.item = ui.eggItemForRow(sourceItem, egg, held) end
        if previousItem ~= (self.item and self.item.item) then hideTooltip(itemAnchor) end
        if self.item and self.item.item then
            local item = self.item
            local cachedName, _, quality = atlas.sourceItemInfo(item.item)
            item.name = atlas.itemDisplayName(item, cachedName) or atlas.itemReferenceName(item.item)
            item.quality = quality or item.quality
        end
        self.containerItem = not vendor and not mount.availability and ownReward and sourceItem and sourceItem.name
            and (sourceItem.basis == "open" or sourceItem.basis == "cage") and sourceItem or nil
        local compact = not self.interaction and (not self.structured or vendor ~= nil)
        local factionAtlas = resolveFactionAtlas(mount, self.factionPoint or loc, vendor, sourceView)
        local factionInfo = factionAtlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(factionAtlas)
        local factionAspect = factionInfo and (factionInfo.width or 0) > 0 and (factionInfo.height or 0) > 0
            and factionInfo.width / factionInfo.height or 1
        local inlineFaction = factionAtlas and not self.structured and compact and not vendor
        self.sourceInset = 0
        hideFactionBackgrounds()
        local row = self.sourceRow
        if factionAtlas and self.structured then
            local width = placeFactionEmblem(sourceEmblem, card, factionAtlas, factionAspect,
                row.sourceRight or 307, row.heading - 2, row.bottom - row.heading, 84)
            self.sourceInset = width + 14
        end
        local sourceMount = vendor and { id = mount.id, spell = mount.spell, faction = vendor.faction,
            journalSourceRaw = vendor.cardConditions or vendor.conditions or "", vendorName = vendor.name,
            vendorPriceResolved = vendor.priceResolved } or sourceView or mount
        local sourcePages = compact and not vendor and atlas.covenantSourcePages(sourceMount)
        self.sourcePageCount = sourcePages and #sourcePages or 0
        local hasPager = self.sourcePageCount > 1
        local rightInset = 15
        if sourcePages then
            self.sourcePage = math.max(1, math.min(self.sourcePage or 1, #sourcePages))
            sourceMount = { id = mount.id, journalSourceRaw = sourcePages[self.sourcePage] }
            self.covenants = atlas.mountCovenantRequirements({ journalSourceRaw = sourceMount.journalSourceRaw })
            pageNumber:SetText(self.sourcePage .. " / " .. #sourcePages)
        end
        local campaignDone, campaignTotal
        if condition then
            self.sourceText = atlas.sourceInlineLinks(condition)
        else
            local body = sourceMount.decoratedSource
            if not body then body, campaignDone, campaignTotal = atlas.decorateSource(sourceMount) end
            self.sourceText = atlas.sourceWithoutDifficulty(mount, body)
        end
        self.activeSummaryPlace = sourcePages and ui.singleSourcePlace(self.sourceText) or self.summaryPlace
        if self.setSummaryPlace then self.setSummaryPlace(self.activeSummaryPlace) end
        local item = self.item
        local hasItem = (not vendor or barter or progress and progress.collection) and item and item.name ~= nil
        local craftedItem = route and route.key == "profession" and atlas.craftedMountItem(mount)
        self.visibleCovenant = nil
        if hasItem then
            local label = L((requirements or questItem and item.item == questItem.item) and "SOURCE_REWARD"
                or ({ ingredient="UI_COLLECT", egg="UI_OBTAIN_AND_WAIT_FOR_HATCH", open="UI_OPEN", cage="UI_OPEN",
                teaching="UI_MOUNT_ITEM", purchase="UI_PURCHASE" })[item.basis] or route and route.key ~= "loot" and "SOURCE_REWARD" or "UI_LOOT")
            if raidLoot then
                label = raidLoot.quantity == 1 and L("UI_RAID_LOOT_SINGLE") or L("UI_RAID_LOOT_COUNT", raidLoot.quantity)
            end
            if craftedItem then label = L(item.item == craftedItem and "SOURCE_RECIPE_OUTPUT" or "UI_COLLECT") end
            if starterID and item.item == starterID then
                label = L("SOURCE_QUESTLINE_STARTER_ITEM")
            elseif mount.quest then
                local reward = atlas.guaranteedRewards and atlas.guaranteedRewards[mount.id]
                label = reward and reward.reagent and reward.reagent.completionQuest and L("UI_QUEST")
                    or L("UI_STARTS_QUEST", mount.quest)
            end
            local sigils = {}
            for _, covenant in ipairs(self.covenants) do sigils[#sigils + 1] = "|T" .. covenant.texture .. ":16:16:0:0|t" end
            local badges = table.concat(sigils, " ")
            local covenant
            local rawCondition = loc and type(loc.englishCondition) == "string" and loc.englishCondition ~= ""
                and loc.englishCondition or locationCondition
            if locationCondition and not rawCondition:find("Альянс") and not rawCondition:find("Орда")
                and not rawCondition:find("Alliance") and not rawCondition:find("Horde") then
                label = label .. " · " .. (badges ~= "" and (badges .. " ") or "") .. atlas.displaySourceText(locationCondition)
                if #self.covenants == 1 and atlas.displayName(locationCondition) == atlas.displayName(self.covenants[1].name) then
                    covenant = self.covenants[1]
                end
            elseif badges ~= "" then
                label = label .. " · " .. badges
                if #self.covenants == 1 then
                    covenant = self.covenants[1]
                    label = label .. " " .. atlas.displayName(covenant.name)
                end
            end
            local headingWidth = ui.showItemAttemptProgress(progress, self.collected, egg) and 286 or width - 74
            heading:SetText(atlas.cardItemIcons(label))
            local labelWidth = heading:GetUnboundedStringWidth()
            itemHeading:SetWidth(math.max(1, math.min(headingWidth, math.ceil(labelWidth) + 2)))
            if covenant and labelWidth <= headingWidth then self.visibleCovenant = covenant end
            updateItemName()
        end
        if route and route.state == "historical" then
            if mount.availability and mount.availability.unique then
                self.sourceText = ""
            else
                self.sourceText = ui.historicalSourceBody(mount, self.sourceText)
                if self.sourceText == "" and mount.unavailable then self.sourceText = L("SOURCE_NO_LONGER_OBTAINABLE") end
            end
        elseif not vendor then
            self.sourceText = ui.compactSourceBody(self.sourceText, route)
        end
        if self.sourceText == "" and not self.collected and mount.unknownSourceNote then
            self.sourceText = mount.unknownSourceNote
        end
        if hasItem then
            self.sourceText = ui.withoutDisplayedItem(self.sourceText, sourceItem)
            if sourceItem.item ~= item.item then self.sourceText = ui.withoutDisplayedItem(self.sourceText, item) end
        end
        if self.containerItem or progress and progress.questItemGoal then
            local reward = atlas.rewardItem and atlas.rewardItem(mount, loc, true)
            if reward and reward.item ~= sourceItem.item and not self.sourceText:find("|Hitem:" .. reward.item .. "%D") then
                local name = atlas.dataName(reward) or atlas.itemReferenceName(reward.item)
                local link = atlas.sourceItemReference(reward.item, name)
                local prefix = self.sourceText ~= "" and (self.sourceText .. "\n") or ""
                self.sourceText = prefix .. L("SOURCE_REWARD") .. ": " .. link
            end
        end
        if self.questChain and self.chainGrant then
            self.sourceText = ui.withoutChainQuest(self.sourceText, self.questChain)
            if self.questChain.stageTitle then
                self.sourceText = ui.addRouteText(ui.questChainSummary(self.questChain), self.sourceText)
            end
        elseif self.routeRequirement then
            self.sourceText = ui.addRouteText(self.sourceText, self.routeRequirement)
        end
        self.sourceText = ui.withQuestRewards(self.sourceText, self.directQuestReward)
        if self.structured and self.sourcePresentation then
            local presentation = self.sourcePresentation
            self.sourceText = ui.structuredLootBody(self.sourceText, presentation.target, presentation.place, presentation.points,
                route and route.subtype == "Рарка")
        end
        local encounterNote = loc and route and route.key == "loot" and atlas.rareEncounterNotes[loc.npc]
            or atlas.zoneDropNote(mount, self.progressChoice)
        if encounterNote then
            self.sourceText = ui.addRouteText(self.sourceText, atlas.getLocale() == "enUS" and encounterNote.englishText or encounterNote.text)
        end
        -- Links in a note can point to individual criteria of the journal achievement.
        local achievementSource = note and self.sourceText
        self.sourceText = ui.addRouteText(self.sourceText, atlas.acquisitionNoteText(mount, self.progressChoice))
        if craftedItem then
            local reagents = atlas.mountCraftReagentText(craftedItem)
            if reagents then self.sourceText = ui.addRouteText(self.sourceText, reagents) end
        end
        local stockNote = route and (route.stock == "outOfRotation" and "SOURCE_OUT_OF_ROTATION"
            or route.stock == "unknown" and "SOURCE_CHECK_TRADING_POST")
        if stockNote then self.sourceText = self.sourceText ~= "" and self.sourceText .. "\n" .. L(stockNote) or L(stockNote) end
        self.sourceText = self:deduplicatePlace(self.sourceText)
        local upgrade = ui.sanctumProgressLine(mount, self.progressChoice)
        if upgrade then self.sourceText = ui.addRouteText(upgrade, self.sourceText) end
        if self.sourceText:find("{%a+:%d+") then
            self.sourceText = atlas.sourceGuideText(mount, self.sourceText, encounterNote and encounterNote.points)
        end
        if self.sourceText == "" then condition = nil end
        for line in (self.sourceText .. "\n"):gmatch("(.-)\n") do
            local label = line:match("^%s*([^:]+):")
            if line:find("|Hachievement:", 1, true) or label == "Великий подвиг" or label == "Feats of Strength"
                or label == "Достижение" or label == "Achievement" or label == L("SOURCE_FEATS_OF_STRENGTH")
                or label == L("UI_ACHIEVEMENT") then
                self.sourceHasAchievement = true
                break
            end
        end
        local achievementID
        if route and route.key == "achievement" then
            for id in (achievementSource or self.sourceText):gmatch("|Hachievement:(%d+)") do
                if achievementID and achievementID ~= id then achievementID = nil; break end
                achievementID = id
            end
        end
        self.achievementID = tonumber(achievementID)
        local completed, total, achievementReady
        if self.achievementID then
            completed, total, achievementReady = atlas.achievementProgress(self.achievementID)
        elseif campaignTotal then
            completed, total = campaignDone, campaignTotal
        elseif not self.finalQuest then
            completed, total = self.periodicDone, self.periodicTotal
        end
        local mountGuide = note and atlas.sourceMountGuide(mount, self.progressChoice)
        self.questRoutes = self.sourceQuest and mountGuide and mountGuide.questRoutes
        self.directQuestGuide = atlas.periodicProgressGuide(mount, self.progressChoice)
            or atlas.questProgressGuide(mount, self.directQuestReward)
        progressBar.collectionGuide = mountGuide and mountGuide.collection and mountGuide or nil
        progressBar.guide = not progressBar.collectionGuide and not self.achievementID and not self.finalQuest and self.directQuestGuide or nil
        if progressBar.collectionGuide then
            completed, total = atlas.guideCollectionProgress(mountGuide)
        end
        if self.questRoutes then
            self.routeDone, self.routeTotal, self.routeBranch, self.routeToy = atlas.guideRouteProgress(self.questRoutes)
            self.sourceQuest = self.questRoutes.branches[self.routeBranch].rewardQuest
        end
        if progressBar.guide and not total then
            total = #progressBar.guide.sections
        end
        local progressChain = not progressBar.collectionGuide and not self.achievementID and self.questChain or nil
        local showProgress = progressBar:update(completed, total, progressChain, self.chainGrant, campaignTotal ~= nil)
        local sourceY = row.bottom
        journal:ClearAllPoints()
        journal:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -sourceY)
        local content = self.sourceText:match("^%s*(.-)%s*$")
        content = atlas.cardItemIcons(atlas.sourceItemLinks(ui.unavailableText(content)))
        local badgeLines
        content, badgeLines = ui.heldContainerLines(content, atlas.heldSourceContainers(mount, choice, rowItem))
        -- Size square icons like the price icons before wrapping and measuring the card.
        content = ui.scaleInlineIcons(content)
        atlas.trackCardItemLinks(content)
        if journalText.atlasRawText ~= content then
            local owner = GameTooltip:GetOwner()
            if (owner == journal or owner == journalContent) and owner.hoveredAchievement
                and not content:find("|Hachievement:" .. owner.hoveredAchievement .. "|", 1, true) then hideTooltip(owner) end
        end
        local inlinePager = hasPager and not condition
        local textY = condition and 26 or 7
        local bottomPadding = 7
        local itemSpace = hasItem and 55 or 0
        local availableHeight = self.bodyEnd - sourceY - textY - bottomPadding - itemSpace - (self.questRoutes and 20 or 0)
        local compactVendor = vendor and not (choice and choice.islandSalvage)
        local maxHeight = math.min(compactVendor and 92 or (hasItem or contextOnly) and 96 or 155, math.max(18, availableHeight))
        local textLeft = 16
        local emblemWidth, emblemRight
        ui.setFont(journalText, condition and 13 or vendor and 14 or 15)
        ui.setFont(separatorMeasure, condition and 13 or vendor and 14 or 15)
        journalText:SetHeight(0)
        if inlineFaction then
            journalText:SetWidth(width - textLeft - 21)
            journalText:SetText(content)
            local bodyHeight = math.min(maxHeight, math.max(18, math.ceil(journalText:GetStringHeight())))
            emblemWidth = math.min(showProgress and 42 or 144, (textY + bodyHeight + bottomPadding - 8) * factionAspect)
            emblemRight = showProgress and progressLeft - 21 or width - rightInset - 8
            rightInset = rightInset + emblemWidth + 16
        end
        sourcePager:SetShown(hasPager)
        sourcePager:ClearAllPoints()
        sourcePager:SetPoint("TOPRIGHT", journal, "TOPRIGHT", -rightInset, -7)
        journalHeading:SetShown(condition ~= nil)
        journalIcon:SetShown(condition ~= nil)
        journalHeading:SetText("SOURCE_REQUIRES")
        journalHeading:SetTextColor(unpack(vendor and ui.muted or ui.gold))
        ui.setIcon(journalIcon, "Scroll")
        journalIcon:ClearAllPoints()
        ui.place(journalIcon, journal, 16, 7, 18, 18)
        journalHeading:ClearAllPoints()
        ui.place(journalHeading, journal, 42, 7, 610, 18)
        local textWidth = emblemRight and (emblemRight - emblemWidth - 8 - textLeft) or width - 2 * textLeft
        if showProgress then textWidth = math.min(textWidth, width - 220) end
        if inlinePager then textWidth = math.min(textWidth, width - rightInset - 120 - textLeft) end
        journal:SetWidth(width)
        journalHeading:SetWidth(math.max(1, textWidth - (hasPager and 116 or 0)))
        local badgeGutter = badgeLines and 26 or 0
        journalText:ClearAllPoints()
        journalText:SetPoint("TOPLEFT", journalContent, "TOPLEFT", badgeGutter, 0)
        journalText:SetWidth(textWidth - badgeGutter)
        journalText:SetText(content)
        journalScroll:ClearAllPoints()
        journalScroll:SetWidth(textWidth)
        journalContent:SetWidth(textWidth)
        separatorMeasure:SetWidth(textWidth - badgeGutter)
        local shownBadges = 0
        if badgeLines then
            local _, fontSize = journalText:GetFont()
            local scale = math.min(.7, fontSize / 34)
            local lineNumber = 0
            for start in (content .. "\n"):gmatch("()[^\n]*\n") do
                lineNumber = lineNumber + 1
                local container = badgeLines[lineNumber]
                if container then
                    local above = 0
                    if start > 1 then
                        separatorMeasure:SetText(content:sub(1, start - 2))
                        above = separatorMeasure:GetStringHeight()
                    end
                    shownBadges = shownBadges + 1
                    local badge = containerBadges[shownBadges] or ui.heldItemBadge(journalContent, bags)
                    containerBadges[shownBadges] = badge
                    badge:setItem(mount, container)
                    badge:SetScale(scale)
                    badge:SetPoint("TOPLEFT", journalContent, "TOPLEFT", 0, -above / scale)
                end
            end
        end
        for i = shownBadges + 1, #containerBadges do containerBadges[i]:Hide() end
        -- Allow for glyph descenders and the shadow below inline links and icons.
        local measured = math.max(18, math.ceil(journalText:GetStringHeight())) + 4
        journalText:SetHeight(measured)
        local collected = self.collected
        local visibleHeight = math.min(measured, maxHeight)
        local height = math.max(textY + visibleHeight + bottomPadding, showProgress and 43 or hasPager and 31 or 0)
        if not condition then textY = math.floor((height - visibleHeight) / 2) end
        journalScroll:SetPoint("TOPLEFT", journal, "TOPLEFT", textLeft, -textY)
        journalContent:SetHeight(measured)
        journalScroll:SetHeight(visibleHeight)
        panel.sourceTruncated = measured > visibleHeight
        panel.sourceRange = math.max(0, measured - visibleHeight)
        sourceSlider:ClearAllPoints()
        ui.place(sourceSlider, journal, (inlinePager or showProgress) and textLeft + textWidth + 2 or width - 17,
            textY, 10, visibleHeight)
        sourceSlider:SetMinMaxValues(0, panel.sourceRange)
        sourceThumb:SetHeight(math.max(15, math.min(28, visibleHeight * visibleHeight / measured)))
        sourceSlider:SetShown(panel.sourceRange > 0)
        sourceSlider:SetValue(changed and 0 or math.min(journalScroll:GetVerticalScroll(), panel.sourceRange))
        journal:SetHeight(height)
        if inlineFaction then
            placeFactionEmblem(journalEmblem, journal, factionAtlas, factionAspect, emblemRight, 0,
                showProgress and math.min(height, 47) or height, emblemWidth)
        end
        local separatorCount = 0
        if mount.kind == "Торговец" and not vendor then
            local text = journalText:GetText()
            for at in text:gmatch("()\n%s*\n") do
                separatorMeasure:SetText(text:sub(1, at - 1))
                separatorCount = separatorCount + 1
                local texture = vendorSeparators[separatorCount]
                if not texture then
                    texture = journalContent:CreateTexture(nil, "BACKGROUND")
                    texture:SetColorTexture(unpack(ui.rule))
                    texture:SetAlpha(.5)
                    vendorSeparators[separatorCount] = texture
                end
                texture:ClearAllPoints()
                ui.place(texture, journalContent, 0, separatorMeasure:GetStringHeight() + 8, textWidth, 1)
                texture:Show()
            end
        end
        for i = separatorCount + 1, #vendorSeparators do vendorSeparators[i]:Hide() end
        itemBox:ClearAllPoints()
        local showJournal = content ~= "" or hasPager or showProgress
        local itemY = sourceY + (showJournal and height or 0)
        itemBox:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -itemY)
        local acquired = hasItem and progress and progress.acquired == true and not egg
        itemCheck:SetShown(acquired == true)
        local itemTextWidth = width - 74
        local showProgress = hasItem and ui.showItemAttemptProgress(progress, collected, egg)
        local collectionOnly = collectionWithoutChance(progress)
        local probability
        if showProgress and not collectionOnly then
            if self.starterChance then
                -- The summary shows the starter's drop rate. Its bar tracks the attempts, including zero.
                probability = progress.cumulative
            else
                probability = progress.attempts and progress.attempts > 0 and progress.cumulative or progress.perAttempt
            end
        end
        local collection = showProgress and progress.collected ~= nil and progress.required and progress.required > 0
        local showBar = showProgress and (probability ~= nil or collection)
        local itemHeight = showBar and 52 or 46
        itemBox:SetHeight(itemHeight)
        itemName:ClearAllPoints()
        local besideItem = rowItem and hasItem and rowItem == sourceItem.item
        ui.place(itemName, itemBox, 49, 20, itemTextWidth - (acquired and 30 or 0) - (besideItem and 42 or 0), 22)
        itemCheck:ClearAllPoints()
        ui.place(itemCheck, itemBox, width - 40, (itemHeight - 20) / 2, 20, 20)
        itemAttempts:SetShown(showProgress and (not collectionOnly and progress.attempts ~= nil or probability ~= nil
            or collection or progress.actionGoal ~= nil))
        itemChanceHelp.hasAttempts = showProgress and atlas.canShareItemAttempts(progress)
        itemChanceHelp.showChance = showProgress and not collection and progress.cumulative ~= nil
            and progress.perAttempt ~= nil and progress.perAttempt < 1
        itemTrack:SetShown(showBar)
        itemFill:SetShown(showBar and (collection and progress.collected > 0 or probability ~= nil and probability > 0))
        if showProgress then
            local guaranteed = progress.perAttempt == 1
            local count = not collectionOnly and progress.attempts ~= nil and L("UI_ATTEMPTS_VALUE",
                collection and ("|cffe6e9ed" .. progress.attempts .. "|r") or progress.attempts) or ""
            local value = collection and L("UI_AVAILABLE_COUNT",
                "|cffa1d1ba" .. progress.collected, progress.required .. "|r")
                or probability ~= nil and ui.probabilityText(probability, guaranteed) or ""
            if progress.actionGoal then
                count = L(progress.actionGoal.label, "|cffa1d1ba" .. (progress.collected or "—"), progress.required .. "|r")
                value = L("UI_BAG_STOCK", "|cffe6e9ed" .. (progress.held or "—") .. "|r")
            end
            itemAttempts:SetText(count .. (value ~= "" and ((count ~= "" and " · " or "") .. value) or ""))
            itemChanceHelp:SetWidth(math.min(302, math.ceil(itemAttempts:GetUnboundedStringWidth()) + 8))
            itemAttempts:SetTextColor(unpack(ui.muted))
            if showBar then
                local fill = collection and math.min(1, progress.collected / progress.required) or probability
                local color = collection and ui.mint or ui.muted
                if not collection then
                    for _, tier in ipairs(ui.chances) do if probability * 100 <= tier.limit then color = tier.color; break end end
                end
                itemAttempts:SetTextColor(unpack(collection and ui.muted or color))
                itemFill:SetColorTexture(unpack(color))
                itemTrack:ClearAllPoints(); itemFill:ClearAllPoints()
                ui.place(itemTrack, itemBox, 49, 45, itemTextWidth, 3)
                itemFill:SetShown(fill > 0)
                ui.place(itemFill, itemBox, 49, 45,
                    math.max(.01, itemTextWidth * math.max(0, math.min((collection or guaranteed) and 1 or .9999, fill))), 3)
            end
        end
        itemChanceHelp:SetShown(itemChanceHelp.hasAttempts or itemChanceHelp.showChance)
        if itemChanceHelp:IsShown() and GameTooltip:IsShown() and GameTooltip:IsOwned(itemChanceHelp) then
            if itemChanceHelp:IsMouseOver() then showItemChance(itemChanceHelp) else hideTooltip(itemChanceHelp) end
        end
        -- Publish visibility only after the source, geometry and item state are
        -- complete. Native lookup errors remain visible to the error handler.
        journal:SetShown(showJournal)
        if not showJournal or not self.achievementID or achievementReady then
            self.achievementRefresh = nil
        elseif not self.achievementRefresh or self.achievementRefresh.id ~= self.achievementID then
            local request = { id = self.achievementID }
            self.achievementRefresh = request
            local function refresh()
                if self.achievementRefresh ~= request then return end
                if journal:IsVisible() then atlas.refreshSourceDetails()
                elseif atlas.refreshPendingCard then atlas.refreshPendingCard("achievement", request.id) end
            end
            C_Timer.After(.25, refresh)
            C_Timer.After(1, refresh)
        end
        sourceBodyRule:SetShown(showJournal and row.hasLine)
        itemBox.rule:SetShown(showJournal or row.hasLine)
        self.endsAt = itemY + (hasItem and itemHeight or 0)
        local nameWidth = math.min(itemName:GetUnboundedStringWidth(), itemName:GetWidth())
        local labelWidth = math.max(nameWidth, math.min(heading:GetUnboundedStringWidth(), heading:GetWidth()))
        nameTarget:SetWidth(math.max(1, math.ceil(nameWidth) + 2))
        itemAnchor:SetWidth(49 - 16 + math.ceil(labelWidth))
        itemBox:SetShown(hasItem)
        if besideItem then
            heldBag:SetPoint("LEFT", itemName, "LEFT", math.min(labelWidth, itemName:GetWidth()) + 8, 4)
        elseif rowItem and row.target then
            heldBag:SetPoint("LEFT", row.target, "RIGHT", 2, 0)
            self.sourceInset = self.sourceInset + 38
        else
            heldBag:Hide()
        end
        local hovered = itemAnchor.hoveredPart
        if hovered then
            atlas.refreshMountPreviewCursor(hovered)
            if not hovered:IsVisible() or not hovered:IsMouseOver() then leaveItem(hovered)
            elseif GameTooltip:IsOwned(itemAnchor) or not GameTooltip:IsShown() then showItemBox(hovered) end
        end
        return not vendor and rewardItem or nil
    end
    journal:HookScript("OnShow", function(self)
        self:RegisterEvent("ACHIEVEMENT_EARNED")
        self:RegisterEvent("CRITERIA_UPDATE")
    end)
    journal:HookScript("OnHide", function(self)
        self:UnregisterEvent("ACHIEVEMENT_EARNED")
        self:UnregisterEvent("CRITERIA_UPDATE")
    end)
    local criteriaRefreshPending
    journal:SetScript("OnEvent", function(_, event, achievementID)
        local owner = GameTooltip:GetOwner()
        local hovered = owner and owner.hoveredAchievement
        local anyCriteria = event == "CRITERIA_UPDATE"
        if criteriaRefreshPending or not (panel.achievementID and (anyCriteria or achievementID == panel.achievementID)
            or hovered and (anyCriteria or achievementID == hovered)) then return end
        local contextID, contextOwner = panel.achievementID, owner
        criteriaRefreshPending = true
        C_Timer.After(0, function()
            criteriaRefreshPending = nil
            if not journal:IsVisible() then return end
            if contextID and contextID == panel.achievementID then
                local wasShown = progressBar:IsShown()
                local completed, total, ready = atlas.achievementProgress(contextID)
                if ready then panel.achievementRefresh = nil end
                if progressBar:update(completed, total) ~= wasShown then atlas.refreshSourceDetails() end
            end
            if hovered and contextOwner.hoveredAchievement == hovered and GameTooltip:IsOwned(contextOwner)
                and GameTooltip:IsShown() and contextOwner:IsVisible() and contextOwner:IsMouseOver() then
                showAchievementTooltip(contextOwner, hovered, contextOwner.hoveredAchievementText)
            end
        end)
    end)
    atlas.refreshSourceDetails = function()
        if panel.mount and card:IsVisible() then
            panel:update(panel.mount, panel.location, panel.vendor, panel.sourceView)
            if panel.refreshLayout then panel:refreshLayout() end
            if panel.sourceClassification and panel.sourceClassification.key == "achievement" then
                panel:refreshReward()
            end
            local owner = GameTooltip:GetOwner()
            if owner and owner.hoveredAchievement and owner.achievementNeedsData and GameTooltip:IsShown() and owner:IsMouseOver() then
                showAchievementTooltip(owner, owner.hoveredAchievement, owner.hoveredAchievementText)
            end
        end
    end
    return panel
end
