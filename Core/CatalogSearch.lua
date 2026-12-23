local _, atlas = ...

-- A pasted link contributes one typed ID. Ignore its caption, item modifiers,
-- achievement owner, difficulty and display IDs.
local linkTypes = {
    mount = "spell", battlepet = "pet", creature = "npc", toy = "item", worldmap = "zone",
    pawatlasjournal = "journal", pawatlasobject = "object", pawatlaszone = "zone",
    pawatlasfaction = "faction", pawatlasmission = "mission", pawatlasquestmark = "quest",
}

local function searchLink(payload)
    local unit, npc = payload:match("^unit:([A-Za-z]+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    if unit == "Creature" or unit == "Vehicle" then return " npc:" .. npc .. " " end
    local kind, id = payload:match("^([A-Za-z]+):(%d+)")
    if not id then return false end
    local second = payload:match("^[A-Za-z]+:%d+:(%d+)")
    if kind == "journal" then
        kind, id = id == "0" and "journal" or id == "1" and "encounter", second
    elseif kind == "pawatlasnpcid" then
        kind, id = "npc", second
    elseif kind == "pawatlasnpc" then
        local mount = atlas.mountByID(tonumber(id))
        local points = mount and atlas.mountGuidePoints and atlas.mountGuidePoints(mount)
        local point = points and points[tonumber(second)]
        kind, id = "npc", point and point.npc
    else
        kind = linkTypes[kind] or kind
    end
    if kind and id then return " " .. kind .. ":" .. id .. " " end
    return false
end

function atlas.catalogSearchText(text)
    if not text:find("|H", 1, true) then
        if not text:find("[", 1, true) then return text end
        -- Copying through plain text can leave just the bracketed link title.
        local title = text:match("^%s*%[([^%[%]|]+)%]%s*$")
        if title and (title:find("[A-Za-z]") or title:find("[\208\209][\128-\191]")) then return title end
        return text
    end
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", "")
        :gsub("|H([^|]+)|h.-|h", searchLink))
end

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function infoName(info)
    if readable(info) and type(info) == "table" and (not canaccesstable or canaccesstable(info)) then return info.name end
end

local function cached(test, id)
    if not test then return true end
    local available = test(id)
    return readable(available) and available == true
end

-- Read cached data only. The card and guide own all explicit load requests.
local function clientName(kind, id)
    if kind == "item" and C_Item then
        if not cached(C_Item.IsItemDataCachedByID, id) then return end
        local get = C_Item.GetItemNameByID or C_Item.GetItemInfo
        return get and get(id)
    elseif kind == "quest" then
        local ready = cached(HaveQuestData, id)
        if atlas.questTitleGaps and atlas.questTitleGaps[id] then
            return atlas.nativeQuestTitle(id, not ready)
        end
        if ready and C_QuestLog and C_QuestLog.GetTitleForQuestID then return C_QuestLog.GetTitleForQuestID(id) end
    elseif kind == "spell" and C_Spell and C_Spell.GetSpellName then
        if cached(C_Spell.IsSpellDataCached, id) then return C_Spell.GetSpellName(id) end
    elseif kind == "achievement" and GetAchievementInfo then
        local actual, name = GetAchievementInfo(id)
        if readable(actual) and actual == id then return name end
    elseif kind == "currency" and C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
        return infoName(C_CurrencyInfo.GetCurrencyInfo(id))
    elseif kind == "faction" and C_Reputation and C_Reputation.GetFactionDataByID then
        return infoName(C_Reputation.GetFactionDataByID(id))
    elseif kind == "zone" and C_Map and C_Map.GetMapInfo then
        return infoName(C_Map.GetMapInfo(id))
    elseif kind == "journal" and EJ_GetInstanceInfo then
        return EJ_GetInstanceInfo(id)
    elseif kind == "encounter" and EJ_GetEncounterInfo then
        return EJ_GetEncounterInfo(id)
    elseif kind == "pet" and C_PetJournal and C_PetJournal.GetPetInfoBySpeciesID then
        return C_PetJournal.GetPetInfoBySpeciesID(id)
    elseif kind == "covenant" and C_Covenants and C_Covenants.GetCovenantData then
        local ok, info = pcall(C_Covenants.GetCovenantData, id)
        if ok then return infoName(info) end
    end
