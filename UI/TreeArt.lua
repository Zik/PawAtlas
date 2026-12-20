local _, atlas = ...
local ui = atlas.ui

function ui.treeBook(parent, size)
    local book = CreateFrame("Frame", nil, parent)
    book:SetSize(size, size)
    local cover = ui.icon(book, 0, 0, size, "TreeBook")
    cover:SetDrawLayer("ARTWORK", 1)
    local pages = ui.icon(book, 0, 0, size, "TreePages")
    pages:SetDrawLayer("ARTWORK", 2)
    pages:Hide()
    if parent:IsObjectType("Button") then
        book:SetFrameLevel(parent:GetFrameLevel())
        cover:SetAlpha(.9)
        pages:SetAlpha(.9)
        local glow = parent:CreateTexture(nil, "HIGHLIGHT")
        glow:SetAllPoints(book)
        ui.setIcon(glow, "TreeBook")
        parent:SetHighlightTexture(glow, "ADD")
        glow:SetAlpha(.28)
    end

    -- Both leaves share one 8x8 sheet. Keep the crease stationary at either icon size.
    local previous
    local function draw(_, time)
        if time == 1 or ui.reduceMotion then book:stop(); return end
        local index = math.floor(time * 63 + .5)
        if index == previous then return end
        previous = index
        local x, y = index % 8, math.floor(index / 8)
        pages:SetTexCoord(x / 8, (x + 1) / 8, y / 8, (y + 1) / 8)
    end
    function book:stop()
        ui.stopTransition(self)
        pages:Hide()
    end
    function book:play()
        if ui.reduceMotion or not self:IsVisible() then self:stop(); return end
        ui.transition(self, .98, draw)
        pages:Show()
    end
    book:SetScript("OnHide", book.stop)
    return book
end

function ui.treePlanMark(button, rim)
    local mark = CreateFrame("Frame", nil, button)
    mark:Hide()
    mark:SetPoint("CENTER", rim, "TOPLEFT", 5, -5)
    mark:SetSize(15, 15)
    mark:EnableMouse(false)
    local route = ui.icon(mark, 0, 0, 15, "Route")
    route:SetVertexColor(unpack(ui.gold))
    -- Vary the light on the same glyph. Its edges stay on the pixel grid.
    local glint = ui.icon(mark, 0, 0, 15, "Route")
    glint:SetDrawLayer("OVERLAY")
    glint:SetBlendMode("ADD")
    glint:SetVertexColor(1, .84, .48)
    local phase = 0
    local function pulse(self, elapsed)
        if ui.reduceMotion then
            glint:SetAlpha(0)
            self:SetScript("OnUpdate", nil)
            return
        end
        phase = (phase + elapsed * math.pi / 1.4) % (2 * math.pi)
        glint:SetAlpha(.58 * (.5 - .5 * math.cos(phase)) ^ 2)
    end
    mark:SetScript("OnShow", function(self)
        self:SetScript("OnUpdate", pulse)
        pulse(self, 0)
    end)
    mark:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    return mark
end

local function section(art, index)
    -- Each 64px cell occupies one sixteenth of the 1024px strip.
    art:SetTexCoord(index / 16, (index + 1) / 16, 0, 1)
end

-- Each shaft starts at the top edge of the gold strip. Uneven spacing keeps
-- adjacent completed rows from looking like a second set of progress ticks.
local shafts = {
    { 7, 6, 8 }, { 19, 9, 14 }, { 29, 4, 9 }, { 45, 7, 11 },
    { 63, 5, 8 }, { 74, 10, 15 }, { 85, 5, 10 }, { 103, 8, 12 },
    { 118, 5, 8 }, { 136, 8, 13 }, { 148, 4, 9 }, { 166, 9, 15 }, { 183, 6, 8 },
}

function ui.treeCompletionLight(track, width)
    local light = ui.place(CreateFrame("Frame", nil, track), track, 1, 1, width, 4)
    light:Hide()
    local function glow(w, h, x, y)
        local texture = light:CreateTexture(nil, "ARTWORK")
        ui.setIcon(texture, "SoftGlow")
        texture:SetBlendMode("ADD")
        texture:SetVertexColor(1, .7, .22)
        texture:SetSize(w, h)
        texture:SetPoint("BOTTOM", light, "TOPLEFT", x, y)
        return texture
    end
    local haze = glow(width + 16, 22, width / 2, -12)
    haze:SetTexCoord(.10, .90, 0, 1)
    local rays = {}
    for i, shape in ipairs(shafts) do
        local ray = glow(shape[2], shape[3], shape[1], -1)
        ray:SetTexCoord(0, 1, 0, .52)
        rays[i] = ray
    end
    local phase = 0
    local function draw(self, elapsed)
        phase = (phase + elapsed * math.pi / 2) % (2 * math.pi)
        haze:SetAlpha(.32 + .06 * math.sin(phase))
        for i, ray in ipairs(rays) do
            ray:SetAlpha(.44 + .24 * math.sin(phase - i * .55) + .13 * math.sin(phase * 2 + i * 2))
        end
        if ui.reduceMotion then self:SetScript("OnUpdate", nil) end
    end
    light:SetScript("OnShow", function(self)
        self:SetScript("OnUpdate", draw)
        draw(self, 0)
    end)
    light:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    return light
