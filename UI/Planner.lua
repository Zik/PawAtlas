local _, atlas = ...
local ui = atlas.ui
local L = atlas.L

local function hidePlanTooltip(owner)
    if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end

local function targetKey(mount)
    return mount and (mount.planKey or mount.id)
end

local function targetStatusLabel(state, mount)
    if mount.planRoute then
        if state == "available" then return "UI_AVAILABLE" end
        if state == "ineligible" then return "UI_UNAVAILABLE" end
        if state == "unknown" or state == "stale" then return "UI_NO_DATA" end
    end
    return ui.planStatusLabel(state, mount)
end

local function rosterIcon(parent, centerX, size)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("CENTER", parent, "LEFT", centerX, 0)
    icon:SetHeight(size)
    return icon
end

local function setRosterIcon(icon, character)
    local size = icon:GetHeight()
    if character and character.guid then
        icon:SetWidth(size)
        ui.setCharacterClassIcon(icon, character)
    else
        ui.setWarbandIcon(icon)
    end
end

local function showExpansionTooltip(tile)
    local expansion = tile.expansion
    if not expansion or not expansion.event then return end
    GameTooltip:SetOwner(tile, "ANCHOR_TOP")
    ui.tooltipTitle(expansion.name)
    ui.tooltipLine(L("UI_PAST_EVENT_MOUNTS_HINT"), 1, 1, 1, true)
    GameTooltip:Show()
end

