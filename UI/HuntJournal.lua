local _, atlas = ...
local ui, L = atlas.ui, atlas.L

local function label(parent, x, y, width, height, size, text, color, align)
    local value = ui.text(parent, x, y, width, height, size, text, color)
    value:SetMaxLines(1)
    value:SetWordWrap(false)
    if align then value:SetJustifyH(align) end
    return value
end

function ui.huntSearch(parent, x, y, width, placeholder, onChanged, toolsWidth)
    local edit = ui.place(CreateFrame("EditBox", nil, parent), parent, x, y + 2, width, 29)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(100)
    edit:SetTextInsets(29, 27, 0, 0)
    edit:SetTextColor(unpack(ui.paper))
    ui.setFont(edit, 13)
    -- Preserve the tree search field's rounded ends on the wider journal.
    local rim = {}
    local rimWidth = width + (toolsWidth or 0)
    for i, part in ipairs({ { 0, 8, 244, 252 }, { 8, rimWidth - 16, 252, 490 }, { rimWidth - 8, 8, 490, 498 } }) do
        local texture = ui.place(parent:CreateTexture(nil, "BACKGROUND"), edit, part[1], 0, part[2], 29)
        texture:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\PlannerButtons.tga")
        rim[i] = function(top) texture:SetTexCoord(part[3] / 512, part[4] / 512, top / 128, (top + 28) / 128) end
    end
    local glass = ui.icon(edit, 7, 6, 17, "Search")
    local hint = label(edit, 29, 0, width - 60, 29, 13, placeholder, ui.muted)
    local clear = ui.crossButton(edit, width - 26, 0, 26, 29, function()
        edit:SetText("")
        edit:SetFocus()
    end, "SETTINGS_CLEAR", false, 15)
    local function paint()
        local empty = edit:GetText() == ""
        hint:SetShown(empty and not edit:HasFocus())
        clear:SetShown(not empty)
        local focused = edit:HasFocus()
        glass:SetVertexColor(unpack(focused and ui.gold or ui.muted))
        for _, draw in ipairs(rim) do draw(focused and 33 or 1) end
    end
    edit:SetScript("OnTextChanged", function()
        paint()
        onChanged(edit:GetText())
    end)
    edit:SetScript("OnEditFocusGained", paint)
    edit:SetScript("OnEditFocusLost", paint)
    edit:SetScript("OnEnterPressed", edit.ClearFocus)
    edit:SetScript("OnEscapePressed", edit.ClearFocus)
    edit:SetScript("OnHide", edit.ClearFocus)
    paint()
    return edit
end

-- Store event instants in Unix seconds. Only the displayed clock changes.
function ui.setHuntRealmTime(enabled)
    ui.huntRealmOffset = nil
    if not enabled or not (C_DateAndTime and C_DateAndTime.GetServerTimeLocal) then return end
    local now, realm = GetServerTime(), C_DateAndTime.GetServerTimeLocal()
    if type(realm) ~= "number" or realm <= 0 then return end
    -- The realm clock can be rounded to the minute. Allow fractional time zones.
    ui.huntRealmOffset = math.floor((realm - now + 450) / 900) * 900
end

function ui.huntDate(format, at)
    if ui.huntRealmOffset then return date("!" .. format, at + ui.huntRealmOffset) end
    return date(format, at)
end

function ui.huntTimeLabel()
    return ui.huntRealmOffset and "HUNT_REALM_TIME" or "HUNT_LOCAL_TIME"
end

local function elapsedTime(seconds)
    if seconds < 60 then return L("HUNT_NOW") end
    local minutes = math.floor(seconds / 60)
    if minutes < 60 then return L("HUNT_MINUTES", minutes) end
    local hours = math.floor(minutes / 60)
    if hours < 24 and minutes % 60 == 0 then return L("SOURCE_HOURS_SHORT", hours) end
    if hours < 24 then return L("HUNT_HOURS", hours, minutes % 60) end
    if hours % 24 == 0 then return L("HUNT_WHOLE_DAYS", hours / 24) end
    return L("HUNT_DAYS", math.floor(hours / 24), hours % 24)
end

-- Compare the whole Warband before filtering. Unknown modes cannot be
-- interpreted as disabled, and today's player settings are irrelevant.
function ui.huntPreviousEntries(entries)
    local previous, latest = {}, { {}, {}, {}, {} }
    for i = #entries, 1, -1 do
        local entry = entries[i]
        if not entry.manual and entry.warMode ~= nil and entry.chromie ~= nil then
            local modes = latest[(entry.warMode and 3 or 1) + (entry.chromie and 1 or 0)]
            previous[entry] = modes[entry.id]
            modes[entry.id] = entry
        end
    end
    return previous
