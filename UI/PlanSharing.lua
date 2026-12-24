local _, atlas = ...
local ui, L = atlas.ui, atlas.L

local function hideTooltip(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end

local function showMountName(self)
    local name = self:GetParent().name
    local r, g, b = name:GetTextColor()
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    ui.tooltipTitle(name:GetText(), r, g, b, 1, true)
    GameTooltip:Show()
end

local function makeSkipHint(parent, caption, top, width)
    local row = ui.place(CreateFrame("Frame", nil, parent), parent, 0, top, width, 20)
    row:EnableMouse(true)
    row:Hide()
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Common\\Help-i")
    local reveal = icon:CreateAnimationGroup()
    local fade = reveal:CreateAnimation("Alpha")
    fade:SetFromAlpha(0)
    fade:SetToAlpha(1)
    fade:SetDuration(.12)
    fade:SetSmoothing("OUT")

    row:SetScript("OnEnter", function(self)
        if not self.reasons then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(L("SETTINGS_SKIPPED_COUNT", self.count), unpack(ui.gold))
        local function reason(key, label)
            local count = self.reasons[key]
            if count and count > 0 then
                GameTooltip:AddDoubleLine(L(label), tostring(count), ui.paper[1], ui.paper[2], ui.paper[3], unpack(ui.gold))
            end
        end
        reason("duplicate", "UI_DUPLICATES_IN_THE_CODE")
        reason("unknown", "UI_MISSING_FROM_JOURNAL")
        reason("excluded", "UI_EXCLUDED_FROM_THE_CATALOG")
        reason("unavailable", "UI_NO_ELIGIBLE_SOURCE")
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", hideTooltip)
    row:SetScript("OnHide", hideTooltip)
    function row:update(result)
        reveal:Stop()
        hideTooltip(self)
        self.count = result and result.skipped or 0
        self.reasons = self.count > 0 and result.skipReasons or nil
        self:SetShown(self.reasons ~= nil)
        if self.reasons then
            icon:ClearAllPoints()
            ui.place(icon, self, math.ceil(caption:GetStringWidth()) + 4, 2, 16, 16)
            reveal:Play()
        end
    end
    return row
end

function atlas.makePlanSharing(parent, changed)
    local width, height, inset = 692, 296, 24
    local leftWidth, right = 314, 380
    local rightWidth = width - right - inset
    local overlay, panel = ui.journalDialog(parent, "MountAtlasPlanSharing", width, height)
    local sharing = ui.place(CreateFrame("Frame", nil, panel), panel, 0, 0, width, height)
    local divider = ui.fill(panel, 22, 53, width - 44, 1, ui.rule)
    divider:SetDrawLayer("ARTWORK")
    divider:SetGradient("HORIZONTAL", CreateColor(.61, .49, .29, .85), CreateColor(.32, .39, .42, .24))
    local heading = ui.text(panel, 22, 14, 376, 38, 23, "UI_SHARE_PLAN", ui.gold)
    ui.crossButton(sharing, width - 50, 15, 34, 34, function() overlay:Hide() end, "UI_CLOSE", true)
    ui.fill(sharing, 358, 71, 1, 201, ui.rule)
    ui.text(sharing, inset, 68, 172, 22, 14, "UI_PLAN_NAME", ui.muted)
    ui.text(sharing, right, 68, 118, 22, 14, "UI_PLAN_CODE", ui.muted)
    local export = ui.place(CreateFrame("Frame", nil, sharing), sharing, 0, 0, width, height)
    local import = ui.place(CreateFrame("Frame", nil, sharing), sharing, 0, 0, width, height)
    local remove = ui.place(CreateFrame("Frame", nil, panel), panel, 0, 0, 420, 174)
    local nameForm = ui.place(CreateFrame("Frame", nil, panel), panel, 0, 0, 420, 174)
    local profile, revision, editedName = nil, 0, false
    local activeOnOpen

    local count = ui.text(sharing, inset + 172, 68, leftWidth - 172, 22, 14, "", ui.gold)
    count:SetJustifyH("RIGHT")
    local list = ui.scrollingList(sharing, inset, 136, leftWidth, 35, 4, true)
    for _, row in ipairs(list.rows) do
        row:EnableMouse(false)
        row:SetScript("OnClick", nil)
        row.icon, row.rim = ui.squareIcon(row, 0, 1, 29)
        row.icon:SetTexCoord(.08, .92, .08, .92)
        row.name = ui.text(row, 39, 0, leftWidth - 51, 31, 14, "", ui.paper)
        row.name.atlasGameText = true
        row.name:SetWordWrap(false)
        row.name:SetMaxLines(1)
        local target = ui.textTarget(row.name)
        target:EnableMouseWheel(true)
        target:SetScript("OnMouseWheel", list:GetScript("OnMouseWheel"))
        target:SetScript("OnEnter", showMountName)
        target:SetScript("OnLeave", hideTooltip)
        target:SetScript("OnHide", hideTooltip)
        row.nameTarget = target
    end
    function list:render(row, id)
        local mount = atlas.mountByID(id)
        local title = mount and atlas.displayMountName(mount)
        row.name:SetText(title and title ~= "" and title or "#" .. id)
        row.icon:SetTexture(mount and mount.icon or 132261)
        local r, g, b = atlas.qualityColor(atlas.mountDisplayQuality(id))
        if not r then r, g, b = unpack(ui.paper) end
        row.rim:SetColorTexture(r, g, b, .75)
        row.name:SetTextColor(r, g, b)
        local clipped = row.name:IsTruncated() or row.name:GetUnboundedStringWidth() > row.name:GetWidth()
        row.nameTarget:updateBounds(clipped)
        if clipped and GameTooltip:IsOwned(row.nameTarget) and GameTooltip:IsShown() then
            showMountName(row.nameTarget)
        end
    end
    local empty = ui.text(sharing, inset, 188, leftWidth, 30, 15, L("UI_PLANNED", 0), ui.muted)
    empty:SetJustifyH("CENTER")
    local function preview(ids)
        list.items = ids or {}
        list:resetScroll()
        list:redraw()
        empty:SetShown(#list.items == 0)
        count:SetText(#list.items > 0 and L("UI_PLANNED", #ids) or "")
    end

    local function makeEdit(owner, x, y, width, height, multiline)
        local field = ui.place(CreateFrame("Frame", nil, owner), owner, x, y, width, height)
        local fieldSurface = ui.dropdownSurface(field)
        field:EnableMouse(true)
        local holder = field
        if multiline then
            holder = ui.place(CreateFrame("ScrollFrame", nil, field), field, 10, 7, width - 20, height - 14)
        end
        local edit = CreateFrame("EditBox", nil, holder, "InputBoxScriptTemplate")
        if multiline then
            edit:SetMultiLine(true)
            edit:SetSize(width - 20, height - 14)
            holder:SetScrollChild(edit)
            edit:SetScript("OnCursorChanged", function(self, _, cursorY, _, lineHeight)
                local top = math.max(0, -cursorY)
                local visible = holder:GetHeight()
                local offset = holder:GetVerticalScroll()
                if top < offset then holder:SetVerticalScroll(top)
                elseif top + lineHeight > offset + visible then
                    holder:SetVerticalScroll(math.max(0, top + lineHeight - visible))
                end
            end)
        else
            ui.place(edit, field, 10, 0, width - 20, height)
        end
        edit:SetAutoFocus(false)
        field:SetScript("OnMouseDown", function() edit:SetFocus() end)
        edit:SetScript("OnHide", function(self) self:ClearFocus() end)
        ui.setFont(edit, multiline and 14 or 15)
        edit:SetTextColor(unpack(ui.paper))
        local function focusBorder(focused)
            local color = owner == nameForm and { .38, .49, .65, 1 } or { .75, .57, .29, 1 }
            for _, edge in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
                fieldSurface[edge]:SetColorTexture(unpack(focused and color or { .25, .32, .42, 1 }))
            end
        end
        edit:HookScript("OnEditFocusGained", function() focusBorder(true) end)
        edit:HookScript("OnEditFocusLost", function() focusBorder(false) end)
        edit:SetScript("OnEscapePressed", function() overlay:Hide() end)
        return edit, field
    end

    local exportName = ui.text(export, inset, 93, leftWidth, 32, 18, "", ui.paper)
    exportName.atlasGameText = true
    exportName:SetMaxLines(1)
    ui.fill(export, inset, 127, leftWidth - 8, 1, ui.rule)
    local exportHint = ui.text(export, right + 118, 68, rightWidth - 118, 22, 13,
        "UI_CTRL_C_TO_COPY", ui.gold)
    exportHint:SetJustifyH("RIGHT")
    local code, codeField = makeEdit(export, right, 95, rightWidth, 177, true)
    local exportValue, exportIDs = "", nil
    local function selectExport(self)
        self:SetFocus()
        self:HighlightText()
    end
    code:HookScript("OnEditFocusGained", function(self) self:HighlightText() end)
    code:SetScript("OnMouseUp", selectExport)
    code:SetScript("OnTextChanged", function(self)
        -- Keep copying available while restoring typing, deletion and paste.
        if self:GetText() ~= exportValue then
            self:SetText(exportValue)
            self:HighlightText()
        end
    end)
    local exportError = ui.text(export, right, 95, rightWidth, 52, 15, "UI_PLAN_READ_FAILED", ui.gold)
    local function updateExport(id)
        local value, _, ids = atlas.exportPlan(id)
        exportIDs = ids
        exportName:SetText(profile.name)
        exportValue = value or ""
        code:SetText(exportValue)
        codeField:SetShown(not not value)
        exportHint:SetShown(not not value)
        exportError:SetShown(not value)
    end

    local input = makeEdit(import, right, 95, rightWidth, 70, true)
    local importHint = ui.text(import, right + 118, 68, rightWidth - 118, 22, 13,
        "UI_CTRL_V_TO_PASTE", ui.gold)
    importHint:SetJustifyH("RIGHT")
    -- Leave one extra character so an oversized paste cannot become valid by truncation.
    local inputLimit = 32769
    input:SetMaxLetters(inputLimit)
    local name = makeEdit(import, inset, 95, leftWidth, 32)
    name:SetMaxLetters(48)
    name.nextEditBox, name.previousEditBox = input, input
    input.nextEditBox, input.previousEditBox = name, name
    local stats = ui.place(CreateFrame("Frame", nil, import), import, right, 172, rightWidth, 60)
    local totals, skipHint = {}
    for i, label in ipairs({ "UI_READY_TO_IMPORT", "UI_ALREADY_COLLECTED", "SETTINGS_SKIPPED" }) do
        local top = (i - 1) * 20
        local caption = ui.text(stats, 0, top, rightWidth - 60, 20, 14, label, i == 1 and ui.paper or ui.muted)
        if i == 3 then skipHint = makeSkipHint(stats, caption, top, rightWidth) end
        totals[i] = ui.text(stats, rightWidth - 60, top, 60, 20, 14, "", i == 1 and ui.gold or ui.paper)
        totals[i]:SetJustifyH("RIGHT")
    end
    local summary = ui.text(import, right, 172, rightWidth, 60, 14, "", ui.gold)
    local function showSummary(message, result)
        stats:SetShown(not message)
        summary:SetText(message or "")
        totals[1]:SetText(result and tostring(#result.ids) or "—")
        totals[2]:SetText(result and tostring(result.collected) or "—")
        totals[3]:SetText(result and tostring(result.skipped) or "—")
        skipHint:update(result)
    end
    local confirmImport = ui.action(import, right, 240, rightWidth, 32, "UI_IMPORT_ACTION", "Settings\\import", function()
        local id, imported = atlas.importPlan(input:GetText(), name:GetText())
        if id then
            profile = { id = id, name = atlas.activePlanName() }
            activeOnOpen = id
            updateExport(id)
            editedName = false
            input:SetText("")
            name:ClearFocus()
            showSummary(L("UI_IMPORTED", imported))
            changed(true)
            if import:IsVisible() then input:SetFocus() end
        else
            showSummary("UI_PLAN_READ_FAILED")
        end
    end)
    confirmImport:setActive(true)
    local function setImportEnabled(enabled)
        confirmImport:SetEnabled(enabled)
        confirmImport:SetAlpha(enabled and 1 or .5)
    end
    local importName, lastInputValue
    local function updateImportEnabled()
        setImportEnabled(importName ~= nil and (importName ~= "" or name:GetText():find("%S") ~= nil))
    end
    name:SetScript("OnTextChanged", function(_, userInput)
        if userInput then editedName = true end
        updateImportEnabled()
    end)
    local function validateImport(value, expected, retries)
        if expected ~= revision or not import:IsVisible() then return end
        local result, reason = atlas.previewPlanImport(value)
        if not result then
            if reason == "journal" and retries > 0 then
                C_Timer.After(.25, function() validateImport(value, expected, retries - 1) end)
                return
            end
            showSummary("UI_PLAN_READ_FAILED")
            return
        end
        if not editedName then name:SetText(result.name) end
        preview(result.ids)
        showSummary(nil, result)
        importName = #result.ids > 0 and result.name or nil
        updateImportEnabled()
    end
    input:SetScript("OnTextChanged", function(self)
        local value = self:GetText()
        -- Layout notifications must not restart validation of unchanged text.
        if value == lastInputValue then return end
        lastInputValue = value
        revision = revision + 1
        local expected = revision
        importName = nil
        setImportEnabled(false)
        if not editedName then name:SetText("") end
        showSummary()
        if import:IsVisible() then preview(nil) end
        if value == "" then return end
        if #value >= inputLimit then
            showSummary("UI_PLAN_READ_FAILED")
            return
        end
        C_Timer.After(.12, function() validateImport(value, expected, 3) end)
    end)

    local removeName = ui.text(remove, 22, 59, 376, 38, 18, "", ui.paper)
    removeName.atlasGameText = true
    removeName:SetMaxLines(1)
    local confirmRemove = ui.dialogAction(remove, "RIGHT", 20, "SETTINGS_DELETE", "Settings\\trash", function()
        if profile and activeOnOpen == atlas.activePlanID() and atlas.deletePlanProfile(profile.id) then
            overlay:Hide()
            changed()
        end
    end)
    ui.text(nameForm, 22, 62, 144, 34, 15, "UI_PLAN_NAME", ui.muted)
    local planName = makeEdit(nameForm, 169, 62, 229, 34)
    planName:SetMaxLetters(48)
    local nameError = ui.text(nameForm, 22, 98, 376, 20, 12, "UI_PLAN_CREATE_FAILED", ui.gold)
    nameError:Hide()
    local function submitName()
        if not nameForm:IsVisible() then return end
        local value = planName:GetText()
        if not value:find("%S") then return end
        local saved
        if profile then
            if activeOnOpen ~= atlas.activePlanID() then overlay:Hide(); return end
            saved = atlas.renamePlan(profile.id, value)
        else
            saved = atlas.createPlan(value)
        end
        if saved then
            overlay:Hide()
            changed()
        else
            nameError:Show()
            planName:SetFocus()
            planName:HighlightText()
        end
    end
    local confirmName = ui.dialogAction(nameForm, "RIGHT", 20, "UI_CREATE_PLAN", "Plus", submitName)
    confirmName:setActive(true)
    planName:SetScript("OnTextChanged", function(self)
        local enabled = self:GetText():find("%S") ~= nil
        confirmName:SetEnabled(enabled)
        confirmName:SetAlpha(enabled and 1 or .5)
        nameError:Hide()
    end)
    planName:SetScript("OnEnterPressed", submitName)
    local cancel = ui.dialogAction(panel, "LEFT", 20, "SETTINGS_CANCEL", "Close", function() overlay:Hide() end)
    local exportTab, importTab
    local function showMode(mode)
        code:ClearFocus(); input:ClearFocus(); name:ClearFocus(); planName:ClearFocus()
        local naming, deleting, exporting = mode == "name", mode == "remove", mode == "export"
        local compact = naming or deleting
        local panelWidth = compact and 420 or width
        panel:SetSize(panelWidth, compact and 174 or height)
        sharing:SetShown(not compact)
        divider:SetWidth(panelWidth - 44)
        cancel:SetShown(compact)
        if naming then
            heading:SetText(profile and "UI_RENAME_PLAN" or "UI_CREATE_PLAN")
            ui.setIcon(confirmName.glyph, profile and "Settings\\rename" or "Plus")
            confirmName.caption:SetText(profile and "UI_RENAME" or "UI_CREATE_PLAN")
            nameError:SetText(profile and "UI_PLAN_RENAME_FAILED" or "UI_PLAN_CREATE_FAILED")
        else
            heading:SetText(deleting and "UI_DELETE_THIS_PLAN" or "UI_SHARE_PLAN")
        end
        export:SetShown(exporting)
        import:SetShown(mode == "import")
        remove:SetShown(deleting)
        nameForm:SetShown(naming)
        exportTab:setActive(mode == "export")
        importTab:setActive(mode == "import")
        if exporting then
            preview(exportIDs)
            if not exportError:IsShown() then selectExport(code) end
        end
        if naming then
            planName:SetFocus()
            if profile then planName:HighlightText() end
        end
        if mode == "import" then
            lastInputValue = nil
            input:GetScript("OnTextChanged")(input)
            input:SetFocus()
        end
    end
    local tabs = { ornate = true }
    exportTab = ui.tab(sharing, 370, 13, 126, 40, "UI_EXPORT", "Settings\\export", function() showMode("export") end, 1, true, tabs)
    importTab = ui.tab(sharing, 502, 13, 126, 40, "UI_IMPORT", "Settings\\import", function() showMode("import") end, 1, true, tabs)
    cancel:SetFrameLevel(nameForm:GetFrameLevel() + 2)
    overlay:SetScript("OnHide", function()
        revision = revision + 1
        lastInputValue = nil
        skipHint:update()
        code:ClearFocus(); input:ClearFocus(); name:ClearFocus(); planName:ClearFocus()
        profile, activeOnOpen = nil, nil
    end)
    function overlay:closeIfStale(activeID)
        if profile and activeOnOpen ~= activeID then self:Hide() end
    end
    function overlay:open(selected, delete)
        if delete and selected.id == "personal" then return end
        activeOnOpen = atlas.activePlanID()
        profile = selected
        if not delete then updateExport(selected.id) end
        input:SetText("")
        name:SetText("")
        editedName = false
        removeName:SetText(selected.name)
        confirmRemove:SetEnabled(selected.id ~= "personal")
        self:Show()
        showMode(delete and "remove" or "export")
    end
    function overlay:openName(selected)
        if selected and selected.id == "personal" then return end
        activeOnOpen = atlas.activePlanID()
        profile = selected
        planName:SetText(selected and selected.name or "")
        nameError:Hide()
        self:Show()
        showMode("name")
    end
    return overlay
end
