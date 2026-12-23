local _, atlas = ...
local ui, L = atlas.ui, atlas.L

-- Keep the icon separate from the native quest link, but on the same line.
local questIcons = {
    personal = "|A:ui-questtracker-tracker-check:0:0|a",
    warband = "|A:warband-completed-icon:0:0|a",
}
function ui.markGuideQuestLinks(text, marks)
    if not next(marks) then return text end
    return (text:gsub("(|Hquest:(%d+))", function(link, id)
        local state = marks[tonumber(id)]
        if state then
            return ("|Hpawatlasquestmark:%s:%s|h%s|h\194\160"):format(id, state, questIcons[state]) .. link
        end
    end))
end

-- Inline links can stay cached after a lost event or a successful event that
-- arrived before the title. Share a bounded recovery sequence across open rows.
function ui.watchGuideQuestTitles(window, references, text, invalidate)
    if not references.quest or not text:find("|Hquest:", 1, true) then return end
    local checks = window.questTitleChecks
    for linkText, rawID, label in text:gmatch("(|Hquest:(%d+):[^|]*|h%[(.-)%]|h)") do
        local id = tonumber(rawID)
        local sections = references.quest[id]
        if sections and not checks[id] and (label == atlas.questPlaceholder(id) or label == atlas.questTitleBackup(id)) then
            checks[id] = true
            local token = "|Hquest:" .. rawID .. ":"
            local displayed = linkText
            local attempts = 0
            local function check()
                if window.questTitleChecks ~= checks then return end
                local visible = false
                for row in pairs(sections) do
                    -- Another quest in the same row may already have queued a redraw.
                    if not row.caption or row.caption:find(token, 1, true) then
                        if window:IsVisible() and not window.folded
                            and (row.body:IsShown() or row.collectionLine and row.button:IsShown()) then
                            visible = true
                        else
                            row.caption = nil
                        end
                    end
                end
                if not visible then checks[id] = nil; return end
                attempts = attempts + 1
                if attempts <= 2 then atlas.retryMissingQuestTitle(id) end
                local link, native = atlas.sourceQuestReference(id)
                local updated = link and link:match("|Hquest:[^|]*|h.-|h")
                if updated and updated ~= displayed then
                    displayed = updated
                    invalidate("quest", id)
                end
                if native then checks[id] = nil; return end
                if attempts <= 2 then C_Timer.After(5, check) end
            end
            C_Timer.After(2, check)
        end
    end
end

function ui.questMarkTooltipLines(section, personalMark)
    local finishers, count = atlas.warbandQuestFinishers(section, personalMark)
    if not finishers then return end
    GameTooltip:AddLine(ACCOUNT_COMPLETED_QUEST_NOTICE or L("UI_WARBAND_QUEST_COMPLETE"), 1, 1, 1, true)
    if count == 0 then return end
    GameTooltip:AddLine(" ")
    ui.tooltipLine(L("UI_COMPLETED_BY"), 1, 1, 1)
    for _, character in ipairs(finishers) do
        local label = ui.classColoredName(character.name, character.class)
        if character.realm and character.realm ~= "" and character.realm ~= "—" then label = label .. " — " .. character.realm end
        GameTooltip:AddLine(ui.inlineClassIcon(character.class) .. " " .. label, 1, 1, 1, true)
    end
    if count > #finishers then ui.tooltipLine(L("UI_AND_MORE", count - #finishers), unpack(ui.muted)) end