end

function ui.huntInterval(seconds)
    local parts = {}
    local days, hours, minutes = math.floor(seconds / 86400), math.floor(seconds / 3600) % 24, math.floor(seconds / 60) % 60
    if days > 0 then parts[#parts + 1] = L("HUNT_WHOLE_DAYS", days) end
    if hours > 0 then parts[#parts + 1] = L("SOURCE_HOURS_SHORT", hours) end
    if minutes > 0 then parts[#parts + 1] = L("HUNT_MINUTES", minutes) end
    if seconds % 60 > 0 or #parts == 0 then parts[#parts + 1] = L("UI_SECONDS_SHORT", seconds % 60) end
    return table.concat(parts, " ")
end

local function modeName(active)
    if active == nil then return L("HUNT_UNKNOWN") end
    return L(active and "UI_ENABLED" or "UI_DISABLED")
end

local function modeIcon(parent, center, isWarMode)
    local icon = ui.collectionModeIcon(parent, center - 12, 8, isWarMode, 24, 22)
    local unknown = label(parent, center - 15, 0, 30, 38, 13, "—", ui.muted, "CENTER")
    return function(active)
        unknown:SetShown(active == nil)
        icon:SetShown(active ~= nil)
        icon:SetDesaturated(not active)
        icon:SetAlpha(active and 1 or .38)
    end
end

function ui.huntMountName(id)
    local mount = atlas.mountByID(id)
    if not mount then
        local name = C_MountJournal.GetMountInfoByID(id) or atlas.englishNames[id]
        if not name then return end
        mount = { id = id, journalName = name }
    end
    return ui.coloredMountName(mount)
end

local function detail(key, value, color)
    GameTooltip:AddDoubleLine(L(key), ui.safeText(value), ui.muted[1], ui.muted[2], ui.muted[3], unpack(color or ui.paper))
end

local function showDetails(item)
    local entry, target = item.entry, item.target
    ui.tooltipTitle(atlas.huntTargetName(target), unpack(ui.gold))
    if not target.members then ui.tooltipLine(L("HUNT_SOURCE_ID", target.id), unpack(ui.muted)) end
    GameTooltip:AddLine(" ")
    local character = item.character
    detail(entry.manual and "HUNT_AUTHOR" or "SETTINGS_CHARACTER",
        character and ui.characterRealmLabel(character) or L("HUNT_UNKNOWN"),
        character and ui.characterClassColor(character) or ui.muted)
    if entry.sightedAt and not entry.sighted then
        ui.tooltipLine(L(ui.huntTimeLabel()), unpack(ui.muted))
        detail("HUNT_SIGHTED", ui.huntDate("%d.%m.%Y   %H:%M:%S", entry.sightedAt))
        detail("HUNT_KILL", ui.huntDate("%d.%m.%Y   %H:%M:%S", entry.at))
    else
        detail(ui.huntTimeLabel(), ui.huntDate("%d.%m.%Y   %H:%M", entry.at))
    end
    GameTooltip:AddLine(" ")
    detail("UI_WAR_MODE", modeName(entry.warMode), entry.warMode and ui.mint or ui.muted)
    detail("UI_CHROMIE_TIME", modeName(entry.chromie), entry.chromie and ui.mint or ui.muted)
    GameTooltip:AddLine(" ")
    if #target.mountIDs == 1 then
        detail("SETTINGS_MOUNT", ui.huntMountName(target.mountID) or L("HUNT_UNKNOWN"))
    else
        ui.tooltipLine(L("HUNT_MOUNTS"), unpack(ui.gold))
        for _, id in ipairs(target.mountIDs) do
            local name = ui.huntMountName(id)
            if name then ui.tooltipLine(name, unpack(ui.paper)) end
        end
    end
    if entry.manual then
        GameTooltip:AddLine(" ")
        ui.tooltipLine(L("HUNT_EDIT_HINT"), unpack(ui.muted))
    end
end

local function hoverCell(row, cell, mode, key)
    cell:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    cell:SetScript("OnClick", function(_, button) row:GetScript("OnClick")(row, button) end)
    cell:EnableMouseWheel(true)
    cell:SetScript("OnMouseWheel", row:GetScript("OnMouseWheel"))
    cell:SetScript("OnEnter", function(self)
        local item = row.item
        if not item or not item.entry or (mode == "time" and not item.previous) then return end
        row:setHover(self, true)
        ui.setTooltipOwner(self)
        if mode == "time" then
            ui.tooltipTitle(L("HUNT_PREVIOUS"), unpack(ui.gold))
            local at, character = item.previous.at, item.previousCharacter
            local day = ui.huntDate("%d.%m.%Y", at)
            if day == ui.huntDate("%d.%m.%Y", GetServerTime()) then day = L("HUNT_TODAY") end
            ui.tooltipLine(day .. ", " .. ui.huntDate("%H:%M:%S", at), unpack(ui.muted))
            detail("SETTINGS_CHARACTER", character and ui.characterRealmLabel(character) or L("HUNT_UNKNOWN"),
                character and ui.characterClassColor(character) or ui.muted)
            detail("HUNT_INTERVAL", ui.huntInterval(item.entry.at - at), ui.mint)
        elseif mode then
            local active = item.entry[mode]
            ui.tooltipTitle(L(key), unpack(ui.gold))
            ui.tooltipLine(modeName(active), unpack(active and ui.mint or ui.paper))
        else
            showDetails(item)
        end
        ui.showTooltip(self)
    end)
    local function leave(self)
        row:setHover(self, false)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    cell:SetScript("OnLeave", leave)
    cell:SetScript("OnHide", leave)
    return cell
end

local function makeRow(row, hint)
    row:SetHeight(38)
    row:ClearHighlightTexture()
    row.stripe = ui.fill(row, 0, 0, 880, 38, { .075, .14, .18, .64 })
    row.hover = ui.fill(row, 0, 0, 880, 38, { .18, .31, .37, .55 })
    row.hover:SetDrawLayer("BORDER")
    row.hover:Hide()
    row.day = label(row, 10, 0, 192, 38, 13, "", ui.gold)
    row.rule = ui.fill(row, 0, 18, 1, 1, ui.rule)
    row.cells = CreateFrame("Frame", nil, row)
    local cells = row.cells
    cells:SetAllPoints()
    row.art = ui.squareIcon(cells, 10, 5, 28, ui.rule)
    row.art:SetTexCoord(.07, .93, .07, .93)
    row.source = ui.text(cells, 47, 0, 211, 38, 14, "")
    row.source:SetMaxLines(2)
    row.source:SetWordWrap(true)
    row.source.atlasGameText = true
    row.event = label(cells, 270, 0, 111, 38, 13, "")
    row.character = label(cells, 417, 0, 137, 38, 14, "")
    row.character.atlasGameText = true
    row.class, row.border = ui.squareIcon(cells, 387, 8, 22, { 0, 0, 0, 1 })
    row.pen = ui.icon(cells, 389, 10, 18, "Settings\\rename")
    row.time = label(cells, 561, 0, 72, 38, 14, "")
    row.elapsed = label(cells, 640, 0, 105, 38, 13, "", ui.muted)
    row.warMode = modeIcon(cells, 777, true)
    row.chromie = modeIcon(cells, 847, false)
    function row:updateTime(now, redraw)
        local elapsed = elapsedTime(now - self.item.entry.at)
        if redraw or self.elapsed:GetText() ~= elapsed then
            self.elapsed:SetText(elapsed)
            self.elapsedTarget:updateBounds(self.item.previous ~= nil)
        end
    end
    function row:setHover(owner, active)
        if active and self.item and self.item.entry then
            self.hoverOwner = owner
            self.hover:Show()
            hint.row = self
            hint:Show()
        elseif self.hoverOwner == owner then
            self.hoverOwner = nil
            self.hover:Hide()
            if hint.row == self then
                hint.row = nil
                hint:Hide()
            end
        end
    end
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript("OnEnter", function(self) self:setHover(self, true) end)
    row:SetScript("OnLeave", function(self) self:setHover(self, false) end)
    row:HookScript("OnHide", function(self) self:setHover(self.hoverOwner, false) end)
    row.sourceTarget = hoverCell(row, ui.textTarget(row.source))
    row.eventTarget = hoverCell(row, ui.textTarget(row.event))
    row.characterTarget = hoverCell(row, ui.textTarget(row.character))
    row.timeTarget = hoverCell(row, ui.textTarget(row.time), "time")
    row.elapsedTarget = hoverCell(row, ui.textTarget(row.elapsed), "time")
    hoverCell(row, ui.place(CreateFrame("Button", nil, cells), cells, 765, 8, 24, 22), "warMode", "UI_WAR_MODE")
    hoverCell(row, ui.place(CreateFrame("Button", nil, cells), cells, 835, 8, 24, 22), "chromie", "UI_CHROMIE_TIME")
end

local function renderRow(_, row, item, index)
    local entry = item.entry
    -- Date separators pass the mouse through to the scrolling list.
    row:EnableMouse(entry ~= nil)
    row:EnableMouseWheel(entry ~= nil)
    row.cells:SetShown(entry ~= nil)
    row.day:SetShown(not entry)
    row.rule:SetShown(not entry)
    row.stripe:SetShown(entry ~= nil and index % 2 == 0)
    if not entry then
        row.day:SetText(item.day)
        local x = 24 + row.day:GetUnboundedStringWidth()
        row.rule:ClearAllPoints()
        ui.place(row.rule, row, x, 19, 870 - x, 1)
        return
    end
    local character, target = not entry.manual and item.character or nil, item.target
    local mount = atlas.mountByID(target.mountID)
    local icon = mount and mount.icon or select(3, C_MountJournal.GetMountInfoByID(target.mountID))
    row.art:SetTexture(icon or 134400)
    row.source:SetText(atlas.huntTargetName(target))
    row.event:SetText(item.event)
    row.event:SetTextColor(unpack(entry.sighted and ui.gold or target.event == "kill" and ui.paper or ui.mint))
    row.pen:SetShown(entry.manual == true)
    row.class:SetShown(character ~= nil)
    row.border:SetShown(character ~= nil)
    if character then ui.setCharacterClassIcon(row.class, character, true) end
    row.character:SetText(character and character.name or entry.manual and L("HUNT_MANUAL") or "—")
    row.character:SetTextColor(unpack(character and ui.characterClassColor(character) or ui.muted))
    row.sourceTarget:updateBounds(true)
    row.eventTarget:updateBounds(true)
    row.characterTarget:updateBounds(true)
    row.time:SetText(ui.huntDate("%H:%M", entry.at))
    row.timeTarget:updateBounds(item.previous ~= nil)
    row:updateTime(GetServerTime(), true)
    row.warMode(entry.warMode)
    row.chromie(entry.chromie)
end

function ui.huntDialog(parent, name, width, height, headerHeight, escapeOwner)
    local overlay, panel = ui.journalDialog(parent, name, width, height, false, escapeOwner)
    panel.atlasHuntFont = true
    -- Keep the modal shade and its mouse capture over the moved parent.
    overlay:ClearAllPoints()
    overlay:SetAllPoints(parent)
    panel:SetMovable(true)
    panel:SetClampedToScreen(false)
    local handle = ui.place(CreateFrame("Frame", nil, panel), panel, 0, 0, width - 60, headerHeight)
    handle:EnableMouse(true)
    handle:RegisterForDrag("LeftButton")
    local release, offsetX, offsetY
    function overlay.fit(target)
        local scale = target * UIParent:GetEffectiveScale() / overlay:GetEffectiveScale()
        if panel:GetScale() ~= scale then panel:SetScale(scale) end
        if offsetX then
            panel:ClearAllPoints()
            panel:SetPoint("CENTER", UIParent, "CENTER", offsetX / target, offsetY / target)
        end
    end
    function overlay.stopDrag()
        if not release then return end
        release:Cancel()
        release = nil
        panel:StopMovingOrSizing()
        local x, y = panel:GetCenter()
        local cx, cy = UIParent:GetCenter()
        if x and y and cx and cy then
            local scale = panel:GetEffectiveScale() / UIParent:GetEffectiveScale()
            offsetX, offsetY = x * scale - cx, y * scale - cy
        end
    end
    handle:SetScript("OnDragStart", function()
        if release then return end
        panel:StartMoving()
        -- The mouse can be released outside the client.
        release = C_Timer.NewTicker(.05, function()
            if not IsMouseButtonDown("LeftButton") then overlay.stopDrag() end
        end)
    end)
    handle:SetScript("OnDragStop", overlay.stopDrag)
    overlay:HookScript("OnHide", overlay.stopDrag)
    function overlay.center()
        overlay.stopDrag()
        offsetX, offsetY = nil, nil
        panel:ClearAllPoints()
        panel:SetPoint("CENTER", parent, "CENTER")
    end
    return overlay, panel
end

-- The first and last cells of the 8x8 sheet are the same resting pose.
local function huntBlades(parent, x, y, size)
    local icon = ui.icon(parent, x - size / 2, y - size / 2, size, "HuntBlades")
    local glow
    if parent:IsObjectType("Button") then
        icon:SetAlpha(.9)
        glow = parent:CreateTexture(nil, "HIGHLIGHT")
        glow:SetAllPoints(icon)
        ui.setIcon(glow, "HuntBlades")
        parent:SetHighlightTexture(glow, "ADD")
        glow:SetAlpha(.28)
    end
    local function draw(index)
        local u, v = index % 8 / 8, math.floor(index / 8) / 8
        icon:SetTexCoord(u, u + .125, v, v + .125)
        if glow then glow:SetTexCoord(u, u + .125, v, v + .125) end
    end
    local function reset()
        ui.stopTransition(parent, "huntBlades")
        draw(0)
    end
    draw(0)
    parent:HookScript("OnHide", reset)
    return function()
        if ui.reduceMotion then reset(); return end
        ui.transition(parent, 1.08, function(_, t)
            if ui.reduceMotion or t == 1 then reset() else draw(math.floor(t * 63 + .5)) end
        end, "huntBlades")
    end
end

local function clockGlyph(button)
    local face = ui.icon(button, 6, 5, 20, "HuntFilters")
    local minute = ui.icon(button, 6, 5, 20, "HuntFilters")
    local hour = ui.icon(button, 6, 5, 20, "HuntFilters")
    face:SetTexCoord(0, .5, 0, .5)
    minute:SetTexCoord(.5, 1, 0, .5)
    hour:SetTexCoord(0, .5, .5, 1)
    return {face, minute, hour}, 1.72, function(t)
        -- Ease only at the ends to keep all twelve minute turns readable.
        local ramp = .16
        local p = t - ramp / 2
        if t < ramp then p = t * t / (2 * ramp)
        elseif t > 1 - ramp then p = 1 - ramp - (1 - t)^2 / (2 * ramp) end
        local angle = -2 * math.pi * p / (1 - ramp)
        hour:SetRotation(angle)
        minute:SetRotation(12 * angle)
    end
end

local function characterGlyph(button)
    local head = ui.icon(button, 6, 5, 20, "HuntFilters")
    local shoulders = ui.icon(button, 6, 16, 20, "HuntFilters")
    local split = .5 + .5 * 11 / 20
    head:SetTexCoord(.5, 1, .5, split)
    shoulders:SetTexCoord(.5, 1, split, 1)
    local function pulse(t)
        if t <= 0 or t >= 1 then return 0 end
        return math.sin(math.pi * t)^2
    end
    return {head, shoulders}, .62, function(t)
        -- Nod, then straighten up with the shoulders following slightly later.
        local nod = pulse(t / .46)
        local lift = pulse((t - .27) / .73)
        local rise = pulse((t - .36) / .64)
        ui.place(head, button, 6, 5 + 2 * nod - 1.6 * lift, 20, 11 - nod)
        ui.place(shoulders, button, 6 - rise, 16 - rise, 20 + 2 * rise, 9 + rise)
    end
end

local listTop, step, rows = 149, 38, 9
local footerY = listTop + step * rows
local journalWidth, journalHeight = 936, footerY + 29

function atlas.effectiveHuntWindowScale()
    local width, height = UIParent:GetSize()
    local scale = atlas.huntWindowScale() / 100
    if width <= 24 or height <= 24 then return scale end
    return math.min(scale, (width - 24) / journalWidth, (height - 24) / journalHeight)
end

local function makeJournal(frame)
    local anchor = CreateFrame("Frame", nil, frame)
    anchor:SetAllPoints()
    local overlay, panel = ui.huntDialog(anchor, "PawAtlasHuntJournal", journalWidth, journalHeight, 56, frame:GetName())
    local playHeader = huntBlades(panel, 38, 29, 42)
    label(panel, 62, 9, 480, 40, 23, "HUNT_TITLE", ui.gold)
    local count = label(panel, 578, 11, 280, 36, 13, "", ui.muted, "RIGHT")
    ui.crossButton(panel, 877, 8, 46, 42, function() overlay:Hide() end, "UI_CLOSE", true, 28)
    ui.fill(panel, 24, 56, 888, 1, ui.rule)
    local list = ui.scrollingList(panel, 24, listTop, 888, step, rows, true)
    list.snapDragToRows = true
    list.render = renderRow
    local form, refresh
    function atlas.fitHuntWindow()
        local target = atlas.effectiveHuntWindowScale()
        overlay.fit(target)
        if form then form.fit(target) end
    end
    atlas.fitHuntWindow()
    overlay:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" and not (form and form:IsShown()) then self:Hide() end
    end)
    function atlas.resetHuntWindowPositions()
        overlay.center()
        if form then form.center() end
    end
    -- Only the rim extends around the tools. The edit box and its clear
    -- button end before the divider, so a filter click cannot focus search.
    local hasRealmTime = C_DateAndTime and C_DateAndTime.GetServerTimeLocal ~= nil
    local toolsWidth = hasRealmTime and 70 or 38
    local search = ui.huntSearch(panel, 24, 69, 670 - toolsWidth, "HUNT_SEARCH", function()
        list:resetScroll()
        refresh()
    end, toolsWidth)
    ui.fill(panel, 694 - toolsWidth, 77, 1, 17, ui.rule)
    local function toolButton(x, makeGlyph, hint, click)
        local button = ui.place(CreateFrame("Button", nil, panel), panel, x, 71, 32, 29)
        local glyphs, duration, draw = makeGlyph(button)
        local function reset()
            ui.stopTransition(button)
            draw(0)
        end
        draw(0)
        local function paint(self)
            local color = (self.active or self.hovered) and ui.gold or ui.muted
            for _, glyph in ipairs(glyphs) do glyph:SetVertexColor(unpack(color)) end
        end
        function button:setActive(value)
            self.active = value
            paint(self)
        end
        button:SetScript("OnClick", function(self)
            search:ClearFocus()
            click(self)
            if ui.reduceMotion then reset() else
                ui.transition(self, duration, function(_, t)
                    if ui.reduceMotion or t == 1 then reset() else draw(t) end
                end)
            end
            refresh()
            hint(self)
        end)
        button:SetScript("OnEnter", function(self)
            self.hovered = true
            paint(self)
            hint(self)
        end)
        button:SetScript("OnMouseDown", function(self) self:SetAlpha(.6) end)
        button:SetScript("OnMouseUp", function(self) self:SetAlpha(1) end)
        local function hide(self)
            self.hovered = false
            self:SetAlpha(1)
            paint(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end
        button:SetScript("OnLeave", hide)
        button:SetScript("OnHide", function(self) reset(); hide(self) end)
        return button
    end
    local toggle = toolButton(627, clockGlyph, function(self)
        ui.setTooltipOwner(self)
        ui.tooltipTitle(L(ui.huntRealmOffset and "HUNT_SHOW_LOCAL" or "HUNT_SHOW_REALM"))
        ui.showTooltip(self)
    end, function(self)
        ui.setHuntRealmTime(not ui.huntRealmOffset)
        self:setActive(ui.huntRealmOffset ~= nil)
    end)
    local currentOnly = false
    local filter = toolButton(659, characterGlyph, function(self)
        ui.setTooltipOwner(self)
        ui.tooltipTitle(L("HUNT_CURRENT_ONLY"), unpack(ui.gold))
        ui.tooltipLine(modeName(currentOnly), unpack(currentOnly and ui.mint or ui.paper))
        ui.showTooltip(self)
    end, function(self)
        currentOnly = not currentOnly
        self:setActive(currentOnly)
        list:resetScroll()
    end)
    local function openEntryForm(entry)
        search:ClearFocus()
        if not form then
            form = atlas.makeHuntEntry(panel, function(saved, edited)
                -- The journal already refreshed. Keep any search when editing.
                if not edited and search:GetText() ~= "" then search:SetText("") end
                for _, item in ipairs(list.items) do
                    if item.entry == saved then list:reveal(item); break end
                end
            end)
        end
        form:open(entry)
    end
    ui.action(panel, 706, 69, 206, 34, "HUNT_ADD", "Plus", function()
        openEntryForm()
    end, true, true)
    local header = ui.place(CreateFrame("Frame", nil, panel), panel, 24, 116, 880, 32)
    ui.fill(header, 0, 0, 880, 32, ui.panel)
    for _, col in ipairs({
        { 10, 246, "SOURCE_SOURCE" }, { 270, 110, "SOURCE_EVENT" }, { 387, 163, "SETTINGS_CHARACTER" },
        { 561, 72, "HUNT_TIME" }, { 640, 104, "HUNT_ELAPSED" },
    }) do label(header, col[1], 0, col[2], 32, 13, col[3], ui.gold) end
    for _, col in ipairs({ { 777, "HUNT_WAR_SHORT", "UI_WAR_MODE" }, { 847, "HUNT_CHROMIE_SHORT", "UI_CHROMIE_TIME" } }) do
        local mode = ui.place(CreateFrame("Frame", nil, header), header, col[1] - 34, 0, 68, 32)
        label(mode, 0, 0, 68, 32, 13, col[2], ui.gold, "CENTER")
        mode:EnableMouse(true)
        mode:SetScript("OnEnter", function(self)
            ui.setTooltipOwner(self)
            ui.tooltipTitle(L(col[3]))
            ui.showTooltip(self)
        end)
        mode:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    local empty = CreateFrame("Frame", nil, panel)
    empty:SetAllPoints(list)
    huntBlades(empty, 444, 128, 72)
    local title = label(empty, 44, 166, 800, 28, 19, "", ui.paper, "CENTER")
    local help = label(empty, 44, 198, 800, 24, 14, "", ui.muted, "CENTER")
    ui.fill(panel, 24, footerY, 888, 1, ui.rule)
    local jump = ui.backToTopButton(list, 26)
    jump:SetPoint("CENTER", list, "BOTTOMRIGHT", -18, -14)
    jump:SetScript("OnClick", function() list:scrollToOffset(0, not ui.reduceMotion) end)
    function list:onScroll(position) jump:update(position) end
    local zone = label(panel, 26, footerY + 4, 132, 20, 12, "", ui.muted)
    local hint = label(panel, 168, footerY + 4, 600, 20, 12, "", ui.muted, "CENTER")
    hint:Hide()
    local function resetHint()
        hint:SetText(L("HUNT_OPEN") .. "     ·     " .. L(ui.shareHintText))
    end
    for _, row in ipairs(list.rows) do
        makeRow(row, hint)
        row:SetScript("OnClick", function(self, button)
            local item = self.item
            if not item or not item.entry then return end
            local entry, target = item.entry, item.target
            if button == "RightButton" then
                if entry.manual == true then
                    MenuUtil.CreateContextMenu(self, function(_, menu)
                        menu:CreateButton(L("HUNT_EDIT"), function() openEntryForm(entry) end)
                        menu:CreateButton(L("HUNT_REMOVE"), function() atlas.removeManualHuntEntry(entry) end)
                    end)
                end
            elseif IsShiftKeyDown() then
                local event = entry.manual and item.event .. " (" .. L("UI_MANUALLY") .. ")" or item.event
                local age = GetServerTime() - entry.at
                local elapsed = age < 60 and L("HUNT_NOW") or L("HUNT_AGO", elapsedTime(age))
                local when = ui.huntDate("%d.%m %H:%M", entry.at) .. " (" .. L(ui.huntTimeLabel()) .. ")"
                if not atlas.shareHuntEntry(atlas.huntTargetName(target), event, when, elapsed) then
                    hint:SetText("HUNT_CHAT")
                    C_Timer.After(3, resetHint)
                end
            elseif #target.mountIDs > 1 then
                MenuUtil.CreateContextMenu(self, function(_, menu)
                    for _, id in ipairs(target.mountIDs) do
                        local name = ui.huntMountName(id) or L("HUNT_UNKNOWN")
                        menu:CreateButton(name, function()
                            if atlas.openMountCard(id) then overlay:Hide() end
                        end)
                    end
                end)
            elseif atlas.openMountCard(target.mountID) then
                overlay:Hide()
            end
        end)
    end

    local today
    refresh = function()
        local now, entries = GetServerTime(), atlas.huntEntries()
        local previous = ui.huntPreviousEntries(entries)
        local player = currentOnly and UnitGUID("player")
        if issecretvalue and issecretvalue(player) then player = nil end
        local text = search:GetText()
        local query = atlas.searchKey(text)
        local characters, byName, matches, items = {}, {}, {}, {}
        for _, character in ipairs(atlas.accountCharacters(true)) do
            characters[character.guid] = character
            if query ~= "" then
                byName[character.guid] = atlas.searchKey(character.name .. " " .. (character.realm or "")):find(query, 1, true)
            end
        end
        if query ~= "" then
            for _, target in ipairs(atlas.findHuntTargets(text)) do matches[target.id] = true end
        end
        local lastDay, total = nil, 0
        zone:SetText(ui.huntTimeLabel())
        today = ui.huntDate("%d.%m.%Y", now)
        local d = date("*t", now)
        local yesterday = ui.huntRealmOffset and ui.huntDate("%d.%m.%Y", now - 86400)
            or date("%d.%m.%Y", time({ year = d.year, month = d.month, day = d.day - 1, hour = 12 }))
        for _, entry in ipairs(entries) do
            local character, target = characters[entry.guid], atlas.huntTarget(entry.id)
            if target and (not currentOnly or player and entry.guid == player)
                and (query == "" or matches[(target.group or target).id] or byName[entry.guid]) then
                local day = ui.huntDate("%d.%m.%Y", entry.at)
                if day ~= lastDay then
                    local prefix = day == today and "HUNT_TODAY" or day == yesterday and "HUNT_YESTERDAY"
                    items[#items + 1] = { day = prefix and L(prefix) .. "  ·  " .. day or day }
                    lastDay = day
                end
                total = total + 1
                local prior = previous[entry]
                items[#items + 1] = { entry = entry, target = target, character = character,
                    event = atlas.huntEventName(target, entry), previous = prior,
                    previousCharacter = prior and characters[prior.guid] }
            end
        end
        list.items = items
        list:redraw()
        local filtered = currentOnly or query ~= ""
        count:SetText(filtered and L("HUNT_MATCHES", total, #entries) or L("HUNT_COUNT", total))
        empty:SetShown(total == 0)
        title:SetText(filtered and "HUNT_NO_RESULTS" or "HUNT_EMPTY")
        help:SetText(query ~= "" and "HUNT_TRY_AGAIN" or currentOnly and "" or "HUNT_EMPTY_HINT")
        resetHint()
    end
    function atlas.refreshHuntJournal()
        if overlay:IsVisible() then refresh() end
    end
    function atlas.refreshHuntFonts()
        if overlay:IsVisible() then list:redraw() end
    end
    local tick = 0
    overlay:SetScript("OnUpdate", function(_, dt)
        tick = tick + dt
        if tick < 1 then return end
        tick = 0
        local now = GetServerTime()
        if ui.huntDate("%d.%m.%Y", now) ~= today then refresh(); return end
        for _, row in ipairs(list.rows) do
            if row.item and row.item.entry then row:updateTime(now) end
        end
    end)
    overlay:HookScript("OnShow", function()
        if ui.huntRealmOffset then ui.setHuntRealmTime(true) end
        toggle:setActive(ui.huntRealmOffset ~= nil)
        filter:setActive(currentOnly)
        toggle:SetShown(hasRealmTime)
        playHeader()
        -- Closing during a wheel animation can leave a partial row.
        local position = list:scrollPosition()
        if position % 1 ~= 0 then list:scrollToOffset(math.floor(position + .5)) end
        refresh()
    end)
    local function closeJournal()
        overlay.stopDrag()
        if form then
            form.stopDrag()
            form:Hide()
        end
        search:ClearFocus()
        ui.hideTooltipIn(panel)
        -- Hiding the main window can skip the nested dialog's OnHide.
        -- Return its Escape slot even when both layers close together.
        for i, name in ipairs(UISpecialFrames or {}) do
            if name == overlay:GetName() or (form and name == form:GetName()) then
                UISpecialFrames[i] = frame:GetName()
                break
            end
        end
    end
    overlay:HookScript("OnHide", closeJournal)
    frame:HookScript("OnHide", function()
        if overlay:IsShown() then closeJournal() end
    end)
    return overlay
end

function atlas.createHuntJournalButton(frame)
    local overlay
    function atlas.openHuntJournal()
        if not overlay then overlay = makeJournal(frame) end
        GameTooltip:Hide()
        overlay:Show()
    end
    local tab = CreateFrame("Button", nil, frame)
    tab:SetSize(46, 46)
    local play = huntBlades(tab, 23, 23, 52)
    tab:SetScript("OnClick", function()
        play()
        atlas.openHuntJournal()
    end)
    tab:HookScript("OnEnter", function(self)
        ui.setTooltipOwner(self)
        ui.tooltipTitle(L("HUNT_TITLE"))
        ui.showTooltip(self)
    end)
    tab:HookScript("OnLeave", function() GameTooltip:Hide() end)
    return tab
end
