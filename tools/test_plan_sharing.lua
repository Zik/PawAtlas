-- Run from the repository root: lua5.1 tools/test_plan_sharing.lua
assert(_VERSION == "Lua 5.1", "This test requires Lua 5.1")

local frames = {}
function CreateFrame()
    local frame = {
        events = {},
        RegisterEvent = function(self, event) self.events[event] = true end,
        RegisterUnitEvent = function(self, event) self.events[event] = true end,
        UnregisterEvent = function(self, event) self.events[event] = nil end,
        SetScript = function(self, _, handler) self.onEvent = handler end,
    }
    frames[#frames + 1] = frame
    return frame
end

local timers = {}
C_Timer = { After = function(_, callback) timers[#timers + 1] = callback end }
local function runTimer()
    assert(#timers == 1, "journal retries must coalesce to one callback")
    table.remove(timers, 1)()
end

local function fire(event, ...)
    for _, frame in ipairs(frames) do
        if frame.events[event] then frame.onEvent(frame, event, ...) end
    end
end

function UnitGUID() return "Player-fixture" end
function GetServerTime() return 1000 end
function GetTime() return 1 end
local owned, missing, journalReads = { [4] = true }, { [1] = true }, {}
local membershipReads = 0
local journal = {
    GetMountIDs = function()
        membershipReads = membershipReads + 1
        return { 1, 2, 3, 4, 5, 6, 7, 8 }
    end,
    GetMountInfoByID = function(id)
        journalReads[id] = (journalReads[id] or 0) + 1
        if missing[id] or id > 8 then return end
        return "Mount " .. id, id + 100, nil, nil, nil, nil, nil, nil, nil, nil, owned[id] == true
    end,
}
C_MountJournal = journal
local withLocale = dofile("tools/test_locale_fixture.lua")
local atlas = withLocale({
    mounts = { { id = 1, name = "One" }, { id = 2, name = "Two" }, { id = 3, name = "Three" },
        { id = 7, name = "Seven" }, { id = 8, name = "Eight" } },
    isExcludedJournalMount = function(id) return id == 5 end,
    achievementRouteChoices = function() end,
    verifiedRewardDropRoute = function() end,
    extraSaddlePurchase = function() end,
    extraCovenantPurchase = function() end,
    refreshBossLockouts = function() end,
    isWarbandCharacterHidden = function() return false end,
})
local refreshes, trackerRefreshes = 0, 0
local catalogByID = {}
for _, mount in ipairs(atlas.mounts) do catalogByID[mount.id] = mount end
function atlas.mountByID(id) return catalogByID[id] end
local sources = {
    [2] = { id = 2, spell = 102, kind = "Добыча", indexed = true },
    [3] = { id = 3, spell = 103, kind = "Квест", indexed = true },
    [6] = { id = 6, spell = 106, kind = "Акция", indexed = true },
    [7] = { id = 7, spell = 107, kind = "Подземелье", indexed = true },
    [8] = { id = 8, spell = 108, kind = "Добыча", indexed = true },
}
function atlas.resolveJournalMount(id) return sources[id] end
function atlas.queuePlanBrokerRefresh() refreshes = refreshes + 1 end
function atlas.queueExpeditionTrackerRefresh() trackerRefreshes = trackerRefreshes + 1 end
for _, path in ipairs({ "Libs/LibStub/LibStub.lua", "Libs/AceSerializer-3.0/AceSerializer-3.0.lua",
    "Core/WarbandPlan.lua", "Core/PlanSharing.lua", "Core/Sources.lua" }) do assert(loadfile(path))("PawAtlas", atlas) end
local serializer = LibStub("AceSerializer-3.0")
local function payload(csv, name, version)
    return serializer:Serialize("PawAtlasPlan", version or 1, name or "Shared", csv)
end

MountAtlasDB = { plan = { [8] = true, [9] = true } }
MountAtlasAccountDB = {
    plan = { ["1"] = true, ["2"] = true, ["999"] = true },
    planOrder = { "2", "1", "2", "999" }, planRemoved = { ["9"] = true },
    characters = { ["Player-fixture"] = { private = "private fixture character data" }, ["Player-alt"] = {} },
    settings = { plannerCharacterGUID = "Player-alt" },
}
local db = MountAtlasAccountDB
assert(atlas.activePlanID() == "personal" and #atlas.planProfiles() == 1)
assert(#atlas.planTargets() == 2 and MountAtlasDB.planMigrated == nil, "read migrated legacy personal data")
fire("PLAYER_ENTERING_WORLD", true, false)
assert(db.settings.plannerCharacterGUID == "Player-fixture", "login selects the current character over the previous alt")
atlas.selectPlanCharacter("Player-alt")
fire("PLAYER_ENTERING_WORLD", false, false)
assert(db.settings.plannerCharacterGUID == "Player-alt", "zoning preserves the manual character selection")
atlas.selectPlanCharacter(nil)
assert(db.settings.plannerCharacterGUID == nil, "the whole warband remains selectable")
assert(db.plan["8"] and not db.plan["9"] and MountAtlasDB.planMigrated)
local reads1, reads8, reads999 = journalReads[1], journalReads[8], journalReads[999]
fire("MOUNT_JOURNAL_SEARCH_UPDATED")
fire("MOUNT_JOURNAL_SEARCH_UPDATED")
assert(journalReads[1] == reads1, "search did reconciliation before the next frame")
runTimer()
assert(journalReads[1] == reads1 + 1 and journalReads[8] == reads8 and journalReads[999] == reads999,
    "only an unreadable journal member should be retried")
assert(membershipReads == 1, "journal membership was re-read after resolving stale IDs")

local function personalBytes()
    return serializer:Serialize(db.plan, db.planOrder, db.planRemoved, db.planMigrations, MountAtlasDB.plan)
end
local personalPlan, personalOrder = db.plan, db.planOrder
local personalBefore = personalBytes()
owned[1] = true
local export = assert(atlas.exportPlan("personal"))
local ok, tag, version, name, csv, extra = serializer:Deserialize(export)
assert(ok and tag == "PawAtlasPlan" and version == 1 and name == "" and not extra)
assert(csv == "2,1,999,8" and not export:find("private", 1, true))
assert(#atlas.planTargets() == 3 and personalBytes() == personalBefore, "read removed a collected personal target")
local originalLocale = atlas.getLocale
atlas.getLocale = function() return "enUS" end
assert(atlas.activePlanName() == "Personal plan")
assert(atlas.exportPlan() == export, "personal export contains a localized name")
atlas.getLocale = originalLocale

local input = payload("2,3,3,4,4,5,6,999", "Общий план")
local preview = assert(atlas.previewPlanImport(" \n" .. input .. "\n"))
assert(preview.name == "Общий план" and table.concat(preview.ids, ",") == "2,3")
assert(preview.names[1] == "Mount 2" and preview.names[2] == "Mount 3")
assert(preview.collected == 1 and preview.skipped == 5)
do
    local reasons, total = preview.skipReasons, 0
    assert(reasons.duplicate == 2 and reasons.unknown == 1 and reasons.excluded == 1 and reasons.unavailable == 1)
    for _, value in pairs(reasons) do total = total + value end
    assert(total == preview.skipped, "every skip has one reason, distinct from already collected mounts")
    local collected = assert(atlas.previewPlanImport(payload("4")))
    assert(collected.collected == 1 and collected.skipped == 0 and not next(collected.skipReasons))
end
assert(db.planProfiles == nil and personalBytes() == personalBefore)

do
    local alternative = sources[6]
    alternative.kind = "Магазин"
    assert(not atlas.canAddMountToPlan(alternative))
    atlas.blackMarketMounts = { [6] = { spell = alternative.spell } }
    assert(atlas.canAddMountToPlan(alternative), "a current in-game route may supplement the shop")
    assert(#assert(atlas.previewPlanImport(payload("6"))).ids == 1)
    atlas.blackMarketMounts = nil
    alternative.kind = "Акция"
    sources[3].indexed = false
    local cold, reason = atlas.previewPlanImport(payload("2,3"))
    assert(cold == nil and reason == "journal", "pending source data must not silently drop an import target")
    sources[3].indexed = true
    assert(#assert(atlas.previewPlanImport(payload("2,3"))).ids == 2)
end

local first, imported = atlas.importPlan(input, "  Набег  ")
assert(first and imported == 2)
assert(not atlas.movePlanProfile(first, "personal", false))
local second = assert(atlas.importPlan(input, "Набег"))
assert(first ~= second and atlas.activePlanID() == second)
local descriptors = atlas.planProfiles()
assert(#descriptors == 3 and descriptors[2].name == "Набег" and descriptors[3].name == "Набег")
assert(atlas.previewPlanImport(assert(atlas.exportPlan(first))).name == "Набег")
local entries = db.planProfiles.entries
do
    local function assertOrder(...)
        local profiles, expected = atlas.planProfiles(), { ... }
        assert(#profiles == #expected + 1 and profiles[1].id == "personal")
        for index, id in ipairs(expected) do
            assert(profiles[index + 1].id == id and db.planProfiles.order[index] == id)
        end
    end

    local firstRecord, secondRecord = entries[first], entries[second]
    local nextID = db.planProfiles.nextID
    local brokerBefore, trackerBefore = refreshes, trackerRefreshes
    assert(not atlas.movePlanProfile("personal", second, true))
    assert(not atlas.movePlanProfile(first, "missing", false))
    assert(not atlas.movePlanProfile(first, first, true))
    assert(not atlas.movePlanProfile(first, second, false))
    assertOrder(first, second)
    assert(refreshes == brokerBefore and trackerRefreshes == trackerBefore)

    assert(atlas.movePlanProfile(second, first, false))
    assertOrder(second, first)
    assert(atlas.activePlanID() == second and db.planProfiles.nextID == nextID)
    assert(entries[first] == firstRecord and entries[second] == secondRecord and personalBytes() == personalBefore)
    assert(refreshes == brokerBefore + 1 and trackerRefreshes == trackerBefore + 1)

    local added = assert(atlas.createPlan("Новый план"))
    assertOrder(second, first, added)
    assert(atlas.movePlanProfile(second, added, true))
    assertOrder(first, added, second)
    assert(atlas.renamePlan(added, "Переименованный план"))
    assertOrder(first, added, second)
    local shared = assert(atlas.importPlan(input, "Общий план"))
    assertOrder(first, added, second, shared)
    assert(atlas.deletePlanProfile(added) and atlas.deletePlanProfile(shared) and atlas.selectPlan(second))
    assertOrder(first, second)
end
assert(entries[first].plan ~= entries[second].plan and entries[first].planOrder ~= entries[second].planOrder)
assert(entries[first].plan ~= db.plan and entries[first].planOrder ~= db.planOrder)
do
    local previousPlan, clock = atlas.activePlanID(), GetTime
    local now = 100
    GetTime = function() return now end
    local profile = assert(atlas.addImportedPlan("Undo", { 2, 3, 7 }))
    local function remove(id) return assert(atlas.removePlannerTarget(sources[id], profile)) end
    local middle, last = remove(3), remove(7)
    assert(atlas.selectPlan(first))
    assert(atlas.undoPlannerRemoval(last) and atlas.undoPlannerRemoval(middle))
    assert(table.concat(entries[profile].planOrder, ",") == "2,3,7" and atlas.activePlanID() == first)
    assert(not atlas.undoPlannerRemoval(middle))
    local expired = remove(3)
    now = now + 5
    assert(not atlas.undoPlannerRemoval(expired) and not atlas.isPlanned(sources[3], profile))
    local readded = remove(7)
    assert(atlas.togglePlan(sources[7], profile) and not atlas.undoPlannerRemoval(readded))
    local collected = remove(7)
    owned[7] = true
    assert(not atlas.undoPlannerRemoval(collected))
    owned[7] = nil
    local deleted = remove(2)
    assert(atlas.deletePlanProfile(profile) and not atlas.undoPlannerRemoval(deleted))
    local savedPlan, savedOrder, savedRemoved = db.plan, db.planOrder, db.planRemoved
    db.plan, db.planOrder, db.planRemoved = { ["2"] = true, ["3"] = true, ["7"] = true, ["8"] = true }, nil, {}
    local sorted = atlas.planTargets(false, "personal")
    local original = assert(atlas.removePlannerTarget(sorted[2], "personal"))
    assert(atlas.undoPlannerRemoval(original) and db.planOrder == nil)
    local unranked = assert(atlas.removePlannerTarget(sorted[2], "personal"))
    assert(atlas.movePlanTarget(sorted[4].id, sorted[3].id, false, "personal"))
    assert(atlas.undoPlannerRemoval(unranked))
    local restored = atlas.planTargets(false, "personal")
    assert(restored[3] == sorted[2] and restored[4] == sorted[3])
    db.plan, db.planOrder, db.planRemoved = savedPlan, savedOrder, savedRemoved
    assert(atlas.selectPlan(previousPlan))
    GetTime = clock
end
do
    local active = atlas.activePlanID()
    local source = assert(atlas.addImportedPlan("Source", { 2, 3 }))
    local target = assert(atlas.addImportedPlan("Target", { 3, 7 }))
    assert(atlas.selectPlan(source))
    assert(not atlas.transferPlanTarget(2, source, "deleted") and entries[source].plan["2"])
    assert(atlas.transferPlanTarget(2, source, target) and atlas.activePlanID() == source)
    assert(not atlas.transferPlanTarget(2, source, target), "a stale menu cannot transfer the target again")
    assert(atlas.transferPlanTarget(3, source, target), "moving into an existing goal merges membership")
    assert(#entries[source].planOrder == 0 and table.concat(entries[target].planOrder, ",") == "3,7,2")
    assert(atlas.deletePlanProfile(source) and atlas.deletePlanProfile(target) and atlas.selectPlan(active))
end
assert(atlas.isPlanned({ id = 3 }, second) and not atlas.isPlanned({ id = 3 }))
assert(atlas.isPlanned({ id = 1 }) and not atlas.isPlanned({ id = 1 }, second))
assert(#atlas.planTargets(false, second) == 2)
assert(atlas.movePlanTarget(3, 2, false, second))
assert(atlas.planTargets(false, second)[1].id == 3 and atlas.planTargets(false, first)[1].id == 2)
assert(atlas.togglePlan({ id = 7 }, second) and not atlas.isPlanned({ id = 7 }, first))
assert(not atlas.togglePlan({ id = 6 }, second) and not atlas.isPlanned({ id = 6 }, second))
assert(atlas.selectPlan("personal") and atlas.activePlanID() == "personal")
assert(atlas.selectPlan(first) and not atlas.selectPlan("missing"))
assert(not atlas.deletePlanProfile("personal") and atlas.activePlanID() == first)
assert(personalBytes() == personalBefore and db.plan == personalPlan and db.planOrder == personalOrder)

atlas.capturePlanSnapshot(true)
local status = db.characters["Player-fixture"].planStatus
assert(status["1"] and status["3"] and status["7"], "snapshots must include personal and inactive profile targets")
local beforeCompletion = refreshes
assert(atlas.completePlanTarget(2) and not atlas.completePlanTarget(2))
assert(refreshes == beforeCompletion + 1)
assert(db.planRemoved["2"] and not db.plan["2"] and not entries[first].plan["2"] and not entries[second].plan["2"])
assert(entries[first].planOrder[1] == "3" and entries[second].planOrder[1] == "3")
missing[1] = nil
fire("MOUNT_JOURNAL_SEARCH_UPDATED")
fire("MOUNT_JOURNAL_SEARCH_UPDATED")
runTimer()
assert(db.planRemoved["1"] and not db.plan["1"], "journal acquisition did not clean personal plan")
reads1 = journalReads[1]
for _ = 1, 10 do fire("MOUNT_JOURNAL_SEARCH_UPDATED") end
assert(#timers == 0 and journalReads[1] == reads1 and journalReads[8] == reads8
    and journalReads[999] == reads999, "ready journal events still trigger acquisition reconciliation")
assert(atlas.deletePlanProfile(first) and atlas.activePlanID() == "personal" and not entries[first])
assert(atlas.selectPlan(second))

local function rejected(text, reason)
    local result, err = atlas.previewPlanImport(text)
    assert(result == nil and err == reason, "expected " .. reason .. ", got " .. tostring(err))
end
rejected(("x"):rep(32769), "size")
rejected("^1^S" .. (" "):rep(32000) .. "x", "format")
rejected((" "):rep(32768), "format")
rejected(payload("2", "name", 2), "version")
for _, ids in ipairs({ ",1", "1,", "1,,2", "0", "-1", "01", "2147483648", "1e3", "1.5", "1, 2" }) do
    rejected(payload(ids), "id")
end
rejected(payload(("1,"):rep(500) .. "1"), "targets_limit")
rejected(payload("1", ("Я"):rep(49)), "name")
rejected(payload("1", "|cff000000x"), "name")
rejected(payload("1", "bad\nname"), "name")
rejected(payload("1", string.char(0xC0, 0xAF)), "name")
rejected(payload("1", "direction" .. string.char(0xE2, 0x80, 0xAE)), "name")
assert(atlas.previewPlanImport(payload("3", ("Я"):rep(48))).name == ("Я"):rep(48))

local deserialize = serializer.Deserialize
serializer.Deserialize = function() error("untrusted nested input reached AceSerializer") end
rejected("^1^SPawAtlasPlan^N1^SName" .. ("^T"):rep(2000) .. "^^", "format")
serializer.Deserialize = deserialize
rejected(payload("1") .. "^^", "format")
assert(#atlas.previewPlanImport(payload("4,999")).ids == 0)
assert(select(2, atlas.importPlan(payload("4,999"))) == "empty")
assert(#atlas.previewPlanImport(payload("")).ids == 0)
assert(select(2, atlas.importPlan(payload("3"), "|Hbad")) == "name")

local originalActive = atlas.activePlanID()
missing[3] = true
rejected(payload("3"), "journal")
assert(select(2, atlas.importPlan(payload("3"))) == "journal")
missing[3] = nil
C_MountJournal = nil
rejected(payload("3"), "journal")
C_MountJournal = journal
assert(atlas.activePlanID() == originalActive and #atlas.planProfiles() == 2)
local changedAvailability = payload("3,7")
assert(#atlas.previewPlanImport(changedAvailability).ids == 2)
owned[7] = true
assert(select(2, atlas.importPlan(payload("7"))) == "empty", "import reused a stale preview")
local revalidated, count = atlas.importPlan(changedAvailability)
assert(revalidated and count == 1 and entries[revalidated].planOrder[1] == "3")
assert(atlas.deletePlanProfile(revalidated) and atlas.selectPlan(originalActive))

local beforeCreate = personalBytes()
local activeBeforeCreate = atlas.activePlanID()
for _, name in ipairs({ "", "   ", "|Hbad", ("Я"):rep(49) }) do
    assert(select(2, atlas.createPlan(name)) == "name")
end
assert(atlas.activePlanID() == activeBeforeCreate and #atlas.planProfiles() == 2)
C_MountJournal = nil
local created = assert(atlas.createPlan("  Мой маршрут  "))
C_MountJournal = journal
assert(atlas.activePlanID() == created)
assert(db.planProfiles.entries[created].name == "Мой маршрут")
assert(#atlas.planTargets(false, created) == 0 and #db.planProfiles.entries[created].planOrder == 0)
assert(personalBytes() == beforeCreate and db.plan == personalPlan and db.planOrder == personalOrder)
assert(atlas.togglePlan({ id = 3 }, created) and atlas.isPlanned({ id = 3 }, created))
sources[3].indexed = false
assert(not atlas.togglePlan({ id = 3 }, created) and not atlas.isPlanned({ id = 3 }, created),
    "a saved target can be removed while its source is unavailable")
assert(not atlas.togglePlan({ id = 3 }, created) and not atlas.isPlanned({ id = 3 }, created))
sources[3].indexed = true
assert(atlas.togglePlan({ id = 3 }, created) and atlas.isPlanned({ id = 3 }, created))
do
    local store, entry = db.planProfiles, entries[created]
    local order, goals, goalOrder, nextID = store.order, entry.plan, entry.planOrder, store.nextID
    local brokerBefore, trackerBefore = refreshes, trackerRefreshes
    assert(select(2, atlas.renamePlan("personal", "Новое имя")) == "profile")
    assert(select(2, atlas.renamePlan("missing", "Новое имя")) == "profile")
    for _, name in ipairs({ "", "   ", "|Hbad", ("Я"):rep(49) }) do
        assert(select(2, atlas.renamePlan(created, name)) == "name")
    end
    assert(entry.name == "Мой маршрут" and refreshes == brokerBefore and trackerRefreshes == trackerBefore)
    assert(atlas.renamePlan(created, "  Новый маршрут  ") and atlas.activePlanID() == created)
    assert(store.order == order and order[#order] == created and entries[created] == entry and store.nextID == nextID)
    assert(entry.plan == goals and entry.planOrder == goalOrder and goalOrder[1] == "3" and goals["3"])
    assert(personalBytes() == beforeCreate and entries[activeBeforeCreate].name == "Набег")
    assert(refreshes == brokerBefore + 1 and trackerRefreshes == trackerBefore + 1)
    assert(atlas.previewPlanImport(assert(atlas.exportPlan(created))).name == "Новый маршрут")
    assert(atlas.renamePlan(created, "Новый маршрут") and refreshes == brokerBefore + 1)
end
assert(atlas.deletePlanProfile(created) and atlas.activePlanID() == "personal")
assert(atlas.selectPlan(activeBeforeCreate))

assert(atlas.previewPlanImport(export).name == "")
assert(select(2, atlas.importPlan(export)) == "name")
assert(select(2, atlas.importPlan(export, "   ")) == "name")
local renamed = assert(atlas.importPlan(export, "  Маршрут друга  "))
assert(entries[renamed].name == "Маршрут друга")
assert(atlas.deletePlanProfile(renamed) and atlas.selectPlan(activeBeforeCreate))

for _, legacyName in ipairs({ "Личный план", "Personal plan" }) do
    local legacy = assert(atlas.importPlan(payload("3", legacyName)))
    assert(entries[legacy].name == legacyName)
    assert(atlas.deletePlanProfile(legacy) and atlas.selectPlan(activeBeforeCreate))
end

do
    local originalCreateFrame, originalCreateColor, originalUI = CreateFrame, CreateColor, atlas.ui
    local originalPreview = atlas.previewPlanImport
    local edits, labels, buttons, previewCalls = {}, {}, {}, 0
    local previewList, skipIcon
    local methods = {}
    for _, method in ipairs({ "SetToplevel", "EnableMouse", "Raise", "SetPoint", "ClearAllPoints",
        "SetMultiLine", "SetAutoFocus", "SetMaxLetters", "SetMaxLines", "SetWordWrap", "SetJustifyH", "SetJustifyV", "HighlightText",
        "SetAlpha", "setActive", "SetVertexColor", "SetColorTexture", "SetAllPoints",
        "SetFromAlpha", "SetToAlpha", "SetDuration", "SetSmoothing", "Play", "Stop",
        "SetTexCoord", "AddMaskTexture", "SetDrawLayer", "SetGradient" }) do methods[method] = function() end end
    function methods:GetParent() return self.parent end
    function methods:SetFrameLevel(value) self.level = value end
    function methods:GetFrameLevel() return self.level or 1 end
    function methods:SetScript(event, callback) self.scripts[event] = callback end
    function methods:HookScript(event, callback)
        local previous = self.scripts[event]
        self.scripts[event] = function(...)
            if previous then previous(...) end
            callback(...)
        end
    end
    function methods:GetScript(event) return self.scripts[event] end
    function methods:SetShown(value)
        if self.shown == value then return end
        self.shown = value
        if not value and self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function methods:Show() self:SetShown(true) end
    function methods:Hide() self:SetShown(false) end
    function methods:IsShown() return self.shown end
    function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
    function methods:EnableMouseWheel(value) self.mouseWheelEnabled = value end
    function methods:SetSize(width, height) self.width, self.height = width, height end
    function methods:SetWidth(value) self.width = value end
    function methods:GetWidth() return self.width end
    function methods:SetHeight(value) self.height, self.heightWrites = value, (self.heightWrites or 0) + 1 end
    function methods:GetHeight() return self.height end
    function methods:SetScrollChild(value) self.child = value end
    function methods:GetVerticalScroll() return self.scroll or 0 end
    function methods:SetVerticalScroll(value) self.scroll = value end
    function methods:GetText() return self.text or "" end
    function methods:GetStringWidth() return 100 end
    function methods:GetUnboundedStringWidth() return #self:GetText() * 8 end
    function methods:IsTruncated() return false end
    function methods:SetTextColor(...) self.color = { ... } end
    function methods:GetTextColor() return unpack(self.color) end
    function methods:SetTexture(value)
        if value == "Interface\\Common\\Help-i" then skipIcon = self end
    end
    function methods:CreateAnimationGroup() return self end
    function methods:CreateAnimation() return self end
    function methods:SetText(value)
        self.text = self.kind == "FontString" and not self.atlasGameText and atlas.L(value) or value
        if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self, false) end
    end
    function methods:SetFocus() self.focused = true end
    function methods:ClearFocus() self.focused = false end
    function methods:SetEnabled(value) self.enabled = value end
    local function widget(kind, parent)
        local object = setmetatable({ kind = kind, parent = parent, scripts = {}, shown = true }, { __index = methods })
        if kind == "EditBox" then edits[#edits + 1] = object end
        return object
    end
    function methods:CreateTexture() return widget("Texture", self) end
    function methods:CreateMaskTexture() return self:CreateTexture() end
    local tooltip = widget("GameTooltip")
    tooltip:Hide()
    function tooltip:SetOwner(owner) self.owner, self.lines = owner, {} end
    function tooltip:IsOwned(owner) return self.owner == owner end
    function tooltip:AddDoubleLine(label, value) self.lines[#self.lines + 1] = label .. "=" .. value end
    CreateFrame = function(kind, _, parent) return widget(kind, parent) end
    CreateColor = function(...) return { ... } end
    atlas.ui = {
        gold = {}, paper = {}, muted = {}, setFont = function() end, fieldSurface = function() end,
        tooltipTitle = function(text, ...) tooltip.title, tooltip.color = text, { ... } end,
        crossButton = function(parent, _, _, _, _, click)
            buttons.close = widget("Button", parent)
            buttons.close.click = click
        end,
        squareIcon = function(parent) return parent:CreateTexture(), parent:CreateTexture() end,
        scrollingList = function(parent)
            previewList = widget("Frame", parent)
            previewList.rows = { widget("Button", previewList) }
            previewList:SetScript("OnMouseWheel", function(_, delta) previewList.wheelDelta = delta end)
            function previewList:resetScroll() self.offset = 0 end
            function previewList:redraw()
                if self.items[1] then self:render(self.rows[1], self.items[1]) end
            end
            return previewList
        end,
        place = function(object, _, x, y, width, height)
            object.x, object.y = x, y
            object:SetSize(width, height)
            return object
        end,
        journalDialog = function(parent, _, width, height)
            local overlay = widget("Frame", parent)
            overlay:Hide()
            local panel = widget("Frame", overlay)
            panel:SetSize(width, height)
            return overlay, panel
        end,
        fill = function(parent) return parent:CreateTexture() end,
        dropdownSurface = function()
            local surface = { widget("Texture") }
            for _, edge in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
                surface[edge] = widget("Texture")
                surface[#surface + 1] = surface[edge]
            end
            return surface
        end,
        text = function(parent, x, y, width, height, _, text)
            local label = widget("FontString", parent)
            label.x, label.y = x, y
            label:SetSize(width, height)
            label:SetText(text)
            labels[#labels + 1] = label
            return label
        end,
        textTarget = function(label)
            local target = widget("Button", label:GetParent())
            target:Hide()
            function target:updateBounds(visible) self:SetShown(visible) end
            return target
        end,
        setIcon = function(texture, icon) texture.icon = icon end,
        action = function(parent, _, _, _, _, text, icon, callback)
            local button = widget("Button", parent)
            button.click = callback
            button.glyph = icon and { icon = icon }
            button.caption = widget("FontString", button)
            button.caption:SetText(text)
            buttons[button.caption:GetText()] = button
            return button
        end,
    }
    atlas.ui.tab = atlas.ui.action
    function atlas.ui.dialogAction(parent, _, _, label, icon, action)
        return atlas.ui.action(parent, nil, nil, nil, nil, label, icon, action)
    end
    local oldDisplay, oldQuality, oldColor = atlas.displayMountName, atlas.mountDisplayQuality, atlas.qualityColor
    atlas.displayMountName = function(mount) return mount.name end
    atlas.mountDisplayQuality = function() return 4 end
    atlas.qualityColor = function() return .64, .21, .93 end
    atlas.previewPlanImport = function(value)
        previewCalls = previewCalls + 1
        return originalPreview(value)
    end
    setfenv(assert(loadfile("UI/PlanSharing.lua")), setmetatable({ GameTooltip = tooltip }, { __index = _G }))("PawAtlas", atlas)
    local window = widget("Frame")
    local parent = widget("Frame", window)
    local changed, summary, ready = 0
    local dialog = atlas.makePlanSharing(parent, function() changed = changed + 1 end)
    assert(buttons["Экспорт"].glyph.icon == "Settings\\export" and buttons["Импорт"].glyph.icon == "Settings\\import")
    assert(#edits == 4 and #timers == 0)
    local code, input, name = edits[1], edits[2], edits[3]
    for i, label in ipairs(labels) do
        if label.text == "" and label.parent == input.parent.parent.parent then summary = label end
        if label.text == "К импорту" then ready = labels[i + 1] end
    end
    assert(summary and ready)
    local function notify() input:GetScript("OnTextChanged")(input, false) end
    local function rename(value)
        name.text = value
        name:GetScript("OnTextChanged")(name, true)
    end
    local function openImport()
        dialog:open({ id = "personal", name = "Личный план" })
        assert(code:GetText() == atlas.exportPlan("personal"))
        local _, _, _, _, csv = serializer:Deserialize(code:GetText())
        assert(table.concat(previewList.items, ",") == csv, "preview uses the serialized order including unresolved IDs")
        buttons["Импорт"].click()
        assert(#previewList.items == 0, "an empty import cannot show the exported targets")
    end
    openImport()
    local skipRow = skipIcon:GetParent()
    assert(not skipRow:IsVisible())
    input:SetText(payload("3,3,4,4,5,6,999", "Предложенное"))
    for _ = 1, 5 do notify() end
    assert(#timers == 1 and not buttons["Импортировать"].enabled and summary:GetText() == "",
        "identical layout notifications must preserve the pending validation timer")
    runTimer()
    assert(previewCalls == 1 and buttons["Импортировать"].enabled and ready:GetText() == "1"
        and previewList.items[1] == 3 and previewList.rows[1].name:GetText() == "Three")
    local mountRow = previewList.rows[1]
    local nameTarget = mountRow.nameTarget
    assert(not nameTarget:IsShown(), "names that fit have no tooltip target")
    local displayName = atlas.displayMountName
    local longName = "A mount with a name longer than the width of the preview"
    local replacementName = "Another mount with a name too long for the preview"
    atlas.displayMountName = function(mount)
        return mount.id == 3 and longName or mount.id == 1 and replacementName or displayName(mount)
    end
    previewList:render(mountRow, 3)
    assert(nameTarget:IsVisible() and nameTarget.mouseWheelEnabled)
    nameTarget:GetScript("OnEnter")(nameTarget)
    assert(tooltip:IsShown() and tooltip:IsOwned(nameTarget) and tooltip.title == longName
        and tooltip.color[1] == .64 and tooltip.color[2] == .21 and tooltip.color[3] == .93,
        "the tooltip shows the full mount name in the quality color")
    nameTarget:GetScript("OnMouseWheel")(nameTarget, -1)
    assert(previewList.wheelDelta == -1, "wheel input over the name still scrolls the preview")
    previewList:render(mountRow, 1)
    assert(tooltip.title == replacementName, "a redraw replaces the old tooltip text")
    atlas.displayMountName = displayName
    previewList:render(mountRow, 3)
    assert(not nameTarget:IsShown() and not tooltip:IsShown(), "reusing the row for a short name hides its tooltip")
    assert(skipRow:IsVisible() and skipIcon.x + skipIcon.width <= skipRow.width - 60
        and skipIcon.y + skipIcon.height <= skipRow.height, "the info icon stays within the label column")
    skipRow:GetScript("OnEnter")(skipRow)
    assert(tooltip:IsShown() and tooltip.title == "Пропущено: 5" and #tooltip.lines == 4)
    assert(tooltip.lines[1] == "Повторы в коде=2" and tooltip.lines[2] == "Нет в журнале транспорта=1"
        and tooltip.lines[3] == "Исключены из каталога=1" and tooltip.lines[4] == "Нет подходящего источника для плана=1")
    skipRow:GetScript("OnLeave")(skipRow)
    assert(not tooltip:IsShown())
    skipRow:GetScript("OnEnter")(skipRow)
    rename("Мой импорт")
    local validSummary = ready:GetText()
    for _ = 1, 5 do notify() end
    assert(#timers == 0 and previewCalls == 1 and buttons["Импортировать"].enabled
        and ready:GetText() == validSummary and name:GetText() == "Мой импорт",
        "identical notifications must preserve a valid preview and a manually edited name")

    input:SetText(payload("3", "Устаревшее"))
    assert(not skipRow:IsVisible() and not tooltip:IsShown(), "new input immediately clears stale skip details")
    input:SetText(export)
    assert(#timers == 2 and #previewList.items == 0 and not buttons["Импортировать"].enabled)
    table.remove(timers, 1)()
    assert(previewCalls == 1 and summary:GetText() == "" and not buttons["Импортировать"].enabled,
        "a changed input must cancel the older validation")
    runTimer()
    local expected = assert(originalPreview(export))
    assert(table.concat(previewList.items, ",") == table.concat(expected.ids, ",")
        and ready:GetText() == tostring(#expected.ids), "show only eligible import targets")
    assert(previewCalls == 2 and #expected.ids > 0 and buttons["Импортировать"].enabled
        and name:GetText() == "Мой импорт", "personal-plan exports validate without overwriting a manual name")
    local beforeDialogImport, previousActive = personalBytes(), atlas.activePlanID()
    buttons["Импортировать"].click()
    local dialogProfile = atlas.activePlanID()
    assert(dialogProfile ~= previousActive and entries[dialogProfile].name == "Мой импорт"
        and #atlas.planTargets(false, dialogProfile) == #expected.ids and changed == 1,
        "the dialog imports an own personal-plan export as a named separate profile")
    assert(personalBytes() == beforeDialogImport and db.plan == personalPlan and db.planOrder == personalOrder)
    assert(atlas.deletePlanProfile(dialogProfile) and atlas.selectPlan(previousActive))

    local beforeReopen = previewCalls
    openImport()
    input:SetText(export)
    rename("Повторный импорт")
    dialog:Hide()
    dialog:Show()
    buttons["Импорт"].click()
    assert(#timers == 2, "reopening the same input must schedule a fresh validation")
    table.remove(timers, 1)()
    assert(previewCalls == beforeReopen, "a hidden dialog's pending timer must remain stale after reopening")
    runTimer()
    assert(previewCalls == beforeReopen + 1 and buttons["Импортировать"].enabled and ready:GetText() == tostring(#expected.ids)
        and name:GetText() == "Повторный импорт", "the same string revalidates when the import dialog reopens")

    local scroll, cursor = input:GetParent(), input:GetScript("OnCursorChanged")
    scroll:SetVerticalScroll(100)
    local heightWrites = input.heightWrites or 0
    cursor(input, 0, -110, 1, 15)
    assert(scroll:GetVerticalScroll() == 100, "a visible caret must not reset the current scroll position")
    cursor(input, 0, -60, 1, 15)
    assert(scroll:GetVerticalScroll() == 60, "a caret above the viewport scrolls upward")
    cursor(input, 0, -160, 1, 15)
    assert(scroll:GetVerticalScroll() == 175 - scroll:GetHeight(), "a caret below the viewport scrolls downward")
    assert((input.heightWrites or 0) == heightWrites, "caret movement must not resize the multiline edit box")
    sources[3].indexed = false
    input:SetText(payload("3", "Источник загружается"))
    runTimer()
    assert(#timers == 1 and not buttons["Импортировать"].enabled and summary:GetText() == "",
        "the import dialog waits while a known target's source is loading")
    sources[3].indexed = true
    runTimer()
    assert(#timers == 0 and buttons["Импортировать"].enabled and ready:GetText() == "1",
        "a pending import revalidates when its source becomes available")
    assert(not skipRow:IsVisible(), "nothing skipped")
    input:SetText(payload("999,999"))
    runTimer()
    skipRow:GetScript("OnEnter")(skipRow)
    assert(skipRow:IsVisible() and tooltip.title == "Пропущено: 2" and #tooltip.lines == 2
        and tooltip.lines[1] == "Повторы в коде=1" and tooltip.lines[2] == "Нет в журнале транспорта=1"
        and not buttons["Импортировать"].enabled, "show only nonzero reasons even if no target can be imported")
    input:SetText("invalid")
    runTimer()
    assert(#previewList.items == 0 and not buttons["Импортировать"].enabled
        and summary:GetText() == "Не удалось прочитать план" and not tooltip:IsShown() and not skipRow:IsVisible())
    input:SetText(payload("3,3"))
    runTimer()
    skipRow:GetScript("OnEnter")(skipRow)
    assert(tooltip:IsShown() and #tooltip.lines == 1)
    buttons.close.click()
    assert(not dialog:IsShown() and not tooltip:IsShown())

    local planName, confirmName = edits[4], buttons["Создать план"]
    local profile = { id = previousActive, name = entries[previousActive].name }
    dialog:openName()
    assert(confirmName.glyph.icon == "Plus")
    assert(planName:GetText() == "" and planName.focused and not confirmName.enabled)
    buttons["Отмена"].click()
    dialog:openName(profile)
    assert(confirmName.glyph.icon == "Settings\\rename")
    assert(planName:GetText() == profile.name and planName.focused and confirmName.caption:GetText() == "Переименовать")
    planName:SetText("|Hbad")
    confirmName.click()
    assert(dialog:IsShown() and entries[profile.id].name == profile.name and changed == 1)
    planName:SetText("  Имя из диалога  ")
    planName:GetScript("OnEnterPressed")()
    assert(not dialog:IsShown() and atlas.activePlanID() == profile.id and entries[profile.id].name == "Имя из диалога"
        and changed == 2)
    profile.name = entries[profile.id].name
    dialog:openName(profile)
    planName:SetText("Устаревшее")
    assert(atlas.selectPlan("personal"))
    dialog:closeIfStale(atlas.activePlanID())
    assert(not dialog:IsShown() and entries[profile.id].name == profile.name and changed == 2)
    assert(atlas.selectPlan(previousActive))

    local other = { id = assert(atlas.createPlan("Другой план")), name = "Другой план" }
    assert(atlas.selectPlan(previousActive))
    dialog:openName(other)
    dialog:closeIfStale(previousActive)
    assert(dialog:IsShown() and planName:GetText() == other.name)
    planName:SetText("Другое имя")
    confirmName.click()
    assert(entries[other.id].name == "Другое имя" and atlas.activePlanID() == previousActive)
    other.name = entries[other.id].name
    dialog:open(other, true)
    dialog:closeIfStale(previousActive)
    assert(dialog:IsShown())
    buttons["Удалить"].click()
    assert(not entries[other.id] and entries[previousActive] and atlas.activePlanID() == previousActive)
    dialog:openName({ id = "personal" })
    dialog:open({ id = "personal" }, true)
    assert(not dialog:IsShown())

    CreateFrame, CreateColor, atlas.ui, atlas.previewPlanImport =
        originalCreateFrame, originalCreateColor, originalUI, originalPreview
    atlas.displayMountName, atlas.mountDisplayQuality, atlas.qualityColor = oldDisplay, oldQuality, oldColor
end

for _ = 2, 20 do assert(atlas.importPlan(payload("3"))) end
assert(#atlas.planProfiles() == 21 and select(2, atlas.importPlan(payload("3"))) == "profiles_limit")
assert(select(2, atlas.createPlan("Лимит")) == "profiles_limit")
local store = db.planProfiles
store.version = 99
assert(atlas.activePlanID() == "personal" and select(2, atlas.importPlan(payload("3"))) == "profiles_version")
assert(db.planProfiles == store and store.version == 99)
assert(select(2, atlas.createPlan("Версия")) == "profiles_version" and db.planProfiles == store)
print("PawAtlas plan sharing passed: isolated profiles, dialog validation, ordered transfer, revalidation, limits and acquisition")

do
    local mount = { id = 42, countKey = "target", npcs = { 401, 402 } }
    local attempts = { ["npc:401:daily"] = 1300, ["npc:402:daily"] = 1300 }
    local current = { kills = { target = 4 }, statistics = { [42] = 8 }, planStatus = {}, migrated = true }
    local alt = { kills = { target = 3 }, statistics = { [42] = 7 }, planStatus = { ["42"] = {
        frequency = "daily", opportunities = {
            ["npc:401:daily"] = { state = "attempt", expires = 1400 },
            ["npc:402:daily"] = { state = "available", expires = 1400 },
        },
    } } }
    local characters = { ["Player-fixture"] = current, Alt = alt }
    local settings = { plannerCharacterGUID = "Player-fixture", plannerPinnedCharacters = { ["Player-fixture"] = true } }
    local environment = setmetatable({
        MountAtlasDB = { planMigrated = true, lastAttempts = attempts },
        MountAtlasAccountDB = { characters = characters, settings = settings },
        C_DateAndTime = { GetSecondsUntilDailyReset = function() return 500 end },
    }, { __index = _G })
    local refreshes, tracker, broker, questNodes = 0, 0, 0, 0
    local warband = withLocale({
        mounts = { mount }, killStatistics = {}, lootFrequencies = { [42] = "daily" },
        lootFrequency = function() return "daily" end,
        refreshBossLockouts = function() end,
        refreshDetails = function() refreshes = refreshes + 1 end,
        refreshOpenWarbandQuestNodes = function() questNodes = questNodes + 1 end,
        queueExpeditionStatsRefresh = function() tracker = tracker + 1 end,
        queuePlanBrokerStatsRefresh = function() broker = broker + 1 end,
    })
    for _, path in ipairs({ "Core/Tracking.lua", "Core/WarbandPlan.lua" }) do
        setfenv(assert(loadfile(path)), environment)("PawAtlas", warband)
    end
    local planEvents = frames[#frames]
    local counts = warband.planSummary(mount)
    assert(counts.total == 2 and counts.done == 1 and counts.completedAttempts == 3 and counts.totalAttempts == 4)
    local done, total, expires = warband.planDisplayProgress(mount, { { guid = "Alt" } })
    assert(done == 1 and total == 2 and expires == 1400, "rows must use the supplied character list")
    assert(warband.setWarbandCharacterHidden("Player-fixture", true) and warband.isWarbandCharacterHidden("Player-fixture"))
    assert(settings.plannerCharacterGUID == nil and settings.plannerPinnedCharacters["Player-fixture"])
    assert(refreshes == 1 and tracker == 1 and broker == 1, "hiding the selection refreshes visible views")
    assert(warband.setWarbandCharacterHidden("Player-fixture", true) and refreshes == 1, "repeat toggle is idempotent")
    assert(not warband.setWarbandCharacterHidden("Missing", true))
    assert(warband.accountCharacters()[1].guid == "Alt" and #warband.accountCharacters() == 1)
    assert(#warband.accountCharacters(true) == 2 and warband.accountCharacterCount() == 2)
    counts = warband.planSummary(mount)
    assert(counts.total == 1 and counts.done == 0 and counts.completedAttempts == 1 and counts.totalAttempts == 2)
    assert(counts.expires == 1400 and warband.rawKills(mount) == 7 and warband.savedStatisticAttempts(42) == 15)

    -- Login while this character is hidden keeps the entire visible warband selected.
    settings.plannerCharacterGUID = "Alt"
    planEvents.onEvent(planEvents, "PLAYER_ENTERING_WORLD", true)
    assert(settings.plannerCharacterGUID == nil)
    warband.capturePlanSnapshot(true)
    assert(current.planStatus["42"].state == "attempt" and attempts["npc:401:daily"] == 1300)

    assert(warband.setWarbandCharacterHidden("Alt", true))
    counts = warband.planSummary(mount)
    assert(#warband.accountCharacters() == 0 and counts.total == 0 and counts.totalAttempts == 0)
    assert(warband.setWarbandCharacterHidden("Player-fixture", false) and warband.setWarbandCharacterHidden("Alt", false))
    assert(questNodes == 4, "open quest marks update once for each change of character visibility")
    assert(settings.plannerCharacterGUID == nil and characters["Player-fixture"] == current and characters.Alt == alt)
    assert(warband.planSummary(mount).completedAttempts == 3)
    print("PawAtlas warband visibility passed: selection, login, summaries, preserved attempts and snapshots")

    current.name, current.realm = "Zeta", "Realm"
    alt.name, alt.realm = "Alpha", "Realm"
    characters.Hidden = { name = "Beta", realm = "Realm", hiddenFromWarband = true }
    characters.OtherRealm = { name = "Aaron", realm = "Zebra" }
    local settingsRefreshes = 0
    warband.refreshAccountSettings = function() settingsRefreshes = settingsRefreshes + 1 end
    local function characterOrder(includeHidden)
        local ids = {}
        for _, entry in ipairs(warband.accountCharacters(includeHidden)) do ids[#ids + 1] = entry.guid end
        return table.concat(ids, ",")
    end
    local account = environment.MountAtlasAccountDB
    local before = refreshes
    assert(characterOrder(true) == "Player-fixture,Alt,Hidden,OtherRealm",
        "older saved pins come first and the other characters retain realm and name order")
    assert(warband.accountCharacters(true)[1].pinned == true and warband.accountCharacters(true)[2].pinned == false)
    assert(not warband.moveAccountCharacter("Alt", "Alt", true))
    assert(not warband.moveAccountCharacter("Alt", "Missing", true))
    assert(not warband.moveAccountCharacter("Alt", "Hidden", false))
    assert(not warband.moveAccountCharacter("Hidden", "OtherRealm", false), "adjacency ignores pins from the other group")
    assert(not warband.moveAccountCharacter("Alt", "Player-fixture", true), "a move across pin groups is invalid")
    assert(not warband.setAccountCharacterPinned("Missing", true))
    assert(account.characterOrder == nil and refreshes == before and settingsRefreshes == 0,
        "invalid or unchanged moves leave saved order and views alone")

    assert(warband.moveAccountCharacter("OtherRealm", "Alt", false))
    assert(warband.moveAccountCharacter("Alt", "Hidden", true))
    assert(table.concat(account.characterOrder, ",") == "OtherRealm,Hidden,Player-fixture,Alt",
        "moving before and after saves GUIDs including hidden characters")
    assert(characterOrder() == "Player-fixture,OtherRealm,Alt", "visible consumers use the same order with pins first")
    assert(refreshes == before + 2 and settingsRefreshes == 2, "each changed move refreshes the source and planner lists")
    assert(not warband.moveAccountCharacter("Alt", "Hidden", true))
    assert(refreshes == before + 2 and settingsRefreshes == 2, "repeating the same move has no effects")

    local savedOrder = account.characterOrder
    assert(warband.setAccountCharacterPinned("Hidden", true))
    assert(settings.plannerPinnedCharacters.Hidden == true and account.characterOrder == savedOrder,
        "pinning updates the existing settings and preserves manual positions")
    assert(characterOrder(true) == "Hidden,Player-fixture,OtherRealm,Alt" and characterOrder() == "Player-fixture,OtherRealm,Alt",
        "hidden pins are visible only in settings")
    assert(refreshes == before + 3 and settingsRefreshes == 3)
    assert(not warband.setAccountCharacterPinned("Hidden", true))
    assert(refreshes == before + 3 and settingsRefreshes == 3, "pinning twice has no effects")
    assert(warband.setWarbandCharacterHidden("Hidden", false))
    assert(characterOrder() == "Hidden,Player-fixture,OtherRealm,Alt", "showing a character recovers its pinned position")
    assert(warband.moveAccountCharacter("Player-fixture", "Hidden", false))
    assert(characterOrder() == "Player-fixture,Hidden,OtherRealm,Alt", "pinned characters have their own manual order")
    assert(warband.setAccountCharacterPinned("Hidden", false))
    assert(settings.plannerPinnedCharacters.Hidden == nil and characterOrder() == "Player-fixture,OtherRealm,Hidden,Alt",
        "unpinning returns the character to its place in the shared order")

    characters.New = { name = "First", realm = "Aardvark" }
    assert(characterOrder(true) == "Player-fixture,OtherRealm,Hidden,Alt,New", "a new character follows the saved order")
    assert(warband.setAccountCharacterPinned("OtherRealm", true))
    assert(warband.removeAccountCharacter("OtherRealm"))
    assert(table.concat(account.characterOrder, ",") == "Player-fixture,Hidden,Alt", "removal also drops the saved position")
    assert(settings.plannerPinnedCharacters.OtherRealm == nil, "removal clears the old pin")
    assert(characterOrder(true) == "Player-fixture,Hidden,Alt,New")
    print("PawAtlas warband order passed: legacy pins, group moves, hide and unpin, new characters and removal")
end

-- Faction alternatives use the selected character's identity, including old
-- per-NPC snapshots. Their existing attempt keys must remain independent.
do
    local faction, now, completed = "Horde", 1000, {}
    local testAtlas = withLocale({})
    local environment = setmetatable({
        UnitGUID = function() return "Player-faction" end,
        UnitFactionGroup = function() return faction end,
        GetServerTime = function() return now end,
        IsLoggedIn = function() return true end,
        C_DateAndTime = { GetSecondsUntilDailyReset = function() return 500 end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end },
        MountAtlasDB = { planMigrated = true, lastAttempts = {}, kills = {} },
        MountAtlasAccountDB = { characters = {} },
    }, { __index = _G })
    environment._G = environment
    for _, path in ipairs({ "Data/Rares.lua", "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua",
        "Core/Tracking.lua", "Core/WarbandPlan.lua", "Core/Sources.lua" }) do
        setfenv(assert(loadfile(path)), environment)("PawAtlas", testAtlas)
    end
    local characters = environment.MountAtlasAccountDB.characters
    testAtlas.currentAttemptCharacter()
    assert(characters["Player-faction"].faction == "Horde", "current faction is saved for offline views")
    faction = "Alliance"
    testAtlas.currentAttemptCharacter()
    assert(characters["Player-faction"].faction == "Alliance", "faction change updates existing character")
    faction = nil
    assert(testAtlas.characterFaction() == nil, "unavailable live faction must not reuse a possibly stale identity")
    testAtlas.currentAttemptCharacter()
    assert(characters["Player-faction"].faction == "Alliance", "unavailable API does not erase saved faction")
    local winter = { id = 3172, dailyRewardQuests = { Alliance = { id = 7043 }, Horde = { id = 6983 } } }
    local missing, unknown = testAtlas.planOpportunityProgress(winter)
    assert(not missing and unknown, "no guessed daily if the player's faction is unavailable")
    for side, id in pairs({ Horde = 6983, Alliance = 7043 }) do
        faction, completed = side, { [id] = true }
        local progress = testAtlas.planOpportunityProgress(winter)
        assert(progress.totalAttempts == 1 and progress.completedAttempts == 1 and progress.expires == now + 500)
        completed = {}
        assert(testAtlas.planOpportunityProgress(winter).availableAttempts == 1, "the next daily offers another gift")
    end
    faction = "Horde"
    for _, mount in ipairs(testAtlas.rares) do
        if mount.id == 2751 or mount.id == 2827 then
            local function key(npc) return testAtlas.lootOpportunityKey(mount, npc, "daily") end
            assert(key(257199) ~= key(257231), "faction alternatives must not merge loot keys")
            for _, side in ipairs({ "Horde", "Alliance" }) do
                faction, completed = side, {}
                local wanted = side == "Horde" and 257199 or 257231
                local other = side == "Horde" and 257231 or 257199
                local progress = testAtlas.planOpportunityProgress(mount)
                assert(progress.totalAttempts == 20 and progress.availableAttempts == 20, "one accessible faction source")
                local seen = {}
                for _, entry in ipairs(progress.entries) do
                    assert(#entry.npcs == 1, "unrelated rares stay independent")
                    seen[entry.npc] = true
                end
                assert(seen[wanted] and not seen[other], "progress follows active faction")
                seen = {}
                for _, point in ipairs(testAtlas.mountLocations(mount, "Player-faction")) do
                    assert(point.npc ~= other, "navigation must omit the opposite faction source")
                    if point.npc then seen[point.npc] = true end
                end
                assert(seen[wanted], "navigation retains own faction source")
                completed[94461] = true
                progress = testAtlas.planOpportunityProgress(mount)
                assert(progress.completedAttempts == 1 and progress.availableAttempts == 19, "shared quest counts the accessible NPC once")
                completed = {}
                local attempts = { [key(wanted)] = 1500, [key(other)] = 1500 }
                environment.MountAtlasDB.lastAttempts = attempts
                assert(testAtlas.planOpportunityProgress(mount).completedAttempts == 1, "old local NPC marks are not duplicated")
                assert(attempts[key(other)] == 1500, "opposite NPC history is preserved")
                environment.MountAtlasDB.lastAttempts = {}

                local status = { frequency = "daily", updated = 950, expires = 1500, state = "partial", opportunities = {} }
                for _, npc in ipairs(mount.npcs) do
                    status.opportunities[key(npc)] = { state = "available", expires = 1500 }
                end
                status.opportunities[key(wanted)].state = "attempt"
                status.opportunities[key(other)].state = "attempt"
                characters.Alt = { faction = side, planStatus = { [tostring(mount.id)] = status } }
                faction = side == "Horde" and "Alliance" or "Horde"
                progress = testAtlas.planOpportunityProgress(mount, "Alt")
                assert(progress.totalAttempts == 20 and progress.completedAttempts == 1, "offline alt uses own faction and old keys")
                for _, point in ipairs(testAtlas.mountLocations(mount, "Alt")) do
                    assert(point.npc ~= other, "offline navigation does not inherit the active faction")
                end
                characters.Alt.faction = nil
                local unknown, missingFaction = testAtlas.planOpportunityProgress(mount, "Alt")
                assert(not unknown and missingFaction, "legacy alt without faction stays unknown")
                assert(testAtlas.planCharacterStatus(mount, "Alt") == "unknown", "old total cannot override missing faction")
                for _, npc in ipairs(mount.npcs) do environment.MountAtlasDB.lastAttempts[key(npc)] = 1500 end
                local done, total = testAtlas.planDisplayProgress(mount)
                assert(done == 1 and total == 2, "one full character and an unknown alt must not display 20/20")
                characters.Alt.faction = side
                done, total = testAtlas.planDisplayProgress(mount)
                assert(done == 21 and total == 40, "known factions restore the full opportunity counts")
                characters.Alt.faction = nil
                environment.MountAtlasDB.lastAttempts = {}
                for _, point in ipairs(testAtlas.mountLocations(mount, "Alt")) do
                    assert(not testAtlas.npcSourceFactions[point.npc], "unknown faction cannot select either faction target")
                end
                assert(status.opportunities[key(wanted)].state == "attempt", "reading legacy alt preserves its marks")
                characters.Alt.faction = side
                now = 1600
                progress = testAtlas.planOpportunityProgress(mount, "Alt")
                assert(progress.completedAttempts == 0 and progress.stale, "expired offline marks do not count")
                now = 1000
            end
        end
    end
    local camel
    for _, mount in ipairs(testAtlas.rares) do if mount.id == 400 then camel = mount; break end end
    assert(camel and #camel.npcs == 1 and camel.npcs[1] == 50245, "Dormus remains the camel loot source")
    local all, manual = testAtlas.mountLocations(camel), testAtlas.mountLocations(camel, nil, true)
    assert(#all == 51 and #manual == 50, "manual navigation omits Dormus and preserves all figurine points")
    local dormant, identities = false, {}
    for _, point in ipairs(all) do
        if point.npc == 50245 then dormant = point.navigation == false end
    end
    assert(dormant and not testAtlas.sourceNavigationAllowed(camel, 50245), "Dormus manual route is explicitly disabled")
    assert(testAtlas.sourceNavigationAllowed(camel, 50409) and testAtlas.sourceNavigationAllowed(camel, 99999),
        "only explicit manual navigation restrictions apply")
    for _, point in ipairs(manual) do
        assert(point.npc == 50409 and point.map == 249 and testAtlas.hasSourceCoordinates(point), "figurine route retains exact identity and coordinates")
        identities[point.npc .. ":" .. point.map .. ":" .. point.boss] = true
    end
    local identityCount = 0
    for _ in pairs(identities) do identityCount = identityCount + 1 end
    assert(identityCount == 1, "50 figurine points remain one named planner source")
    local waypointCalls = 0
    environment.TomTom = { AddWaypoint = function() waypointCalls = waypointCalls + 1; return {} end }
    local inaccessible = { map=69, npc=50245, x=.5, y=.5, navigation=false }
    assert(testAtlas.addSourceWaypoints({ inaccessible }) == 0, "bulk navigation rejects disabled coordinates")
    assert(testAtlas.openSource({}, inaccessible) == nil and waypointCalls == 0, "single navigation rejects disabled coordinates")
    environment.TomTom = nil
    local checked = 0
    faction, completed = "Horde", {}
    for _, mount in ipairs(testAtlas.rares) do
        if mount.expansion == "Midnight" and #mount.npcs > 1 then
            local expected = (mount.id == 2751 or mount.id == 2827) and #mount.npcs - 1 or #mount.npcs
            assert(testAtlas.planOpportunityProgress(mount).totalAttempts == expected, "Midnight source counts")
            checked = checked + 1
        end
    end
    assert(checked == 10, "all multi-source Midnight fixtures checked")
    local mawrat = { id = 1584 }
    completed = { [65585] = true, [96968] = true }
    assert(testAtlas.planCharacterStatus(mawrat) == "available", "Iska alone does not consume Rhuv's loot")
    completed[65706] = true
    assert(testAtlas.planCharacterStatus(mawrat) == "attempt", "Rhuv has a separate daily loot flag")

    local topaz, ruby = { id = 3051 }, { id = 3061 }
    assert(testAtlas.planOpportunityProgress(topaz).availableAttempts == 17, "reputation is separate from rare loot")
    local seen = {}
    for npc, flag in pairs(testAtlas.npcLootQuests[topaz.id]) do
        assert(not seen[flag] and testAtlas.npcLootQuests[ruby.id][npc] == flag, "one shared flag per rare")
        seen[flag] = true
        completed[flag] = true
        for _, mount in ipairs({ topaz, ruby }) do
            local progress = testAtlas.planOpportunityProgress(mount)
            assert(progress.completedAttempts == 1 and progress.availableAttempts == 16)
            assert(progress.frequency == "daily" and progress.expires == now + 500)
        end
        completed[flag] = nil
    end
    assert(seen[93715] and seen[96030], "both a surge boss and a vault rare have loot flags")
    print("PawAtlas faction sources passed: both factions, offline legacy snapshots, expiry, navigation and 10 Midnight mounts")
end

-- The weekly hunt lock and Karokta's area rotation have different boundaries.
do
    local karokta, hound = { id = 1732 }, { id = 1304 }
    local day, now = 86400, 1796342400 + 7 * 3600 -- EU, dormant Dec 4
    local player, flags, hunt, marker = "Main", { [75334] = true, [63180] = true }, false, false
    local weekly, huntEnd = now + 5 * day, now + day
    local a = withLocale({ mounts = { karokta, hound }, refreshBossLockouts = function() end })
    local env = setmetatable({
        UnitGUID = function() return player end, GetCurrentRegion = function() return 3 end,
        GetServerTime = function() return now end, IsLoggedIn = function() return true end,
        C_DateAndTime = { GetSecondsUntilDailyReset = function() return day end,
            GetSecondsUntilWeeklyReset = function() return weekly - now end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(id) return flags[id] == true end },
        C_TaskQuest = { IsActive = function(id) return id == 63180 and hunt end,
            GetQuestTimeLeftSeconds = function(id) if id == 63180 and hunt then return huntEnd - now end end },
        C_VignetteInfo = { GetVignettes = function() return { "hunt" } end,
            GetVignetteInfo = function() return { vignetteID = marker and 4460 or 4461 } end },
        MountAtlasDB = { planMigrated = true, lastAttempts = {}, kills = {} },
        MountAtlasAccountDB = { characters = { Main = {}, Alt = {} } },
    }, { __index = _G })
    for _, path in ipairs({ "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua",
        "Core/Tracking.lua", "Core/WarbandPlan.lua", "Core/SourceDetails.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", a)
    end
    local function expect(mount, state, deadline, guid)
        local actual, _, expires = a.planCharacterStatus(mount, guid)
        assert(actual == state and expires == deadline, mount.id .. ": " .. tostring(actual) .. " / " .. tostring(expires))
    end
    for _, mount in ipairs(a.mounts) do
        local rule, reward = a.rotationLoot[mount.id], a.attemptStages[mount.id].reward
        assert(rule.npc == reward.npcs[1] and rule.quest == reward.questId[1])
        expect(mount, "unknown", nil)
    end
    hunt = true
    expect(hound, "available", huntEnd)
    a.capturePlanSnapshot(true)
    player, now, hunt = "Alt", now + day, false
    expect(hound, "stale", nil, "Main")
    expect(karokta, "available", now + 3 * day)
    local nextRun = now + 4 * day
    flags[75333], flags[63433] = true, true
    expect(karokta, "attempt", nextRun)
    expect(hound, "attempt", weekly)
    a.capturePlanSnapshot(true)
    player, flags, now = "Main", {}, now + 3 * day
    expect(karokta, "attempt", nextRun, "Alt")
    expect(karokta, "unknown", nil)
    expect(hound, "attempt", weekly, "Alt")
    now, weekly = nextRun, weekly + 7 * day
    expect(karokta, "stale", nil, "Alt")
    expect(hound, "stale", nil, "Alt")
    expect(karokta, "available", now + 3 * day)
    expect(hound, "unknown", nil)
    local events = frames[#frames]
    a.queueAttemptRefresh = function() end
    marker = true
    events.onEvent(events, "VIGNETTES_UPDATED")
    expect(hound, "available", nil)
    a.capturePlanSnapshot(true)
    player, marker = "Alt", false
    events.onEvent(events, "VIGNETTES_UPDATED")
    expect(hound, "stale", nil, "Main")
    expect(hound, "unknown", nil)
    env.C_DateAndTime = nil
    expect(karokta, "unknown", nil)
    flags[75333], flags[63433] = true, true
    expect(karokta, "attempt", nil)
    expect(hound, "attempt", nil)
    assert(not next(env.MountAtlasDB.kills) and not next(env.MountAtlasDB.lastAttempts))
end

-- Warfront loot follows personal flags. A contribution phase is only a
-- validity boundary for offline snapshots, never a guaranteed loot reset.
do
    local player, now, completed = "Alliance", 1000, {}
    local phases = { [11] = { 1, 100 }, [118] = { 2, 200 } }
    local characters = { Alliance = { faction = "Alliance" }, Horde = { faction = "Horde" }, Legacy = {} }
    local a = withLocale({ mounts = {}, refreshBossLockouts = function() end })
    local env = setmetatable({
        UnitGUID = function() return player end, UnitFactionGroup = function() return player end,
        GetServerTime = function() return now end, IsLoggedIn = function() return true end,
        C_ContributionCollector = { GetState = function(id)
            local p = phases[id]
            return p[1], 0, p[3], p[2]
        end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end },
        MountAtlasDB = { planMigrated = true, lastAttempts = {}, kills = {} },
        MountAtlasAccountDB = { characters = characters },
    }, { __index = _G })
    for _, path in ipairs({ "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua",
        "Core/Tracking.lua", "Core/WarbandPlan.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", a)
    end
    local count, checked = 0, 0
    for id, frequency in pairs(a.lootFrequencies) do
        if frequency == "warfront" then
            local mount, source = { id = id }, assert(a.warfrontLoot[id])
            a.mounts[#a.mounts + 1], count = mount, count + 1
            local reward = a.attemptStages[id].reward
            assert(a.planCharacterStatus(mount, "Legacy") == "unknown")
            for _, side in ipairs({ "Alliance", "Horde" }) do
                player = side
                local other = side == "Alliance" and "Horde" or "Alliance"
                phases[source.front][1] = side == "Alliance" and 1 or 3
                completed = { [source[other] or 0] = true }
                if source[side] then
                    local progress = a.planOpportunityProgress(mount)
                    assert(progress.totalAttempts == 1 and progress.availableAttempts == 1 and not progress.expires)
                    local npc = progress.entries[1].npc
                    local match
                    for _, variant in ipairs(reward.variants or { reward }) do
                        if variant.npcs[1] == npc and not (variant.requiresHorde and side ~= "Horde")
                            and not (variant.requiresAlliance and side ~= "Alliance") then
                            match = variant.questId[side == "Horde" and #variant.questId or 1]
                        end
                    end
                    assert(match == source[side], "Rarity NPC, side and flag for " .. id)
                    completed[match] = true
                    assert(a.planCharacterStatus(mount) == "attempt")
                    checked = checked + 1
                else
                    assert(a.planCharacterStatus(mount) == "ineligible")
                end
            end
        end
    end
    assert(count == 10 and checked == 18)
    local skull, bear, chimera = { id = 1183 }, { id = 1199 }, { id = 1200 }
    player, completed = "Alliance", { [53022] = true, [54695] = true }
    phases[11], phases[118] = { 1, 100 }, { 4, 200 }
    assert(a.planCharacterStatus(bear) == "unknown", "opposing control cannot promise a faction NPC")
    a.capturePlanSnapshot(true)
    player, completed, now = "Horde", {}, now + 604800
    assert(a.planCharacterStatus(skull, "Alliance") == "attempt" and a.planCharacterStatus(skull) == "available")
    phases[11] = { 2, now }
    assert(a.planCharacterStatus(skull, "Alliance") == "stale")
    assert(a.planCharacterStatus(chimera, "Alliance") == "attempt", "independent fronts")
    phases[118] = { 4, now }
    assert(a.planCharacterStatus(chimera, "Alliance") == "stale", "same phase in another cycle")
    player, completed = "Alliance", { [53022] = true }
    assert(a.planCharacterStatus(skull) == "attempt", "phase change does not reset the flag")
    completed = {}
    assert(a.planCharacterStatus(skull) == "available", "the server cleared the flag")
    env.C_ContributionCollector = nil
    assert(a.planCharacterStatus(skull) == "available" and a.planCharacterStatus(bear) == "unknown")
    env.C_QuestLog = nil
    assert(a.planCharacterStatus(skull) == "unknown")
    assert(not next(env.MountAtlasDB.kills) and not next(env.MountAtlasDB.lastAttempts))
end

-- Recover weekly rare loot taken while the addon was disabled, without recording a historical kill.
do
    local spy, lunch = { id = 2293 }, { id = 2603 }
    local now, reset, player = 1000, 8000, "Main"
    local flags = { Main = { [90492] = true }, Alt = { [91293] = true, [85010] = true } }
    local characters = { Main = {}, Alt = {} }
    local testAtlas = withLocale({ mounts = { spy, lunch }, refreshBossLockouts = function() end })
    local env = setmetatable({
        UnitGUID = function() return player end,
        GetServerTime = function() return now end,
        IsLoggedIn = function() return true end,
        C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return reset - now end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(id) return flags[player][id] == true end },
        MountAtlasDB = { planMigrated = true, lastAttempts = {}, kills = {} },
        MountAtlasAccountDB = { characters = characters },
    }, { __index = _G })
    for _, path in ipairs({ "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua",
        "Core/Tracking.lua", "Core/WarbandPlan.lua" }) do
        setfenv(assert(loadfile(path)), env)("PawAtlas", testAtlas)
    end
    testAtlas.capturePlanSnapshot(true)
    player = "Alt"
    testAtlas.capturePlanSnapshot(true)
    local summary = testAtlas.planSummary(spy)
    assert(summary.completedAttempts == 1 and summary.availableAttempts == 1 and summary.expires == reset)
    assert(testAtlas.planCharacterStatus(spy, "Main") == "attempt" and testAtlas.planCharacterStatus(spy) == "available")
    assert(testAtlas.planCharacterStatus(lunch, "Main") == "available" and testAtlas.planCharacterStatus(lunch) == "attempt")
    assert(not next(env.MountAtlasDB.kills) and not next(env.MountAtlasDB.lastAttempts))
    now, reset, flags.Alt = reset, reset + 604800, {}
    assert(testAtlas.planCharacterStatus(spy, "Main") == "stale" and testAtlas.planCharacterStatus(lunch) == "available")
end

do
    local deathroc, aquilon, ratstallion = { id = 1410 }, { id = 1493 }, { id = 804 }
    local ascended, gravewing = { id = 1426 }, { id = 803 }
    local now, reset, covenant, reads = 1000, 1500, 1, 0
    local completed = { [64529] = true, [60933] = true }
    local characters = { Current = {}, Kyrian = {}, Venthyr = {}, Legacy = {} }
    local testAtlas = withLocale({ mounts = { deathroc, aquilon, ratstallion, ascended, gravewing },
        refreshBossLockouts = function() end })
    local environment = setmetatable({
        UnitGUID = function() return "Current" end,
        GetServerTime = function() return now end,
        IsLoggedIn = function() return true end,
        C_Covenants = { GetActiveCovenantID = function() return covenant end },
        C_DateAndTime = { GetSecondsUntilDailyReset = function() return reset - now end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(id)
            assert(id == 61720 or id == 64338 or id == 60977 or id == 64313, "planner must read the personal loot flag")
            reads = reads + 1
            return completed[id] == true
        end },
        MountAtlasDB = { planMigrated = true, lastAttempts = {} },
        MountAtlasAccountDB = { characters = characters },
    }, { __index = _G })
    for _, path in ipairs({ "Data/JournalData.lua", "Data/ReferenceNames.lua", "Data/LootSources.lua",
        "Core/Tracking.lua", "Core/WarbandPlan.lua" }) do
        setfenv(assert(loadfile(path)), environment)("PawAtlas", testAtlas)
    end
    local function state(mount, guid) return testAtlas.planCharacterStatus(mount, guid or "Current") end
    local cacheKey = "stage:mount:1426:daily"
    local oldCache = { frequency = "daily", opportunities = { [cacheKey] = { state = "attempt", expires = reset } } }
    characters.Current.planStatus = { ["1426"] = oldCache }
    characters.Legacy.planStatus = { ["1426"] = oldCache }
    local before = reads
    assert(state(ascended, "Legacy") == "unknown" and reads == before,
        "an offline snapshot without the personal loot flag ID needs an update")
    assert(state(ascended) == "available", "the old council flag must not confirm current cache loot")
    assert(state(deathroc) == "available" and state(aquilon) == "available")
    assert(state(gravewing) == "unknown", "a Kyrian cannot loot the Gravewing Crystal")
    testAtlas.capturePlanSnapshot(true)
    assert(characters.Current.planStatus["1426"].state == "available", "capture replaces the old council snapshot")
    completed[60977] = true
    assert(state(ascended) == "attempt", "the personal loot flag confirms current cache loot")
    testAtlas.capturePlanSnapshot(true)
    characters.Kyrian.planStatus = characters.Current.planStatus
    characters.Current.planStatus = {}
    completed[60977] = nil
    before = reads
    assert(characters.Kyrian.planStatus["1426"].opportunities[cacheKey].lootQuestID == 60977)
    assert(state(ascended, "Kyrian") == "attempt" and reads == before, "an offline snapshot retains precise loot evidence")
    local key = "npc:180032:daily"
    local old = { state = "available", frequency = "daily", expires = reset,
        opportunities = { [key] = { state = "available", expires = reset } } }
    characters.Legacy.planStatus["1493"] = old

    covenant = 2
    local frame = frames[#frames]
    assert(frame.events.COVENANT_CHOSEN)
    frame.onEvent(frame, "COVENANT_CHOSEN")
    runTimer()
    assert(state(deathroc) == "available" and state(aquilon) == "unknown", "only Aquilon requires Kyrian")
    assert(state(gravewing) == "available")
    completed[64313] = true
    assert(state(gravewing) == "attempt", "the Venthyr roll uses the Stonecrusher loot flag, not quest 64530")
    characters.Venthyr.planStatus = characters.Current.planStatus
    characters.Current.planStatus = {}
    before = reads
    assert(state(aquilon, "Kyrian") == "available" and state(aquilon, "Venthyr") == "unknown")
    assert(state(aquilon, "Legacy") == "unknown" and old.opportunities[key].state == "available")
    old.opportunities[key].state = "attempt"
    assert(state(aquilon, "Legacy") == "attempt" and reads == before,
        "offline results use saved proof and retain legacy completed rolls")

    covenant = nil
    assert(state(aquilon) == "unknown", "an unreadable covenant cannot prove a free roll")
    completed[61720], completed[64338] = true, true
    local deathrocState, _, deathrocReset = state(deathroc)
    local aquilonState, _, aquilonReset = state(aquilon)
    assert(deathrocState == "attempt" and deathrocReset == reset and aquilonState == "attempt" and aquilonReset == reset)
    testAtlas.capturePlanSnapshot(true)
    completed[64338] = nil
    assert(state(aquilon) == "attempt", "a confirmed roll survives a transient flag change")

    now, reset, covenant = reset, 2000, 1
    completed[61720] = nil
    assert(state(deathroc) == "available" and state(aquilon) == "available", "daily reset opens both current character rolls")
    assert(state(aquilon, "Kyrian") == "stale" and state(aquilon, "Legacy") == "stale")
    assert(state(ascended, "Kyrian") == "stale" and oldCache.opportunities[cacheKey].state == "attempt")
    before = reads
    assert(testAtlas.achievementSources[804].candidates[1].id == 11066 and testAtlas.lootFrequency(ratstallion) == "repeatable")
    local ratstallionState, _, ratstallionReset = state(ratstallion)
    assert(ratstallionState == "available" and ratstallionReset == nil and testAtlas.planOpportunityProgress(ratstallion) == nil)
    local summary = testAtlas.planSummary(ratstallion)
    assert(summary.total == 4 and summary.available == 4 and summary.totalAttempts == 0 and reads == before,
        "Ratstallion farming stays available with no daily or weekly attempts")
    testAtlas.ui = {}
    testAtlas.isBossLockoutSource = function(mount) return mount.encounter ~= nil end
    setfenv(assert(loadfile("UI/PlannerSources.lua")), environment)("PawAtlas", testAtlas)
    local function label(state, mount) return testAtlas.L(testAtlas.ui.planStatusLabel(state, mount)) end
    assert(label(state(aquilon, "Kyrian"), aquilon) == "Можно идти", "expired alt mark yields an open planner target")
    assert(label("unknown", deathroc) == "Можно идти" and label("attempt", deathroc) == "Попытка использована")
    assert(label(state(ratstallion), ratstallion) == "В процессе", "ongoing achievement has no lockout")
    assert(label("boss", { id = 168 }) == "Босс убит")
    print("PawAtlas daily availability passed: Deathroc, Aquilon, covenant changes, offline expiry and repeatable Ratstallion")
end

do
    local now, weekly, completed = 1000, 500, {}
    local characters = { Current = {}, Other = {} }
    local env = setmetatable({
        MountAtlasAccountDB = { characters = characters }, MountAtlasDB = { planMigrated = true },
        UnitGUID = function() return "Current" end,
        GetServerTime = function() return now end,
        C_QuestLog = { IsQuestFlaggedCompleted = function(id) return completed[id] == true end },
        C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return weekly end },
        GetNumSavedWorldBosses = function() return 0 end, GetSavedWorldBossInfo = function() end,
    }, { __index = _G })
    local bosses = withLocale({ mounts = {} })
    for _, file in ipairs({ "Data/Rares", "Data/Respawns", "Data/JournalData", "Data/ReferenceNames",
        "Data/QuestSources", "Data/LootSources", "Core/Lockouts", "Core/WarbandPlan" }) do
        setfenv(assert(loadfile(file .. ".lua")), env)("PawAtlas", bosses)
    end
    for id in pairs(bosses.worldBossLocks) do bosses.mounts[#bosses.mounts + 1] = { id = id } end
    assert(#bosses.mounts == 6)
    local mollie = { id = 1250 }
    bosses.capturePlanSnapshot(true)
    assert(bosses.planCharacterStatus(mollie) == "available")
    completed[52196] = true
    assert(bosses.bossLockout(mollie) == "boss", "the open card can be first to observe a completed world quest")
    assert(bosses.planCharacterStatus(mollie) == "boss", "the card's observation immediately belongs to the planner")
    completed[52196] = nil
    now = 1010
    for _, mount in ipairs(bosses.mounts) do bosses.recordPlanBossVictory(mount.id) end
    bosses.capturePlanSnapshot(false)
    bosses.capturePlanSnapshot(true)
    bosses.refreshQuestPlanSnapshot()
    for _, mount in ipairs(bosses.mounts) do
        local state, _, expires = bosses.planCharacterStatus(mount)
        assert(state == "boss" and expires == (mount.id == 1250 and 1500 or 1510),
            "unplanned world boss survives missing flags and logout without extending the reset")
        assert(bosses.planCharacterStatus(mount, "Other") == "unknown")
        assert(bosses.bossLockout(mount) == "boss", "the current character's card agrees with the planner")
    end
    env.UnitGUID = function() return "Other" end
    assert(bosses.bossLockout(mollie) == "available", "card must not reuse another character's victory")
    env.UnitGUID = function() return "Current" end
    local oldSpawn = "Creature-0-1-2-3-138794-1"
    assert(bosses.recordPlanBossVictory(1250, oldSpawn, 1010), "attach the known corpse without moving its reset")
    now, weekly, completed[52196] = 1500, 7 * 86400, true
    bosses.capturePlanSnapshot(false)
    bosses.capturePlanSnapshot(true)
    bosses.refreshQuestPlanSnapshot()
    assert(bosses.bossLockout(mollie) ~= "boss" and bosses.planCharacterStatus(mollie) ~= "boss",
        "a positive quest flag lagging behind the weekly countdown cannot renew an expired victory")
    completed[52196] = nil
    now = 1511
    assert(bosses.bossLockout(mollie) == "available", "the card releases the lock on reset")
    bosses.capturePlanSnapshot(true)
    for _, mount in ipairs(bosses.mounts) do assert(bosses.planCharacterStatus(mount) == "available") end
    weekly = 1500 + 7 * 86400 - now
    setfenv(assert(loadfile("Core/WarbandPlan.lua")), env)("PawAtlas", bosses)
    assert(not bosses.recordPlanBossVictory(1250, oldSpawn, now), "remember the same corpse across reset and reload")
    local otherSpawn = "Creature-0-1-2-3-138794-2"
    assert(not bosses.recordPlanBossVictory(1250, otherSpawn, 1499), "loot can arrive after the week of the death")
    bosses.huntSpawnTime = function(spawn) if spawn == otherSpawn then return 1499 end end
    assert(not bosses.recordPlanBossVictory(1250, otherSpawn, now), "the journal still identifies an older corpse")
    assert(not bosses.recordPlanBossVictory(1250, nil, now + 60), "future evidence cannot close a week")
    assert(bosses.planCharacterStatus(mollie) == "available")
    weekly = nil
    bosses.recordPlanBossVictory(1250)
    assert(bosses.planCharacterStatus(mollie) == "available", "no invented reset")
    weekly = 500
    assert(bosses.recordPlanBossVictory(1250, "Creature-0-1-2-3-138794-3", now),
        "a new personal kill is authoritative immediately after reset")
    bosses.capturePlanSnapshot(true)
    assert(bosses.planCharacterStatus(mollie) == "boss", "Kraulok without world quests or a plan")
end

do
    local now, shared, calls = 1000, false, 0
    local mount = { id=77, kind="Рейд", encounter=999, map=100, difficulties={ [14]=true,[15]=true } }
    local characters = { Current={kills={legacy=5}}, Old={planStatus={ ["77"]={state="boss",expires=1500,updated=900} }} }
    local env = setmetatable({ MountAtlasAccountDB={characters=characters,plan={ ["77"]=true }}, MountAtlasDB={planMigrated=true} }, {__index=_G})
    env.UnitGUID=function() return "Current" end
    env.GetServerTime=function() return now end
    env.GetNumSavedInstances=function() return 0 end
    env.GetSavedInstanceInfo=function() end
    env.GetNumSavedWorldBosses=function() return 0 end
    env.GetSavedWorldBossInfo=function() end
    env.C_DateAndTime={GetSecondsUntilWeeklyReset=function() return 500 end}
    env.C_RaidLocks={GetRedirectedDifficultyID=function(map,id) assert(map==100); return shared and 14 or id end,
        IsEncounterComplete=function(map,encounter,id)
            assert(map==100 and encounter==999,"lock query keeps exact source identity")
            calls=calls+1
            return id==14
        end}
    local locks=withLocale({mounts={mount},worldBossLocks={},lootFrequency=function() return "weekly" end})
    setfenv(assert(loadfile("Core/Lockouts.lua")),env)("PawAtlas",locks)
    setfenv(assert(loadfile("Core/WarbandPlan.lua")),env)("PawAtlas",locks)
    local rows=locks.bossDifficultyLockouts(mount)
    assert(#rows==2 and rows[1].state=="unknown" and rows[2].state=="unknown","unloaded raid data remains unknown")
    locks.capturePlanSnapshot(true)
    local saved=characters.Current.planStatus["77"]
    assert(saved.state=="available" and #saved.difficultyStates==2,"aggregate status preserves remaining difficulty")
    assert(saved.difficultyStates[1].state=="boss" and saved.difficultyStates[2].state=="available","independent mode locks remain separate")
    assert(calls==2,"snapshot queries each independent lock once")
    local checks, classify = 0, locks.isBossLockoutSource
    locks.isBossLockoutSource = function(source)
        if source.id == 78 then checks = checks + 1 end
        return classify(source)
    end
    locks.mounts[#locks.mounts+1] = { id = 78 }
    locks.journalSourceRevision = 1
    locks.capturePlanSnapshot(true)
    locks.capturePlanSnapshot(true)
    assert(checks == 1, "a journal update reclassifies sources once and subsequent snapshots skip unrelated mounts")
    assert(characters.Current.kills.legacy==5 and #characters.Current.planStatus["77"].difficultyStates==2,
        "repeated capture preserves history and keeps an idempotent snapshot shape")
    local old=locks.bossDifficultyLockouts(mount,nil,"Old")
    assert(old[1].state=="unknown" and old[2].state=="unknown","old aggregate snapshots do not invent per-mode history")
    characters.Saved={planStatus={ ["77"]=saved }}
    local before=calls
    local offline=locks.bossDifficultyLockouts(mount,nil,"Saved")
    assert(offline[1].state=="boss" and offline[2].state=="available" and calls==before,"offline modes use the saved snapshot only")
    now=1600
    offline=locks.bossDifficultyLockouts(mount,nil,"Saved")
    assert(offline[1].state=="unknown" and offline[1].stale and saved.difficultyStates[1].state=="boss",
        "expired offline locks become unknown without rewriting saved history")
    now,shared=1000,true
    rows=locks.bossDifficultyLockouts(mount)
    assert(#rows==1 and rows[1].shared and not rows[1].independent and #rows[1].difficultyIDs==2,
        "redirected difficulties share one lock rather than two independent attempts")
    env.GetNumSavedInstances=function() return 1 end
    env.GetSavedInstanceInfo=function() return "Raid",12345,250,15,true,false,0,true,25,"Heroic",2,1,false,100 end
    env.GetSavedInstanceChatLink=function() return "|Hinstancelock:Player-1-1234:100:15:1|h[Raid]|h" end
    env.GetSavedInstanceEncounterInfo=function(_,slot) return "Boss "..slot,slot,slot==1 end
    locks.refreshBossLockouts(true)
    local detail, liveIndex=locks.raidSaveForCharacter("Current",rows[1])
    assert(liveIndex==1 and detail.link=="instancelock:Player-1-1234:100:15:1","native tooltip index and link belong to the saved lock")
    assert(detail.id==12345 and detail.difficulty=="Heroic" and detail.total==2 and detail.defeated==1)
    assert(detail.encounters[1].killed and detail.encounters[2].killed==false and detail.expires==1250)
    assert(not locks.raidSaveForCharacter("Old",rows[1]),"another character never borrows current raid details")
    characters.Saved.raidSaves=characters.Current.raidSaves
    assert(select(2,locks.raidSaveForCharacter("Saved",rows[1]))==nil,"an alt cannot use a live instance index")
    env.GetNumSavedInstances=function() return 0 end
    locks.refreshBossLockouts(true)
    assert(not locks.raidSaveForCharacter("Current",rows[1]) and locks.raidSaveForCharacter("Saved",rows[1])==detail)
    now=1250
    assert(not locks.raidSaveForCharacter("Saved",rows[1]),"expired raid details disappear without an alt login")
    env.C_RaidLocks.GetRedirectedDifficultyID=nil
    rows=locks.bossDifficultyLockouts(mount)
    assert(#rows==2 and rows[1].state=="unknown" and rows[1].independent==nil,"missing redirect API cannot promise independent attempts")
    print("PawAtlas raid modes passed: independent locks, redirects, old/new snapshots, repeated capture and offline expiry")
end

do
    local container = { sourceKind = "Добыча", isRaid = true, sourceMap = 141, trackingCompatible = false,
        difficulties = { [3] = true, [4] = true },
        lootContainer = { encounter = 1094, instanceMap = 616, journalEncounter = 1617 } }
    local cache = { sourceKind = "Добыча", isRaid = true, sourceMap = 141, difficulties = { [4] = true } }
    local mount = { id = 246, kind = "Добыча", isRaid = true, sourceGroups = { container, cache } }
    local characters, calls = { Current = { statistics = { ["246"] = 5 } } }, 0
    local env = setmetatable({ MountAtlasAccountDB = { characters = characters }, MountAtlasDB = { planMigrated = true } },
        { __index = _G })
    env.UnitGUID = function() return "Current" end
    env.GetServerTime = function() return 1000 end
    env.GetNumSavedInstances = function() return 1 end
    env.GetSavedInstanceInfo = function() return "L'Œil de l'éternité", 1, 250, 4, true, false, 0, true, 25, nil, 1, 1, false, 616 end
    env.GetSavedInstanceEncounterInfo = function() return "Malygos", nil, true end
    env.EJ_GetEncounterInfo = function(id)
        assert(id == 1617, "get the boss name from the verified journal encounter")
        return "Malygos", nil, nil, nil, nil, nil, 1094, 616
    end
    env.C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 500 end }
    env.C_RaidLocks = {
        GetRedirectedDifficultyID = function(map, id)
            assert(map == 616, "use the raid's game map instead of the source pin's UiMap")
            return id
        end,
        IsEncounterComplete = function(map, encounter, id)
            assert(map == 616 and encounter == 1094 and (id == 3 or id == 4), "query the boss on each verified mode")
            calls = calls + 1
            return false
        end,
    }
    local locks = { mounts = { mount }, worldBossLocks = {}, lootFrequency = function() return "weekly" end }
    withLocale(locks)
    setfenv(assert(loadfile("Data/JournalData.lua")), env)("PawAtlas", locks)
    setfenv(assert(loadfile("Core/Lockouts.lua")), env)("PawAtlas", locks)
    setfenv(assert(loadfile("Core/WarbandPlan.lua")), env)("PawAtlas", locks)
    locks.capturePlanSnapshot(true)
    local saved = characters.Current.planStatus["246"]
    assert(calls == 2 and #saved.difficultyStates == 1 and saved.state == "boss",
        "the raid reward chest uses the confirmed shared 10/25 lock")
    local mode = saved.difficultyStates[1]
    assert(mode.shared and #mode.difficultyIDs == 2 and mode.state == "boss" and mode.expires == 1250,
        "the saved 25-player boss kill also locks the 10-player mode")
    local raidSave, liveIndex = locks.raidSaveForCharacter("Current", mode)
    assert(liveIndex == 1 and raidSave.difficultyID == 4, "the shared row preserves the actual 25-player saved difficulty")
    assert(#locks.bossDifficultyLockouts(mount, cache) == 0, "unverified cache cannot inherit the raid's boss")
    characters.Alt = { planStatus = { ["246"] = saved } }
    local offline = locks.bossDifficultyLockouts(mount, container, "Alt")
    assert(calls == 2 and #offline == 1 and offline[1].state == "boss",
        "raid chest modes of an offline character come from the snapshot")
    characters.Old = { planStatus = { ["246"] = { difficultyStates = {
        { map = 616, encounter = 1094, lockDifficultyID = 3, state = "available", expires = 1250 },
    } } } }
    assert(locks.bossDifficultyLockouts(mount, nil, "Old")[1].state == "unknown",
        "a legacy snapshot of one eligible mode cannot certify availability of the new shared group")
    locks.capturePlanSnapshot(true)
    assert(characters.Current.statistics["246"] == 5 and #characters.Current.planStatus["246"].difficultyStates == 1,
        "repeated lockout capture neither changes attempts nor duplicates modes")
    print("PawAtlas raid chest locks passed: boss identity, shared Malygos 10/25 save, alternate cache and offline snapshot")
end

do
    local env = setmetatable({ MountAtlasAccountDB = { characters = { Current = {}, Old = { planStatus = {
        ["304"] = { state = "boss", updated = 900, expires = 1200,
            difficultyStates = { { map = 603, encounter = 1143, lockID = 141, state = "boss", expires = 1200 } } },
    } } } }, MountAtlasDB = { planMigrated = true } }, { __index = _G })
    env.UnitGUID = function() return "Current" end
    env.GetServerTime = function() return 1000 end
    env.C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 400 end }
    local complete, redirect = {}, {}
    env.C_RaidLocks = {
        GetRedirectedDifficultyID = function(map, id)
            assert(map ~= 1762, "dungeon modes do not query raid redirection")
            return redirect[id] or id
        end,
        IsEncounterComplete = function(map, encounter, id)
            if map == 603 then
                assert(encounter == 1143 and id == 14, "query Yogg-Saron's exact raid lock")
            end
            return complete[id] == true
        end,
    }
    local locks = { worldBossLocks = {}, lootFrequency = function() return "weekly" end }
    withLocale(locks)
    setfenv(assert(loadfile("Data/JournalData.lua")), env)("PawAtlas", locks)
    setfenv(assert(loadfile("Core/Lockouts.lua")), env)("PawAtlas", locks)
    setfenv(assert(loadfile("Core/WarbandPlan.lua")), env)("PawAtlas", locks)
    locks.refreshBossLockouts(true)

    for _, raid in ipairs({ { 967, 1299 }, { 1008, 1500 } }) do
        local target = { id = 1, kind = "Рейд", map = raid[1], encounter = raid[2],
            difficulties = { [3] = true, [4] = true, [5] = true, [6] = true, [7] = true } }
        complete[6] = true
        local rows = locks.bossDifficultyLockouts(target)
        assert(#rows == 2 and #rows[1].difficultyIDs == 4 and rows[1].shared and rows[1].state == "boss",
            "legacy normal and heroic share the weekly boss kill")
        assert(rows[2].difficultyID == 7 and rows[2].independent and rows[2].state == "available",
            "a separate LFR remains available when the shared lock is used")
        target.difficulties = { [6] = true }
        complete[6], complete[4] = nil, true
        local row = locks.bossDifficultyLockouts(target)[1]
        assert(row.state == "boss" and not row.shared and not row.independent and #row.difficultyIDs == 1,
            "one eligible Heroic mode can already be locked by a Normal kill without adding Normal to its drop modes")
        complete[4] = nil
    end

    local nighthold = { id = 2, kind = "Рейд", map = 1530, encounter = 1866, journalEncounter = 1737,
        difficulties = { [14] = true, [15] = true, [16] = true } }
    env.EJ_GetEncounterInfo = function(id)
        if id == 1737 then return "Gul'dan", nil, nil, nil, nil, nil, 1866, 1530 end
    end
    complete[15] = true
    local rows = locks.bossDifficultyLockouts(nighthold)
    assert(#rows == 3 and rows[1].independent and rows[2].independent and rows[3].independent,
        "the exact modern raid modes have distinct weekly locks")
    assert(rows[1].state == "available" and rows[2].state == "boss" and rows[3].state == "available",
        "Nighthold Heroic does not lock Normal or Mythic")
    assert(locks.raidLootLockKey(616, 3) == locks.raidLootLockKey(616, 4)
        and locks.raidLootLockKey(1530, 14) ~= locks.raidLootLockKey(1530, 15),
        "the same shared grouping supplies stable loot deduplication keys")
    redirect[14], complete[15] = 15, nil
    env.GetNumSavedInstances = function() return 1 end
    env.GetSavedInstanceInfo = function() return "The Nighthold", 1, 250, 14, true, false, 0, true, 25, "Normal", 1, 1, false, 1530 end
    env.GetSavedInstanceEncounterInfo = function() return "Gul'dan", nil, true end
    locks.refreshBossLockouts(true)
    rows = locks.bossDifficultyLockouts(nighthold)
    assert(#rows == 3 and rows[1].state == "unknown" and not rows[2].independent and not rows[2].shared
        and rows[2].state == "available" and not locks.raidSaveForCharacter("Current", rows[2])
        and locks.raidLootLockKey(1530, 14) == nil,
        "conflicting native and DB2 group evidence cannot move the Normal saved kill onto Heroic")

    local yogg = { id = 304, kind = "Добыча", sourceGroups = { {
        sourceKind = "Босс", sourcePlaceKind = "Рейд", difficulties = { [14] = true },
        lootContainer = { encounter = 1143, instanceMap = 603, journalEncounter = 1649 },
    } } }
    redirect[14], complete[14] = nil, true
    assert(locks.bossDifficultyLockouts(yogg)[1].state == "boss" and locks.bossLockout(yogg) == "boss"
        and locks.bossDifficultyLockouts(yogg, nil, "Old")[1].state == "boss"
        and locks.planCharacterStatus(yogg, "Old") == "boss", "Yogg's raid save records the kill separately from chest eligibility")

    local dungeon = { id = 1040, kind = "Добыча", isRaid = true, sourceGroups = { {
        sourceKind = "Босс", sourcePlaceKind = "Подземелье", difficulties = { [23] = true },
        lootContainer = { encounter = 2143, instanceMap = 1762 }, trackingCompatible = false,
    } } }
    complete[23] = true
    assert(#locks.bossDifficultyLockouts(dungeon) == 0 and locks.bossLockout(dungeon) == "boss",
        "a dungeon chest keeps dungeon lock logic independently of the parent raid classification")
    print("PawAtlas raid groups passed: legacy Normal/Heroic/LFR, independent Nighthold, conflicting data, conditional and dungeon loot")
end

do
    local mekkatorque = { sourceKind = "Босс", isRaid = true, journalEncounter = 2334,
        difficulties = { [14] = true, [15] = true, [16] = true } }
    local jaina = { sourceKind = "Босс", isRaid = true, journalEncounter = 2343, difficulties = { [17] = true } }
    local mount = { id = 1217, kind = "Добыча", isRaid = true, sourceGroups = { mekkatorque, jaina } }
    local env = setmetatable({
        GetServerTime = function() return 1000 end,
        C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 400 end },
    }, { __index = _G })
    env.EJ_GetEncounterInfo = function(id)
        local encounter = id == 2334 and 2276 or id == 2343 and 2281
        assert(encounter, "the route must use the actual journal encounter")
        return id == 2334 and "High Tinker Mekkatorque" or "Lady Jaina Proudmoore",
            nil, nil, nil, nil, nil, encounter, 2070
    end
    local normalKilled, raidFinderKilled, reads, redirect = true, false, 0
    env.C_RaidLocks = {
        GetRedirectedDifficultyID = function(_, mode) return mode == 17 and redirect or mode end,
        IsEncounterComplete = function(map, encounter, mode)
            assert(map == 2070 and (encounter == 2281 and mode == 17 or encounter == 2276 and mode >= 14 and mode <= 16),
                "each source queries its own boss and actual difficulty")
            reads = reads + 1
            if mode == 17 then return raidFinderKilled end
            return mode == 14 and normalKilled
        end,
    }
    local locks = { worldBossLocks = {}, lootFrequency = function() return "weekly" end }
    withLocale(locks)
    setfenv(assert(loadfile("Data/JournalData.lua")), env)("PawAtlas", locks)
    setfenv(assert(loadfile("Core/Lockouts.lua")), env)("PawAtlas", locks)
    assert(locks.raidLootLockKey(2070, 17) == "2070:lock:0", "Dazar'alor LFR's zero LockID is a verified weekly lock")
    for _, mode in ipairs({ 14, 15, 16 }) do
        assert(locks.raidLootLockKey(2070, 17) ~= locks.raidLootLockKey(2070, mode))
    end
    locks.refreshBossLockouts(true)
    local rows = locks.bossDifficultyLockouts(mount)
    assert(#rows == 4 and reads == 4 and rows[1].state == "boss" and rows[4].state == "available",
        "normal Mekkatorque does not use Jaina's LFR attempt")
    normalKilled, raidFinderKilled = false, true
    rows = locks.bossDifficultyLockouts(mount)
    assert(rows[1].state == "available" and rows[4].state == "boss" and rows[4].expires == 1400,
        "Jaina's LFR kill does not mark the other modes")
    raidFinderKilled = nil
    assert(locks.bossDifficultyLockouts(mount, jaina)[1].state == "unknown", "an unavailable LFR reading stays unknown")
    redirect, reads = 16, 0
    assert(locks.bossDifficultyLockouts(mount, jaina)[1].state == "unknown" and reads == 0,
        "conflicting live evidence cannot attach Jaina's LFR attempt to Mythic")
    print("PawAtlas Dazar'alor LFR passed: separate keys, exact boss/difficulty, unavailable and conflicting data")
end

do
    local now, active, occurrence = 1000, nil, 2026
    local current, alt = "Player-anniversary", "Player-offline"
    local roster = { { guid = current }, { guid = alt } }
    local factions = { [current] = "Alliance", [alt] = "Horde" }
    local flags, reads, collected = { [84282] = true, [84256] = false, [60214] = true }, {}, {}
    local sha = { id = 473, name = "Sha", place = "Kun-Lai", indexed = true }
    local mammoth = { id = 286, name = "Mammoth", place = "Wintergrasp", indexed = true }
    local hordeMammoth = { id = 287, name = "Mammoth", place = "Wintergrasp", indexed = true }
    local frostwolf = { id = 1285, name = "Frostwolf", indexed = true }
    local records = { [current] = {}, [alt] = {} }
    local saved = { characters = records, plan = { ["473"] = true, ["1285"] = true }, planOrder = { "473", "1285" } }
    local env = setmetatable({
        UnitGUID = function() return current end,
        GetServerTime = function() return now end,
        IsLoggedIn = function() return true end,
        MountAtlasAccountDB = saved,
        MountAtlasDB = { planMigrated = true, lastAttempts = { ["npc:226646:daily"] = 8000 } },
        C_DateAndTime = { GetSecondsUntilDailyReset = function() return 120 end },
        C_QuestLog = { IsQuestFlaggedCompleted = function(id)
            reads[id] = (reads[id] or 0) + 1
            return flags[id]
        end },
        C_MountJournal = { GetMountInfoByID = function(id)
            return "Mount", 1, nil, nil, nil, nil, nil, nil, nil, nil, collected[id] == true
        end },
    }, { __index = _G })
    local season = {
        mounts = { sha, mammoth, hordeMammoth, frostwolf },
        anniversaryActive = function() return active, occurrence end,
        anniversaryRoutes = {
            [473] = { kind = "loot", map = 71, place = "Танарис", englishPlace = "Tanaris", frequency = "daily", npc = 226646, quest = 84282 },
            [286] = { kind = "loot", map = 71, frequency = "daily", npc = 227257, quest = 84256, faction = "Alliance", alternatives = {
                { kind = "loot", frequency = "daily", npc = 167749, quest = 60214 },
                { kind = "vendor", quest = 99 },
            } },
            [1285] = { kind = "pvp", eventOnly = true, map = 1537, quest = 63953 },
        },
        refreshBossLockouts = function() end,
        bossLockout = function(mount) if mount.id == 473 then return "available", 5000 end end,
        isBossLockoutSource = function(mount) return mount.id == 473 end,
        isCharacterSuppressed = function() return false end,
        characterFaction = function(guid) return factions[guid or current] end,
        accountCharacters = function() return roster end,
        lootFrequency = function() return "weekly" end,
        mountSourceChoices = function() return { { classification = { state = "current", key = "drop" } } } end,
    }
    function season.mountByID(id)
        for _, mount in ipairs(season.mounts) do if mount.id == id then return mount end end
    end
    season.resolveJournalMount = season.mountByID
    withLocale(season)
    setfenv(assert(loadfile("Core/WarbandPlan.lua")), env)("PawAtlas", season)

    local holiday = assert(season.planTargetMount(473, "anniversary"))
    local pvp = assert(season.planTargetMount(1285, "anniversary"))
    assert(holiday.id == sha.id and holiday.planKey == "473:tanaris" and season.planTargetKey(sha) == 473)
    assert(holiday.planMap == 71 and holiday.planFrequency == "daily" and holiday.englishPlace == "Tanaris" and not sha.planRoute)
    assert(not season.togglePlan(holiday) and not season.expireAnniversaryTargets())
    assert(saved.plan["1285"] and not saved.plan["1285:tanaris"], "pending calendar cannot remove or migrate old targets")

    active = true
    assert(season.expireAnniversaryTargets() and saved.planAnniversaryOccurrence == 2026)
    assert(season.isPlanned(pvp) and not season.isPlanned(frostwolf) and not season.canAddMountToPlan(frostwolf))
    local lookup = season.mountByID
    season.mountByID = function(id) if id ~= pvp.id then return lookup(id) end end
    season.resolveJournalMount = season.mountByID
    local _, waiting = season.planTargets(true)
    assert(waiting, "an anniversary-only target with a cold journal identity must be retried")
    season.mountByID, season.resolveJournalMount = lookup, lookup
    assert(season.togglePlan(holiday) and season.isPlanned(sha))
    local targets = season.planTargets()
    assert(#targets == 3 and targets[1].id == 473 and targets[2].id == 1285 and targets[3].planRoute == "anniversary")
    assert(season.movePlanTarget(holiday.planKey, sha.id, false) and season.planTargets()[1].planKey == holiday.planKey)
    assert(not season.movePlanTarget(holiday.planKey, sha.id, false), "already adjacent")
    local profile = assert(season.addImportedPlan("Another", { 286 }))
    assert(season.transferPlanTarget(holiday.planKey, "personal", profile))
    assert(season.isPlanned(holiday, profile) and not season.isPlanned(holiday) and season.isPlanned(sha))
    local ids = season.planShareData(profile)
    assert(#ids == 1 and ids[1] == 286 and #season.planShareData() == 1, "old plan codes include only ordinary targets")
    assert(not season.togglePlan(holiday, profile) and not season.isPlanned(holiday, profile))
    assert(season.togglePlan(holiday, profile))
    local eventRemoval = assert(season.removePlannerTarget(holiday, profile))
    active = false
    assert(not season.undoPlannerRemoval(eventRemoval) and season.isPlanned(sha))
    active = true
    assert(season.togglePlan(holiday, profile))

    season.capturePlanSnapshot(true)
    assert(reads[84282] == 1 and reads[84256] == 1 and reads[60214] == 1 and not reads[63953] and not reads[99])
    local state, _, expires = season.planCharacterStatus(sha, current)
    assert(state == "available" and expires == 5000)
    state, _, expires = season.planCharacterStatus(holiday, current)
    assert(state == "attempt" and expires == 1120, "daily attempt is separate from Kun-Lai weekly status")
    assert(season.planCharacterStatus(holiday, alt) == "unknown")
    records[alt].planStatus = records[current].planStatus
    assert(season.planCharacterStatus(holiday, alt) == "attempt")
    assert(season.planCharacterStatus(pvp, current) == "unknown", "PvP quest is not a daily loot lock")
    local mammothEvent = season.planTargetMount(286, "anniversary")
    local progress
    state, _, expires, progress = season.planCharacterStatus(mammothEvent, current)
    assert(state == "partial" and expires == 1120 and progress.completedAttempts == 1 and progress.availableAttempts == 1)
    assert(progress.entries[1].npc == 227257 and progress.entries[2].npc == 167749)
    assert(season.planCharacterStatus(mammothEvent, alt) == "ineligible", "opposite faction cannot inherit event boss flags")
    season.anniversaryRoutes[287] = { kind = "loot", frequency = "daily", npc = 227257, quest = 84256,
        faction = "Horde", alternatives = season.anniversaryRoutes[286].alternatives }
    local other, unknown = "Player-other-faction", "Player-unknown-faction"
    roster[3], records[other] = { guid = other }, {}
    flags[84256] = true
    for _, test in ipairs({ { id = 286, eligible = "Alliance", wrong = "Horde" },
        { id = 287, eligible = "Horde", wrong = "Alliance" } }) do
        local event = season.planTargetMount(test.id, "anniversary")
        factions[current], factions[alt], factions[other] = test.eligible, test.wrong, test.wrong
        local summary = season.planSummary(event)
        assert(summary.done == 1 and summary.total == 1 and summary.unknown == 0)
        assert(summary.completedAttempts == 2 and summary.totalAttempts == 2)

        factions[alt] = test.eligible
        season.capturePlanSnapshot(true)
        records[alt].planStatus = records[current].planStatus
        roster[4], records[unknown] = { guid = unknown }, { planStatus = records[current].planStatus }
        assert(season.planCharacterStatus(event, unknown) == "unknown", "unknown faction cannot inherit event boss flags")
        summary = season.planSummary(event)
        assert(summary.done == 2 and summary.total == 3 and summary.unknown == 1)
        assert(summary.completedAttempts == 4 and summary.totalAttempts == 5 and summary.unknownAttempts == 1)
        roster[4], records[unknown] = nil, nil
    end
    roster[3], records[other] = nil, nil
    factions[current], factions[alt] = "Alliance", "Horde"
    flags[84256] = nil
    state, _, _, progress = season.planCharacterStatus(mammothEvent, current)
    assert(state == "partial" and progress.unknownAttempts == 1, "an unavailable boss flag stays unknown")
    flags[84282] = false
    records[current].planStatus[holiday.planKey] = nil
    season.capturePlanSnapshot(true)
    assert(records[current].planStatus[holiday.planKey].state == "available")
    records[current].anniversaryLootLocks = { [84282] = 1120 }
    state, _, expires = season.planCharacterStatus(holiday, current)
    assert(state == "attempt" and expires == 1120, "confirmed Sha loot survives a false daily flag")
    current, alt = alt, current
    records[current].planStatus = {}
    assert(season.planCharacterStatus(holiday, current) == "available", "the alt has its own daily attempt")
    assert(season.planCharacterStatus(holiday, alt) == "attempt", "offline loot lock overrides the old available snapshot")
    assert(season.planCharacterStatus(sha, alt) == "available", "Tanaris loot does not lock Kun-Lai")
    current, alt = alt, current
    season.capturePlanSnapshot(true)
    assert(records[current].planStatus[holiday.planKey].state == "attempt", "logout snapshot retains the confirmed attempt")
    records[alt].planStatus = records[current].planStatus
    now = 1120
    assert(season.planCharacterStatus(holiday, alt) == "stale")
    assert(season.planCharacterStatus(holiday, current) == "available", "live daily flag resets")
    assert(season.planCharacterStatus(sha, current) == "available")

    active = nil
    assert(season.planCharacterStatus(holiday, current) == "unknown")
    assert(not season.expireAnniversaryTargets() and season.isPlanned(holiday, profile))
    active, occurrence = true, 2027
    assert(season.expireAnniversaryTargets() and not season.isPlanned(holiday, profile) and not season.isPlanned(pvp))
    assert(season.isPlanned(sha) and saved.planAnniversaryOccurrence == 2027 and records[alt].planStatus[holiday.planKey] == nil)
    assert(season.togglePlan(holiday, profile) and season.togglePlan(pvp))
    active = false
    assert(season.expireAnniversaryTargets() and not season.isPlanned(holiday, profile) and not season.isPlanned(pvp))
    assert(season.isPlanned(sha) and not saved.planAnniversaryOccurrence and not season.expireAnniversaryTargets())
    active = true
    assert(season.togglePlan(holiday, profile) and season.togglePlan(holiday))
    assert(season.completePlanTarget(473))
    assert(not season.isPlanned(sha) and not season.isPlanned(holiday, profile) and not season.isPlanned(holiday))
    print("PawAtlas anniversary plans passed: route keys, profiles, sharing, daily evidence and loaded calendar cleanup")
end
