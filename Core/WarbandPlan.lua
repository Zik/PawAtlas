local _, atlas = ...
local accountLootSources = atlas.accountLootSources or {}
local personalPlanID = "personal"
local maxProfiles, maxName = 20, 48

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function cleanPlanName(value)
    if not readable(value) or type(value) ~= "string" or #value > maxName * 4
        or value:find("[%c|<>]") then return end
    value = value:match("^ *(.-) *$")
    local index, length = 1, 0
    while index <= #value do
        local byte = value:byte(index)
        local width, code, minimum = 1, byte, 0
        if byte >= 0xC2 and byte <= 0xDF then width, code, minimum = 2, byte - 0xC0, 0x80
        elseif byte >= 0xE0 and byte <= 0xEF then width, code, minimum = 3, byte - 0xE0, 0x800
        elseif byte >= 0xF0 and byte <= 0xF4 then width, code, minimum = 4, byte - 0xF0, 0x10000
        elseif byte >= 0x80 then return end
        for offset = 1, width - 1 do
            local continuation = value:byte(index + offset)
            if not continuation or continuation < 0x80 or continuation > 0xBF then return end
            code = code * 64 + continuation - 0x80
        end
        if code < minimum or code > 0x10FFFF or (code >= 0xD800 and code <= 0xDFFF)
            or (code >= 0x80 and code <= 0x9F) or code == 0x061C or code == 0xFEFF
            or (code >= 0x200B and code <= 0x200F) or (code >= 0x2028 and code <= 0x202E)
            or (code >= 0x2060 and code <= 0x206F) then return end
        index, length = index + width, length + 1
        if length > maxName then return end
    end
    return value
end
atlas.cleanPlanName = cleanPlanName

local function number(value)
    return readable(value) and type(value) == "number" and value >= 0 and value < math.huge
end

local function playerGUID()
    local guid = UnitGUID and UnitGUID("player")
    return readable(guid) and type(guid) == "string" and guid ~= "" and guid or nil
end

local function savedAccount()
    return type(MountAtlasAccountDB) == "table" and MountAtlasAccountDB or nil
end

local function accountForWrite()
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    return MountAtlasAccountDB
end

local awaitingLoginCharacter
function atlas.selectPlanCharacter(guid)
    awaitingLoginCharacter = false
    if atlas.isWarbandCharacterHidden(guid) then guid = nil end
    local db = accountForWrite()
    if type(db.settings) ~= "table" then db.settings = {} end
    db.settings.plannerCharacterGUID = guid
    if atlas.queueExpeditionStatsRefresh then atlas.queueExpeditionStatsRefresh() end
    if atlas.queuePlanBrokerStatsRefresh then atlas.queuePlanBrokerStatsRefresh() end
end

