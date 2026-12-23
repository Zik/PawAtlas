local _, atlas = ...
local ui, L = atlas.ui, atlas.L
local legacyFormat, optionsFormat, treeFormat, huntFormat = "PawAtlas1", "PawAtlas2", "PawAtlas3", "PawAtlas4"
local format = "PawAtlas5"
local profileLimit, nameLimit, codeLimit = 30, 96, 16384

local function accountSettings(write)
    if write then
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
    end
    local settings = type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB.settings
    return type(settings) == "table" and settings or nil
end

local function validText(value, chatTemplate)
    if value:find("[%z\1-\31\127]") or (not chatTemplate and value:find("|", 1, true)) then return false end
    local offset, letters = 1, 0
    while offset <= #value do
        letters = letters + 1
        if chatTemplate and letters > 300 then return false end
        local lead = value:byte(offset)
        if lead < 128 then
            offset = offset + 1
        else
            local count = lead >= 194 and lead <= 223 and 2 or lead >= 224 and lead <= 239 and 3
                or lead >= 240 and lead <= 244 and 4 or nil
            local first = value:byte(offset + 1)
            if not count or not first or first < 128 or first > 191
                or (lead == 224 and first < 160) or (lead == 237 and first > 159)
                or (lead == 240 and first < 144) or (lead == 244 and first > 143) then return false end
            for i = 2, count - 1 do
                local byte = value:byte(offset + i)
                if not byte or byte < 128 or byte > 191 then return false end
            end
            offset = offset + count
        end
    end
    return true
end

local function validName(name)
    if type(name) ~= "string" then return end
    name = name:match("^[ \t\r\n\f\v]*(.-)[ \t\r\n\f\v]*$")
    if #name > 0 and #name <= nameLimit and validText(name) then return name end
end

local function validFont(id)
    return type(id) == "string" and #id > 0 and #id <= 192 and validText(id)
        and (id:match("^[A-Za-z0-9_%-]+$") ~= nil or id:match("^lsm:.+$") ~= nil)
end

local function integer(value, minimum, maximum)
    return type(value) == "number" and value >= minimum and value <= maximum
        and value % 1 == 0
end

-- The switch order is shared by all profile formats with options.
local switches = {
    {"gameTooltips"}, {"tooltipHideCollected"}, {"tooltipActivePlanOnly"},
    {"tooltipShowAttempts", true}, {"tooltipBlankLine", true}, {"guideAutoMarks"}, {"showWarbandQuestProgress"},
    {"expeditionEnabled"}, {"expeditionPinned"}, {"expeditionHideCombat"}, {"expeditionHideRaid"},
    {"expeditionHideDungeon"}, {"expeditionHideArena"},
    {"rewardToast", true}, {"rewardScreenshot"}, {"rewardSoundEnabled", true},
    {"chatMessages", true}, {"mountCollectionChat", true}, {"eventRemindersEnabled"},
}

-- Store screen fractions as integers so the code is independent of locale and UI scale.
local function positionCode(point)
    if type(point) ~= "table" then return "" end
    local function fraction(n) return type(n) == "number" and n >= 0 and n <= 1 end
    if not fraction(point.x) or not fraction(point.y) then return "" end
    return math.floor(point.x*1000000+.5) .. "," .. math.floor(point.y*1000000+.5)
end

local function readPosition(code)
    if code == "" then return nil end
    local x, y = code:match("^(%d+),(%d+)$")
    if x and #x <= 7 and #y <= 7 and tonumber(x) <= 1000000 and tonumber(y) <= 1000000 then
        return {x=tonumber(x)/1000000, y=tonumber(y)/1000000}
    end
end

local function reminderKey(key)
    if type(key) ~= "string" or #key > 32 then return false end
    local group = key:match("^(%a+):%d+$")
    return group == "holiday" or group == "worldQuest" or group == "timewalking" or group == "mount"
        or key == "timeways:VI"
end

