local _, atlas = ...
local sources = {}
for id, rule in pairs(atlas.eventReminderSources or {}) do sources[id] = rule end
local calendarSources = atlas.mountCalendarSources or {}
local groups, holidaysByID, bossesByQuest = {}, {}, {}
local function indexHoliday(id, holiday, kind)
    local key = (kind or "holiday") .. ":" .. id
    local group = { key = key, kind = kind, id = id, name = holiday.name, englishName = holiday.englishName,
        icon = holiday.icon, expansionIndex = holiday.expansionIndex, mounts = {} }
    if type(id) == "number" then holidaysByID[id] = group end
    for _, alias in ipairs(holiday.ids or {}) do holidaysByID[alias] = group end
    return group
end
for id, holiday in pairs(atlas.eventReminderHolidays or {}) do
    local group = indexHoliday(id, holiday)
    groups[group.key] = group
end
for id, holiday in pairs(atlas.mountCalendarHolidays or {}) do
    if not holidaysByID[id] then indexHoliday(id, holiday) end
end
for mountID, rule in pairs(sources) do
    if rule.worldQuest then
        local key = "worldQuest:" .. rule.worldQuest
        if not groups[key] then
            groups[key] = { key = key, worldQuest = rule.worldQuest, source = rule,
                icon = rule.bossIcon, mounts = {} }
            bossesByQuest[rule.worldQuest] = groups[key]
        end
        groups[key].mounts[mountID] = true
    else
        for _, holidayID in ipairs(rule.holidays) do
            local group = holidaysByID[holidayID]
            if group then group.mounts[mountID] = true end
        end
    end
