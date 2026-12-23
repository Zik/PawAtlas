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
