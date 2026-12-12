local addonName, atlas = ...
local ui = atlas.ui
local L = atlas.L
local controls = "Interface\\AddOns\\PawAtlas\\Media\\Controls\\"
local projectURL = "https://github.com/Zik/PawAtlas"
local projectPopup = "PAWATLAS_PROJECT_URL"
StaticPopupDialogs[projectPopup] = {
    text = "",
    button1 = CLOSE,
    hasEditBox = true,
    editBoxWidth = 280,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnShow = function(self)
        local edit = self:GetEditBox()
        edit:SetText(projectURL)
        edit:SetFocus()
        edit:HighlightText()
    end,
    OnHide = function(self)
        local edit = self:GetEditBox()
        edit:ClearFocus()
        edit:SetText("")
    end,
    EditBoxOnTextChanged = function(self)
        local dialog = self:GetParent()
        if dialog.which ~= projectPopup or not dialog:IsShown() or self:GetText() == projectURL then return end
        self:SetText(projectURL)
        self:HighlightText()
    end,
    EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
}

local function settingSlider(parent, name, x, y, width, minimum, maximum, step)
    local slider = ui.place(CreateFrame("Slider", name, parent), parent, x, y, width, 20)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minimum, maximum)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    ui.fill(slider, 0, 9, width, 3, { .32, .39, .44 })
    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(unpack(ui.gold))
    thumb:SetSize(5, 17)
    slider:SetThumbTexture(thumb)
    return slider
end

