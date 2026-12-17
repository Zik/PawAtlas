local _, atlas = ...
local ui = atlas.ui
local L = atlas.L
local media = LibStub("LibSharedMedia-3.0")
atlas.addTranslations("enUS", {
    ["Новый предмет для маунта"] = "New mount item",
    ["Скриншот при получении"] = "Screenshot on collection",
    ["Получен после %d попыток"] = "Obtained after %d attempts",
    ["Получен после %d попытки"] = "Obtained after %d attempts",
    ["Получен после 1 попытки"] = "Obtained after 1 attempt",
    ["Размер уведомления"] = "Notification size",
    ["Применить"] = "Apply",
})
local nativeSounds = {
    { id = "wow:achievement-earned", name = "WoW · Получение достижения", kit = 12891 },
    { id = "wow:reward", name = "WoW · Награда", kit = 31578 },
    { id = "wow:achievement", name = "WoW · Меню достижений", kit = 13832 },
    { id = "wow:coin", name = "WoW · Монеты", kit = 120 },
}

local function settings()
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    if type(MountAtlasAccountDB.settings) ~= "table" then MountAtlasAccountDB.settings = {} end
    return MountAtlasAccountDB.settings
end

local function sounds()
    local list = {}
    for _, sound in ipairs(nativeSounds) do list[#list + 1] = sound end
    for _, name in ipairs(media:List("sound")) do
        local file = media:Fetch("sound", name, true)
        if file and file ~= 1 and file ~= "" then
            list[#list + 1] = { id = "lsm:" .. name, name = name, file = file }
        end
    end
    return list
end

local function selectedSound()
    for _, sound in ipairs(sounds()) do
        if sound.id == settings().rewardSound then return sound end
    end
    return nativeSounds[1]
end

local soundHandle
local positionUnlocked = false
local function notificationScale()
    local value = settings().rewardScale
    if type(value) ~= "number" or value ~= value then return 1 end
    return math.max(.5, math.min(1.5, value))
end
local function soundVolume()
    local value = settings().rewardVolume
    if type(value) ~= "number" or value ~= value then return 1 end
    return math.max(0, math.min(1, value))
end

local function supportsVolume(sound)
    return sound.kit and C_Sound and type(C_Sound.PlaySound) == "function"
end

function atlas.playRewardSound()
    if soundHandle and StopSound then StopSound(soundHandle) end
    soundHandle = nil
    local sound = selectedSound()
    local ok, handle
    if supportsVolume(sound) then
        local volume = soundVolume()
        if volume == 0 then return end
        -- At 100% preserve the kit's native mix, as Rarity's PlaySound(12891) does.
        ok, handle = C_Sound.PlaySound(sound.kit, "SFX", false, false, nil, volume < 1 and volume or nil)
    elseif sound.kit and PlaySound then ok, handle = PlaySound(sound.kit, "SFX")
    elseif sound.file and PlaySoundFile then ok, handle = PlaySoundFile(sound.file, "SFX") end
    soundHandle = ok and handle or nil
end

local function hideTooltip(self)
    if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end

local function makeChatMessageEditor(parent, y, widgetName, key, defaultFormat, preview)
    ui.text(parent, 0, y, 480, 24, 15, "Формат сообщения", ui.muted)
    local formatFrame = ui.place(CreateFrame("Frame", nil, parent), parent, 0, y + 26, 614, 36)
    local formatSurface = ui.dropdownSurface(formatFrame)
    local edit = ui.place(CreateFrame("EditBox", widgetName, formatFrame), formatFrame, 10, 0, 594, 36)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(300)
    edit:SetTextInsets(4, 4, 0, 0)
    ui.setFont(edit, 15)
    local function formatFocus(focused)
        local color = focused and { .35, .48, .65, 1 } or { .25, .32, .42, 1 }
        for _, edge in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
            formatSurface[edge]:SetColorTexture(unpack(color))
        end
    end
    edit:SetScript("OnEditFocusGained", function() formatFocus(true) end)
    edit:SetScript("OnEditFocusLost", function() formatFocus(false) end)
    edit:SetTextColor(unpack(ui.paper))
    edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    edit:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    edit:SetScript("OnHide", function(self) self:ClearFocus() end)
    local sample = ui.text(parent, 8, y + 90, 690, 34, 14, "", ui.mint)
    sample:SetMaxLines(2)
    local applyFormat, applyCheck
    local function savedFormat()
        local saved = settings()[key]
        return type(saved) == "string" and saved:find("%S") and saved or defaultFormat()
    end
    local editSavedFormat = savedFormat()
    local function refreshSample()
        local value = edit:GetText()
        local template = value:match("%S") and value or defaultFormat()
        sample:SetText(preview(template))
        local dirty = value ~= savedFormat()
        applyFormat:SetEnabled(dirty)
        applyFormat:SetAlpha(dirty and 1 or .45)
        applyCheck:SetDesaturated(not dirty)
    end
    applyFormat = ui.place(CreateFrame("Button", nil, parent), parent, 622, y + 28, 32, 32)
    applyCheck = ui.icon(applyFormat, 5.5, 5.5, 21, "ObjectiveComplete")
    applyFormat:SetScript("OnClick", function()
        local value = edit:GetText()
        settings()[key] = value:match("%S") and value or nil
        editSavedFormat = savedFormat()
        edit:SetText(editSavedFormat)
        edit:ClearFocus()
        refreshSample()
    end)
    if applyFormat.SetMotionScriptsWhileDisabled then applyFormat:SetMotionScriptsWhileDisabled(true) end
    applyFormat:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); ui.tooltipTitle(L("Применить")); GameTooltip:Show()
    end)
    applyFormat:HookScript("OnLeave", hideTooltip)
    applyFormat:HookScript("OnHide", hideTooltip)
    edit:SetText(savedFormat())
    edit:SetScript("OnTextChanged", refreshSample)
    refreshSample()
    ui.resetButton(parent, 666, y + 28, function()
        settings()[key] = nil
        editSavedFormat = savedFormat()
        edit:SetText(editSavedFormat)
        refreshSample()
    end)
    -- Tokens are inserted at the current cursor, without replacing typed text.
    for i, token in ipairs({ "{название}", "{попытки}", "{вероятность}" }) do
        local x = (i - 1) * 170
        local button = ui.button(parent, x, y + 64, 160, 25, function()
            edit:SetFocus(); edit:Insert(L(token))
            refreshSample()
        end)
        local label = ui.text(button, 8, 0, 148, 25, 15, token, ui.gold)
        label:SetJustifyH("LEFT")
    end
    return function()
        local persisted = savedFormat()
        if edit:GetText() == editSavedFormat and edit:GetText() ~= persisted then edit:SetText(persisted) end
        editSavedFormat = persisted
        refreshSample()
    end
