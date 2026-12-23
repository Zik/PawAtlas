local _, atlas = ...

-- Only follow fields with a known meaning. In particular questId, completionFlag,
-- weeklyFlag and completionStep can be invisible loot or progress flags.
local ids = {
    item = "item", finalRewardItem = "item", priceItem = "item", reagent = "item", spirit = "item",
    container = "item", starter = "item", toastItem = "item", reward = "item", worldQuestItem = "item",
    useItem = "item", prerequisiteItem = "item", incubating = "item", completionToy = "item",
    portraitNpc = "npc", vendorNPC = "npc", objectID = "object",
    questID = "quest", firstQuest = "quest", finalQuest = "quest", startQuest = "quest",
    worldQuest = "quest", requiresAccountQuest = "quest", completionMount = "mount", completionPet = "pet",
    achievement = "achievement", previousAchievement = "achievement", storyAchievement = "achievement",
    completionAchievement = "achievement", cooldownAura = "spell",
    factionID = "faction", andFactionID = "faction", friendship = "faction",
    covenant = "covenant", requiredCovenantID = "covenant", sourceMap = "zone",
    journalInstance = "journal", journalEncounter = "encounter", encounter = "dungeonencounter",
    instanceID = "instance", instanceMap = "instance", instance = "instance",
}
local lists = {
    npcs = "npc", gossipNPCs = "npc", givers = "npc", objects = "object", objectIDs = "object",
    challengeObjectIDs = "object", items = "item", collectedItems = "item", toastItems = "item",
    zones = "zone", maps = "zone", sourceMaps = "zone", encounters = "dungeonencounter", spells = "spell",
    worldQuestId = "quest", requiresCompletedQuestId = "quest", prerequisiteQuests = "quest",
    completionAllAchievements = "achievement", completionAchievement = "achievement", completionPet = "pet",
}
local linkFields = {
    text = "englishText", introText = "englishIntroText", title = "englishTitle", hint = "englishHint",
    source = "englishSource", condition = "englishCondition", price = "englishPrice", tooltip = "englishTooltip",
    englishText = true, englishIntroText = true, englishTitle = true, englishHint = true,
    englishSource = true, englishCondition = true, englishPrice = true, englishTooltip = true,
    note = true, journalSourceRaw = true, journalSourceOverride = true, conditions = true, searchText = true,
}
local linkKinds = {
    item = true, spell = true, npc = true, quest = true, achievement = true, currency = true, object = true,
    zone = true, journal = true, faction = true, mount = true, covenant = true, mission = true,
}
local children = {
    collection = true, questRoutes = true, requirements = true, additionalRequirement = true, guarantee = true,
    achievement = "achievement", faction = "faction", reputation = "faction", requiredRenown = true,
    completionCriterion = true, completionCurrency = "currency", completionStanding = true, completionFriendship = true,
    progressQuest = "quest", prerequisite = "quest", quest = "quest", rewardQuest = "quest", journalDetail = true,
    formerQuest = "quest", formerAchievement = "achievement",
    starter = true, reagent = true, reward = "item", rewardItem = "item", ready = "item", toy = "item",
    adventureCampaign = true, lootCurrency = "currency", merchant = "npc", alternate = true, alternative = true,
    lootContainer = true, keystoneChest = true,
}
local groups = {
    sections = true, progressSections = true, progressAlternatives = true, branches = true,
    byFaction = true, byCovenant = true, variants = true, alternatives = true, routes = true,
    points = true, locations = true, waypoints = true, sourceGroups = true, bosses = true, npcByFaction = true,
    merchants = "npc", prices = "npc", itemCosts = true, candidates = "achievement", achievementSteps = true,
    quests = "quest", progressQuests = "quest", prerequisites = "quest",
    dailyRewardQuests = "quest", weeklyRewardQuests = "quest",
}
local sources = {
    "achievementSources", "questMountRewards", "periodicQuestChains", "questAcquisitionChains",
    "questRenownRequirements", "questRouteGuides", "acquisitionNotes", "mountGuides",
    "journalSourceDetails", "journalRespawnSources", "dropSourceInfo", "rewardDropRoutes",
    "raidLootRewards", "guaranteedRewards", "accountLootSources", "mountRewardContainerRewards",
    "challengeLootContainers", "anniversaryRoutes", "eventReminderSources", "timeRiftSources", "sourceWindows",
    "directMountGrants", "singleCovenantMountSources", "covenantVariantSources", "sanctumRequirements",
    "auctionHouseMounts", "blackMarketMounts", "legacySources", "vendorRenownRequirements",
    "vendorReagentSources", "reviewedMissingMerchantPrices", "saddlePurchases",
}
local vendors = {
    "reviewedVendorOffers", "taleboundOffers", "covenantPurchaseAlternatives", "journalVendorCorrections",
    "journalVendorPriceCorrections", "reviewedMerchantPrices",
}
local rewards = { "lootItems", "factionMountGifts", "vendorTokenOffers", "timewalkingRewards", "sharedTimewalkingMounts" }
local nameFields = { searchNames = true, journalNames = true, journalTitles = true, sourceNames = true, sourcePlaces = true }
local roleKeys = { npc = "npc", item = "item", faction = "id", quest = "id", achievement = "id", currency = "id" }
local empty = {}
local function label(value)
    if type(value) == "string" and value:find("%S") and not value:find("[{}|\r\n]") then return value end