local function makeReminderList(parent, x, y, capacity, expansionLogos)
    local step = 38
    local list = ui.scrollingList(parent, x, y, 338, step, capacity)
    local function showRewards(row)
        local event = row.item
        if not event then return end
        if not GameTooltip:IsOwned(row) then GameTooltip:SetOwner(row, "ANCHOR_TOP") end
        ui.tooltipTitle(event.name, unpack(ui.gold))
        for _, reward in ipairs(event.rewards) do
            local icon = ("|T%s:16:16:0:0|t "):format(reward.icon or 134400)
            local name = ui.inlineName(icon .. atlas.displayName(reward.name))
            local label = atlas.qualityText(name, atlas.mountDisplayQuality(reward.mount))
            if reward.achievement then label = L("За достижение — %s", label)
            elseif reward.currency then label = L("У торговца — %s (%s)", label, atlas.eventVendorCost(reward)) end
            ui.tooltipLine(label, ui.paper[1], ui.paper[2], ui.paper[3], false)
        end
        GameTooltip:Show()
    end
    local function hideRewards(row)
        if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
    end
    for _, row in ipairs(list.rows) do
        ui.fill(row, 0, step - 5, 330, 1, ui.rule):SetAlpha(.55)
        local inset = expansionLogos and 24 or 0
        if expansionLogos then
            row.icon = ui.place(row:CreateTexture(nil, "ARTWORK"), row, 0, 1, 62, 31)
        else
            row.icon = ui.squareIcon(row, 4, 2, 30)
        end
        row.name = ui.text(row, inset + 44, 0, 254 - inset, 33, 15, "")
        row.name.atlasGameText = true
        row.name:SetMaxLines(2)
        row.check = ui.place(CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate"), row, 301, 3, 26, 26)
        row.check:EnableMouse(false)
        row.mixed = ui.fill(row.check, 8, 12, 10, 2, ui.gold)
        row.mixed:SetDrawLayer("OVERLAY")
        row:SetScript("OnEnter", showRewards)
        row:SetScript("OnLeave", hideRewards)
        row:SetScript("OnHide", hideRewards)
    end
    function list:render(row, event)
        row.name:SetText(event.expansionName or event.name)
        row.name:SetTextColor(unpack(event.muted and ui.muted or ui.paper))
        row.icon:SetTexture(event.icon or 134400)
        if event.kind == "timewalking" or event.kind == "timeways" then
            row.icon:SetTexCoord(0, 1, 0, 1)
        elseif event.icon == 2176723 then
            -- A square crop of Kraulok's head within the 128 × 64 portrait.
            row.icon:SetTexCoord(44 / 128, 108 / 128, 0, 1)
        elseif event.icon == 235442 or event.icon == 235485 then
            -- Brewfest and Winter Veil use a shorter banner at the top left.
            row.icon:SetTexCoord(14 / 128, 78 / 128, 2 / 128, 66 / 128)
        elseif not event.worldQuest and event.icon then
            -- Blizzard calendar artwork occupies the first 91 pixels of a 128px tile.
            row.icon:SetTexCoord(2 / 128, 89 / 128, 2 / 128, 89 / 128)
        else
            row.icon:SetTexCoord(.08, .92, .08, .92)
        end
        row.check:SetChecked(not event.muted and not event.mixed)
        row.mixed:SetShown(event.mixed == true)
        if GameTooltip:IsShown() and GameTooltip:IsOwned(row) then showRewards(row) end
    end
    function list:onClick(event)
        if atlas.setEventReminderGroupMuted then
            atlas.setEventReminderGroupMuted(event.key, not event.muted and not event.mixed)
        end
    end
    return list
end

local function integrationLink(parent, label, color, onClick, withIcon)
    local link = CreateFrame("Button", nil, parent)
    link:SetHeight(28)
    local caption = ui.text(link, 0, 0, 0, 28, 14, label, color)
    caption:SetWordWrap(false)
    local icon = withIcon and link:CreateTexture(nil, "ARTWORK")
    if icon then ui.place(icon, link, 0, 5, 18, 18) end
    local line = link:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT", link, "BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT", link, "BOTTOMRIGHT")
    line:SetHeight(1)
    local selected, hovered = false, false
    local function paint()
        local tint = selected and ui.gold or hovered and ui.paper or color
        caption:SetTextColor(unpack(tint))
        line:SetColorTexture(unpack(tint))
        line:SetShown(selected or (hovered and link:IsEnabled()))
    end
    function link:setActive(active)
        selected = active
        paint()
    end
    function link:fit(showIcon)
        if icon then icon:SetShown(showIcon) end
        local inset = showIcon and 21 or 0
        local width = math.ceil(caption:GetUnboundedStringWidth()) + 2
        caption:ClearAllPoints()
        ui.place(caption, self, inset, 0, width, 28)
        self:SetWidth(inset + width)
    end
    link:SetHitRectInsets(-3, -3, 0, 0)
    link:SetScript("OnClick", onClick)
    link:SetScript("OnEnter", function() hovered = link:IsEnabled(); paint() end)
    local function leave() hovered = false; paint() end
    link:SetScript("OnLeave", leave)
    link:SetScript("OnHide", leave)
    link:SetScript("OnDisable", leave)
    link:fit(withIcon)
    paint()
    return link, icon
end

local function makeImportChangesList(parent, y, capacity, showArrow)
    ui.text(parent, 24, y, 342, 22, 13, "Маунт", ui.muted)
    local function column(frame, x, y, height, label, color)
        local text = ui.text(frame, x, y, 82, height, 14, label, color)
        text:SetJustifyH("RIGHT")
        return text
    end
    column(parent, 388, y, 22, "Было", ui.muted)
    column(parent, 478, y, 22, "Стало", ui.muted)
    local list = ui.scrollingList(parent, 22, y + 27, 566, 44, capacity)
    local function hideTooltip(row)
        if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
    end
    local function showTooltip(row)
        if not (row.name:IsShown() and row.name:IsTruncated()) and not row.metric:IsTruncated() then
            hideTooltip(row)
            return
        end
        GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
        ui.tooltipTitle(row.name:GetText())
        ui.tooltipLine(row.metric:GetText(), ui.muted[1], ui.muted[2], ui.muted[3], true)
        GameTooltip:Show()
    end
    for _, row in ipairs(list.rows) do
        row:ClearHighlightTexture()
        row.icon, row.iconBorder = ui.squareIcon(row, 2, 4, 32)
        row.name = ui.text(row, 44, 1, 313, 20, 15, "", ui.paper)
        row.name.atlasGameText = true
        row.metric = ui.text(row, 44, 20, 313, 18, 12, "", ui.muted)
        row.name:SetMaxLines(1)
        row.metric:SetMaxLines(1)
        row.before = column(row, 366, 0, 39, "", ui.muted)
        row.after = column(row, 456, 0, 39, "", ui.mint)
        if showArrow then ui.text(row, 459, 0, 18, 39, 14, ">", ui.muted) end
        ui.fill(row, 0, 39, 558, 1, ui.rule):SetAlpha(.55)
        row:SetScript("OnEnter", showTooltip)
        row:SetScript("OnLeave", hideTooltip)
        row:SetScript("OnHide", hideTooltip)
    end
    function list:onClick() end
    local labels = { reward = "Попытки", island = "Попытки", stage = "Попытки", coverage = "Попытки · сверка истории с Rarity",
        collection = "Сбор предметов", acquisition = "Попытка получения", statistics = "Статистика персонажей" }
    function list:render(row, entry, index)
        local value = entry.value
        local metric = L(labels[value.kind])
        if value.item and (value.role == "item" or value.kind == "collection" or value.kind == "stage") then
            local definition = (atlas.attemptStages[entry.id] or {})[value.role or "item"]
            local itemName = C_Item.GetItemInfo(value.item)
            if not itemName and definition and definition.item == value.item then itemName = atlas.dataName(definition) end
            if itemName ~= entry.name then metric = metric .. " · " .. (itemName or atlas.itemReferenceName(value.item)) end
        end
        if value.estimate then metric = metric .. " · " .. L("Приблизительно") end
        local first = index == self.offset + 1 or self.items[index - 1].id ~= entry.id
        row.name:SetText(entry.name)
        row.name:SetShown(first)
        row.icon:SetTexture(entry.icon or 132261)
        row.icon:SetShown(first)
        row.iconBorder:SetShown(first)
        row.metric:ClearAllPoints()
        row.metric:SetPoint("TOPLEFT", row, "TOPLEFT", 44, first and -20 or -10)
        row.metric:SetText(metric)
        row.before:SetText(value.before == nil and "—" or tostring(value.before))
        row.after:SetText(tostring(value.after))
        row.after:SetTextColor(unpack(value.before == value.after and ui.paper or ui.mint))
        if row:IsVisible() and row:IsMouseOver() then showTooltip(row) end
    end
    function list:setChanges(changes)
        local mounts = {}
        for _, change in ipairs(changes) do
            local id = change.id
            local name, _, icon = C_MountJournal.GetMountInfoByID(id)
            local mount = atlas.mountByID(id)
            mounts[#mounts + 1] = { id = id, name = name or (mount and atlas.displayMountName(mount)) or change.name or L("Маунт") .. " #" .. id,
                icon = icon or (mount and mount.icon), values = change.values }
        end
        table.sort(mounts, function(a, b)
            if a.name == b.name then return a.id < b.id end
            return a.name < b.name
        end)
        self.items = {}
        for _, mount in ipairs(mounts) do
            for _, value in ipairs(mount.values) do
                self.items[#self.items + 1] = { id = mount.id, name = mount.name, icon = mount.icon, value = value }
            end
        end
        self.offset = 0
        self:redraw()
        return #mounts
    end
    return list
end

local function makeImportSummary(parent)
    local overlay, dialog = ui.journalDialog(parent, "MountAtlasImportSummary", 610, 380, true)
    ui.text(dialog, 22, 12, 232, 32, 20, "Сводка", ui.gold)
    local count = ui.text(dialog, 258, 14, 284, 28, 13, "", ui.muted)
    count:SetJustifyH("RIGHT")
    ui.crossButton(dialog, 553, 12, 35, 30, function() overlay:Hide() end, "Закрыть")
    ui.fill(dialog, 22, 51, 566, 1, ui.rule)
    local list = makeImportChangesList(dialog, 57, 6)
    function overlay:open(changes)
        local mountCount = list:setChanges(changes)
        count:SetText(L("Обновлено маунтов: %d", mountCount))
        local listHeight = 44 * math.min(#list.items, 6)
        list:SetHeight(listHeight)
        dialog:SetHeight(105 + listHeight)
        self:Show()
    end
    return overlay
end

local function makeImportPreview(parent, refresh)
    local overlay, dialog = ui.journalDialog(parent, "MountAtlasImportPreview", 610, 176)
    local title = ui.text(dialog, 22, 16, 566, 32, 21, "Предварительный анализ импорта", ui.gold)
    title:SetJustifyH("CENTER")
    ui.fill(dialog, 22, 55, 566, 1, ui.rule)

    local overview = ui.place(CreateFrame("Frame", nil, dialog), dialog, 22, 62, 566, 53)
    local function metric(x, label, color)
        local value = ui.text(overview, x, 0, 188, 30, 24, "", color)
        value:SetJustifyH("CENTER")
        local caption = ui.text(overview, x, 29, 188, 20, 14, label, ui.muted)
        caption:SetJustifyH("CENTER")
        return value
    end
    local updated = metric(0, "Обновятся", ui.mint)
    local unchanged = metric(189, "Без изменений", ui.paper)
    local skipped = metric(378, "Пропущено", { .77, .65, .44 })
    ui.fill(overview, 188, 9, 1, 35, ui.rule)
    ui.fill(overview, 377, 9, 1, 35, ui.rule)
    ui.fill(overview, 0, 56, 566, 1, ui.rule)

    local tableFrame = ui.place(CreateFrame("Frame", nil, dialog), dialog, 0, 0, 610, 368)
    local capacity = 5
    local list = makeImportChangesList(tableFrame, 122, capacity, true)
    local message = ui.text(dialog, 36, 72, 538, 29, 16, "", ui.paper)
    message:SetJustifyH("CENTER")
    local notice = ui.text(dialog, 22, 0, 566, 21, 13, "", ui.gold)
    notice:SetJustifyH("CENTER")
    notice:ClearAllPoints()
    notice:SetPoint("BOTTOM", dialog, "BOTTOM", 0, 55)

    local track = ui.place(CreateFrame("Frame", nil, dialog), dialog, 195, 108, 220, 3)
    ui.fill(track, 0, 0, 220, 3, ui.rule)
    local pulse = ui.fill(track, 0, 0, 55, 3, ui.gold)
    local phase = 0
    local function animate(_, elapsed)
        phase = (phase + elapsed) % 1.4
        local offset = 165 * (1 - math.abs(phase / .7 - 1))
        pulse:SetPoint("TOPLEFT", track, "TOPLEFT", offset, 0)
    end

    local active, confirming, confirm
    local function render(state)
        if not active or not overlay:IsVisible() then return end
        local running, preview = state.running, state.preview
        local showPreview = not running and preview ~= nil
        local canConfirm = showPreview and preview.updated > 0
        overview:SetShown(showPreview)
        confirm:SetEnabled(canConfirm)
        confirm:setActive(canConfirm)
        if track:IsShown() ~= running then
            phase = 0
            track:SetShown(running)
            track:SetScript("OnUpdate", running and animate or nil)
        end
        if running then
            dialog:SetHeight(176)
            tableFrame:Hide()
            message:SetPoint("TOPLEFT", dialog, "TOPLEFT", 36, -72)
            message:Show()
            local label = confirming and "Проверка перед импортом…" or "Анализ данных Rarity…"
            message:SetText(state.total > 0 and string.format("%s  %d / %d", L(label), state.processed, state.total) or label)
            notice:SetText("")
        elseif preview then
            updated:SetText(tostring(preview.updated))
            unchanged:SetText(tostring(preview.unchanged))
            skipped:SetText(tostring(preview.skipped))
            list:setChanges(preview.changes or {})
            local listHeight = 44 * math.min(#list.items, capacity)
            tableFrame:SetHeight(149 + listHeight)
            tableFrame:SetShown(listHeight > 0)
            list:SetHeight(listHeight)
            dialog:SetHeight(209 + listHeight + (state.changed and 24 or 0))
            message:SetPoint("TOPLEFT", dialog, "TOPLEFT", 36, -132)
            message:SetShown(listHeight == 0)
            message:SetText(preview.status == "empty" and "Нет совместимых счётчиков" or "Всё актуально")
            notice:SetText(state.changed and "Данные изменились. Проверь новый результат анализа." or "")
            confirming = false
        elseif state.result then
            active, confirming = false, false
            dialog:SetHeight(164)
            tableFrame:Hide()
            message:SetPoint("TOPLEFT", dialog, "TOPLEFT", 36, -72)
            message:Show()
            notice:SetText("")
            if state.result.status == "unavailable" then
                message:SetText("Rarity: нет данных")
            elseif state.result.status == "error" then
                message:SetText("Не удалось завершить импорт")
            else
                overlay:Hide()
            end
            refresh(state)
        end
    end
    local function renderProgress(state)
        if atlas.rarityImportProgress() == state then render(state) end
    end

    local cancel = ui.action(dialog, 96, 0, 170, 34, "Отмена", nil, function() overlay:Hide() end)
    cancel:ClearAllPoints()
    cancel:SetPoint("BOTTOMLEFT", dialog, "BOTTOMLEFT", 96, 12)
    confirm = ui.action(dialog, 284, 0, 230, 34, "Подтвердить импорт", nil, function()
        if not active or confirming then return end
        confirming = true
        if not atlas.confirmRarityImport(renderProgress) then confirming = false end
    end, nil, true)
    confirm:ClearAllPoints()
    confirm:SetPoint("BOTTOMLEFT", dialog, "BOTTOMLEFT", 284, 12)
    function overlay:cancelPending()
        if active then
            active, confirming = false, false
            atlas.cancelRarityImport()
            refresh()
        end
    end
    overlay:SetScript("OnHide", function(self)
        track:SetScript("OnUpdate", nil)
        track:Hide()
        list:setChanges({})
        self:cancelPending()
    end)
    function overlay:open()
        if self:IsShown() or not atlas.startRarityImport or not atlas.confirmRarityImport then return end
        self:Show()
        active = true
        render({ running = true, total = 0 })
        if not atlas.startRarityImport(renderProgress) then
            active = false
            self:Hide()
        end
    end
    return overlay
end

local function settingsIcon(parent, x, y, size, tile)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    ui.place(icon, parent, x, y, size, size)
    icon:SetTexture(controls .. "SettingsNavigation.tga")
    local column, row = tile % 4, math.floor(tile / 4)
    icon:SetTexCoord(column / 4, (column + 1) / 4, row / 4, (row + 1) / 4)
    return icon
end

local function settingTooltip(control, label, description)
    control:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(L(label))
        ui.tooltipLine(L(description), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    local function hide(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    control:HookScript("OnLeave", hide)
    control:HookScript("OnHide", hide)
end

local function makeEventSettings(section)
    local reminders = ui.accountCheckbox(section, 0, 87, 706, "Напоминания о событиях", "eventRemindersEnabled")
    settingTooltip(reminders, "Напоминания о событиях", "Сообщать в чат, когда действует событие, связанное с ещё не полученной наградой. Условия получения проверяются отдельно.")
    reminders:SetScript("OnClick", function(self)
        if atlas.setEventRemindersEnabled then atlas.setEventRemindersEnabled(self:GetChecked() == true) end
    end)
    ui.fill(section, 352, 131, 1, 330, ui.rule):SetAlpha(.65)
    ui.text(section, 0, 129, 338, 24, 17, "Праздники", ui.gold)
    ui.text(section, 0, 353, 338, 24, 17, "Мировые боссы", ui.gold)
    ui.text(section, 368, 129, 338, 24, 17, "Путешествия во времени", ui.gold)
    ui.text(section, 368, 353, 338, 24, 17, "Бурные потоки времени", ui.gold)
    local holidays = makeReminderList(section, 0, 157, 5)
    local worldBosses = makeReminderList(section, 0, 381, 2)
    local timewalking = makeReminderList(section, 368, 157, 5, true)
    local timeways = makeReminderList(section, 368, 381, 1)
    atlas.refreshEventReminderSettings = function()
        if not section:IsVisible() then return end
        reminders:SetChecked(atlas.eventRemindersEnabled and atlas.eventRemindersEnabled() or false)
        holidays.items, worldBosses.items, timewalking.items, timeways.items = {}, {}, {}, {}
        for _, event in ipairs(atlas.eventReminderEvents and atlas.eventReminderEvents() or {}) do
            local list = event.kind == "timewalking" and timewalking or event.kind == "timeways" and timeways
                or type(event.worldQuest) == "number" and worldBosses or holidays
            list.items[#list.items + 1] = event
        end
        table.sort(timewalking.items, function(a, b) return a.expansionIndex < b.expansionIndex end)
        holidays:redraw()
        worldBosses:redraw()
        timewalking:redraw()
        timeways:redraw()
    end
    section:SetScript("OnShow", atlas.refreshEventReminderSettings)
end

function atlas.makeSettings(parent)
    local panel = CreateFrame("Frame", "MountAtlasSettings", parent)
    panel:Hide()
    ui.place(panel, parent, 12, 83, 1016, 478)
    panel:EnableMouse(true)
    ui.fill(panel, 236, 18, 1, 438, ui.rule):SetAlpha(.65)
    settingsIcon(panel, 15, 21, 27, 0)
    ui.text(panel, 51, 16, 177, 38, 22, "Настройки", ui.gold)
    local sections = {}
    local function selectSection(selected)
        for _, section in ipairs(sections) do
            local active = section.frame == selected
            section.frame:SetShown(active)
            section.tab:setActive(active)
        end
    end
    local function makeSection(label, tile, hasTabs)
        local frame = ui.place(CreateFrame("Frame", nil, panel), panel, 266, 0, 706, 478)
        ui.text(frame, 0, 20, 690, 38, 22, label):SetMaxLines(1)
        if not hasTabs then ui.fill(frame, 0, 70, 706, 1, ui.rule):SetAlpha(.8) end
        local tab = ui.button(panel, 3, 70 + #sections * 45, 233, 43, function() selectSection(frame) end)
        local highlight = ui.fill(tab, 0, 0, 233, 43, { .12, .19, .25 })
        highlight:SetGradient("HORIZONTAL", CreateColor(.12, .20, .26, .95), CreateColor(.12, .20, .26, 0))
        local marker = ui.fill(tab, 0, 0, 3, 43, ui.gold)
        marker:SetDrawLayer("ARTWORK")
        local artwork = settingsIcon(tab, 16, 9, 26, tile)
        local caption = ui.text(tab, 53, 0, 168, 43, 16, label)
        caption:SetMaxLines(2)
        function tab:setActive(active)
            highlight:SetShown(active)
            marker:SetShown(active)
            artwork:SetAlpha(active and 1 or .86)
            caption:SetTextColor(unpack(active and ui.paper or ui.muted))
        end
        sections[#sections + 1] = { frame = frame, tab = tab }
        return frame
    end
    local fonts = makeSection("Интерфейс", 1)
    local tooltipSection = makeSection("Подсказки в игре", 2)
    local expeditionSection = makeSection("Режим похода", 3)
    local notifications = makeSection("Уведомления", 4, true)
    local eventSection = makeSection("События", 5)
    local account = makeSection("Статистика", 6)
    local integrations = makeSection("Интеграции", 7)
    local information = makeSection("Об аддоне", 8)
    ui.brandIcon(information, 1, 99, 64)
    ui.text(information, 84, 96, 600, 36, 25, "PawAtlas", ui.gold)
    local version = C_AddOns.GetAddOnMetadata(addonName, "Version") or ""
    local author = ui.text(information, 84, 133, 600, 24, 14, "", ui.muted)
    information:EnableMouse(true)
    information:SetHyperlinksEnabled(true)
    information:SetScript("OnHyperlinkClick", function(_, link)
        if link ~= "pawatlas:project" then return end
        StaticPopupDialogs[projectPopup].text = L("Проект PawAtlas")
        StaticPopup_Show(projectPopup)
    end)
    ui.fill(information, 0, 189, 706, 1, ui.rule)
    ui.text(information, 0, 204, 194, 28, 16, "Языки интерфейса", ui.muted)
    for index, language in ipairs({ { "ruRU", "Русский" }, { "enUS", "English" } }) do
        local x = 198 + (index - 1) * 124
        local flag = ui.place(information:CreateTexture(nil, "ARTWORK"), information, x, 210, 24, 16)
        flag:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Flags\\" .. language[1] .. ".tga")
        local name = ui.text(information, x + 32, 204, 90, 28, 16, "")
        name.atlasGameText = true
        name:SetText(language[2])
    end
    ui.fill(information, 0, 246, 706, 1, ui.rule)
    ui.text(information, 0, 254, 690, 54, 16,
        "Данные: журнал коллекции Blizzard, Rarity: Collector’s Edition, Simple Armory, WoWthing, HandyNotes и Wowhead", ui.paper)
    ui.text(information, 0, 318, 690, 50, 16,
        "Библиотеки: Ace3, LibStub, CallbackHandler, LibSharedMedia и LibDataBroker", ui.paper)
    ui.text(information, 0, 385, 690, 48, 15,
        "Спасибо авторам этих проектов и сообществу коллекционеров", ui.gold)
    local refreshNotifications = atlas.makeNotificationSettings(notifications)
    local characterCount = ui.text(account, 0, 75, 280, 34, 22, "", ui.gold)
    characterCount:SetMaxLines(1)
    ui.text(integrations, 0, 87, 440, 26, 17, "Rarity", ui.gold)
    local importResult = ui.text(integrations, 0, 155, 410, 28, 14, "", ui.muted)
    importResult:SetMaxLines(1)
    local integrationOptions = CreateFrame("Frame", nil, integrations)
    integrationOptions:SetSize(706, 192)
    local importDetails = ui.place(CreateFrame("Frame", nil, integrations), integrations, 0, 186, 406, 249)
    importDetails:SetFrameLevel(integrations:GetFrameLevel() + 8)
    importDetails:EnableMouse(true)
    ui.dropdownSurface(importDetails)
    local skippedHeading = ui.text(importDetails, 12, 5, 382, 24, 15, "", ui.gold)
    local skippedEntries = ui.scrollingList(importDetails, 8, 30, 390, 42, 5)
    local skipReasons = {
        unmapped = "Маунт не сопоставлен", incompatible = "Несовместимый счётчик", unverified = "Источник не подтверждён",
        unsupported = "Источник не поддерживается", untracked = "Источник не отслеживается",
        unit_mismatch = "Разные единицы учёта", multiple_items = "Требуется несколько предметов",
    }
    for _, row in ipairs(skippedEntries.rows) do
        row:ClearHighlightTexture()
        ui.fill(row, 0, 39, 382, 1, ui.rule):SetAlpha(.6)
        row.name = ui.text(row, 8, 1, 366, 20, 15, "")
        row.name.atlasGameText = true
        row.name:SetMaxLines(1)
        row.reason = ui.text(row, 8, 19, 366, 19, 14, "", ui.muted)
        row.reason:SetMaxLines(1)
    end
    function skippedEntries:onClick() end
    function skippedEntries:render(row, entry)
        local name = type(entry.name) == "string" and atlas.displayName(entry.name)
        row.name:SetText(name and name:gsub("|", "||") or "—")
        row.reason:SetText(skipReasons[entry.reason] or skipReasons.incompatible)
    end
    local detailsButton = integrationLink(integrations, "Подробности", ui.paper, function()
        importDetails:SetShown(not importDetails:IsShown())
    end)
    importDetails:SetScript("OnShow", function() detailsButton:setActive(true) end)
    importDetails:SetScript("OnHide", function() detailsButton:setActive(false) end)
    importDetails:Hide()
    detailsButton:Hide()
    local summary, preview, changes
    local summaryButton = integrationLink(integrations, "Сводка", ui.paper, function()
        if not changes then return end
        importDetails:Hide()
        if not summary then summary = makeImportSummary(panel) end
        summary:open(changes)
    end)
    summaryButton:Hide()
    local shownEntries, shownSkipped
    local refreshImport, clearImportButton, clearAcceptButton, clearImportOnly
    local importButton = integrationLink(integrations, "Импорт из Rarity", ui.paper, function(self)
        importDetails:Hide()
        if summary then summary:Hide() end
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        if not preview then preview = makeImportPreview(panel, refreshImport) end
        preview:open()
    end)
    importButton:SetPoint("TOPLEFT", integrations, "TOPLEFT", 0, -117)
    ui.fill(integrations, importButton:GetWidth() + 10, 124, 1, 14, ui.rule)
    refreshImport = function(state)
        state = state or (atlas.rarityImportProgress and atlas.rarityImportProgress())
        local running = state and state.running
        importButton:SetEnabled(not running)
        importButton:SetAlpha(running and .55 or 1)
        local canClearImport = not running and type(atlas.clearRarityImport) == "function"
        if clearImportButton then
            clearImportButton:SetEnabled(canClearImport)
            clearImportButton:SetAlpha(canClearImport and 1 or .55)
        end
        if clearAcceptButton and clearImportOnly then
            clearAcceptButton:SetEnabled(canClearImport)
            clearAcceptButton:SetAlpha(canClearImport and 1 or .55)
        end
        local result = not running and (state and state.result or (atlas.rarityImportSummary and atlas.rarityImportSummary()))
        local report = result
        if report and (report.status == "error" or report.status == "unavailable") then report = atlas.rarityImportSummary() end
        local nextChanges = report and report.changes
        if changes ~= nextChanges and summary then summary:Hide() end
        changes = nextChanges
        summaryButton:SetShown(type(changes) == "table" and #changes > 0)
        local skipped = report and report.skipped or 0
        local entries = report and report.skipEntries or nil
        if shownEntries ~= entries or shownSkipped ~= skipped then
            importDetails:Hide()
            shownEntries, shownSkipped = entries, skipped
            detailsButton:SetShown(skipped > 0)
            local shown = entries and #entries or 0
            local remaining = shown > 0 and skipped - shown or 0
            skippedHeading:SetText(remaining > 0 and (L("Пропущено: %d", shown) .. "  +" .. remaining)
                or L("Пропущено: %d", skipped))
            skippedEntries.offset = 0
            skippedEntries.items = entries or {}
            skippedEntries:redraw()
            importDetails:SetHeight(39 + 42 * math.min(shown, 5))
        end
        if running then
            importResult:SetText(L("Импорт: %d / %d", state.processed, state.total))
        else
            local message = ""
            if result then
                if result.status == "unavailable" then message = "Rarity: нет данных"
                elseif result.status == "error" then message = "Не удалось завершить импорт"
                elseif result.status == "empty" then message = skipped > 0 and L("Пропущено: %d", skipped) or "Rarity: нет данных"
                elseif type(result.updated) == "number" then
                    message = result.updated > 0 and L("Обновлено маунтов: %d", result.updated) or "Всё актуально"
                elseif result.time then message = L("Импортировано маунтов: %d", result.count or 0) end
            end
            importResult:SetText(message)
        end
        local resultWidth = math.min(importResult:GetWidth(), math.ceil(importResult:GetUnboundedStringWidth()))
        local x = resultWidth + 18
        summaryButton:ClearAllPoints()
        summaryButton:SetPoint("TOPLEFT", integrations, "TOPLEFT", x, -155)
        if summaryButton:IsShown() then x = x + summaryButton:GetWidth() + 18 end
        detailsButton:ClearAllPoints()
        detailsButton:SetPoint("TOPLEFT", integrations, "TOPLEFT", x, -155)
        importDetails:ClearAllPoints()
        importDetails:SetPoint("TOPLEFT", integrations, "TOPLEFT", math.min(x, 300), -186)
        integrationOptions:ClearAllPoints()
        integrationOptions:SetPoint("TOPLEFT", integrations, "TOPLEFT", 0, resultWidth > 0 and -197 or -157)
    end
    local function showImportTooltip(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        ui.tooltipTitle(L("Импорт из Rarity"))
        ui.tooltipLine(L("Включи Rarity для этого персонажа. Импортируются совместимые счётчики маунтов из активного профиля; повторный импорт не складывает одну историю дважды."), 1, 1, 1, true)
        GameTooltip:Show()
    end
    importButton:HookScript("OnEnter", showImportTooltip)
    local function hideImportTooltip(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end
    importButton:HookScript("OnLeave", hideImportTooltip)
    importButton:HookScript("OnHide", hideImportTooltip)
    local characterHeadingY = 114
    local pinColumnWidth = 80
    local pinHeading = ui.text(account, 0, characterHeadingY, pinColumnWidth, 24, 14, "Закрепить", ui.gold)
    pinHeading:SetJustifyH("CENTER")
    ui.text(account, 114, characterHeadingY, 80, 24, 14, "Персонаж", ui.gold)
    do
        local help = ui.place(CreateFrame("Frame", nil, account), account, 190, characterHeadingY, 24, 24)
        help:EnableMouse(true)
        local glyph = ui.text(help, 0, 0, 24, 24, 15, "?", ui.gold)
        glyph:SetJustifyH("CENTER")
        help:SetScript("OnEnter", function(self)
            glyph:SetTextColor(1, .91, .65)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            ui.tooltipTitle(L("Персонаж"))
            ui.tooltipLine(L("Чтобы добавить персонажа, зайди им в игру с включённым аддоном"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        local function clearHelp(self)
            glyph:SetTextColor(unpack(ui.gold))
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end
        help:SetScript("OnLeave", clearHelp)
        help:SetScript("OnHide", clearHelp)
    end
    ui.text(account, 360, characterHeadingY, 185, 24, 14, "Сервер", ui.gold)
    local levelHeading = ui.text(account, 560, characterHeadingY, 80, 24, 14, "Уровень", ui.gold)
    levelHeading:SetJustifyH("RIGHT")
    local confirm, dialog = ui.journalDialog(panel, "MountAtlasRemoveCharacter", 460, 222)
    local prompt = ui.text(dialog, 20, 20, 420, 30, 19, "Убрать персонажа из учтённых?", ui.gold)
    prompt:SetJustifyH("CENTER")
    ui.fill(dialog, 24, 54, 412, 1, ui.rule)
    local characterName = ui.text(dialog, 24, 64, 412, 24, 16, "")
    characterName.atlasGameText = true
    characterName:SetJustifyH("CENTER")
    characterName:SetMaxLines(1)
    local explanation = ui.text(dialog, 28, 91, 404, 55, 15, "При следующем входе с включённым аддоном персонаж появится снова", ui.muted)
    explanation:SetJustifyH("CENTER")
    local pendingGUID
    ui.action(dialog, 60, 164, 160, 35, "Убрать", nil, function()
        if pendingGUID and atlas.removeAccountCharacter then atlas.removeAccountCharacter(pendingGUID) end
        confirm:Hide()
        atlas.refreshAccountSettings()
        if atlas.refreshDetails then atlas.refreshDetails() end
    end)
    ui.action(dialog, 240, 164, 160, 35, "Отмена", nil, function() confirm:Hide() end)
    confirm:SetScript("OnHide", function() pendingGUID = nil end)
    local clearConfirm, clearDialog = ui.journalDialog(panel, "MountAtlasClearStatistics", 580, 268)
    local clearTitle = ui.text(clearDialog, 24, 20, 532, 30, 20, "Очистить всю статистику", ui.gold)
    clearTitle:SetJustifyH("CENTER")
    ui.fill(clearDialog, 24, 54, 532, 1, ui.rule)
    local clearExplanation = ui.text(clearDialog, 28, 66, 524, 124, 16,
        "Удалить сохранённую статистику попыток всех персонажей, включая данные, импортированные из Rarity? История убийств из WoW будет загружена снова.", ui.paper)
    clearExplanation:SetJustifyH("CENTER")
    clearAcceptButton = ui.action(clearDialog, 110, 214, 170, 35, "Очистить", nil, function()
        if clearImportOnly then
            local state = atlas.rarityImportProgress and atlas.rarityImportProgress()
            if (state and state.running) or type(atlas.clearRarityImport) ~= "function" then return end
            atlas.clearRarityImport()
        elseif atlas.clearAttemptStatistics then atlas.clearAttemptStatistics() end
        clearConfirm:Hide()
    end)
    ui.action(clearDialog, 300, 214, 170, 35, "Отмена", nil, function() clearConfirm:Hide() end)
    local function showClearConfirmation(importOnly)
        clearImportOnly = importOnly
        clearTitle:SetText(importOnly and "Удалить импорт Rarity" or "Очистить всю статистику")
        clearExplanation:SetText(importOnly
            and "Удалить импортированные счётчики Rarity? Попытки, записанные PawAtlas, и история убийств из WoW сохранятся."
            or "Удалить сохранённую статистику попыток всех персонажей, включая данные, импортированные из Rarity? История убийств из WoW будет загружена снова.")
        clearAcceptButton.caption:SetText(importOnly and "Удалить" or "Очистить")
        clearAcceptButton:SetEnabled(true)
        clearAcceptButton:SetAlpha(1)
        refreshImport()
        clearConfirm:Show()
    end
    clearImportButton = integrationLink(integrations, "Удалить импорт Rarity", ui.muted, function() showClearConfirmation(true) end)
    clearImportButton:SetPoint("LEFT", importButton, "RIGHT", 22, 0)
    ui.action(account, 480, 26, 226, 34, "Очистить всю статистику", nil, function() showClearConfirmation(false) end)
    clearConfirm:SetScript("OnHide", function() clearImportOnly = nil end)
    account:SetScript("OnHide", function() confirm:Hide(); clearConfirm:Hide() end)
    integrations:HookScript("OnShow", function() refreshImport() end)
    integrations:SetScript("OnHide", function()
        clearConfirm:Hide()
        importDetails:Hide()
        if summary then summary:Hide() end
        if preview then
            preview:cancelPending()
            preview:Hide()
        end
    end)
    local characters = ui.scrollingList(account, 0, 146, 706, 42, 7)
    ui.enableCharacterReorder(characters, 42)
    local function showVisibilityTooltip(button)
        local record = button:GetParent().item
        if not record then return end
        local hidden = atlas.isWarbandCharacterHidden(record.guid)
        if not GameTooltip:IsOwned(button) then GameTooltip:SetOwner(button, "ANCHOR_TOP") end
        ui.tooltipTitle(L(hidden and "Показать в отряде" or "Скрыть из отряда"))
        GameTooltip:Show()
    end
    local function hideVisibilityTooltip(button)
        if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    end
    for _, row in ipairs(characters.rows) do
        row.grip = ui.dragGrip(row, 4, 14)
        row.pin = ui.characterPinButton(row, (pinColumnWidth - 28) / 2, 5, characters)
        row.stripe = row:CreateTexture(nil, "BACKGROUND")
        row.stripe:SetAllPoints()
        row.stripe:SetColorTexture(.55, .68, .76, .075)
        row.icon = ui.icon(row, 114, 7, 24, "Unknown")
        row.name = ui.text(row, 148, 0, 202, 38, 16, "")
        row.realm = ui.text(row, 360, 0, 185, 38, 15, "", ui.muted)
        row.name.atlasGameText = true
        row.realm.atlasGameText = true
        row.level = ui.text(row, 560, 0, 80, 38, 16, "", ui.gold)
        row.visibility = ui.button(row, 79, 5, 28, 28, function()
            local record = row.item
            if not record then return end
            if atlas.setWarbandCharacterHidden(record.guid, not atlas.isWarbandCharacterHidden(record.guid)) then
                atlas.refreshAccountSettings()
            end
        end)
        row.visibility:ClearHighlightTexture()
        local eye = row.visibility:CreateTexture(nil, "ARTWORK")
        eye:SetPoint("CENTER")
        eye:SetSize(22, 22)
        eye:SetVertexColor(.65, .65, .65)
        row.visibility.glyph = eye
        row.visibility:HookScript("OnEnter", showVisibilityTooltip)
        row.visibility:HookScript("OnLeave", hideVisibilityTooltip)
        row.visibility:HookScript("OnHide", hideVisibilityTooltip)
        row.remove = ui.crossButton(row, 659, 5, 28, 28, function(self)
            if not row.item then return end
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            pendingGUID = row.item.guid
            characterName:SetText(row.item.name .. " · " .. row.item.realm)
            confirm:Show()
        end)
        settingTooltip(row.remove, "Убрать персонажа из учёта", "При следующем входе с включённым аддоном персонаж появится снова")
        row.level:SetJustifyH("RIGHT")
        row.name:SetMaxLines(1)
        row.realm:SetMaxLines(1)
    end
    function characters:onClick() end
    function characters:render(row, record, index)
        local hidden = atlas.isWarbandCharacterHidden(record.guid)
        local contentAlpha = hidden and .5 or 1
        row.draggable = self:canReorder(index)
        for _, dot in ipairs(row.grip) do dot:SetShown(row.draggable) end
        row.pin:setCharacter(record)
        row:SetAlpha(self.dragID == record.guid and .48 or 1)
        row.stripe:SetShown(index % 2 == 1)
        row.name:SetText(record.name)
        row.name:SetTextColor(unpack(ui.characterClassColor(record)))
        row.name:SetAlpha(contentAlpha)
        ui.setCharacterClassIcon(row.icon, record)
        row.icon:SetAlpha(contentAlpha)
        row.icon:SetDesaturated(hidden)
        row.realm:SetText(record.realm)
        row.realm:SetAlpha(contentAlpha)
        row.level:SetText(record.level or "—")
        row.level:SetAlpha(contentAlpha)
        row.visibility.glyph:SetTexture(controls .. (hidden and "VisibilityOff.tga" or "VisibilityOn.tga"))
        if GameTooltip:IsOwned(row.visibility) then showVisibilityTooltip(row.visibility) end
    end
    atlas.refreshAccountSettings = function()
        if integrations:IsVisible() then refreshImport() end
        if not account:IsVisible() then return end
        characterCount:SetText(L("Учтено персонажей: %d", atlas.accountCharacterCount()))
        characters.items = atlas.accountCharacters(true)
        characters:redraw()
    end
    account:SetScript("OnShow", atlas.refreshAccountSettings)
    local menu
    local dismiss = ui.button(fonts, 0, 74, 706, 404, function() menu:Hide() end)
    dismiss:SetFrameLevel(fonts:GetFrameLevel() + 3)
    dismiss:ClearHighlightTexture()
    dismiss:Hide()
    ui.text(fonts, 0, 96, 338, 26, 16, "Шрифт интерфейса", ui.muted)
    local picker = ui.action(fonts, 0, 126, 338, 36, nil, nil, function()
        menu:SetShown(not menu:IsShown())
    end)
    picker:SetFrameLevel(fonts:GetFrameLevel() + 4)
    local selectedName = ui.text(picker, 12, 0, 284, 36, 16, "")
    selectedName:SetMaxLines(1)
    ui.dropdownArrow(picker, 308, 9, 18)
    menu = ui.place(CreateFrame("Frame", nil, fonts), fonts, 0, 167, 338, 288)
    menu:SetFrameLevel(picker:GetFrameLevel() + 5)
    menu:EnableMouse(true)
    ui.dropdownSurface(menu)
    local choices = ui.scrollingList(menu, 8, 8, 322, 34, 8)
    for _, row in ipairs(choices.rows) do
        row.name = ui.text(row, 12, 0, 290, 30, 16, "")
        row.name:SetMaxLines(1)
        row.name:SetWordWrap(false)
        row:SetScript("OnEnter", function(self) self.name:SetTextColor(unpack(ui.gold)) end)
        row:SetScript("OnLeave", function(self)
            if self.item then self.name:SetTextColor(unpack(self.item.id == ui.selectedFont().id and ui.gold or ui.paper)) end
        end)
    end
    function choices:render(row, font)
        row.name:SetText(font.name)
        ui.setFont(row.name, 16, font.path)
        row.name:SetTextColor(unpack((font.id == ui.selectedFont().id or row:IsMouseOver()) and ui.gold or ui.paper))
    end
    function choices:onClick(font)
        ui.applyFont(font.id)
        atlas.refreshFontSettings()
        menu:Hide()
    end
    local sliderWidth, percentX, percentWidth, resetX = 226, 245, 50, 306
    local function fontSizeSetting(y, label, name, minimum, maximum, get, set)
        ui.text(fonts, 0, y, 338, 26, 16, label, ui.muted)
        local percent = ui.text(fonts, percentX, y + 26, percentWidth, 32, 15, "", ui.gold)
        percent:SetJustifyH("RIGHT")
        local slider = settingSlider(fonts, name, 0, y + 32, sliderWidth, minimum, maximum, 5)
        local function refresh()
            local value = get()
            if slider:GetValue() ~= value then slider:SetValue(value) end
            percent:SetText(("%d%%"):format(value))
        end
        slider:SetScript("OnValueChanged", function(_, value)
            if value ~= get() then set(value) end
            refresh()
        end)
        ui.resetButton(fonts, resetX, y + 26, function() set(100); refresh() end)
        return refresh
    end
    local refreshSize = fontSizeSetting(175, "Размер шрифта", "MountAtlasFontSize",
        ui.fontScales[1], ui.fontScales[#ui.fontScales], ui.selectedFontScale, ui.applyFontScale)
    local refreshGuideSize = fontSizeSetting(254, "Размер шрифта в гайдах", "PawAtlasGuideFontSize",
        ui.guideFontMin, ui.guideFontMax, ui.selectedGuideFontScale, ui.applyGuideFontScale)
    ui.text(fonts, 0, 333, 338, 26, 16, "Масштаб окна", ui.muted)
    local windowSize = settingSlider(fonts, "MountAtlasWindowScale", 0, 365, sliderWidth, 75, 125, 5)
    local windowPercent = ui.text(fonts, percentX, 359, percentWidth, 32, 15, "", ui.gold)
    local effectivePercent = ui.text(fonts, percentX, 385, percentWidth, 22, 14, "", ui.muted)
    windowPercent:SetJustifyH("RIGHT")
    effectivePercent:SetJustifyH("RIGHT")
    function atlas.refreshWindowScaleSetting(scale)
        local chosen = atlas.windowScale()
        local effective = math.floor((scale or atlas.effectiveWindowScale()) * 100 + .5)
        if windowSize:GetValue() ~= chosen then windowSize:SetValue(chosen) end
        windowPercent:SetText(("%d%%"):format(chosen))
        effectivePercent:SetText(chosen == effective and "" or ("(%d%%)"):format(effective))
    end
    windowSize:SetScript("OnValueChanged", function(_, value)
        if value ~= atlas.windowScale() then atlas.setWindowScale(value) end
    end)
    ui.resetButton(fonts, resetX, 359, function() atlas.setWindowScale(100) end)
    local movementX = 368
    local movementFade = ui.accountCheckbox(fonts, movementX, 93, 338, "Прозрачность при движении", "windowMovementFade",
        atlas.refreshWindowMovementAlpha)
    ui.setFont(movementFade.caption, 16)
    movementFade.caption:SetMaxLines(1)
    ui.text(fonts, movementX, 127, 338, 26, 16, "Степень прозрачности", ui.muted)
    local movementOpacity = settingSlider(fonts, "MountAtlasWindowMovementTransparency", movementX, 159, sliderWidth,
        0, atlas.windowMovementTransparencyMax, 5)
    local movementPercent = ui.text(fonts, movementX + percentX, 153, percentWidth, 32, 15, "", ui.gold)
    movementPercent:SetJustifyH("RIGHT")
    local function refreshMovementTransparency()
        local enabled, percent = atlas.windowMovementSettings()
        movementFade:SetChecked(enabled)
        movementOpacity:SetValue(percent)
        movementPercent:SetText(("%d%%"):format(percent))
    end
    movementOpacity:SetScript("OnValueChanged", function(_, value, userInput)
        if userInput then atlas.setWindowMovementTransparency(value) end
        movementPercent:SetText(("%d%%"):format(math.floor(value + .5)))
    end)
    ui.resetButton(fonts, movementX + resetX, 153, function()
        atlas.setWindowMovementTransparency()
        refreshMovementTransparency()
    end)
    atlas.refreshFontSettings = function()
        local selected = ui.selectedFont()
        selectedName:SetText(selected.name)
        ui.setFont(selectedName, 16, selected.path)
        choices.items = ui.fonts
        local listHeight = math.min(8, #choices.items) * 34
        choices:SetHeight(listHeight)
        menu:SetHeight(listHeight + 16)
        choices:redraw()
        refreshSize()
        refreshGuideSize()
        atlas.refreshWindowScaleSetting()
        refreshMovementTransparency()
    end
    menu:SetScript("OnShow", function()
        atlas.refreshFontSettings()
        choices:reveal(ui.selectedFont())
        dismiss:Show()
        picker:setActive(true)
    end)
    local function resetFontPicker()
        dismiss:Hide()
        picker:setActive(false)
    end
    menu:SetScript("OnHide", resetFontPicker)
    fonts:SetScript("OnHide", function()
        menu:Hide()
        resetFontPicker()
    end)
    menu:Hide()
    do
        local faint = CreateColor(.59, .46, .25, 0)
        local bronze = CreateColor(.59, .46, .25, .45)
        local middle = CreateColor(.37, .43, .44, .44)
        local stops = { { 92, faint }, { 126, bronze }, { 254, middle }, { 371, bronze }, { 406, faint } }
        for i = 2, #stops do
            local top, bottom = stops[i - 1], stops[i]
            local line = ui.fill(fonts, 353, top[1], 1, bottom[1] - top[1], { 1, 1, 1 })
            line:SetGradient("VERTICAL", bottom[2], top[2])
        end
    end
    do
        local gameTooltips = ui.accountCheckbox(tooltipSection, 0, 96, 338, "Включено", "gameTooltips", function()
            if atlas.initializeGameTooltips then atlas.initializeGameTooltips() end
            atlas.refreshGameTooltipSettings()
        end)
        settingTooltip(gameTooltips, "Подсказки в игре", "Показывать в игровых подсказках связанных маунтов, статус коллекции и название плана.")
        ui.setFont(gameTooltips.caption, 16)
        gameTooltips.caption:SetMaxLines(2)
        local guideAutoMarks = ui.accountCheckbox(tooltipSection, 368, 96, 338, "Автоотметки в свитках", "guideAutoMarks",
            atlas.applyGuideAutoMarks)
        ui.setFont(guideAutoMarks.caption, 16)
        settingTooltip(guideAutoMarks, "Автоотметки в свитках",
            "PawAtlas пробует определить выполнение шагов по данным игры. Твои ручные отметки имеют приоритет.")
        local warbandProgress = ui.accountCheckbox(tooltipSection, 368, 136, 338,
            "Показывать прогресс заданий отряда", "showWarbandQuestProgress", atlas.refreshWarbandQuestProgress)
        ui.setFont(warbandProgress.caption, 16)
        warbandProgress.caption:SetMaxLines(2)
        settingTooltip(warbandProgress, "Показывать прогресс заданий отряда",
            "При наведении на задание показывает, кто из персонажей его выполнил.")
        ui.fill(tooltipSection, 0, 183, 706, 1, ui.rule):SetAlpha(.65)
        local options = {}
        local function tooltipOption(x, y, width, label, key)
            local checkbox = ui.accountCheckbox(tooltipSection, x, y, width, label, key)
            ui.setFont(checkbox.caption, 16)
            checkbox.caption:SetMaxLines(2)
            options[key] = checkbox
        end
        tooltipOption(0, 200, 338, "Скрывать полученных", "tooltipHideCollected")
        tooltipOption(0, 240, 338, "Только активный план", "tooltipActivePlanOnly")
        tooltipOption(368, 200, 338, "Показывать попытки", "tooltipShowAttempts")
        tooltipOption(368, 240, 338, "Пустая строка перед блоком", "tooltipBlankLine")

        function atlas.refreshGameTooltipSettings()
            local enabled = atlas.gameTooltipsEnabled()
            local alpha = enabled and 1 or .4
            gameTooltips:SetChecked(enabled)
            guideAutoMarks:SetChecked(atlas.guideAutoMarksEnabled())
            warbandProgress:SetChecked(atlas.warbandQuestProgressEnabled())
            for key, checkbox in pairs(options) do
                checkbox:SetChecked(atlas.gameTooltipOption(key))
                checkbox:SetEnabled(enabled)
                checkbox:SetAlpha(alpha)
                checkbox.caption:SetAlpha(alpha)
            end
        end
        tooltipSection:SetScript("OnShow", atlas.refreshGameTooltipSettings)
    end
    ui.fill(integrationOptions, 0, 0, 706, 1, ui.rule):SetAlpha(.65)
    ui.text(integrationOptions, 0, 12, 690, 26, 17, "Интерфейс", ui.gold)
    local minimap = ui.accountCheckbox(integrationOptions, 0, 50, 338, "Значок миникарты", "minimapIcon")
    settingTooltip(minimap, "Значок миникарты", "ЛКМ — открыть / закрыть")
    minimap:SetScript("OnClick", function(self) atlas.setMinimapButtonShown(self:GetChecked() == true) end)
    atlas.refreshMinimapSetting = function(shown) minimap:SetChecked(shown) end
    local compartment = ui.accountCheckbox(integrationOptions, 368, 50, 338, "Меню модификаций", "addonCompartment")
    settingTooltip(compartment, "Меню модификаций", "ЛКМ — открыть / закрыть")
    compartment:SetScript("OnClick", function(self) atlas.setAddonCompartmentEnabled(self:GetChecked() == true) end)
    ui.fill(integrationOptions, 0, 100, 706, 1, ui.rule):SetAlpha(.65)
    ui.text(integrationOptions, 0, 112, 690, 26, 17, "Метки на карте", ui.gold)
    local function waypointChoice(label, provider)
        return integrationLink(integrationOptions, label, ui.muted, function()
            atlas.setWaypointProvider(provider)
            atlas.refreshIntegrationSettings()
        end, true)
    end
    local wowWaypoints, wowWaypointIcon = waypointChoice("Метки WoW", "wow")
    wowWaypoints:SetPoint("TOPLEFT", integrationOptions, "TOPLEFT", 0, -146)
    ui.setIcon(wowWaypointIcon, "Place")
    local tomTomWaypoints, tomTomWaypointIcon = waypointChoice("TomTom", "tomtom")
    tomTomWaypoints:SetPoint("LEFT", wowWaypoints, "RIGHT", 20, 0)
    local waypointStatus = ui.text(integrationOptions, 0, 0, 398, 40, 14, "", ui.muted)
    waypointStatus:ClearAllPoints()
    waypointStatus:SetPoint("LEFT", tomTomWaypoints, "RIGHT", 20, 0)
    waypointStatus:SetMaxLines(2)
    atlas.refreshIntegrationSettings = function()
        compartment:SetChecked(atlas.addonCompartmentEnabled())
        local preference = atlas.waypointPreference() or atlas.waypointProvider()
        local available = atlas.tomTomAvailable()
        wowWaypoints:setActive(preference == "wow")
        tomTomWaypoints:setActive(preference == "tomtom")
        tomTomWaypoints:SetEnabled(available)
        local logo = C_AddOns.DoesAddOnExist("TomTom") and C_AddOns.GetAddOnMetadata("TomTom", "IconTexture")
        local hasLogo = type(logo) == "string" and logo ~= ""
        tomTomWaypointIcon:SetTexture(hasLogo and logo or nil)
        tomTomWaypoints:SetAlpha(available and 1 or .55)
        tomTomWaypoints:fit(hasLogo)
        waypointStatus:SetText(available and "" or preference == "tomtom" and "TomTom недоступен. Используются метки WoW."
            or "TomTom недоступен")
    end
    integrations:HookScript("OnShow", function()
        minimap:SetChecked(atlas.minimapButtonShown())
        atlas.refreshIntegrationSettings()
    end)
    integrations:RegisterEvent("ADDON_LOADED")
    integrations:SetScript("OnEvent", function(self, _, name)
        if name == "TomTom" and self:IsVisible() then atlas.refreshIntegrationSettings() end
    end)

    makeEventSettings(eventSection)
    local expedition = ui.accountCheckbox(expeditionSection, 0, 96, 245, "Режим похода", "expeditionEnabled", atlas.refreshExpeditionTracker)
    settingTooltip(expedition, "Режим похода", "Показывать окно слежения за целями текущего плана.")
    atlas.refreshExpeditionEnabledSetting = function(enabled) expedition:SetChecked(enabled) end
    local expeditionPin = ui.accountCheckbox(expeditionSection, 0, 133, 245, "Закрепление", "expeditionPinned", function()
        local _, pinned = atlas.expeditionSettings()
        atlas.setExpeditionPinned(pinned)
    end)
    settingTooltip(expeditionPin, "Закрепление", "Закреплять окно слежения, чтобы его нельзя было перемещать.")
    atlas.refreshExpeditionPinSetting = function(pinned) expeditionPin:SetChecked(pinned) end
    ui.fill(expeditionSection, 267, 95, 1, 61, ui.rule):SetAlpha(.65)
    ui.text(expeditionSection, 308, 96, 338, 26, 16, "Прозрачность", ui.muted)
    local opacityValue = ui.text(expeditionSection, 644, 115, 62, 32, 15, "", ui.gold)
    opacityValue:SetJustifyH("RIGHT")
    local opacity = settingSlider(expeditionSection, "MountAtlasExpeditionTransparency", 308, 121, 318, 0, atlas.expeditionTransparencyMax, 5)
    settingTooltip(opacity, "Прозрачность", "Изменять прозрачность фона окна слежения.")
    opacity:SetHitRectInsets(0, 0, -4, -4)
    opacity:SetScript("OnValueChanged", function(_, value, userInput)
        if userInput then atlas.setExpeditionTransparency(value) end
        opacityValue:SetText(("%d%%"):format(math.floor(value + .5)))
    end)
    local function expeditionSizeSlider(name, label, y, minimum, maximum, setValue)
        ui.text(expeditionSection, 308, y, 338, 26, 16, label, ui.muted)
        local readout = ui.text(expeditionSection, 644, y + 19, 62, 32, 15, "", ui.gold)
        readout:SetJustifyH("RIGHT")
        local slider = settingSlider(expeditionSection, name, 308, y + 25, 318, minimum, maximum, 1)
        slider:SetHitRectInsets(0, 0, -4, -4)
        slider:SetScript("OnValueChanged", function(_, value, userInput)
            if userInput then setValue(value) end
        end)
        return slider, readout
    end
    local minWidth, maxWidth, minHeight, maxHeight = atlas.expeditionSizeLimits()
    local expeditionWidth, widthValue = expeditionSizeSlider("MountAtlasExpeditionWidth", "Ширина", 164, minWidth, maxWidth,
        function(value) atlas.setExpeditionSize(value, nil) end)
    local expeditionHeight, heightValue = expeditionSizeSlider("MountAtlasExpeditionHeight", "Высота", 232, minHeight, maxHeight,
        function(value) atlas.setExpeditionSize(nil, value) end)
    local function refreshExpeditionDimension(slider, readout, minimum, maximum, value)
        local currentMin, currentMax = slider:GetMinMaxValues()
        if currentMin ~= minimum or currentMax ~= maximum then slider:SetMinMaxValues(minimum, maximum) end
        if slider:GetValue() ~= value then slider:SetValue(value) end
        readout:SetText(("%d"):format(value))
    end
    atlas.refreshExpeditionSizeSettings = function(width, height)
        local minWidth, maxWidth, minHeight, maxHeight = atlas.expeditionSizeLimits()
        refreshExpeditionDimension(expeditionWidth, widthValue, minWidth, maxWidth, width)
        refreshExpeditionDimension(expeditionHeight, heightValue, minHeight, maxHeight, height)
    end
    ui.action(expeditionSection, 308, 306, 178, 33, "По умолчанию", nil, function()
        atlas.resetExpeditionSize()
    end)
    expeditionSection:SetScript("OnShow", function()
        atlas.refreshExpeditionSizeSettings(atlas.expeditionSize())
    end)
    for _, control in ipairs({ minimap, compartment, reminders, expedition, expeditionPin }) do
        ui.setFont(control.caption, 16)
        control.caption:SetMaxLines(2)
    end
    local function update()
        local link = ("|Hpawatlas:project|h|cff%02x%02x%02xZik|r|h"):format(
            math.floor(ui.gold[1] * 255), math.floor(ui.gold[2] * 255), math.floor(ui.gold[3] * 255))
        local developer = L("Разработчик: Zik"):gsub("Zik", function() return link end)
        author:SetText(developer .. (version ~= "" and ("  ·  " .. version) or ""))
        minimap:SetChecked(atlas.minimapButtonShown())
        atlas.refreshIntegrationSettings()
        local enabled, pinned, percent = atlas.expeditionSettings()
        expedition:SetChecked(enabled)
        expeditionPin:SetChecked(pinned)
        opacity:SetValue(percent)
        opacityValue:SetText(("%d%%"):format(percent))
        atlas.refreshFontSettings()
        refreshNotifications()
    end
    selectSection(fonts)
    panel:SetScript("OnShow", update)
    return panel
end