end

local function validName(name)
    return readable(name) and type(name) == "string" and name ~= "" and name ~= RETRIEVING_DATA
end

-- Most uncached IDs belong to one mount. Allocate a set only for shared IDs.
local names = { item = {}, spell = {}, quest = {}, achievement = {}, npc = {},
    currency = {}, faction = {}, zone = {}, journal = {}, encounter = {}, pet = {}, covenant = {} }

-- Use the card's final list, including compacted vendor stops and faction restrictions.
-- Do not request names for every NPC just to choose an initial waypoint.
function atlas.catalogPointIndex(points, query, owners)
    if not owners and #points < 2 or not query or query.mountIDs or query.key == "" or query.expansion then return end
    for _, term in ipairs(query.terms or {}) do
        if term.id and (term.kind == "npc" or not term.kind) then
            local match
            for i, point in ipairs(points) do
                if point.npc == term.id then
                    if not owners then return i end
                    if match and owners[i] ~= owners[match] then return end
                    match = i
                end
            end
            if match then return match end
        end
    end
    local found, best, ambiguous = nil, 0
    local function consider(i, value)
        if type(value) ~= "string" or value == "" then return end
        local key = atlas.searchKey(value)
        if not atlas.matchesSearch(key, query) then return end
        local score = (key == query.key or key == query.layout) and 2 or 1
        if score > best then
            found, best, ambiguous = i, score, false
        elseif score == best and i ~= found then
            if owners then ambiguous = ambiguous or owners[i] ~= owners[found]
            elseif not points[i].npc or points[i].npc ~= points[found].npc then ambiguous = true end
        end
    end
    local function considerPair(i, value, english, key)
        consider(i, value)
        if english ~= value then consider(i, english) end
        consider(i, atlas.fieldAlias(value, english, key))
    end
    for i, point in ipairs(points) do
        local npc = point.npc
        local giver = atlas.questGiverNames and atlas.questGiverNames[npc]
        local aliases = atlas.sourceNpcNames and atlas.sourceNpcNames[npc]
        local reference = atlas.referenceNames and atlas.referenceNames.npc and atlas.referenceNames.npc[npc]
        considerPair(i, point.boss or point.name, point.englishBoss or point.englishName, point.bossKey)
        considerPair(i, point.npcName, point.englishNpcName)
        consider(i, names.npc[npc])
        if giver then consider(i, giver.name); consider(i, giver.englishName) end
        if aliases then consider(i, aliases[1]); consider(i, aliases[2]) end
        if reference then consider(i, reference[1]); consider(i, reference[2]) end
    end
    if not found and not owners then
        for i, point in ipairs(points) do
            considerPair(i, point.place, point.englishPlace, point.placeKey)
        end
    end
    -- A common word or shared vendor name must not override rotation/faction defaults.
    if not ambiguous then return found end
end

