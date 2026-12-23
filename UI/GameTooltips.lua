local addonName, atlas = ...
local L, ui = atlas.L, atlas.ui

function atlas.gameTooltipsEnabled()
    local db = MountAtlasAccountDB
    local settings = type(db) == "table" and db.settings
    return type(settings) == "table" and settings.gameTooltips == true
end

function atlas.gameTooltipOption(key)
    local db = MountAtlasAccountDB
    local settings = type(db) == "table" and db.settings
    if type(settings) == "table" and type(settings[key]) == "boolean" then return settings[key] end
    return key == "tooltipShowAttempts" or key == "tooltipBlankLine"
end

local processor = TooltipDataProcessor
local types = Enum and Enum.TooltipDataType
if not processor or not processor.AddTooltipPostCall or not types then return end

local appended = {}

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function positiveID(value)
    return type(value) == "number" and value > 0
end

local function isPrerequisite(item)
    return item.basis == "ingredient" or item.basis == "egg" or item.basis == "cage" or item.basis == "open"
end

local function buildIndexes()
    local itemLinks, npcLinks, zoneLinks = {}, {}, {}
    local function link(index, sourceID, mountID, source)
        if not positiveID(sourceID) then return end
        local mounts = index[sourceID] or {}
        local sources = mounts[mountID] or {}
        sources[#sources + 1] = source
        mounts[mountID], index[sourceID] = sources, mounts
    end
    local function addEntry(mountID, entry, role)
        if entry.historical then return end
        local staged = role == "item" or role == "reward" or role == "alternateReward"
        for _, variant in ipairs(entry.variants or { entry }) do
            if not variant.historical then
                local reward = role == "reward" or role == "alternateReward" or role == "teaching"
                local source = { role = role, stage = staged and variant or nil,
                    rewardItem = reward and variant.item or nil }
                link(itemLinks, variant.item, mountID, source)
                for _, item in ipairs(variant.collectedItems or {}) do link(itemLinks, item, mountID, source) end
                for _, item in ipairs(variant.items or {}) do
                    link(itemLinks, item, mountID, { role = "container", stage = source.stage, rewardItem = source.rewardItem })
                end
                for _, npc in ipairs(variant.npcs or {}) do link(npcLinks, npc, mountID, source) end
                if staged and (variant.method or entry.method) == "ZONE" and not variant.unverifiedEligibility
                    and variant.zones and next(variant.zones) then
                    local sources = zoneLinks[mountID] or {}
                    sources[#sources + 1] = source
                    zoneLinks[mountID] = sources
                end
            end
        end
    end
    for npcID, mounts in pairs(atlas.lootByNPC or {}) do
        for _, mount in ipairs(mounts) do link(npcLinks, npcID, mount.id, { legacy = mount }) end
    end
    for mountID, route in pairs(atlas.anniversaryRoutes or {}) do
        local function addBoss(entry)
            if entry.kind == "loot" then
                link(npcLinks, entry.npc, mountID, { anniversary = entry, spell = route.spell,
                    rewardItem = route.item, faction = entry.faction or route.faction })
            end
        end
        addBoss(route)
        for _, entry in ipairs(route.alternatives or {}) do addBoss(entry) end
    end
    for mountID, item in pairs(atlas.lootItems or {}) do
        addEntry(mountID, item, isPrerequisite(item) and "prerequisite" or "teaching")
    end
    for mountID, rewards in pairs(atlas.mountRewardItems or {}) do
        for _, reward in ipairs(rewards) do addEntry(mountID, reward, "teaching") end
    end
    for mountID, grant in pairs(atlas.guaranteedRewards or {}) do
        link(itemLinks, grant.item, mountID, { rewardItem = grant.item })
        local reagent = grant.reagent
        if reagent then
            local source = { role = "prerequisite", rewardItem = grant.item }
            link(itemLinks, reagent.item, mountID, source)
            link(itemLinks, reagent.useItem, mountID, { role = "container", rewardItem = grant.item })
            link(npcLinks, grant.npc, mountID, source)
        end
    end
    for mountID, container in pairs(atlas.mountRewardContainerRewards or {}) do
        link(itemLinks, container.item, mountID, { role = "container" })
    end
    for mountID, respawn in pairs(atlas.journalRespawnSources or {}) do
        link(npcLinks, respawn.npc, mountID, { spell = respawn.spell })
    end
    for mountID, stages in pairs(atlas.attemptStages or {}) do
        for _, role in ipairs({ "item", "reward", "alternateReward" }) do
            if stages[role] then addEntry(mountID, stages[role], role) end
        end
    end
    -- Some legacy loot entries retain past sources for the catalog history.
    for mountID, route in pairs(atlas.historicalRewardRoutes or {}) do
        for _, npcID in ipairs(route.npcs or {}) do
            local mounts = npcLinks[npcID]
            if mounts then mounts[mountID] = nil end
        end
    end
    for mountID in pairs(atlas.rewardDropRoutes or {}) do
        local route = atlas.verifiedRewardDropRoute({ id = mountID })
        if route then
            local role = route.counterKey and "alternateReward" or "reward"
            local stage = atlas.attemptStages[mountID][role]
            for _, point in ipairs(route.routes or { route }) do
                link(npcLinks, point.npc, mountID,
                    { role = role, stage = stage, faction = point.faction, rewardItem = route.item })
            end
        end
    end
    for mountID in pairs(atlas.raidLootRewards or {}) do
        local reward = atlas.raidLootReward({ id = mountID })
        if reward then
            link(npcLinks, reward.npc, mountID, { spell = reward.spell, rewardItem = reward.item,
                stage = { difficulties = { [reward.difficultyID] = true } } })
        end
    end
    return itemLinks, npcLinks, zoneLinks
end

local byItem, byNPC, byZone

local function isOrdinaryCreature(predicate, unit)
    if not predicate then return true end
    local result = predicate(unit)
    return readable(result) and result == false
end

local function unitMounts(tooltip, npc)
    local mounts = byNPC[npc]
    if atlas.sourceAvailableToCharacter and atlas.sourceAvailableToCharacter(npc) ~= true then return end
    if not (byZone and next(byZone) and tooltip.GetUnit and UnitCanAttack and atlas.isAttemptSourceContextEligible) then
        return mounts
    end
    local _, unit = tooltip:GetUnit()
    if not readable(unit) or type(unit) ~= "string" then return mounts end
    local attackable = UnitCanAttack("player", unit)
    if not readable(attackable) or attackable ~= true then return mounts end
    if not isOrdinaryCreature(UnitPlayerControlled, unit) or not isOrdinaryCreature(UnitIsPVP, unit)
        or not isOrdinaryCreature(UnitIsWildBattlePet, unit) then return mounts end
    if UnitCreatureType then
        local _, creatureType = UnitCreatureType(unit)
        -- Critters, companions and wild battle pets do not provide zone loot.
        if not readable(creatureType) or not positiveID(creatureType) or creatureType == 8
            or creatureType == 12 or creatureType == 14 then return mounts end
    end
    local combined
    for id, entries in pairs(byZone) do
        if not (mounts and mounts[id]) then
            if not combined then
                combined = {}
                for mountID, sources in pairs(mounts or {}) do combined[mountID] = sources end
            end
            combined[id] = entries
        end
    end
    return combined or mounts
end

local function matchesFaction(source, stage)
    local faction = source.faction or stage and (stage.requiresAlliance and "Alliance" or stage.requiresHorde and "Horde")
    if not faction then return true end
    local current = atlas.characterFaction and atlas.characterFaction() or UnitFactionGroup and UnitFactionGroup("player")
    return readable(current) and current == faction
end

local function resolveTooltipSource(entries, npc, itemID, spell, direct)
    local best, specificity = nil, 0
    for i = entries and #entries or 0, 1, -1 do
        local source = entries[i]
        local rank = source.anniversary and 4 or (source.stage or source.faction) and 3 or source.spell and 2 or 1
        -- Explicit routes take precedence over identity-only and legacy links.
        if rank > specificity then best, specificity = nil, rank end
        if rank == specificity and not best then
            local stage = source.stage or source.legacy
            if matchesFaction(source, stage) and (not source.spell or source.spell == spell)
                and (not npc or not stage or not atlas.isAttemptSourceContextEligible
                    or atlas.isAttemptSourceContextEligible(stage)) then
                best = source
            end
        end
    end
    if direct and (not best or best.rewardItem ~= itemID) then return { rewardItem = itemID } end
    return best
end

local function rewardLabel(id, fallback, source)
    local item = atlas.lootItems and atlas.lootItems[id]
    local stages = atlas.attemptStages and atlas.attemptStages[id]
    local reward = stages and stages.reward
    local grant = atlas.guaranteedRewards and atlas.guaranteedRewards[id]
    local rewards = atlas.mountRewardItems and atlas.mountRewardItems[id]
    local itemID = source.rewardItem or reward and reward.item or grant and grant.item
        or rewards and #rewards == 1 and rewards[1].item or item and not isPrerequisite(item) and item.item
    if itemID and C_Item and C_Item.GetItemInfo then
        local name, link = C_Item.GetItemInfo(itemID)
        if readable(link) and type(link) == "string" and link ~= "" then return link end
        if readable(name) and type(name) == "string" and name ~= "" then return ui.safeText(name) end
    end
    return ui.safeText(atlas.displayName(fallback))
end

local function quantity(value)
    return readable(value) and type(value) == "number" and value >= 0 and value < math.huge
end

local function attemptText(id, source)
    if source.anniversary then
        local attempts = atlas.anniversaryAttempts({ id = id }, source.anniversary.npc)
        return " (" .. ui.safeText(L("UI_ATTEMPT_COUNT", tostring(attempts))) .. ")"
    end
    local mount = atlas.mountByID(id)
    if source.role == "item" or source.role == "prerequisite" then
        local progress = atlas.itemAttemptProgress and atlas.itemAttemptProgress(mount or { id = id })
        if progress and quantity(progress.collected) and quantity(progress.required) and progress.required > 1 then
            local count = ("%d / %d"):format(progress.collected, progress.required)
            return " (" .. ui.safeText(L("UI_COLLECTED_VALUE", count)) .. ")"
        end
        return ""
    end
    if not mount or source.role == "container" and not (source.stage and source.stage.method == "USE")
        or source.stage and source.stage.unverifiedEligibility then return "" end
    if source.role == "alternateReward" then
        local progress = atlas.rewardAttemptProgress and atlas.rewardAttemptProgress(mount, source.stage.key)
        if progress and quantity(progress.attempts) then
            return " (" .. ui.safeText(L("UI_ATTEMPT_COUNT", tostring(progress.attempts))) .. ")"
        end
        return ""
    end
    if not atlas.dropProbability then return "" end
    local chance, _, attempts = atlas.dropProbability(mount, nil, true)
    if not quantity(chance) or chance <= 0 or chance > 1 or not quantity(attempts) then return "" end
    local rate = 1 / chance
    if rate >= math.huge then return "" end
    return " " .. ui.safeText(L("SETTINGS_ATTEMPTS_COUNT", math.floor(attempts), ("%.10g"):format(rate)))
end

local function hasReadableData(tooltip, data)
    return atlas.gameTooltipsEnabled() and not appended[tooltip] and readable(data)
        and type(data) == "table" and (not canaccesstable or canaccesstable(data))
end

local function isForbidden(frame)
    local forbidden = frame.IsForbidden and frame:IsForbidden()
    return not readable(forbidden) or forbidden
end

local function canAppend(tooltip, data)
    if isForbidden(tooltip) or not tooltip.AddLine or not tooltip.GetPrimaryTooltipData then
        return false
    end
    -- Appended tooltip data can describe a different item from the main tooltip.
    local primary = tooltip:GetPrimaryTooltipData()
    if not readable(primary) or primary ~= data then return false end
    local window = _G.MountAtlasWindow
    local owner = tooltip.GetOwner and tooltip:GetOwner()
    while readable(owner) and owner do
        if isForbidden(owner) then return false end
        if owner == window then return false end
        owner = owner.GetParent and owner:GetParent()
    end
    return readable(owner)
end

local function mountPriority(a, b)
    if a.priority ~= b.priority then return a.priority < b.priority end
    return a.id < b.id
end

local function appendMounts(tooltip, data, ids, directID, npc, itemID)
    local getMount = C_MountJournal and C_MountJournal.GetMountInfoByID
    if not (ids or directID) or not getMount or not canAppend(tooltip, data) then return end
    local rows, planID = {}, atlas.activePlanID()
    local hideCollected = atlas.gameTooltipOption("tooltipHideCollected")
    local onlyActive = atlas.gameTooltipOption("tooltipActivePlanOnly")
    local function addCandidate(id)
        local name, spell, _, _, _, _, _, restricted, factionIndex, _, collected = getMount(id)
        if not readable(name) or type(name) ~= "string" or name == "" or not readable(spell) then return end
        if not readable(collected) then collected = nil end
        if (hideCollected and collected == true) or atlas.isExcludedJournalMount(id, name, spell, collected) then return end
        if readable(restricted) and restricted == true and readable(factionIndex) then
            local faction = atlas.characterFaction()
            if (faction == "Horde" and factionIndex == 1) or (faction == "Alliance" and factionIndex == 0) then return end
        end
        local source = resolveTooltipSource(ids and ids[id], npc, itemID, spell, id == directID)
        if not source then return end
        local row = { id = id, name = name, collected = collected, source = source,
            planRoute = source.anniversary and "anniversary" or nil }
        local active = atlas.isPlanned(row, planID)
        if onlyActive and not active then return end
        if collected == false then
            row.priority = active and 1 or 2
        elseif collected == true then
            row.priority = 3
        else
            row.priority = 4
        end
        if id == directID then row.priority = 0 end
        rows[#rows + 1] = row
    end
    if directID then addCandidate(directID) end
    if ids then
        for id in pairs(ids) do if id ~= directID then addCandidate(id) end end
    end
    if #rows == 0 then return end
    table.sort(rows, mountPriority)
    appended[tooltip] = true
    if atlas.gameTooltipOption("tooltipBlankLine") then tooltip:AddLine(" ") end
    local heading = addonName
    if onlyActive then heading = heading .. "-" .. ui.safeText(atlas.activePlanName():gsub("|", "||")) end
    tooltip:AddLine(heading .. ":", ui.gold[1], ui.gold[2], ui.gold[3], false)
    local showAttempts = atlas.gameTooltipOption("tooltipShowAttempts")
    for _, row in ipairs(rows) do
        local label = rewardLabel(row.id, row.name, row.source)
        if showAttempts and row.collected == false then label = label .. attemptText(row.id, row.source) end
        if row.collected == true then
            label = label .. " (|cffff3333" .. L("UI_COLLECTED") .. "|r)"
        elseif row.collected == false then
            label = label .. " (|cffa2b1bc" .. L("UI_NOT_COLLECTED") .. "|r)"
        end
        tooltip:AddLine(label, 1, 1, 1, false)
    end
end

local function onItem(tooltip, data)
    if not readable(tooltip) or not tooltip or (tooltip ~= _G.GameTooltip and tooltip ~= _G.ItemRefTooltip) then return end
    if not hasReadableData(tooltip, data) then return end
    local id = data.id
    if not readable(id) or type(id) ~= "number" or not (id > 0) then return end
    local getDirectMount = C_MountJournal and C_MountJournal.GetMountFromItem
    local directID = getDirectMount and getDirectMount(id)
    if not readable(directID) or type(directID) ~= "number" or not (directID > 0) then directID = nil end
    appendMounts(tooltip, data, byItem[id], directID, nil, id)
end

local function onUnit(tooltip, data)
    if not readable(tooltip) or not tooltip or tooltip ~= _G.GameTooltip or not hasReadableData(tooltip, data) then return end
    if isForbidden(tooltip) then return end
    local guid = data.guid
    if readable(guid) and guid == nil and tooltip.GetUnit and UnitGUID then
        local _, unit = tooltip:GetUnit()
        if readable(unit) and type(unit) == "string" then guid = UnitGUID(unit) end
    end
    if not readable(guid) or type(guid) ~= "string" then return end
    local unitType, npc = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    if unitType ~= "Creature" and unitType ~= "Vehicle" then return end
    npc = tonumber(npc)
    appendMounts(tooltip, data, unitMounts(tooltip, npc), nil, npc)
end

local function reset(tooltip)
    appended[tooltip] = nil
end

local function watchClears(tooltip)
    if not tooltip or not tooltip.HookScript then return end
    tooltip:HookScript("OnTooltipCleared", reset)
    tooltip:HookScript("OnHide", reset)
end

function atlas.initializeGameTooltips()
    if byItem or not atlas.gameTooltipsEnabled() then return end
    byItem, byNPC, byZone = buildIndexes()
    watchClears(_G.GameTooltip)
    watchClears(_G.ItemRefTooltip)
    if types.Item then processor.AddTooltipPostCall(types.Item, onItem) end
    if types.Unit then processor.AddTooltipPostCall(types.Unit, onUnit) end
end
