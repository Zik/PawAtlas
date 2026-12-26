local _, atlas = ...
local ui, L = atlas.ui, atlas.L

local dayOptions = {
    { "HUNT_ENTRY_NOW", "now", 78 },
    { "HUNT_TODAY", "today", 84 },
    { "HUNT_YESTERDAY", "yesterday", 92 },
}
local modeOptions = {
    { "HUNT_ENTRY_ON", true, 102 },
    { "HUNT_ENTRY_OFF", false, 102 },
    { "HUNT_UNKNOWN", nil, 140 },
}
local errors = {
    duplicate = "HUNT_ENTRY_DUPLICATE",
    time = "HUNT_ENTRY_INVALID_TIME",
}

local function dayTime(day, hour, minute, reference)
    local days = day == "yesterday" and 1 or 0
    if ui.huntRealmOffset then
        local midnight = reference - (reference + ui.huntRealmOffset) % 86400
        return midnight - days * 86400 + hour * 3600 + minute * 60
    end
    -- Let the local calendar handle month boundaries and daylight saving changes.
    local today = date("*t", reference)
    return time({ year = today.year, month = today.month, day = today.day - days,
        hour = hour, min = minute, sec = 0 })
end

function ui.huntEventTime(day, text, now, selectedDate, originalAt)
    if day == "now" then return now end
    local hour, minute = text:match("^(%d%d?):?(%d%d)$")
    hour, minute = tonumber(hour), tonumber(minute)
    if not hour or hour > 23 or minute > 59 then return nil, "HUNT_ENTRY_INVALID_TIME" end
    local clock = ("%02d:%02d"):format(hour, minute)
    local at
    -- Retain the exact instant when the displayed date and time are unchanged,
    -- including seconds and the original occurrence of a repeated local minute.
    if originalAt and selectedDate and ui.huntDate("%Y%m%d", originalAt) == ui.huntDate("%Y%m%d", selectedDate)
        and ui.huntDate("%H:%M", originalAt) == clock then
        at = originalAt
    else
        at = dayTime(selectedDate and "today" or day, hour, minute, selectedDate or now)
    end
    if not at or ui.huntDate("%H:%M", at) ~= clock then
        return nil, "HUNT_ENTRY_INVALID_TIME"
    end
    if at > now then return nil, "HUNT_ENTRY_FUTURE" end
    return at
end

local function choices(parent, x, y, options, changed)
    local group = {}
    function group:set(value)
        self.value = value
        for i, button in ipairs(self) do button:setActive(options[i][2] == value) end
    end
    for i, option in ipairs(options) do
        local label, value, width = unpack(option, 1, 3)
        group[i] = ui.action(parent, x, y, width, 34, label, nil, function()
            group:set(value)
            changed(value)
        end)
        x = x + width + 6
    end
    return group
end

local function targetTooltip(row)
    local target = row.item
    if not target then return end
    ui.setTooltipOwner(row)
    ui.tooltipTitle(atlas.huntTargetName(target))
    for _, id in ipairs(target.mountIDs) do
        local name = ui.huntMountName(id)
        if name then ui.tooltipLine(name) end
    end
    ui.showTooltip(row)
end