end

local function spark(icon, star, direction, size, time)
    local phase = time / (3.8 * .26)
    if phase <= 0 or phase >= 2 then star:Hide(); return end
    local fade = .5 - .5 * math.cos(phase * math.pi)
    local x = 10 + (phase < 1 and 4 * fade or 8 - 4 * fade)
    local y = 2 + (phase < 1 and 6 * fade or 13 - 7 * fade)
    local angle = (phase < 1 and 35 or -45) * (1 - fade)
    local edge = size * icon.unit * (.25 + .75 * fade)
    star:SetSize(edge, edge)
    star:SetPoint("CENTER", icon, "CENTER", direction * x * icon.unit, y * icon.unit)
    star:SetRotation(math.rad(angle))
    star:SetAlpha(fade)
    star:Show()
end

-- Draw a soft halo beneath the live label, keeping its current font and size.
local function titleGlow(icon, title)
    if not icon.glow then
        local glow = CreateFrame("Frame", nil, icon:GetParent())
        glow:SetFrameLevel(icon:GetParent():GetFrameLevel())
        glow.copies = {}
        for _, offset in ipairs({ { -1.5, 0 }, { 1.5, 0 }, { 0, -1.5 }, { 0, 1.5 } }) do
            local text = glow:CreateFontString(nil, "ARTWORK")
            text:SetPoint("TOPLEFT", glow, "TOPLEFT", offset[1], offset[2])
            text:SetPoint("BOTTOMRIGHT", glow, "BOTTOMRIGHT", offset[1], offset[2])
            text:SetJustifyH("LEFT")
            text:SetWordWrap(false)
            text:SetTextColor(244 / 255, 200 / 255, 100 / 255)
            glow.copies[#glow.copies + 1] = text
        end
        icon.glow = glow
    end
    icon.glow:SetAllPoints(title)
    for _, text in ipairs(icon.glow.copies) do
        text:SetFont(title:GetFont())
        text:SetText(title:GetText())
    end
    icon.glow:Show()
end

local function stopChest(icon)
    icon:SetScript("OnUpdate", nil)
    icon.left:Hide()
    icon.right:Hide()
    icon.gem:SetPoint("CENTER", icon, "CENTER", 0, 6 * icon.unit)
    if icon.glow then icon.glow:Hide() end
    if icon.title then icon.title:SetTextColor(unpack(ui.gold)) end
end

local function updateChest(icon, elapsed)
    if ui.reduceMotion then stopChest(icon); return end
    icon.time = (icon.time + elapsed) % 3.8
    local pulse = .5 - .5 * math.cos(icon.time * math.pi / 1.9)
    icon.gem:SetPoint("CENTER", icon, "CENTER", 0, (2.5 + 7 * pulse) * icon.unit)
    spark(icon, icon.left, -1, 9, icon.time)
    spark(icon, icon.right, 1, 11, icon.time - .85)
    if icon.title then
        icon.title:SetTextColor(1, (203 + 39 * pulse) / 255, (85 + 104 * pulse) / 255)
        icon.glow:SetAlpha(.09 * pulse)
    end
end

local function startChest(icon)
    if not icon.animate then return end
    icon.time = 0
    if icon.title then titleGlow(icon, icon.title) end
    icon:SetScript("OnUpdate", updateChest)
    updateChest(icon, 0)
end

local function addChest(icon)
    local function sprite(index, size, level)
        local art = icon:CreateTexture(nil, "ARTWORK", nil, level)
        art:SetSize(size * icon.unit, size * icon.unit)
        ui.setIcon(art, "TreeSections")
        section(art, index)
        return art
    end
    icon.gem = sprite(8, 24, 1)
    icon.left = sprite(9, 9, 2)
    icon.right = sprite(9, 11, 2)
    icon:SetScript("OnShow", startChest)
    icon:SetScript("OnHide", stopChest)
end

function ui.treeSectionIcon(parent, size)
    local icon = CreateFrame("Frame", nil, parent)
    icon:SetSize(size, size)
    icon.unit = size / 32
    local art = icon:CreateTexture(nil, "ARTWORK")
    ui.setIcon(art, "TreeSections")
    art:SetPoint("CENTER")
    icon:Hide()
    function icon:bind(index, animate, title)
        if index == 0 and not self.gem then addChest(self) end
        if self.gem then
            stopChest(self)
            self.gem:SetShown(index == 0)
        end
        self.animate = index == 0 and animate and not ui.reduceMotion
        self.title = self.animate and title or nil
        if index == nil then self:Hide(); return end
        -- REMIX uses the middle 20px of its cell as a wide expansion logo.
        local side = index == 12 and size * 2 or size
        art:SetSize(side, side)
        section(art, index)
        if self:IsVisible() then startChest(self) end
        self:Show()
    end
    return icon
end
