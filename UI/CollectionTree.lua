local addonName, atlas = ...
local ui, L = atlas.ui, atlas.L
local width, columns, perLine = 1040, 4, 5
local listInset, listTop, rowStep, visibleRows = 16, 62, 42, 13
local footerHeight = 18
local height = listTop + rowStep * visibleRows + footerHeight
local rowWidth, rowHeight = width - 2 * listInset - 8, rowStep - 4
local columnInset, columnGap, barX, barWidth = 10, 20, 422, 192
local columnWidth = (rowWidth - 2 * columnInset - (columns - 1) * columnGap) / columns
local columnStep = columnWidth + columnGap
local media = "Interface\\AddOns\\PawAtlas\\Media\\"
local overlay, offsetX, offsetY
local sectionIcons = { Ready = 0, PvP = 1, Professions = 2, Racial = 3, Events = 4, Shop = 5,
    Unavailable = 6, Other = 7, Collections = 10, Unknown = 11, Remix = 12 }
local treeTitle = L("SETTINGS_COLLECTION_TREE")
local reputationLabel = L("UI_TREE_REPUTATIONS")
local reputationKey = atlas.searchKey(reputationLabel)

local function treeText(parent, x, y, w, h, size, value, color)
    return ui.text(parent, x, y, w, h, size, value, color, nil, true)
end

function atlas.effectiveTreeWindowScale()
    local screenWidth, screenHeight = UIParent:GetSize()
    local scale = atlas.treeWindowScale() / 100
    if screenWidth <= 24 or screenHeight <= 24 then return scale end
    return math.min(scale, (screenWidth - 24) / width, (screenHeight - 24) / height)
end

local function progressText(item)
    if item.owned == item.total then return item.owned .. " / " .. item.total end
    return item.owned .. " |cff9aa8ad/ " .. item.total .. "|r"
end

local function showProgress(target)
    local item = target.progressItem
    if not item then return end
    local percent = ("%.1f"):format(item.total > 0 and item.owned / item.total * 100 or 0)
    if atlas.getLocale() == "ruRU" then percent = percent:gsub("%.", ",") end
    ui.setTooltipOwner(target)
    ui.tooltipTitle(L("UI_TREE_PROGRESS"), unpack(ui.gold))
    GameTooltip:AddDoubleLine(L("UI_ITEMS_COLLECTED"), L("UI_TREE_PROGRESS_VALUE", item.owned, item.total, percent),
        ui.mint[1], ui.mint[2], ui.mint[3], unpack(ui.paper))
    GameTooltip:AddDoubleLine(L("UI_TREE_REMAINING"), tostring(item.total - item.owned),
        ui.paper[1], ui.paper[2], ui.paper[3], unpack(ui.gold))
    if target.filtered ~= nil then
        ui.tooltipLine(" ")
        GameTooltip:AddDoubleLine(L("UI_TREE_FILTERED"), tostring(target.filtered),
            ui.muted[1], ui.muted[2], ui.muted[3], unpack(ui.paper))
    end
    ui.showTooltip(target)
end

