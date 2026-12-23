local _, atlas = ...

-- A hunt is keyed by the creature (or world object), not by its rewards.
-- Distinguish shared names by phase, colour or result, even in a narrow row.
local labels = {
    [50409] = "HUNT_REAL_FIGURINE", [50410] = "HUNT_FAKE_FIGURINE",
    [69769] = "HUNT_SLATE_DIREHORN", [69841] = "HUNT_AMBER_DIREHORN", [69842] = "HUNT_JADE_DIREHORN",
    [151934] = "HUNT_CURRENT_HARVESTER", [154342] = "HUNT_ALTERNATE_HARVESTER",
}
local searchAliases = { [65090] = "Фабий", [239828] = "портал portal" }

local byID, ordered, aliases

local function build()
    byID, aliases = {}, {}
    local function add(mountID, point, event)
        local id = point.npc or point.object
        if not id then return end
        local target = byID[id]
        if not target then
            local pair
            if point.object then
                pair = atlas.referenceNames.object[id]
            else
                pair = atlas.sourceNpcNames[id] or atlas.referenceNames.npc[id]
            end
            local ru, en = pair and pair[1] or point.boss, pair and pair[2] or point.englishBoss
            local label = labels[id]
            local name = label and atlas.L(label) or pair and pair.localized or atlas.fieldCaption(ru, en)
            target = { id = id, name = name, mountIDs = {}, mapID = point.map,
                event = event or "kill", manualOnly = point.object and true }
            byID[id] = target
            aliases[id] = atlas.searchKey(table.concat({ ru, en, name, searchAliases[id] or "",
                label and atlas.localeText("ruRU", label) or "", label and atlas.localeText("enUS", label) or "" }, " "))
        elseif target.mapID ~= point.map then
            -- The same warbringer can be found in five zones.
            target.mapID = nil
        end
        for _, other in ipairs(target.mountIDs) do if other == mountID then return end end
        target.mountIDs[#target.mountIDs + 1] = mountID
    end

    -- Skip the holiday goblin and the scheduled Big Dig finale. An availability
    -- window alone is not a hunt, but a roaming rare in that window still is.
    for _, mount in ipairs(atlas.rares) do
        for _, point in ipairs(mount.locations) do
            if point.npc ~= 205490 and point.npc ~= 208029 then add(mount.id, point) end
        end
    end
    for mountID, point in pairs(atlas.journalRespawnSources) do
        local found = point.npc == 65090 or point.npc == 148790
        add(mountID, point, found and "found" or "kill")
    end

    -- Other outdoor rare drops and encounters. Whole loot tables also contain
    -- ordinary zone mobs, instance bosses, scheduled events and quest givers.
    for _, id in ipairs({ 931, 1057, 1306, 1362 }) do add(id, atlas.dropSourceInfo[id]) end
    for _, id in ipairs({ 803, 1449, 1493, 1672 }) do add(id, atlas.navigationPoints[id][1]) end
    add(1313, atlas.vendorReagentSources[1313])
    for _, id in ipairs({ 517, 1324, 1414, 1469, 1487 }) do add(id, atlas.navigationPoints[id][1], "found") end
    add(1311, atlas.sourceWindows[1311], "found")
    add(1329, { npc = 162765, map = 1527 }, "found")
    add(1307, { npc = 170439, map = 1533 }, "found") -- flying Sundancer, before the duel
    add(1511, { npc = 179912, map = 1961 }, "found")
    add(2749, { npc = 242086, map = 2413 }, "found")

    -- Shared spawns belong to the same card even when they cannot drop the mount.
    add(265, { npc = 32630, map = 120 })
    add(393, { npc = 3868, map = 207 })
    for _, npc in ipairs(atlas.attemptStages[400].reward.npcs) do
        add(400, { npc = npc, map = 249 }, "found")
    end
    -- A world object ID is not a creature ID. Neither object supplies a unit GUID.
    add(682, { object = 239828 }, "found")
    add(802, { object = 251168, map = 630 }, "found")

    for _, target in pairs(byID) do
        table.sort(target.mountIDs)
        target.mountID = target.mountIDs[1]
    end
end

function atlas.huntTarget(id)
    if not byID then build() end
    return byID[tonumber(id)]
end

-- Resolve only visible creatures. Keep authored phase/result qualifiers and
-- use the journal's spelling when a creature and its mount share a name.
function atlas.huntTargetName(target)
    if target.manualOnly or labels[target.id] then return target.name end
    local name = atlas.sourceNpcLabel(target.id, target.name)
    local key = atlas.searchKey(name)
    -- Index only names already resolved for display, without requesting
    -- every creature in the journal on each keystroke.
    target.displayKey = key
    for _, id in ipairs(target.mountIDs) do
        local mount = atlas.mountByID(id)
        local title = mount and atlas.displayMountName(mount)
        if title and atlas.searchKey(title) == key then return title end
    end
    return name
end

function atlas.huntTargets()
    if not byID then build() end
    if not ordered then
        ordered = {}
        local keys = {}
        for id, target in pairs(byID) do
            ordered[#ordered + 1] = target
            keys[id] = atlas.searchKey(target.name)
        end
        table.sort(ordered, function(a, b)
            if keys[a.id] == keys[b.id] then return a.id < b.id end
            return keys[a.id] < keys[b.id]
        end)
    end
    return ordered
end

local function matches(target, query, id, kind)
    if id then
        if kind and kind ~= "mount" and kind ~= "spell" then
            return target.id == id and kind == (target.manualOnly and "object" or "npc")
        end
        if not kind and target.id == id then return true end
    elseif atlas.matchesSearch(aliases[target.id], query)
        or target.displayKey and atlas.matchesSearch(target.displayKey, query) then return true end
    for _, mountID in ipairs(target.mountIDs) do
        if kind ~= "spell" and id == mountID then return true end
        local mount = atlas.mountByID and atlas.mountByID(mountID)
        if id then
            -- Pasted mount links carry a spell ID, unlike a typed mount:ID.
            if kind ~= "mount" and mount and mount.spell == id then return true end
        else
            -- JournalIndex releases the Russian fallback on a Russian client.
            local ru = atlas.russianSearchNames and atlas.russianSearchNames[mountID]
                or mount and (mount.journalName or mount.name) or ""
            local key = atlas.searchKey(ru .. " " .. (atlas.englishNames[mountID] or ""))
            if atlas.matchesSearch(key, query) then return true end
        end
    end
end

function atlas.findHuntTargets(text)
    local targets = atlas.huntTargets()
    local query = atlas.searchQuery(tostring(text or ""))
    if query.key == "" then return targets end
    local term = query.terms and #query.terms == 1 and query.terms[1]
    local result = {}
    for _, target in ipairs(targets) do
        if matches(target, query, term and term.id, term and term.kind) then result[#result + 1] = target end
    end
    return result
end
