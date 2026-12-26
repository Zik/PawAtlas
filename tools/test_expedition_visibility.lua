local saved = { expeditionEnabled = true }
local registered, timers = {}, {}
local onEvent
local kind, inCombat = "none", false
local tracker = { shown = false }
function tracker:IsShown() return self.shown end
function tracker:Show() self.shown = true end
function tracker:Hide() self.shown = false end
function tracker:refresh() end
function tracker:GetWidth() return 420 end
function tracker:GetHeight() return 102 end
function tracker:ClearAllPoints() end
function tracker:SetPoint() end

local atlas = { ui = {} }
dofile("tools/test_locale_fixture.lua")(atlas)
function atlas.activePlanID() return "main" end
function atlas.planTargets() return {}, true end

local env = setmetatable({
    MountAtlasAccountDB = { settings = saved },
    CreateFrame = function()
        return {
            RegisterEvent = function(_, event) registered[event] = true end,
            UnregisterEvent = function(_, event) registered[event] = nil end,
            SetScript = function(_, script, fn)
                assert(script == "OnEvent")
                onEvent = fn
            end,
        }
    end,
    UIParent = { GetSize = function() return 1920, 1080 end },
    C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end },
    IsInInstance = function() return kind ~= "none", kind end,
    InCombatLockdown = function() return inCombat end,
}, { __index = _G })
setfenv(assert(loadfile("UI/ExpeditionTracker.lua")), env)("PawAtlas", atlas)
local createWindow = atlas.createExpeditionWindow
function atlas.createExpeditionWindow() return tracker end
function atlas.updateExpeditionAutoHeight() end

local function fire(event)
    assert(registered[event], event .. " is registered")
    onEvent(nil, event)
end

fire("PLAYER_ENTERING_WORLD")
assert(#timers == 1, "initial load defers tracker setup")
timers[1]()
assert(tracker:IsShown(), "an enabled tracker is shown with default settings")

saved.expeditionHideCombat = true
inCombat = true
fire("MOUNT_JOURNAL_SEARCH_UPDATED")
fire("PLAYER_REGEN_DISABLED")
assert(not tracker:IsShown(), "entering combat hides the tracker")
assert(#timers == 2, "the journal refresh was queued")
timers[2]()
assert(not tracker:IsShown(), "queued plan refresh cannot show the tracker in combat")
assert(saved.expeditionEnabled, "automatic hiding preserves the enabled setting")

saved.expeditionHideRaid = true
kind = "raid"
fire("PLAYER_ENTERING_WORLD")
inCombat = false
fire("PLAYER_REGEN_ENABLED")
assert(not tracker:IsShown(), "leaving combat in a hidden instance keeps the tracker hidden")
kind = "none"
fire("PLAYER_ENTERING_WORLD")
assert(tracker:IsShown(), "leaving a hidden instance restores the tracker")

for _, example in ipairs({
    { "party", "expeditionHideDungeon" },
    { "arena", "expeditionHideArena" },
}) do
    kind = example[1]
    fire("PLAYER_ENTERING_WORLD")
    assert(tracker:IsShown(), kind .. " does not use another instance filter")
    saved[example[2]] = true
    atlas.refreshExpeditionVisibility()
    assert(not tracker:IsShown(), kind .. " is hidden when its filter is enabled")
    saved[example[2]] = false
    atlas.refreshExpeditionVisibility()
    assert(tracker:IsShown(), kind .. " is restored when its filter is disabled")
end

atlas.setExpeditionEnabled(false)
inCombat, kind = false, "none"
fire("PLAYER_REGEN_ENABLED")
fire("PLAYER_ENTERING_WORLD")
assert(not tracker:IsShown(), "automatic visibility never enables the tracker")

print("PawAtlas expedition visibility passed: combat, scoped instances, queued refresh and disabled tracker")

do
    local function noop() end
    local function widget()
        return {
            GetWidth = function() return 400 end, GetFrameLevel = function() return 1 end,
            SetScript = function(self, key, fn) self[key] = fn end,
            GetHighlightTexture = widget, CreateTexture = widget,
            Hide = noop, SetAlpha = noop, SetSize = noop, SetWidth = noop, SetPoint = noop,
            SetAllPoints = noop, ClearAllPoints = noop, SetFrameStrata = noop, SetFrameLevel = noop,
            SetClampedToScreen = noop, SetMovable = noop, SetResizable = noop, SetShown = noop,
            SetDrawLayer = noop, SetColorTexture = noop, SetRotation = noop, SetMaxLines = noop,
            SetWordWrap = noop, SetJustifyH = noop, GetTexture = noop, SetHighlightTexture = noop,
            EnableMouse = noop, RegisterForClicks = noop, RegisterForDrag = noop, HookScript = noop,
        }
    end
    env.CreateFrame = widget
    local ui = atlas.ui
    ui.captureWindowMouse, ui.journalPanel, ui.setIcon = noop, noop, noop
    ui.muted, ui.fill, ui.brandIcon, ui.icon, ui.text = {}, widget, widget, widget, widget
    ui.itemIcon = function() return widget(), nil, widget() end
    ui.place = function(frame) return frame end
    ui.scrollingList = function() return { rows = { widget() }, resizeViewport = noop } end
    local id, route, pinned
    function atlas.openMountCard(target, selected) id, route = target, selected; return true end
    function atlas.mountLocations() return { { map = 2395, x = .349, y = .654 } } end
    function atlas.openSource() error("a tracker click must never place a waypoint") end
    local row = createWindow("Tracker").list.rows[1]
    row.item = { id = 2964 }
    row:OnClick()
    assert(id == 2964 and route == nil and not row.feedback)
    row.item = { id = 1943, planRoute = "anniversary" }
    row:OnClick()
    assert(id == 1943 and route == "anniversary")
    local picker = createWindow("Broker", function(_, mount) pinned = mount.id end).list.rows[1]
    picker.item = { id = 2964 }
    picker:OnClick()
    assert(pinned == 2964 and id == 1943, "the broker still selects a target without opening the card")
end

do
    local mount = { id = 2964, kind = "Добыча" }
    local source = { classification = { state = "current" } }
    local choices, item, chance = { source }
    function atlas.mountSourceChoices() return choices end
    function atlas.sourceGuaranteedReward() return { method = "completion" } end
    function atlas.questChainGuaranteedReward() end
    function atlas.sourcePointCondition() end
    function atlas.verifiedRewardDropRoute() end
    function atlas.rewardChanceEligible() return false end
    function atlas.itemAttemptProgress() return item end
    function atlas.dropProbability() return chance end
    local stats = atlas.planTargetSummary(mount)
    assert(stats.perAttempt == 1 and stats.condition and not stats.attempts)
    source.classification.state = "unknown"
    assert(not atlas.planTargetSummary(mount))
    source.classification.state = "current"
    choices[2] = {}
    assert(not atlas.planTargetSummary(mount), "no guarantee copied across alternative sources")
    choices[2], chance = nil, .03
    assert(atlas.planTargetSummary(mount).perAttempt == .03, "keep the actual drop rate")
    mount.kind, chance = "Торговец", nil
    assert(atlas.planTargetSummary(mount).perAttempt == 1)
    item = { collected = 8, required = 100 }
    stats = atlas.planTargetSummary(mount)
    assert(stats.collected == 8 and stats.required == 100 and not stats.perAttempt, "collection progress comes first")
end
