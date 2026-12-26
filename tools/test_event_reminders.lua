-- Run from PawAtlas: lua5.1 tools/test_event_reminders.lua
assert(_VERSION == "Lua 5.1")
local atlas={addTranslations=function() end,getLocale=function() return "ruRU" end,
    L=function(value,...) return value:format(...) end}
dofile("tools/test_locale_fixture.lua")(atlas)
assert(loadfile("Data/JournalData.lua"))("PawAtlas",atlas)
-- One reward can be available in independent events as well as calendar aliases.
local separateHoliday = 900001
atlas.eventReminderHolidays[separateHoliday] = { name = "A separate event", englishName = "A separate event" }
table.insert(atlas.eventReminderSources[352].holidays, separateHoliday)
local callback,timers,messages,requests,loaded,collected={},{},{},{},{},{}
local entryTimers, retryTimers = {}, {}
local opens,offset,readyRows=0,nil,true
function GetCVarBool(name)
    assert(name == "calendarShowHolidays" or name == "calendarShowWeeklyHolidays")
    return true
end
local function date(day,hour) return {year=2026,month=11,monthDay=day,hour=hour or 0,minute=0} end
local start,finish=date(1),date(2)
local today, calendarRows = date(1,12), { { id=372, name="Test holiday" } }
local function calendarInfo(index)
    local row = calendarRows[index]
    return { eventID=row.id, calendarType="HOLIDAY", title=row.name, name=row.name,
        startTime=row.start or start, endTime=row.finish or finish }
end
local function flush()
    local limit=50
    while #timers>0 and limit>0 do table.remove(timers,1)();limit=limit-1 end
    assert(limit>0,"reminders cannot schedule an endless retry loop")
