local _, atlas = ...
local achievementNames, achievementScan, achievementReady = {}, false, false
local achievementRewards, achievementIcons = {}, {}
local achievementAttempts, achievementRescan = 0, false
local achievementAliases, achievementRetryPending = {}, false
local achievementSourcesByRoute = {}
local factionNames, factionScan, factionIndexed = {}, false, false
local majorFactionNames = {}
local quietFactionUntil = 0
local refreshQueued, mountQualitiesQueued = false, false
local questLoads, sourceItemLoads, spellLoads = {}, {}, {}
local mountQualityItems = {}
local cardDependencies

local function waitForCardData(kind, id)
    if not cardDependencies then return end
    local ids = cardDependencies[kind] or {}
    cardDependencies[kind] = ids
    ids[id] = true
end

function atlas.collectCardDependencies(render, ...)
    local previous, dependencies = cardDependencies, {}
    cardDependencies = dependencies
    local ok, err = pcall(render, ...)
    cardDependencies = previous
    if not ok then error(err, 0) end
    return dependencies
end

local function cardDataChanged(kind, id)
    if atlas.refreshPendingCard then atlas.refreshPendingCard(kind, id) end
end

local function respawnText(window)
    if not window then return end
    local low, high = window.min or window.max, window.max or window.min
    local unit = "SOURCE_MINUTES_SHORT"
    if low % 60 == 0 and high % 60 == 0 then
        low, high, unit = low / 60, high / 60, "SOURCE_HOURS_SHORT"
    elseif low % 1 ~= 0 or high % 1 ~= 0 then
        low, high, unit = low * 60, high * 60, "SOURCE_SECONDS_SHORT"
    end
    local duration = low == high and tostring(low) or string.format("%d–%d", low, high)
    local text = atlas.L(unit, duration)
    if not window.min then text = atlas.L("SOURCE_UP_TO", text)
    elseif not window.max then text = atlas.L("SOURCE_AT_LEAST", text) end
    return text, window.condition and atlas.L(window.condition)
end

function atlas.glimmeroggWindow()
    local region = GetCurrentRegion and GetCurrentRegion()
    if region ~= 1 and region ~= 3 then return end
    local now = GetServerTime and GetServerTime()
    local reset = C_DateAndTime and C_DateAndTime.GetSecondsUntilDailyReset
        and C_DateAndTime.GetSecondsUntilDailyReset()
    if type(now) ~= "number" or now <= 0 or type(reset) ~= "number" or reset <= 0 or reset > 90000 then return end
    -- Both regions reset within the UTC date of their realm day. Use the date
    -- of the next regional reset to avoid dependence on client time or locale.
    local day = 86400
    -- https://docs.google.com/spreadsheets/d/e/2PACX-1vRrnjYASgBC_8UD9PKE0AORnigDgQ9K2QJZTXQGifBxUH-YBfafxzVP4RKqtj1JTACbSjju367eSSod/pubhtml
    local inactiveDay = 1796342400 / day -- 2026-12-04 UTC
    local phase = (math.floor((now + reset) / day) - 1 - inactiveDay) % 4
    if phase == 0 then return false, reset end
    return true, reset + (3 - phase) * day
end

function atlas.npcRespawnText(npcID)
    local window = atlas.npcRespawns and atlas.npcRespawns[npcID]
    local duration, condition = respawnText(window)
    if condition and condition:find("%s", 1, true) then
        condition = atlas.L(window.condition, atlas.sourceNpcLabel(npcID) or RETRIEVING_DATA or "…")
    end
    return duration, condition
end

function atlas.sourceRespawnText(mount, view, point)
    if not view then return end
    local npc = atlas.sourceCreatureID(mount, view, point)
    if npc then return atlas.npcRespawnText(npc) end
    local requirement = view.sourceRequirements
    if requirement and (not point or requirement.name and requirement.name ~= "" and point.boss == requirement.name
        or requirement.englishName and requirement.englishName ~= "" and point.englishBoss == requirement.englishName) then
        return respawnText(requirement.respawn)
    end
    local journal = atlas.journalRespawnSource(mount, view, point)
    if journal then
        if journal.npc then return atlas.npcRespawnText(journal.npc) end
        return respawnText(journal.respawn)
    end
end

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end
local function number(value)
    return readable(value) and type(value) == "number" and value >= 0 and value < math.huge
end

local day = 86400
local week = 7 * day
local function resetRemaining(getReset, limit)
    local seconds = getReset and getReset()
    if number(seconds) and seconds > 0 and seconds <= limit then return seconds end
end

-- HandyNotes: The War Within (zones/Hallowfall.lua). The transition finishes
-- 61 minutes after the region's daily reset and repeats every three hours.
local function beledarWindow()
    local region = GetCurrentRegion and GetCurrentRegion()
    if region ~= 1 and region ~= 3 then return end
    local reset = resetRemaining(C_DateAndTime and C_DateAndTime.GetSecondsUntilDailyReset, day + 3600)
        or resetRemaining(GetQuestResetTime, day + 3600)
    if not reset then return end
    local elapsed = (-(reset + 3660)) % 10800
    if elapsed < 1800 then return true, 1800 - elapsed end
    return false, 10800 - elapsed
end

