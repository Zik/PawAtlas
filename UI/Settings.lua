local addonName, atlas = ...
local ui = atlas.ui
local L = atlas.L
local controls = "Interface\\AddOns\\PawAtlas\\Media\\Controls\\"
local projectURL = "https://github.com/Zik/PawAtlas"
local projectPopup = "PAWATLAS_PROJECT_URL"
StaticPopupDialogs[projectPopup] = {
    text = "",
    button1 = CLOSE,
    hasEditBox = true,
    editBoxWidth = 280,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnShow = function(self)
        local edit = self:GetEditBox()
        edit:SetText(projectURL)
        edit:SetFocus()
        edit:HighlightText()
    end,
    OnHide = function(self)
        local edit = self:GetEditBox()
        edit:ClearFocus()
        edit:SetText("")
    end,
    EditBoxOnTextChanged = function(self)
        local dialog = self:GetParent()
        if dialog.which ~= projectPopup or not dialog:IsShown() or self:GetText() == projectURL then return end
        self:SetText(projectURL)
        self:HighlightText()
    end,
    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
}

local function importCountText(changes, count, label)
    local reins = atlas.quantumCourser
    for _, change in ipairs(changes or {}) do
        if reins and change.id == reins.key then return L("UI_IMPORTED", count) end
    end
    return L(label, count)
end

