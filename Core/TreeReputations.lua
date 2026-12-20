local _, atlas = ...
local english = atlas.getLocale() == "enUS"
local majorNames = {}
for _, rules in ipairs({ atlas.vendorRenownRequirements, atlas.questRenownRequirements }) do
    for _, rule in pairs(rules) do majorNames[rule.faction.id] = atlas.dataName(rule.faction) end
end

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function accessible(info)
    return readable(info) and type(info) == "table" and (not canaccesstable or canaccesstable(info))
end

local function usable(name)
    if readable(name) and type(name) == "string" and name:find("%S")
        and name ~= RETRIEVING_DATA and not name:find("[<>|{}]") then return name end
end

function atlas.treeReputations()
    local context = { names = {}, major = {}, reputation = {} }
    local side = UnitFactionGroup and UnitFactionGroup("player")
    if readable(side) then context.faction = side end
    local api = C_MajorFactions
    if not api or not api.GetMajorFactionData then return context end
    local function add(id)
        if not readable(id) or type(id) ~= "number" or context.names[id] then return end
        local info = api.GetMajorFactionData(id)
        if not accessible(info) or not usable(info.name) then return end
        context.names[id] = info.name
        if readable(info.isUnlocked) and info.isUnlocked == true and readable(info.renownLevel)
            and type(info.renownLevel) == "number" and info.renownLevel % 1 == 0 then
            context.major[id] = info
            context.major[atlas.searchKey(info.name)] = info
        end
    end
    local ids = api.GetMajorFactionIDs and api.GetMajorFactionIDs()
    if accessible(ids) then for _, id in ipairs(ids) do add(id) end end
    for id in pairs(majorNames) do add(id) end
    return context
end

-- A closed or filtered reputation pane omits rows. The card's index and
-- known faction IDs still allow direct checks without changing the pane.
function atlas.treeReputationMet(context, value)
    if context.reputation[value] == nil then
        if not context.known then
            local known = {}
            for id, names in pairs(atlas.referenceNames.faction) do
                known[atlas.searchKey(names[english and 2 or 1])] = id
            end
            local api = C_Reputation
            local total = api and api.GetNumFactions and api.GetNumFactions()
            if readable(total) and type(total) == "number" and api.GetFactionDataByIndex then
                for i = 1, total do
                    local info = api.GetFactionDataByIndex(i)
                    if accessible(info) and usable(info.name) and readable(info.factionID)
                        and type(info.factionID) == "number" and info.factionID > 0 then
                        known[atlas.searchKey(info.name)] = info.factionID
                    end
                end
            end
            context.known = known
        end
        context.reputation[value] = atlas.purchaseReputation(value, context.known) or false
    end
    return context.reputation[value] or nil
end

-- Keep fallbacks local to one snapshot so a late API response replaces them.
local function factionName(context, id, fallback)
    if not id then return end
    local factionNames = context.names
    if factionNames[id] == nil then
        local info = context.major[id] or C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(id)
        if not accessible(info) then info = nil end
        local names = atlas.referenceNames.faction[id]
        factionNames[id] = usable(info and info.name) or usable(majorNames[id]) or usable(names and names[english and 2 or 1]) or false
    end
    return factionNames[id] or usable(atlas.dataName(fallback))
end

local function parseName(source)
    if not source or not (source:find("Фракция:", 1, true) or source:find("Репутация:", 1, true)
        or source:find("Известность:", 1, true) or source:find("Faction:", 1, true)
        or source:find("Reputation:", 1, true) or source:find("Renown:", 1, true)) then return end
    local name
    for line in source:gmatch("[^\n]+") do
        local field, value = line:match("^%s*([^:]+):%s*(.-)%s*$")
        local current
        if field == "Фракция" or field == "Репутация" or field == "Faction" or field == "Reputation" then
            current = value:gsub("–", "-"):gsub("—", "-"):gsub("%s+%-%s+.+$", ""):gsub("%s*%b()$", "")
        elseif field == "Известность" or field == "Renown" then
            current = value:match("^(.+)%s+[Rr]ank%s+%d+$") or value:match("^(.+)%s+%d+%-го уровня$")
        end
        if usable(current) then
            current = atlas.displayName(current)
            if name and current ~= name then return nil, true end
            name = current
        end
    end
    return name
end

function atlas.treeReputationName(mount, context)
    context = context or atlas.treeReputations()
    local id = mount.id
    local requirement = atlas.vendorRenownRequirements[id] or atlas.questRenownRequirements[id]
    if requirement and requirement.spell == mount.spell then
        return factionName(context, requirement.faction.id, requirement.faction)
    end
    local note = atlas.acquisitionNotes[id]
    if note and note.spell == mount.spell and note.reputation then
        return factionName(context, note.reputation.id, note.reputation)
    end

    -- Quest vendors provide nominative labels, even if a guide's fallback uses an inflected name.
    local reward = atlas.questMountRewards[id]
    if reward and reward.spell == mount.spell then
        for _, seller in ipairs(atlas.questRewardVendors) do
            local item = seller.items[id]
            if item and seller.reputation then
                for _, quest in ipairs(reward.quests) do
                    if quest.item == item then return usable(english and seller.englishReputation or seller.reputation) end
                end
            end
        end
    end
    local guide = atlas.mountGuides[id]
    if guide and guide.spell == mount.spell then
        -- Both moth rewards use the Hara'ti renown tiers described in RecentMountGuides.
        if id == 2161 or id == 2913 then
            return factionName(context, 2704)
        end
        for _, step in ipairs(guide.sections or {}) do
            if step.completionStanding then
                local name = factionName(context, step.completionStanding.factionID)
                if name then return name end
            end
        end
    end

    local name, multiple = parseName(mount.journalSource)
    if not name and not multiple and mount.journalSourceOverride and mount.journalSourceRaw then
        name, multiple = parseName(atlas.normalizeSource(mount.journalSourceRaw))
    end
    if not multiple then return name end
    -- For mounts such as the Nagrand talbuks, the two sellers require different reputations.
    local side = context.faction
    for _, offer in ipairs(atlas.vendorSources(mount) or {}) do
        if side and offer.faction == side then return (parseName(offer.conditions)) end
    end
end
