local _, atlas = ...
local ui, L = atlas.ui, atlas.L
local labels = { attempt = "UI_ATTEMPT_USED", boss = "UI_BOSS_DEFEATED", available = "UI_AVAILABLE" }
local pointFactions = { ["Альянс"] = "Alliance", ["Орда"] = "Horde" }

function ui.completedPlanStatusColor(text)
    if text == L(labels.attempt) or text == L(labels.boss) then return ui.completedStatus end
end

function ui.planStatusLabel(state, mount)
    if state == "attempt" or state == "boss" then return labels[state] end
    local frequency = atlas.lootFrequency(mount)
    if frequency == "warfront" or frequency == "rotation" then
        if state == "available" then return labels.available end
        if state == "ineligible" then return "UI_UNAVAILABLE" end
        return "UI_NO_DATA"
    end
    if frequency == "daily" or frequency == "weekly" or mount.kind == "Босс"
        or mount.kind == "Рейд" or atlas.isBossLockoutSource(mount) then return labels.available end
    return "SOURCE_IN_PROGRESS"
end

function ui.planSourcePlace(mount, point, source)
    local place = point and point.place or mount.place
    local map = source and source.map or mount.planMap or atlas.sourceMapID(place, point, mount)
        or (not place or place == "") and point and point.map
    local english = point and point.englishPlace or not point and mount.englishPlace
    local name = atlas.eventSourcePlace(source, atlas.displayName) or atlas.sourcePlaceLabel(map, place, english, atlas.displayName)
    return name or "", map
end

-- Used only when there is no location. A descriptive label is not a map link.
function ui.planSourceLabel(mount)
    local primary = atlas.classifyMountSource(mount)
    if primary.state == "historical" then return L("UI_UNAVAILABLE") end
    local function achievement(route)
        return route.key == "achievement" and route.state == "current" and not route.requirement
    end
    if achievement(primary) then return L("UI_ACHIEVEMENT") end
    local grant = atlas.extraDirectGrantSource(mount)
    if grant and achievement(atlas.classifyMountSource(mount, grant)) then return L("UI_ACHIEVEMENT") end
    for _, step in ipairs(mount.achievementSteps or {}) do
        if not step.purchase then return L("UI_ACHIEVEMENT") end
    end

    local choice = { classification = primary }
    if primary.subtype == "Торговец" and (atlas.journalVendorRoutes[mount.id]
        or mount.reviewedVendorOffer and mount.reviewedVendorOffer.waypointRoute) then
        local vendors = atlas.vendorSources(mount)
        if vendors and #vendors == 1 then choice.vendor = vendors[1] end
    end
    local key = atlas.sourceWindowKey(mount, choice)
    local activity = key == "ritualSite" and ui.ritualSites[atlas.sourceWindows[mount.id].entrance]
        or ui.rotationTitles[key]
    if activity then return L(activity) end
    local label = ui.sourceAppearance(primary)
    return L(label == "UI_QUEST" and "SOURCE_QUEST_LABEL" or label)
end

local function complete(state) return state == "attempt" or state == "boss" end
local located = atlas.hasSourceCoordinates

function ui.planWaypointReason(hasPoints, progress)
    if not atlas.hasTomTomWaypoints() then return atlas.bulkWaypointUnavailableText() end
    if hasPoints then return end
    if progress and progress.totalAttempts > 0 and progress.completedAttempts == progress.totalAttempts then
        return L("UI_ALL_ATTEMPTS_USED"), L("UI_NO_FARM_LOCATIONS_LEFT")
    end
    return L("UI_NO_CHARACTER_COORDINATES")
end

local function indexProgress(mount, guid)
    local progress = atlas.planOpportunityProgress(mount, guid)
    local byKey = {}
    for _, entry in ipairs(progress and progress.entries or {}) do byKey[entry.key] = entry.state end
    return byKey, progress
end