-- HandyNotes: Dragonflight, common.lua and zones/*.lua. Only the continent
-- hunt pin times the zone. Individual hunts can finish and move within it.
local huntZones = { [7342] = 2023, [7343] = 2022, [7344] = 2025, [7345] = 2024 }
-- Retail AreaPOI (wago.tools/db2/AreaPOI): both hub variants per zone,
-- excluding Waking Dream portals. Storm pins all share the same name.
local dreamsurgeZones = {
    [7553] = 2025, [7554] = 2024, [7555] = 2023, [7556] = 2022,
    [7602] = 2025, [7603] = 2022, [7604] = 2023, [7605] = 2024,
}
local stormElements = { "air", "earth", "fire", "water" }
local function dragonPOITime(api, id)
    local seconds = api.GetAreaPOISecondsLeft and api.GetAreaPOISecondsLeft(id)
    if number(seconds) and seconds <= 7200 then return seconds end
end

local function dragonPOIs(getList, map)
    local ids = getList and getList(map)
    if readable(ids) and type(ids) == "table" then return ids end
    return {}
end

local function dreamsurgeZone(api, now, remaining, hover)
    -- Only a hovered hourglass can reuse a confirmed hub. The badge drops
    -- this snapshot on POI updates, and waypoint selection always scans.
    local reset = remaining and number(now) and now > 0 and now + remaining
    if hover then
        if hover.zone and reset and hover.reset == reset and now < hover.recheck and api.GetAreaPOIForMap then
            return hover.zone
        end
        hover.zone = nil
    end
    local zone
    for _, map in ipairs({ 1978, 2022, 2023, 2024, 2025 }) do
        for _, id in ipairs(dragonPOIs(api.GetAreaPOIForMap, map)) do
            local active = number(id) and dreamsurgeZones[id]
            if active then
                if zone and zone ~= active then return end
                zone = active
            end
        end
    end
    if hover and zone and reset then
        hover.zone, hover.reset, hover.recheck = zone, reset, now + 15
    end
    return zone
end

function atlas.dragonRotationInfo(key, hover)
    local api = C_AreaPoiInfo
    if not api then
        if hover then hover.zone = nil end
        return
    end
    if key == "grandHunt" then
        local hunt
        for _, id in ipairs(dragonPOIs(api.GetEventsForMap, 1978)) do
            local map = number(id) and huntZones[id]
            if map then
                local remaining = dragonPOITime(api, id)
                if remaining ~= 0 then
                    if hunt and hunt.map ~= map then return end
                    hunt = { map = map, remaining = remaining }
                end
            end
        end
        if hunt then return { hunt } end
        for map = 2022, 2025 do
            for _, id in ipairs(dragonPOIs(api.GetEventsForMap, map)) do
                if number(id) and (id == 7053 or id >= 7089 and id <= 7099) then
                    if hunt and hunt.map ~= map then return end
                    hunt = { map = map }
                end
            end
        end
        if hunt then return { hunt } end
    elseif key == "dreamsurge" then
        -- The hub rotates weekly. Major portals open at :00 and :30.
        -- worldofwarcraft.blizzard.com/en-us/news/23987385, warcraft.wiki.gg/wiki/Dreamsurge
        local remaining = resetRemaining(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset, week + 3600)
        local now = GetServerTime and GetServerTime()
        local zone = dreamsurgeZone(api, now, remaining, hover)
        if not zone then return end
        local portal = number(now) and now > 0 and 1800 - now % 1800 or nil
        if not remaining or portal and portal >= remaining then portal = nil end
        return { { map = zone, remaining = remaining, portal = portal } }
    elseif key == "primalStorm" then
        local storms, seen = {}, {}
        for _, map in ipairs({ 2022, 2023, 2024, 2025, 2085 }) do
            for _, id in ipairs(dragonPOIs(api.GetAreaPOIForMap, map)) do
                if number(id) and (id >= 7221 and id <= 7260 or id >= 7298 and id <= 7301) then
                    -- Thaldraszus shows a second pin for the same storm in the Primalist Future.
                    local pin = id >= 7298 and id - 7298 + 7241 or id
                    local remaining = dragonPOITime(api, id)
                    if not seen[pin] and remaining ~= 0 then
                        local element = stormElements[(pin - 7221) % 4 + 1]
                        storms[#storms + 1] = { map = map, element = element, remaining = remaining }
                        seen[pin] = true
                    end
                end
            end
        end
        if #storms > 0 then return storms end
    end
end

-- Naigtal opened first on 16/17 June 2026. The portal swaps every weekly
-- reset, even when the character has already cleared the zone's world quests.
-- worldofwarcraft.blizzard.com/en-us/news/24271372
function atlas.showdownRotation()
    local region = GetCurrentRegion and GetCurrentRegion()
    if region ~= 1 and region ~= 3 then return end
    local reset = resetRemaining(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset, week + 3600)
    local now = GetServerTime and GetServerTime()
    if not reset or not number(now) or now == 0 then return end
    -- Monday before the first swap groups the next US and EU resets together.
    local cycle = math.floor((now + reset - 1782086400) / week) -- 22 June UTC
    if cycle < 0 then return end
    if cycle % 2 == 0 then return 2600, 2599, reset end
    return 2599, 2600, reset
end

local function kraulokWindow()
    local rule = atlas.eventReminderSources[1250]
    local quest = rule.worldQuest
    local reset = resetRemaining(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset, week + 3600)
    local active = C_TaskQuest and C_TaskQuest.IsActive and C_TaskQuest.IsActive(quest)
    if readable(active) and active == true then return true, reset end
    -- The WQ may be hidden after looting the boss or before unlocking world quests.
    -- Kraulok weeks of 22 Dec 2026 (US) / 23 Dec (EU): wowhead.com/npc=138794#comments
    local region = GetCurrentRegion and GetCurrentRegion()
    local now = GetServerTime and GetServerTime()
    if (region ~= 1 and region ~= 3) or not reset or not number(now) or now == 0 then return end
    -- Group the next US Tuesday and EU Wednesday reset into the same rotation week.
    local phase = math.floor((now + reset - 1798416000) / week) % 6 -- Monday, 28 Dec UTC
    if phase == 0 then return true, reset end
    return false, (5 - phase) * week + reset
end

-- HandyNotes: Visions of N'Zoth, zones/{uldum,vale}.lua. These map overlays
-- identify the active assault independently of the character's assault quest.
local assaultMap = { mogu = 1530, amathet = 1527, aqir = 1527 }
local assaultQuest = { mogu = 57008, amathet = 55350, aqir = 56308 }
local assaultOverlays = {
    [1530] = { [3155826] = "mantid", [3155832] = "mogu", [3155841] = "blackEmpire" },
    [1527] = { [3165083] = "aqir", [3165092] = "blackEmpire", [3165098] = "amathet" },
}
local function assaultWindow(key, map)
    local textures = C_MapExplorationInfo and C_MapExplorationInfo.GetExploredMapTextures
        and C_MapExplorationInfo.GetExploredMapTextures(map)
    if not readable(textures) or type(textures) ~= "table" then return end
    local current
    for _, texture in ipairs(textures) do
        local ids = readable(texture) and texture.fileDataIDs
        if readable(ids) and type(ids) == "table" then
            for _, id in ipairs(ids) do
                local phase = number(id) and assaultOverlays[map][id]
                if phase then
                    if current and current ~= phase then return end
                    current = phase
                end
            end
        end
    end
    if not current then return end
    if current ~= key then return false end
    -- The overlay survives quest turn-in. The native countdown may no longer be available.
    local remaining = C_TaskQuest and C_TaskQuest.GetQuestTimeLeftSeconds
        and C_TaskQuest.GetQuestTimeLeftSeconds(assaultQuest[key])
    if number(remaining) and remaining > 0 then return true, remaining end
    return true
end

-- Countdown to the next scheduled start only. The end depends on the shard.
local hourlyStarts = { timeRift = 0, bigDig = 1800, researchers = 1800 }
local tormentorStarts = { [1] = 1728263160, [3] = 1729908000 } -- MasterCollector, Events.lua
function atlas.nextSourceEvent(key)
    local start, period = hourlyStarts[key], 3600
    if key == "tormentors" then
        start, period = tormentorStarts[GetCurrentRegion and GetCurrentRegion()], 7200
    end
    if not start then return end
    local now = GetServerTime and GetServerTime()
    if number(now) and now > 0 then return period - (now - start) % period end
end

-- HandyNotes Shadowlands common.lua identifies the Hunt: Shadehounds map
-- marker. Its absence alone cannot distinguish another hunt from missing data.
local huntMarker
local function hasHuntMarker(id)
    local api = C_VignetteInfo
    if not (api and api.GetVignettes and api.GetVignetteInfo) then return false end
    local guids = api.GetVignettes()
    if not readable(guids) or type(guids) ~= "table" then return false end
    for _, guid in ipairs(guids) do
        local info = readable(guid) and api.GetVignetteInfo(guid)
        if readable(info) and info and number(info.vignetteID) and info.vignetteID == id then return true end
    end
    return false
end

function atlas.shadehoundHuntWindow(source)
    local task = C_TaskQuest and C_TaskQuest.IsActive and C_TaskQuest.IsActive(source.hunt)
    local log = C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(source.hunt)
    if not (readable(task) and task == true or readable(log) and log == true) then
        if huntMarker == nil then huntMarker = hasHuntMarker(source.vignette) end
        if not huntMarker then return end
    end
    local left = C_TaskQuest and C_TaskQuest.GetQuestTimeLeftSeconds
        and C_TaskQuest.GetQuestTimeLeftSeconds(source.hunt)
    if number(left) and left > 0 then return true, left end
    return true
end

-- warfrontLoot is keyed by the Horde collector. Either side can have an
-- expired snapshot while the other still reports a live siege.
-- https://github.com/StevenSeegal/WarfrontRareTracker/blob/HEAD/WarfrontRareTracker.lua
local allianceFront = { [11] = 116, [118] = 117 }
local function warfrontState(getState, id, now)
    local ok, state, _, change, start = pcall(getState, id)
    if not ok or not number(state) or state < 1 or state > 4 or state % 1 ~= 0 then return end
    if number(now) and now > 0 then
        if number(start) and start > now then return end
        if number(change) and change > 0 then
            if change <= now then return end
            return state, change - now
        end
    end
    return state
end

function atlas.warfrontRotationInfo(front)
    local getState = C_ContributionCollector and C_ContributionCollector.GetState
    if not getState or not allianceFront[front] then return end
    local now = GetServerTime and GetServerTime()
    local horde, hordeLeft = warfrontState(getState, front, now)
    local alliance, allianceLeft = warfrontState(getState, allianceFront[front], now)
    -- Building and Active belong to the attacking side. During a swap
    -- neither two attackers nor two defenders establish control.
    if horde and alliance and (horde <= 2) == (alliance <= 2) then return end
    if horde and horde <= 2 then
        return { owner = "Alliance", phase = horde == 1 and "contribution" or "assault", remaining = hordeLeft }
    elseif alliance and alliance <= 2 then
        return { owner = "Horde", phase = alliance == 1 and "contribution" or "assault", remaining = allianceLeft }
    elseif horde or alliance then
        return { owner = horde and "Horde" or "Alliance" }
    end
end

local function sideIcon(side)
    if side == "Alliance" or side == "Horde" then
        return ("|TInterface\\AddOns\\PawAtlas\\Media\\Controls\\%s.tga:16:16|t\194\160"):format(side)
    end
end

function atlas.warfrontLabel(side, text)
    return (sideIcon(side) or "") .. text
end

function atlas.warfrontPhaseText(front, faction)
    local patrol = front.owner == faction and atlas.L("UI_WARFRONT_PATROL")
    if not front.phase then return patrol end
    local hordeAttacks = front.owner == "Alliance"
    local action
    if front.phase == "contribution" then
        action = atlas.L(hordeAttacks and "UI_HORDE_CONTRIBUTING" or "UI_ALLIANCE_CONTRIBUTING")
    else
        action = atlas.L(hordeAttacks and "UI_HORDE_SIEGE" or "UI_ALLIANCE_SIEGE")
    end
    action = atlas.warfrontLabel(hordeAttacks and "Horde" or "Alliance", action)
    return patrol and patrol .. " · " .. action or action
end

function atlas.sourceWindowStatus(key)
    if key == "glimmerogg" then return atlas.glimmeroggWindow() end
    if key == "beledar" then return beledarWindow() end
    if key == "kraulok" then return kraulokWindow() end
    if assaultMap[key] then return assaultWindow(key, assaultMap[key]) end
end

-- Retail AreaPOI (wago.tools/db2/AreaPOI). Different pins at the same
-- location mean different phases. A short phase is not the event period.
local activityPins = {
    communityFeast = { map = 2024, [7218] = "cooking", [7219] = "soon", [7220] = "served" },
    stormarion = { map = 2405, [8419] = "gather", [8421] = "prepare", [8422] = "defend" },
    stormsFury = { map = 2025, [7407] = "active" },
}

function atlas.activityRotationInfo(key)
    local pins = activityPins[key]
    if not pins then return end
    local api, current = C_AreaPoiInfo
    if key == "stormsFury" then
        local task = C_TaskQuest
        local active = task and task.IsActive and task.IsActive(74378)
        if readable(active) and active == true then
            local left = task.GetQuestTimeLeftSeconds and task.GetQuestTimeLeftSeconds(74378)
            if not number(left) or left > 0 then
                return { phase = "active", remaining = number(left) and left or nil }
            end
        end
    end
    if api then
        for _, name in ipairs({ "GetEventsForMap", "GetAreaPOIForMap" }) do
            for _, id in ipairs(dragonPOIs(api[name], pins.map)) do
                if number(id) and pins[id] then
                    local left = api.GetAreaPOISecondsLeft and api.GetAreaPOISecondsLeft(id)
                    if not number(left) or left > 0 then
                        if current and current.phase ~= pins[id] then return end
                        current = { phase = pins[id], remaining = number(left) and left or nil }
                    end
                end
            end
        end
    end
    if current then return current end
    -- A future entry is not an active event. Do not extrapolate a region's
    -- next start from the period alone when the server omits its schedule.
    local now = GetServerTime and GetServerTime()
    local getSchedule = C_EventScheduler and C_EventScheduler.GetScheduledEvents
    if not getSchedule or not number(now) or now == 0 then return end
    local events, upcoming = getSchedule()
    if not readable(events) or type(events) ~= "table" then return end
    for _, event in ipairs(events) do
        local id = readable(event) and type(event) == "table" and event.areaPoiID
        if number(id) and pins[id] and number(event.startTime) and number(event.endTime)
            and event.startTime < event.endTime and event.endTime > now then
            if event.startTime <= now then
                if current and current.phase ~= pins[id] then return end
                current = { phase = pins[id], remaining = event.endTime - now }
            elseif not upcoming or event.startTime - now < upcoming.remaining then
                upcoming = { phase = pins[id], remaining = event.startTime - now, upcoming = true }
            end
        end
    end
    return current or upcoming
end

local function islandPin(map, name, position, remaining)
    local pin = { map = map, remaining = remaining }
    if readable(name) and type(name) == "string" and name ~= "" and not name:find("[|\r\n]") then pin.name = name end
    if readable(position) and type(position) == "table" and number(position.x) and number(position.y)
        and position.x > 0 and position.x < 1 and position.y > 0 and position.y < 1 then
        pin.x, pin.y = position.x, position.y
    end
    return pin
end

-- Retail Vignette, Temple Patrol (wago.tools/db2/Vignette). Only nearby
-- patrols may be visible. The vignette has no expiry or next location.
local function templePatrols()
    local api = C_VignetteInfo
    if not (api and api.GetVignettes and api.GetVignetteInfo and api.GetVignettePosition) then return end
    local guids = api.GetVignettes()
    if not readable(guids) or type(guids) ~= "table" then return end
    local pins, seen = {}, {}
    for _, guid in ipairs(guids) do
        if readable(guid) and type(guid) == "string" and not seen[guid] then
            seen[guid] = true
            local info = api.GetVignetteInfo(guid)
            local id = readable(info) and type(info) == "table" and info.vignetteID
            if number(id) and (id == 7565 or id >= 7636 and id <= 7647)
                and readable(info.isDead) and not info.isDead
                and (readable(info.onWorldMap) and info.onWorldMap or readable(info.onMinimap) and info.onMinimap) then
                local position = api.GetVignettePosition(guid, 2509)
                local pin = islandPin(2509, info.name, position)
                if pin.x then pins[#pins + 1] = pin end
            end
        end
    end
    if #pins > 0 then return pins end
end

-- Retail AreaPOI 8936–8940 (Curse Surge), map 2512.
-- https://www.curseforge.com/wow/addons/curse-surges-timer/files/8750087
function atlas.islandRotationInfo(key)
    if key == "atalWatch" then return templePatrols() end
    if key ~= "spiralIsle" then return end
    local api, scheduler = C_AreaPoiInfo, C_EventScheduler
    local events = scheduler and scheduler.GetScheduledEvents and scheduler.GetScheduledEvents()
    local now = GetServerTime and GetServerTime()
    local current, remaining
    if readable(events) and type(events) == "table" and number(now) and now > 0 then
        for _, event in ipairs(events) do
            local id = readable(event) and type(event) == "table" and event.areaPoiID
            if number(id) and id >= 8936 and id <= 8940 and number(event.startTime) and number(event.endTime)
                and event.startTime <= now and now < event.endTime then
                if current and current ~= id then return end
                current, remaining = id, event.endTime - now
            end
        end
    end
    local pin
    if api and api.GetAreaPOIInfo then
        for id = current or 8936, current or 8940 do
            local info = api.GetAreaPOIInfo(2512, id)
            if readable(info) and type(info) == "table" and (current or readable(info.isCurrentEvent) and info.isCurrentEvent) then
                local left = remaining or (api.GetAreaPOISecondsLeft and api.GetAreaPOISecondsLeft(id))
                if not number(left) or left > 0 then
                    if pin then return end
                    pin = islandPin(2512, info.name, info.position, number(left) and left or nil)
                end
            end
        end
    end
    if pin then return { pin } end
    if current then return { { map = 2512, remaining = remaining } } end
end

local function guideLabel(value)
    if readable(value) and type(value) == "string" and value ~= "" and not value:find("[|\r\n]") then
        return value
    end
end
local function plain(text)
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        :gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", ""):gsub("|A.-|a", ""))
end
local function key(text)
    text = plain(text):gsub("\194\160", " "):gsub("\226\128\175", " "):match("^%s*(.-)%s*$")
    while true do
        local unquoted = text:match('^"(.-)"$') or text:match("^«(.-)»$")
            or text:match("^“(.-)”$") or text:match("^„(.-)”$") or text:match("^'(.-)'$") or text:match("^‘(.-)’$")
        if not unquoted then break end
        text = unquoted:match("^%s*(.-)%s*$")
    end
    -- In a Cyrillic locale %s can also match the second UTF-8 byte of Р.
    text = text:gsub("[ \t\r\n\f\v]+", " ")
    return atlas.searchKey(text)
end
local achievementPunctuation = { "«", "»", "“", "”", "„", "—", "–", "‑", "…" }
local function achievementAlias(text)
    for _, mark in ipairs(achievementPunctuation) do text = text:gsub(mark, " ") end
    return text:gsub("%p", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
end
local function achievementKey(text)
    return achievementAlias(key(text))
end
local function notify()
    if refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0, function()
        refreshQueued = false
        if atlas.refreshSourceDetails then atlas.refreshSourceDetails() end
        if mountQualitiesQueued then
            mountQualitiesQueued = false
            if atlas.refreshMountQualities then atlas.refreshMountQualities() end
        end
    end)
end

local function referenceName(kind, id)
    local names = atlas.referenceNames and atlas.referenceNames[kind]
    local row = names and names[id] or kind == "npc" and atlas.sourceNpcNames and atlas.sourceNpcNames[id]
    return row and (row.localized or row[atlas.getLocale() == "ruRU" and 1 or 2])
end

local questRetryTimes = {}
local function requestQuest(id, retry, prefetch)
    if not retry and not prefetch and questLoads[id] == "prefetch" then questLoads[id] = "pending"; return end
    if questLoads[id] == (retry and "retry" or nil) and C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        questLoads[id] = retry and "retryPending" or prefetch and "prefetch" or "pending"
        if retry then questRetryTimes[id] = GetTime() end
        C_QuestLog.RequestLoadQuestByID(id)
    end
end

-- Native names and their caches follow WoW even when PawAtlas uses another language.
local function clientLocale()
    return GetLocale and GetLocale() or atlas.getLocale()
end

local function cachedQuestTitle(id, title)
    if not (atlas.questTitleGaps and atlas.questTitleGaps[id]) or type(MountAtlasAccountDB) ~= "table" then return end
    local locale = clientLocale()
    local cache = MountAtlasAccountDB.questTitles
    local titles = type(cache) == "table" and cache[locale]
    local value = guideLabel(title or type(titles) == "table" and titles[id])
    if not value or #value > 512 or value:find("[%c{}]") or not value:find("%S")
        or value:match("#%d+$") or value == UNKNOWN or value == RETRIEVING_ITEM_INFO then return end
    if title then
        if type(cache) ~= "table" then cache = {}; MountAtlasAccountDB.questTitles = cache end
        if type(titles) ~= "table" then titles = {}; cache[locale] = titles end
        if titles[id] ~= title then
            titles[id] = title
            if atlas.catalogQuestNameLoaded then atlas.catalogQuestNameLoaded(id, title) end
        end
    end
    return value
end

local function nativeSourceQuestLink(id)
    local link = GetQuestLink and GetQuestLink(id)
    if readable(link) and type(link) == "string" and link:find("|Hquest:" .. id .. ":", 1, true) then
        local title = guideLabel(link:match("|h%[(.-)%]|h"))
        if title then
            cachedQuestTitle(id, title)
            return link
        end
    end
end

local function nativeQuestTitle(id, skipLog)
    local title
    if not skipLog and C_QuestLog and C_QuestLog.GetTitleForQuestID then
        title = guideLabel(C_QuestLog.GetTitleForQuestID(id))
    end
    -- World quests may be present in task data even when the log has no title.
    if not title and C_TaskQuest and C_TaskQuest.GetQuestInfoByQuestID then
        title = guideLabel(C_TaskQuest.GetQuestInfoByQuestID(id))
    end
    if title then cachedQuestTitle(id, title) end
    return title
end
atlas.nativeQuestTitle = nativeQuestTitle

-- A visible chain can outlive a lost load event or an early cache notification.
function atlas.retryMissingQuestTitle(id)
    if not number(id) or id <= 0 or nativeSourceQuestLink(id) or nativeQuestTitle(id) then return end
    local state = questLoads[id]
    if not (C_QuestLog and C_QuestLog.RequestLoadQuestByID) or state == "retry"
        or questRetryTimes[id] and GetTime() - questRetryTimes[id] < 5 then return end
    questLoads[id] = "retry"
    requestQuest(id, true)
end

function atlas.sourceQuestLink(id)
    if not number(id) or id <= 0 then return end
    local link = nativeSourceQuestLink(id)
    if link then
        questLoads[id] = nil
        return link
    end
    requestQuest(id)
end

-- The reference is only for display. A late client response always wins.
function atlas.questTitleBackup(id)
    return referenceName("quest", id) or cachedQuestTitle(id)
end

function atlas.sourceQuestReference(id, fallback)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return end
    local link = atlas.sourceQuestLink(id)
    if link then return link, true end
    local journal = C_QuestLog
    local title = nativeQuestTitle(id)
    local state = questLoads[id]
    if not title and state then waitForCardData("quest", id) end
    local label = title or atlas.questTitleBackup(id) or guideLabel(fallback)
    if label then
        local level = title and journal and journal.GetQuestDifficultyLevel and journal.GetQuestDifficultyLevel(id)
        return ("|cffffff00|Hquest:%d:%d|h[%s]|h|r"):format(id, number(level) and level or 0, label), title ~= nil
    end
end

function atlas.questPlaceholder(id)
    return atlas.L("SOURCE_QUEST_LABEL") .. " #" .. id
end

function atlas.guideQuestName(id, missing)
    local link, native = atlas.sourceQuestReference(id)
    if not native and missing then missing[id] = true end
    return link and link:match("|h%[(.-)%]|h") or atlas.questPlaceholder(id)
end

local function itemNameInLocale(locale, name, english, russian)
    if not readable(name) or type(name) ~= "string" or name == "" then return end
    local label = name:match("^%s*%[(.-)%]%s*$") or name
    if locale == "ruRU" and label:find("%a") and not label:find("[\128-\255]") then
        local englishLabel = english and (english:match("^%s*%[(.-)%]%s*$") or english)
        if label ~= name or label == englishLabel or not russian or russian:find("[\208\209]") then return end
    end
    return label
end

function atlas.itemDisplayName(record, nativeName)
    local english = atlas.getLocale() ~= "ruRU"
    local fallback = english and record.englishName or record.name
    local native = itemNameInLocale(clientLocale(), nativeName, record.englishName, record.name)
    return native or itemNameInLocale(atlas.getLocale(), fallback, record.englishName), native ~= nil
end

function atlas.itemReferenceName(id)
    return (ITEM or (atlas.getLocale() == "ruRU" and "Предмет" or "Item")) .. " #" .. id
end

local function requestSourceItem(id, retry, prefetch)
    if not retry and not prefetch and sourceItemLoads[id] == "prefetch" then sourceItemLoads[id] = "pending"; return end
    if sourceItemLoads[id] == (retry and "retry" or nil) and C_Item and C_Item.RequestLoadItemDataByID then
        sourceItemLoads[id] = retry and "retryPending" or prefetch and "prefetch" or "pending"
        C_Item.RequestLoadItemDataByID(id)
    end
end

local function sourceItemPending(id)
    local state = sourceItemLoads[id]
    return state == "pending" or state == "retry" or state == "retryPending"
end

local qualityRGB = {
    [0] = { 157, 157, 157 }, { 255, 255, 255 }, { 30, 255, 0 }, { 0, 112, 221 },
    { 163, 53, 238 }, { 255, 128, 0 }, { 230, 204, 128 }, { 0, 204, 255 }, { 0, 204, 255 },
}

function atlas.qualityColor(quality)
    if not number(quality) or not qualityRGB[quality] then return end
    local color = ColorManager and ColorManager.GetColorDataForItemQuality
        and ColorManager.GetColorDataForItemQuality(quality)
    if color and color.color then return color.color:GetRGB() end
    if C_Item and C_Item.GetItemQualityColor then
        local r, g, b = C_Item.GetItemQualityColor(quality)
        if number(r) and number(g) and number(b) then return r, g, b end
    end
    local fallback = qualityRGB[quality]
    return fallback[1] / 255, fallback[2] / 255, fallback[3] / 255
end

local function qualityPrefix(quality)
    local r, g, b = atlas.qualityColor(quality)
    if r then return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + .5), math.floor(g * 255 + .5), math.floor(b * 255 + .5)) end
end

function atlas.qualityText(text, quality)
    local prefix = qualityPrefix(quality)
    return prefix and prefix .. text .. "|r" or text
end

local itemDetails, itemLocale = {}, nil
local function readSourceItem(id)
    local locale = clientLocale()
    if itemLocale ~= locale then itemDetails, itemLocale = {}, locale end
    local cached = itemDetails[id]
    if cached then return cached.name, cached.link, cached.quality end
    local name, link, quality
    if C_Item and C_Item.GetItemInfo then name, link, quality = C_Item.GetItemInfo(id) end
    if not number(quality) and C_Item and C_Item.GetItemQualityByID then quality = C_Item.GetItemQualityByID(id) end
    if number(quality) and guideLabel(name) and itemNameInLocale(locale, name) and readable(link) and type(link) == "string"
        and tonumber(link:match("|Hitem:(%d+)[:|]")) == id then
        itemDetails[id] = { name = name, link = link, quality = quality }
    end
    return name, link, number(quality) and quality or nil
end

function atlas.sourceItemInfo(id)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return end
    local name, link, quality = readSourceItem(id)
    local missingName = not guideLabel(name)
    if missingName or quality == nil then
        requestSourceItem(id)
        if missingName and sourceItemPending(id) then waitForCardData("item", id) end
    end
    return name, link, quality
end

function atlas.mountDisplayQuality(id)
    local quality = atlas.mountQuality and atlas.mountQuality[id]
    if quality ~= nil then return quality end
    local records = atlas.mountRewardItems and atlas.mountRewardItems[id]
    if not records then return end
    local item
    for _, record in ipairs(records) do
        if item and item ~= record.item then return end
        item = record.item
    end
    if item then
        quality = select(3, readSourceItem(item))
        if quality == nil then
            requestSourceItem(item)
            if sourceItemPending(item) then
                waitForCardData("item", item)
                mountQualityItems[item] = true
            end
        end
        return quality
    end
end

local function itemLinkForID(link, id)
    return readable(link) and type(link) == "string" and tonumber(link:match("|Hitem:(%d+)[:|]")) == id
end

function atlas.trackCardItemLinks(text)
    if not cardDependencies then return end
    for rawID in text:gmatch("|Hitem:(%d+)") do
        local id = tonumber(rawID)
        if sourceItemPending(id) then
            local _, link = readSourceItem(id)
            if not itemLinkForID(link, id) then waitForCardData("item", id) end
        end
    end
end

function atlas.sourceItemReference(id, fallback)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return fallback end
    local name, link, quality = readSourceItem(id)
    local native = not fallback and guideLabel(name) or itemNameInLocale(clientLocale(), name, nil, fallback)
    local label = native or itemNameInLocale(atlas.getLocale(), fallback) or atlas.itemReferenceName(id)
    if itemLinkForID(link, id) then
        return (native or not fallback) and link or (link:gsub("|h.-|h", function() return "|h[" .. label .. "]|h" end, 1))
    end
    -- Keep the exact link usable while the client loads its name/quality.
    requestSourceItem(id)
    if sourceItemPending(id) then waitForCardData("item", id) end
    return atlas.qualityText("|Hitem:" .. id .. "|h[" .. label .. "]|h", quality)
end

function atlas.sourceItemLinks(text)
    text = text:gsub("{[iI][tT][eE][mM]:(%d+)}", function(id)
        return atlas.sourceItemReference(tonumber(id))
    end)
    return (text:gsub("{[iI][tT][eE][mM]:(%d+):([^{}]+)}", function(id, fallback)
        return atlas.sourceItemReference(tonumber(id), fallback)
    end))
end

local function validItemIcon(icon)
    return (number(icon) and icon > 0) or (readable(icon) and type(icon) == "string" and icon ~= "")
end

-- Decorate only rendered captions; the underlying item links stay suitable for chat.
function atlas.cardItemIcons(text)
    if not text:find("|Hitem:", 1, true) then return text end
    local parts, cursor = {}, 1
    while true do
        local first, last, link, rawID, caption = text:find("(|Hitem:(%d+)[^|]*|h)(.-)|h", cursor)
        if not first then break end
        local before, after = text:sub(cursor, first - 1), "|h"
        local id = tonumber(rawID)
        local label = plain(caption):gsub("|cn[%w_]+:", ""):gsub("^%s*%[%s*%]%s*$", "")
        if number(id) and id > 0 and label:find("%S") then
            local current = before:match("(|c%x%x%x%x%x%x%x%x)$") or before:match("(|cn[%w_]+:)$")
            local _, nativeLink, quality = atlas.sourceItemInfo(id)
            local nativePrefix = itemLinkForID(nativeLink, id)
                and (nativeLink:match("^(|c%x%x%x%x%x%x%x%x)|Hitem:") or nativeLink:match("^(|cn[%w_]+:)|Hitem:"))
            local prefix = nativePrefix or qualityPrefix(quality)
            if prefix and prefix ~= current and (not current or text:sub(last + 1, last + 2) == "|r") then
                if current then
                    before, last = before:sub(1, -#current - 1), last + 2
                end
                link, after = prefix .. link, after .. "|r"
            end
            local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
            if not validItemIcon(icon) and C_Item and C_Item.GetItemInfoInstant then
                icon = select(5, C_Item.GetItemInfoInstant(id))
            end
            if validItemIcon(icon) then
                local adjacent = before:gsub("|c%x%x%x%x%x%x%x%x$", ""):gsub("|cn[%w_]+:$", "")
                local texture = adjacent:match("|T([^:|]+)[^|]*|t%s*$")
                if not caption:find("|[TA]") and texture ~= tostring(icon) then
                    caption = "|T" .. icon .. ":16:16|t " .. caption
                end
            else
                requestSourceItem(id)
            end
        end
        parts[#parts + 1] = before .. link .. caption .. after
        cursor = last + 1
    end
    parts[#parts + 1] = text:sub(cursor)
    return table.concat(parts)
end

local function liveCraftSlots(recipeID, itemID)
    if not C_TradeSkillUI or not C_TradeSkillUI.GetRecipeSchematic then return end
    local recipe = C_TradeSkillUI.GetRecipeSchematic(recipeID, false)
    if not recipe or recipe.outputItemID ~= itemID then return end
    local slots = {}
    for _, slot in ipairs(recipe.reagentSlotSchematics or {}) do
        if slot.required and not slot.hiddenInCraftingForm then
            if not number(slot.quantityRequired) or slot.quantityRequired <= 0 then return end
            local choices = { slot.quantityRequired }
            for _, reagent in ipairs(slot.reagents or {}) do
                if not number(reagent.itemID) or reagent.itemID <= 0 then return end
                choices[#choices + 1] = reagent.itemID
            end
            if #choices == 1 then return end
            slots[#slots + 1] = choices
        end
    end
    if #slots > 0 then return slots end
end

function atlas.mountCraftReagentText(itemID)
    local recipeID = atlas.mountCraftRecipes[itemID]
    if not recipeID then return end
    local protoform = atlas.protoformMountRecipes[itemID]
    local fallback = protoform and protoform.slots or atlas.mountCraftFallbackSlots and atlas.mountCraftFallbackSlots[itemID]
    local slots = liveCraftSlots(recipeID, itemID)
    if fallback and (not slots or #slots < #fallback) then slots = fallback end
    if not slots then return end

    local lines = {}
    for _, slot in ipairs(slots) do
        local choices = {}
        for i = 2, #slot do
            local id = slot[i]
            local item = atlas.protoformReagentNames[id] or atlas.craftReagentInfo and atlas.craftReagentInfo[id]
            local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
            if not (readable(icon) and (type(icon) == "string" and icon ~= "" or number(icon) and icon > 0)) then
                icon = "Interface\\Icons\\" .. (item and item.icon or "INV_Misc_QuestionMark")
            end
            local link = atlas.sourceItemReference(id)
            choices[#choices + 1] = link:gsub("|h.-|h", ("|h|T%s:0:0|t|h"):format(icon), 1)
        end
        lines[#lines + 1] = slot[1] .. " " .. table.concat(choices, "/")
    end
    local anima = atlas.mountCraftAnima[itemID]
    if anima then
        local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(1813)
        local icon = info and info.iconFileID
        if not number(icon) or icon <= 0 then icon = "Interface\\Icons\\Spell_AnimaBastion_Orb.BLP" end
        lines[#lines + 1] = ("%d |Hcurrency:1813|h|T%s:0:0|t|h"):format(anima, icon)
    end
    return atlas.L("SOURCE_REAGENTS") .. ": " .. table.concat(lines, " + ")
end

local function guideAchievementReference(id, fallback)
    local link = atlas.nativeAchievementLink and atlas.nativeAchievementLink(id)
    if link then return link end
    local actualID, name
    if GetAchievementInfo then actualID, name = GetAchievementInfo(id) end
    local label = number(actualID) and actualID == id and guideLabel(name) or fallback or RETRIEVING_DATA or "…"
    if label then return ("|cffffff00|Hachievement:%d|h[%s]|h|r"):format(id, label) end
end

local inlineQuestPattern = "{quest:(%d+):?([^{}]*)}"
local inlineMissionPattern = "{mission:(%d+):([^{}]+)}"
local inlineJournalPattern = "{journal:(%d+):?([^{}]*)}"
function atlas.sourceInlineLinks(text)
    text = atlas.sourceItemLinks(text)
    text = atlas.covenantLabels(text)
    text = text:gsub("{achievement:(%d+)([^{}]*)}", function(rawID, tail)
        local id = tonumber(rawID)
        if number(id) and id > 0 and (tail == "" or tail:sub(1, 1) == ":") then
            return guideAchievementReference(id, guideLabel(tail:sub(2)))
        end
    end)
    text = text:gsub("{object:(%d+)([^{}]*)}", function(rawID, tail)
        local id = tonumber(rawID)
        if not number(id) or id <= 0 or (tail ~= "" and tail:sub(1, 1) ~= ":") then return end
        local name = guideLabel(tail:sub(2)) or referenceName("object", id)
        if name then return ("|cff65dbba|Hpawatlasobject:%d|h[%s]|h|r"):format(id, name) end
        return RETRIEVING_DATA or "…"
    end)
    text = text:gsub("{currency:(%d+):?([^{}]*)}", function(id, fallback)
        fallback = guideLabel(fallback) or referenceName("currency", tonumber(id)) or RETRIEVING_DATA or "…"
        local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(tonumber(id))
        local name = itemNameInLocale(clientLocale(), info and info.name, nil, fallback) or fallback
        local icon = info and info.iconFileID
        local texture = icon and ("|T%s:16:16|t "):format(icon) or ""
        return atlas.qualityText(("|Hcurrency:%s|h%s[%s]|h"):format(id, texture, name), info and info.quality)
    end)
    text = text:gsub("{faction:(%d+):?([^{}]*)}", function(rawID, caption)
        local id = tonumber(rawID)
        local info = C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(id)
        local name = guideLabel(caption) or guideLabel(readable(info) and info and info.name) or referenceName("faction", id)
        return ("|cff70c7ff|Hpawatlasfaction:%s|h[%s]|h|r"):format(rawID, name or RETRIEVING_DATA or "…")
    end)
    text = text:gsub(inlineQuestPattern, function(rawID, fallback)
        return atlas.sourceQuestReference(tonumber(rawID), guideLabel(fallback) or atlas.questPlaceholder(rawID)) or fallback
    end)
    text = text:gsub(inlineJournalPattern, function(rawID, fallback)
        local id = tonumber(rawID)
        local name = guideLabel(fallback) or referenceName("journal", id) or RETRIEVING_DATA or "…"
        return atlas.sourceJournalInstanceLink and atlas.sourceJournalInstanceLink(id, name, fallback == "") or name
    end)
    return (text:gsub(inlineMissionPattern, function(rawID, name)
        local id = tonumber(rawID)
        if id <= 0 or id == math.huge or name:find("[|\r\n]") then return name end
        return ("|cffffff00|Hpawatlasmission:%d|h[%s]|h|r"):format(id, name)
    end))
end
local function rememberKey(names, normalized, id)
    if names[normalized] == nil then names[normalized] = id
    elseif names[normalized] ~= id then names[normalized] = false end
end
local function remember(names, name, id)
    if type(name) == "string" and number(id) and id > 0 then rememberKey(names, key(name), id) end
end

-- Names in the mount journal can lag behind achievement renames. A reward item
-- mapped back to this mount is stronger evidence than a localized name match.
-- Ambiguous names/rewards stay unresolved; the scan never guesses an ID.
local function indexAchievements()
    if achievementScan or achievementReady or achievementRetryPending or achievementAttempts >= 3 or not GetCategoryList
        or not GetCategoryNumAchievements or not GetAchievementInfo then return end
    achievementAttempts = achievementAttempts + 1
    achievementScan = true
    achievementNames, achievementAliases, achievementRewards, achievementIcons = {}, {}, {}, {}
    local categories, categorySeen = {}, {}
    local function addCategories(list)
        if type(list) ~= "table" then return end
        for _, category in ipairs(list) do
            if number(category) and not categorySeen[category] then
                categories[#categories + 1] = category
                categorySeen[category] = true
            end
        end
    end
    local initialized = false
    local categoryIndex, index, count = 1, 1
    local related, queued, seen, incomplete, recorded = {}, {}, {}, false, 0
    local function queueRelated(id)
        if not number(id) or id <= 0 or seen[id] or queued[id] then return end
        related[#related + 1] = id
        queued[id] = true
    end
    local function record(id, name, icon, statistic)
        if not number(id) or not readable(name) or type(name) ~= "string" or name == "" then incomplete = true; return end
        if seen[id] then return end
        seen[id] = true
        if id <= 0 or (readable(statistic) and statistic == true) then return end
        recorded = recorded + 1
        local normalized = key(name)
        rememberKey(achievementNames, normalized, id)
        rememberKey(achievementAliases, achievementAlias(normalized), id)
        if readable(icon) then achievementIcons[id] = icon end
        if C_AchievementInfo and C_AchievementInfo.GetRewardItemID and C_MountJournal and C_MountJournal.GetMountFromItem then
            local itemID = C_AchievementInfo.GetRewardItemID(id)
            local mountID = number(itemID) and itemID > 0 and C_MountJournal.GetMountFromItem(itemID)
            if number(mountID) and mountID > 0 then
                if achievementRewards[mountID] == nil then achievementRewards[mountID] = id
                elseif achievementRewards[mountID] ~= id then achievementRewards[mountID] = false end
            end
        end
        if GetPreviousAchievement then queueRelated(GetPreviousAchievement(id)) end
        if GetNextAchievement then queueRelated(GetNextAchievement(id)) end
        if C_AchievementInfo and C_AchievementInfo.GetSupercedingAchievements then
            for _, replacement in ipairs(C_AchievementInfo.GetSupercedingAchievements(id) or {}) do
                queueRelated(replacement)
            end
        end
    end
    local function step()
        local remaining = 20
        local started = debugprofilestop and debugprofilestop()
        if not initialized then
            -- Requesting categories can initialize the native achievement
            -- cache. Begin discovery after the mount card has rendered.
            initialized = true
            addCategories(GetCategoryList())
            if GetGuildCategoryList then addCategories(GetGuildCategoryList()) end
            if started and debugprofilestop() - started >= 2 then C_Timer.After(0, step); return end
        end
        while (categoryIndex <= #categories or #related > 0) and remaining > 0 do
            if #related > 0 then
                local id = table.remove(related)
                if not seen[id] then
                    local actualID, name, _, _, _, _, _, _, _, icon, _, _, _, _, statistic = GetAchievementInfo(id)
                    if readable(actualID) and actualID == id then record(id, name, icon, statistic) else incomplete = true end
                end
            else
                local category = categories[categoryIndex]
                if count == nil then count = GetCategoryNumAchievements(category) end
                if not number(count) then incomplete = true end
                if not number(count) or index > count then
                    categoryIndex, index = categoryIndex + 1, 1
                    count = nil
                else
                    local id, name, _, _, _, _, _, _, _, icon, _, _, _, _, statistic = GetAchievementInfo(category, index)
                    record(id, name, icon, statistic)
                    index = index + 1
                end
            end
            remaining = remaining - 1
            -- Native queries can be expensive on the first visit. Yield by
            -- elapsed time as well as count, keeping input/hover responsive.
            if started and debugprofilestop() - started >= 2 then break end
        end
        if categoryIndex <= #categories or #related > 0 then C_Timer.After(0, step)
        else
            achievementScan, achievementReady = false, not achievementRescan and not incomplete and recorded > 0
            notify()
            if (achievementRescan or incomplete or recorded == 0) and achievementAttempts < 3 then
                achievementRetryPending = true
                C_Timer.After(2, function()
                    achievementRetryPending, achievementReady = false, false
                    indexAchievements()
                end)
            end
            achievementRescan = false
        end
    end
    C_Timer.After(0, step)
end

local function indexFactions()
    local api = C_Reputation
    local canReadReputations = api and api.GetNumFactions and api.GetFactionDataByIndex
    local major = C_MajorFactions
    if factionScan or not (canReadReputations or major and major.GetMajorFactionIDs and major.GetMajorFactionData) then return end
    factionScan = true
    local expanded = {}
    local oldLegacy = canReadReputations and api.AreLegacyReputationsShown and api.AreLegacyReputationsShown()
    local changedLegacy = oldLegacy == false and api.SetLegacyReputationsShown ~= nil
    -- Expand only while taking the snapshot, then restore the previous UI state,
    -- including after an API failure. No reputation window is opened.
    local ok = pcall(function()
        if changedLegacy then api.SetLegacyReputationsShown(true) end
        local i = 1
        while canReadReputations and i <= api.GetNumFactions() do
            local info = api.GetFactionDataByIndex(i)
            if info then
                remember(factionNames, info.name, info.factionID)
                if info.isHeader and info.isCollapsed and api.ExpandFactionHeader and api.CollapseFactionHeader then
                    expanded[#expanded + 1] = i
                    api.ExpandFactionHeader(i)
                end
            end
            i = i + 1
        end
        if major and major.GetMajorFactionIDs and major.GetMajorFactionData then
            for _, id in ipairs(major.GetMajorFactionIDs() or {}) do
                local info = major.GetMajorFactionData(id)
                if info and readable(info.name) then
                    remember(majorFactionNames, info.name, id)
                    remember(factionNames, info.name, id)
                end
            end
        end
    end)
    for i = #expanded, 1, -1 do pcall(api.CollapseFactionHeader, expanded[i]) end
    if changedLegacy then pcall(api.SetLegacyReputationsShown, oldLegacy) end
    factionScan = false
    factionIndexed = ok
    quietFactionUntil = GetTime() + .5
end

local function majorFactionData(id)
    return id and C_MajorFactions and C_MajorFactions.GetMajorFactionData and C_MajorFactions.GetMajorFactionData(id)
end

local function renownLevel(id)
    local info = majorFactionData(id)
    if info and readable(info.isUnlocked) and info.isUnlocked == true and number(info.renownLevel)
        and info.renownLevel % 1 == 0 then
        return info.renownLevel
    end
end

function atlas.appendMajorRenown(source, requirement)
    for line in source:gmatch("[^\n]+") do
        local label = atlas.sourceHeading(line:match("^%s*([^:]+):"))
        if label == "Известность" or label == "Renown" then return source end
    end
    local faction = requirement.faction
    local info = majorFactionData(faction.id)
    local name = info and readable(info.name) and type(info.name) == "string" and info.name ~= "" and info.name
        or atlas.dataName(faction)
    local fields = ("%s: %s\n%s: %d"):format(atlas.L("SOURCE_FACTION"), name, atlas.L("SOURCE_RENOWN"), requirement.level)
    return source ~= "" and source .. "\n" .. fields or fields
end

local function reputation(id)
    local level = renownLevel(id)
    if level then return { label = atlas.L("SOURCE_RENOWN_LEVEL", level) } end
    local api, info = C_Reputation
    if api then
        if id == 1168 and api.GetGuildFactionData then info = api.GetGuildFactionData()
        elseif api.GetFactionDataByID then info = api.GetFactionDataByID(id) end
    end
    local name = info and readable(info.name) and type(info.name) == "string" and info.name ~= "" and info.name or nil
    if C_GossipInfo and C_GossipInfo.GetFriendshipReputation then
        local friendship = C_GossipInfo.GetFriendshipReputation(id)
        if friendship and number(friendship.friendshipFactionID) and friendship.friendshipFactionID > 0
            and readable(friendship.reaction) and type(friendship.reaction) == "string"
            and friendship.reaction ~= "" then
            local ranks = C_GossipInfo.GetFriendshipReputationRanks and C_GossipInfo.GetFriendshipReputationRanks(friendship.friendshipFactionID)
            name = name or readable(friendship.name) and type(friendship.name) == "string" and friendship.name ~= "" and friendship.name or nil
            return { label = friendship.reaction, rank = ranks and number(ranks.currentLevel) and ranks.currentLevel, name = name }
        end
    end
    if info and number(info.reaction) then
        local labels = { "SOURCE_HATED", "SOURCE_HOSTILE", "SOURCE_UNFRIENDLY", "SOURCE_NEUTRAL", "SOURCE_FRIENDLY", "SOURCE_HONORED", "SOURCE_REVERED", "SOURCE_EXALTED" }
        return { label = labels[info.reaction] and atlas.L(labels[info.reaction]), standing = info.reaction, name = name }
    end
end

-- Match Blizzard's completed objective: native check and muted text, while
-- missing requirements remain readable. Unknown data is never a failed goal.
local complete = " |A:ui-questtracker-tracker-check:14:14:0:2|a"
local function objectiveLine(text, state)
    if state == nil then return text end
    local color = state and "999999" or "efe9da"
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return "|cff" .. color .. text .. "|r" .. (state and complete or "")
end
local guideNpcNames, guideNpcRetryAt, pendingGuideNpcs = {}, {}, {}
local pendingEventNpcs, pendingSourceNpcs = {}, {}
local guideNpcRetryQueued = false

local function readableTooltipTable(value)
    return readable(value) and type(value) == "table" and (not canaccesstable or canaccesstable(value))
end

local function lookupGuideNpcName(id)
    -- A unit hyperlink asks the client for the creature name without a visible tooltip.
    local getHyperlink = C_TooltipInfo and C_TooltipInfo.GetHyperlink
    if not getHyperlink then return end
    local ok, tooltip = pcall(getHyperlink, ("unit:Creature-0-0-0-0-%d-0000000000"):format(id))
    if not ok or not readableTooltipTable(tooltip) then return end
    local lines = tooltip.lines
    if not readableTooltipTable(lines) then return end
    local line = lines[1]
    if not readableTooltipTable(line) then return end
    local name = guideLabel(line.leftText)
    if name and name ~= UNKNOWN and name ~= UNKNOWNOBJECT and name ~= RETRIEVING_DATA then
        guideNpcNames[id], guideNpcRetryAt[id] = name, nil
        if atlas.catalogNpcNameLoaded then atlas.catalogNpcNameLoaded(id, name) end
        return name
    end
end

local function retryGuideNpcNames()
    local loaded = {}
    local eventSettled, sourceChanged = false, false
    for id, retries in pairs(pendingGuideNpcs) do
        if lookupGuideNpcName(id) then
            pendingGuideNpcs[id] = nil
            loaded[#loaded + 1] = id
            if pendingSourceNpcs[id] then sourceChanged = true end
        elseif retries > 1 then
            pendingGuideNpcs[id] = retries - 1
        else
            pendingGuideNpcs[id] = nil
            guideNpcRetryAt[id] = GetTime() + 30
        end
        if pendingEventNpcs[id] and not pendingGuideNpcs[id] then
            pendingEventNpcs[id], eventSettled = nil, true
        end
        if not pendingGuideNpcs[id] then pendingSourceNpcs[id] = nil end
    end
    guideNpcRetryQueued = next(pendingGuideNpcs) ~= nil
    if guideNpcRetryQueued then C_Timer.After(0.5, retryGuideNpcNames) end
    if atlas.guideEntityLoaded then
        for _, id in ipairs(loaded) do atlas.guideEntityLoaded("npc", id) end
    end
    if eventSettled and atlas.eventSourceNamesReady then atlas.eventSourceNamesReady()
    elseif sourceChanged and atlas.refreshDetails then atlas.refreshDetails(true) end
end

local function guideGameNpcName(id)
    local name = guideNpcNames[id]
    if not name and C_TooltipInfo and C_TooltipInfo.GetHyperlink and not pendingGuideNpcs[id]
        and (not guideNpcRetryAt[id] or GetTime() >= guideNpcRetryAt[id]) then
        name = lookupGuideNpcName(id)
        if not name then
            pendingGuideNpcs[id] = 6
            if not guideNpcRetryQueued then
                guideNpcRetryQueued = true
                C_Timer.After(0.5, retryGuideNpcNames)
            end
        end
    end
    if cardDependencies and pendingGuideNpcs[id] then pendingSourceNpcs[id] = true end
    return name
end

local function guideNpcFallback(id, name, englishName)
    local record = (atlas.questGiverNames or {})[id]
    return atlas.fieldCaption(name, englishName)
        or record and atlas.fieldCaption(record.name, record.englishName) or referenceName("npc", id)
end

function atlas.eventCreatureName(id)
    if not number(id) or id == 0 then return end
    local name = guideGameNpcName(id)
    if pendingGuideNpcs[id] then pendingEventNpcs[id] = true end
    return name, pendingEventNpcs[id]
end

function atlas.sourceNpcLabel(id, fallback)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return fallback end
    local name = guideGameNpcName(id)
    if pendingGuideNpcs[id] then pendingSourceNpcs[id] = true end
    return name or fallback or guideNpcFallback(id)
end

local function sameCaption(left, right)
    return left and right and (left == right or atlas.searchKey(left) == atlas.searchKey(right))
end

function atlas.pointTargetLabel(point, fallback)
    if not point then return fallback end
    if point.questID then return atlas.guideQuestName(point.questID) end
    local target = fallback or atlas.fieldCaption(point.boss, point.englishBoss) or point.name
    if not point.npc or point.entrance then return target end
    local npcName = atlas.fieldCaption(point.npcName, point.englishNpcName)
    if point.npcName or point.englishNpcName then
        -- A creature can stand at a separately named tavern, chest or meeting point.
        if target and not sameCaption(target, point.npcName) and not sameCaption(target, point.englishNpcName) then return target end
        if point.phasedNpcName then return npcName or target end
    end
    return atlas.sourceNpcLabel(point.npc, target or npcName)
end

function atlas.guideNpcName(point)
    local id = point and point.npc
    if not number(id) or id == 0 or id % 1 ~= 0 then return end
    -- The same creature ID can have a different name during a specific quest phase.
    if point.phasedNpcName then
        local name = atlas.fieldCaption(point.npcName, point.englishNpcName)
        if guideLabel(name) then return name end
    end
    return guideGameNpcName(id) or guideNpcFallback(id, point.npcName, point.englishNpcName)
end

function atlas.guideZoneName(id, translatedName)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return end
    local name = atlas.mapName and atlas.mapName(id, true)
    if guideLabel(name) then return name end
    if translatedName then return translatedName end
    local row = (atlas.sourceUiMaps or {})[id]
    return row and atlas.fieldCaption(row[1], row[2])
end

local function displayFallback(caption, formatFallback)
    return caption and formatFallback and formatFallback(caption) or caption
end

function atlas.sourcePlaceLabel(id, fallback, englishFallback, formatFallback)
    local caption = atlas.fieldCaption(fallback, englishFallback)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return displayFallback(caption, formatFallback) end
    local row = (atlas.sourceUiMaps or {})[id]
    -- DB2 only has RU/EN. Identify a translated map by its full English name,
    -- leaving authored subzones and route qualifiers intact.
    if row and caption ~= englishFallback and atlas.getLocale() ~= "ruRU" and sameCaption(englishFallback, row[2]) then
        return atlas.guideZoneName(id, caption)
    end
    local name = atlas.guideZoneName(id)
    if not caption or caption == "" then return name end
    if caption == name then return name end
    if not name or not row then return displayFallback(caption, formatFallback) end
    if sameCaption(caption, row[1]) or sameCaption(caption, row[2]) then return name end
    if caption:find(" · ", 1, true) then
        -- A complete instance and wing can have a single dictionary entry.
        caption = displayFallback(caption, formatFallback)
        local parts = {}
        for part in (caption .. " · "):gmatch("(.-) · ") do
            local matches = sameCaption(part, row[1]) or sameCaption(part, row[2])
            parts[#parts + 1] = matches and name or #parts == 0 and displayFallback(part, formatFallback) or part
        end
        return table.concat(parts, " · ")
    end
    return displayFallback(caption, formatFallback)
end

local function guideZoneReference(id, caption)
    -- Authored captions can contain grammatical inflection or narrow the map to a subzone.
    local label = atlas.sourcePlaceLabel(id, caption)
    if label then return ("|cff74c7e8|Hpawatlaszone:%d|h%s|h|r"):format(id, label) end
end

local function guideSpellName(id, fallback, withLink, prefetch)
    local api = C_Spell
    local name = api and api.GetSpellName and guideLabel(api.GetSpellName(id))
    if withLink or not name then
        if not prefetch and spellLoads[id] == "prefetch" then
            spellLoads[id] = "pending"
        elseif not spellLoads[id] and api and api.RequestLoadSpellData then
            spellLoads[id] = prefetch and "prefetch" or "pending"
            api.RequestLoadSpellData(id)
        end
        if not prefetch and spellLoads[id] == "pending" then waitForCardData("spell", id) end
    end
    return name or fallback
end

local function guideSpellLink(id)
    local link = C_Spell and C_Spell.GetSpellLink and C_Spell.GetSpellLink(id)
    if readable(link) and type(link) == "string" and tonumber(link:match("|Hspell:(%d+)[^|]*|h")) == id then return link end
end

function atlas.sourceSpellReference(id, fallback, mountName)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return end
    local link = guideSpellLink(id)
    if link then
        if not mountName then return link end
        return (link:gsub("(|h)%[.-%]|h", function(start) return start .. "[" .. mountName .. "]|h" end, 1))
    end
    local spellName = guideSpellName(id, fallback, true)
    local label = mountName or guideLabel(spellName) or RETRIEVING_DATA or "…"
    if label then return ("|cff71d5ff|Hspell:%d|h[%s]|h|r"):format(id, label) end
end

local function guideMountData(id)
    local name, spell
    if C_MountJournal and C_MountJournal.GetMountInfoByID then
        name, spell = C_MountJournal.GetMountInfoByID(id)
    end
    local mount = atlas.mountByID and atlas.mountByID(id)
    return guideLabel(name), number(spell) and spell > 0 and spell or mount and mount.spell, mount
end

local function guideMountReference(id, fallback)
    local name, spellID, mount = guideMountData(id)
    fallback = fallback or (mount and guideLabel(atlas.displayMountName(mount)))
    if spellID and spellID > 0 then return atlas.sourceSpellReference(spellID, fallback, name) end
    local label = name or fallback or RETRIEVING_DATA
    if label then return "[" .. label .. "]" end
end

-- Stories can share the same asset. Count each criterion and resolve named tips by client criteriaID.
function atlas.delveStoryProgress(id)
    if not number(id) or id == 0 or not GetAchievementNumCriteria or not GetAchievementCriteriaInfo then return end
    local ok, total = pcall(GetAchievementNumCriteria, id)
    if not ok or not number(total) or total < 1 then return end
    local progress = { completed = 0, lines = {}, names = {} }
    for i = 1, total do
        local valid, name, _, done, _, _, _, _, _, _, criterion = pcall(GetAchievementCriteriaInfo, id, i)
        if not valid or not guideLabel(name) or name == RETRIEVING_DATA
            or not readable(done) or type(done) ~= "boolean" then return end
        if done then progress.completed = progress.completed + 1 end
        progress.lines[i] = objectiveLine(name, done)
        if number(criterion) and criterion > 0 then progress.names[criterion] = name end
    end
    return progress
end

local guideReferences = {
    mount = guideMountReference, spell = atlas.sourceSpellReference,
    spellName = guideSpellName, zone = guideZoneReference,
    story = function(id, criterion)
        local progress = atlas.delveStoryProgress(id)
        return progress and progress.names[tonumber(criterion)]
    end,
}

local function coinLink(copper, caption)
    if not number(copper) or copper >= 2 ^ 53 then return caption end
    return ("|Hpawatlascoin:%.0f|h%s|h"):format(copper, caption)
end

local function guideLinks(mountID, text, points)
    -- Localize existing achievement links while preserving their surrounding formatting.
    text = text:gsub("(|Hachievement:(%d+)[^|]*|h)%[([^|\r\n]-)%]|h", function(_, id, caption)
        local link = guideAchievementReference(tonumber(id), guideLabel(caption))
        return link and link:match("|H[^|]*|h.-|h")
    end)
    text = text:gsub("{(%a+):(%d+)([^{}]*)}", function(kind, rawID, tail)
        local reference, id = guideReferences[kind], tonumber(rawID)
        if reference and number(id) and id > 0 and (tail == "" or tail:sub(1, 1) == ":") then
            return reference(id, guideLabel(tail:sub(2))) or RETRIEVING_DATA or "…"
        end
    end)
    text = atlas.sourceInlineLinks(text)
    text = text:gsub("{side:(%a+)} ?", sideIcon)
    text = text:gsub("{gold:(%d+)}", function(amount)
        return coinLink(tonumber(amount) * 10000, amount .. " |TInterface\\MoneyFrame\\UI-GoldIcon:14:14|t")
    end)
    -- Keep one marker when the author already placed it after the NPC name.
    text = text:gsub("({npc:(%d+):?[^{}]*})([^{}\n.!?;]-) +{point:%2}", function(token, index, words)
        if points and points[tonumber(index)] then return token .. words end
    end)
    text = text:gsub("{npc:(%d+):?([^{}|]*)}", function(index, fallback)
        local point = points and points[tonumber(index)]
        local marker = point and ("{point:" .. index .. "}") or ""
        local name = atlas.guideNpcName(point) or fallback
        if name == "" then
            if point and point.npc then return (RETRIEVING_DATA or "…") .. " " .. marker end
            return marker
        end
        local link = ("|cff74c7e8|Hpawatlasnpc:%d:%s|h%s|h|r"):format(mountID, index, name)
        return point and (link .. " " .. marker) or link
    end)
    text = text:gsub("{npcIDs:([%d,]+):([^{}|]+)}", function(ids, fallback)
        -- Each alternative has the same displayed name in this guide language.
        local first, name
        for raw in ids:gmatch("%d+") do
            local id = tonumber(raw)
            if number(id) and id > 0 then
                first = first or id
                name = guideGameNpcName(id)
                if name then first = id; break end
            end
        end
        if not first then return fallback end
        return ("|cff74c7e8|Hpawatlasnpcid:%d:%d|h%s|h|r"):format(mountID, first, name or fallback)
    end)
    text = text:gsub("{npcID:(%d+):?([^{}|]*)}", function(rawID, fallback)
        local id = tonumber(rawID)
        if not number(id) or id == 0 then return "" end
        local name = guideGameNpcName(id) or (fallback ~= "" and fallback) or guideNpcFallback(id)
        if not name then return RETRIEVING_DATA or "…" end
        return ("|cff74c7e8|Hpawatlasnpcid:%d:%d|h%s|h|r"):format(mountID, id, name)
    end)
    if points then
        text = text:gsub("{point:(%d+)}", function(index)
            local point = points[tonumber(index)]
            local format = point.approximate and "≈ %.0f, %.0f" or "%.1f, %.1f"
            return ("|cffffd200|Hpawatlaspoint:%d:%s|h|A:Waypoint-MapPin-Untracked:16:16|a %s|h|r")
                :format(mountID, index, format:format(point.x * 100, point.y * 100))
        end)
    end
    return text
end

function atlas.sourceMountGuide(mount, choice)
    if choice and choice.quantumCourser then return end
    local guide = atlas.mountGuides and atlas.mountGuides[mount.id]
    if not guide or guide.spell ~= mount.spell then return end
    if guide.byFaction then
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        if readable(faction) then guide = guide.byFaction[faction] or guide end
    end
    if guide.byCovenant then return guide.byCovenant[choice and choice.covenantVariant] end
    return guide
end

function atlas.mountGuidePoints(mount)
    local guide = atlas.mountGuides[mount.id]
    if not guide or guide.spell ~= mount.spell then return end
    if guide.points then return guide.points end
    local note = atlas.acquisitionNotes[mount.id]
    return note and note.spell == mount.spell and note.points
end

function atlas.sourceGuideText(mount, text, points)
    return atlas.cardItemIcons(guideLinks(mount.id, text, points))
end

local function guideSectionSource(section)
    local localized, english = section.text or section.introText, section.englishText or section.englishIntroText
    return atlas.getLocale() == "enUS" and english or localized or english
end

function atlas.mountGuideSectionText(mount, section)
    return atlas.sourceGuideText(mount, guideSectionSource(section), atlas.mountGuidePoints(mount))
end

function atlas.mountGuideSectionTitle(section, points)
    if section.titleMap then return atlas.guideZoneName(section.titleMap) end
    if section.npcTitle then return atlas.guideNpcName(points and points[section.point]) end
    return atlas.covenantLabels(atlas.getLocale() == "enUS" and section.englishTitle or section.title)
end

function atlas.forEachMountGuideReference(section, points, visit)
    local text = type(section) == "string" and section or guideSectionSource(section)
    if type(text) ~= "string" then return end
    local function add(kind, id, point, alias)
        id = tonumber(id)
        if number(id) and id > 0 then visit(kind, id, point, alias ~= "" and alias or nil) end
    end
    for kind, ids, alias in text:gmatch("{(%a+):([%d,]+):?([^{}]*)}") do
        kind = kind:lower()
        if kind == "npc" then
            local point = points and points[tonumber(ids)]
            if point then add("npc", point.npc, point, alias) end
        elseif kind == "npcids" then
            for id in ids:gmatch("%d+") do add("npc", id, nil, alias) end
        else
            if kind == "npcid" then kind = "npc"
            elseif kind == "story" then kind, alias = "achievement", nil
            elseif kind == "spellname" then kind = "spell" end
            add(kind, ids, nil, alias)
        end
    end
    for kind, id, pos in text:gmatch("|H(%a+):(%d+)()[:|]") do
        local label = text:match("^[^|]*|h(.-)|h", pos)
        if label then label = label:gsub("|T.-|t", ""):match("^%s*%[?(.-)%]?%s*$") end
        add(kind:lower(), id, nil, label)
    end
end

local function prefetchSpell(id)
    if number(id) and id > 0 and not guideSpellLink(id) then guideSpellName(id, nil, true, true) end
end

local prefetchReference = {
    item = function(id)
        local name, link, quality = readSourceItem(id)
        if not itemLinkForID(link, id) or not guideLabel(name) or quality == nil then requestSourceItem(id, nil, true) end
    end,
    quest = function(id)
        if C_QuestLog and not nativeSourceQuestLink(id) and not nativeQuestTitle(id) then
            requestQuest(id, nil, true)
        end
    end,
    spell = prefetchSpell,
    mount = function(id) prefetchSpell(select(2, guideMountData(id))) end,
    zone = atlas.guideZoneName,
    achievement = guideAchievementReference,
    currency = function(id)
        if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then C_CurrencyInfo.GetCurrencyInfo(id) end
    end,
}
local prefetchGuide, prefetchTimerPending
local prefetchInterval, prefetchBatch, prefetchNpcDelay = .1, 4, 5

local function collectPrefetchReferences(state, section, progress)
    local references = {}
    local function add(kind, id, point)
        if not number(id) or id <= 0 or id % 1 ~= 0 or (not prefetchReference[kind] and kind ~= "npc") then return end
        if point and point.phasedNpcName and guideLabel(state.locale == "ruRU" and point.npcName or point.englishNpcName) then return end
        local seen = state.seen[kind] or {}
        if seen[id] then return end
        state.seen[kind], seen[id] = seen, true
        references[#references + 1] = { kind = kind, id = id }
    end
    if progress then
        if section.progressQuest then add("quest", section.progressQuest.id) end
        for _, alternative in ipairs(section.progressAlternatives or {}) do
            if alternative.progressQuest then add("quest", alternative.progressQuest.id) end
        end
    else
        atlas.forEachMountGuideReference(section, state.points, add)
    end
    state.references, state.referenceIndex = references, 1
end

local function prefetchNpc(state, id, retry)
    if guideNpcNames[id] or pendingGuideNpcs[id] or not (C_TooltipInfo and C_TooltipInfo.GetHyperlink) then return end
    if lookupGuideNpcName(id) then
        if state == prefetchGuide and atlas.guideEntityLoaded then atlas.guideEntityLoaded("npc", id) end
    elseif not retry then
        -- Keep speculative NPC lookups separate from the foreground retry loop.
        state.npcRetries[#state.npcRetries + 1] = { id = id, tick = state.tick + prefetchNpcDelay }
    end
end

local function stepGuidePrefetch(state)
    local npc = state.npcRetries[1]
    if npc and npc.tick <= state.tick then
        table.remove(state.npcRetries, 1)
        prefetchNpc(state, npc.id, true)
        return true
    end
    local reference = state.references[state.referenceIndex]
    if reference then
        state.referenceIndex = state.referenceIndex + 1
        if reference.kind == "npc" then prefetchNpc(state, reference.id)
        else prefetchReference[reference.kind](reference.id) end
        return true
    end
    local progress = state.progress and state.progress[state.progressIndex]
    if progress then
        state.progressIndex = state.progressIndex + 1
        collectPrefetchReferences(state, progress, true)
        return true
    end
    if state.introduction then
        collectPrefetchReferences(state, state.introduction)
        state.introduction = nil
        return true
    end
    local section = state.guide and state.guide.sections[state.sectionIndex]
    if section then
        state.sectionIndex = state.sectionIndex + 1
        collectPrefetchReferences(state, section)
        return true
    end
    if not npc then
        state.finished = true
        state.seen, state.points, state.references, state.npcRetries = nil, nil, nil, nil
    end
end

local function queueGuidePrefetch()
    if prefetchTimerPending or not prefetchGuide or prefetchGuide.finished then return end
    prefetchTimerPending = true
    C_Timer.After(prefetchInterval, function()
        prefetchTimerPending = false
        local state = prefetchGuide
        if not state or state.finished then return end
        state.tick = state.tick + 1
        for _ = 1, prefetchBatch do
            if state ~= prefetchGuide or not stepGuidePrefetch(state) then break end
        end
        queueGuidePrefetch()
    end)
end

function atlas.prefetchMountGuide(mount, progressView, choice)
    if not mount or not (C_Timer and C_Timer.After) then prefetchGuide = nil; return end
    local guide = atlas.sourceMountGuide(mount, choice)
    if guide and not guide.sections then guide = nil end
    local progress = progressView and progressView.sections
    if not guide and not progress then prefetchGuide = nil; return end
    local locale = atlas.getLocale()
    local active = prefetchGuide
    if active and active.id == mount.id and active.spell == mount.spell and active.locale == locale
        and active.guide == guide and active.progress == progress then return end
    prefetchGuide = { id = mount.id, spell = mount.spell, locale = locale, guide = guide, progress = progress,
        points = guide and (guide.points or atlas.acquisitionNotes and atlas.mountGuidePoints(mount)),
        introduction = guide and guide.collection, progressIndex = 1, sectionIndex = 1, referenceIndex = 1,
        references = {}, seen = {}, npcRetries = {}, tick = 0 }
    queueGuidePrefetch()
end

function atlas.heldItemForMount(id)
    local stage = atlas.attemptStages[id] and atlas.attemptStages[id].item or atlas.lootItems[id]
    if stage and atlas.heldItemNotes[stage.item] then return stage end
end

local function bagItemCount(item)
    if not (C_Item and C_Item.GetItemCount) then return end
    local ok, count = pcall(C_Item.GetItemCount, item, false, false, false, false)
    if ok and number(count) then return count end
end

local function inBags(item, required)
    local count = bagItemCount(item)
    return count ~= nil and count >= (required or 1)
end

atlas.hasBagItem = inBags

-- A quest can track virtual items without bag slots. Use the single matching
-- objective from this character's active quest, never add it to bag contents.
function atlas.questItemCount(goal)
    local held = bagItemCount(goal.item)
    local log = C_QuestLog
    if held and held > 0 or not (log and log.IsOnQuest and log.GetQuestObjectives) then return held end
    local ok, active = pcall(log.IsOnQuest, goal.quest)
    if not ok or not readable(active) or active ~= true then return held end
    local loaded, objectives = pcall(log.GetQuestObjectives, goal.quest)
    if not loaded or not readableTooltipTable(objectives) then return held end
    local found
    for _, objective in ipairs(objectives) do
        if readableTooltipTable(objective) and number(objective.numRequired) and objective.numRequired == goal.required then
            if found or not number(objective.numFulfilled) then return held end
            found = objective.numFulfilled
        end
    end
    return found or held
end

-- Korthia stores deliveries in objective zero of a hidden personal quest.
-- Spending or losing a reagent is never evidence of a delivery.
function atlas.actionGoalCount(goal, required)
    if atlas.questProgressStepCompleted(goal.id, false) then return required end
    if not GetQuestObjectiveInfo then return end
    local ok, _, _, _, count = pcall(GetQuestObjectiveInfo, goal.id, 0, false)
    if ok and number(count) and count <= required and count % 1 == 0 then return count end
end

-- Only expose tracked vendor costs on their purchase route. Quest items use
-- the same personal count as the guide and never enter loot history.
function atlas.cardCollectionProgress(mount, choice, route)
    if not route or route.state ~= "current" or route.requirement or not choice
        or choice.blackMarket or choice.tradingPost or choice.contextOnly then return end
    if choice.vendor and route.key == "purchase" then
        local reward = atlas.guaranteedRewards[mount.id]
        local cost = reward and reward.method == "vendor" and reward.reagent
        if not cost then return end
        local progress = atlas.itemAttemptProgress(mount)
        if progress and progress.collection and progress.item == cost.item and progress.required == cost.required then
            return progress
        end
    elseif not choice.vendor and route.key == "progress" then
        local guide = atlas.sourceMountGuide(mount, choice)
        local goal = guide and guide.actionGoal
        local reward = goal and atlas.guaranteedRewards[mount.id]
        local cost = reward and reward.method == "collection" and reward.reagent
        if cost then
            return { item = cost.item, required = cost.required, collection = true, actionGoal = goal,
                collected = atlas.actionGoalCount(goal, cost.required), held = bagItemCount(cost.item) }
        end
    elseif not choice.vendor and route.key == "profession" then
        local guide = atlas.sourceMountGuide(mount, choice)
        local goal = guide and guide.questItemGoal
        if goal and not atlas.questProgressStepCompleted(goal.quest, false) then
            return { item = goal.item, required = goal.required, collected = atlas.questItemCount(goal),
                collection = true, questItemGoal = goal }
        end
    end
end

local function bagContainerRoute(mount, choice)
    local route = choice and choice.classification
    if not (route and route.state == "current" and C_Item and C_Item.GetItemCount) then return end
    if route.key ~= "loot" and route.key ~= "event" and route.subtype ~= "Чёрный рынок" then return end
    local view = choice.view or mount
    return not (choice.contextOnly or choice.blackMarket or choice.tradingPost or choice.factionGift
        or choice.separateSource or choice.quantumCourser or choice.keystoneChest or choice.calendarEntry or choice.islandExpedition
        or choice.vendor and not choice.islandSalvage or atlas.islandSalvageMounts[mount.id] and not choice.islandSalvage
        or view.lootContainer or view.contextOnly)
end

function atlas.heldSourceContainer(mount, choice, row)
    if not row or not row.item or (row.basis ~= "open" and row.basis ~= "cage")
        or not bagContainerRoute(mount, choice) or choice.islandSalvage then return end
    local source = atlas.lootItems[mount.id]
    if source and source.item == row.item and inBags(row.item) then return row, nil, row.item end
end

-- A single source can list several different openable items, including same-name holiday variants.
-- Explicit links take precedence over names. Faction blocks only own the supplies they actually name.
function atlas.heldSourceContainers(mount, choice, shownItem)
    if not bagContainerRoute(mount, choice) then return end
    if mount.availability then
        if choice.classification.subtype ~= "Чёрный рынок" then return end
        for _, route in ipairs(mount.availability.routes or {}) do
            if route.kind == "blackmarketContainer" and route.container and inBags(route.container) then
                local name = atlas.sourceItemInfo(route.container) or atlas.itemReferenceName(route.container)
                return { { item = route.container, name = name, englishName = name } }
            end
        end
        return
    end
    local stages = atlas.attemptStages[mount.id]
    local reward = stages and stages.reward
    local items = choice.islandSalvage or reward and reward.method == "USE" and reward.items
    if not items or not choice.islandSalvage and #items < 2 then return end
    local view = choice.view or mount
    local source = atlas.normalizeSource(view.journalSourceOverride or view.journalSourceRaw or view.journalSource)
    local linked, named = {}, {}
    if not choice.islandSalvage then
        for _, id in ipairs(items) do
            if source:find("|Hitem:" .. id .. "%D") or source:find("{item:" .. id .. "%D") then linked[id] = true end
        end
        for line in source:gmatch("[^\n]+") do
            local label = atlas.searchKey(line:match(":%s*(.-)%s*$") or line)
            for _, alias in ipairs(reward.searchNames or {}) do
                if label == atlas.searchKey(alias) then named[label] = true end
            end
        end
    end
    local rows
    for _, id in ipairs(items) do
        if id ~= shownItem and (not next(linked) or linked[id]) and inBags(id) then
            local bag = choice.islandSalvage and atlas.islandSalvage.containers[id]
            local name = bag and atlas.dataName(bag) or atlas.sourceItemInfo(id)
            if linked[id] or not next(named) or name and named[atlas.searchKey(name)] then
                name = name or atlas.itemReferenceName(id)
                rows = rows or {}
                rows[#rows + 1] = { item = id, name = name, englishName = name }
            end
        end
    end
    return rows
end

function atlas.heldAttemptItem(mount, choice, rowItem)
    local reins = choice and choice.quantumCourser
    if reins then
        if (not rowItem or rowItem == reins.item) and C_Item and C_Item.GetItemCount and inBags(reins.item) then
            return reins, nil, reins.item, reins.unique
        end
        return
    end
    local stage = atlas.heldItemForMount(mount.id)
    if not stage or not (C_Item and C_Item.GetItemCount) then return end
    local route = choice and choice.classification
    if not route or route.state ~= "current" or choice.contextOnly or choice.blackMarket or choice.tradingPost
        or choice.vendor and not atlas.vendorReagentSources[mount.id] then return end
    local note = atlas.heldItemNotes[stage.item]
    -- A shared row prefers the ready item. Separate rows only match their own item.
    if note.ready and (not rowItem or rowItem == note.ready.item) and inBags(note.ready.item) then
        return note.ready, nil, stage.item, not rowItem and stage.unique and inBags(stage.item)
    end
    if (not rowItem or rowItem == stage.item) and inBags(stage.item) then
        return stage, atlas.getLocale() == "enUS" and note.englishText or note.text, stage.item, stage.unique
    end
    if note.incubating and (not rowItem or rowItem == note.incubating) and inBags(note.incubating) then
        return atlas.heldItemNotes[note.incubating], nil, stage.item
    end
end

local decoratePrice, linkGoldPrices
local standings = { "SOURCE_HATED", "SOURCE_HOSTILE", "SOURCE_UNFRIENDLY", "SOURCE_NEUTRAL", "SOURCE_FRIENDLY", "SOURCE_HONORED", "SOURCE_REVERED", "SOURCE_EXALTED" }
local function currentReputationText(current)
    if not current or not current.label then return atlas.L("SOURCE_CURRENT_REPUTATION_UNKNOWN") end
    return atlas.L("SOURCE_CURRENT_REPUTATION", current.label)
end

function atlas.acquisitionNoteText(mount, choice)
    local note = atlas.acquisitionNote(mount, choice)
    if not note then return end
    local english = atlas.getLocale() == "enUS"
    local text = guideLinks(mount.id, english and note.englishText or note.text, note.points)
    if note.gettingStarted then
        local title = atlas.L("SOURCE_GETTING_STARTED")
        local nextStep = atlas.L("SOURCE_OPEN_GUIDE_HINT")
        text = "|cffffd200" .. title .. "|r\n" .. text .. " " .. nextStep
    end
    if note.price then
        local price, met = decoratePrice(note.price)
        text = text .. "\n" .. objectiveLine(atlas.L("SOURCE_COST") .. ": " .. linkGoldPrices(price), met)
    end
    if note.friendship then
        local current = reputation(note.friendship)
        local rank = current and current.rank
        local format = atlas.L("SOURCE_FRIENDSHIP_RANK")
        text = objectiveLine(format:format(text, note.rank, rank or "—"), rank and rank >= note.rank)
    elseif note.reputation then
        local faction = note.reputation
        local current = reputation(faction.id)
        local standing = current and current.standing
        local link = atlas.sourceInlineLinks(("{faction:%d:%s}"):format(faction.id, atlas.dataName(faction)))
        local status = atlas.L(standings[faction.standing]) .. currentReputationText(current)
        text = text .. "\n" .. atlas.L("SOURCE_REPUTATION") .. ": " .. link .. " — "
            .. objectiveLine(status, standing and standing >= faction.standing)
    end
    return text
end
local function reputationStatus(current, required)
    if not current or not current.label then return currentReputationText(current), nil end
    local met
    if required then
        required = key(required)
        if current.standing then
            for i = 1, 8 do
                if required == key(_G["FACTION_STANDING_LABEL" .. i] or atlas.L(standings[i]))
                    or required == key(atlas.localeText("ruRU", standings[i]))
                    or required == key(atlas.localeText("enUS", standings[i])) then met = current.standing >= i; break end
            end
        else
            local rank = required:match("^ур%.?%s*(%d+)$") or required:match("^(%d+)%-й ранг$")
                or required:match("^rank%s+(%d+)$") or required:match("^tier%s+(%d+)$")
            if rank and number(current.rank) then met = current.rank >= tonumber(rank)
            elseif required == key(current.label) then met = true end
        end
    end
    return met and "" or currentReputationText(current), met
end

local covenantFactionIDs = {}
for _, vendor in pairs(atlas.covenantVariantVendors or {}) do
    local faction = vendor.reputation
    if faction then
        covenantFactionIDs[key(faction.name)] = faction.id
        covenantFactionIDs[key(faction.englishName)] = faction.id
    end
end

-- The Nazjatar journal shortens The Unshackled and Waveblade Ankoan in its requirements.
local journalFactionAliases = { unshackled = 2373, ankoan = 2400 }
local function factionRequirement(value, known)
    local text = plain(value):gsub("–", "-"):gsub("—", "-")
    -- Some faction names contain parentheses; prefer a full-name match first.
    local id = factionNames[key(text)]
    if id then return id end
    local name, required = text:match("^(.-)%s*%(([^()]*)%)%s*$")
    if not name then name, required = text:match("^(.-)%s+%-%s+(.+)$") end
    if name then
        local normalized = key(name)
        if normalized == "guild" or normalized == key("Гильдия") then return 1168, required, nil, name end
        local covenantID = covenantFactionIDs[normalized]
        local factionID = covenantID or factionNames[normalized] or known and known[normalized]
        return factionID or journalFactionAliases[normalized], required, covenantID, name
    end
end

-- Tree refreshes must not expand the reputation pane or fire UPDATE_FACTION.
-- Reuse known faction IDs and the card's checks, including guild standing.
function atlas.purchaseReputation(value, known)
    local id, required, _, name = factionRequirement(value, known)
    if not id or not required then return end
    local current = reputation(id)
    local _, met = reputationStatus(current, required)
    if met then return (current.name or name) .. " · " .. current.label end
end

local function renownRequirement(value)
    local text = plain(value):match("^%s*(.-)%s*$")
    if text:match("^%d+$") then return tonumber(text) end
    local name, rank = text:match("^(.+)%s+[Rr]ank%s+(%d+)$")
    if not name then name, rank = text:match("^(.+)%s+(%d+)%-го уровня$") end
    return tonumber(rank), name
end

local function decorateRenown(line, required, level)
    local text = level and atlas.L("SOURCE_CURRENT_RENOWN", level) or atlas.L("SOURCE_CURRENT_RENOWN_UNKNOWN")
    return objectiveLine(line .. text, level and level >= required)
end

decoratePrice = function(value)
    value = atlas.sourceItemLinks(value)
    local money = GetMoney and GetMoney()
    local total, last, seen = 0, nil, {}
    local costs = {}
    -- Keep byte offsets for inserting the gold shortage in the original line.
    local function spaces(text) return string.rep(" ", #text) end
    local clean = value:gsub("|c%x%x%x%x%x%x%x%x", spaces):gsub("|cn[%w_]+:", spaces):gsub("|r", "  ")
    clean = clean:gsub("([%d ,%.  ]+)(|H(%a+):(%d+)[^|]*|h.-|h)", function(amount, link, kind, rawID)
        local id = tonumber(rawID)
        local digits = amount:gsub(" ", ""):gsub(" ", ""):gsub("[ ,.]", "")
        local required = tonumber(digits)
        if (kind ~= "item" and kind ~= "currency") or not number(required) or required <= 0 then return end
        local key = kind .. ":" .. rawID
        local cost = costs[key] or { kind = kind, id = id, required = 0 }
        cost.required = cost.required + required
        costs[key] = cost
        return spaces(amount .. link)
    end)
    clean = clean:gsub("|H.-|h.-|h", function(link) return string.rep("#", #link) end)
    for amount, texture, ending in clean:gmatch("([%d%s,%.  ]+)(|T.-|t)()") do
        local coin = texture:lower():match("ui%-(%a+)icon")
        local multiplier = ({ gold = 10000, silver = 100, copper = 1 })[coin]
        if multiplier then
            if seen[coin] then return value end -- Alternative prices are not one purchase.
            local digits = amount:gsub(" ", ""):gsub(" ", ""):gsub("[%s,%.]", "")
            local count = tonumber(digits)
            if not number(count) then return value end
            total, last, seen[coin] = total + count * multiplier, ending - 1, true
        end
    end
    if not last and not next(costs) then return value end
    local remainder = clean:gsub("([%d%s,%.  ]+)(|T.-|t)", function(amount, texture)
        if texture:lower():match("ui%-goldicon") or texture:lower():match("ui%-silvericon")
            or texture:lower():match("ui%-coppericon") then return "" end
        return amount .. texture
    end):gsub("[%s+,]", "")
    local goldKnown = number(money)
    if last and goldKnown and money < total then
        local missingGold = math.ceil((total - money) / 10000)
        local amount = ("%d |TInterface\\MoneyFrame\\UI-GoldIcon:0:0|t"):format(missingGold)
        return value:sub(1, last) .. atlas.L("SOURCE_MISSING", amount) .. value:sub(last + 1), false
    end
    if remainder ~= "" or (last and not goldKnown) then return value end
    for _, cost in pairs(costs) do
        local held
        if cost.kind == "item" then
            held = C_Item and C_Item.GetItemCount and C_Item.GetItemCount(cost.id)
        elseif C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
            local info = C_CurrencyInfo.GetCurrencyInfo(cost.id)
            held = info and info.quantity
        end
        if not number(held) or held < cost.required then return value end
    end
    return value, true
end

-- Blizzard's covenant sigils live at Interface\Icons\UI_Sigil_<textureKit>.
-- Prefer localized covenant data; the aliases also cover journal snapshots.
local covenantKits = {
    ["кирии"] = "Kyrian", ["kyrian"] = "Kyrian",
    ["вентиры"] = "Venthyr", ["venthyr"] = "Venthyr",
    ["ночной народец"] = "NightFae", ["night fae"] = "NightFae",
    ["некролорды"] = "Necrolord", ["necrolord"] = "Necrolord", ["necrolords"] = "Necrolord",
}
local validCovenantKits = { Kyrian = true, Venthyr = true, NightFae = true, Necrolord = true }
local covenantIDs = { Kyrian = 1, Venthyr = 2, NightFae = 3, Necrolord = 4 }
local covenantDefaults = {
    [1] = { kit = "Kyrian", name = "Кирии", english = "Kyrian" },
    [2] = { kit = "Venthyr", name = "Вентиры", english = "Venthyr" },
    [3] = { kit = "NightFae", name = "Ночной народец", english = "Night Fae" },
    [4] = { kit = "Necrolord", name = "Некролорды", english = "Necrolords" },
}
local function covenantKit(name)
    return covenantKits[key(atlas.sourceHeading(name))]
end

local function covenantData(id)
    local fallback = covenantDefaults[id]
    if not fallback then return end
    local data
    if C_Covenants and C_Covenants.GetCovenantData then
        local ok, value = pcall(C_Covenants.GetCovenantData, id)
        if ok and readable(value) and type(value) == "table" then data = value end
    end
    local name = guideLabel(data and data.name) or atlas.L(atlas.labelKey(fallback.name))
    local kit = data and readable(data.textureKit) and validCovenantKits[data.textureKit] and data.textureKit or fallback.kit
    return { id = id, name = name, texture = "Interface\\Icons\\UI_Sigil_" .. kit }
end

function atlas.covenantLabel(covenant, label)
    local data = type(covenant) == "table" and covenant or covenantData(covenant)
    if not data then return label end
    local text = label or data.name
    if not data.texture or text:find("|T", 1, true) or text:find("|A", 1, true) then return text end
    return ("|T%s:16:16:0:0:64:64:5:59:5:59|t\194\160%s"):format(data.texture, text)
end

-- Preserve inflection and keep the sigil and name on the same line.
function atlas.covenantLabels(text)
    if not text:find("{covenant:", 1, true) then return text end
    return (text:gsub("{covenant:(%d+):?([^{}]*)}", function(id, label)
        local data = covenantData(tonumber(id))
        if not data then return label end
        local name = (guideLabel(label) or data.name):gsub(" ", "\194\160")
        return ("|T%s:0:0|t\194\160%s"):format(data.texture, name)
    end))
end

-- The map can hide assaults before the campaign unlock or after turn-in.
-- A positive POI timer identifies the attacker even if the pin is hidden.
local mawCovenants = { [6989] = 4, [6990] = 2, [6991] = 1, [6992] = 3 }
function atlas.mawAssault()
    local api = C_AreaPoiInfo
    if not api or not api.GetAreaPOISecondsLeft then return end
    local current, remaining
    for poi in pairs(mawCovenants) do
        local seconds = api.GetAreaPOISecondsLeft(poi)
        if number(seconds) and seconds > 0 then
            if current then return end
            current, remaining = poi, seconds
        end
    end
    if not current then return end
    local info = api.GetAreaPOIInfo and api.GetAreaPOIInfo(1543, current)
    if readable(info) and not info and api.GetAreaPOIInfo then info = api.GetAreaPOIInfo(1550, current) end
    local attacker = covenantData(mawCovenants[current])
    if readable(info) and type(info) == "table" then
        attacker.atlas = guideLabel(info.atlasName)
        attacker.title = guideLabel(info.name)
        if readable(info.description) and type(info.description) == "string" then
            attacker.description = info.description
        end
    end
    return attacker, remaining
end

-- AreaPOI 12.1.5.70961. Zone, reward and continent pins can describe
-- the same harvest. Pins also appear on neighbouring maps.
-- https://wago.tools/db2/AreaPOI?build=12.1.5.70961&filter[Name_lang]=Abundance
-- https://wago.tools/db2/AreaPOI?build=12.1.5.70961&filter[Name_lang]=Ritual%20Site
local midnightPOIs = {
    abundance = {
        [8415] = 2437, [8525] = 2437, [8671] = 2437,
        [8416] = 2395, [8528] = 2395, [8672] = 2395,
        [8417] = 2405, [8526] = 2405, [8675] = 2405,
        [8418] = 2413, [8527] = 2413, [8676] = 2413,
    },
    ritualSite = { [8614] = 2437, [8615] = 2395 },
    voidAssault = { [8697] = 2395, [8698] = 2437 },
}

-- Each invasion has its own weekly world quest on Siren Isle.
local sirenInvasions = { [84850] = "naga", [84851] = "pirates", [84852] = "vrykul" }
function atlas.midnightRotationInfo(key)
    local current
    if key == "sirenIsle" then
        local api = C_TaskQuest
        if not (api and api.IsActive) then return end
        for id, faction in pairs(sirenInvasions) do
            local active = api.IsActive(id)
            if readable(active) and active then
                if current then return end
                local left = api.GetQuestTimeLeftSeconds and api.GetQuestTimeLeftSeconds(id)
                if number(left) and left == 0 then return end
                current = { map = 2369, faction = faction, remaining = number(left) and left or nil }
            end
        end
    else
        local pois, api = midnightPOIs[key], C_AreaPoiInfo
        if not pois then return end
        local scheduled, now
        if key == "abundance" and C_EventScheduler and C_EventScheduler.GetScheduledEvents then
            scheduled, now = C_EventScheduler.GetScheduledEvents(), GetServerTime and GetServerTime()
        end
        local timers, visible = {}, {}
        if readable(scheduled) and type(scheduled) == "table" and number(now) and now > 0 then
            for _, event in ipairs(scheduled) do
                if readable(event) and type(event) == "table" and number(event.areaPoiID) and pois[event.areaPoiID]
                    and number(event.startTime) and number(event.endTime) and event.startTime <= now and now < event.endTime then
                    timers[event.areaPoiID] = event.endTime - now
                end
            end
        end
        local getPins = api and (key == "abundance" and api.GetEventsForMap or api.GetAreaPOIForMap)
        local maps = key == "abundance" and { 2395, 2437, 2405, 2413, 2537 } or { 2395, 2437, 2537 }
        if getPins then
            for _, map in ipairs(maps) do
                local ids = getPins(map)
                if readable(ids) and type(ids) == "table" then
                    for _, id in ipairs(ids) do
                        if number(id) and pois[id] then visible[id] = map end
                    end
                end
            end
        end
        for id, map in pairs(pois) do
            local left = timers[id] or (api and api.GetAreaPOISecondsLeft and api.GetAreaPOISecondsLeft(id))
            -- A pin can linger after expiry. Only an untimed pin may use the weekly reset.
            local timed = number(left)
            if (timed and left > 0) or (not timed and visible[id]) then
                local active = timed or key == "ritualSite" or key == "voidAssault"
                if not active and api and api.GetAreaPOIInfo then
                    local info = api.GetAreaPOIInfo(visible[id], id)
                    active = readable(info) and type(info) == "table" and readable(info.isCurrentEvent) and info.isCurrentEvent
                end
                if active then
                    if current and current.map ~= map then return end
                    current = current or { map = map }
                    if timed and (not current.remaining or left < current.remaining) then current.remaining = left end
                end
            end
        end
    end
    if current then
        if key ~= "abundance" and not current.remaining then
            current.remaining = resetRemaining(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset, week + 3600)
        end
        return { current }
    end
end

function atlas.covenantSourceID(name)
    return covenantIDs[covenantKit(name)]
end

function atlas.covenantName(covenant)
    return atlas.L(atlas.labelKey(covenantDefaults[covenant].name))
end

function atlas.covenantRenownSource(covenant, renown)
    local source = ("%s: %s"):format(atlas.L("SOURCE_COVENANT"), atlas.covenantName(covenant))
    if renown then source = source .. ("\n%s: %d"):format(atlas.L("SOURCE_RENOWN"), renown) end
    return source
end

function atlas.legacyRotationInfo(key)
    if key == "echero" then
        -- Legion archaeology offers each of 13 quests for two weeks.
        -- https://www.wowhead.com/item=131734/spirit-of-echero#comments
        local region = GetCurrentRegion and GetCurrentRegion()
        if not number(region) or region ~= 1 and region ~= 3 then return end
        local reset = resetRemaining(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset, week + 3600)
        local now = GetServerTime and GetServerTime()
        if not reset or not number(now) or now == 0 then return end
        -- Monday 10 Aug UTC groups the next resets of the 4/5 Aug 2026 US/EU opening week.
        local phase = math.floor((now + reset - 1786320000) / week) % 26
        local active = phase < 2
        return { active = active, remaining = reset + ((active and 1 or 25) - phase) * week }
    elseif key == "kosumoth" then
        -- Sources.lua requests the world quest rewards for the card. Only the
        -- two actual items distinguish the rotations, never the quest timer.
        -- https://warcraft.wiki.gg/wiki/Kosumoth_the_Hungering
        local note = atlas.acquisitionNotes and atlas.acquisitionNotes[838]
        local reward = note and atlas.activeWorldQuestItem(note, 140261)
        if not reward then return end
        local left = C_TaskQuest.GetQuestTimeLeftSeconds and C_TaskQuest.GetQuestTimeLeftSeconds(note.worldQuest)
        if number(left) and left == 0 then return end
        return { active = reward == note.worldQuestItem, reward = reward, remaining = number(left) and left or nil }
    elseif key == "fishingDerby" then
        -- The event runs on Saturday by realm time, independently of daily reset
        -- and the character's hour-long buff. https://warcraft.wiki.gg/wiki/Hallowfall_Fishing_Derby
        local date = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and C_DateAndTime.GetCurrentCalendarTime()
        if not readable(date) or type(date) ~= "table"
            or not number(date.weekday) or date.weekday < 1 or date.weekday > 7
            or not number(date.hour) or date.hour > 23 or not number(date.minute) or date.minute > 59 then return end
        local active = date.weekday == 7
        local now = GetServerTime and GetServerTime()
        local elapsed = date.hour * 3600 + date.minute * 60 + (number(now) and now % 60 or 0)
        return { active = active, remaining = (active and 1 or 7 - date.weekday) * day - elapsed }
    end
end

local function covenantRenownLevel(covenant)
    local active = C_Covenants and C_Covenants.GetActiveCovenantID and C_Covenants.GetActiveCovenantID()
    if not number(active) or active ~= covenant then return end
    local level = C_CovenantSanctumUI and C_CovenantSanctumUI.GetRenownLevel and C_CovenantSanctumUI.GetRenownLevel()
    if number(level) and level > 0 and level % 1 == 0 then return level end
end

-- Match Blizzard_CovenantSanctumUpgrades.GetCurrentTier. An upgrade being
-- researched is not yet usable. Missing tree data is distinct from rank zero.
local function sanctumTier(covenant, feature)
    local active = C_Covenants and C_Covenants.GetActiveCovenantID and C_Covenants.GetActiveCovenantID()
    if not number(active) or active ~= covenant then return end
    local kind = Enum and Enum.GarrTalentFeatureType and Enum.GarrTalentFeatureType[feature]
    local learned = Enum and Enum.GarrisonTalentAvailability and Enum.GarrisonTalentAvailability.UnavailableAlreadyHave
    if not kind or not learned or not (C_CovenantSanctumUI and C_CovenantSanctumUI.GetFeatures
        and C_Garrison and C_Garrison.GetTalentTreeInfo) then return end
    local ok, features = pcall(C_CovenantSanctumUI.GetFeatures)
    if not ok or not readableTooltipTable(features) then return end
    for _, entry in ipairs(features) do
        if readableTooltipTable(entry) and number(entry.featureType) and entry.featureType == kind
            and number(entry.garrTalentTreeID) then
            local loaded, tree = pcall(C_Garrison.GetTalentTreeInfo, entry.garrTalentTreeID)
            if not loaded or not readableTooltipTable(tree) or not readableTooltipTable(tree.talents)
                or #tree.talents == 0 then return end
            local tier = 0
            for _, talent in ipairs(tree.talents) do
                if not readableTooltipTable(talent) or not number(talent.talentAvailability) then return end
                if talent.talentAvailability == learned then tier = tier + 1 end
            end
            return tier
        end
    end
end

function atlas.sanctumProgress(mount, choice)
    if not choice or choice.historical or choice.contextOnly or choice.tradingPost or choice.blackMarket then return end
    local variant = choice.covenantVariant
    local entry = variant and (atlas.covenantVariantSources[mount.id] or atlas.singleCovenantMountSources[mount.id])
        or atlas.sanctumRequirements[mount.id]
    if not entry or entry.spell ~= mount.spell then return end
    if entry.route and (not choice.classification or choice.classification.key ~= entry.route) then return end
    local covenant, required = entry.covenant, entry.tier
    if entry.tiers then
        covenant, required = variant, entry.tiers[variant]
    elseif variant and covenant ~= variant then return end
    if not required then return end
    local feature = entry.feature or "SanctumUnique"
    local level = sanctumTier(covenant, feature)
    local label = entry.summon and "SOURCE_ANIMA_CONDUCTOR_TO_SUMMON"
        or feature == "AnimaDiversion" and "SOURCE_ANIMA_CONDUCTOR"
        or feature == "TravelPortals" and "SOURCE_TRANSPORT_NETWORK"
        or ({ "SOURCE_PATH_OF_ASCENSION", "SOURCE_EMBER_COURT", "SOURCE_QUEENS_CONSERVATORY", "SOURCE_ABOMINATION_FACTORY" })[covenant]
    return atlas.L(label), level and math.min(level, required), required
end

-- Only acquisition requirements are eligible: an explicit journal field or
-- a typed prerequisite in the source database. A zone/flavour mention is not
-- proof that the mount requires that covenant. Several entries are alternatives.
function atlas.covenantSourcePages(mount)
    local source = mount.journalSourceOverride or mount.journalSourceRaw or mount.journalSource
    if type(source) ~= "string" then return end
    source = source:gsub("|n", "\n"):gsub("\r\n", "\n")
    local pages, covenants = {}, {}
    for block in (source .. "\n\n"):gmatch("(.-)\n%s*\n") do
        block = block:match("^%s*(.-)%s*$")
        if block ~= "" then
            local covenant, count = nil, 0
            for line in (plain(block) .. "\n"):gmatch("(.-)\n") do
                local label, value = line:match("^%s*([^:]+):%s*(.-)%s*$")
                label = atlas.sourceHeading(label)
                if label == "Ковенант" or label == "Covenant" then covenant, count = key(value), count + 1 end
            end
            -- Never discard a shared preamble or a condition with unclear scope.
            if count ~= 1 or covenants[covenant] then return end
            covenants[covenant] = true
            pages[#pages + 1] = block
        end
    end
    if #pages > 1 then return pages end
end

function atlas.mountCovenantRequirements(mount)
    if type(mount) ~= "table" then return {} end
    local found, result = {}, {}
    local function add(id, source)
        if not number(id) or found[id] then return end
        local data = covenantData(id)
        if data then data.source = source; found[id] = data end
    end
    local source = mount.journalSourceOverride or mount.journalSourceRaw or mount.journalSource
    if type(source) ~= "string" and number(mount.id) and C_MountJournal and C_MountJournal.GetMountInfoExtraByID then
        local ok, _, _, value = pcall(C_MountJournal.GetMountInfoExtraByID, mount.id)
        if ok and readable(value) and type(value) == "string" then source = value end
    end
    source = readable(source) and type(source) == "string" and plain(source):gsub("|n", "\n"):gsub("\r", "\n") or ""
    for line in (source .. "\n"):gmatch("(.-)\n") do
        local label, value = line:match("^%s*([^:]+):%s*(.-)%s*$")
        label = atlas.sourceHeading(label)
        if label == "Ковенант" or label == "Covenant" then
            local id = atlas.covenantSourceID(value)
            if not id then
                local normalized = key(value)
                for candidate = 1, 4 do
                    local data = covenantData(candidate)
                    if data and key(data.name) == normalized then id = candidate; break end
                end
            end
            if id then add(id, "journal") end
        end
    end
    if not next(found) then
        add(atlas.mountCovenantSources and atlas.mountCovenantSources[mount.id], "simplearmory")
        local definitions = atlas.attemptStages and atlas.attemptStages[mount.id]
        for _, role in ipairs({ "reward", "item" }) do
            local definition = definitions and definitions[role]
            for _, variant in ipairs(definition and (definition.variants or { definition }) or {}) do
                add(variant.requiredCovenantID, "rarity")
            end
        end
    end
    for id = 1, 4 do if found[id] then result[#result + 1] = found[id] end end
    return result
end

local function decorateCovenant(value)
    if value:find("|T", 1, true) or value:find("|A", 1, true) then return value end
    local kit = covenantKit(value)
    if C_Covenants and C_Covenants.GetCovenantIDs and C_Covenants.GetCovenantData then
        local name = key(value)
        for _, id in ipairs(C_Covenants.GetCovenantIDs() or {}) do
            local data = C_Covenants.GetCovenantData(id)
            if data and readable(data.name) and type(data.name) == "string" and key(data.name) == name
                and readable(data.textureKit) and validCovenantKits[data.textureKit] then
                kit = data.textureKit
                break
            end
        end
    end
    local localized = kit and covenantData(covenantIDs[kit])
    return kit and ("|TInterface\\Icons\\UI_Sigil_" .. kit .. ":16:16:0:0|t " .. (localized and localized.name or value)) or value
end

-- Capitalize only the first visible letter. WoW link payloads, textures and
-- color escapes remain byte-for-byte intact; source data keeps its original form.
local titleLetters = {}
do
    for byte = string.byte("A"), string.byte("Z") do
        local letter = string.char(byte)
        titleLetters[letter] = letter
        titleLetters[string.char(byte + 32)] = letter
    end
    local lower = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
    local upper = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
    for i = 1, #lower, 2 do
        titleLetters[lower:sub(i, i + 1)] = upper:sub(i, i + 1)
        titleLetters[upper:sub(i, i + 1)] = upper:sub(i, i + 1)
    end
end
-- Curated names have paired translations from the same source IDs. Never
-- mutate raw source fields: parsers and saved route keys use those originals.
local englishSourceNames, englishTargetNames
function atlas.dataName(record)
    if type(record) ~= "table" then return nil end
    return atlas.fieldCaption(record.name, record.englishName)
end

function atlas.sourceName(value, locale, role)
    if type(value) ~= "string" then return value or "" end
    locale = locale or atlas.getLocale()
    if locale == "ruRU" then return atlas.localeText(locale, atlas.labelKey(value)) end
    if not englishSourceNames then
        englishSourceNames, englishTargetNames = {}, {}
        local function add(names, normalized, english)
            if names[normalized] == nil then names[normalized] = english
            elseif names[normalized] ~= english then names[normalized] = false end
        end
        for _, mount in ipairs(atlas.mounts or {}) do
            local english = (atlas.englishNames or {})[mount.id] or mount.english
            if mount.name and english then
                add(englishSourceNames, key(mount.name), english)
            end
        end
        for name, english in pairs(atlas.sourceEnglishNames or {}) do
            local normalized = key(name)
            add(englishTargetNames, normalized, english)
            add(englishSourceNames, normalized, english)
        end
    end
    -- Do not substitute a name through a hyperlink or texture; its payload and
    -- native label must stay intact for linking and tooltip handling.
    if value:find("|", 1, true) then return value end
    local normalized = key(value)
    return role == "target" and englishTargetNames[normalized] or englishSourceNames[normalized] or atlas.localeText(locale, atlas.labelKey(value))
end

function atlas.displayName(value, role)
    local text, i = atlas.sourceName(value, nil, role), 1
    while i <= #text do
        local token = text:sub(i, i + 1)
        if token == "|H" or token == "|T" or token == "|A" then
            local close = text:find(token:lower(), i + 2, true)
            if not close then return text end
            i = close + 2
        elseif token == "|c" and text:sub(i + 2, i + 9):match("^%x%x%x%x%x%x%x%x$") then i = i + 10
        elseif token == "|r" or token == "|h" or token == "|t" or token == "|a" or token == "|n" or token == "||" then i = i + 2
        -- A leading guide reference will be replaced by its localized name later.
        elseif text:sub(i, i) == "{" and text:find("^{%a+:%d+[^{}]*}", i) then return text
        elseif titleLetters[token] then
            return text:sub(1, i - 1) .. titleLetters[token] .. text:sub(i + 2)
        elseif titleLetters[text:sub(i, i)] then
            return text:sub(1, i - 1) .. titleLetters[text:sub(i, i)] .. text:sub(i + 1)
        else i = i + 1 end
    end
    return text
end

function atlas.displayMountName(mount)
    if mount.journalName then return mount.journalName end
    local english = atlas.getLocale() ~= "ruRU" and ((atlas.englishNames or {})[mount.id] or mount.english)
    return english or mount.name or ""
end

local sourceLabels = {
    Drop = "Источник", Source = "Источник", Vendor = "Торговец", Vendors = "Торговцы",
    Zone = "Зона", Zones = "Зоны", Location = "Место", Area = "Область", Cost = "Цена", Price = "Цена",
    Faction = "Фракция", Reputation = "Репутация", Renown = "Известность", Covenant = "Ковенант",
    Achievement = "Достижение", Category = "Категория", Quest = "Задание", ["World Quest"] = "Локальное задание",
    ["Garrison Mission"] = "Задание гарнизона", Profession = "Профессия", Skill = "Навык", Requires = "Требуется",
    Event = "Событие", Holiday = "Праздник", ["World Event"] = "Особое событие", ["Special Event"] = "Особое событие",
    Promotion = "Промоакция", ["In-Game Shop"] = "Магазин", ["Trading Post"] = "Торговая лавка",
    Legacy = "Старинное", ["Trading Card Game"] = "Коллекционная карточная игра", Difficulty = "Режим",
}
local function displaySourceLabel(value)
    return atlas.L(atlas.labelKey(sourceLabels[value] or value))
end

local function priceIcon(link, kind, id, caption)
    -- Zero dimensions follow the font size of the price line.
    local texture, options = caption:match("^|T([^:|]+)([^|]*)|t$")
    if texture then
        local suffix = options:match("^:%d+:%d+(.*)$") or ""
        return link .. "|T" .. texture .. ":0:0" .. suffix .. "|t|h"
    end
    if kind ~= "currency" and kind ~= "item" then return link .. caption .. "|h" end
    if caption:find("|T", 1, true) or caption:find("|A", 1, true) then return link .. caption .. "|h" end
    id = tonumber(id)
    local icon
    if kind == "currency" then
        local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(id)
        icon = info and info.iconFileID
    elseif C_Item and C_Item.GetItemIconByID then
        icon = C_Item.GetItemIconByID(id)
    end
    if (number(icon) and icon > 0) or (readable(icon) and type(icon) == "string" and icon ~= "") then
        caption = "|T" .. icon .. ":0:0|t"
    else
        caption = "|TInterface\\Icons\\INV_Misc_QuestionMark:0:0|t"
        if kind == "item" then requestSourceItem(id) end
    end
    return link .. caption .. "|h"
end

function atlas.priceCoinPath(texture)
    local path = texture:match("^|T([^:|]+)")
    local coin = path and path:lower():gsub("/", "\\"):match("moneyframe\\ui%-(%a+)icon")
    if coin == "gold" or coin == "silver" or coin == "copper" then return path end
end

local function priceComponents(line)
    local parts, pos = {}, 1
    while true do
        local start, _, token = line:find("|([HT])", pos)
        if not start then break end
        parts[#parts + 1] = line:sub(pos, start - 1)
        local close = token == "H" and "|h" or "|t"
        local finish = line:find(close, start + 2, true)
        if finish and token == "H" then finish = line:find(close, finish + 2, true) end
        if not finish then pos = start; break end
        local markup = line:sub(start, finish + 1)
        if token == "H" then
            markup = markup:gsub("^(|H(%a+):(%d+)[^|]*|h)(.-)|h$", priceIcon)
        else
            local path = atlas.priceCoinPath(markup)
            if path then
                -- A denomination icon is part of the amount, not a link worth one coin.
                parts[#parts] = parts[#parts]:gsub("(%d) *$", "%1 ")
                markup = "|T" .. path .. ":0:0|t"
            end
        end
        parts[#parts + 1] = markup
        pos = finish + 2
    end
    parts[#parts + 1] = line:sub(pos)
    return table.concat(parts)
end

local function groupPriceAmount(prefix, amount, token)
    local raw, gap = amount:gsub(" ", " "):gsub(" ", " "):match("^(.-)( *)$")
    local digits = raw:gsub("[ ,.]", "")
    if token == "|H" then gap = " " end
    if #digits < 4 then return prefix .. raw .. gap .. token end
    local grouped = digits:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
    if raw ~= digits and raw:gsub("[,.]", " ") ~= grouped then return prefix .. amount .. token end
    local separator = atlas.getLocale() ~= "ruRU" and "," or " "
    return prefix .. grouped:gsub(" ", separator) .. gap .. token
end

linkGoldPrices = function(line)
    local function linkCoins(text)
        return (text:gsub("(%d[%d ,.  ]*)(|T[^|]+|t)", function(amount, texture)
            local path = atlas.priceCoinPath(texture)
            if not path or not path:lower():find("ui-goldicon", 1, true) then return end
            local raw = amount:gsub(" ", " "):gsub(" ", " "):gsub(" +$", "")
            local digits = raw:gsub("[ ,.]", "")
            local groups = digits:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
            if raw ~= digits and raw:gsub("[,.]", " ") ~= groups then return end
            local caption = amount:gsub(" +$", "") .. " |T" .. path .. ":0:0|t"
            return coinLink(tonumber(digits) * 10000, caption)
        end))
    end
    local parts, pos = {}, 1
    -- Keep link captions and numeric color markup outside the amount parser.
    while true do
        local start, _, token = line:find("|([Hc])", pos)
        if not start then break end
        local _, finish
        if token == "H" then
            _, finish = line:find("^|H[^|]*|h.-|h", start)
        else
            _, finish = line:find("^|c%x%x%x%x%x%x%x%x", start)
        end
        finish = finish or start + 1
        parts[#parts + 1] = linkCoins(line:sub(pos, start - 1))
        parts[#parts + 1] = line:sub(start, finish)
        pos = finish + 1
    end
    parts[#parts + 1] = linkCoins(line:sub(pos))
    return table.concat(parts)
end

function atlas.displaySourceText(source, linkGold)
    local lines = {}
    for line in ((source or "") .. "\n"):gmatch("(.-)\n") do
        line = atlas.sourceInlineLinks(atlas.L(atlas.labelKey(line)))
        local priceLabel = line:match("^%s*([^:|{]+):") or line:match("^|c%x%x%x%x%x%x%x%x([^:|{]+):")
        priceLabel = atlas.sourceHeading(priceLabel)
        local isPrice = priceLabel == "Цена" or priceLabel == "Стоимость" or priceLabel == "Price" or priceLabel == "Cost"
        if isPrice then
            line = priceComponents(line)
                :gsub("(|Hitem:[^|]*|h|T[^|]*|t|h)%s*(%d)", "%1 + %2")
                :gsub("(|Hcurrency:[^|]*|h|T[^|]*|t|h)%s*(%d)", "%1 + %2")
                :gsub("([%s:+%(])(%d[%d ,%.  ]*)(|[HTA])", groupPriceAmount)
            if linkGold then line = linkGoldPrices(line) end
        end
        local label, value = line:match("^%s*([^:|{]+):%s*(.+)$")
        -- With icon-only prices the first word can be the conjunction between alternatives.
        lines[#lines + 1] = label and (displaySourceLabel(label) .. ": " .. (isPrice and atlas.sourceName(value) or atlas.displayName(value)))
            or atlas.displayName(displaySourceLabel(line))
    end
    return table.concat(lines, "\n")
end

local function achievementTitle(value)
    value = value:match("^%s*(.-)%s*$")
    local unquoted = value:match('^"(.-)"$') or value:match("^«(.-)»$")
    while unquoted do
        value = unquoted:match("^%s*(.-)%s*$")
        unquoted = value:match('^"(.-)"$') or value:match("^«(.-)»$")
    end
    return atlas.getLocale() ~= "ruRU" and ('"' .. value .. '"') or ("«" .. value .. "»")
end

-- A retired currency can unlock a purchase only on the character holding it.
-- Keep the original route intact so a bag change can restore it.
atlas.legacyPurchaseArchives = {}
for id, detail in pairs(atlas.legacySources or {}) do
    local routes = detail.state == "conditional" and detail.routes
    local route = routes and #routes == 1 and routes[1]
    if route and route.kind == "vendor" and route.reagent and route.required then
        atlas.legacyPurchaseArchives[id] = {
            spell = detail.spell, state = "unavailable", source = "Недоступно для получения",
            historyKey = detail.historyKey, period = detail.period, englishPeriod = detail.englishPeriod,
            conditions = detail.conditions, englishConditions = detail.englishConditions,
        }
    end
end

function atlas.legacySourceDetails(mount)
    if type(mount) ~= "table" then return end
    local unique = atlas.uniqueMounts and atlas.uniqueMounts[mount.id]
    local detail = atlas.legacySources and atlas.legacySources[mount.id]
    if not unique and (type(detail) ~= "table" or not number(detail.spell)) then return end
    local spell = mount.spell
    if not number(spell) and C_MountJournal and C_MountJournal.GetMountInfoByID then
        local _, journalSpell = C_MountJournal.GetMountInfoByID(mount.id)
        spell = journalSpell
    end
    -- A reused MountID must never inherit another spell's retired source.
    if not number(spell) then return end
    if unique and spell == unique.spell then return unique end
    if type(detail) == "table" and spell == detail.spell then
        local archive = atlas.legacyPurchaseArchives[mount.id]
        if archive then
            local route = detail.routes[1]
            if not inBags(route.reagent, route.required) then return archive end
        end
        local chest = detail.seasonalKeystone and atlas.challengeLootContainers and atlas.challengeLootContainers[mount.id]
        if chest and atlas.isActiveKeystoneInstance and atlas.isActiveKeystoneInstance(chest.instanceMap, chest.challengeMapID) then return end
        return detail
    end
end

function atlas.achievementIsFeat(id)
    if not number(id) or not GetAchievementCategory then return false end
    local ok, category = pcall(GetAchievementCategory, id)
    local seen = {}
    while ok and number(category) and category > 0 and not seen[category] do
        -- Same personal/guild roots used by Blizzard AchievementUI.
        if category == 81 or category == 15093 then return true end
        seen[category] = true
        if not GetCategoryInfo then break end
        local name
        ok, name, category = pcall(GetCategoryInfo, category)
    end
    return false
end

local function achievementInfo(id)
    if not GetAchievementInfo then return end
    local actualID, name, _, completed, _, _, _, _, _, icon, _, _, _, _, statistic = GetAchievementInfo(id)
    if not readable(actualID) or actualID ~= id or (readable(statistic) and statistic == true) then return end
    if not readable(name) or type(name) ~= "string" or name == "" then name = nil end
    if not readable(icon) then icon = nil end
    return name, icon, readable(completed) and completed == true
end

function atlas.achievementProgress(id)
    if not number(id) or id == 0 or not GetAchievementNumCriteria or not GetAchievementCriteriaInfo then return end
    if C_AchievementInfo and C_AchievementInfo.IsValidAchievement and not C_AchievementInfo.IsValidAchievement(id) then return end
    -- Retail CriteriaTree 72237 requires 100 reputations. The visible rows are only faction subgroups.
    if id == 12866 then return nil, nil, true end
    local total = GetAchievementNumCriteria(id)
    if not number(total) then waitForCardData("achievement", id); return end
    if total < 1 then
        if cardDependencies and GetAchievementInfo then
            local actualID, name = GetAchievementInfo(id)
            if not number(actualID) or actualID ~= id or not guideLabel(name) then waitForCardData("achievement", id) end
        end
        return
    end
    if total == 1 then
        local _, _, done, quantity, required = GetAchievementCriteriaInfo(id, 1)
        if number(quantity) and number(required) and required > 1 then
            return math.min(quantity, required), required, true
        end
        local ready = number(required) and required == 1 and readable(done) and type(done) == "boolean"
        if not ready then waitForCardData("achievement", id) end
        return nil, nil, ready
    end
    local completed = 0
    for index = 1, total do
        local _, _, done = GetAchievementCriteriaInfo(id, index)
        if not readable(done) or type(done) ~= "boolean" then waitForCardData("achievement", id); return end
        if done then completed = completed + 1 end
    end
    return completed, total, true
end

local function indexedAchievement(title, rewardMount)
    if not achievementReady then return end
    local id = achievementNames[key(title)]
    if id == nil then id = achievementAliases[achievementKey(title)] end
    if id then return id end
    return achievementRewards[rewardMount] or nil
end

local function achievementReward(mountID, spell, id, candidate)
    local api, journal = C_AchievementInfo, C_MountJournal
    if not api or not api.GetRewardItemID or not journal or not journal.GetMountFromItem
        or api.IsValidAchievement and not api.IsValidAchievement(id) then return end
    local reward = api.GetRewardItemID(id)
    if not number(reward) or reward == 0 then return end
    local rewardMount = journal.GetMountFromItem(reward)
    if not number(rewardMount) or rewardMount == 0 then return end
    if rewardMount == mountID then return reward end
    if candidate and candidate.rewardVariants and journal.GetMountInfoByID then
        local target, alternate
        for _, variant in ipairs(candidate.rewardVariants) do
            if variant.mount == mountID and variant.spell == spell then target = true end
            if variant.item == reward and variant.mount == rewardMount then
                local _, rewardSpell = journal.GetMountInfoByID(rewardMount)
                alternate = readable(rewardSpell) and rewardSpell == variant.spell
            end
        end
        if target and alternate then return reward end
    end
end

local achievementFactions = { Alliance = "Alliance", Horde = "Horde", ["Альянс"] = "Alliance", ["Орда"] = "Horde" }
local function achievementLabel(label)
    label = atlas.sourceHeading(label)
    return label == "Достижение" or label == "Achievement" or label == "Великий подвиг" or label == "Feats of Strength"
end

local function sourceAchievement(mount, title, singleSource, purchase, routeFaction)
    local source = atlas.achievementSources and atlas.achievementSources[mount.id]
    if not source then return end
    local journal = C_MountJournal
    local spell, faction = mount.spell, achievementFactions[routeFaction or mount.faction]
    if journal and journal.GetMountInfoByID and (not number(spell) or (not faction and #source.candidates > 1)) then
        local _, nativeSpell, _, _, _, _, _, restricted, nativeFaction = journal.GetMountInfoByID(mount.id)
        if not number(spell) then spell = nativeSpell end
        if not faction and readable(restricted) and restricted and number(nativeFaction) then
            faction = nativeFaction == 0 and "Horde" or nativeFaction == 1 and "Alliance" or nil
        end
    end
    if not number(spell) or spell ~= source.spell then return end
    local player = not faction and UnitFactionGroup and UnitFactionGroup("player")
    local playerFaction = readable(player) and achievementFactions[player]
    local sourceTitle = key(title)
    local context = table.concat({ atlas.getLocale(), spell, faction or "", playerFaction or "",
        purchase and "purchase" or "reward", sourceTitle }, "\001")
    local cached = achievementSourcesByRoute[mount.id]
    if cached and cached[context] then return cached[context], spell end
    local titleKey = achievementAlias(sourceTitle)
    local selected, candidateCount, bestRank, ambiguous = nil, 0, 0, false
    local combined = source.combined and not purchase and {}
    for _, candidate in ipairs(source.candidates) do
        if (not candidate.faction or not faction or candidate.faction == faction)
            and (candidate.vendorRequirement == true) == (purchase == true) then
            candidateCount = candidateCount + 1
            local matchesTitle = candidate.name and achievementKey(candidate.name) == titleKey
                or candidate.englishName and achievementKey(candidate.englishName) == titleKey
            if not matchesTitle then
                for _, caption in ipairs(candidate.journalTitles or {}) do
                    if achievementKey(caption) == titleKey then matchesTitle = true; break end
                end
            end
            if not matchesTitle then
                local name = achievementInfo(candidate.id)
                matchesTitle = name and achievementKey(name) == titleKey
            end
            if combined and matchesTitle then combined[#combined + 1] = candidate end
            local reward
            if not combined and not purchase and (#source.candidates > 1 or not matchesTitle and singleSource) then
                reward = achievementReward(mount.id, spell, candidate.id, candidate)
            end
            local rank = matchesTitle and (reward and 3 or 2) or reward and singleSource and 1
            if rank then
                local matchesPlayer = candidate.faction and candidate.faction == playerFaction
                rank = rank * 2 + (matchesPlayer and 1 or 0)
                if rank > bestRank then
                    bestRank, ambiguous, selected = rank, false, candidate
                elseif rank == bestRank and selected.id ~= candidate.id then
                    ambiguous = true
                end
            end
        end
    end
    if combined and #combined > 1 then return nil, nil, true, combined end
    if ambiguous then return nil, nil, true end
    -- Only retain an identity that cannot change when a competing reward finishes loading.
    if selected and candidateCount == 1 and bestRank >= 4 then
        cached = cached or {}
        achievementSourcesByRoute[mount.id], cached[context] = cached, selected
    end
    return selected, spell
end

local function achievementForSource(mount, title, singleSource, purchase, faction, catalogOnly)
    local explicitID = tonumber(title:match("|Hachievement:(%d+)"))
    if explicitID and explicitID > 0 then return explicitID end
    local candidate, spell, ambiguous, combined = sourceAchievement(mount, title, singleSource, purchase, faction)
    if candidate then return candidate.id, candidate, spell end
    if combined then return nil, nil, nil, combined end
    if ambiguous or purchase or catalogOnly then return end
    local id = indexedAchievement(title, singleSource and mount.id or nil)
    if not id then indexAchievements() end
    return id
end

local function decorateAchievement(id, title, purchase, label)
    local name, icon, completed
    if id then
        name, icon, completed = achievementInfo(id)
        icon = icon or achievementIcons[id]
        if name and not purchase and atlas.achievementIsFeat(id) then label = atlas.L("SOURCE_FEATS_OF_STRENGTH") .. ": " end
    end
    local value = achievementTitle(name or plain(title))
    local shield = "|TInterface\\AchievementFrame\\UI-Achievement-Shields-NoPoints:18:18:0:0:128:128:0:64:0:64|t"
    local badge = icon and ("|T" .. icon .. ":16:16:0:0|t") or shield
    local line = label .. badge .. " |cffffd200" .. (id and ("|Hachievement:" .. id .. "|h" .. value .. "|h") or value) .. "|r"
    return completed and objectiveLine(line, true) or line
end

local function decorateAchievementSource(mount, title, label, singleSource, purchase, faction, catalogOnly)
    local id, _, _, combined = achievementForSource(mount, title, singleSource, purchase, faction, catalogOnly)
    if combined then
        local alternatives = {}
        for _, candidate in ipairs(combined) do
            local caption = atlas.getLocale() ~= "ruRU" and candidate.englishName or candidate.name
            alternatives[#alternatives + 1] = decorateAchievement(candidate.id, caption, false, label)
        end
        return table.concat(alternatives, "\n")
    end
    if id or not catalogOnly then return decorateAchievement(id, title, purchase, label) end
end

function atlas.historicalAchievementSource(mount)
    if not mount.unavailable or not (atlas.achievementSources and atlas.achievementSources[mount.id]) then return end
    local lines = {}
    for line in atlas.normalizeSource(mount.journalSourceRaw):gmatch("[^\n]+") do
        local label, title = line:match("^%s*([^:]+):%s*(.+)$")
        if achievementLabel(label) then
            local text = decorateAchievementSource(mount, title, displaySourceLabel(label) .. ": ", false, false, mount.faction, true)
            if text then lines[#lines + 1] = text end
        end
    end
    if #lines > 0 then return table.concat(lines, "\n") end
end

function atlas.achievementRouteChoices(mount)
    local source = atlas.achievementSources and atlas.achievementSources[mount.id]
    if mount.kind ~= "Достижение" or not source or source.spell ~= mount.spell then return end
    local choices = {}
    for _, candidate in ipairs(source.candidates) do
        if candidate.routeExpansion then
            local id = candidate.id
            local name = atlas.getLocale() ~= "ruRU" and candidate.englishName or candidate.name
            local sourceText = atlas.L("UI_ACHIEVEMENT") .. ": |Hachievement:" .. id .. "|h" .. name .. "|h"
            choices[#choices + 1] = { category = "achievement", compact = true, routeCaption = candidate.routeExpansion,
                view = { id = mount.id, spell = mount.spell, kind = mount.kind, journalSourceRaw = sourceText } }
        end
    end
    if #choices > 0 then return choices end
end

function atlas.sourceAchievementReward(mount, view)
    if view.purchaseRequirement or view.vendorName then return end
    local source = atlas.normalizeSource(view.journalSourceOverride or view.journalSourceRaw or view.journalSource)
    local item, faction = nil, view.faction
    for line in source:gmatch("[^\n]+") do
        local label, title = line:match("^%s*([^:]+):%s*(.+)$")
        if not label then faction = achievementFactions[plain(line):match("^%s*(.-)%s*$")] or faction end
        if achievementLabel(label) then
            local id, candidate, spell = achievementForSource(mount, title, false, false, faction)
            if candidate and candidate.rewardSpell and candidate.rewardSpell == mount.spell then return nil, true end
            if id then item = achievementReward(mount.id, spell or mount.spell, id, candidate) or item end
        end
    end
    return item
end

local function matchesQuestName(quest, name, id)
    if (quest.name and key(quest.name) == name) or (quest.englishName and key(quest.englishName) == name) then return true end
    for _, alias in ipairs(quest.journalNames or {}) do
        if key(alias) == name then return true end
    end
    -- The same request also subscribes the visible card to a cold quest title.
    local link = atlas.sourceQuestReference(id or quest.id)
    local title = link and link:match("|h%[(.-)%]|h")
    return title and key(title) == name
end

local function journalQuest(mount, spell, title)
    local reward = atlas.questMountRewards and atlas.questMountRewards[mount.id]
    if not number(spell) or not reward or reward.spell ~= spell then return end
    local name = key(title)
    local match, factionMatch, ambiguous, factionAmbiguous
    for _, quest in ipairs(reward.quests) do
        if matchesQuestName(quest, name) then
            ambiguous = ambiguous or match and match.id ~= quest.id
            match = quest
            if atlas.questMatchesPlayerFaction and atlas.questMatchesPlayerFaction(quest) then
                factionAmbiguous = factionAmbiguous or factionMatch and factionMatch.id ~= quest.id
                factionMatch = quest
            end
        end
    end
    -- The journal can name the start of a chain with several identically named stages.
    local chain = (atlas.questAcquisitionChains or {})[mount.id]
    if chain and chain.spell == spell and chain.stageTitle and matchesQuestName(chain.stageTitle, name, chain.firstQuest) then
        if not match then return chain.firstQuest, atlas.dataName(chain.stageTitle) end
        return
    end
    if ambiguous then match = not factionAmbiguous and factionMatch end
    if match then return match.id, atlas.dataName(match) end
end

local function matchesRenownQuest(mount, value)
    local id = tonumber(value:match("^{quest:(%d+)}$") or value:match("|Hquest:(%d+)"))
    if not id then return journalQuest(mount, mount.spell, value) end
    local reward = atlas.questMountRewards[mount.id]
    if reward and reward.spell == mount.spell then
        for _, quest in ipairs(reward.quests) do
            if id == quest.id then return true end
        end
    end
    local chain = atlas.questAcquisitionChains[mount.id]
    if chain and chain.spell == mount.spell and chain.stageTitle then
        for _, step in ipairs(chain.quests) do
            if id == step then return true end
        end
    end
end

function atlas.decorateSource(mount)
    local source = (atlas.vendorTokenSource and atlas.vendorTokenSource(mount))
        or mount.journalSourceOverride or (mount.unavailable and mount.journalSource)
        or mount.journalSourceRaw or mount.journalSource or ""
    local legacy = atlas.legacySourceDetails(mount)
    if legacy and type(legacy.source) == "string" and legacy.source ~= ""
        and not (mount.directSourceGrant and mount.journalSourceOverride) then source = atlas.L(atlas.labelKey(legacy.source)) end
    source = atlas.normalizeSource(source)
    if atlas.merchantPriceSource and not mount.vendorPriceResolved then
        source = atlas.merchantPriceSource(mount, source, mount.vendorName)
    end
    local questDetail = atlas.journalSourceDetails and atlas.journalSourceDetails[mount.id]
    local campaignDone, campaignTotal
    if questDetail and questDetail.adventureCampaign and questDetail.spell == mount.spell
        and (source == questDetail.source or source == questDetail.englishSource) then
        local campaign = questDetail.adventureCampaign
        local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(campaign.currency)
        local quantity = readable(info) and type(info) == "table" and info.quantity
        campaignTotal = campaign.required
        campaignDone = number(quantity) and math.min(quantity, campaignTotal) or nil
    end
    if questDetail and type(questDetail.quests) == "table" then
        local normalized = atlas.searchKey(source)
        local matching = (questDetail.source and normalized == atlas.searchKey(atlas.normalizeSource(atlas.L(atlas.labelKey(questDetail.source)))))
            or (questDetail.englishSource and normalized == atlas.searchKey(atlas.normalizeSource(questDetail.englishSource)))
        for _, expected in ipairs(questDetail.replacesSource or {}) do
            if normalized == atlas.searchKey(atlas.normalizeSource(expected)) then matching = true; break end
        end
        if not matching then questDetail = nil end
    else
        questDetail = nil
    end
    local questRenown = (atlas.questRenownRequirements or {})[mount.id]
    local questRenownFaction
    if questRenown and questRenown.spell == mount.spell then
        for line in source:gmatch("[^\n]+") do
            local label, value = line:match("^([^:]+):%s*(.+)$")
            label = atlas.sourceHeading(label)
            if label == "Задание" or label == "Квест" or label == "Quest" then
                if matchesRenownQuest(mount, value) then
                    source = atlas.appendMajorRenown(source, questRenown)
                    questRenownFaction = questRenown.faction
                end
                break
            end
        end
    end
    local lines, sourceLines = {}, {}
    local achievementLines = 0
    local purchaseRequirement = mount.purchaseRequirement == true or mount.vendorName ~= nil
    for line in (source .. "\n"):gmatch("(.-)\n") do
        sourceLines[#sourceLines + 1] = line
        if achievementLabel(line:match("^%s*([^:]+):%s*.+")) then
            achievementLines = achievementLines + 1
        end
    end
    local currentFaction, currentCovenant, questIndex = nil, nil, 0
    local achievementFaction = mount.faction
    for index, line in ipairs(sourceLines) do
        local label, value = line:match("^(%s*[^:{]+:%s*)(.+)$")
        local kind = atlas.sourceHeading(label and label:match("^%s*([^:]+)"))
        if not kind then achievementFaction = achievementFactions[plain(line):match("^%s*(.-)%s*$")] or achievementFaction end
        if label then label = displaySourceLabel(kind) .. ": "; line = label .. value end
        if achievementLabel(kind) then
            line = decorateAchievementSource(mount, value, label, achievementLines == 1, purchaseRequirement, achievementFaction)
        elseif kind == "Квест" or kind == "Задание" or kind == "Локальное задание"
            or kind == "Задание гарнизона" or kind == "Quest" or kind == "World Quest" or kind == "Garrison Mission" then
            local mission = kind == "Задание гарнизона" or kind == "Garrison Mission"
            if not mission then questIndex = questIndex + 1 end
            -- Explicit markup is resolved by displaySourceText. It already
            -- describes the linked fragment and must stay separate from prose.
            if not value:find(inlineQuestPattern) and not value:find(inlineMissionPattern) then
                local id = not mission and tonumber(value:match("|Hquest:(%d+)"))
                local spell = mount.spell
                if not mission then
                    if not number(spell) and C_MountJournal and C_MountJournal.GetMountInfoByID then
                        spell = select(2, C_MountJournal.GetMountInfoByID(mount.id))
                    end
                    if not id and questDetail and questDetail.spell == spell and type(questDetail.quests) == "table" then
                        id = questDetail.quests[questIndex]
                    end
                end
                local title = plain(value)
                local suffix = title:match("(%s+—%s+.+)$") or title:match("(%s+–%s+.+)$") or ""
                if suffix ~= "" then title = title:sub(1, #title - #suffix) end
                title = title:gsub("^%[", ""):gsub("%]$", "")
                title = title:match('^"(.-)"$') or title:match("^«(.-)»$") or title
                if not id and not mission then
                    local questID, caption = journalQuest(mount, spell, title)
                    if questID then id, title = questID, caption or title end
                end
                local link = id and atlas.sourceQuestReference(id, title)
                if not id and (title == "стойла гарнизона" or title == "Стойла гарнизона" or title == "Garrison Stables") then
                    label = atlas.L("UI_LOCATION") .. ": "
                end
                line = label .. (link or title) .. suffix
            end
        elseif kind == "Ковенант" or kind == "Covenant" then
            currentFaction = nil
            currentCovenant = atlas.covenantSourceID(value)
            line = label .. decorateCovenant(value)
        elseif kind == "Фракция" or kind == "Репутация" or kind == "Faction" or kind == "Reputation" then
            currentCovenant = nil
            local id, required, covenantID = factionRequirement(value)
            if not id and not factionIndexed then
                indexFactions()
                id, required = factionRequirement(value)
            end
            local nextLabel = atlas.sourceHeading((sourceLines[index + 1] or ""):match("^%s*([^:]+):"))
            if nextLabel == "Известность" or nextLabel == "Renown" then
                currentFaction = majorFactionNames[key(value)] or id
                if not currentFaction and questRenownFaction then
                    local faction = questRenownFaction
                    if key(value) == key(faction.name) or key(value) == key(faction.englishName) then currentFaction = faction.id end
                end
            else
                local current = id and reputation(id)
                local status, met = reputationStatus(current, required)
                if covenantID and current and current.name then line = label .. current.name .. " (" .. required .. ")" end
                line = objectiveLine(line .. status, met)
            end
        elseif kind == "Известность" or kind == "Renown" then
            local required, name = renownRequirement(value)
            if required and required > 0 then
                if not factionIndexed then indexFactions() end
                local factionID = currentFaction
                if name then factionID = majorFactionNames[key(name)] end
                local level
                if not name and not factionID and currentCovenant then
                    level = covenantRenownLevel(currentCovenant)
                else
                    level = renownLevel(factionID)
                end
                line = decorateRenown(line, required, level)
            end
            currentFaction, currentCovenant = nil, nil
        elseif kind == "Цена" or kind == "Стоимость" or kind == "Cost" or kind == "Price" then
            local price, met = decoratePrice(value)
            line = objectiveLine(label .. price, met)
        end
        if line:match("^%s*$") then currentFaction, currentCovenant = nil, nil end
        lines[#lines + 1] = line
    end
    return atlas.displaySourceText(table.concat(lines, "\n"), true), campaignDone, campaignTotal
end

function atlas.openAchievement(id)
    if not number(id) or id <= 0 or (InCombatLockdown and InCombatLockdown()) then return false end
    if C_AchievementInfo and C_AchievementInfo.IsValidAchievement and not C_AchievementInfo.IsValidAchievement(id) then return false end
    if not AchievementFrame_SelectAchievement then C_AddOns.LoadAddOn("Blizzard_AchievementUI") end
    if not AchievementFrame or not AchievementFrame_SelectAchievement then return false end
    if AchievementFrame_ToggleAchievementFrame then
        -- SelectAchievement alone keeps the current statistics/guild/comparison
        -- view. Use Blizzard's normal entry point to establish the right tab.
        local isGuild = select(12, GetAchievementInfo(id))
        if AchievementFrame:IsShown() then HideUIPanel(AchievementFrame) end
        AchievementFrame_ToggleAchievementFrame(false, isGuild == true)
        if not AchievementFrame:IsShown() then return false end
    else
        ShowUIPanel(AchievementFrame)
    end
    AchievementFrame_SelectAchievement(id)
    if MountAtlasWindow then MountAtlasWindow:Hide() end
    return true
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "UPDATE_FACTION", "MAJOR_FACTION_RENOWN_LEVEL_CHANGED", "MAJOR_FACTION_UNLOCKED",
    "COVENANT_CHOSEN", "COVENANT_SANCTUM_RENOWN_LEVEL_CHANGED", "PLAYER_ENTERING_WORLD", "ACHIEVEMENT_EARNED",
    "GARRISON_TALENT_COMPLETE", "GARRISON_TALENT_UPDATE",
    "NEUTRAL_FACTION_SELECT_RESULT", "PLAYER_GUILD_UPDATE", "VIGNETTES_UPDATED",
    "PLAYER_MONEY", "BAG_UPDATE_DELAYED", "CURRENCY_DISPLAY_UPDATE", "RECEIVED_ACHIEVEMENT_LIST",
    "QUEST_DATA_LOAD_RESULT", "ITEM_DATA_LOAD_RESULT", "SPELL_DATA_LOAD_RESULT", "CRITERIA_UPDATE", "PLAYER_LEVEL_UP" }) do
    events:RegisterEvent(event)
end
events:SetScript("OnEvent", function(_, event, id, success)
    if event == "PLAYER_ENTERING_WORLD" then huntMarker = nil end
    if event == "VIGNETTES_UPDATED" then
        local source = atlas.rotationLoot and atlas.rotationLoot[1304]
        if source and huntMarker ~= nil then
            local visible = hasHuntMarker(source.vignette)
            if visible ~= huntMarker then
                huntMarker = visible
                if atlas.queueAttemptRefresh then atlas.queueAttemptRefresh(true) end
            end
        end
        return
    end
    -- Base item links can contain the player's level. Rebuild them after a level-up.
    if event == "PLAYER_LEVEL_UP" then itemDetails = {}; notify(); return end
    if event == "PLAYER_GUILD_UPDATE" and (not readable(id) or id ~= "player") then return end
    local loads = event == "ITEM_DATA_LOAD_RESULT" and sourceItemLoads
        or event == "QUEST_DATA_LOAD_RESULT" and questLoads or event == "SPELL_DATA_LOAD_RESULT" and spellLoads
    if event == "QUEST_DATA_LOAD_RESULT" and number(id) and success == true
        and (questLoads[id] or atlas.questTitleGaps and atlas.questTitleGaps[id]) then
        success = (nativeSourceQuestLink(id) or nativeQuestTitle(id)) ~= nil
    end
    if loads and number(id) and loads[id] == "prefetch" then
        -- No visible consumer has subscribed to this request.
        loads[id] = success == true and "loaded" or nil
        return
    end
    if event == "ITEM_DATA_LOAD_RESULT" then
        if not number(id) or not sourceItemPending(id) then return end
        if success ~= true and sourceItemLoads[id] == "retry" then return end
        if success ~= true and sourceItemLoads[id] == "pending" then
            local loads = sourceItemLoads
            loads[id] = "retry"
            C_Timer.After(1, function()
                if loads == sourceItemLoads then requestSourceItem(id, true) end
            end)
            return
        end
        sourceItemLoads[id] = success == true and "loaded" or "failed"
        cardDataChanged("item", id)
        if mountQualityItems[id] then
            mountQualityItems[id] = nil
            if success == true then mountQualitiesQueued = true end
        end
        if success == true then notify() end
        return
    end
    if event == "QUEST_DATA_LOAD_RESULT" then
        if not number(id) then return end
        local state = questLoads[id]
        local late = success == true and (state == "retry" or state == "failed")
        if state ~= "pending" and state ~= "retryPending" and not late then return end
        if state == "pending" and success ~= true then
            local loads = questLoads
            loads[id] = "retry"
            C_Timer.After(1, function()
                if loads == questLoads then requestQuest(id, true) end
            end)
            return
        end
        questLoads[id] = success == true and "loaded" or "failed"
        cardDataChanged("quest", id)
        if success == true then notify() end
        return
    end
    if event == "SPELL_DATA_LOAD_RESULT" then
        if not number(id) or not spellLoads[id] or spellLoads[id] == "loaded" then return end
        spellLoads[id] = success == true and "loaded" or "failed"
        cardDataChanged("spell", id)
        if success == true then notify() end
        return
    end
    if event == "CRITERIA_UPDATE" then cardDataChanged("achievement"); return end
    if event == "PLAYER_ENTERING_WORLD" then spellLoads = {} end
    if event == "PLAYER_ENTERING_WORLD" then questLoads, questRetryTimes, sourceItemLoads, mountQualityItems = {}, {}, {}, {} end
    if event == "RECEIVED_ACHIEVEMENT_LIST" or event == "NEUTRAL_FACTION_SELECT_RESULT" or event == "PLAYER_GUILD_UPDATE" then
        if event == "RECEIVED_ACHIEVEMENT_LIST" then cardDataChanged("achievement") end
        achievementAttempts = 0
        if achievementScan then achievementRescan = true else achievementReady = false end
        notify()
        return
    end
    if event == "ACHIEVEMENT_EARNED" then cardDataChanged("achievement", id); notify(); return end
    if factionScan or (event == "UPDATE_FACTION" and GetTime() < quietFactionUntil) then return end
    if event == "PLAYER_ENTERING_WORLD" or event == "MAJOR_FACTION_UNLOCKED" or event == "UPDATE_FACTION" then
        factionIndexed = false
        factionNames = {}
        majorFactionNames = {}
    end
    notify()
end)