end
function CreateFrame() return {RegisterEvent=function() end,SetScript=function(_,_,fn) callback=fn end} end
C_Timer={After=function(delay,fn)
    if delay == 0 then timers[#timers+1] = fn
    elseif delay == 15 then
        entryTimers[#entryTimers+1] = fn
    else
        retryTimers[#retryTimers+1] = { delay = delay, run = fn }
    end
end}
local function finishEntryDelay()
    local pending = entryTimers
    entryTimers = {}
    for _, timer in ipairs(pending) do timer() end
    flush()
end
C_DateAndTime={GetCurrentCalendarTime=function() return today end}
C_Calendar={OpenCalendar=function() opens=opens+1 end,
    GetMonthInfo=function() return {year=2026,month=10} end,
    GetNumDayEvents=function(month,day) offset=month;assert(day==today.monthDay);return #calendarRows end,
    GetDayEvent=function(_,_,index) if readyRows then return calendarInfo(index) end end,
    GetHolidayInfo=function(_,_,index) return calendarInfo(index) end,
    SetMonth=function() error("must not change visible calendar month") end,
    SetAbsMonth=function() error("must not change visible calendar month") end}
local byItem, rewardRules = {}, {}
for _, rules in ipairs({ atlas.eventReminderSources, atlas.timewalkingRewards, atlas.turbulentTimeways.rewards }) do
    for id,rule in pairs(rules) do
        if rule.item then byItem[rule.item]=id end
        collected[id], rewardRules[id] = true, rule
    end
end
collected[202]=false
C_MountJournal={GetMountInfoByID=function(id)
    local rule=rewardRules[id]
    return rule.name,rule.spell,123,nil,nil,nil,nil,nil,nil,nil,collected[id]
end,GetMountFromItem=function(item)
    if item==33977 and not loaded[item] then return end
    return byItem[item]
end}
C_Item={GetItemInfo=function(item) if loaded[item] then return "Reward","|Hitem:"..item..":0|h[Reward]|h" end end,
    RequestLoadItemDataByID=function(item) requests[item]=(requests[item] or 0)+1 end}
DEFAULT_CHAT_FRAME={AddMessage=function(_,text) messages[#messages+1]=text end}
MountAtlasAccountDB={settings={}}
assert(loadfile("Core/EventReminders.lua"))("PawAtlas",atlas)
local holidays, bosses = 0, 0
local configuredHolidays=0
for _, rule in pairs(rewardRules) do if not rule.worldQuest then configuredHolidays=configuredHolidays+1 end end
for _, reward in ipairs(atlas.eventReminderRewards()) do
    if reward.worldQuest then
        assert(reward.mount == 1250 and reward.worldQuest == 52196, "Mollie uses Kraulok's active world quest")
        bosses = bosses + 1
    else holidays = holidays + 1 end
end
assert(not atlas.eventRemindersEnabled() and holidays==configuredHolidays and bosses==1,"event settings expose all configured rewards")
local function group(key)
    for _, event in ipairs(atlas.eventReminderEvents()) do
        if event.key == key then return event end
    end
    error("missing group " .. key)
end
local anniversaryRewards = group("holiday:1808").rewards
assert(#anniversaryRewards == 8 and group("worldQuest:52196").icon == 2176723,
    "anniversary rewards and Kraulok artwork are exposed in settings")
do
    local alternative = { npc = 167749, map = 71 }
    local event = { spell = 61465, npc = 227257, map = 71, alternatives = { alternative } }
    local ordinary = { id = 286, spell = event.spell }
    local selected = { id = 286, spell = event.spell, planRoute = "anniversary" }
    local previousRoutes = atlas.anniversaryRoutes
    atlas.anniversaryRoutes = { [286] = event }
    assert(not atlas.eventSourceForMount(ordinary) and atlas.eventSourceForMount(selected) == event)
    assert(atlas.eventPointSource(selected, {npc = 167749, map = 71}) == alternative)
    assert(not atlas.eventPointSource(ordinary, {npc = 167749, map = 71}))
    assert(not atlas.eventSourceForMount({ id = 286, spell = 1, planRoute = "anniversary" }))
    local mollie = atlas.eventSourceForMount({ id = 1250, spell = 298367 })
    assert(mollie.npc == 138794 and mollie.map == 864)
    local oldCreatureName, oldDisplayName = atlas.eventCreatureName, atlas.displayName
    atlas.mapName = function(id) assert(id == 864); return "client zone" end
    atlas.eventCreatureName = function(id) assert(id == 138794); return "client boss" end
    atlas.displayName = function(text) return text:gsub("^%l", string.upper) end
    assert(atlas.eventSourcePlace(mollie, atlas.displayName) == "client zone")
    assert(group("worldQuest:52196").name == "client boss")
    assert(atlas.eventSourceBoss({ boss = "fallback boss" }, atlas.displayName) == "Fallback boss")
    atlas.eventCreatureName, atlas.displayName = oldCreatureName, oldDisplayName
    atlas.mapName, atlas.anniversaryRoutes = nil, previousRoutes
end
local coldflameReward
for _, reward in ipairs(anniversaryRewards) do
    if reward.mount == 2261 then coldflameReward = reward; break end
end
local coldflameRule = atlas.eventReminderSources[2261]
assert(coldflameReward and coldflameReward.name == "Ураган холодного пламени"
    and coldflameRule.item == 228760 and coldflameRule.englishName == "Coldflame Tempest" and not coldflameRule.worldQuest,
    "Coldflame Tempest belongs to the anniversary group")
atlas.setEventReminderMuted("mount:202",true)
assert(group("holiday:372").mixed and not group("holiday:335").mixed,
    "saved per-mount mute settings appear as a mixed state only in their own groups")
atlas.setEventReminderGroupMuted("holiday:372",true)
assert(group("holiday:372").muted and not group("holiday:335").muted,
    "muting one holiday leaves other holidays enabled")
atlas.setEventReminderGroupMuted("holiday:372",false)
assert(not group("holiday:372").muted and not group("holiday:372").mixed,
    "explicit group enable overrides the saved legacy mute")
MountAtlasAccountDB.settings.eventReminderMuted = nil
callback(nil,"PLAYER_ENTERING_WORLD");finishEntryDelay()
assert(opens==1 and #messages==0,"disabled reminders still request the calendar without sending chat")
atlas.setEventRemindersEnabled(true);flush()
assert(opens==1 and #messages==0,"pending calendar does not produce a fake active event")
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(offset==1 and requests[33977]==1 and #messages==0,"current date uses offset from selected month and queues exact item")
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(requests[33977]==1,"duplicate calendar updates coalesce pending item requests")
atlas.setEventRemindersEnabled(false)
loaded[33977]=true
callback(nil,"ITEM_DATA_LOAD_RESULT",33977,true);flush()
assert(#messages==0,"late item response cannot deliver after disabling reminders")
atlas.setEventRemindersEnabled(true)
callback(nil,"PLAYER_ENTERING_WORLD")
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==0,"calendar readiness cannot bypass the entry delay")
callback(nil,"LOADING_SCREEN_ENABLED");finishEntryDelay()
assert(#messages==0,"a timer from before the next loading screen cannot deliver")
callback(nil,"LOADING_SCREEN_DISABLED")
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==0,"the new delay begins after the loading screen closes")
finishEntryDelay()
assert(#messages==1 and messages[1]:find("PawAtlas:",1,true) and messages[1]:find("Test holiday",1,true),"re-enable sends once after real data and link are loaded")
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
atlas.setEventRemindersEnabled(false);atlas.setEventRemindersEnabled(true)
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==1,"same occurrence is not repeated on refresh or disable/re-enable")
collected[226]=false
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(requests[37828]==1,"second exact reward waits for its item link")
byItem[37828],loaded[37828]=202,true
callback(nil,"ITEM_DATA_LOAD_RESULT",37828,true);flush()
assert(#messages==1 and requests[37828]==1,"a different positive mount ID blocks the loaded item with no retry")
byItem[37828],collected[226]=226,true
callback(nil,"MOUNT_JOURNAL_SEARCH_UPDATED");flush()
assert(#messages==1,"late item response rechecks the collected state")
collected[226]=false
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==2,"suppressed delivery does not prematurely consume occurrence deduplication")
atlas.setEventReminderMuted("mount:202",true)
start,finish,today=date(8),date(9),date(8,12)
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==3,"muted reward stays silent for a new occurrence while another reward can remind")
atlas.setEventReminderMuted("mount:202",false);flush()
assert(#messages==4,"unmuting can deliver an occurrence that was never shown")
readyRows=false;start,finish,today=date(15),date(16),date(15,12)
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==4,"partially loaded calendar cannot manufacture an event")
local worldQuestActive
C_TaskQuest = { IsActive = function(id)
    assert(id == 52196, "the weekly loot lockout is not the active world quest")
    return worldQuestActive
end }
collected[1250], loaded[174842] = false, true
atlas.setEventRemindersEnabled(false)
atlas.setEventRemindersEnabled(true)
callback(nil,"QUEST_LOG_UPDATE");flush()
assert(#messages==4,"unknown world quest activity does not send a reminder")
worldQuestActive = true
atlas.setEventReminderMuted("mount:1250",true);flush()
assert(#messages==4,"muted world boss reward stays silent")
local bossName
atlas.eventCreatureName = function(npc)
    assert(npc == 138794)
    return bossName, bossName == nil
end
atlas.setEventReminderMuted("mount:1250",false);flush()
assert(#messages==4,"pending creature data delays this boss notification")
bossName = "Имя босса из клиента"
atlas.eventSourceNamesReady();flush()
assert(#messages==5 and messages[5]:find(bossName,1,true) and group("worldQuest:52196").name == bossName,
    "settings and delivered reminders use the same localized creature name")
atlas.eventCreatureName = nil
callback(nil,"QUEST_LOG_UPDATE");flush()
assert(#messages==5,"world quest updates do not repeat the announcement")

readyRows=true
calendarRows = {
    { id=335, name="Love is in the Air" },
    { id=423, name="Love is in the Air", start=date(15,1) },
    { id=separateHoliday, name="A separate event" },
}
collected[352],loaded[50250]=false,true
atlas.setEventReminderGroupMuted("holiday:335",true)
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==6 and messages[6]:find("A separate event",1,true),
    "muting one event does not mute another event that shares its reward and dates")
atlas.setEventReminderGroupMuted("holiday:335",false);flush()
assert(#messages==7 and messages[7]:find("Love is in the Air",1,true),
    "alias rows are one occurrence even when their start times differ")
table.remove(calendarRows,1)
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==7,"an overlapping alias alone cannot repeat the announcement")

calendarRows = { { id=1587, name="Regional anniversary" } }
local faction="Alliance"
function UnitFactionGroup() return faction end
collected[286],collected[287],loaded[43959],loaded[44083]=false,false,true,true
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==8 and messages[8]:find("|Hitem:43959:",1,true),
    "an Alliance character only receives the Alliance version of the mount")
table.insert(calendarRows, { id=1808, name="WoW's 22nd Anniversary" })
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==8 and atlas.anniversaryActive(), "regional and numbered anniversaries announce one occurrence")
faction="Horde"
callback(nil,"CALENDAR_UPDATE_EVENT_LIST");flush()
assert(#messages==9 and messages[9]:find("|Hitem:44083:",1,true),
    "the Horde version is eventually announced to an eligible character")
collected[2261], loaded[228760] = false, true
calendarRows = {}
callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
assert(#messages == 9, "Coldflame Tempest stays silent outside the anniversary")
calendarRows = { { id = 1808, name = "WoW's 22nd Anniversary" } }
callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
assert(#messages == 10 and messages[10]:find("|Hitem:228760:", 1, true),
    "the anniversary announces the uncollected achievement reward")
faction = "Alliance"
callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
assert(#messages == 10, "the same occurrence does not announce the reward twice")
print("PawAtlas event reminders passed: opt-in, async cancellation, group settings, holiday aliases and faction gates")

local function coldReward(id)
    for mountID in pairs(collected) do collected[mountID] = mountID ~= id end
    local item = atlas.eventReminderSources[id].item
    loaded[item], requests[item] = nil, 0
    start, finish, today = date(1), date(2), date(1,12)
    calendarRows, worldQuestActive = { { id=372, name="Test holiday" } }, id == 1250
    timers, entryTimers, retryTimers, messages = {}, {}, {}, {}
    MountAtlasAccountDB = { settings = { eventRemindersEnabled = true } }
    assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
    callback(nil, "PLAYER_ENTERING_WORLD")
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST")
    finishEntryDelay()
    assert(requests[item] == 1 and #messages == 0, "one initial request for the eligible reward")
    return item
end
local function result(item, success)
    callback(nil, "ITEM_DATA_LOAD_RESULT", item, success)
    flush()
end
local function retryAfter(delay)
    assert(#retryTimers == 1 and retryTimers[1].delay == delay, "one retry timer at " .. delay .. " seconds")
    table.remove(retryTimers, 1).run()
    flush()
end
local item = coldReward(202)
result(item, false)
result(item, false)
callback(nil, "CALENDAR_UPDATE_EVENT_LIST")
callback(nil, "QUEST_LOG_UPDATE")
flush()
assert(requests[item] == 1, "duplicate failures and refreshes cannot bypass backoff")
retryAfter(2)
assert(requests[item] == 2)
loaded[item] = true
result(item, true)
result(item, true)
assert(#messages == 1 and #retryTimers == 0, "recovered item sends once")

item = coldReward(202)
result(item, true) -- The mount mapping is still cold.
result(item, true)
retryAfter(2)
assert(requests[item] == 2 and #retryTimers == 0, "an early success waits for backoff without duplicate timers")
loaded[item] = true
result(item, true)
assert(#messages == 1, "the notification uses the resolved mount mapping")

item = coldReward(226)
C_Item.IsItemDataCachedByID = function(id) return loaded[id] == true end
for attempt, delay in ipairs({2, 5, 10}) do
    result(item, false)
    retryAfter(delay)
    assert(requests[item] == attempt + 1)
end
result(item, false)
callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
assert(requests[item] == 4 and #retryTimers == 0 and #messages == 0, "limited to three retries per active reward")
calendarRows = {}; callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
calendarRows = { { id=372, name="Next holiday" } }
start, finish, today = date(8), date(9), date(8,12)
callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
assert(requests[item] == 5, "a later holiday has a fresh retry budget")
result(item, false)
loaded[item] = true
result(item, true)
retryAfter(2)
assert(requests[item] == 5 and #messages == 1, "another load during backoff resolves without an extra request")

for _, cancel in ipairs({
    function() today = finish end,
    function() collected[202] = true end,
    function() atlas.setEventRemindersEnabled(false) end,
    function() atlas.setEventReminderGroupMuted("holiday:372", true) end,
    function() atlas.setEventReminderMuted("mount:202", true) end,
}) do
    item = coldReward(202)
    result(item, false)
    cancel()
    retryAfter(2)
    loaded[item] = true
    result(item, true)
    assert(requests[item] == 1 and #messages == 0, "ineligible rewards cancel retries and ignore late results")
end
item = coldReward(1250)
result(item, false)
worldQuestActive = false
retryAfter(2)
assert(requests[item] == 1 and #messages == 0, "a finished world quest cannot retry")
print("PawAtlas reminder retries passed: recovery, backoff, limit, late responses, cancellation and new events")

do
    local function moment(day, hour, minute, year)
        return { year = year or 2026, month = 11, monthDay = day, hour = hour, minute = minute or 0 }
    end
    local timestamp, resetIn, timer, reads = 42, 7200, nil, 0
    function GetServerTime() return timestamp end
    C_DateAndTime.GetSecondsUntilDailyReset = function() return resetIn end
    C_Timer.NewTimer = function(delay, fn)
        timer = { delay = delay, run = fn, Cancel = function(self) self.cancelled = true end }
        return timer
    end
    local dayEvents = C_Calendar.GetNumDayEvents
    C_Calendar.GetNumDayEvents = function(...)
        reads = reads + 1
        return dayEvents(...)
    end
    local expiry, refreshes, resetRefreshes = {}, 0, 0
    local baselineRefreshes = 0
    atlas.refreshAnniversaryAttemptBaseline = function()
        assert(atlas.anniversaryActive() == true, "only a confirmed active anniversary refreshes the attempt baseline")
        baselineRefreshes = baselineRefreshes + 1
    end
    atlas.expireAnniversaryTargets = function()
        local active, year = atlas.anniversaryActive()
        assert(active ~= nil, "uncertain calendar states never retire targets")
        expiry[#expiry + 1] = { active = active, year = year }
    end
    atlas.queueAttemptRefresh = function(capture)
        refreshes = refreshes + 1
        if capture then resetRefreshes = resetRefreshes + 1 end
    end
    local function boundary(delay, newTime, seconds)
        local due = assert(timer)
        assert(not due.cancelled and due.delay == delay, "a calendar transition uses its actual remaining time")
        today, timestamp = newTime, seconds
        due.run()
        flush()
    end
    local sha = { id = 473, spell = atlas.eventReminderSources[473].spell }
    local coldflame = { id = 2261, spell = 463133 }
    local grumpus = { id = 769, spell = atlas.eventReminderSources[769].spell }
    local winterStart, winterFinish = moment(30,10,30), moment(30,10,45)
    local anniversaryStart, anniversaryFinish = moment(30,10), moment(30,12)
    today, messages, worldQuestActive = moment(30,9,59), {}, false
    calendarRows = {
        { id = 590, name = "Calendar anniversary", start = anniversaryStart, finish = anniversaryFinish },
        { id = 141, name = "Calendar Winter Veil", start = winterStart, finish = winterFinish },
    }
    MountAtlasAccountDB = { settings = { eventRemindersEnabled = false, eventReminderMuted = { ["holiday:1808"] = true } } }
    assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
    callback(nil, "PLAYER_ENTERING_WORLD")
    finishEntryDelay()
    assert(atlas.anniversaryActive() == nil and #expiry == 0 and reads == 0, "login waits for readable calendar data")
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST")
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST")
    flush()
    assert(reads == 1 and atlas.anniversaryActive() == false and #expiry == 1 and not expiry[1].active,
        "coalesced confirmed off-season scan retires prior targets")
    assert(atlas.activeMountHoliday(sha) == nil and atlas.activeMountHoliday(grumpus) == nil)
    assert(atlas.activeMountHoliday(coldflame) == nil, "Coldflame Tempest clock waits for the anniversary")
    boundary(18, anniversaryStart, 60)
    local active, year = atlas.anniversaryActive()
    assert(active == true and year == 2026 and expiry[2].year == 2026, "an alias starts the same annual occurrence")
    assert(baselineRefreshes == 1, "the active route captures the attempt baseline at its start")
    assert(atlas.activeMountHoliday(sha) == "Calendar anniversary" and #messages == 0,
        "the calendar caption is independent of reminders and mutes")
    assert(atlas.activeMountHoliday(coldflame) == "Calendar anniversary" and not atlas.mountCalendarSources[coldflame.id],
        "the anniversary reward itself backs the achievement clock")
    assert(atlas.activeMountHoliday({ id = coldflame.id, spell = 1 }) == nil, "the achievement mount requires its exact spell")
    assert(atlas.activeMountHoliday({ id = sha.id, spell = sha.spell + 1 }) == nil, "spells must match")
    local priorRefreshes = refreshes
    boundary(1800, winterStart, 1860)
    assert(atlas.activeMountHoliday(grumpus) == "Calendar Winter Veil" and refreshes == priorRefreshes + 1 and #expiry == 2,
        "other holidays update cards at their own start without expiring anniversary plans")
    assert(baselineRefreshes == 1, "an unrelated holiday does not recapture the anniversary baseline")
    priorRefreshes = refreshes
    resetIn = 300
    boundary(900, winterFinish, 2760)
    assert(atlas.activeMountHoliday(grumpus) == nil and refreshes == priorRefreshes + 1 and #expiry == 2,
        "other holidays disappear at their own end")
    local priorResetRefreshes = resetRefreshes
    resetIn = 86400
    boundary(301, moment(30,10,50), 3061)
    assert(resetRefreshes == priorResetRefreshes + 1 and #expiry == 2, "daily reset refreshes the active route")
    assert(baselineRefreshes == 2, "daily reset refreshes the attempt baseline")
    resetIn = 120
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    local oldResetTimer = timer
    assert(oldResetTimer.delay == 121)
    today, timestamp, resetIn = moment(30,10,52), 3181, 86400
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    assert(oldResetTimer.cancelled and resetRefreshes == priorResetRefreshes + 2,
        "a calendar notification at reset time cannot replace the scheduled refresh")
    assert(baselineRefreshes == 3, "a calendar notification at reset time refreshes the baseline too")
    oldResetTimer.run(); flush()
    assert(resetRefreshes == priorResetRefreshes + 2, "a replaced timer cannot refresh again")

    readyRows = false
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    assert(atlas.anniversaryActive() == nil and #expiry == 2, "partially read calendar cannot retire plans")
    readyRows = true
    boundary(2, moment(30,10,52), 3183)
    assert(atlas.anniversaryActive() == true and #expiry == 2, "data recovery keeps the same occurrence")
    boundary(4077, anniversaryFinish, 7260)
    assert(atlas.anniversaryActive() == false and #expiry == 3 and not expiry[3].active,
        "the exact end of the event retires its targets during the session")
    assert(atlas.activeMountHoliday(sha) == nil)
    assert(atlas.activeMountHoliday(coldflame) == nil, "Coldflame Tempest clock disappears when the anniversary ends")

    today = moment(30,11,0,2027)
    calendarRows = { { id = 1808, name = "New anniversary", start = moment(30,10,0,2027), finish = moment(30,12,0,2027) } }
    assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
    callback(nil, "PLAYER_ENTERING_WORLD")
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    assert(expiry[4].active and expiry[4].year == 2027 and atlas.activeMountHoliday(sha) == "New anniversary",
        "login in a later occurrence can retire stale targets from earlier years")
    assert(atlas.activeMountHoliday(coldflame) == "New anniversary", "the clock matches the primary calendar ID too")
    assert(baselineRefreshes == 5, "reading the active anniversary after login initializes its baseline")
    atlas.refreshAnniversaryAttemptBaseline = nil
end
print("PawAtlas calendar passed: disabled reminders, aliases, activity transitions, daily reset and occurrence changes")

do
    local priorCVar, priorSetCVar, priorExpiry = C_CVar, SetCVar, atlas.expireAnniversaryTargets
    local shown, expired = false, 0
    C_CVar = { GetCVarBool = function(name)
        assert(name == "calendarShowHolidays")
        return shown
    end }
    function SetCVar() error("holiday detection cannot change calendar preferences") end
    atlas.expireAnniversaryTargets = function()
        local active = atlas.anniversaryActive()
        if active == false then expired = expired + 1 end
    end
    MountAtlasAccountDB = { settings = { eventRemindersEnabled = false } }
    today, calendarRows = date(30,12), {}
    assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
    callback(nil, "PLAYER_ENTERING_WORLD")
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    assert(atlas.anniversaryActive() == nil and expired == 0, "login with hidden holidays preserves saved targets")

    shown = true
    calendarRows = { { id = 1808, name = "Anniversary", start = date(28), finish = date(30,20) } }
    callback(nil, "CVAR_UPDATE", "calendarShowHolidays"); flush()
    assert(atlas.anniversaryActive() == true and expired == 0, "showing holidays restores detection without relogging")
    shown, calendarRows = false, {}
    callback(nil, "CVAR_UPDATE", "calendarShowHolidays"); flush()
    assert(atlas.anniversaryActive() == nil and expired == 0, "hiding an active holiday cannot claim it ended")

    shown = true
    callback(nil, "CVAR_UPDATE", "CALENDARSHOWHOLIDAYS"); flush()
    assert(atlas.anniversaryActive() == false and expired == 1, "a readable empty day confirms off-season cleanup")
    C_CVar, SetCVar, atlas.expireAnniversaryTargets = priorCVar, priorSetCVar, priorExpiry
end
print("PawAtlas calendar filter passed: unknown when hidden and accurate after reenabling")

do
    local second, timer = 0
    function GetServerTime() return second end
    C_Timer.NewTimer = function(delay, fn)
        timer = { delay = delay, run = fn, Cancel = function() end }
        return timer
    end
    local lunarStart, lunarEnd = date(1, 12), date(1, 13)
    calendarRows = {
        { id = 327, start = lunarStart, finish = lunarEnd },
        { id = 479, name = "Darkmoon calendar entry" },
        { id = 181, name = "Noblegarden calendar entry" },
        { id = 423, name = "Love holiday alias" },
    }
    start, finish, today, messages = date(1), date(2), date(1, 11), {}
    atlas.expireAnniversaryTargets = nil
    MountAtlasAccountDB = { settings = { eventRemindersEnabled = true } }
    collected[352], collected[2328], collected[2492] = true, true, true
    assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
    local function activeName(id, spell) return atlas.activeMountHoliday({ id = id, spell = spell }) end
    assert(activeName(430, 102349) == nil, "vendor waits for the calendar")
    callback(nil, "PLAYER_ENTERING_WORLD")
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); finishEntryDelay()
    assert(activeName(430, 102349) == "Noblegarden calendar entry")
    assert(activeName(431, 102350) == "Love holiday alias" and activeName(1941, 427777) == "Love holiday alias")
    assert(activeName(2492, 1218013) == "Love holiday alias", "Spring Butterfly keeps its existing holiday")
    for id, spell in pairs({ [429] = 102346, [434] = 103081, [855] = 228919, [962] = 247448 }) do
        assert(activeName(id, spell) == "Darkmoon calendar entry")
    end
    assert(not activeName(2327, 472253) and not activeName(430, 102350)
        and not activeName(2483, 1217342) and not activeName(935, 239766), "exact spell and real collection source required")
    assert(timer.delay == 3600)
    today, second = lunarStart, 3600
    timer.run(); flush()
    assert(activeName(2327, 472253) == "Лунный фестиваль", "missing client title uses the localized name")
    atlas.getLocale = function() return "enUS" end
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    assert(activeName(2327, 472253) == "Lunar Festival" and timer.delay == 3600)
    today, second = lunarEnd, 7200
    timer.run(); flush()
    assert(not activeName(2327, 472253) and activeName(430, 102349) == "Noblegarden calendar entry")
    for id in pairs(atlas.mountCalendarSources) do
        if not rewardRules[id] then
            assert(not atlas.setEventReminderMuted("mount:" .. id, true), "calendar-only reward cannot be configured as a reminder")
        end
    end
    assert(not atlas.setEventReminderGroupMuted("holiday:327", true) and not atlas.setEventReminderGroupMuted("holiday:479", true))
    assert(#group("holiday:335").rewards == 3 and #messages == 0, "calendar-only sources stay out of notifications")
end
print("PawAtlas holiday vendors passed: exact mount identities, localized calendar boundaries and reminder isolation")

do
    local timereaver = { id = 781, spell = 201098 }
    local function active() return atlas.activeMountHoliday(timereaver) end
    local function read(rows, event, cvar)
        calendarRows = rows
        callback(nil, event or "CALENDAR_UPDATE_EVENT_LIST", cvar); flush()
    end
    local timer
    C_Timer.NewTimer = function(delay, fn)
        timer = { delay = delay, run = fn, Cancel = function() end }
        return timer
    end
    function GetServerTime() return 60 end
    today, start, finish, calendarRows, messages = date(1, 11), date(1, 12), date(1, 13), {}, {}
    assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
    local weeks, complete = atlas.activeVendorHolidays()
    assert(not next(weeks) and not complete, "a cold calendar cannot choose a weekly vendor")
    callback(nil, "PLAYER_ENTERING_WORLD")
    read({ { id = 1720 } })
    finishEntryDelay()
    assert(active() == nil and timer.delay == 3600, "a regional Dragonflight week has an exact start")
    today = start
    timer.run(); flush()
    assert(active():find(atlas.timewalkingEvents[1722].englishName, 1, true) and timer.delay == 3600, "the clock names the active expansion")
    atlas.getLocale = function() return "ruRU" end
    read(calendarRows)
    assert(active():find(atlas.timewalkingEvents[1722].name, 1, true), "the clock has an exact localized expansion")
    today = finish
    assert(active() == nil, "a card opened at the deadline must not wait for the pending calendar callback")
    timer.run(); flush()
    assert(active() == nil, "the clock disappears at the exact calendar end")
    weeks = atlas.activeVendorHolidays()
    assert(not next(weeks), "an expired week has no preferred vendor")

    today = start
    local dragonhawk = { id = 778, spell = 194464 }
    for primary, week in pairs(atlas.timewalkingEvents) do
        read({ { id = primary, name = "Zeitwanderungsdungeons" } })
        local settings = group("timewalking:" .. primary)
        assert(active() == "Zeitwanderungsdungeons · " .. week.name and settings.kind == "timewalking" and settings.expansionName == week.name)
        for _, alias in ipairs(week.ids) do
            read({ { id = alias, name = "Zeitwanderungsdungeons" } })
            weeks, complete = atlas.activeVendorHolidays()
            assert(weeks[primary] and complete, "the regional week chooses the canonical vendor: " .. alias)
            assert(active() == "Zeitwanderungsdungeons · " .. week.name, "each regional calendar ID identifies its own expansion: " .. alias)
            assert((atlas.activeMountHoliday(dragonhawk) ~= nil) == (primary == 559), "Cupri only appears in BC weeks")
        end
    end
    assert(atlas.activeMountHoliday({ id = 781, spell = 1 }) == nil, "the calendar reward requires its exact spell")
    read({ { id = 1704 }, { id = 1706 }, { id = 1708 }, { id = 1710 } })
    assert(not atlas.activeVendorHolidays()[1703] and active() == nil, "gaps between regional IDs are not Shadowlands weeks")
    read({ { id = 1705 }, { id = 1808 } })
    weeks = atlas.activeVendorHolidays()
    assert(weeks[1703] and weeks[1808], "overlapping weekly and holiday vendors keep their own calendar IDs")
    read({ { id = 999999, name = "Timewalking Dungeon Event" } })
    weeks, complete = atlas.activeVendorHolidays()
    assert(not next(weeks) and complete, "an unrelated event confirms no weekly vendor")
    assert(active() == nil, "unrelated events cannot match by their title")
    read({ { id = 1583, name = "Zeitwanderungsdungeons" } }, "CVAR_UPDATE", "calendarShowWeeklyHolidays")
    assert(active():find(atlas.timewalkingEvents[1508].name, 1, true), "showing weekly holidays updates the card")
    read({}, "CVAR_UPDATE", "CALENDARSHOWWEEKLYHOLIDAYS")
    assert(active() == nil, "hiding weekly holidays updates the card")
    assert(atlas.setEventReminderMuted("mount:781", true) and #messages == 0, "collected rewards stay silent")
end
print("PawAtlas Timewalking calendar passed: exact expansion, regional aliases, boundaries and shared rewards")

do
    local season, common = atlas.turbulentTimeways, atlas.timewalkingRewards[781]
    local seasonMount = { id = 3175, spell = 1323203 }
    local weeklyShown = true
    C_CVar = { GetCVarBool = function(name) return name == "calendarShowHolidays" or weeklyShown end }
    local function when(month, day, hour)
        return { year = month == 1 and 2027 or 2026, month = month, monthDay = day, hour = hour or 10, minute = 0 }
    end
    local function read(rows)
        calendarRows = rows
        callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    end
    local function header()
        local names, ready, mounts = atlas.activeAtlasEvents()
        return table.concat(names, " | "), ready, mounts
    end
    atlas.getLocale = function() return "enUS" end
    C_Spell = { GetSpellLink = function(spell) return "|Hspell:" .. spell .. "|h[Spell]|h" end }
    for id, rule in pairs(rewardRules) do
        collected[id] = true
        if rule.item then loaded[rule.item] = true end
    end
    messages, collected[781], collected[3175], worldQuestActive = {}, false, false, false
    MountAtlasAccountDB = { settings = { eventRemindersEnabled = true } }
    start, finish, today = when(12, 2), when(12, 9), when(12, 2, 9)
    assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
    assert(not select(2, header()), "a missing initial calendar is unknown")
    local seasonSettings = group("timeways:VI")
    assert(seasonSettings.kind == "timeways" and group("timewalking:1669").kind == "timewalking")
    assert(seasonSettings.icon == 5345151, "Timeways uses its Blizzard calendar artwork before calendar data loads")
    assert(seasonSettings.rewards[1].mount == 3175 and seasonSettings.rewards[2].mount == 2806,
        "the achievement mount is listed before the seasonal vendor mount")
    local achievement, vendor = unpack(seasonSettings.rewards)
    assert(achievement.achievement == 64207 and not achievement.currency and not vendor.achievement
        and vendor.currency == 1166 and vendor.cost == 5000 and atlas.eventVendorCost(vendor):find("|Hcurrency:1166", 1, true),
        "the two Timeways mounts retain distinct acquisition methods and the actual vendor price")
    atlas.setEventReminderGroupMuted("timewalking:1669", true)
    callback(nil, "PLAYER_ENTERING_WORLD"); read({ { id = 1668 } }); finishEntryDelay()
    assert(not atlas.activeMountHoliday(seasonMount) and #messages == 0)
    today = start
    read({ { id = 1703 } })
    assert(not atlas.activeMountHoliday(seasonMount), "a different expansion in the first week cannot identify VI")
    messages = {}
    read({ { id = 1668 }, { id = 1669 } })
    assert(atlas.activeMountHoliday(seasonMount) == season.englishName and #messages == 1
        and messages[1]:find(season.englishName, 1, true), "one seasonal reminder from two regional weekly aliases")
    local text, ready, mounts = header()
    assert(mounts[3175] == seasonMount.spell and mounts[781] == common.spell and mounts[2586] and not mounts[778],
        "the catalog includes seasonal, shared and weekly mounts even when reminders are muted")
    assert(ready and text:find(season.englishName, 1, true) and text:find(atlas.timewalkingEvents[1669].englishName, 1, true),
        "the header includes each active group even when a group is muted")
    local remaining = select(4, atlas.activeAtlasEvents())
    local weekName, weekSeconds = next(remaining)
    assert(not remaining[season.englishName] and weekSeconds == 7 * 86400 and not next(remaining, weekName),
        "regional week aliases have one deadline which cannot stand in for the season end")
    local oldClock = GetServerTime
    GetServerTime = function() return 61 end
    assert(select(4, atlas.activeAtlasEvents())[weekName] == weekSeconds - 1,
        "a new hover recalculates the remaining seconds without a calendar update")
    GetServerTime = oldClock
    atlas.setEventReminderGroupMuted("timewalking:1669", false); flush()
    assert(#messages == 2, "one shared reward for the newly enabled expansion")
    read({ { id = 1669 }, { id = 1458, name = "Native season", finish = when(1, 27) } })
    assert(#messages == 2 and atlas.activeMountHoliday(seasonMount) == "Native season", "the exact native season takes precedence")
    assert(select(4, atlas.activeAtlasEvents())["Native season"] == 56 * 86400,
        "the confirmed season deadline crosses the year boundary independently of the week")
    start, finish, today = when(12, 9), when(12, 16), when(12, 9)
    read({ { id = 1703 } })
    assert(atlas.activeMountHoliday(seasonMount) and #messages == 3, "the next week announces its reward but not the same season")
    assert(common.holiday == 0 and not atlas.activeMountHoliday({ id = 3175, spell = 0 }))
    start, finish, today = when(1, 21), when(1, 28), when(1, 21)
    read({ { id = 643 } })
    assert(atlas.activeMountHoliday(seasonMount), "the last Asian week crosses the new year")
    collected[2806] = false
    callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); flush()
    assert(messages[#messages]:find("5000", 1, true) and messages[#messages]:find("|Hcurrency:1166", 1, true),
        "the seasonal vendor reminder advertises a purchase")
    collected[2806] = true
    today = finish
    assert(not select(2, header()), "an overdue calendar refresh cannot confirm an empty list")
    local expired, _, filtered, deadlines = atlas.activeAtlasEvents()
    assert(#expired == 0 and not next(filtered) and not next(deadlines),
        "at the exact end the header and filter drop the event even before a calendar refresh")
    read({ { id = 643 } })
    assert(not atlas.activeMountHoliday(seasonMount), "the fallback ends at the regional calendar finish")
    start, finish = when(1, 28), when(1, 30)
    read({ { id = 643 }, { id = 1425 } })
    assert(not atlas.activeMountHoliday(seasonMount), "a later weekly event or reused native ID cannot activate VI")
    read({})
    worldQuestActive = true
    atlas.setEventRemindersEnabled(false)
    local bosses, complete, bossMounts = header()
    assert(bossMounts[1250] == atlas.eventReminderSources[1250].spell and not bossMounts[3175],
        "world boss mounts enter the catalog independently of chat and expired seasonal mounts leave")
    assert(complete and bosses == atlas.eventSourceBoss(atlas.eventReminderSources[1250]), "world boss visible with chat turned off")
    assert(not next(select(4, atlas.activeAtlasEvents())), "an active boss without a deadline keeps only its name")
    C_TaskQuest.GetQuestTimeLeftSeconds = function(id) assert(id == 52196); return 515 end
    assert(select(4, atlas.activeAtlasEvents())[bosses] == 515, "the world quest supplies its own time left")
    C_TaskQuest.GetQuestTimeLeftSeconds = nil
    worldQuestActive = nil
    assert(not select(2, header()), "unknown quest availability is distinguished from an empty list")
    worldQuestActive = false
    weeklyShown = false
    callback(nil, "CVAR_UPDATE", "calendarShowWeeklyHolidays"); flush()
    assert(not select(2, header()), "an empty filtered calendar is not a confirmed empty day")
    C_CVar, C_Spell = nil, nil
end
print("PawAtlas Timeways VI passed: regional season, exact weeks, reward deduplication and active events header")

do
    local function noop() end
    local button = { SetScript = function(self, key, fn) self[key] = fn end, RegisterForClicks = noop }
    local texture = { SetTexture = noop, SetVertexColor = noop, Hide = noop, SetAlpha = noop }
    button.CreateTexture = function() return texture end
    local rows, seconds = {}, 86400
    local tooltip = { SetOwner = noop, Show = noop, AddDoubleLine = function(_, name, value, _, _, _, r, g, b)
        rows[name] = { value, r, g, b }
    end }
    local ui = { place = function(frame) return frame end, fill = button.CreateTexture, mint = { .63, .82, .73 },
        tooltipTitle = noop, safeText = function(name) return name end, tooltipLine = function(name) rows[name] = true end }
    local addon = { ui = ui, L = atlas.L, activeAtlasEvents = function()
        return { "Unknown", "Week", "Holiday" }, true, {}, { Week = seconds, Holiday = 132 * 3600 }
    end }
    local env = setmetatable({ CreateFrame = function() return button end, GameTooltip = tooltip }, { __index = _G })
    setfenv(assert(loadfile("UI/EventCalendar.lua")), env)("PawAtlas", addon)
    ui.calendarArtwork = button.CreateTexture
    local calendar = ui.eventCalendar({}, noop)
    local previousLocale = atlas.getLocale
    for _, locale in ipairs({ "ruRU", "enUS" }) do
        atlas.getLocale = function() return locale end
        seconds = 86400
        calendar:OnEnter()
        assert(rows.Unknown == true and rows.Holiday[1] == (locale == "ruRU" and "5 д. 12 ч." or "5d 12h"))
        assert(rows.Week[2] == ui.mint[1], "exactly 24 hours is not urgent")
        seconds = 86399
        calendar:OnEnter()
        assert(rows.Week[2] == 1 and rows.Week[3] == .72 and rows.Week[4] == .24, "under 24 hours is amber")
        seconds = 515 * 60
        calendar:OnEnter()
        assert(rows.Week[1] == (locale == "ruRU" and "8 ч. 35 мин." or "8h 35m"))
        seconds = 1
        calendar:OnEnter()
        assert(rows.Week[1] == atlas.L("UI_SECONDS_SHORT", 1), "the last second must not show zero minutes")
    end
    atlas.getLocale = previousLocale
end

do
    local legacyMuted = { ["holiday:1808"] = true, ["worldQuest:52196"] = true, ["mount:202"] = true }
    MountAtlasAccountDB = { settings = { eventRemindersEnabled = false, eventReminderMuted = legacyMuted } }
    for id in pairs(rewardRules) do collected[id] = false end
    local function relog()
        assert(loadfile("Core/EventReminders.lua"))("PawAtlas", atlas)
        callback(nil, "PLAYER_ENTERING_WORLD"); callback(nil, "CALENDAR_UPDATE_EVENT_LIST"); finishEntryDelay()
    end
    today, start, finish, messages, worldQuestActive = date(1, 11), date(1), date(2), {}, true
    calendarRows = { { id = 590 }, { id = 559 } }
    relog()
    assert(#messages == 0 and not atlas.eventRemindersEnabled() and group("holiday:1808").muted
        and group("worldQuest:52196").muted and group("holiday:372").mixed,
        "an upgraded saved profile keeps global opt-out and existing per-holiday, boss and reward preferences")
    assert(MountAtlasAccountDB.settings.eventReminderMuted == legacyMuted and not legacyMuted["timewalking:559"],
        "reading the enlarged settings list does not rewrite a saved profile")
    atlas.setEventReminderGroupMuted("timewalking:559", true)
    atlas.setEventRemindersEnabled(true); flush()
    relog()
    assert(group("timewalking:559").muted and #messages == 0, "new and legacy group mutes persist across reload")
end
print("PawAtlas saved reminder preferences passed: opt-out and independently muted old and new groups across reload")