local function targetList(panel, choose)
    local list = ui.scrollingList(panel, 24, 134, 348, 35, 5, true)
    list.snapDragToRows = true
    local empty = ui.text(panel, 24, 200, 348, 34, 15, "HUNT_NO_RESULTS", ui.muted)
    empty:SetJustifyH("CENTER")
    for _, row in ipairs(list.rows) do
        row.background = ui.fill(row, 0, 0, 340, 31, ui.panel)
        row.accent = ui.fill(row, 0, 0, 3, 31, ui.gold)
        row.accent:SetDrawLayer("ARTWORK")
        row.name = ui.text(row, 10, 0, 240, 31, 14, "", ui.paper)
        row.name.atlasGameText = true
        row.name:SetMaxLines(1)
        row.name:SetWordWrap(false)
        row.id = ui.text(row, 252, 0, 78, 31, 13, "", ui.muted)
        row.id:SetJustifyH("RIGHT")
        row:SetScript("OnEnter", targetTooltip)
        row:SetScript("OnLeave", function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
    end
    function list:render(row, target)
        local active = target == self.selected
        row.background:SetColorTexture(unpack(active and ui.active or ui.panel))
        row.accent:SetShown(active)
        row.name:SetText(atlas.huntTargetName(target))
        row.name:SetTextColor(unpack(active and ui.gold or ui.paper))
        row.id:SetText(target.members and atlas.huntEventName(target) or "#" .. target.id)
    end
    function list:onClick(target)
        self.selected = target
        self:redraw()
        choose(target)
    end
    function list:filter(query)
        self.items = atlas.findHuntTargets(query)
        if self.legacyTarget and query == "" then
            -- The unfiltered target list is shared with the new-entry form.
            local items = { self.legacyTarget }
            for _, target in ipairs(self.items) do items[#items + 1] = target end
            self.items = items
        end
        self:resetScroll()
        empty:SetShown(#self.items == 0)
        self:onClick(nil)
    end
    return list
end

function atlas.makeHuntEntry(parent, onSaved)
    local overlay, panel = ui.huntDialog(parent, "PawAtlasHuntEntry", 788, 400, 52, "PawAtlasHuntJournal")
    local function close() overlay:Hide() end
    local title = ui.text(panel, 24, 12, 680, 36, 22, "HUNT_ADD", ui.gold)
    ui.crossButton(panel, 738, 12, 34, 34, close, "UI_CLOSE", true)
    ui.fill(panel, 24, 52, 740, 1, ui.rule)
    ui.fill(panel, 390, 66, 1, 242, ui.rule)
    ui.fill(panel, 24, 324, 740, 1, ui.rule)
    ui.text(panel, 24, 63, 348, 22, 15, "HUNT_ENTRY_TARGET", ui.gold)
    local timeLabel = ui.text(panel, 408, 63, 356, 22, 15, "", ui.gold)
    ui.collectionModeIcon(panel, 408, 155, true, 24, 22)
    ui.text(panel, 439, 155, 325, 22, 15, "UI_WAR_MODE", ui.gold)
    ui.collectionModeIcon(panel, 408, 247, false, 24, 22)
    ui.text(panel, 439, 247, 325, 22, 15, "UI_CHROMIE_TIME", ui.gold)

    local warning = { 1, .52, .43 }
    local issue = ui.text(panel, 408, 126, 356, 22, 13, "", warning)
    local feedback = ui.text(panel, 24, 335, 364, 52, 15, "", ui.muted)
    local summary = ui.text(panel, 24, 337, 364, 24, 16, "", ui.paper)
    summary.atlasGameText = true
    summary:SetMaxLines(1)
    summary:SetWordWrap(false)
    local detail = ui.text(panel, 24, 361, 364, 22, 13, "", ui.gold)
    local field = ui.place(CreateFrame("Frame", nil, panel), panel, 682, 90, 82, 34)
    local border = ui.dropdownSurface(field)
    local clock = ui.place(CreateFrame("EditBox", nil, field, "InputBoxScriptTemplate"), field, 0, 0, 82, 34)
    clock:SetAutoFocus(false)
    clock:SetMaxLetters(5)
    clock:SetJustifyH("CENTER")
    clock:SetTextColor(unpack(ui.paper))
    ui.setFont(clock, 17)

    local list, search, day, save, selectedDate, editing, originalAt
    local function refresh(message)
        local now = GetServerTime()
        -- Keep the chosen calendar date even if the form stays open past midnight.
        if selectedDate then
            local relative
            if selectedDate == dayTime("today", 12, 0, now) then relative = "today"
            elseif selectedDate == dayTime("yesterday", 12, 0, now) then relative = "yesterday" end
            if day.value ~= relative then day:set(relative) end
            timeLabel:SetText(relative and not editing and ui.huntTimeLabel()
                or L(ui.huntTimeLabel()) .. "  ·  " .. ui.huntDate("%d.%m.%Y", selectedDate))
        end
        local at, problem = ui.huntEventTime(day.value, clock:GetText(), now, selectedDate, originalAt)
        save:SetEnabled(list.selected ~= nil and at ~= nil)
        issue:SetText(problem or "")
        local target = list.selected
        feedback:SetText(message or (not target and "HUNT_ENTRY_PICK" or ""))
        feedback:SetTextColor(unpack(message and warning or ui.muted))
        summary:SetText(target and not message and atlas.huntTargetName(target) or "")
        detail:SetText(target and not message and (atlas.huntEventName(target)
            .. (target.members and "" or "  ·  #" .. target.id)) or "")
        return at
    end
    local function clearFocus()
        search:ClearFocus()
        clock:ClearFocus()
    end
    local function changed()
        clearFocus()
        refresh()
    end
    list = targetList(panel, function(target)
        if target then clearFocus() end
        refresh()
    end)
    search = ui.huntSearch(panel, 24, 90, 348, "HUNT_ENTRY_SEARCH", function(query) list:filter(query) end)
    day = choices(panel, 408, 90, dayOptions, function(value)
        search:ClearFocus()
        if value == "now" then
            selectedDate = nil
            timeLabel:SetText(ui.huntTimeLabel())
            clock:ClearFocus()
            clock:SetText(ui.huntDate("%H:%M", GetServerTime()))
        else
            selectedDate = dayTime(value, 12, 0, GetServerTime())
            clock:SetFocus()
            clock:HighlightText()
        end
        refresh()
    end)
    local warMode = choices(panel, 408, 182, modeOptions, changed)
    local chromie = choices(panel, 408, 274, modeOptions, changed)
    local function submit()
        local at = refresh()
        if not list.selected or not at then return end
        local entry, reason
        local edited = editing ~= nil
        if edited then
            entry, reason = atlas.updateManualHuntEntry(editing, list.selected.id, at, warMode.value, chromie.value)
        else
            entry, reason = atlas.addHuntEntry(list.selected.id, at, warMode.value, chromie.value)
        end
        if not entry then
            refresh(reason == "limit" and L("HUNT_ENTRY_LIMIT", atlas.huntLimit()) or errors[reason] or "HUNT_ENTRY_FAILED")
            return
        end
        close()
        onSaved(entry, edited)
    end
    save = ui.action(panel, 408, 344, 172, 34, "SETTINGS_SAVE", "Settings\\save", submit, true, true)
    ui.action(panel, 592, 344, 172, 34, "SETTINGS_CANCEL", "Close", close)
    local function focusBorder(color)
        for _, edge in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
            border[edge]:SetColorTexture(unpack(color))
        end
    end
    clock:HookScript("OnEditFocusGained", function() focusBorder(ui.gold) end)
    clock:HookScript("OnEditFocusLost", function()
        focusBorder(ui.rule)
        local at = ui.huntEventTime(day.value, clock:GetText(), GetServerTime(), selectedDate, originalAt)
        if at then clock:SetText(ui.huntDate("%H:%M", at)) end
    end)
    clock:SetScript("OnTextChanged", function(_, userInput)
        if not userInput then return end
        if day.value == "now" then
            selectedDate = dayTime("today", 12, 0, GetServerTime())
            day:set("today")
        end
        refresh()
    end)
    clock:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    clock:SetScript("OnEscapePressed", close)
    search:SetScript("OnEscapePressed", close)
    search:SetScript("OnTabPressed", function() clock:SetFocus() end)
    clock.nextEditBox, clock.previousEditBox = search, search
    overlay:HookScript("OnHide", function()
        clearFocus()
        ui.hideTooltipIn(panel)
        editing, originalAt = nil, nil
    end)
    local nextMinute
    overlay:SetScript("OnUpdate", function(_, elapsed)
        nextMinute = nextMinute - elapsed
        if nextMinute > 0 then return end
        local now = GetServerTime()
        nextMinute = 60 - now % 60
        if day.value == "now" and not clock:HasFocus() then clock:SetText(ui.huntDate("%H:%M", now)) end
        refresh()
    end)
    function overlay:open(entry)
        if entry and (type(entry) ~= "table" or entry.manual ~= true or entry.spawn) then return end
        local now = GetServerTime()
        nextMinute = 60 - now % 60
        editing = entry
        originalAt = entry and entry.at
        selectedDate = originalAt and dayTime("today", 12, 0, originalAt)
        if selectedDate then day:set(nil) else day:set("now") end
        warMode:set(entry and entry.warMode)
        chromie:set(entry and entry.chromie)
        title:SetText(entry and "HUNT_EDIT" or "HUNT_ADD")
        timeLabel:SetText(ui.huntTimeLabel())
        clock:SetText(ui.huntDate("%H:%M", originalAt or now))
        local target = entry and atlas.huntTarget(entry.id)
        list.legacyTarget = target and target.group and target
        if search:GetText() == "" then list:filter("") else search:SetText("") end
        if target then
            list:onClick(target)
            list:reveal(target)
        end
        self:Show()
    end
    return overlay
end