end
local weeklyGroups = {}
for id, event in pairs(atlas.timewalkingEvents or {}) do
    local group = indexHoliday(id, event, "timewalking")
    weeklyGroups[#weeklyGroups + 1] = group
    groups[group.key] = group
end
table.sort(weeklyGroups, function(a, b) return a.id < b.id end)
for id, rule in pairs(atlas.timewalkingRewards or {}) do
    sources[id] = rule
    for _, group in ipairs(weeklyGroups) do
        if rule.holiday == 0 or rule.holiday == group.id then group.mounts[id] = true end
    end
end
local season = atlas.turbulentTimeways
local seasonGroup
if season then
    seasonGroup = indexHoliday("VI", season, "timeways")
    groups[seasonGroup.key] = seasonGroup
    for id, rule in pairs(season.rewards) do
        sources[id] = rule
        seasonGroup.mounts[id] = true
    end
end
local sent, itemLoads, calendarReady, queued = {}, {}, false, false
local itemRetryDelays = { 2, 5, 10 }
local anniversary = holidaysByID[1808]
local calendarEvents, calendarValidUntil, anniversaryState, anniversaryYear, knownAnniversaryState, knownAnniversaryYear
local calendarQueued, calendarRequested, calendarRetried, calendarTimer, anniversaryResetAt
local queue
local entryGeneration, loadingScreen, deliveryReady = 0, false, false
local function readable(value) return not (issecretvalue and issecretvalue(value)) end
local function number(value)
    return readable(value) and type(value) == "number" and value >= 0 and value < math.huge
end

function atlas.eventSourceForMount(mount)
    if not mount then return end
    local rule = sources[mount.id]
    if mount.planRoute == "anniversary" then
        rule = (atlas.anniversaryRoutes or {})[mount.id]
    elseif not rule or not rule.worldQuest then
        return
    end
    if rule and rule.spell == mount.spell then return rule end
end

function atlas.eventPointSource(mount, point)
    if not point then return end
    if point.eventSource then return point.eventSource end
    if not mount then return end
    local route = (atlas.anniversaryRoutes or {})[mount.id]
    if route and route.spell == mount.spell then
        if point == route then return route end
        for _, other in ipairs(route.alternatives or {}) do
            if point == other then return other end
        end
    end
    local source = mount.eventSource or atlas.eventSourceForMount(mount)
    if source and point.npc and point.map then
        if point.npc == source.npc and point.map == source.map then return source end
        for _, other in ipairs(source.alternatives or {}) do
            if point.npc == other.npc and point.map == other.map then return other end
        end
    end
end

function atlas.eventSourceBoss(source, formatFallback)
    if not source then return end
    local native, pending
    if source.npc and atlas.eventCreatureName then native, pending = atlas.eventCreatureName(source.npc) end
    if native then return native end
    local fallback = atlas.getLocale() ~= "ruRU" and (source.englishBoss or source.englishName)
        or source.boss or source.name
    if fallback and formatFallback then fallback = formatFallback(fallback) end
    return fallback, pending
end

function atlas.eventSourcePlace(source, formatFallback)
    if not source then return end
    local name = source.map and atlas.mapName and atlas.mapName(source.map)
    if name then return name end
    local row = source.map and (atlas.sourceUiMaps or {})[source.map]
    local fallback
    if atlas.getLocale() ~= "ruRU" then fallback = source.englishPlace or row and row[2]
    else fallback = source.place or row and row[1] end
    return fallback and formatFallback and formatFallback(fallback) or fallback
end
local function settings(write)
    if type(MountAtlasAccountDB) ~= "table" then
        if not write then return end
        MountAtlasAccountDB = {}
    end
    if type(MountAtlasAccountDB.settings) ~= "table" then
        if not write then return end
        MountAtlasAccountDB.settings = {}
    end
    return MountAtlasAccountDB.settings
end
function atlas.eventRemindersEnabled()
    local saved = settings()
    return saved ~= nil and saved.eventRemindersEnabled == true
end
local function muted(key, eventKey)
    local saved = settings()
    local preferences = saved and saved.eventReminderMuted
    if type(preferences) ~= "table" then return false end
    if eventKey and preferences[eventKey] ~= nil then return preferences[eventKey] == true end
    return preferences[key] == true
end
local function rewardInfo(id, rule)
    local name, spell, icon, collected
    if C_MountJournal and C_MountJournal.GetMountInfoByID then
        local info = { C_MountJournal.GetMountInfoByID(id) }
        name, spell, icon, collected = info[1], info[2], info[3], info[11]
    end
    local english = atlas.getLocale() ~= "ruRU"
    if not readable(name) or type(name) ~= "string" or name == "" then
        local mount = atlas.mountByID and atlas.mountByID(id)
        name = english and rule.englishName or rule.name or mount and atlas.displayMountName and atlas.displayMountName(mount)
    end
    if not readable(icon) then icon = nil end
    if not readable(collected) or type(collected) ~= "boolean" then collected = nil end
    return name, icon, collected, readable(spell) and spell == rule.spell
end
function atlas.eventReminderRewards()
    local result = {}
    for id, rule in pairs(sources) do
        local name, icon = rewardInfo(id, rule)
        local key = "mount:" .. id
        result[#result + 1] = { key = key, mount = id, item = rule.item, name = name, icon = icon,
            worldQuest = rule.worldQuest, muted = muted(key) }
    end
    table.sort(result, function(a, b) return a.mount < b.mount end)
    return result
end

function atlas.eventReminderEvents()
    local result = {}
    local english = atlas.getLocale() ~= "ruRU"
    for key, group in pairs(groups) do
        local fallback = english and group.englishName or group.name
        local name = group.source and atlas.eventSourceBoss(group.source, atlas.displayName)
            or atlas.displayName and atlas.displayName(fallback) or fallback
        local event = { key = key, kind = group.kind, name = name, icon = group.icon,
            expansionName = group.kind == "timewalking" and (_G["EXPANSION_NAME" .. group.expansionIndex] or fallback) or nil,
            expansionIndex = group.expansionIndex,
            worldQuest = group.worldQuest, rewards = {} }
        local disabled = 0
        for mountID in pairs(group.mounts) do
            local name, icon, collected = rewardInfo(mountID, sources[mountID])
            local isMuted = muted("mount:" .. mountID, key)
            if isMuted then disabled = disabled + 1 end
            event.rewards[#event.rewards + 1] = { mount = mountID, name = name, icon = icon,
                achievement = sources[mountID].achievement, currency = sources[mountID].currency, cost = sources[mountID].cost,
                collected = collected, muted = isMuted }
        end
        if #event.rewards > 0 then
            table.sort(event.rewards, function(a, b)
                local first, second = sources[a.mount].priority or math.huge, sources[b.mount].priority or math.huge
                if first ~= second then return first < second end
                return a.mount < b.mount
            end)
            event.muted = disabled == #event.rewards
            event.mixed = disabled > 0 and not event.muted
            result[#result + 1] = event
        end
    end
    table.sort(result, function(a, b) return a.name < b.name end)
    return result
end

-- Realm calendar dates are civil dates. Consecutive days must stay adjacent
-- across month/year boundaries without converting through the player's timezone.
local function calendarDay(value)
    if type(value) ~= "table" or not number(value.year) or not number(value.month) or not number(value.monthDay) then return end
    local year, month = value.year, value.month
    if month <= 2 then year, month = year - 1, month + 12 end
    return year * 365 + math.floor(year / 4) - math.floor(year / 100) + math.floor(year / 400)
        + math.floor((153 * (month - 3) + 2) / 5) + value.monthDay - 1
end
local function calendarTime(value)
    local day = calendarDay(value)
    if day and number(value.hour) and number(value.minute) then return (day * 24 + value.hour) * 60 + value.minute end
end
local function currentMinute()
    return C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and calendarTime(C_DateAndTime.GetCurrentCalendarTime())
end
local function activeAt(event, now)
    return event and now and event.start <= now and now < event.finish
end
local function currentSecond()
    local serverTime = GetServerTime and GetServerTime()
    return number(serverTime) and serverTime % 60 or 0
end
local seasonStartDay = season and calendarDay(season.firstWeekStart)
local function seasonMatches(group, start)
    if not seasonStartDay then return false end
    local delta = math.floor(start / 1440) - seasonStartDay
    if delta < 0 or delta % 7 > 2 then return false end
    if group == seasonGroup then return delta <= 2 end
    return group.kind == "timewalking" and season.weeks[math.floor(delta / 7) + 1] == group.id
end
function atlas.anniversaryActive()
    return anniversaryState, anniversaryYear
end

function atlas.activeMountHoliday(mount)
    if not calendarEvents or not mount or not readable(mount.spell) then return end
    local now = currentMinute()
    local rule = sources[mount.id]
    if rule and mount.spell == rule.spell then
        if seasonGroup and seasonGroup.mounts[mount.id] then
            local event = calendarEvents[seasonGroup]
            return activeAt(event, now) and event.name or nil
        end
        if rule.holiday ~= nil then
            for _, group in ipairs(weeklyGroups) do
                local event = group.mounts[mount.id] and calendarEvents[group]
                if activeAt(event, now) then return event.name end
            end
            return
        end
        for _, holidayID in ipairs(rule.holidays or {}) do
            local event = calendarEvents[holidaysByID[holidayID]]
            if activeAt(event, now) then return event.name end
        end
    end
    rule = calendarSources[mount.id]
    local event = rule and mount.spell == rule.spell and calendarEvents[holidaysByID[rule.holiday]]
    return activeAt(event, now) and event.name or nil
end

local function filterShown(name)
    local get = C_CVar and C_CVar.GetCVarBool or GetCVarBool
    local value = get and get(name)
    return readable(value) and value == true
end

local function calendarStatus()
    local now = currentMinute()
    local complete = now ~= nil and calendarValidUntil ~= nil and now < calendarValidUntil and not calendarQueued
        and filterShown("calendarShowHolidays") and filterShown("calendarShowWeeklyHolidays")
    return now, complete
end

function atlas.activeVendorHolidays()
    local now, complete = calendarStatus()
    local active = {}
    for group, event in pairs(calendarEvents or {}) do
        if type(group.id) == "number" and activeAt(event, now) then active[group.id] = true end
    end
    return active, complete
end

function atlas.activeAtlasEvents()
    local names, seen, mounts, remaining = {}, {}, {}, {}
    local function add(group, name, seconds)
        if name and not seen[name] then names[#names + 1], seen[name] = name, true end
        if name and number(seconds) and seconds > 0 then
            remaining[name] = math.max(remaining[name] or 0, seconds)
        end
        for id in pairs(group.mounts) do mounts[id] = sources[id].spell end
    end
    local now, complete = calendarStatus()
    local second = currentSecond()
    for group, event in pairs(calendarEvents or {}) do
        if activeAt(event, now) then
            local seconds = not event.inferred and (event.finish - now) * 60 - second
            add(group, event.name, seconds)
        end
    end
    for id, rule in pairs(calendarSources) do
        local event = calendarEvents and calendarEvents[holidaysByID[rule.holiday]]
        if activeAt(event, now) then mounts[id] = rule.spell end
    end
    for quest, group in pairs(bossesByQuest) do
        local active = C_TaskQuest and C_TaskQuest.IsActive and C_TaskQuest.IsActive(quest)
        if not readable(active) or type(active) ~= "boolean" then complete = false
        elseif active then
            local seconds = C_TaskQuest.GetQuestTimeLeftSeconds and C_TaskQuest.GetQuestTimeLeftSeconds(quest)
            add(group, atlas.eventSourceBoss(group.source, atlas.displayName), seconds)
        end
    end
    table.sort(names)
    return names, complete, mounts, remaining
end

local function readCalendar()
    local api = C_Calendar
    if not calendarReady or not api or not api.GetMonthInfo or not api.GetNumDayEvents or not api.GetDayEvent
        or not C_DateAndTime or not C_DateAndTime.GetCurrentCalendarTime then return end
    local today = C_DateAndTime.GetCurrentCalendarTime()
    local now = calendarTime(today)
    local month = api.GetMonthInfo()
    if not now then return end
    local midnight = (math.floor(now / 1440) + 1) * 1440
    local second = currentSecond()
    local function secondsUntil(minutes) return math.max(1, (minutes - now) * 60 - second) end
    local retryAtMidnight = secondsUntil(midnight)
    if not month or not number(month.year) or not number(month.month) then return nil, nil, nil, retryAtMidnight end
    -- Read relative to the selected calendar month without changing the user's
    -- month, calendar filters, open event or visible Blizzard calendar window.
    local offset = (today.year - month.year) * 12 + today.month - month.month
    local count = api.GetNumDayEvents(offset, today.monthDay)
    if not number(count) then return nil, nil, nil, retryAtMidnight end
    local result, boundary = {}, midnight
    local activeYear, uncertain, incomplete
    local nativeSeason, seasonalWeek
    for index = 1, count do
        local event = api.GetDayEvent(offset, today.monthDay, index)
        if not event or not readable(event.calendarType) or type(event.calendarType) ~= "string"
            or event.calendarType == "HOLIDAY" and (not readable(event.eventID) or not tonumber(event.eventID)) then
            return nil, nil, nil, retryAtMidnight, true
        end
        if event.calendarType == "HOLIDAY" then
            local group = holidaysByID[tonumber(event.eventID)]
            if group then
                local holiday = api.GetHolidayInfo and api.GetHolidayInfo(offset, today.monthDay, index)
                local startTime = holiday and holiday.startTime or event.startTime
                local start = calendarTime(startTime)
                local finish = calendarTime(holiday and holiday.endTime or event.endTime)
                local valid = start and finish and start < finish
                local active = valid and start <= now and now < finish
                if valid and group == seasonGroup then
                    if seasonMatches(group, start) then nativeSeason = true else active = false end
                end
                if not valid then
                    incomplete = true
                    if group == anniversary then uncertain = true end
                elseif active then
                    boundary = math.min(boundary, finish)
                    if group == anniversary then activeYear = startTime.year end
                elseif start > now then
                    boundary = math.min(boundary, start)
                end
                local name = holiday and holiday.name or event.title
                if active then
                    local label = atlas.getLocale() ~= "ruRU" and group.englishName or group.name
                    if not readable(name) or type(name) ~= "string" or name == "" then
                        name = group.kind == "timewalking" and atlas.L("SOURCE_TIMEWALKING") or label
                    end
                    if group.kind == "timewalking" and not name:find(label, 1, true) then
                        name = name .. " · " .. label
                    end
                    local current = result[group]
                    if current then
                        current.start, current.finish = math.min(current.start, start), math.max(current.finish, finish)
                    else result[group] = { name = name, start = start, finish = finish } end
                    if group.kind == "timewalking" and seasonMatches(group, start) then seasonalWeek = result[group] end
                end
            end
        end
    end
    if seasonalWeek and not nativeSeason then
        -- The week confirms the season is active, not when the whole season ends.
        result[seasonGroup] = { name = atlas.getLocale() ~= "ruRU" and seasonGroup.englishName or seasonGroup.name,
            start = seasonalWeek.start, finish = seasonalWeek.finish, inferred = true }
    end
    local state
    if activeYear then
        state = true
    elseif anniversary and not uncertain then
        -- Blizzard's calendar enumerates the days with the user's filters.
        -- A hidden holiday cannot confirm that its saved plans have expired.
        if filterShown("calendarShowHolidays") then state = false end
    end
    return result, state, activeYear, secondsUntil(boundary), incomplete, boundary
end
local function scheduleItemRetry(item, load)
    local delay = itemRetryDelays[load.attempts]
    load.state = delay and "waiting" or "exhausted"
    if not delay then return end
    C_Timer.After(delay, function()
        if itemLoads[item] ~= load or load.state ~= "waiting" then return end
        load.state = "ready"
        queue() -- Recheck the event, the player's collection and preferences before requesting again.
    end)
end
local function requestItem(item)
    if not C_Item or not C_Item.RequestLoadItemDataByID then return end
    local load = itemLoads[item]
    if not load then
        load = { attempts = 0, state = "ready" }
        itemLoads[item] = load
    end
    if load.state == "ready" then
        load.attempts, load.state = load.attempts + 1, "pending"
        C_Item.RequestLoadItemDataByID(item)
    elseif load.state == "received" then
        -- The item callback can precede the mount mapping or its usable link.
        scheduleItemRetry(item, load)
    end
    return true
end
local function rewardLink(rule)
    local link
    if rule.item and C_Item and C_Item.GetItemInfo and (not C_Item.IsItemDataCachedByID or C_Item.IsItemDataCachedByID(rule.item)) then
        link = select(2, C_Item.GetItemInfo(rule.item))
    end
    if readable(link) and type(link) == "string" and tonumber(link:match("|Hitem:(%d+)")) == rule.item then return link end
    link = C_Spell and C_Spell.GetSpellLink and C_Spell.GetSpellLink(rule.spell)
    if readable(link) and type(link) == "string" and tonumber(link:match("|Hspell:(%d+)")) == rule.spell then return link end
end
function atlas.eventVendorCost(reward)
    local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(reward.currency)
    local name = info and info.name or atlas.L("CHAT_TIMEWARPED_BADGE")
    return ("%d × |Hcurrency:%d|h[%s]|h"):format(reward.cost, reward.currency, name)
end
local function notifyReward(id, rule, group, eventName, occurrence)
    local key = "mount:" .. id
    local deliveryKey = group.key .. ":" .. key
    local previous = sent[deliveryKey]
    -- The same holiday may appear under several calendar IDs with slightly
    -- different times. Overlapping windows are one occurrence for this reward.
    if previous and (group.worldQuest or group == seasonGroup
        or previous.start < occurrence.finish and occurrence.start < previous.finish) then
        if not group.worldQuest then
            previous.start = math.min(previous.start, occurrence.start)
            previous.finish = math.max(previous.finish, occurrence.finish)
        end
        return
    end
    if muted(key, group.key) then return end
    if rule.requiresAlliance or rule.requiresHorde then
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        if not readable(faction) or (rule.requiresAlliance and faction ~= "Alliance")
            or (rule.requiresHorde and faction ~= "Horde") then return end
    end
    local _, _, collected, identity = rewardInfo(id, rule)
    local mount = atlas.mountByID and atlas.mountByID(id)
    if collected == true or (mount and mount.unavailable) then return end
    if not identity or collected == nil then return itemLoads[rule.item] ~= nil end
    if rule.item then
        local itemMount = C_MountJournal and C_MountJournal.GetMountFromItem and C_MountJournal.GetMountFromItem(rule.item)
        if not readable(itemMount) then return itemLoads[rule.item] ~= nil end
        if itemMount == nil or itemMount == 0 then return requestItem(rule.item) end
        if not number(itemMount) or itemMount ~= id then return end
    end
    local link = rewardLink(rule)
    if not link then return rule.item and requestItem(rule.item) end
    if group.worldQuest then
        local pending
        eventName, pending = atlas.eventSourceBoss(rule)
        if pending then return true end
    end
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        local message
        if rule.currency then
            message = atlas.L("CHAT_EVENT_VENDOR", link, atlas.eventVendorCost(rule), eventName)
        elseif rule.achievement then
            message = atlas.L("CHAT_EVENT_ACHIEVEMENT", link, eventName)
        else
            message = atlas.L("CHAT_EVENT_AVAILABLE", link, eventName)
        end
        DEFAULT_CHAT_FRAME:AddMessage(message)
        sent[deliveryKey] = group.worldQuest and true
            or { start = occurrence.start, finish = occurrence.finish }
    end
end
local function evaluate(worldQuestsOnly)
    if not deliveryReady or not atlas.eventRemindersEnabled() then return end
    local events = not worldQuestsOnly and calendarEvents
    local needed = {}
    for id, rule in pairs(sources) do
        if rule.worldQuest then
            local active = C_TaskQuest and C_TaskQuest.IsActive and C_TaskQuest.IsActive(rule.worldQuest)
            if readable(active) and active == true then
                needed[rule.item] = notifyReward(id, rule, bossesByQuest[rule.worldQuest])
            elseif not readable(active) or active ~= false then
                needed[rule.item] = true
            end
        elseif not events and itemLoads[rule.item] then
            -- A quest-only refresh or a calendar still loading cannot retire holiday requests.
            needed[rule.item] = true
        end
    end
    local today = events and currentMinute()
    for group, event in pairs(events or {}) do
        if activeAt(event, today) then
            for id in pairs(group.mounts) do
                local rule = sources[id]
                if notifyReward(id, rule, group, event.name, event) then needed[rule.item] = true end
            end
        end
    end
    for item in pairs(itemLoads) do
        if not needed[item] then itemLoads[item] = nil end
    end
end
local pendingCalendar = false
function atlas.eventSourceNamesReady()
    queue(true)
    if atlas.refreshDetails then atlas.refreshDetails(true) end
    if atlas.refreshEventReminderSettings then atlas.refreshEventReminderSettings() end
    if atlas.refreshActiveAtlasEvents then atlas.refreshActiveAtlasEvents() end
end
queue = function(worldQuestsOnly)
    if not deliveryReady or not atlas.eventRemindersEnabled() then return end
    if not worldQuestsOnly then pendingCalendar = true end
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        local onlyQuests = not pendingCalendar
        queued, pendingCalendar = false, false
        evaluate(onlyQuests)
    end)
end

local queueCalendar
local function holidaysChanged(before, after)
    before, after = before or {}, after or {}
    for group, event in pairs(after) do
        if not before[group] or before[group].name ~= event.name then return true end
    end
    for group in pairs(before) do
        if not after[group] then return true end
    end
    return false
end

local function publishCalendar(reset)
    local events, state, year, delay, incomplete, boundary = readCalendar()
    local displayChanged = holidaysChanged(calendarEvents, events)
    calendarEvents = events
    calendarValidUntil = not incomplete and boundary or nil
    local changed = state ~= anniversaryState or year ~= anniversaryYear
    anniversaryState, anniversaryYear = state, year
    local secondsToReset
    if state == true then
        local now = GetServerTime and GetServerTime()
        if anniversaryResetAt and number(now) and now >= anniversaryResetAt then
            reset, anniversaryResetAt = true, nil
        end
        local seconds = C_DateAndTime.GetSecondsUntilDailyReset and C_DateAndTime.GetSecondsUntilDailyReset()
        if number(seconds) and seconds > 0 then
            secondsToReset = seconds + 1
            if number(now) then anniversaryResetAt = now + seconds end
        end
    elseif state == false then anniversaryResetAt = nil end
    if state ~= nil and (state ~= knownAnniversaryState or year ~= knownAnniversaryYear) and atlas.expireAnniversaryTargets then
        knownAnniversaryState, knownAnniversaryYear = state, year
        atlas.expireAnniversaryTargets()
    end
    if state == true and (changed or reset) and atlas.refreshAnniversaryAttemptBaseline then
        atlas.refreshAnniversaryAttemptBaseline()
    end
    if changed or displayChanged or reset and state == true then
        if atlas.queueAttemptRefresh then atlas.queueAttemptRefresh(changed or reset)
        elseif atlas.refreshDetails then atlas.refreshDetails() end
        if atlas.queuePlanBrokerRefresh then atlas.queuePlanBrokerRefresh() end
        if atlas.queueExpeditionTrackerRefresh then atlas.queueExpeditionTrackerRefresh() end
    end
    if calendarTimer then calendarTimer:Cancel(); calendarTimer = nil end
    if C_Timer.NewTimer then
        local refreshAtReset
        if (not events or incomplete) and not calendarRetried then
            calendarRetried, delay = true, 2
        elseif secondsToReset and (not delay or secondsToReset < delay) then
            delay, refreshAtReset = secondsToReset, true
        end
        if events and not incomplete then calendarRetried = nil end
        if delay then
            local timer
            timer = C_Timer.NewTimer(delay, function()
                if calendarTimer ~= timer then return end
                calendarTimer = nil
                queueCalendar(refreshAtReset)
            end)
            calendarTimer = timer
        end
    end
    if atlas.refreshActiveAtlasEvents then atlas.refreshActiveAtlasEvents() end
    queue()
end

local calendarReset
queueCalendar = function(reset)
    calendarReset = calendarReset or reset
    if not calendarReady or calendarQueued then return end
    calendarQueued = true
    C_Timer.After(0, function()
        local resetDue = calendarReset
        calendarQueued, calendarReset = false, nil
        publishCalendar(resetDue)
    end)
end
local function delayDelivery()
    deliveryReady = false
    entryGeneration = entryGeneration + 1
    if loadingScreen then return end
    local generation = entryGeneration
    C_Timer.After(15, function()
        if generation ~= entryGeneration then return end
        deliveryReady = true
        evaluate()
    end)
end
local function refreshSettings()
    if atlas.refreshEventReminderSettings then atlas.refreshEventReminderSettings() end
end
local function requestCalendar()
    if not calendarReady and not calendarRequested and C_Calendar and C_Calendar.OpenCalendar then
        calendarRequested = true
        C_Calendar.OpenCalendar()
    end
end
function atlas.setEventRemindersEnabled(enabled)
    settings(true).eventRemindersEnabled = enabled == true
    refreshSettings()
    if enabled == true then requestCalendar(); queue() else itemLoads = {} end
end
local function saveMute(key, value)
    local saved = settings(true)
    if type(saved.eventReminderMuted) ~= "table" then saved.eventReminderMuted = {} end
    saved.eventReminderMuted[key] = value
    refreshSettings()
    queue()
    return true
end
function atlas.setEventReminderMuted(key, value)
    local id = type(key) == "string" and tonumber(key:match("^mount:(%d+)$"))
    if not id or not sources[id] then return false end
    return saveMute(key, value == true or nil)
end
function atlas.setEventReminderGroupMuted(key, value)
    if not groups[key] then return false end
    -- A deliberate group choice supersedes legacy per-mount preferences even when enabling it.
    return saveMute(key, value == true)
end

local frame = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "LOADING_SCREEN_ENABLED", "LOADING_SCREEN_DISABLED",
    "CALENDAR_UPDATE_EVENT_LIST", "CVAR_UPDATE", "QUEST_LOG_UPDATE", "NEW_MOUNT_ADDED",
    "MOUNT_JOURNAL_SEARCH_UPDATED", "ITEM_DATA_LOAD_RESULT" }) do frame:RegisterEvent(event) end
