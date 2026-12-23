local _, atlas = ...
local ui = atlas.ui

-- Lists measure the offset in rows, variable-height settings pages in pixels.
-- Repeated wheel input extends the destination from the current animation.
function ui.smoothScroll(frame, setPosition)
    local motion = {}
    local start, elapsed
    function motion.stop()
        if motion.target then
            motion.target = nil
            frame:SetScript("OnUpdate", nil)
        end
    end
    local function update(_, dt)
        elapsed = elapsed + dt
        local progress = math.min(1, elapsed / .18)
        local remaining = 1 - progress
        setPosition(motion.target + (start - motion.target) * remaining * remaining * remaining)
        if progress == 1 then motion.stop() end
    end
    function motion.scrollTo(position, goal, limit)
        goal = math.max(0, math.min(goal, limit))
        if goal == (motion.target or position) then return end
        start, motion.target, elapsed = position, goal, 0
        frame:SetScript("OnUpdate", update)
    end
    frame:HookScript("OnHide", motion.stop)
    return motion
end

-- Share the arrow and its motion. Each list decides where a click should land.
function ui.backToTopButton(list, footerHeight)
    local jump = CreateFrame("Button", nil, list)
    jump:SetSize(36, footerHeight)
    jump:SetFrameLevel(list:GetFrameLevel() + 6)
    jump:Hide()
    local arrow = ui.dropdownArrow(jump, 0, 0, 24)
    arrow:SetUp(true)
    local bright, lift = { 1, .9, .62 }, 0
    local function draw(value)
        lift = value
        arrow:ClearAllPoints()
        arrow:SetPoint("CENTER", jump, "CENTER", 0, value)
    end
    local function hover(active)
        arrow:SetColor(active and bright or ui.gold)
        if ui.reduceMotion then return end
        local from, goal = lift, active and 2 or 0
        ui.transition(arrow, .12, function(t) draw(from + (goal - from) * t) end)
    end
    draw(0)
    jump:SetScript("OnEnter", function() hover(true) end)
    jump:SetScript("OnLeave", function() hover(false) end)
    jump:SetScript("OnHide", function()
        ui.stopTransition(jump)
        ui.stopTransition(arrow)
        jump:SetAlpha(1)
        arrow:SetColor(ui.gold)
        draw(0)
    end)
    jump:EnableMouseWheel(true)
    jump:SetScript("OnMouseWheel", list:GetScript("OnMouseWheel"))
    function jump:update(position)
        if position <= 0 then self:Hide(); return end
        if self:IsShown() then return end
        self:Show()
        if not ui.reduceMotion then ui.transition(self, .14, function(t) self:SetAlpha(t) end) end
    end
    return jump
end

