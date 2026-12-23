-- Run from PawAtlas: lua5.1 tools/test_trading_post.lua
assert(_VERSION == "Lua 5.1")
local now, events, calls = 100, {}, 0
local activeTimer, routeRefreshes = nil, 0
local ids, offers, frozen, activities = {}, {}, nil, nil
function GetTime() return now end
function CreateFrame()
    return { RegisterEvent = function() end,
        SetScript = function(_, _, callback) events.callback = callback end }
end
C_Timer = { NewTimer = function(delay, callback)
    assert(not activeTimer, "The previous expiry timer must be cancelled before scheduling another")
    local timer = { expires = now + delay, callback = callback }
    function timer:Cancel()
        assert(activeTimer == self, "Only the pending timer can be cancelled")
        activeTimer = nil
    end
    activeTimer = timer
    return timer
end }
C_PerksProgram = {
    GetAvailableVendorItemIDs = function() calls = calls + 1; return ids end,
    GetVendorItemInfo = function(id) return offers[id] end,
    GetFrozenPerksVendorItemInfo = function() return frozen end,
}
C_PerksActivities = { GetPerksActivitiesInfo = function() return activities end }
C_MountJournal = { GetMountFromItem = function(id) if id == 777 then return 3142 end end }
local atlas = { legacySourceDetails = function(mount) if mount.id == 371 then return { tradingPost = true } end end }
function atlas.refreshSourceRoutes() routeRefreshes = routeRefreshes + 1 end
dofile("tools/test_locale_fixture.lua")(atlas)
assert(loadfile("Core/Sources.lua"))("PawAtlas", atlas)
local function refresh() events.callback(nil, "PERKS_PROGRAM_DATA_REFRESH") end
local function equal(actual, expected, label)
    assert(actual == expected, label .. ": " .. tostring(actual) .. " ~= " .. tostring(expected))
end
equal(atlas.tradingPostOffer({ id = 371 }).unknown, true, "Unloaded known alternate")
equal(atlas.tradingPostOffer({ id = 232 }), nil, "Unrelated mount has no loading notice")
equal(calls, 1, "Repeated hover reuses cache")

ids = { 1 }
offers[1] = { mountID = 2696, price = 500, timeRemaining = 60, purchased = false }
frozen = { mountID = 371, price = 650, timeRemaining = 0, purchased = false }
activities = { secondsRemaining = 90, thresholds = { { itemReward = 777 }, { itemReward = 888 } } }
refresh()
equal(atlas.tradingPostOffer({ id = 2696 }).price, 500, "Live price")
equal(atlas.tradingPostOffer({ id = 2696 }).expires, 160, "Live offer retains the confirmed expiration")
equal(atlas.tradingPostOffer({ id = 2696 }).frozen, false, "Current rotation")
equal(atlas.tradingPostOffer({ id = 371 }).frozen, true, "Frozen outside rotation")
equal(atlas.tradingPostOffer({ id = 371 }).expires, nil, "Frozen stock does not inherit a rotation expiration")
equal(atlas.tradingPostOffer({ id = 371 }).price, 650, "Frozen price")
equal(atlas.tradingPostOffer({ id = 3142 }).bonus, true, "Reward linked by item ID")
equal(atlas.tradingPostOffer({ id = 3142 }).expires, 190, "Current bonus retains the activity expiration")
equal(atlas.tradingPostOffer({ id = 888 }), nil, "Non-mount reward ignored")
equal(atlas.tradingPostOffer({ id = 532, kind = "Торговая лавка" }), nil, "No invented negative availability")

local originalTimer = assert(activeTimer)
equal(originalTimer.expires, 160, "The earliest stock or activity deadline wins")
frozen = { mountID = 125, price = 600, purchased = false }
refresh()
equal(activeTimer, nil, "Refresh cancels the previous expiry even before another hover")
equal(atlas.tradingPostOffer({ id = 371 }), nil, "Old frozen slot removed")
local before = calls
originalTimer.callback()
equal(atlas.tradingPostOffer({ id = 125 }).frozen, true, "New frozen slot")
equal(calls, before, "A stale expiry cannot invalidate the new snapshot")
offers[1].purchased = true
refresh()
equal(atlas.tradingPostOffer({ id = 2696 }), nil, "Purchased offer not advertised")
equal(activeTimer.expires, 190, "The remaining activity controls expiry after a purchase")

offers[1].purchased = false
offers[1].timeRemaining = 1
refresh()
assert(atlas.tradingPostOffer({ id = 2696 }))
now = now + 2
ids = {}
equal(atlas.tradingPostOffer({ id = 2696 }), nil, "Expired offer disappears without an event")
equal(atlas.tradingPostOffer({ id = 125 }).frozen, true, "Frozen survives rotation expiry")
local timer = assert(activeTimer)
local previousRoutes = routeRefreshes
now, activeTimer, before = timer.expires, nil, calls
timer.callback()
equal(routeRefreshes, previousRoutes + 1, "The active timer refreshes the source filters")
equal(atlas.tradingPostOffer({ id = 125 }).frozen, true, "Expiry refreshes the surviving frozen slot")
equal(calls, before + 1, "The active timer invalidates exactly one snapshot")

ids = { 1 }
offers[1].timeRemaining = 0
refresh()
equal(atlas.tradingPostOffer({ id = 2696 }).price, 500, "Fresh zero lifetime means non-expiring, like Blizzard")
offers[1].purchased = true
refresh()
equal(atlas.tradingPostOffer({ id = 2696 }), nil, "Purchase invalidation")
offers[1].purchased = false
events.callback(nil, "PERKS_PROGRAM_REFUND_SUCCESS")
equal(atlas.tradingPostOffer({ id = 2696 }).price, 500, "Refund restores offer")

activities.secondsRemaining = 0
offers[1] = nil
refresh()
equal(atlas.tradingPostOffer({ id = 3142, kind = "Торговая лавка" }).unknown, true, "Incomplete data remains unknown")
C_PerksProgram, C_PerksActivities = nil, nil
refresh()
equal(atlas.tradingPostOffer({ id = 371 }).unknown, true, "Unavailable API does not invent stock")
print("passed: Trading Post stock, freeze, rewards, cache and expiry")