local function expansionBoard(page, openExpansion)
    local board = ui.place(CreateFrame("Frame", nil, page), page, 0, 52, 970, 378)
    ui.text(board, 0, 0, 550, 28, 21, "UI_EXPANSIONS")
    ui.text(board, 0, 29, 920, 23, 14, "UI_CHOOSE_EXPANSION_HINT", ui.muted)
    local grid = ui.scrollingList(board, 0, 64, 970, 152, 2)
    grid.items = {}
    for i = 1, #atlas.expansions, 3 do
        grid.items[#grid.items + 1] = { atlas.expansions[i], atlas.expansions[i + 1], atlas.expansions[i + 2] }
    end
    for _, row in ipairs(grid.rows) do
        -- The row only groups tiles and handles scrolling; gaps are not actions.
        row:ClearHighlightTexture()
        row.tiles = {}
        for col = 1, 3 do
            local tile = ui.action(row, (col - 1) * 324, 0, 314, 142, nil, nil, function(self)
                if self.expansion then openExpansion(self.expansion) end
            end)
            local art = tile:CreateTexture(nil, "ARTWORK")
            ui.place(art, tile, 7, 7, 300, 128)
            art:SetTexCoord(0, 1, .04, .80)
            art:SetAlpha(.60)
            local mask = tile:CreateMaskTexture()
            mask:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\HeaderMask.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            mask:SetAllPoints(art)
            art:AddMaskTexture(mask)
            tile.art = art
            tile.logo = tile:CreateTexture(nil, "OVERLAY")
            ui.place(tile.logo, tile, 78, 10, 158, 78)
            tile.name = ui.text(tile, 12, 88, 290, 26, 15, "")
            tile.name:SetJustifyH("CENTER")
            tile.name:SetMaxLines(1)
            tile.count = ui.text(tile, 12, 114, 290, 20, 12, "", ui.muted)
            tile.count:SetJustifyH("CENTER")
            tile:EnableMouseWheel(true)
            tile:SetScript("OnMouseWheel", function(_, delta) grid:scroll(-delta) end)
            tile:HookScript("OnEnter", function(self)
                art:SetAlpha(.82)
                showExpansionTooltip(self)
            end)
            local function leaveTile(self)
                art:SetAlpha(.60)
                hidePlanTooltip(self)
            end
            tile:HookScript("OnLeave", leaveTile)
            tile:HookScript("OnHide", leaveTile)
            row.tiles[col] = tile
        end
    end
    function grid:onClick() end
    function grid:render(row, entries)
        for col, tile in ipairs(row.tiles) do
            local exp = entries[col]
            local changed = tile.expansion ~= exp
            if changed then hidePlanTooltip(tile) end
            tile.expansion = exp
            tile:SetShown(exp ~= nil)
            if exp then
                local counts = atlas.collection and atlas.collection.expansions[exp.id]
                local total, owned = counts and counts.total or 0, counts and counts.collected or 0
                tile.art:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Headers\\" .. (exp.art or exp.id) .. ".tga")
                tile.logo:ClearAllPoints()
                local logoWidth = exp.id == "Other" and 78 or 158
                local logoHeight = exp.logoAspect and logoWidth / exp.logoAspect or 78
                ui.place(tile.logo, tile, (314 - logoWidth) / 2, 49 - logoHeight / 2, logoWidth, logoHeight)
                -- Normalize the visible event artwork, excluding transparent
                -- press-kit padding. Reset UVs when recycled for another tile.
                if exp.logoUV then tile.logo:SetTexCoord(unpack(exp.logoUV))
                else tile.logo:SetTexCoord(0, 1, 0, 1) end
                local logo = exp.id == "Other" and "Brand\\MountAtlas" or ("Expansions\\" .. (exp.logo or exp.id))
                tile.logo:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\" .. logo .. ".tga")
                tile.name:SetText(exp.name)
                tile.count:SetText(owned .. " / " .. total)
                tile:SetEnabled(total > 0)
                tile:SetAlpha(total > 0 and 1 or .45)
                if changed and tile:IsVisible() and tile:IsMouseOver() then showExpansionTooltip(tile) end
            end
        end
    end
    function board:update() grid:redraw() end
    return board
end

local function showPlanTooltip(owner, name)
    if not name then return end
    ui.setTooltipOwner(owner)
    ui.tooltipTitle(name)
    ui.showTooltip(owner)
end

local function achievementLabel(mount)
    local function currentLabel(route)
        if route.key == "achievement" and route.state == "current" and not route.requirement then
            return L(atlas.labelKey(route.label))
        end
    end

    local primary = atlas.classifyMountSource(mount)
    if primary.state == "historical" then return end
    local label = currentLabel(primary)
    if label then return label end

    local grant = atlas.extraDirectGrantSource(mount)
    label = grant and currentLabel(atlas.classifyMountSource(mount, grant))
    if label then return label end

    for _, step in ipairs(mount.achievementSteps or {}) do
        if not step.purchase then
            return currentLabel(atlas.classifyMountSource(mount, {
                view = { kind = "Достижение" },
            }))
        end
    end
end

local function updateChoiceTint(row)
    local color = row.chosen and { .10, .19, .30, 1 } or { .075, .115, .17, 1 }
    row.selection:SetColorTexture(unpack(color))
    row.selection:SetShown(row.chosen or row.hovered)
    row.marker:SetShown(row.chosen)
end

local function toolbarButton(page, x, width, u, v, callback, selectedRow)
    local button = ui.place(CreateFrame("Button", nil, page), page, x, 1, width, 28)
    local surface = button:CreateTexture(nil, "BACKGROUND")
    surface:SetAllPoints()
    surface:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\PlannerButtons.tga")
    local hovered, active, pressed = false, false, false
    local function update()
        local left, row = u, v + (hovered and 32 or 0)
        if active and selectedRow then left, row = 220, selectedRow end
        surface:SetTexCoord(left / 512, (left + width) / 512, row / 128, (row + 28) / 128)
        local tint = not button:IsEnabled() and .60 or pressed and .86 or 1
        surface:SetVertexColor(tint, tint, tint)
    end
    function button:setActive(value) active = value; update() end
    button:SetScript("OnClick", callback)
    button:SetScript("OnEnter", function() hovered = button:IsEnabled(); update() end)
    local function clearHover()
        hovered, pressed = false, false
        update()
    end
    local function updateHover()
        hovered, pressed = button:IsEnabled() and button:IsMouseOver(), false
        update()
    end
    button:SetScript("OnLeave", clearHover)
    button:SetScript("OnHide", clearHover)
    button:SetScript("OnDisable", clearHover)
    button:SetScript("OnEnable", updateHover)
    button:SetScript("OnShow", updateHover)
    button:SetScript("OnMouseDown", function(self, mouseButton)
        if mouseButton == "LeftButton" then pressed = self:IsEnabled(); update() end
    end)
    button:SetScript("OnMouseUp", function(_, mouseButton)
        if mouseButton == "LeftButton" then updateHover() end
    end)
    update()
    return button
end

local function drawShareIcon(button)
    local x, y = button:GetWidth() / 2, button:GetHeight() / 2
    local links = ui.icon(button, x - 12, y - 12, 24, "ShareLinks")
    links:SetVertexColor(unpack(ui.gold))
    for _, center in ipairs({ { -5, 0 }, { 5, -6 }, { 5, 6 } }) do
        local node = ui.icon(button, x + center[1] - 4, y + center[2] - 4, 8, "Settings\\knob")
        node:SetDrawLayer("OVERLAY")
    end
end

local menuInset = 6

local function planProfileList(menu, selectProfile, openProfileMenu)
    local width = menu:GetWidth() - menuInset * 2
    local step, capacity = 36, 6
    ui.dropdownSurface(menu)
    local plans = ui.scrollingList(menu, menuInset, menuInset, width, step, capacity)
    ui.enableRowReorder(plans, step, function(profile)
        if profile.id ~= "personal" then return profile.id end
    end, function(id, anchor, after)
        if atlas.movePlanProfile(id, anchor, after) then
            plans.items = atlas.planProfiles()
            plans:redraw()
        end
    end)

    local function showProfileTooltip(row)
        if plans.dragID or not row.item then return end
        ui.setTooltipOwner(row)
        ui.tooltipTitle(row.item.name)
        ui.tooltipLine(L("UI_SELECT_PLAN_HINT"), unpack(ui.muted))
        if row.item.id ~= "personal" then ui.tooltipLine(L("UI_PLAN_ACTIONS_HINT"), unpack(ui.muted)) end
        ui.showTooltip(row)
    end

    for _, row in ipairs(plans.rows) do
        row.atlasCursorTooltip = true
        row:SetSize(width - 8, step)
        row:ClearHighlightTexture()
        row.selection = ui.fill(row, 0, 0, width - 8, step, { .10, .19, .30, 1 })
        row.marker = ui.fill(row, 0, 7, 2, 22, ui.gold)
        row.name = ui.text(row, 12, 0, width - 32, 35, 14, "")
        row.name.atlasGameText = true
        row.name:SetMaxLines(1)
        row.name:SetWordWrap(false)
        row.grip = ui.dragGrip(row, width - 25, 13)
        row:HookScript("OnEnter", function(self)
            self.hovered = true; updateChoiceTint(self)
            showProfileTooltip(self)
        end)
        local function leave(self)
            self.hovered = false; updateChoiceTint(self); hidePlanTooltip(self)
        end
        row:HookScript("OnLeave", leave)
        row:HookScript("OnHide", leave)
        local click = row:GetScript("OnClick")
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:HookScript("OnMouseDown", function(self)
            self.pressedProfile = self.item and self.item.id
        end)
        row:SetScript("OnClick", function(self, button, ...)
            local pressed = self.pressedProfile
            self.pressedProfile = nil
            if plans.dragID or self.didReorderDrag or not self.item or (pressed and pressed ~= self.item.id) then return end
            if button == "RightButton" then
                if self.item.id ~= "personal" then openProfileMenu(self.item.id) end
            else
                click(self, button, ...)
            end
        end)
    end
    function plans:render(row, profile)
        if row.profileID ~= profile.id then hidePlanTooltip(row) end
        row.profileID = profile.id
        row.name:SetText(profile.name)
        row.chosen = profile.id == atlas.activePlanID()
        row.name:SetTextColor(unpack(row.chosen and ui.gold or ui.paper))
        row.draggable = profile.id ~= "personal" and #self.items > 2
        row.name:SetWidth(width - (row.draggable and 43 or 32))
        for _, dot in ipairs(row.grip) do
            dot:SetShown(row.draggable)
            dot:SetAlpha(row.chosen and .86 or .62)
        end
        row:SetAlpha(self.dragID == profile.id and .48 or 1)
        updateChoiceTint(row)
        if GameTooltip:IsShown() and GameTooltip:IsOwned(row) then showProfileTooltip(row) end
    end
    function plans:onClick(profile)
        menu:Hide()
        if profile.id ~= atlas.activePlanID() and atlas.selectPlan(profile.id) then selectProfile() end
    end
    function plans:showProfiles(profiles)
        self.items = profiles
        if self.dragID then
            local retained
            for _, profile in ipairs(profiles) do
                if profile.id == self.dragID then retained = true; break end
            end
            if not retained or #profiles <= 2 then self:cancelReorder() end
        end
        local height = math.min(capacity, #profiles) * step
        self:SetHeight(height)
        menu:SetHeight(menuInset + height + 46)
        self:redraw()
        return height
    end
    return plans
end

local function removalNotice(page)
    local width, height = 508, 58
    local notice = ui.place(CreateFrame("Frame", nil, page), page, (970 - width) / 2, 487 - height, width, height)
    notice:SetFrameLevel(page:GetFrameLevel() + 10)
    notice:EnableMouse(true)
    ui.surface(notice, 0, 0, width, height, false, "SourceCard")
    local icon = ui.place(notice:CreateTexture(nil, "ARTWORK"), notice, 13, 9, 34, 34)
    icon:SetTexCoord(.08, .92, .08, .92)
    ui.text(notice, 57, 6, 305, 16, 12, "UI_TARGET_REMOVED", ui.muted)
    local caption = ui.text(notice, 57, 21, 305, 24, 15, "")
    caption.atlasGameText = true
    caption:SetMaxLines(1)
    caption:SetWordWrap(false)
    local timer = ui.text(notice, 365, 12, 34, 27, 13, "", ui.gold)
    timer:SetJustifyH("CENTER")
    local trackWidth = width - 28
    local track = ui.fill(notice, 14, height - 7, trackWidth, 2, { .25, .22, .16, 1 })
    track:SetDrawLayer("ARTWORK")
    local bar = ui.fill(notice, 14, height - 7, trackWidth, 2, ui.gold)
    bar:SetDrawLayer("ARTWORK", 1)
    local glow = notice:CreateTexture(nil, "OVERLAY")
    glow:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\SoftGlow.tga")
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(1, .45, .09)
    glow:SetSize(20, 10)
    glow:SetPoint("CENTER", bar, "RIGHT")
    local ember = notice:CreateTexture(nil, "OVERLAY", nil, 1)
    ember:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\SoftGlow.tga")
    ember:SetBlendMode("ADD")
    ember:SetVertexColor(1, .93, .62)
    ember:SetSize(6, 5)
    ember:SetPoint("CENTER", glow)
    local pending = {}
    local function update()
        local receipt = pending[#pending]
        local remaining = receipt and (receipt.expires - GetTime()) or 0
        if remaining <= 0 then
            wipe(pending)
            notice:Hide()
            return
        end
        bar:SetWidth(math.max(1, trackWidth * remaining / 5))
        glow:SetAlpha(.80 + .16 * math.sin(remaining * 19))
        local seconds = math.ceil(remaining)
        if notice.seconds ~= seconds then
            notice.seconds = seconds
            timer:SetText(L("UI_SECONDS_SHORT", seconds))
        end
        if notice.current ~= receipt then
            notice.current = receipt
            icon:SetTexture(receipt.mount.icon or 132261)
            caption:SetText(atlas.displayMountName(receipt.mount))
        end
    end
    ui.action(notice, 405, 11, 90, 28, "UI_UNDO", nil, function()
        local receipt = table.remove(pending)
        if atlas.undoPlannerRemoval(receipt) then page:update() end
        update()
    end)
    notice:SetScript("OnUpdate", update)
    notice:SetScript("OnHide", function() notice.current = nil end)
    notice:Hide()
    return function(receipt)
        for i = #pending, 1, -1 do
            local other = pending[i]
            if other.expires <= GetTime() or other.record == receipt.record
                and targetKey(other.mount) == targetKey(receipt.mount) then table.remove(pending, i) end
        end
        pending[#pending + 1] = receipt
        update()
        notice:Show()
    end
end

function atlas.makePlanner(parent, openMount, openExpansion)
    local page = ui.place(CreateFrame("Frame", nil, parent), parent, 35, 80, 970, 487)
    page:Hide()
    local planX, planWidth = 222, 240
    ui.icon(page, 0, 4, 21, "Route"):SetVertexColor(unpack(ui.gold))
    ui.text(page, 32, 0, planX - 40, 30, 21, "UI_PLANNER")
    local add = toolbarButton(page, 796, 174, 42, 65, function() openMount(nil) end)
    ui.icon(add, 12, 5, 18, "Plus"):SetVertexColor(unpack(ui.gold))
    ui.text(add, 34, 0, 132, 28, 14, "UI_ADD_A_GOAL"):SetJustifyH("CENTER")
    local selectedGUID, characters
    local menu, planMenu, planChanged
    local sources = atlas.makePlannerSources(page)
    local roster
    local sharing = atlas.makePlanSharing(page, function(keepSharing) planChanged(keepSharing) end)
    local dismiss = ui.button(page, 0, 0, 1, 1, function() menu:Hide(); planMenu:Hide() end)
    dismiss:ClearAllPoints()
    dismiss:SetAllPoints(parent)
    dismiss:SetFrameLevel(page:GetFrameLevel() + 12)
    dismiss:ClearHighlightTexture()
    dismiss:Hide()
    local characterX, characterWidth = 476, 254
    local fieldY, fieldHeight = 1, 28
    local menuY = fieldY + fieldHeight + 5
    local fieldSilver = { .87, .89, .92 }
    local picker = toolbarButton(page, characterX, characterWidth, 244, 1, function()
        planMenu:Hide()
        menu:SetShown(not menu:IsShown())
    end, 97)
    picker:SetFrameLevel(page:GetFrameLevel() + 13)
    local pickerIcon = rosterIcon(picker, 18, 18)
    local pickerName = ui.text(picker, 36, 0, characterWidth - 70, fieldHeight, 13, "UI_ENTIRE_WARBAND")
    pickerName:SetMaxLines(1)
    pickerName:SetWordWrap(false)
    ui.dropdownArrow(picker, characterWidth - 23, 8, 13):SetColor(fieldSilver)
    picker:HookScript("OnEnter", function(self) showPlanTooltip(self, picker.characterLabel or pickerName:GetText()) end)
    picker:HookScript("OnLeave", hidePlanTooltip)
    picker:HookScript("OnHide", hidePlanTooltip)
    menu = ui.place(CreateFrame("Frame", "MountAtlasPlannerCharacterMenu", page), page, characterX, menuY, characterWidth, 50)
    menu:SetFrameLevel(picker:GetFrameLevel() + 3)
    menu:EnableMouse(true)
    ui.dropdownSurface(menu)
    local characterListWidth = characterWidth - menuInset * 2
    local characterList = ui.scrollingList(menu, menuInset, menuInset, characterListWidth, 42, 7)
    local planPicker = toolbarButton(page, planX, planWidth, 1, 1, function()
        menu:Hide()
        planMenu:SetShown(not planMenu:IsShown())
    end, 65)
    planPicker:SetFrameLevel(picker:GetFrameLevel())
    local planName = ui.text(planPicker, 12, 0, planWidth - 44, fieldHeight, 13, "")
    planName.atlasGameText = true
    planName:SetMaxLines(1)
    planName:SetWordWrap(false)
    ui.dropdownArrow(planPicker, planWidth - 23, 8, 13):SetColor(fieldSilver)
    planMenu = ui.place(CreateFrame("Frame", "MountAtlasPlannerProfileMenu", page), page, planX, menuY, planWidth, 90)
    planMenu:SetFrameLevel(menu:GetFrameLevel())
    planMenu:EnableMouse(true)
    local plans = planProfileList(planMenu, function() planChanged() end, function(id)
        if not MenuUtil or not MenuUtil.CreateContextMenu then return end
        ui.hideTooltipIn(planMenu)
        local function edit(deleting)
            if not page:IsVisible() then return end
            for _, profile in ipairs(atlas.planProfiles()) do
                if profile.id == id then
                    planMenu:Hide()
                    sources:Hide()
                    if deleting then sharing:open(profile, true) else sharing:openName(profile) end
                    return
                end
            end
        end
        MenuUtil.CreateContextMenu(planPicker, function(_, root)
            root:CreateButton(L("UI_RENAME"), function() edit(false) end)
            root:CreateButton(L("UI_DELETE_PLAN"), function() edit(true) end)
        end)
    end)
    local activeProfile
    planPicker:HookScript("OnEnter", function(self) showPlanTooltip(self, activeProfile and activeProfile.name) end)
    planPicker:HookScript("OnLeave", hidePlanTooltip)
    planPicker:HookScript("OnHide", hidePlanTooltip)
    local share = toolbarButton(page, 744, 38, 1, 65, function()
        menu:Hide(); planMenu:Hide(); sources:Hide(); sharing:open(activeProfile)
    end)
    drawShareIcon(share)
    share:HookScript("OnEnter", function(self) showPlanTooltip(self, L("UI_SHARE_OR_IMPORT_A_PLAN")) end)
    share:HookScript("OnLeave", hidePlanTooltip)
    share:HookScript("OnHide", hidePlanTooltip)
    local create = ui.action(planMenu, 8, 0, planWidth - 16, 30, "UI_CREATE_PLAN", "Plus", function()
        planMenu:Hide(); sources:Hide(); sharing:openName()
    end)
    local planDivider = ui.fill(planMenu, 9, 0, planWidth - 18, 1, ui.rule)
    local function refreshPlans()
        local activeID = atlas.activePlanID()
        sharing:closeIfStale(activeID)
        local profiles = atlas.planProfiles()
        for _, profile in ipairs(profiles) do
            if profile.id == activeID then activeProfile = profile; break end
        end
        planName:SetText(activeProfile.name)
        if not planMenu:IsShown() then return end
        local listBottom = menuInset + plans:showProfiles(profiles)
        planDivider:ClearAllPoints()
        ui.place(planDivider, planMenu, 9, listBottom + 5, planWidth - 18, 1)
        create:ClearAllPoints()
        ui.place(create, planMenu, 8, listBottom + 10, planWidth - 16, 30)
    end
    planMenu:SetScript("OnShow", function()
        hidePlanTooltip(planPicker)
        refreshPlans()
        plans:reveal(activeProfile)
        dismiss:Show()
        planPicker:setActive(true)
    end)
    planMenu:SetScript("OnHide", function() dismiss:Hide(); planPicker:setActive(false) end)
    planMenu:Hide()
    local function refreshCharacterChoices()
        local settings = MountAtlasAccountDB.settings
        selectedGUID = type(settings) == "table" and type(settings.plannerCharacterGUID) == "string" and settings.plannerCharacterGUID or nil
        local choices, selected = { { label = L("UI_ENTIRE_WARBAND") } }, nil
        characters = atlas.accountCharacters()
        for _, character in ipairs(characters) do
            character.label = ui.characterRealmLabel(character)
            choices[#choices + 1] = character
            if selectedGUID == character.guid then selected = character end
        end
        if selectedGUID and not selected then
            selectedGUID = nil
            atlas.selectPlanCharacter(nil)
        end
        pickerName:SetText(selected and selected.name or choices[1].label)
        setRosterIcon(pickerIcon, selected)
        picker.characterLabel = selected and selected.label or choices[1].label
        characterList.items = choices
    end
    ui.enableCharacterReorder(characterList, 42)
    local characterTextX = 44
    local characterTextWidth = characterListWidth - characterTextX - 52
    for _, row in ipairs(characterList.rows) do
        row:SetSize(characterListWidth, 42)
        row.atlasCursorTooltip = true
        row.grip = ui.dragGrip(row, characterListWidth - 50, 15)
        row:ClearHighlightTexture()
        row.selection = ui.fill(row, 0, 0, characterListWidth, 42, { .10, .19, .30, 1 })
        row.marker = ui.fill(row, 0, 9, 2, 24, ui.gold)
        -- Align the rim with the visible name and realm, excluding line padding.
        row.icon, row.iconBorder = ui.squareIcon(row, 10, 8, 28, { 0, 0, 0, 1 })
        row.name = ui.text(row, characterTextX, 2, characterTextWidth, 21, 14, "")
        row.realm = ui.text(row, characterTextX, 23, characterTextWidth, 17, 12, "", ui.muted)
        row.name.atlasGameText, row.realm.atlasGameText = true, true
        row.realm:SetMaxLines(1)
        row.realm:SetWordWrap(false)
        row.name:SetMaxLines(1)
        row.name:SetWordWrap(false)
        local pin = ui.characterPinButton(row, characterListWidth - 40, 7, characterList)
        pin:HookScript("OnEnter", function()
            row.hovered = true; updateChoiceTint(row)
        end)
        pin:HookScript("OnLeave", function()
            row.hovered = row:IsMouseOver(); updateChoiceTint(row)
        end)
        row.pin = pin
        row:HookScript("OnEnter", function(self)
            self.hovered = true; updateChoiceTint(self)
            if not characterList.dragID then showPlanTooltip(self, self.item and self.item.label) end
        end)
        row:HookScript("OnLeave", function(self)
            self.hovered = self:IsMouseOver(); updateChoiceTint(self); hidePlanTooltip(self)
        end)
        row:HookScript("OnHide", function(self)
            self.hovered = false; updateChoiceTint(self); hidePlanTooltip(self)
        end)
    end
    function characterList:render(row, character, index)
        if row.characterGUID ~= character.guid then row.hovered = false; hidePlanTooltip(row) end
        row.characterGUID = character.guid
        row.draggable = self:canReorder(index)
        for _, dot in ipairs(row.grip) do dot:SetShown(row.draggable == true) end
        row:SetAlpha(self.dragID and self.dragID == character.guid and .48 or 1)
        row.name:SetText(character.name or character.label)
        row.realm:SetText(character.realm or "")
        row.name:ClearAllPoints()
        ui.place(row.name, row, characterTextX, character.guid and 2 or 0,
            character.guid and characterTextWidth or characterTextWidth + 40, character.guid and 21 or 41)
        row.name:SetTextColor(unpack(ui.characterClassColor(character)))
        row.icon:SetShown(character.guid ~= nil)
        row.iconBorder:SetShown(character.guid ~= nil)
        if character.guid then
            ui.setCharacterClassIcon(row.icon, character, true)
        elseif not row.warbandIcon then
            row.warbandIcon = rosterIcon(row, 24, 24)
            ui.setWarbandIcon(row.warbandIcon)
        end
        if row.warbandIcon then row.warbandIcon:SetShown(not character.guid) end
        row.chosen = character.guid == selectedGUID
        updateChoiceTint(row)
        if GameTooltip:IsShown() and GameTooltip:IsOwned(row) then showPlanTooltip(row, character.label) end
        row.pin:setCharacter(character)
    end
    function characterList:onClick(character)
        atlas.selectPlanCharacter(character.guid)
        menu:Hide()
        page:update()
    end
    menu:SetScript("OnShow", function()
        hidePlanTooltip(picker)
        characterList:redraw()
        for _, character in ipairs(characterList.items) do
            if character.guid == selectedGUID then characterList:reveal(character); break end
        end
        dismiss:Show()
        picker:setActive(true)
    end)
    menu:SetScript("OnHide", function() dismiss:Hide(); picker:setActive(false) end)
    if UISpecialFrames then
        table.insert(UISpecialFrames, menu:GetName())
        table.insert(UISpecialFrames, planMenu:GetName())
    end
    local rosterTooltipOwner
    page:SetScript("OnShow", function(self)
        self:RegisterEvent("GLOBAL_MOUSE_DOWN")
        self:RegisterEvent("MODIFIER_STATE_CHANGED")
    end)
    page:SetScript("OnEvent", function(_, event, key)
        if event == "MODIFIER_STATE_CHANGED" then
            if (key == "LSHIFT" or key == "RSHIFT") and rosterTooltipOwner and GameTooltip:IsShown()
                and GameTooltip:IsOwned(rosterTooltipOwner) and rosterTooltipOwner:IsVisible() then
                rosterTooltipOwner:showStatusTooltip()
            end
            return
        end
        if menu:IsShown() and not menu:IsMouseOver() and not picker:IsMouseOver() then menu:Hide() end
        if planMenu:IsShown() and not planMenu:IsMouseOver() and not planPicker:IsMouseOver() then planMenu:Hide() end
    end)
    menu:Hide()
    page:SetScript("OnHide", function(self)
        rosterTooltipOwner = nil
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        self:UnregisterEvent("MODIFIER_STATE_CHANGED")
        menu:Hide()
        planMenu:Hide()
        dismiss:Hide()
        picker:setActive(false)
        planPicker:setActive(false)
        sources:Hide()
        if roster then roster:Hide() end
        sharing:Hide()
    end)
    local board = expansionBoard(page, openExpansion)
    local rowStep, rowWidth, capacity = 50, 962, 9
    local list = ui.scrollingList(page, 0, 37, 970, rowStep, capacity)
    local overlay = CreateFrame("Frame", nil, list)
    overlay:SetAllPoints(list)
    overlay:SetFrameLevel(list:GetFrameLevel() + 8)
    overlay:EnableMouse(false)
    local marker = ui.fill(overlay, 2, 0, rowWidth - 4, 2, ui.gold)
    marker:Hide()
    local ghost = ui.place(CreateFrame("Frame", nil, overlay), overlay, 0, 0, 280, 38)
    ui.surface(ghost, 0, 0, 280, 38, true)
    local ghostIcon = ghost:CreateTexture(nil, "ARTWORK")
    ui.place(ghostIcon, ghost, 6, 6, 26, 26)
    ghostIcon:SetTexCoord(.08, .92, .08, .92)
    local ghostName = ui.text(ghost, 40, 0, 230, 38, 13, "")
    ghostName.atlasGameText = true
    ghostName:SetMaxLines(1)
    ghost:SetAlpha(.94)
    ghost:Hide()

    local drag
    local function updateDrag(elapsed)
        if not drag then return end
        local x, y = GetCursorPosition()
        local scale = list:GetEffectiveScale()
        local left, top = list:GetLeft(), list:GetTop()
        if not left or not top then drag.anchor = nil; return end
        x, y = x / scale - left, top - y / scale
        local visible = math.min(capacity, #list.items)
        if x < 0 or x > rowWidth or y < 0 or y >= visible * rowStep then
            drag.anchor, drag.edge, drag.elapsed = nil, nil, 0
            marker:Hide()
            ghost:Hide()
            return
        end

        local edge
        if y < 16 and list.offset > 0 then edge = -1 end
        if y > visible * rowStep - 16 and list.offset + visible < #list.items then edge = 1 end
        if edge ~= drag.edge then drag.edge, drag.elapsed = edge, 0 end
        if edge and elapsed then
            drag.elapsed = drag.elapsed + elapsed
            if drag.elapsed >= .22 then
                drag.elapsed = 0
                list:scroll(edge)
            end
        end

        local slot = math.floor(y / rowStep)
        local index = list.offset + slot + 1
        local anchor = list.items[index]
        local after = y - slot * rowStep >= rowStep / 2
        local neighbor = list.items[index + (after and 1 or -1)]
        local anchorKey = targetKey(anchor)
        if anchorKey ~= drag.targetKey and targetKey(neighbor) ~= drag.targetKey then
            drag.anchor, drag.after = anchorKey, after
            local line = (slot + (after and 1 or 0)) * rowStep - 3
            if line ~= drag.line then
                marker:ClearAllPoints()
                marker:SetPoint("TOPLEFT", overlay, "TOPLEFT", 2, -line)
                drag.line = line
            end
            marker:Show()
        else
            drag.anchor = nil
            marker:Hide()
        end

        local gx = math.min(x + 14, rowWidth - ghost:GetWidth())
        local gy = y + 12
        if gy + ghost:GetHeight() > visible * rowStep then gy = y - ghost:GetHeight() - 12 end
        if gx ~= drag.x or gy ~= drag.y then
            ghost:ClearAllPoints()
            ghost:SetPoint("TOPLEFT", overlay, "TOPLEFT", gx, -gy)
            drag.x, drag.y = gx, gy
        end
        ghost:Show()
    end

    local function stopDrag()
        if not drag then return end
        local button = drag.button
        drag = nil
        overlay:SetScript("OnUpdate", nil)
        marker:Hide()
        ghost:Hide()
        if button.hasPlanSources ~= nil then button:SetShown(button.hasPlanSources) end
        for _, row in ipairs(list.rows) do row:SetAlpha(1) end
    end
    page:HookScript("OnHide", stopDrag)
    planChanged = function(keepSharing)
        stopDrag()
        menu:Hide(); planMenu:Hide(); sources:Hide()
        if not keepSharing then sharing:Hide() end
        atlas.refreshPlanSnapshot()
        page:update()
    end

    local function isBoundTarget(row, key, planID)
        return not drag and row:IsVisible() and targetKey(row.item) == key and atlas.activePlanID() == planID
    end

    local showRemoval = removalNotice(page)
    local function removeTarget(row, key, planID)
        if not isBoundTarget(row, key, planID) then return end
        local receipt = atlas.removePlannerTarget(row.item, planID)
        if receipt then
            showRemoval(receipt)
            page:update()
        end
    end

    local function openTargetMenu(owner, row)
        if not MenuUtil or not MenuUtil.CreateContextMenu then return end
        local key, sourcePlanID = targetKey(row.item), atlas.activePlanID()
        ui.hideTooltipIn(row)
        MenuUtil.CreateContextMenu(owner, function(_, menu)
            local move = menu:CreateButton(L("UI_MOVE_TO_ANOTHER_PLAN"))
            local hasDestination = false
            for _, profile in ipairs(atlas.planProfiles()) do
                local targetPlanID = profile.id
                if targetPlanID ~= sourcePlanID then
                    hasDestination = true
                    move:CreateButton(profile.name, function()
                        if isBoundTarget(row, key, sourcePlanID) then
                            atlas.transferPlanTarget(key, sourcePlanID, targetPlanID)
                        end
                    end)
                end
            end
            move:SetEnabled(hasDestination)
            menu:CreateButton(L("UI_REMOVE_FROM_PLAN"), function() removeTarget(row, key, sourcePlanID) end)
        end)
    end

    local function registerDrag(button, row)
        local click = button:GetScript("OnClick")
        button:EnableMouse(true)
        button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        button:RegisterForDrag("LeftButton")
        button:HookScript("OnMouseDown", function(self)
            self.draggedPlanTarget = nil
            self.pressedPlanTarget = targetKey(row.item)
        end)
        button:HookScript("OnHide", function(self)
            if drag and drag.button == self then stopDrag() end
        end)
        button:SetScript("OnClick", function(self, mouseButton, ...)
            local pressed = self.pressedPlanTarget
            self.pressedPlanTarget = nil
            if drag or self.draggedPlanTarget or not row.item or (pressed and pressed ~= targetKey(row.item)) then return end
            if mouseButton == "RightButton" then openTargetMenu(self, row)
            elseif click then click(self, mouseButton, ...) end
        end)
        button:SetScript("OnDragStart", function(self, mouseButton)
            if mouseButton ~= "LeftButton" or drag or not row.item or self.pressedPlanTarget ~= targetKey(row.item)
                or #list.items < 2 then return end
            self.draggedPlanTarget = true
            local mount = row.item
            drag = { targetKey = targetKey(mount), planID = atlas.activePlanID(), button = self, elapsed = 0 }
            ui.hideTooltipIn(row)
            ghostIcon:SetTexture(mount.icon or 132261)
            ghostName:SetText(atlas.displayMountName(mount))
            row:SetAlpha(.48)
            updateDrag()
            overlay:SetScript("OnUpdate", function(_, elapsed) updateDrag(elapsed) end)
        end)
        button:SetScript("OnDragStop", function(self)
            if not drag or drag.button ~= self then return end
            updateDrag()
            local move = drag
            stopDrag()
            if move.planID == atlas.activePlanID() and move.anchor and atlas.movePlanTarget(move.targetKey, move.anchor, move.after, move.planID) then
                list.items = atlas.planTargets(nil, move.planID)
                list:redraw()
            end
        end)
    end

    local progressX, progressWidth = 530, 356
    for index, row in ipairs(list.rows) do
        row:ClearHighlightTexture()
        row:SetWidth(rowWidth)
        ui.fill(row, 0, 0, rowWidth, 1, ui.rule):SetAlpha(index == 1 and .65 or .48)
        local hoverTint = ui.fill(row, 2, 1, rowWidth - 4, rowStep - 2, { .88, .71, .39, .10 })
        hoverTint:SetGradient("VERTICAL", CreateColor(.87, .73, .47, .03), CreateColor(.87, .73, .47, .14))
        local hoverRim = ui.surface(row, 0, 0, rowWidth, rowStep, false, "OrnateOutline")
        for _, texture in ipairs(hoverRim) do texture:SetVertexColor(.85, .69, .42, .65) end
        local accent = ui.fill(row, 1, 7, 2, rowStep - 14, ui.gold)
        accent:SetDrawLayer("ARTWORK")
        local accentLight = row:CreateTexture(nil, "ARTWORK")
        ui.place(accentLight, row, -10, 21, 26, 6)
        accentLight:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\SoftGlow.tga")
        accentLight:SetVertexColor(1, .76, .30, .72)
        accentLight:SetRotation(math.pi / 2)
        row.icon = ui.itemIcon(row, 15, 6, 36)
        row.grip = ui.dragGrip(row, 57, 19)
        function row:showHover(owner)
            self.hoverOwner = owner
            local hovered = owner ~= nil
            hoverTint:SetShown(hovered)
            accent:SetShown(hovered)
            accentLight:SetShown(hovered)
            for _, texture in ipairs(hoverRim) do texture:SetShown(hovered) end
            for _, dot in ipairs(self.grip) do dot:SetShown(hovered and self.draggable) end
        end
        row:showHover(nil)
        local function leaveHover(owner)
            if row.hoverOwner == owner then row:showHover(nil) end
            if rosterTooltipOwner == owner then rosterTooltipOwner = nil end
            hidePlanTooltip(owner)
        end
        row.place = ui.text(row, 70, 4, 446, 16, 12, "", ui.gold)
        row.place:SetMaxLines(1)
        row.place:SetWordWrap(false)
        row.placeLink = ui.locationLink(row.place)
        row.placeLink:EnableMouseWheel(true)
        row.placeLink:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
        row.placeLink:HookScript("OnEnter", function(self) row:showHover(self) end)
        row.placeLink:HookScript("OnLeave", leaveHover)
        row.placeLink:HookScript("OnHide", leaveHover)
        row.name = ui.text(row, 70, 19, 446, 24, 16, "")
        row.name.atlasGameText = true
        row.place.atlasGameText = true
        row.name:SetMaxLines(1)
        row.name:SetWordWrap(false)
        row.iconTarget = ui.place(CreateFrame("Button", nil, row), row, 15, 6, 36, 36)
        row.nameTarget = ui.textTarget(row.name)
        row.nameTarget.atlasCursorTooltip = true
        for _, target in ipairs({ row.iconTarget, row.nameTarget }) do
            target:EnableMouseWheel(true)
            target:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
            target:SetScript("OnClick", function()
                if not atlas.mountModifiedClick(row.item) then openMount(row.item) end
            end)
            target:SetScript("OnEnter", function(self)
                row:showHover(self)
                if not drag and row.item then showPlanTooltip(self, L("UI_OPEN_MOUNT_CARD")) end
            end)
            target:SetScript("OnLeave", leaveHover)
            target:SetScript("OnHide", leaveHover)
            atlas.bindMountPreviewCursor(target, function() return row.item end)
            registerDrag(target, row)
        end
        row.status = ui.text(row, progressX + 22, 3, progressWidth - 22, 21, 14, "")
        row.status:SetMaxLines(1)
        row.status:SetWordWrap(false)
        row.detail = ui.text(row, progressX, 30, progressWidth, 16, 11, "", ui.muted)
        row.detail:SetMaxLines(1)
        row.detail:SetWordWrap(false)
        row.check = ui.icon(row, progressX, 6, 15, "ObjectiveComplete")
        row.track = ui.fill(row, progressX, 25, progressWidth, 3, { .24, .32, .41, .75 })
        row.progress = ui.fill(row, progressX, 25, progressWidth, 3, ui.gold)
        row.track:SetDrawLayer("ARTWORK", 0)
        row.progress:SetDrawLayer("ARTWORK", 1)
        local function itemAttempts()
            if not row.item or row.item.planRoute or row.collected then return end
            return atlas.itemAttemptProgress(row.item)
        end
        row.sourceButton = ui.button(row, progressX - 4, 1, progressWidth + 8, rowStep - 2, function(self, button)
            if not self.canOpen then return end
            if row.item.planRoute and not row.hasLockoutDetails then
                openMount(row.item)
                return
            end
            local detailGUID = selectedGUID
            if button == "LeftButton" and IsShiftKeyDown() then
                if selectedGUID then
                    detailGUID = nil
                else
                    local progress = itemAttempts()
                    if atlas.canShareItemAttempts(progress) then
                        atlas.shareItemAttempts(progress)
                        return
                    end
                end
            end
            menu:Hide()
            planMenu:Hide()
            if row.hasLockoutDetails then
                sources:Hide()
                roster = roster or atlas.makePlannerRoster(page)
                roster:open(row.item, detailGUID)
            else
                if roster then roster:Hide() end
                sources:open(row.item, detailGUID)
            end
        end)
        row.sourceButton:EnableMouseWheel(true)
        row.sourceButton:GetHighlightTexture():SetAlpha(0)
        row.sourceButton:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
        row:SetScript("OnClick", function()
            if row.item.planRoute and not atlas.mountModifiedClick(row.item) then openMount(row.item) end
        end)
        registerDrag(row, row)
        registerDrag(row.sourceButton, row)
        local remove = ui.crossButton(row, 925, 12, 24, 24, function()
            if row.item then removeTarget(row, targetKey(row.item), atlas.activePlanID()) end
        end)
        remove:HookScript("OnEnter", function(self)
            row:showHover(self)
            if drag then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(L("UI_REMOVE_FROM_PLAN_BUTTON"))
            GameTooltip:Show()
        end)
        remove:HookScript("OnLeave", leaveHover)
        remove:HookScript("OnHide", leaveHover)
        row.sourceButton.atlasCursorTooltip = true
        local function showStatusTooltip(self)
            rosterTooltipOwner = nil
            if drag or not row.item then ui.journalShareHint:hideFor(self); return end
            if self.canOpen and not selectedGUID and atlas.canShareItemAttempts(itemAttempts()) then
                ui.journalShareHint:showFor(self)
            else
                ui.journalShareHint:hideFor(self)
            end
            if not GameTooltip:IsShown() or not GameTooltip:IsOwned(self) then ui.setTooltipOwner(self) end
            ui.tooltipTitle(row.item.name)
            if row.warbandProgress then ui.tooltipLine(row.warbandProgress, unpack(ui.muted)) end
            local owned = select(11, C_MountJournal.GetMountInfoByID(row.item.id))
            local accountState = not row.item.planRoute and atlas.accountLootLockout(row.item)
            if accountState then
                ui.tooltipLine(L("UI_ACCOUNT_WIDE"), unpack(ui.muted))
                if not (issecretvalue and issecretvalue(owned)) and not owned then
                    local color = accountState == "attempt" and ui.completedStatus or ui.muted
                    ui.tooltipLine(L(ui.planStatusLabel(accountState, row.item)), color[1], color[2], color[3], true)
                end
                if self.canOpen then
                    ui.tooltipLine(" ")
                    ui.tooltipLine(L("UI_DETAILS_HINT"), unpack(ui.muted))
                end
                ui.showTooltip(self)
                return
            end
            local limit = 5
            local expandable = #characters > (selectedGUID and 1 or limit)
            if expandable then rosterTooltipOwner = self end
            local expanded = expandable and IsShiftKeyDown()
            for index, character in ipairs(characters) do
                if expanded or not selectedGUID or selectedGUID == character.guid then
                    if not selectedGUID and not expanded and index > limit then break end
                    local state, _, _, progress = atlas.planCharacterStatus(row.item, character.guid)
                    local status = L(targetStatusLabel(state, row.item))
                    if progress and progress.totalAttempts > 1 and progress.completedAttempts > 0 then
                        status = L("UI_COMPLETED_COUNT", progress.completedAttempts, progress.totalAttempts)
                    end
                    local complete = state == "boss" or state == "attempt"
                    local color = ui.completedPlanStatusColor(status) or complete and ui.mint or ui.paper
                    local name = ui.safeText(ui.characterRealmLabel(character))
                    local classColor = ui.characterClassColor(character)
                    GameTooltip:AddDoubleLine(name, ui.safeText(status), classColor[1], classColor[2], classColor[3], unpack(color))
                end
            end
            if self.canOpen or (expandable and not expanded) then ui.tooltipLine(" ") end
            if self.canOpen then
                local action = row.item.planRoute and not row.hasLockoutDetails and "UI_OPEN_MOUNT_CARD"
                    or selectedGUID and expanded and "UI_WARBAND_DETAILS_HINT" or "UI_DETAILS_HINT"
                ui.tooltipLine(L(action), unpack(ui.muted))
            end
            if expandable and not expanded then ui.tooltipLine(L("UI_SHOW_WARBAND_HINT"), unpack(ui.muted)) end
            ui.showTooltip(self)
        end
        row.sourceButton.showStatusTooltip = showStatusTooltip
        row:SetScript("OnEnter", function(self)
            row:showHover(self)
        end)
        local function highlightProgress(hovered)
            row.progress:SetAlpha(hovered and 1 or .85)
            if row.statusColor and row.statusColor ~= ui.mint then
                local color = row.statusColor
                row.status:SetTextColor(math.min(1, color[1] + (hovered and .12 or 0)),
                    math.min(1, color[2] + (hovered and .12 or 0)),
                    math.min(1, color[3] + (hovered and .12 or 0)))
            end
        end
        row.sourceButton:SetScript("OnEnter", function(self)
            row:showHover(self)
            highlightProgress(true)
            showStatusTooltip(self)
        end)
        row:SetScript("OnLeave", leaveHover)
        row:SetScript("OnHide", function(self)
            row:showHover(nil)
            hidePlanTooltip(self)
        end)
        local function leaveSource(self)
            ui.journalShareHint:hideFor(self)
            highlightProgress(false)
            leaveHover(self)
        end
        row.sourceButton:SetScript("OnLeave", leaveSource)
        row.sourceButton:SetScript("OnHide", leaveSource)
    end
    local function showSourceProgress(row, done, total)
        local progress = L("UI_COMPLETED_COUNT", done, total)
        if done > 0 then
            row.status:SetText(progress)
            row.detail:SetText(L("UI_AVAILABLE") .. ": " .. (total - done))
        else
            row.detail:SetText(progress)
        end
    end
    function list:render(row, mount)
        local sourceButton = row.sourceButton
        local key = targetKey(mount)
        if row.shownTargetKey ~= key then
            ui.hideTooltipIn(row)
            if rosterTooltipOwner == sourceButton then rosterTooltipOwner = nil end
        end
        row.shownTargetKey = key
        row.warbandProgress = nil
        row:SetAlpha(drag and drag.targetKey == key and .48 or 1)
        row.draggable = #self.items > 1
        row:showHover(row.hoverOwner)
        sourceButton.hasPlanSources = mount.planRoute ~= nil or mount.kind == "Рарка" or atlas.planOpportunityProgress(mount) ~= nil
        local place, map = ui.planSourcePlace(mount, nil, atlas.eventSourceForMount(mount))
        local subtitle = place ~= "" and place or achievementLabel(mount) or ""
        local frequency = mount.planFrequency
        if not mount.planRoute then frequency = atlas.lootFrequency(mount) end
        if frequency == "daily" or frequency == "weekly" then
            local period = L(frequency == "daily" and "UI_DAILY" or "UI_WEEKLY")
            subtitle = subtitle ~= "" and subtitle .. " · " .. period or period
        end
        row.place:SetText(subtitle)
        row.placeLink:setLocation(map, place)
        row.name:SetText(atlas.displayMountName(mount))
        row.nameTarget:updateBounds(true)
        atlas.refreshMountPreviewCursor(row.nameTarget)
        atlas.refreshMountPreviewCursor(row.iconTarget)
        row.icon:SetTexture(mount.icon or 132261)
        local complete, fraction = false, 0
        local owned = select(11, C_MountJournal.GetMountInfoByID(mount.id))
        local accountState = not mount.planRoute and atlas.accountLootLockout(mount)
        row.collected = not (issecretvalue and issecretvalue(owned)) and owned == true
        local eventSource = mount.planRouteData
        row.hasLockoutDetails = not row.collected and not accountState
            and (eventSource and eventSource.kind == "loot" and eventSource.frequency == "daily"
                or not mount.planRoute and (atlas.worldBossLocks[mount.id] or mount.kind ~= "Рарка"
                    and (mount.kind == "Рейд" or mount.isRaid or mount.sourcePlaceKind == "Рейд")))
        sourceButton.canOpen = row.hasLockoutDetails or sourceButton.hasPlanSources
        if row.collected then
            complete = true
            fraction = 1
            row.status:SetText("UI_COLLECTED")
            row.detail:SetText("")
        elseif accountState then
            complete = accountState == "attempt"
            fraction = complete and 1 or 0
            row.status:SetText(selectedGUID and ui.planStatusLabel(accountState, mount)
                or L("UI_COMPLETED_COUNT", fraction, 1))
            row.detail:SetText(L("UI_ACCOUNT_WIDE"))
        elseif selectedGUID then
            local state, updated, _, progress = atlas.planCharacterStatus(mount, selectedGUID)
            complete = state == "boss" or state == "attempt"
            fraction = complete and 1 or 0
            row.status:SetText(targetStatusLabel(state, mount))
            row.detail:SetText(updated and date("%d.%m.%Y %H:%M", updated) or "")
            if progress and progress.totalAttempts > 1 then
                fraction = progress.completedAttempts / progress.totalAttempts
                showSourceProgress(row, progress.completedAttempts, progress.totalAttempts)
            end
        else
            local done, total = atlas.planDisplayProgress(mount, characters)
            complete = total > 0 and done == total
            fraction = total > 0 and done / total or 0
            local progress = L("UI_COMPLETED_COUNT", done, total)
            row.status:SetText(progress)
            row.detail:SetText("")
            if sourceButton.canOpen and total > 0 then row.warbandProgress = progress end
        end
        local color = complete and ui.mint or ui.paper
        row.icon:SetDesaturated(complete)
        row.place:SetTextColor(unpack(complete and ui.muted or ui.gold))
        row.name:SetTextColor(unpack(complete and ui.muted or ui.paper))
        for _, dot in ipairs(row.grip) do dot:SetAlpha(complete and .42 or .72) end
        ui.setIcon(row.check, complete and "ObjectiveComplete" or "Route")
        if complete then
            row.check:SetVertexColor(1, 1, 1)
        else
            row.check:SetVertexColor(unpack(ui.gold))
        end
        row.statusColor = color
        row.status:SetTextColor(unpack(color))
        row.progress:SetAlpha(.85)
        row.progress:SetColorTexture(unpack(complete and ui.mint or ui.gold))
        row.progress:SetShown(fraction > 0)
        row.progress:SetWidth(math.max(1, progressWidth * fraction))
        if GameTooltip:IsShown() and GameTooltip:IsOwned(sourceButton) then sourceButton:showStatusTooltip() end
    end
    local lastPlanID
    function page:update()
        local activeID = atlas.activePlanID()
        if lastPlanID ~= activeID then
            lastPlanID, list.offset = activeID, 0
        end
        local targets = atlas.planTargets(nil, activeID)
        if drag and drag.planID ~= activeID then stopDrag() end
        if drag then
            local retained = false
            for _, mount in ipairs(targets) do
                if targetKey(mount) == drag.targetKey then retained = true; break end
            end
            if not retained then stopDrag() end
        end
        refreshPlans()
        local previousGUID = selectedGUID
        refreshCharacterChoices()
        if previousGUID ~= selectedGUID then
            sources:Hide()
            if roster then roster:Hide() end
        end
        local listHeight = math.min(7, #characterList.items) * 42
        characterList:SetHeight(listHeight)
        menu:SetHeight(listHeight + menuInset * 2)
        if menu:IsShown() then characterList:redraw() end
        board:SetShown(#targets == 0)
        if #targets == 0 then board:update() end
        list:SetShown(#targets > 0)
        list.items = targets
        list:redraw()
        if sources:IsShown() then sources:refresh(characters) end
        if roster and roster:IsShown() then
            if not atlas.isPlanned(roster.mount, activeID) then roster:Hide()
            else roster:refresh(characters) end
        end
    end
    return page
end