local function makeImportChangesList(parent, y, capacity, showArrow)
    local heading = ui.text(parent, 24, y, 342, 22, 13, "SETTINGS_MOUNT", ui.muted)
    local function column(frame, x, y, height, label, color)
        local text = ui.text(frame, x, y, 82, height, 14, label, color)
        text:SetJustifyH("RIGHT")
        return text
    end
    column(parent, 388, y, 22, "SETTINGS_BEFORE", ui.muted)
    column(parent, 478, y, 22, "SETTINGS_AFTER", ui.muted)
    local list = ui.scrollingList(parent, 22, y + 27, 566, 44, capacity, true)
    local function hideTooltip(target)
        if GameTooltip:IsOwned(target) then GameTooltip:Hide() end
    end
    local function showTooltip(target)
        local row = target:GetParent()
        ui.setTooltipOwner(target)
        ui.tooltipTitle(row.name:GetText())
        ui.tooltipLine(row.metric:GetText(), ui.muted[1], ui.muted[2], ui.muted[3], true)
        ui.showTooltip(target)
    end
    local function labelTarget(text)
        local target = ui.textTarget(text)
        target.atlasCursorTooltip = true
        target:EnableMouseWheel(true)
        target:SetScript("OnMouseWheel", list:GetScript("OnMouseWheel"))
        target:SetScript("OnEnter", showTooltip)
        target:SetScript("OnLeave", hideTooltip)
        target:SetScript("OnHide", hideTooltip)
        return target
    end
    for _, row in ipairs(list.rows) do
        row:ClearHighlightTexture()
        row.icon, row.iconBorder = ui.squareIcon(row, 2, 4, 32)
        row.name = ui.text(row, 44, 1, 313, 20, 15, "", ui.paper)
        row.name.atlasGameText = true
        row.metric = ui.text(row, 44, 20, 313, 18, 12, "", ui.muted)
        row.name:SetMaxLines(1)
        row.metric:SetMaxLines(1)
        row.before = column(row, 366, 0, 39, "", ui.muted)
        row.after = column(row, 456, 0, 39, "", ui.mint)
        if showArrow then ui.text(row, 459, 0, 18, 39, 14, ">", ui.muted) end
        ui.fill(row, 0, 39, 558, 1, ui.rule):SetAlpha(.55)
        row.nameTarget = labelTarget(row.name)
        row.metricTarget = labelTarget(row.metric)
    end
    function list:onClick() end
    local labels = { reward = "UI_ATTEMPTS", island = "UI_ATTEMPTS", stage = "UI_ATTEMPTS", coverage = "SETTINGS_SHARED_HISTORY",
        collection = "SOURCE_ITEM_COLLECTION", acquisition = "SETTINGS_ATTEMPT_AT_ACQUISITION", statistics = "SETTINGS_CHARACTER_STATISTICS" }
    local function updateHeading(row, refreshText)
        local first = row.listSlot == 1 or row.groupStart
        if first ~= row.headingShown then
            row.headingShown = first
            row.name:SetShown(first)
            row.icon:SetShown(first)
            row.iconBorder:SetShown(first)
            row.metric:ClearAllPoints()
            row.metric:SetPoint("TOPLEFT", row, "TOPLEFT", 44, first and -20 or -10)
        elseif not refreshText then return end
        row.nameTarget:updateBounds(first and row.name:IsTruncated())
        row.metricTarget:updateBounds(row.metric:IsTruncated())
        if not GameTooltip:IsShown() then return end
        if GameTooltip:IsOwned(row.nameTarget) then showTooltip(row.nameTarget)
        elseif GameTooltip:IsOwned(row.metricTarget) then showTooltip(row.metricTarget) end
    end
    local firstOffset
    function list:onScroll()
        if firstOffset == self.offset then return end
        firstOffset = self.offset
        -- Recycled rows keep their item when another part of the group reaches the top.
        for _, row in ipairs(self.rows) do
            if row.item then updateHeading(row) end
        end
    end
    function list:render(row, entry, index)
        local value = entry.value
        local metric = L(labels[value.kind])
        if value.item and not entry.isItem and (value.role == "item" or value.kind == "collection" or value.kind == "stage") then
            local definition = (atlas.attemptStages[entry.id] or {})[value.role or "item"]
            local itemName = C_Item.GetItemInfo(value.item)
            if not itemName and definition and definition.item == value.item then itemName = atlas.dataName(definition) end
            if itemName ~= entry.name then metric = metric .. " · " .. (itemName or atlas.itemReferenceName(value.item)) end
        end
        if value.estimate then metric = metric .. " · " .. L("SETTINGS_ESTIMATED") end
        row.groupStart = index == 1 or self.items[index - 1].id ~= entry.id
        row.name:SetText(entry.name)
        row.icon:SetTexture(entry.icon or 132261)
        row.metric:SetText(metric)
        updateHeading(row, true)
        row.before:SetText(value.before == nil and "—" or tostring(value.before))
        row.after:SetText(tostring(value.after))
        row.after:SetTextColor(unpack(value.before == value.after and ui.paper or ui.mint))
    end
    function list:setChanges(changes)
        local entries, reins = {}, atlas.quantumCourser
        heading:SetText("SETTINGS_MOUNT")
        for _, change in ipairs(changes) do
            local id = change.id
            if reins and id == reins.key then
                heading:SetText("SOURCE_REWARD")
                local icon = C_Item.GetItemIconByID(reins.item)
                entries[#entries + 1] = { id = id, name = atlas.dataName(reins), icon = icon or reins.icon,
                    isItem = true, values = change.values }
            else
                local name, _, icon = C_MountJournal.GetMountInfoByID(id)
                local mount = atlas.mountByID(id)
                entries[#entries + 1] = { id = id, name = name or (mount and atlas.displayMountName(mount)) or change.name or L("SETTINGS_MOUNT") .. " #" .. id,
                    icon = icon or (mount and mount.icon), values = change.values }
            end
        end
        table.sort(entries, function(a, b)
            if a.name ~= b.name then return a.name < b.name end
            if a.isItem ~= b.isItem then return not a.isItem end
            return a.id < b.id
        end)
        self.items = {}
        for _, entry in ipairs(entries) do
            for _, value in ipairs(entry.values) do
                self.items[#self.items + 1] = { id = entry.id, name = entry.name, icon = entry.icon, isItem = entry.isItem, value = value }
            end
        end
        self:resetScroll()
        self:redraw()
        return #entries
    end
    return list
end

local function makeImportSummary(parent)
    local overlay, dialog = ui.journalDialog(parent, "MountAtlasImportSummary", 610, 380, true)
    ui.text(dialog, 22, 12, 232, 32, 20, "SETTINGS_SUMMARY", ui.gold)
    local count = ui.text(dialog, 258, 14, 284, 28, 13, "", ui.muted)
    count:SetJustifyH("RIGHT")
    ui.crossButton(dialog, 553, 12, 35, 30, function() overlay:Hide() end, "UI_CLOSE")
    ui.fill(dialog, 22, 51, 566, 1, ui.rule)
    local list = makeImportChangesList(dialog, 57, 6)
    function overlay:open(changes)
        local updated = list:setChanges(changes)
        count:SetText(importCountText(changes, updated, "SETTINGS_MOUNTS_UPDATED"))
        local listHeight = 44 * math.min(#list.items, 6)
        list:SetHeight(listHeight)
        dialog:SetHeight(105 + listHeight)
        self:Show()
    end
    return overlay
end

local function makeImportPreview(parent, refresh)
    local overlay, dialog = ui.journalDialog(parent, "MountAtlasImportPreview", 610, 176)
    local title = ui.text(dialog, 22, 16, 566, 32, 21, "SETTINGS_IMPORT_PREVIEW", ui.gold)
    title:SetJustifyH("CENTER")
    ui.fill(dialog, 22, 55, 566, 1, ui.rule)

    local overview = ui.place(CreateFrame("Frame", nil, dialog), dialog, 22, 62, 566, 53)
    local function metric(x, label, color)
        local value = ui.text(overview, x, 0, 188, 30, 24, "", color)
        value:SetJustifyH("CENTER")
        local caption = ui.text(overview, x, 29, 188, 20, 14, label, ui.muted)
        caption:SetJustifyH("CENTER")
        return value
    end
    local updated = metric(0, "SETTINGS_WILL_UPDATE", ui.mint)
    local unchanged = metric(189, "SETTINGS_UNCHANGED", ui.paper)
    local skipped = metric(378, "SETTINGS_SKIPPED", { .77, .65, .44 })
    ui.fill(overview, 188, 9, 1, 35, ui.rule)
    ui.fill(overview, 377, 9, 1, 35, ui.rule)
    ui.fill(overview, 0, 56, 566, 1, ui.rule)

    local tableFrame = ui.place(CreateFrame("Frame", nil, dialog), dialog, 0, 0, 610, 368)
    local capacity = 5
    local list = makeImportChangesList(tableFrame, 122, capacity, true)
    local message = ui.text(dialog, 36, 72, 538, 29, 16, "", ui.paper)
    message:SetJustifyH("CENTER")
    local notice = ui.text(dialog, 22, 0, 566, 21, 13, "", ui.gold)
    notice:SetJustifyH("CENTER")
    notice:ClearAllPoints()
    notice:SetPoint("BOTTOM", dialog, "BOTTOM", 0, 55)

    local track = ui.place(CreateFrame("Frame", nil, dialog), dialog, 195, 108, 220, 3)
    ui.fill(track, 0, 0, 220, 3, ui.rule)
    local pulse = ui.fill(track, 0, 0, 55, 3, ui.gold)
    local phase = 0
    local function animate(_, elapsed)
        phase = (phase + elapsed) % 1.4
        local offset = 165 * (1 - math.abs(phase / .7 - 1))
        pulse:SetPoint("TOPLEFT", track, "TOPLEFT", offset, 0)
    end

    local active, confirming, confirm
    local function render(state)
        if not active or not overlay:IsVisible() then return end
        local running, preview = state.running, state.preview
        local showPreview = not running and preview ~= nil
        local canConfirm = showPreview and preview.updated > 0
        overview:SetShown(showPreview)
        confirm:SetEnabled(canConfirm)
        confirm:setActive(canConfirm)
        if track:IsShown() ~= running then
            phase = 0
            track:SetShown(running)
            track:SetScript("OnUpdate", running and animate or nil)
        end
        if running then
            dialog:SetHeight(176)
            tableFrame:Hide()
            message:SetPoint("TOPLEFT", dialog, "TOPLEFT", 36, -72)
            message:Show()
            if state.waiting then
                message:SetText(L("SETTINGS_CLOSE_LOOT_TO_IMPORT"))
            else
                local label = confirming and "SETTINGS_CHECKING_BEFORE_IMPORT" or "SETTINGS_ANALYZING_RARITY_DATA"
                message:SetText(state.total > 0 and string.format("%s  %d / %d", L(label), state.processed, state.total) or label)
            end
            notice:SetText("")
        elseif preview then
            updated:SetText(tostring(preview.updated))
            unchanged:SetText(tostring(preview.unchanged))
            skipped:SetText(tostring(preview.skipped))
            list:setChanges(preview.changes or {})
            local listHeight = 44 * math.min(#list.items, capacity)
            tableFrame:SetHeight(149 + listHeight)
            tableFrame:SetShown(listHeight > 0)
            list:SetHeight(listHeight)
            dialog:SetHeight(209 + listHeight + (state.changed and 24 or 0))
            message:SetPoint("TOPLEFT", dialog, "TOPLEFT", 36, -132)
            message:SetShown(listHeight == 0)
            message:SetText(preview.status == "empty" and "SETTINGS_NO_COMPATIBLE_COUNTERS" or "SETTINGS_UP_TO_DATE")
            notice:SetText(state.changed and "SETTINGS_IMPORT_PREVIEW_CHANGED" or "")
            confirming = false
        elseif state.result then
            active, confirming = false, false
            dialog:SetHeight(164)
            tableFrame:Hide()
            message:SetPoint("TOPLEFT", dialog, "TOPLEFT", 36, -72)
            message:Show()
            notice:SetText("")
            if state.result.status == "unavailable" then
                message:SetText("SETTINGS_RARITY_NO_DATA")
            elseif state.result.status == "error" then
                message:SetText("SETTINGS_IMPORT_COULD_NOT_BE_COMPLETED")
            else
                overlay:Hide()
            end
            refresh(state)
        end
    end
    local function renderProgress(state)
        if atlas.rarityImportProgress() == state then render(state) end
    end

    ui.dialogAction(dialog, "LEFT", 12, "SETTINGS_CANCEL", "Close", function() overlay:Hide() end)
    confirm = ui.dialogAction(dialog, "RIGHT", 12, "SETTINGS_CONFIRM", "Settings\\import", function()
        if not active or confirming then return end
        confirming = true
        if not atlas.confirmRarityImport(renderProgress) then confirming = false end
    end, true)
    function overlay:cancelPending()
        if active then
            active, confirming = false, false
            atlas.cancelRarityImport()
            refresh()
        end
    end
    overlay:SetScript("OnHide", function(self)
        track:SetScript("OnUpdate", nil)
        track:Hide()
        list:setChanges({})
        self:cancelPending()
    end)
    function overlay:open()
        if self:IsShown() or not atlas.startRarityImport or not atlas.confirmRarityImport then return end
        self:Show()
        active = true
        render({ running = true, total = 0 })
        if not atlas.startRarityImport(renderProgress) then
            active = false
            self:Hide()
        end
    end
    return overlay
end

local function settingsIcon(parent, x, y, size, tile)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    ui.place(icon, parent, x, y, size, size)
    icon:SetTexture(controls .. "SettingsNavigation.tga")
    local column, row = tile % 4, math.floor(tile / 4)
    icon:SetTexCoord(column / 4, (column + 1) / 4, row / 4, (row + 1) / 4)
    return icon
end

local function settingTooltip(control, label, description)
    control:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(L(label))
        if description then ui.tooltipLine(L(description), 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    local function hide(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    control:HookScript("OnLeave", hide)
    control:HookScript("OnHide", hide)
end

local options = atlas.notificationOptions
local function prefs()
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
    return MountAtlasAccountDB.settings
end
local function flag(key, default)
    return function()
        local value = prefs()[key]
        if value == nil then return default == true end
        return value == true
    end
end

local function settingArt(parent, key, x, y, w, h)
    local icon = ui.place(parent:CreateTexture(nil, "ARTWORK"), parent, x, y, w, h)
    ui.setIcon(icon, "Settings\\" .. key)
    return icon
end
local function line(parent, x, y, w)
    local rule = ui.fill(parent, x, y, w, 1, ui.rule)
    rule:SetDrawLayer("BORDER")
    rule:SetAlpha(.51)
    return rule
end
local function label(parent, x, y, w, h, size, text, color)
    local fs = ui.text(parent, x, y, w, h, size, text, color)
    fs:SetMaxLines(1)
    fs:SetWordWrap(false)
    return fs
end
local rowHeight, detailHeight, textGap = 50, 54, 2
local function center(widget, parent, x, side)
    side = side or "LEFT"
    widget:ClearAllPoints()
    widget:SetPoint(side, parent, side, x, 0)
end
local switchDuration = .20
local function makeSwitch(parent, x)
    local base = settingArt(parent, "off", x, 0, 38, 20)
    local track = settingArt(parent, "on", x, 0, 38, 20)
    center(base, parent, x)
    center(track, parent, x)
    track:SetDrawLayer("ARTWORK",1)
    local knob = settingArt(parent, "inactive", x+2, 0, 16, 16)
    local highlight = settingArt(parent, "active", x+2, 0, 16, 16)
    knob:SetDrawLayer("OVERLAY")
    highlight:SetDrawLayer("OVERLAY",1)
    highlight:ClearAllPoints()
    highlight:SetAllPoints(knob)
    local previous, pos
    parent:HookScript("OnHide", function()
        ui.stopTransition(parent, "switchTween")
        previous = nil
    end)
    -- Run after the click has applied the new value. Refreshes alone never burst.
    parent:HookScript("OnClick", function()
        if previous and parent:IsEnabled() then ui.playToggleBurst(parent, knob, switchDuration - .04) end
    end)
    return function(on, animate)
        if not animate or not on then ui.stopToggleBurst(parent) end
        if previous == on and animate then return end
        local from, target = pos or 0, on and 1 or 0
        local function draw(t)
            pos = from + (target-from)*t
            base:SetAlpha(1-pos)
            knob:SetAlpha(1-pos)
            track:SetAlpha(pos)
            highlight:SetAlpha(pos)
            center(knob, parent, x+2+18*pos)
        end
        if animate and not ui.reduceMotion and previous ~= nil and parent:IsVisible() then
            ui.transition(parent, switchDuration, function(_,t) draw(t*t*(3-2*t)) end, "switchTween")
        else ui.stopTransition(parent, "switchTween"); draw(1) end
        previous = on
    end
end

local iconAction = ui.settingsAction

local function makeLock(row, extra, spec, apply)
    local button, icon = iconAction(row, 16, 0, 30, "Settings\\locked", "UI_PIN", function()
        if not row.available then return end
        apply(spec.set, not spec.get())
    end, "SETTINGS_UNLOCK")
    if extra then
        button:ClearAllPoints()
        button:SetPoint("RIGHT", extra, "LEFT", -8, 0)
    else
        center(button, row, -16, "RIGHT")
    end
    return function()
        local locked = spec.get()
        ui.setIcon(icon, locked and "Settings\\locked" or "Settings\\unlocked")
        button:fit(locked)
        button:SetEnabled(row.available)
    end, button
end

local width = 737
local function makeRange(row, spec, apply)
    local x, w, radius = width - 310, 207, 9
    local low, high = spec.min, spec.max
    local slider = CreateFrame("Slider", nil, row)
    slider:SetSize(w+2*radius, 26)
    center(slider, row, x-radius)
    -- WoW owns the drag handle. The visible knob can animate independently.
    local handle = slider:CreateTexture(nil, "ARTWORK")
    handle:SetColorTexture(1, 1, 1, 0)
    handle:SetSize(2*radius, 2*radius)
    slider:SetThumbTexture(handle)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(low, high)
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    slider:EnableMouse(true)
    local rail = ui.fill(slider, radius, 11, w, 4, { .18, .27, .33 })
    local fill = ui.fill(slider, radius, 11, 1, 4, { 1, 1, 1 })
    fill:SetDrawLayer("ARTWORK")
    fill:SetGradient("HORIZONTAL", CreateColor(.78,.48,.16,1), CreateColor(1,.79,.34,1))
    local thumb = settingArt(slider, "knob", 0, 0, 2*radius, 2*radius)
    thumb:SetDrawLayer("OVERLAY")
    local value = label(row, width-89, 0, 70, rowHeight, 16, "", ui.gold)
    center(value, row, width-89)
    value:SetJustifyH("RIGHT")
    -- Store the user's target only once. The tween moves the artwork without
    -- applying intermediate font sizes to the whole journal on every frame.
    local syncing, dragging, shown, goal
    local function draw(v)
        shown = v
        local position = w * (v-low) / math.max(1, high-low)
        fill:SetWidth(math.max(1, position))
        fill:SetShown(position > 0)
        thumb:ClearAllPoints()
        thumb:SetPoint("CENTER", rail, "LEFT", position, 0)
        value:SetText(math.floor(v+.5) .. (spec.unit or "%"))
    end
    slider:SetScript("OnMouseDown", function() dragging=false end)
    slider:SetScript("OnMouseUp", function() dragging=false end)
    slider:SetScript("OnHide", function()
        ui.stopTransition(slider)
        dragging, goal, shown = false, nil, nil
    end)
    slider:SetScript("OnValueChanged", function(_, v)
        if syncing or not row.available then return end
        apply(spec.set, math.floor(v+.5))
        dragging = IsMouseButtonDown("LeftButton")
    end)
    if spec.default then
        local reset = ui.resetButton(row, x-radius-38, 0, function()
            if row.available then apply(spec.set, spec.default) end
        end)
        center(reset, row, x-radius-38)
        row.reset = reset
    end
    local disabledHover
    if spec.disabledHint then
        -- The disabled slider no longer receives mouse events.
        disabledHover = CreateFrame("Frame", nil, row)
        disabledHover:SetAllPoints(row)
        disabledHover:EnableMouse(true)
        settingTooltip(disabledHover, spec.title, spec.disabledHint.text)
    end
    return function()
        local v = math.floor(spec.get()+.5)
        syncing = true
        if spec.limits then
            local minimum, maximum = spec.limits()
            if low ~= minimum or high ~= maximum then
                low, high = minimum, maximum
                slider:SetMinMaxValues(low, high)
                goal, shown = nil, nil
            end
        end
        if slider:GetValue() ~= v then slider:SetValue(v) end
        syncing = false
        slider:EnableMouse(row.available)
        if goal ~= v then
            goal = v
            if shown and not dragging and row:IsVisible() then
                local from = shown
                ui.transition(slider, .18, function(t) draw(from+(v-from)*t) end)
            else
                ui.stopTransition(slider)
                draw(v)
            end
        end
        slider:EnableMouseWheel(false)
        if disabledHover then disabledHover:SetShown(not row.available and spec.disabledHint.when()) end
        if row.reset then row.reset:SetShown(v ~= spec.default and row.available) end
    end
end

local function integrationIcon(icon, addon, fallback)
    if addon and C_AddOns.DoesAddOnExist(addon) then
        local path = C_AddOns.GetAddOnMetadata(addon, "IconTexture")
        if path and path ~= "" then
            icon:SetTexCoord(0, 1, 0, 1)
            if icon:SetTexture(tonumber(path) or path) ~= false then return end
        end
    end
    ui.setIcon(icon, fallback)
end

local function makePicker(panel, page, row, spec, apply)
    local w, capacity = 314, spec.visibleChoices or 7
    local dismiss = ui.button(panel, 0, 0, 1016, 478, function(self) self:Hide() end)
    dismiss:ClearHighlightTexture()
    ui.captureWindowMouse(dismiss)
    dismiss:SetFrameLevel(panel:GetFrameLevel()+30)
    dismiss:Hide()
    local picker = ui.action(row, width-w-16, 0, w, 32, nil, nil, function() dismiss:Show() end)
    center(picker, row, -16, "RIGHT")
    local function caption(parent, x, room, height)
        local icon
        if spec.icons then
            icon = ui.place(parent:CreateTexture(nil, "ARTWORK"), parent, x, math.floor((height-18)/2), 18, 18)
            x, room = x+24, room-24
        end
        return label(parent, x, 0, room, height, 15, ""), icon
    end
    local value, valueIcon = caption(picker, 14, w-44, 32)
    local arrow = ui.dropdownArrow(picker, w-28, 8, 16)
    local menu = CreateFrame("Frame", nil, dismiss)
    menu:SetFrameLevel(dismiss:GetFrameLevel()+1)
    menu:EnableMouse(true)
    ui.dropdownSurface(menu)
    local choices = ui.scrollingList(menu, 6, 6, w-12, 31, capacity, true)
    for _, button in ipairs(choices.rows) do
        button.name, button.icon = caption(button, 9, w-40, 29)
    end
    function choices:render(button, choice)
        if button.icon then integrationIcon(button.icon, choice.addon, choice.icon) end
        button.name:SetText(choice.name)
        ui.setFont(button.name, 15, choice.path)
        button.name:SetTextColor(unpack(choice.id == spec.get().id and ui.gold or ui.paper))
        button:SetEnabled(not choice.disabled)
        button:SetAlpha(choice.disabled and .45 or 1)
    end
    function choices:onClick(choice)
        dismiss:Hide()
        apply(spec.set, choice.id)
    end
    local function refreshChoices()
        choices.items = spec.items()
        local height = math.min(#choices.items,capacity)*31
        choices:SetHeight(height)
        menu:SetSize(w, height+12)
        local above = picker:GetBottom() - panel:GetBottom() < menu:GetHeight()+4
        menu:ClearAllPoints()
        menu:SetPoint(above and "BOTTOMRIGHT" or "TOPRIGHT", picker, above and "TOPRIGHT" or "BOTTOMRIGHT", 0, above and 4 or -4)
        choices:redraw()
    end
    dismiss:SetScript("OnShow", function()
        if page.stopScroll then page.stopScroll() end
        arrow:SetUp(true, true)
        choices:resetScroll()
        refreshChoices()
    end)
    dismiss:SetScript("OnHide", function() arrow:SetUp(false, true) end)
    row:HookScript("OnHide", function() dismiss:Hide() end)
    return function()
        local current = spec.get()
        if valueIcon then integrationIcon(valueIcon, current.addon, current.icon) end
        if dismiss:IsShown() then refreshChoices() end
        value:SetText(current.name)
        ui.setFont(value, 15, current.path)
        picker:SetEnabled(row.available)
    end
end

local function makeRow(panel, page, parent, spec, width, apply, first, last)
    local row = ui.button(parent, 0, 0, width, rowHeight, nil)
    spec.row = row
    local left = spec.addon and 49 or 19
    local limit = spec.kind == "range" and width-390 or spec.kind == "choice" and width-364 or width-102
    local title = ui.text(row, left, 0, limit, 0, 16, spec.title)
    title:SetWordWrap(true)
    local hints = {}
    if spec.hint then
        local lines = type(spec.hint) == "table" and spec.hint or { { spec.hint } }
        for i, line in ipairs(lines) do
            local label = ui.text(row, left, 0, limit, 0, 13, "", ui.muted)
            label:SetWordWrap(true)
            local mark = line[2]
            local icon
            if mark then
                icon = ui.check(row, 0, 0)
                icon:ClearAllPoints()
                icon:SetPoint("RIGHT", label, "LEFT", -4, 0)
                if mark == "warband" then
                    icon:SetAtlas("warband-completed-icon", false)
                else
                    icon:SetDesaturated(true)
                    icon:SetVertexColor(unpack(mark == "manual" and ui.gold or ui.completedStatus))
                end
            end
            hints[i] = { label=label, text=line[1], icon=icon, warband=mark=="warband" }
        end
    end
    local focus = ui.fill(row, 2, 1, width-4, rowHeight-2, { .99,.72,.23,.16 })
    focus:Hide()
    local hover = row:GetHighlightTexture()
    if spec.kind == "switch" then
        hover:ClearAllPoints()
        hover:SetAllPoints(focus)
    else
        row:ClearHighlightTexture()
        hover = nil
    end
    local mask, extension
    if first or last then
        -- Extend the mask past internal dividers so only the card corners curve.
        local top, bottom = first and 0 or 8, last and 0 or 8
        extension = top + bottom
        mask = ui.place(row:CreateMaskTexture(), row, 2, 1-top, width-4, rowHeight-2+extension)
        mask:SetTexture(controls .. "Settings\\row-mask.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        focus:AddMaskTexture(mask)
        if hover then hover:AddMaskTexture(mask) end
    end
    function row:spotlight()
        if page.scrollTo then
            local reveal = self.rowBottom + 4 - page.frame:GetHeight()
            page:scrollTo(math.max(self.groupTop, reveal))
        end
        focus:Show()
        ui.transition(row, 1.5, function(_, t)
            focus:SetAlpha(1-t*t)
            if t==1 then focus:Hide() end
        end)
    end
    local update
    if spec.kind == "switch" then
        row:SetScript("OnClick", function()
            if row.available then apply(spec.set, not spec.get(), row) end
        end)
        local paint = makeSwitch(row, width-58)
        update = function() paint(spec.get(), true) end
    elseif spec.kind == "range" then update = makeRange(row, spec, apply)
    elseif spec.kind == "choice" then update = makePicker(panel, page, row, spec, apply)
    elseif spec.kind == "lock" then update, row.lockButton = makeLock(row, nil, spec, apply)
    elseif spec.kind == "actions" then
        local icon = spec.addon and row:CreateTexture(nil, "ARTWORK")
        if icon then icon:SetSize(22, 22); center(icon, row, 19) end
        local nextButton
        for i = #spec.buttons, 1, -1 do
            local item = spec.buttons[i]
            item.control = iconAction(row, 16, 0, 30, item[2], item[1], item[3])
            if nextButton then
                item.control:ClearAllPoints()
                item.control:SetPoint("RIGHT", nextButton, "LEFT", -8, 0)
            else
                center(item.control, row, -16, "RIGHT")
            end
            nextButton = item.control
        end
        update = function()
            if icon then integrationIcon(icon, spec.addon, "Chance") end
            local room = width-16-left
            for _, item in ipairs(spec.buttons) do
                item.control:fit()
                room = room-item.control:GetWidth()-8
                local active = row.available and (not item[4] or item[4]())
                item.control:SetEnabled(active)
                item.control:SetAlpha(active and 1 or .5)
            end
            limit = room
        end
    end
    local extra, lock, lockButton
    local right = spec.kind=="switch" and 76 or 338
    if spec.extra then
        local item = spec.extra
        if item.compact then
            extra = ui.action(row, 0, 0, 32, 32, nil, nil, item[2])
            ui.icon(extra, 7, 7, 18, item.icon)
            if extra.SetMotionScriptsWhileDisabled then extra:SetMotionScriptsWhileDisabled(true) end
            settingTooltip(extra, item[1])
        else
            extra = iconAction(row, right, 0, 30, item.icon, item[1], item[2])
        end
        center(extra, row, -right, "RIGHT")
    end
    if spec.lock then lock, lockButton = makeLock(row, extra, spec.lock, apply) end
    local blockHeight, titleHeight
    function row:refresh(clicked)
        self.available = not spec.when or not not spec.when()
        self:SetEnabled(self.available)
        self:SetAlpha(self.available and 1 or .45)
        if extra then
            if not spec.extra.compact then extra:fit() end
            local enabled = self.available and (not spec.extra.when or spec.extra.when())
            extra:SetEnabled(enabled)
            if spec.extra.when then extra:SetAlpha(enabled and 1 or .5) end
        end
        if lock then lock() end
        update(clicked)
        if extra then
            limit = width - left - right - extra:GetWidth() - 8
            if lockButton then limit = limit - lockButton:GetWidth() - 8 end
        elseif self.lockButton then
            limit = width - left - 16 - self.lockButton:GetWidth() - 8
        end
        local room = math.max(1, limit)
        title:SetWidth(room)
        titleHeight = math.ceil(title:GetStringHeight())
        blockHeight = titleHeight
        for _, line in ipairs(hints) do
            local hint, text = line.label, line.text
            if type(text) == "function" then text = text() end
            hint:SetText(text or "")
            local size = line.icon and math.ceil(select(2, hint:GetFont()) * 1.2) or 0
            line.inset = line.icon and size+4 or 0
            hint:SetWidth(math.max(1, room-line.inset))
            hint:SetShown(text ~= nil and text ~= "")
            if line.icon then
                line.icon:SetSize(line.warband and size*6/7 or size, size)
                line.icon:SetShown(hint:IsShown())
            end
            if hint:IsShown() then
                line.top = blockHeight + textGap
                line.height = math.max(size, math.ceil(hint:GetStringHeight()))
                blockHeight = line.top + line.height
            end
        end
        self.minHeight = math.max(blockHeight>titleHeight and detailHeight or rowHeight, blockHeight+12)
    end
    function row:layout(x, y, height)
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
        self:SetHeight(height)
        focus:SetHeight(height-2)
        if mask then mask:SetHeight(height-2+extension) end
        local top = math.floor((height-blockHeight)/2)
        title:ClearAllPoints()
        title:SetPoint("TOPLEFT", self, "TOPLEFT", left, -top)
        title:SetHeight(titleHeight)
        for _, line in ipairs(hints) do
            local hint = line.label
            if hint:IsShown() then
                hint:ClearAllPoints()
                hint:SetPoint("TOPLEFT", self, "TOPLEFT", left+line.inset, -top-line.top)
                hint:SetHeight(line.height)
            end
        end
    end
    page.rows[#page.rows+1] = row
end

local function scrollableBody(frame, page)
    local viewport = CreateFrame("ScrollFrame", nil, frame)
    viewport:SetAllPoints(frame)
    local content = CreateFrame("Frame", nil, viewport)
    content:SetSize(width, frame:GetHeight())
    viewport:SetScrollChild(content)
    local slider = ui.place(CreateFrame("Slider", nil, frame), frame, width+3, 0, 10, frame:GetHeight())
    local rail = ui.fill(slider, 4, 0, 2, frame:GetHeight(), ui.rule)
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(4, 24)
    thumb:SetColorTexture(unpack(ui.gold))
    slider:SetThumbTexture(thumb)
    slider:SetOrientation("VERTICAL")
    local limit, syncing = 0, false
    local function setPosition(value)
        syncing = true
        slider:SetValue(value)
        syncing = false
        viewport:SetVerticalScroll(slider:GetValue())
    end
    local motion = ui.smoothScroll(viewport, setPosition)
    page.stopScroll = motion.stop
    function page:scrollTo(value)
        motion.stop()
        setPosition(value)
    end
    slider:SetScript("OnMouseDown", motion.stop)
    slider:SetScript("OnValueChanged", function(_, value)
        if syncing then return end
        motion.stop()
        viewport:SetVerticalScroll(value)
    end)
    local function wheel(_, delta)
        local current = slider:GetValue()
        motion.scrollTo(current, (motion.target or current) - delta * rowHeight, limit)
    end
    for _, target in ipairs({ viewport, content, slider }) do
        target:EnableMouseWheel(true)
        target:SetScript("OnMouseWheel", wheel)
    end
    function page:fitContent(height)
        local visible = frame:GetHeight()
        local maximum = math.max(0, height - visible)
        if maximum ~= limit then motion.stop(); limit = maximum end
        if slider:GetHeight() ~= visible then
            slider:SetHeight(visible)
            rail:SetHeight(visible)
        end
        content:SetHeight(math.max(visible, height))
        slider:SetMinMaxValues(0, limit)
        setPosition(math.min(slider:GetValue(), limit))
        slider:EnableMouse(limit>0)
        slider:EnableMouseWheel(limit>0)
        slider:SetShown(limit>0)
    end
    return content
end

local function position(widget, parent, x, y)
    widget:ClearAllPoints()
    widget:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
end

local function makeGroup(panel, page, body, group, apply)
    local header, reset
    if group.name then
        header = ui.text(body, 3, 0, group.resetPosition and width-38 or width-6, 28, 17, group.name, ui.gold)
        if group.resetPosition then
            reset = ui.resetButton(body, width-32, 0, group.resetPosition, "SETTINGS_RESET_POSITION")
        end
    end
    local columns = group.columns or 1
    local cellWidth = width / columns
    local card = ui.place(CreateFrame("Frame", nil, body), body, 0, 0, width, rowHeight+4)
    local surface = ui.surface(card, 0, 0, width, rowHeight+4, false, "SourceCard")
    for col = 1, 3 do
        local bottom = surface[6+col]
        bottom:ClearAllPoints()
        bottom:SetPoint("TOPLEFT", surface[3+col], "BOTTOMLEFT")
    end
    local dividers = {}
    for i, spec in ipairs(group) do
        if i>1 and (i-1)%columns==0 then dividers[i] = line(card, 17, 0, width-34) end
        makeRow(panel, page, card, spec, cellWidth, apply, i<=columns, i>#group-columns)
    end
    function group:layout(top)
        local y = top
        if header then
            local height = math.max(28, math.ceil(header:GetStringHeight()))
            position(header, body, 3, top)
            header:SetHeight(height)
            if reset then position(reset, body, width-32, top) end
            y = top+height+4
        end
        position(card, body, 0, y)
        local offset = 2
        for first = 1, #self, columns do
            local last = math.min(first+columns-1, #self)
            local h = rowHeight
            for i = first, last do h = math.max(h, self[i].row.minHeight) end
            if dividers[first] then position(dividers[first], card, 17, offset) end
            for i = first, last do
                local row = self[i].row
                row:layout((i-first)*cellWidth, offset, h)
                row.groupTop, row.rowBottom = top, y+offset+h
            end
            offset = offset+h
        end
        local height = offset+2
        card:SetHeight(height)
        for col = 1, 3 do surface[3+col]:SetHeight(height-2*surface[col]:GetHeight()) end
        return y+height
    end
end

local function makePage(panel, page, refresh, apply)
    page.rows = {}
    local body = ui.place(CreateFrame("Frame", nil, panel), panel, 261, 59, width, page.list and 418 or 400)
    body:Hide()
    page.frame = body
    if page.onHide then body:SetScript("OnHide", page.onHide) end
    -- Events and characters keep their own list viewport below pinned controls.
    if not page.list then body = scrollableBody(body, page) end
    for _, group in ipairs(page.groups or {}) do makeGroup(panel, page, body, group, apply) end
    if page.custom then page.custom(body, page, refresh) end
    function page:layout()
        local bottom = 0
        for i, group in ipairs(self.groups or {}) do
            bottom = group:layout(i==1 and 0 or bottom+12)
        end
        if self.update then bottom = self:update(bottom) or bottom end
        if self.fitContent then self:fitContent(bottom+4) end
    end
end


local function switch(title, key, default, apply, when, hint, extra)
    return { kind="switch", title=title, get=flag(key, default), set=function(value)
        prefs()[key] = value
        if apply then apply() end
    end, when=when, hint=hint, extra=extra }
end
local function range(title, min, max, get, set, default, when, hint)
    return { kind="range", title=title, min=min, max=max, get=get, set=set, default=default, when=when, hint=hint }
end
local function action(title, hint, buttons, addon)
    return { kind="actions", title=title, hint=hint, buttons=buttons, addon=addon }
end
local function choice(title, get, set, items)
    return { kind="choice", title=title, get=get, set=set, items=items }
end

local function eventArt(icon, event)
    icon:SetTexture(event.icon or 134400)
    if event.kind == "timewalking" then
        icon:SetTexCoord(0, 1, 0, 1)
    elseif event.icon == 2176723 then
        -- A square crop of Kraulok's head within the 128 × 64 portrait.
        icon:SetTexCoord(44 / 128, 108 / 128, 0, 1)
    elseif event.icon == 235442 or event.icon == 235485 then
        -- Brewfest and Winter Veil use a shorter banner at the top left.
        icon:SetTexCoord(14 / 128, 78 / 128, 2 / 128, 66 / 128)
    elseif not event.worldQuest and event.icon then
        -- Blizzard calendar artwork occupies the first 91 pixels of a 128px tile.
        icon:SetTexCoord(2 / 128, 89 / 128, 2 / 128, 89 / 128)
    else
        icon:SetTexCoord(.08, .92, .08, .92)
    end
end

local function eventCard(parent, x, y, w, h, size)
    local card = ui.place(CreateFrame("Button", nil, parent), parent, x, y, w, h)
    ui.surface(card, 0, 0, w, h, false, "SourceCard")
    local icon, border = ui.squareIcon(card, 14, (h-size)/2, size, ui.rule)
    local logo = ui.place(card:CreateTexture(nil, "ARTWORK"), card, 10, (h-32)/2, 64, 32)
    local title = ui.text(card, 0, 0, 220, 0, 16, "")
    title:SetWordWrap(true)
    title.atlasGameText = true
    local titleTarget = ui.textTarget(title)
    local iconTarget = CreateFrame("Button", nil, card)
    local count = label(card, 0, 0, 160, 18, 13, "", ui.muted)
    count:ClearAllPoints()
    count:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -textGap)
    local toggle = ui.place(CreateFrame("Button", nil, card), card, w-55, (h-20)/2, 38, 20)
    toggle:SetScript("OnClick", function()
        local event = card.event
        if event and atlas.eventRemindersEnabled() then
            atlas.setEventReminderGroupMuted(event.key, not event.muted and not event.mixed)
        end
    end)
    local paint = makeSwitch(toggle, 0)
    local mixed = ui.fill(toggle, 15, 9, 8, 2, ui.gold)
    mixed:SetDrawLayer("OVERLAY", 2)
    local function toggleReminder()
        if toggle:IsEnabled() then toggle:Click() end
    end
    card:SetScript("OnClick", toggleReminder)
    local function showRewards(target)
        local event = card.event
        if not event then return end
        title:SetTextColor(unpack(ui.gold))
        if not GameTooltip:IsOwned(target) then GameTooltip:SetOwner(target, "ANCHOR_TOP") end
        ui.tooltipTitle(event.name, unpack(ui.gold))
        for _, reward in ipairs(event.rewards) do
            local texture = ("|T%s:16:16:0:0|t "):format(reward.icon or 134400)
            local name = ui.inlineName(texture .. atlas.displayName(reward.name))
            local text = atlas.qualityText(name, atlas.mountDisplayQuality(reward.mount))
            if reward.achievement then text = L("UI_EVENT_ACHIEVEMENT_REWARD", text)
            elseif reward.currency then text = L("UI_EVENT_VENDOR", text, atlas.eventVendorCost(reward)) end
            ui.tooltipLine(text, ui.paper[1], ui.paper[2], ui.paper[3], false)
        end
        GameTooltip:Show()
    end
    local function hideRewards(target)
        title:SetTextColor(unpack(ui.paper))
        if GameTooltip:IsOwned(target) then GameTooltip:Hide() end
    end
    for _, target in ipairs({titleTarget, iconTarget}) do
        target:SetScript("OnClick", toggleReminder)
        target:SetScript("OnEnter", showRewards)
        target:SetScript("OnLeave", hideRewards)
        target:SetScript("OnHide", hideRewards)
    end

    function card:bind(event)
        local same = event and self.event and self.event.key == event.key
        self.event = event
        self:SetShown(event ~= nil)
        if not event then return end
        local wide = event.kind == "timewalking"
        local left = wide and 82 or size + 26
        icon:SetShown(not wide)
        border:SetShown(not wide)
        logo:SetShown(wide)
        eventArt(wide and logo or icon, event)
        iconTarget:ClearAllPoints()
        iconTarget:SetAllPoints(wide and logo or border)
        title:SetWidth(w-64-left)
        title:SetText(event.expansionName or event.name)
        title:SetTextColor(unpack(ui.paper))
        local total, collected, known = #event.rewards, 0, true
        for _, reward in ipairs(event.rewards) do
            if reward.collected == nil then known = false end
            if reward.collected then collected = collected+1 end
        end
        local tint = collected == total and "|cffa1d1ba" or "|cffe0ebf0"
        count:SetText(L("UI_ITEMS_COLLECTED") .. "  " .. tint .. (known and collected or "?") .. " / " .. total .. "|r")
        local titleHeight, countHeight = math.ceil(title:GetStringHeight()), math.ceil(count:GetStringHeight())
        position(title, card, left, math.floor((h-titleHeight-textGap-countHeight)/2))
        title:SetHeight(titleHeight)
        count:SetHeight(countHeight)
        titleTarget:updateBounds(true)
        local enabled = atlas.eventRemindersEnabled()
        toggle:SetEnabled(enabled)
        toggle:SetAlpha(enabled and 1 or .38)
        paint(not event.mixed and not event.muted, same)
        mixed:SetShown(event.mixed == true)
        local target = ui.tooltipOwnerIn(card)
        if target == titleTarget or target == iconTarget then
            if target:IsMouseOver() then showRewards(target) else hideRewards(target) end
        end
    end
    return card
end

local eventStep = 76
local function eventGrid(body, capacity)
    local list = ui.scrollingList(body, 0, 0, width+8, eventStep, capacity, true)
    for _, row in ipairs(list.rows) do
        row:ClearHighlightTexture()
        row:SetScript("OnClick", nil)
        for column = 1, 2 do
            local card = eventCard(row, (column-1)*374, 0, 363, eventStep-7, 36)
            card:EnableMouseWheel(true)
            card:SetScript("OnMouseWheel", row:GetScript("OnMouseWheel"))
            row[column] = card
        end
    end
    function list:render(row, pair)
        row[1]:bind(pair[1])
        row[2]:bind(pair[2])
    end
    return list
end

local function eventLists(body, page)
    local tabs, group, views, category, x = {}, {}, {}, 1, 0
    local categories = {
        {142, "SETTINGS_HOLIDAYS"}, {165, "SETTINGS_WORLD_BOSSES"},
        {216, "SOURCE_TIMEWALKING"}, {214, "UI_TURBULENT_TIMEWAYS"},
    }
    local rule = line(body, 2, 0, width-4)
    for i, tab in ipairs(categories) do
        tabs[i] = ui.tab(body, x, 0, tab[1], 40, tab[2], nil,
            function() category = i; page:layout() end, .7, nil, group)
        tabs[i].caption:SetMaxLines(2)
        tabs[i].caption:SetWordWrap(true)
        x = x + tab[1]
    end
    function page:update(bottom)
        local top = bottom+56
        position(rule, body, 2, top-10)
        local left = 0
        for i, tab in ipairs(tabs) do
            position(tab, body, left, bottom+6)
            tab:setActive(i == category)
            left = left + categories[i][1]
        end
        local events = {}
        for _, event in ipairs(atlas.eventReminderEvents()) do
            local index = event.kind == "timeways" and 4 or event.kind == "timewalking" and 3
                or type(event.worldQuest) == "number" and 2 or 1
            if category == index then events[#events+1] = event end
        end
        if category == 3 then table.sort(events, function(a,b) return a.expansionIndex < b.expansionIndex end) end
        local capacity = #events == 1 and 0 or math.max(1, math.floor((body:GetHeight()-top)/eventStep))
        if not views[capacity] then
            views[capacity] = capacity == 0 and eventCard(body, 0, top, width, eventStep-7, 42) or eventGrid(body, capacity)
        end
        for rows, view in pairs(views) do view:SetShown(rows == capacity) end
        local view = views[capacity]
        position(view, body, 0, top)
        if capacity == 0 then
            view:bind(events[1])
        else
            if view.category ~= category then view:resetScroll() end
            view.category = category
            -- A new row makes scrollingList hide both cards and cancel their switch animations.
            local previous = view.items
            view.items = {}
            for i = 1, #events, 2 do
                local left, right = events[i], events[i+1]
                local index = #view.items+1
                local pair = previous[index]
                if not pair or pair[1].key ~= left.key or (pair[2] and pair[2].key) ~= (right and right.key) then
                    pair = {}
                end
                pair[1], pair[2] = left, right
                view.items[index] = pair
            end
            view:redraw()
        end
    end
end

local function characterList(body, page, refresh)
    local count = label(body, 3, 5, 385, 34, 17, "", ui.gold)
    iconAction(body, 0, 5, 32, "Settings\\trash", "SETTINGS_CLEAR_ALL_STATISTICS", function()
        page.ask("SETTINGS_CLEAR_ALL_STATISTICS",
            "SETTINGS_CLEAR_STATISTICS_CONFIRM",
            "SETTINGS_CLEAR", atlas.clearAttemptStatistics)
    end)
    ui.surface(body, 0, 54, width, 345, false, "SourceCard")
    local head = ui.place(CreateFrame("Frame", nil, body), body, 15, 56, 706, 39)
    for _, col in ipairs({{18,96,"UI_PIN"},{114,221,"SETTINGS_CHARACTER"},{360,185,"SETTINGS_REALM"},{559,80,"SETTINGS_LEVEL"}}) do
        local text = label(head, col[1], 0, col[2], 39, 14, col[3], ui.muted)
        if col[1]==559 then text:SetJustifyH("RIGHT") end
    end
    local characters = ui.scrollingList(body, 15, 96, 706, rowHeight, 6, true)
    ui.enableCharacterReorder(characters, rowHeight)
    for _, row in ipairs(characters.rows) do
        row:SetHeight(rowHeight)
        line(row, 0, 0, 690)
        row.grip = ui.dragGrip(row, 4, 19)
        row.pin = ui.characterPinButton(row, 26, 11, characters)
        row.icon, row.iconBorder = ui.squareIcon(row, 114, 12, 26, { 0, 0, 0, 1 })
        row.name = ui.text(row, 150, 0, 200, rowHeight, 16, "")
        row.realm = ui.text(row, 360, 0, 185, rowHeight, 16, "", ui.muted)
        row.name.atlasGameText, row.realm.atlasGameText = true, true
        row.level = label(row, 559, 0, 80, rowHeight, 16, "", ui.gold)
        row.level:SetJustifyH("RIGHT")
        row.visibility = ui.button(row, 76, 11, 28, 28, function()
            local guid = row.item.guid
            atlas.setWarbandCharacterHidden(guid, not atlas.isWarbandCharacterHidden(guid))
            refresh()
        end)
        row.eye = ui.icon(row.visibility, 3, 3, 22, "VisibilityOn")
        row.visibility:SetScript("OnEnter", function(button)
            GameTooltip:SetOwner(button, "ANCHOR_TOP")
            ui.tooltipTitle(atlas.isWarbandCharacterHidden(row.item.guid) and L("SETTINGS_SHOW_CHARACTER") or L("SETTINGS_HIDE_CHARACTER"))
            GameTooltip:Show()
        end)
        row.visibility:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local remove = ui.crossButton(row, 659, 11, 28, 28, function()
            local record = row.item
            page.ask("SETTINGS_REMOVE_CHARACTER_CONFIRM", record.name .. " - " .. record.realm .. "\n" ..
                L("SETTINGS_REMOVE_CHARACTER_HINT"), "SETTINGS_REMOVE", function()
                atlas.removeAccountCharacter(record.guid)
                atlas.refreshDetails()
            end)
        end)
        settingTooltip(remove,"SETTINGS_REMOVE_TRACKED_CHARACTER","SETTINGS_REMOVE_CHARACTER_HINT")
    end
    function characters:onClick() end
    function characters:render(row, record, index)
        local hidden = atlas.isWarbandCharacterHidden(record.guid)
        row.draggable = self:canReorder(index)
        for _, dot in ipairs(row.grip) do dot:SetShown(row.draggable) end
        row.pin:setCharacter(record)
        row:SetAlpha(self.dragID == record.guid and .48 or 1)
        row.name:SetText(record.name)
        row.name:SetTextColor(unpack(ui.characterClassColor(record)))
        ui.setCharacterClassIcon(row.icon, record, true)
        row.icon:SetDesaturated(hidden)
        row.realm:SetText(record.realm)
        row.level:SetText(record.level or "-")
        for _, el in ipairs({row.name,row.icon,row.iconBorder,row.realm,row.level}) do el:SetAlpha(hidden and .5 or 1) end
        ui.setIcon(row.eye,hidden and "VisibilityOff" or "VisibilityOn")
    end
    function page:update()
        count:SetText(L("SETTINGS_CHARACTERS_TRACKED", atlas.accountCharacterCount()))
        characters.items = atlas.accountCharacters(true)
        characters:redraw()
    end
end

local function about(body, page)
    ui.surface(body, 0, 13, width, 102, false, "SourceCard")
    ui.brandIcon(body, 20, 32, 63)
    label(body, 103, 27, 445, 35, 25, "UI_ADDON_NAME", ui.gold)
    label(body, 103, 63, 445, 24, 15, L("SETTINGS_DEVELOPER_ZIK") .. "  /  " .. (C_AddOns.GetAddOnMetadata(addonName, "Version") or ""), ui.muted)
    ui.action(body, width-185, 47, 165, 34, "SETTINGS_PAWATLAS_PROJECT", nil, function()
        StaticPopupDialogs[projectPopup].text = L("SETTINGS_PAWATLAS_PROJECT")
        StaticPopup_Show(projectPopup)
    end)
    label(body, 3, 135, 320, 36, 17, "SETTINGS_INTERFACE_LANGUAGES", ui.gold)
    for i, locale in ipairs({ "ruRU", "enUS" }) do
        local x = 485 + (i-1)*130
        local icon = ui.place(body:CreateTexture(nil, "ARTWORK"), body, x, 146, 24, 16)
        icon:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Flags\\" .. locale .. ".tga")
        local name = label(body, x+34, 135, 90, 36, 16, "")
        name.atlasGameText = true
        name:SetText(atlas.localeText(locale, "SETTINGS_LANGUAGE_NAME"))
    end
    line(body, 0, 187, width)
    local credits = {
        ui.text(body, 3, 0, width-8, 0, 16, "SETTINGS_DATA_CREDITS"),
        ui.text(body, 3, 0, width-8, 0, 16, "SETTINGS_LIBRARY_CREDITS", ui.muted),
        ui.text(body, 3, 0, width-8, 0, 16, "SETTINGS_COMMUNITY_THANKS", ui.gold),
    }
    function page:update()
        local top = 200
        for _, text in ipairs(credits) do
            local height = math.max(rowHeight, math.ceil(text:GetStringHeight())+12)
            position(text, body, 3, top)
            text:SetHeight(height)
            top = top+height+12
        end
        return top-12
    end
end


local function makeChatEditor(panel, collection)
    local key = collection and "mountCollectionMessageFormat" or "chatMessageFormat"
    local title = collection and "SETTINGS_MOUNT_AND_ITEM_ACQUISITION_MESSAGES" or "SETTINGS_ATTEMPT_MESSAGES"
    local overlay, dialog = ui.journalDialog(panel, "PawAtlasSettings_"..key, 754, 205, true)
    label(dialog, 24, 12, 680, 34, 20, title, ui.gold)
    ui.crossButton(dialog, 710, 12, 30, 30, function() overlay:Hide() end)
    local content = ui.place(CreateFrame("Frame", nil, dialog), dialog, 24, 56, 706, 126)
    local refresh = options.editor(content, 0, collection and "MountAtlasCollectionChatFormat" or "MountAtlasChatFormat", key,
        collection and atlas.defaultMountCollectionMessageFormat or atlas.defaultChatMessageFormat, function(format)
            if collection then
                local mount = atlas.mounts and atlas.mounts[1]
                return atlas.formatMountCollectionMessage(mount and atlas.displayMountName(mount) or L("SETTINGS_MOUNT"),
                    25, 1-.999^25, .001, format, mount and mount.icon)
            end
            return atlas.formatAttemptMessage(L("SETTINGS_CRACKLING_SHARD"),25,1-.999^25,.001,224025,format)
        end)
    overlay:SetScript("OnShow", function() refresh() end)
    return function() overlay:Show() end
end

local function importActions(panel, ask, refresh)
    local preview, summary, skipped, list
    local function progress() return atlas.rarityImportProgress() or {} end
    local function ready() return not progress().running end
    local function report() return atlas.rarityImportSummary() or {} end
    local function description()
        local state, result = progress(), report()
        if state.running then return L("SETTINGS_IMPORT_PROGRESS",state.processed,state.total) end
        if result.time and result.updated then return importCountText(result.changes, result.updated, "SETTINGS_MOUNTS_UPDATED") end
        if result.time then return L("UI_IMPORTED", result.count or 0) end
        return L("SETTINGS_IMPORT_PREVIEW_HINT")
    end
    local function open()
        if not preview then preview = makeImportPreview(panel, refresh) end
        preview:open()
    end
    local function showSummary()
        if not summary then summary = makeImportSummary(panel) end
        summary:open(report().changes)
    end
    local function details()
        if not skipped then
            local dialog
            skipped, dialog = ui.journalDialog(panel, "PawAtlasImportDetails", 520, 322, true)
            skipped.heading = label(dialog, 22, 14, 420, 32, 19, "", ui.gold)
            ui.crossButton(dialog, 476, 14, 30, 30, function() skipped:Hide() end)
            list = ui.scrollingList(dialog, 22, 57, 476, 48, 5, true)
            local reasons = { unmapped="SETTINGS_MOUNT_COULD_NOT_BE_MATCHED", incompatible="SETTINGS_INCOMPATIBLE_COUNTER",
                unverified="SETTINGS_UNVERIFIED_SOURCE", unsupported="SETTINGS_UNSUPPORTED_SOURCE",
                untracked="SETTINGS_SOURCE_IS_NOT_TRACKED", unit_mismatch="SETTINGS_COUNTERS_MEASURE_DIFFERENT_THINGS", multiple_items="SETTINGS_REQUIRES_MULTIPLE_ITEMS" }
            for _, row in ipairs(list.rows) do
                row.name = label(row, 5, 0, 442, 23, 16, "")
                row.reason = label(row, 5, 21, 442, 21, 14, "", ui.muted)
                line(row, 0, 46, 462)
            end
            function list:onClick() end
            function list:render(row, entry)
                row.name:SetText(type(entry.name)=="string" and atlas.displayName(entry.name):gsub("|","||") or "-")
                row.reason:SetText(reasons[entry.reason] or reasons.incompatible)
            end
        end
        skipped.heading:SetText(L("SETTINGS_SKIPPED_COUNT", report().skipped or 0))
        list:resetScroll()
        list.items = report().skipEntries or {}
        list:redraw()
        skipped:Show()
    end
    local function clear()
        ask("SETTINGS_DELETE_RARITY_IMPORT",
            "SETTINGS_DELETE_IMPORT_CONFIRM",
            "SETTINGS_DELETE", function() if ready() then atlas.clearRarityImport() end end)
    end
    return { name=L("SETTINGS_ATTEMPT_COUNTERS"),
        action("SETTINGS_IMPORT_FROM_RARITY", description, { {L("SETTINGS_REVIEW"),"Settings\\review",open,ready} }, "Rarity"),
        action(L("SETTINGS_IMPORT_RESULTS"), nil, {
            {"SETTINGS_SUMMARY","Settings\\summary",showSummary,function() return ready() and #(report().changes or {})>0 end},
            {"SETTINGS_IMPORT_DETAILS","Settings\\details",details,function() return ready() and (report().skipped or 0)>0 end},
            {"SETTINGS_DELETE_RARITY_IMPORT","Settings\\trash",clear,function() return ready() and report().time end},
        }),
    }
end

-- A section reset and its retention change share a single confirmation.
function ui.confirmHuntStorage(ask, limit, resetInterface)
    if resetInterface then limit = atlas.defaultHuntLimit end
    if not resetInterface and limit == atlas.huntLimit() then return end
    local entries, keep = atlas.huntEntries(), limit or 0
    local removed = {}
    for i = keep + 1, #entries do removed[i - keep] = entries[i] end
    if not resetInterface and #removed == 0 then
        if limit then atlas.setHuntLimit(limit, entries) end
        return
    end
    local function confirm()
        -- New events can change the tail even if the journal is at capacity.
        local current = atlas.huntEntries()
        if math.max(0, #current - keep) ~= #removed then
            return ui.confirmHuntStorage(ask, limit, resetInterface)
        end
        for i, entry in ipairs(removed) do
            if current[keep + i] ~= entry then return ui.confirmHuntStorage(ask, limit, resetInterface) end
        end
        if not limit then return atlas.clearHuntJournal() end
        if not atlas.setHuntLimit(limit, current) then return end
        if resetInterface then resetInterface() end
    end
    local warning = L(limit and "SETTINGS_HUNT_TRIM_CONFIRM" or "SETTINGS_HUNT_CLEAR_CONFIRM", #removed)
    if resetInterface then
        local message = L("SETTINGS_RESTORE_SECTION_CONFIRM", L("SETTINGS_INTERFACE"))
        if limit ~= atlas.huntLimit() then message = message .. "\n" .. L("SETTINGS_HUNT_LIMIT") .. ": " .. limit end
        if #removed > 0 then message = message .. "\n" .. warning end
        ask(L("SETTINGS_RESET_SECTION_CONFIRM"), message, L("SETTINGS_RESET"), confirm, "Reset")
    else
        ask(limit and "SETTINGS_HUNT_LIMIT" or "SETTINGS_HUNT_CLEAR", warning,
            limit and "SETTINGS_DELETE" or "SETTINGS_CLEAR", confirm)
    end
end

local function huntStorage(ask)
    local items, byLimit = {}, {}
    for i, limit in ipairs(atlas.huntLimits) do
        items[i] = { id=limit, name=tostring(limit) }
        byLimit[limit] = items[i]
    end
    local function change(limit)
        ui.confirmHuntStorage(ask, limit)
    end
    local spec = choice("SETTINGS_HUNT_LIMIT", function() return byLimit[atlas.huntLimit()] end,
        change, function() return items end)
    spec.extra = { "SETTINGS_HUNT_CLEAR", function() change(nil) end, icon="Settings\\trash", compact=true,
        when=function() return #atlas.huntEntries() > 0 end }
    return spec
end

function ui.languageChoice(ask)
    local items = {
        { id="auto", name="UI_AUTOMATICALLY" },
        { id="ruRU", name=atlas.localeText("ruRU", "SETTINGS_LANGUAGE_NAME") },
        { id="enUS", name=atlas.localeText("enUS", "SETTINGS_LANGUAGE_NAME") },
    }
    local function selected()
        local locale = atlas.localeOverride()
        for _, item in ipairs(items) do if item.id == locale then return item end end
        return items[1]
    end
    local function change(id)
        local locale = id ~= "auto" and id or nil
        prefs().addonLocale = locale
        if (locale or atlas.automaticLocale()) ~= atlas.getLocale() then
            ask("SETTINGS_ADDON_LANGUAGE", "SETTINGS_LANGUAGE_RELOAD", "SETTINGS_RELOAD", function()
                if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end
            end, "Reset", "SETTINGS_LATER")
        end
    end
    local spec = choice("SETTINGS_ADDON_LANGUAGE", selected, change, function() return items end)
    spec.hint = "SETTINGS_ADDON_LANGUAGE_HINT"
    return spec
end

local function sections(panel, ask, refresh)
    local language = ui.languageChoice(ask)
    local fade = flag("windowMovementFade")
    local expedition = flag("expeditionEnabled")
    local tooltips = flag("gameTooltips")
    local toast, soundEnabled = flag("rewardToast",true), flag("rewardSoundEnabled",true)
    local function soundVolume() return soundEnabled() and options.volume(options.selected()) end
    local function windowHint()
        local effective = math.floor(atlas.effectiveWindowScale()*100+.5)
        return effective ~= atlas.windowScale() and L("SETTINGS_FITTED_TO_SCREEN")..effective.."%"
            or L("SETTINGS_WINDOW_SCALE_HINT")
    end
    local function treeWindowHint()
        local effective = math.floor(atlas.effectiveTreeWindowScale()*100+.5)
        if effective ~= atlas.treeWindowScale() then return L("SETTINGS_FITTED_TO_SCREEN")..effective.."%" end
    end
    local function huntWindowHint()
        local effective = math.floor(atlas.effectiveHuntWindowScale()*100+.5)
        if effective ~= atlas.huntWindowScale() then return L("SETTINGS_FITTED_TO_SCREEN")..effective.."%" end
    end
    local function transparency() return select(2,atlas.windowMovementSettings()) end
    local function pin() return select(2,atlas.expeditionSettings()) end
    local function opacity() return select(3,atlas.expeditionSettings()) end
    local function setWidth(w) atlas.setExpeditionSize(w,nil) end
    local function setHeight(h) atlas.setExpeditionSize(nil,h) end
    local minW,maxW,minH,maxH = atlas.expeditionSizeLimits()
    local w = range("SETTINGS_WIDTH",minW,maxW,atlas.expeditionSize,setWidth,nil,expedition)
    local h = range("SETTINGS_HEIGHT",minH,maxH,function() return select(2,atlas.expeditionSize()) end,setHeight,nil,expedition)
    w.limits = atlas.expeditionSizeLimits
    h.limits = function() return select(3, atlas.expeditionSizeLimits()) end
    w.unit,h.unit = "",""
    local font = choice("SETTINGS_INTERFACE_FONT",ui.selectedFont,ui.applyFont,function() return ui.fonts end)
    local treeFont = choice("SETTINGS_INTERFACE_FONT",ui.selectedTreeFont,ui.applyTreeFont,font.items)
    local pickSound = choice(L("SETTINGS_REWARD_SOUND"), options.selected, function(id) prefs().rewardSound=id end, options.sounds)
    pickSound.keywords = L("SETTINGS_MUSIC")
    pickSound.when = soundEnabled
    pickSound.extra = {L("SETTINGS_PLAY_SOUND"), atlas.playRewardSound, icon="Settings\\speaker"}
    local volume = range("SETTINGS_VOLUME", 0, 100, function() return options.soundVolume()*100 end,
        function(v) prefs().rewardVolume=v/100 end, 100, soundVolume)
    volume.disabledHint = { text="SETTINGS_GAME_VOLUME_HINT", when=soundEnabled }
    local function providers()
        return {
            {id="wow",name="SETTINGS_WOW_WAYPOINTS",icon="Place"},
            {id="tomtom",name="TomTom",addon="TomTom",icon="Settings\\navigation",disabled=not atlas.tomTomAvailable()},
        }
    end
    local provider = choice(L("SETTINGS_MAP_WAYPOINTS"),function()
        return providers()[atlas.waypointProvider()=="tomtom" and 2 or 1]
    end,atlas.setWaypointProvider,providers)
    provider.icons = true
    provider.keywords = L("SETTINGS_COORDINATES")
    provider.hint = function()
        if not atlas.tomTomAvailable() then return L("SETTINGS_TOMTOM_IS_UNAVAILABLE") end
        return L("SETTINGS_WAYPOINT_PROVIDER_HINT")
    end
    local function chatEditor(collection)
        local open
        return function()
            open = open or makeChatEditor(panel, collection)
            open()
        end
    end
    local fontSize = range("SETTINGS_FONT_SIZE",ui.fontScales[1],ui.fontScales[#ui.fontScales],ui.selectedFontScale,ui.applyFontScale,100)
    fontSize.keywords = L("SETTINGS_TEXT_SIZE")
    local headerLayouts = {
        { id=0, name="SETTINGS_HEADER_CLASSIC" },
        { id=1, name="SETTINGS_HEADER_DIVIDER" },
        { id=2, name="SETTINGS_HEADER_PANEL" },
        { id=3, name="SETTINGS_HEADER_BOOKMARKS" },
        { id=4, name="SETTINGS_HEADER_CENTERED" },
        { id=5, name="SETTINGS_HEADER_BOOK" },
        { id=6, name="SETTINGS_HEADER_MEDALLIONS" },
        { id=7, name="SETTINGS_HEADER_LABELS" },
    }
    local headerLayout = choice("SETTINGS_HEADER_LAYOUT", function()
        return headerLayouts[atlas.headerLayout() + 1]
    end, atlas.setHeaderLayout, function() return headerLayouts end)
    headerLayout.visibleChoices = #headerLayouts
    headerLayout.keywords = L("SETTINGS_SEARCH_HEADER")
    local mountCount = switch("SETTINGS_CHARACTER_MOUNT_COUNT", "characterMountCount", false, atlas.refreshCollectionCounter, nil,
        L("SETTINGS_CHARACTER_MOUNT_COUNT_HINT"))
    mountCount.keywords = L("SETTINGS_COLLECTION_COUNTER")
    local popup = switch("SETTINGS_MOUNT_COLLECTION_POPUP","rewardToast",true,function()
        if not toast() and not options.locked() then atlas.setNotificationPositionUnlocked(false) end
    end,nil,nil,{"SETTINGS_PREVIEW",atlas.previewMountNotification,icon="VisibilityOn"})
    popup.lock = { get=options.locked, set=function(locked)
        atlas.setNotificationPositionUnlocked(not locked)
    end }
    local function resetInterface()
        ui.applyFont(ui.fonts[1].id)
        ui.applyFontScale(100)
        ui.applyGuideFontScale(100)
        prefs().windowMovementFade = nil
        atlas.setWindowMovementTransparency(50)
        atlas.setWindowScale(100)
        atlas.setHeaderLayout(0)
        prefs().characterMountCount = nil
        prefs().hideUnavailableMounts = nil
        atlas.refreshCollectionCounter()
        atlas.setTreeWindowScale(100)
        ui.applyTreeFont(ui.fonts[1].id)
        ui.applyTreeFontScale(100)
        atlas.setHuntWindowScale(nil)
        ui.applyHuntFont(nil)
        ui.applyHuntFontScale(nil)
        prefs().huntSightings = nil
        if atlas.localeOverride() then language.set("auto") end
    end
    local function clear(keys)
        for _, key in ipairs(keys) do prefs()[key]=nil end
    end
    return {
        { key="interface", title="SETTINGS_INTERFACE", tile=1, reset=resetInterface, groups={
            { name=L("SETTINGS_ADDON"), resetPosition=atlas.centerWindow,
              language, font,
              fontSize,
              range("SETTINGS_GUIDE_FONT_SIZE",ui.guideFontMin,ui.guideFontMax,ui.selectedGuideFontScale,ui.applyGuideFontScale,100),
              range("SETTINGS_WINDOW_SCALE",75,125,atlas.windowScale,atlas.setWindowScale,100,nil,windowHint),
              headerLayout,
              mountCount,
              switch("SETTINGS_HIDE_UNAVAILABLE_MOUNTS", "hideUnavailableMounts", false, atlas.refreshCollectionCounter, nil,
                  L("SETTINGS_HIDE_UNAVAILABLE_MOUNTS_HINT")),
              switch("SETTINGS_TRANSPARENCY_WHILE_MOVING","windowMovementFade",false,atlas.refreshWindowMovementAlpha,nil,
                  L("SETTINGS_FADE_WHILE_MOVING_HINT")),
              range("SETTINGS_TRANSPARENCY_LEVEL",0,atlas.windowMovementTransparencyMax,transparency,atlas.setWindowMovementTransparency,50,fade) },
            { name=L("SETTINGS_COLLECTION_TREE"), keywords=L("SETTINGS_SEARCH_TREE"), resetPosition=atlas.resetTreeWindowPosition,
              range("SETTINGS_WINDOW_SCALE",75,125,atlas.treeWindowScale,atlas.setTreeWindowScale,100,nil,treeWindowHint),
              treeFont,
              range("SETTINGS_FONT_SIZE",ui.fontScales[1],ui.fontScales[#ui.fontScales],ui.selectedTreeFontScale,ui.applyTreeFontScale,100) },
            { name=L("HUNT_TITLE"), keywords=L("SETTINGS_SEARCH_HUNT"),
              resetPosition=function() if atlas.resetHuntWindowPositions then atlas.resetHuntWindowPositions() end end,
              range("SETTINGS_WINDOW_SCALE",75,125,atlas.huntWindowScale,atlas.setHuntWindowScale,100,nil,huntWindowHint),
              choice("SETTINGS_INTERFACE_FONT",ui.selectedHuntFont,ui.applyHuntFont,font.items),
              range("SETTINGS_FONT_SIZE",ui.fontScales[1],ui.fontScales[#ui.fontScales],ui.selectedHuntFontScale,ui.applyHuntFontScale,100),
              switch("SETTINGS_HUNT_SIGHTINGS","huntSightings",false,function()
                  if prefs().huntSightings and atlas.scanHuntSightings then atlas.scanHuntSightings() end
              end,nil,L("SETTINGS_HUNT_SIGHTINGS_HINT")),
              huntStorage(ask) },
        }},
        { key="tooltips", title="SETTINGS_IN_GAME_TOOLTIPS", tile=2, groups={
            { name=L("SETTINGS_GAME_TOOLTIPS"),
              switch(L("SETTINGS_SHOW_PAWATLAS_INFORMATION"),"gameTooltips",false,atlas.initializeGameTooltips,nil,
                L("SETTINGS_TOOLTIP_CONTENTS_HINT")),
              switch("SETTINGS_HIDE_COLLECTED_MOUNTS","tooltipHideCollected",false,nil,tooltips),
              switch("SETTINGS_ACTIVE_PLAN_ONLY","tooltipActivePlanOnly",false,nil,tooltips),
              switch("SETTINGS_SHOW_ATTEMPTS","tooltipShowAttempts",true,nil,tooltips),
              switch("SETTINGS_BLANK_LINE_BEFORE_THE_BLOCK","tooltipBlankLine",true,nil,tooltips) },
            { name=L("SETTINGS_GUIDES_AND_QUESTS"),
              switch("SETTINGS_AUTOMATIC_GUIDE_CHECKMARKS","guideAutoMarks",false,atlas.applyGuideAutoMarks,nil,
                  { {"SETTINGS_GUIDE_CHECKMARKS_HINT", "auto"}, {"SETTINGS_GUIDE_MANUAL_MARKS_HINT", "manual"} }),
              switch("SETTINGS_SHOW_WARBAND_QUEST_PROGRESS","showWarbandQuestProgress",false,atlas.refreshWarbandQuestProgress,nil,
                  { {"SETTINGS_QUEST_COMPLETION_HINT", "warband"} }) },
        }},
        { key="expedition", title="SETTINGS_EXPEDITION_MODE", tile=3, groups={
            { name=L("SETTINGS_PLAN_TRACKER"),
              {kind="switch",title="SETTINGS_EXPEDITION_MODE",keywords=L("SETTINGS_FARMING"),get=expedition,set=atlas.setExpeditionEnabled,
                   hint=L("SETTINGS_PLAN_TRACKER_HINT")},
              {kind="lock",title=L("SETTINGS_TRACKER_POSITION"),get=pin,set=atlas.setExpeditionPinned,when=expedition,
                  hint=function() return pin() and L("SETTINGS_TRACKER_LOCKED")
                      or L("SETTINGS_TRACKER_UNLOCKED") end},
              range(L("SETTINGS_BACKGROUND_TRANSPARENCY"),0,atlas.expeditionTransparencyMax,opacity,atlas.setExpeditionTransparency,0,expedition) },
            { name=L("SETTINGS_TRACKER_SIZE"),w,h,
              action(L("SETTINGS_DEFAULT_SIZE"),L("SETTINGS_TRACKER_HEIGHT_HINT"),
                  {{L("SETTINGS_RESTORE_SIZE"),"Reset",atlas.resetExpeditionSize}}) },
            { name=L("SETTINGS_AUTO_HIDE_TRACKER"), columns=2,
              switch("SETTINGS_IN_COMBAT","expeditionHideCombat",false,atlas.refreshExpeditionVisibility,expedition),
              switch("SETTINGS_IN_RAIDS","expeditionHideRaid",false,atlas.refreshExpeditionVisibility,expedition),
              switch("SETTINGS_IN_DUNGEONS","expeditionHideDungeon",false,atlas.refreshExpeditionVisibility,expedition),
              switch("SETTINGS_IN_ARENAS","expeditionHideArena",false,atlas.refreshExpeditionVisibility,expedition) },
        }},
        { key="notifications",title="SETTINGS_NOTIFICATIONS",tile=4,
          onHide=function()
              -- An unlocked preview holds the reward queue until it is dismissed.
              if not options.locked() then atlas.setNotificationPositionUnlocked(false) end
          end, groups={
            { name=L("SETTINGS_REWARD_NOTIFICATIONS"),
              popup,
              range("UI_NOTIFICATION_SIZE",50,150,function() return options.scale()*100 end,function(v) options.setScale(v/100) end,100,toast),
              switch("UI_SCREENSHOT_ON_COLLECTION","rewardScreenshot"),
              switch(L("SETTINGS_PLAY_A_SOUND"),"rewardSoundEnabled",true),
              pickSound, volume },
            { name="SETTINGS_CHAT",
              switch("SETTINGS_ATTEMPT_MESSAGES","chatMessages",true,nil,nil,nil,{"SETTINGS_MESSAGE_FORMAT",chatEditor(false),icon="Settings\\message"}),
              switch("SETTINGS_MOUNT_AND_ITEM_ACQUISITION_MESSAGES","mountCollectionChat",true,nil,nil,nil,{"SETTINGS_MESSAGE_FORMAT",chatEditor(true),icon="Settings\\message"}) },
        },reset=function()
            clear({"rewardToast","rewardScreenshot","rewardSoundEnabled","rewardSound","rewardVolume","chatMessages","mountCollectionChat","chatMessageFormat","mountCollectionMessageFormat"})
            options.setScale(nil)
            if not options.locked() then atlas.setNotificationPositionUnlocked(false) end
        end },
        { key="events",title="SETTINGS_EVENTS",tile=5,groups={
            { {kind="switch",title="SETTINGS_EVENT_REMINDERS",keywords=L("SETTINGS_CHAT_REMINDERS"),
               get=atlas.eventRemindersEnabled,set=atlas.setEventRemindersEnabled,
               hint=L("SETTINGS_CHAT_REMINDERS_HINT")} },
        },list=true,custom=eventLists },
        { key="account",title="SETTINGS_STATISTICS",tile=6,ask=ask,list=true,custom=characterList,keywords=L("SETTINGS_SEARCH_WARBAND") },
        { key="integrations",title="SETTINGS_INTEGRATIONS",tile=7,groups={
            { name=L("SETTINGS_ADDON_ACCESS"),
              {kind="switch",title="SETTINGS_MINIMAP_ICON",get=atlas.minimapButtonShown,set=atlas.setMinimapButtonShown},
              {kind="switch",title="SETTINGS_ADDON_COMPARTMENT",get=atlas.addonCompartmentEnabled,set=atlas.setAddonCompartmentEnabled},
              provider },
            importActions(panel,ask,refresh),
        } },
        {key="about",title="SETTINGS_ABOUT",tile=8,custom=about,keywords=L("SETTINGS_SEARCH_ABOUT")},
    }
end


local function confirmation(panel, apply)
    local baseHeight, textHeight = 215, 87
    local overlay, dialog = ui.journalDialog(panel,"PawAtlasSettingsConfirm",516,baseHeight,true)
    local title = label(dialog, 22, 19, 472, 31, 21, "", ui.gold)
    local detail = ui.text(dialog, 22, 55, 472, textHeight, 16, "")
    local action
    local ok = ui.dialogAction(dialog, "LEFT", 20, "SETTINGS_RESET", "Reset", function()
        local fn = action
        overlay:Hide()
        if fn then apply(fn) end
    end)
    local cancel = ui.dialogAction(dialog, "RIGHT", 20, "SETTINGS_CANCEL", "Close", function() overlay:Hide() end)
    overlay:SetScript("OnHide",function() action=nil end)
    return function(name, body, accept, fn, icon, dismiss)
        title:SetText(name)
        detail:SetHeight(0)
        detail:SetText(body)
        local extra = math.max(0, math.ceil(detail:GetStringHeight()) - textHeight)
        detail:SetHeight(textHeight + extra)
        dialog:SetHeight(baseHeight + extra)
        ui.setIcon(ok.glyph, icon or "Settings\\trash")
        ok.caption:SetText(accept)
        ui.setIcon(cancel.glyph, dismiss and "Settings\\chevron" or "Close")
        cancel.caption:SetText(dismiss or "SETTINGS_CANCEL")
        action = fn
        overlay:Show()
    end
end

function atlas.makeSettings(parent)
    local panel = ui.place(CreateFrame("Frame", "MountAtlasSettings", parent), parent, 12, 83, 1016, 478)
    panel:Hide()
    panel:EnableMouse(true)
    local active, pages, search, results, busy, profiles
    local function refresh(clicked)
        if not active or not active.rows or busy then return end
        busy = true
        if profiles and profiles:IsShown() then profiles:fit() end
        active.select(true)
        for _, row in ipairs(active.rows) do row:refresh(clicked) end
        active:layout()
        busy = false
    end
    -- Setters can notify this panel synchronously. Finish all changes before
    -- measuring the page once, including changes made by a section reset.
    local function apply(set, value, clicked)
        busy = true
        set(value)
        busy = false
        refresh(clicked)
    end
    local ask = confirmation(panel, apply)
    pages = sections(panel, ask, refresh)
    local sidebar = ui.place(CreateFrame("Frame",nil,panel),panel,0,0,236,478)
    local shade = ui.fill(sidebar, -11, -12, 247, 490, { 1, 1, 1 })
    shade:SetGradient("HORIZONTAL",CreateColor(.07,.13,.17,.55),CreateColor(.035,.087,.13,.2))
    ui.fill(sidebar,235,0,1,466,ui.rule):SetAlpha(.8)
    local heading = label(panel, 262, 1, 359, 44, 24, "", ui.paper)
    local profilesTitle = L("SETTINGS_PROFILE")
    local function openProfiles() atlas.openAppearanceProfiles(panel,refresh) end
    profiles = iconAction(panel, 18, 7, 32, "Settings\\profiles", profilesTitle, openProfiles)
    local reset = ui.resetButton(panel, 966, 7, function()
        local page = active
        if page and page.reset then
            if page.key == "interface" then return ui.confirmHuntStorage(ask, nil, page.reset) end
            local message = L("SETTINGS_RESTORE_SECTION_CONFIRM", L(page.title))
            ask(L("SETTINGS_RESET_SECTION_CONFIRM"), message, L("SETTINGS_RESET"), page.reset, "Reset")
        end
    end)
    reset:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self,"ANCHOR_TOP")
        ui.tooltipTitle(L("SETTINGS_RESET_SECTION"))
        GameTooltip:Show()
    end)
    line(panel,261,50,width)
    local searchBox = ui.place(CreateFrame("Frame",nil,sidebar),sidebar,9,9,210,29)
    local rim = ui.place(searchBox:CreateTexture(nil,"BACKGROUND"),searchBox,0,0,210,29)
    rim:SetTexture(controls .. "PlannerButtons.tga")
    local loupe = ui.icon(searchBox,6,6,17,"Search")
    search = ui.place(CreateFrame("EditBox","PawAtlasSettingsSearch",searchBox),searchBox,24,0,160,29)
    search:SetAutoFocus(false)
    search:SetMaxLetters(80)
    ui.setFont(search,13)
    search:SetTextInsets(4,4,0,0)
    search:SetTextColor(unpack(ui.paper))
    local placeholder = label(search,4,0,155,29,13,L("SETTINGS_SEARCH_SETTINGS"),ui.muted)
    placeholder:SetAlpha(.9)
    local function updateFocus(focused)
        local top = focused and 33 or 1
        rim:SetTexCoord(244/512,498/512,top/128,(top+28)/128)
        loupe:SetVertexColor(unpack(focused and ui.gold or ui.muted))
        placeholder:SetShown(not focused and search:GetText()=="")
    end
    search:HookScript("OnEditFocusGained",function() updateFocus(true) end)
    search:HookScript("OnEditFocusLost",function() updateFocus(false) end)
    updateFocus(false)
    local function clear()
        search:SetText("")
        search:ClearFocus()
    end
    local cancel = ui.place(CreateFrame("Button",nil,searchBox),searchBox,184,0,26,29)
    local clearIcon = ui.icon(cancel,6,7,15,"Close")
    clearIcon:SetVertexColor(unpack(ui.muted))
    cancel:SetScript("OnEnter",function() clearIcon:SetVertexColor(unpack(ui.gold)) end)
    cancel:SetScript("OnLeave",function() clearIcon:SetVertexColor(unpack(ui.muted)) end)
    cancel:SetScript("OnClick",function() search:SetText(""); search:SetFocus() end)
    cancel:Hide()
    local lookup = {}
    local y = 55
    for i, page in ipairs(pages) do
        if i==4 or i==6 then
            line(sidebar, 12,y+7,205)
            y = y+17
        end
        local tab = ui.button(sidebar, 1, y, 233, 43, function() panel:selectSection(page.key) end)
        local beam = ui.fill(tab,0,0,233,43,{ 1, 1, 1 })
        beam:SetGradient("HORIZONTAL",CreateColor(.75,.49,.16,.29),CreateColor(.75,.49,.16,0))
        local mark = ui.fill(tab,0,1,3,41,ui.gold)
        local glyph = settingsIcon(tab,13,9,25,page.tile)
        local caption = ui.text(tab,49,0,180,43,16,page.title)
        local chevron = settingArt(tab,"chevron",208,14,16,16)
        local function selected(on)
            beam:SetShown(on)
            mark:SetShown(on)
            chevron:SetShown(on and caption:GetUnboundedStringWidth()<=156)
            glyph:SetAlpha(on and 1 or .82)
            caption:SetTextColor(unpack(on and ui.gold or ui.muted))
        end
        page.select = selected
        lookup[page.key] = page
        y=y+44
    end

    results = ui.scrollingList(panel, 261, 70, width, 50, 8, true)
    results:Hide()
    for _, row in ipairs(results.rows) do
        line(row, 10, 48, width-34)
        row.caption = ui.text(row, 13, 0, 488, 48, 16, "")
        row.section = ui.text(row, 510, 0, 173, 48, 14, "", ui.muted)
        row.section:SetJustifyH("RIGHT")
        settingArt(row, "chevron", 698, 16, 16, 16)
    end
    local empty = ui.text(panel, 264, 172, width, 52, 18, L("SETTINGS_NO_SETTINGS_FOUND"),ui.muted)
    empty:SetJustifyH("CENTER")
    empty:Hide()
    function results:render(row,item)
        row.caption:SetText(item.title)
        row.section:SetText(item.group or item.section.title)
    end
    function results:onClick(item)
        panel:selectSection(item.section.key)
        if item.open then item.open() end
        if item.spec then item.spec.row:spotlight() end
    end
    -- Results reference descriptions until the user opens the corresponding page.
    local index, hintsDirty
    local function buildIndex()
        local entries = {}
        local function add(page, title, words, spec, open, group)
            entries[#entries+1] = {section=page, title=title, spec=spec, open=open, group=group,
                key=atlas.searchKey(L(title).." "..table.concat(words," "))}
        end
        add(lookup.interface, profilesTitle, {L("SETTINGS_SEARCH_PROFILE")}, nil, openProfiles)
        for _, page in ipairs(pages) do
            add(page, page.title, {page.keywords or ""})
            for _, group in ipairs(page.groups or {}) do
                for _, spec in ipairs(group) do
                    local words = {spec.keywords or ""}
                    if group.columns then words[#words+1] = group.name end
                    if group.keywords then words[#words+1] = group.name .. " " .. group.keywords end
                    if type(spec.hint)=="string" then words[#words+1] = L(spec.hint) end
                    if type(spec.hint)=="table" then
                        for _, line in ipairs(spec.hint) do words[#words+1] = L(line[1]) end
                    end
                    if spec.extra then words[#words+1] = L(spec.extra[1]) end
                    if spec.lock or spec.kind=="lock" then words[#words+1] = L("SETTINGS_SEARCH_LOCK_POSITION") end
                    for _, button in ipairs(spec.buttons or {}) do words[#words+1] = L(button[1]) end
                    if spec.items then
                        for _, item in ipairs(spec.items()) do words[#words+1] = L(item.name) end
                    end
                    add(page, spec.title, words, spec, nil, group.keywords and group.name)
                end
            end
        end
        hintsDirty = true
        return entries
    end
    local function matches(entry, query)
        if entry.key:find(query,1,true) or (entry.hint and entry.hint:find(query,1,true)) then return true end
        -- Group and control names can occur in either order, e.g. "tree scale".
        if not entry.group then return false end
        for word in query:gmatch("%S+") do
            if not entry.key:find(word,1,true) then return false end
        end
        return true
    end
    local function render(query)
        local finding = query ~= ""
        for _, page in ipairs(pages) do
            local on = not finding and active==page
            if on and not page.frame then makePage(panel,page,refresh,apply) end
            if page.frame then page.frame:SetShown(on) end
            if not on then page.select(false) end
        end
        cancel:SetShown(search:GetText()~="")
        updateFocus(search:HasFocus())
        results:SetShown(finding)
        profiles:SetShown(not finding and active.key=="interface")
        if not finding and active.reset then
            reset:ClearAllPoints()
            if profiles:IsShown() then reset:SetPoint("RIGHT", profiles, "LEFT", -12, 0)
            else reset:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -18, -7) end
            reset:Show()
        else reset:Hide() end
        empty:Hide()
        if not finding then
            hintsDirty = true
            heading:SetText(active.title)
            refresh()
            return
        end
        local items = {}
        index = index or buildIndex()
        for _, entry in ipairs(index) do
            if hintsDirty and entry.spec and type(entry.spec.hint)=="function" then
                entry.hint = atlas.searchKey(L(entry.spec.hint()))
            end
            if matches(entry, query) then
                items[#items+1] = entry
            end
        end
        hintsDirty = false
        heading:SetText(L("SETTINGS_SEARCH_SETTINGS") .. "  ("..#items..")")
        results:resetScroll()
        results.items = items
        results:redraw()
        empty:SetShown(#items==0)
    end
    function panel:selectSection(key)
        active = lookup[key] or pages[1]
        if active.scrollTo then active:scrollTo(0) end
        if search:GetText()~="" then clear() else search:ClearFocus(); render("") end
    end
    search:SetScript("OnTextChanged",function(self) render(atlas.searchKey(self:GetText())) end)
    search:SetScript("OnEscapePressed",function() search:ClearFocus() end)
    search:SetScript("OnEnterPressed",function()
        if results:IsShown() and results.items[1] then results:onClick(results.items[1]) end
    end)
    local function sync()
        hintsDirty = true
        if panel:IsVisible() and not results:IsShown() then refresh() end
    end
    LibStub("LibSharedMedia-3.0").RegisterCallback(panel, "LibSharedMedia_Registered", function(_, kind)
        if kind~="sound" then return end
        index = nil
        if active == lookup.notifications then sync() end
    end)
    function atlas.refreshFontSettings(mainChanged)
        index = nil
        if mainChanged or active == lookup.interface then sync() end
    end
    atlas.refreshWindowScaleSetting = sync
    atlas.refreshGameTooltipSettings, atlas.refreshEventReminderSettings = sync, sync
    atlas.refreshIntegrationSettings, atlas.refreshMinimapSetting = sync, sync
    atlas.refreshExpeditionSizeSettings, atlas.refreshExpeditionEnabledSetting, atlas.refreshExpeditionPinSetting = sync,sync,sync
    atlas.refreshAccountSettings = sync
    panel:SetScript("OnShow", function() render(atlas.searchKey(search:GetText())) end)
    panel:SetScript("OnHide",function() hintsDirty=true; search:ClearFocus() end)
    panel:RegisterEvent("ADDON_LOADED")
    panel:SetScript("OnEvent",function(_,_,name) if name=="TomTom" or name=="Rarity" then sync() end end)
    active=pages[1]
    return panel
end