end

function atlas.forEachCatalogSearchReference(mount, add)
    local id, spell = mount.id, mount.spell
    local function data(key)
        local row = atlas[key] and atlas[key][id]
        if row and (not row.spell or row.spell == spell) then return row end
    end
    local function emit(kind, key, ru, en, fieldKey)
        if type(key) ~= "number" or key <= 0 or key % 1 ~= 0 then key = nil end
        local alias = atlas.fieldAlias(ru, en, fieldKey)
        if alias and alias ~= ru and alias ~= en and label(alias) then add("name", nil, alias) end
        if ru then ru = label(ru) end
        if en then en = label(en) end
        if ru and en then add(kind, key, ru, en)
        elseif ru or en then add(kind, key, ru or en)
        elseif key then add(kind, key) end
    end
    local function link(kind, key, point, alias)
        if linkKinds[kind] then emit(kind, key, alias) end
    end
    local function links(text, points)
        if type(text) == "string" and text:find("[{|]") then
            atlas.forEachMountGuideReference(text, points, link)
        end
    end
    local function vendorRoute(route)
        if not route or route[1] ~= spell then return end
        for index = 2, #route do
            local row = atlas.journalVendorWaypoints[route[index]]
            if row then
                emit("name", nil, row[1], row[2])
                emit("name", nil, row[3], row[4])
                for _, point in ipairs(row[5]) do
                    emit("npc", point[1], point[5], point[6])
                    emit("zone", point[2])
                end
            end
        end
    end

    local walk
    local function each(rows, role, points)
        if not rows then return end
        for _, row in pairs(rows) do walk(row, role, points) end
    end
    function walk(row, role, points)
        if not row then return end
        if role == "quest" then
            if type(row) == "table" and row[1] then return each(row, role, points) end
            local quest = type(row) == "number" and row or row.id
            if quest then
                each(atlas.questGiverWaypoints and atlas.questGiverWaypoints[quest])
                each(atlas.questInteractionWaypoints and atlas.questInteractionWaypoints[quest])
                if type(row) == "number" then return emit("quest", quest) end
            end
        end
        if type(row) ~= "table" or (row.spell and row.spell ~= spell) then return end
        if row.replacedBy then return walk(row.replacedBy) end
        points = row.points or points
        local own = roleKeys[role]
        if own then emit(role, row[own], row.name, row.englishName)
        elseif row.name or row.englishName then emit("name", nil, row.name, row.englishName) end
        if row.npcName or row.englishNpcName or (row.npc and own ~= "npc") then
            emit("npc", row.npc, row.npcName, row.englishNpcName)
        end
        if row.boss ~= row.npcName or row.englishBoss ~= row.englishNpcName then
            emit("name", nil, row.boss, row.englishBoss, row.bossKey)
        end
        if row.place or row.englishPlace then emit("name", nil, row.place, row.englishPlace, row.placeKey) end
        if row.zone or row.englishZone then emit("name", nil, row.zone, row.englishZone) end
        if row.currency then emit("currency", row.currency, row.currencyName, row.englishCurrencyName) end
        if row.kind ~= "loot" and type(row.quest) == "number" then emit("quest", row.quest) end
        -- Hand-authored raid/dungeon mounts use an instance map. Points and source routes use UiMapIDs.
        if row.map then emit(row == mount and row.journalInstance and "instance" or "zone", row.map) end
        for field, value in pairs(row) do
            if type(value) == "number" then
                if ids[field] and field ~= own then emit(ids[field], value) end
            elseif type(value) == "table" then
                if children[field] then walk(value, children[field], points)
                elseif groups[field] then each(value, groups[field], points)
                elseif nameFields[field] then
                    for _, name in ipairs(value) do emit("name", nil, name) end
                -- A stage has a list of items. A merchant has a mountID -> itemID map.
                elseif lists[field] and (field ~= "items" or row.method) then
                    for _, ref in ipairs(value) do emit(lists[field], ref) end
                end
            elseif linkFields[field] then
                links(value, points)
                local pair = linkFields[field]
                if pair ~= true then
                    local english = row[pair]
                    local alias = atlas.fieldAlias(value, english)
                    if alias and alias ~= value and alias ~= english then links(alias, points) end
                end
            end
        end
        if row.offerings then emit("currency", 1885) end
        if row.anima then emit("currency", 1813) end
        if row.marksOfHonor then emit("item", 137642) end
        if row.spirit then emit("item", 176832); emit("zone", 1662) end
        if row.waypointRoute then vendorRoute(row.waypointRoute) end
        if row.nodes then
            for _, node in ipairs(row.nodes) do emit("object", nil, node, atlas.attemptNodeNames[node]) end
        end
        if row.chests then
            for _, chest in ipairs(row.chests) do emit("object", chest[1], chest[2], chest[3]) end
        end
    end

    emit("mount", id, mount.journalName or mount.name, mount.english)
    emit("spell", spell)
    walk(mount)
    if not mount.journalSourceRaw then links(mount.journalSource) end
    for _, npc in ipairs(mount.npcs or empty) do walk(atlas.rareEncounterNotes and atlas.rareEncounterNotes[npc]) end
    for _, statistic in ipairs(data("killStatistics") or empty) do
        for _, boss in ipairs(atlas.killStatisticSources[statistic] or empty) do
            emit("npc", boss.npc)
            emit("instance", boss.map)
            emit("dungeonencounter", boss.encounter)
        end
    end
    for _, bonus in pairs(atlas.bonusRollSources or empty) do
        if bonus.mount == id then emit("currency", bonus.currency) end
    end
    local event = atlas.turbulentTimeways and atlas.turbulentTimeways.rewards[id]
    if event and event.spell == spell then walk(event) end
    emit("covenant", atlas.mountCovenantSources and atlas.mountCovenantSources[id])
    local note = data("acquisitionNotes")
    for _, key in ipairs(sources) do walk(data(key), nil, key == "mountGuides" and note and note.points) end
    for _, key in ipairs(vendors) do walk(data(key), "npc") end
    for _, key in ipairs(rewards) do walk(data(key), "item") end
    each(data("navigationPoints"))
    each(data("vendorAlternatives"), "npc")
    vendorRoute(data("journalVendorRoutes"))
    if data("saddlePurchases") then emit("item", 103533) end
    local token = data("vendorTokenOffers")
    if token then
        local rule = atlas.vendorTokenRules[token.rule]
        walk(rule, "item")
        if rule then
            emit("npc", rule.npc, rule.vendor, rule.englishVendor)
            emit("achievement", rule.achievement, rule.achievementName, rule.englishAchievementName)
        end
    end
    local quests = data("questMountRewards")
    for _, quest in ipairs(quests and quests.quests or empty) do
        for _, vendor in ipairs(atlas.questRewardVendors or empty) do
            if quest.item and vendor.items[id] == quest.item then
                walk(vendor, "npc")
                walk(vendor.offers and vendor.offers[id])
                emit("faction", nil, vendor.reputation, vendor.englishReputation)
            end
        end
    end
    local variants = data("covenantVariantSources")
    if variants then
        for covenant, vendor in pairs(atlas.covenantVariantVendors) do
            if (covenant ~= 1 or variants.achievement) and (covenant ~= 2 or not variants.chests) then walk(vendor, "npc") end
        end
    end
    local salvage = atlas.islandSalvage
    local bags = salvage and salvage.mounts[id]
    if bags then
        each(salvage.merchants, "npc")
        emit("currency", salvage.currency, salvage.currencyName, salvage.englishCurrencyName)
        for _, bag in ipairs(bags) do
            local entry = salvage.containers[bag]
            emit("item", bag, entry.name, entry.englishName)
        end
    end
    local courser = atlas.quantumCourser
    if courser and spell and courser.mounts[id] == spell then walk(courser, "item") end
    for _, stage in pairs(data("attemptStages") or empty) do
        walk(stage, "item")
        walk(atlas.heldItemNotes and atlas.heldItemNotes[stage.item], "item")
        walk(atlas.zoneDropNotes and atlas.zoneDropNotes[stage.item])
    end
    for _, reward in ipairs(data("mountRewardItems") or empty) do
        walk(reward, "item")
        local item = reward.item
        local recipe = atlas.mountCraftRecipes and atlas.mountCraftRecipes[item]
        if recipe then
            emit("spell", recipe)
            local forge = atlas.protoformMountRecipes[item]
            if forge then walk(atlas.protoformForgeQuest, "quest"); emit("zone", atlas.protoformForgeMapID) end
            if atlas.mountCraftAnima[item] then emit("currency", 1813) end
            for _, slot in ipairs(forge and forge.slots or atlas.mountCraftFallbackSlots[item] or empty) do
                -- Slot 1 is the quantity. The remaining entries are alternative reagents.
                for index = 2, #slot do
                    local reagent = slot[index]
                    local info = atlas.protoformReagentNames[reagent] or atlas.craftReagentInfo[reagent]
                    emit("item", reagent, info and info.name, info and info.englishName)
                end
            end
        end
    end
end