frame:SetScript("OnEvent", function(_, event, id, success)
    if event == "PLAYER_ENTERING_WORLD" then
        delayDelivery()
        requestCalendar()
    elseif event == "LOADING_SCREEN_ENABLED" or event == "LOADING_SCREEN_DISABLED" then
        loadingScreen = event == "LOADING_SCREEN_ENABLED"
        delayDelivery()
    elseif event == "CALENDAR_UPDATE_EVENT_LIST" then calendarReady = true; queueCalendar()
    elseif event == "CVAR_UPDATE" then
        local filter = readable(id) and type(id) == "string" and id:lower()
        if filter == "calendarshowholidays" or filter == "calendarshowweeklyholidays" then queueCalendar() end
    elseif event == "QUEST_LOG_UPDATE" then
        if atlas.refreshActiveAtlasEvents then atlas.refreshActiveAtlasEvents() end
        queue(true)
    elseif event == "ITEM_DATA_LOAD_RESULT" then
        local load = number(id) and itemLoads[id]
        if not load or not readable(success) then return end
        if success == true then
            -- A different requester may also populate the cache during backoff.
            if load.state == "pending" then load.state = "received" end
            queue()
        elseif success == false and load.state == "pending" then
            scheduleItemRetry(id, load)
        end
    else refreshSettings(); queue() end
end)