local function reminderCode(muted)
    local entries = {}
    if type(muted) == "table" then
        for key, value in pairs(muted) do
            -- Explicit false overrides a muted individual mount in this group.
            if reminderKey(key) and type(value) == "boolean" then
                entries[#entries+1] = (value and "1" or "0") .. key
            end
        end
    end
    table.sort(entries)
    return table.concat(entries, ",")
end

local function readReminders(code)
    local muted = {}
    if code == "" then return muted end
    for entry in (code .. ","):gmatch("(.-),") do
        local state, key = entry:match("^([01])(.+)$")
        if not reminderKey(key) or muted[key] ~= nil then return end
        muted[key] = state == "1"
    end
    return muted
end

local function captureOptions(settings)
    local volume = settings.rewardVolume
    local options = {
        rewardVolume = type(volume) == "number" and math.floor(atlas.notificationOptions.soundVolume()*100+.5) or 100,
        rewardSound = settings.rewardSound or atlas.notificationOptions.defaultSound,
        chatMessageFormat = settings.chatMessageFormat or "",
        mountCollectionMessageFormat = settings.mountCollectionMessageFormat or "",
        expeditionPosition = positionCode(settings.expeditionPosition),
        rewardPosition = positionCode(settings.rewardPosition),
        eventReminderMuted = reminderCode(settings.eventReminderMuted),
    }
    for _, switch in ipairs(switches) do
        local value = settings[switch[1]]
        options[switch[1]] = value == true or (value == nil and switch[2] == true)
    end
    return options
end

local function validOptions(options)
    if type(options) ~= "table" or not integer(options.rewardVolume, 0, 100) then return false end
    for _, switch in ipairs(switches) do
        if type(options[switch[1]]) ~= "boolean" then return false end
    end
    local sound = options.rewardSound
    if type(sound) ~= "string" or #sound > 256 or not validText(sound)
        or not (sound:match("^wow:[%w%-]+$") or sound:match("^lsm:.+$")) then return false end
    for _, key in ipairs({"chatMessageFormat", "mountCollectionMessageFormat"}) do
        local text = options[key]
        if type(text) ~= "string" or not validText(text, true) then return false end
    end
    for _, key in ipairs({"expeditionPosition", "rewardPosition"}) do
        local code = options[key]
        if type(code) ~= "string" or code ~= positionCode(readPosition(code)) then return false end
    end
    local muted = options.eventReminderMuted
    return type(muted) == "string" and #muted <= 6144 and readReminders(muted) ~= nil
end

local function validDisplay(v)
    return type(v) == "table" and validFont(v.font)
        and integer(v.fontScale, ui.fontScales[1], ui.fontScales[#ui.fontScales])
        and integer(v.windowScale, 75, 125)
end

local function validValues(v)
    local minWidth, _, minHeight = atlas.expeditionSizeLimits()
    return validDisplay(v) and (v.tree == nil or (v.options ~= nil and validDisplay(v.tree)))
        and (v.hunt == nil or (v.tree ~= nil and validDisplay(v.hunt)))
        and (v.headerLayout == nil or (v.hunt ~= nil and integer(v.headerLayout, 0, 7)))
        and integer(v.guideFontScale, ui.guideFontMin, ui.guideFontMax)
        and type(v.windowMovementFade) == "boolean"
        and integer(v.windowMovementTransparency, 0, atlas.windowMovementTransparencyMax)
        and (v.expeditionWidth == 0 or integer(v.expeditionWidth, minWidth, 32768))
        and (v.expeditionHeight == 0 or integer(v.expeditionHeight, minHeight, 32768))
        and integer(v.expeditionTransparency, 0, atlas.expeditionTransparencyMax)
        and integer(v.rewardScale, 50, 150)
        and (v.options == nil or validOptions(v.options))
end

local function snapshot()
    local settings = accountSettings() or {}
    local fades, windowTransparency = atlas.windowMovementSettings()
    local _, _, expeditionTransparency = atlas.expeditionSettings()
    local font = type(MountAtlasDB) == "table" and MountAtlasDB.font
    local treeFont = type(MountAtlasDB) == "table" and MountAtlasDB.treeFont
    local huntFont = type(MountAtlasDB) == "table" and (MountAtlasDB.huntFont or font)
    return {
        font = validFont(font) and font or ui.selectedFont().id,
        fontScale = ui.selectedFontScale(),
        guideFontScale = ui.selectedGuideFontScale(),
        windowScale = atlas.windowScale(),
        headerLayout = atlas.headerLayout(),
        tree = {
            font = validFont(treeFont) and treeFont or ui.selectedTreeFont().id,
            fontScale = ui.selectedTreeFontScale(),
            windowScale = atlas.treeWindowScale(),
        },
        hunt = {
            font = validFont(huntFont) and huntFont or ui.selectedHuntFont().id,
            fontScale = ui.selectedHuntFontScale(),
            windowScale = atlas.huntWindowScale(),
        },
        windowMovementFade = fades,
        windowMovementTransparency = windowTransparency,
        expeditionWidth = settings.expeditionWidth or 0,
        expeditionHeight = settings.expeditionHeight or 0,
        expeditionTransparency = expeditionTransparency,
        rewardScale = settings.rewardScale == nil and 100 or math.floor(atlas.notificationOptions.scale() * 100 + .5),
        options = captureOptions(settings),
    }
end

local function matchesAppearance(profile, values)
    local function fontID(id)
        local font = ui.fontByID(id)
        return font and font.id or id
    end
    if fontID(profile.font) ~= fontID(values.font) then return false end
    -- Equal values can still be pinned. Default and older profiles restore inheritance.
    if not profile.hunt then
        local db = type(MountAtlasDB) == "table" and MountAtlasDB
        local settings = accountSettings()
        if db and (db.huntFont ~= nil or db.huntFontScale ~= nil)
            or settings and settings.huntWindowScale ~= nil then return false end
    end
    if profile.options then
        for key, value in pairs(values.options) do
            if profile.options[key] ~= value then return false end
        end
    end
    for key, current in pairs(values) do
        if key == "tree" or key == "hunt" then
            local display = profile[key] or profile
            if fontID(display.font) ~= fontID(current.font) or display.fontScale ~= current.fontScale
                or display.windowScale ~= current.windowScale then return false end
        elseif key == "headerLayout" then
            if current ~= (profile.headerLayout or 0) then return false end
        elseif key ~= "font" and key ~= "options" and current ~= profile[key] then return false end
    end
    return true
end

local function apply(v)
    local settings = accountSettings(true)
    local options = v.options
    if options then
        for _, switch in ipairs(switches) do settings[switch[1]] = options[switch[1]] end
        settings.rewardSound = options.rewardSound
        settings.rewardVolume = options.rewardVolume / 100
        settings.chatMessageFormat = options.chatMessageFormat ~= "" and options.chatMessageFormat or nil
        settings.mountCollectionMessageFormat = options.mountCollectionMessageFormat ~= "" and options.mountCollectionMessageFormat or nil
        settings.eventReminderMuted = readReminders(options.eventReminderMuted)
        settings.expeditionPosition = readPosition(options.expeditionPosition)
        settings.rewardPosition = readPosition(options.rewardPosition)
    end
    ui.applyFontScale(v.fontScale)
    ui.applyGuideFontScale(v.guideFontScale)
    ui.applyFont(v.font, true)
    settings.windowMovementFade = v.windowMovementFade
    atlas.setWindowMovementTransparency(v.windowMovementTransparency)
    atlas.setWindowScale(v.windowScale)
    atlas.setHeaderLayout(v.headerLayout or 0)
    local tree = v.tree or v
    ui.applyTreeFont(tree.font, true)
    ui.applyTreeFontScale(tree.fontScale)
    atlas.setTreeWindowScale(tree.windowScale)
    ui.applyHuntFont(v.hunt and v.hunt.font, true)
    ui.applyHuntFontScale(v.hunt and v.hunt.fontScale)
    atlas.setHuntWindowScale(v.hunt and v.hunt.windowScale)
    atlas.setExpeditionTransparency(v.expeditionTransparency)
    local width = v.expeditionWidth > 0 and v.expeditionWidth or nil
    local height = v.expeditionHeight > 0 and v.expeditionHeight or nil
    atlas.restoreExpeditionSize(width, height)
    atlas.notificationOptions.setScale(v.rewardScale / 100)
    if options then
        atlas.initializeGameTooltips()
        atlas.applyGuideAutoMarks()
        atlas.refreshWarbandQuestProgress()
        atlas.setExpeditionPinned(options.expeditionPinned)
        atlas.setExpeditionEnabled(options.expeditionEnabled)
        atlas.setEventRemindersEnabled(options.eventRemindersEnabled)
    end
end

local function encode(value)
    return (value:gsub("[^A-Za-z0-9_.-]", function(character) return ("%%%02X"):format(character:byte()) end))
end

local function decode(value)
    if value:find("[^A-Za-z0-9_.%%-]") or value:gsub("%%%x%x", ""):find("%%") then return end
    return (value:gsub("%%(%x%x)", function(hex) return string.char(tonumber(hex, 16)) end))
end

local function transferCode(profile)
    local v, options = profile.values, profile.values.options
    local version = v.headerLayout ~= nil and format
        or v.hunt and huntFormat or v.tree and treeFormat or options and optionsFormat or legacyFormat
    local fields = { version, encode(profile.name), encode(v.font), v.fontScale, v.guideFontScale, v.windowScale,
        v.windowMovementFade and 1 or 0, v.windowMovementTransparency, v.expeditionWidth, v.expeditionHeight,
        v.expeditionTransparency, v.rewardScale }
    if options then
        local bits = {}
        for i, switch in ipairs(switches) do bits[i] = options[switch[1]] and "1" or "0" end
        fields[13], fields[14], fields[15] = table.concat(bits), options.rewardVolume, encode(options.rewardSound)
        fields[16], fields[17] = encode(options.chatMessageFormat), encode(options.mountCollectionMessageFormat)
        fields[18], fields[19], fields[20] = options.expeditionPosition, options.rewardPosition, options.eventReminderMuted
    end
    if v.tree then fields[21], fields[22], fields[23] = encode(v.tree.font), v.tree.fontScale, v.tree.windowScale end
    if v.hunt then fields[24], fields[25], fields[26] = encode(v.hunt.font), v.hunt.fontScale, v.hunt.windowScale end
    if v.headerLayout ~= nil then fields[27] = v.headerLayout end
    return table.concat(fields, "~")
end

local function readCode(code)
    if type(code) ~= "string" or #code > codeLimit then return end
    code = code:match("^%s*(.-)%s*$")
    local fields = {}
    for value in (code .. "~"):gmatch("(.-)~") do fields[#fields + 1] = value end
    if not ((#fields == 12 and fields[1] == legacyFormat) or (#fields == 20 and fields[1] == optionsFormat)
        or (#fields == 23 and fields[1] == treeFormat) or (#fields == 26 and fields[1] == huntFormat)
        or (#fields == 27 and fields[1] == format)) then return end
    local name = validName(decode(fields[2]))
    if not name then return end
    for i = 4, 12 do
        if not fields[i]:match("^%d%d?%d?%d?%d?$") then return end
        fields[i] = tonumber(fields[i])
    end
    if fields[7] ~= 0 and fields[7] ~= 1 then return end
    local values = {
        font = decode(fields[3]),
        fontScale = fields[4], guideFontScale = fields[5], windowScale = fields[6],
        windowMovementFade = fields[7] == 1, windowMovementTransparency = fields[8],
        expeditionWidth = fields[9], expeditionHeight = fields[10],
        expeditionTransparency = fields[11], rewardScale = fields[12],
    }
    if fields[1] ~= legacyFormat then
        local bits = fields[13]
        if #bits ~= #switches or bits:find("[^01]") or not fields[14]:match("^%d%d?%d?$") then return end
        local options = {
            rewardVolume = tonumber(fields[14]), rewardSound = decode(fields[15]),
            chatMessageFormat = decode(fields[16]), mountCollectionMessageFormat = decode(fields[17]),
            expeditionPosition = fields[18], rewardPosition = fields[19], eventReminderMuted = fields[20],
        }
        for i, switch in ipairs(switches) do options[switch[1]] = bits:sub(i,i) == "1" end
        values.options = options
    end
    for i = 21, math.min(#fields, 26), 3 do
        if not fields[i+1]:match("^%d%d?%d?$") or not fields[i+2]:match("^%d%d?%d?$") then return end
        values[i == 21 and "tree" or "hunt"] = {
            font = decode(fields[i]), fontScale = tonumber(fields[i+1]), windowScale = tonumber(fields[i+2]),
        }
    end
    if fields[1] == format then
        if not fields[27]:match("^[0-7]$") then return end
        values.headerLayout = tonumber(fields[27])
    end
    if not validValues(values) then return end
    if values.options then
        values.options.eventReminderMuted = reminderCode(readReminders(values.options.eventReminderMuted))
    end
    return { name = name, values = values }
end

local function storedProfiles(write)
    local settings = accountSettings(write)
    local profiles = settings and settings.appearanceProfiles
    if write and type(profiles) ~= "table" then
        profiles = {}
        settings.appearanceProfiles = profiles
    end
    return type(profiles) == "table" and profiles or {}
end

local function editField(parent, x, y, width, maxLetters)
    local frame = ui.place(CreateFrame("Frame", nil, parent), parent, x, y, width, 34)
    local surface = ui.dropdownSurface(frame)
    local box = ui.place(CreateFrame("EditBox", nil, frame), frame, 0, 0, width, 34)
    box:SetAutoFocus(false)
    box:EnableMouse(true)
    box:SetMaxLetters(maxLetters)
    box:SetTextInsets(10, 10, 0, 0)
    ui.setFont(box, 14)
    local function onFocus(_, focused)
        local color = focused and ui.gold or ui.rule
        for _, edge in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
            surface[edge]:SetColorTexture(color[1], color[2], color[3], 1)
        end
    end
    box:SetScript("OnEditFocusGained", function(self) onFocus(self, true) end)
    box:SetScript("OnEditFocusLost", function(self) onFocus(self, false) end)
    return box
end

local function makeDialog(panel)
    local overlay, dialog = ui.journalDialog(panel, "MountAtlasAppearanceProfiles", 656, 444)
    -- This preset is never written to the user's profile list.
    local defaultProfile = { name = "Default", values = {
        font = ui.fonts[1].id, fontScale = 100, guideFontScale = 100,
        windowScale = 100, windowMovementFade = false, windowMovementTransparency = 50,
        expeditionWidth = 0, expeditionHeight = 0, expeditionTransparency = 0, rewardScale = 100,
        options = captureOptions({}),
    } }
    local selected, active, callback, confirmation
    local function selectActive(profile)
        if type(MountAtlasDB) ~= "table" then MountAtlasDB = {} end
        MountAtlasDB.activeAppearanceProfile = profile and profile ~= defaultProfile and profile.name or nil
    end
    ui.text(dialog, 26, 18, 535, 32, 22, L("SETTINGS_PROFILE"), ui.gold)
    ui.crossButton(dialog, 598, 16, 32, 32, function() overlay:Hide() end, L("UI_CLOSE"))
    ui.fill(dialog, 24, 54, 608, 1, ui.rule)
    ui.text(dialog, 26, 65, 600, 22, 14, L("SETTINGS_SAVE_CURRENT_SETTINGS"), ui.gold)
    local name = editField(dialog, 26, 91, 410, nameLimit)
    local function feedback(message, failed)
        local status = dialog.status
        status:SetText(message or "")
        status:SetTextColor(unpack(failed and { 1, .52, .43 } or ui.mint))
    end

    ui.text(dialog, 26, 139, 600, 22, 14, L("SETTINGS_SAVED_PROFILES"), ui.gold)
    local list = ui.scrollingList(dialog, 26, 167, 410, 31, 4, true)
    for _, row in ipairs(list.rows) do
        row:ClearHighlightTexture()
        row.surface = ui.surface(row, 0, 1, 396, 28, false, "SourceCard")
        row.caption = ui.text(row, 10, 0, 370, 30, 14, "", ui.paper)
        row.caption:SetMaxLines(1)
        row.caption.atlasGameText = true
        row.badge = ui.text(row, 286, 0, 97, 30, 13, L("SETTINGS_ACTIVE"), ui.mint)
        row.badge:SetJustifyH("RIGHT")
    end
    function list:render(row, profile)
        local focused = selected == profile
        for _, texture in ipairs(row.surface) do texture:SetAlpha(focused and 1 or .42) end
        row.caption:SetTextColor(unpack(focused and ui.gold or ui.paper))
        row.caption:SetWidth(active == profile and 268 or 370)
        row.badge:SetShown(active == profile)
        row.caption:SetText(profile.name)
    end

    local actions = {}
    local function profileAction(y, title, icon, onClick)
        local button = ui.settingsAction(dialog, 26, y, 34, "Settings\\" .. icon, title, onClick, nil, 182)
        actions[#actions+1] = button
        return button
    end
    local applyButton, exportButton, deleteButton
    local function setAvailable(button, enabled)
        button:SetEnabled(enabled)
        button:SetAlpha(enabled and 1 or .48)
    end
    local function redraw()
        local entries = {}
        local activeName = type(MountAtlasDB) == "table" and MountAtlasDB.activeAppearanceProfile
        local current = snapshot()
        active = nil
        for _, profile in ipairs(storedProfiles()) do
            if type(profile) == "table" and validName(profile.name) and atlas.searchKey(profile.name) ~= "default"
                and validValues(profile.values) then
                entries[#entries + 1] = profile
                if profile.name == activeName and matchesAppearance(profile.values, current) then active = profile end
            end
        end
        if not active and matchesAppearance(defaultProfile.values, current) then active = defaultProfile end
        table.sort(entries, function(a, b) return a.name < b.name end)
        table.insert(entries, 1, defaultProfile)
        selected = selected or active or defaultProfile
        list.items = entries
        list:redraw()
        list:reveal(selected)
        -- Applying a profile can change the font while this dialog remains visible.
        for _, button in ipairs(actions) do button:fit() end
        setAvailable(applyButton, selected ~= active)
        setAvailable(exportButton, selected ~= defaultProfile)
        setAvailable(deleteButton, selected ~= defaultProfile)
    end
    function list:onClick(profile)
        selected = profile
        name:SetText(profile == defaultProfile and "" or profile.name)
        feedback()
        redraw()
    end

    local confirm, confirmPanel = ui.journalDialog(panel, "MountAtlasAppearanceProfileConfirm", 460, 156)
    confirm:SetFrameLevel(overlay:GetFrameLevel() + 10)
    confirmPanel:SetFrameLevel(confirm:GetFrameLevel() + 1)
    local question = ui.text(confirmPanel, 24, 20, 412, 60, 16, "", ui.gold)
    question:SetJustifyH("CENTER")
    ui.dialogAction(confirmPanel, "LEFT", 20, L("SETTINGS_CONFIRM"), "Settings\\apply", function()
        local action = confirmation
        confirm:Hide()
        if action then action() end
    end)
    ui.dialogAction(confirmPanel, "RIGHT", 20, L("SETTINGS_CANCEL"), "Close", function() confirm:Hide() end)
    confirm:SetScript("OnHide", function() confirmation = nil end)
    local function ask(message, action)
        confirmation = action
        question:SetText(message)
        confirm:Show()
    end

    local function store(profile, imported)
        local profiles, index = storedProfiles()
        local fold = atlas.searchKey
        if fold(profile.name) == fold(defaultProfile.name) then
            feedback(L("SETTINGS_DEFAULT_PROFILE_RESERVED"), true)
            return
        end
        for i, existing in ipairs(profiles) do
            if type(existing) == "table" and validName(existing.name) and fold(existing.name) == fold(profile.name) then
                index = i
                break
            end
        end
        if not index and #profiles >= profileLimit then
            feedback(L("SETTINGS_SAVED_PROFILE_LIMIT_REACHED"), true)
            return
        end
        local function write()
            local activeName = type(MountAtlasDB) == "table" and MountAtlasDB.activeAppearanceProfile
            local replacesActive = index and profiles[index].name == activeName
            profiles = storedProfiles(true)
            profiles[index or (#profiles + 1)] = profile
            if not imported then selectActive(profile)
            elseif replacesActive then selectActive(nil) end
            selected = profile
            name:SetText(profile.name)
            feedback(imported and L("SETTINGS_PROFILE_IMPORTED") or L("SETTINGS_PROFILE_SAVED"))
            redraw()
        end
        if index then
            ask(L("SETTINGS_REPLACE_PROFILE_CONFIRM"), write)
        else
            write()
        end
    end

    local function save()
        local title = validName(name:GetText())
        name:ClearFocus()
        if not title then
            feedback(L("SETTINGS_INVALID_PROFILE_NAME"), true)
            return
        end
        local values = snapshot()
        if not validValues(values) then
            feedback(L("SETTINGS_PROFILE_SAVE_FAILED"), true)
            return
        end
        store({ name = title, values = values })
    end
    profileAction(91, "SETTINGS_SAVE", "save", save)
    name:SetScript("OnEnterPressed", save)

    applyButton = profileAction(167, "UI_APPLY", "apply", function()
        if not selected or not validValues(selected.values) then return end
        apply(selected.values)
        selectActive(selected)
        redraw()
        if callback then callback() end
        feedback(L("SETTINGS_PROFILE_APPLIED"))
    end)

    ui.fill(dialog, 24, 306, 608, 1, ui.rule)
    ui.text(dialog, 26, 315, 600, 23, 14, L("SETTINGS_TRANSFER_CODE_CTRL_C_CTRL_V"), ui.gold)
    local transfer = editField(dialog, 26, 344, 410, codeLimit)
    exportButton = profileAction(209, "SETTINGS_SHOW_CODE", "code", function()
        if not selected or selected == defaultProfile then return end
        transfer:SetText(transferCode(selected))
        transfer:SetFocus()
        transfer:HighlightText()
        feedback(L("SETTINGS_CODE_SELECTED_PRESS_CTRL_C"))
    end)
    deleteButton = profileAction(251, "SETTINGS_DELETE_PROFILE", "trash", function()
        if not selected or selected == defaultProfile then return end
        local profile = selected
        ask(L("SETTINGS_DELETE_PROFILE_CONFIRM"), function()
            local profiles = storedProfiles()
            for i, value in ipairs(profiles) do
                if value == profile then
                    table.remove(profiles, i)
                    break
                end
            end
            if type(MountAtlasDB) == "table" and MountAtlasDB.activeAppearanceProfile == profile.name then
                selectActive(nil)
            end
            selected = nil
            name:SetText("")
            transfer:SetText("")
            feedback(L("SETTINGS_PROFILE_DELETED"))
            redraw()
        end)
    end)
    local function import()
        local profile = readCode(transfer:GetText())
        transfer:ClearFocus()
        if not profile then
            feedback(L("SETTINGS_INVALID_PROFILE_CODE"), true)
            return
        end
        store(profile, true)
    end
    profileAction(344, "UI_IMPORT_ACTION", "import", import)
    transfer:SetScript("OnEnterPressed", import)
    dialog.status = ui.text(dialog, 28, 388, 590, 36, 14, "", ui.muted)
    for _, box in ipairs({ name, transfer }) do
        box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    end
    overlay:SetScript("OnHide", function()
        confirmation = nil
        confirm:Hide()
        name:ClearFocus()
        transfer:ClearFocus()
        callback = nil
    end)
    return function(refresh)
        callback = refresh
        selected = nil
        list:resetScroll()
        name:SetText("")
        transfer:SetText("")
        feedback()
        redraw()
        overlay:Show()
    end
end

function atlas.openAppearanceProfiles(panel, refresh)
    if not panel.openAppearanceProfiles then panel.openAppearanceProfiles = makeDialog(panel) end
    panel.openAppearanceProfiles(refresh)
end
