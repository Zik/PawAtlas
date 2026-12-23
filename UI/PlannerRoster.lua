local _, atlas = ...
local ui, L = atlas.ui, atlas.L

local function modeKey(mode)
    local difficulty = mode.lockID ~= nil and "lock:" .. mode.lockID
        or mode.lockDifficultyID and "difficulty:" .. mode.lockDifficultyID or "mode:" .. mode.difficultyID
    return tostring(mode.map) .. ":" .. tostring(mode.encounter) .. ":" .. difficulty
end

local function difficultyLabels(mode)
    local names, sizes, families = {}, {}, {}
    local compact = true
    for _, id in ipairs(mode.difficultyIDs or { mode.difficultyID }) do
        local name, _, _, _, _, _, _, _, minimum, maximum = GetDifficultyInfo(id)
        local label = name or tostring(id)
        if (id == 14 or id == 15) and type(minimum) == "number" and type(maximum) == "number"
            and minimum > 0 and maximum > minimum then
            label = label .. "\n" .. minimum .. "–" .. maximum
        end
        names[#names + 1] = label
        local legacy = (id == 3 or id == 4) and 14 or (id == 5 or id == 6) and 15
        if legacy and minimum and minimum == maximum and maximum > 0 then
            if not sizes[legacy] then families[#families + 1], sizes[legacy] = legacy, {} end
            sizes[legacy][#sizes[legacy] + 1] = tostring(maximum)
        else
            compact = false
        end
    end
    if compact then
        local lines = {}
        for _, family in ipairs(families) do
            local name = GetDifficultyInfo(family)
            if name then lines[#lines + 1] = name .. (#families == 1 and "\n" or " ") .. table.concat(sizes[family], " / ") end
        end
        if #lines == #families then return table.concat(lines, "\n") end
    end
    return table.concat(names, "\n")
end

function atlas.makePlannerRoster(parent)
    local frame = CreateFrame("Frame", "PawAtlasPlannerRoster", parent)
    frame:SetPoint("CENTER", parent, "CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(parent:GetFrameLevel() + 60)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    ui.captureWindowMouse(frame)
    frame:Hide()
    local edge = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    edge:SetAllPoints()
    edge:SetColorTexture(unpack(ui.rule))
    local background = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    background:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
    background:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
    background:SetColorTexture(unpack(ui.ink))
    if UISpecialFrames then table.insert(UISpecialFrames, frame:GetName()) end

    local title = ui.text(frame, 17, 9, 320, 27, 17, "", ui.gold)
    title.atlasGameText = true
    title:SetWordWrap(false)
    local header = CreateFrame("Frame", nil, frame)
    header:SetPoint("TOPLEFT")
    header:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -42, 0)
    header:SetHeight(39)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() frame:StartMoving() end)
    header:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
    frame:SetScript("OnHide", function() frame:StopMovingOrSizing(); ui.hideTooltipIn(frame) end)
    local close = ui.crossButton(frame, 0, 0, 24, 24, function() frame:Hide() end, "UI_CLOSE")
    close:ClearAllPoints()
    close:SetPoint("TOPRIGHT", -9, -8)
    local rule = ui.fill(frame, 13, 39, 300, 1, ui.rule)
    local nameWidth, cellWidth, step = 156, 112, 25
    local list = ui.scrollingList(frame, 13, 82, 330, step, 5, true)
    local labels, columns, first = {}, {}, 1
    local pageSize = 4
    local function pageBy(delta)
        first = first + delta * pageSize
        frame:refresh()
    end
    local prev = ui.action(frame, 0, 0, 28, 24, "<", nil, function() pageBy(-1) end)
    local nextPage = ui.action(frame, 0, 0, 28, 24, ">", nil, function() pageBy(1) end)
    prev:ClearAllPoints(); prev:SetPoint("BOTTOMRIGHT", -48, 9)
    nextPage:ClearAllPoints(); nextPage:SetPoint("BOTTOMRIGHT", -14, 9)
    ui.text(frame, 21, 42, nameWidth - 12, 36, 12, "SETTINGS_CHARACTER", ui.muted)

    local function showCharacter(owner)
        local item = owner:GetParent().item
        if not item then return end
        if not GameTooltip:IsOwned(owner) then GameTooltip:SetOwner(owner, "ANCHOR_RIGHT") end
        ui.characterTooltip(item.character)
        GameTooltip:Show()
    end
    local function leaveCharacter(owner)
        if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
    end
    local function showLockout(owner)
        local item = owner:GetParent().item
        local column = columns[first + owner.slot - 1]
        if not item or not column then return end
        local mode = item.modes[column.key]
        if frame.mount.planRouteData then
            if not GameTooltip:IsOwned(owner) then GameTooltip:SetOwner(owner, "ANCHOR_RIGHT") end
            GameTooltip:ClearLines()
            ui.tooltipTitle(column.boss, unpack(ui.gold))
            local remaining = mode and mode.expires and mode.expires - GetServerTime()
            local state = remaining and remaining > 0 and mode.state
            ui.tooltipLine(L(state == "attempt" and "UI_LOOT_UNAVAILABLE" or state == "available"
                and "UI_LOOT_AVAILABLE" or "UI_NO_DATA"), unpack(ui.paper))
            if state == "attempt" then
                GameTooltip:AddDoubleLine(L("UI_RESETS_IN"), SecondsToTime(remaining), ui.muted[1], ui.muted[2], ui.muted[3], unpack(ui.paper))
            end
            GameTooltip:Show()
            return
        end
        local save, index = atlas.raidSaveForCharacter(item.character.guid, mode)
        if not GameTooltip:IsOwned(owner) then GameTooltip:SetOwner(owner, "ANCHOR_RIGHT") end
        GameTooltip:ClearLines()
        local expires = mode and mode.expires or item.expires
        local current = expires and expires > GetServerTime()
        local state = mode and mode.state or item.state
        if not save and not (current and (state == "boss" or state == "attempt" or state == "partial")) then
            ui.tooltipTitle(L(current and state == "available" and "UI_AVAILABLE" or "UI_NO_DATA"), unpack(ui.paper))
            GameTooltip:Show()
            return
        end
        if atlas.worldBossLocks[frame.mount.id] then
            local boss = title:GetText()
            ui.tooltipTitle(boss, unpack(ui.gold))
            local class = ui.characterClassColor(item.character)
            GameTooltip:AddDoubleLine(item.character.name, RAID_INFO_WORLD_BOSS or L("UI_WORLD_BOSS"), class[1], class[2], class[3], unpack(ui.paper))
            GameTooltip:AddDoubleLine(L("UI_RESETS_IN"), SecondsToTime(expires - GetServerTime()), ui.muted[1], ui.muted[2], ui.muted[3], unpack(ui.paper))
            GameTooltip:AddDoubleLine(boss, L("UI_LOOT_UNAVAILABLE"), 1, 1, 1, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
            GameTooltip:Show()
            return
        end
        if index and GameTooltip.SetInstanceLockEncountersComplete then
            GameTooltip:SetInstanceLockEncountersComplete(index)
        elseif save and type(save.link) == "string" and save.link:match("^instancelock:") then
            GameTooltip:SetHyperlink(save.link)
        end
        local function line(left, right, color)
            GameTooltip:AddDoubleLine(left, right, ui.muted[1], ui.muted[2], ui.muted[3], unpack(color or ui.paper))
        end
        if GameTooltip:NumLines() == 0 then
            local place = save and save.name or title:GetText()
            ui.tooltipTitle(place .. " — " .. item.character.name, unpack(ui.gold))
            if save and type(save.encounters) == "table" and #save.encounters > 0 then
                for _, boss in ipairs(save.encounters) do
                    local text = boss.killed == true and L("UI_COMPLETE_SUFFIX") or boss.killed == false and L("UI_INCOMPLETE_SUFFIX") or L("UI_NO_DATA")
                    local color = boss.killed == true and RED_FONT_COLOR or boss.killed == false and GREEN_FONT_COLOR or GRAY_FONT_COLOR
                    GameTooltip:AddDoubleLine(boss.name, text, 1, 1, 1, color.r, color.g, color.b)
                end
            else
                local value = item.values[column.key]
                local status = value == true and L("UI_BOSS_DEFEATED") or type(value) == "string" and value
                    or mode and mode.state == "available" and L("UI_AVAILABLE") or L("UI_NO_DATA")
                line(L("UI_STATUS"), status, ui.completedPlanStatusColor(status))
            end
        end
        if mode or save then ui.tooltipLine(" ") end
        local savedDifficulty = save and (type(save.difficultyID) == "number" and GetDifficultyInfo(save.difficultyID) or save.difficulty)
        if type(savedDifficulty) == "string" and savedDifficulty ~= "" then line(L("SOURCE_DIFFICULTY"), savedDifficulty) end
        if mode and mode.shared then ui.tooltipLine(L("UI_SHARED_LOCKOUT"), unpack(ui.muted)) end
        expires = save and save.expires or expires
        if expires and expires > GetServerTime() then line(L("UI_RESETS_IN"), SecondsToTime(expires - GetServerTime())) end
        if save and save.id then line("ID", tostring(save.id)) end
        if save and save.total and save.defeated then line(L("UI_BOSSES"), save.defeated .. " / " .. save.total) end
        GameTooltip:Show()
    end
    function list:setupRow(row)
        row:ClearHighlightTexture()
        row:SetScript("OnClick", nil)
        row.stripe = row:CreateTexture(nil, "BACKGROUND")
        row.stripe:SetAllPoints()
        row.stripe:SetColorTexture(.55, .68, .76, .075)
        row.name = ui.text(row, 8, 0, nameWidth - 12, step - 4, 13, "")
        row.name:SetWordWrap(false)
        row.name.atlasGameText = true
        row.nameHover = ui.button(row, 0, 0, nameWidth, step - 4, nil)
        row.nameHover:EnableMouseWheel(true)
        row.nameHover:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
        row.nameHover:SetScript("OnEnter", showCharacter)
        row.nameHover:SetScript("OnLeave", leaveCharacter)
        row.nameHover:SetScript("OnHide", leaveCharacter)
        row.cells = {}
    end
    for _, row in ipairs(list.rows) do list:setupRow(row) end
    function list:render(row, item, index)
        row.name:SetText(item.character.name)
        row.name:SetTextColor(unpack(ui.characterClassColor(item.character)))
        if GameTooltip:IsShown() and GameTooltip:IsOwned(row.nameHover) then showCharacter(row.nameHover) end
        row.stripe:SetShown(index % 2 == 1)
        for slot = 1, pageSize do
            local column = columns[first + slot - 1]
            local cell = row.cells[slot]
            if column and not cell then
                cell = ui.button(row, nameWidth + (slot - 1) * cellWidth, 0, cellWidth, step - 4, nil)
                cell.slot = slot
                cell.value = ui.text(cell, 0, 0, cellWidth, step - 4, 12, "")
                cell.value:SetJustifyH("CENTER")
                cell:EnableMouseWheel(true)
                cell:SetScript("OnMouseWheel", function(_, delta) list:scroll(-delta) end)
                cell:SetScript("OnEnter", showLockout)
                cell:SetScript("OnLeave", leaveCharacter)
                cell:SetScript("OnHide", leaveCharacter)
                row.cells[slot] = cell
            end
            if cell then
                cell:SetShown(column ~= nil)
                if column then
                    local value = item.values[column.key]
                    cell.value:SetText(value == true and "|A:ui-questtracker-tracker-check:14:14:0:0|a" or value or "—")
                    cell.value:SetTextColor(unpack(value and ui.paper or ui.muted))
                    if GameTooltip:IsShown() and GameTooltip:IsOwned(cell) then showLockout(cell) end
                end
            end
        end
    end
    function frame:refresh(characters)
        local mount = self.mount
        local route = mount.planRouteData
        local eventSource = atlas.eventSourceForMount(mount)
        local eventBoss = atlas.eventSourceBoss(eventSource)
        if route then
            local place = ui.planSourcePlace(mount, nil, eventSource)
            title:SetText(route.alternatives and place or eventBoss or place)
        elseif atlas.worldBossLocks[mount.id] then
            local fallback = atlas.getLocale() ~= "ruRU" and mount.englishBoss or mount.boss
            if fallback then fallback = atlas.displayName(fallback, "target") end
            local boss = eventBoss or atlas.sourceNpcLabel(atlas.sourceCreatureID(mount, mount), fallback)
            title:SetText(boss or L("UI_WORLD_BOSS"))
        else
            local instance = mount.journalInstance and EJ_GetInstanceInfo and EJ_GetInstanceInfo(mount.journalInstance)
            local place = atlas.sourcePlaceLabel(mount.sourceMap, mount.place, mount.englishPlace, atlas.displayName)
            title:SetText(eventBoss or instance or atlas.summaryLocationName(mount, place, true) or L("UI_RAID"))
        end
        local rows, seen = {}, {}
        columns = {}
        local function column(key, label, boss)
            if not seen[key] then
                columns[#columns + 1] = { key = key, label = label, boss = boss }
                seen[key] = true
            end
        end
        if route then
            local function addBoss(source)
                if source.kind ~= "loot" or source.frequency ~= "daily" or not source.npc then return end
                local name = atlas.eventSourceBoss(source)
                column(source.npc, route.alternatives and name or L("UI_STATUS"), name)
            end
            addBoss(route)
            for _, other in ipairs(route.alternatives or {}) do addBoss(other) end
        end
        local function addCharacter(character)
            local state, _, expires, progress = atlas.planCharacterStatus(mount, character.guid)
            local modes = not route and atlas.bossDifficultyLockouts(mount, nil, character.guid) or {}
            local values, modeByKey = {}, {}
            if route then
                for _, entry in ipairs(progress and progress.entries or {}) do
                    modeByKey[entry.npc] = entry
                    values[entry.npc] = entry.state == "attempt" or entry.state == "available" and L("UI_AVAILABLE")
                end
            elseif #modes == 0 then
                column("status", L("UI_STATUS"))
                values.status = (state == "boss" or state == "attempt") or (not atlas.worldBossLocks[mount.id] and L(ui.planStatusLabel(state, mount)))
                if state == "partial" and progress then
                    values.status = L("UI_COMPLETED_COUNT", progress.completedAttempts, progress.totalAttempts)
                end
            else
                atlas.sortRaidLockouts(modes)
                for _, mode in ipairs(modes) do
                    local key = modeKey(mode)
                    modeByKey[key] = mode
                    if not seen[key] then
                        column(key, difficultyLabels(mode))
                    end
                    if not mode.stale then
                        values[key] = mode.state == "boss"
                    end
                end
            end
            local index = #rows + 1
            local item = list.items[index]
            if not item or item.character.guid ~= character.guid then item = {} end
            item.character, item.state, item.values, item.modes = character, state, values, modeByKey
            item.expires = #modes == 0 and expires
            rows[index] = item
        end
        for _, character in ipairs(characters or atlas.accountCharacters()) do
            if not self.characterGUID or character.guid == self.characterGUID then addCharacter(character) end
        end
        first = math.max(1, math.min(first, math.floor(math.max(0, #columns - 1) / pageSize) * pageSize + 1))
        local count = math.min(pageSize, #columns - first + 1)
        local width = 34 + nameWidth + cellWidth * math.max(1, count)
        local headHeight = 39
        for slot = 1, pageSize do
            local col = columns[first + slot - 1]
            if col then
                local label = labels[slot] or ui.text(frame, 13 + nameWidth + (slot - 1) * cellWidth, 42, cellWidth, 35, 12, "", ui.muted)
                labels[slot] = label
                label:SetJustifyH("CENTER")
                label:SetText(col.label)
                headHeight = math.max(headHeight, label:GetStringHeight() + 6)
            end
            if labels[slot] then labels[slot]:SetShown(col ~= nil) end
        end
        for _, label in ipairs(labels) do label:SetHeight(headHeight) end
        local height = math.max(1, math.min(9, #rows)) * step
        local top = 44 + headHeight
        list:ClearAllPoints()
        list:SetPoint("TOPLEFT", frame, "TOPLEFT", 13, -top)
        list.items = rows
        list:resizeViewport(width - 26, height)
        list:redraw()
        self:SetSize(width, top + height + (#columns > pageSize and 40 or 12))
        title:SetWidth(width - 60)
        rule:SetWidth(width - 26)
        prev:SetShown(#columns > pageSize); prev:SetEnabled(first > 1)
        nextPage:SetShown(#columns > pageSize); nextPage:SetEnabled(first + pageSize <= #columns)
    end
    function frame:open(mount, characterGUID)
        self.mount, self.characterGUID = mount, characterGUID
        first, list.offset = 1, 0
        ui.hideTooltipIn(parent)
        self:refresh()
        self:Show()
    end
    return frame
end
