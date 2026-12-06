local _, atlas = ...
local ui, L = atlas.ui, atlas.L

local function anchorTopLeft(frame)
    local x, y = frame:GetLeft(), frame:GetTop()
    if x and y then
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
    end
end

function atlas.makeMountGuide(card, details, onVisibilityChanged, setFooter)
    local window = CreateFrame("Frame", "PawAtlasMountGuide", UIParent)
    window:Hide()
    -- Above the journal (DIALOG), below Blizzard's context menus (FULLSCREEN_DIALOG).
    window:SetFrameStrata("FULLSCREEN")
    window:SetToplevel(true)
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:SetResizable(true)
    window:EnableMouse(true)
    ui.journalPanel(window, 0)

    local header = CreateFrame("Frame", nil, window)
    header:SetPoint("TOPLEFT")
    header:SetPoint("TOPRIGHT", window, "TOPRIGHT", -68, 0)
    header:SetHeight(38)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() window:StartMoving() end)
    header:SetScript("OnDragStop", function()
        window:StopMovingOrSizing()
        anchorTopLeft(window)
    end)
    local title = ui.text(header, 14, 0, 1, 38, 16, "", ui.gold)
    title.atlasGameText = true
    title:SetMaxLines(1)
    local close = ui.crossButton(window, 0, 0, 24, 24, function() window:Hide() end, "Закрыть")
    close.atlasMountGuide = true
    close:ClearAllPoints()
    close:SetPoint("TOPRIGHT", -6, -7)
    local fold = CreateFrame("Button", nil, window)
    fold.atlasMountGuide = true
    fold:SetPoint("RIGHT", close, "LEFT", -2, 0)
    fold:SetSize(24, 24)
    local minus, plus = ui.fill(fold, 7, 11, 10, 2, ui.muted), ui.fill(fold, 11, 7, 2, 10, ui.muted)
    plus:Hide()
    fold:SetScript("OnEnter", function()
        minus:SetColorTexture(unpack(ui.gold))
        plus:SetColorTexture(unpack(ui.gold))
        ui.setTooltipOwner(fold)
        ui.tooltipTitle(L(window.folded and "Развернуть" or "Свернуть"))
        ui.showTooltip(fold)
    end)
    local function leaveFold()
        minus:SetColorTexture(unpack(ui.muted))
        plus:SetColorTexture(unpack(ui.muted))
        if GameTooltip:IsOwned(fold) then GameTooltip:Hide() end
    end
    fold:SetScript("OnLeave", leaveFold)
    fold:SetScript("OnHide", leaveFold)

    local rule = ui.fill(window, 14, 38, 1, 1, ui.rule)
    local scroll = ui.place(CreateFrame("ScrollFrame", nil, window), window, 14, 47, 1, 1)
    local content = ui.place(CreateFrame("Frame", nil, scroll), scroll, 0, 0, 1, 1)
    scroll:SetScrollChild(content)
    local shareHint = ui.text(window, 0, 0, 1, 18, 11, L("Shift + ЛКМ — вставить ссылку в открытый чат"), ui.muted)
    shareHint:ClearAllPoints()
    shareHint:SetPoint("BOTTOMLEFT", 15, 4)
    shareHint:SetPoint("BOTTOMRIGHT", -25, 4)
    shareHint:SetMaxLines(1)
    shareHint:Hide()
    content.guideShareHint = shareHint
    details:bindSourceLinks(content, true)
    local slider = CreateFrame("Slider", nil, window)
    slider:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 3, 0)
    slider:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 3, 0)
    slider:SetWidth(12)
    slider:SetOrientation("VERTICAL")
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    slider:EnableMouse(true)
    local rail = slider:CreateTexture(nil, "ARTWORK")
    rail:SetPoint("TOP")
    rail:SetPoint("BOTTOM")
    rail:SetWidth(2)
    rail:SetColorTexture(unpack(ui.rule))
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(5, 24)
    thumb:SetColorTexture(unpack(ui.gold))
    slider:SetThumbTexture(thumb)
    local range = 0
    slider:SetScript("OnValueChanged", function(_, value) scroll:SetVerticalScroll(value) end)
    local function scrollGuide(_, delta)
        slider:SetValue(math.max(0, math.min(range, scroll:GetVerticalScroll() - delta * 42)))
    end
    for _, owner in ipairs({ scroll, content, slider }) do
        owner:EnableMouseWheel(true)
        owner:SetScript("OnMouseWheel", scrollGuide)
    end

    local grip = CreateFrame("Button", nil, window)
    grip:SetSize(20, 20)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    local strokes = {}
    for i = 1, 2 do
        local stroke = grip:CreateTexture(nil, "ARTWORK")
        stroke:SetSize(12 - (i - 1) * 5, 1)
        stroke:SetPoint("BOTTOMRIGHT", -2, 5 - (i - 1) * 3)
        stroke:SetRotation(math.pi / 4)
        stroke:SetColorTexture(unpack(ui.muted))
        strokes[i] = stroke
    end
    grip:SetScript("OnEnter", function() for _, s in ipairs(strokes) do s:SetColorTexture(unpack(ui.gold)) end end)
    grip:SetScript("OnLeave", function() for _, s in ipairs(strokes) do s:SetColorTexture(unpack(ui.muted)) end end)
    grip:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        anchorTopLeft(window)
        local w, h = UIParent:GetSize()
        local minW, minH = math.min(365, w), math.min(215, h)
        window:SetResizeBounds(minW, minH, math.max(minW, w - window:GetLeft()), math.max(minH, window:GetTop()))
        window:StartSizing("BOTTOMRIGHT")
    end)
    grip:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then window:StopMovingOrSizing() end
    end)

    local noteRows, questNodes, expanded = {}, {}, {}
    local rows = noteRows
    local questLines = CreateFrame("Frame", nil, content)
    local connectors, connectorCount = {}, 0
    local references = {}
    local function trackReference(kind, id, sectionIndex)
        local byID = references[kind] or {}
        references[kind] = byID
        local sections = byID[id] or {}
        byID[id] = sections
        sections[sectionIndex] = true
    end
    local function indexReferences(sectionIndex, section, points)
        atlas.forEachMountGuideReference(section, points, function(kind, id)
            trackReference(kind, id, sectionIndex)
        end)
    end

    local function queueLayout()
        if window.refreshQueued or window.folded then return end
        window.refreshQueued = true
        C_Timer.After(0, function()
            window.refreshQueued = nil
            if window:IsShown() then window:layout() end
        end)
    end
    local function invalidate(kind, id)
        local byID = references[kind]
        if not byID or rows ~= noteRows or not window:IsShown() then return end
        local function clear(sections)
            for i in pairs(sections) do
                if rows[i].caption then
                    rows[i].caption = nil
                    if expanded[i] then queueLayout() end
                end
            end
        end
        if id == nil then
            for _, sections in pairs(byID) do clear(sections) end
        elseif byID[id] then clear(byID[id]) end
    end
    atlas.guideEntityLoaded = invalidate

    local function noteCaption(row, sectionIndex)
        local points = atlas.mountGuidePoints(window.mount)
        local text = atlas.mountGuideSectionText(window.mount, row.section)
        -- A mount link uses its teaching spell, whose data can arrive after its journal entry.
        for spellID in text:gmatch("|Hspell:(%d+)") do
            trackReference("spell", tonumber(spellID), sectionIndex)
        end
        local sectionPoints, pointIndices = {}, {}
        row.guidePoints, row.guidePointIndices = sectionPoints, pointIndices
        return (text:gsub("(|Hpawatlaspoint:%d+:(%d+))|h", function(link, index)
            index = tonumber(index)
            local point = points and points[index]
            if not point or not atlas.hasSourceCoordinates(point) then return end
            if not pointIndices[index] then
                pointIndices[index] = true
                sectionPoints[#sectionPoints + 1] = point
            end
            return link .. ":" .. sectionIndex .. "|h"
        end))
    end
    function content:guideSectionPoints(sectionIndex, pointIndex)
        if rows ~= noteRows or not window:IsShown() or window.folded or not expanded[sectionIndex] then return end
        local row = rows[sectionIndex]
        if not row or row.section ~= window.guide.sections[sectionIndex] or not row.guidePoints then return end
        if not pointIndex or row.guidePointIndices[pointIndex] then return row.guidePoints end
    end
    local function showQuestTooltip(row)
        if not row.progressQuest then return end
        local tooltip = GameTooltip
        local heading = row.heading:GetText()
        local link = not row.progressAlternatives and atlas.sourceQuestReference(row.progressQuest.id, heading)
        local payload = link and link:match("|H([^|]+)|h")
        ui.setTooltipOwner(row.button)
        tooltip:ClearLines()
        if payload then tooltip:SetHyperlink(payload) end
        if payload and tooltip:NumLines() > 0 then
            ui.showTooltip(row.button)
            return
        end
        if not tooltip:IsOwned(row.button) then ui.setTooltipOwner(row.button) end
        tooltip:ClearLines()
        if row.progressAlternatives then
            tooltip:AddLine(heading, ui.paper[1], ui.paper[2], ui.paper[3], true)
        else
            ui.tooltipTitle(heading)
        end
        ui.showTooltip(row.button)
    end

    local function showCheckTooltip(check)
        ui.setTooltipOwner(check)
        ui.tooltipTitle(L(check.manual and "Вручную" or "Автоматически"))
        ui.showTooltip(check)
    end

    local function updateRowCompletion(row)
        local complete, manual
        if rows == noteRows then
            complete, manual = atlas.guideStepMarked(window.mount.id, row.section)
            local check = row.check
            check.manual = manual
            if complete then
                check.icon:SetVertexColor(unpack(manual and ui.gold or ui.completedStatus))
                if GameTooltip:IsShown() and GameTooltip:IsOwned(check) then showCheckTooltip(check) end
            end
        else
            complete = atlas.progressGuideSectionCompleted(row.section) == true
        end
        local alpha = complete and .60 or 1
        row.check:SetShown(complete)
        row.heading:SetAlpha(alpha)
        if row.skin then
            row.skin:setColor(complete and ui.muted or nil)
            row.icon:SetAlpha(alpha)
        else
            row.number:SetAlpha(alpha)
            row.body:SetAlpha(alpha)
        end
        return complete
    end

    local function showStepMenu(row)
        local mountID, section = window.mount.id, row.section
        MenuUtil.CreateContextMenu(row.button, function(_, menu)
            local marked, manual = atlas.guideStepMarked(mountID, section)
            local function apply(value)
                if not row.button:IsVisible() or rows ~= noteRows or row.section ~= section or window.mount.id ~= mountID then return end
                atlas.setGuideStepMarked(mountID, section, value)
                updateRowCompletion(row)
            end
            menu:CreateButton(L(marked and "Не выполнено" or "Выполнено"), function() apply(not marked) end)
            if manual then
                menu:CreateButton(L("Сбросить ручную отметку"), function() apply(nil) end)
            end
        end)
    end

    local function makeRow(i)
        local button = ui.place(CreateFrame("Button", nil, content), content, 0, 0, 1, 28)
        local number = ui.text(button, 6, 0, 29, 28, 13, tostring(i), ui.muted, true)
        local heading = ui.text(button, 36, 0, 1, 28, 15, "", ui.gold, true)
        heading.atlasGameText = true
        heading:SetMaxLines(0)
        local disclosure = CreateFrame("Frame", nil, button)
        disclosure:EnableMouse(false)
        disclosure:SetPoint("TOPRIGHT")
        disclosure:SetPoint("BOTTOMRIGHT")
        disclosure:SetWidth(24)
        local mark = ui.text(disclosure, 0, 0, 16, 28, 15, "", ui.muted)
        mark:ClearAllPoints()
        mark:SetPoint("RIGHT", -4, 0)
        local check = CreateFrame("Button", nil, button)
        check.atlasMountGuide = true
        check.icon = ui.check(check, 0, 0)
        check.icon:SetDesaturated(true)
        check.icon:Show()
        check:SetSize(check.icon:GetSize())
        check:SetPoint("RIGHT", mark, "LEFT", -2, 0)
        local line = button:CreateTexture(nil, "BACKGROUND")
        line:SetPoint("BOTTOMLEFT")
        line:SetPoint("BOTTOMRIGHT")
        line:SetHeight(1)
        line:SetColorTexture(unpack(ui.rule))
        local hover = button:CreateTexture(nil, "HIGHLIGHT")
        hover:SetAllPoints()
        hover:SetColorTexture(.75, .65, .42, .09)
        local body = ui.text(content, 0, 0, 1, 0, 14, "", ui.paper, true)
        body.atlasGameText = true
        body.atlasWrapLinks = true
        body:SetJustifyV("TOP")
        body:SetMaxLines(0)
        local row = { button = button, heading = heading, number = number, mark = mark, body = body, check = check }
        local function clickStep(_, mouseButton)
            if mouseButton == "RightButton" then showStepMenu(row)
            elseif mouseButton == "LeftButton" then
                expanded[i] = not expanded[i]
                window:layout()
            end
        end
        local function enterStep(owner)
            shareHint:SetText(L("ПКМ — действия"))
            shareHint:Show()
            if owner == check then showCheckTooltip(check) end
        end
        local function leaveStep(owner)
            shareHint:Hide()
            if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
        end
        for _, owner in ipairs({ button, check }) do
            owner:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            owner:EnableMouseWheel(true)
            owner:SetScript("OnMouseWheel", scrollGuide)
            owner:SetScript("OnClick", clickStep)
            owner:SetScript("OnEnter", enterStep)
            owner:SetScript("OnLeave", leaveStep)
        end
        check:SetScript("OnHide", function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
        return row
    end

    local function makeQuestNode()
        local button = CreateFrame("Button", nil, content)
        button.atlasMountGuide = true
        local icon = ui.icon(button, 12, 0, 18, "Quest")
        icon:ClearAllPoints()
        icon:SetPoint("LEFT", 12, 0)
        local heading = ui.text(button, 0, 0, 1, 1, 15, "", ui.gold)
        heading.atlasGameText = true
        heading:ClearAllPoints()
        heading:SetPoint("LEFT", icon, "RIGHT", 8, 0)
        local check = ui.check(button, 0, 0)
        check:ClearAllPoints()
        check:SetPoint("RIGHT", -9, 0)
        local node = { button = button, heading = heading, icon = icon, check = check }
        button:RegisterForClicks("LeftButtonUp")
        button:EnableMouseWheel(true)
        button:SetScript("OnMouseWheel", scrollGuide)
        button:SetScript("OnEnter", function()
            showQuestTooltip(node)
            shareHint:SetText(L("Shift + ЛКМ — вставить ссылку в открытый чат"))
            shareHint:Show()
        end)
        local function hideTooltip()
            shareHint:Hide()
            if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
        end
        button:SetScript("OnLeave", hideTooltip)
        button:SetScript("OnHide", function()
            hideTooltip()
            atlas.cancelPendingLink(button)
        end)
        button:SetScript("OnClick", function()
            if IsShiftKeyDown() then
                local function share(quest)
                    atlas.linkSource("quest:" .. quest.id, button, atlas.dataName(quest))
                end
                if node.progressAlternatives then
                    MenuUtil.CreateContextMenu(button, function(_, menu)
                        for _, alternative in ipairs(node.progressAlternatives) do
                            local quest = alternative.progressQuest
                            menu:CreateButton(ui.questProgressHeading(alternative), function() share(quest) end)
                        end
                    end)
                else
                    share(node.progressQuest)
                end
                return
            end
            if not node.point then return end
            local message = ui.waypointAction({ id = window.mount.id, inlineWaypoint = true }, node.point, nil, "LeftButton")
            if setFooter then setFooter(message) end
        end)
        node.skin = ui.flatButtonSkin(button)
        return node
    end

    local function refreshQuestRows()
        for i = 1, #window.guide.sections do
            updateRowCompletion(rows[i])
        end
    end

    function atlas.refreshOpenGuideMarks()
        if window:IsShown() and window.guide and rows == noteRows then refreshQuestRows() end
    end

    local function refreshConnectorColors()
        local states = {}
        for i = 1, connectorCount do
            local connector = connectors[i]
            local source = connector.source
            if source and states[source] == nil then
                states[source] = true
                for index = source.first, source.last do
                    if not rows[index].check:IsShown() then states[source] = false; break end
                end
            end
            connector:SetColorTexture(unpack(source and states[source] and ui.mint or ui.rule))
        end
    end

    local function refreshCompletion()
        refreshQuestRows()
        refreshConnectorColors()
    end

    local function questLine(x1, y1, x2, y2, source)
        if not source or x1 == x2 and y1 == y2 then return end
        connectorCount = connectorCount + 1
        local line = connectors[connectorCount]
        if not line then
            line = questLines:CreateTexture(nil, "BACKGROUND")
            connectors[connectorCount] = line
        end
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", questLines, "TOPLEFT", math.min(x1, x2) - 1, 1 - math.min(y1, y2))
        line:SetSize(math.abs(x2 - x1) + 2, math.abs(y2 - y1) + 2)
        line.source = source
        line:Show()
    end

    local function measureQuestNode(index, width)
        local heading = rows[index].heading
        heading:SetSize(math.max(1, width - 68), 0)
        return math.max(44, math.ceil(heading:GetStringHeight()) + 14)
    end

    local function placeQuestNode(index, width, height, x, y)
        local node = rows[index]
        node.heading:SetHeight(height)
        node.button:SetSize(width, height)
        node.x, node.offset = x, y
        if node.branchTitle then node.branchTitle:Hide() end
        return y + height
    end

    local layoutParallel

    local function questLaneSteps(lane)
        local steps = {}
        local index = lane.first
        while index <= lane.last do
            local step = { first = index, last = index }
            local peerGroup = rows[index].section.parallelPeers
            if peerGroup and lane.nested then
                local peers = { { first = index, last = index } }
                while step.last < lane.last and rows[step.last + 1].section.parallelPeers == peerGroup do
                    step.last = step.last + 1
                    peers[#peers + 1] = { first = step.last, last = step.last }
                end
                if #peers > 1 then step.peers = peers end
            end
            steps[#steps + 1], index = step, step.last + 1
        end
        return steps
    end

    local function layoutQuestLane(lane, width, x, y, incoming)
        local previous = incoming
        local nodeWidth = math.min(250, width)
        for i, step in ipairs(questLaneSteps(lane)) do
            if i > 1 then
                questLine(x, y, x, y + 24, previous)
                y = y + 24
            end
            if step.peers then
                y = layoutParallel(step, step.peers, width, x, y, previous)
            else
                y = placeQuestNode(step.first, nodeWidth, measureQuestNode(step.first, nodeWidth), x, y)
            end
            previous = step
        end
        return y
    end

    layoutParallel = function(block, lanes, columnWidth, center, y, incoming)
        local minimumWidth = 140
        for _, lane in ipairs(lanes) do
            if lane.nested then minimumWidth = 298; break end
        end
        local maxColumns = math.max(1, math.floor((columnWidth - 12) / minimumWidth))
        local columns = math.min(#lanes, maxColumns)
        local wrapped = #lanes > columns
        local padding = wrapped and 24 or 12
        local width = math.max(1, math.min(minimumWidth == 140 and 250 or 512,
            (columnWidth - padding - (columns - 1) * 12) / columns))
        local left, right = center - columnWidth / 2 + 4, center + columnWidth / 2 - 4
        local firstEntry, firstExit = y
        for start = 1, #lanes, columns do
            local finish = math.min(#lanes, start + columns - 1)
            local leftmost = center - (finish - start) * (width + 12) / 2
            local row, depth = {}, 0
            local top = incoming and y + 12 or y
            for index = start, finish do
                local x = leftmost + (index - start) * (width + 12)
                local steps = questLaneSteps(lanes[index])
                row[index] = { x = x, steps = steps, bottom = top, previous = incoming }
                depth = math.max(depth, #steps)
                questLine(x, y, x, top, incoming)
            end
            local bottom, nodeWidth = top, math.min(250, width)
            for position = 1, depth do
                local height = 0
                for index = start, finish do
                    local step = row[index].steps[position]
                    if step and not step.peers then
                        height = math.max(height, measureQuestNode(step.first, nodeWidth))
                    end
                end
                for index = start, finish do
                    local lane = row[index]
                    local step = lane.steps[position]
                    if step then
                        questLine(lane.x, lane.bottom, lane.x, top, lane.previous)
                        if step.peers then
                            lane.bottom = layoutParallel(step, step.peers, width, lane.x, top, lane.previous)
                        else
                            lane.bottom = placeQuestNode(step.first, nodeWidth, height, lane.x, top)
                        end
                        lane.previous = step
                        bottom = math.max(bottom, lane.bottom)
                    end
                end
                top = bottom + 24
            end
            bottom = bottom + 12
            local rightmost = row[finish].x
            questLine(wrapped and left or leftmost, y, rightmost, y, incoming)
            questLine(leftmost, bottom, wrapped and right or rightmost, bottom, block)
            for index = start, finish do
                local lane = row[index]
                questLine(lane.x, lane.bottom, lane.x, bottom, lanes[index])
            end
            firstExit = firstExit or bottom
            if finish == #lanes then
                if wrapped then
                    -- The two rails connect wrapped rows to the same split and join.
                    questLine(left, firstEntry, left, y, incoming)
                    questLine(right, firstExit, right, bottom, block)
                end
                return bottom
            end
            y = bottom + 12
        end
    end

    local function layoutQuestNodes(guide, textWidth, scrollHeight)
        local sections, branches = guide.sections, guide.branches
        local columnCount = branches and #branches or 1
        local columnWidth = textWidth / columnCount
        local columns, depth = {}, 0
        for column = 1, columnCount do columns[column] = {} end
        connectorCount = 0
        local index = 1
        while index <= #sections do
            local section = sections[index]
            local column = section.branch or 1
            local block = { first = index, last = index }
            local lanes = {}
            if section.parallelGroup then
                local lastLane
                repeat
                    local member = sections[block.last]
                    if not lastLane or member.parallelLane ~= lastLane.id or not member.parallelLane then
                        lastLane = { id = member.parallelLane, first = block.last }
                        lanes[#lanes + 1] = lastLane
                    end
                    lastLane.last = block.last
                    if member.parallelPeers then lastLane.nested = true end
                    local following = sections[block.last + 1]
                    if not following or following.parallelGroup ~= section.parallelGroup
                        or (following.branch or 1) ~= column then break end
                    block.last = block.last + 1
                until false
            end
            block.lanes = lanes
            local path = columns[column]
            path[#path + 1] = block
            depth = math.max(depth, #path)
            index = block.last + 1
        end
        local columnEnds, height, edgeStem = {}, 0, false
        local laneWidth = math.max(1, columnWidth - 12)
        local nodeWidth = math.min(250, laneWidth)
        local y = branches and 34 or 0
        for position = 1, depth do
            local nodeHeight = 0
            for _, path in ipairs(columns) do
                local block = path[position]
                if block and block.first == block.last then
                    nodeHeight = math.max(nodeHeight, measureQuestNode(block.first, nodeWidth))
                end
            end
            for column, path in ipairs(columns) do
                local block = path[position]
                if block then
                    local center = columnWidth * (column - .5)
                    local previous = columnEnds[column]
                    if previous then questLine(center, previous.bottom, center, y, previous) end
                    if #block.lanes > 1 then
                        block.bottom = layoutParallel(block, block.lanes, columnWidth, center, y, previous)
                    elseif block.first == block.last then
                        block.bottom = placeQuestNode(block.first, nodeWidth, nodeHeight, center, y)
                    else
                        block.bottom = layoutQuestLane(block.lanes[1], laneWidth, center, y, previous)
                    end
                    columnEnds[column] = block
                    height = math.max(height, block.bottom)
                end
            end
            y = height + 24
        end
        if branches then
            for column, path in ipairs(columns) do
                local node = path[1] and rows[path[1].first]
                if node then
                    if not node.branchTitle then
                        node.branchTitle = ui.text(node.button, 0, 0, 1, 32, 13, "", ui.gold)
                        node.branchTitle:SetJustifyH("CENTER")
                    end
                    node.branchTitle:ClearAllPoints()
                    node.branchTitle:SetPoint("TOP", questLines, "TOPLEFT", columnWidth * (column - .5), 0)
                    node.branchTitle:SetWidth(nodeWidth)
                    node.branchTitle:SetText(atlas.dataName(branches[column]))
                    node.branchTitle:Show()
                end
            end
        end
        for column, last in pairs(columnEnds) do
            if #last.lanes > 1 then
                local center = columnWidth * (column - .5)
                questLine(center, last.bottom, center, last.bottom + 8, last)
                edgeStem = true
            end
        end
        for i = connectorCount + 1, #connectors do connectors[i]:Hide() end
        local top = math.max(edgeStem and 10 or 8, math.floor((scrollHeight - height) / 2))
        questLines:ClearAllPoints()
        questLines:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -top)
        questLines:SetSize(textWidth, math.max(1, height))
        questLines:Show()
        for i = 1, #sections do
            local node = rows[i]
            node.button:ClearAllPoints()
            node.button:SetPoint("TOP", content, "TOPLEFT", node.x, -top - node.offset)
        end
        refreshConnectorColors()
        return height + top * 2
    end

    function window:layout(openSection)
        if not self.guide then return end
        local width, height = self:GetSize()
        title:SetWidth(math.max(1, width - 81))
        if self.folded then return end
        local textWidth = math.max(70, width - 42)
        local scrollHeight = math.max(1, height - (rows == noteRows and 74 or 62))
        local offset = openSection and 0 or scroll:GetVerticalScroll()
        rule:SetWidth(width - 28)
        scroll:SetSize(textWidth, scrollHeight)
        local y = 0
        if rows == questNodes then
            y = layoutQuestNodes(self.guide, textWidth, scrollHeight)
        else
            connectorCount = 0
            questLines:Hide()
            for i, section in ipairs(self.guide.sections) do
                local row = rows[i]
                if i == openSection then offset = y end
                row.button:ClearAllPoints()
                row.button:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
                row.button:SetWidth(textWidth)
                row.heading:SetSize(math.max(1, textWidth - 84), 0)
                local headingHeight = math.max(28, math.ceil(row.heading:GetStringHeight()) + 8)
                row.heading:SetHeight(headingHeight)
                row.button:SetHeight(headingHeight)
                row.number:SetHeight(headingHeight)
                row.mark:SetText(expanded[i] and "-" or "+")
                y = y + headingHeight + 4
                row.body:SetShown(expanded[i] == true)
                if expanded[i] then
                    if not row.caption then row.caption = noteCaption(row, i) end
                    row.body:ClearAllPoints()
                    row.body:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -y - 3)
                    row.body:SetSize(textWidth - 16, 0)
                    row.body:SetText(row.caption)
                    local bodyHeight = math.ceil(row.body:GetStringHeight()) + 4
                    row.body:SetHeight(bodyHeight)
                    y = y + bodyHeight + 12
                end
            end
        end
        content:SetSize(textWidth, math.max(y, scrollHeight))
        scroll:UpdateScrollChildRect()
        range = math.max(0, y - scrollHeight)
        slider:SetMinMaxValues(0, math.max(1, range))
        offset = math.min(range, offset)
        slider:SetValue(offset)
        scroll:SetVerticalScroll(offset)
        slider:SetShown(range > 0)
    end
    window:SetScript("OnSizeChanged", function(self) self:layout() end)

    local function setFolded(folded)
        anchorTopLeft(window)
        if folded then
            window.fullWidth, window.fullHeight = window:GetSize()
            window.savedScroll = scroll:GetVerticalScroll()
        end
        window.folded = folded
        shareHint:Hide()
        window:SetResizable(not folded)
        plus:SetShown(folded)
        rule:SetShown(not folded)
        scroll:SetShown(not folded)
        grip:SetShown(not folded)
        if folded then
            slider:Hide()
            window:SetResizeBounds(1, 1)
            window:SetSize(math.min(UIParent:GetWidth(), math.max(220, math.min(420, title:GetUnboundedStringWidth() + 85))), 38)
        else
            window:SetSize(window.fullWidth, window.fullHeight)
            window:layout()
            slider:SetValue(math.min(range, window.savedScroll or 0))
        end
        leaveFold()
    end
    fold:SetScript("OnClick", function() setFolded(not window.folded) end)
    function window:expand() if self.folded then setFolded(false) end end

    local missingHeadings
    local function readQuestHeading(index)
        local row = rows[index]
        local missing = {}
        local heading = ui.questProgressHeading(row.section, missing)
        missingHeadings[index] = next(missing) and missing or nil
        if row.heading:GetText() == heading then return end
        row.heading:SetText(heading)
        if GameTooltip:IsOwned(row.button) then showQuestTooltip(row) end
        return true
    end
    local function refreshMissingHeadings(retry)
        if not missingHeadings then return end
        local changed, requested = false, {}
        for index in pairs(missingHeadings) do
            if readQuestHeading(index) then changed = true end
            if retry then
                for id in pairs(missingHeadings[index] or {}) do
                    if not requested[id] then
                        requested[id] = true
                        atlas.retryMissingQuestTitle(id)
                    end
                end
            end
        end
        if changed then queueLayout() end
    end

    window:SetScript("OnShow", function(self)
        self:RegisterEvent("ITEM_DATA_LOAD_RESULT")
        self:RegisterEvent("SPELL_DATA_LOAD_RESULT")
        self:RegisterEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
        self:RegisterEvent("RECEIVED_ACHIEVEMENT_LIST")
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:RegisterEvent("BAG_UPDATE_DELAYED")
        self:RegisterEvent("QUEST_DATA_LOAD_RESULT")
        self:RegisterEvent("QUEST_LOG_UPDATE")
        self:RegisterEvent("QUEST_TURNED_IN")
    end)
    window:SetScript("OnHide", function(self)
        shareHint:Hide()
        self:UnregisterAllEvents()
        self:StopMovingOrSizing()
        ui.hideTooltipIn(self)
        onVisibilityChanged()
    end)
    window:SetScript("OnEvent", function(self, event, id, success)
        if not self.guide then return end
        if event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN" or event == "BAG_UPDATE_DELAYED" then
            if self.hasQuestProgress and not self.questProgressQueued then
                self.questProgressQueued = true
                C_Timer.After(0, function()
                    self.questProgressQueued = nil
                    if not self:IsShown() or not self.hasQuestProgress then return end
                    refreshMissingHeadings()
                    refreshCompletion()
                end)
            end
            return
        end
        if event == "MOUNT_JOURNAL_SEARCH_UPDATED" then invalidate("mount"); return end
        if event == "RECEIVED_ACHIEVEMENT_LIST" then invalidate("achievement"); return end
        if event == "PLAYER_ENTERING_WORLD" then invalidate("zone"); return end
        if issecretvalue and (issecretvalue(id) or issecretvalue(success)) then return end
        if type(id) ~= "number" or success ~= true then return end
        if event == "ITEM_DATA_LOAD_RESULT" then invalidate("item", id); return end
        if event == "SPELL_DATA_LOAD_RESULT" then invalidate("spell", id); return end
        if event == "QUEST_DATA_LOAD_RESULT" then
            invalidate("quest", id)
            if not self.hasQuestProgress then return end
            for i, section in ipairs(self.guide.sections) do
                local row = rows[i]
                local matches = row.progressQuest and row.progressQuest.id == id
                for _, alternative in ipairs(row.progressAlternatives or {}) do
                    if alternative.progressQuest.id == id then matches = true; break end
                end
                if matches then
                    if not readQuestHeading(i) and GameTooltip:IsOwned(row.button) then showQuestTooltip(row) end
                    queueLayout()
                end
            end
            return
        end
    end)
    function window:open(mount, guide)
        shareHint:Hide()
        ui.hideTooltipIn(self)
        if self.folded then setFolded(false) end
        local progressView = guide.entry == "questProgress"
        local newRows = progressView and questNodes or noteRows
        local sizeKey = guide.branches and "branches" or newRows
        if self.sizeKey ~= sizeKey then
            if self.guide then
                self.viewSizes = self.viewSizes or {}
                self.viewSizes[self.sizeKey] = { self:GetSize() }
            end
            local saved = self.viewSizes and self.viewSizes[sizeKey]
            local sw, sh = UIParent:GetSize()
            local w = math.min(saved and saved[1] or (guide.branches and 590 or progressView and 385 or 570), sw - 12)
            local h = math.min(saved and saved[2] or (guide.branches and 390 or progressView and 215 or 450), sh - 12)
            if self.guide then anchorTopLeft(self) end
            self:SetResizeBounds(1, 1)
            self:SetSize(w, h)
        end
        if not self.guide then
            local sw, sh = UIParent:GetSize()
            local w, h = self:GetSize()
            local cx, cy = card:GetCenter()
            local scale = card:GetEffectiveScale() / UIParent:GetEffectiveScale()
            self:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", (cx and cx * scale or sw / 2) - w / 2,
                (cy and cy * scale or sh / 2) + h / 2)
        end
        for _, row in ipairs(rows) do
            row.button:Hide()
            if row.body then row.body:Hide() end
        end
        rows, self.sizeKey = newRows, sizeKey
        references = {}
        self.guide, self.mount, content.guideMount = guide, mount, mount
        self.hasQuestProgress = progressView
        missingHeadings = progressView and {} or nil
        title:SetText(L(progressView and "Этапы задания" or "Примечание") .. " — " .. atlas.displayMountName(mount))
        local english = atlas.getLocale() ~= "ruRU"
        local points = atlas.mountGuidePoints(mount)
        local firstIncomplete
        for i, section in ipairs(guide.sections) do
            local row = rows[i] or (progressView and makeQuestNode() or makeRow(i))
            rows[i], row.caption, expanded[i] = row, nil, false
            row.section = section
            if not progressView then indexReferences(i, section, points) end
            row.guidePoints, row.guidePointIndices = nil, nil
            row.progressQuest = progressView and section.progressQuest or nil
            row.progressAlternatives = progressView and section.progressAlternatives or nil
            row.point = points and row.progressQuest and points[row.progressQuest.point]
            if row.progressQuest and not row.point then
                for _, point in ipairs((atlas.questGiverWaypoints or {})[row.progressQuest.id] or {}) do
                    if not point.faction or UnitFactionGroup("player") == point.faction then
                        row.point = point
                        break
                    end
                end
            end
            row.button:Show()
            if progressView then readQuestHeading(i)
            else row.heading:SetText(english and section.englishTitle or section.title) end
            local complete = updateRowCompletion(row)
            if not progressView and not complete and not firstIncomplete then firstIncomplete = i end
        end
        if not progressView then expanded[firstIncomplete or 1] = true end
        self:Show()
        if missingHeadings and next(missingHeadings) then
            local selection = missingHeadings
            C_Timer.After(2, function()
                if missingHeadings ~= selection or not window:IsVisible() or not next(selection) then return end
                refreshMissingHeadings(true)
                if next(selection) then
                    C_Timer.After(4, function()
                        if missingHeadings == selection and window:IsVisible() then refreshMissingHeadings() end
                    end)
                end
            end)
        end
        self:layout(firstIncomplete or 1)
        onVisibilityChanged()
    end
    return window
end
