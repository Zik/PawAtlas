-- Run from the repository root: lua5.1 tools/test_hunt_journal.lua
assert(_VERSION == "Lua 5.1", "This test requires Lua 5.1")

local frames, handlers, timers = {}, {}, {}
function CreateFrame()
    local frame = { events = {} }
    function frame:RegisterEvent(event) self.events[event] = true end
    function frame:RegisterUnitEvent(event) self.events[event] = true end
    function frame:SetScript(_, handler) self.handler = handler end
    frames[#frames + 1] = frame
    return frame
end
local function fire(event, ...)
    if handlers[event] then handlers[event](event, ...) end
    for _, frame in ipairs(frames) do
        if frame.events[event] then frame.handler(frame, event, ...) end
    end
end
local secret, now, map, inside, denied, threat = {}, 1800000000, 120, false, false
local units = { player = "Player-1-A", pet = "Pet-1", party1 = "Player-1-B", partypet1 = "Pet-2" }
local dead = false
function UnitGUID(unit) return units[unit] end
function UnitIsDead() return dead end
function issecretvalue(value) return value == secret end
function IsInGroup() return true end
function GetNumGroupMembers() return 2 end
function IsInInstance() return inside end
function UnitIsTapDenied() return denied end
function UnitThreatSituation() return threat end
function GetServerTime() return now end
function GetTime() return now end
C_Map = { GetBestMapForUnit = function() return map end }
C_PvP = { IsWarModeActive = function() return false end, IsWarModeDesired = function() return true end }
C_PlayerInfo = { IsPlayerInChromieTime = function() return true end }
C_DateAndTime = { GetSecondsUntilDailyReset = function() return 3600 end }
C_Timer = { After = function(delay, callback) if delay == .5 then timers[#timers + 1] = callback end end }

local rare = { id = 265, countKey = "rare", npcs = { 32491 } }
local atlas = {
    mounts = { rare }, lootByNPC = { [32491] = { rare } }, lootFrequencies = { [265] = "daily" },
    killStatistics = {}, lootItems = {}, attemptStages = { [400] = { reward = {
        key = "mount:400", method = "SPECIAL", event = "MOUSEOVER", npcs = { 50409, 50410 },
    } } },
}
local targets = {}
for _, id in ipairs({ 32491, 32630, 3868 }) do targets[id] = { id = id, event = "kill" } end
targets[3868].mapID = 207
for _, id in ipairs({ 50409, 50410, 65090, 148790 }) do targets[id] = { id = id, event = "found" } end
targets[239828] = { id = 239828, event = "found", manualOnly = true }
function atlas.huntTarget(id) return targets[id] end
function atlas:RegisterEvent(event, handler) handlers[event] = handler end
local refreshes = 0
function atlas.refreshHuntJournal() refreshes = refreshes + 1 end
local function loadJournal() assert(loadfile("Core/HuntJournal.lua"))("PawAtlas", atlas) end
assert(loadfile("Core/Tracking.lua"))("PawAtlas", atlas)
assert(loadfile("Core/AttemptStages.lua"))("PawAtlas", atlas)
loadJournal()
assert(#atlas.huntEntries() == 0 and not MountAtlasAccountDB, "reading before login cannot replace account data")
assert(atlas.huntLimit() == 500 and not atlas.setHuntLimit(100) and not atlas.clearHuntJournal() and not MountAtlasAccountDB)
MountAtlasAccountDB = { settings = { chatMessages = false } }
atlas.initializeTracking()
atlas.initializeAttemptStages()
local function spawn(id, serial) return "Creature-0-1-2-3-" .. id .. "-0000" .. serial end
local function entries() return atlas.huntEntries() end
local function kill(attacker, id, serial)
    units.target = spawn(id, serial)
    fire("PARTY_KILL", attacker, units.target)
end

kill("Player-stranger", 32491, 1)
fire("UNIT_DIED", units.target)
kill(secret, 32491, 2)
fire("PARTY_KILL", units.player, secret)
inside = true
kill(units.player, 32491, 3)
inside = false
kill(units.player, 99999, 4)
kill(units.player, 50409, 5)
assert(#entries() == 0 and refreshes == 0, "nearby, secret, unrelated and instanced deaths are not hunt kills")
kill(units.player, 32491, 6)
kill(units.party1, 32491, 6)
fire("UNIT_DIED", units.target)
local first = entries()[1]
assert(#entries() == 1 and refreshes == 1 and first.at == now and first.guid == units.player)
assert(first.warMode == false and first.chromie == true and not first.manual, "the active modes belong to the event")
assert(not atlas.removeManualHuntEntry(first), "an automatic kill cannot be removed as a correction")
assert(MountAtlasDB.kills.rare == 1)
local lock = MountAtlasDB.lastAttempts["npc:32491:daily"]
assert(lock == now + 3600)
kill(units.party1, 32491, 7)
denied = true
kill(units.pet, 32491, 8)
kill(units.partypet1, 32491, 9)
denied = false
assert(#entries() == 4 and MountAtlasDB.kills.rare == 1 and MountAtlasDB.lastAttempts["npc:32491:daily"] == lock,
    "separate same-minute kills survive tap and daily restrictions without changing attempts")
kill(units.player, 32630, 1)
kill(units.player, 3868, 1)
assert(#entries() == 5 and entries()[1].id == 32630, "Vyragosa needs no loot route, an ordinary bat is not a hunt")
map = 207
kill(units.player, 3868, 2)
assert(#entries() == 6 and entries()[1].id == 3868)

units.pettarget, threat = spawn(32491, 10), 0
fire("UNIT_TARGET", "pet")
fire("UNIT_DIED", units.pettarget)
fire("PARTY_KILL", "Player-stranger", units.pettarget)
table.remove(timers)()
assert(#entries() == 6, "a foreign killer vetoes the pending pet death")
units.pettarget = spawn(32491, 11)
fire("UNIT_TARGET", "pet")
fire("UNIT_DIED", units.pettarget)
fire("UNIT_DIED", units.pettarget)
table.remove(timers)()
assert(#entries() == 7 and #timers == 0, "one confirmed pet kill")

units.target, map = spawn(50409, 1), 249
fire("PLAYER_TARGET_CHANGED")
assert(#entries() == 7, "the figurine requires a mouseover")
for _, id in ipairs({ 50409, 50410 }) do
    units.mouseover = spawn(id, 1)
    fire("UPDATE_MOUSEOVER_UNIT")
    fire("UPDATE_MOUSEOVER_UNIT")
end
assert(#entries() == 9 and atlas.rawStageAttempts("mount:400") == 2, "one find per figurine without extra attempts")
units.mouseover = spawn(239828, 1)
fire("UPDATE_MOUSEOVER_UNIT")
units.mouseover = secret
fire("UPDATE_MOUSEOVER_UNIT")
units.target, units.npc = spawn(65090, 1), spawn(148790, 1)
dead = true
fire("PLAYER_TARGET_CHANGED")
dead = secret
fire("PLAYER_TARGET_CHANGED")
local checkDead = UnitIsDead
UnitIsDead = nil
fire("PLAYER_TARGET_CHANGED")
UnitIsDead = checkDead
dead = false
assert(#entries() == 9, "a corpse or unknown life state cannot confirm a live special target")
fire("PLAYER_TARGET_CHANGED")
fire("GOSSIP_SHOW")
units.mouseover = units.target
fire("UPDATE_MOUSEOVER_UNIT")
assert(#entries() == 11 and entries()[1].id == 148790, "found targets use exact unit IDs and ignore manual-only sources")
loadJournal()
units.player = "Player-1-B"
fire("UPDATE_MOUSEOVER_UNIT")
kill(units.player, 32491, 6)
assert(#entries() == 11 and entries()[1].guid == "Player-1-A", "spawn identity survives a reload and character change")

local function rejected(reason, ...)
    local entry, errorCode = atlas.addHuntEntry(...)
    assert(not entry and errorCode == reason, "expected " .. reason)
end
rejected("target", 99999, now)
rejected("time", 32491, now + 1)
rejected("time", 32491, 0 / 0)
rejected("modes", 32491, now, "yes", true)
rejected("duplicate", 32491, now, false, true)
local manual = assert(atlas.addHuntEntry(239828, now - 120, true, false))
assert(manual.manual and manual.guid == units.player and not manual.spawn and entries()[12] == manual)
units.player = "Player-1-A"
loadJournal()
manual = entries()[12]
assert(manual.manual and manual.guid == "Player-1-B" and not manual.spawn, "a manual entry keeps its original author")
rejected("duplicate", 239828, now - 110, true, false)
assert(atlas.removeManualHuntEntry(manual) and not atlas.removeManualHuntEntry(manual) and #entries() == 11)
units.player = secret
local anonymous = assert(atlas.addHuntEntry(32491, now - 60))
units.player = "Player-1-B"
assert(anonymous.guid == nil and atlas.removeManualHuntEntry(anonymous), "a hidden player GUID is never saved")
assert(MountAtlasDB.kills.rare == 1 and MountAtlasDB.lastAttempts["npc:32491:daily"] == lock
    and atlas.rawStageAttempts("mount:400") == 2, "manual journal edits leave attempts and loot locks untouched")

units.pettarget = spawn(32630, 2)
fire("UNIT_TARGET", "pet")
fire("UNIT_DIED", units.pettarget)
table.remove(timers)()
assert(#entries() == 12 and entries()[1].id == 32630 and not MountAtlasDB.lastLoot[units.pettarget],
    "a confirmed Vyragosa pet kill has no attempt or loot route")
now = now + 3601
units.pettarget = spawn(32491, 12)
fire("UNIT_TARGET", "pet")
fire("UNIT_DIED", units.pettarget)
atlas.clearAttemptStatistics()
assert(#entries() == 12 and entries()[1].id == 32630, "clearing attempts preserves the journal")
table.remove(timers)()
assert(#entries() == 13 and entries()[1].spawn == units.pettarget and not MountAtlasDB.kills.rare,
    "clearing pending attempts preserves the pet kill without repopulating its counter")

local loot
function GetNumLootItems() return 1 end
function GetLootSourceInfo() return loot, 1 end
function IsFishingLoot() return false end
local function openLoot()
    fire("LOOT_READY", true)
    fire("LOOT_OPENED", true, false)
    fire("LOOT_CLOSED")
end
local function finishTimers()
    while #timers > 0 do table.remove(timers, 1)() end
end
units.target, units.mouseover, units.pettarget = nil, nil, nil
loot = spawn(32491, 13)
fire("UNIT_DIED", loot)
assert(#entries() == 13, "death alone cannot establish participation")
openLoot()
finishTimers()
assert(#entries() == 14 and entries()[1].spawn == loot and MountAtlasDB.kills.rare == 1,
    "a matching personal loot source confirms the recent death without a unit token")
kill(units.player, 32491, 13)
openLoot()
assert(#entries() == 14 and MountAtlasDB.kills.rare == 1, "late kill and reopened loot cannot duplicate journal or attempts")
units.target, dead = spawn(32630, 3), true
loot = units.target
openLoot()
finishTimers()
assert(#entries() == 15 and entries()[1].spawn == loot, "personal loot from an identified corpse needs no prior death event")
loot = spawn(32630, 4)
openLoot()
units.target, dead = loot, false
openLoot()
dead = true
fire("LOOT_OPENED", false, true)
fire("LOOT_CLOSED")
inside = true
openLoot()
inside = false
fire("PARTY_KILL", "Player-stranger", loot)
openLoot()
assert(#entries() == 15, "other corpses, pickpockets, items, instances and rejected kills cannot create hunt entries")

units.target = nil
loot = spawn(32491, 14)
fire("PARTY_KILL", secret, loot)
fire("UNIT_DIED", loot)
assert(#entries() == 15, "a hidden attacker alone is insufficient")
openLoot()
assert(#entries() == 16 and entries()[1].spawn == loot, "personal loot resolves a hidden attacker")
loot = spawn(32630, 5)
openLoot()
assert(#entries() == 16, "a loot source without a known death waits for confirmation")
fire("UNIT_DIED", loot)
fire("PARTY_KILL", nil, loot)
finishTimers()
assert(#entries() == 17 and entries()[1].spawn == loot, "loot before death confirms a hunt-only target once")
loot = spawn(32630, 6)
openLoot()
now = now + 3
fire("UNIT_DIED", loot)
units.target, dead = spawn(32630, 7), false
loot = units.target
openLoot()
fire("UNIT_DIED", loot)
assert(#entries() == 17, "stale loot and pickpockets cannot confirm later deaths")

units.target, units.partypet1 = nil, secret
loot = spawn(32630, 9)
fire("PARTY_KILL", "Player-stranger", loot)
openLoot()
assert(#entries() == 17, "a hidden pet cannot obscure a known foreign player")
units.party1, units.partypet1 = secret, "Pet-2"
loot = spawn(32630, 8)
fire("PARTY_KILL", "Player-1-C", loot)
assert(#entries() == 17, "a hidden party member cannot grant kill credit")
units.party1 = "Player-1-C"
openLoot()
assert(#entries() == 18 and entries()[1].spawn == loot, "personal loot resolves a restricted roster")

for _, lootFirst in ipairs({ true, false }) do
    loot = spawn(32630, lootFirst and 10 or 11)
    if lootFirst then openLoot() end
    fire("UNIT_DIED", loot)
    if not lootFirst then openLoot() end
    fire("PARTY_KILL", "Player-stranger", loot)
    finishTimers()
    assert(#entries() == 18, "a late foreign kill vetoes loot and death in either order")
end
loot = spawn(32630, 12)
fire("UNIT_DIED", loot)
openLoot()
fire("PLAYER_LOGOUT")
assert(#entries() == 19 and entries()[1].spawn == loot, "reload must preserve a pending loot confirmation")
finishTimers()
assert(#entries() == 19, "logout and timer cannot double count the same spawn")

local recent = entries()[1]
local saved = { true, "broken", { id = 32491, at = "today" }, { id = 32491, at = now, manual = true, warMode = 0 },
    { id = 32491, at = now + 1, manual = true }, { id = 32491, at = now, spawn = spawn(32630, 5) }, recent, recent }
for i = 1, 510 do saved[1000 - i] = { id = 32491, at = now - i * 60, manual = true } end
MountAtlasAccountDB.huntJournal = saved
local clock = now
now = 0
assert(#entries() == 0 and MountAtlasAccountDB.huntJournal == saved, "an unavailable server clock cannot erase saved history")
assert(not atlas.setHuntLimit(100) and not atlas.clearHuntJournal() and MountAtlasAccountDB.huntJournal == saved)
now = clock
assert(#entries() == 500 and entries()[1].spawn == recent.spawn and entries()[500].at == now - 499 * 60,
    "invalid, duplicate, sparse and unsorted saved data is normalized to the 500 newest")
assert(entries()[2].manual and entries()[2].guid == nil, "legacy entries cannot inherit the current character")
rejected("limit", 3868, now - 1000 * 60)
now = now + 60
local latest = assert(atlas.addHuntEntry(3868, now))
assert(#entries() == 500 and entries()[1] == latest and entries()[500].at == now - 499 * 60)
do
    local oldDate, oldTime, oldCalendar = date, time, C_DateAndTime
    date, time = os.date, os.time
    local ui = {}
    local addon = { ui = ui }
    assert(loadfile("UI/HuntJournal.lua"))("PawAtlas", addon)
    assert(loadfile("UI/HuntEntry.lua"))("PawAtlas", addon)
    now = 1767225600 - 3600 + 5 * 60 + 37 -- 1 Jan 2026 00:05:37 at UTC+1
    C_DateAndTime = { GetServerTimeLocal = function() return now + 3600 - now % 60 end }
    ui.setHuntRealmTime(true)
    assert(ui.huntDate("%d.%m.%Y %H:%M", now) == "01.01.2026 00:05")
    local previous = assert(ui.huntEventTime("yesterday", "23:55", now))
    assert(now - previous == 637 and ui.huntDate("%d.%m.%Y", previous) == "31.12.2025")
    assert(ui.huntEventTime("today", "23:55", now, previous) == previous,
        "midnight must not shift a selected date to the next day")
    assert(ui.huntEventTime(nil, "23:55", now + 86400, previous) == previous,
        "a selected date older than yesterday stays pinned")
    assert(ui.huntEventTime("today", "0005", now) == now - 37)
    assert(select(2, ui.huntEventTime("today", "00:06", now)) == "HUNT_ENTRY_FUTURE")
    assert(ui.huntEventTime("now", "", now) == now)
    C_DateAndTime.GetServerTimeLocal = function() return now - 8 * 3600 end
    ui.setHuntRealmTime(true)
    assert(ui.huntDate("%H:%M", previous) == "14:55" and ui.huntEventTime("today", "1455", now) == previous)
    ui.setHuntRealmTime(false)
    assert(ui.huntEventTime("yesterday", date("%H:%M", previous), now + 2 * 86400, previous) == previous)
    assert(ui.huntDate("%H:%M", previous) == date("%H:%M", previous) and latest.at == entries()[1].at)
    date, time, C_DateAndTime = oldDate, oldTime, oldCalendar
end
do
    local account = MountAtlasAccountDB
    assert(atlas.huntLimit() == 500 and not atlas.setHuntLimit(0) and not atlas.setHuntLimit(2001))
    account.settings.huntLimit = "100"
    assert(atlas.huntLimit() == 500 and #entries() == 500)
    assert(atlas.setHuntLimit(1000) and #entries() == 500)
    assert(atlas.setHuntLimit(2000))
    local history = {}
    for i = 1, 2001 do
        history[i] = { id=32491, at=now-i, spawn=spawn(32491,i) }
    end
    account.huntJournal = history
    loadJournal()
    assert(#entries() == 2000 and entries()[2000].spawn == history[2000].spawn)
    assert(atlas.addHuntEntry(3868, now) and #entries() == 2000 and entries()[2000].at == now-1999)
    assert(atlas.setHuntLimit(250) and #entries() == 250 and entries()[250].at == now-249)
    assert(not atlas.recordHuntTarget(targets[32491], history[249].spawn), "retained spawns stay indexed")
    assert(atlas.recordHuntTarget(targets[32491], history[250].spawn), "trimmed spawns leave the index")
    assert(atlas.setHuntLimit(100) and #entries() == 100)
    rejected("limit", 3868, now - 300)
    loadJournal()
    assert(atlas.huntLimit() == 100 and #entries() == 100 and entries()[2].manual)
    local stats = { [265] = 18 }
    account.acquisitionAttempts = stats
    local before = refreshes
    assert(atlas.clearHuntJournal() and #entries() == 0 and not atlas.clearHuntJournal())
    assert(refreshes == before + 1 and account.acquisitionAttempts == stats and stats[265] == 18)
    assert(atlas.recordHuntTarget(targets[32491], history[250].spawn), "clearing also resets spawn tracking")
    loadJournal()
    assert(atlas.huntLimit() == 100 and #entries() == 1 and account.settings.chatMessages == false)
end
do
    local env = setmetatable({ StaticPopupDialogs = {}, CLOSE = "Close" }, { __index = _G })
    atlas.ui = {}
    dofile("tools/test_locale_fixture.lua")(atlas)
    setfenv(assert(loadfile("UI/Settings.lua")), env)("PawAtlas", atlas)
    local prompts, resets, body, accept = 0, 0
    local function ask(_, text, _, action)
        prompts, body, accept = prompts + 1, text, action
    end
    local function reset() resets = resets + 1 end
    local change = atlas.ui.confirmHuntStorage
    change(ask, nil, reset)
    assert(prompts == 1 and body:find("500") and atlas.huntLimit() == 100 and resets == 0)
    accept()
    assert(prompts == 1 and resets == 1 and atlas.huntLimit() == 500 and #entries() == 1)
    assert(atlas.setHuntLimit(1000))
    for i = 1, 999 do assert(atlas.recordHuntTarget(targets[32491], spawn(32491, 3000 + i))) end
    change(ask, nil, reset)
    assert(prompts == 2 and body:find(atlas.L("SETTINGS_HUNT_TRIM_CONFIRM", 500), 1, true))
    assert(atlas.addHuntEntry(3868, now) and #entries() == 1000)
    accept()
    assert(prompts == 3 and resets == 1 and #entries() == 1000, "a different tail needs an updated warning")
    local newest, last = entries()[1], entries()[500]
    accept()
    assert(prompts == 3 and resets == 2 and atlas.huntLimit() == 500 and #entries() == 500)
    assert(entries()[1] == newest and entries()[500] == last and MountAtlasAccountDB.acquisitionAttempts[265] == 18)
    change(ask, 250)
    assert(prompts == 4 and #entries() == 500)
    accept()
    assert(#entries() == 250 and atlas.huntLimit() == 250)
    change(ask, nil)
    assert(prompts == 5 and #entries() == 250)
    accept()
    assert(#entries() == 0 and atlas.huntLimit() == 250 and resets == 2)
    assert(atlas.setHuntLimit(1000))
    loadJournal()
    local clock = GetServerTime
    GetServerTime = function() return 0 end
    change(ask, nil, reset)
    accept()
    assert(resets == 2 and atlas.huntLimit() == 1000, "an unreadable journal cannot partially reset the section")
    local unavailable = entries()
    GetServerTime = clock
    assert(not atlas.setHuntLimit(500, unavailable), "a newly loaded journal needs a fresh review before trimming")
end
print("Hunt journal tests passed")