local function database()
    local db = accountForWrite()
    for _, key in ipairs({ "plan", "planRemoved", "planMigrations" }) do
        if type(db[key]) ~= "table" then db[key] = {} end
    end
    local guid = playerGUID()
    if guid and type(MountAtlasDB) == "table" and not MountAtlasDB.planMigrated and not db.planMigrations[guid] then
        local order = type(db.planOrder) == "table" and db.planOrder
        local migrated = {}
        for id, enabled in pairs(type(MountAtlasDB.plan) == "table" and MountAtlasDB.plan or {}) do
            local key = tostring(id)
            if enabled and not db.planRemoved[key] and not db.plan[key] then
                db.plan[key] = true
                migrated[#migrated + 1] = key
            end
        end
        if order then
            table.sort(migrated)
            for _, key in ipairs(migrated) do order[#order + 1] = key end
        end
        -- Kept separately from character snapshots: removing a character or a
        -- shared target must not replay its legacy personal plan on next login.
        MountAtlasDB.planMigrated = true
        db.planMigrations[guid] = true
    end
    return db
end

local function planChanged()
    if atlas.queuePlanBrokerRefresh then atlas.queuePlanBrokerRefresh() end
    if atlas.queueExpeditionTrackerRefresh then atlas.queueExpeditionTrackerRefresh() end
    if atlas.refreshTreePlanMarks then atlas.refreshTreePlanMarks() end
end

local function profileStore(db)
    local store = db and db.planProfiles
    if type(store) == "table" and store.version == 1
        and type(store.entries) == "table" and type(store.order) == "table" then return store end
end

local function planRecord(db, profileID)
    if not profileID or profileID == personalPlanID then
        return db and type(db.plan) == "table" and db or nil
    end
    local store = profileStore(db)
    local entry = store and store.entries[profileID]
    if type(entry) == "table" and type(entry.name) == "string"
        and type(entry.plan) == "table" and type(entry.planOrder) == "table" then return entry end
end

local function anniversaryKey(id)
    return id .. ":tanaris"
end

local function parsePlanKey(key)
    if not readable(key) then return end
    if type(key) == "string" then
        local eventID = key:match("^(%d+):tanaris$")
        local id = tonumber(eventID)
        if number(id) and id > 0 and key == anniversaryKey(id) then return id, "anniversary" end
    end
    local id = tonumber(key)
    if number(id) and id > 0 and id % 1 == 0 and tostring(id) == tostring(key) then return id end
end

local function anniversaryRoute(id)
    return atlas.anniversaryRoutes and atlas.anniversaryRoutes[id]
end

local function anniversaryActive()
    if atlas.anniversaryActive then return atlas.anniversaryActive() end
end

function atlas.planTargetKey(mount)
    if mount.planRoute == "anniversary" then return anniversaryKey(mount.id) end
    return mount.id
end

function atlas.planTargetMount(id, routeKind, baseMount)
    if routeKind ~= "anniversary" then return baseMount or atlas.mountByID(id) end
    local route = anniversaryRoute(id)
    local base = route and (baseMount or atlas.mountByID(id) or atlas.resolveJournalMount(id))
    if not base then return end
    local mount = {}
    for key, value in pairs(base) do mount[key] = value end
    mount.planRoute, mount.planKey, mount.planRouteData = routeKind, anniversaryKey(id), route
    mount.planFrequency, mount.planMap = route.frequency, route.map
    mount.place, mount.englishPlace = route.place or base.place, route.englishPlace or base.englishPlace
    return mount
end

function atlas.planProfiles()
    local result = { { id = personalPlanID, name = atlas.L("UI_PERSONAL_PLAN") } }
    local db = savedAccount()
    local store = profileStore(db)
    if not store then return result end
    local seen = {}
    for _, id in ipairs(store.order) do
        local entry = type(id) == "string" and id ~= personalPlanID and planRecord(db, id)
        if entry and not seen[id] then
            result[#result + 1], seen[id] = { id = id, name = entry.name }, true
        end
    end
    return result
end

function atlas.movePlanProfile(id, anchorID, after)
    if not readable(id) or not readable(anchorID) or type(id) ~= "string" or type(anchorID) ~= "string"
        or id == personalPlanID or anchorID == personalPlanID or id == anchorID then return false end
    local store = profileStore(savedAccount())
    if not store then return false end

    local profiles, order = atlas.planProfiles(), {}
    local sourceIndex, anchorIndex
    for i = 2, #profiles do
        local profileID = profiles[i].id
        order[#order + 1] = profileID
        if profileID == id then sourceIndex = #order end
        if profileID == anchorID then anchorIndex = #order end
    end
    if not sourceIndex or not anchorIndex or sourceIndex == anchorIndex + (after and 1 or -1) then return false end

    table.remove(order, sourceIndex)
    if sourceIndex < anchorIndex then anchorIndex = anchorIndex - 1 end
    table.insert(order, anchorIndex + (after and 1 or 0), id)
    store.order = order
    planChanged()
    return true
end

function atlas.activePlanID()
    local db = savedAccount()
    local settings = db and db.settings
    local id = type(settings) == "table" and settings.plannerPlanID
    return type(id) == "string" and planRecord(db, id) and id or personalPlanID
end

function atlas.activePlanName()
    local id = atlas.activePlanID()
    return id == personalPlanID and atlas.L("UI_PERSONAL_PLAN") or planRecord(savedAccount(), id).name
end

local function setActivePlan(db, id)
    if type(db.settings) ~= "table" then db.settings = {} end
    db.settings.plannerPlanID = id
    planChanged()
end

function atlas.selectPlan(id)
    if type(id) ~= "string" or (id ~= personalPlanID and not planRecord(savedAccount(), id)) then return false end
    if id ~= atlas.activePlanID() then setActivePlan(accountForWrite(), id) end
    return true
end

function atlas.renamePlan(id, name)
    local entry = type(id) == "string" and id ~= personalPlanID and planRecord(savedAccount(), id)
    if not entry then return false, "profile" end
    name = cleanPlanName(name)
    if not name or name == "" then return false, "name" end
    if entry.name ~= name then
        entry.name = name
        if id == atlas.activePlanID() then planChanged() end
    end
    return true
end

function atlas.deletePlanProfile(id)
    local db = savedAccount()
    if type(id) ~= "string" or id == personalPlanID or not planRecord(db, id) then
        return false, "profile"
    end
    local active = atlas.activePlanID() == id
    local store = profileStore(db)
    store.entries[id] = nil
    for index = #store.order, 1, -1 do
        if store.order[index] == id then table.remove(store.order, index) end
    end
    if active then setActivePlan(db, personalPlanID) end
    return true
end

function atlas.addImportedPlan(name, ids)
    local db = savedAccount()
    local store = profileStore(db)
    if db and db.planProfiles ~= nil and not store then return nil, "profiles_version" end
    if store then
        local count = 0
        for _ in pairs(store.entries) do count = count + 1 end
        if count >= maxProfiles then return nil, "profiles_limit" end
    end
    local entry = { name = name, plan = {}, planOrder = {} }
    for _, id in ipairs(ids) do
        local key = tostring(id)
        entry.plan[key], entry.planOrder[#entry.planOrder + 1] = true, key
    end
    db = accountForWrite()
    store = store or { version = 1, nextID = 1, order = {}, entries = {} }
    local nextID = store.nextID
    if not number(nextID) or nextID < 1 or nextID > 2147483647 or nextID % 1 ~= 0 then
        return nil, "profiles_version"
    end
    local id = "import:" .. nextID
    while store.entries[id] do
        nextID = nextID + 1
        id = "import:" .. nextID
    end
    store.nextID = nextID + 1
    store.entries[id], store.order[#store.order + 1] = entry, id
    db.planProfiles = store
    setActivePlan(db, id)
    return id
end

local function eachPlan(db, callback)
    local personal = planRecord(db)
    if personal then callback(personal, db.planRemoved) end
    local store = profileStore(db)
    if not store then return end
    for id in pairs(store.entries) do
        local record = id ~= personalPlanID and planRecord(db, id)
        if record then callback(record) end
    end
end

function atlas.isPlanned(mount, profileID)
    local record = planRecord(savedAccount(), profileID)
    return record ~= nil and record.plan[tostring(atlas.planTargetKey(mount))] == true
end

local function removePlanTarget(record, key, removed)
    if not record.plan[key] then return false end
    local mountKey = tostring(key)
    record.plan[key] = nil
    if removed then removed[mountKey] = true end
    local order = record.planOrder
    if type(order) == "table" then
        for i = #order, 1, -1 do
            if tostring(order[i]) == mountKey then table.remove(order, i) end
        end
    end
    return true
end

local function notifyCompletion(changed)
    if changed then
        planChanged()
        if atlas.refreshDetails then atlas.refreshDetails() end
    end
    return changed
end

local function ensurePlanOrder(record, profileID)
    if type(record.planOrder) == "table" then return record.planOrder end
    local order = {}
    for _, target in ipairs(atlas.planTargets(false, profileID)) do
        order[#order + 1] = tostring(atlas.planTargetKey(target))
    end
    record.planOrder = order
    return order
end

function atlas.expireAnniversaryTargets()
    local active, occurrence = anniversaryActive()
    local db = savedAccount()
    if not db or active == nil then return false end
    local previous = db.planAnniversaryOccurrence
    local expired = active == false or occurrence and previous and occurrence ~= previous
    if active == false then db.planAnniversaryOccurrence = nil
    elseif occurrence then db.planAnniversaryOccurrence = occurrence end
    local changed = false
    eachPlan(db, function(record, removed)
        if expired then
            for key in pairs(record.plan) do
                local _, route = parsePlanKey(key)
                if route and removePlanTarget(record, key) then changed = true end
            end
        end
        for id, route in pairs(atlas.anniversaryRoutes or {}) do
            local key, eventKey = tostring(id), anniversaryKey(id)
            if route.eventOnly and (record.plan[key] or record.plan[id]) then
                if active == true then
                    local wasPlanned = record.plan[eventKey]
                    record.plan[eventKey] = true
                    if not wasPlanned then
                        for i, value in ipairs(record.planOrder or {}) do
                            if tostring(value) == key then record.planOrder[i] = eventKey; break end
                        end
                    end
                end
                removePlanTarget(record, key, removed)
                removePlanTarget(record, id, removed)
                changed = true
            end
        end
    end)
    if expired then
        for _, character in pairs(type(db.characters) == "table" and db.characters or {}) do
            if type(character) == "table" and type(character.planStatus) == "table" then
                for key in pairs(character.planStatus) do
                    local _, route = parsePlanKey(key)
                    if route then character.planStatus[key] = nil end
                end
            end
        end
    end
    return notifyCompletion(changed)
end

function atlas.transferPlanTarget(mountKey, sourceID, targetID)
    local mountID, route = parsePlanKey(mountKey)
    if not mountID or sourceID == targetID
        or type(sourceID) ~= "string" or type(targetID) ~= "string" then return false end
    if route and (not anniversaryRoute(mountID) or anniversaryActive() == false) then return false end
    local db = database()
    local source, target = planRecord(db, sourceID), planRecord(db, targetID)
    local key = tostring(mountKey)
    local legacy = not route and mountID or nil
    if not source or not target or not (source.plan[key] or legacy and source.plan[legacy]) then return false end

    if not (target.plan[key] or legacy and target.plan[legacy]) then
        local order = route and ensurePlanOrder(target, targetID) or target.planOrder
        if type(order) == "table" then order[#order + 1] = key end
    end
    target.plan[key] = true
    if legacy then target.plan[legacy] = nil end
    if targetID == personalPlanID then db.planRemoved[key] = nil end
    local removed = not route and sourceID == personalPlanID and db.planRemoved or nil
    removePlanTarget(source, key, removed)
    if legacy then removePlanTarget(source, legacy, removed) end
    planChanged()
    if atlas.refreshDetails then atlas.refreshDetails() end
    return true
end

local function removeCompletedTargets(db, ids)
    local changed = false
    eachPlan(db, function(record, removed)
        for id in pairs(ids) do
            if removePlanTarget(record, tostring(id), removed) then changed = true end
            if removePlanTarget(record, id, removed) then changed = true end
            if removePlanTarget(record, anniversaryKey(id), removed) then changed = true end
        end
    end)
    return notifyCompletion(changed)
end

local pendingCollection = {}
local collectionMembershipReady = false

function atlas.completePlanTarget(mountID)
    local id = readable(mountID) and tonumber(mountID)
    if not number(id) or id <= 0 or id % 1 ~= 0 then return false end
    pendingCollection[id] = nil
    return removeCompletedTargets(database(), { [id] = true })
end

local function reconcileCollection(db)
    local journal = C_MountJournal
    if not next(pendingCollection) or not journal or not journal.GetMountInfoByID then return end
    local completed = {}
    for id in pairs(pendingCollection) do
        local collected = select(11, journal.GetMountInfoByID(id))
        if readable(collected) and type(collected) == "boolean" then
            pendingCollection[id] = nil
            if collected then completed[id] = true end
        end
    end
    -- Missing old IDs should not keep the retry event alive once the client
    -- has supplied a usable journal membership list.
    if not collectionMembershipReady and next(pendingCollection) and journal.GetMountIDs then
        local ids = journal.GetMountIDs()
        if readable(ids) and type(ids) == "table" and (not canaccesstable or canaccesstable(ids)) then
            local known = {}
            for _, id in ipairs(ids) do
                if number(id) and id > 0 then known[id] = true end
            end
            if next(known) then
                collectionMembershipReady = true
                for id in pairs(pendingCollection) do
                    if not known[id] then pendingCollection[id] = nil end
                end
            end
        end
    end
    if next(completed) then removeCompletedTargets(db, completed) end
end

local planEvents = CreateFrame("Frame")
local retryEvent = "MOUNT_JOURNAL_SEARCH_UPDATED"
local retryQueued
planEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
planEvents:RegisterEvent("COVENANT_CHOSEN")
planEvents:SetScript("OnEvent", function(self, event, isInitialLogin)
    if event == "COVENANT_CHOSEN" then
        if atlas.queueAttemptRefresh then atlas.queueAttemptRefresh(true) end
    elseif event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent(event)
        local db = database()
        if isInitialLogin then
            local guid = playerGUID()
            local roster = db.characters
            if type(roster) ~= "table" or type(roster[guid]) ~= "table" then guid = nil end
            atlas.selectPlanCharacter(guid)
            awaitingLoginCharacter = not guid
        end
        eachPlan(db, function(record)
            for key, enabled in pairs(record.plan) do
                local id = parsePlanKey(key)
                if enabled and id then pendingCollection[id] = true end
            end
        end)
        reconcileCollection(db)
        if next(pendingCollection) then self:RegisterEvent(retryEvent) end
    elseif not retryQueued then
        retryQueued = true
        C_Timer.After(0, function()
            retryQueued = false
            reconcileCollection(savedAccount())
            if not next(pendingCollection) then self:UnregisterEvent(retryEvent) end
        end)
    end
end)

function atlas.canAddMountToPlan(mount, choices)
    if not mount or not mount.indexed then return false end
    local anniversary = anniversaryRoute(mount.id)
    if mount.planRoute == "anniversary" then return anniversary ~= nil and anniversaryActive() == true end
    if anniversary and anniversary.eventOnly then return false end
    for _, choice in ipairs(choices or atlas.mountSourceChoices(mount)) do
        local route = choice.classification
        if route.state == "current" and route.key and not route.requirement and not route.planBlocked
            and route.key ~= "promotion" and route.subtype ~= "Внутриигровой магазин" then return true end
    end
    return false
end

local function restoreOrderIndex(order, receipt)
    for i, value in ipairs(order) do
        if tostring(value) == receipt.following then return i end
    end
    for i, value in ipairs(order) do
        if tostring(value) == receipt.previous then return i + 1 end
    end
    return math.min(receipt.index, #order + 1)
end

local function changePlanTarget(mount, profileID, receipt)
    local personal = not profileID or profileID == personalPlanID
    local db = personal and database() or savedAccount()
    local record, key = planRecord(db, profileID), tostring(atlas.planTargetKey(mount))
    if not record or receipt and (receipt.record ~= record or record.plan[key]) then return false end
    local anniversary = mount.planRoute == "anniversary"
    local removed = personal and not anniversary and db.planRemoved or nil
    if record.plan[key] then
        removePlanTarget(record, key, removed)
    else
        local journal = C_MountJournal
        local owned = journal and journal.GetMountInfoByID and select(11, journal.GetMountInfoByID(mount.id))
        local resolved = atlas.resolveJournalMount(mount.id)
        if anniversary and resolved then
            resolved = atlas.planTargetMount(mount.id, "anniversary", resolved)
        end
        if not readable(owned) or owned ~= false then return false end
        if receipt then
            if resolved and resolved.spell and receipt.spell and resolved.spell ~= receipt.spell then return false end
            if anniversary and (not resolved or anniversaryActive() ~= true) then return false end
        elseif not atlas.canAddMountToPlan(resolved) then return false end
        local order = anniversary and ensurePlanOrder(record, profileID) or record.planOrder
        record.plan[key] = true
        if removed then removed[key] = nil end
        if type(order) == "table" then
            if not receipt then order[#order + 1] = key
            elseif receipt.ranked or order ~= receipt.orderAtRemoval then
                table.insert(order, restoreOrderIndex(order, receipt), key)
            end
        end
    end
    planChanged()
    return record.plan[key] == true
end

function atlas.togglePlan(mount, profileID)
    return changePlanTarget(mount, profileID)
end

function atlas.removePlannerTarget(mount, profileID)
    local record = planRecord(savedAccount(), profileID)
    local key = tostring(atlas.planTargetKey(mount))
    if not record or not record.plan[key] then return end
    local receipt = { record = record, mount = mount, spell = mount.spell, profileID = profileID, expires = GetTime() + 5 }
    local order = record.planOrder
    receipt.orderAtRemoval = order
    if type(order) == "table" then
        for i, value in ipairs(order) do
            if tostring(value) == key then
                receipt.index = i
                receipt.ranked = true
                receipt.previous = order[i - 1] and tostring(order[i - 1])
                receipt.following = order[i + 1] and tostring(order[i + 1])
                break
            end
        end
    end
    if not receipt.ranked then
        local targets = atlas.planTargets(false, profileID)
        receipt.index = #targets + 1
        for i, target in ipairs(targets) do
            if tostring(atlas.planTargetKey(target)) == key then
                receipt.index = i
                receipt.previous = targets[i - 1] and tostring(atlas.planTargetKey(targets[i - 1]))
                receipt.following = targets[i + 1] and tostring(atlas.planTargetKey(targets[i + 1]))
                break
            end
        end
    end
    changePlanTarget(mount, profileID)
    return receipt
end

function atlas.undoPlannerRemoval(receipt)
    if not receipt or receipt.used or GetTime() >= receipt.expires then return false end
    receipt.used = true
    return changePlanTarget(receipt.mount, receipt.profileID, receipt)
end

local function addJournalPlanTargets(plan, targets, seen)
    local unresolved
    for key, enabled in pairs(plan) do
        if enabled and type(key) == "string" and not seen[key] then
            local id = tonumber(key)
            if number(id) and id > 0 and id % 1 == 0 and tostring(id) == key then
                unresolved = unresolved or {}
                unresolved[id] = true
            end
        end
    end
    if not unresolved then return false end

    local journal = C_MountJournal
    if not journal or not journal.GetMountIDs or not journal.GetMountInfoByID then return true end
    local ids = journal.GetMountIDs()
    if not readable(ids) or type(ids) ~= "table" or (canaccesstable and not canaccesstable(ids))
        or not next(ids) then return true end

    local pending = false
    for _, id in ipairs(ids) do
        if number(id) and unresolved[id] then
            local name, spell, _, _, _, _, _, _, _, _, collected = journal.GetMountInfoByID(id)
            if readable(name) and type(name) == "string" and name ~= "" and readable(spell) then
                if not atlas.isExcludedJournalMount(id, name, spell, readable(collected) and collected) then
                    targets[#targets + 1] = { id = id, name = name }
                end
            else
                pending = true
            end
            unresolved[id] = nil
            if not next(unresolved) then break end
        end
    end
    -- IDs absent from a loaded membership list are not pending names.
    return pending
end

function atlas.planTargets(includeJournal, profileID)
    local db, targets, ranks, seen = planRecord(savedAccount(), profileID), {}, {}, {}
    local pendingRoute = false
    if not db or not next(db.plan) then return targets, false end
    if type(db.planOrder) == "table" then
        for i, id in ipairs(db.planOrder) do
            local key = tostring(id)
            if not ranks[key] then ranks[key] = i end
        end
    end
    for key, enabled in pairs(db.plan) do
        local id, route = parsePlanKey(key)
        local mount
        if enabled and id and type(key) == "string" then
            local base = atlas.mountByID(id)
            if not route then mount = base
            elseif base or includeJournal then
                mount = atlas.planTargetMount(id, route, base)
                if includeJournal and not mount and anniversaryRoute(id) then pendingRoute = true end
            end
        end
        if mount then
            targets[#targets + 1], seen[key] = mount, true
        end
    end
    -- Supply native names before the catalog opens without inserting a partial batch.
    local pending = includeJournal and addJournalPlanTargets(db.plan, targets, seen) or false
    table.sort(targets, function(a, b)
        local aKey, bKey = tostring(atlas.planTargetKey(a)), tostring(atlas.planTargetKey(b))
        local ai, bi = ranks[aKey] or math.huge, ranks[bKey] or math.huge
        if ai ~= bi then return ai < bi end
        local ap, bp = a.place or "", b.place or ""
        if ap ~= bp then return ap < bp end
        local an, bn = a.name or "", b.name or ""
        if an ~= bn then return an < bn end
        if a.id ~= b.id then return a.id < b.id end
        return aKey < bKey
    end)
    return targets, pending or pendingRoute
end

function atlas.planShareData(profileID)
    local personal = not profileID or profileID == personalPlanID
    local record = planRecord(savedAccount(), profileID)
    if not record and not personal then return nil, "profile" end
    local name = personal and atlas.L("UI_PERSONAL_PLAN") or record.name
    local ids, seen = {}, {}
    if not record then return ids, name end
    local function append(value)
        local id = tonumber(value)
        local route = id and anniversaryRoute(id)
        if number(id) and id > 0 and id <= 2147483647 and id % 1 == 0 and not seen[id]
            and not (route and route.eventOnly)
            and (record.plan[tostring(id)] or record.plan[id]) then
            ids[#ids + 1], seen[id] = id, true
        end
    end
    for _, id in ipairs(type(record.planOrder) == "table" and record.planOrder or {}) do append(id) end
    for _, mount in ipairs(atlas.planTargets(true, profileID)) do append(atlas.planTargetKey(mount)) end
    local unresolved = {}
    for key, enabled in pairs(record.plan) do
        local id = tonumber(key)
        if enabled and number(id) and not seen[id] then unresolved[#unresolved + 1] = id end
    end
    table.sort(unresolved)
    for _, id in ipairs(unresolved) do append(id) end
    return ids, name
end

function atlas.movePlanTarget(mountID, anchorID, after, profileID)
    local db = planRecord(savedAccount(), profileID)
    if not db then return false end
    local source, anchor = tostring(mountID), tostring(anchorID)
    if source == anchor or not db.plan[source] or not db.plan[anchor] then return false end

    local targets, sourceIndex, anchorIndex = atlas.planTargets(false, profileID)
    for i, mount in ipairs(targets) do
        local key = tostring(atlas.planTargetKey(mount))
        if key == source then sourceIndex = i end
        if key == anchor then anchorIndex = i end
    end
    if not sourceIndex or not anchorIndex or sourceIndex == anchorIndex + (after and 1 or -1) then return false end

    local order, seen = {}, {}
    local function append(key)
        if key ~= source and db.plan[key] and not seen[key] then
            order[#order + 1], seen[key] = key, true
        end
    end
    -- Keep ordered targets that are temporarily absent from the catalog.
    if type(db.planOrder) == "table" then
        for _, id in ipairs(db.planOrder) do append(tostring(id)) end
    end
    for _, mount in ipairs(targets) do append(tostring(atlas.planTargetKey(mount))) end
    local unresolved = {}
    for key, enabled in pairs(db.plan) do
        if type(key) == "string" and enabled and key ~= source and not seen[key] then
            unresolved[#unresolved + 1] = key
        end
    end
    table.sort(unresolved)
    for _, key in ipairs(unresolved) do append(key) end
    for i, key in ipairs(order) do
        if key == anchor then
            table.insert(order, i + (after and 1 or 0), source)
            break
        end
    end
    db.planOrder = order
    planChanged()
    return true
end

local function resetTime(frequency, now)
    local method = frequency == "weekly" and "GetSecondsUntilWeeklyReset"
        or frequency == "daily" and "GetSecondsUntilDailyReset"
    local getter = C_DateAndTime and C_DateAndTime[method]
    local ok, seconds
    if getter then ok, seconds = pcall(getter) end
    if not ok then return nil end
    return number(seconds) and seconds > 0 and now + seconds or nil
end

function atlas.lootOpportunityKey(mount, npc, frequency)
    local shared = atlas.sharedLootLockouts and atlas.sharedLootLockouts[mount.id]
    if shared then return "npc:" .. shared .. ":" .. frequency end
    for _, group in ipairs(atlas.lootOpportunityGroups and atlas.lootOpportunityGroups[mount.id] or {}) do
        local found, first = false, nil
        for _, member in ipairs(group) do
            if number(member) and member > 0 then
                first = first and math.min(first, member) or member
                if npc == member then found = true end
            end
        end
        if found then return "npc:group:" .. first .. ":" .. frequency end
    end
    return "npc:" .. npc .. ":" .. frequency
end

local function opportunitySource(mount)
    local stages = atlas.attemptStages and atlas.attemptStages[mount.id]
    if not stages then return nil, mount.npcs end
    local reward, item = stages.reward, stages.item
    if item and item.method == "NPC" then return item, item.npcs end
    if reward and not reward.historical then
        if reward.method == "NPC" then return reward, reward.npcs end
        if reward.method == "SPECIAL" and reward.nodes then return reward end
    end
end

local function anniversaryOpportunityGroups(mount, guid)
    local route = anniversaryRoute(mount.id)
    if not route or anniversaryActive() ~= true then return end
    local db = savedAccount()
    local record = db and type(db.characters) == "table" and db.characters[guid or playerGUID()]
    local locks = type(record) == "table" and record.anniversaryLootLocks
    local groups, quests, unknownFaction, wrongFaction = {}, {}, false, false
    local function add(source)
        if source.kind ~= "loot" or source.frequency ~= "daily" or not number(source.quest) or source.quest <= 0
            or not number(source.npc) or source.npc <= 0 or quests[source.quest] then return end
        local requiredFaction = source.faction or route.faction
        if requiredFaction then
            local faction = atlas.characterFaction and atlas.characterFaction(guid)
            if not faction then unknownFaction = true
            elseif faction ~= requiredFaction then wrongFaction = true end
            if faction ~= requiredFaction then return end
        end
        quests[source.quest] = true
        groups[#groups + 1] = { key = "anniversary:" .. source.quest, npcs = { source.npc }, lootQuestID = source.quest,
            confirmedUntil = type(locks) == "table" and locks[source.quest] or nil }
    end
    add(route)
    for _, source in ipairs(route.alternatives or {}) do add(source) end
    if #groups > 0 then return groups, "daily", unknownFaction end
    return nil, nil, unknownFaction, nil, wrongFaction and not unknownFaction
end

-- Tracking writes one mark per eligible NPC, except sources whose daily loot
-- is explicitly shared. Coordinates and duplicate spawn points are not attempts.
local function opportunityGroups(mount, guid)
    if mount.planRoute == "anniversary" then return anniversaryOpportunityGroups(mount, guid) end
    -- A raid location alone does not impose a weekly lock on trash drops or
    -- prerequisites. NPC opportunities require reviewed reset metadata.
    if accountLootSources[mount.id] then return end
    local frequency = atlas.lootFrequencies and atlas.lootFrequencies[mount.id]
    if frequency == "rotation" then
        local source = atlas.rotationLoot and atlas.rotationLoot[mount.id]
        if not source then return end
        return { { key = atlas.lootOpportunityKey(mount, source.npc, frequency), npcs = { source.npc },
            lootQuestID = source.quest, rotation = source } }, frequency
    end
    if frequency == "warfront" then
        local source = atlas.warfrontLoot and atlas.warfrontLoot[mount.id]
        local faction = atlas.characterFaction(guid)
        if not source or not faction then return nil, frequency, true end
        if not source[faction] then return nil, frequency, false, nil, true end
        local reward = atlas.attemptStages[mount.id].reward
        for _, variant in ipairs(reward.variants or { reward }) do
            local npc = variant.npcs[1]
            local required = atlas.npcSourceFactions[npc]
            if not required or required == faction then
                return { { key = atlas.lootOpportunityKey(mount, npc, frequency), npcs = { npc },
                    lootQuestID = source[faction], front = source.front, control = required } }, frequency
            end
        end
        return
    end
    if frequency ~= "daily" and frequency ~= "weekly" then return end
    if mount.encounter then return end
    -- The quest limits today's gift. Opening a stored gift is a separate roll.
    if frequency == "daily" and mount.dailyRewardQuests then
        local quest = mount.dailyRewardQuests[atlas.characterFaction(guid)]
        if not quest then return nil, frequency, true end
        return { { key = "quest:" .. quest.id .. ":daily", lootQuestID = quest.id, npcs = {} } }, frequency
    end
    local definition, npcs = opportunitySource(mount)
    local requiredCovenant = definition and (definition.requiredCovenantID or definition.requiresCovenant)
    if definition and definition.method == "SPECIAL" and definition.key then
        return { { key = "stage:" .. definition.key .. ":" .. frequency,
            lootQuestID = definition.lootQuestID, npcs = mount.npcs or {} } }, frequency, nil, requiredCovenant
    end
    if type(npcs) ~= "table" then return end
    local groups, byKey, seenNPC = {}, {}, {}
    for _, npc in ipairs(npcs) do
        local allowed = true
        if atlas.npcSourceFactions and atlas.npcSourceFactions[npc] then
            allowed = atlas.sourceAvailableToCharacter(npc, guid)
            -- Old offline snapshots do not identify the character's faction.
            -- Do not count both alternatives or infer it from a loot flag.
            if allowed == nil then return nil, frequency, true end
        end
        if allowed and number(npc) and npc > 0 and not seenNPC[npc] then
            seenNPC[npc] = true
            local key = atlas.lootOpportunityKey(mount, npc, frequency)
            local group = byKey[key]
            if not group then
                group = { key = key, npcs = {} }
                groups[#groups + 1], byKey[key] = group, group
            end
            group.npcs[#group.npcs + 1] = npc
        end
    end
    if #groups > 0 then return groups, frequency, nil, requiredCovenant end
end

function atlas.planStageOpportunityKey(mount, definition, npc)
    if accountLootSources[mount.id] then return end
    local source = opportunitySource(mount)
    local frequency = atlas.lootFrequencies and atlas.lootFrequencies[mount.id]
    if not source or source.key ~= definition.key or (frequency ~= "daily" and frequency ~= "weekly") then return end
    if definition.method == "SPECIAL" and definition.nodes then return "stage:" .. definition.key .. ":" .. frequency, frequency end
    if definition.method == "NPC" and number(npc) then return atlas.lootOpportunityKey(mount, npc, frequency), frequency end
end

function atlas.lootOpportunityExpires(mount, npc, frequency)
    local attempts = type(MountAtlasDB) == "table" and MountAtlasDB.lastAttempts
    if type(attempts) ~= "table" then return nil end
    local key = atlas.lootOpportunityKey(mount, npc, frequency)
    local expires = attempts[key]
    local groups = opportunityGroups(mount)
    for _, group in ipairs(groups or {}) do
        if group.key == key then
            for _, member in ipairs(group.npcs) do
                local previous = attempts["npc:" .. member .. ":" .. frequency]
                if number(previous) and (not number(expires) or previous > expires) then expires = previous end
            end
        end
    end
    return number(expires) and expires or nil
end

local function savedOpportunity(status, group, frequency, single, now)
    if number(group.confirmedUntil) and group.confirmedUntil > now then
        return { state = "attempt", expires = group.confirmedUntil, lootQuestID = group.lootQuestID }
    end
    if type(status) ~= "table" then return end
    if status.frequency == frequency and type(status.opportunities) == "table" then
        local opportunity = status.opportunities[group.key]
        -- The stage key can survive a change to its personal loot quest.
        if type(opportunity) == "table" and (not group.lootQuestID or opportunity.lootQuestID == group.lootQuestID) then
            return opportunity
        end
        return
    end
    -- A legacy attempt without an NPC key is conclusive only for one NPC group.
    if single and (not status.frequency or status.frequency == frequency) and not status.opportunities
        and status.state == "attempt" and group.key:match("^npc:") then
        return status
    end
end

-- Both IDs track Horde contributions. A phase change invalidates an offline
-- sample, but only the character's live loot flag can establish a new attempt.
local function frontPhase(front, now)
    local getState = C_ContributionCollector and C_ContributionCollector.GetState
    if not getState then return end
    local ok, state, _, change, start = pcall(getState, front)
    if not ok or not number(state) or state < 1 or state > 4
        or number(change) and change > 0 and change <= now then return end
    local phase = number(start) and start > 0 and start <= now and (front .. ":" .. state .. ":" .. start) or nil
    return phase, state <= 2 and "Alliance" or "Horde"
end

-- A used roll and an open event can have different deadlines. The hunt
-- can disappear before weekly reset. Glimmerogg has a dormant day between runs.
function atlas.rotationLootReset(source, now)
    if source.hunt then return resetTime("weekly", now) end
    if not atlas.sourceWindowStatus then return end
    local active, left = atlas.sourceWindowStatus(source.window)
    if type(active) ~= "boolean" or not number(left) or left <= 0 then return end
    return now + left + (active and 86400 or 0), active, now + left
end

local function currentOpportunities(mount, now, questCache, previous)
    local groups, frequency, _, requiredCovenant = opportunityGroups(mount)
    if not groups then return end
    local expires = resetTime(frequency, now)
    local attempts = type(MountAtlasDB) == "table" and MountAtlasDB.lastAttempts
    local covenant = requiredCovenant and C_Covenants and C_Covenants.GetActiveCovenantID
        and C_Covenants.GetActiveCovenantID()
    local covenantID = number(covenant) and covenant > 0 and covenant or nil
    local eligible = not requiredCovenant or covenantID == requiredCovenant
    local result = { state = "unknown", updated = now, expires = expires,
        frequency = frequency, covenantID = covenantID, opportunities = {} }
    local completed, available = 0, 0
    local quests = atlas.npcLootQuests and atlas.npcLootQuests[mount.id]
    local questReady = IsLoggedIn and IsLoggedIn() == true and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted
    for _, group in ipairs(groups) do
        local value = not group.front and type(attempts) == "table" and attempts[group.key]
        -- Explicit alias/shared metadata can be added after an older character
        -- already recorded a member under its NPC key. One group still counts once.
        if group.front then
            local phase, control = frontPhase(group.front, now)
            result.phase = phase
            eligible = not group.control or group.control == control
        elseif group.key:match("^npc:") then
            for _, npc in ipairs(group.npcs) do
                local previous = type(attempts) == "table" and attempts["npc:" .. npc .. ":" .. frequency]
                if number(previous) and (not number(value) or previous > value) then value = previous end
            end
        end
        -- A later quest sample can lose an already confirmed personal lock.
        local saved = (requiredCovenant or number(group.confirmedUntil) and group.confirmedUntil > now)
            and savedOpportunity(previous, group, frequency, #groups == 1, now)
        if type(saved) == "table" and saved.state == "attempt" and number(saved.expires)
            and (not number(value) or saved.expires > value) then
            value = saved.expires
        end
        local used = number(value) and value > now
        local unlocked = false
        if not used and (expires or group.front or group.rotation) and questReady and (group.lootQuestID or type(quests) == "table") then
            local checks = group.lootQuestID and 1 or #group.npcs
            local allKnown, seen = checks > 0, {}
            for index = 1, checks do
                local quest = group.lootQuestID or quests[group.npcs[index]]
                if not number(quest) or quest <= 0 then allKnown = false
                elseif not seen[quest] then
                    seen[quest] = true
                    local sample = questCache and questCache[quest]
                    if not sample then
                        local ok, complete = pcall(C_QuestLog.IsQuestFlaggedCompleted, quest)
                        sample = { valid = ok and readable(complete) and type(complete) == "boolean", complete = complete }
                        if questCache then questCache[quest] = sample end
                    end
                    if not sample.valid then allKnown = false
                    elseif sample.complete then used = true end
                end
            end
            unlocked = allKnown and not used and eligible
        end
        if group.rotation then
            local reset, active, untilTime = atlas.rotationLootReset(group.rotation, now)
            if unlocked and group.rotation.hunt and atlas.shadehoundHuntWindow then
                local left
                active, left = atlas.shadehoundHuntWindow(group.rotation)
                if number(left) and left > 0 then untilTime = math.min(now + left, reset or math.huge) end
            end
            unlocked = unlocked and active == true
            if used then expires = reset elseif unlocked then expires = untilTime end
            result.expires = expires
        end
        result.opportunities[group.key] = { state = used and "attempt" or unlocked and "available" or "unknown",
            expires = used and number(value) and value > now and value or expires, lootQuestID = group.lootQuestID }
        if used then completed = completed + 1 end
        if unlocked then available = available + 1 end
    end
    result.state = completed == #groups and "attempt" or completed > 0 and "partial"
        or available > 0 and "available" or "unknown"
    return result
end

-- This is a snapshot of loot locks, not a promise that a character satisfies
-- every level, faction, quest, difficulty or summoning requirement.
local function snapshot(mount, now, questCache, planned, previous)
    if mount.planRoute == "anniversary" then return currentOpportunities(mount, now, questCache, previous) end
    if atlas.bossLockout then
        local state, expires, difficultyStates = atlas.bossLockout(mount)
        if state then return { state = state, expires = expires, updated = now, difficultyStates = difficultyStates } end
    end
    local opportunities = currentOpportunities(mount, now, questCache, previous)
    if opportunities then return opportunities end
    if planned then return { state = "unknown", updated = now } end
end

-- Source eligibility can change when previously missing journal rows arrive.
-- Character-specific NPC alternatives are still evaluated at capture time.
local snapshotSources, questSnapshotSources, snapshotRevision
local lastLockoutsReady = false
local function activeBossVictory(status, now)
    return type(status) == "table" and status.state == "boss" and number(status.expires) and status.expires > now
end

local function currentPlanRecord()
    local db, guid = savedAccount(), playerGUID()
    local record = db and guid and type(db.characters) == "table" and db.characters[guid]
    if type(record) == "table" then return record end
end

function atlas.worldBossVictoryExpiry(id)
    local record = currentPlanRecord()
    local status = record and type(record.planStatus) == "table" and record.planStatus[tostring(id)]
    if activeBossVictory(status, GetServerTime()) then return status.expires end
end

local function bossStatusForWrite(record, id)
    if type(record.planStatus) ~= "table" then record.planStatus = {} end
    local key = tostring(id)
    if type(record.planStatus[key]) ~= "table" then record.planStatus[key] = {} end
    return record.planStatus[key]
end

-- A card can see the quest flag before the next planner capture. Both use
-- this character's snapshot and the expiry supplied by the original source.
function atlas.samplePlanWorldBoss(id, state, expires, questFlag)
    local record = currentPlanRecord()
    if not record then return state, expires end
    local status, now = bossStatusForWrite(record, id), GetServerTime()
    if status.state == "boss" and number(status.expires) and now >= status.expires and now - status.expires < 60 then
        -- The weekly countdown can roll over before quest flags do. Keep the
        -- expired record through a cold scan or a lingering positive flag.
        if questFlag or state == "unknown" then return "unknown" end
    end
    if state ~= "unknown" or not number(status.expires) or status.expires <= now then
        status.state, status.expires, status.updated = state, expires, now
    end
    return state, expires
end

-- Save the same character snapshot used by the planner, even for an
-- unplanned mount or a cold mount journal. Never derive attempts from it.
function atlas.recordPlanBossVictory(id, spawn, observedAt)
    local rule = atlas.worldBossLocks and atlas.worldBossLocks[id]
    if not rule then return end
    local record = currentPlanRecord()
    if not record then return end
    local now = GetServerTime()
    if observedAt ~= nil and (not number(observedAt) or observedAt > now) then return end
    local status = type(record.planStatus) == "table" and record.planStatus[tostring(id)]
    if type(status) ~= "table" then status = nil end
    local active = activeBossVictory(status, now)
    if active and not spawn then return end
    if spawn and (not readable(spawn) or type(spawn) ~= "string" or spawn == "" or status and status.spawn == spawn) then return end
    local expires = active and status.expires or resetTime(rule.frequency, now)
    if not expires then return end
    local recordedAt = spawn and atlas.huntSpawnTime and atlas.huntSpawnTime(spawn)
    -- Prefer the observed reset when available. The next countdown is still
    -- useful after a reload when the old snapshot has already been refreshed.
    local start = math.min(now, expires - 7 * 86400)
    if status and number(status.expires) and status.expires <= now then start = math.max(start, status.expires) end
    if observedAt and observedAt < start or number(recordedAt) and recordedAt < start then return end
    status = status or bossStatusForWrite(record, id)
    if spawn then status.spawn = spawn end
    if not active then
        status.state, status.updated, status.expires = "boss", now, expires
        if atlas.queueAttemptRefresh then atlas.queueAttemptRefresh(false) end
    end
    return true
end

local function captureSource(record, key, mount, now, questCache, planned)
    if mount and (mount.planRoute == "anniversary" or not accountLootSources[mount.id]) then
        local previous = record.planStatus[key]
        if not mount.planRoute and atlas.worldBossLocks and atlas.worldBossLocks[mount.id] then
            atlas.bossLockout(mount)
            return
        end
        local nextStatus = snapshot(mount, now, questCache, planned, previous)
        if nextStatus and (nextStatus.opportunities or nextStatus.state ~= "unknown" or type(previous) ~= "table"
            or not number(previous.expires) or previous.expires <= now) then
            record.planStatus[key] = nextStatus
        end
    end
end

-- Ordinary opportunities read live quest flags on display and are saved on
-- logout. World bosses use stored status, and covenant changes can hide a
-- previously observed personal lock. Neither needs a new raid save scan.
function atlas.refreshQuestPlanSnapshot()
    if not questSnapshotSources then return end
    local record = currentPlanRecord()
    if not record or type(record.planStatus) ~= "table" then return end
    local now, questCache = GetServerTime(), {}
    for key, mount in pairs(questSnapshotSources) do captureSource(record, key, mount, now, questCache) end
end

function atlas.capturePlanSnapshot(ready)
    lastLockoutsReady = ready == true
    atlas.refreshBossLockouts(lastLockoutsReady)
    local db, guid = database(), playerGUID()
    local record = guid and type(db.characters) == "table" and db.characters[guid]
    if type(record) ~= "table" then return end
    if awaitingLoginCharacter then atlas.selectPlanCharacter(guid) end
    if type(record.planStatus) ~= "table" then record.planStatus = {} end
    local now, questCache = GetServerTime(), {}
    local planned = {}
    eachPlan(db, function(plan)
        for key, enabled in pairs(plan.plan) do
            if enabled == true and (type(key) == "string" or type(key) == "number") then
                planned[tostring(key)] = true
            end
        end
    end)
    if not snapshotSources or snapshotRevision ~= atlas.journalSourceRevision then
        snapshotSources, questSnapshotSources, snapshotRevision = {}, {}, atlas.journalSourceRevision
        for _, mount in ipairs(atlas.mounts) do
            local frequency = atlas.lootFrequencies and atlas.lootFrequencies[mount.id]
            if not accountLootSources[mount.id] and (frequency == "daily" or frequency == "weekly"
                or frequency == "warfront" or frequency == "rotation"
                or (atlas.isBossLockoutSource and atlas.isBossLockoutSource(mount))) then
                snapshotSources[tostring(mount.id)] = mount
                local world = atlas.worldBossLocks and atlas.worldBossLocks[mount.id]
                local definition = opportunitySource(mount)
                if (world and world.quest) or (definition and (definition.requiredCovenantID or definition.requiresCovenant)) then
                    questSnapshotSources[tostring(mount.id)] = mount
                end
            end
        end
    end
    local function capture(key, mount)
        captureSource(record, key, mount, now, questCache, planned[key])
    end
    for key, mount in pairs(snapshotSources) do capture(key, mount) end
    for key in pairs(planned) do
        local id, route = parsePlanKey(key)
        if id and not route and not snapshotSources[key] then capture(key, atlas.mountByID(id)) end
    end
    if anniversaryActive() == true then
        for id in pairs(atlas.anniversaryRoutes or {}) do capture(anniversaryKey(id), { id = id, planRoute = "anniversary" }) end
    end
end

function atlas.planOpportunityProgress(mount, guid)
    local groups, frequency, unknownFaction, requiredCovenant, wrongFaction = opportunityGroups(mount, guid)
    if not groups then return nil, unknownFaction, wrongFaction end
    local db, current, now = database(), playerGUID(), GetServerTime()
    guid = guid or current
    local record = guid and type(db.characters) == "table" and db.characters[guid]
    local status = type(record) == "table" and type(record.planStatus) == "table"
        and record.planStatus[tostring(atlas.planTargetKey(mount))]
    -- The current character can be inspected in the catalog without adding a
    -- target to the plan. Offline characters only have their saved snapshots.
    local live = guid and guid == current and not (atlas.isCharacterSuppressed and atlas.isCharacterSuppressed(guid))
    if live then
        status = currentOpportunities(mount, now, nil, status)
    end
    local eligible = not requiredCovenant or type(status) == "table" and status.covenantID == requiredCovenant
    local result = { frequency = frequency, entries = {}, completedAttempts = 0,
        totalAttempts = #groups, unknownAttempts = 0, availableAttempts = 0,
        stale = false, updated = type(status) == "table" and status.updated or nil }
    for _, group in ipairs(groups) do
        local value = savedOpportunity(status, group, frequency, #groups == 1, now)
        local state, expires = "unknown", type(value) == "table" and value.expires
        if type(value) == "table" and (value.state == "attempt" or eligible and value.state == "available") then
            if group.front then
                if live or (status.phase and status.phase == frontPhase(group.front, now)) then
                    state = value.state
                else
                    state, result.stale = "stale", true
                end
            elseif group.rotation and live and not number(expires) then
                -- The live flag or vignette is authoritative even when a
                -- deadline is unavailable. Never project it onto an offline alt.
                state = value.state
            elseif not number(expires) or expires <= now then
                state, result.stale = "stale", true
            else
                state = value.state
                result.expires = result.expires and math.min(result.expires, expires) or expires
            end
        end
        if state == "attempt" then result.completedAttempts = result.completedAttempts + 1
        elseif state == "available" then result.availableAttempts = result.availableAttempts + 1
        else result.unknownAttempts = result.unknownAttempts + 1 end
        result.entries[#result.entries + 1] = { key = group.key, npcs = group.npcs,
            npc = #group.npcs == 1 and group.npcs[1] or nil, state = state, expires = expires }
    end
    return result
end

function atlas.refreshPlanSnapshot()
    atlas.capturePlanSnapshot(lastLockoutsReady)
end

function atlas.planCharacterStatus(mount, guid)
    local anniversary = mount.planRoute == "anniversary"
    if not anniversary then
        if accountLootSources[mount.id] then return atlas.accountLootLockout(mount) end
        if atlas.isBossLockoutEligibilityUnverified and atlas.isBossLockoutEligibilityUnverified(mount) then return "unknown" end
    end
    local db = database()
    guid = guid or playerGUID()
    local record = type(db.characters) == "table" and db.characters[guid]
    if not anniversary and type(record) == "table" and atlas.lootFrequency(mount) == "repeatable" then return "available" end
    local progress, unknownFaction, wrongFaction = atlas.planOpportunityProgress(mount, guid)
    if wrongFaction then return "ineligible" end
    if unknownFaction then return "unknown" end
    if progress then
        local state = progress.completedAttempts == progress.totalAttempts and "attempt"
            or progress.completedAttempts > 0 and "partial"
            or progress.availableAttempts > 0 and "available"
            or progress.stale and "stale" or "unknown"
        return state, progress.updated, progress.expires, progress
    end
    if anniversary then return "unknown" end
    local status = type(record) == "table" and type(record.planStatus) == "table" and record.planStatus[tostring(mount.id)]
    if type(status) ~= "table" then return "unknown" end
    if status.state == "unknown" then return "unknown", status.updated end
    if not number(status.expires) or status.expires <= GetServerTime() then return "stale", status.updated end
    return status.state, status.updated, status.expires
end

function atlas.planSummary(mount, characters)
    local counts = { done = 0, available = 0, unknown = 0, total = 0,
        completedAttempts = 0, totalAttempts = 0, unknownAttempts = 0, availableAttempts = 0 }
    if mount.planRoute ~= "anniversary" and accountLootSources[mount.id] then
        counts.total, counts.totalAttempts = 1, 1
        if atlas.accountLootLockout(mount) == "attempt" then counts.done, counts.completedAttempts = 1, 1
        else counts.unknown, counts.unknownAttempts = 1, 1 end
        return counts
    end
    local withoutAttempts = 0
    for _, character in ipairs(characters or atlas.accountCharacters()) do
        local state, _, expires, progress = atlas.planCharacterStatus(mount, character.guid)
        if state ~= "ineligible" then
            if expires and (state == "boss" or state == "attempt" or state == "partial")
                and (not counts.expires or expires < counts.expires) then counts.expires = expires end
            counts.total = counts.total + 1
            if state == "boss" or state == "attempt" then counts.done = counts.done + 1
            elseif state == "available" or (progress and progress.availableAttempts > 0) then counts.available = counts.available + 1
            else counts.unknown = counts.unknown + 1 end
            if progress then
                for _, field in ipairs({ "completedAttempts", "totalAttempts", "unknownAttempts", "availableAttempts" }) do
                    counts[field] = counts[field] + progress[field]
                end
            elseif mount.planRoute == "anniversary" then
                withoutAttempts = withoutAttempts + 1
            else
                -- A missing faction can hide a whole set of opportunities.
                -- The known attempts alone cannot represent the Warband total.
                counts.incompleteAttemptTotal = true
            end
        end
    end
    -- Include characters whose faction is unknown when showing a total of daily attempts.
    if counts.totalAttempts > 0 then
        counts.totalAttempts = counts.totalAttempts + withoutAttempts
        counts.unknownAttempts = counts.unknownAttempts + withoutAttempts
    end
    return counts
end

function atlas.planDisplayProgress(mount, characters)
    local counts = atlas.planSummary(mount, characters)
    if not counts.incompleteAttemptTotal and counts.totalAttempts > counts.total then
        return counts.completedAttempts, counts.totalAttempts, counts.expires
    end
    return counts.done, counts.total, counts.expires
end