end

-- Only actual loot and learning events can announce a reward.
local pending, seen, toast = {}, {}, nil
local nextReward
local mascotPoses = { 1, 2, 3, 4, 6, 7, 8, 9 }
local lastMascotPose
local function nextMascotPose()
    -- Sample all remaining poses equally; consecutive rewards never repeat.
    local pose = math.random(lastMascotPose and #mascotPoses - 1 or #mascotPoses)
    if lastMascotPose and pose >= lastMascotPose then pose = pose + 1 end
    lastMascotPose = pose
    return mascotPoses[pose]
end
local function attemptCaption(count)
    if not count then return "" end
    if count == 1 then return L("Получен после 1 попытки") end
    local ending = count % 10 == 1 and count % 100 ~= 11
    return L(ending and "Получен после %d попытки" or "Получен после %d попыток", count)
end
local function screenshotReward(reward, frame)
    if reward.preview or settings().rewardScreenshot ~= true or type(Screenshot) ~= "function" then return end
    C_Timer.After(1, function()
        if settings().rewardScreenshot ~= true then return end
        if frame and (not frame:IsShown() or frame.reward ~= reward) then return end
        Screenshot()
    end)
end
local function applyToastPosition(frame)
    local position = settings().rewardPosition
    local function valid(value) return type(value) == "number" and value >= 0 and value <= 1 end
    frame:SetScale(notificationScale())
    -- SetPoint offsets are in the toast's units. Keep its screen-space centre
    -- stationary when its own scale differs from UIParent's scale.
    local unit = UIParent:GetEffectiveScale() / frame:GetEffectiveScale()
    frame:ClearAllPoints()
    if type(position) == "table" and valid(position.x) and valid(position.y) then
        frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", position.x * UIParent:GetWidth() * unit, position.y * UIParent:GetHeight() * unit)
    else
        frame:SetPoint("CENTER", UIParent, "BOTTOM", 0, (165 + frame:GetHeight() / 2) * unit)
    end
end

local function stopMoving(frame)
    if not frame.dragging then return end
    frame:StopMovingOrSizing()
    frame.dragging = nil
    local x, y = frame:GetCenter()
    local width, height = UIParent:GetSize()
    if not x or not y or width <= 0 or height <= 0 then return end
    local scale = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    settings().rewardPosition = {
        x = math.max(0, math.min(1, (x * scale - (UIParent:GetLeft() or 0)) / width)),
        y = math.max(0, math.min(1, (y * scale - (UIParent:GetBottom() or 0)) / height)),
    }
    applyToastPosition(frame)
end

local function setNotificationScale(value)
    if value ~= nil then
        if type(value) ~= "number" or value ~= value then return end
        value = math.max(.5, math.min(1.5, math.floor(value * 100 + .5) / 100))
    end
    settings().rewardScale = value
    if toast and toast:IsShown() and not toast.dragging then applyToastPosition(toast) end
end

atlas.notificationOptions = {
    defaultSound = nativeSounds[1].id,
    sounds = sounds, selected = selectedSound, volume = supportsVolume,
    scale = notificationScale, soundVolume = soundVolume, editor = makeChatMessageEditor,
    locked = function() return not positionUnlocked end,
    setScale = setNotificationScale,
}

local function makeToast()
    local frame = CreateFrame("Frame", "MountAtlasRewardToast", UIParent)
    frame:SetSize(480, 116)
    applyToastPosition(frame)
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        if positionUnlocked and self.preview then
            self.dragging = true
            self:StartMoving()
        end
    end)
    frame:SetScript("OnDragStop", stopMoving)
    frame:SetScript("OnHide", function(self)
        stopMoving(self)
        self.hovered = false
    end)
    frame:SetScript("OnEnter", function(self)
        self.hovered = true
        self.age = .25
        self:SetAlpha(1)
    end)
    frame:SetScript("OnLeave", function(self)
        self.hovered = false
        self.age = .25
    end)
    frame:SetScript("OnMouseUp", function(self, button)
        if self.preview then
            if button ~= "RightButton" then return end
        elseif button == "LeftButton" then
            local reward = self.reward
            if not atlas.openMountCard or not atlas.openMountCard(reward.mountID, nil, reward.itemFilter) then return end
        elseif button ~= "RightButton" then
            return
        end
        self:SetScript("OnUpdate", nil)
        self:Hide()
        nextReward()
    end)
    ui.rewardFrame(frame, 0, -12, 480, 124)
    local foreground = CreateFrame("Frame", nil, frame)
    foreground:SetAllPoints(frame)
    foreground:SetFrameLevel(frame:GetFrameLevel() + 2)
    foreground:EnableMouse(false)
    local mascot = foreground:CreateTexture(nil, "ARTWORK")
    ui.place(mascot, foreground, 0, -12, 126, 126)
    frame.mascot = mascot
    mascot:SetVertexColor(.90, .90, .90)
    frame.heading = ui.text(foreground, 130, 20, 236, 23, 13, "", ui.gold)
    frame.nameGlow = {}
    for _, offset in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 },
        { -1.5, -1.5 }, { 1.5, -1.5 }, { -1.5, 1.5 }, { 1.5, 1.5 } }) do
        local glow = ui.text(foreground, 130 + offset[1], 52 + offset[2], 236, 45, 18, "", { 1, .56, .12 })
        glow.atlasGameText = true
        glow.offsetX, glow.offsetY = offset[1], offset[2]
        glow:SetMaxLines(2)
        glow:SetDrawLayer("ARTWORK")
        glow:SetAlpha(0)
        frame.nameGlow[#frame.nameGlow + 1] = glow
    end
    frame.name = ui.text(foreground, 130, 52, 236, 45, 18, "", { 1, .74, .28 })
    frame.name.atlasGameText = true
    frame.name:SetMaxLines(2)
    frame.attempts = ui.text(foreground, 130, 87, 236, 19, 12, "", ui.muted)
    frame.attempts:SetMaxLines(1)
    for _, text in ipairs({ frame.heading, frame.name, frame.attempts }) do
        text:SetShadowColor(0, 0, 0, .95)
        text:SetShadowOffset(1, -1)
    end
    local icon, _, iconSlot = ui.itemIcon(foreground, 378, 26, 64)
    frame.icon = icon
    local shineClip = ui.place(CreateFrame("Frame", nil, frame), frame, 120, 11, 336, 97)
    shineClip:SetFrameLevel(frame:GetFrameLevel() + 1)
    shineClip:EnableMouse(false)
    shineClip:SetClipsChildren(true)
    local shine = shineClip:CreateTexture(nil, "BORDER")
    local shineAtlas = "ui-achievement-alert-glow-shine"
    local shineInfo = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(shineAtlas)
    local shineTopCrop, shineBottomCrop = 18 / 72, 12 / 72
    local shineHeight = 100 / (1 - shineTopCrop - shineBottomCrop)
    local shineWidth = shineHeight * (shineInfo and shineInfo.width / math.max(1, shineInfo.height) or 67 / 72)
    if shineInfo then shine:SetAtlas(shineAtlas, false)
    else
        shine:SetTexture("Interface\\AchievementFrame\\UI-Achievement-Alert-Glow")
        shine:SetTexCoord(.78125, .912109375, 0, .28125)
    end
    shine:SetSize(shineWidth, shineHeight)
    shine:SetBlendMode("ADD")
    frame.shine = shine
    function frame:updateShine(age)
        -- Match AchievementAlertFrame's single left-to-right pass: .2s in,
        -- .85s movement, with its final .5s fading away. Hover never restarts it.
        -- Keep the sprite caps beyond the clip, preserving its native aspect.
        if age >= 1.05 then shine:Hide(); return end
        shine:Show()
        local travel = math.max(0, math.min(1, (age - .2) / .85))
        shine:ClearAllPoints()
        shine:SetPoint("TOPLEFT", shineClip, "TOPLEFT", travel * (336 - shineWidth), shineHeight * shineTopCrop + 3)
        shine:SetAlpha(.85 * math.max(0, math.min(1, age / .2, (1.05 - age) / .5)))
    end
    frame.iconGlow = {}
    for i = 0, 23 do
        local tail = i % 8
        local spark = iconSlot:CreateTexture(nil, "OVERLAY", nil, 2)
        spark:SetTexture("Interface\\AddOns\\PawAtlas\\Media\\Controls\\SoftGlow.tga")
        spark:SetBlendMode("ADD")
        spark:SetVertexColor(1, .62 + .30 * (1 - tail / 8), .16 + .48 * (1 - tail / 8))
        spark:SetAlpha(.95 * (1 - tail / 8) ^ 1.6)
        frame.iconGlow[#frame.iconGlow + 1] = spark
    end
    function frame:updateIconGlow(age)
        local edge = 63
        for i, spark in ipairs(self.iconGlow) do
            local tail, stream = (i - 1) % 8, math.floor((i - 1) / 8)
            local p = (age / 3.2 * edge * 4 + stream * edge * 4 / 3 - tail * 3.5) % (edge * 4)
            local x, y
            if p < edge then x, y = p, 0
            elseif p < edge * 2 then x, y = edge, p - edge
            elseif p < edge * 3 then x, y = edge * 3 - p, edge
            else x, y = 0, edge * 4 - p end
            local size = tail == 0 and 18 or 12
            spark:ClearAllPoints()
            ui.place(spark, self, 378.5 + x - size / 2, 26.5 + y - size / 2, size, size)
        end
    end
    frame:Hide()
    return frame
end

nextReward = function()
    if toast and toast:IsShown() then return end
    local reward = table.remove(pending, 1)
    if not reward then return end
    local values = settings()
    local showToast = values.rewardToast ~= false
    if values.rewardSoundEnabled ~= false and (showToast or not reward.preview) then atlas.playRewardSound() end
    if not showToast and not reward.preview then screenshotReward(reward); nextReward(); return end
    toast = toast or makeToast()
    applyToastPosition(toast)
    toast.reward = reward
    toast.preview = reward.preview
    -- Choose only when a new toast starts, not on hover, fading or repositioning.
    toast.mascotPose = nextMascotPose()
    toast.mascot:SetTexture(string.format("Interface\\AddOns\\PawAtlas\\Media\\Illustrations\\Rewards\\GryphonReward%02d.tga", toast.mascotPose))
    toast.heading:SetText(reward.itemID and "Новый предмет для маунта" or "Новый маунт в коллекции")
    toast.name:SetText(reward.name)
    local nameY, nameHeight = reward.attempts and 44 or 52, reward.attempts and 40 or 45
    toast.name:ClearAllPoints(); ui.place(toast.name, toast, 130, nameY, 236, nameHeight)
    toast.attempts:SetText(attemptCaption(reward.attempts))
    toast.attempts:SetShown(reward.attempts ~= nil)
    for _, glow in ipairs(toast.nameGlow) do
        glow:ClearAllPoints(); ui.place(glow, toast, 130 + glow.offsetX, nameY + glow.offsetY, 236, nameHeight)
        glow:SetText(reward.name); glow:SetAlpha(0)
    end
    toast.icon:SetTexture(reward.icon)
    toast:SetAlpha(0)
    toast.age = 0
    toast.glowAge = 0
    toast:updateIconGlow(0)
    toast:updateShine(0)
    toast.hovered = false
    toast:SetScript("OnUpdate", function(self, elapsed)
        self.glowAge = self.glowAge + elapsed
        self:updateIconGlow(self.glowAge)
        self:updateShine(self.glowAge)
        local pulse = math.sin(math.pi * math.min(1, self.glowAge / 1.8)) ^ 2
        for _, glow in ipairs(self.nameGlow) do glow:SetAlpha(.025 + .16 * pulse) end
        self.name:SetTextColor(1, .74 + .14 * pulse, .28 + .36 * pulse)
        if self.hovered or (self.preview and positionUnlocked) then self:SetAlpha(1); return end
        self.age = self.age + elapsed
        local age = self.age
        self:SetAlpha(math.max(0, math.min(1, age / .25, (6.8 - age) / .6)))
        if age >= 6.8 then
            self:SetScript("OnUpdate", nil); self:Hide(); nextReward()
        end
    end)
    toast:Show()
    screenshotReward(reward, toast)
end

-- Item awards share the presentation only. They never mark a mount as learned.
function atlas.notifyPrerequisiteAward(item, link, icon, attempts, mountID)
    local name = link:match("|h%[(.-)%]|h")
    if not name or name == "" then return end
    local mounts = atlas.sharedPrerequisiteMounts(item)
    pending[#pending + 1] = {
        itemID = item, mountID = mountID, name = name, icon = icon or 134400, attempts = attempts,
        itemFilter = mounts and { name = name, mounts = mounts },
    }
    nextReward()
end

function atlas.setNotificationPositionUnlocked(value)
    positionUnlocked = value == true
    if positionUnlocked then
        atlas.previewMountNotification()
    else
        for i = #pending, 1, -1 do if pending[i].preview then table.remove(pending, i) end end
        if toast then
            stopMoving(toast)
            if toast.preview then toast:SetScript("OnUpdate", nil); toast:Hide() end
        end
        nextReward()
    end
end

function atlas.previewMountNotification()
    local candidate
    for _, mount in ipairs(atlas.mounts or {}) do
        candidate = candidate or mount
        local collected = select(11, C_MountJournal.GetMountInfoByID(mount.id))
        if not (issecretvalue and issecretvalue(collected)) and collected == true then candidate = mount; break end
    end
    if not candidate then return end
    for i = #pending, 1, -1 do if pending[i].preview then table.remove(pending, i) end end
    local saved = atlas.acquisitionAttempts and atlas.acquisitionAttempts("mount:" .. candidate.id)
    pending[#pending + 1] = { name = candidate.name, icon = candidate.icon or 132261,
        attempts = saved and saved.attempts or 42, preview = true }
    -- Repeated clicks restart only the example, never interrupt a real reward.
    if toast and toast.preview then toast:SetScript("OnUpdate", nil); toast:Hide() end
    nextReward()
end

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function lootNotifications()
    local account = MountAtlasAccountDB
    if type(account) == "table" and type(account.mountLootNotifications) == "table" then
        return account.mountLootNotifications
    end
end

-- The personal loot receipt can settle before the journal has loaded the mount name.
function atlas.announceMountLootAward(id, item, retry)
    local name = C_MountJournal.GetMountInfoByID(id)
    if readable(name) and type(name) == "string" and name ~= "" then
        atlas.notifyMountCollected(id, name, item)
    elseif (retry or 0) < 60 then
        C_Timer.After(.5, function() atlas.announceMountLootAward(id, item, (retry or 0) + 1) end)
    end
end

local function received(id, retry, fromLoot, needsBossProof)
    if fromLoot and seen[id] == "learnedWhileWaiting" then
        -- Give the confirmed learn its own journal window on the existing timer.
        seen[id], retry = "learned", 0
    end
    local ok, name, _, icon, _, _, _, _, _, _, _, collected = pcall(C_MountJournal.GetMountInfoByID, id)
    if not ok or not readable(name) or type(name) ~= "string" or name == ""
        or not readable(collected) or type(collected) ~= "boolean" or (not fromLoot and not collected) then
        if retry < 60 then
            C_Timer.After(.5, function() received(id, retry + 1, fromLoot, needsBossProof) end)
        else
            if fromLoot then atlas.finishMountDrop(id, true) end
            seen[id] = nil
        end
        return
    end
    if fromLoot and seen[id] == "waitingForOwnership" then
        if collected then seen[id] = nil; return end
        seen[id] = "loot"
    end
    if atlas.mountLootAttemptsPending(id) then
        C_Timer.After(.25, function() received(id, retry, fromLoot, needsBossProof) end)
        return
    end
    if collected and (not fromLoot or seen[id] ~= "learned") and atlas.completePlanTarget then atlas.completePlanTarget(id) end
    local previous, discard
    if fromLoot then
        previous, discard = atlas.finishMountDrop(id, collected and seen[id] ~= "learned")
        if discard then seen[id] = "learned"; return end
    end
    if not readable(icon) or (type(icon) ~= "number" and type(icon) ~= "string") then icon = 132261 end
    local acquired = atlas.acquisitionAttempts("mount:" .. id)
    -- A wipe or map change can end the wait without a winning roll. The
    -- reward still gets its notification, never the previous run's total.
    if not acquired and not needsBossProof then
        for _, mount in ipairs(atlas.mounts) do
            if mount.id == id then acquired = atlas.captureMountAcquisition(mount); break end
        end
    end
    if previous == acquired then acquired = nil end
    if fromLoot and not collected and seen[id] ~= "learned" then
        -- Keep the loot-to-learn deduplication across reloads and characters.
        if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
        local notifications = lootNotifications() or {}
        notifications[id] = true
        MountAtlasAccountDB.mountLootNotifications = notifications
    end
    pending[#pending + 1] = {
        mountID = id, name = name, icon = icon,
        attempts = acquired and (acquired.totalAttempts or acquired.attempts),
    }
    nextReward()
end

local function announceMountItem(item, trackedReward, personalDrop, lineID)
    local id = atlas.mountDropID(item)
    if not readable(id) or type(id) ~= "number" or id <= 0 then return false end
    local collected = select(11, C_MountJournal.GetMountInfoByID(id))
    local known = readable(collected) and type(collected) == "boolean"
    if not known or not collected then
        local repeatDrop = personalDrop and atlas.beginMountDrop(id, item, lineID, not known)
        if not known and not repeatDrop and not personalDrop then return false end
        if not repeatDrop and (seen[id] or (lootNotifications() or {})[id]) then return true end
        -- Reuse the journal retry for a first personal drop even when its item is cached.
        seen[id] = (known or repeatDrop) and "loot" or "waitingForOwnership"
        if trackedReward then
            local boss = personalDrop and atlas.tracksBossVictory and atlas.tracksBossVictory(id)
            C_Timer.After(.2, function() received(id, 0, true, boss) end)
        else
            received(id, 0, true)
        end
    end
    return true
end

local waitingItemData = {}
function atlas.notifyMountItemLoot(item, trackedReward, personalDrop, lineID)
    if not C_MountJournal.GetMountFromItem or announceMountItem(item, trackedReward, personalDrop, lineID)
        or waitingItemData[item] then return end
    if not C_Item or not C_Item.GetItemInfoInstant then return end
    local _, _, _, _, _, class, subclass = C_Item.GetItemInfoInstant(item)
    local misc = Enum and Enum.ItemMiscellaneousSubclass
    if not trackedReward and not (misc and Enum.ItemClass and readable(class) and readable(subclass)
        and class == Enum.ItemClass.Miscellaneous
        and subclass == misc.Mount) then return end
    if not Item or not Item.CreateFromItemID
        or (C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(item)) then return end
    waitingItemData[item] = true
    Item:CreateFromItemID(item):ContinueOnItemLoad(function()
        waitingItemData[item] = nil
        announceMountItem(item, trackedReward, personalDrop, lineID)
    end)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:RegisterEvent("UI_SCALE_CHANGED")
events:SetScript("OnEvent", function(self, event, id)
    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        self:RegisterEvent("NEW_MOUNT_ADDED")
    elseif event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" then
        if toast then toast:StopMovingOrSizing(); toast.dragging = nil; applyToastPosition(toast) end
    elseif event == "NEW_MOUNT_ADDED" and readable(id) and type(id) == "number" then
        local notifications = lootNotifications()
        local shownAtLoot = notifications and notifications[id]
        if shownAtLoot or seen[id] == "loot" or seen[id] == "waitingForOwnership" then
            if shownAtLoot then notifications[id] = nil end
            seen[id] = seen[id] == "waitingForOwnership" and "learnedWhileWaiting" or "learned"
            if atlas.completePlanTarget then atlas.completePlanTarget(id) end
            return
        end
        if seen[id] then return end
        seen[id] = "learned"
        -- Let the receipt and attempt handlers settle before the collection toast.
        local boss = (atlas.pendingBossReward and atlas.pendingBossReward(id))
            or (atlas.killStatistics and atlas.killStatistics[id] and atlas.mountLootAttemptsPending(id))
        C_Timer.After(.25, function() received(id, 0, false, boss) end)
    end
end)