local function progressTarget(count, list, opensSection)
    local target = ui.textTarget(count)
    target:ClearAllPoints()
    target:SetPoint("RIGHT", count, "RIGHT")
    target:EnableMouseWheel(true)
    target:SetScript("OnMouseWheel", list:GetScript("OnMouseWheel"))
    local function hide(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    target:SetScript("OnEnter", showProgress)
    target:SetScript("OnLeave", hide)
    target:SetScript("OnHide", hide)
    if target.SetPropagateMouseMotion then target:SetPropagateMouseMotion(true) end
    if opensSection then
        target:SetScript("OnClick", function(self) list:onClick(self.progressItem) end)
    else
        target:RegisterForClicks()
        target:SetMouseClickEnabled(false)
    end
    function target:bind(item, filtered)
        self.progressItem, self.filtered = item, filtered
        self:updateBounds(item ~= nil)
    end
    return target
end

-- The two Remix events each occupy half of the same four-column grid.
local function addGroups(rows, groups, span)
    local nextLine, reputationStart = {}, false
    for col = 1, columns, span do nextLine[col] = #rows + 1 end
    for _, group in ipairs(groups) do
        atlas.sortTreeGroup(group)
        if group.reputation and not reputationStart then
            reputationStart = true
            rows[#rows + 1] = { reputationTitle = true }
            for col = 1, columns, span do nextLine[col] = #rows + 1 end
        end
        local col = 1
        for i = 1 + span, columns, span do
            if nextLine[i] < nextLine[col] then col = i end
        end
        local first = nextLine[col]
        for line = 0, math.ceil(#group.mounts / (perLine * span)) do
            local index = first + line
            rows[index] = rows[index] or {}
            rows[index][col] = { group = group, line = line, span = span }
            nextLine[col] = index + 1
        end
    end
end

local function matchingGroups(expansion, query, missing)
    local matchAll = query.key == "" or atlas.matchesSearch(expansion.searchKey, query)
    if matchAll and (not missing or expansion.key == "Ready") then return expansion.groups end
    local groups = {}
    for _, source in ipairs(expansion.groups) do
        local group = { name = source.name, mounts = {}, total = source.total, owned = source.owned,
            reputation = source.reputation, section = source.section, sorted = source.sorted }
        local matchGroup = matchAll or atlas.matchesSearch(source.searchKey, query)
            or source.reputation and atlas.matchesSearch(reputationKey, query)
        for _, mount in ipairs(source.mounts) do
            if not missing or mount.collected == false then
                -- A journal update may remove the entry before the queued refresh runs.
                local entry = not matchGroup and atlas.mountByID(mount.id)
                if matchGroup or entry and atlas.matchesMountSearch(entry, query)
                    or mount.vendorKey and atlas.matchesSearch(mount.vendorKey, query) then
                    group.mounts[#group.mounts + 1] = mount
                end
            end
        end
        if #group.mounts > 0 then groups[#groups + 1] = group end
    end
    return groups
end

local makeMount
local function makeExpansion(row, list)
    local header = CreateFrame("Frame", nil, row)
    header:SetAllPoints()
    local shade = ui.fill(header, 0, 0, rowWidth, rowHeight, { 1, 1, 1 })
    shade:SetGradient("HORIZONTAL", CreateColor(.13, .215, .26), CreateColor(.075, .14, .18))
    local stripe = ui.fill(header, 0, 0, 2, rowHeight, ui.gold)
    local arrow = ui.dropdownArrow(header, 12, (rowHeight - 16) / 2, 16)
    local logo = ui.place(header:CreateTexture(nil, "ARTWORK"), header, 41, (rowHeight - 34) / 2, 68, 34)
    local icon = ui.treeSectionIcon(header, 32)
    icon:SetPoint("CENTER", header, "LEFT", 75, 0)
    local name = treeText(header, 124, 0, barX - 136, rowHeight, 17, "")
    name:SetMaxLines(1)
    name:SetWordWrap(false)
    -- Keep both edges one pixel wide, independent of the catalog's decorative counter.
    local track = ui.place(CreateFrame("Frame", nil, header), header, barX, (rowHeight - 6) / 2, barWidth + 2, 6)
    ui.fill(track, 0, 0, barWidth + 2, 6, { .055, .09, .11 })
    ui.fill(track, 1, 1, barWidth, 4, { .22, .30, .33 }):SetDrawLayer("BORDER")
    local fill = ui.fill(track, 1, 1, barWidth, 4, { 1, 1, 1 })
    fill:SetDrawLayer("ARTWORK")
    local count = treeText(header, rowWidth - 141, 0, 101, rowHeight, 16, "", ui.gold)
    count:SetJustifyH("RIGHT")
    local progress = progressTarget(count, list, true)
    local status = treeText(header, rowWidth - 124, 0, 111, rowHeight, 14, "", ui.gold)
    status:SetJustifyH("RIGHT")
    status:SetMaxLines(1)
    local previews = {}
    local check = ui.check(header, rowWidth - 32, (rowHeight - 22) / 2)
    local completionLight
    function header:bind(item)
        local exp = item.expansion
        stripe:SetShown(item.open)
        arrow:SetShown(item.total > 0)
        arrow:SetUp(item.open)
        local ready = exp.key == "Ready"
        name:SetWidth(ready and 304 or barX - 136)
        name:SetText(exp.name)
        logo:SetShown(exp.logo ~= nil)
        if exp.logo then ui.setFilteredTexture(logo, media .. "Expansions\\" .. exp.logo .. ".tga") end
        local animate = ready and item.total > 0 and not ui.reduceMotion
        icon:bind(sectionIcons[exp.key], animate, name)
        if not animate then name:SetTextColor(unpack((ready or item.open) and ui.gold or ui.paper)) end
        -- Ready is a shortcut to offers already counted in the regular sections.
        track:SetShown(not ready)
        fill:SetShown(item.owned > 0)
        if item.owned > 0 then
            local fraction = item.owned / item.total
            fill:SetWidth(math.max(1, math.floor(barWidth * fraction + .5)))
            fill:SetColorTexture(unpack(ui.probabilityColor(fraction)))
        end
        count:ClearAllPoints()
        count:SetPoint("TOPLEFT", header, "TOPLEFT", ready and rowWidth - 141 or barX + barWidth + 1, 0)
        count:SetText(ready and tostring(item.total) or progressText(item))
        progress:bind(not ready and item or nil, item.filtered)
        local complete = not ready and item.total > 0 and item.owned == item.total
        if complete and not completionLight then completionLight = ui.treeCompletionLight(track, barWidth) end
        if completionLight then completionLight:SetShown(complete) end
        local offers = not ready and not complete and item.offers
        local available = offers and #offers or 0
        check:SetShown(complete)
        status:SetShown(complete or available > 0)
        if complete then
            status:SetWidth(84)
            status:SetText(L("UI_TREE_COMPLETE"))
        elseif available > 0 then
            status:SetWidth(111)
            status:SetText(L("UI_TREE_AVAILABLE", available))
        end
        -- Right-align up to three offers. Clear old bindings when a row is recycled.
        local visible = math.min(3, available)
        for slot = 1, 3 do
            local index = slot - 3 + visible
            local offer = index > 0 and offers[index] or nil
            if offer and not previews[slot] then previews[slot] = makeMount(header, slot, list, true) end
            if previews[slot] then previews[slot]:bind(offer) end
        end
    end
    return header
end

-- Event-only mounts use the anniversary route, including while calendar data loads.
local function planTarget(item)
    local mount = atlas.mountByID(item.id)
    if not mount or mount.spell ~= item.spell then return end
    local event = atlas.anniversaryRoutes[item.id]
    if event and event.eventOnly and event.spell == item.spell then
        return atlas.planTargetMount(item.id, "anniversary", mount)
    end
    return mount
end

local function openPlanMenu(button)
    local item, plan = button.item, atlas.activePlanID()
    local function currentTarget()
        -- A faction or price refresh can replace the row without changing its mount.
        local bound = button.item
        if not button:IsVisible() or not bound or bound.id ~= item.id or bound.spell ~= item.spell
            or bound.collected ~= false or atlas.activePlanID() ~= plan
            or not atlas.collection or atlas.collection.byID[item.id] ~= false then return end
        local _, spell, _, _, _, _, _, _, _, _, owned = C_MountJournal.GetMountInfoByID(item.id)
        if issecretvalue and (issecretvalue(spell) or issecretvalue(owned)) then return end
        if spell == item.spell and owned == false then return planTarget(bound) end
    end
    local target = currentTarget()
    if not target then return end
    local included = atlas.isPlanned(target, plan)
    MenuUtil.CreateContextMenu(button, function(_, menu)
        local action = menu:CreateButton(L(included and "UI_REMOVE_FROM_PLAN_BUTTON" or "UI_ADD_TO_PLAN"), function()
            local current = currentTarget()
            if not current or atlas.isPlanned(current, plan) ~= included then return end
            atlas.togglePlan(current, plan)
            atlas.refreshDetails()
        end)
        action:SetEnabled(included or atlas.canAddMountToPlan(target))
    end)
end

local function hasJournalText(value)
    return not (issecretvalue and issecretvalue(value)) and type(value) == "string" and value ~= ""
end

local function showMountActions(owner, mount)
    if atlas.mountByID(mount.id) then
        ui.tooltipLine(" ")
        ui.tooltipLine(L("UI_OPEN_CARD_HINT"), unpack(ui.muted))
        if (mount.collected and ui.mountFavorite(mount.id) ~= nil)
            or (mount.collected == false and planTarget(mount)) then
            ui.tooltipLine(L("UI_ACTIONS_HINT"), unpack(ui.muted))
        end
    end
    ui.showTooltip(owner)
end

local mountHover, rebuildHooked
local function primaryInfo(tooltip)
    if not tooltip.GetPrimaryTooltipInfo then return end
    local info = tooltip:GetPrimaryTooltipInfo()
    if not (issecretvalue and issecretvalue(info)) then return info end
end

local function hideMountTooltip(owner)
    if mountHover and mountHover.owner == owner then mountHover = nil end
    if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end

-- TOOLTIP_DATA_UPDATE rebuilds the native lines from the same primary info.
-- Compare its identity only. A recycled row or a price link may own a different tip.
local function afterMountRebuild(tooltip)
    local hover = mountHover
    if not hover or tooltip ~= GameTooltip then return end
    local owner = hover.owner
    if owner.item ~= hover.mount or owner.activePriceLink or not owner:IsVisible()
        or ui.tooltipOwnerIn(owner) ~= owner or primaryInfo(tooltip) ~= hover.info
        or tooltip:NumLines() == 0 then return end
    showMountActions(owner, hover.mount)
end

local function showMountTooltip(owner, mount)
    mountHover = nil
    local spell = mount.spell
    if GameTooltip.SetMountBySpellID and not (issecretvalue and issecretvalue(spell))
        and type(spell) == "number" and spell > 0 then
        ui.setTooltipOwner(owner)
        GameTooltip:ClearLines()
        local ok, shown = pcall(GameTooltip.SetMountBySpellID, GameTooltip, spell)
        if ok and shown ~= false and GameTooltip:NumLines() > 0 then
            local info = primaryInfo(GameTooltip)
            if info and GameTooltip.RebuildFromTooltipInfo then
                if not rebuildHooked then
                    hooksecurefunc(GameTooltip, "RebuildFromTooltipInfo", afterMountRebuild)
                    rebuildHooked = true
                end
                mountHover = { owner = owner, mount = mount, info = info }
            end
            showMountActions(owner, mount)
            return
        end
    end

    -- The native setter can hide the tooltip if there is no data for this spell.
    local name = C_MountJournal.GetMountInfoByID(mount.id)
    if not hasJournalText(name) then
        if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
        return
    end
    local _, description, source = C_MountJournal.GetMountInfoExtraByID(mount.id)
    ui.setTooltipOwner(owner)
    GameTooltip:SetText(name)
    if hasJournalText(source) then GameTooltip:AddLine(source, 1, 1, 1, true) end
    if hasJournalText(description) then GameTooltip:AddLine(description, 1, .82, 0, true) end
    showMountActions(owner, mount)
end

local function gridX(cell, index)
    local step = (cell:GetWidth() - 32 - 6) / (perLine * cell.span - 1)
    return 3 + math.floor((index - 1) * step + .5)
end

makeMount = function(parent, index, list, preview, offer)
    -- Leave room above grid icons for the favorite star on the corner.
    local size = preview and 26 or offer and 34 or 32
    local x = preview and rowWidth - 220 + (index - 1) * 30 or offer and 2 or gridX(parent, index)
    local button = ui.place(CreateFrame("Button", nil, parent), parent, x, (rowHeight - size) / 2, size, size)
    button.atlasMountGuide = true -- Use the guide's screen-clamped tooltip placement on movable panels.
    local icon, rim = ui.squareIcon(button, 0, 0, size)
    icon:SetTexCoord(.07, .93, .07, .93)
    list.mountButtons[#list.mountButtons + 1] = button
    local star
    function button:updateMark()
        local item = self.item
        local favorite = item.collected and ui.mountFavorite(item.id)
        local target = item.collected == false and planTarget(item)
        local planned = target and atlas.isPlanned(target, atlas.activePlanID())
        if favorite and not star then
            star = self:CreateTexture(nil, "OVERLAY")
            star:SetPoint("CENTER", rim, "TOPLEFT", 0, -1)
            star:SetAtlas("PetJournal-FavoritesIcon", false)
            star:SetSize(20, 20)
        end
        if star then star:SetShown(favorite == true) end
        if planned and not self.planMark then self.planMark = ui.treePlanMark(self, rim) end
        if self.planMark then self.planMark:SetShown(planned == true) end
    end
    local function restore(self)
        self.activePriceLink = nil
        hideMountTooltip(self)
        if not self.item then return end
        rim:SetColorTexture(unpack((preview or self.item.collected) and ui.gold or ui.rule))
        icon:SetAlpha((self.item.collected or self.item.price) and 1 or .62)
    end
    function button:bind(mount)
        self.item = mount
        if not mount then self:Hide(); return end
        icon:SetTexture(mount.icon or 134400)
        icon:SetDesaturated(not mount.collected and not mount.price)
        self:updateMark()
        restore(self)
        if self.price then
            self.name:SetText(ui.coloredMountName(atlas.mountByID(mount.id) or mount))
            self.vendor:SetText(mount.vendor)
            self.vendor:SetHeight(mount.requirement and 18 or 34)
            self.requirement:SetText(mount.requirement or "")
            self.price:SetText(mount.price)
            self:fitColumns()
        end
        self:Show()
    end
    button:SetScript("OnEnter", function(self)
        local mount = self.item
        if not mount then return end
        rim:SetColorTexture(1, .9, .55)
        icon:SetAlpha(1)
        showMountTooltip(self, mount)
    end)
    button:SetScript("OnLeave", restore)
    button:SetScript("OnHide", restore)
    button:EnableMouseWheel(true)
    button:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", function(self, key)
        local item = self.item
        if not item then return end
        if key == "RightButton" then
            hideMountTooltip(self)
            if item.collected then ui.openMountMenu(self)
            elseif item.collected == false then openPlanMenu(self) end
        elseif key == "LeftButton" and atlas.openTreeMount(item.id, item.vendor) then overlay:Hide() end
    end)
    return button
end

local function makeOffer(row, list)
    local offer = makeMount(row, 1, list, false, true)
    offer:SetWidth(rowWidth - 4)
    ui.fill(offer, 34, 0, offer:GetWidth() - 34, 34, ui.panel)
    offer.name = treeText(offer, 45, 0, 302, 34, 14, "")
    offer.vendor = treeText(offer, 358, 0, 246, 34, 13, "", ui.paper)
    offer.requirement = treeText(offer, 358, 18, 246, 16, 12, "", ui.mint)
    offer.price = treeText(offer, 614, 0, 279, 34, 13, "", ui.gold)
    offer.price:SetJustifyH("RIGHT")
    offer.price:SetWordWrap(true)
    offer.price:SetMaxLines(2)
    function offer:fitColumns()
        -- Measure the rendered links, including currency icons. Keep the usual
        -- column starts unless a long name or requirement needs the free space.
        local available = self:GetWidth() - 45 - 11 - 11 - 10
        local name = math.ceil(self.name:GetUnboundedStringWidth()) + 2
        local seller = math.ceil(math.max(self.vendor:GetUnboundedStringWidth(), self.requirement:GetUnboundedStringWidth())) + 2
        local price = math.min(math.ceil(self.price:GetUnboundedStringWidth()) + 2, math.max(279, available - name - seller))
        local nameWidth = math.max(math.min(302, name), math.min(math.max(302, name), available - price - seller))
        local sellerWidth = available - nameWidth - price
        self.name:SetWidth(nameWidth)
        self.vendor:SetWidth(sellerWidth)
        self.requirement:SetWidth(sellerWidth)
        self.price:SetWidth(price)
        self.vendor:SetPoint("TOPLEFT", self.name, "TOPRIGHT", 11, 0)
        self.requirement:SetPoint("TOPLEFT", self.name, "TOPRIGHT", 11, -18)
        self.price:SetPoint("TOPLEFT", self.vendor, "TOPRIGHT", 10, 0)
    end
    offer:SetHyperlinksEnabled(true)
    offer:SetScript("OnHyperlinkEnter", function(self, link)
        local kind, id = link:match("^(%a+):(%d+)")
        if not id then return end
        mountHover = nil
        self.activePriceLink = link
        ui.setTooltipOwner(self)
        GameTooltip:ClearLines()
        if kind == "currency" then
            GameTooltip:SetCurrencyByID(tonumber(id))
        else
            GameTooltip:SetHyperlink(link)
        end
        ui.showTooltip(self)
    end)
    offer:SetScript("OnHyperlinkLeave", function(self)
        self.activePriceLink = nil
        if self.item and self:IsVisible() and self:IsMouseOver() then self:GetScript("OnEnter")(self)
        elseif GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    offer.name:SetMaxLines(1)
    offer.vendor:SetMaxLines(1)
    offer.requirement:SetMaxLines(1)
    return offer
end

-- Cache by group, not by recycled row. The count always ends at the right edge.
local function groupHeading(group, title, count, width)
    local path, size = title:GetFont()
    local layout = group.headingLayout
    if layout and layout.path == path and layout.size == size and layout.width == width then return layout end
    local reserved = math.ceil(count:GetUnboundedStringWidth()) + 1
    local room = width - reserved - 8
    layout = { path = path, size = size, width = width, countWidth = reserved,
        titleWidth = room, text = group.name, countHeight = rowHeight }
    title:SetWidth(room)
    title:SetText(group.name)
    if title:IsTruncated() or title:GetStringHeight() > rowHeight then
        -- If normal wrapping would need a third line, let the first use the
        -- full column. Only the second line shares space with the count.
        for split in group.name:gmatch("() ") do
            local second = group.name:sub(split + 1)
            title:SetText(second)
            if title:GetUnboundedStringWidth() <= width - reserved - 6 then
                local first = group.name:sub(1, split - 1)
                title:SetText(first)
                -- A wide custom font may need part of the gap on the first line.
                local extra = math.max(0, math.ceil(title:GetUnboundedStringWidth()) - width)
                if extra <= columnGap - 7 then
                    layout.text = first .. "\n" .. second
                    layout.titleWidth, layout.countHeight = width + extra, rowHeight / 2
                end
                break
            end
        end
    end
    group.headingLayout = layout
    return layout
end

local function makeColumn(row, column, list)
    local x = columnInset + (column - 1) * columnStep
    local cell = ui.place(CreateFrame("Frame", nil, row), row, x, 0, columnWidth, rowHeight)
    local heading = CreateFrame("Frame", nil, cell)
    heading:SetAllPoints()
    local title = treeText(heading, 0, -1, columnWidth, rowHeight, 14, "", ui.paper)
    title:SetWordWrap(true)
    title:SetMaxLines(2)
    local count = treeText(heading, 0, 0, 60, rowHeight, 12, "", ui.gold)
    count:ClearAllPoints()
    count:SetPoint("BOTTOMRIGHT", heading, "BOTTOMRIGHT", 0, 1)
    count:SetWordWrap(false)
    count:SetJustifyH("RIGHT")
    local progress = progressTarget(count, list)
    local rule = ui.fill(heading, 0, rowHeight - 1, columnWidth, 1, ui.rule)
    local icons = {}
    function cell:bind(part)
        self:SetShown(part ~= nil)
        if not part then return end
        if self.span ~= part.span then
            self.span = part.span
            local w = columnWidth + (part.span - 1) * columnStep
            self:SetWidth(w)
            rule:SetWidth(w)
            for i = 1, math.min(#icons, perLine * part.span) do
                icons[i]:SetPoint("TOPLEFT", self, "TOPLEFT", gridX(self, i), (32 - rowHeight) / 2)
            end
        end
        local group = part.group
        heading:SetShown(part.line == 0)
        if part.line == 0 then
            count:SetText(progressText(group))
            local layout = groupHeading(group, title, count, self:GetWidth())
            -- The last column has only the outer inset before the scroll rail.
            title:SetPoint("TOPLEFT", heading, "TOPLEFT", math.min(0, rowWidth - x - layout.titleWidth), 1)
            title:SetWidth(layout.titleWidth)
            title:SetText(layout.text)
            count:SetSize(layout.countWidth, layout.countHeight)
            progress:bind(group, list.filterActive and #group.mounts or nil)
            for _, button in ipairs(icons) do button:Hide() end
        else
            local capacity = perLine * part.span
            for i = 1, math.max(capacity, #icons) do
                local mount = i <= capacity and group.mounts[(part.line - 1) * capacity + i] or nil
                if mount and not icons[i] then icons[i] = makeMount(self, i, list) end
                if icons[i] then icons[i]:bind(mount) end
            end
        end
    end
    return cell
end

local function jumpBack(list, section)
    -- Visible headers and headers below the viewport must never scroll the tree down.
    if not section or not section.open or section.index > list.offset then section = list.items[1] end
    if not section then return end
    list.jumpKey = section.expansion.key
    list:scrollToOffset(section.index - 1, not ui.reduceMotion)
end

local function addBackToTop(list)
    local jump = ui.backToTopButton(list, footerHeight)
    jump:SetPoint("CENTER", list, "BOTTOM", -4, -footerHeight / 2)
    jump:SetScript("OnClick", function()
        -- A second click during the animation skips directly to the top.
        if list.jumpKey then jumpBack(list); return end
        local section = list.headers[list.lastOpened]
        if not section then
            -- Search can expand several sections without a manual selection.
            for _, header in pairs(list.headers) do
                if header.index <= list.offset + 1 and (not section or header.index > section.index) then
                    section = header
                end
            end
        end
        jumpBack(list, section)
    end)
    local previous = 0
    function list:onScroll(position)
        local target = self.headers[self.jumpKey]
        if not target or position <= target.index - 1 or position > previous then self.jumpKey = nil end
        previous = position
        jump:update(position)
    end
end

local function buttonHint(button, title)
    button:SetScript("OnEnter", function(self)
        ui.setTooltipOwner(self)
        ui.tooltipTitle(title)
        ui.showTooltip(self)
    end)
    local function hideHint(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    button:SetScript("OnLeave", hideHint)
    button:HookScript("OnHide", hideHint)
end

local function createTree()
    local anchor = CreateFrame("Frame", nil, MountAtlasWindow)
    anchor:SetAllPoints()
    local panel
    overlay, panel = ui.journalDialog(anchor, "PawAtlasCollectionTree", width, height, true, MountAtlasWindow:GetName())
    panel:SetMovable(true)
    panel:SetClampedToScreen(false)
    function atlas.fitTreeWindow()
        -- Only the panel has its own scale. The backdrop stays on the journal.
        local target = atlas.effectiveTreeWindowScale()
        local scale = target * UIParent:GetEffectiveScale() / overlay:GetEffectiveScale()
        if panel:GetScale() ~= scale then panel:SetScale(scale) end
        if offsetX then
            panel:ClearAllPoints()
            panel:SetPoint("CENTER", UIParent, "CENTER", offsetX / target, offsetY / target)
        end
    end
    atlas.fitTreeWindow()
    -- Let the search, checkbox and close button take input above the drag area.
    local handle = ui.place(CreateFrame("Frame", nil, panel), panel, 0, 0, width, 53)
    handle:EnableMouse(true)
    handle:RegisterForDrag("LeftButton")
    local releaseTicker
    function overlay.stopDrag()
        if not releaseTicker then return end
        releaseTicker:Cancel()
        releaseTicker = nil
        overlay:UnregisterEvent("GLOBAL_MOUSE_UP")
        panel:StopMovingOrSizing()
        -- Keep a dragged panel's center independent of both window scales.
        local x, y = panel:GetCenter()
        local cx, cy = UIParent:GetCenter()
        if x and y and cx and cy then
            local scale = panel:GetEffectiveScale() / UIParent:GetEffectiveScale()
            offsetX, offsetY = x * scale - cx, y * scale - cy
        end
    end
    handle:SetScript("OnDragStart", function()
        if releaseTicker then return end
        overlay:RegisterEvent("GLOBAL_MOUSE_UP")
        panel:StartMoving()
        -- Match the journal if the mouse is released outside the game.
        releaseTicker = C_Timer.NewTicker(.05, function()
            if not IsMouseButtonDown("LeftButton") then overlay.stopDrag() end
        end)
    end)
    handle:SetScript("OnDragStop", overlay.stopDrag)
    local button = atlas.collectionTreeButton
    local panelBook = ui.treeBook(panel, 40)
    panelBook:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, -7)
    treeText(panel, 65, 7, 293, 40, 22, treeTitle, ui.gold)
    ui.crossButton(handle, width - 46, 12, 30, 30, function() overlay:Hide() end, "UI_CLOSE", true, 28)
    ui.fill(panel, 16, 53, width - 32, 1, ui.rule)
    -- One shortcut plus all twelve expansions fit before the cross-expansion sections.
    local list = ui.scrollingList(panel, listInset, listTop, width - 2 * listInset, rowStep, visibleRows, true)
    list.mountButtons = {}
    local function updateMarks(collected)
        if not overlay:IsVisible() then return end
        for _, mountButton in ipairs(list.mountButtons) do
            local item = mountButton.item
            if item and item.collected == collected and mountButton:IsVisible() then
                mountButton:updateMark()
            end
        end
    end
    function atlas.refreshTreePlanMarks() updateMarks(false) end
    hooksecurefunc(atlas, "onMountFavoritesChanged", function() updateMarks(true) end)
    addBackToTop(list)
    local empty = treeText(panel, 20, (height - 36) / 2, width - 40, 36, 16,
        L("UI_TREE_NO_RESULTS"), ui.muted)
    empty:SetJustifyH("CENTER")
    local searchWidth, gap, filterSize = 265, 6, 20
    -- Center the field itself over the progress bars, including the track's one-pixel border.
    local searchX = listInset + barX + (barWidth + 2 - searchWidth) / 2
    local search = ui.place(CreateFrame("EditBox", "PawAtlasTreeSearch", handle), handle, searchX, 12, searchWidth, 29)
    search:SetAutoFocus(false)
    search.atlasTreeFont = true
    ui.setFont(search, 13)
    search:SetTextColor(unpack(ui.paper))
    search:SetTextInsets(29, 27, 0, 0)
    local rim = panel:CreateTexture(nil, "BACKGROUND")
    rim:SetAllPoints(search)
    rim:SetTexture(media .. "Controls\\PlannerButtons.tga")
    local loupe = ui.icon(search, 7, 6, 17, "Search")
    local hint = treeText(search, 29, 0, searchWidth - 60, 29, 13, L("UI_TREE_SEARCH"), ui.muted)
    local clear = ui.crossButton(search, searchWidth - 26, 0, 26, 29, function()
        search:SetText("")
        search:SetFocus()
    end, "SETTINGS_CLEAR", false, 15)
    local filter = CreateFrame("Button", nil, handle)
    filter:SetSize(filterSize, filterSize)
    filter:SetPoint("LEFT", search, "RIGHT", gap, 0)
    local paintMissing = ui.filterIndicator(filter)
    buttonHint(filter, L("UI_TREE_MISSING_ONLY"))

    local data, expanded, collapsed, missing = nil, {}, {}, false
    local snapshot, holidays, pending, results, query
    local function refreshData()
        local active = atlas.activeVendorHolidays()
        if data and snapshot == atlas.collection then
            local unchanged = true
            for id in pairs(active) do if not holidays[id] then unchanged = false; break end end
            for id in pairs(holidays) do if not active[id] then unchanged = false; break end end
            if unchanged then return false end
        end
        data = atlas.collectionTreeData()
        snapshot, holidays, results = atlas.collection, active, nil
        return true
    end
    local function cancelSearch()
        if not search.pending then return end
        search.pending:Cancel()
        search.pending = nil
    end
    local redraw
    local function searchChanged()
        if overlay:IsVisible() then
            results = nil
            redraw()
        end
    end
    redraw = function(reset)
        -- New names, collection data and font changes can arrive while typing.
        -- Leave the displayed query and its rows together until the next search.
        if search.pending then
            if not reset then return end
            cancelSearch()
        end
        local text = search:GetText()
        if not query or query.text ~= text then
            query, results = atlas.searchQuery(text), nil
        end
        if query.key ~= "" then atlas.setTreeSearchActive(query, searchChanged)
        else atlas.setTreeSearchActive(nil) end
        list.filterActive = query.key ~= "" or missing
        local rows, headers = {}, {}
        if reset or not results then
            results = {}
            for _, exp in ipairs(data) do results[exp] = matchingGroups(exp, query, missing) end
        end
        local visibleOffers = {}
        for _, exp in ipairs(data) do
            local groups = results[exp]
            local ready = exp.key == "Ready"
            if #groups > 0 or ready and query.key == "" then
                local open = query.key ~= "" and not collapsed[exp.key] or query.key == "" and expanded[exp.key]
                local section = { expansion = exp, open = open == true, total = exp.total, owned = exp.owned,
                    offers = visibleOffers[exp.key], index = #rows + 1 }
                headers[exp.key] = section
                rows[#rows + 1] = section
                if ready then
                    section.total = 0
                    for _, group in ipairs(groups) do
                        visibleOffers[group.section] = group.mounts
                        section.total = section.total + #group.mounts
                        if open then
                            for _, mount in ipairs(group.mounts) do rows[#rows + 1] = { offer = mount } end
                        end
                    end
                else
                    if list.filterActive then
                        section.filtered = 0
                        for _, group in ipairs(groups) do section.filtered = section.filtered + #group.mounts end
                    end
                    if open then addGroups(rows, groups, exp.key == "Remix" and 2 or 1) end
                end
            end
        end
        empty:SetShown(#rows == 0)
        local owner = ui.tooltipOwnerIn(overlay)
        local refreshProgress = owner and owner.progressItem
        local id = not reset and owner and owner.updateMark and owner.item and owner.item.id
        local link = id and owner.activePriceLink
        local moving = list.headers and list.headers[list.jumpKey]
        list.items, list.headers = rows, headers
        local last = headers[list.lastOpened]
        if reset or not last or not last.open then list.lastOpened = nil end
        if reset then
            list.jumpKey = nil
            list:resetScroll()
        elseif moving then
            local target = headers[list.jumpKey]
            if not target or target.index ~= moving.index then jumpBack(list, target) end
        end
        list:redraw()
        -- Rebinding hides recycled buttons even when the offer under the pointer did not move.
        if refreshProgress and owner.progressItem and owner:IsVisible() and owner:IsMouseOver() then
            showProgress(owner)
        elseif id and owner.item and owner.item.id == id and owner:IsVisible() and owner:IsMouseOver() then
            if link and owner.item.price and owner.item.price:find(link, 1, true) then
                owner:GetScript("OnHyperlinkEnter")(owner, link)
            else owner:GetScript("OnEnter")(owner) end
        end
    end
    function atlas.refreshTreeFonts()
        if overlay:IsVisible() then redraw() end
    end
    function list:onClick(item)
        if not item or not item.expansion or item.total == 0 then return end
        search:ClearFocus()
        local key = item.expansion.key
        if search.pending then
            redraw(true)
            item = self.headers[key]
            if not item or item.total == 0 then return end
        end
        if query.key == "" then expanded[key] = not item.open
        else collapsed[key] = item.open end
        if not item.open then self.lastOpened = key end
        if not item.open and item.index > self.offset + 6 then self.offset = item.index - 1 end
        redraw()
    end
    function list:render(row, item)
        local header = item.expansion ~= nil
        local clickable = header and item.total > 0
        -- Recycled grid rows still receive the wheel. Only section headers accept clicks.
        if clickable then row:RegisterForClicks("LeftButtonUp") else row:RegisterForClicks() end
        row:GetHighlightTexture():SetAlpha(clickable and 1 or 0)
        if header and not row.header then row.header = makeExpansion(row, list) end
        if row.header then row.header:SetShown(header) end
        if header then row.header:bind(item) end
        if item.reputationTitle and not row.reputations then
            local divider = CreateFrame("Frame", nil, row)
            divider:SetAllPoints()
            treeText(divider, 10, 0, 114, rowHeight, 16, reputationLabel, ui.gold)
            ui.fill(divider, 120, rowHeight / 2, rowWidth - 130, 1, ui.rule)
            row.reputations = divider
        end
        if row.reputations then row.reputations:SetShown(item.reputationTitle == true) end
        if item.offer and not row.offer then row.offer = makeOffer(row, list) end
        if row.offer then row.offer:bind(item.offer) end
        row.columns = row.columns or {}
        for i = 1, columns do
            if item[i] and not row.columns[i] then row.columns[i] = makeColumn(row, i, list) end
            if row.columns[i] then row.columns[i]:bind(item[i]) end
        end
    end
    local function updateField()
        local focused = search:HasFocus()
        local top = focused and 33 or 1
        rim:SetTexCoord(244 / 512, 498 / 512, top / 128, (top + 28) / 128)
        loupe:SetVertexColor(unpack(focused and ui.gold or ui.muted))
        hint:SetShown(not focused and search:GetText() == "")
        clear:SetShown(search:GetText() ~= "")
    end
    search:SetScript("OnEditFocusGained", updateField)
    search:SetScript("OnEditFocusLost", updateField)
    local function finishSearch(self)
        if self.pending then redraw(true) end
        self:ClearFocus()
    end
    search:SetScript("OnEnterPressed", finishSearch)
    search:SetScript("OnEscapePressed", finishSearch)
    search:SetScript("OnTextChanged", function(self, userInput)
        updateField()
        collapsed = {}
        cancelSearch()
        local text = self:GetText()
        if not userInput or text == "" or text:find("|H", 1, true) or not overlay:IsVisible() then
            redraw(true)
            return
        end
        self.pending = C_Timer.NewTimer(.1, function()
            self.pending = nil
            if overlay:IsVisible() then redraw(true) end
        end)
    end)
    filter:SetScript("OnClick", function()
        search:ClearFocus()
        missing = not missing
        paintMissing(missing)
        redraw(true)
    end)
    overlay:HookScript("OnShow", function()
        atlas.fitTreeWindow()
        if MountAtlasSearch:HasFocus() then MountAtlasSearch:ClearFocus() end
        if PawAtlasSettingsSearch and PawAtlasSettingsSearch:HasFocus() then PawAtlasSettingsSearch:ClearFocus() end
        button.book:play()
        panelBook:play()
    end)
    overlay:HookScript("OnHide", function()
        cancelSearch()
        atlas.setTreeSearchActive(nil)
        button.book:stop()
        overlay.stopDrag()
        search:ClearFocus()
        ui.hideTooltipIn(overlay)
    end)
    -- Journal scans publish a new collection. The calendar finishes asynchronously.
    -- Coalesce notifications and keep search, expanded sections and scroll position.
    local function queueRefresh()
        if pending or not overlay:IsVisible() then return end
        pending = true
        C_Timer.After(0, function()
            pending = nil
            if overlay:IsVisible() and refreshData() then redraw() end
        end)
    end
    hooksecurefunc(atlas, "onJournalChanged", queueRefresh)
    hooksecurefunc(atlas, "refreshActiveAtlasEvents", queueRefresh)
    for _, event in ipairs({ "UPDATE_FACTION", "MAJOR_FACTION_RENOWN_LEVEL_CHANGED",
        "MAJOR_FACTION_UNLOCKED", "ACHIEVEMENT_EARNED", "RECEIVED_ACHIEVEMENT_LIST",
        "PLAYER_ENTERING_WORLD", "PLAYER_GUILD_UPDATE",
        "MERCHANT_SHOW", "MERCHANT_UPDATE", "MERCHANT_CLOSED", "MERCHANT_FILTER_ITEM_UPDATE",
        "ITEM_DATA_LOAD_RESULT" }) do
        overlay:RegisterEvent(event)
    end
    overlay:SetScript("OnEvent", function(_, event, id, success)
        if event == "GLOBAL_MOUSE_UP" then
            if id == "LeftButton" then overlay.stopDrag() end
            return
        end
        if event == "ITEM_DATA_LOAD_RESULT" then
            if issecretvalue and (issecretvalue(id) or issecretvalue(success)) then return end
            local pendingItems = data and data[1].pendingItems
            if not (success and pendingItems and pendingItems[id]) then return end
        end
        snapshot = nil
        queueRefresh()
    end)
    function overlay:refresh()
        if not atlas.collection then atlas.ensureJournal() end
        refreshData()
        expanded, collapsed, missing = {}, {}, false
        paintMissing(false)
        if search:GetText() ~= "" then
            search:SetText("") -- OnTextChanged resets the scroll position and redraws.
        else
            updateField()
            redraw(true)
        end
    end
end

function atlas.resetTreeWindowPosition()
    if overlay then overlay.stopDrag() end
    offsetX, offsetY = 0, 0
    if atlas.fitTreeWindow then atlas.fitTreeWindow() end
end

function atlas.toggleCollectionTree()
    if not atlas.collectionTreeButton:IsVisible() then return end
    if not overlay then createTree() end
    if overlay:IsShown() then overlay:Hide(); return end
    overlay:refresh()
    overlay:Show()
end

-- The settings tab and tree are both hidden for shared collections.
function atlas.createCollectionTreeButton(settingsTab)
    local button = CreateFrame("Button", nil, settingsTab)
    atlas.collectionTreeButton = button
    -- Copy each existing preference only once, before the journal can be customized.
    button:RegisterEvent("ADDON_LOADED")
    button:SetScript("OnEvent", function(self, _, name)
        if name ~= addonName then return end
        self:UnregisterEvent("ADDON_LOADED")
        if type(MountAtlasDB) ~= "table" then MountAtlasDB = {} end
        local db = MountAtlasDB
        if db.treeFont == nil then db.treeFont = type(db.font) == "string" and db.font or ui.fonts[1].id end
        if db.treeFontScale == nil then db.treeFontScale = ui.selectedFontScale() end
        local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
        if type(settings) ~= "table" or settings.treeWindowScale == nil then atlas.setTreeWindowScale(atlas.windowScale()) end
    end)
    button:SetSize(46, 46)
    button.book = ui.treeBook(button, 46)
    button.book:SetPoint("CENTER")
    buttonHint(button, treeTitle)
    button:HookScript("OnHide", function()
        if overlay then overlay:Hide() end
    end)
    button:SetScript("OnClick", function()
        GameTooltip:Hide()
        atlas.toggleCollectionTree()
    end)
end
