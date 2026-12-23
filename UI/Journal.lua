local _, atlas = ...
local ui = atlas.ui
local L = atlas.L
local w, h = 1040, 596
local minimumWindowScale, maximumWindowScale = 75, 125
local frame = CreateFrame("Frame", "MountAtlasWindow", UIParent)
frame:SetSize(w, h)
frame:SetPoint("CENTER")
-- Share the ordinary window stack with the character panel and backpack.
frame:SetFrameStrata("MEDIUM")
frame:SetToplevel(true)
frame:SetClampedToScreen(false)
ui.captureWindowMouse(frame)
frame:SetMovable(true)
frame:RegisterForDrag("LeftButton")
function frame:stopWindowDrag()
    if not self.dragReleaseTicker then return end
    self.dragReleaseTicker:Cancel()
    self.dragReleaseTicker = nil
    self:UnregisterEvent("GLOBAL_MOUSE_UP")
    self:StopMovingOrSizing()
end
frame:SetScript("OnDragStart", function(self)
    if self.dragReleaseTicker then return end
    self:RegisterEvent("GLOBAL_MOUSE_UP")
    self:StartMoving()
    -- The OS can receive the release outside the game window.
    self.dragReleaseTicker = C_Timer.NewTicker(.05, function()
        if not IsMouseButtonDown("LeftButton") then self:stopWindowDrag() end
    end)
end)
frame:SetScript("OnDragStop", frame.stopWindowDrag)
frame:HookScript("OnHide", frame.stopWindowDrag)
frame:Hide()
do
    atlas.windowMovementTransparencyMax = 80
    local fadeDuration, eventMoving = .2, false
    local startAlpha, targetAlpha, elapsed
    local movementTicker, fadePercent

    local function transparency(value)
        if type(value) ~= "number" or value ~= value then return 50 end
        return math.max(0, math.min(atlas.windowMovementTransparencyMax, math.floor(value + .5)))
    end

    function atlas.windowMovementSettings()
        local saved = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
        if type(saved) ~= "table" then return false, transparency() end
        return saved.windowMovementFade == true, transparency(saved.windowMovementTransparency)
    end

    local function updateAlpha(self, delta)
        elapsed = math.min(1, elapsed + delta / fadeDuration)
        self:SetAlpha(startAlpha + (targetAlpha - startAlpha) * elapsed)
        if elapsed == 1 then self:SetScript("OnUpdate", nil) end
    end

    local function playerMoving()
        -- Skyriding can continue without movement keys or a new movement event.
        if C_PlayerInfo and C_PlayerInfo.GetGlidingInfo then
            local gliding = C_PlayerInfo.GetGlidingInfo()
            if not (issecretvalue and issecretvalue(gliding)) and gliding then return true end
        end
        local speed = GetUnitSpeed and GetUnitSpeed("player")
        if not (issecretvalue and issecretvalue(speed)) and type(speed) == "number" then
            return speed > 0
        end
        return eventMoving
    end

    local function updateMovement(instant)
        local alpha = 1
        if fadePercent > 0 and playerMoving() and not frame:IsMouseOver() then
            alpha = 1 - fadePercent / 100
        end
        if not instant and targetAlpha == alpha then return end
        targetAlpha = alpha
        local current = frame:GetAlpha()
        if instant or current == alpha then
            frame:SetScript("OnUpdate", nil)
            if current ~= alpha then frame:SetAlpha(alpha) end
        else
            startAlpha, elapsed = current, 0
            frame:SetScript("OnUpdate", updateAlpha)
        end
    end

    local function stopWatchingMovement()
        if movementTicker then movementTicker:Cancel() end
        movementTicker = nil
    end

    local function checkMovement()
        updateMovement(false)
    end

    function atlas.refreshWindowMovementAlpha(instant)
        if not frame:IsVisible() then return end
        local enabled, percent = atlas.windowMovementSettings()
        fadePercent = enabled and percent or 0
        if fadePercent == 0 then
            stopWatchingMovement()
        elseif not movementTicker then
            movementTicker = C_Timer.NewTicker(.08, checkMovement)
        end
        updateMovement(instant)
    end

    function atlas.setWindowMovementTransparency(value)
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
        MountAtlasAccountDB.settings.windowMovementTransparency = transparency(value)
        atlas.refreshWindowMovementAlpha()
    end

    local events = CreateFrame("Frame")
    events:RegisterEvent("PLAYER_STARTED_MOVING")
    events:RegisterEvent("PLAYER_STOPPED_MOVING")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:SetScript("OnEvent", function(_, event)
        eventMoving = event == "PLAYER_STARTED_MOVING"
        if movementTicker then checkMovement() end
    end)
    frame:HookScript("OnShow", function() atlas.refreshWindowMovementAlpha(true) end)
    frame:HookScript("OnHide", function(self)
        stopWatchingMovement()
        self:SetScript("OnUpdate", nil)
        self:SetAlpha(1)
    end)