-- A row is a named source, not a coordinate or an extra loot opportunity.
-- Shared locks keep one key even when several NPCs can supply the same reward.
local function sources(mount, groups, points)
    local rows, bySource, byNPC, covered = {}, {}, {}, {}
    for _, entry in ipairs(groups) do
        for _, npc in ipairs(entry.npcs) do byNPC[npc] = entry.key end
    end
    for _, point in ipairs(points) do
        local key = byNPC[point.npc] or (not point.npc and #groups == 1 and groups[1].key or nil)
        -- Verified aliases can share a lock and a source name. Keep faction
        -- alternatives with different names separate, not duplicate aliases.
        local identity = point.npc and key and point.boss
            and key .. ":" .. tostring(point.map) .. ":" .. atlas.searchKey(point.boss)
            or point.npc and "npc:" .. point.npc .. ":" .. tostring(point.map)
            or tostring(point.map) .. ":" .. atlas.searchKey(point.boss or "")
        local row = bySource[identity]
        if not row then
            row = { identity = identity, key = key, point = point, points = {},
                name = point.boss or mount.boss }
            rows[#rows + 1], bySource[identity] = row, row
        elseif not located(row.point) and located(point) then row.point = point end
        row.points[#row.points + 1] = point
        if key then covered[key] = true end
    end
    for _, entry in ipairs(groups) do
        local navigable = #entry.npcs == 0
        for _, npc in ipairs(entry.npcs) do
            if not atlas.sourceNavigationAllowed or atlas.sourceNavigationAllowed(mount, npc) then navigable = true end
        end
        if not covered[entry.key] and navigable then
            rows[#rows + 1] = { identity = entry.key, key = entry.key,
                name = #groups == 1 and mount.boss or L("UI_NO_DATA") }
        end
    end
    local counts = {}
    for _, row in ipairs(rows) do
        if row.key then counts[row.key] = (counts[row.key] or 0) + 1 end
    end
    for _, row in ipairs(rows) do row.shared = row.key and counts[row.key] > 1 or false end
    return rows
end

function atlas.makePlannerSources(parent)
    local overlay, panel = ui.journalDialog(parent, "MountAtlasPlannerSources", 872, 426, true)
    local title = ui.text(panel, 20, 12, 778, 28, 21, "", ui.gold)
    title.atlasGameText = true
    title:SetMaxLines(1)
    local sharedHint = ui.text(panel, 20, 42, 820, 20, 12, "UI_SHARED_ATTEMPT_HINT", ui.muted)
    ui.crossButton(panel, 826, 12, 30, 30, function() overlay:Hide() end, "UI_CLOSE")
    local body = CreateFrame("Frame", nil, panel)
    body:SetPoint("BOTTOMLEFT")
    body:SetPoint("BOTTOMRIGHT")
    body:SetHeight(376)
    ui.fill(body, 20, 0, 832, 1, ui.rule):SetGradient("HORIZONTAL",
        CreateColor(.53, .43, .26, .85), CreateColor(.24, .31, .32, .40))
    ui.text(body, 25, 8, 530, 20, 12, "UI_RARES", ui.muted)
    local rosterTitle = ui.text(body, 594, 8, 254, 20, 12, "", ui.gold)
    rosterTitle.atlasGameText = true
    rosterTitle:SetMaxLines(1)
    local rowStep = 41
    local list = ui.scrollingList(body, 18, 32, 550, rowStep, 7)
    local roster = ui.scrollingList(body, 590, 32, 262, rowStep, 7)
    ui.fill(body, 579, 14, 1, 301, ui.rule)
    local footer = ui.text(body, 142, 336, 510, 23, 12, "", ui.muted)
    footer:SetMaxLines(1)
    overlay.list, overlay.roster = list, roster
    local mount, selectedGUID, current, characters, currentStates, snapshots, focused

    local function sourceName(item)
        local eventName = atlas.eventSourceBoss(item.eventSource)
        if eventName then return eventName end
        local point = item.point
        local fallback = point and atlas.fieldCaption(point.boss, point.englishBoss)
            or item.name == mount.boss and atlas.fieldCaption(mount.boss, mount.englishBoss) or item.name or mount.boss
        if fallback then fallback = atlas.displayName(fallback, "target") end
        local name
        if point then
            name = atlas.pointTargetLabel(point, fallback)
        elseif item.name == mount.boss then
            name = atlas.bossTargetLabel(mount) or atlas.sourceNpcLabel(atlas.sourceCreatureID(mount, mount), fallback)
        end
        return name or fallback or ""
    end

    local function stateFor(item, character)
        local states = snapshots[character.guid]
        return states and item.key and states[item.key] or "unknown"
    end
    local function currentState(item)
        return item.key and currentStates[item.key] or "unknown"
    end
    local function compatible(item, guid)
        return not item.point or atlas.sourceAvailableToCharacter(item.point.npc, guid) == true
    end
    local function navigable(point)
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        local requiredFaction = pointFactions[point.condition]
        return point.navigation ~= false and located(point) and atlas.sourceAvailableToCharacter(point.npc, current) == true
            and (not requiredFaction or requiredFaction == faction)
    end
    local function waypointPoints()
        local points = {}
        for _, item in ipairs(list.items) do
            if not complete(currentState(item)) then
                for _, point in ipairs(item.waypoints) do
                    points[#points + 1] = point
                end
            end
        end
        return points
    end
    local bulk = ui.action(body, 663, 331, 189, 32, "UI_SET_ALL_WAYPOINTS", "Place", function()
        overlay:refresh()
        if atlas.hasTomTomWaypoints() then
            footer:SetText(L("UI_WAYPOINTS_PLACED", atlas.addSourceWaypoints(waypointPoints(), mount)))
        end
    end)
    local disabledHover = CreateFrame("Frame", nil, body)
    disabledHover:SetAllPoints(bulk)
    disabledHover:SetFrameLevel(bulk:GetFrameLevel() + 1)
    disabledHover:EnableMouse(true)
    local waypointReason, waypointDetail
    local function showWaypointTooltip(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(L("UI_SET_ALL_WAYPOINTS"))
        if waypointReason then ui.tooltipLine(waypointReason, ui.paper[1], ui.paper[2], ui.paper[3], true) end
        if waypointDetail then ui.tooltipLine(waypointDetail, ui.muted[1], ui.muted[2], ui.muted[3], true) end
        GameTooltip:Show()
    end
    local function hideWaypointTooltip(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
    for _, region in ipairs({ bulk, disabledHover }) do
        region:HookScript("OnEnter", showWaypointTooltip)
        region:HookScript("OnLeave", hideWaypointTooltip)
        region:HookScript("OnHide", hideWaypointTooltip)
    end
    local page, pointList = 1, {}
    local drawPoint
    local pager = ui.pointPager(body, 18, 320, function(step)
        if #pointList < 2 then return end
        page = (page - 1 + step) % #pointList + 1
        footer:SetText("")
        drawPoint()
    end)
    local coords = ui.waypointButton(body, function(self, button)
        local source, point = focused and focused.identity, self.point
        if not point then return end
        overlay:refresh()
        if not focused or focused.identity ~= source or complete(currentState(focused)) or not self.point
            or self.point.map ~= point.map or self.point.x ~= point.x or self.point.y ~= point.y then return end
        local message = ui.waypointAction({ id = mount.id, spell = mount.spell }, self.point, self.points, button)
        if message then footer:SetText(message) end
    end, ui.tooltipRareLocation)
    coords:SetPoint("TOP", pager, "BOTTOM")
    function drawPoint()
        local point = pointList[page]
        pager:setPage(page, #pointList)
        pager:SetShown(point ~= nil)
        coords.point, coords.points = point, pointList
        coords:SetShown(point ~= nil)
        if point then
            coords:setCoordinates(("%.1f, %.1f"):format(point.x * 100, point.y * 100))
            coords:SetEnabled(not complete(currentState(focused)))
            if GameTooltip:IsOwned(coords) and coords:IsEnabled() then coords:refreshTooltip() end
        end
    end
    local function focus(item)
        if not focused or focused.identity ~= item.identity then page = 1 end
        focused = item
        pointList = item.waypoints
        if page > #pointList then page = 1 end
        drawPoint()
        rosterTitle:SetText(sourceName(item))
        for _, row in ipairs(list.rows) do row.selected:SetShown(row.item == item) end
        roster.items = {}
        for _, character in ipairs(characters) do
            if compatible(item, character.guid) then roster.items[#roster.items + 1] = character end
        end
        roster:redraw()
        if #pointList == 0 then
            footer:SetText(compatible(item, current) and L("SOURCE_LOCATION_UNKNOWN") or L("UI_NO_DATA"))
        else
            footer:SetText("")
        end
    end
    for _, row in ipairs(roster.rows) do
        row:SetHeight(rowStep)
        row.stripe = row:CreateTexture(nil, "BACKGROUND")
        row.stripe:SetAllPoints()
        row.stripe:SetColorTexture(.55, .68, .76, .075)
        row.icon = ui.squareIcon(row, 4, 8, 24, { 0, 0, 0, 1 })
        row.name = ui.text(row, 36, 1, 205, 20, 13, "")
        row.name.atlasGameText = true
        row.name:SetMaxLines(1)
        row.name:SetWordWrap(false)
        row.state = ui.text(row, 36, 21, 196, 18, 12, "", ui.muted)
        row.state:SetMaxLines(1)
        row.check = ui.icon(row, 0, 0, 27, "ObjectiveComplete")
        row.check:ClearAllPoints()
        row.check:SetPoint("RIGHT", row, "RIGHT", -3, 0)
        row:ClearHighlightTexture()
    end
    local function showCharacterTooltip(row)
        local character = row.item
        if not character then return end
        if not GameTooltip:IsOwned(row) then GameTooltip:SetOwner(row, "ANCHOR_RIGHT") end
        ui.characterTooltip(character)
        ui.tooltipLine(" ")
        local shared = false
        for _, item in ipairs(list.items) do
            if compatible(item, character.guid) then
                local state = stateFor(item, character)
                local color = complete(state) and ui.completedStatus or ui.paper
                GameTooltip:AddDoubleLine(ui.safeText(sourceName(item)),
                    ui.safeText(L(ui.planStatusLabel(state, mount))), ui.paper[1], ui.paper[2], ui.paper[3], unpack(color))
                shared = shared or item.shared
            end
        end
        if shared then
            ui.tooltipLine(L("UI_SHARED_ATTEMPT_HINT"),
                ui.muted[1], ui.muted[2], ui.muted[3], true)
        end
        GameTooltip:Show()
    end
    for _, row in ipairs(roster.rows) do
        row:SetScript("OnEnter", showCharacterTooltip)
        local function hide(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
        row:SetScript("OnLeave", hide)
        row:SetScript("OnHide", hide)
    end
    function roster:onClick() end
    function roster:render(row, character, index)
        if row.characterGUID ~= character.guid and GameTooltip:IsOwned(row) then GameTooltip:Hide() end
        row.characterGUID = character.guid
        local state = stateFor(focused, character)
        local used = complete(state)
        row.stripe:SetShown(index % 2 == 1)
        row.name:SetText(ui.characterRealmLabel(character))
        row.name:SetTextColor(unpack(used and ui.muted or ui.characterClassColor(character)))
        ui.setCharacterClassIcon(row.icon, character, true)
        row.icon:SetDesaturated(used)
        row.state:SetText(ui.planStatusLabel(state, mount))
        row.state:SetTextColor(unpack(used and ui.completedStatus or ui.paper))
        row.check:SetShown(used)
        if GameTooltip:IsShown() and GameTooltip:IsOwned(row) then showCharacterTooltip(row) end
    end
    for _, row in ipairs(list.rows) do
        row.selected = ui.fill(row, 0, 5, 2, 28, ui.gold)
        row.selected:SetDrawLayer("ARTWORK")
        row.mark = ui.icon(row, 7, 10, 23, "Rare")
        row.name = ui.text(row, 39, 1, 340, 21, 14, "")
        row.place = ui.text(row, 39, 21, 340, 17, 12, "", ui.muted)
        row.name.atlasGameText, row.place.atlasGameText = true, true
        row.name:SetMaxLines(1)
        row.place:SetMaxLines(1)
        row.place:SetWordWrap(false)
        row.placeLink = ui.locationLink(row.place)
        row.placeLink:EnableMouseWheel(true)
        row.placeLink:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
        row.status = ui.text(row, 382, 4, 144, 32, 12, "", ui.muted)
        row.status:SetJustifyH("RIGHT")
        row.status:SetMaxLines(2)
    end
    function list:render(row, item)
        row.selected:SetShown(item == focused)
        local done, total = 0, 0
        for _, character in ipairs(characters) do
            if compatible(item, character.guid) then
                total = total + 1
                if complete(stateFor(item, character)) then done = done + 1 end
            end
        end
        local state = selectedGUID and stateFor(item, { guid = selectedGUID }) or currentState(item)
        local used = selectedGUID and complete(state) or not selectedGUID and total > 0 and done == total
        ui.setIcon(row.mark, used and "ObjectiveComplete" or "Rare")
        row.mark:SetVertexColor(1, 1, 1)
        row.name:SetText(sourceName(item))
        local place, map = ui.planSourcePlace(mount, item.point, item.eventSource)
        row.place:SetText(place)
        row.placeLink:setLocation(map, place)
        row.name:SetTextColor(unpack(used and ui.muted or ui.paper))
        row.status:SetText(selectedGUID and L(ui.planStatusLabel(state, mount))
            or L("UI_COMPLETED_COUNT", done, total))
        row.status:SetTextColor(unpack(selectedGUID and used and ui.completedStatus or used and ui.mint or ui.muted))
    end
    function overlay:refresh(roster)
        if not mount then return end
        if selectedGUID and atlas.isWarbandCharacterHidden(selectedGUID) then selectedGUID = nil end
        current = UnitGUID("player")
        local currentProgress
        currentStates, currentProgress = indexProgress(mount, current)
        characters, snapshots = {}, {}
        local groups, byKey, points = {}, {}, {}
        for _, character in ipairs(roster or atlas.accountCharacters()) do
            if not selectedGUID or selectedGUID == character.guid then
                characters[#characters + 1] = character
                local states, saved = indexProgress(mount, character.guid)
                snapshots[character.guid] = states
                for _, entry in ipairs(saved and saved.entries or {}) do
                    if not byKey[entry.key] then groups[#groups + 1], byKey[entry.key] = entry, true end
                end
            end
        end
        for _, point in ipairs(atlas.mountLocations(mount, selectedGUID, true)) do
            for _, character in ipairs(characters) do
                if atlas.sourceAvailableToCharacter(point.npc, character.guid) == true then
                    points[#points + 1] = point
                    break
                end
            end
        end
        title:SetText(atlas.displayMountName(mount))
        local previous = focused and focused.identity
        list.items = sources(mount, groups, points)
        local sharedKey = #list.items > 1 and list.items[1].shared and list.items[1].key
        for _, item in ipairs(list.items) do
            if item.key ~= sharedKey then sharedKey = nil; break end
        end
        sharedHint:SetShown(not not sharedKey)
        panel:SetHeight(sharedKey and 446 or 426)
        local multiple = #list.items > 1
        for _, item in ipairs(list.items) do
            if item.point then
                item.eventSource = atlas.eventPointSource(mount, item.point)
            elseif #list.items == 1 then
                item.eventSource = atlas.eventSourceForMount(mount)
            end
            item.waypoints = {}
            for _, point in ipairs(ui.sourceWaypointPoints(item.points)) do
                if navigable(point) then item.waypoints[#item.waypoints + 1] = point end
            end
            multiple = multiple or #item.waypoints > 1
        end
        waypointReason, waypointDetail = ui.planWaypointReason(#waypointPoints() > 0, currentProgress)
        local enabled = multiple and not waypointReason
        bulk:SetShown(multiple)
        bulk:SetEnabled(enabled == true)
        bulk:SetAlpha(enabled and 1 or .55)
        disabledHover:SetShown(multiple and not enabled)
        if GameTooltip:IsOwned(disabledHover) then showWaypointTooltip(disabledHover) end
        local selected = list.items[1]
        for _, item in ipairs(list.items) do if item.identity == previous then selected = item end end
        list:redraw()
        if selected then
            focus(selected)
        else
            focused, page, pointList = nil, 1, {}
            drawPoint()
            rosterTitle:SetText("")
            roster.items = {}
            roster:redraw()
            footer:SetText("UI_NO_DATA")
        end
    end
    function list:onClick(item)
        if item then focus(item) end
    end
    function overlay:open(target, guid)
        if target.planRoute then
            self:Hide()
            return atlas.openMountCard(target.id, target.planRoute)
        end
        mount, selectedGUID, focused = target, guid, nil
        list.offset, roster.offset = 0, 0
        ui.hideTooltipIn(parent)
        self:refresh()
        self:Show()
    end
    overlay:SetScript("OnHide", ui.hideTooltipIn)
    return overlay
end
