assert(_VERSION == "Lua 5.1", "This check requires Lua 5.1")

local methods = {}
for _, key in ipairs({ "ClearFocus", "ClearHighlightTexture", "EnableMouse", "HighlightText",
    "SetAlpha", "SetAutoFocus", "SetColorTexture", "SetFocus", "SetFrameLevel", "SetJustifyH",
    "SetMaxLetters", "SetMaxLines", "SetTextColor", "SetTextInsets", "SetWidth" }) do
    methods[key] = function() end
end
function methods:GetFrameLevel() return 0 end
function methods:SetScript(event, callback) self[event] = callback end
function methods:SetText(text) self.text = text end
function methods:GetText() return self.text end
function methods:SetEnabled(enabled) self.enabled = enabled end
function methods:SetShown(shown) self.shown = shown end
function methods:Show() self.shown = true end
function methods:Hide()
    self.shown = false
    if self.OnHide then self:OnHide() end
end

local boxes, buttons, dialogs, list = {}, {}, {}
function CreateFrame(kind)
    local widget = setmetatable({}, { __index = methods })
    if kind == "EditBox" then boxes[#boxes + 1] = widget end
    return widget
end

local ui = {
    fontScales = { 90, 110 }, guideFontMin = 80, guideFontMax = 150,
    gold = { 1, 1, 0 }, mint = { 0, 1, 0 }, paper = {}, rule = {}, muted = {},
    place = function(object) return object end, setFont = function() end,
    crossButton = function() end, fill = function() end, surface = function() return {} end,
    dropdownSurface = function() return {} end,
    fonts = { { id = "ptsans" } },
}
local atlas = { ui = ui, L = function(key) return key end, searchKey = string.lower,
    windowMovementTransparencyMax = 80, expeditionTransparencyMax = 100 }

function ui.journalDialog(_, name)
    local overlay, dialog = CreateFrame("Frame"), CreateFrame("Frame")
    dialogs[name] = overlay
    return overlay, dialog
end
function ui.text(_, _, _, _, _, _, value)
    local label = CreateFrame("FontString")
    label:SetText(value)
    return label
end
function ui.dialogAction(_, _, _, label, _, action)
    local button = CreateFrame("Button")
    button.click = action
    buttons[label] = button
    return button
end
function ui.settingsAction(parent, right, y, height, icon, title, action)
    local button = ui.dialogAction(parent, right, y, title, icon, action)
    function button:fit() end
    return button
end
function ui.scrollingList(_, _, _, _, _, capacity)
    list = { rows = {}, reveal = function() end }
    for i = 1, capacity do list.rows[i] = CreateFrame("Button") end
    function list:redraw()
        for i, row in ipairs(self.rows) do
            if self.items[i] then self:render(row, self.items[i]) end
        end
    end
    return list
end

local function account() return MountAtlasAccountDB and MountAtlasAccountDB.settings or {} end
local function character() return MountAtlasDB or {} end
local fonts = { ptsans = ui.fonts[1], ["lsm:PT Sans"] = ui.fonts[1] }
function ui.fontByID(id) return fonts[id] end
function ui.selectedFont() return fonts[character().font] or fonts.ptsans end
function ui.selectedFontScale() return character().fontScale or 100 end
function ui.selectedTreeFont() return fonts[character().treeFont] or fonts.ptsans end
function ui.selectedTreeFontScale() return character().treeFontScale or 100 end
function ui.selectedGuideFontScale() return character().guideFontScale or 100 end
function ui.applyFont(id) MountAtlasDB.font = id end
function ui.applyFontScale(scale) MountAtlasDB.fontScale = scale end
function ui.applyTreeFont(id) MountAtlasDB.treeFont = id end
function ui.applyTreeFontScale(scale) MountAtlasDB.treeFontScale = scale end
function ui.applyGuideFontScale(scale) MountAtlasDB.guideFontScale = scale end

function atlas.windowMovementSettings() return account().windowMovementFade == true, account().windowMovementTransparency or 50 end
function atlas.setWindowMovementTransparency(value) account().windowMovementTransparency = value end
function atlas.windowScale() return account().windowScale or 100 end
function atlas.setWindowScale(value) account().windowScale = value end
function atlas.treeWindowScale() return account().treeWindowScale or 100 end
function atlas.setTreeWindowScale(value) account().treeWindowScale = value end
function atlas.expeditionSettings() return false, false, account().expeditionTransparency or 0 end
function atlas.setExpeditionTransparency(value) account().expeditionTransparency = value end
function atlas.expeditionSizeLimits() return 300, 1200, 102, 900 end
function atlas.restoreExpeditionSize(w, h)
    account().expeditionWidth, account().expeditionHeight = w, h
end
function atlas.setExpeditionPinned(value) account().expeditionPinned = value end
function atlas.setExpeditionEnabled(value) account().expeditionEnabled = value end
function atlas.setEventRemindersEnabled(value) account().eventRemindersEnabled = value end
function atlas.initializeGameTooltips() end
function atlas.applyGuideAutoMarks() end
function atlas.refreshWarbandQuestProgress() end
atlas.notificationOptions = {
    defaultSound = "wow:achievement-earned",
    soundVolume = function() return account().rewardVolume or 1 end,
    scale = function() return account().rewardScale or 1 end,
    setScale = function(value) account().rewardScale = value end,
}

assert(loadfile("UI/AppearanceProfiles.lua"))("PawAtlas", atlas)
local panel, refreshes = {}, 0
local function open() atlas.openAppearanceProfiles(panel, function() refreshes = refreshes + 1 end) end
local function click(label)
    local button = assert(buttons[label], label)
    if button.enabled ~= false then button.click() end
end
local function import(code)
    boxes[2]:SetText(code)
    click("Импортировать")
end

open()
assert(not MountAtlasDB and not MountAtlasAccountDB, "Opening must not create profile storage")
assert(#list.items == 1 and list.items[1].name == "Default" and list.rows[1].badge.shown)
assert(buttons["Применить"].enabled == false, "Cannot reapply the active Default profile")
assert(not buttons["Удалить профиль"].enabled and not buttons["Показать код"].enabled)
boxes[1]:SetText("dEfAuLt")
click("Сохранить")
assert(not MountAtlasAccountDB, "The built-in profile must not be overwritten")

MountAtlasDB = { fontScale = 103, guideFontScale = 107, treeFont = "lsm:Tree Font", treeFontScale = 97, unrelated = true }
MountAtlasAccountDB = { settings = {
    windowScale = 109, treeWindowScale = 115, windowMovementFade = true, windowMovementTransparency = 43,
    expeditionWidth = 523, expeditionTransparency = 19, rewardScale = 1.17,
    gameTooltips = true, tooltipShowAttempts = false, guideAutoMarks = true, showWarbandQuestProgress = true,
    expeditionEnabled = true, expeditionPinned = true, expeditionHideArena = true,
    expeditionPosition = { x=.123456, y=.7 }, rewardPosition = { x=0, y=1 },
    rewardSound = "lsm:Bell ~ 1", rewardVolume = .34, rewardScreenshot = true,
    chatMessageFormat = "Мой ~ {название} | 100%", mountCollectionMessageFormat = "|cffffcc00{название}|r!",
    eventRemindersEnabled = true, eventReminderMuted = { ["holiday:141"]=false, ["mount:421"]=true, ["timeways:VI"]=true },
    waypointProvider = "wow",
} }
open()
assert(not list.rows[1].badge.shown, "Legacy custom settings must not be shown as Default")
local title = "Тёплый ~ 103%"
boxes[1]:SetText(title)
click("Сохранить")
assert(MountAtlasDB.activeAppearanceProfile == title and list.rows[2].badge.shown)
assert(not buttons["Применить"].enabled and buttons["Показать код"].enabled)
click("Показать код")
local saved = boxes[2]:GetText()
assert(saved:match("^PawAtlas3~") and not saved:find("Мой", 1, true))
assert(saved:match("~lsm%%3ATree%%20Font~97~115$"))

account().treeWindowScale = 111
open()
assert(not list.rows[2].badge.shown, "Manual changes must clear the active badge")
list:onClick(list.items[2])
assert(buttons["Применить"].enabled, "Allow restoring a modified appearance")
click("Применить")
assert(account().treeWindowScale == 115 and account().windowScale == 109 and list.rows[2].badge.shown and refreshes == 1)
click("Применить")
assert(refreshes == 1, "Applying the active profile again must be disabled")

local storage = account().appearanceProfiles
for _, bad in ipairs({
    saved .. "~extra", saved:gsub("PawAtlas3", "PawAtlas1"), saved:gsub("PawAtlas3", "PawAtlas2"),
    saved:gsub("~97~115$", "~89~115"), saved:gsub("~115$", "~126"), saved:gsub("Tree%%20Font", "Tree%%00Font"),
    saved:gsub("~103~", "~1e2~"), saved:gsub("~1~", "~2~"),
    saved:gsub("~ptsans~", "~lsm%%3A%%00font~"),
    saved:gsub("~34~", "~101~"), saved:gsub("123456,700000", "1000001,700000"),
    saved:gsub("1mount:421", "1settings:421"), saved:gsub("1mount:421", "1holiday:141"),
    saved:gsub("lsm%%3ABell", "file%%3ABell"), saved:gsub("~[01]+~34~", "~101~34~"),
    "PawAtlas1~%C0%AF~ptsans~103~107~109~1~43~523~0~19~117",
    string.rep("a", 16385),
}) do
    import(bad)
    assert(#storage == 1 and MountAtlasDB.activeAppearanceProfile == title)
end

local missing = "PawAtlas1~Travel~lsm%3AExtra%20Font~101~106~108~0~47~1800~0~11~123"
import(missing)
assert(#storage == 2 and MountAtlasDB.activeAppearanceProfile == title and refreshes == 1)
click("Применить")
assert(ui.selectedFont().id == "ptsans" and MountAtlasDB.fontScale == 101 and refreshes == 2)
assert(MountAtlasDB.treeFont == "lsm:Extra Font" and MountAtlasDB.treeFontScale == 101 and account().treeWindowScale == 108)
assert(account().rewardSound == "lsm:Bell ~ 1" and account().gameTooltips and account().expeditionPosition.x == .123456,
    "An old code changes appearance only")
click("Показать код")
assert(boxes[2]:GetText() == missing, "An unavailable font must survive import and export")
fonts["lsm:Extra Font"] = { id = "lsm:Extra Font" }
assert(ui.selectedFont().id == "lsm:Extra Font")
assert(MountAtlasDB.font == "lsm:Extra Font" and MountAtlasDB.fontScale == 101)
assert(MountAtlasDB.guideFontScale == 106 and account().windowScale == 108)
assert(account().windowMovementFade == false and account().windowMovementTransparency == 47)
assert(account().expeditionWidth == 1800 and account().expeditionHeight == nil)
assert(account().expeditionTransparency == 11 and account().rewardScale == 1.23)
assert(list.rows[2].badge.shown and refreshes == 2, "Local size limits must preserve the active badge")

import((missing:gsub("~108~", "~112~")))
assert(dialogs.MountAtlasAppearanceProfileConfirm.shown and storage[2].values.windowScale == 108)
click("Отмена")
assert(storage[2].values.windowScale == 108)
import((missing:gsub("~108~", "~112~")))
click("Подтвердить")
assert(storage[2].values.windowScale == 112 and account().windowScale == 108)
assert(not MountAtlasDB.activeAppearanceProfile and not list.rows[1].badge.shown)
click("Удалить профиль")
click("Подтвердить")
assert(#storage == 1 and account().windowScale == 108)

import("PawAtlas1~Alias~lsm%3APT%20Sans~101~106~108~0~47~0~150~11~123")
click("Применить")
assert(account().expeditionWidth == nil and account().expeditionHeight == 150)
assert(MountAtlasDB.font == "lsm:PT Sans" and list.rows[2].badge.shown)
list:onClick(list.items[1])
click("Применить")
assert(list.rows[1].badge.shown and not MountAtlasDB.activeAppearanceProfile)
assert(MountAtlasDB.fontScale == 100 and account().windowScale == 100 and account().rewardScale == 1)
assert(MountAtlasDB.treeFont == "ptsans" and MountAtlasDB.treeFontScale == 100 and account().treeWindowScale == 100)
assert(account().expeditionWidth == nil and account().expeditionHeight == nil)
assert(not account().expeditionEnabled and account().rewardSound == "wow:achievement-earned")
assert(not account().expeditionPosition and not account().rewardPosition and not account().chatMessageFormat)
assert(account().waypointProvider == "wow" and MountAtlasDB.unrelated and not buttons["Применить"].enabled)

-- A fresh player imports the code, previews it, and applies it explicitly.
MountAtlasDB = {}
MountAtlasAccountDB = { settings = { waypointProvider = "tomtom" }, attempts = { [42] = 17 } }
open()
import((saved:gsub("0holiday:141,1mount:421", "1mount:421,0holiday:141")))
assert(buttons["Применить"].enabled and account().gameTooltips == nil and not account().rewardPosition)
click("Применить")
assert(account().gameTooltips and not account().tooltipShowAttempts and account().guideAutoMarks and account().showWarbandQuestProgress)
assert(account().expeditionEnabled and account().expeditionPinned and account().expeditionHideArena)
assert(account().expeditionPosition.x == .123456 and account().expeditionPosition.y == .7)
assert(account().rewardPosition.x == 0 and account().rewardPosition.y == 1)
assert(account().rewardSound == "lsm:Bell ~ 1" and account().rewardVolume == .34 and account().rewardScreenshot)
assert(account().chatMessageFormat == "Мой ~ {название} | 100%" and account().mountCollectionMessageFormat == "|cffffcc00{название}|r!")
assert(account().eventRemindersEnabled and account().eventReminderMuted["holiday:141"] == false)
assert(account().eventReminderMuted["mount:421"] and account().eventReminderMuted["timeways:VI"])
assert(account().waypointProvider == "tomtom" and MountAtlasAccountDB.attempts[42] == 17)
assert(MountAtlasDB.treeFont == "lsm:Tree Font" and MountAtlasDB.treeFontScale == 97 and account().treeWindowScale == 115)
assert(list.rows[2].badge.shown and not buttons["Применить"].enabled)
account().eventReminderMuted["mount:421"] = nil
account().expeditionPosition.x = .5
open()
list:onClick(list.items[2])
assert(buttons["Применить"].enabled)
click("Применить")
assert(account().eventReminderMuted["mount:421"] and account().expeditionPosition.x == .123456)
click("Показать код")
assert(boxes[2]:GetText() == saved, "A complete profile must round-trip without sharing mutable settings")

local previous = saved:gsub("^PawAtlas3~[^~]+~", "PawAtlas2~Legacy~"):gsub("~[^~]*~[^~]*~[^~]*$", "")
import(previous)
click("Применить")
assert(MountAtlasDB.treeFont == "ptsans" and MountAtlasDB.treeFontScale == 103 and account().treeWindowScale == 109)
click("Показать код")
assert(boxes[2]:GetText() == previous, "A PawAtlas2 code keeps its original format")

-- Existing characters may already use another addon's font with the same name.
do
    local registry = { Expressway = "Interface\\AddOns\\External\\Expressway.ttf" }
    local media = { LOCALE_BIT_western = 1, LOCALE_BIT_ruRU = 2 }
    function media:Register(_, name, path) registry[name] = registry[name] or path end
    function media:List() return { "PT Sans", "Roboto", "Expressway" } end
    function media:HashTable() return registry end
    function media.RegisterCallback() end
    local env = setmetatable({
        LibStub = function() return media end, STANDARD_TEXT_FONT = "Fonts\\Default.ttf",
        QuestTitleFont = { GetFont = function() return "Fonts\\Title.ttf" end },
        MountAtlasDB = { font = "lsm:Expressway", fontScale = 103, guideFontScale = 117 },
        CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end,
    }, { __index = _G })
    local controls = {}
    setfenv(assert(loadfile("UI/Fonts.lua")), env)("PawAtlas", { ui = controls })
    assert(controls.selectedFont().path == registry.Expressway)
    assert(controls.fontByID("highway").path ~= registry.Expressway)
    assert(controls.fontByID("lsm:PT Sans") == controls.fontByID("ptsans"))
    assert(controls.fontByID("lsm:Expressway").name == "Expressway (LSM)")
    env.MountAtlasDB.font = "lsm:Expressway Bold"
    assert(controls.selectedFont().id == "ptsans" and not controls.fontByID("lsm:Expressway Bold"),
        "A missing shared font must not resolve to a different file with the same label")
    assert(controls.selectedFontScale() == 103 and controls.selectedGuideFontScale() == 117)
    local function label(tree)
        return { atlasTreeFont = tree, GetFont = function(self) return self.path, self.size end,
            SetFont = function(self, path, size) self.path, self.size = path, size end }
    end
    local main, tree = label(), label(true)
    controls.setFont(main, 20)
    controls.setFont(tree, 20)
    controls.applyTreeFont("roboto")
    controls.applyTreeFontScale(130)
    assert(main.path == registry["PT Sans"] and main.size == 20.6)
    assert(tree.path == registry.Roboto and tree.size == 22)
    controls.applyFont("lsm:Expressway")
    controls.applyFontScale(90)
    assert(main.path == registry.Expressway and main.size == 18 and tree.path == registry.Roboto and tree.size == 22)
end
print("Appearance profiles: legacy settings, transfer, confirmation, active state and font identity passed")
