local _, atlas = ...
local ui = atlas.ui

function ui.bindCollectionCounter(badge, count, label)
    local function centeredTarget(text)
        local target = ui.textTarget(text)
        target:ClearAllPoints()
        target:SetPoint("CENTER", text, "CENTER")
        return target
    end
    local progress, share = centeredTarget(count), centeredTarget(label)
    local collection, showCharacterHidden, hiddenUnavailable
    local function onClick()
        if collection and IsShiftKeyDown() then atlas.shareCollectionLink() end
    end
    local function onEnter(self)
        if not collection then return end
        ui.setTooltipOwner(self)
        if self == share then
            ui.tooltipTitle(atlas.L("UI_SHARE_COLLECTION"), unpack(ui.gold))
        else
            ui.tooltipTitle(atlas.L("UI_TREE_PROGRESS"), unpack(ui.gold))
            local function line(key, value, color)
                GameTooltip:AddDoubleLine(atlas.L(key), tostring(value or "—"),
                    ui.paper[1], ui.paper[2], ui.paper[3], unpack(color))
            end
            line("UI_COLLECTION_WARBAND", collection.collected, ui.mint)
            line("UI_COLLECTION_CHARACTER", collection.characterCollected, ui.gold)
            if showCharacterHidden then line("UI_COLLECTION_HIDDEN", collection.hiddenCollected, ui.muted) end
            if hiddenUnavailable then line("UI_COLLECTION_UNAVAILABLE", hiddenUnavailable, ui.muted) end
        end
        ui.showTooltip(self)
        ui.journalShareHint:showFor(self)
    end
    local function hide(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        ui.journalShareHint:hideFor(self)
    end
    for _, target in ipairs({ progress, share }) do
        target:SetScript("OnClick", onClick)
        target:SetScript("OnEnter", onEnter)
        target:SetScript("OnLeave", hide)
        target:SetScript("OnHide", hide)
    end
    function badge:updateCollection(snapshot, characterOnly, shared, unavailableCount)
        collection = not shared and snapshot or nil
        showCharacterHidden, hiddenUnavailable = characterOnly, unavailableCount
        if shared then
            self:setProgress(not shared.status and shared.collected or nil, #atlas.mounts)
        elseif not collection then
            self:setProgress()
        else
            self:setProgress(characterOnly and collection.characterCollected or collection.collected,
                collection.total - (hiddenUnavailable or 0))
        end
        progress:updateBounds(collection ~= nil)
        share:updateBounds(collection ~= nil)
        if collection and GameTooltip:IsOwned(progress) and GameTooltip:IsShown() then onEnter(progress) end
    end
end

-- Horizontal coordinates in the 435 px before the collection counter.
-- Buttons are positioned by their centres so the animated art stays intact.
local layouts = {
    [1] = { title = 33, width = 178, calendar = 254, hunt = 320, tree = 386 },
    [2] = { title = 239, width = 188, calendar = 58, hunt = 119, tree = 180 },
    [3] = { title = 77, width = 191, calendar = 45, hunt = 304, tree = 371 },
    [4] = { title = 149, width = 193, calendar = 382, hunt = 44, tree = 102 },
    [5] = { title = 83, width = 178, calendar = 307, hunt = 382, tree = 49 },
    [6] = { title = 31, width = 176, calendar = 381, hunt = 241, tree = 311 },
    [7] = { title = 29, width = 164, calendar = 241, hunt = 313, tree = 385 },
}

function ui.journalHeader(frame, guide, counter, calendar, hunt, tree)
    local trim, used = {}, 0
    local function sprite(x, y, u, v, w, h)
        used = used + 1
        local texture = trim[used]
        if not texture then
            texture = frame:CreateTexture(nil, "BORDER")
            ui.setIcon(texture, "HeaderTrim")
            trim[used] = texture
        end
        texture:ClearAllPoints()
        ui.place(texture, frame, x, y, w, h)
        texture:SetTexCoord(u / 256, (u + w) / 256, v / 128, (v + h) / 128)
        texture:Show()
    end
    local function decorate(id)
        used = 0
        if id == 1 or id == 4 or id == 5 or id == 7 then
            local x = layouts[id].title + layouts[id].width + 6
            if id == 4 then x = 137 end
            sprite(x, 11, 201, 0, 1, 47)
            if id == 1 or id == 4 then sprite(x - 3, 31, 209, 0, 7, 7) end
            if id == 4 then sprite(354, 1, 58, 64, 56, 64) end
            if id == 5 then sprite(332, 30, 222, 0, 25, 11) end
        elseif id == 2 then
            sprite(22, 8, 0, 0, 194, 54)
        elseif id == 3 then
            sprite(277, 1, 0, 64, 54, 64)
            sprite(344, 1, 0, 64, 54, 64)
        elseif id == 6 then
            sprite(264, 30, 222, 0, 25, 11)
            sprite(334, 30, 222, 0, 25, 11)
            sprite(209, 3, 120, 64, 64, 64)
            sprite(279, 3, 184, 64, 64, 64)
            sprite(349, 3, 120, 64, 64, 64)
        end
        for i = used + 1, #trim do trim[i]:Hide() end
    end

    local function fitText(label, size, width)
        ui.setFont(label, size)
        local measured = label:GetUnboundedStringWidth()
        if measured > width then ui.setFont(label, math.max(8, size * width / measured)) end
    end

    local function position(button, x, top, caption)
        local width = button:GetWidth()
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", frame, "TOPLEFT", math.floor(x - width / 2 + .5), -top)
        if caption then
            if not button.headerLabel then
                local label = ui.text(button, (width - 72) / 2, 48, 72, 16, 12, caption, ui.gold)
                label:SetJustifyH("CENTER")
                label:SetWordWrap(false)
                button.headerLabel = label
            end
            button.headerLabel:Show()
            fitText(button.headerLabel, 12, 66)
            local side = (width - 72) / 2
            button:SetHitRectInsets(side, side, 0, button:GetHeight() - 64)
        else
            if button.headerLabel then button.headerLabel:Hide() end
            button:SetHitRectInsets(0, 0, 0, 0)
        end
    end

    guide.title:SetWordWrap(false)
    guide:SetWordWrap(false)
    return function(id)
        local layout = layouts[id]
        local left, width = layout and layout.title or 74, layout and layout.width or 325
        local align = id == 4 and "CENTER" or "LEFT"
        guide:ClearAllPoints()
        guide.title:ClearAllPoints()
        ui.place(guide, frame, left, 8, width, 16)
        ui.place(guide.title, frame, left, 24, width, 33)
        guide:SetJustifyH(align)
        guide.title:SetJustifyH(align)
        fitText(guide, 10, width)
        fitText(guide.title, 26, width)
        decorate(id)
        calendar:setCompactMarker(id == 6)
        if not layout then
            local right = (frame:GetWidth() - counter:GetWidth()) / 2
            local pair = hunt:GetWidth() + 8 + tree:GetWidth()
            local edge = left + math.max(guide:GetUnboundedStringWidth(), guide.title:GetUnboundedStringWidth())
            local start = math.min(right - pair, math.floor((edge + right - pair) / 2 + .5))
            position(calendar, 45.5, 15)
            position(hunt, start + hunt:GetWidth() / 2, 11)
            position(tree, start + pair - tree:GetWidth() / 2, 11)
        else
            local labels = id == 7
            local top = labels and 3 or id == 3 and 8 or 12
            position(calendar, layout.calendar, labels and 3 or id == 4 and 11 or 13, labels and "HEADER_CALENDAR")
            position(hunt, layout.hunt, top, labels and "HEADER_HUNT")
            position(tree, layout.tree, top, labels and "HEADER_TREE")
        end
    end
end
