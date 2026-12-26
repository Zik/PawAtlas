local _, atlas = ...
local ui, L = atlas.ui, atlas.L
local artwork = "Interface\\AddOns\\PawAtlas\\Media\\Brand\\EventCalendar.tga"

-- Both calendar buttons swing the same leaf around its binding.
function ui.calendarArtwork(button, size)
    local art = CreateFrame("Frame", nil, button)
    art:SetSize(size, size)
    art:SetPoint("CENTER")
    art:EnableMouse(false)
    local width, height = art:GetSize()
    local seam = height * .35
    local pageHeight = height - seam
    local leaf = art:CreateTexture(nil, "ARTWORK")
    leaf:SetTexture(artwork)
    leaf:SetTexCoord(0, 1, seam / height, 1)
    local rings = art:CreateTexture(nil, "OVERLAY")
    ui.place(rings, art, 0, 0, width, seam)
    rings:SetTexture(artwork)
    rings:SetTexCoord(0, 1, 0, seam / height)

    -- Keep the top of the leaf at the binding while its lower edge swings.
    local function pose(angle, lift)
        local h = pageHeight * (1 - .24 * lift)
        leaf:SetSize(width, h)
        leaf:SetPoint("CENTER", art, "TOP", h * .5 * math.sin(angle), -seam - h * .5 * math.cos(angle))
        leaf:SetRotation(angle)
        local shade = 1 - .12 * lift
        leaf:SetVertexColor(shade, shade, shade)
    end
    local elapsed = 0
    local function settle()
        art:SetScript("OnUpdate", nil)
        pose(0, 0)
    end
    local function animate(_, delta)
        elapsed = elapsed + delta
        local t = elapsed / .52
        if ui.reduceMotion or t >= 1 then settle(); return end
        local swing = math.sin(2 * math.pi * t) * (1 - t) ^ 2
        pose(.21 * swing, math.max(0, swing))
    end
    pose(0, 0)
    art:SetScript("OnHide", settle)
    function art:play()
        if ui.reduceMotion then settle(); return end
        elapsed = 0
        self:SetScript("OnUpdate", animate)
    end
    return art
end

local amber = { 1, .72, .24 }
local function timeLeft(seconds)
    local hours = math.floor(seconds / 3600)
    if hours >= 24 then return L("UI_EVENT_DAYS_HOURS", math.floor(hours / 24), hours % 24) end
    local minutes = math.floor(seconds / 60) % 60
    if hours > 0 then return L("UI_EVENT_HOURS_MINUTES", hours, minutes) end
    if minutes > 0 then return L("SOURCE_MINUTES_SHORT", minutes) end
    return L("UI_SECONDS_SHORT", math.ceil(seconds))
end

function ui.eventCalendar(parent, onClick)
    local calendar = ui.place(CreateFrame("Button", nil, parent), parent, 24, 15, 43, 43)
    local glow = calendar:CreateTexture(nil, "BACKGROUND")
    ui.place(glow, calendar, -5, -2, 53, 47)
    glow:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\SoftGlow.tga")
    glow:SetVertexColor(.94, .64, .22, .65)
    glow:Hide()
    local marker = ui.fill(calendar, 6, 43, 31, 2, ui.gold)
    marker:Hide()
    function calendar:setCompactMarker(compact)
        -- Leave the bevel visible inside the circular header frame.
        marker:ClearAllPoints()
        ui.place(marker, self, compact and 13 or 6, compact and 42 or 43, compact and 17 or 31, 2)
    end
    local art = ui.calendarArtwork(calendar, 43)
    art:SetAlpha(.9)
    calendar:RegisterForClicks("LeftButtonUp")
    local function tooltip(self)
        local names, ready, _, remaining = atlas.activeAtlasEvents()
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        ui.tooltipTitle(L("UI_ACTIVE_EVENTS"), 1, .80, .42)
        for _, name in ipairs(names) do
            local seconds = remaining[name]
            if seconds then
                GameTooltip:AddDoubleLine(ui.safeText(name), timeLeft(seconds), .94, .94, .89,
                    unpack(seconds < 86400 and amber or ui.mint))
            else
                ui.tooltipLine(name, .94, .94, .89)
            end
        end
        if #names == 0 then
            ui.tooltipLine(L(ready and "UI_NO_ACTIVE_EVENTS" or "UI_WAITING_FOR_EVENT_DATA"), .74, .77, .77)
        end
        ui.tooltipLine(L(self.active and "UI_CLEAR_EVENT_FILTER_HINT" or "UI_SHOW_EVENT_MOUNTS_HINT"), .68, .74, .77)
        GameTooltip:Show()
    end
    function calendar:setActive(active)
        self.active = active
        glow:SetShown(active)
        marker:SetShown(active)
    end
    function calendar:refreshTooltip()
        if GameTooltip:IsOwned(self) then tooltip(self) end
    end
    calendar:SetScript("OnEnter", function(self)
        art:SetAlpha(1)
        tooltip(self)
    end)
    calendar:SetScript("OnClick", function(self)
        onClick()
        art:play()
        self:refreshTooltip()
    end)
    local function hide(self)
        art:SetAlpha(.9)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    calendar:SetScript("OnLeave", hide)
    calendar:SetScript("OnHide", hide)
    return calendar
end