end
ui.journalWindowBackground(frame)
ui.windowBorder(frame, w, h, .76)
local footerRules = {}
do
    local faded = CreateColor(.59, .46, .25, 0)
    local bronze = CreateColor(.59, .46, .25, .48)
    local middle = CreateColor(.37, .43, .44, .46)
    local stops = { { 16, faded }, { 186, bronze }, { w / 2, middle }, { w - 186, bronze }, { w - 16, faded } }
    local footer = ui.place(CreateFrame("Frame", nil, frame), frame, 0, 567, w, 29)
    -- Keep the rule above the page, card, and collection ribbon levels.
    footer:SetFrameLevel(frame:GetFrameLevel() + 4)
    for _, parent in ipairs({ frame, footer }) do
        for i = 2, #stops do
            local from, to = stops[i - 1], stops[i]
            local line = ui.fill(parent, from[1], parent == footer and 0 or 68, to[1] - from[1], 1, { 1, 1, 1 })
            line:SetDrawLayer("BORDER")
            line:SetGradient("HORIZONTAL", from[2], to[2])
            if parent == footer then footerRules[#footerRules + 1] = line end
        end
    end
end
local guide = ui.text(frame, 74, 8, 325, 16, 10, "UI_FIELD_GUIDE_HEADING", ui.gold)
guide:SetMaxLines(1)
local shared
guide.title = ui.text(frame, 74, 24, 310, 33, 26, "UI_ADDON_NAME", ui.gold)
local collectionBadge = CreateFrame("Button", nil, frame)
collectionBadge:SetPoint("TOP", frame, "TOP", 0, -4)
collectionBadge:SetSize(170, 63)
do
    local function sprite(parent, x, y, width, height, u, v, sw, sh, layer)
        local texture = ui.place(parent:CreateTexture(nil, "ARTWORK", nil, layer or 0), parent, x, y, width, height)
        texture:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\CollectionHeader.tga")
        texture:SetTexCoord(u / 512, (u + sw) / 512, v / 64, (v + sh) / 64)
        return texture
    end
    local count = ui.text(collectionBadge, 0, 0, 170, 26, 23, "", { 1, .78, .32 })
    count:SetJustifyH("CENTER")
    count:SetMaxLines(1)
    count:SetWordWrap(false)
    local label = ui.text(collectionBadge, 39, 35, 92, 24, 13, "UI_COLLECTION", { .96, .85, .62 })
    label:SetJustifyH("CENTER")
    label:SetMaxLines(1)
    label:SetWordWrap(false)
    sprite(collectionBadge, 34, 39, 4, 16, 472, 0, 8, 28)
    sprite(collectionBadge, 132, 39, 4, 16, 472, 0, 8, 28)
    local width, height, glowWidth = 164, 6, 18
    sprite(collectionBadge, 3, 27, width, height, 0, 0, 360, 20)
    local fill = sprite(collectionBadge, 3, 27, width, height, 0, 22, 360, 20, 1)
    local glow = sprite(collectionBadge, 3, 27, glowWidth, height, 124, 44, 80, 20, 2)
    glow:ClearAllPoints()
    glow:SetPoint("LEFT", fill, "RIGHT")
    function collectionBadge:setProgress(collected, total)
        local ready = collected and total and total > 0
        local fraction = ready and math.max(0, math.min(1, collected / total)) or 0
        count:SetText(ready and (collected .. " |cffaaa89b/" .. total .. "|r") or "—")
        -- Crop the gold strip instead of stretching its rounded end on small collections.
        fill:SetShown(fraction > 0)
        if fraction > 0 then
            fill:SetWidth(width * fraction)
            fill:SetTexCoord(0, 360 * fraction / 512, 22 / 64, 42 / 64)
        end
        local tail = math.min(glowWidth, width * (1 - fraction) - 5)
        glow:SetShown(fraction > 0 and tail >= 1)
        if fraction > 0 and tail >= 1 then
            glow:SetWidth(tail)
            glow:SetAlpha(.6 * math.min(1, width * fraction / 5))
            glow:SetTexCoord(124 / 512, (124 + 80 * tail / glowWidth) / 512, 44 / 64, 1)
        end
    end
    collectionBadge:setProgress()
    collectionBadge:RegisterForClicks("LeftButtonUp")
    collectionBadge:SetScript("OnClick", function()
        if atlas.collection and not shared and IsShiftKeyDown() then atlas.shareCollectionLink() end
    end)
    collectionBadge:SetScript("OnEnter", function(self)
        if shared or not atlas.collection then return end
        ui.journalShareHint:showFor(self)
    end)
    local function hideShareHint(self)
        ui.journalShareHint:hideFor(self)
    end
    collectionBadge:SetScript("OnLeave", hideShareHint)
    local pulseStartedAt
    collectionBadge:SetScript("OnHide", function(self)
        pulseStartedAt = nil
        self:SetScript("OnUpdate", nil)
        hideShareHint(self)
    end)
    local glowPeak, glowRest = .38, .25
    local function modeIcon(x, isWarMode, r, g, b)
        local button = ui.place(CreateFrame("Frame", nil, collectionBadge), collectionBadge, x, 34, 28, 26)
        button:EnableMouse(true)
        local art = ui.collectionModeIcon(button, 0, 0, isWarMode, 28, 26)
        local halo = ui.icon(button, -5, -6, 38, "SoftGlow")
        halo:SetVertexColor(r, g, b)
        halo:SetBlendMode("ADD")
        halo:SetAlpha(glowRest)
        function button:setActive(active)
            art:SetAlpha(active and 1 or .58)
            halo:SetShown(active)
        end
        return button, halo
    end
    local chromie, chromieGlow = modeIcon(2, false, .06, .62, 1)
    local war, warGlow = modeIcon(140, true, 1, .24, .04)
    -- Both modes share three flashes and fade together to a softer idle glow.
    local function pulse(self)
        local halfCycles = (GetTime() - pulseStartedAt) / 1.15
        local alpha = glowRest
        if halfCycles < 6 and not ui.reduceMotion then
            local low = halfCycles < 5 and .06 or glowRest
            alpha = low + (glowPeak - low) * .5 * (1 - math.cos(math.pi * halfCycles))
        else
            self:SetScript("OnUpdate", nil)
            pulseStartedAt = nil
        end
        chromieGlow:SetAlpha(alpha)
        warGlow:SetAlpha(alpha)
    end
    local modes = {}
    local function stateLine(active)
        local text = active == nil and L("UI_NO_DATA") or active and (ENABLED or L("UI_ENABLED")) or (DISABLED or L("UI_DISABLED"))
        local color = active == true and ui.gold or ui.muted
        ui.tooltipLine(text, color[1], color[2], color[3], true)
    end
    function war:GetWarModeDesired()
        return C_PvP.IsWarModeDesired()
    end
    local function warTooltip(self)
        if not WarmodeButtonMixin and C_AddOns and C_AddOns.LoadAddOn then
            C_AddOns.LoadAddOn("Blizzard_PlayerSpells")
        end
        if WarmodeButtonMixin then WarmodeButtonMixin.OnEnter(self) end
    end
    local function chromieTooltip(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(CHROMIE_TIME or L("UI_CHROMIE_TIME"))
        stateLine(modes.chromieTimeActive)
        if modes.chromieTimeActive and modes.chromieTimeName then ui.tooltipLine(modes.chromieTimeName, 1, 1, 1, true) end
        GameTooltip:Show()
    end
    local function hide(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    war:SetScript("OnEnter", warTooltip)
    chromie:SetScript("OnEnter", chromieTooltip)
    for _, button in ipairs({ war, chromie }) do
        button:SetScript("OnLeave", hide)
        button:SetScript("OnHide", hide)
    end
    function atlas.refreshCharacterModes(opening)
        if not collectionBadge:IsVisible() then return end
        modes = atlas.currentCharacterModes()
        local warActive = modes.warModeDesired == true or (modes.warModeDesired == nil and modes.warModeActive == true)
        local chromieActive = modes.chromieTimeActive == true
        local justEnabled = (warActive and not warGlow:IsShown()) or (chromieActive and not chromieGlow:IsShown())
        war:setActive(warActive)
        chromie:setActive(chromieActive)
        if not (warActive or chromieActive) then
            pulseStartedAt = nil
        elseif opening or justEnabled then
            pulseStartedAt = GetTime()
        end
        collectionBadge:SetScript("OnUpdate", pulseStartedAt and pulse or nil)
        if pulseStartedAt then pulse(collectionBadge) end
        if GameTooltip:IsShown() and GameTooltip:IsOwned(war) then warTooltip(war)
        elseif GameTooltip:IsShown() and GameTooltip:IsOwned(chromie) then chromieTooltip(chromie) end
    end
    collectionBadge:SetScript("OnShow", function()
        atlas.refreshCharacterModes(true)
    end)
end
local footerPaw = ui.place(frame:CreateTexture(nil, "ARTWORK"), frame, 24, 572, 16, 16)
footerPaw:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Brand\\MountAtlasHeader.tga")
local commandHint = ui.text(frame, 44, 570, 331, 19, 11, "UI_OPEN_IN_GAME_HINT", ui.muted)
commandHint:SetWordWrap(false)
local feedback = ui.text(frame, 530, 570, 481, 19, 11, "", ui.muted)
feedback:ClearAllPoints()
feedback:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -29, -570)
feedback:SetWordWrap(false)
feedback:SetJustifyH("RIGHT")
do
    local hint = ui.text(frame, (w - 400) / 2, 570, 400, 19, 11, ui.shareHintText, ui.muted)
    hint:SetJustifyH("CENTER")
    hint:SetWordWrap(false)
    hint:SetMaxLines(1)
    ui.bindJournalShareHint(hint, commandHint, feedback)
    ui.journalShareHint = hint
    frame:HookScript("OnHide", function() hint:hideFor() end)
end

local page = ui.place(CreateFrame("Frame", nil, frame), frame, 0, 79, w, 488)
do
    local faint = CreateColor(.59, .46, .25, 0)
    local bronze = CreateColor(.59, .46, .25, .48)
    local middle = CreateColor(.37, .43, .44, .46)
    local stops = { { 9, faint }, { 78, bronze }, { 237, middle }, { 399, bronze }, { 469, faint } }
    for i = 2, #stops do
        local top, bottom = stops[i - 1], stops[i]
        local line = ui.fill(page, 311, top[1], 1, bottom[1] - top[1], { 1, 1, 1 })
        line:SetGradient("VERTICAL", bottom[2], top[2])
    end
end
local function setFooter(message)
    local text = ui.unavailableText(message)
    if not text and page:IsShown() then
        if shared then
            text = "UI_PREVIEW_MOUNT_HINT"
        else
            text = L("UI_CURRENT_PLAN", atlas.activePlanName())
        end
    end
    feedback:SetText(text or "")
    feedback:SetTextColor(unpack(message and ui.gold or ui.muted))
end
local selected, planner, settings
local locationIndex = 1
local refresh, showPage, returnToCollection
local navUnderline = { journalNavigation = true }
local catalogTab = ui.tab(frame, 619, 10, 148, 46, "UI_CATALOG", "TabBook", function() showPage(false) end, nil, true, navUnderline)
local planTab = ui.tab(frame, 769, 10, 148, 46, "UI_PLANNER", "TabCompass", function()
    if shared then returnToCollection() else showPage(true) end
end, nil, true, navUnderline)
local settingsTab = ui.tab(frame, 933, 11, 48, 44, nil, "Settings", function() atlas.toggleSettings() end)
settingsTab.divider = ui.fill(frame, 930, 22, 1, 22, ui.rule)
atlas.createCollectionTreeButton(settingsTab)
settingsTab.hunt = atlas.createHuntJournalButton(frame)
ui.fill(frame, 982, 22, 1, 22, ui.rule)
-- Close has a wider transparent margin than the navigation glyphs.
ui.crossButton(frame, 985, 11, 48, 44, function() frame:Hide() end, "UI_CLOSE", true, 32)


local sourceFilter, expansionFilter
local found = ui.text(page, 258, 70, 33, 22, 12, "", ui.muted)
found:SetJustifyH("RIGHT")
found:SetWordWrap(false)
local catalog = ui.scrollingList(page, 26, 105, 272, 46, 8, true, 10)
catalog.snapDragToRows = true
do
    local jump = CreateFrame("Button", nil, catalog)
    jump:SetSize(36, 18)
    jump:SetPoint("CENTER", catalog, "BOTTOM", -4, -6)
    jump:SetFrameLevel(catalog:GetFrameLevel() + 6)
    jump:Hide()
    local arrow = ui.dropdownArrow(jump, 0, 0, 24)
    local direction, hover = nil, 0
    local bright = { 1, .9, .62 }
    local function drawHover(amount)
        hover = amount
        arrow:ClearAllPoints()
        arrow:SetPoint("CENTER", jump, "CENTER", 0, (direction or 0) * 2 * amount)
    end
    local function setHover(goal)
        local from = hover
        arrow:SetColor(goal == 1 and bright or ui.gold)
        ui.transition(arrow, .12, function(t) drawHover(from + (goal - from) * t) end)
    end
    jump:SetScript("OnEnter", function() setHover(1) end)
    jump:SetScript("OnLeave", function() setHover(0) end)
    jump:SetScript("OnHide", function()
        ui.stopTransition(jump)
        ui.stopTransition(arrow)
        jump:SetAlpha(1)
        arrow:SetColor(ui.gold)
        drawHover(0)
    end)
    jump:EnableMouseWheel(true)
    jump:SetScript("OnMouseWheel", catalog:GetScript("OnMouseWheel"))
    jump:SetScript("OnClick", function() catalog:reveal(selected, true) end)

    function catalog:onScroll(position, capacity)
        local index = self.selectedIndex
        local nextDirection
        if index and not self.loading then
            if index <= position then nextDirection = 1
            elseif index - 1 >= position + capacity then nextDirection = -1 end
        end
        if direction == nextDirection then return end
        direction = nextDirection
        jump:Hide()
        if not direction then return end
        arrow:SetUp(direction == 1)
        drawHover(0)
        jump:Show()
        ui.transition(jump, .14, function(t) jump:SetAlpha(t) end)
    end
end
catalog.calendar = ui.eventCalendar(frame, function()
    local restore
    if catalog.activeEventMounts then
        restore = catalog.beforeEventMount
        catalog.activeEventMounts, catalog.beforeEventMount = nil, nil
    else
        catalog.beforeEventMount = selected
        catalog.activeEventMounts = select(3, atlas.activeAtlasEvents())
    end
    catalog.calendar:setActive(catalog.activeEventMounts ~= nil)
    showPage(false, restore)
end)
function atlas.refreshActiveAtlasEvents()
    if catalog.activeEventMounts then
        local _, _, mounts = atlas.activeAtlasEvents()
        local function different(a, b)
            for id, spell in pairs(a) do if b[id] ~= spell then return true end end
        end
        if different(mounts, catalog.activeEventMounts) or different(catalog.activeEventMounts, mounts) then
            catalog.activeEventMounts = mounts
            if page:IsVisible() then refresh() end
        end
    end
    catalog.calendar:refreshTooltip()
    if catalog.refreshPlanCondition then catalog:refreshPlanCondition() end
end
catalog.loading = true
catalog.loadingLabel = ui.text(catalog, 8, 20, 248, 40, 15, "UI_LOADING_COLLECTION", ui.muted)
catalog.loadingLabel:SetJustifyH("CENTER")
local search = ui.place(CreateFrame("EditBox", "MountAtlasSearch", page), page, 50, 0, 215, 29)
local searchQuery = atlas.searchQuery("")
search:SetAutoFocus(false)
ui.setFont(search, 13)
search:SetTextColor(unpack(ui.paper))
search:SetTextInsets(4, 4, 0, 0)
local hint = ui.text(search, 4, 0, 193, 29, 13, "UI_SEARCH_CATALOG", ui.muted)
do
    local rim = page:CreateTexture(nil, "BACKGROUND")
    ui.place(rim, page, 26, 0, 265, 29)
    rim:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\PlannerButtons.tga")
    local loupe = ui.icon(page, 32, 6, 17, "Search")
    hint:SetAlpha(.9)
    local function updateFocus(focused)
        local top = focused and 33 or 1
        rim:SetTexCoord(244 / 512, 498 / 512, top / 128, (top + 28) / 128)
        loupe:SetVertexColor(unpack(focused and ui.gold or ui.muted))
        hint:SetShown(not focused and search:GetText() == "")
    end
    search:HookScript("OnEditFocusGained", function() updateFocus(true) end)
    search:HookScript("OnEditFocusLost", function() updateFocus(false) end)
    search:HookScript("OnHide", function(self) self:ClearFocus() end)
    updateFocus(false)
end
local clear = ui.place(CreateFrame("Button", nil, page), page, 264, 0, 26, 29)
clear:SetScript("OnClick", function()
    expansionFilter = nil
    search:setFilter("")
    refresh()
    search:SetFocus()
end)
local clearIcon = ui.icon(clear, 6, 7, 15, "Close")
clearIcon:SetVertexColor(unpack(ui.muted))
clear:SetScript("OnEnter", function() clearIcon:SetVertexColor(unpack(ui.gold)) end)
clear:SetScript("OnLeave", function() clearIcon:SetVertexColor(unpack(ui.muted)) end)
local filters = {}
local activeFilter = 1
for _, entry in ipairs({ { "UI_UNCOLLECTED", 0, 83, 3 }, { "UI_COLLECTED_FILTER", 91, 83, 2 }, { "UI_ALL", 182, 83, 1 },
    { "UI_I_HAVE", 0, 129, 4 }, { "UI_IM_MISSING", 136, 129, 5 } }) do
    local filterID = entry[4]
    filters[filterID] = ui.action(page, 26 + entry[2], 36, entry[3], 24, entry[1], nil, function()
        activeFilter = shared and activeFilter == filterID and 1 or filterID
        refresh()
    end)
    ui.setFont(filters[filterID].caption, 11)
    filters[filterID].flatSkin:animateSelection()
    filters[filterID].flatSkin:animatePress()
    filters[filterID].caption:SetMaxLines(1)
    filters[filterID]:SetShown(filterID <= 3)
end

local sourceCategories = {
    { key = "loot", label = "UI_LOOT", icon = "Loot" },
    { key = "fishing", label = "UI_FISHING", icon = "Fishing" },
    { key = "profession", label = "SOURCE_PROFESSION", icon = "Profession" },
    { key = "quest", label = "UI_QUEST", icon = "Quest" },
    { key = "achievement", label = "UI_ACHIEVEMENT", icon = "Achievement" },
    { key = "purchase", label = "UI_PURCHASE", icon = "Vendor" },
    { key = "pvp", label = "PvP", icon = "Kills" },
    { key = "event", label = "SOURCE_EVENT", icon = "Calendar" },
    { key = "promotion", label = "UI_PROMOTION_CODE", icon = "Promotion" },
    { key = "progress", label = "UI_PROGRESS_REWARD", icon = "Progress" },
}
local sourceMenu, sourceSubtype, frequency = {}, nil, nil
do
    local openMenu
    local function dropdown(x, width, label, menuWidth, alignRight)
        local menu = CreateFrame("Frame", nil, page)
        menu:SetWidth(menuWidth)
        menu:SetFrameLevel(page:GetFrameLevel() + 30)
        menu:EnableMouse(true)
        ui.dropdownSurface(menu)
        menu:Hide()
        local trigger = ui.action(page, x, 69, width, 25, label, nil, function() menu:SetShown(not menu:IsShown()) end)
        trigger.flatSkin:animateSelection()
        trigger.flatSkin:animatePress()
        ui.setFont(trigger.caption, 12)
        local captionX = alignRight and 18 or 23
        ui.place(trigger.caption, trigger, captionX, 0, width - captionX - 17, 25)
        trigger.caption:SetWordWrap(false)
        local arrow = ui.dropdownArrow(trigger, width - 16, 8, 11)
        menu:SetPoint(alignRight and "TOPRIGHT" or "TOPLEFT", trigger, alignRight and "BOTTOMRIGHT" or "BOTTOMLEFT", 0, -5)
        menu:SetScript("OnShow", function(self)
            arrow:SetUp(true, true)
            if openMenu and openMenu ~= self then openMenu:Hide() end
            openMenu = self
            self:RegisterEvent("GLOBAL_MOUSE_DOWN")
        end)
        menu:SetScript("OnEvent", function(self)
            if not self:IsMouseOver() and not trigger:IsMouseOver() then self:Hide() end
        end)
        menu:SetScript("OnHide", function(self)
            arrow:SetUp(false, true)
            self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
            if openMenu == self then openMenu = nil end
        end)
        page:HookScript("OnHide", function() menu:Hide() end)
        return menu, trigger
    end
    local menu, toggle = dropdown(26, 98, "UI_FILTERS", 216)
    for i, knob in ipairs({ 6, 12, 8 }) do
        local y = 7 + (i - 1) * 5
        ui.fill(toggle, 8, y, 15, 1, ui.paper):SetDrawLayer("ARTWORK")
        ui.fill(toggle, 8 + knob, y - 1, 3, 3, ui.paper):SetDrawLayer("ARTWORK")
    end
    local y = 4
    local function optionCheck(button)
        ui.fill(button, 9, 4, 16, 16, ui.rule)
        ui.fill(button, 10, 5, 14, 14, ui.ink):SetDrawLayer("BORDER")
        return ui.check(button, 7, 1)
    end
    local function row(key, label, select)
        local button = ui.button(menu, 4, y, 208, 23, function()
            select(key)
            refresh()
        end)
        ui.text(button, 35, 0, 164, 23, 13, label)
        sourceMenu[key] = optionCheck(button)
        y = y + 23
    end
    local function separator()
        ui.fill(menu, 12, y + 1, 192, 1, ui.rule):SetAlpha(.65)
        y = y + 3
    end
    row("all", "UI_ALL", function() sourceSubtype, frequency, sourceFilter, expansionFilter = nil, nil, nil, nil end)
    separator()
    for _, category in ipairs(sourceCategories) do
        row(category.key, category.label, function(key) sourceFilter = sourceFilter ~= key and key or nil end)
    end
    separator()
    row("rare", "UI_RARES", function(key) sourceSubtype = sourceSubtype ~= key and key or nil end)
    row("raid", "UI_RAID", function(key) sourceSubtype = sourceSubtype ~= key and key or nil end)
    separator()
    row("daily", "UI_DAILY", function(key) frequency = frequency ~= key and key or nil end)
    row("weekly", "UI_WEEKLY", function(key) frequency = frequency ~= key and key or nil end)
    menu:SetHeight(y + 4)
    local filtered = false
    function sourceMenu:setFiltered(value)
        filtered = value
        toggle:setActive(filtered or menu:IsShown())
    end
    menu:HookScript("OnShow", function()
        toggle:setActive(true)
        sourceMenu.open = true
        sourceMenu:prepare()
    end)
    menu:HookScript("OnHide", function()
        sourceMenu.open = nil
        toggle:setActive(filtered)
    end)

    function catalog:isFavoritesOnly()
        return not shared and self.favoritesOnly == true
    end
    function catalog:sortMode()
        if self:isFavoritesOnly() then return "name" end
        local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
        local mode = type(settings) == "table" and settings.catalogSort
        if mode == "collected" or mode == "name" or mode == "attemptChance" or mode == "dropChance" then return mode end
        return "missing"
    end
    function catalog:sortReversed()
        if self:isFavoritesOnly() then return self.favoritesReversed == true end
        local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
        return type(settings) == "table" and settings.catalogSortReversed == true
    end
    local function saveSort(key, value)
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
        MountAtlasAccountDB.settings[key] = value
        refresh()
    end
    local sortMenu, sortButton = dropdown(128, 103, "UI_SORT", 210, true)
    local sortLines = {}
    for i, width in ipairs({12, 9, 6}) do
        sortLines[i] = ui.fill(sortButton, 5, 8 + (i - 1) * 4, width, 1, ui.paper)
        sortLines[i]:SetDrawLayer("ARTWORK")
    end
    local direction = ui.action(page, 234, 69, 25, 25, nil, nil, function()
        if catalog:isFavoritesOnly() then
            catalog.favoritesReversed = not catalog.favoritesReversed
            refresh()
            return
        end
        saveSort("catalogSortReversed", not catalog:sortReversed())
    end)
    direction.flatSkin:animatePress()
    local stem = ui.fill(direction, 12, 7, 1, 11, ui.gold)
    stem:SetDrawLayer("ARTWORK")
    local left = ui.fill(direction, 7, 0, 7, 1, ui.gold)
    local right = ui.fill(direction, 11, 0, 7, 1, ui.gold)
    left:SetDrawLayer("ARTWORK")
    right:SetDrawLayer("ARTWORK")
    local angle, targetAngle
    local function drawDirection(turn)
        angle = turn
        local c, s = math.cos(turn), math.sin(turn)
        stem:SetRotation(-turn)
        left:SetPoint("TOPLEFT", direction, "TOPLEFT", 9 - 2 * c + 3 * s, -12 + 2 * s + 3 * c)
        right:SetPoint("TOPLEFT", direction, "TOPLEFT", 9 + 2 * c + 3 * s, -12 - 2 * s + 3 * c)
        left:SetRotation(math.pi / 4 - turn)
        right:SetRotation(-math.pi / 4 - turn)
    end
    function catalog:updateSortArrow(mode, reversed)
        local down = (mode == "attemptChance" or mode == "dropChance") ~= reversed
        local goal = down and math.pi or 0
        if targetAngle == goal then return end
        targetAngle = goal
        local from = angle
        if not from or not direction:IsVisible() then drawDirection(goal); return end
        ui.transition(direction, .2, function(t) drawDirection(from + (goal - from) * t) end)
    end
    direction:HookScript("OnHide", function()
        ui.stopTransition(direction)
        if targetAngle then drawDirection(targetAngle) end
    end)
    local options = {
        { "missing", "UI_UNCOLLECTED_FIRST" }, { "collected", "UI_COLLECTED_FIRST" }, { "name", "UI_BY_NAME" },
        { "attemptChance", "UI_BY_CUMULATIVE_CHANCE" }, { "dropChance", "UI_BY_DROP_CHANCE" },
    }
    for i, option in ipairs(options) do
        local mode = option[1]
        local button = ui.button(sortMenu, 4, 4 + (i - 1) * 24, 202, 24, function()
            sortMenu:Hide()
            if catalog:sortMode() == mode then return end
            saveSort("catalogSort", mode)
        end)
        ui.text(button, 35, 0, 164, 24, 13, option[2]):SetWordWrap(false)
        option.button = button
        option.check = optionCheck(button)
    end
    local function updateSortOptions()
        local mode, onlyNames = catalog:sortMode(), catalog:isFavoritesOnly()
        for _, option in ipairs(options) do
            local enabled = not onlyNames or option[1] == "name"
            option.button:SetEnabled(enabled)
            option.button:SetAlpha(enabled and 1 or .4)
            option.check:SetShown(option[1] == mode)
        end
    end
    local sortHeight = 8 + #options * 24
    local favorites = ui.button(sortMenu, 4, sortHeight + 1, 202, 24, function()
        if shared then return end
        catalog.favoritesOnly = not catalog.favoritesOnly
        refresh()
    end)
    local divider = ui.fill(favorites, 8, -3, 186, 1, ui.rule)
    divider:SetDrawLayer("BORDER")
    divider:SetAlpha(.65)
    local function favoriteStar(parent, x, y, size)
        local star = ui.place(parent:CreateTexture(nil, "ARTWORK"), parent, x, y, size, size)
        star:SetAtlas("PetJournal-FavoritesIcon", false)
        return star
    end
    favoriteStar(favorites, 6, 1, 22)
    ui.text(favorites, 35, 0, 139, 24, 13, "UI_FAVORITES_ONLY"):SetWordWrap(false)
    local paintFavorites = ui.filterIndicator(favorites, 9)

    local sortStar = favoriteStar(sortButton, 2, 4, 17)
    local showingFavorites, comparing
    local function drawSortIcon(alpha)
        sortStar:SetAlpha(alpha)
        for _, line in ipairs(sortLines) do line:SetAlpha(1 - alpha) end
    end
    local function finishSortIcon()
        ui.stopTransition(sortButton, "favoriteTransition")
        drawSortIcon(showingFavorites and 1 or 0)
    end
    sortButton:HookScript("OnHide", finishSortIcon)
    function catalog:updateFavoritesFilter(active, isShared)
        if showingFavorites == active and comparing == isShared then return end
        showingFavorites, comparing = active, isShared
        updateSortOptions()
        favorites:SetShown(not isShared)
        sortMenu:SetHeight(sortHeight + (isShared and 0 or 29))
        paintFavorites(active)
        if isShared or ui.reduceMotion or not sortButton:IsVisible() then finishSortIcon(); return end
        local from, goal = sortStar:GetAlpha(), active and 1 or 0
        ui.transition(sortButton, .16, function(t) drawSortIcon(from + (goal - from) * t) end, "favoriteTransition")
    end
    catalog:updateFavoritesFilter(false, false)
    sortMenu:HookScript("OnShow", function()
        updateSortOptions()
        sortButton:setActive(true)
    end)
    sortMenu:HookScript("OnHide", function() sortButton:setActive(false) end)
end

local showEmpty = atlas.emptyCatalog(page, function()
    catalog.activeEventMounts = nil
    if not shared then catalog.favoritesOnly = false end
    activeFilter, sourceSubtype, frequency, sourceFilter, expansionFilter = 1, nil, nil, nil, nil
    search:setFilter("")
    refresh()
end)
local collectionStatus = ui.text(page, 328, 184, 680, 56, 17, "", ui.muted)
collectionStatus:SetJustifyH("CENTER")
collectionStatus:Hide()
local card = ui.place(CreateFrame("Frame", nil, page), page, 328, 8, 680, 454)
local cardTabs = { unpack(sourceCategories) }
cardTabs[#cardTabs + 1] = { key = "garrison", label = "UI_GARRISON", icon = "Loot" }
cardTabs[#cardTabs + 1] = { key = "gift", label = ITEM or "UI_MOUNT_ITEM", icon = "Book" }
cardTabs[#cardTabs + 1] = { key = "islandExpedition", label = "SOURCE_EXPEDITIONS", icon = "Loot" }
cardTabs[#cardTabs + 1] = { key = "islandSalvage", label = "SOURCE_BAGS", icon = "Loot" }
cardTabs[#cardTabs + 1] = { key = "keystoneChest", label = "SOURCE_TREASURE", icon = "Loot" }
cardTabs[#cardTabs + 1] = { key = "quantumChest", label = "SOURCE_TREASURE", icon = "Loot" }
cardTabs[#cardTabs + 1] = { key = "quantumCourser", label = atlas.dataName(atlas.quantumCourser), icon = "Loot" }
cardTabs[#cardTabs + 1] = { key = "history", label = "SOURCE_HISTORY", icon = "Book" }
cardTabs[#cardTabs + 1] = { key = "unknown", label = "UI_DETAILS", icon = "Book" }
do
    local top, width = 110, card:GetWidth()
    local panel = ui.sourceCardSurface(card, 0, top, width, 170)
    local strip = ui.fill(card, 6, top + 3, width - 11, 40, { 1, 1, 1 })
    cardTabs.sourceStrip = strip
    strip:SetGradient("VERTICAL", CreateColor(.02, .04, .06, .24), CreateColor(.02, .04, .06, 0))
    strip:SetDrawLayer("BACKGROUND", 3)
    for _, y in ipairs({ 153, 191 }) do
        local line = ui.fill(card, 12, y, width - 24, 1, { .36, .45, .49, .52 })
        line:SetDrawLayer("BORDER")
        if y == 191 then cardTabs.rule = line end
    end
    function card:layoutSourcePanel(route, bottom)
        panel:setRoute(route)
        panel:setHeight(math.max(65, bottom - top))
    end
end
local headerArt = card:CreateTexture(nil, "BACKGROUND", nil, -1)
ui.place(headerArt, card, 0, -2, card:GetWidth(), 105)
headerArt:SetTexCoord(0, 1, .06, .532)
headerArt:SetAlpha(.2)
local headerMask = card:CreateMaskTexture()
headerMask:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\HeaderMask.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
headerMask:SetAllPoints(headerArt)
headerArt:AddMaskTexture(headerMask)
local expansionLogo = card:CreateTexture(nil, "ARTWORK")
expansionLogo:SetAlpha(.85)
do
    local mountID
    local function reveal(amount)
        headerArt:SetAlpha(.2 * amount)
        expansionLogo:SetAlpha(.85 * amount)
    end
    function card:revealArtwork(id)
        if mountID == id then return end
        mountID = id
        if self:IsVisible() then
            ui.transition(self, .15, reveal)
        else
            ui.stopTransition(self)
            reveal(1)
        end
    end
    card:HookScript("OnHide", function(self)
        ui.stopTransition(self)
        reveal(1)
        mountID = nil
    end)
end
do
    -- Visible bounds in the 512 × 256 textures, with room for the soft edges.
    local bounds = {
        BattleForAzeroth = { 40, 468, 22, 234 }, BurningCrusade = { 29, 483, 24, 231 },
        Cataclysm = { 27, 484, 23, 233 }, Dragonflight = { 53, 458, 31, 224 },
        Legion = { 31, 479, 24, 229 }, Midnight = { 89, 411, 12, 246 },
        MistsOfPandaria = { 26, 486, 22, 233 }, Shadowlands = { 15, 498, 27, 234 },
        TheWarWithin = { 111, 402, 20, 239 }, WarlordsOfDraenor = { 32, 480, 24, 229 },
        WrathOfTheLichKing = { 43, 469, 23, 234 },
    }
    function expansionLogo:layout(logo, event)
        self:SetShown(logo ~= nil)
        if not logo then return card:GetWidth() - 16, 0 end
        local aspect = event and event.logoAspect
        if event and event.logoUV then
            self:SetTexCoord(unpack(event.logoUV))
        else
            local crop = bounds[logo]
            local left, right, top, bottom = 0, 512, 0, 256
            if crop then left, right, top, bottom = unpack(crop) end
            self:SetTexCoord(left / 512, right / 512, top / 256, bottom / 256)
            aspect = (right - left) / (bottom - top)
        end
        local height = math.min(72, 134 / aspect)
        local width, top = height * aspect, 4
        self:ClearAllPoints()
        ui.place(self, card, card:GetWidth() - 12 - width, top, width, height)
        self:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Expansions\\" .. logo .. ".tga")
        return card:GetWidth() - 32 - width, top + height + 3
    end
end
local bindHover = atlas.bindModelPreview(frame)
local titleArea = ui.place(CreateFrame("Frame", nil, card), card, 8, 6, 485, 44)
titleArea:EnableMouse(true)
local title = ui.text(titleArea, 0, 0, 485, 44, 26, "")
title.atlasGameText = true
bindHover(titleArea, function() return selected end)
titleArea:SetScript("OnMouseUp", function(_, button)
    if selected then atlas.mountModifiedClick(selected, button) end
end)
title:SetMaxLines(2)
function titleArea:updateQuality(mount)
    local r, g, b = atlas.qualityColor(atlas.mountDisplayQuality(mount.id))
    if r then title:SetTextColor(r, g, b) else title:SetTextColor(unpack(ui.paper)) end
end
titleArea.classRequirement = ui.text(card, 8, 45, 484, 14, 12, "", ui.gold)
local loreArea = ui.place(CreateFrame("Frame", nil, card), card, 8, 48, 652, 43)
loreArea:EnableMouse(true)
loreArea:SetClipsChildren(true)
local function hideLore(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end
loreArea:SetScript("OnEnter", function(self)
    if not self.truncated then hideLore(self); return end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    ui.tooltipTitle(self.fullText, 1, 1, 1, 1, true)
    GameTooltip:Show()
end)
loreArea:SetScript("OnLeave", hideLore)
loreArea:SetScript("OnHide", hideLore)

do
    local lead = ui.text(loreArea, 0, 0, 500, 43, 13, "", ui.muted)
    local fullWidth = card:GetWidth() - 16
    local lore = ui.text(loreArea, 0, 0, fullWidth, 43, 13, "", ui.muted)
    for _, text in ipairs({ lead, lore }) do
        text.atlasGameText = true
        text:SetJustifyV("TOP")
    end

    -- Split only at word boundaries, using the active font to measure the narrower lines.
    local function splitLore(text, height)
        lead:SetText(text)
        if lead:GetStringHeight() <= height then return text, "" end
        local breaks = {}
        for first, nextWord in text:gmatch("()%s+()") do
            breaks[#breaks + 1] = { first - 1, nextWord }
        end
        local left, right, best = 1, #breaks, 0
        while left <= right do
            local middle = math.floor((left + right) / 2)
            lead:SetText(text:sub(1, breaks[middle][1]))
            if lead:GetStringHeight() <= height then
                best, left = middle, middle + 1
            else
                right = middle - 1
            end
        end
        if best == 0 then return "", text end
        return text:sub(1, breaks[best][1]), text:sub(breaks[best][2])
    end

    local function setLorePart(text, content, width, y, lines, lineHeight)
        text:SetShown(content ~= "" and lines > 0)
        if content == "" or lines == 0 then return false end
        text:ClearAllPoints()
        text:SetPoint("TOPLEFT", loreArea, "TOPLEFT", 0, -y)
        text:SetWidth(width)
        text:SetHeight(0)
        text:SetMaxLines(0)
        text:SetText(content)
        local height = lines * lineHeight
        local truncated = text:GetStringHeight() > height
        text:SetHeight(height)
        text:SetMaxLines(lines)
        return truncated or text:IsTruncated()
    end

    function titleArea:layout(width, logoBottom, name, className, description)
        local top, bottom, gap = 6, 109, 2
        self:SetWidth(width)
        title:SetWidth(width)
        title:SetHeight(0)
        title:SetMaxLines(0)
        title:SetText(name)
        local requirement = self.classRequirement
        requirement:SetWidth(width)
        requirement:SetText(className and L("SOURCE_CLASS_MOUNT", className) or "")
        local classHeight = className and math.max(14, math.ceil(requirement:GetStringHeight())) or 0
        local _, loreFontSize = lore:GetFont()
        local lineHeight = math.ceil(loreFontSize * 1.2)
        local hasLore = type(description) == "string" and description ~= ""
        local descriptionHeight = 0
        if hasLore then
            lore:SetWidth(fullWidth)
            lore:SetHeight(0)
            lore:SetMaxLines(0)
            lore:SetText(description)
            descriptionHeight = (lore:GetStringHeight() > lineHeight and 2 or 1) * lineHeight + gap
        end
        local titleLimit = bottom - top - (className and classHeight + gap or 0) - descriptionHeight
        local titleHeight
        for size = 26, 18, -1 do
            ui.setFont(title, size)
            local _, fontSize = title:GetFont()
            local measured = title:GetStringHeight()
            local lines = title:GetUnboundedStringWidth() > width and 2 or 1
            titleHeight = math.ceil(math.max(measured, lines * fontSize * 1.2)) + 2
            if titleHeight <= titleLimit and measured <= math.ceil(2 * fontSize * 1.2) then break end
        end
        titleHeight = math.min(titleLimit, math.max(36, titleHeight))
        title:SetHeight(titleHeight)
        title:SetMaxLines(2)
        self:SetHeight(titleHeight)
        local y = top + titleHeight + gap
        requirement:SetShown(className ~= nil)
        if className then
            requirement:ClearAllPoints()
            ui.place(requirement, card, 8, y, width, classHeight)
            y = y + classHeight + gap
        end
        loreArea.fullText, loreArea.truncated = description, false
        loreArea:SetShown(hasLore)
        if not hasLore then return end

        local lines = math.min(3, math.floor((bottom - y) / lineHeight))
        local narrowLines = math.max(0, math.min(lines, math.ceil((logoBottom - y) / lineHeight)))
        local narrowHeight = narrowLines * lineHeight
        local first, rest = "", description
        if narrowLines == lines then
            first, rest = description, ""
        elseif narrowLines > 0 then
            lead:SetWidth(width)
            lead:SetHeight(0)
            lead:SetMaxLines(0)
            first, rest = splitLore(description, narrowHeight)
        end
        loreArea:ClearAllPoints()
        ui.place(loreArea, card, 8, y, fullWidth, lines * lineHeight)
        local leadTruncated = setLorePart(lead, first, width, 0, narrowLines, lineHeight)
        local tailTruncated = setLorePart(lore, rest, fullWidth, narrowHeight, lines - narrowLines, lineHeight)
        loreArea.truncated = leadTruncated or tailTruncated
        loreArea:EnableMouse(loreArea.truncated)
        loreArea:SetHitRectInsets(0, rest == "" and math.max(0, fullWidth - width) or 0, 0, 0)
    end
end

local sourceChoices, vendorIndex, vendorMount, sourceLocation = {}, 1, nil, nil
local function currentChoice() return sourceChoices[vendorIndex] end
local function currentVendor() local choice = currentChoice(); return choice and choice.vendor end
local function currentSource() local choice = currentChoice(); return choice and choice.view or selected end
local function isExploration(view) return view and (view.sourceKind or view.kind) == "Исследование" end
local function isInteractionRoute(view) return isExploration(view) or view and view.sourceRequirements ~= nil end
local function pointName(point, field, routeIdentity)
    if not point then return end
    if not routeIdentity then
        local event = atlas.eventPointSource(selected, point)
        local name = field == "boss" and atlas.eventSourceBoss(event) or field == "place" and atlas.eventSourcePlace(event)
        if name then return name end
    end
    local english = field == "boss" and point.englishBoss or field == "place" and point.englishPlace
    return atlas.fieldCaption(point[field], english)
end
local function routeTargetName(view, fallback)
    local npc = atlas.sourceCreatureID(selected, view)
    return atlas.bossTargetLabel(view) or atlas.sourceNpcLabel(npc, fallback)
end
local function displayTargetFallback(value)
    return value and atlas.displayName(value, "target")
end
local function targetLabel(subject, routeView)
    if not subject then return end
    local eventName = atlas.eventSourceBoss(atlas.eventPointSource(selected, subject), displayTargetFallback)
    local fallback = displayTargetFallback(pointName(subject, "boss", true))
    if eventName then return eventName end
    if routeView then return routeTargetName(subject, fallback) end
    return atlas.pointTargetLabel(subject, fallback)
end
local function placeLabel(subject)
    if not subject then return end
    local eventName = atlas.eventSourcePlace(atlas.eventPointSource(selected, subject), atlas.displayName)
    return eventName or atlas.sourcePlaceLabel(subject.map or subject.sourceMap, subject.place, subject.englishPlace, atlas.displayName)
end
local function locations()
    if not selected then return {} end
    local choice = currentChoice()
    local vendor = currentVendor()
    if choice and choice.waypoints then return choice.waypoints end
    if vendor then return vendor.waypoints or { vendor } end
    if not choice or choice.classification.state ~= "current" or choice.contextOnly or choice.covenantVariant
        or choice.tradingPost or choice.separateSource or choice.grant then return {} end
    if atlas.sourceNavigationHidden(selected, choice) then return {} end
    local points = atlas.mountLocations(selected, UnitGUID("player"), true)
    local detail = selected.sourceRequirements
    local view = currentSource()
    local quests = not detail and atlas.questRewardWaypoints(selected, choice, points)
    if quests then return ui.sourceWaypointPoints(quests), "quest" end
    if choice.questReward then return {} end

    if detail or choice.scopedPoints or view.factionRoute then
        local interaction = isInteractionRoute(view)
        local matching = {}
        local routeName = atlas.searchKey(pointName(view, "boss", true) or "")
        for _, point in ipairs(points) do
            local sameTarget = not detail or (point.npc == detail.npc and point.boss == detail.name) == interaction
            local faction = atlas.sourcePointFaction(point)
            local sameFaction = not view.faction or not faction or view.faction == faction
            local sameRoute = not choice.scopedPoints or view.npc and point.npc == view.npc
                or not (view.npc and point.npc) and view.sourceMap == point.map
                    and routeName ~= "" and atlas.searchKey(pointName(point, "boss", true) or "") == routeName
            if sameTarget and sameFaction and sameRoute then matching[#matching + 1] = point end
        end
        points = matching
    end

    local exact = ui.sourceWaypointPoints(points)
    if #exact == 0 and choice.classification.key == "loot" then
        local entrances = atlas.instanceEntrancePoints(view)
        if entrances then return entrances, "entrance" end
    end
    return selected.locations and points or exact
end
local function pointLocation(point, choice, view, vendor, navigationKind)
    if not point or vendor or navigationKind then return end
    local subtype = choice.classification.subtype
    local namedNPC = (subtype == "Сбор предметов" or subtype == "Рарка") and point.npc and point.boss
    if choice.waypoints or selected.locations or namedNPC or isInteractionRoute(view) or selected.hasSourcePanels and #sourceChoices <= 1 then
        return point
    end
end
local function buildSourceChoices(mount, cardView)
    local choices = atlas.mountSourceChoices(mount)
    if cardView then choices = atlas.calendarCardChoices(mount, choices, cardTabs.eventSelected) end
    for _, choice in ipairs(choices) do
        if choice.vendor and choice.vendor.waypoints then
            choice.vendor.waypoints = atlas.compactSourceWaypoints(choice.vendor.waypoints)
        end
        if choice.tradingPost then
            local description, price = ui.tradingPostDescription(choice.tradingPost, true)
            choice.view.decoratedSource = price and (description .. "\n" .. price) or description
        end
        local route = choice.classification
        choice.tabKey = choice.tabOverride or choice.islandExpedition and "islandExpedition" or choice.islandSalvage and "islandSalvage"
            or choice.covenantVariant and "covenant" or route.key
            or (route.state == "historical" and "history") or "unknown"
    end
    return choices
end
do
    local function onTabClick(self)
        local index = self.routeIndex or 0
        if self.key == cardTabs.active and (not self.routeIndex or index == vendorIndex) then return end
        cardTabs.awaitingVendorCalendar = nil
        cardTabs.active, vendorIndex, locationIndex = self.key, index, 0
        ui.hideTooltipIn(card)
        setFooter()
        atlas.refreshDetails(true)
    end
    local function hideTabTooltip(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    local function placeSourceBadge(badge, x, y)
        if badge.anchorX == x then return end
        badge:ClearAllPoints()
        badge:SetPoint("CENTER", cardTabs.sourceStrip, "TOPRIGHT", x, y)
        badge.anchorX = x
    end
    local function makeSaleBadge()
        local badge = CreateFrame("Frame", nil, card)
        badge:Hide()
        badge:SetSize(20, 34)
        badge:SetFrameLevel(card:GetFrameLevel() + 6)
        badge:EnableMouse(true)
        -- Only the artwork extends beyond the fixed hit area as the fabric moves.
        local icon = badge:CreateTexture(nil, "ARTWORK")
        icon:SetPoint("CENTER")
        icon:SetSize(28, 38)
        ui.setIcon(icon, "LimitedOffer")
        local phase, frameIndex = 0
        local function draw(index)
            if frameIndex == index then return end
            frameIndex = index
            local col, row = index % 8, math.floor(index / 8)
            icon:SetTexCoord(col / 8, (col + 1) / 8, row / 8, (row + 1) / 8)
        end
        local function stop(self)
            self:SetScript("OnUpdate", nil)
            phase = 0
            draw(0)
        end
        local function wave(self, elapsed)
            if ui.reduceMotion then stop(self); return end
            phase = (phase + elapsed * 25) % 64
            draw(math.floor(phase))
        end
        function badge:syncMotion()
            if ui.reduceMotion then stop(self)
            elseif not self:GetScript("OnUpdate") then self:SetScript("OnUpdate", wave) end
        end
        draw(0)
        badge:SetScript("OnShow", badge.syncMotion)
        badge:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(self.note)
            GameTooltip:Show()
        end)
        badge:SetScript("OnLeave", hideTabTooltip)
        badge:SetScript("OnHide", function(self)
            stop(self)
            hideTabTooltip(self)
        end)
        return badge
    end
    function cardTabs:updateSaleNote(note, x)
        if note then self.saleBadge = self.saleBadge or makeSaleBadge() end
        local badge = self.saleBadge
        if not badge then return end
        if badge.mountID ~= selected.id or badge.note ~= note then badge:Hide() end
        badge.mountID, badge.note = selected.id, note
        if not note then return end
        placeSourceBadge(badge, x, -3)
        if badge:IsVisible() then badge:syncMotion() else badge:Show() end
    end
    local tabUnderlines = {}
    local function makeTab(label, icon)
        local button = ui.tab(card, 0, 153, 124, 37, label, icon, onTabClick, .72, nil, tabUnderlines)
        ui.setFont(button.caption, 12)
        button:HookScript("OnEnter", function(self)
            local caption = self.caption
            if caption:GetUnboundedStringWidth() <= caption:GetWidth() then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(caption:GetText(), 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        button:HookScript("OnLeave", hideTabTooltip)
        button:HookScript("OnHide", hideTabTooltip)
        return button
    end
    for _, tab in ipairs(cardTabs) do
        tab.button = makeTab(tab.label, tab.icon)
        tab.button.key = tab.key
    end
    local routeTabs = { makeTab("", "Book"), makeTab("", "Book") }
    local function makeEventCalendar()
        local button = CreateFrame("Button", nil, card)
        button:SetSize(36, 36)
        button:SetPoint("CENTER", cardTabs.sourceStrip, "TOPRIGHT", -1, 2)
        button:SetFrameLevel(card:GetFrameLevel() + 6)
        local art = ui.calendarArtwork(button, 36)
        local glow = button:CreateTexture(nil, "BACKGROUND")
        glow:SetPoint("CENTER")
        glow:SetSize(62, 62)
        glow:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\SoftGlow.tga")
        glow:SetVertexColor(1, .66, .22)
        glow:SetBlendMode("ADD")
        local shimmer = button:CreateTexture(nil, "BORDER")
        shimmer:SetPoint("CENTER")
        shimmer:SetSize(58, 58)
        shimmer:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\EventClockRays.tga")
        shimmer:SetBlendMode("ADD")
        local pulse = shimmer:CreateAnimationGroup()
        pulse:SetLooping("REPEAT")
        for i = 1, 2 do
            local fade = pulse:CreateAnimation("Alpha")
            fade:SetFromAlpha(i == 1 and .18 or .80)
            fade:SetToAlpha(i == 1 and .80 or .18)
            fade:SetSmoothing("IN_OUT")
            fade:SetDuration(1.45)
            fade:SetOrder(i)
        end
        local function setGlow(self, hovered)
            glow:SetAlpha(hovered and self.toggle and .95 or self.selectedRoute and .68 or .40)
        end
        function button:update(name, active, toggle)
            self.name, self.toggle, self.selectedRoute = name, toggle, active
            self:Show()
            setGlow(self, self:IsMouseOver())
            shimmer:SetShown(toggle == true)
            if toggle and not pulse:IsPlaying() then pulse:Play()
            elseif not toggle and pulse:IsPlaying() then pulse:Stop() end
        end
        button:SetScript("OnClick", function(self)
            if not self.toggle or atlas.anniversaryActive() ~= true then return end
            cardTabs.eventSelected = not cardTabs.eventSelected
            cardTabs.active, vendorIndex, locationIndex = nil, 1, 0
            ui.hideTooltipIn(card)
            setFooter()
            atlas.refreshDetails(true)
            art:play()
        end)
        button:SetScript("OnEnter", function(self)
            setGlow(self, true)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(self.name)
            ui.tooltipLine(L("UI_ACTIVE"), unpack(ui.mint))
            if self.toggle then ui.tooltipLine(L("UI_OPEN_CARD_HINT"), unpack(ui.muted)) end
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function(self)
            setGlow(self, false)
            hideTabTooltip(self)
        end)
        button:SetScript("OnHide", function(self)
            pulse:Stop()
            hideTabTooltip(self)
        end)
        button:Hide()
        return button
    end
    local function makeMountGuideButton(details)
        local button = CreateFrame("Button", nil, card)
        button:SetSize(34, 34)
        button:SetFrameLevel(card:GetFrameLevel() + 6)
        button:RegisterForClicks("LeftButtonUp")
        local halo = button:CreateTexture(nil, "BACKGROUND")
        halo:SetPoint("CENTER")
        halo:SetSize(36, 36)
        halo:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\GuideScrollGlow.tga")
        halo:SetBlendMode("BLEND")
        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(halo)
        icon:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\GuideScroll.tga")
        local motion = button:CreateTexture(nil, "ARTWORK")
        motion:SetAllPoints(halo)
        motion:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\GuideScrollMotion.tga")
        motion:Hide()
        local progress, target, frameIndex = 0, 0, 0
        local function drawScroll(value)
            progress = value
            local index = math.floor(value * 31 + .5)
            if index == frameIndex then return end
            frameIndex = index
            -- Only the closed roll matches the original high-resolution icon and glow.
            halo:SetShown(index == 0)
            icon:SetShown(index == 0)
            motion:SetShown(index > 0)
            local col, row = index % 8, math.floor(index / 8)
            motion:SetTexCoord(col / 8, (col + 1) / 8, row / 4, (row + 1) / 4)
        end
        local function updateGlow()
            local window = details.noteWindow
            local active = window and window:IsShown() and window.guide == button.guide
            halo:SetAlpha(active and .95 or button:IsMouseOver() and .78 or .52)
            local finish = active and 1 or 0
            if target == finish then return end
            target = finish
            if ui.reduceMotion or not button:IsVisible() then
                ui.stopTransition(button)
                drawScroll(finish)
                return
            end
            local start = progress
            local duration = math.max(.08, math.abs(finish - start) * (active and .62 or .48))
            ui.transition(button, duration, function(t)
                drawScroll(start + (finish - start) * t)
            end)
        end
        button.updateGlow = updateGlow
        details.updateGuideGlow = updateGlow
        updateGlow()
        button:SetScript("OnClick", function(self)
            hideTabTooltip(self)
            details:openGuide(self.mount, self.guide, true)
        end)
        button:SetScript("OnEnter", function(self)
            updateGlow()
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(L("UI_NOTE"))
            ui.tooltipLine(L("UI_OPEN_GUIDE_HINT"), unpack(ui.muted))
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function(self)
            updateGlow()
            hideTabTooltip(self)
        end)
        button:SetScript("OnHide", function(self)
            hideTabTooltip(self)
            ui.stopTransition(self)
            drawScroll(target)
        end)
        return button
    end
    function cardTabs:updateSourceBadges(mount, details, saleNote)
        local guide = atlas.sourceMountGuide(mount, details.progressChoice)
        local x = (self.holidayName or self.windowBadge and self.windowBadge:IsShown()) and -41 or -1
        self:updateSaleNote(saleNote, guide and x - 40 or x)
        if guide then self.mountGuide = self.mountGuide or makeMountGuideButton(details) end
        local button = self.mountGuide
        if not button then return end
        local window = details.noteWindow
        if guide and guide.covenant and window and window:IsShown() and window.mount.id == mount.id
            and window.guide.covenant and window.guide ~= guide then
            window:open(mount, guide)
        end
        button.mount, button.guide = mount, guide
        if guide then placeSourceBadge(button, x, 2) end
        button:SetShown(guide ~= nil)
        button.updateGlow()
    end
    local function layoutTab(button, x, width)
        if x == button.layoutX and width == button:GetWidth() then return end
        button.layoutX = x
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", card, "TOPLEFT", x, -153)
        button:setTabWidth(width)
        button.caption:ClearAllPoints()
        button.caption:SetPoint("LEFT", button, "LEFT", 32, 0)
        button.caption:SetWidth(width - 38)
        button.glyph:ClearAllPoints()
        button.glyph:SetPoint("LEFT", button, "LEFT", 8, 0)
    end
    function cardTabs:select(choices, reset)
        local marketIndex, hasOtherRoute
        for index, choice in ipairs(choices) do
            local route = choice.classification
            if route.state == "current" and route.stock ~= "outOfRotation" then
                if choice.blackMarket or choice.editionShop then
                    marketIndex = index
                elseif not route.requirement then
                    hasOtherRoute = true
                end
            end
        end
        self.marketSource = nil
        if marketIndex then
            local market = table.remove(choices, marketIndex)
            if hasOtherRoute then self.marketSource = market.view
            else table.insert(choices, 1, market) end
        end
        local requested = atlas.catalogSourceChoice(choices, catalog.pointSearch)
        local grouped, firstRoute = {}, nil
        for _, choice in ipairs(choices) do
            local key = choice.tabKey
            local list = grouped[key] or {}
            list[#list + 1] = choice
            if choice == requested then
                self.active, vendorIndex, self.awaitingVendorCalendar = key, #list, nil
            end
            grouped[key] = list
            firstRoute = firstRoute or (not choice.classification.requirement and choice.tabKey)
        end
        local selectDefault = not requested and (reset or not grouped[self.active])
        if selectDefault then
            self.active = firstRoute or choices[1].tabKey
            vendorIndex, self.awaitingVendorCalendar = 0, nil
        end
        local previous = vendorIndex
        vendorIndex, self.awaitingVendorCalendar = atlas.sourcePageIndex(grouped[self.active],
            self.awaitingVendorCalendar and 0 or vendorIndex)
        if not selectDefault and vendorIndex ~= previous then locationIndex = 0 end
        local primaryChoices = #choices - (grouped.quantumCourser and 1 or 0) - (grouped.quantumChest and 1 or 0)
        local pair = primaryChoices == 2
            and choices[1].tabKey == choices[2].tabKey
            and not choices[1].covenantVariant and not choices[2].covenantVariant
            and not (choices[1].vendor and choices[2].vendor)
            and not (choices[1].calendarEntry and choices[2].calendarEntry)
        if self.holidayName then
            self.eventCalendar = self.eventCalendar or makeEventCalendar()
            self.eventCalendar:update(self.holidayName, self.eventSelected, self.canToggleEvent)
        elseif self.eventCalendar then
            self.eventCalendar:Hide()
        end
        local visible = {}
        for _, tab in ipairs(self) do
            local group = grouped[tab.key]
            if group and (not pair or group[1].quantumCourser) then
                if tab.key == "islandSalvage" then
                    tab.button.caption:SetText(#group[1].islandSalvage == 1 and "SOURCE_BAG" or tab.label)
                elseif group[1].keystoneChest then
                    tab.button.caption:SetText(group[1].routeCaption)
                elseif tab.key == "loot" then
                    local boss = #group == 1 and group[1].keystoneBoss and (group[1].view or selected)
                    tab.button.caption:SetText(boss and targetLabel(boss, true) or tab.label)
                    ui.setIcon(tab.button.glyph, boss and "Boss" or tab.icon)
                end
                visible[#visible + 1] = tab.button
            else
                tab.button:Hide()
            end
        end
        for index, button in ipairs(routeTabs) do
            if pair then
                local choice = choices[index]
                local view = choice.view or selected
                local label, icon = ui.sourceAppearance(choice.classification)
                local name = choice.routeCaption or targetLabel(view, true)
                button.key, button.routeIndex = choice.tabKey, index
                button.caption:SetText(name and name ~= "" and name or label)
                ui.setIcon(button.glyph, icon)
                table.insert(visible, index, button)
            else
                button:Hide()
            end
        end
        self.hasRouteTabs = pair
        local showTabs = #visible > 1
        self.bodyOffset = showTabs and 0 or -38
        self.rule:SetShown(showTabs)
        if not showTabs then
            if visible[1] then visible[1]:Hide() end
        else
            local total = 0
            for _, button in ipairs(visible) do
                button.desiredWidth = math.max(105, math.ceil(button.caption:GetUnboundedStringWidth()) + 43)
                total = total + button.desiredWidth
            end
            local x, fit = 8, math.min(1, (card:GetWidth() - 16) / total)
            for _, button in ipairs(visible) do
                local width = math.floor(button.desiredWidth * fit)
                layoutTab(button, x, width)
                button.caption:SetMaxLines((grouped.keystoneChest or grouped.quantumChest) and 2 or 1)
                button:setActive(button.key == self.active and (not button.routeIndex or vendorIndex == button.routeIndex))
                button:Show()
                x = x + width
            end
        end
        return grouped[self.active]
    end
end
function sourceMenu:prepare()
    if not sourceFilter and not self.open then return end
    if not self.categories then
        self.categories = { cursor = 1 }
    end
    local cache = self.categories
    if not cache.cursor or cache.pending or not page:IsVisible() then return end
    local function step()
        cache.pending = nil
        if self.categories ~= cache or not page:IsVisible() or not sourceFilter and not self.open then return end
        cache.cursor = atlas.indexSourceCategories(cache, cache.cursor, sourceFilter and 3 or 1)
        if cache.cursor then
            cache.pending = true
            C_Timer.After(0, step)
        end
        if sourceFilter and (not cache.cursor or not cache.nextRefresh or GetTime() >= cache.nextRefresh) then
            cache.nextRefresh = GetTime() + .25
            catalog.needsRefresh = true
            if not search.pending then refresh() end
        end
    end
    cache.pending = true
    C_Timer.After(0, step)
end
function sourceMenu:matches(mount, key)
    if not key then return true end
    if (key == "purchase" and atlas.auctionHouseItem(mount))
        or (key == "achievement" and mount.hasAchievement)
        or (key == "quest" and (mount.hasQuest or atlas.questAcquisitionChain(mount))) then return true end
    local available = self.categories[mount]
    if not available and mount == selected then
        available = atlas.catalogSourceCategories(mount)
        self.categories[mount] = available
    end
    return available and available[key] == true
end
local function groupName(group)
    local name = atlas.vendorTargetLabel(group, atlas.displayName)
    return name and name ~= "" and name or L("UI_SOURCE_NOT_LISTED")
end
local sourceRow = {}
local cardDetails
local sourceButton = ui.place(CreateFrame("Button", nil, card), card, 16, 158, 272, 48)
sourceButton:SetScript("OnClick", function(self, button)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    if sourceButton.questTarget then
        local target = sourceButton.questTarget
        if button == "LeftButton" then
            if IsShiftKeyDown() then atlas.linkSourceName(nil, sourceButton.targetLabel)
            elseif target.quest then
                atlas.openSourceReference("quest:" .. target.quest .. ":0", sourceButton.hitbox, target.questName)
            end
        end
        return
    end
    if button == "LeftButton" and IsShiftKeyDown() then
        local vendor, loc, view = currentVendor(), sourceLocation, currentSource()
        atlas.linkSourceName(not vendor and not loc and view or nil, sourceButton.targetLabel)
        return
    end
    if currentVendor() then return end
    local view = currentSource()
    if view.journalEncounter then setFooter(atlas.openSource(view)) end
end)
local source = ui.text(sourceButton, 0, 0, 272, 48, 16, "", ui.gold)
source.atlasGameText = true
source:SetMaxLines(2)
local bossCheck = ui.place(CreateFrame("Frame", nil, sourceButton), sourceButton, 244, 5, 28, 28)
bossCheck:EnableMouse(true)
local bossCheckIcon = ui.icon(bossCheck, 2, 2, 24, "ObjectiveComplete")
bossCheck:Hide()
bossCheck:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    ui.tooltipTitle(L(self.statusLabel or "UI_BOSS_DEFEATED"), unpack(ui.mint))
    if self.sharedAttempt then
        ui.tooltipLine(L("UI_SHARED_ATTEMPT_HINT"), 1, 1, 1, true)
    end
    GameTooltip:Show()
end)
local function hideBossTooltip(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end
bossCheck:SetScript("OnLeave", hideBossTooltip)
bossCheck:SetScript("OnHide", hideBossTooltip)
local function refreshBossCheck(view, visible, point, progress)
    local killed = false
    local statusLabel, sharedAttempt = "UI_BOSS_DEFEATED", false
    local choice = currentChoice()
    if visible and choice and choice.calendarEntry then
        point = choice.calendarEntry
        progress = point.kind == "loot" and choice.planTarget
            and atlas.planOpportunityProgress(choice.planTarget, UnitGUID("player"))
    elseif visible and not point and atlas.bossLockout then
        local route = selected.encounter and #sourceChoices <= 1 and selected or view
        killed = (view.sourceKind == "Босс" or (route == selected and selected.encounter))
            and atlas.bossLockout(selected, route) == "boss" or false
    end
    if visible and point and point.npc and progress then
        for _, entry in ipairs(progress.entries or {}) do
            for _, npc in ipairs(entry.npcs or {}) do
                if npc == point.npc and entry.state == "attempt" then
                    killed, statusLabel = true, "UI_ATTEMPT_USED"
                    sharedAttempt = #entry.npcs > 1
                end
            end
        end
    end
    bossCheck.statusLabel = statusLabel
    bossCheck.sharedAttempt = sharedAttempt
    ui.setIcon(bossCheckIcon, sharedAttempt and "Lock" or "ObjectiveComplete")
    if killed and GameTooltip:IsOwned(bossCheck) then
        ui.tooltipTitle(L(statusLabel), unpack(ui.mint))
        if sharedAttempt then
            ui.tooltipLine(L("UI_SHARED_ATTEMPT_HINT"), 1, 1, 1, true)
        end
        GameTooltip:Show()
    end
    local width = sourceButton:GetWidth()
    local leading = sourceButton.portraitInset or 0
    if bossCheck:IsShown() ~= killed or bossCheck.layoutWidth ~= width or bossCheck.layoutHeight ~= sourceButton:GetHeight()
        or bossCheck.layoutLeading ~= leading then
        bossCheck.layoutWidth = width
        bossCheck.layoutHeight = sourceButton:GetHeight()
        bossCheck.layoutLeading = leading
        bossCheck:SetShown(killed)
        bossCheck:ClearAllPoints()
        ui.place(bossCheck, sourceButton, width - 28, (sourceButton:GetHeight() - 28) / 2, 28, 28)
        source:ClearAllPoints()
        ui.place(source, sourceButton, leading, 0, width - leading - (killed and 36 or 0), sourceButton:GetHeight())
    end
    source:SetTextColor(unpack(killed and ui.muted or ui.gold))
    if killed then source:SetShadowColor(0, 0, 0, 1) end
end
local sourceProgress
sourceButton.atlasTradingPostSource = true
sourceButton:SetScript("OnEnter", function(self)
    local view = currentSource()
    ui.journalShareHint:showFor(self)
    if sourceButton.questTarget then return end
    if not bossCheck:IsShown() and not currentVendor() and view.journalEncounter then
        source:SetTextColor(1, .91, .65)
    end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    local point = sourceLocation
    local vendor = currentVendor()
    if vendor then
        local active = vendor.waypoints and vendor.waypoints[locationIndex] or vendor
        ui.tooltipTitle(sourceButton.targetLabel)
        local place = atlas.vendorPlaceLabel(active, atlas.displayName)
        if place and place ~= "" then ui.tooltipLine(place, 1, 1, 1, true) end
        local condition = atlas.sourcePointCondition(active)
        condition = condition and ui.extraCardText(cardDetails, atlas.displaySourceText(condition))
        if condition then ui.tooltipSourceText(condition, ui.gold) end
        local offer = selected and selected.vendorTokenOffer
        if offer and offer.previousAchievement then
            local previousName
            if GetAchievementInfo then
                local ok, _, name = pcall(GetAchievementInfo, offer.previousAchievement)
                if ok and not (issecretvalue and issecretvalue(name)) and type(name) == "string" and name ~= "" then previousName = name end
            end
            if not previousName then
                local raw = atlas.getLocale() == "ruRU" and offer.journalSource or offer.englishJournalSource
                previousName = atlas.normalizeSource(raw or ""):match("^[^:\n]+:%s*([^\n]+)")
            end
            if previousName and previousName ~= "" then
                ui.tooltipLine(" ")
                ui.tooltipSourceText(L("SOURCE_PREVIOUSLY_AVAILABLE", previousName), ui.muted)
            end
        end
    elseif currentChoice() and currentChoice().separated and not point then
        ui.tooltipTitle(view.journalEncounter and L("UI_OPEN_BOSS_IN_GUIDE") or sourceButton.targetLabel)
        local text = atlas.displaySourceText(atlas.normalizeSource(view.journalSourceRaw or ""))
        text = ui.extraCardText(cardDetails, atlas.sourceGuideText(selected, text))
        if text then ui.tooltipSourceText(text)
        elseif view.place then ui.tooltipLine(placeLabel(view), 1, 1, 1, true) end
    elseif point then
        ui.tooltipTitle(sourceButton.targetLabel)
        ui.tooltipLine(placeLabel(point))
        ui.tooltipRareLocation(point)
        local condition = atlas.sourcePointCondition(point)
        condition = condition and ui.extraCardText(cardDetails, atlas.displaySourceText(condition))
        if condition then
            ui.tooltipLine(" ")
            ui.tooltipSourceText(condition, ui.gold)
        end
    elseif view.journalEncounter then
        ui.tooltipTitle(L("UI_OPEN_BOSS_IN_GUIDE"))
        if source:IsTruncated() or source:GetUnboundedStringWidth() > source:GetWidth() then
            ui.tooltipLine(sourceButton.targetLabel, 1, 1, 1, true)
        end
    else
        ui.tooltipTitle(sourceButton.targetLabel)
        ui.tooltipLine(placeLabel(view), 1, 1, 1, true)
    end
    local stages = not vendor and view.trackingCompatible ~= false and atlas.attemptStages[selected.id]
    local condition = stages and atlas.sourcePointCondition(stages.reward)
    condition = condition and ui.extraCardText(cardDetails, atlas.sourceInlineLinks(condition))
    if condition then
        ui.tooltipLine(" ")
        ui.tooltipSourceText(condition, ui.gold)
    end
    ui.tooltipSourceAlternatives(ui.sourceAlternatives(selected))
    GameTooltip:Show()
end)
local function leaveSource(self)
    ui.journalShareHint:hideFor(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    source:SetTextColor(unpack(bossCheck:IsShown() and ui.muted or ui.gold))
    source:SetShadowColor(0, 0, 0, 1)
end
sourceButton:SetScript("OnLeave", leaveSource)
sourceButton:SetScript("OnHide", leaveSource)
do
    local target = CreateFrame("Button", nil, sourceButton)
    local portrait, border = ui.squareIcon(sourceButton, 0, 0, 42)
    border:ClearAllPoints()
    border:SetPoint("LEFT", sourceButton, "LEFT")
    local glyphIcon = sourceButton:CreateTexture(nil, "ARTWORK")
    glyphIcon:SetSize(23, 23)
    glyphIcon:SetPoint("LEFT", sourceButton, "LEFT", 4, 0)
    border:Hide()
    portrait:Hide()
    glyphIcon:Hide()
    target.atlasTradingPostSource = true
    for _, script in ipairs({ "OnClick", "OnEnter", "OnLeave", "OnHide" }) do
        target:SetScript(script, sourceButton:GetScript(script))
        sourceButton:SetScript(script, nil)
    end
    sourceButton:EnableMouse(false)
    sourceButton.hitbox = target
    local model, requestedNPC
    local modelDisplays = {}
    local watchingPortrait = false
    local function watchPortrait(watch)
        if watchingPortrait == watch then return end
        watchingPortrait = watch
        if watch then
            sourceButton:RegisterEvent("UNIT_PORTRAIT_UPDATE")
            sourceButton:RegisterEvent("PORTRAITS_UPDATED")
        else
            sourceButton:UnregisterEvent("UNIT_PORTRAIT_UPDATE")
            sourceButton:UnregisterEvent("PORTRAITS_UPDATED")
        end
    end
    sourceButton:SetScript("OnEvent", function(self, _, changedUnit)
        if not self:IsVisible() or (issecretvalue and issecretvalue(changedUnit)) then return end
        local unit = portrait.unit
        if changedUnit and changedUnit ~= unit then return end
        if unit then
            local guid = UnitGUID(unit)
            if (issecretvalue and issecretvalue(guid)) or guid ~= portrait.guid then
                atlas.refreshDetails(true)
            else
                SetPortraitTexture(portrait, unit)
            end
        elseif portrait.displayID and not portrait.file then
            SetPortraitTextureFromCreatureDisplayID(portrait, portrait.displayID)
        end
    end)
    local function clearModel()
        if not requestedNPC then return end
        requestedNPC = nil
        model:SetScript("OnModelLoaded", nil)
        model:ClearModel()
        model:Hide()
    end
    sourceButton:HookScript("OnHide", function()
        watchPortrait(false)
        clearModel()
    end)
    sourceButton:HookScript("OnShow", function()
        watchPortrait(not portrait.file and (portrait.unit ~= nil or portrait.displayID ~= nil))
    end)
    local function lookupModel(npc)
        if requestedNPC ~= npc then clearModel() end
        if not npc or modelDisplays[npc] or npc == requestedNPC then return modelDisplays[npc] end
        if not model then
            model = CreateFrame("PlayerModel", nil, sourceButton)
            model:SetSize(1, 1)
            model:SetPoint("CENTER")
            model:SetAlpha(0)
            model:EnableMouse(false)
        end
        requestedNPC = npc
        local loading = true
        local function readDisplay()
            if npc ~= requestedNPC or model:GetScript("OnModelLoaded") ~= readDisplay then return end
            local display = model:GetDisplayInfo()
            if (issecretvalue and issecretvalue(display)) or type(display) ~= "number" or display <= 0 then return end
            modelDisplays[npc] = display
            clearModel()
            if not loading and sourceButton:IsVisible() then atlas.refreshDetails(true) end
        end
        model:Show()
        model:SetScript("OnModelLoaded", readDisplay)
        model:SetCreature(npc)
        readDisplay()
        loading = false
        return modelDisplays[npc]
    end
    function sourceButton:updatePortrait(visible, mount, view, point, glyph, container)
        local file, displayID, aspect, unit, guid, npc
        if visible and container and C_Item and C_Item.GetItemIconByID then
            file = C_Item.GetItemIconByID(container.item)
        end
        if visible and not file and atlas.sourcePortrait then
            file, displayID, aspect, unit, guid, npc = atlas.sourcePortrait(mount, view, point)
        end
        local modelDisplay = lookupModel(SetPortraitTextureFromCreatureDisplayID and npc)
        displayID = displayID or modelDisplay
        local hasPortrait = file ~= nil or unit ~= nil or displayID ~= nil and SetPortraitTextureFromCreatureDisplayID ~= nil
        local fallback = visible and not hasPortrait and glyph or nil
        portrait.unit = unit
        if portrait.file ~= file or portrait.displayID ~= displayID or portrait.guid ~= guid then
            portrait.file, portrait.displayID, portrait.guid = file, displayID, guid
            portrait:SetTexture(nil)
            portrait:SetTexCoord(0, 1, 0, 1)
            if unit then
                SetPortraitTexture(portrait, unit)
                portrait:SetTexCoord(.16, .84, .16, .84)
            elseif file then
                portrait:SetTexture(file)
                if type(aspect) == "number" and aspect > 1 then
                    local edge = (1 - 1 / aspect) / 2
                    portrait:SetTexCoord(edge, 1 - edge, 0, 1)
                end
            elseif displayID and SetPortraitTextureFromCreatureDisplayID then
                SetPortraitTextureFromCreatureDisplayID(portrait, displayID)
                -- Sample the square inside the circular creature portrait.
                portrait:SetTexCoord(.16, .84, .16, .84)
            end
        end
        self.portraitInset = hasPortrait and 52 or fallback and 39 or 0
        if fallback and glyphIcon.glyph ~= fallback then
            ui.setIcon(glyphIcon, fallback)
            glyphIcon.glyph = fallback
        end
        border:SetShown(hasPortrait)
        portrait:SetShown(hasPortrait)
        glyphIcon:SetShown(fallback ~= nil)
        watchPortrait(self:IsVisible() and not file and (unit ~= nil or displayID ~= nil))
    end
    function sourceButton:updateHitbox(visible)
        local measured = source.GetWrappedWidth and source:GetWrappedWidth() or source:GetStringWidth()
        local leading = self.portraitInset or 0
        local width = leading + math.min(source:GetWidth(), measured + 6)
        local height = leading > 0 and self:GetHeight() or math.min(source:GetHeight(), source:GetStringHeight() + 4)
        target:ClearAllPoints()
        ui.place(target, self, 0, (self:GetHeight() - height) / 2, math.max(1, width), math.max(1, height))
        target:SetShown(visible and width > 6 and height > 4)
        if GameTooltip:IsOwned(target) and not target:IsMouseOver() then leaveSource(target) end
    end
end
local placeArea = {}
local function placeLink()
    local view = currentSource()
    return not currentVendor() and view and view.journalInstance and view or nil
end
local function hidePlaceTooltip(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end
local function setFieldIcon(texture, name, x, y, parent)
    -- Native map icons include transparent margins. Keep their aspect ratio
    -- while giving the visible glyph the same height as the other headings.
    local size = ({ Boss = 23, Rare = 28, Vendor = 22, Shop = 32, Raid = 32, Dungeon = 32,
        Place = 32, Chance = 23, Quest = 22, Bookmark = 16 })[name] or 20
    local width = name == "Shop" and size * 64 / 82 or size
    texture:ClearAllPoints()
    ui.place(texture, parent or card, x + 11 - width / 2, y + 9.5 - size / 2, width, size)
    ui.setIcon(texture, name)
end
sourceProgress = ui.place(CreateFrame("Frame", nil, card), card, 205, 158, 62, 22)
sourceProgress:EnableMouse(true)
ui.icon(sourceProgress, 0, 3, 16, "Calendar")
sourceProgress.label = ui.text(sourceProgress, 20, 0, 42, 22, 12, "", ui.mint)
sourceProgress.label:SetJustifyH("RIGHT")
sourceProgress:SetScript("OnEnter", function(self)
    local progress = self.progress
    if not progress then return end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    ui.tooltipTitle(L("SOURCE_ATTEMPTS_ON_THIS_CHARACTER"))
    ui.tooltipLine(L(progress.frequency == "weekly" and "UI_WEEKLY" or "UI_DAILY"), unpack(ui.muted))
    ui.tooltipLine(L("SETTINGS_CHARACTER") .. ": " .. (UnitName("player") or ""), 1, 1, 1)
    ui.tooltipLine(L("UI_COMPLETED_COUNT", progress.completedAttempts, progress.totalAttempts), 1, 1, 1)
    ui.tooltipLine(L("UI_AVAILABLE") .. ": " .. (progress.totalAttempts - progress.completedAttempts), unpack(ui.muted))
    GameTooltip:Show()
end)
sourceProgress:SetScript("OnLeave", function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
sourceProgress:SetScript("OnHide", function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
local detailArea = ui.place(CreateFrame("Frame", nil, card), card, 16, 328, 632, 58)
local detail = ui.text(detailArea, 0, 0, 632, 58, 13, "", ui.muted)
detail:SetJustifyV("TOP")
detailArea:Hide()
local sourcePager = ui.place(CreateFrame("Frame", nil, card), card, 560, 160, 92, 21)
sourcePager:SetFrameLevel(card:GetFrameLevel() + 5)
local counter = ui.text(sourcePager, 23, 0, 46, 21, 12, "", ui.muted)
counter:SetJustifyH("CENTER")
local navigationReserve = 118
local function cycle(delta, pointOnly)
    local changingSource = not pointOnly and #sourceChoices > 1
    if changingSource then
        vendorIndex = (vendorIndex - 1 + delta) % #sourceChoices + 1
        locationIndex = 0
    else
        local count = placeArea.navigationCount or 0
        if count < 2 then return end
        locationIndex = (locationIndex - 1 + delta) % count + 1
    end
    cardTabs.awaitingVendorCalendar = nil
    ui.hideTooltipIn(card)
    setFooter()
    atlas.refreshDetails(not changingSource)
end
ui.pagerArrow(sourcePager, 0, 23, 21, -1, cycle)
ui.pagerArrow(sourcePager, 69, 23, 21, 1, cycle)

do
    local navigationLevel = card:GetFrameLevel() + 3
    local pager = ui.pointPager(card, 548, 158, function(step) cycle(step, true) end)
    local coords = ui.waypointButton(card, function(self, button)
        if not self.point then return end
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        local message = ui.waypointAction({ id = selected.id, spell = selected.spell }, self.point, self.points, button)
        if button ~= "RightButton" or message then setFooter(message) end
    end, function(point)
        if point.entrance and point.place then ui.tooltipLine(placeLabel(point)) end
        local condition = atlas.sourcePointCondition(point)
        condition = condition and ui.extraCardText(cardDetails, atlas.displaySourceText(condition))
        if condition then ui.tooltipSourceText(condition) end
        ui.tooltipRareLocation(point)
    end)
    coords:SetFrameLevel(navigationLevel + 1)
    placeArea.waypoint = coords
    function placeArea:updateNavigation(point, count, points, x, y, hasSourcePager)
        self.navigationCount = count
        local exact = point and point.navigation ~= false and atlas.hasSourceCoordinates(point)
        local multiple = count > 1
        local pointKey = point and table.concat({ tostring(selected and selected.id), tostring(point.map), tostring(point.npc),
            tostring(point.x), tostring(point.y), point.boss or point.name or "", point.place or "",
            point.kind or "", atlas.sourcePointCondition(point) or "" }, ":")
        local changed = self.navigationKey ~= pointKey
        self.navigationKey = pointKey
        if changed then coords:clearTooltip() end
        pager:ClearAllPoints()
        local hasCoordinateLine = exact or multiple and ui.waypointGroupSize(points) > 0
        pager:SetPoint("TOPLEFT", card, "TOPLEFT", x + navigationReserve - pager:GetWidth(), -(y + (hasCoordinateLine and 0 or 13)))
        local showPager = multiple or exact and not hasSourcePager
        pager:SetShown(showPager)
        pager:setPage(locationIndex, count)
        coords:ClearAllPoints()
        if showPager then
            coords:SetPoint("TOP", pager, "BOTTOM")
        else
            coords:SetPoint("TOPRIGHT", card, "TOPLEFT", x + navigationReserve, -(y + 7))
        end
        coords.point = exact and point or nil
        coords.points = exact and points or nil
        coords:SetShown(exact == true)
        coords:SetEnabled(exact == true)
        coords:setCoordinates(exact and ("%.1f, %.1f"):format(point.x * 100, point.y * 100) or "")
        if GameTooltip:IsShown() and GameTooltip:IsOwned(coords) then coords:refreshTooltip() end
    end
end

local summary = {}
do
    local labelY, valueY, valueHeight = 114, 130, 20
    local iconY = (labelY + valueY + valueHeight) / 2 - 9.5
    function summary:setIcon(key, name)
        local slot = self[key]
        if slot.iconName == name then return end
        slot.iconName = name
        setFieldIcon(slot.icon, name, slot.x, iconY)
    end
    local chancePadding, chanceTextOffset = 10, 27
    local fields = {
        { "kind", 13, "Boss", "SOURCE_SOURCE", 25, 6 },
        { "place", 14, "Place", "UI_LOCATION" },
        { "chance", chancePadding, "Chance", "UI_CHANCE", chanceTextOffset, chancePadding },
        { "status", 8, "Bookmark", "UI_STATUS", 24, 2 },
    }
    local dividers = {}
    for i = 1, #fields do
        dividers[i] = ui.fill(card, 0, 120, 1, 23, { .30, .38, .42, .66 })
        dividers[i]:SetDrawLayer("BORDER")
    end
    local function positionDivider(index, x)
        local divider = dividers[index]
        divider:ClearAllPoints()
        divider:SetPoint("TOPLEFT", card, "TOPLEFT", x, -120)
        divider:Show()
    end
    local function hideValueTooltip(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    local function showValueTooltip(self)
        local text = self.atlasSummaryValue
        if not text:IsTruncated() and text:GetUnboundedStringWidth() <= text:GetWidth() then
            hideValueTooltip(self)
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(text:GetText(), 1, 1, 1, 1, true)
        GameTooltip:Show()
    end
    for _, field in ipairs(fields) do
        local iconX, x, width = field[2], field[2] + 29, 120
        local label = ui.text(card, x, labelY, width, 19, 11, field[4], ui.muted)
        label:SetMaxLines(1)
        local valueArea = ui.place(CreateFrame("Frame", nil, card), card, x, valueY, width, valueHeight)
        valueArea:SetClipsChildren(true)
        local value = ui.text(valueArea, 0, 0, width, valueHeight, 14, "")
        value:SetWordWrap(false)
        value:SetMaxLines(1)
        value.atlasGameText = field[1] == "place"
        summary[field[1]] = { x = iconX, icon = card:CreateTexture(nil, "ARTWORK"), value = value,
            label = label, valueArea = valueArea }
        summary:setIcon(field[1], field[3])
        if field[1] == "place" then
            summary.place.hitbox = ui.locationLink(value)
            local hitbox = summary.place.hitbox
            hitbox.atlasSummaryValue = value
            hitbox:HookScript("OnEnter", function(self) ui.journalShareHint:showFor(self) end)
            hitbox:HookScript("OnLeave", function(self) ui.journalShareHint:hideFor(self) end)
            hitbox:HookScript("OnHide", function(self) ui.journalShareHint:hideFor(self) end)
            local openMap = hitbox:GetScript("OnClick")
            hitbox:SetScript("OnClick", function(self, button)
                if button == "LeftButton" and IsShiftKeyDown() then
                    local loc, vendor = sourceLocation, currentVendor()
                    atlas.linkSourceName(not vendor and not loc and currentSource() or nil, self.locationText, true)
                elseif self.mapID then openMap(self, button)
                elseif placeLink() then setFooter(atlas.openPlace(placeLink())) end
            end)
        elseif field[1] ~= "chance" then
            local hitbox = ui.textTarget(value)
            summary[field[1]].hitbox = hitbox
            hitbox.atlasSummaryValue = value
            hitbox:SetScript("OnEnter", showValueTooltip)
            hitbox:SetScript("OnLeave", hideValueTooltip)
            hitbox:SetScript("OnHide", hideValueTooltip)
        end
    end
    local marketSize = 22
    local function marketBadge(icon)
        local badge = CreateFrame("Frame", nil, card)
        badge:EnableMouse(true)
        badge:Hide()
        badge.icon = ui.icon(badge, 3, 3, 16, icon)
        badge:SetScript("OnEnter", function(self)
            if not self.description then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(L("SOURCE_OTHER_WAYS_TO_OBTAIN"))
            ui.tooltipSourceText(self.description)
            GameTooltip:Show()
        end)
        badge:SetScript("OnLeave", hideValueTooltip)
        badge:SetScript("OnHide", hideValueTooltip)
        return badge
    end
    local market, auction = marketBadge("Vendor"), marketBadge("Auction")
    local shop = market:CreateTexture(nil, "ARTWORK")
    setFieldIcon(shop, "Shop", 0, 1.5, market)
    summary.kind.blackMarket, summary.kind.auction = market, auction
    local respawnTextX = chancePadding + chanceTextOffset
    local respawn = CreateFrame("Frame", nil, card)
    summary.respawn = respawn
    respawn:EnableMouse(true)
    respawn:Hide()
    local clock = respawn:CreateTexture(nil, "ARTWORK")
    ui.place(clock, respawn, chancePadding + 2, 11, 18, 18)
    clock:SetTexture("Interface\\Icons\\Spell_Holy_BorrowedTime")
    respawn.label = ui.text(respawn, respawnTextX, labelY - 112, 80, 19, 11, "UI_RESPAWN", ui.muted)
    respawn.label:SetMaxLines(1)
    respawn.value = ui.text(respawn, respawnTextX, valueY - 112, 80, valueHeight, 14, "")
    respawn.value:SetWordWrap(false)
    respawn.value:SetMaxLines(1)
    local windowTitles = {
        glimmerogg = "UI_SPAWN_WINDOW", beledar = "UI_BELEDARS_SHADOW",
        kraulok = "UI_KRAULOK_ACTIVE_WEEK", mogu = "UI_MOGU_ASSAULT",
        amathet = "UI_AMATHET_ASSAULT", aqir = "UI_AQIR_ASSAULT",
        timeRift = "UI_TIME_RIFTS", researchers = "UI_RESEARCHERS_UNDER_FIRE",
        bigDig = "UI_THE_BIG_DIG", tormentors = "UI_TORMENTORS_OF_TORGHAST",
    }
    local rotationTitles = {
        dreamsurge = "UI_DREAMSURGE", abundance = "UI_ABUNDANCE", grandHunt = "UI_GRAND_HUNT",
        primalStorm = "UI_PRIMAL_STORMS", sirenIsle = "UI_SIREN_ISLE_INVASION",
        ritualSite = "UI_RITUAL_SITE",
        echero = "UI_LEGION_ARCHAEOLOGY", kosumoth = "UI_KOSUMOTHS_REWARD", fishingDerby = "UI_HALLOWFALL_FISHING_DERBY",
        stormarion = "UI_STORMARION_ASSAULT", communityFeast = "UI_COMMUNITY_FEAST", stormsFury = "UI_THE_STORMS_FURY",
        voidAssault = "UI_VOID_ASSAULTS", spiralIsle = "UI_CURSED_SURGE", atalWatch = "UI_TEMPLE_PATROLS",
    }
    local activityPhases = {
        cooking = "UI_COOKING_THE_SOUP", soon = "UI_THE_FEAST_STARTS_SOON", served = "UI_THE_SOUP_IS_READY",
        gather = "UI_GATHERING_CORES", prepare = "UI_PREPARING_DEFENSES", defend = "UI_DEFENDING_THE_CITADEL",
        active = "UI_EVENT_IN_PROGRESS",
    }
    local ritualSites = { [2437] = "UI_BROKEN_THRONE", [2395] = "UI_DAGGERSPINE_POINT" }
    local invaders = { vrykul = "UI_VRYKUL", pirates = "UI_PIRATES", naga = "UI_NAGA" }
    local stormNames = { air = "UI_AIR", earth = "UI_EARTH", fire = "UI_FIRE", water = "UI_WATER" }
    local function rotationTime(seconds, label)
        if seconds and seconds > 0 then
            ui.tooltipLine(L(label or "UI_CHANGES_IN", SecondsToTime(seconds)), unpack(ui.paper))
        end
    end
    local function zoneRotationTooltip(key)
        local badge = cardTabs.windowBadge
        if key == "dreamsurge" and (not badge.surgeHover or badge.surgeHover.mount ~= selected) then
            badge.surgeHover = { mount = selected }
        end
        local zones = atlas.zoneRotationInfo(key, badge.surgeHover)
        if key == "voidAssault" then
            local rituals = atlas.zoneRotationInfo("ritualSite")
            local site = rituals and ritualSites[rituals[1].map]
            local zone = zones and atlas.guideZoneName(zones[1].map)
            if not (zone or site) then return end
            ui.tooltipTitle(L(rotationTitles[key]), unpack(ui.gold))
            if zone then ui.tooltipLine(zone, unpack(ui.paper)) end
            if site then ui.tooltipLine(L("UI_RITUAL_SITE_NAME", L(site)), unpack(ui.paper)) end
            rotationTime(zones and zones[1].remaining or rituals and rituals[1].remaining)
            return true
        end
        if not zones or not zones[1] then return end
        local title = key == "spiralIsle" and zones[1].name or L(rotationTitles[key])
        ui.tooltipTitle(title, unpack(ui.gold))
        for _, zone in ipairs(zones) do
            if key == "ritualSite" then
                local required = atlas.sourceWindows[selected.id].entrance
                if not ritualSites[zone.map] then return end
                ui.tooltipLine(L(ritualSites[zone.map]), unpack(ui.paper))
                if required and zone.map ~= required then
                    ui.tooltipLine(L("UI_REQUIRED", L(ritualSites[required])), 1, .32, .32)
                end
            elseif key == "spiralIsle" or key == "atalWatch" then
                if zone.x then
                    ui.tooltipLine(("%.1f, %.1f"):format(zone.x * 100, zone.y * 100), unpack(ui.paper))
                elseif not zone.name then
                    ui.tooltipLine(L("UI_EVENT_IN_PROGRESS"), unpack(ui.paper))
                end
            elseif key == "sirenIsle" then
                if not invaders[zone.faction] then return end
                ui.tooltipLine(L(invaders[zone.faction]), unpack(ui.paper))
            else
                local place = atlas.guideZoneName(zone.map)
                if not place then return end
                if key == "primalStorm" and stormNames[zone.element] then
                    place = place .. " - " .. L(stormNames[zone.element])
                end
                ui.tooltipLine(place, unpack(ui.paper))
            end
            rotationTime(zone.remaining, (key == "primalStorm" or key == "spiralIsle") and "UI_WINDOW_ENDS_IN" or nil)
            if selected.id == 1645 then rotationTime(zone.portal, "UI_NEXT_MAJOR_PORTAL_IN") end
        end
        return true
    end
    -- HandyNotes: Shadowlands (zones/Maw.lua). The assault suggests a start
    -- point, not the charger's current position or its respawn time.
    local chargerStarts = { [1] = 3, [2] = 1, [3] = 1, [4] = 2 }
    local function mawRotationTooltip()
        local attacker, remaining = atlas.mawAssault()
        if not attacker then return end
        ui.tooltipTitle(attacker.title or L("UI_COVENANT_ASSAULT", attacker.name), unpack(ui.gold))
        rotationTime(remaining)
        if selected.id == 1502 then
            local point = atlas.navigationPoints[1502][chargerStarts[attacker.id]]
            if point then
                ui.tooltipLine(L("UI_POSSIBLE_SPAWN_POINT", point.x * 100, point.y * 100), unpack(ui.paper))
            end
        elseif selected.id == 1503 then
            local required = atlas.sourceWindows[selected.id].covenant
            if attacker.id ~= required then
                ui.tooltipLine(L("UI_REQUIRED_COVENANT_ASSAULT", atlas.covenantName(required)), 1, .32, .32)
            else
                ui.tooltipLine(L("UI_CHECK_AVAILABILITY", atlas.sourceQuestReference(63545) or atlas.questPlaceholder(63545)), unpack(ui.paper))
            end
        elseif selected.id == 1441 then
            if attacker.id == 4 then
                ui.tooltipLine(L("UI_THE_RUNE_PLATFORM_IS_UNAVAILABLE"), 1, .32, .32)
            elseif attacker.id == 1 then
                local npc = atlas.guideNpcName(atlas.mountGuides[1441].points[9])
                if npc then ui.tooltipLine(L("UI_CURRENTLY_ABSENT", npc), 1, .32, .32) end
            end
        end
        return true
    end
    local function rotationTooltip(key)
        if key == "echero" or key == "kosumoth" or key == "fishingDerby" then
            local info = atlas.legacyRotationInfo(key)
            if not info then return end
            ui.tooltipTitle(L(rotationTitles[key]), unpack(ui.gold))
            if key == "kosumoth" then
                ui.tooltipLine(L(info.active and "UI_CURRENT_REWARD_MOUNT" or "UI_CURRENT_REWARD_PET"), unpack(ui.paper))
                rotationTime(info.remaining)
            else
                rotationTime(info.remaining, info.active and "UI_WINDOW_ENDS_IN" or "UI_STARTS_IN")
            end
            return true
        end
        if key == "stormarion" or key == "communityFeast" or key == "stormsFury" then
            local info = atlas.activityRotationInfo(key)
            if not info then return end
            ui.tooltipTitle(L(rotationTitles[key]), unpack(ui.gold))
            if not info.upcoming then ui.tooltipLine(L(activityPhases[info.phase]), unpack(ui.paper)) end
            rotationTime(info.remaining, info.upcoming and "UI_STARTS_IN"
                or key == "stormsFury" and "UI_WINDOW_ENDS_IN" or "UI_PHASE_CHANGES_IN")
            return true
        end
        if key == "mawRoute" then return mawRotationTooltip() end
        if key == "warfront" then
            local front = atlas.warfrontRotationInfo(atlas.warfrontLoot[selected.id].front)
            if not front then return end
            ui.tooltipTitle(L(front.owner == "Alliance" and "UI_ALLIANCE_CONTROL" or "UI_HORDE_CONTROL"), unpack(ui.gold))
            if front.phase then
                ui.tooltipLine(L(front.phase == "contribution" and "UI_CONTRIBUTIONS" or "UI_ASSAULT"), unpack(ui.paper))
            end
            rotationTime(front.remaining, "UI_PHASE_CHANGES_IN")
            return true
        elseif key == "shadehoundHunt" then
            local active, remaining = atlas.shadehoundHuntWindow(atlas.rotationLoot[selected.id])
            if not active then return end
            ui.tooltipTitle(L("UI_HUNT_SHADEHOUNDS_IS_ACTIVE"), unpack(ui.gold))
            rotationTime(remaining, "UI_WINDOW_ENDS_IN")
            return true
        end
        return zoneRotationTooltip(key)
    end
    local function showRespawnTooltip(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        local key = self.windowKey
        if rotationTitles[key] or key == "warfront" or key == "mawRoute" or key == "shadehoundHunt" then
            if not rotationTooltip(key) then
                ui.tooltipTitle(L("UI_AVAILABILITY_UNKNOWN"), unpack(ui.muted))
            end
            GameTooltip:Show()
            return
        end
        if key == "showdown" then
            local active, upcoming, remaining = atlas.showdownRotation()
            local currentName = active and atlas.mapName(active)
            local nextName = upcoming and atlas.mapName(upcoming)
            if currentName and nextName then
                ui.tooltipTitle(L("UI_EVENT_ACTIVE", currentName), unpack(ui.gold))
                ui.tooltipLine(L("UI_EVENT_OPENS_IN", nextName, SecondsToTime(remaining)), unpack(ui.paper))
            else
                ui.tooltipTitle(L("UI_AVAILABILITY_UNKNOWN"), unpack(ui.muted))
            end
            GameTooltip:Show()
            return
        end
        if key == "mawAssault" then
            local attacker, remaining = self:updateAssault()
            if attacker then
                ui.tooltipTitle(attacker.title or attacker.name, 1, 1, 1)
                if attacker.description then GameTooltip:AddLine(attacker.description, 1, .82, 0, true) end
                local timeLeft = "|cffffffff" .. SecondsToTime(remaining) .. "|r"
                GameTooltip:AddLine(MAP_TOOLTIP_TIME_LEFT:format(timeLeft), 1, .82, 0)
                local required = atlas.sourceWindows[selected.id].covenant
                if required ~= attacker.id then
                    ui.tooltipLine(L("UI_REQUIRED_COVENANT_ASSAULT", atlas.covenantName(required)), 1, .32, .32)
                end
            else
                ui.tooltipTitle(L("UI_AVAILABILITY_UNKNOWN"), unpack(ui.muted))
            end
            GameTooltip:Show()
            return
        end
        ui.tooltipTitle(L(windowTitles[key] or "UI_APPROXIMATE_RESPAWN_TIME"), unpack(ui.gold))
        local countdown = key and atlas.nextSourceEvent(key)
        if countdown then
            local duration = SecondsToTime(countdown)
            if key == "tormentors" then duration = "≈ " .. duration end
            ui.tooltipLine(L("UI_NEXT_WINDOW_IN", duration), unpack(ui.paper))
        elseif key then
            local active, remaining = atlas.sourceWindowStatus(key)
            if active == nil then ui.tooltipLine(L("UI_AVAILABILITY_UNKNOWN"), unpack(ui.muted))
            elseif active then ui.tooltipLine(L("UI_SPAWN_WINDOW_ACTIVE"), unpack(ui.completedStatus))
            else ui.tooltipLine(L("UI_SPAWN_WINDOW_INACTIVE"), 1, .32, .32) end
            if remaining then
                ui.tooltipLine(L(active and "UI_WINDOW_ENDS_IN" or "UI_NEXT_WINDOW_IN", SecondsToTime(remaining)), unpack(ui.paper))
            end
        elseif self.condition then ui.tooltipSourceText(self.condition) end
        if not key or key == "glimmerogg" or key == "beledar" then
            ui.tooltipLine(L("UI_BASED_ON_PLAYER_REPORTS"), unpack(ui.muted))
        end
        GameTooltip:Show()
    end
    local function refreshRespawnTooltip(self, elapsed)
        if not GameTooltip:IsOwned(self) then self:SetScript("OnUpdate", nil); return end
        self.tooltipElapsed = self.tooltipElapsed + elapsed
        if self.tooltipElapsed >= 1 then
            self.tooltipElapsed = 0
            showRespawnTooltip(self)
        end
    end
    local function enterRespawn(self)
        self.surgeHover = nil
        showRespawnTooltip(self)
        self.tooltipElapsed = 0
        self:SetScript("OnUpdate", self == cardTabs.windowBadge and refreshRespawnTooltip or nil)
    end
    local function leaveRespawn(self)
        self.surgeHover = nil
        self:SetScript("OnUpdate", nil)
        hideValueTooltip(self)
    end
    respawn:SetScript("OnEnter", enterRespawn)
    respawn:SetScript("OnLeave", leaveRespawn)
    respawn:SetScript("OnHide", leaveRespawn)
    local function makeWindowBadge()
        local badge = CreateFrame("Frame", nil, card)
        badge:SetSize(36, 36)
        badge:SetPoint("CENTER", cardTabs.sourceStrip, "TOPRIGHT", -1, 2)
        badge:SetFrameLevel(card:GetFrameLevel() + 6)
        badge:EnableMouse(true)
        local icon = badge:CreateTexture(nil, "ARTWORK")
        icon:SetPoint("CENTER")
        local hourglass = "Interface\\AddOns\\PawAtlas\\Media\\Controls\\SpawnWindow.tga"
        local sand = badge:CreateTexture(nil, "OVERLAY")
        sand:SetPoint("TOP", icon, "CENTER", 0, 0)
        sand:SetSize(1.6, 2)
        sand:SetColorTexture(1, .78, .35, .95)
        local flow = sand:CreateAnimationGroup()
        flow:SetLooping("REPEAT")
        local fall = flow:CreateAnimation("Translation")
        fall:SetOffset(0, -5.5)
        fall:SetDuration(.55)
        fall:SetSmoothing("IN")
        local fade = flow:CreateAnimation("Alpha")
        fade:SetFromAlpha(1)
        fade:SetToAlpha(0)
        fade:SetStartDelay(.40)
        fade:SetDuration(.15)
        function badge:updateAssault()
            local attacker, remaining = atlas.mawAssault()
            if attacker and attacker.atlas then
                icon:SetAtlas(attacker.atlas, false)
                icon:SetSize(40, 40)
            else
                icon:SetTexture(attacker and attacker.texture or hourglass)
                icon:SetSize(34, 34)
            end
            return attacker, remaining
        end
        function badge:updateIcon()
            local assault = self.windowKey == "mawAssault"
            self.surgeHover = nil
            flow:Stop()
            sand:SetShown(not assault)
            self:UnregisterEvent("AREA_POIS_UPDATED")
            if assault or self.windowKey == "dreamsurge" then
                self:RegisterEvent("AREA_POIS_UPDATED")
            end
            if assault then
                self:updateAssault()
            else
                icon:SetTexture(hourglass)
                icon:SetSize(34, 34)
                flow:Play()
            end
        end
        badge:SetScript("OnEvent", function(self)
            if self.windowKey == "mawAssault" then self:updateAssault()
            else self.surgeHover = nil end
        end)
        badge:SetScript("OnShow", badge.updateIcon)
        badge:SetScript("OnEnter", enterRespawn)
        badge:SetScript("OnLeave", leaveRespawn)
        badge:SetScript("OnHide", function(self)
            self:UnregisterEvent("AREA_POIS_UPDATED")
            flow:Stop()
            leaveRespawn(self)
        end)
        badge:Hide()
        return badge
    end
    function summary:updateRespawn(choice, view, point, navigationKind, paged)
        local route = choice.classification
        local placeKind = view.sourcePlaceKind or view.kind
        local instanced = view.sourcePlaceKind ~= "Открытый мир"
            and (view.journalInstance or view.isRaid or placeKind == "Рейд" or placeKind == "Подземелье")
        local interval, condition
        if route.state == "current" and not route.requirement and not choice.contextOnly
            and not (choice.islandExpedition or choice.islandSalvage or choice.grant or choice.covenantVariant)
            and not (navigationKind or paged)
            and not instanced
            and (route.key == "loot" or route.key == "quest" or route.subtype == "Сбор предметов" and point and point.npc) then
            interval, condition = atlas.sourceRespawnText(selected, view, point)
        end
        respawn.value:SetText(interval or "")
        respawn.condition = interval and condition or nil
        local windowKey = atlas.sourceWindowKey(selected, choice, view, point)
        if windowKey and not cardTabs.holidayName then
            cardTabs.windowBadge = cardTabs.windowBadge or makeWindowBadge()
            local badge = cardTabs.windowBadge
            if badge.windowKey ~= windowKey then
                badge.windowKey = windowKey
                if badge:IsVisible() then badge:updateIcon() end
            end
            badge:Show()
        elseif cardTabs.windowBadge then
            cardTabs.windowBadge:Hide()
        end
        respawn:SetShown(interval ~= nil)
    end
    local measure = card:CreateFontString(nil, "ARTWORK")
    measure:Hide()
    local function compactFieldWidth(slot)
        measure:SetFont(slot.value:GetFont())
        measure:SetText(slot.value:GetText())
        local valueWidth = measure:GetUnboundedStringWidth()
        measure:SetFont(slot.label:GetFont())
        measure:SetText(slot.label:GetText())
        return 2 * chancePadding + chanceTextOffset + math.ceil(math.max(valueWidth, measure:GetUnboundedStringWidth()))
    end
    local statusChoices = { "UI_NOT_COLLECTED", "UI_UNAVAILABLE", "UI_COLLECTED" }
    function summary:layout(hasPlace, hasChance)
        local font, size, flags = self.status.value:GetFont()
        local locale = atlas.getLocale()
        market.description = cardTabs.marketSource and cardTabs.marketSource.journalSourceRaw
        local hasMarket = market.description ~= nil
        local isShop = hasMarket and cardTabs.marketSource.kind == "Магазин"
        shop:SetShown(isShop)
        market.icon:SetShown(not isShop)
        local item = atlas.auctionHouseItem(selected)
        auction.description = item and (L("SOURCE_AUCTION_HOUSE") .. ": " .. atlas.cardItemIcons(atlas.sourceItemReference(item)))
        local pagerField = sourcePager:IsShown() and (hasPlace and "place" or "kind")
        local chanceLabel = hasChance and self.chance.label:GetText() or ""
        local chanceValue = hasChance and self.chance.value:GetText() or ""
        local respawnValue = respawn.value:GetText() or ""
        local key = table.concat({ font, size, flags or "", locale, tostring(hasPlace), tostring(hasChance),
            tostring(hasMarket), tostring(item ~= nil), chanceLabel, chanceValue, respawnValue,
            tostring(pagerField) }, "\001")
        if self.layoutKey == key then return end
        self.layoutKey = key
        measure:SetFont(font, size, flags)
        local statusWidth = 0
        for _, name in ipairs(statusChoices) do
            measure:SetText(L(name))
            statusWidth = math.max(statusWidth, measure:GetUnboundedStringWidth())
        end
        statusWidth = math.max(124, math.min(177, math.ceil(statusWidth) + 52))
        if not hasPlace and not hasChance and respawnValue == "" then statusWidth = math.floor(card:GetWidth() * .41) end
        local chanceWidth = hasChance and compactFieldWidth(self.chance) or 0
        local respawnWidth = respawnValue ~= "" and compactFieldWidth(respawn) or 0
        local remaining = card:GetWidth() - statusWidth - chanceWidth - respawnWidth
        local pagerWidth = sourcePager:GetWidth() + 4
        local kindWidth = hasPlace and math.floor((remaining - (pagerField == "place" and pagerWidth or 0)) * .40) or remaining
        local widths = { kindWidth, hasPlace and (remaining - kindWidth) or 0, chanceWidth, statusWidth }
        local x, dividerIndex = 0, 0
        for i, field in ipairs(fields) do
            if field[1] == "chance" and respawnWidth > 0 then
                dividerIndex = dividerIndex + 1
                positionDivider(dividerIndex, x)
                respawn:ClearAllPoints()
                ui.place(respawn, card, x, 112, respawnWidth, 40)
                local width = respawnWidth - respawnTextX - chancePadding
                respawn.label:SetWidth(width)
                respawn.value:SetWidth(width)
                x = x + respawnWidth
            end
            local slot = self[field[1]]
            local width = widths[i]
            local visible = width > 0
            slot.icon:SetShown(visible)
            slot.label:SetShown(visible)
            slot.valueArea:SetShown(visible)
            if visible then
                if x > 0 then
                    dividerIndex = dividerIndex + 1
                    positionDivider(dividerIndex, x)
                end
                local iconX = x + field[2]
                local valueX = iconX + (field[5] or 29)
                local valueWidth = x + width - valueX - (field[6] or 8)
                if field[1] == "kind" then
                    local right = x + width - 4
                    if hasMarket then
                        market:ClearAllPoints()
                        ui.place(market, card, right - marketSize, iconY - 1.5, marketSize, marketSize)
                        right = right - marketSize - 2
                        valueWidth = valueWidth - marketSize - 2
                    end
                    if item then
                        auction:ClearAllPoints()
                        ui.place(auction, card, right - marketSize, iconY - 1.5, marketSize, marketSize)
                        valueWidth = valueWidth - marketSize - 2
                    end
                end
                if field[1] == pagerField then
                    valueWidth = valueWidth - pagerWidth
                    sourcePager:ClearAllPoints()
                    sourcePager:SetPoint("LEFT", card, "TOPLEFT", valueX + valueWidth + 4, -(iconY + 9.5))
                end
                slot.x = iconX
                setFieldIcon(slot.icon, slot.iconName, iconX, iconY)
                slot.label:ClearAllPoints()
                ui.place(slot.label, card, valueX, labelY, valueWidth, 19)
                slot.valueArea:ClearAllPoints()
                ui.place(slot.valueArea, card, valueX, valueY, valueWidth, valueHeight)
                slot.value:SetWidth(valueWidth)
                if field[1] == "chance" then
                    self.oddsArea:ClearAllPoints()
                    ui.place(self.oddsArea, card, x + 8, 112, width - 16, 40)
                elseif field[1] ~= "place" then
                    slot.hitbox:updateBounds(true)
                end
                x = x + width
            end
        end
        for i = dividerIndex + 1, #dividers do dividers[i]:Hide() end
        market:SetShown(hasMarket)
        auction:SetShown(item ~= nil)
    end
end
local displayedAttempts, displayedReward, displayedProbability, displayedPerAttempt, displayedInteraction
local probabilityText = ui.probabilityText
function summary:attemptCountText(count)
    if count ~= nil and self.encounterEstimate then return "≈ " .. count end
    return count
end
function summary:showEncounterEstimate()
    if not self.encounterEstimate then return end
    ui.tooltipLine(L("UI_BASED_ON_BOSS_KILLS", self.encounterEstimate), 1, 1, 1, true)
    if self.encounterCondition then ui.tooltipLine(self.encounterCondition, unpack(ui.muted)) end
end
function summary:showQuantumReward()
    local reins = currentChoice().quantumCourser
    ui.tooltipSourceText(ui.rewardText(atlas.sourceItemReference(reins.item, atlas.dataName(reins))))
end
local function displayedRewardCondition()
    return atlas.sourceGuideText(selected, atlas.sourcePointCondition(displayedReward) or "")
end
summary.attemptFooter = ui.place(CreateFrame("Frame", nil, card), card, 0, 400, card:GetWidth(), 46)
local attemptsIcon = ui.icon(summary.attemptFooter, 11, 11, 25, "Loot")
local attemptsLabel = ui.text(summary.attemptFooter, 41, 12, 75, 23, 13, "UI_ATTEMPTS_LABEL", ui.muted)
attemptsLabel:SetWordWrap(false)
local oddsArea = ui.place(CreateFrame("Frame", nil, card), card, 400, 112, 110, 40)
summary.oddsArea = oddsArea
oddsArea:EnableMouse(true)
oddsArea:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if summary.openingChance then
        ui.tooltipTitle(L("UI_CHANCE_ON_OPENING"), unpack(ui.gold))
        ui.tooltipSourceText(ui.rewardText(ui.coloredMountName(selected)) .. " · " .. probabilityText(summary.openingChance))
        ui.tooltipLine(summary.openingOutcomeText, 1, 1, 1, true)
        GameTooltip:Show()
        return
    end
    if summary.starterChance then
        ui.tooltipTitle(L("SOURCE_QUESTLINE_STARTER_ITEM"), unpack(ui.gold))
        ui.tooltipChanceLine("UI_PER_ATTEMPT_VALUE", summary.starterChance, summary.starterChance == 1 and not summary.starterRateEstimated)
        ui.tooltipChanceNotes(summary.starterChance, summary.starterFixedRate)
        GameTooltip:Show()
        return
    end
    ui.tooltipTitle(displayedInteraction and L("UI_CHANCE") .. " " .. probabilityText(1, true)
        or L("UI_DROP_CHANCE"), unpack(ui.gold))
    if summary.quantumProgress then summary:showQuantumReward() end
    if displayedReward then
        ui.tooltipSourceText(displayedRewardCondition(), ui.paper)
        local progress = not displayedInteraction and selected and atlas.itemAttemptProgress and atlas.itemAttemptProgress(selected)
        if progress and progress.perAttempt ~= nil then
            local item = atlas.lootItems[selected.id]
            local name = atlas.dataName(progress) or (item and item.item == progress.item and atlas.dataName(item))
            local caption = atlas.sourceItemReference(progress.item, name) or RETRIEVING_ITEM_INFO
            local chance = probabilityText(progress.perAttempt, progress.perAttempt == 1 and not progress.rateEstimated)
            ui.tooltipLine(atlas.cardItemIcons(caption) .. ": " .. chance, unpack(ui.paper))
            ui.tooltipChanceNotes(progress.perAttempt, not progress.rateEstimated)
        end
    else
        if displayedAttempts ~= nil then
            ui.tooltipLine(L("UI_ATTEMPT_COUNT", summary:attemptCountText(displayedAttempts)), 1, 1, 1, false)
            summary:showEncounterEstimate()
        end
        ui.tooltipChanceLine("UI_PER_ATTEMPT_VALUE", displayedPerAttempt, displayedPerAttempt == 1)
        local cumulative = displayedAttempts ~= nil and displayedPerAttempt ~= 1 and displayedProbability or nil
        if cumulative ~= nil then
            ui.tooltipChanceLine("UI_CHANCE_ACROSS_ALL_ATTEMPTS_VALUE", cumulative)
        end
        local choice = currentChoice()
        local progress = choice and not choice.calendarEntry and not choice.quantumCourser and selected
            and atlas.itemAttemptProgress and atlas.itemAttemptProgress(selected)
        if progress and progress.contentsPerOpening then
            ui.tooltipLine(L("UI_CAGE_DROP_HINT",
                probabilityText(progress.contentsPerOpening)), 1, 1, 1, true)
        end
        ui.tooltipChanceNotes(displayedPerAttempt, summary.fixedRewardChance)
    end
    GameTooltip:Show()
end)
local function hideOdds(self)
    ui.journalShareHint:hideFor(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end
oddsArea:SetScript("OnLeave", hideOdds)
oddsArea:SetScript("OnHide", hideOdds)
summary.showOdds = oddsArea:GetScript("OnEnter")
local killsHelp = ui.place(CreateFrame("Frame", nil, summary.attemptFooter), summary.attemptFooter, 8, 6, 195, 36)
local chanceTrack = ui.place(CreateFrame("Frame", nil, summary.attemptFooter), summary.attemptFooter, 217, 9, 291, 31)
killsHelp:EnableMouse(true)
function killsHelp:shareHint(owner)
    if self.count ~= nil or chanceTrack.islandCount ~= nil then ui.journalShareHint:showFor(owner)
    else ui.journalShareHint:hideFor(owner) end
end
function killsHelp.shareAttempts(_, button)
    if button == "LeftButton" and IsShiftKeyDown() then
        if summary.quantumProgress then
            atlas.shareItemAttempts(summary.quantumProgress)
        else
            atlas.shareMountAttempts(selected, chanceTrack.islandCount or killsHelp.count)
        end
    end
end
killsHelp:SetScript("OnMouseUp", killsHelp.shareAttempts)
chanceTrack:SetScript("OnMouseUp", killsHelp.shareAttempts)
function killsHelp:showRiftTooltip(owner)
    local progress = self.riftProgress
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    ui.tooltipTitle(L("UI_ATTEMPT_COUNT", progress.attempts), unpack(ui.gold))
    if progress.referencePerAttempt then
        local rate = probabilityText(progress.referencePerAttempt)
        ui.tooltipLine(L("SOURCE_ESTIMATED_CHANCE_HINT", rate), ui.muted[1], ui.muted[2], ui.muted[3], true)
    end
    GameTooltip:Show()
end
function killsHelp:addAttemptDetails()
    if self.raidChest then
        ui.tooltipLine(L(self.raidChest.difficulties and "UI_NORMAL_CHEST_ATTEMPT_HINT"
            or "UI_CHEST_ATTEMPT_HINT"), 1, 1, 1, true)
    end
    summary:showEncounterEstimate()
end
killsHelp:SetScript("OnEnter", function(self)
    if not selected then return end
    self:shareHint(self)
    if chanceTrack:IsShown() then
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        return
    end
    if self.riftProgress then return self:showRiftTooltip(self) end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    ui.attemptTooltip(summary:attemptCountText(self.count))
    self:addAttemptDetails()
    GameTooltip:Show()
end)
killsHelp:SetScript("OnLeave", hideOdds)
killsHelp:SetScript("OnHide", hideOdds)
chanceTrack:EnableMouse(true)
chanceTrack:SetHitRectInsets(28, 3, 0, 0)
chanceTrack:SetScript("OnEnter", function(self)
    if not selected then return end
    if self == chanceTrack then killsHelp:shareHint(self) end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    local guaranteedTitle
    if summary.raidGuarantee then
        guaranteedTitle = "UI_RAID_LOOT"
    elseif summary.chainReward or summary.directQuestReward or summary.sourceGuarantee or displayedReward then
        guaranteedTitle = "UI_WHEN_REQUIREMENTS_ARE_MET"
    elseif displayedPerAttempt == 1 then
        guaranteedTitle = "UI_DROP_CHANCE"
    end
    if guaranteedTitle then
        ui.tooltipTitle(L(guaranteedTitle) .. " " .. probabilityText(1, true), unpack(ui.gold))
    else
        local chance = chanceTrack.probability
        local title = L("UI_CUMULATIVE_CHANCE")
        if chance ~= nil then title = title .. " " .. probabilityText(chance) end
        ui.tooltipTitle(title, unpack(ui.gold))
        if chance ~= nil then
            local step = math.max(1, math.min(#ui.chanceFlavors, math.ceil(chance * 10)))
            ui.tooltipLine(L(ui.chanceFlavors[step]), unpack(ui.muted))
        end
    end
    if summary.quantumProgress then
        summary:showQuantumReward()
        ui.tooltipChanceLine("UI_PER_ATTEMPT_VALUE", summary.quantumProgress.perAttempt)
    else
        ui.tooltipSourceText(ui.rewardText(ui.coloredMountName(selected)))
    end
    GameTooltip:Show()
end)
chanceTrack:SetScript("OnLeave", hideOdds)
chanceTrack:SetScript("OnHide", hideOdds)
chanceTrack.icon = ui.icon(chanceTrack, -2, 0, 25, "Chance")
local chanceRail = ui.fill(chanceTrack, 28, 7, 260, 7, ui.rule)
chanceRail:SetGradient("HORIZONTAL", CreateColor(.25, .30, .35), CreateColor(.22, .47, .35))
local chanceFill = ui.fill(chanceTrack, 28, 7, 1, 7, ui.mint)
chanceTrack.scaleMarkers = {}
do
    for _, fraction in ipairs({ .25, .75 }) do
        local markers = chanceTrack.scaleMarkers
        markers[#markers + 1] = ui.fill(chanceTrack, 28 + chanceRail:GetWidth() * fraction, 15, 1, 2, ui.muted)
    end
    local chanceGlow = {}
    for i, y in ipairs({ 2, 14 }) do
        local glow = ui.fill(chanceTrack, 28, y, chanceRail:GetWidth(), 5, { 1, .72, .24 })
        glow:SetDrawLayer("ARTWORK")
        glow:SetBlendMode("ADD")
        local clearGold, brightGold = CreateColor(1, .72, .24, 0), CreateColor(1, .72, .24, .38)
        glow:SetGradient("VERTICAL", i == 1 and brightGold or clearGold, i == 1 and clearGold or brightGold)
        glow:Hide()
        chanceGlow[#chanceGlow + 1] = glow
    end
    local function pulse(self, elapsed)
        self.pulseTime = (self.pulseTime + elapsed) % 3
        local brightness = .675 - .125 * math.cos(self.pulseTime * 2 * math.pi / 3)
        for _, glow in ipairs(chanceGlow) do glow:SetAlpha(brightness) end
    end
    function chanceTrack:setGlow(enabled)
        if self.glowing == enabled then return end
        self.glowing, self.pulseTime = enabled, 0
        for _, glow in ipairs(chanceGlow) do glow:SetShown(enabled) end
        self:SetScript("OnUpdate", enabled and pulse or nil)
        if enabled then pulse(self, 0) end
    end
    local halo = ui.fill(chanceTrack, 28, 2, 1, 5, { 1, 1, 1 })
    halo:SetDrawLayer("ARTWORK")
    halo:SetBlendMode("ADD")
    halo:Hide()
    local rays, active = {}, false
    local shapes = {
        { .031, 8, 7 }, { .083, 11, 14 }, { .150, 7, 8 }, { .202, 9, 11 }, { .282, 8, 6 },
        { .340, 10, 12 }, { .395, 8, 8 }, { .468, 11, 15 }, { .542, 9, 7 }, { .607, 10, 11 },
        { .660, 8, 8 }, { .728, 9, 13 }, { .805, 7, 7 }, { .872, 10, 12 }, { .955, 8, 8 },
    }
    for index, shape in ipairs(shapes) do
        local ray = chanceTrack:CreateTexture(nil, "ARTWORK")
        ray:SetSize(shape[2], shape[3])
        ray:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
        -- The cropped upper tip tapers to a point and meets the fill at its bright base.
        ray:SetTexCoord(0, 1, 3 / 32, 13 / 32)
        ray:SetBlendMode("ADD")
        ray:Hide()
        local motion = ray:CreateAnimationGroup()
        motion:SetLooping("REPEAT")
        local peak = .62 + (index % 4) * .045
        local fadeIn = motion:CreateAnimation("Alpha")
        fadeIn:SetFromAlpha(.14)
        fadeIn:SetToAlpha(peak)
        fadeIn:SetDuration(.74)
        fadeIn:SetStartDelay((index % 4) * .13)
        fadeIn:SetOrder(1)
        fadeIn:SetSmoothing("IN_OUT")
        local fadeOut = motion:CreateAnimation("Alpha")
        fadeOut:SetFromAlpha(peak)
        fadeOut:SetToAlpha(.14)
        fadeOut:SetDuration(1.36 + ((index * 3) % 5) * .11)
        fadeOut:SetOrder(2)
        fadeOut:SetSmoothing("IN_OUT")
        rays[index] = { texture = ray, motion = motion, position = shape[1] }
    end
    local function play()
        if active then for _, ray in ipairs(rays) do ray.motion:Play() end end
    end
    local function stop()
        for _, ray in ipairs(rays) do ray.motion:Stop() end
    end
    chanceTrack:HookScript("OnShow", play)
    chanceTrack:HookScript("OnHide", stop)
    local lastWidth, lastRed, lastGreen, lastBlue
    function chanceTrack:setRays(width, showHalo, red, green, blue)
        if not width then
            if active then
                active = false
                stop()
                halo:Hide()
                for _, ray in ipairs(rays) do ray.texture:Hide() end
            end
            return
        end
        if lastWidth ~= width then
            lastWidth = width
            halo:SetWidth(width)
            for _, ray in ipairs(rays) do
                ray.texture:ClearAllPoints()
                ray.texture:SetPoint("BOTTOM", chanceRail, "TOPLEFT", width * ray.position, -1)
            end
        end
        if lastRed ~= red or lastGreen ~= green or lastBlue ~= blue then
            lastRed, lastGreen, lastBlue = red, green, blue
            halo:SetGradient("VERTICAL", CreateColor(red, green, blue, .17), CreateColor(red, green, blue, 0))
        end
        halo:SetShown(showHalo)
        if not active then
            active = true
            for _, ray in ipairs(rays) do ray.texture:Show() end
            if self:IsVisible() then play() end
        end
    end
end
chanceTrack.scaleMarkers[3] = ui.text(chanceTrack, 28, 15, 45, 16, 12, "0 %", ui.muted)
chanceTrack.scaleMarkers[4] = ui.text(chanceTrack, 241, 15, 47, 16, 12, "100 %", ui.muted)
chanceTrack.scaleMarkers[4]:SetJustifyH("RIGHT")
chanceTrack.value = ui.text(chanceTrack, 68, 15, 180, 16, 13, "", ui.paper)
chanceTrack.value:SetJustifyH("CENTER")
chanceTrack.condition = ui.place(CreateFrame("Frame", nil, summary.attemptFooter), summary.attemptFooter, 12, 5, 196, 35)
local conditionWreath = chanceTrack.condition:CreateTexture(nil, "BORDER")
ui.place(conditionWreath, chanceTrack.condition, 0, -4, 43, 43)
conditionWreath:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\CollectionWreath.tga")
chanceTrack.condition.icon = ui.icon(chanceTrack.condition, 12, 8, 19, "Loot")
chanceTrack.condition.title = ui.text(chanceTrack.condition, 50, 0, 147, 18, 14, "UI_LOOT", ui.gold)
ui.text(chanceTrack.condition, 50, 18, 147, 16, 11, "UI_WHEN_REQUIREMENTS_ARE_MET", ui.muted)
chanceTrack.condition:Hide()
chanceTrack.background = ui.surface(summary.attemptFooter, 0, 0, card:GetWidth(), 46, false, "SourceCard")
for _, texture in ipairs(chanceTrack.background) do texture:Hide() end
chanceFill:SetDrawLayer("ARTWORK", 1)
chanceTrack:Hide()

function chanceTrack:setIslandMode(enabled)
    if self.islandMode == enabled then return end
    self.islandMode = enabled
    self.islandCount = nil
    ui.setIcon(self.icon, enabled and "Loot" or "Chance")
end

function chanceTrack:setFill(probability, guaranteed)
    local fraction = probability and math.max(0, math.min(1, probability)) or 0
    local width = chanceRail:GetWidth()
    local fillWidth = math.min(guaranteed and width or width - 1, width * fraction)
    for _, tier in ipairs(ui.chances) do
        if fraction * 100 <= tier.limit then
            chanceFill:SetColorTexture(unpack(tier.color))
            self:setRays(fraction > .60 and fillWidth, not guaranteed, unpack(tier.color))
            break
        end
    end
    self:setGlow(guaranteed == true)
    chanceFill:SetWidth(math.max(.01, fillWidth))
    chanceFill:SetShown(fraction > 0)
end

function chanceTrack:setScaleShown(shown)
    for _, marker in ipairs(self.scaleMarkers) do marker:SetShown(shown) end
end

ui.bindAttemptProgress(killsHelp, chanceTrack, summary)

function atlas.refreshIslandExpeditionDetails(preparingCard)
    if not chanceTrack.islandMode or preparingCard ~= true and not chanceTrack:IsVisible() then return end
    local count, cumulative = atlas.islandExpeditionProgress(selected)
    chanceTrack.islandCount = count
    chanceTrack:setScaleShown(cumulative ~= nil)
    killsHelp:setProgress(count, cumulative, false)
    if GameTooltip:IsOwned(chanceTrack) and chanceTrack:IsMouseOver() then
        chanceTrack:GetScript("OnEnter")(chanceTrack)
    end
end

local planButton = ui.action(summary.attemptFooter, 526, 8, 134, 31, "UI_ADD_TO_PLAN_SHORT", nil, function(self)
    local mount = selected
    local planID = atlas.activePlanID()
    local choice = currentChoice()
    local added = atlas.togglePlan(choice and choice.planTarget or mount, planID)
    atlas.refreshDetails()
    if added and selected == mount and planID == atlas.activePlanID() and self:IsVisible() then
        self:flashAdded(mount.id, planID)
    else self:clearFlash() end
end, nil, true)
do
    local glint = ui.place(CreateFrame("Frame", nil, planButton), planButton, 5, 0, 32, 2)
    glint:EnableMouse(false)
    local clear = CreateColor(1, .74, .30, 0)
    local bright = CreateColor(1, .88, .55, 1)
    local left = ui.fill(glint, 0, 0, 16, 2, { 1, 1, 1 })
    local right = ui.fill(glint, 16, 0, 16, 2, { 1, 1, 1 })
    left:SetGradient("HORIZONTAL", clear, bright)
    right:SetGradient("HORIZONTAL", bright, clear)
    function planButton:clearFlash()
        ui.stopTransition(glint)
        glint:Hide()
        self.flashMountID, self.flashPlanID = nil, nil
    end
    function planButton:flashAdded(id, planID)
        self.flashMountID, self.flashPlanID = id, planID
        glint:Show()
        ui.transition(glint, .32, function(t)
            if t >= 1 then self:clearFlash(); return end
            local x = 5 + (self:GetWidth() - glint:GetWidth() - 10) * t
            glint:ClearAllPoints()
            glint:SetPoint("TOPLEFT", self, "TOPLEFT", x, 0)
            glint:SetAlpha(math.min(1, t * 7, (1 - t) * 5))
        end)
    end
    planButton:HookScript("OnHide", planButton.clearFlash)
    planButton:clearFlash()
end
cardDetails = atlas.cardDetails(card, ui.pagerArrow, setFooter)
cardDetails:bindSourceLinks(detailArea)
function cardDetails.setSummaryPlace(value)
    local text = summary.place.value
    local mapID = value and (cardDetails.navigationMap or atlas.sourceMapID(value, cardDetails.summaryPoint, cardDetails.sourceMapView))
    local label = value and (value == cardDetails.summaryPlace and cardDetails.summaryPlaceLabel
        or atlas.sourcePlaceLabel(mapID, value, nil, atlas.displayName))
    text:SetText(label or "—")
    local clipped = text:IsTruncated() or text:GetUnboundedStringWidth() > text:GetWidth()
    summary.place.hitbox:setLocation(mapID, label, clipped, true)
    text:SetTextColor(unpack(mapID and ui.gold or ui.paper))
end
detailArea.skin = ui.sourceCardSurface(detailArea, 0, 0, card:GetWidth(), 86)
detailArea.skin:setRoute({ key = "quest" })
detailArea.rule = ui.fill(detailArea, 14, 28, card:GetWidth() - 28, 1, { .58, .53, .39, .45 })
detailArea.rule:SetDrawLayer("BORDER")
detailArea.icon = ui.icon(detailArea, 13, 4, 20, "Quest")
detailArea.heading = ui.text(detailArea, 40, 3, 285, 23, 15, "UI_QUEST", ui.paper)
detailArea.quest = ui.text(detailArea, 18, 32, card:GetWidth() - 36, 20, 15, "", ui.gold)
detailArea.quest:SetMaxLines(1)
detailArea.questCheck = ui.check(detailArea, card:GetWidth() - 40, 32)
detailArea.progress = ui.criteriaProgressBar(detailArea, card:GetWidth() - 203, 34)
detailArea.progress.details = cardDetails
function detailArea:cancelQuestTimer()
    if self.questTimer then
        self.questTimer:Cancel()
        self.questTimer = nil
    end
end
detailArea:HookScript("OnHide", detailArea.cancelQuestTimer)
function detailArea:updateQuest(statusOnly)
    local quest = self.questSource
    local id = quest and (quest.finalQuest or quest.id)
    local complete = id and atlas.cardQuestCompleted(quest, false) == true
    local reset = complete and C_DateAndTime and (quest.daily and C_DateAndTime.GetSecondsUntilDailyReset
        or quest.weeklyFlag and C_DateAndTime.GetSecondsUntilWeeklyReset)
    if not reset then
        self:cancelQuestTimer()
    elseif not self.questTimer and C_Timer and C_Timer.NewTimer then
        local seconds = reset()
        if not (issecretvalue and issecretvalue(seconds)) and type(seconds) == "number" and seconds >= 0 then
            self.questTimer = C_Timer.NewTimer(seconds + 1, function()
                self.questTimer = nil
                if self:IsVisible() then self:updateQuest(true) end
            end)
        end
    end
    self.questCheck:SetShown(complete == true)
    if statusOnly or not quest then return end
    self.heading:SetText(quest.daily and (L("UI_QUEST") .. " · " .. L("UI_DAILY")) or L("UI_QUEST"))
    self.quest:SetWidth(card:GetWidth() - (self.progress:IsShown() and 241 or 66))
    self.quest:SetText(ui.questChainLink(id))
end
function cardDetails:layoutNote(note)
    local questSource = self.finalQuest or self.sourceQuest
    if detailArea.sourceText ~= note or detailArea.questSource ~= questSource then detailArea:Hide() end
    detailArea.sourceText, detailArea.questSource = note, questSource
    local quest = questSource ~= nil
    local bar = detailArea.progress
    bar.guide = self.questRoutes or self.finalQuest and self.directQuestGuide or nil
    bar.branch = self.questRoutes and self.questRoutes.branches[self.routeBranch]
    bar.toyOwned = self.questRoutes and self.routeToy
    local done, total = self.finalQuest and self.periodicDone, self.periodicTotal
    if self.questRoutes then done, total = self.routeDone, self.routeTotal end
    local hasProgress = bar:update(done, total, self.finalQuest, self.chainGrant)
    detailArea:updateQuest()
    detail:SetText(atlas.cardItemIcons(atlas.sourceInlineLinks(note or "")))
    local hasNote = note ~= "" or quest
    local sourceBottom = self.endsAt + 5
    local top = sourceBottom + (quest and 10 or 2)
    local height = 0
    if hasNote then
        local inset = quest and 18 or 0
        local textY = hasProgress and 73 or quest and 53 or 2
        local width = quest and card:GetWidth() or 632
        detail:ClearAllPoints()
        ui.place(detail, detailArea, inset, textY, width - 2 * inset, 0)
        local textHeight = note ~= "" and math.min(58, math.ceil(detail:GetStringHeight())) or 0
        height = textY + textHeight + (quest and 10 or 4)
        detail:SetHeight(math.max(1, textHeight))
        detailArea:ClearAllPoints()
        ui.place(detailArea, card, quest and 0 or 16, top, width, height)
        if quest then detailArea.skin:setHeight(height) end
    end
    detailArea.skin:setShown(quest)
    detailArea.heading:SetShown(quest)
    detailArea.icon:SetShown(quest)
    detailArea.rule:SetShown(quest)
    detailArea.quest:SetShown(quest)
    detailArea:SetShown(hasNote)
    card:layoutSourcePanel(self.sourceClassification, hasNote and not quest and top + height + 7 or sourceBottom)
end
do
    local area = summary.kind.hitbox
    local defaultHover = area:GetScript("OnEnter")
    local defaultClick = area:GetScript("OnClick")
    local function formerQuestLink()
        local vendor = currentVendor()
        local quest = vendor and vendor.formerQuest
        if quest then
            return ui.questChainLink(quest.id)
        end
    end
    area:HookScript("OnLeave", function(self) ui.journalShareHint:hideFor(self) end)
    area:HookScript("OnHide", function(self) ui.journalShareHint:hideFor(self) end)
    area:SetScript("OnEnter", function(self)
        local choice = currentChoice()
        local availability = selected and selected.availability
        local history = selected and choice and (choice.classification.state ~= "historical"
            or availability and availability.unique) and ui.sourceHistory(selected)
        local link = formerQuestLink()
        if link then
            ui.journalShareHint:showFor(self)
            history = ui.addRouteText(history or "", L("SOURCE_FORMERLY_AWARDED_FOR", link))
        else
            ui.journalShareHint:hideFor(self)
        end
        if not history or history == "" then return defaultHover(self) end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(self.atlasSummaryValue:GetText())
        ui.tooltipLine(L("SOURCE_HISTORY"), unpack(ui.gold))
        ui.tooltipSourceText(history)
        if link then ui.tooltipLine(L("SOURCE_FORMER_QUEST_HINT"), unpack(ui.muted)) end
        GameTooltip:Show()
    end)
    area:SetScript("OnClick", function(self, button)
        local richLink = button == "LeftButton" and formerQuestLink()
        local link = richLink and richLink:match("|H(quest:[^|]+)|h")
        if link then
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            if IsShiftKeyDown() then atlas.linkSource(richLink, self)
            else atlas.openSourceReference(richLink, self) end
        elseif defaultClick then defaultClick(self, button) end
    end)
end
function cardDetails:refreshLayout()
    local note = self:deduplicatePlace(self.note)
    if not self.finalQuest and self.item and self.item.name and not self.isQuestStep then note = "" end
    if note:find("{%a+:%d+") then note = atlas.sourceGuideText(self.mount, note) end
    self:layoutNote(note)
end
local collectedFooterY = 390
local collectedState = atlas.collectedState(card, collectedFooterY)
local difficultyBadge = atlas.difficultyBadge(card)

function sourceRow:layout(offset)
    self.heading = 154 + (offset == 0 and 38 or 0)
    self.targetY = self.heading + 4
    self.bottom = self.heading
    self.hasLine = false
end
function sourceRow:fitTarget(text, width, showRow)
    source:SetText(ui.inlineName(text))
    self.hasLine = showRow
    self.bottom = self.heading + (showRow and 54 or 0)
    sourceButton:ClearAllPoints()
    ui.place(sourceButton, card, 16, self.targetY, math.max(54, width), 46)
end
do
    local outcome = ui.text(card, 16, 0, 500, 22, 12, "", ui.muted)
    outcome:Hide()
    local function chestOutcome(view)
        local chest = view and view.lootContainer
        local name = atlas.dataName(chest)
        if not name or name == "" then return end
        if not chest.difficulties then return L("UI_OPEN_AFTER_FIGHT", name) end
        if view.difficulties then
            local available = false
            for id, enabled in pairs(view.difficulties) do
                if enabled and chest.difficulties[id] then available = true; break end
            end
            if not available then return end
        end
        return L("UI_NORMAL_OPEN_AFTER_FIGHT", name)
    end
    function sourceRow:layoutLootOutcome(view, fallback)
        local chest = chestOutcome(view)
        local text = chest or fallback or ""
        outcome:SetText(text)
        outcome:SetShown(text ~= "")
        if text == "" then return end

        local width = chest and card:GetWidth() - 32 or self.sourceRight - 32
        outcome:SetWordWrap(true)
        outcome:SetMaxLines(2)
        local height = outcome:GetUnboundedStringWidth() > width and 32 or 20
        outcome:ClearAllPoints()
        ui.place(outcome, card, 16, self.bottom + 5, width, height)
        self.bottom = self.bottom + height + 9
        return chest and view.lootContainer
    end
end
do
    local guide = ui.button(card, 500, 210, 26, 26, function(self)
        if self.view then
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            setFooter(atlas.openPlace(self.view))
        end
    end)
    ui.icon(guide, 4, 4, 18, "Book")
    guide:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(L("UI_OPEN_IN_THE_ADVENTURE_GUIDE"))
        GameTooltip:Show()
    end)
    guide:SetScript("OnLeave", hidePlaceTooltip)
    guide:SetScript("OnHide", hidePlaceTooltip)
    guide:Hide()
    function sourceRow:setGuideFallback(view, x)
        if guide.view ~= view then hidePlaceTooltip(guide) end
        guide.view = view
        if view then
            guide:ClearAllPoints()
            ui.place(guide, card, x, self.heading + 10, 26, 26)
        end
        guide:SetShown(view ~= nil)
    end
end

-- Keep each renderer below the client's Lua 5.1 upvalue limit. The browser
-- runtime accepts larger closures, so it cannot enforce this client constraint.
local function refreshHeader(collected, choices)
    collectedState:SetShown(collected == true)
    if collected then collectedState:update(selected) end
    local expansion = selected.expansion ~= "Classic" and selected.expansion or nil
    local event = expansionFilter and (expansionFilter.id == "LegionRemix" or expansionFilter.id == "PandariaRemix")
        and atlas.collectionCategory(selected) == expansionFilter.id and expansionFilter or nil
    local art, logo = event and event.art or expansion or "Azeroth", event and event.logo or expansion
    headerArt:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Headers\\" .. art .. ".tga")
    local textWidth, logoBottom = expansionLogo:layout(logo, event)
    card:revealArtwork(selected.id)
    local planID = not shared and atlas.activePlanID() or nil
    if planButton.flashMountID and (planButton.flashMountID ~= selected.id or planButton.flashPlanID ~= planID) then
        planButton:clearFlash()
    end
    local className = ui.mountClassLabel(selected)
    local _, description = C_MountJournal.GetMountInfoExtraByID(selected.id)
    titleArea:layout(textWidth, logoBottom, atlas.displayMountName(selected), className, description)
    titleArea:updateQuality(selected)
    titleArea.refreshModelPreview()
end

function catalog:refreshPlanCondition()
    local choice = currentChoice()
    if not selected or not card:IsVisible() or not choice or choice.classification.planBlocked == nil then return end
    if atlas.classifyMountSource(selected, choice).planBlocked ~= choice.classification.planBlocked then
        atlas.refreshDetails(true)
    end
end

function planButton:updateSource(collected, choices, choice)
    local planID = not shared and atlas.activePlanID() or nil
    if self.route ~= choice.planRoute then self:clearFlash() end
    self.route = choice.planRoute
    local included = planID and atlas.isPlanned(choice.planTarget or selected, planID)
    local canPlan = not shared and collected == false and not choice.calendarOverview
        and (included or atlas.canAddMountToPlan(choice.planTarget or selected, choices))
    planButton:SetShown(canPlan)
    planButton.caption:SetText(included and "UI_REMOVE_FROM_PLAN_BUTTON" or "UI_ADD_TO_PLAN_PLUS")
    planButton:setActive(canPlan and not included)
end

local function refreshSources(collected, choices)
    local official = selected.journalOnly == true
    local differentMount = vendorMount ~= selected
    if differentMount then vendorIndex, vendorMount = 1, selected end
    sourceChoices = cardTabs:select(choices, differentMount)
    sourceRow:layout(cardTabs.bodyOffset)
    vendorIndex = math.max(1, math.min(vendorIndex, #sourceChoices))
    local choice, vendor, view = currentChoice(), currentVendor(), currentSource()
    planButton:updateSource(collected, choices, choice)
    local interaction = not vendor and isInteractionRoute(view)
    if not vendor and not interaction and not choice.contextOnly then
        if atlas.resolveSourceInstance then atlas.resolveSourceInstance(view) end
        if atlas.resolveSourceEncounter then atlas.resolveSourceEncounter(view) end
    end

    local navigationPoints, navigationKind = locations()
    if catalog.pointSearch then
        locationIndex = atlas.catalogPointIndex(navigationPoints, catalog.pointSearch) or locationIndex
        catalog.pointSearch = nil
    end
    locationIndex = atlas.sourcePageIndex(navigationPoints, locationIndex)
    locationIndex = math.max(1, math.min(locationIndex, #navigationPoints))
    local navigationPoint = navigationPoints[locationIndex]
    local point = pointLocation(navigationPoint, choice, view, vendor, navigationKind)
    sourceLocation = point
    local vendorPoint = vendor and navigationPoint
    local directQuestReward = atlas.directQuestReward(selected, choice)
    local questTarget = atlas.questRewardTarget(atlas.questNavigationReward(selected, choice),
        navigationKind == "quest" and navigationPoint or nil)
    sourceButton.questTarget = questTarget
    local target = questTarget and questTarget.boss or navigationKind ~= "quest" and (pointName(point, "boss") or (interaction and atlas.dataName(view.sourceRequirements))
        or (not interaction or view.boss ~= view.place) and pointName(view, "boss"))
    local navigationPlace = navigationPoint and atlas.sourcePlaceValue(pointName(navigationPoint, "place"), view.kind)
    local navigationMap = navigationPoint and atlas.mapName(navigationPoint.map)
    local sourcePlace = atlas.eventSourcePlace(atlas.eventPointSource(selected, view))
        or choice.calendarEntry and pointName(view, "place") or questTarget and questTarget.place or view.place
    local placeName
    local directMap = navigationMap and navigationPoint.map or nil
    if vendorPoint then
        placeName = atlas.sourcePlaceValue(vendorPoint.place, "Торговец") or navigationMap
    elseif navigationKind == "entrance" then
        -- The outdoor waypoint leads to the instance. The header names the source inside it.
        placeName = atlas.sourcePlaceValue(sourcePlace, view.kind) or navigationPoint.boss or navigationPlace
        directMap = nil
    elseif navigationKind then
        placeName = navigationPlace or navigationMap
    else
        placeName = navigationPlace or navigationMap or atlas.sourcePlaceValue(sourcePlace, view.kind)
    end
    local summaryPlace = placeName and atlas.summaryLocationName(view, placeName)
    local address, addressSource, addressMapID, addressLabel
    if not navigationKind and not vendor then
        address, addressSource, addressMapID, addressLabel = ui.sourceAddress(view.journalSourceOverride or view.journalSourceRaw, summaryPlace)
        if directMap and addressMapID and addressMapID ~= directMap then address, addressSource, addressMapID, addressLabel = nil, nil, nil, nil end
    end
    summaryPlace = address or summaryPlace
    local summaryPlaceLabel = addressLabel
    if not summaryPlaceLabel then
        local label
        if vendorPoint then
            label = atlas.vendorPlaceLabel(vendorPoint, atlas.displayName)
        elseif navigationKind == "entrance" then
            label = placeLabel(view) or navigationPoint.boss
        elseif navigationPlace or navigationMap then
            label = placeLabel(navigationPoint)
        else
            label = placeLabel(view)
        end
        summaryPlaceLabel = label and atlas.summaryLocationName(view, label, true) or summaryPlace
    end
    local route = choice.classification
    if point and not vendor and not choice.contextOnly then
        choice.point = point
        local pointRoute = atlas.classifyMountSource(selected, choice)
        if pointRoute.key == route.key then route, choice.classification = pointRoute, pointRoute end
    end
    local historical = route.state == "historical"
    local item = atlas.lootItems[selected.id]
    local namedTarget = target and target ~= "" and target ~= view.kind and target ~= view.sourceKind
        and not ui.sameSourceAddress(target, summaryPlace)
        and not (item and (item.basis == "open" or item.basis == "cage") and ui.sourceItemMatches(target, item))
    local raidReagent = route.subtype == "Сбор предметов" and view.sourceKind == "Босс" and view.sourcePlaceKind == "Рейд"
        and atlas.accountLootSources and atlas.accountLootSources[selected.id]
    local reagentSource = raidReagent or route.subtype == "Сбор предметов" and point and point.npc
    local structured = not historical and (vendor ~= nil or namedTarget and (questTarget or interaction or route.key == "loot" or reagentSource))
    local showTarget = structured and (vendor ~= nil or namedTarget)
    local displayTarget = questTarget and (questTarget.targetLabel or questTarget.boss) or point and targetLabel(point)
    if not displayTarget and target then
        local requirement = interaction and view.sourceRequirements
        displayTarget = requirement and atlas.sourceNpcLabel(requirement.npc, displayTargetFallback(atlas.dataName(requirement)))
            or targetLabel(view, true)
    end
    local targetText = vendor and groupName(vendorPoint or vendor) or showTarget and (displayTarget or displayTargetFallback(target)) or ""
    sourceButton.targetLabel = targetText
    local encounterLink = not vendor and not questTarget and showTarget and view.journalEncounter
    local showNavigation = not historical and (navigationPoint and navigationPoint.navigation ~= false
        and atlas.hasSourceCoordinates(navigationPoint) or #navigationPoints > 1)
    local showPager = #sourceChoices > 1 and not cardTabs.hasRouteTabs

    local progress = not vendor and not interaction and not choice.keystoneChest and view.trackingCompatible ~= false
        and atlas.planOpportunityProgress and atlas.planOpportunityProgress(selected, UnitGUID("player"))
    local showProgress = showTarget and not collected and progress and progress.totalAttempts > 1
    sourceProgress.progress = showProgress and progress or nil
    sourceProgress:SetShown(showProgress == true)
    if showProgress then
        sourceProgress.label:SetText(progress.completedAttempts .. " / " .. progress.totalAttempts)
        sourceProgress.label:SetTextColor(unpack(progress.completedAttempts > 0 and ui.mint or ui.muted))
    end

    local targetY, right = sourceRow.targetY, card:GetWidth() - 16
    difficultyBadge:update(view, card, "TOPLEFT", right, -targetY - 9, selected)
    if historical or vendor or interaction or selected.availability then
        difficultyBadge:Hide()
        view.difficultyBadgeVisible, view.difficultyBadgeWidth = false, 0
    end
    selected.difficultyBadgeVisible, selected.difficultyBadgeWidth = view.difficultyBadgeVisible, view.difficultyBadgeWidth
    if view.difficultyBadgeVisible then right = right - view.difficultyBadgeWidth - 10 end
    if showNavigation then right = right - navigationReserve end
    placeArea:updateNavigation(showNavigation and navigationPoint or nil, showNavigation and #navigationPoints or 0,
        navigationPoints, right, targetY, showPager and choice.calendarEntry ~= nil)
    if showProgress then
        right = right - 68
        sourceProgress:ClearAllPoints()
        ui.place(sourceProgress, card, right, targetY + 13, 62, 22)
    end
    sourcePager:SetShown(showPager)
    counter:SetText(showPager and (vendorIndex .. " / " .. #sourceChoices) or "")
    local showGuide = not choice.keystoneChest and not encounterLink and placeLink()
        and not (directMap or atlas.sourceMapID(summaryPlace, navigationPoint, view))
    if showGuide then right = right - 32 end
    sourceRow:setGuideFallback(showGuide and view or nil, right)
    local showRow = showTarget or showNavigation or showGuide or view.difficultyBadgeVisible
    sourceRow.sourceRight = right
    sourceRow:fitTarget(targetText .. (encounterLink and "  ›" or ""), right - 26, showRow)
    local container = route.key == "loot" and not (historical or vendor or choice.blackMarket or choice.contextOnly or choice.islandExpedition or choice.calendarEntry)
        and atlas.mountRewardContainerRewards and atlas.mountRewardContainerRewards[selected.id]
    summary.openingChance = container and 1 / container.contentsRate or nil
    local outcomeText = container and (atlas.getLocale() == "enUS" and container.englishText or container.text)
    summary.openingOutcomeText = outcomeText
    summary.raidChest = sourceRow:layoutLootOutcome(showTarget and route.state == "current"
        and not (vendor or interaction or questTarget) and view, outcomeText)

    cardDetails.questChain, cardDetails.chainGrant = choice.questChain, choice.chainGrant
    cardDetails.progressChoice = choice
    sourceRow.target = showTarget and sourceButton.hitbox or nil
    cardDetails.directQuestReward = directQuestReward
    cardDetails.collected = collected
    cardDetails.structured = structured
    local seller = vendorPoint or vendor
    cardDetails.sourcePresentation = showTarget and { target = seller and (seller.name or seller.boss) or target,
        place = placeName, points = point and navigationPoints or nil }
    cardDetails.summaryPlace = summaryPlace
    cardDetails.summaryPlaceLabel = summaryPlaceLabel
    cardDetails.navigationMap = directMap
    cardDetails.summaryPoint = addressMapID and { map = addressMapID, place = summaryPlace } or navigationPoint
    cardDetails.sourceQuest = atlas.sourceCardQuest(selected, choice)
    local pickup = selected.dailyRewardQuests and cardDetails.sourceQuest
    if pickup and pickup.map then
        cardDetails.summaryPlace = pointName(pickup, "place")
        cardDetails.summaryPlaceLabel = placeLabel(pickup)
        cardDetails.navigationMap, cardDetails.summaryPoint = pickup.map, pickup
    end
    cardDetails.sourceMapView, cardDetails.addressSource, cardDetails.sourceRow = view, addressSource, sourceRow
    cardDetails.sourceClassification, cardDetails.routeRequirement = route, choice.requirementText
    cardDetails.interaction, cardDetails.sourceRequirements = interaction, interaction and view.sourceRequirements or nil
    cardDetails.factionPoint = vendorPoint or point
    cardDetails.note = not interaction and (choice.questStep or not vendor and not choice.verifiedDrop and not choice.compact)
        and selected.note or ""
    cardDetails.isQuestStep = choice.questStep
    local chain = choice.questChain
    cardDetails.finalQuest = chain and choice.chainGrant and chain.finalQuest and not chain.stageTitle and chain or nil
    cardDetails.bodyEnd = collected and collectedFooterY - 6 or 395
    if cardDetails.finalQuest then cardDetails.bodyEnd = cardDetails.bodyEnd - 108
    elseif cardDetails.sourceQuest then cardDetails.bodyEnd = cardDetails.bodyEnd - 78
    elseif cardDetails.note ~= "" then cardDetails.bodyEnd = cardDetails.bodyEnd - 76 end
    local activeOffer = vendorPoint and vendorPoint.priceResolved and vendorPoint or vendor
    cardDetails:update(selected, not interaction and selected.locations and point, activeOffer, choice.view)
    summary:updateRespawn(choice, view, point, navigationKind, cardDetails.sourcePageCount > 1)
    cardTabs:updateSourceBadges(selected, cardDetails, activeOffer and activeOffer.saleNote)

    sourceButton:SetWidth(math.max(54, sourceButton:GetWidth() - cardDetails.sourceInset))
    sourceButton:SetShown(showTarget)
    local sourceText, glyph = ui.sourceAppearance(route)
    local unique = historical and selected.availability and selected.availability.unique
    if unique then sourceText, glyph = "SOURCE_UNIQUE", "Book" end
    sourceButton:updatePortrait(showTarget, selected, vendorPoint or vendor or questTarget or view, not vendor and not questTarget and point or nil,
        questTarget and "QuestGiver" or raidReagent and "Boss" or choice.islandSalvage and "Vendor" or glyph, container)
    refreshBossCheck(view, showTarget and not vendor and not interaction and not choice.quantumCourser and not choice.keystoneChest,
        not interaction and selected.locations and point, progress)
    sourceButton:updateHitbox(showTarget)
    summary.kind.value:SetText(sourceText)
    summary.kind.value:SetTextColor(unpack(unique and ui.gold or ui.paper))
    local sellerFaction = vendorPoint and vendorPoint.faction or vendor and vendor.faction
    local factionLabel = sellerFaction == "Alliance" and L("UI_ALLIANCE") or sellerFaction == "Horde" and L("UI_HORDE")
    summary.place.label:SetText(factionLabel and L("UI_LOCATION") .. " · " .. factionLabel or "UI_LOCATION")
    summary:setIcon("kind", glyph)
    summary.kind.hitbox:updateBounds(true)
    local status = summary.status
    local unavailable = historical or route.stock == "outOfRotation"
    summary:setIcon("status", collected and "ObjectiveComplete" or unavailable and "Settings\\locked" or "Bookmark")
    status.icon:SetDesaturated(not collected and not unavailable)
    if collected then
        status.icon:SetVertexColor(unpack(ui.mint))
    elseif unavailable then
        status.icon:SetVertexColor(1, 1, 1)
    else
        status.icon:SetVertexColor(.85, .85, .85)
    end
    status.value:SetText(collected and "UI_COLLECTED" or unavailable and "UI_UNAVAILABLE" or collected == false and "UI_NOT_COLLECTED" or "—")
    status.value:SetTextColor(unpack(collected and ui.mint or ui.muted))
    status.hitbox:updateBounds(true)

    cardDetails:refreshLayout()
    return vendor, view, official
end

local function refreshChance(collected, vendor, view, official)
    local interaction = not vendor and isInteractionRoute(view)
    local conditionalReward = interaction and view.sourceRequirements and view.sourceRequirements.guarantee
    local chain = atlas.questAcquisitionChain(selected)
    local choice = currentChoice()
    local raidGuarantee = atlas.raidLootGuaranteeForSource(selected, choice)
    local holidayLoot = choice.calendarEntry and choice.calendarEntry.kind == "loot"
    local directQuestReward = cardDetails.directQuestReward
    summary.raidGuarantee = raidGuarantee
    local chainReward = not collected and not vendor and not selected.availability and atlas.questChainGuaranteedReward(choice)
    summary.chainReward = chainReward
    summary.directQuestReward = not collected and not selected.availability and directQuestReward or nil
    summary.sourceGuarantee = not collected and not (chainReward or directQuestReward or conditionalReward)
        and atlas.sourceGuaranteedReward(selected, choice) or nil
    local routeGuarantee = summary.chainReward or summary.directQuestReward or summary.sourceGuarantee
    local starterChance = cardDetails.starterChance
    summary.starterChance, summary.starterRateEstimated = starterChance, cardDetails.starterRateEstimated
    summary.starterFixedRate = cardDetails.starterFixedRate
    local perAttempt, cumulative, attempts
    local rollForMount = holidayLoot or not (interaction or vendor or chain or directQuestReward or summary.sourceGuarantee
        or choice.blackMarket or choice.islandExpedition or choice.factionGift or choice.quantumCourser)
    local trackingCompatible = holidayLoot or not interaction and view.trackingCompatible ~= false
    local rewardProgress
    local quantumProgress = choice.quantumCourser and atlas.quantumCourserAttemptProgress and atlas.quantumCourserAttemptProgress(selected)
    summary.quantumProgress = quantumProgress
    if quantumProgress then
        rewardProgress = quantumProgress
    elseif holidayLoot then
        rewardProgress = atlas.anniversaryDropProgress(selected, choice.calendarEntry)
    elseif trackingCompatible and rollForMount and atlas.rewardAttemptProgress then
        rewardProgress = atlas.rewardAttemptProgress(selected, choice.attemptStage)
    end
    if quantumProgress or holidayLoot or choice.attemptStage then
        if rewardProgress then
            perAttempt, cumulative, attempts = rewardProgress.perAttempt, rewardProgress.cumulative, rewardProgress.attempts
        end
    elseif rollForMount and not choice.planRoute and not choice.calendarOverview then
        perAttempt, cumulative, attempts = atlas.dropProbability(selected)
    end
    displayedInteraction = conditionalReward ~= nil and conditionalReward ~= false
    displayedReward = conditionalReward or not holidayLoot and rollForMount and atlas.guaranteedRewards and atlas.guaranteedRewards[selected.id]
    if displayedReward then perAttempt, cumulative, attempts = 1, nil, nil end
    displayedAttempts = attempts
    displayedPerAttempt = perAttempt
    local guaranteed = raidGuarantee ~= nil or routeGuarantee ~= nil or perAttempt == 1
    displayedProbability = guaranteed and 1 or cumulative

    local chanceEligible = holidayLoot or not atlas.rewardChanceEligible or atlas.rewardChanceEligible(selected, vendor ~= nil)
    local sharedRaidLoot = not holidayLoot and atlas.raidLootReward and atlas.raidLootReward(selected)
    local definitions = atlas.attemptStages and atlas.attemptStages[selected.id]
    local reward = not holidayLoot and not choice.attemptStage and definitions and definitions.reward
    summary.encounterEstimate = rewardProgress and rewardProgress.encounterEstimate or nil
    summary.encounterCondition = summary.encounterEstimate and atlas.sourcePointCondition(reward) or nil
    local showChance = quantumProgress and perAttempt ~= nil
        or (displayedInteraction or trackingCompatible) and not selected.availability and not vendor and not sharedRaidLoot
        and perAttempt ~= nil and (displayedReward ~= nil or chanceEligible)
    summary.fixedRewardChance = showChance and rollForMount and not guaranteed and not holidayLoot and not summary.encounterEstimate
        and not (rewardProgress and rewardProgress.rateEstimated or reward and (reward.rateEstimated or reward.unverifiedEligibility))
    local sourceKey = cardDetails.sourceClassification.key
    local hasRewardAttempts = type(attempts) == "number" or rewardProgress and type(rewardProgress.attempts) == "number"
    local trackedRoute = sourceKey == "loot" or sourceKey == "fishing" or hasRewardAttempts
    local showKills = not collected and (quantumProgress and hasRewardAttempts
        or not raidGuarantee and trackedRoute and rollForMount and trackingCompatible
        and (rewardProgress and rewardProgress.event == "MOUSEOVER" or not guaranteed and chanceEligible)
        and not selected.availability
        and (hasRewardAttempts or rewardProgress ~= nil
            or not official or atlas.killStatistics[selected.id] ~= nil))
    local showProgress = not collected and displayedProbability ~= nil and (raidGuarantee ~= nil or routeGuarantee ~= nil or showChance)
    local showIslandAttempts = not collected and (choice.islandExpedition == true or choice.islandSalvage ~= nil)
        and atlas.islandExpeditionProgress ~= nil
    local guaranteeMethod = summary.sourceGuarantee and summary.sourceGuarantee.method
    local directGuarantee = summary.directQuestReward ~= nil or guaranteeMethod == "barter" or guaranteeMethod == "covenant"
        or guaranteeMethod == "completion"
    local hasChance = raidGuarantee ~= nil or showChance or directGuarantee or starterChance ~= nil or summary.openingChance ~= nil
    local sameOddsAsBar = raidGuarantee or directGuarantee
    oddsArea:SetShown(hasChance and not (sameOddsAsBar and showProgress))
    oddsArea:SetScript("OnEnter", sameOddsAsBar and chanceTrack:GetScript("OnEnter") or summary.showOdds)
    local finalRewardChance = directGuarantee or displayedReward and displayedReward.reagent and not starterChance
    summary.chance.label:SetText(summary.openingChance and "UI_CHANCE_ON_OPENING" or raidGuarantee and "UI_RAID_LOOT" or finalRewardChance and "SOURCE_REWARD" or "UI_CHANCE")
    summary.chance.value:SetText(summary.openingChance and probabilityText(summary.openingChance) or starterChance and probabilityText(starterChance) or (raidGuarantee or directGuarantee) and probabilityText(1, true)
        or showChance and probabilityText(perAttempt, perAttempt == 1) or "")
    summary:layout(cardDetails.activeSummaryPlace ~= nil and cardDetails.activeSummaryPlace ~= "", hasChance)
    cardDetails.setSummaryPlace(cardDetails.activeSummaryPlace)
    chanceTrack:setIslandMode(showIslandAttempts)
    killsHelp.riftProgress = showKills and rewardProgress and rewardProgress.timeRift and rewardProgress or nil
    local barProbability = killsHelp.riftProgress and killsHelp.riftProgress.referenceCumulative or showProgress and displayedProbability or nil
    for _, texture in ipairs(chanceTrack.background) do texture:SetShown(showProgress or showKills or showIslandAttempts) end
    chanceTrack:SetShown(barProbability ~= nil or showIslandAttempts)
    local showCounter = showKills or showIslandAttempts
    local showCondition = showProgress and guaranteed and not showCounter
    local conditionTitle, conditionIcon = "UI_LOOT", "Loot"
    if raidGuarantee then
        conditionTitle = "UI_RAID_LOOT"
    elseif summary.sourceGuarantee or directGuarantee or chainReward and cardDetails.sourceClassification.key == "quest" then
        conditionTitle, conditionIcon = ui.sourceAppearance(cardDetails.sourceClassification)
    end
    chanceTrack.condition.title:SetText(conditionTitle)
    ui.setIcon(chanceTrack.condition.icon, conditionIcon)
    chanceTrack.condition:SetShown(showCondition)
    killsHelp:SetShown(showCounter)
    attemptsLabel:SetShown(showCounter)
    attemptsIcon:SetShown(showCounter)
    killsHelp.raidChest = showKills and not choice.quantumCourser and not holidayLoot and summary.raidChest and atlas.tracksBossLoot(selected.id)
        and not atlas.tracksBossVictory(selected.id) and summary.raidChest or nil
    killsHelp.count = showKills and (attempts or rewardProgress and rewardProgress.attempts
        or atlas.kills(selected)) or nil
    if showIslandAttempts then
        atlas.refreshIslandExpeditionDetails(true)
    else
        chanceTrack:setScaleShown(true)
        killsHelp:setProgress(killsHelp.count, barProbability, showProgress and guaranteed)
    end
end

function cardDetails:refreshReward()
    refreshChance(self.collected, currentVendor(), currentSource(), selected.journalOnly == true)
end

function atlas.onCardAttempt(mountIDs, anniversaryNPC)
    if not selected or not killsHelp:IsVisible() or killsHelp.credited then return end
    local credit = type(mountIDs) == "table" and mountIDs[selected.id] or mountIDs == selected.id
    if not credit then return end
    local choice = currentChoice()
    if not choice or anniversaryNPC ~= (choice.calendarEntry and choice.calendarEntry.npc) then return end
    if choice.quantumCourser then
        if credit ~= "item:" .. choice.quantumCourser.item then return end
    elseif type(credit) == "string" then
        local stages = atlas.attemptStages[selected.id]
        if credit ~= (choice.attemptStage or stages and stages.reward and stages.reward.key) then return end
    end
    killsHelp.credited = true
    -- Some credits refresh the card immediately, others queue their redraw.
    C_Timer.After(0, function()
        if killsHelp.credited then cardDetails:refreshReward() end
    end)
end

function card:render(collected, choices)
    refreshHeader(collected, choices)
    local vendor, view, official = refreshSources(collected, choices)
    local load = self.load
    if not load or load.id ~= selected.id or load.spell ~= selected.spell or load.route ~= cardTabs.active
        or load.offer ~= vendorIndex or load.location ~= locationIndex or load.event ~= cardTabs.eventSelected then
        killsHelp:resetProgress()
        self.load = { id = selected.id, spell = selected.spell, route = cardTabs.active,
            offer = vendorIndex, location = locationIndex, event = cardTabs.eventSelected }
    end
    refreshChance(collected, vendor, view, official)
end

function card:showWithDependencies(dependencies)
    local load = self.load
    load.dependencies = dependencies
    self:Show()
    local progress = cardDetails.questRoutes or cardDetails.directQuestGuide
    -- Periodic chains are rebuilt on redraw. Their card route already identifies them.
    local progressKey = cardDetails.questRoutes or cardDetails.directQuestSteps and progress
        or cardDetails.progressChoice.covenantVariant or false
    if load.prefetchKey ~= progressKey then
        load.prefetchKey = progressKey
        atlas.prefetchMountGuide(selected, progress, cardDetails.progressChoice)
    end
end

card:HookScript("OnHide", function(self)
    if self.load then self.load.prefetchKey = nil end
    atlas.prefetchMountGuide(nil)
end)

function atlas.refreshPendingCard(kind, id)
    local load = card.load
    if not load or not selected or load.id ~= selected.id or load.spell ~= selected.spell or not page:IsVisible() then return end
    if issecretvalue and issecretvalue(id) then return end
    local ids = load.dependencies[kind]
    if not ids or id ~= nil and not ids[id] or load.queued then return end
    load.queued = true
    C_Timer.After(0, function()
        load.queued = nil
        if card.load == load and selected and load.id == selected.id and load.spell == selected.spell
            and page:IsVisible() then atlas.refreshDetails(true) end
    end)
end

function atlas.refreshDetails(cardOnly)
    if cardOnly ~= true then
        if atlas.queueExpeditionStatsRefresh then atlas.queueExpeditionStatsRefresh() end
        if atlas.queuePlanBrokerStatsRefresh then atlas.queuePlanBrokerStatsRefresh() end
    end
    if not frame:IsShown() then return end
    if planner and planner:IsShown() then planner:update(); return end
    if not page:IsShown() then return end
    local waypoint = placeArea.waypoint
    local showingWaypoint = ui.tooltipOwnerIn(waypoint) == waypoint
    if cardOnly ~= true then catalog:redraw() end
    if not selected or catalog.loading and catalog.wantsPlan then
        sourceLocation, card.load = nil, nil
        card:Hide()
        return
    end
    local collected = atlas.collection and atlas.collection.byID[selected.id]
    if (issecretvalue and issecretvalue(collected)) or type(collected) ~= "boolean" then
        collected = nil
        local getMount = C_MountJournal and C_MountJournal.GetMountInfoByID
        local owned = getMount and select(11, getMount(selected.id))
        if not (issecretvalue and issecretvalue(owned)) and type(owned) == "boolean" then collected = owned end
    end
    local route = atlas.anniversaryRoutes and atlas.anniversaryRoutes[selected.id]
    cardTabs.holidayName = atlas.activeMountHoliday(selected)
    cardTabs.canToggleEvent = route and route.spell == selected.spell and atlas.anniversaryActive() == true
    local requested = cardTabs.requestedMount == selected.id
    local eventSelected = cardTabs.canToggleEvent and (requested and cardTabs.requestedRoute == "anniversary"
        or not requested and cardTabs.eventMount == selected.id and cardTabs.eventSelected) or false
    if cardTabs.eventSelected ~= eventSelected then cardTabs.active, vendorIndex, locationIndex = nil, 1, 0 end
    cardTabs.eventMount, cardTabs.eventSelected = selected.id, eventSelected
    if requested then cardTabs.requestedMount, cardTabs.requestedRoute = nil, nil end
    local choices = buildSourceChoices(selected, true)
    local dependencies = atlas.collectCardDependencies(card.render, card, collected, choices)
    if collected == nil then dependencies.owned = { [selected.id] = true } end
    card:showWithDependencies(dependencies)
    if showingWaypoint and waypoint:IsVisible() and waypoint:IsMouseOver() then waypoint:refreshTooltip() end
    local owner = ui.tooltipOwnerIn(card)
    if owner and (owner == sourceButton.hitbox or owner == sourceProgress or owner == summary.respawn
        or owner == oddsArea or owner == chanceTrack or owner == killsHelp
        or owner == loreArea or owner == cardTabs.saleBadge
        or owner == summary.kind.blackMarket or owner == summary.kind.auction or owner.atlasSummaryValue)
        and owner:IsVisible() then
        if owner:IsMouseOver() then owner:GetScript("OnEnter")(owner)
        else GameTooltip:Hide() end
    end
end

local function selectMount(mount, queryChanged, selectionOnly)
    if selected ~= mount or queryChanged then
        ui.hideTooltipIn(card, summary.kind.blackMarket, summary.kind.auction)
        locationIndex = 0
        catalog.pointSearch = mount and searchQuery.key ~= "" and searchQuery or nil
        setFooter()
    end
    if not (selected and mount and selected.id == mount.id and selected.spell == mount.spell) then card.load = nil end
    selected = mount
    if not mount or catalog.items[catalog.selectedIndex] ~= mount then
        catalog.selectedIndex = mount and catalog:indexOf(mount)
    end
    if frame:IsShown() and page:IsShown() then
        -- A row click changes the highlights and the off-screen selection arrow only.
        catalog:redraw(not selectionOnly)
        if selectionOnly then
            for _, row in ipairs(catalog.rows) do
                if row.item and row.selected ~= (row.item == mount) then catalog:markSelected(row, row.item == mount) end
            end
        end
    end
    atlas.refreshDetails(true)
end

function catalog:onClick(mount)
    if not atlas.mountModifiedClick(mount) then selectMount(mount, nil, true) end
end
function catalog:updateFavorite(row)
    row.favorite:SetShown(not shared and self.favorites ~= nil and row.item ~= nil and self.favorites[row.item.id] == true)
end
function catalog:syncFavorites()
    local previous, collection = self.favorites, atlas.collection
    self.favorites = collection and ui.catalogFavorites(collection.byID, previous)
    self.favoriteCollection, self.favoritesDirty = collection, nil
    return self.favorites ~= previous
end
function atlas.onMountFavoritesChanged()
    catalog.favoritesDirty = true
    if shared or catalog.loading or not catalog:IsVisible() or catalog.favoriteCheckPending then return end
    catalog.favoriteCheckPending = true
    C_Timer.After(.1, function()
        catalog.favoriteCheckPending = nil
        if catalog.favoritesDirty and not search.pending and not shared and not catalog.loading
            and catalog:IsVisible() and catalog:syncFavorites() then
            refresh()
        end
    end)
end
catalog:RegisterEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
catalog:SetScript("OnEvent", function()
    if selected then atlas.refreshPendingCard("owned", selected.id) end
    atlas.onMountFavoritesChanged()
end)
function atlas.refreshMountQualities()
    if not frame:IsShown() or not page:IsShown() then return end
    catalog:redraw()
    if selected then titleArea:updateQuality(selected) end
    if collectedState:IsShown() then collectedState:updateQuality() end
end
local function colorCatalogRow(row)
    local r, g, b = .129, .133, .243
    if row.selected then r, g, b = .145, .12, .24 end
    if row.hovered then
        r, g, b = r * .94 + .06, g * .94 + .06, b * .94 + .06
    end
    for _, texture in ipairs(row.bg) do texture:SetVertexColor(r, g, b) end
end
function catalog:markSelected(row, active)
    row.selected = active
    colorCatalogRow(row)
    row.line:SetShown(active)
    for _, texture in ipairs(row.selection) do texture:SetShown(active) end
end
function catalog:refreshRowHistory(row)
    local mount = row.item
    local history = mount and mount.availability and mount.availability.unique and ui.sourceHistory(mount)
    if not history or history == "" or not row:IsMouseOver() then
        if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
        return
    end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    ui.tooltipTitle(atlas.displayMountName(mount))
    ui.tooltipLine(L("SOURCE_HISTORY"), unpack(ui.gold))
    ui.tooltipSourceText(history)
    GameTooltip:Show()
end
function catalog:makePlanMarker(row)
    local holder = ui.place(CreateFrame("Frame", nil, row), row, 240, 11, 19, 19)
    holder:EnableMouse(false)
    local icon = ui.icon(holder, 0, 0, 19, "Route")
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", holder, "CENTER")
    icon:SetVertexColor(unpack(ui.gold))
    icon:Hide()

    local mountID, planID, owned
    local amount, target = 0, 0
    local function draw(value)
        amount = value
        local size = 13 + 6 * value
        icon:SetSize(size, size)
        icon:SetAlpha(value)
        icon:SetShown(value > 0)
    end
    local function finish()
        ui.stopTransition(holder)
        draw(target)
        row.name:SetWidth((owned or target == 1) and 187 or 209)
    end
    row:HookScript("OnHide", finish)
    function row:updatePlanMarker(id, plan, planned, collected)
        owned = collected
        local nextTarget = planned and 1 or 0
        if mountID ~= id or planID ~= plan or not self:IsVisible() then
            mountID, planID, target = id, plan, nextTarget
            finish()
        elseif target ~= nextTarget then
            target = nextTarget
            local start = amount
            if start == target then
                finish()
                return
            end
            self.name:SetWidth(187)
            local duration = (planned and .18 or .15) * math.abs(target - start)
            ui.transition(holder, duration, function(t)
                draw(start + (target - start) * t)
                if t == 1 then self.name:SetWidth((owned or planned) and 187 or 209) end
            end)
        else
            self.name:SetWidth((owned or planned or amount > 0) and 187 or 209)
        end
    end
end

function catalog:render(row, mount)
    local r, g, b = atlas.qualityColor(atlas.mountDisplayQuality(mount.id))
    row.icon:SetTexture(mount.icon or 134400)
    if r then
        row.iconBorder:SetColorTexture(r, g, b)
        row.name:SetTextColor(r, g, b)
    else
        row.iconBorder:SetColorTexture(unpack(ui.rule))
        row.name:SetTextColor(unpack(ui.paper))
    end
    self:markSelected(row, mount == selected)
    local owned = atlas.collection and atlas.collection.byID[mount.id] == true
    local planID = not shared and not owned and atlas.activePlanID() or nil
    local planned = planID and atlas.isPlanned(mount, planID)
    row.bookmark:SetShown(owned)
    self:updateFavorite(row)
    row:updatePlanMarker(mount.id, planID, planned, owned)
    local killed = atlas.isKilled(mount)
    local status = owned and (killed and "UI_COLLECTED_BOSS_DEFEATED" or "UI_COLLECTED") or (killed and "UI_BOSS_DEFEATED" or "")
    local unique = mount.availability and mount.availability.unique
    if unique then
        status = status ~= "" and (L(status) .. "  ·  " .. L("SOURCE_UNIQUE")) or "SOURCE_UNIQUE"
    end
    row.status:SetText(status)
    row.status:SetTextColor(unpack(owned and ui.mint or unique and ui.gold or ui.muted))
    row.name:SetHeight(status == "" and 40 or 22)
    row.name:SetMaxLines(status == "" and 2 or 1)
    row.name:SetText(atlas.displayMountName(mount))
    if GameTooltip:IsOwned(row) then self:refreshRowHistory(row) end
end
for _, row in ipairs(catalog.rows) do
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript("OnClick", function(self, button)
        if button == "RightButton" then ui.openMountMenu(self)
        else catalog:onClick(self.item) end
    end)
    row.bg = ui.surface(row, 0, 0, 264, 42, false, "RoundedFill")
    row:GetHighlightTexture():SetAlpha(0)
    row:HookScript("OnEnter", function()
        row.hovered = true
        colorCatalogRow(row)
        catalog:refreshRowHistory(row)
    end)
    local function clearRowHover()
        row.hovered = false
        colorCatalogRow(row)
        if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
    end
    row:HookScript("OnLeave", clearRowHover)
    row:HookScript("OnHide", clearRowHover)
    row.selection = ui.surface(row, 0, 0, 264, 42, false, "OrnateOutline")
    for _, texture in ipairs(row.selection) do
        texture:SetDrawLayer("BACKGROUND", 2)
    end
    row.line = ui.fill(row, 1, 5, 2, 32, ui.gold)
    row.line:SetDrawLayer("BORDER")
    row.icon, row.iconBorder = ui.squareIcon(row, 5, 3, 36, ui.rule)
    row.icon:SetTexCoord(.07, .93, .07, .93)
    row.favorite = row:CreateTexture(nil, "OVERLAY")
    row.favorite:SetAtlas("PetJournal-FavoritesIcon", true)
    row.favorite:SetPoint("TOP", row, "TOPLEFT", 5, 0)
    row.favorite:Hide()
    row.name = ui.text(row, 48, 1, 209, 40, 15, "")
    row.name.atlasGameText = true
    row.bookmark = row:CreateTexture(nil, "ARTWORK")
    ui.place(row.bookmark, row, 240, 0, 18, 22)
    row.bookmark:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\Bookmark.tga")
    catalog:makePlanMarker(row)
    row.status = ui.text(row, 48, 22, 187, 16, 11, "", ui.muted)
    bindHover(row, function() return row.item end)
end

local lastKey, lastFilter, lastSourceFilter, lastSourceSubtype, lastFrequency, lastExpansion
local lastCollection
function catalog:matchesCollection(id)
    if shared and shared.byID[id] ~= true then return false end
    if activeFilter == 1 then return true end
    local owned = atlas.collection and atlas.collection.byID[id]
    return owned == (activeFilter == 2 or activeFilter == 4)
end

function search:cancelPending()
    if not self.pending then return end
    self.pending:Cancel()
    self.pending = nil
end
local function searchResultsChanged()
    catalog.needsRefresh = true
    -- Let the pending input include any names the index just resolved.
    if not search.pending and page:IsVisible() then refresh() end
end
page:HookScript("OnHide", function()
    search:cancelPending()
    atlas.setCatalogSearchActive(nil)
    if searchQuery.key ~= "" and not searchQuery.mountIDs then catalog.needsRefresh = true end
end)

refresh = function(preferredMount)
    search:cancelPending()
    catalog.calendar:setActive(catalog.activeEventMounts ~= nil)
    local favoritesOnly = catalog:isFavoritesOnly()
    catalog:updateFavoritesFilter(favoritesOnly, shared ~= nil)
    local text = search:GetText()
    if searchQuery.text ~= text then
        local query = atlas.searchQuery(text)
        -- The index targets the query object, including a pending match after a case-only edit.
        if not searchQuery.mountIDs and query.key == searchQuery.key and query.layout == searchQuery.layout then
            searchQuery.text = text
        else
            searchQuery = query
        end
    end
    local key = searchQuery.key .. "\n" .. (searchQuery.layout or "")
    hint:SetShown(text == "" and not search:HasFocus())
    clear:SetShown(text ~= "" or expansionFilter ~= nil)
    hint:SetText(expansionFilter and expansionFilter.name or "UI_SEARCH_CATALOG")
    local sortMode, reversed = catalog:sortMode(), catalog:sortReversed()
    catalog:updateSortArrow(sortMode, reversed)
    if catalog.loading then
        catalog.loadingLabel:Show()
        atlas.setCatalogSearchActive(nil)
        found:SetText("")
        collectionStatus:Hide()
        collectionBadge:setProgress()
        showEmpty(false)
        if favoritesOnly then return selectMount(nil) end
        if not preferredMount and not selected and not shared and not catalog.wantsPlan and not catalog.activeEventMounts and activeFilter == 1
            and searchQuery.key == "" and not (sourceFilter or sourceSubtype or frequency or expansionFilter) and atlas.mounts[1] then
            preferredMount = atlas.resolveJournalMount(atlas.mounts[1].id)
            catalog.loadingPreview = preferredMount
        end
        selectMount(preferredMount or selected)
        return
    end
    if page:IsVisible() then atlas.setCatalogSearchActive(searchQuery, searchResultsChanged) end
    local collection = atlas.collection
    if sourceMenu.journalRevision ~= atlas.journalSourceRevision then
        sourceMenu.journalRevision, sourceMenu.categories = atlas.journalSourceRevision, nil
        catalog.needsRefresh = true
    end
    sourceMenu:prepare()
    local queryChanged = lastKey ~= key or catalog.lastSearchMountIDs ~= searchQuery.mountIDs
    if not shared and (catalog.favoritesDirty or catalog.favoriteCollection ~= collection) then catalog:syncFavorites() end
    local favorites = not shared and catalog.favorites
    local ordered = atlas.sortedCatalogMounts(sortMode, reversed, favorites)
    local filtersChanged = queryChanged or catalog.lastSortMode ~= sortMode or catalog.lastReversed ~= reversed
        or catalog.lastFavoritesOnly ~= favoritesOnly
        or catalog.lastEventMounts ~= catalog.activeEventMounts
        or lastFilter ~= activeFilter or lastSourceFilter ~= sourceFilter
        or lastSourceSubtype ~= sourceSubtype or lastFrequency ~= frequency or lastExpansion ~= expansionFilter
    if not filtersChanged and not catalog.needsRefresh and collection == lastCollection and catalog.lastOrder == ordered then
        selectMount(preferredMount or selected)
        return
    end
    if catalog.needsRefresh or collection ~= lastCollection then
        lastCollection = collection
        local collected, total = 0, 0
        if shared then
            total = #atlas.mounts
            collected = shared.collected or 0
        elseif collection then
            collected, total = collection.collected, collection.total
        end
        collectionBadge:setProgress(not (shared and shared.status) and collected or nil, total)
    end
    for i, button in ipairs(filters) do button:setActive(i == activeFilter) end
    collectionStatus:SetText(shared and shared.status or "")
    collectionStatus:SetShown(shared ~= nil and shared.status ~= nil)
    local allSources = not sourceSubtype and not frequency and not sourceFilter and not expansionFilter
    sourceMenu.all:SetShown(allSources)
    for _, category in ipairs(sourceCategories) do
        sourceMenu[category.key]:SetShown(sourceFilter == category.key)
    end
    sourceMenu.rare:SetShown(sourceSubtype == "rare")
    sourceMenu.raid:SetShown(sourceSubtype == "raid")
    sourceMenu.daily:SetShown(frequency == "daily")
    sourceMenu.weekly:SetShown(frequency == "weekly")
    sourceMenu:setFiltered(not allSources)
    catalog.lastOrder = ordered
    local matches, wanted, keep = ordered, preferredMount or selected, false
    if wanted == catalog.loadingPreview and not preferredMount and not catalog.revealAfterLoading then wanted = nil end
    catalog.loadingPreview = nil
    if not shared and not favoritesOnly and activeFilter == 1 and allSources and searchQuery.key == "" and not catalog.activeEventMounts then
        keep = wanted and atlas.mountByID(wanted.id) == wanted
    else
        matches = {}
        for _, mount in ipairs(ordered) do
            if (not favoritesOnly or favorites and favorites[mount.id])
                and catalog:matchesCollection(mount.id)
                and (not catalog.activeEventMounts or catalog.activeEventMounts[mount.id] == mount.spell and mount.spell ~= nil)
                and (not sourceSubtype or (sourceSubtype == "rare" and mount.locations and mount.kind ~= "Исследование")
                or (sourceSubtype == "raid" and (mount.isRaid or mount.kind == "Рейд")))
                and atlas.matchesMountSearch(mount, searchQuery)
                and (not expansionFilter or atlas.collectionCategory(mount) == expansionFilter.id)
                and (not frequency or mount.questFrequency == frequency or atlas.lootFrequency(mount) == frequency)
                and sourceMenu:matches(mount, sourceFilter) then
                matches[#matches + 1] = mount
                if wanted == mount then keep = true end
            end
        end
    end
    catalog.needsRefresh = nil
    catalog.lastFavoritesOnly = favoritesOnly
    catalog.lastEventMounts = catalog.activeEventMounts
    catalog.lastSearchMountIDs = searchQuery.mountIDs
    catalog.lastSortMode, catalog.lastReversed = sortMode, reversed
    if filtersChanged then catalog:resetScroll() end
    lastExpansion = expansionFilter
    lastKey, lastFilter, lastSourceFilter, lastSourceSubtype, lastFrequency = key, activeFilter, sourceFilter, sourceSubtype, frequency
    catalog.items = matches
    local n = #matches
    local preparing = n == 0 and not collectionStatus:IsShown() and sourceFilter and sourceMenu.categories.cursor ~= nil
    catalog.loadingLabel:SetShown(preparing == true)
    showEmpty(n == 0 and not preparing and not collectionStatus:IsShown())
    found:SetText((preparing or collectionStatus:IsShown()) and "" or tostring(n))
    selectMount(keep and wanted or matches[1], queryChanged)
    if catalog.revealAfterLoading then
        if selected == catalog.revealAfterLoading then catalog:reveal(selected) end
        catalog.revealAfterLoading = nil
    end
end

local function searchChanged(self, userInput)
    local text = self:GetText()
    if not userInput or text == "" or text:find("|H", 1, true) or not page:IsVisible() then
        refresh()
        return
    end
    self:cancelPending()
    -- Editing a reward label releases its explicit list, even if the next keystroke restores the label.
    if searchQuery.mountIDs and text ~= searchQuery.text then searchQuery = atlas.searchQuery(text) end
    clear:Show()
    self.pending = C_Timer.NewTimer(.1, function()
        self.pending = nil
        if page:IsVisible() then refresh() end
    end)
end
function search:setFilter(value, mountIDs)
    self:cancelPending()
    self:SetScript("OnTextChanged", nil)
    self:SetText(value)
    searchQuery = atlas.searchQuery(value)
    searchQuery.mountIDs = mountIDs
    self:SetScript("OnTextChanged", searchChanged)
end

-- External links can target a journal that is already open behind another panel.
function atlas.showWindow()
    if frame:IsShown() then frame:Raise() else frame:Show() end
end
local function openCatalogMount(mount, route, itemFilter)
    cardTabs.requestedRoute, cardTabs.requestedMount = route or mount and mount.planRoute, mount and mount.id
    if cardTabs.requestedRoute then mount = atlas.resolveJournalMount(mount.id) or mount end
    if shared then returnToCollection() end
    catalog.activeEventMounts, catalog.beforeEventMount = nil, nil
    catalog.favoritesOnly = false
    activeFilter = 1
    sourceSubtype, frequency = nil, nil
    sourceFilter = nil
    expansionFilter = nil
    search:setFilter(itemFilter and itemFilter.name or "", itemFilter and itemFilter.mounts)
    if frame:IsShown() then frame:Raise() end
    showPage(false, mount)
    if mount then
        if catalog.loading then catalog.revealAfterLoading = mount else catalog:reveal(mount) end
    else search:SetFocus() end
end

function atlas.openMountCard(mountID, route, itemFilter)
    if type(mountID) ~= "number" then return false end
    local mount = atlas.resolveJournalMount(mountID)
    if not mount then return false end
    if route == "anniversary" and (atlas.anniversaryActive() ~= true
        or not atlas.anniversaryRoutes[mountID] or atlas.anniversaryRoutes[mountID].spell ~= mount.spell) then return false end
    openCatalogMount(mount, route, itemFilter)
    return true
end

-- Use the card's vendor selection and waypoint search to locate the offer shown in the tree.
function atlas.openTreeMount(id, vendor)
    local event = vendor and atlas.anniversaryRoutes[id]
    local route = event and event.eventOnly and atlas.anniversaryActive() and "anniversary" or nil
    -- The same mount may still be showing another holiday or the other faction's seller.
    if vendor and selected and selected.id == id then
        vendorMount, locationIndex, catalog.pointSearch = nil, 0, nil
    end
    if not atlas.openMountCard(id, route) then return false end
    if not vendor or vendor == "" or not selected or selected.id ~= id then return true end

    local offer = currentVendor()
    if not offer or offer.name ~= vendor then
        catalog.pointSearch = atlas.searchQuery(vendor)
        locationIndex = 0
        atlas.refreshDetails(true)
        offer = currentVendor()
    end
    -- Both a retained page and a name match can pick the other faction's waypoint.
    local side = offer and (offer.faction or offer.waypoints and atlas.sourcePointFaction(offer.waypoints[locationIndex]))
    if side and side ~= UnitFactionGroup("player") then
        vendorMount, locationIndex = nil, 0
        atlas.refreshDetails(true)
    end
    return true
end

local function openExpansion(expansion)
    catalog.activeEventMounts = nil
    catalog.favoritesOnly = false
    expansionFilter = expansion
    activeFilter, sourceSubtype, frequency, sourceFilter = expansion.event and 1 or 3, nil, nil, nil
    search:setFilter("")
    showPage(false)
end
local function refreshJournal(mount)
    if not frame:IsShown() or (settings and settings:IsShown()) then return end
    catalog.loading = not atlas.prepareJournal()
    local plan = catalog.wantsPlan and not catalog.loading
    if plan and not planner then planner = atlas.makePlanner(frame, openCatalogMount, openExpansion) end
    if plan and not planner:IsShown() then RequestRaidInfo() end
    local pageChanged = page:IsShown() == plan
    page:SetShown(not plan)
    if planner then planner:SetShown(plan) end
    if pageChanged then setFooter() end
    if plan then
        atlas.refreshPlanSnapshot()
        planner:update()
    else refresh(mount) end
end
showPage = function(plan, mount)
    catalog.wantsPlan = plan == true and not shared
    if settings then settings:Hide() end
    settingsTab:setActive(false)
    search:ClearFocus()
    setFooter()
    -- Read the moving underline before deactivating its previous tab.
    local target = catalog.wantsPlan and planTab or catalogTab
    local other = catalog.wantsPlan and catalogTab or planTab
    target:setActive(true)
    other:setActive(false)
    if mount and not frame:IsShown() then
        selectMount(mount)
        frame:Show()
    else refreshJournal(mount) end
end
search:SetScript("OnTextChanged", searchChanged)
local function fitWindow()
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    local previous = frame:GetScale()
    if width <= 24 or height <= 24 then return previous end
    local scale = math.min(atlas.windowScale() / 100, (width - 24) / w, (height - 24) / h)
    if scale ~= previous then
        local x, y = frame:GetCenter()
        local parentX, parentY = UIParent:GetCenter()
        if x and y and parentX and parentY then
            local offsetX, offsetY = x * previous - parentX, y * previous - parentY
            frame:ClearAllPoints()
            frame:SetScale(scale)
            frame:SetPoint("CENTER", UIParent, "CENTER", offsetX / scale, offsetY / scale)
        else
            frame:SetScale(scale)
        end
    end
    local effectiveScale = frame:GetEffectiveScale()
    local ruleHeight = PixelUtil and PixelUtil.GetNearestPixelSize
        and PixelUtil.GetNearestPixelSize(1, effectiveScale, 1) or math.max(1, 1 / effectiveScale)
    for _, line in ipairs(footerRules) do line:SetHeight(ruleHeight) end
    if atlas.fitTreeWindow then atlas.fitTreeWindow() end
    if atlas.fitHuntWindow then atlas.fitHuntWindow() end
    if atlas.refreshWindowScaleSetting then atlas.refreshWindowScaleSetting(scale) end
    return scale
end
local function normalizeWindowScale(value)
    if type(value) ~= "number" or value ~= value then return 100 end
    return math.max(minimumWindowScale, math.min(maximumWindowScale, math.floor(value + .5)))
end
local function windowSettings(write)
    if write then
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
    end
    local saved = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(saved) == "table" and saved or {}
end
do
    local apply = ui.journalHeader(frame, guide, collectionBadge, catalog.calendar,
        settingsTab.hunt, atlas.collectionTreeButton)
    local function layoutID(value)
        if type(value) == "number" and value >= 0 and value <= 7 and value % 1 == 0 then return value end
        return 0
    end
    function atlas.headerLayout()
        return layoutID(windowSettings().headerLayout)
    end
    function atlas.layoutJournalShortcuts()
        apply(shared and 0 or atlas.headerLayout())
    end
    function atlas.setHeaderLayout(value)
        local id = layoutID(value)
        windowSettings(true).headerLayout = id ~= 0 and id or nil
        atlas.layoutJournalShortcuts()
    end
    atlas.layoutJournalShortcuts()
end
function atlas.windowScale()
    return normalizeWindowScale(windowSettings().windowScale)
end
function atlas.setWindowScale(value)
    windowSettings(true).windowScale = normalizeWindowScale(value)
    return fitWindow()
end
function atlas.treeWindowScale()
    return normalizeWindowScale(windowSettings().treeWindowScale)
end
function atlas.huntWindowScale()
    return normalizeWindowScale(windowSettings().huntWindowScale or atlas.windowScale())
end
function atlas.setHuntWindowScale(value)
    windowSettings(true).huntWindowScale = value and normalizeWindowScale(value) or nil
    if atlas.fitHuntWindow then atlas.fitHuntWindow() end
    if atlas.refreshWindowScaleSetting then atlas.refreshWindowScaleSetting() end
    return atlas.effectiveHuntWindowScale()
end
function atlas.setTreeWindowScale(value)
    windowSettings(true).treeWindowScale = normalizeWindowScale(value)
    if atlas.fitTreeWindow then atlas.fitTreeWindow() end
    if atlas.refreshWindowScaleSetting then atlas.refreshWindowScaleSetting() end
    return atlas.effectiveTreeWindowScale()
end
function atlas.effectiveWindowScale()
    return frame:GetScale()
end
function atlas.onJournalChanged() refreshJournal() end
function atlas.onCatalogAttemptsChanged()
    if catalog.attemptSortPending or not page:IsVisible() or catalog:sortMode() ~= "attemptChance" then return end
    catalog.attemptSortPending = true
    C_Timer.After(.1, function()
        catalog.attemptSortPending = nil
        if page:IsVisible() and catalog:sortMode() == "attemptChance" then refresh() end
    end)
end
function atlas.refreshSourceRoutes()
    sourceMenu.categories = nil
    catalog.needsRefresh = true
    if page:IsVisible() then refresh() end
end
frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
frame:RegisterEvent("UI_SCALE_CHANGED")
frame:RegisterEvent("QUEST_LOG_UPDATE")
frame:RegisterEvent("QUEST_TURNED_IN")
frame:RegisterEvent("BAG_UPDATE_DELAYED")
frame:RegisterEvent("NEW_TOY_ADDED")
frame:SetScript("OnEvent", function(self, event, button)
    if event == "GLOBAL_MOUSE_UP" then
        if button == "LeftButton" then self:stopWindowDrag() end
    elseif event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" then fitWindow()
    elseif event == "NEW_TOY_ADDED" then
        if card:IsVisible() and cardDetails.questRoutes then atlas.refreshDetails(true) end
    elseif event == "BAG_UPDATE_DELAYED" then
        catalog:refreshPlanCondition()
    elseif event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN" then
        if not card:IsVisible() or not selected then return end
        catalog:refreshPlanCondition()
        cardDetails:queueCollectionProgress()
        local note = atlas.acquisitionNotes[selected.id]
        if note and note.worldQuest then cardDetails:refreshReward() end
        local progress = cardDetails.itemProgress
        local goal = progress and progress.questItemGoal
        if progress and progress.actionGoal then
            if atlas.actionGoalCount(progress.actionGoal, progress.required) ~= progress.collected then
                atlas.refreshSourceDetails()
            end
        elseif goal then
            if atlas.questProgressStepCompleted(goal.quest, false) or atlas.questItemCount(goal) ~= progress.collected then
                atlas.refreshSourceDetails()
            end
        elseif cardDetails.questRoutes then
            local done, _, branch, owned = atlas.guideRouteProgress(cardDetails.questRoutes)
            if done ~= cardDetails.routeDone or branch ~= cardDetails.routeBranch or owned ~= cardDetails.routeToy then
                atlas.refreshDetails(true)
            end
        elseif cardDetails.directQuestSteps then
            local done, total = atlas.questRewardChainProgress(cardDetails.directQuestReward, cardDetails.directQuestSteps)
            if done ~= cardDetails.periodicDone or total ~= cardDetails.periodicTotal then atlas.refreshDetails(true) end
        elseif cardDetails.questChain and cardDetails.questChain.quests or atlas.periodicQuestChains[selected.id] then
            atlas.refreshDetails(true)
        elseif detailArea:IsVisible() and detailArea.questSource then detailArea:updateQuest(true) end
    end
end)
local function finishSearch(self)
    if self.pending then refresh() end
    self:ClearFocus()
end
search:SetScript("OnEscapePressed", finishSearch)
search:SetScript("OnEnterPressed", finishSearch)
frame:SetScript("OnShow", function()
    frame:Raise()
    fitWindow()
    setFooter()
    refreshJournal()
end)
showPage(false)
function atlas.toggleSettings()
    if shared then return end
    if not settings then settings = atlas.makeSettings(frame) end
    if frame:IsShown() and settings:IsShown() then showPage(catalog.wantsPlan); return end
    search:ClearFocus()
    page:Hide()
    if planner then planner:Hide() end
    catalogTab:setActive(false)
    planTab:setActive(false)
    settingsTab:setActive(true)
    settings:Show()
    atlas.showWindow()
    setFooter()
end
local ownCatalog

local function setSharedControls(show)
    planTab.caption:SetText(show and "UI_BACK" or "UI_PLANNER")
    ui.setIcon(planTab.glyph, show and "Reset" or "TabCompass")
    planTab.glyphDetail:SetShown(not show)
    settingsTab:SetShown(not show)
    settingsTab.hunt:SetShown(not show)
    settingsTab.divider:SetShown(not show)
    for id, button in ipairs(filters) do button:SetShown(show == (id > 3)) end
    collectionBadge:EnableMouse(not show)
    guide:SetText(show and L("UI_COLLECTION_NAME", shared.owner:match("^[^-]+") or shared.owner)
        or "UI_FIELD_GUIDE_HEADING")
    atlas.layoutJournalShortcuts()
end

returnToCollection = function()
    if not shared then return end
    ui.hideTooltipIn(page)
    shared = nil
    catalog.needsRefresh = true
    setSharedControls(false)
    activeFilter, sourceSubtype, frequency = ownCatalog.activeFilter, ownCatalog.sourceSubtype, ownCatalog.frequency
    sourceFilter, expansionFilter, selected = ownCatalog.sourceFilter, ownCatalog.expansionFilter, ownCatalog.selected
    catalog.activeEventMounts = ownCatalog.eventsOnly and select(3, atlas.activeAtlasEvents()) or nil
    catalog.beforeEventMount = ownCatalog.beforeEventMount
    search:setFilter(ownCatalog.search, ownCatalog.searchMountIDs)
    local previous = ownCatalog
    ownCatalog = nil
    showPage(false)
    if not frame:IsShown() then refresh() end
    if selected == previous.selected then
        cardTabs.active = previous.tab
        cardTabs.awaitingVendorCalendar = previous.awaitingVendorCalendar
        locationIndex, vendorIndex, vendorMount = previous.locationIndex, previous.vendorIndex, selected
    end
    if previous.sortMode == catalog:sortMode() and previous.reversed == catalog:sortReversed() then
        catalog.offset = previous.offset
    else
        catalog:resetScroll()
    end
    if page:IsVisible() then catalog:redraw(false, true) end
    atlas.refreshDetails(true)
end

function atlas.showSharedCatalog(owner)
    if not shared then
        if search.pending then refresh() end
        ownCatalog = {
            eventsOnly = catalog.activeEventMounts ~= nil, beforeEventMount = catalog.beforeEventMount,
            activeFilter = activeFilter, sourceSubtype = sourceSubtype, frequency = frequency,
            sourceFilter = sourceFilter, expansionFilter = expansionFilter,
            search = search:GetText(), searchMountIDs = searchQuery.mountIDs,
            selected = selected, offset = catalog.offset, sortMode = catalog:sortMode(),
            reversed = catalog:sortReversed(),
            locationIndex = locationIndex, vendorIndex = vendorIndex, tab = cardTabs.active,
            awaitingVendorCalendar = cardTabs.awaitingVendorCalendar,
        }
    end
    ui.hideTooltipIn(page)
    shared = { owner = owner, byID = {}, status = "UI_LOADING_COLLECTION" }
    catalog.activeEventMounts, catalog.beforeEventMount = nil, nil
    catalog.needsRefresh = true
    activeFilter, sourceSubtype, frequency, sourceFilter, expansionFilter = 1, nil, nil, nil, nil
    selected = nil
    catalog:resetScroll()
    search:setFilter("")
    setSharedControls(true)
    showPage(false)
    atlas.showWindow()
    return shared
end

function atlas.finishSharedCatalog(request, snapshot)
    if shared ~= request then return end
    if snapshot then
        local collected = snapshot.count
        if collected == nil then
            collected = 0
            for _, owned in pairs(snapshot.collected) do
                if owned == true then collected = collected + 1 end
            end
        end
        shared.owner, shared.byID, shared.collected, shared.status = snapshot.owner, snapshot.collected, collected, nil
        setSharedControls(true)
    else
        shared.status = "UI_COLLECTION_LOAD_FAILED"
    end
    catalog.needsRefresh = true
    refresh()
end

frame:HookScript("OnHide", returnToCollection)
function atlas.toggleWindow() frame:SetShown(not frame:IsShown()) end
function atlas.centerWindow()
    frame:stopWindowDrag()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER")
end
do
    local function handleSlash(message)
        local command = (message or ""):lower():match("^%s*(.-)%s*$")
        if command == "minimap" or command:match("^minimap%s+show$") then
            atlas.showMinimapButton()
        elseif command:match("^minimap%s+hide$") then
            atlas.hideMinimapButton()
        elseif command == "center" then
            atlas.centerWindow()
            atlas.resetTreeWindowPosition()
            if atlas.resetHuntWindowPositions then atlas.resetHuntWindowPositions() end
        elseif command == "" then atlas.toggleWindow() end
    end
    for _, alias in ipairs({ "paw", "pawatlas" }) do
        atlas:RegisterChatCommand(alias, handleSlash)
    end
end
if UISpecialFrames then table.insert(UISpecialFrames, "MountAtlasWindow") end