-- A merchant may be another page in the same tab, or a drop can be on a different tab.
function atlas.catalogSourceChoice(choices, query)
    if #choices < 2 or not query or query.mountIDs or query.key == "" or query.expansion then return end
    local points, owners = {}, {}
    local function add(choice, point)
        if point and point.npc then
            points[#points + 1], owners[#owners + 1] = point, choice
        end
    end
    for _, choice in ipairs(choices) do
        add(choice, choice.vendor or choice.view)
        local waypoints = choice.waypoints or choice.vendor and choice.vendor.waypoints
        if waypoints then
            for _, point in ipairs(waypoints) do add(choice, point) end
        end
    end
    local index = atlas.catalogPointIndex(points, query, owners)
    return index and owners[index]
end

local async = { item = true, spell = true, quest = true, achievement = true, npc = true }
local function watchName(mount, kind, id)
    local cache = names[kind]
    if not cache then return end
    local value = cache[id]
    if value == nil then
        local name = clientName(kind, id)
        if validName(name) then cache[id] = name; return name end
        cache[id] = async[kind] and mount or false
    elseif type(value) == "string" then return value
    elseif value and value ~= mount then
        if value.id then cache[id] = { [value] = true, [mount] = true }
        else value[mount] = true end
    end
end

local deadline, references
local function buildRow(mount)
    local row, words, seen = {}, {}, {}
    if mount.journalName then seen[mount.journalName] = true end
    if mount.english then seen[mount.english] = true end
    local function addName(name)
        if name and name ~= "" and not seen[name] then
            seen[name] = true
            words[#words + 1] = name
        end
    end
    local function addPair(pair)
        if pair then addName(pair[1]); addName(pair[2]); addName(pair.localized) end
    end
    local function add(kind, id, ...)
        references = references + 1
        if references % 32 == 0 and (references >= 512 or deadline and debugprofilestop() >= deadline) then
            coroutine.yield()
        end
        for i = 1, select("#", ...) do
            local name = select(i, ...)
            addName(name)
            -- Keep numbered captions intact so "Page 9" cannot match "Page 99"
            -- or a different label followed by an unrelated numeric reference.
            if kind == "name" and name:find("%f[^%s%z]%d+%f[%s%z]") then
                row.numberedNames = row.numberedNames or {}
                row.numberedNames[atlas.searchKey(name)] = true
            end
        end
        if not id or kind == "mount" and id == mount.id or kind == "spell" and id == mount.spell then return end
        local prior = row[id]
        if prior == kind then return end
        if not prior then row[id] = kind
        elseif type(prior) == "string" then row[id] = { [prior] = true, [kind] = true }
        elseif prior[kind] then return
        else prior[kind] = true end
        if kind == "mount" then
            local other = atlas.mountByID(id)
            if other then
                addName(other.journalName or other.name)
                addName(other.english)
                addName(atlas.russianSearchNames and atlas.russianSearchNames[id])
                if other.spell then add("spell", other.spell) end
            end
            return
        end
        local labels = atlas.referenceNames and atlas.referenceNames[kind]
        addPair(labels and labels[id])
        if kind == "quest" and atlas.questTitleGaps and atlas.questTitleGaps[id] then
            addName(atlas.questTitleBackup(id))
        elseif kind == "zone" then
            addPair(atlas.sourceUiMaps and atlas.sourceUiMaps[id])
        elseif kind == "npc" then
            addPair(atlas.sourceNpcNames and atlas.sourceNpcNames[id])
            local giver = atlas.questGiverNames and atlas.questGiverNames[id]
            if giver then addName(giver.name); addName(giver.englishName) end
        end
        addName(watchName(mount, kind, id))
    end
    atlas.forEachCatalogSearchReference(mount, add)
    row.title = atlas.searchKey(mount.journalName or mount.name or "")
    -- Terms match independently. Keep the journal key and append only missing
    -- words, so each search term needs just one plain string lookup.
    local terms, unique = { mount.key }, {}
    for word in atlas.searchKey(table.concat(words, " ")):gmatch("%S+") do
        if not unique[word] and not mount.key:find(word, 1, true) then terms[#terms + 1] = word end
        unique[word] = true
    end
    return row, table.concat(terms, " ")
end

local revision, cursor, scheduled, thread
-- A tree search and a filtered catalog can share the index without replacing each other's callback.
local catalog, tree = {}, {}
local pending = {}
local function checkResult(mount, view)
    local query = view.query
    return query and view.pending ~= query and query.key ~= "" and not query.expansion and not query.mountIDs
        and not atlas.matchesMountSearch(mount, query)
end

local function notifyIfMatched(mount, view)
    local query = view.query
    if not atlas.matchesMountSearch(mount, query) then return end
    view.pending = query
    C_Timer.After(.1, function()
        if view.pending == query then
            view.pending = nil
            if view.query == query and view.refresh then view.refresh() end
        end
    end)
end

local function loadName(entry)
    local kind, id = entry.kind, entry.id
    local owners = names[kind][id]
    if type(owners) ~= "table" then return end
    local name = entry.name or clientName(kind, id)
    if not validName(name) then return end
    names[kind][id] = name
    local normalized = atlas.searchKey(name)
    local function update(mount)
        local row = mount.catalogSearch
        if row and atlas.hasCatalogReference(row, id, kind) and not mount.key:find(normalized, 1, true) then
            local check, inTree = checkResult(mount, catalog), checkResult(mount, tree)
            mount.key = mount.key .. " " .. normalized
            if check then notifyIfMatched(mount, catalog) end
            if inTree then notifyIfMatched(mount, tree) end
        end
    end
    if owners.id then update(owners)
    else for mount in pairs(owners) do update(mount) end end
end

local advance
local function schedule()
    if (catalog.query or tree.query) and not scheduled and (cursor <= #atlas.mounts or next(pending)) then
        scheduled = true
        C_Timer.After(0, advance)
    end
end

local rows
local function scan()
    while true do
        local key, entry = next(pending)
        if key then
            pending[key] = nil
            loadName(entry)
        else
            local mount = atlas.mounts[cursor]
            if not mount then return end
            if not mount.catalogSearch then
                local row, key = buildRow(mount)
                local check, inTree = checkResult(mount, catalog), checkResult(mount, tree)
                mount.catalogSearch, mount.key = row, key
                if check then notifyIfMatched(mount, catalog) end
                if inTree then notifyIfMatched(mount, tree) end
            end
            cursor = cursor + 1
        end
        rows = rows + 1
        if rows >= 32 or deadline and debugprofilestop() >= deadline then coroutine.yield() end
    end
end

advance = function()
    scheduled = nil
    if not (catalog.query or tree.query) then return end
    deadline, rows, references = debugprofilestop and debugprofilestop() + 2, 0, 0
    thread = thread or coroutine.create(scan)
    local ok, err = coroutine.resume(thread)
    if coroutine.status(thread) == "dead" then thread = nil end
    if not ok then error(err, 0) end
    schedule()
end

local function watch(view, query, onChanged)
    view.query, view.refresh = query, onChanged
    if not query then return end
    if not cursor or revision ~= atlas.journalSourceRevision then
        revision, cursor, thread = atlas.journalSourceRevision, 1, nil
    end
    schedule()
end

function atlas.setCatalogSearchActive(query, onChanged)
    watch(catalog, query, onChanged)
end

function atlas.setTreeSearchActive(query, onChanged)
    watch(tree, query, onChanged)
end

local function queueName(kind, id, name)
    if type(names[kind][id]) ~= "table" then return end
    local key = kind .. ":" .. id
    if not name and pending[key] then return end
    pending[key] = { kind = kind, id = id, name = name }
    schedule()
end

function atlas.catalogQuestNameLoaded(id, name)
    queueName("quest", id, name)
end

function atlas.catalogNpcNameLoaded(id, name)
    if type(names.npc[id]) == "table" then queueName("npc", id, name)
    else names.npc[id] = name end
end

local events = CreateFrame("Frame")
local eventKinds = { ITEM_DATA_LOAD_RESULT = "item", GET_ITEM_INFO_RECEIVED = "item", QUEST_DATA_LOAD_RESULT = "quest",
    SPELL_DATA_LOAD_RESULT = "spell", ACHIEVEMENT_EARNED = "achievement" }
for event in pairs(eventKinds) do events:RegisterEvent(event) end
events:RegisterEvent("RECEIVED_ACHIEVEMENT_LIST")
events:SetScript("OnEvent", function(_, event, id, success)
    if event == "RECEIVED_ACHIEVEMENT_LIST" then
        for missing in pairs(names.achievement) do queueName("achievement", missing) end
    elseif readable(id) and type(id) == "number"
        and (event == "ACHIEVEMENT_EARNED" or readable(success) and success == true) then
        queueName(eventKinds[event], id)
    end
end)