-- Reuse the visible rows. Both catalog and planner scroll without constructing
-- frames for entries outside their window.
function ui.scrollingList(parent, x, y, width, step, capacity, smooth, leftPadding)
    leftPadding = leftPadding or 0
    local height = step * capacity
    local list = ui.place(CreateFrame("Frame", nil, parent), parent, x, y, width, height)
    list.rows, list.items, list.offset = {}, {}, 0
    local viewport, content = nil, list
    local rowCount = capacity
    if smooth then
        rowCount = capacity + 1
        viewport = CreateFrame("ScrollFrame", nil, list)
        -- Allow badges on the left while clipping every scroll frame at the first row.
        viewport:SetPoint("TOPLEFT", list, "TOPLEFT", -leftPadding, 0)
        viewport:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", -8, 0)
        content = CreateFrame("Frame", nil, viewport)
        content:SetSize(width - 8 + leftPadding, rowCount * step)
        viewport:SetScrollChild(content)
    end
    local rail = ui.fill(list, width - 3, 0, 2, height - 4, ui.rule)
    local slider = ui.place(CreateFrame("Slider", nil, list), list, width - 7, 0, 10, height - 4)
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(unpack(ui.gold))
    thumb:SetSize(4, 24)
    slider:SetThumbTexture(thumb)
    slider:SetFrameLevel(list:GetFrameLevel() + 5)
    rail:SetParent(slider)
    rail:SetDrawLayer("ARTWORK")
    thumb:SetDrawLayer("OVERLAY")
    slider:SetOrientation("VERTICAL")
    if not smooth then
        slider:SetValueStep(1)
        slider:SetObeyStepOnDrag(true)
    end
    slider:EnableMouse(true)
    local syncing = false
    local position, first, limit = 0, 0, 0

    local function bindRows(force)
        for slot = 1, rowCount do
            local index = list.offset + slot
            local row = list.rows[smooth and ((index - 1) % rowCount + 1) or slot]
            local item = list.items[index]
            local changed = row.item ~= item
            if smooth and changed and row.item then
                if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
                row:Hide() -- Reset hover state before binding this button to a new entry.
            end
            if smooth and row.listSlot ~= slot then
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", content, "TOPLEFT", leftPadding, -(slot - 1) * step)
                row.listSlot = slot
            end
            if force or changed then
                row.item = item
                row:SetShown(item ~= nil)
                if item then list:render(row, item, index) end
                if row.refreshModelPreview then row.refreshModelPreview() end
            end
        end
    end

    local function setPosition(value, redraw, rebind)
        position = math.max(0, math.min(value, limit))
        local offset = math.floor(position)
        list.offset = offset
        if redraw or rebind or offset ~= first then bindRows(redraw) end
        first = offset
        viewport:SetVerticalScroll((position - offset) * step)
        syncing = true
        slider:SetValue(position)
        syncing = false
        if list.onScroll then list:onScroll(position, capacity) end
    end
    local motion = smooth and ui.smoothScroll(list, setPosition)

    function list:redraw(force, rebind)
        local total = #self.items
        limit = math.max(0, total - capacity)
        if smooth then
            if self.offset ~= first or (motion.target and motion.target > limit) then motion.stop() end
        else
            self.offset = math.max(0, math.min(self.offset, limit))
            bindRows(true)
        end
        rail:SetShown(limit > 0)
        thumb:SetShown(limit > 0)
        slider:SetShown(limit > 0)
        if limit > 0 then
            local size = math.max(15, (height - 4) * capacity / total)
            -- The native slider owns the thumb position and drag hit region.
            thumb:SetSize(4, size)
            syncing = true
            slider:SetMinMaxValues(0, limit)
            if not smooth then slider:SetValue(self.offset) end
            syncing = false
        end
        if smooth then setPosition(self.offset ~= first and self.offset or position, force ~= false, rebind) end
    end

    slider:SetScript("OnValueChanged", function(_, value)
        if syncing then return end
        if smooth then
            motion.stop()
            -- Only snap direct input. Wheel animation still uses fractional positions.
            if list.snapDragToRows then value = math.floor(value + .5) end
            setPosition(value)
        else
            list.offset = math.floor(value + .5)
            list:redraw()
        end
    end)

    if smooth then
        slider:SetScript("OnMouseDown", motion.stop)
        function list:resetScroll()
            motion.stop()
            self.offset, position = 0, 0
        end
        function list:scrollToOffset(offset, animate)
            motion.stop()
            if animate then motion.scrollTo(position, offset, limit) else setPosition(offset) end
        end
    end

    function list:scrollPosition()
        return smooth and position or self.offset
    end
    function list:scroll(delta)
        if smooth then
            motion.scrollTo(position, (motion.target or math.floor(position + .5)) + delta, limit)
        else
            self.offset = self.offset + delta
            self:redraw()
        end
    end
    function list:indexOf(item)
        for i, value in ipairs(self.items) do
            if value == item then return i end
        end
    end
    function list:reveal(item, animate)
        if smooth then motion.stop() end
        local i = self:indexOf(item)
        if not i then return end
        local offset = smooth and math.floor(position + .5) or self.offset
        local outside = i <= offset or i > offset + capacity
        if smooth and animate and outside then
            motion.scrollTo(position, i - 1 - math.floor((capacity - 1) / 2), limit)
        elseif smooth then
            setPosition(outside and i - 1 or offset)
        elseif outside then
            self.offset = i - 1
            self:redraw()
        end
    end
    local function wheel(_, delta) list:scroll(-delta) end
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", wheel)
    slider:EnableMouseWheel(true)
    slider:SetScript("OnMouseWheel", wheel)
    local function createRow(i)
        local row = ui.button(content, leftPadding, (i - 1) * step, width - 8, step - 4, function(self) list:onClick(self.item) end)
        row:Hide()
        row.listSlot = i
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", wheel)
        list.rows[i] = row
        if list.setupRow then list:setupRow(row) end
    end
    for i = 1, rowCount do createRow(i) end

    if smooth then
        function list:resizeViewport(newWidth, newHeight)
            if width == newWidth and height == newHeight then return end
            local widthChanged = width ~= newWidth
            width, height = newWidth, newHeight
            capacity = height / step
            rowCount = math.ceil(capacity) + 1
            self:SetSize(width, height)
            content:SetSize(width - 8 + leftPadding, rowCount * step)
            rail:ClearAllPoints()
            ui.place(rail, self, width - 3, 0, 2, height - 4)
            slider:ClearAllPoints()
            ui.place(slider, self, width - 7, 0, 10, height - 4)
            for i = 1, #self.rows do
                local row = self.rows[i]
                if i > rowCount then
                    row:Hide()
                    row.item = nil
                end
                if widthChanged then
                    row:SetWidth(width - 8)
                    if row.resize then row:resize() end
                end
            end
            for i = #self.rows + 1, rowCount do createRow(i) end
            self:redraw(false, true)
        end
    end
    return list