end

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
    window:SetFrameStrata("MEDIUM")
    window:SetToplevel(true)
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:SetResizable(true)
    ui.captureWindowMouse(window)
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
    title:SetWordWrap(false)
    title:SetMaxLines(1)
    local function widthForTitle()
        return math.ceil(title:GetUnboundedStringWidth()) + 85
    end
    header.atlasMountGuide = true
    header:SetScript("OnEnter", function()
        if title:GetUnboundedStringWidth() > title:GetWidth() then
            ui.setTooltipOwner(header)
            ui.tooltipTitle(title:GetText())
            ui.showTooltip(header)
        end
    end)
    header:SetScript("OnLeave", function()
        if GameTooltip:IsOwned(header) then GameTooltip:Hide() end
    end)
    local close = ui.crossButton(window, 0, 0, 24, 24, function() window:Hide() end, "UI_CLOSE")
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
        ui.tooltipTitle(L(window.folded and "UI_EXPAND" or "UI_MINIMIZE"))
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
    local shareHint = ui.text(window, 0, 0, 1, 18, 11, ui.shareHintText, ui.muted)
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
    local resizeElapsed, resizePending
    local function stopSizing()
        if not resizeElapsed then return end
        window:StopMovingOrSizing()
        grip:SetScript("OnUpdate", nil)
        resizeElapsed = nil
        if resizePending and window:IsShown() then window:layout(nil, true) end
        resizePending = nil
    end
    local function updateSizing(_, elapsed)
        if not IsMouseButtonDown("LeftButton") then stopSizing(); return end
        resizeElapsed = resizeElapsed + elapsed
        if resizePending and resizeElapsed >= 1 / 30 then
            resizeElapsed = 0
            window:layout(nil, true)
        end
    end
    grip:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        anchorTopLeft(window)
        local w, h = UIParent:GetSize()
        local minW, minH = math.min(365, w), math.min(215, h)
        window:SetResizeBounds(minW, minH, math.max(minW, w - window:GetLeft()), math.max(minH, window:GetTop()))
        resizeElapsed = 0
        grip:SetScript("OnUpdate", updateSizing)
        window:StartSizing("BOTTOMRIGHT")
    end)
    grip:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then stopSizing() end
    end)
    grip:SetScript("OnHide", stopSizing)

    local noteRows, questNodes, expanded = {}, {}, {}
    local rows = noteRows
    local collectionHeaders, openCollectionList = {}, nil
    local introduction = {}
    local questLines = CreateFrame("Frame", nil, content)
    local connectors, connectorCount = {}, 0
    local references, questMarks = {}, {}
    local function trackReference(kind, id, row)
        local byID = references[kind] or {}
        references[kind] = byID
        local sections = byID[id] or {}
        byID[id] = sections
        sections[row] = true
    end
    local function indexReferences(row, points)
        local titlePoint = row.section.npcTitle and points and points[row.section.point]
        if titlePoint then trackReference("npc", titlePoint.npc, row) end
        atlas.forEachMountGuideReference(row.section, points, function(kind, id)
            trackReference(kind, id, row)
        end)
    end

    local refreshCollection
    local function queueLayout()
        if window.refreshQueued or window.folded and not window.collectionQueued then return end
        window.refreshQueued = true
        C_Timer.After(0, function()
            if window.collectionQueued and window:IsShown() and window.guide.collection then refreshCollection() end
            window.refreshQueued, window.collectionQueued = nil, nil
            if window:IsShown() then window:layout() end
        end)
    end
    local function invalidate(kind, id)
        local byID = references[kind]
        if not byID or rows ~= noteRows or not window:IsShown() then return end
        local function clear(sections)
            for row in pairs(sections) do
                -- A collapsed step has a visible heading even before its body is rendered.
                if kind == "npc" and row.section.npcTitle then
                    row.heading:SetText(atlas.mountGuideSectionTitle(row.section, window.guide.points))
                    queueLayout()
                end
                if row.caption then
                    row.caption = nil
                    if row.body:IsShown() or row.collectionLine and row.button:IsShown() then queueLayout() end
                end
            end
        end
        if id == nil then
            for _, sections in pairs(byID) do clear(sections) end
        elseif byID[id] then clear(byID[id]) end
    end
    atlas.guideEntityLoaded = invalidate

    -- One state per linked quest, independent of the enclosing step's manual or automatic mark.
    local function refreshQuestLinks()
        if rows ~= noteRows or not references.quest then return end
        local observation = {}
        for id in pairs(references.quest) do
            local state = atlas.guideQuestLinkState(id, observation)
            if questMarks[id] ~= state then
                questMarks[id] = state
                invalidate("quest", id)
            end
        end
    end

    local function noteCaption(row, sectionIndex)
        local points = atlas.mountGuidePoints(window.mount)
        local text = ui.scaleInlineIcons(atlas.mountGuideSectionText(window.mount, row.section))
        ui.watchGuideQuestTitles(window, references, text, invalidate)
        text = ui.markGuideQuestLinks(text, questMarks)
        -- A mount link uses its teaching spell, whose data can arrive after its journal entry.
        for spellID in text:gmatch("|Hspell:(%d+)") do
            trackReference("spell", tonumber(spellID), row)
        end
        if not sectionIndex then return text end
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
        if not payload or tooltip:NumLines() == 0 then
            if not tooltip:IsOwned(row.button) then ui.setTooltipOwner(row.button) end
            tooltip:ClearLines()
            if row.progressAlternatives then
                tooltip:AddLine(heading, ui.paper[1], ui.paper[2], ui.paper[3], true)
            else
                ui.tooltipTitle(heading)
            end
        end
        ui.showTooltip(row.button)
    end

    local function showQuestMarkTooltip(row)
        ui.setTooltipOwner(row.markTarget)
        GameTooltip:ClearLines()
        ui.questMarkTooltipLines(row.section, row.check:IsShown())
        ui.showTooltip(row.markTarget)
    end

    local function showCheckTooltip(check)
        ui.setTooltipOwner(check)
        ui.tooltipTitle(L(check.manual and "UI_MANUALLY" or "UI_AUTOMATICALLY"))
        ui.showTooltip(check)
    end

    local function updateRowCompletion(row, observation)
        local complete, manual, warband
        if rows == noteRows then
            if row.collectionLine then complete = atlas.guideAutoMarksEnabled() and row.collected
            else complete, manual = atlas.guideStepMarked(window.mount.id, row.section, observation) end
            local check = row.check
            check.manual = manual
            if complete then
                check.icon:SetVertexColor(unpack(manual and ui.gold or ui.completedStatus))
                if GameTooltip:IsShown() and GameTooltip:IsOwned(check) then showCheckTooltip(check) end
            end
        else
            complete = atlas.progressGuideSectionCompleted(row.section, observation, true) == true
            complete, warband = atlas.warbandQuestNodeState(row.section, complete, observation)
            row.warbandCheck:SetShown(warband)
        end
        local finished = complete or row.collected and not manual
        local struck = row.group ~= nil and row.collected == true
        if row.struck ~= struck then
            row.struck = struck
            if not struck then
                for _, stripe in ipairs(row.strikes or {}) do stripe:Hide() end
            end
            if row.group and row.leaf and row.button:IsVisible() then queueLayout() end
        end
        local alpha = finished and .60 or 1
        row.check:SetShown(complete)
        if row.markTarget then
            row.markTarget:SetSize((warband and row.warbandCheck or row.check):GetSize())
            row.markTarget:SetShown(complete or warband)
            if GameTooltip:IsOwned(row.markTarget) then showQuestMarkTooltip(row)
            elseif GameTooltip:IsOwned(row.button) then showQuestTooltip(row) end
        end
        row.heading:SetAlpha(alpha)
        if row.skin then
            row.skin:setColor(complete and ui.muted or nil)
            row.icon:SetAlpha(alpha)
        else
            row.number:SetAlpha(alpha)
            if row.body then row.body:SetAlpha(alpha) end
            if row.leaf then row.leaf:SetAlpha(row.group and 1 or alpha) end
        end
        return complete, manual
    end

    local function hasStepActions(row)
        if not row.collectionLine then return true end
        return row.group ~= nil and row.guidePoints ~= nil and #row.guidePoints > 1
    end

    -- Rows are reused across guides. Keep hover and inline links on passive lines.
    local function setStepClicks(row)
        local active = hasStepActions(row)
        if row.clickable == active then return end
        row.clickable = active
        if active then
            row.button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            row.check:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        else
            row.button:RegisterForClicks()
            row.check:RegisterForClicks()
        end
    end

    local function showStepMenu(row)
        if not hasStepActions(row) then return end
        local mountID, section = window.mount.id, row.section
        MenuUtil.CreateContextMenu(row.button, function(_, menu)
            if row.group then
                for _, point in ipairs(row.guidePoints) do
                    if point ~= window.guide.points[section.point] then
                        menu:CreateButton(atlas.pointTargetLabel(point), function()
                            if window.mount.id == mountID and row.section == section then
                                setFooter(ui.waypointAction({ id = mountID, inlineWaypoint = true }, point, nil, "LeftButton"))
                            end
                        end)
                    end
                end
                return
            end
            local marked, manual = atlas.guideStepMarked(mountID, section)
            local function apply(value)
                if not row.button:IsVisible() or rows ~= noteRows or row.section ~= section or window.mount.id ~= mountID then return end
                atlas.setGuideStepMarked(mountID, section, value)
                updateRowCompletion(row)
            end
            menu:CreateButton(L(marked and "SOURCE_INCOMPLETE" or "SOURCE_COMPLETED"), function() apply(not marked) end)
            if manual then
                menu:CreateButton(L("UI_CLEAR_MANUAL_MARK"), function() apply(nil) end)
            end
        end)
    end

    local function makeNoteHeader(i, toggle)
        local button = ui.place(CreateFrame("Button", nil, content), content, 0, 0, 1, 22)
        local number = ui.text(button, 9, 0, 26, 22, 13, tostring(i), ui.muted, true)
        local heading = ui.text(button, 36, 0, 1, 22, 15, "", ui.gold, true)
        heading.atlasGameText = true
        heading:SetMaxLines(0)
        local mark = button:CreateTexture(nil, "ARTWORK")
        mark:SetAtlas("common-button-list-plus", true)
        mark:SetPoint("CENTER", button, "RIGHT", -16, 0)
        local check = CreateFrame("Button", nil, button)
        check.atlasMountGuide = true
        check.icon = ui.check(check, 0, 0)
        check.icon:SetDesaturated(true)
        check.icon:Show()
        check:SetSize(check.icon:GetSize())
        local background = button:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints()
        background:SetAtlas("common-button-list-collapseExpand")
        local hover = button:CreateTexture(nil, "HIGHLIGHT")
        hover:SetAllPoints()
        hover:SetAtlas("common-button-list-collapseExpand")
        hover:SetBlendMode("ADD")
        hover:SetAlpha(.4)
        local row = { button = button, number = number, heading = heading, mark = mark, check = check, background = background, hover = hover }
        local pulse
        local function resetPress()
            if not pulse then return end
            ui.stopTransition(button)
            pulse:SetAlpha(0)
            mark:SetPoint("CENTER", button, "RIGHT", -16, 0)
        end
        local function animatePress(isOpen)
            if ui.reduceMotion then
                resetPress()
                return
            end
            if not pulse then
                pulse = button:CreateTexture(nil, "BORDER")
                pulse:SetAllPoints()
                pulse:SetAtlas("common-button-list-collapseExpand")
                pulse:SetBlendMode("ADD")
            end
            local direction = isOpen and -1 or 1
            ui.transition(button, .16, function(t)
                local remaining = 1 - t
                pulse:SetAlpha(.32 * remaining)
                mark:SetPoint("CENTER", button, "RIGHT", -16, direction * 2 * remaining)
            end)
        end
        local function clickStep(owner, mouseButton)
            if row.linkHovered then return end
            if mouseButton == "RightButton" then showStepMenu(row)
            elseif mouseButton == "LeftButton" then
                local isOpen = toggle()
                if owner == button and isOpen ~= nil then animatePress(isOpen) end
            end
        end
        local function enterStep(owner)
            local actions = hasStepActions(row)
            if actions then shareHint:SetText(L("UI_PLAN_ACTIONS_HINT")) end
            shareHint:SetShown(actions)
            if owner == check then showCheckTooltip(check)
            elseif row.group and not row.linkHovered then
                local hint = atlas.getLocale() == "enUS" and row.section.englishHint or row.section.hint
                if not hint then return end
                ui.setTooltipOwner(owner)
                GameTooltip:ClearLines()
                if row.section.storyAchievement then
                    local progress = atlas.delveStoryProgress(row.section.storyAchievement)
                    if progress then
                        ui.tooltipLine(L("UI_STORIES_COMPLETED", progress.completed, #progress.lines), unpack(ui.gold))
                        for _, line in ipairs(progress.lines) do ui.tooltipLine(line, 1, 1, 1, true) end
                    else
                        ui.tooltipLine(RETRIEVING_DATA or L("UI_NO_DATA"), unpack(ui.muted))
                    end
                    GameTooltip:AddLine(" ")
                elseif row.collected then
                    ui.tooltipLine(L("UI_ITEMS_COLLECTED"), unpack(ui.completedStatus))
                end
                ui.tooltipSourceText(atlas.sourceGuideText(window.mount, hint, window.guide.points))
                ui.showTooltip(owner)
            end
        end
        local function leaveStep(owner)
            shareHint:Hide()
            if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
        end
        setStepClicks(row)
        for _, owner in ipairs({ button, check }) do
            owner:EnableMouseWheel(true)
            owner:SetScript("OnMouseWheel", scrollGuide)
            owner:SetScript("OnClick", clickStep)
            owner:SetScript("OnEnter", enterStep)
            owner:SetScript("OnLeave", leaveStep)
        end
        button:SetScript("OnHide", resetPress)
        check:SetScript("OnHide", function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
        return row
    end

    local function makeRow(i)
        local row = makeNoteHeader(i, function()
            if window.guide.collection then return end
            expanded[i] = not expanded[i]
            window:layout()
            return expanded[i]
        end)
        local body = ui.text(content, 0, 0, 1, 0, 14, "", ui.paper, true)
        body.atlasGameText = true
        body.atlasWrapLinks = true
        body:SetJustifyV("TOP")
        body:SetMaxLines(0)
        row.body = body
        return row
    end

    local hoveredQuestOwner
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
        local warbandCheck = ui.check(button, 0, 0)
        warbandCheck:ClearAllPoints()
        warbandCheck:SetPoint("CENTER", check, "CENTER")
        if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("warband-completed-icon") then
            warbandCheck:SetAtlas("warband-completed-icon", false)
            warbandCheck:SetSize(24, 28)
        end
        warbandCheck:SetAlpha(.75)
        local markTarget = CreateFrame("Button", nil, button)
        markTarget.atlasMountGuide = true
        markTarget:SetPoint("CENTER", check, "CENTER")
        markTarget:Hide()
        local node = { button = button, heading = heading, icon = icon, check = check,
            warbandCheck = warbandCheck, markTarget = markTarget }
        local function enterNode(owner)
            hoveredQuestOwner = owner
            if owner == markTarget then showQuestMarkTooltip(node) else showQuestTooltip(node) end
            shareHint:SetText(ui.shareHintText)
            shareHint:Show()
        end
        local function leaveNode(owner)
            if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
            if hoveredQuestOwner == owner then
                hoveredQuestOwner = nil
                shareHint:Hide()
            end
        end
        local function clickNode()
            if IsShiftKeyDown() then
                local function share(quest)
                    atlas.linkSource("quest:" .. quest.id, button)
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
        end
        for _, owner in ipairs({ button, markTarget }) do
            owner:RegisterForClicks("LeftButtonUp")
            owner:EnableMouseWheel(true)
            owner:SetScript("OnMouseWheel", scrollGuide)
            owner:SetScript("OnClick", clickNode)
            owner:SetScript("OnEnter", enterNode)
            owner:SetScript("OnLeave", leaveNode)
        end
        markTarget:SetScript("OnHide", leaveNode)
        button:SetScript("OnHide", function(self)
            leaveNode(self)
            atlas.cancelPendingLink(self)
        end)
        node.skin = ui.flatButtonSkin(button)
        return node
    end

    local function makeCollectionHeader(index)
        return makeNoteHeader(index, function()
            openCollectionList = openCollectionList ~= index and index or nil
            window:layout(-index)
            return openCollectionList == index
        end)
    end

    local function readCollectionProgress()
        local observation = { account = {}, character = {} }
        for i, group in ipairs(window.guide.collection.groups) do
            local count, total = atlas.guideCollectionProgress(window.guide, group, observation)
            local title = atlas.mountGuideSectionTitle(group)
            collectionHeaders[i + 1].heading:SetText(("%s (%s/%d)"):format(title, count or "?", total))
        end
        local owner = GameTooltip:IsShown() and GameTooltip:GetOwner()
        for i, section in ipairs(window.guide.sections) do
            local row = rows[i]
            local wasCollected = row.collected
            row.collected = atlas.progressGuideSectionCompleted(section, observation) == true
            -- A story can change while the entrance itself is still incomplete.
            if row.group and owner == row.button and not row.linkHovered
                and (wasCollected ~= row.collected or section.storyAchievement
                    or section.hint and section.hint:find("{story:", 1, true)) then
                owner:GetScript("OnEnter")(owner)
            end
        end
    end

    local function refreshQuestRows()
        local observation = { character = {}, questScope = {} }
        for i = 1, #window.guide.sections do
            updateRowCompletion(rows[i], observation)
        end
    end

    refreshCollection = function()
        readCollectionProgress()
        refreshQuestRows()
    end

    function atlas.refreshOpenGuideMarks()
        if window:IsShown() and window.guide and rows == noteRows then
            refreshQuestRows()
            refreshQuestLinks()
        end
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

    function atlas.refreshOpenWarbandQuestNodes()
        if not window:IsShown() or not window.guide then return end
        if rows == questNodes then refreshCompletion() else refreshQuestLinks() end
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

    local noteMeasure = content:CreateFontString(nil, "ARTWORK")
    noteMeasure:Hide()
    local function measureNoteText(text)
        noteMeasure:SetText(text)
        return noteMeasure:GetUnboundedStringWidth()
    end
    local function placeNoteCheck(check, label)
        local width, length = label:GetWidth(), label:GetUnboundedStringWidth()
        local text = label:GetText() or ""
        check:ClearAllPoints()
        if length <= width and not text:find("[\r\n]") and not text:find("|n", 1, true) then
            check:SetPoint("LEFT", label, "LEFT", math.ceil(length) + 3, 0)
            return
        end
        noteMeasure:SetFont(label:GetFont())
        local wrapped = ui.wrapInlineResources(text, width, measureNoteText):gsub("|n", "\n")
        local last = wrapped:match("([^\r\n]*)$") or ""
        local x = math.ceil(math.min(width, measureNoteText(last))) + 3
        local padding = label:GetHeight() - label:GetStringHeight()
        local bottom = label:GetJustifyV() == "TOP" and padding or padding / 2
        check:SetPoint("LEFT", label, "BOTTOMLEFT", x, bottom + noteMeasure:GetStringHeight() / 2)
    end
    local function placeNoteHeader(row, textWidth, y, isOpen)
        row.button:ClearAllPoints()
        row.button:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
        row.button:SetWidth(textWidth)
        row.heading:SetSize(math.max(1, textWidth - 84), 0)
        local headingHeight = math.max(22, math.ceil(row.heading:GetStringHeight()) + 6)
        row.heading:SetHeight(headingHeight)
        placeNoteCheck(row.check, row.heading)
        row.button:SetHeight(headingHeight)
        row.number:SetHeight(headingHeight)
        row.mark:SetAtlas(isOpen and "common-button-list-minus" or "common-button-list-plus", true)
        return y + headingHeight + 4
    end

    local function layoutNoteRow(i, textWidth, y)
        local row = rows[i]
        y = placeNoteHeader(row, textWidth, y, expanded[i])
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
        return y
    end

    local function struckShardCaption(row, width)
        local leaf = row.leaf
        noteMeasure:SetFont(leaf:GetFont())
        local name = row.shardName
        if measureNoteText(name) > width then name = ui.wrapInlineResources(name, width, measureNoteText) end
        local lines = row.strikes or {}
        row.strikes = lines
        local top, used = 0, 0
        for line in name:gmatch("[^\n]+") do
            used = used + 1
            local stripe = lines[used]
            if not stripe then
                stripe = row.button:CreateTexture(nil, "OVERLAY", nil, 7)
                stripe:SetColorTexture(.67, .67, .67, .9)
                lines[used] = stripe
            end
            local length = measureNoteText(line)
            local height = noteMeasure:GetStringHeight()
            stripe:ClearAllPoints()
            stripe:SetPoint("TOPLEFT", leaf, "TOPLEFT", 0, -top - math.floor(height / 2))
            stripe:SetSize(math.min(width, length), 1)
            stripe:Show()
            top = top + height
        end
        for index = used + 1, #lines do lines[index]:Hide() end
        return name .. "  " .. row.shardLink:gsub("|c%x%x%x%x%x%x%x%x", "|cffaaaaaa")
    end

    local function layoutCollectionLine(i, number, width, y)
        local row = rows[i]
        local button = row.button
        if not row.leaf then
            local leaf = ui.text(button, 0, 0, 1, 0, 14, "", ui.paper, true)
            leaf.atlasGameText, leaf.atlasWrapLinks = true, true
            leaf:SetJustifyV("TOP")
            leaf:SetMaxLines(0)
            leaf:SetAlpha(row.group and 1 or row.body:GetAlpha())
            row.leaf = leaf
            button.atlasMountGuide, button.guideShareHint = true, shareHint
            button:SetHyperlinksEnabled(true)
            button:SetScript("OnHyperlinkEnter", function(self, link, ...)
                row.linkHovered = true
                content:GetScript("OnHyperlinkEnter")(self, link, ...)
            end)
            button:SetScript("OnHyperlinkLeave", function(self, ...)
                row.linkHovered = nil
                content:GetScript("OnHyperlinkLeave")(self, ...)
                if row.group and self:IsVisible() and self:IsMouseOver() then self:GetScript("OnEnter")(self) end
            end)
            button:SetScript("OnHyperlinkClick", content:GetScript("OnHyperlinkClick"))
            button.guideSectionPoints = function(_, sectionIndex, pointIndex)
                if i ~= sectionIndex or not openCollectionList or not button:IsVisible() then return end
                if row.group and pointIndex == row.section.point then
                    return collectionHeaders[openCollectionList].points
                elseif row.guidePointIndices and row.guidePointIndices[pointIndex] then
                    return row.guidePoints
                end
            end
        end
        if not row.caption then
            local caption = noteCaption(row, i)
            if row.group then
                local point = ("{point:%d}"):format(row.section.point)
                local link = ui.scaleInlineIcons(atlas.sourceGuideText(window.mount, point, window.guide.points))
                link = link:gsub("(|Hpawatlaspoint:%d+:%d+)|h", "%1:" .. i .. "|h")
                row.shardName = ("%d. %s"):format(number, row.heading:GetText())
                row.shardLink = link
                caption = row.heading:GetText() .. "  " .. link
            end
            row.caption = ("%d. %s"):format(number, caption)
        end
        setStepClicks(row)
        button.guideMount = window.mount
        local textWidth = math.max(1, width - 49)
        row.leaf:SetSize(textWidth, 0)
        if row.struck then
            row.leaf:SetTextColor(.67, .67, .67)
            row.leaf:SetText(struckShardCaption(row, textWidth))
        else
            row.leaf:SetTextColor(unpack(ui.paper))
            row.leaf:SetText(row.caption)
        end
        local h = math.ceil(row.leaf:GetStringHeight()) + 3
        row.leaf:SetHeight(h)
        placeNoteCheck(row.check, row.leaf)
        row.leaf:Show()
        row.body:Hide()
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -y)
        button:SetSize(width - 16, h)
        button:Show()
        return y + h
    end

    local function layoutCollection(width, openSection, offset)
        local collection = window.guide.collection
        local groups = collection.groups
        local group = openCollectionList and groups[openCollectionList - 1]
        for i = 1, #window.guide.sections do
            local row = rows[i]
            local visible = openCollectionList ~= nil and row.group == group
            row.button:SetShown(visible)
            if not visible then row.linkHovered = nil end
            row.body:Hide()
        end
        local body = introduction.body
        body:SetShown(openCollectionList == 1)
        local y = 0
        for index = 1, #groups + 1 do
            local header = collectionHeaders[index]
            local active = openCollectionList == index
            if openSection == -index then offset = y end
            header.button:Show()
            y = placeNoteHeader(header, width, y, active)
            if active and index == 1 then
                if not introduction.caption then introduction.caption = noteCaption(introduction) end
                body:SetText(introduction.caption)
                body:ClearAllPoints()
                body:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -y - 4)
                body:SetSize(width - 16, 0)
                local textHeight = math.ceil(body:GetStringHeight()) + 4
                body:SetHeight(textHeight)
                y = y + textHeight + 10
                for i = groups[#groups].last + 1, #window.guide.sections do
                    y = layoutCollectionLine(i, i - groups[#groups].last, width, y)
                end
            elseif active then
                local group = groups[index - 1]
                for i = group.first, group.last do y = layoutCollectionLine(i, i, width, y) end
            end
        end
        return y, offset
    end

    local noteWidth, noteHeight
    function window:layout(openSection, resizeOnly)
        if not self.guide then return end
        resizePending = nil
        local width, height = self:GetSize()
        title:SetWidth(math.max(1, width - 81))
        if self.folded then return end
        local textWidth = math.max(70, width - 42)
        local scrollHeight = math.max(1, height - 74)
        local offset = openSection and 0 or scroll:GetVerticalScroll()
        rule:SetWidth(width - 28)
        scroll:SetSize(textWidth, scrollHeight)
        local y = 0
        if rows == questNodes then
            y = layoutQuestNodes(self.guide, textWidth, scrollHeight)
        elseif resizeOnly and noteWidth == textWidth then
            -- A taller or shorter viewport does not change note line breaks.
            y = noteHeight
        else
            connectorCount = 0
            questLines:Hide()
            if self.guide.collection then
                y, offset = layoutCollection(textWidth, openSection, offset)
            else
                for i = 1, #self.guide.sections do
                    if i == openSection then offset = y end
                    y = layoutNoteRow(i, textWidth, y)
                end
            end
            noteWidth, noteHeight = textWidth, y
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
    window:SetScript("OnSizeChanged", function(self, width, height)
        if not resizeElapsed then self:layout(); return end
        -- Clip immediately, but coalesce expensive link wrapping while dragging.
        scroll:SetSize(math.max(70, width - 42), math.max(1, height - 74))
        resizePending = true
    end)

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
            window:SetSize(math.min(UIParent:GetWidth(), math.max(220, widthForTitle())), 38)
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
        return true
    end
    local function refreshMissingHeadings(retry)
        if not missingHeadings then return end
        local changed, requested = false, {}
        for index in pairs(missingHeadings) do
            if readQuestHeading(index) then
                changed = true
                if GameTooltip:IsOwned(rows[index].button) then showQuestTooltip(rows[index]) end
            end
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
        self:RegisterEvent("CRITERIA_UPDATE")
        self:RegisterEvent("ACHIEVEMENT_EARNED")
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:RegisterEvent("BAG_UPDATE_DELAYED")
        self:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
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
        local criteriaChanged = self.hasLiveCriteria and (event == "CRITERIA_UPDATE" or event == "ACHIEVEMENT_EARNED"
            or event == "RECEIVED_ACHIEVEMENT_LIST")
        if event == "RECEIVED_ACHIEVEMENT_LIST" then invalidate("achievement") end
        if self.guide.collection and (event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN"
            or event == "PLAYER_ENTERING_WORLD" or criteriaChanged) then
            self.collectionQueued = true
            queueLayout()
        end
        if event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN" or event == "BAG_UPDATE_DELAYED"
            or event == "CURRENCY_DISPLAY_UPDATE" or (criteriaChanged and not self.guide.collection) then
            local questEvent = event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN"
            local linked = references.quest and questEvent
                and (atlas.guideAutoMarksEnabled() or atlas.warbandQuestProgressEnabled())
            if questEvent and rows == noteRows and not self.guide.collection and atlas.guideAutoMarksEnabled() then
                self.guideQuestsQueued = true
            end
            local refresh = self.hasQuestProgress and event ~= "CURRENCY_DISPLAY_UPDATE"
                or self.hasLiveProgress and atlas.guideAutoMarksEnabled() or linked or self.guideQuestsQueued
            if refresh and not self.questProgressQueued then
                self.questProgressQueued = true
                C_Timer.After(0, function()
                    self.questProgressQueued = nil
                    local questUpdate = self.guideQuestsQueued
                    self.guideQuestsQueued = nil
                    if not self:IsShown() then return end
                    refreshQuestLinks()
                    local marked = questUpdate and rows == noteRows and atlas.observeGuideQuests(self.mount.id)
                    if not (self.hasQuestProgress or self.hasLiveProgress or marked) then return end
                    refreshMissingHeadings()
                    refreshCompletion()
                end)
            end
            return
        end
        if event == "MOUNT_JOURNAL_SEARCH_UPDATED" then invalidate("mount"); return end
        if event == "PLAYER_ENTERING_WORLD" then invalidate("zone"); refreshQuestLinks(); return end
        if issecretvalue and (issecretvalue(id) or issecretvalue(success)) then return end
        if type(id) ~= "number" or success ~= true then return end
        if event == "ITEM_DATA_LOAD_RESULT" then invalidate("item", id); return end
        if event == "SPELL_DATA_LOAD_RESULT" then invalidate("spell", id); return end
        if event == "QUEST_DATA_LOAD_RESULT" then
            if references.quest and references.quest[id] then
                questMarks[id] = atlas.guideQuestLinkState(id, {})
                if self.hasLiveProgress and atlas.guideAutoMarksEnabled() then refreshQuestRows() end
            end
            invalidate("quest", id)
            if not self.hasQuestProgress then return end
            local observation, changed = {}, false
            for i, section in ipairs(self.guide.sections) do
                local row = rows[i]
                local matches = row.progressQuest and row.progressQuest.id == id
                for _, alternative in ipairs(row.progressAlternatives or {}) do
                    if alternative.progressQuest.id == id then matches = true; break end
                end
                if matches then
                    readQuestHeading(i)
                    updateRowCompletion(row, observation)
                    changed = true
                end
            end
            if changed then
                refreshConnectorColors()
                queueLayout()
            end
            return
        end
    end)
    function window:open(mount, guide)
        shareHint:Hide()
        ui.hideTooltipIn(self)
        local keepFolded = self.folded and self.mount and self.mount.id == mount.id and guide.covenant
        if self.folded then setFolded(false) end
        local progressView = guide.entry == "questProgress"
        if not progressView and not guide.collection then atlas.observeGuideQuests(mount.id) end
        local newRows = progressView and questNodes or noteRows
        local sizeKey = guide.branches and "branches" or newRows
        title:SetText(L(progressView and "UI_QUEST_STEPS" or "UI_NOTE") .. " — " .. atlas.displayMountName(mount))
        local titleWidth = math.min(widthForTitle(), UIParent:GetWidth() - 12)
        if self.sizeKey ~= sizeKey then
            if self.guide then
                self.viewSizes = self.viewSizes or {}
                self.viewSizes[self.sizeKey] = { self:GetSize() }
            end
            local saved = self.viewSizes and self.viewSizes[sizeKey]
            local sw, sh = UIParent:GetSize()
            local w = math.max(titleWidth, math.min(saved and saved[1] or (guide.branches and 590 or progressView and 385 or 570), sw - 12))
            local h = math.min(saved and saved[2] or (guide.branches and 390 or progressView and 215 or 450), sh - 12)
            if self.guide then anchorTopLeft(self) end
            self:SetResizeBounds(1, 1)
            self:SetSize(w, h)
        elseif self.mount ~= mount and self:GetWidth() < titleWidth then
            self:SetWidth(titleWidth)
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
        references, questMarks = {}, {}
        self.questTitleChecks = {}
        self.guide, self.mount, content.guideMount = guide, mount, mount
        self.hasQuestProgress = progressView
        self.hasLiveProgress = false
        self.hasLiveCriteria = false
        missingHeadings = progressView and {} or nil
        local points = atlas.mountGuidePoints(mount)
        openCollectionList = nil
        local groups = guide.collection and guide.collection.groups
        for _, header in ipairs(collectionHeaders) do header.button:Hide() end
        if introduction.body then introduction.body:Hide() end
        if groups then
            introduction.body = introduction.body or ui.text(content, 8, 0, 1, 1, 14, "", ui.paper, true)
            introduction.body.atlasWrapLinks = true
            introduction.section, introduction.caption = guide.collection, nil
            indexReferences(introduction, points)
            for i = 1, #groups + 1 do
                local header = collectionHeaders[i] or makeCollectionHeader(i)
                collectionHeaders[i] = header
                local group = groups[i - 1]
                header.section = group or guide.collection
                updateRowCompletion(header)
                if group then
                    header.points = {}
                    for index = group.first, group.last do
                        header.points[#header.points + 1] = points[guide.sections[index].point]
                    end
                end
            end
            collectionHeaders[1].heading:SetText(L("UI_INTRODUCTION"))
        end
        local groupIndex = 1
        local firstIncomplete
        local observation = {}
        for i, section in ipairs(guide.sections) do
            local row = rows[i] or (progressView and makeQuestNode() or makeRow(i))
            rows[i], row.caption, expanded[i] = row, nil, false
            row.section, row.group, row.collected, row.linkHovered = section, nil, nil, nil
            -- Intro paragraphs are collection lines too, even without a waypoint group.
            row.collectionLine = groups ~= nil
            if not progressView and not groups then setStepClicks(row) end
            if section.liveProgress and not groups then self.hasLiveProgress = true end
            if (section.liveProgress or groups) and (section.completionCriterion
                or section.completionAchievement or section.completionAllAchievements) then
                self.hasLiveCriteria = true
            end
            if not progressView then
                for _, region in ipairs({ row.number, row.heading, row.background, row.hover, row.mark }) do
                    region:SetShown(not groups)
                end
                if row.leaf then row.leaf:Hide() end
            end
            local group = groups and groups[groupIndex]
            if group and i >= group.first then
                row.group = group
                if i == group.last then groupIndex = groupIndex + 1 end
            end
            if not progressView then indexReferences(row, points) end
            row.guidePoints, row.guidePointIndices = nil, nil
            row.progressQuest = progressView and section.progressQuest or nil
            row.progressAlternatives = progressView and section.progressAlternatives or nil
            local navigation = not guide.displayFaction and row.progressQuest
            row.point = navigation and points and points[navigation.point]
            if navigation and not row.point then
                for _, point in ipairs((atlas.questGiverWaypoints or {})[row.progressQuest.id] or {}) do
                    if not point.faction or UnitFactionGroup("player") == point.faction then
                        row.point = point
                        break
                    end
                end
            end
            row.button:Show()
            if progressView then readQuestHeading(i)
            else row.heading:SetText(atlas.mountGuideSectionTitle(section, points)) end
            if not groups then
                local complete = updateRowCompletion(row, observation)
                if not progressView and not complete and not firstIncomplete then firstIncomplete = i end
            end
        end
        refreshQuestLinks()
        if groups then
            refreshCollection()
        elseif not progressView then
            expanded[firstIncomplete or 1] = true
        end
        self:Show()
        self:Raise()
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
        if keepFolded then setFolded(true) end
        onVisibilityChanged()
    end
    return window
end