end

function ui.dragGrip(row, x, y)
    local dots = {}
    for i = 0, 5 do
        local dot = ui.fill(row, x + i % 2 * 4, y + math.floor(i / 2) * 4, 2, 2, ui.gold)
        dot:SetDrawLayer("ARTWORK")
        dots[#dots + 1] = dot
    end
    return dots
end

local function characterReorderKey(character)
    return character.guid, character.pinned == true
end

function ui.enableCharacterReorder(list, step)
    ui.enableRowReorder(list, step, characterReorderKey, atlas.moveAccountCharacter)
end

function ui.enableRowReorder(list, step, keyFor, move)
    local width = list:GetWidth()
    local overlay = CreateFrame("Frame", nil, list)
    overlay:SetAllPoints(list)
    overlay:SetFrameLevel(list:GetFrameLevel() + 8)
    overlay:EnableMouse(false)
    local marker = ui.fill(overlay, 2, 0, width - 12, 2, ui.gold)
    marker:Hide()
    local drag

    local function rowKey(index)
        local item = list.items[index]
        if item then return keyFor(item) end
    end
    function list:canReorder(index)
        local id, group = rowKey(index)
        local previous, previousGroup = rowKey(index - 1)
        local following, followingGroup = rowKey(index + 1)
        return id ~= nil and (previous ~= nil and previousGroup == group or following ~= nil and followingGroup == group)
    end

    local function updateDrag(_, elapsed)
        local x, y = GetCursorPosition()
        local scale = list:GetEffectiveScale()
        local left, top = list:GetLeft(), list:GetTop()
        local height = list:GetHeight()
        drag.anchor = nil
        if left and top then x, y = x / scale - left, top - y / scale end
        if not left or not top or x < 0 or x > width - 8 or y < 0 or y >= height then
            drag.edge, drag.elapsed = nil, 0
            marker:Hide()
            return
        end

        local edge
        local position = list:scrollPosition()
        if y < 12 and position > 0 then edge = -1 end
        if y > height - 12 and position + height / step < #list.items then edge = 1 end
        if edge ~= drag.edge then drag.edge, drag.elapsed = edge, 0 end
        if edge and elapsed then
            drag.elapsed = drag.elapsed + elapsed
            if drag.elapsed >= .22 then
                drag.elapsed = 0
                list:scroll(edge)
                position = list:scrollPosition()
            end
        end

        -- During smooth scrolling the first row can be partly above the viewport.
        local cursor = position + y / step
        local index = math.floor(cursor) + 1
        local after = cursor >= index - .5
        local anchorID, group = rowKey(index)
        local neighbor = rowKey(index + (after and 1 or -1))
        if not anchorID or group ~= drag.group or anchorID == drag.id or neighbor == drag.id then
            marker:Hide()
            return
        end

        drag.anchor, drag.after = anchorID, after
        local line = (index - 1 - position + (after and 1 or 0)) * step - 1
        line = math.max(0, math.min(height - 2, line))
        if line ~= drag.line then
            marker:ClearAllPoints()
            marker:SetPoint("TOPLEFT", overlay, "TOPLEFT", 2, -line)
            drag.line = line
        end
        marker:Show()
    end

    local function stopDrag()
        if not drag then return end
        drag = nil
        list.dragID = nil
        overlay:SetScript("OnUpdate", nil)
        marker:Hide()
        for _, row in ipairs(list.rows) do row:SetAlpha(1) end
    end
    list.cancelReorder = stopDrag
    list:HookScript("OnHide", stopDrag)
    for _, row in ipairs(list.rows) do
        row:RegisterForDrag("LeftButton")
        row:HookScript("OnMouseDown", function(self) self.didReorderDrag = nil end)
        local click = row:GetScript("OnClick")
        row:SetScript("OnClick", function(self, ...)
            if not self.didReorderDrag and not drag then click(self, ...) end
        end)
        row:SetScript("OnDragStart", function(self, button)
            if button ~= "LeftButton" then return end
            self.didReorderDrag = true
            if drag or not self.draggable or not self.item then return end
            local id, group = keyFor(self.item)
            if not id then return end
            if list.scrollToOffset then list:scrollToOffset(list:scrollPosition(), false) end
            drag = { id = id, group = group, button = self, elapsed = 0 }
            list.dragID = id
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            self:SetAlpha(.48)
            updateDrag()
            overlay:SetScript("OnUpdate", updateDrag)
        end)
        row:SetScript("OnDragStop", function(self)
            if not drag or drag.button ~= self then return end
            updateDrag()
            local result = drag
            stopDrag()
            if result.anchor then move(result.id, result.anchor, result.after) end
        end)
    end
end
