local _, atlas = ...

-- Live Trading Post offers supplement sources; they never change availability,
-- attempt accounting, or the historical acquisition route.
local perksCache, perksTimer
local function perksNumber(value)
    return not (issecretvalue and issecretvalue(value)) and type(value) == "number"
        and value == value and value >= 0 and value < math.huge
end
local function perksMount(item)
    return perksNumber(item) and item > 0 and C_MountJournal and C_MountJournal.GetMountFromItem
        and C_MountJournal.GetMountFromItem(item) or nil
end
-- A missing mount ID is normal for cosmetics. An unclassified item, however,
-- cannot prove that a mount is absent from the current rotation.
local function unresolvedPerksItem(cache, item)
    if not perksNumber(item) or item == 0 then return true end
    local misc = Enum and Enum.ItemMiscellaneousSubclass
    if misc and Enum.ItemClass and C_Item and C_Item.GetItemInfoInstant then
        local _, _, _, _, _, class, subclass = C_Item.GetItemInfoInstant(item)
        if perksNumber(class) and (class ~= Enum.ItemClass.Miscellaneous
            or (perksNumber(subclass) and subclass ~= misc.Mount)) then return false end
    end
    cache.pendingItems[item] = true
    return true
end
local function refreshPerksTooltip()
    local owner = GameTooltip and GameTooltip.GetOwner and GameTooltip:GetOwner()
    if owner and owner.atlasTradingPostSource and owner:IsVisible() then
        local enter = owner:GetScript("OnEnter")
        if enter then enter(owner) end
    end
end
local function clearPerks()
    if perksTimer then perksTimer:Cancel(); perksTimer = nil end
    perksCache = nil
end
local function invalidatePerks()
    clearPerks()
    refreshPerksTooltip()
    if atlas.refreshSourceRoutes then atlas.refreshSourceRoutes() end
    if atlas.queueExpeditionStatsRefresh then atlas.queueExpeditionStatsRefresh() end
    if atlas.queuePlanBrokerStatsRefresh then atlas.queuePlanBrokerStatsRefresh() end
end
local function perksSnapshot()
    local now = GetTime()
    if perksCache and (not perksCache.expires or now < perksCache.expires) then return perksCache end
    if perksCache then clearPerks() end
    local cache = { offers = {}, bonuses = {}, pendingItems = {}, loaded = false }
    local api = C_PerksProgram
    local function offer(info, frozen)
        if type(info) ~= "table" or info.purchased then return end
        local id = perksNumber(info.mountID) and info.mountID > 0 and info.mountID or perksMount(info.itemID)
        if not perksNumber(id) or id <= 0 then
            if unresolvedPerksItem(cache, info.itemID) then cache.loaded = false end
            return
        end
        local expires
        if not frozen and not info.doesNotExpire then
            if not perksNumber(info.timeRemaining) then cache.loaded = false; return end
            -- Blizzard treats zero as non-expiring for a current vendor row.
            if info.timeRemaining > 0 then
                expires = now + info.timeRemaining
                cache.expires = math.min(cache.expires or expires, expires)
            end
        end
        cache.offers[id] = { frozen = frozen, price = perksNumber(info.price) and info.price or nil, expires = expires }
    end
    if api and api.GetAvailableVendorItemIDs and api.GetVendorItemInfo then
        local ids = api.GetAvailableVendorItemIDs()
        if type(ids) == "table" and #ids > 0 then
            cache.loaded = true
            for _, id in ipairs(ids) do
                local info = api.GetVendorItemInfo(id)
                if type(info) ~= "table" then cache.loaded = false else offer(info, false) end
            end
        end
    end
    if api and api.GetFrozenPerksVendorItemInfo then offer(api.GetFrozenPerksVendorItemInfo(), true) end
    local activities = C_PerksActivities and C_PerksActivities.GetPerksActivitiesInfo
        and C_PerksActivities.GetPerksActivitiesInfo()
    if type(activities) == "table" and perksNumber(activities.secondsRemaining)
        and activities.secondsRemaining > 0 and type(activities.thresholds) == "table" then
        cache.activitiesLoaded = true
        local expires = now + activities.secondsRemaining
        cache.expires = math.min(cache.expires or expires, expires)
        for _, threshold in ipairs(activities.thresholds or {}) do
            local id = perksMount(threshold.itemReward)
            if perksNumber(id) and id > 0 then
                cache.bonuses[id] = { bonus = true, expires = expires }
            elseif perksNumber(threshold.itemReward) and threshold.itemReward > 0 and unresolvedPerksItem(cache, threshold.itemReward) then
                cache.activitiesLoaded = false
            end
        end
    end
    perksCache = cache
    if cache.expires and C_Timer and C_Timer.NewTimer then
        local timer
        timer = C_Timer.NewTimer(math.max(.1, cache.expires - now), function()
            if perksTimer ~= timer then return end
            perksTimer = nil
            invalidatePerks()
        end)
        perksTimer = timer
    end
    return cache
end

function atlas.tradingPostOffer(mount)
    if type(mount) ~= "table" or not perksNumber(mount.id) then return end
    local cache = perksSnapshot()
    local offer = cache.offers[mount.id]
    if offer then return offer end
    if cache.bonuses[mount.id] then return cache.bonuses[mount.id] end
    local legacy = atlas.legacySourceDetails and atlas.legacySourceDetails(mount)
    if (not cache.loaded or not cache.activitiesLoaded)
        and (mount.kind == "Торговая лавка" or (legacy and legacy.tradingPost)) then
        return { unknown = true }
    end
end

local sourceCategories = {
    loot = { "Добыча", "Loot", "loot" },
    gift = { ITEM or "Предмет маунта", "Book", "other" },
    fishing = { "Рыбалка", "Fishing", "loot" },
    profession = { "Профессия", "Profession", "other" },
    quest = { "Квест", "Quest", "quest" },
    achievement = { "Достижение", "Achievement", "achievement" },
    purchase = { "Покупка", "Vendor", "vendor" },
    pvp = { "PvP", "Kills", "other" },
    event = { "Событие", "Calendar", "other" },
    promotion = { "Акция / код", "Promotion", "other" },
    progress = { "Награда за прогресс", "Progress", "other" },
}

local sourceTypes = {
    ["Рарка"] = { "loot", "Рарка", "Rare" }, ["Босс"] = { "loot", "Босс", "Boss" },
    ["Рейд"] = { "loot", "Рейд", "Raid" }, ["Подземелье"] = { "loot", "Подземелье", "Dungeon" },
    ["Сокровище"] = { "loot", "Сокровище" }, ["Добыча"] = { "loot" },
    ["Исследование"] = { "loot" }, ["Взаимодействие"] = { "loot", "Взаимодействие", "Book" },
    ["Рыбалка"] = { "fishing" }, ["Профессия"] = { "profession" },
    ["Квест"] = { "quest" }, ["Достижение"] = { "achievement" },
    ["Великий подвиг"] = { "achievement", "Великий подвиг" },
    ["Торговец"] = { "purchase", "Торговец" }, ["Магазин"] = { "purchase", "Внутриигровой магазин" },
    ["Покупка"] = { "purchase" },
    ["Торговая лавка"] = { "purchase", "Торговая лавка" },
    ["Чёрный рынок"] = { "purchase", "Чёрный рынок" },
    ["PvP"] = { "pvp" }, ["Событие"] = { "event" },
    ["Акция"] = { "promotion" }, ["Карточная игра"] = { "promotion", "Код TCG" },
    ["Награда за прогресс"] = { "progress" },
}

local function fishingReward(mount)
    local stages = (atlas.attemptStages or {})[mount.id]
    local reward = stages and stages.reward
    if not reward or reward.historical or not reward.item then return false end
    if reward.method ~= "FISHING" then
        local egg = (atlas.guaranteedRewards or {})[mount.id]
        if not egg or egg.method ~= "egg" or egg.rate ~= 1 or egg.item ~= reward.item
            or not egg.reagent or not stages.item or stages.item.method ~= "FISHING"
            or stages.item.item ~= egg.reagent.item then return false end
    end
    for _, item in ipairs((atlas.mountRewardItems or {})[mount.id] or {}) do
        if item.item == reward.item then return true end
    end
    return false
end

local function eventForSource(mount)
    local reminder = (atlas.eventReminderSources or {})[mount.id]
    if reminder and reminder.spell == mount.spell and reminder.holidays then return reminder.holidays[1] end
end

local function questMountReward(mount)
    local reward = (atlas.questMountRewards or {})[mount.id]
    if reward and reward.spell == mount.spell then return reward end
end

function atlas.questAcquisitionChain(mount)
    local chain = (atlas.questAcquisitionChains or {})[mount.id]
    if not chain or chain.spell ~= mount.spell then return end
    if chain.stageTitle then
        local reward = questMountReward(mount)
        for _, quest in ipairs(reward and reward.quests or {}) do
            if quest.id == chain.finalQuest and quest.item == chain.reward then
                for _, npc in ipairs(quest.givers or {}) do
                    if npc == chain.npc then return chain, chain end
                end
            end
        end
        return
    end
    local grant = (atlas.guaranteedRewards or {})[mount.id]
    local stages = (atlas.attemptStages or {})[mount.id]
    if not stages then return end
    local starter = stages.item and stages.item.item == chain.starter and stages.item or stages.reward
    if not starter or starter.item ~= chain.starter then return end
    if grant then
        local reagent = grant.method == "quest" and grant.reagent
        if not reagent or reagent.item ~= chain.starter or reagent.completionQuest ~= chain.unlock
            or grant.item ~= chain.reward then return end
    elseif not chain.condition or not stages.reward or stages.reward.method ~= "SPECIAL" or stages.reward.item ~= chain.reward then
        return
    end
    if chain.toastItem and starter.method == "LOOT_TOAST" then
        for _, item in ipairs(starter.toastItems or {}) do if item == chain.toastItem then return chain, grant or chain end end
    elseif starter.method == "NPC" then
        for _, npc in ipairs(starter.npcs or {}) do if npc == chain.npc then return chain, grant or chain end end
    end
end

local function primaryAcquisitionSource(mount, choice, view)
    return view == mount or not (choice and choice.verifiedDrop) and mount.sourceGroups and #mount.sourceGroups == 1
        and view == mount.sourceGroups[1]
end

local function hasTeachingItem(mount, itemID)
    for _, item in ipairs((atlas.mountRewardItems or {})[mount.id] or {}) do
        if item.item == itemID then return true end
    end
end

local function covenantSourceChoice(mount, covenant, kind, map, place, lines, vendor)
    local fields = { atlas.L("SOURCE_COVENANT") .. ": " .. atlas.covenantName(covenant) }
    for _, line in ipairs(lines) do fields[#fields + 1] = line end
    local raw = table.concat(fields, "\n")
    if vendor then vendor.conditions = raw end
    return { covenantVariant = covenant, vendor = vendor, category = vendor and "vendor" or "loot",
        compact = not vendor, view = { id = mount.id, spell = mount.spell, kind = kind,
            place = place, sourceMap = map, journalSourceRaw = raw,
            trackingCompatible = false, difficultyLocalOnly = true } }
end

local function conservatoryChoice(mount, entry)
    local L = atlas.L
    local spirit = ("{item:%d}"):format(entry.spirit)
    local grain = "{item:176832}"
    return covenantSourceChoice(mount, 3, "Сокровище", 1662, atlas.L("SOURCE_QUEENS_CONSERVATORY"), {
        L("UI_LOOT") .. ": " .. atlas.L("SOURCE_QUEEN_S_CONSERVATORY_CACHE"),
        (atlas.L("SOURCE_CONSERVATORY_PLANTING")):format(
                grain, entry.grains or 4, spirit),
    })
end

local function singleCovenantSourceChoice(mount)
    local entry = (atlas.singleCovenantMountSources or {})[mount.id]
    if not entry or entry.spell ~= mount.spell or not hasTeachingItem(mount, entry.item) then return end
    local native = atlas.normalizeSource(mount.journalSourceRaw)
    local matches
    for _, expected in ipairs(entry.replacesSource) do
        if native == atlas.normalizeSource(expected) then matches = true; break end
    end
    if not matches then return end
    if entry.spirit then return conservatoryChoice(mount, entry) end

    local en = atlas.getLocale() ~= "ruRU"
    local target = en and entry.englishBoss or entry.boss
    local condition = atlas.getLocale() == "enUS" and entry.englishCondition or entry.condition
    local rewardLine = atlas.getLocale() == "enUS" and entry.englishRewardLine or entry.rewardLine
    local lines = rewardLine and { condition, rewardLine } or { atlas.L("UI_LOOT") .. ": " .. target, condition }
    local choice = covenantSourceChoice(mount, entry.covenant, entry.kind or "Сокровище", entry.map,
        en and entry.englishPlace or entry.place, lines)
    choice.view.boss = target
    choice.view.portraitNpc = entry.portraitNpc
    choice.view.trackingCompatible = entry.trackingCompatible == true
    if entry.guaranteed then
        choice.guaranteedReward = { method = "covenant", item = entry.item, condition = condition }
    end
    return choice
end

-- Only replace the journal's four feature-only entries, and keep the rest
-- of the catalogue (including updated journal sources) on the native path.
function atlas.covenantVariantChoices(mount)
    local entry = (atlas.covenantVariantSources or {})[mount.id]
    if not entry or entry.spell ~= mount.spell then return end
    local pages = atlas.covenantSourcePages(mount)
    if not pages or #pages ~= 4 then return end
    for _, page in ipairs(pages) do
        -- covenantSourcePages already verified one covenant field per page.
        local feature = atlas.normalizeSource(page):match("^([^\n]+)\n[^\n]+$")
        if not feature or not (feature:match("^Особенность ковенанта: ") or feature:match("^Covenant Feature: ")) then return end
    end
    if not hasTeachingItem(mount, entry.item) then return end

    local L, en = atlas.L, atlas.getLocale() ~= "ruRU"
    local function offer(covenant, condition)
        local data = atlas.covenantVariantVendors[covenant]
        if data.reputation then
            condition = ("%s: %s (%s)"):format(L("SOURCE_REPUTATION"), atlas.dataName(data.reputation), L("SOURCE_EXALTED"))
        end
        local vendor = { name = atlas.dataName(data), npc = data.npc, map = data.map, x = data.x, y = data.y,
            place = en and data.englishPlace or data.place }
        if data.alternate then
            local alt = data.alternate
            vendor.waypoints = { { npc = vendor.npc, map = vendor.map, x = vendor.x, y = vendor.y, boss = vendor.name,
                place = vendor.place }, { npc = alt.npc, map = alt.map, x = alt.x, y = alt.y, boss = vendor.name,
                place = en and alt.englishPlace or alt.place } }
        end
        local price = ("%s: %d |Hcurrency:1813|h[%s]|h"):format(L("SOURCE_COST"), data.anima, atlas.L("SOURCE_RESERVOIR_ANIMA"))
        return covenantSourceChoice(mount, covenant, "Торговец", vendor.map, vendor.place, { condition, price }, vendor)
    end
    local kyrian = entry.achievement and offer(1, ("%s: |Hachievement:%d|h[%s]|h"):format(
        L("UI_ACHIEVEMENT"), entry.achievement, atlas.dataName(entry)))
        or covenantSourceChoice(mount, 1, "Добыча", 1707, atlas.L("SOURCE_ELYSIAN_HOLD"), {
            atlas.L("SOURCE_DEFEAT_AZARUUX_ON_WISDOM_DIFFICULTY"),
        })
    local venthyr
    if entry.chests then
        venthyr = covenantSourceChoice(mount, 2, "Сокровище", 1644, atlas.L("SOURCE_EMBER_COURT"), {
            L("UI_LOOT") .. ": " .. entry.chests[1][en and 3 or 2] .. "; " .. entry.chests[2][en and 3 or 2],
        })
    else
        venthyr = offer(2)
    end
    local necrolord = offer(4)
    return { venthyr, conservatoryChoice(mount, entry), kyrian, necrolord }
end

function atlas.questChainForSource(mount, choice)
    if choice.vendor or choice.verifiedDrop or choice.contextOnly or choice.separateSource or choice.grant
        or choice.tradingPost or (choice.category ~= "loot" and choice.category ~= "quest")
        or not primaryAcquisitionSource(mount, choice, choice.view or mount) then return end
    local chain, grant = atlas.questAcquisitionChain(mount)
    if chain and (not chain.stageTitle or choice.category == "quest") then return chain, grant end
end

function atlas.questChainGuaranteedReward(choice)
    local chain, grant = choice and choice.questChain, choice and choice.chainGrant
    if chain and grant and chain.guaranteedReward == true and chain.finalQuest and chain.reward
        and (grant == chain or grant.rate == 1) then return chain end
end

function atlas.questChainTitle(chain, id)
    if id == chain.finalQuest then return atlas.dataName(chain) end
    if chain.prerequisite and id == chain.prerequisite.id then return atlas.dataName(chain.prerequisite) end
    if chain.stageTitle then
        for _, quest in ipairs(chain.quests) do
            if id == quest then return atlas.dataName(chain.stageTitle) end
        end
    end
end

local function booleanByID(getter, id)
    if not getter then return end
    local ok, done = pcall(getter, id)
    if ok and not (issecretvalue and issecretvalue(done)) and type(done) == "boolean" then return done end
end

function atlas.characterQuestCompleted(id)
    return booleanByID(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, id)
end

local unknownQuest = {}
local function observedQuest(getter, id, cache)
    if not cache then return booleanByID(getter, id) end
    local value = cache[id]
    if value == nil then
        value = booleanByID(getter, id)
        if value == nil then value = unknownQuest end
        cache[id] = value
    end
    if value ~= unknownQuest then return value end
end

local function personalQuestCompleted(id, observation)
    if atlas.hasMountRewardTurnIn and atlas.hasMountRewardTurnIn(id) then return true end
    local log = C_QuestLog
    local done = observedQuest(log and log.IsQuestFlaggedCompleted, id, observation and observation.character)
    if done == true and log.IsAccountQuest then
        -- A shared completion flag alone cannot identify the character who earned it.
        if atlas.questScopeReady and not atlas.questScopeReady(id) then return end
        local shared = observedQuest(log.IsAccountQuest, id, observation and observation.questScope)
        if shared == nil then return end
        return not shared
    end
    return done
end

local function questCompleted(id, account, observation)
    if account == false then return personalQuestCompleted(id, observation) end
    local log = C_QuestLog
    return (account and observedQuest(log and log.IsQuestFlaggedCompletedOnAccount, id, observation and observation.account))
        or observedQuest(log and log.IsQuestFlaggedCompleted, id, observation and observation.character)
end

function atlas.cardQuestCompleted(quest, account, observation)
    if account == nil then account = quest.account end
    return questCompleted(quest.weeklyFlag or quest.finalQuest or quest.id, account, observation)
end

function atlas.questChainProgress(chain, showSteps, readCompletion)
    local quests = chain.quests or { chain.finalQuest }
    readCompletion = readCompletion or personalQuestCompleted
    local log, complete, total = C_QuestLog, 0, #quests
    local active, nextQuest, finalCompleted, unknown
    local states = showSteps and {}
    for _, id in ipairs(quests) do
        local done = readCompletion(id)
        local accepted = booleanByID(log and log.IsOnQuest, id)
        if id == chain.finalQuest then finalCompleted = done == true end
        if done == true then
            complete = complete + 1
        elseif done == nil then
            unknown = true
        end
        if accepted == true then active = active or id end
        if done == false then nextQuest = nextQuest or id end
        if states then states[id] = done == true and "complete" or accepted == true and "active"
            or done == false and "incomplete" or nil end
    end
    if finalCompleted then active, nextQuest = nil, nil end
    return complete, total, active, nextQuest, states, finalCompleted, not unknown
end

local function merchantHasQuestReward(mount, reward, vendor)
    local item = vendor.items[mount.id]
    if not item then return false end
    for _, quest in ipairs(reward.quests) do
        if quest.item == item then return true end
    end
    return false
end

local vendorPriceLabels = { ["Цена"] = true, ["Стоимость"] = true, Price = true, Cost = true }
local function hasVendorPrice(conditions)
    for line in conditions:gmatch("[^\n]+") do
        if vendorPriceLabels[atlas.sourceHeading(line:match("^([^:]+):"))] then return true end
    end
end

local function questMerchantOffer(mount, merchant)
    local L, en = atlas.L, atlas.getLocale() ~= "ruRU"
    local offer = merchant.offers and merchant.offers[mount.id] or merchant
    local place = en and merchant.englishPlace or merchant.place
    local name = atlas.dataName(merchant)
    local reputation = atlas.getLocale() == "enUS" and merchant.englishReputation or merchant.reputation
    local price = L("SOURCE_COST") .. ": " .. (merchant.gold and ("%d|TInterface\\MoneyFrame\\UI-GoldIcon.blp:0|t"):format(merchant.gold)
        or en and offer.englishPrice or offer.price)
    local conditions = {}
    if offer.renown then
        conditions[#conditions + 1] = L("SOURCE_FACTION") .. ": " .. reputation
        conditions[#conditions + 1] = L("SOURCE_RENOWN") .. ": " .. offer.renown
    elseif reputation then
        conditions[#conditions + 1] = ("%s: %s (%s)"):format(L("SOURCE_REPUTATION"), reputation, L("SOURCE_EXALTED"))
    end
    conditions[#conditions + 1] = price
    if merchant.condition then conditions[#conditions + 1] = atlas.getLocale() == "enUS" and merchant.englishCondition or merchant.condition end
    local vendor = { name = name, place = place, faction = merchant.faction, npc = merchant.npc, map = merchant.map,
        x = merchant.x, y = merchant.y, conditions = table.concat(conditions, "\n") }
    local alt = merchant.alternate
    if alt then
        vendor.waypoints = {
            { npc = vendor.npc, map = vendor.map, x = vendor.x, y = vendor.y, boss = name, place = place },
            { npc = alt.npc, map = alt.map, x = alt.x, y = alt.y, boss = name, place = place,
                condition = alt.condition, englishCondition = alt.englishCondition },
        }
    end
    return vendor, price
end

function atlas.addQuestRewardVendors(mount, choices)
    local reward = not mount.unavailable and not mount.availability and questMountReward(mount)
    if not reward then return end
    for _, merchant in ipairs(atlas.questRewardVendors or {}) do
        if merchantHasQuestReward(mount, reward, merchant) then
            local vendor, price = questMerchantOffer(mount, merchant)
            local name, englishName = atlas.searchKey(merchant.name), atlas.searchKey(merchant.englishName)
            local existing
            for _, choice in ipairs(choices) do
                local route = choice.vendor
                if route then
                    local routeName = not route.npc and atlas.searchKey(route.name or "")
                    if route.npc == merchant.npc or routeName == name or routeName == englishName then
                        existing = route
                        break
                    end
                end
            end
            if existing then
                existing.name = vendor.name
                existing.npc = existing.npc or vendor.npc
                if not existing.map then
                    existing.place = vendor.place
                    existing.map, existing.x, existing.y = vendor.map, vendor.x, vendor.y
                    existing.waypoints = vendor.waypoints
                end
                local normalized = atlas.normalizeSource(existing.conditions)
                if not hasVendorPrice(normalized) then
                    existing.conditions = normalized == "" and price or normalized .. "\n" .. price
                end
            else
                choices[#choices + 1] = { vendor = vendor, view = mount }
            end
        end
    end
end

function atlas.questRewardHasExclusiveColours(mount, reward)
    for _, vendor in ipairs(atlas.questRewardVendors or {}) do
        if reward and vendor.exclusiveColours and merchantHasQuestReward(mount, reward, vendor) then return true end
    end
end

function atlas.sourceNavigationHidden(mount, choice)
    local spell = mount and (atlas.mountSourcesWithoutWaypoints or {})[mount.id]
    return spell ~= nil and spell == mount.spell and not (choice and choice.vendor)
end

function atlas.questRouteGuide(mount, choice)
    local guide = (atlas.questRouteGuides or {})[mount.id]
    local route = choice and choice.classification
    if guide and guide.spell == mount.spell and route and route.state == "current" and route.key == "quest"
        and not (choice.vendor or choice.contextOnly or choice.separateSource or choice.verifiedDrop or choice.grant)
        and primaryAcquisitionSource(mount, choice, choice.view or mount) then return guide end
end

function atlas.acquisitionNote(mount, choice)
    local note = atlas.acquisitionNotes[mount.id]
    local route = choice and choice.classification
    if not note or note.spell ~= mount.spell or not route or route.state ~= "current"
        or route.key ~= note.route or route.requirement or choice.contextOnly or choice.separateSource
        or choice.blackMarket or choice.calendarEntry or choice.verifiedDrop
        or not primaryAcquisitionSource(mount, choice, choice.view or mount) then return end
    if note.sourceNames then
        local source = atlas.normalizeSource(mount.journalSourceRaw)
        local name = source:match("^[^:\n]+:%s*([^\n]+)")
        if not name or atlas.searchKey(name) ~= atlas.searchKey(note.sourceNames[1])
            and atlas.searchKey(name) ~= atlas.searchKey(note.sourceNames[2]) then return end
        if note.sourcePlaces then
            local place = source:match("\nМесто: ([^\n]+)")
            if not place or atlas.searchKey(place) ~= atlas.searchKey(note.sourcePlaces[1])
                and atlas.searchKey(place) ~= atlas.searchKey(note.sourcePlaces[2]) then return end
        end
    end
    return note
end

function atlas.zoneDropNote(mount, choice)
    local route = choice and choice.classification
    if not route or route.state ~= "current" or route.requirement
        or choice.separateSource or choice.contextOnly or choice.verifiedDrop
        or not primaryAcquisitionSource(mount, choice, choice.view or mount) then return end
    local stage = (atlas.attemptStages[mount.id] or {}).reward
    local note = stage and atlas.zoneDropNotes[stage.item]
    if note and route.key == (note.route or "loot") then return note end
end

local function playerQuestFaction()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if not (issecretvalue and issecretvalue(faction)) and (faction == "Alliance" or faction == "Horde") then return faction end
end

function atlas.questMatchesPlayerFaction(quest, requireKnown, routeFaction)
    if not quest.faction then return true end
    local faction = routeFaction or playerQuestFaction()
    return quest.faction == faction or not requireKnown and not faction
end

local function playerQuestAttribute(getter)
    if not getter then return end
    local ok, _, _, id = pcall(getter, "player")
    if ok and perksNumber(id) and id > 0 then return id end
end

local function questMatchesPlayer(quest, requireKnown, routeFaction)
    if not atlas.questMatchesPlayerFaction(quest, requireKnown, routeFaction) then return false end
    if quest.race then
        local race = playerQuestAttribute(UnitRace)
        if race and race ~= quest.race or requireKnown and not race then return false end
    end
    if quest.class or quest.excludedClass then
        local class = playerQuestAttribute(UnitClass)
        if not class then return not requireKnown end
        return (not quest.class or class == quest.class) and class ~= quest.excludedClass
    end
    return true
end

function atlas.directQuestReward(mount, choice)
    if not choice or choice.vendor or choice.contextOnly or choice.separateSource or choice.questChain
        or mount.unavailable or mount.availability then return end
    local route = choice.classification or atlas.classifyMountSource(mount, choice)
    if route.key ~= "quest" or route.state ~= "current" or route.requirement then return end
    local reward = questMountReward(mount)
    if not reward or choice.questReward ~= reward and not primaryAcquisitionSource(mount, choice, choice.view or mount) then return end
    local applicable
    for index, quest in ipairs(reward.quests) do
        if questMatchesPlayer(quest) then
            if applicable then applicable[#applicable + 1] = quest end
        elseif not applicable then
            applicable = {}
            for i = 1, index - 1 do applicable[i] = reward.quests[i] end
        end
    end
    if not applicable then return reward end
    local routeFaction
    if #applicable == 0 then
        routeFaction = atlas.questRewardFaction(mount)
        if not routeFaction or routeFaction == playerQuestFaction() then return reward end
        -- An exclusive source can be inspected from either faction's catalogue.
        applicable = reward.quests
    end
    return { spell = reward.spell, quests = applicable, prerequisites = reward.prerequisites,
        progressQuests = reward.progressQuests, starter = reward.starter, covenant = reward.covenant,
        displayFaction = routeFaction }
end

function atlas.questRewardFaction(mount)
    -- Use all reward quests, before filtering alternatives for the current character.
    local reward = questMountReward(mount)
    local first = reward and reward.quests[1]
    local faction = first and first.faction
    if faction ~= "Alliance" and faction ~= "Horde" then return end
    for i = 2, #reward.quests do
        if reward.quests[i].faction ~= faction then return end
    end
    return faction
end

function atlas.questRewardItem(mount, reward, source)
    if not reward or reward.spell ~= mount.spell then return end
    local item, details
    for _, quest in ipairs(reward.quests) do
        if questMatchesPlayer(quest, false, reward.displayFaction) then
            if not quest.item or item and item ~= quest.item then return end
            item = quest.item
            if quest.rewardItem and quest.rewardItem.item == item then details = quest.rewardItem end
        end
    end
    if not item then return end
    if type(source) == "string" and (source:find("|Hitem:" .. item .. "%D")
        or source:find("{[iI][tT][eE][mM]:" .. item .. "[:}]")) then return end
    if not details then
        for _, entry in ipairs((atlas.mountRewardItems or {})[mount.id] or {}) do
            if entry.item == item then details = entry; break end
        end
    end
    return { item = item, basis = "teaching", name = details and details.name,
        englishName = details and details.englishName, icon = details and details.icon,
        quality = details and details.quality or (atlas.mountQuality or {})[mount.id] }
end

function atlas.questProgressStepCompleted(step, account, observation)
    if type(step) == "number" then return questCompleted(step, account, observation) end
    if step.id then return atlas.cardQuestCompleted(step, account, observation) end
    local known = true
    for _, alternative in ipairs(step) do
        local done = atlas.questProgressStepCompleted(alternative, account, observation)
        if done == true then return true end
        if done == nil then known = false end
    end
    if known then return false end
end

local function completedQuestSteps(steps)
    local completed = 0
    for _, step in ipairs(steps) do
        local done = atlas.questProgressStepCompleted(step, false)
        if done == nil then return end
        if done then completed = completed + 1 end
    end
    return completed
end

local finalQuestOnly = {}
function atlas.questRewardProgressSteps(reward)
    if not reward then return end
    if #reward.quests == 1 then
        local quest = reward.quests[1]
        if questMatchesPlayer(quest, false, reward.displayFaction) and not quest.hideQuestProgress then
            return quest.progressQuests or reward.progressQuests or reward.prerequisites or finalQuestOnly
        end
    else
        return reward.progressQuests or reward.prerequisites
    end
end

local function questMatchesCovenant(reward)
    if not reward.covenant then return true end
    local getter = C_Covenants and C_Covenants.GetActiveCovenantID
    if not getter then return false end
    local ok, active = pcall(getter)
    return ok and perksNumber(active) and active == reward.covenant
end

-- Only tracked milestones belong in the progress window. Preparation and
-- alternative routes remain part of the full walkthrough.
local questProgressViews = {}
local function questLayoutID(section)
    -- A faction-specific presentation still occupies the same checkpoint.
    local step = section.completionStep
    local first = type(step) == "table" and step[1]
    return type(first) == "table" and first.id or first or section.progressQuest.id
end

local function markParallelQuestSections(sections)
    for joinIndex, join in ipairs(sections) do
        local group = questLayoutID(join)
        local branches = atlas.questParallelBranches and atlas.questParallelBranches[group]
        if branches then
            local layout = {}
            for lane, entries in ipairs(branches) do
                for _, entry in ipairs(entries) do
                    if type(entry) == "number" then
                        layout[#layout + 1] = { id = entry, lane = lane }
                    else
                        for _, id in ipairs(entry) do
                            layout[#layout + 1] = { id = id, lane = lane, peers = entry[1] }
                        end
                    end
                end
            end
            local first = joinIndex - #layout
            if first >= 1 then
                local byID, ordered = {}, {}
                for index = first, joinIndex - 1 do byID[questLayoutID(sections[index])] = sections[index] end
                for _, slot in ipairs(layout) do
                    local source = byID[slot.id]
                    if not source then break end
                    -- Preserve sections shared with the detailed scroll.
                    local copy = {}
                    for key, value in pairs(source) do copy[key] = value end
                    copy.parallelGroup, copy.parallelLane, copy.parallelPeers = group, slot.lane, slot.peers
                    ordered[#ordered + 1] = copy
                    byID[slot.id] = nil
                end
                if #ordered == #layout then
                    for i, section in ipairs(ordered) do sections[first + i - 1] = section end
                end
            end
        end
    end
end
function atlas.questProgressGuide(mount, reward)
    local guide = atlas.mountGuides and atlas.mountGuides[mount.id]
    if not reward or reward.spell ~= mount.spell or not questMatchesCovenant(reward) then return end
    if guide and guide.spell ~= mount.spell then return end
    local steps = atlas.questRewardProgressSteps(reward)
    if not steps then return end
    local finals, finalIDs = {}, {}
    for _, quest in ipairs(reward.quests) do
        if questMatchesPlayer(quest, true, reward.displayFaction) then
            finals[#finals + 1], finalIDs[#finalIDs + 1] = quest, quest.id
        end
    end
    local quest = finals[1]
    if not quest then return end
    local faction = reward.displayFaction or playerQuestFaction()
    local variantKey = (faction or "") .. ":" .. table.concat(finalIDs, ":")
    local cached = questProgressViews[quest]
    if cached and cached.steps == steps and cached.variantKey == variantKey then return cached.view end
    local function remember(view)
        questProgressViews[quest] = { steps = steps, variantKey = variantKey, view = view }
        return view
    end
    local byID, sections = {}, {}
    for _, section in ipairs(guide and (guide.progressSections or guide.sections) or {}) do
        if section.progressQuest then byID[section.progressQuest.id] = section end
        if section.completionFlag and section.completionFlag.id == quest.id then
            byID[quest.id] = { progressQuest = {
                id = quest.id, account = quest.account, point = section.completionFlag.point,
            } }
        end
    end
    local isQuestChain = quest.progressIsQuestChain or steps == reward.prerequisites or #steps == 0
    local function questSection(step)
        local record = type(step) == "table" and step or { id = step }
        if byID[record.id] then return byID[record.id] end
        if not isQuestChain then return end
        return { progressQuest = record }
    end
    local function checkpointSection(step)
        if type(step) == "number" or step.id then return questSection(step) end
        local alternatives = {}
        for _, variant in ipairs(step) do
            if type(variant) == "number" or not faction or not variant.faction or variant.faction == faction then
                local section = questSection(variant)
                if not section then return end
                alternatives[#alternatives + 1] = section
            end
        end
        local first = alternatives[1]
        -- Completion can come from either faction even when the row follows the current character.
        return first and { progressQuest = first.progressQuest,
            progressAlternatives = #alternatives > 1 and alternatives or nil, completionStep = step }
    end
    for _, step in ipairs(steps) do
        local section = checkpointSection(step)
        if not section then return end
        sections[#sections + 1] = section
    end
    local finalQuest = #finals == 1 and quest or finals
    local final = checkpointSection(finalQuest)
    if not final then return end
    sections[#sections + 1] = final
    markParallelQuestSections(sections)
    return remember({ entry = "questProgress", spell = mount.spell, sections = sections, points = guide and guide.points })
end

-- Show the most advanced route to the toy, keeping the actual quest flags independent.
function atlas.guideRouteProgress(view)
    local counts = {}
    for _, section in ipairs(view.sections) do
        local branch = section.branch
        local count = counts[branch] or { done = 0, total = 0 }
        counts[branch] = count
        count.total = count.total + 1
        local done = atlas.cardQuestCompleted(section.progressQuest, false)
        if done then count.done = count.done + 1 end
        if done == nil then count.unknown = true end
    end
    local best = 1
    for i = 2, #counts do
        local a, b = counts[i], counts[best]
        if a.done * b.total > b.done * a.total then best = i end
    end
    local count = counts[best]
    local owned = PlayerHasToy and PlayerHasToy(view.toy.item)
    if (issecretvalue and issecretvalue(owned)) or type(owned) ~= "boolean" then owned = nil end
    return not count.unknown and count.done or nil, count.total, best, owned
end

function atlas.questRewardChainProgress(reward, steps)
    if not reward or not steps or not questMatchesCovenant(reward) then return end
    local total, knownFinal, eligible = #steps + 1, true, false
    local finalDone = false
    for _, quest in ipairs(reward.quests) do
        if questMatchesPlayer(quest, true, reward.displayFaction) then
            eligible = true
            local done = atlas.cardQuestCompleted(quest, false)
            if done == true then finalDone = true end
            if done == nil then knownFinal = false end
        end
    end
    if eligible and (knownFinal or finalDone) then
        local completed = completedQuestSteps(steps)
        if completed ~= nil then return completed + (finalDone and 1 or 0), total end
    end
end

local function periodicQuestSource(mount, choice)
    if not mount or not choice or mount.unavailable or mount.availability or choice.vendor or choice.blackMarket
        or choice.tradingPost or choice.contextOnly or choice.separateSource or choice.verifiedDrop or choice.grant then return end
    local data = (atlas.periodicQuestChains or {})[mount.id]
    if not data or data.spell ~= mount.spell then return end
    local view = choice.view or mount
    local route = choice.classification or atlas.classifyMountSource(mount, choice)
    if route.state ~= "current" or route.requirement or not primaryAcquisitionSource(mount, choice, view) then return end

    -- An exclusive reward can expose its full route for inspection on the other faction.
    local reward = not data.chain and not data.npc and atlas.directQuestReward(mount, choice)
    local faction = reward and reward.displayFaction or playerQuestFaction()
    if data.faction and data.faction ~= faction then return end
    local steps = data.variants and data.variants[faction] or not data.variants and data
    if not steps then return end
    if data.chain then
        local chain = choice.questChain
        if chain and chain == atlas.questAcquisitionChain(mount) then return data, chain end
        return
    end
    if data.npc then
        if not view.sourceRequirements or view.sourceRequirements.npc ~= data.npc then return end
    else
        if not reward then return end
        for _, quest in ipairs(reward.quests) do
            if quest.id == steps.finalQuest then return data, steps, quest, reward.displayFaction end
        end
        return
    end
    return data, steps
end

function atlas.periodicQuestProgress(mount, choice)
    if not C_QuestLog or not C_QuestLog.IsQuestFlaggedCompleted then return end
    local data, steps = periodicQuestSource(mount, choice)
    if not data then return end
    local frequency = atlas.questFrequencies[mount.id]
    if data.chain then
        local complete, total, _, _, _, _, known = atlas.questChainProgress(steps)
        if known then return complete, total, frequency end
        return
    end
    local total = #steps.quests
    local complete = completedQuestSteps(steps.quests)
    if complete ~= nil then return complete, total, frequency end
end

local function guideInfo(getter, id)
    if not getter then return end
    local ok, info = pcall(getter, id)
    if ok and not (issecretvalue and issecretvalue(info)) and type(info) == "table"
        and (not canaccesstable or canaccesstable(info)) then return info end
end

local function guideFriendshipReached(id, threshold)
    local info = guideInfo(C_GossipInfo and C_GossipInfo.GetFriendshipReputation, id)
    if info and perksNumber(info.friendshipFactionID) and info.friendshipFactionID == id
        and perksNumber(info.standing) then return info.standing >= threshold end
end

local function guidePetCollected(species)
    if not (C_PetJournal and C_PetJournal.GetNumCollectedInfo) then return end
    local ok, count = pcall(C_PetJournal.GetNumCollectedInfo, species)
    if ok and perksNumber(count) then return count > 0 end
end

local function guideAchievementCompleted(id)
    if not GetAchievementInfo then return end
    local ok, actualID, _, _, done = pcall(GetAchievementInfo, id)
    if ok and perksNumber(actualID) and actualID == id
        and not (issecretvalue and issecretvalue(done)) and type(done) == "boolean" then return done end
end

-- The web API exposes CriteriaTree IDs, not the criteriaIDs used by the client.
-- Match the target within this achievement, regardless of localized display order.
local function guideAssetCompleted(criterion, observation)
    local achievement = criterion.achievement or criterion[playerQuestFaction()]
    if not achievement or not GetAchievementNumCriteria or not GetAchievementCriteriaInfo then return end
    local cache = observation and observation.guideCriteria
    if cache and cache[achievement] then return cache[achievement][criterion.asset] end
    local ok, count = pcall(GetAchievementNumCriteria, achievement)
    if not ok or not perksNumber(count) then return end
    local results, seen = {}, {}
    for i = 1, count do
        local valid, _, _, done, _, _, _, _, asset = pcall(GetAchievementCriteriaInfo, achievement, i)
        if valid and perksNumber(asset) and asset > 0 then
            if seen[asset] then
                results[asset] = nil -- An ambiguous target cannot prove a particular step.
            elseif not (issecretvalue and issecretvalue(done)) and type(done) == "boolean" then
                results[asset] = done
            end
            seen[asset] = true
        end
    end
    if observation then
        observation.guideCriteria = cache or {}
        observation.guideCriteria[achievement] = results
    end
    return results[criterion.asset]
end

local function anyGuideID(ids, completed)
    if type(ids) == "number" then return completed(ids) end
    local known = true
    for _, id in ipairs(ids) do
        local done = completed(id)
        if done then return true end
        if done == nil then known = false end
    end
    if known then return false end
end

local function allGuideSteps(steps, completed, ...)
    local known = true
    for _, step in ipairs(steps) do
        local done = completed(step, ...)
        if done == false then return false end
        if done == nil then known = false end
    end
    if known then return #steps > 0 end
end

function atlas.progressGuideSectionCompleted(section, observation, personalOnly)
    local account = section.account
    if personalOnly then account = false end
    if section.completionAll then
        return allGuideSteps(section.completionAll, atlas.questProgressStepCompleted, account, observation)
    end
    if section.completionAllAchievements then
        return allGuideSteps(section.completionAllAchievements, guideAchievementCompleted)
    end
    if section.completionMount then
        if not (C_MountJournal and C_MountJournal.GetMountInfoByID) then return end
        local ok, _, _, _, _, _, _, _, _, _, _, owned = pcall(C_MountJournal.GetMountInfoByID, section.completionMount)
        if ok and not (issecretvalue and issecretvalue(owned)) and type(owned) == "boolean" then return owned end
        return
    end
    if section.completionToy then return booleanByID(PlayerHasToy, section.completionToy) end
    if section.completionPet then return anyGuideID(section.completionPet, guidePetCollected) end
    if section.completionCriterion then
        local criterion = section.completionCriterion
        if criterion.id and GetAchievementCriteriaInfoByID then
            local ok, _, _, done, _, _, _, _, _, _, id = pcall(GetAchievementCriteriaInfoByID, criterion.achievement, criterion.id)
            if ok and perksNumber(id) and id == criterion.id and not (issecretvalue and issecretvalue(done))
                and type(done) == "boolean" then return done end
        end
        if criterion.assets then
            local scan = observation or {}
            return anyGuideID(criterion.assets, function(asset)
                return guideAssetCompleted({ achievement = criterion.achievement, asset = asset }, scan)
            end)
        end
        if criterion.asset then return guideAssetCompleted(criterion, observation) end
        return
    end
    if section.completionAchievement then return anyGuideID(section.completionAchievement, guideAchievementCompleted) end
    if section.completionTradingPost then
        local route = (atlas.journalVendorCorrections or {})[section.completionTradingPost]
        if route and route.garrison and atlas.garrisonVendorPosition then
            return atlas.garrisonVendorPosition(route) ~= nil
        end
        return
    end
    if section.completionGarrisonTalent then
        local id = section.completionGarrisonTalent
        local info = guideInfo(C_Garrison and C_Garrison.GetTalentInfo, id)
        if info and perksNumber(info.id) and info.id == id
            and not (issecretvalue and issecretvalue(info.researched)) and type(info.researched) == "boolean" then return info.researched end
        return
    end
    local friendship = section.completionFriendship
    if friendship then
        local done = guideFriendshipReached(friendship.factionID, friendship.threshold)
        if done and friendship.andFactionID then return guideFriendshipReached(friendship.andFactionID, friendship.threshold) end
        return done
    end
    local standing = section.completionStanding
    if standing then
        local data = guideInfo(C_Reputation and C_Reputation.GetFactionDataByID, standing.factionID)
        if data and perksNumber(data.reaction) then return data.reaction >= standing.rank end
        return
    end
    if section.completionCurrency then
        local cost = section.completionCurrency
        local data = guideInfo(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, cost.id)
        if data and perksNumber(data.quantity) then return data.quantity >= cost.amount end
        return
    end
    if section.countComplete then return section.countComplete() end
    local step = section.completionStep or section.progressQuest or section.completionFlag
    return step and atlas.questProgressStepCompleted(step, account, observation)
end

-- Collection counters report what the game has credited, independently of guide checkboxes.
function atlas.guideCollectionProgress(guide, group, observation)
    if not guide or not guide.collection then return end
    observation = observation or { account = {}, character = {} }
    local groups = guide.collection.groups
    local first = group and group.first or groups[1].first
    local last = group and group.last or groups[#groups].last
    local completed = 0
    for i = first, last do
        local done = atlas.progressGuideSectionCompleted(guide.sections[i], observation)
        if done == nil then return nil, last - first + 1 end
        if done then completed = completed + 1 end
    end
    return completed, last - first + 1
end

function atlas.progressGuideSectionActive(section)
    local onQuest = C_QuestLog and C_QuestLog.IsOnQuest
    if not section.progressAlternatives then return booleanByID(onQuest, section.progressQuest.id) end
    local known = true
    for _, alternative in ipairs(section.progressAlternatives) do
        local active = booleanByID(onQuest, alternative.progressQuest.id)
        if active then return true end
        if active == nil then known = false end
    end
    if known then return false end
end

local function progressQuestSection(record, alternatives)
    return { progressQuest = record, completionStep = alternatives }
end

local function chainProgressSections(chain)
    local sections = {}
    for _, id in ipairs(chain.quests or { chain.finalQuest }) do
        sections[#sections + 1] = progressQuestSection({ id = id })
    end
    return sections
end

local function periodicQuestSection(id, alternatives)
    if not alternatives then return progressQuestSection({ id = id }) end
    -- These alternatives occupy one checkpoint even after a faction change.
    -- A checked checkpoint should open its completed quest, even on another faction.
    local log = C_QuestLog
    local faction = playerQuestFaction()
    local preferred = alternatives[faction == "Horde" and 2 or 1]
    local other = alternatives[faction == "Horde" and 1 or 2]
    local onQuest = log and log.IsOnQuest
    if questCompleted(preferred, false) ~= true and (questCompleted(other, false) == true
        or booleanByID(onQuest, preferred) ~= true and booleanByID(onQuest, other) == true) then
        preferred = other
    end
    return progressQuestSection({ id = preferred }, alternatives)
end

function atlas.periodicProgressGuide(mount, choice)
    if not mount or not choice or mount.unavailable or mount.availability then return end
    local data, steps, reward, displayFaction = periodicQuestSource(mount, choice)
    local chain = data and data.chain and steps or not data and choice.chainGrant and choice.questChain
    if not data and not chain then return end

    local sections = {}
    if chain then
        sections = chainProgressSections(chain)
    else
        for _, step in ipairs(steps.quests) do
            local section = step == steps.finalQuest and reward and progressQuestSection(reward)
                or periodicQuestSection(step, type(step) == "table" and step)
            section.account = data.account
            sections[#sections + 1] = section
        end
    end
    local guide = atlas.mountGuides and atlas.mountGuides[mount.id]
    if guide and guide.spell == mount.spell and guide.progressSections then
        local byID = {}
        for _, section in ipairs(guide.progressSections) do
            if section.progressQuest then byID[section.progressQuest.id] = section end
        end
        for _, section in ipairs(sections) do
            local details = byID[section.progressQuest.id]
            if details then section.progressQuest = details.progressQuest end
        end
    end
    markParallelQuestSections(sections)
    return { entry = "questProgress", spell = mount.spell, sections = sections, displayFaction = displayFaction,
        points = guide and guide.spell == mount.spell and guide.points or nil }
end

function atlas.questNavigationReward(mount, choice)
    if mount.unavailable or mount.availability then return end
    local chain = choice and choice.questChain
    if not chain or not chain.stageTitle then
        local reward = atlas.directQuestReward(mount, choice)
        if reward and reward.prerequisites then return { quests = { reward.prerequisites[1] } } end
        return reward
    end
    local function stage(id)
        local title = id == chain.finalQuest and chain or chain.stageTitle
        return { id = id, name = title.name, englishName = title.englishName, givers = { chain.npc } }
    end
    local completed, _, active, nextQuest, _, finalCompleted = atlas.questChainProgress(chain, false, atlas.characterQuestCompleted)
    if finalCompleted then return { quests = { stage(chain.finalQuest) } } end
    if active or completed > 0 and nextQuest then return { quests = { stage(active or nextQuest) } } end
    return { quests = { stage(chain.firstQuest), stage(chain.finalQuest) } }
end

-- A quest can have several starting NPCs. Pair a coordinate only with the
-- NPC recorded on that point. A unique final interaction can also identify the
-- target for an opposite-faction card without enabling navigation to it.
function atlas.questRewardTarget(reward, point)
    if not reward then return end
    local names = atlas.questGiverNames or {}
    local function giverName(npc)
        local fallback = atlas.dataName(names[npc])
        local formatted = fallback and atlas.displayName and atlas.displayName(fallback, "target") or fallback
        local name = atlas.sourceNpcLabel and atlas.sourceNpcLabel(npc, formatted) or formatted
        return fallback or name, name
    end
    if not point and #reward.quests == 1 then
        local quest = reward.quests[1]
        local points = atlas.questInteractionWaypoints and atlas.questInteractionWaypoints[quest.id]
        if points and #points == 1 and questMatchesPlayer(quest, false, reward.displayFaction) then
            local interaction = points[1]
            local title = atlas.guideQuestName(quest.id)
            point = { questNavigation = true, npc = interaction.npc, quest = quest.id, questName = title,
                place = atlas.sourcePlaceLabel and atlas.sourcePlaceLabel(interaction.map) or atlas.mapName(interaction.map),
                condition = atlas.L("SOURCE_FINAL_INTERACTION_FOR", title) }
        end
    end
    if point then
        if not point.questNavigation then return end
        local raw, name = giverName(point.npc)
        if name then return { boss = raw, targetLabel = name, npc = point.npc, quest = point.quest, questName = point.questName,
            condition = point.condition, place = point.place } end
        return
    end
    local seen, rawNames, captions, first = {}, {}, {}, nil
    for _, quest in ipairs(reward.quests) do
        if questMatchesPlayer(quest, false, reward.displayFaction) then
            for _, npc in ipairs(quest.givers or {}) do
                if not seen[npc] then
                    seen[npc] = true
                    local raw, name = giverName(npc)
                    if name then
                        first = first or npc
                        rawNames[#rawNames + 1], captions[#captions + 1] = raw, name
                    end
                end
            end
        end
    end
    if first then
        local quest = #reward.quests == 1 and reward.quests[1]
        local title = quest and atlas.guideQuestName(quest.id)
        return { boss = table.concat(rawNames, " · "), targetLabel = table.concat(captions, " · "),
            npc = #captions == 1 and first or nil,
            quest = quest and quest.id, questName = title, condition = title and atlas.L("SOURCE_QUEST_LABEL") .. ": "
                .. (atlas.sourceQuestReference(quest.id, title) or title) }
    end
end

function atlas.questRewardWaypoints(mount, choice, existing)
    if mount.availability or atlas.sourceNavigationHidden(mount, choice)
        or choice and (choice.blackMarket or choice.tradingPost) then return end
    local reward = atlas.questNavigationReward(mount, choice)
    if not reward then return end
    local faction = playerQuestFaction()
    local points = {}
    for _, quest in ipairs(reward.quests) do
        local interaction = atlas.questInteractionWaypoints and atlas.questInteractionWaypoints[quest.id]
        local verified = interaction or atlas.questGiverWaypoints and atlas.questGiverWaypoints[quest.id]
        for _, coordinate in ipairs(verified or {}) do
            if questMatchesPlayer(quest, true) and (not coordinate.faction or coordinate.faction == faction) then
                local place = atlas.sourcePlaceLabel and atlas.sourcePlaceLabel(coordinate.map) or atlas.mapName(coordinate.map)
                local x, y = coordinate.x, coordinate.y
                for _, point in ipairs(existing or {}) do
                    if point.quest == quest.id and point.npc == coordinate.npc and point.map == coordinate.map
                        and point.navigation ~= false and atlas.hasSourceCoordinates(point)
                        and math.abs(point.x - x) <= .0005 and math.abs(point.y - y) <= .0005 then
                        x, y = point.x, point.y
                        break
                    end
                end
                local name = atlas.guideQuestName(quest.id)
                local target = atlas.dataName((atlas.questGiverNames or {})[coordinate.npc])
                local condition = interaction and atlas.L("SOURCE_FINAL_INTERACTION_FOR", name)
                    or atlas.L("SOURCE_QUEST_LABEL") .. ": " .. (atlas.sourceQuestReference(quest.id, name) or name)
                points[#points + 1] = { map = coordinate.map, x = x, y = y, npc = coordinate.npc,
                    place = place, boss = target or name, quest = quest.id, questName = name, questNavigation = true, condition = condition }
            end
        end
    end
    return #points > 0 and points or nil
end

function atlas.extraQuestRewardSource(mount)
    if mount.unavailable or mount.availability then return end
    local reward = questMountReward(mount)
    if not reward or not reward.alternative then return end
    local lines = {}
    for _, quest in ipairs(reward.quests) do
        lines[#lines + 1] = ("%s: {quest:%d}"):format(atlas.L("SOURCE_QUEST_LABEL"), quest.id)
    end
    return { category = "quest", questReward = reward, compact = true,
        view = { id = mount.id, spell = mount.spell, kind = "Квест", journalSourceRaw = table.concat(lines, "\n"),
            trackingCompatible = false } }
end

function atlas.factionMountSourceChoices(mount, blocks)
    local gift = (atlas.factionMountGifts or {})[mount.id]
    if not gift or gift.spell ~= mount.spell then return end
    blocks = blocks or atlas.factionSources(mount)
    if not blocks then return end

    local giftBlock, giftLine
    for _, block in ipairs(blocks) do
        if block.faction == gift.faction then
            for line in block.journalSourceRaw:gmatch("[^\n]+") do
                local label, value = line:match("^([^:]+):%s*(.+)$")
                label = atlas.sourceHeading(label)
                if label == "Предмет" or label == "Item" or label == "Источник" or label == "Source" then
                    local itemID = value:match("|Hitem:(%d+)")
                    local name = atlas.searchKey(value)
                    if tonumber(itemID) == gift.item or not itemID
                        and (name == atlas.searchKey(gift.name) or name == atlas.searchKey(gift.englishName)) then
                        giftBlock, giftLine = block, line
                        break
                    end
                end
            end
        end
        if giftBlock then break end
    end
    if not giftBlock then return end

    local choices = {}
    for _, block in ipairs(blocks) do
        local lines, portalName = {}, nil
        for line in (block.journalSourceRaw .. "\n"):gmatch("(.-)\n") do
            local label, value = line:match("^([^:]+):%s*(.+)$")
            label = atlas.sourceHeading(label)
            if block == giftBlock and line == giftLine then
                lines[#lines + 1] = atlas.L("SOURCE_OTHER_FACTION_GIFT")
            elseif block.faction ~= gift.faction and atlas.isTimeRiftDropLine(mount.id, label, value) then
                portalName = value
            else
                lines[#lines + 1] = line
            end
        end
        if block == giftBlock then
            choices[#choices + 1] = { factionGift = gift, separateSource = true, compact = true, view = {
                id = mount.id, spell = mount.spell, faction = block.faction, factionRoute = true,
                separateReward = true, difficultyLocalOnly = true, trackingCompatible = false,
                decoratedSource = table.concat(lines, "\n"):match("^%s*(.-)%s*$"),
            } }
        else
            local vendorView = block
            if portalName then
                vendorView = {}
                for key, value in pairs(block) do vendorView[key] = value end
                vendorView.journalSourceRaw = table.concat(lines, "\n")
            end
            local vendors = atlas.vendorSources(vendorView)
            for _, vendor in ipairs(vendors or {}) do choices[#choices + 1] = { vendor = vendor, view = vendorView } end
            if portalName and vendors then
                local info = (atlas.dropSourceInfo or {})[mount.id]
                choices[#choices + 1] = { verifiedDrop = true, view = {
                    id = mount.id, spell = mount.spell, faction = block.faction, factionRoute = true,
                    boss = portalName, place = block.place, sourceKind = "Добыча",
                    sourceMap = info and info.map, sourcePlaceKind = info and info.placeKind,
                    difficultyLocalOnly = true, trackingCompatible = true,
                    journalSourceRaw = ("%s: %s"):format(atlas.L("SOURCE_SOURCE"), portalName),
                } }
            elseif not vendors then
                choices[#choices + 1] = { view = block, compact = true }
            end
        end
    end
    return choices
end

local function sourceResult(choice, key, subtype, icon)
    local category = sourceCategories[key]
    if not category then
        return { label = "Способ не указан", icon = "Book", tab = choice.category or "other", state = "unknown" }
    end
    return { key = key, label = category[1], subtype = subtype, icon = icon or category[2],
        tab = choice.category or category[3], state = "current", requirement = false }
end

local function tradingPostResult(choice, offer)
    if offer and offer.bonus then return sourceResult(choice, "progress", "Награда журнала путешественника") end
    local result = sourceResult(choice, "purchase", "Торговая лавка")
    result.state = offer and not offer.unknown and "current" or "unknown"
    result.stock = offer and (offer.unknown and "unknown" or offer.frozen and "frozen" or "current") or "outOfRotation"
    return result
end

function atlas.hasNativeBlackMarketSource(mount)
    local listing = atlas.blackMarketMounts and atlas.blackMarketMounts[mount.id]
    if not listing or listing.spell ~= mount.spell then return false end
    local source = mount.journalSourceRaw or ""
    source = source:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(.-)%s*$")
    return source == "Черный рынок" or source == "Чёрный рынок" or source == "Black Market"
end

local function directGrantForSource(mount, choice, primary)
    local grant = mount.directSourceGrant
    if not grant then return end
    if grant.alternative and choice.grant == grant.alternative then return grant.alternative end
    if choice.grant == grant or primary and not choice.verifiedDrop and not grant.alternate then return grant end
end

local function barePromotion(view)
    if (view.sourceKind or view.kind) ~= "Акция" then return false end
    local source = view.journalSource
    if not source then
        source = (view.journalSourceRaw or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|n", "\n")
    end
    local heading = source:match("^%s*(.-)%s*$"):gsub("：$", ""):gsub(":$", ""):match("^%s*(.-)%s*$")
    return heading == "" or heading == "Промоакция" or heading == "Акция" or heading == "Promotion"
        or heading == BATTLE_PET_SOURCE_8
end

-- Conditional sources remain readable even when this character cannot pursue them.
-- A nil planBlocked leaves other offers and unrelated journal routes alone.
local function applyLegacyPlanCondition(mount, result)
    local review = mount.sourceReview
    if not review or review.spell ~= mount.spell or review.state ~= "conditional" then return end
    local route = review.routes and review.routes[1]
    if route and route.prerequisiteQuests and result.key == "purchase" then
        result.eventID, result.seasonal = route.holiday, true
        local active = atlas.activeVendorHolidays and atlas.activeVendorHolidays()
        result.planBlocked = true
        if active and active[route.holiday] then
            for _, id in ipairs(route.prerequisiteQuests) do
                if atlas.characterQuestCompleted(id) then result.planBlocked = false; break end
            end
        end
    elseif route and route.startQuest and route.prerequisiteItem and result.key == "quest" then
        local active = C_QuestLog and C_QuestLog.IsOnQuest
        result.planBlocked = atlas.characterQuestCompleted(route.quest) == true
            or not (booleanByID(active, route.quest) or booleanByID(active, route.startQuest)
                or atlas.characterQuestCompleted(route.startQuest) or atlas.hasBagItem(route.prerequisiteItem))
    elseif result.key == "achievement" and eventForSource(mount) == 1808 then
        result.eventID, result.seasonal = 1808, true
        result.planBlocked = not (atlas.anniversaryActive and atlas.anniversaryActive() == true)
    end
end

-- `choice` is the route being displayed. Its category, when supplied, is the
-- existing renderer group; it is never evidence for unrelated alternatives.
function atlas.classifyMountSource(mount, choice)
    choice = choice or {}
    if type(mount) ~= "table" then return sourceResult(choice) end
    local view, vendor = choice.view or mount, choice.vendor
    local availability = view.availability or mount.availability
    if choice.historical or (mount.unavailable or availability and availability.state == "unavailable")
        and not vendor and not choice.tradingPost then
        local historyKey = availability and availability.historyKey
        local method = sourceCategories[historyKey]
        local label = availability and availability.conditions and "—" or "Способ не указан"
        return { label = label, icon = method and method[2] or "Book", tab = "unavailable", state = "historical",
            historyKey = historyKey, historyLabel = method and method[1],
            seasonal = availability and availability.temporary == true or false }
    end

    if choice.factionGift then
        return sourceResult(choice, "gift")
    elseif choice.islandSalvage then
        return sourceResult(choice, "loot", "Добыча из сумки")
    elseif choice.islandExpedition then
        return sourceResult(choice, "loot")
    end

    if vendor then
        local result
        if vendor.redemption == "tcg" then
            result = sourceResult(choice, "promotion", "Код TCG")
        else
            result = sourceResult(choice, "purchase", "Торговец")
        end
        result.eventID = vendor.holiday or choice.holiday
        result.seasonal = result.eventID ~= nil
        return result
    end
    if choice.tradingPost then return tradingPostResult(choice, choice.tradingPost) end
    if choice.editionShop then return sourceResult(choice, unpack(sourceTypes["Магазин"])) end
    if choice.blackMarket or view == mount and atlas.hasNativeBlackMarketSource(mount) then
        return sourceResult(choice, "purchase", "Чёрный рынок")
    end

    local finalReward = (atlas.guaranteedRewards or {})[mount.id]
    local questGrant = choice.questStep and finalReward and finalReward.method == "quest"
        and finalReward.reagent and finalReward.reagent.completionQuest
    if view.purchaseRequirement or choice.contextOnly or choice.questStep then
        local key = view.purchaseRequirement and "achievement" or choice.category
        local result = sourceResult(choice, key)
        result.requirement = not questGrant
        return result
    end

    if availability and availability.state == "blackmarket" then return sourceResult(choice, "purchase", "Чёрный рынок") end
    local availabilityRoute = availability and availability.routes and availability.routes[1]
    if availability and availability.state == "conditional" and availabilityRoute and availabilityRoute.kind == "legacyTitle" then
        local result = sourceResult(choice, "progress")
        result.state = "unknown"
        return result
    end
    local primary = primaryAcquisitionSource(mount, choice, view)
    local kind = view.sourceKind or view.kind or choice.verifiedDrop and "Добыча"
    local result
    local questReward = primary and questMountReward(mount)
    local grant = directGrantForSource(mount, choice, primary)
    if grant then
        result = sourceResult(choice, grant.key, grant.subtype)
        result.state = grant.state or result.state
        result.seasonal = grant.seasonal
    elseif questReward and questReward.nativeGap then
        result = sourceResult(choice, "quest")
    elseif primary and not choice.verifiedDrop and (kind == "Профессия" or kind == "Добыча")
        and fishingReward(mount) then
        result = sourceResult(choice, "fishing")
    elseif primary and not choice.verifiedDrop and (kind == "Добыча" or kind == "Босс") and finalReward
        and finalReward.method == "collection" and finalReward.reagent and finalReward.item and finalReward.rate == 1 then
        result = sourceResult(choice, "progress", "Сбор предметов")
    elseif kind == "Торговая лавка" and primary then
        result = tradingPostResult(choice, atlas.tradingPostOffer(mount))
    elseif primary and not choice.verifiedDrop and (kind == "Добыча" or kind == "Квест" or kind == nil) and choice.category == "loot"
        and mount.locations and mount.npcs and not view.journalInstance and not view.isRaid then
        result = sourceResult(choice, "loot", "Рарка", "Rare")
    else
        local tag = sourceTypes[kind]
        result = tag and sourceResult(choice, unpack(tag)) or sourceResult(choice)
        local review = mount.sourceReview
        if review and review.spell ~= mount.spell then review = nil end
        if barePromotion(view) then
            result.state = "unknown"
            result.unconfirmedPromotion = true
            if review then
                local english = atlas.getLocale() == "enUS"
                result.promotionText = english and (review.englishPromotionNote or review.englishHistory)
                    or review.promotionNote or review.history
            end
        end
        -- Close only the reviewed route. A new named offer or regional shop
        -- must not inherit the old promotion's lock.
        if primary and result.key == "promotion" and review and review.promotionEnded then
            local matches = result.unconfirmedPromotion
            if review.promotionEvent then
                matches = (view.journalSource or ""):gsub("^[^:\n]+:%s*", "") == review.promotionEvent
            end
            local region = review.promotionReturnRegion and GetCurrentRegion and GetCurrentRegion()
            if matches and (not review.promotionReturnRegion or region and region ~= review.promotionReturnRegion) then
                result.state = "unavailable"
            end
        end
    end
    if primary and (result.key == "loot" or result.key == "event" or result.key == "quest") then
        result.eventID = eventForSource(mount)
        if result.eventID then result.seasonal = true end
    end
    if primary then applyLegacyPlanCondition(mount, result) end
    if primary and result.key == "pvp" and mount.sourceReview
        and mount.sourceReview.reviewReason == "futureViciousSaddleAvailability" then
        result.state, result.seasonal, result.historyKey = "unknown", true, "pvp"
    end
    return result
end

local indirectRewardLabels = {
    ["Добыча"] = true, ["Сокровище"] = true, ["Контейнер"] = true,
    Drop = true, Treasure = true, Container = true,
}

local function directVendorPrice(vendor, reward)
    if type(vendor.name) ~= "string" or vendor.redemption
        or vendor.name == "" and (not reward or not atlas.sourcePlaceValue(vendor.place, "Торговец")) then return false end
    local priced, directItem
    for line in atlas.normalizeSource(vendor.conditions):gmatch("[^\n]+") do
        local label, value = line:match("^([^:{]+):%s*(.-)%s*$")
        label = atlas.sourceHeading(label)
        if indirectRewardLabels[label] then return false end
        if label == "Предмет" or label == "Item" then
            local item = tonumber(value:match("|Hitem:(%d+)") or value:match("{item:(%d+)[:}]"))
            if not reward or item ~= reward.item then return false end
            directItem = item
        end
        if vendorPriceLabels[label] then
            local amount = value:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(%d+)")
            if priced or not amount or tonumber(amount) <= 0 then return false end
            priced = true
        end
    end
    return priced == true, directItem
end

local function randomContainerSource(mount, view)
    local stages = (atlas.attemptStages or {})[mount.id]
    local reward = stages and stages.reward
    if not reward or reward.method ~= "USE" or reward.rate == 1 then return false end
    local source = atlas.normalizeSource(view.journalSourceOverride or view.journalSourceRaw or view.journalSource)
    for line in source:gmatch("[^\n]+") do
        local label, text = line:match("^([^:{]+):%s*(.+)$")
        label = atlas.sourceHeading(label)
        if indirectRewardLabels[label] or label == "Источник" or label == "Source" or label == "Предмет" or label == "Item" then
            local id = tonumber(text:match("|Hitem:(%d+)") or text:match("{item:(%d+)[:}]"))
            for _, container in ipairs(reward.items or {}) do
                if id == container then return true end
            end
            local key = atlas.searchKey(text)
            for _, name in ipairs(reward.searchNames or {}) do
                if key:find(atlas.searchKey(name), 1, true) then return true end
            end
        end
    end
    return false
end

function atlas.craftedMountItem(mount)
    local recipes = atlas.mountCraftRecipes or {}
    local item
    for _, reward in ipairs((atlas.mountRewardItems or {})[mount.id] or {}) do
        if recipes[reward.item] then
            if item and item ~= reward.item then return end
            item = reward.item
        end
    end
    return item
end

function atlas.protoformUnlockQuest(mount, choice)
    local route = choice and choice.classification
    if not route or route.key ~= "profession" or route.state ~= "current" or route.requirement then return end
    local item = atlas.craftedMountItem(mount)
    if item and atlas.protoformMountRecipes[item] then return atlas.protoformForgeQuest end
end

function atlas.sourceCardQuest(mount, choice)
    local route = choice and choice.classification
    local note = atlas.acquisitionNote(mount, choice)
    if note and note.quest then return note.quest end
    local quests = route and (route.key == "loot" and mount.weeklyRewardQuests
        or route.key == "event" and mount.dailyRewardQuests)
    if quests and route.state == "current"
        and not (route.requirement or choice.contextOnly or choice.separateSource or choice.verifiedDrop) then
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        return quests[faction]
    end
    return atlas.protoformUnlockQuest(mount, choice)
end

local pendingWorldQuest, requestedWorldRewardAt
-- The card and hourglass must agree on the live reward, including during loading.
function atlas.activeWorldQuestItem(note, alternate)
    local quest = note.worldQuest
    if not (C_TaskQuest and C_TaskQuest.IsActive and GetNumQuestLogRewards and GetQuestLogRewardInfo) then return end
    local active = C_TaskQuest.IsActive(quest)
    if issecretvalue and issecretvalue(active) or active ~= true then return end
    local loaded = not HaveQuestRewardData or HaveQuestRewardData(quest)
    if issecretvalue and issecretvalue(loaded) or not loaded then
        local now = GetTime and GetTime()
        if now and C_TaskQuest.RequestPreloadRewardData and (pendingWorldQuest ~= quest or now - requestedWorldRewardAt >= 5) then
            pendingWorldQuest, requestedWorldRewardAt = quest, now
            C_TaskQuest.RequestPreloadRewardData(quest)
        end
        return
    end
    pendingWorldQuest = nil
    local count, reward = GetNumQuestLogRewards(quest)
    for i = 1, perksNumber(count) and count or 0 do
        local item = select(6, GetQuestLogRewardInfo(i, quest))
        if perksNumber(item) and (item == note.worldQuestItem or item == alternate) then
            if reward and reward ~= item then return end
            reward = item
        end
    end
    return reward
end

-- The guarantee describes this route's final reward. A separate starter,
-- drop or alternative route keeps its own chance and attempt counters.
function atlas.sourceGuaranteedReward(mount, choice)
    if not mount or not choice then return end
    local view = choice.view or mount
    local route = choice.classification or atlas.classifyMountSource(mount, choice)
    if route.state ~= "current" or route.requirement or choice.historical or choice.blackMarket
        or route.subtype == "Чёрный рынок" or choice.verifiedDrop or view.purchaseRequirement then return end

    local offer = choice.tradingPost
    if offer then
        if not offer.unknown and (offer.bonus or perksNumber(offer.price) and offer.price >= 0) then
            return { method = "tradingPost" }
        end
        return
    end
    local availability = view.availability or mount.availability
    if mount.unavailable or view.unavailable or availability and availability.state ~= "available"
        or choice.contextOnly or view.contextOnly then return end
    if choice.guaranteedReward then return choice.guaranteedReward end
    if mount.finalRewardItem and not (choice.vendor or choice.separateSource or choice.calendarEntry or choice.attemptStage)
        and primaryAcquisitionSource(mount, choice, view) then
        return { method = "completion", item = mount.finalRewardItem }
    end

    local note = (atlas.acquisitionNotes or {})[mount.id]
    note = note and not choice.attemptStage and atlas.acquisitionNote(mount, choice)
    if note and note.worldQuest then
        local item = atlas.activeWorldQuestItem(note)
        if item then return { method = "quest", item = item } end
        return
    end
    if note and (note.finalRewardItem or note.directUnlock)
        and (not choice.vendor or note.vendorNPC == (choice.vendor.npc or
            (choice.vendor.waypoints and choice.vendor.waypoints[1] or {}).npc)) then
        return { method = "completion", item = note.finalRewardItem,
            condition = atlas.L("UI_SOURCE_REQUIREMENTS_HINT") }
    end

    local vendor = choice.vendor
    if vendor then
        if route.key == "purchase" then
            if vendor.redemption == "barter" then
                local barter = vendor.barterOffer
                if not barter or barter ~= mount.reviewedVendorOffer or barter.spell ~= mount.spell
                    or barter.npc ~= vendor.npc or not barter.itemCosts or #barter.itemCosts == 0
                    or randomContainerSource(mount, view) then return end
                for _, item in ipairs((atlas.mountRewardItems or {})[mount.id] or {}) do
                    if item.item == barter.item and item.basis == "drop" then
                        return { method = "barter", item = item.item, reward = {
                            item = item.item, basis = item.basis, name = item.name, englishName = item.englishName,
                            quality = atlas.mountDisplayQuality(mount.id), icon = barter.rewardIcon,
                        } }
                    end
                end
                return
            end
            local reward = atlas.rewardItem(mount, vendor, true)
            local priced, directItem = directVendorPrice(vendor, reward)
            if priced and (directItem or not randomContainerSource(mount, view)) then
                return { method = "purchase", item = reward and reward.item }
            end
        end
        return
    end
    if route.key == "achievement" and atlas.sourceAchievementReward then
        local item, directUnlock = atlas.sourceAchievementReward(mount, view)
        if item or directUnlock then return { method = "achievement", item = item } end
    end
    if route.key == "quest" then
        local reward = atlas.directQuestReward(mount, choice)
        if reward then return { method = "quest", item = #reward.quests == 1 and reward.quests[1].item or nil } end
    end
    if route.key == "profession" and not choice.separateSource then
        local item = atlas.craftedMountItem(mount)
        if item then return { method = "profession", item = item } end
    end
    local primary = primaryAcquisitionSource(mount, choice, view)
    local grant = directGrantForSource(mount, choice, primary)
    if grant and not choice.separateSource and (route.key == "progress" or route.key == "quest" or route.key == "pvp") then
        local condition = atlas.getLocale() == "enUS" and grant.englishText or grant.text
        return { method = route.key, condition = condition and atlas.sourceInlineLinks(condition) }
    end
end

function atlas.raidLootGuaranteeForSource(mount, choice)
    if choice.vendor or choice.blackMarket or choice.tradingPost or choice.verifiedDrop or choice.contextOnly
        or choice.separateSource or mount.unavailable or mount.availability then return end
    local reward = atlas.raidLootReward(mount)
    if not reward or reward.groupRate ~= 1 or mount.spell ~= reward.spell then return end
    local view = choice.view or mount
    local route = choice.classification or atlas.classifyMountSource(mount, choice)
    if route.key ~= "loot" or route.state ~= "current" or route.requirement or not primaryAcquisitionSource(mount, choice, view)
        or view.difficulties and not view.difficulties[reward.difficultyID]
        or view.sourceMap and view.sourceMap ~= reward.map then return end
    local place = atlas.sourcePlaceValue(view.place, view.kind)
    if place then
        place = atlas.searchKey(atlas.sourceDifficultySuffix(place) or place)
        if place ~= atlas.searchKey(reward.place) and place ~= atlas.searchKey(reward.englishPlace) then return end
    end
    local boss = view.boss and atlas.searchKey(atlas.sourceDifficultySuffix(view.boss) or view.boss)
    if boss == atlas.searchKey(reward.boss) or boss == atlas.searchKey(reward.englishBoss) then return reward end
end

function atlas.raidLootGuaranteeCondition(reward)
    if not reward then return end
    local english = atlas.getLocale() ~= "ruRU"
    local fallback = atlas.getLocale() == "enUS" and reward.englishCondition or reward.condition
    if reward.npc ~= 28860 or not reward.size or not atlas.sourceNpcLabel then return fallback end
    local fallbackName = english and reward.englishBoss or reward.boss
    local name = atlas.sourceNpcLabel(reward.npc, fallbackName)
    if not name or name == fallbackName then return fallback end
    return atlas.L("CATALOG_SARTHARION_NAMED", name, reward.size)
end

-- A current journal/live calendar offer is its own route, including when the
-- same item has a redemption code or another acquisition source.
function atlas.extraTradingPostSource(mount)
    if not mount or mount.kind == "Торговая лавка" then return end
    local offer = atlas.tradingPostOffer(mount)
    if offer and not offer.unknown then return offer end
end

local islandBagOrder = {}
function atlas.addVerifiedDropSource(mount, choices, hasVendor, hasDrop)
    local route = atlas.verifiedRewardDropRoute(mount)
    if not route or hasDrop or not (route.counterKey or hasVendor) then return end
    if route.counterKey and #choices == 0 then choices[1] = {} end
    for _, entry in ipairs(route.routes or { route }) do
        local boss, place = entry.boss or route.boss, entry.place or route.place
        if boss and place then
            local condition = entry.condition or route.condition
            local faction = entry.faction or route.faction
            local placeKind = entry.placeKind or route.placeKind or "Открытый мир"
            local view = {
                id = mount.id, boss = boss, place = place, faction = faction, npc = entry.npc or route.npc,
                englishBoss = entry.englishBoss or route.englishBoss,
                englishPlace = entry.englishPlace or route.englishPlace,
                sourceKind = entry.sourceKind or route.sourceKind or "Добыча",
                sourcePlaceKind = placeKind,
                sourceMap = entry.map or route.map, conditions = condition,
                difficultyLocalOnly = true, trackingCompatible = true, hasSourcePanels = true,
            }
            local english = atlas.getLocale() ~= "ruRU"
            local targetName = english and view.englishBoss or boss
            local placeName = english and view.englishPlace or place
            view.journalSourceRaw = atlas.L("SOURCE_SOURCE") .. ": " .. targetName .. "\n" .. atlas.L("UI_LOCATION") .. ": " .. placeName .. (condition and "\n" .. condition or "")
            choices[#choices + 1] = { view = view, separated = true, scopedPoints = true, verifiedDrop = true,
                attemptStage = route.counterKey, tabOverride = route.counterKey and placeKind == "Гарнизон" and "garrison" or nil }
        end
    end
end

function atlas.addIslandSalvageSource(mount, choices)
    local salvage = atlas.islandSalvage
    local bags = salvage and salvage.mounts and salvage.mounts[mount.id]
    if not bags or mount.unavailable then return end

    local expedition
    for _, choice in ipairs(choices) do
        local view = choice.view or mount
        if not choice.vendor and not choice.contextOnly then
            local source = atlas.normalizeSource(view.journalSourceOverride or view.journalSourceRaw or view.journalSource)
            for line in source:gmatch("[^\n]+") do
                local label, value = line:match("^%s*([^:]+):%s*(.-)%s*$")
                if label == "Источник" or label == "Добыча" or label == "Drop" or label == "Source" then
                    local name = atlas.searchKey(value)
                    if name == "островные экспедиции" or name == "island expeditions" then
                        choice.islandExpedition = true
                        expedition = true
                        break
                    end
                end
            end
        end
    end
    if not expedition then return end

    local english = atlas.getLocale() ~= "ruRU"
    local currencyName = english and salvage.englishCurrencyName or salvage.currencyName
    local currency = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(salvage.currency)
    local icon = currency and currency.iconFileID
    local currencyIcon = icon and ("|T%s:14:14|t "):format(icon) or ""
    local currencyLink = ("|Hcurrency:%d|h%s[%s]|h"):format(salvage.currency, currencyIcon, currencyName)
    local ordered = islandBagOrder[bags]
    if not ordered then
        ordered = {}
        for _, id in ipairs(bags) do if salvage.containers[id] then ordered[#ordered + 1] = id end end
        table.sort(ordered, function(a, b)
            local first, second = salvage.containers[a].amount, salvage.containers[b].amount
            return first == second and a < b or first < second
        end)
        islandBagOrder[bags] = ordered
    end
    local lines, rotating = {}, false
    for _, itemID in ipairs(ordered) do
        local bag = salvage.containers[itemID]
        lines[#lines + 1] = ("{item:%d}  ·  %d %s"):format(itemID, bag.amount, currencyLink)
        rotating = rotating or bag.rotating
    end
    if #lines == 0 then return end
    local intro = atlas.L("SOURCE_BAG_LOOT_HINT")
    if rotating then intro = intro .. " " .. atlas.L("SOURCE_THE_SELECTION_ROTATES_WEEKLY") end
    table.insert(lines, 1, intro)
    local conditions = table.concat(lines, "\n")

    local faction = UnitFactionGroup and UnitFactionGroup("player")
    for _, merchant in ipairs(salvage.merchants) do
        if faction == merchant.faction or faction ~= "Alliance" and faction ~= "Horde" then
            local vendor = {
                name = english and merchant.englishName or merchant.name,
                place = english and merchant.englishPlace or merchant.place,
                faction = merchant.faction, npc = merchant.npc,
                map = merchant.map, x = merchant.x, y = merchant.y,
                conditions = conditions, priceResolved = true,
            }
            choices[#choices + 1] = { category = "loot", islandSalvage = bags, vendor = vendor, view = mount }
        end
    end
end

-- Player auctions sell the teaching item independently of the original farm route.
function atlas.auctionHouseItem(mount)
    local entry = mount and atlas.auctionHouseMounts and atlas.auctionHouseMounts[mount.id]
    if entry and entry.spell == mount.spell then return entry.item end
end

function atlas.extraBlackMarketSource(mount)
    if not mount or mount.unavailable or mount.availability and mount.availability.state == "blackmarket" then return end
    local listing = (atlas.blackMarketMounts or {})[mount.id]
    if not listing or listing.spell ~= mount.spell or atlas.hasNativeBlackMarketSource(mount) then return end
    return { category = "vendor", compact = true, contextOnly = true, blackMarket = listing, view = {
        id = mount.id, spell = mount.spell, kind = "Чёрный рынок", contextOnly = true, trackingCompatible = false,
        journalSourceRaw = atlas.L("SOURCE_BLACK_MARKET_MOUNT"),
    } }
end

function atlas.extraDirectGrantSource(mount)
    local grant = mount and mount.directSourceGrant
    grant = grant and (grant.alternative or grant.alternate and grant)
    if not grant then return end
    local text = atlas.getLocale() == "enUS" and grant.englishText or grant.text
    if grant.renown then text = atlas.covenantRenownSource(grant.covenant, grant.renown) end
    return { category = "other", compact = true, grant = grant, view = {
        id = mount.id, spell = mount.spell, kind = "Награда за прогресс", journalSourceRaw = text,
        trackingCompatible = false,
    } }
end

local sourceCategoryByKind = {
    ["Босс"] = "loot", ["Рарка"] = "loot", ["Рейд"] = "loot",
    ["Подземелье"] = "loot", ["Добыча"] = "loot", ["Сокровище"] = "loot", ["Исследование"] = "loot",
    ["Взаимодействие"] = "loot",
    ["Квест"] = "quest", ["Достижение"] = "achievement", ["Великий подвиг"] = "achievement",
    ["Торговец"] = "vendor", ["Торговая лавка"] = "vendor", ["Покупка"] = "vendor",
}
local function keystoneChestChoice(mount, place, englishPlace, map, reins)
    local english = atlas.getLocale() ~= "ruRU"
    local location = english and englishPlace or place
    return {
        keystoneChest = true, quantumCourser = reins, tabOverride = reins and "quantumChest" or "keystoneChest",
        routeCaption = (atlas.L("SOURCE_CACHE")) .. location,
        category = "loot", separateSource = true, compact = true,
        view = { id = mount.id, spell = mount.spell, kind = "Добыча", sourceKind = "Сокровище",
            boss = atlas.L("SOURCE_CHALLENGER_S_CACHE"),
            place = location, englishPlace = englishPlace, sourcePlaceKind = "Подземелье", sourceMap = map,
            hasSourcePanels = true, difficultyLocalOnly = true, difficulties = { [8] = true },
            trackingCompatible = not reins, separateReward = reins ~= nil,
            decoratedSource = atlas.L("SOURCE_KEYSTONE_CHEST") },
    }
end

local function addKeystoneChest(mount, choices)
    local info = atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id]
    if not info or info.spell ~= mount.spell or mount.availability or mount.unavailable then return end
    local chest = atlas.challengeLootContainers and atlas.challengeLootContainers[mount.id]
        or info.lootContainer and info.lootContainer.challengeObjectIDs and info.lootContainer
    if not chest then return end

    -- The mount journal lists some keystone chests even outside their season.
    -- Build the same route from its verified loot object when the journal omits it.
    for index = #choices, 1, -1 do
        local choice = choices[index]
        local view = choice.view or mount
        local name = choice.separated and atlas.searchKey(view.boss or "")
        if name == "тайник претендента" or name == "challengers cache" then
            table.remove(choices, index)
        elseif view.sourceKind == "Босс" and not choice.vendor and not choice.contextOnly then
            choice.keystoneBoss = true
        end
    end
    if not atlas.isActiveKeystoneInstance(chest.instanceMap, chest.challengeMapID) then return end
    choices[#choices + 1] = keystoneChestChoice(mount, chest.place or info.place, chest.englishPlace or info.englishPlace, info.map)
end

local function classifySourceChoices(mount, choices)
    addKeystoneChest(mount, choices)
    local reins = atlas.quantumCourser
    if reins and mount.spell and reins.mounts[mount.id] == mount.spell then
        local english = atlas.getLocale() ~= "ruRU"
        local view = {
            id = mount.id, spell = mount.spell, kind = "Добыча", sourceKind = "Босс", sourcePlaceKind = "Подземелье",
            npc = reins.npc, boss = reins.npcName, englishBoss = reins.englishNpcName, displayID = reins.displayID,
            map = reins.map, sourceMap = reins.map, x = reins.x, y = reins.y,
            place = english and reins.englishPlace or reins.place, englishPlace = reins.englishPlace,
            journalInstance = reins.journalInstance, journalEncounter = reins.journalEncounter,
            difficulties = reins.difficulties, difficultyLocalOnly = true, hasSourcePanels = true,
            trackingCompatible = false, separateReward = true,
            decoratedSource = atlas.L("SOURCE_RANDOM_REINS_HINT"),
        }
        choices[#choices + 1] = { view = view, category = "loot", tabOverride = "quantumCourser",
            quantumCourser = reins, waypoints = { view }, separateSource = true, compact = true }
        local chest = reins.keystoneChest
        if atlas.isActiveKeystoneInstance(reins.instanceID, chest.challengeMapID) then
            choices[#choices + 1] = keystoneChestChoice(mount, chest.place, chest.englishPlace, reins.map, reins)
        end
    end
    for _, choice in ipairs(choices) do
        choice.classification = atlas.classifyMountSource(mount, choice)
    end
    return choices
end

-- Calendar routes are composed for the open card. Catalog filters keep using the journal sources.
function atlas.calendarCardChoices(mount, choices, eventSelected)
    local route = atlas.anniversaryRoutes and atlas.anniversaryRoutes[mount.id]
    if not route or route.spell ~= mount.spell then return choices end
    if not eventSelected or not atlas.anniversaryActive() then
        if not route.eventOnly then return choices end
        local holiday = atlas.eventReminderHolidays[1808]
        local name = atlas.getLocale() ~= "ruRU" and holiday.englishName or holiday.name
        local view = { id = mount.id, spell = mount.spell, kind = "Событие", sourceKind = "Событие",
            trackingCompatible = false, noJournalEncounter = true, decoratedSource = name }
        return { { view = view, compact = true, contextOnly = true, calendarOverview = true,
            classification = sourceResult({}, "event") } }
    end
    local target = atlas.planTargetMount(mount.id, "anniversary", mount)
    local result = {}
    local function add(entry)
        local pvp = entry.kind == "pvp"
        local kind = pvp and "PvP" or "Босс"
        local view = { id = mount.id, spell = mount.spell, kind = kind, sourceKind = kind,
            eventSource = entry, npc = entry.npc, boss = entry.boss or entry.name, englishBoss = entry.englishBoss or entry.englishName,
            faction = entry.faction or route.faction,
            sourceMap = entry.map, place = entry.place, englishPlace = entry.englishPlace,
            sourcePlaceKind = pvp and "Поле боя" or "Открытый мир", difficultyLocalOnly = true,
            hasSourcePanels = true, trackingCompatible = false, noJournalEncounter = true }
        local choice = { view = view, category = pvp and "other" or "loot", verifiedDrop = not pvp,
            planTarget = target, planRoute = "anniversary", calendarEntry = entry,
            classification = pvp and sourceResult({}, "pvp") or sourceResult({}, "loot", "Босс", "Boss"),
            waypoints = pvp and {} or { entry } }
        if pvp then
            local currency = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(entry.currency)
            local name = currency and currency.name or atlas.L("CHAT_TIMEWARPED_BADGE")
            local quest = atlas.sourceQuestReference(entry.quest, atlas.questPlaceholder(entry.quest))
            choice.requirementText = ("%s · %s ×%d"):format(quest, name, entry.required)
        end
        result[#result + 1] = choice
    end
    add(route)
    for _, entry in ipairs(route.alternatives or {}) do add(entry) end
    for _, choice in ipairs(choices) do
        if choice.vendor and choice.vendor.holiday == 1808 then
            local offer = {}
            for key, value in pairs(choice) do offer[key] = value end
            offer.planRoute, offer.planTarget = "anniversary", target
            result[#result + 1] = offer
        elseif choice.blackMarket then
            result[#result + 1] = choice
        end
    end
    return result
end
local function tradingPostChoice(mount, offer)
    return {
        category = "vendor", compact = true, tradingPost = offer,
        view = {
            id = mount.id, spell = mount.spell, kind = "Торговая лавка", sourceKind = "Торговая лавка",
            trackingCompatible = false, tradingPost = true,
        },
    }
end
function atlas.mountSourceChoices(mount)
    local L = atlas.L
    local choices, hasVendor, hasDrop = {}, false, false
    local blackMarket = atlas.extraBlackMarketSource(mount)
    if mount.availability then
        local category = mount.unavailable and "unavailable" or sourceCategoryByKind[mount.kind] or "other"
        local primaryOffer = mount.kind == "Торговая лавка" and atlas.tradingPostOffer(mount)
        choices[1] = primaryOffer and not primaryOffer.unknown and tradingPostChoice(mount, primaryOffer)
            or { category = category, compact = true }
        local offer = atlas.extraTradingPostSource(mount)
        if offer then choices[mount.unavailable and 1 or 2] = tradingPostChoice(mount, offer) end
        if blackMarket then choices[#choices + 1] = blackMarket end
        return classifySourceChoices(mount, choices)
    end
    local covenantSource = singleCovenantSourceChoice(mount)
    local covenantChoices = covenantSource and { covenantSource } or atlas.covenantVariantChoices(mount)
    if covenantChoices then
        if blackMarket then covenantChoices[#covenantChoices + 1] = blackMarket end
        return classifySourceChoices(mount, covenantChoices)
    end
    local blocks = atlas.factionSources and atlas.factionSources(mount)
    local factionChoices = blocks and atlas.factionMountSourceChoices(mount, blocks)
    if factionChoices then
        choices = factionChoices
        for _, choice in ipairs(choices) do
            hasVendor = hasVendor or choice.vendor ~= nil
            hasDrop = hasDrop or choice.verifiedDrop == true
        end
    else
        for _, block in ipairs(blocks or { mount }) do
            local vendors = atlas.vendorSources and atlas.vendorSources(block)
            if vendors then
                hasVendor = true
                for _, vendor in ipairs(vendors) do choices[#choices + 1] = { vendor = vendor, view = block } end
            elseif blocks then
                choices[#choices + 1] = { view = block, compact = true }
            else
                for _, group in ipairs(mount.sourceGroups or {}) do
                    choices[#choices + 1] = { view = group, separated = true, scopedPoints = #mount.sourceGroups > 1 }
                end
            end
        end
    end
    atlas.addVerifiedDropSource(mount, choices, hasVendor, hasDrop)
    local reagent = (atlas.vendorReagentSources or {})[mount.id]
    local stages = reagent and (atlas.attemptStages or {})[mount.id]
    if hasVendor and reagent and reagent.spell == mount.spell
        and stages and stages.item and stages.item.item == reagent.item then
        local english = atlas.getLocale() ~= "ruRU"
        local boss = english and reagent.englishBoss or reagent.boss
        local place = english and reagent.englishPlace or reagent.place
        choices[#choices + 1] = {
            separated = true, scopedPoints = true, waypoints = { reagent },
            view = {
                id = mount.id, spell = mount.spell, kind = "Добыча", sourceKind = "Добыча",
                npc = reagent.npc, boss = reagent.boss, englishBoss = reagent.englishBoss,
                sourceMap = reagent.map, place = place, sourcePlaceKind = "Открытый мир",
                noJournalEncounter = true, separateReward = true, hasSourcePanels = true,
                journalSourceRaw = atlas.L("CATALOG_NAMED_DROP", boss, place),
            },
        }
    end
    if #choices == 0 then choices = atlas.achievementRouteChoices(mount) or { {} } end
    local saddle = atlas.extraSaddlePurchase(mount)
    if saddle then choices[#choices + 1] = { vendor = saddle, view = mount } end
    local covenantPurchase = not hasVendor and atlas.extraCovenantPurchase(mount)
    if covenantPurchase then choices[#choices + 1] = { vendor = covenantPurchase, view = mount } end
    atlas.addQuestRewardVendors(mount, choices)
    for _, offer in ipairs((atlas.vendorAlternatives or {})[mount.id] or {}) do
        local holiday = atlas.eventReminderHolidays and atlas.eventReminderHolidays[offer.holiday]
        if offer.spell == mount.spell and holiday then
            local english = atlas.getLocale() ~= "ruRU"
            local name = english and offer.englishName or offer.name
            local existing
            for _, choice in ipairs(choices) do
                local vendor = choice.vendor
                if vendor and (atlas.searchKey(vendor.name) == atlas.searchKey(offer.name)
                    or atlas.searchKey(vendor.name) == atlas.searchKey(offer.englishName)) then
                    local seasonalVendor = {}
                    for key, value in pairs(vendor) do seasonalVendor[key] = value end
                    seasonalVendor.holiday = offer.holiday
                    choice.vendor, existing = seasonalVendor, true
                    break
                end
            end
            if not existing then
                local currency = english and offer.englishCurrencyName or offer.currencyName
                local price = ("%s: %d |Hcurrency:%d|h[%s]|h"):format(L("SOURCE_COST"), offer.amount, offer.currency, currency)
                local conditions = price .. "\n" .. L("SOURCE_EVENT") .. ": " .. (english and holiday.englishName or holiday.name)
                choices[#choices + 1] = {
                    vendor = { name = name, place = english and offer.englishPlace or offer.place,
                        conditions = conditions, holiday = offer.holiday, npc = offer.npc,
                        map = offer.map, x = offer.x, y = offer.y },
                    view = mount,
                }
            end
        end
    end
    local hasQuest, hasAchievement
    local chain = atlas.questAcquisitionChain(mount)
    for _, choice in ipairs(choices) do
        local view = choice.view or mount
        choice.category = choice.vendor and "vendor" or view == mount and mount.locations and mount.npcs and "loot"
            or sourceCategoryByKind[view.sourceKind or view.kind] or "other"
        hasQuest = hasQuest or choice.category == "quest"
        hasAchievement = hasAchievement or choice.category == "achievement"
        choice.questChain, choice.chainGrant = atlas.questChainForSource(mount, choice)
    end
    local questText
    if not hasQuest and mount.hasQuest then
        local questLabels = {
            ["Квест"] = true, ["Задание"] = true, ["Локальное задание"] = true, ["Задание гарнизона"] = true,
            ["Quest"] = true, ["World Quest"] = true, ["Garrison Mission"] = true,
        }
        local lines = {}
        for line in atlas.decorateSource(mount):gmatch("[^\n]+") do
            local label = atlas.sourceHeading(line:match("^%s*([^:]+):"))
            if label and questLabels[label] then lines[#lines + 1] = line end
        end
        if #lines > 0 then questText = table.concat(lines, "\n") end
    end
    if not chain and not hasQuest and (questText or mount.quest) then
        local questChoice = {
            category = "quest", compact = true, contextOnly = true, questStep = true,
            view = {
                id = mount.id, spell = mount.spell, sourceKind = "Квест", kind = "Квест",
                journalSourceRaw = questText or "Квест: " .. mount.quest,
                decoratedSource = questText, contextOnly = true, trackingCompatible = false,
            },
        }
        if not atlas.classifyMountSource(mount, questChoice).requirement then
            choices[#choices + 1] = questChoice
        else
            local text = questText or L("UI_QUEST") .. ": " .. L(atlas.labelKey(mount.quest))
            for _, routeChoice in ipairs(choices) do
                if not routeChoice.vendor and not routeChoice.verifiedDrop then
                    routeChoice.requirementText = text
                end
            end
        end
    end
    for _, step in ipairs(mount.achievementSteps or {}) do
        -- Merchant-owned steps are still in the exact conditions of that vendor.
        if not step.purchase and not hasAchievement then
            choices[#choices + 1] = {
                category = "achievement", compact = true, separateSource = true,
                view = {
                    id = mount.id, spell = mount.spell, sourceKind = "Достижение", kind = "Достижение",
                    faction = step.faction, journalSourceRaw = step.text,
                    separateReward = true, trackingCompatible = false,
                },
            }
        end
    end
    local offer = atlas.extraTradingPostSource(mount)
    if offer then
        if #choices == 1 and atlas.classifyMountSource(mount, choices[1]).unconfirmedPromotion then
            choices[1] = tradingPostChoice(mount, offer)
        else
            choices[#choices + 1] = tradingPostChoice(mount, offer)
        end
    end
    local grant = atlas.extraDirectGrantSource(mount)
    if grant then table.insert(choices, 1, grant) end
    local questReward = not hasQuest and atlas.extraQuestRewardSource(mount)
    if questReward then choices[#choices + 1] = questReward end
    if mount.kind == "Торговая лавка" and #choices == 1 and not choices[1].vendor then
        offer = atlas.tradingPostOffer(mount)
        if offer and not offer.unknown then choices[1] = tradingPostChoice(mount, offer) end
    end
    if blackMarket then choices[#choices + 1] = blackMarket end
    atlas.addIslandSalvageSource(mount, choices)
    -- Like the Black Market, a separate shop listing is a purchase filter
    -- and a badge on the original source, with no vendor or attempt tracking.
    local shop = atlas.editionShopOffers and atlas.editionShopOffers[mount.id]
    if shop and shop.standalone and shop.spell == mount.spell and not mount.unavailable
        and (mount.sourceKind or mount.kind) == "Акция" and not barePromotion(mount) then
        choices[#choices + 1] = { category = "vendor", compact = true, contextOnly = true, editionShop = shop, view = {
            id = mount.id, spell = mount.spell, kind = "Магазин", contextOnly = true, trackingCompatible = false,
            journalSourceRaw = atlas.standaloneShopSource[atlas.getLocale() == "enUS" and 2 or 1],
        } }
    end
    return classifySourceChoices(mount, choices)
end

function atlas.unavailableRoute(route)
    return route.state == "historical" or route.state == "unavailable" or route.stock == "outOfRotation"
end

local function allRoutesUnavailable(mount)
    -- Only these sources can carry a closed status. Avoid building every card
    -- just to filter the catalog, and keep independently tradable mounts.
    if not (mount.unavailable or mount.sourceReview and mount.sourceReview.promotionEnded
        or mount.kind == "Торговая лавка" or mount.sourceKind == "Торговая лавка") then return false end
    if atlas.auctionHouseItem(mount) then return false end
    -- A bag check cannot rule out retired currency in a bank or on another character.
    local archive = atlas.legacyPurchaseArchives and atlas.legacyPurchaseArchives[mount.id]
    if archive and archive.spell == mount.spell then return false end
    local closed = false
    for _, choice in ipairs(atlas.mountSourceChoices(mount)) do
        local route = choice.classification
        if not route.requirement then
            if not atlas.unavailableRoute(route) then return false end
            closed = true
        end
    end
    return closed
end

function atlas.hiddenUnavailableMounts(collection)
    local hidden = { count = 0 }
    for _, mount in ipairs(atlas.mounts) do
        if collection.byID[mount.id] == false and allRoutesUnavailable(mount) then
            hidden[mount.id] = true
            hidden.count = hidden.count + 1
        end
    end
    return hidden
end

-- Only source keys are needed by the filter. Leave card tabs, waypoints and prices to the selected card.
function atlas.catalogSourceCategories(mount)
    local available = {}
    for _, choice in ipairs(atlas.mountSourceChoices(mount)) do
        local key = choice.classification.key
        if key then available[key] = true end
    end
    return available
end

function atlas.indexSourceCategories(cache, cursor, budget)
    local deadline = debugprofilestop and debugprofilestop() + budget
    local last = math.min(#atlas.mounts, cursor + 23)
    for i = cursor, last do
        local mount = atlas.mounts[i]
        if not cache[mount] then cache[mount] = atlas.catalogSourceCategories(mount) end
        cursor = i + 1
        if deadline and debugprofilestop() >= deadline then break end
    end
    if cursor <= #atlas.mounts then return cursor end
end

do
    local events = CreateFrame("Frame")
    for _, event in ipairs({ "PERKS_PROGRAM_OPEN", "PERKS_PROGRAM_DATA_REFRESH",
        "PERKS_PROGRAM_DATA_SPECIFIC_ITEM_REFRESH", "PERKS_PROGRAM_SET_FROZEN_ITEM",
        "PERKS_PROGRAM_PURCHASE_SUCCESS", "PERKS_PROGRAM_REFUND_SUCCESS", "PERKS_ACTIVITIES_UPDATED" }) do
        events:RegisterEvent(event)
    end
    events:RegisterEvent("ITEM_DATA_LOAD_RESULT")
    events:SetScript("OnEvent", function(_, event, id, success)
        if event == "ITEM_DATA_LOAD_RESULT" and (not perksCache or not perksNumber(id)
            or not perksCache.pendingItems[id] or (issecretvalue and issecretvalue(success)) or not success) then return end
        invalidatePerks()
    end)
end

-- Navigation enriches known sources without changing drop/quest classification
-- or supplying NPCs to the attempt tracker.
function atlas.sourceNavigationAllowed(mount, npc)
    if npc then
        for _, point in ipairs(mount.locations or {}) do
            if point.npc == npc and point.navigation == false then return false end
        end
    end
    return true
end

function atlas.sourcePointCondition(point)
    if not point then return end
    local english = point.englishCondition
    if atlas.getLocale() == "enUS" and type(english) == "string" and english ~= "" then return english end
    if type(point.condition) == "string" and point.condition ~= "" then return atlas.L(atlas.labelKey(point.condition)) end
end

local sourceFactions = {
    Alliance = "Alliance", Horde = "Horde", ["Альянс"] = "Alliance", ["Орда"] = "Horde",
}

function atlas.sourcePointFaction(point)
    if not point then return end
    local explicit = sourceFactions[atlas.sourceHeading(point.faction)]
    if explicit then return explicit end
    local faction
    if type(point.condition) == "string" then
        for line in (point.condition .. "\n"):gmatch("(.-)\n") do
            local side = sourceFactions[atlas.sourceHeading(line:match("^%s*(.-)%s*$"))]
            if faction and side and side ~= faction then return end
            faction = side or faction
        end
    end
    return faction or (atlas.npcSourceFactions and atlas.npcSourceFactions[point.npc])
end

-- Recognize the vendor by the NPC at each location, independently of journal order.
local abundanceVendors = { [2437] = 241928, [2413] = 248658, [2405] = 257632, [2395] = 257633 }
local function vendorWindowKey(points)
    if not points then return end
    if #points == 2 then
        local val, naigtal = points[1], points[2]
        if val.map == 2600 then val, naigtal = naigtal, val end
        if val.map == 2599 and val.npc == 266234 and naigtal.map == 2600 and naigtal.npc == 265559 then
            return "showdown"
        end
    elseif #points == 4 and points[1].npc then
        local dreamsurge = points[1].npc == 210608
        for _, point in ipairs(points) do
            if dreamsurge then
                if point.npc ~= 210608 then return end
            elseif not point.npc or abundanceVendors[point.map] ~= point.npc then return end
        end
        return dreamsurge and "dreamsurge" or "abundance"
    end
end

function atlas.zoneRotationInfo(key, hover)
    if key == "dreamsurge" or key == "grandHunt" or key == "primalStorm" then
        return atlas.dragonRotationInfo(key, hover)
    elseif key == "abundance" or key == "ritualSite" or key == "sirenIsle" or key == "voidAssault" then
        return atlas.midnightRotationInfo(key)
    elseif key == "spiralIsle" or key == "atalWatch" then
        return atlas.islandRotationInfo(key)
    end
end

-- A zero page opens a tab or a set of waypoints. Keep explicit choices on redraw.
function atlas.sourcePageIndex(pages, current)
    if current and current > 0 then return current end
    if #pages < 2 then return 1 end
    local rotation = vendorWindowKey(pages)
    if rotation then
        local active
        if rotation == "showdown" then
            active = atlas.showdownRotation()
        else
            local zones = atlas.zoneRotationInfo(rotation)
            active = zones and #zones == 1 and zones[1].map
        end
        if active then
            for index, page in ipairs(pages) do
                if page.map == active then return index end
            end
        end
        return 1
    end
    local faction = playerQuestFaction()
    if pages[1].vendor then return atlas.preferredVendorPage(pages, faction) end
    if not faction then return 1 end
    for index, page in ipairs(pages) do
        local side = atlas.sourcePointFaction(page.view or page)
        if side == faction then return index end
        if index == 1 and not side then break end
    end
    return 1
end

local function samePointValue(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for key, value in pairs(a) do if not samePointValue(value, b[key]) then return false end end
    for key in pairs(b) do if a[key] == nil then return false end end
    return true
end
local function contextValue(key, value, zoneMatch, faction)
    if key == "x" or key == "y" or key == "npc" or key == "map"
        or key == "boss" or key == "place" or key == "englishBoss" or key == "englishPlace" then return end
    -- A citation identifies the data provider, not a separate game source.
    if key == "source" and type(value) == "string" and value:match("^https?://") then return end
    -- A sighting locates the same NPC, and a faction label can repeat its fixed eligibility.
    if zoneMatch and key == "kind" and value == "sighting" then return end
    if faction and (key == "faction" or key == "condition" or key == "englishCondition")
        and sourceFactions[atlas.sourceHeading(value)] == faction then return end
    return value
end
local function samePointSource(a, b, zoneMatch, inheritCondition)
    if a.map ~= b.map or a.npc ~= b.npc then return false end
    if not a.npc and atlas.searchKey(a.boss or "") ~= atlas.searchKey(b.boss or "") then return false end
    zoneMatch = zoneMatch and a.npc ~= nil
    local faction = zoneMatch and atlas.npcSourceFactions and atlas.npcSourceFactions[a.npc]
    for key, value in pairs(a) do
        if not samePointValue(contextValue(key, value, zoneMatch, faction), contextValue(key, b[key], zoneMatch, faction)) then
            return false
        end
    end
    for key, value in pairs(b) do
        local inherited = inheritCondition and (key == "condition" or key == "englishCondition")
        if not inherited and a[key] == nil and contextValue(key, value, zoneMatch, faction) ~= nil then return false end
    end
    return true
end
-- Keep an actual reported position. Neighbouring observations of the same NPC
-- can cover one small area; authored spawn sites retain their original precision.
local function nearbyWaypoint(a, b)
    local sightings = a.npc and a.npc == b.npc and a.kind == "sighting" and b.kind == "sighting"
    local tolerance = (sightings and .01 or .001) + 1e-12
    return math.abs(a.x - b.x) <= tolerance and math.abs(a.y - b.y) <= tolerance
end

function atlas.compactSourceWaypoints(points)
    if #points < 2 then return points end
    local kept, byLocation = {}, {}
    for _, point in ipairs(points) do
        local duplicate = false
        if atlas.hasSourceCoordinates(point) then
            local target = point.npc or point.quest or point.item
            -- Unidentified objects sharing a map may be distinct spawn points.
            local key = target and (point.map .. ":" .. tostring(target))
                or ("%d:%.17g:%.17g"):format(point.map, point.x, point.y)
            local nearby = byLocation[key]
            if not nearby then nearby = {}; byLocation[key] = nearby end
            for _, known in ipairs(nearby) do
                if nearbyWaypoint(point, known) and samePointSource(point, known) then
                    duplicate = true
                    break
                end
            end
            if not duplicate then nearby[#nearby + 1] = point end
        end
        if not duplicate then kept[#kept + 1] = point end
    end
    return kept
end

function atlas.mountLocations(mount, guid, navigationOnly)
    if mount.unavailable or mount.availability then return {} end
    local points, byX, locatedByMap, missing = {}, {}, {}, {}
    local extra = atlas.navigationPoints and atlas.navigationPoints[mount.id] or {}
    local identities, allowed = {}, {}
    for _, npc in ipairs(mount.npcs or {}) do allowed[npc] = true end
    local function identity(point)
        return tostring(point.map or "") .. ":" .. (atlas.searchKey and atlas.searchKey(point.boss or "") or point.boss or "")
    end
    for _, known in ipairs(extra) do
        if known.map and known.boss and allowed[known.npc] then
            local key = identity(known)
            if identities[key] == nil then identities[key] = known.npc
            elseif identities[key] ~= known.npc then identities[key] = false end
        end
    end
    local function resolve(point)
        if type(point) ~= "table" then return end
        -- Resolve an omitted ID only from one verified NPC with the exact
        -- source name and map. Nearby coordinates never establish identity.
        if not point.npc and identities[identity(point)] then
            local copy = {}
            for key, value in pairs(point) do copy[key] = value end
            copy.npc = identities[identity(point)]
            point = copy
        end
        return point
    end
    local function add(point, reconcile)
        point = resolve(point)
        if not point then return end
        if navigationOnly and (point.navigation == false or not atlas.sourceNavigationAllowed(mount, point.npc)) then return end
        if guid and atlas.sourceAvailableToCharacter(point.npc, guid) ~= true then return end
        local x, y = point.x, point.y
        if x == nil then x = missing end
        if y == nil then y = missing end
        local exact
        if x == x and y == y then
            local byY = byX[x]
            if not byY then byY = {}; byX[x] = byY end
            exact = byY[y]
            if not exact then exact = {}; byY[y] = exact end
            for _, known in ipairs(exact) do
                if samePointSource(point, known) then return end
            end
        end
        if point.npc and atlas.hasSourceCoordinates(point) then
            local aliases = reconcile and atlas.sourceWaypointAliases and atlas.sourceWaypointAliases[point.map]
            local alias = aliases and aliases[point.npc]
            for _, known in ipairs(locatedByMap[point.map] or {}) do
                local reviewed = alias and known.x == alias.x and known.y == alias.y
                    and point.x == alias.alternateX and point.y == alias.alternateY
                if (nearbyWaypoint(point, known) or reviewed)
                    and samePointSource(point, known, false, reviewed and alias.inheritCondition) then return end
            end
        end
        points[#points + 1] = point
        if exact then exact[#exact + 1] = point end
        if point.navigation ~= false and atlas.hasSourceCoordinates(point) then
            local located = locatedByMap[point.map]
            if not located then located = {}; locatedByMap[point.map] = located end
            located[#located + 1] = point
        end
    end
    for _, point in ipairs(mount.locations or {}) do add(point) end
    for _, point in ipairs(extra) do add(point, true) end

    -- Compare both feeds after validating the waypoints for the active character and view.
    local kept, entrances = 0, 0
    for _, point in ipairs(points) do
        local replaced = false
        if not atlas.hasSourceCoordinates(point) then
            for _, known in ipairs(locatedByMap[point.map] or {}) do
                if samePointSource(point, known, true) then replaced = true; break end
            end
        end
        if not replaced then
            kept = kept + 1
            local position = kept
            if point.kind == "caveEntrance" then
                entrances = entrances + 1
                position = entrances
                for index = kept, position + 1, -1 do points[index] = points[index - 1] end
            end
            points[position] = point
        end
    end
    for index = #points, kept + 1, -1 do points[index] = nil end
    return points
end

-- Resolve only on verified maps and their floor groups. Never change the
-- journal's selected tier or instance to discover a destination.
local function sourceMaps(mount)
    local info = atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id]
    local sourceMap = mount.sourceMap or (not mount.difficultyLocalOnly and info and info.map)
    local maps, seenMaps = {}, {}
    local function add(map)
        if type(map) == "number" and not seenMaps[map] then seenMaps[map] = true; maps[#maps + 1] = map end
    end
    add(sourceMap)
    for _, map in ipairs(mount.sourceMaps or (not mount.difficultyLocalOnly and info and info.maps) or {}) do add(map) end
    local initial = #maps
    for i = 1, initial do
        local group = C_Map and C_Map.GetMapGroupID and C_Map.GetMapGroupID(maps[i])
        if group and C_Map.GetMapGroupMembersInfo then
            for _, member in ipairs(C_Map.GetMapGroupMembersInfo(group) or {}) do
                add(member.mapID)
            end
        end
    end
    return maps
end

local function sourceDifficulty(mount)
    local info = atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id]
    local difficulties = mount.difficulties or (not mount.difficultyLocalOnly and info and info.difficulties) or {}
    for id, enabled in pairs(difficulties) do
        if enabled and (not mount.journalDifficulty or id < mount.journalDifficulty) then mount.journalDifficulty = id end
    end
end

function atlas.resolveSourceInstance(mount)
    local kind = mount.sourcePlaceKind or mount.kind
    if mount.journalInstance or (kind ~= "Рейд" and kind ~= "Подземелье")
        or not EJ_GetInstanceInfo then return end
    local encounters = C_EncounterJournal and C_EncounterJournal.GetEncountersOnMap
    local function matches(id)
        if not id or id == 0 then return end
        local name, _, _, _, _, _, _, _, _, _, _, isRaid = EJ_GetInstanceInfo(id)
        return name and (isRaid == true) == (kind == "Рейд")
    end
    local instance
    for _, map in ipairs(sourceMaps(mount)) do
        local direct = EJ_GetInstanceForMap and EJ_GetInstanceForMap(map)
        if matches(direct) then
            if instance and instance ~= direct then return end
            instance = direct
        elseif encounters and EJ_GetEncounterInfo then
            for _, entry in ipairs(encounters(map) or {}) do
                local _, _, _, _, _, id = EJ_GetEncounterInfo(entry.encounterID)
                if matches(id) then
                    if instance and instance ~= id then return end
                    instance = id
                end
            end
        end
    end
    if instance then mount.journalInstance = instance; sourceDifficulty(mount) end
end

local encounterTargetAliases = {
    -- The curated mount routes use these Russian titles in every client locale.
    [542] = { "Анзу" },
    [1553] = { "Ловчий Аттумен" },
    [1576] = { "Кель’тас Солнечный Скиталец" },
    -- Glacial Tidestorm's mount journal source omits the title used in the raid journal.
    -- https://wago.tools/db2/JournalEncounterCreature/csv?filter[JournalEncounterID]=2343
    [2343] = { "Джайна Праудмур", "Jaina Proudmoore" },
    -- Vengeance's mount source includes Sylvanas's title.
    -- https://wago.tools/db2/JournalEncounter/csv?filter[ID]=2441
    [2441] = { "Леди Сильвана Ветрокрылая", "Lady Sylvanas Windrunner" },
    -- Anu'relos lists the abbreviated name for Fyrakk the Blazing.
    -- https://wago.tools/db2/JournalEncounter/csv?filter[ID]=2519
    [2519] = { "Фиракк", "Fyrakk" },
}

local function sourceTargetKey(name)
    if not (issecretvalue and issecretvalue(name)) and type(name) == "string" then
        local key = atlas.searchKey(name)
        if key ~= "" then return key end
    end
end

local function sourceTargetNames(view)
    local wanted = {}
    local function add(name)
        local key = sourceTargetKey(name)
        if key then wanted[key] = true end
        return key
    end
    if add(view.boss) and atlas.sourceName then add(atlas.sourceName(view.boss, "enUS", "target")) end
    add(view.englishBoss)
    return wanted
end

local function matchesEncounterTarget(id, name, wanted)
    local key = sourceTargetKey(name)
    if not key then return end
    if wanted[key] then return true end
    for _, alias in ipairs(encounterTargetAliases[id] or {}) do
        if wanted[atlas.searchKey(alias)] then return true end
    end
end

function atlas.bossTargetLabel(view, fallback)
    local container = view and view.lootContainer
    local encounter = view and view.journalEncounter or container and container.journalEncounter
    if encounter and EJ_GetEncounterInfo then
        local name, _, _, _, link = EJ_GetEncounterInfo(encounter)
        -- An encounter may be resolved through an individual member of a council.
        if matchesEncounterTarget(encounter, name, sourceTargetNames(view)) then return name, link end
    end
    return fallback
end

local function matchesReviewedBossRoute(view, route, wanted)
    if route.map and route.map ~= view.sourceMap or not sourceTargetKey(view.place) then return end
    local place = sourceTargetKey(atlas.sourceDifficultySuffix(view.place) or view.place)
    if place ~= sourceTargetKey(route.place) and place ~= sourceTargetKey(route.englishPlace) then return end
    return wanted[sourceTargetKey(route.boss)] or wanted[sourceTargetKey(route.englishBoss)]
end

local function positiveIntegerID(id)
    return perksNumber(id) and id > 0 and id % 1 == 0
end

local function matchesSourceEncounter(id, name, wanted)
    if matchesEncounterTarget(id, name, wanted) then return true end
    if not EJ_GetCreatureInfo then return end
    -- A mount can name an individual creature in a council encounter, such as Shatug.
    for index = 1, 9 do -- Blizzard EncounterJournal's creature limit.
        local creature, creatureName = EJ_GetCreatureInfo(index, id)
        if not positiveIntegerID(creature) then break end
        if wanted[sourceTargetKey(creatureName)] then return true end
    end
end

function atlas.resolveSourceEncounter(mount)
    if mount.journalEncounter or not mount.hasSourcePanels or mount.sourceKind ~= "Босс" then return end
    local info = not mount.difficultyLocalOnly and atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id]
    local wanted = sourceTargetNames(mount)
    if not next(wanted) then return end
    if info and info.noJournalEncounter and matchesReviewedBossRoute(mount, info, wanted) then return end
    local encounter, instance
    local seen = {}
    local function consider(id, name, instanceID)
        if not positiveIntegerID(id) or not positiveIntegerID(instanceID) or seen[id] then return end
        seen[id] = true
        if matchesSourceEncounter(id, name, wanted) then
            if encounter then return true end
            encounter, instance = id, instanceID
        end
    end
    local mapEncounters = C_EncounterJournal and C_EncounterJournal.GetEncountersOnMap
    if mapEncounters and EJ_GetEncounterInfo then
        for _, map in ipairs(sourceMaps(mount)) do
            for _, entry in ipairs(mapEncounters(map) or {}) do
                local id = entry.encounterID
                if positiveIntegerID(id) and not seen[id] then
                    local name, _, _, _, _, instanceID = EJ_GetEncounterInfo(id)
                    if consider(id, name, instanceID) then return end
                end
            end
        end
    end
    if not encounter and EJ_GetEncounterInfoByIndex then
        if not mount.journalInstance then atlas.resolveSourceInstance(mount) end
        local instanceID = mount.journalInstance
        if positiveIntegerID(instanceID) then
            -- The instance can have several independent UiMap groups with their own pins.
            local index = 1
            while true do
                local name, _, id, _, _, owner = EJ_GetEncounterInfoByIndex(index, instanceID)
                if not positiveIntegerID(id) then break end
                if positiveIntegerID(owner) and owner == instanceID and consider(id, name, owner) then return end
                index = index + 1
            end
        end
    end
    if not encounter then return end -- Retry later if client data was not ready.
    mount.journalEncounter, mount.journalInstance = encounter, instance
    sourceDifficulty(mount)
end

local encounterPortraits = {}
-- Fleshwing's Retail portrait renders blank. Use the face from creature display 101525.
local sourceNpcPortraitFiles = {
    [180042] = "Interface\\AddOns\\PawAtlas\\Media\\Illustrations\\Fleshwing.tga",
}
local portraitUnits = { "npc", "target", "focus", "mouseover" }
local function visiblePortraitUnit(npc)
    if not SetPortraitTexture or not UnitGUID then return end
    for _, unit in ipairs(portraitUnits) do
        local guid = UnitGUID(unit)
        if not (issecretvalue and issecretvalue(guid)) and type(guid) == "string" then
            local kind, id = guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
            if (kind == "Creature" or kind == "Vehicle") and tonumber(id) == npc then return unit, guid end
        end
    end
end

local function encounterPortraitFile(icon)
    if issecretvalue and issecretvalue(icon) then return end
    if positiveIntegerID(icon) then
        -- Blizzard's default encounter icon and item question mark.
        if icon ~= 521744 and icon ~= 134400 then return icon end
    elseif type(icon) == "string" and icon ~= "" then
        local asset = icon:lower()
        if not asset:find("ui-ej-boss-default", 1, true) and not asset:find("inv_misc_questionmark", 1, true) then return icon end
    end
end

local function encounterCreatures(id)
    if not positiveIntegerID(id) or not EJ_GetCreatureInfo then return end
    if encounterPortraits[id] then return encounterPortraits[id] end
    local entries, complete = {}, true
    for index = 1, 9 do
        -- The first result identifies a JournalEncounterCreature row.
        local creature, name, _, display, icon = EJ_GetCreatureInfo(index, id)
        if not positiveIntegerID(creature) then
            if (issecretvalue and issecretvalue(creature)) or creature ~= nil then complete = false end
            break
        end
        icon = encounterPortraitFile(icon)
        name = sourceTargetKey(name)
        display = positiveIntegerID(display) and display or nil
        if not name or not (display or icon) then complete = false end
        entries[#entries + 1] = { name = name, display = display, icon = icon }
    end
    if #entries > 0 then
        if complete then encounterPortraits[id] = entries end
        return entries
    end
end

local function sourceNpc(subject)
    local npc = subject.npc
    if not positiveIntegerID(npc) and subject.npcs and #subject.npcs == 1 then npc = subject.npcs[1] end
    if positiveIntegerID(npc) then return npc end
end

local function reviewedSourceNpc(mount, view, forPortrait)
    if not mount or mount.unavailable or not primaryAcquisitionSource(mount, nil, view) then return end
    local route = mount.sourceOverride or (atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id])
    if not route then return end
    if view.sourceKind ~= "Босс" and not (forPortrait and view.sourceKind == "Добыча" and route.sourceKind == view.sourceKind) then return end
    local faction = route.npcByFaction and atlas.characterFaction and atlas.characterFaction()
    local variant = faction and route.npcByFaction[faction]
    local npc = sourceNpc(route) or variant and (not view.sourceMap or view.sourceMap == variant.map) and sourceNpc(variant)
    if npc and matchesReviewedBossRoute(view, route, sourceTargetNames(view)) then return npc end
end

function atlas.sourceCreatureID(mount, view, point)
    if point then return sourceNpc(point) end
    if not view then return end
    local npc = sourceNpc(view) or reviewedSourceNpc(mount, view) or (view.sourceRequirements and sourceNpc(view.sourceRequirements))
    if npc then return npc end
    if not mount or not (atlas.worldBossLocks and atlas.worldBossLocks[mount.id])
        or not primaryAcquisitionSource(mount, nil, view) or view.sourcePlaceKind ~= "Открытый мир" then return end
    local info = atlas.dropSourceInfo[mount.id]
    if not info or not info.map or info.map ~= view.sourceMap then return end
    local stats = atlas.killStatistics[mount.id]
    local sources = stats and #stats == 1 and atlas.killStatisticSources[stats[1]]
    if sources and #sources == 1 then return sourceNpc(sources[1]) end
    local stages = atlas.attemptStages[mount.id]
    return stages and stages.reward and sourceNpc(stages.reward)
end

function atlas.sourceWindowKey(mount, choice, view, point)
    if not mount or not choice or choice.contextOnly or choice.blackMarket or choice.tradingPost then return end
    local window = atlas.sourceWindows and atlas.sourceWindows[mount.id]
    local rift = atlas.timeRiftSources and atlas.timeRiftSources[mount.id]
    local front = atlas.warfrontLoot and atlas.warfrontLoot[mount.id]
    local vendorKey = choice.vendor and vendorWindowKey(choice.vendor.waypoints)
    if not (window or rift or front or vendorKey) then return end
    view = view or choice.view or mount
    local route = choice.classification or atlas.classifyMountSource(mount, choice)
    if route.state ~= "current" or route.requirement then return end
    if vendorKey then return route.key == "purchase" and vendorKey or nil end
    if front or window and window.route then
        if choice.separateSource or choice.verifiedDrop or choice.calendarEntry
            or not primaryAcquisitionSource(mount, choice, view) then return end
        if front then
            local source = atlas.mountByID(mount.id)
            if source and source.spell == mount.spell and route.key == "loot" and not choice.vendor then return "warfront" end
        elseif window.spell == mount.spell and route.key == window.route then
            if choice.vendor then
                local points = choice.vendor.waypoints
                local npc = choice.vendor.npc or (points and points[1] and points[1].npc)
                if not window.vendor or window.vendor ~= npc then return end
            elseif window.vendor then return end
            return window.key
        end
        return
    end
    if choice.vendor then return end
    if rift then
        local vendor = atlas.journalVendorRoutes[mount.id]
        if vendor and vendor[1] == mount.spell and route.key == "loot" and choice.verifiedDrop then
            return "timeRift"
        end
        return
    end
    if window.spell ~= mount.spell or (route.key ~= "loot" and route.key ~= "event") then return end
    local map = point and point.map or view.sourceMap
    if map and map ~= window.map then return end
    if not window.npc then
        if primaryAcquisitionSource(mount, choice, view) then return window.key end
        return
    end
    local npc = atlas.sourceCreatureID(mount, view, point)
    if point and not npc and (point.npc or point.npcs) then return end
    npc = npc or atlas.sourceCreatureID(mount, view)
    if npc == window.npc or not npc and not window.reagent and primaryAcquisitionSource(mount, choice, view) then
        return window.key
    end
end

function atlas.journalRespawnSource(mount, view, point)
    if not mount or not view or point or mount.unavailable or mount.availability or mount.journalSourceOverride
        or (mount.kind ~= "Добыча" and mount.kind ~= "Рарка") or not primaryAcquisitionSource(mount, nil, view)
        or view.journalInstance or view.journalEncounter or view.isRaid or view.difficulties then return end
    local route = atlas.journalRespawnSources and atlas.journalRespawnSources[mount.id]
    if not route or route.spell ~= mount.spell or not mount.journalSourceRaw
        or view.sourceMap and view.sourceMap ~= route.map then return end

    local source = atlas.normalizeSource(mount.journalSourceRaw):match("^%s*(.-)%s*$")
    local label, target, rest = source:match("^([^:\n]+): ([^\n]+)(.*)$")
    if label ~= "Источник" and label ~= "Добыча" and label ~= "Drop" and label ~= "Source" then return end
    local boss, englishBoss = sourceTargetKey(route.boss), sourceTargetKey(route.englishBoss)
    target = sourceTargetKey(target)
    if not target or (target ~= boss and target ~= englishBoss) then return end
    local viewTargets = sourceTargetNames(view)
    if not viewTargets[boss] and not viewTargets[englishBoss] then return end

    if route.map then
        local place = sourceTargetKey(rest:match("^\nМесто: ([^\n]+)$"))
        local area = atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id]
        -- Some native entries only name the creature. Require the reviewed outdoor
        -- map, NPC and localized panel before using the missing zone.
        if rest == "" and area and area.placeKind == "Открытый мир" and area.map == route.map
            and area.npc == route.npc and matchesReviewedBossRoute(view, area, viewTargets) then return route end
        if not place or not area or (place ~= sourceTargetKey(area.place) and place ~= sourceTargetKey(area.englishPlace))
            or sourceTargetKey(view.place) ~= place then return end
    elseif rest ~= "" or sourceTargetKey(view.place) then
        return
    end
    return route
end

local function encounterSourcePortrait(view, subject, point, npc)
    local id = view.journalEncounter
    local entries = encounterCreatures(id)
    if not entries then return end
    local wanted = sourceTargetNames(subject)
    local matchesTitle
    if not point and EJ_GetEncounterInfo then
        local title = EJ_GetEncounterInfo(id)
        matchesTitle = matchesEncounterTarget(id, title, wanted)
        if matchesTitle then wanted[sourceTargetKey(title)] = true end
    end
    local selected
    for _, entry in ipairs(entries) do
        if wanted[entry.name] then
            if selected and (selected.display ~= entry.display or selected.icon ~= entry.icon) then return end
            selected = entry
        end
    end
    if not selected and not point then
        -- Blizzard uses the first creature as the icon for an encounter heading.
        if matchesTitle or #entries == 1 and not next(wanted) and not npc then selected = entries[1] end
    end
    return selected
end

function atlas.sourcePortrait(mount, view, point)
    if not view then return end
    local subject = point or view
    local npc = positiveIntegerID(subject.portraitNpc) and subject.portraitNpc or sourceNpc(subject)
    if not npc and not point then
        npc = view.sourceRequirements and sourceNpc(view.sourceRequirements) or reviewedSourceNpc(mount, view, true)
    end
    -- The Darkshore creature joins the player as this mount.
    -- https://www.wowhead.com/npc=148790/frightened-kodo
    local kodo = mount and mount.id == 1201 and mount.spell == 288499 and primaryAcquisitionSource(mount, nil, view)
        and (npc == 148790 or not point and not npc)
    local display
    if npc or kodo then
        npc = npc or 148790
        if sourceNpcPortraitFiles[npc] then return sourceNpcPortraitFiles[npc] end
        local unit, guid = visiblePortraitUnit(npc)
        if unit then return nil, nil, nil, unit, guid end
        local known = atlas.sourceNpcDisplayIDs and atlas.sourceNpcDisplayIDs[npc]
        if positiveIntegerID(known) and SetPortraitTextureFromCreatureDisplayID then display = known end
        if kodo and not display then return mount.icon end
    end
    local selected
    if not point or not npc or npc == sourceNpc(view) then
        selected = encounterSourcePortrait(view, subject, point, npc)
    end
    if selected and selected.icon then return selected.icon, selected.display, 2 end
    if display then return nil, display end
    if selected and selected.display and SetPortraitTextureFromCreatureDisplayID then return nil, selected.display end
    return nil, nil, nil, nil, nil, npc
end

function atlas.openPlace(mount)
    if mount.unavailable then return atlas.L("SOURCE_NO_LONGER_OBTAINABLE") end
    if not mount.journalInstance then return end
    if InCombatLockdown() then return atlas.L("SOURCE_GUIDE_AFTER_COMBAT") end
    if not EncounterJournal_OpenJournal then C_AddOns.LoadAddOn("Blizzard_EncounterJournal") end
    if not EncounterJournal_OpenJournal then return atlas.L("SOURCE_GUIDE_UNAVAILABLE") end
    EncounterJournal_OpenJournal(mount.journalDifficulty or next(mount.difficulties or {}), mount.journalInstance)
    MountAtlasWindow:Hide()
end

local classNames = {
    [1] = { "Воин", "Warrior", "WARRIOR" }, [2] = { "Паладин", "Paladin", "PALADIN" },
    [3] = { "Охотник", "Hunter", "HUNTER" }, [4] = { "Разбойник", "Rogue", "ROGUE" },
    [5] = { "Жрец", "Priest", "PRIEST" }, [6] = { "Рыцарь смерти", "Death Knight", "DEATHKNIGHT" },
    [7] = { "Шаман", "Shaman", "SHAMAN" }, [8] = { "Маг", "Mage", "MAGE" },
    [9] = { "Чернокнижник", "Warlock", "WARLOCK" }, [10] = { "Монах", "Monk", "MONK" },
    [11] = { "Друид", "Druid", "DRUID" }, [12] = { "Охотник на демонов", "Demon Hunter", "DEMONHUNTER" },
    [13] = { "Пробудитель", "Evoker", "EVOKER" },
}

function atlas.mountClassName(mount)
    local id = mount and atlas.mountClassRequirements and atlas.mountClassRequirements[mount.id]
    if not id then return end
    local locale = atlas.getLocale()
    local names = classNames[id]
    local info = C_CreatureInfo and C_CreatureInfo.GetClassInfo and C_CreatureInfo.GetClassInfo(id)
    local name = info and info.className or (GetClassInfo and GetClassInfo(id))
    if not (issecretvalue and issecretvalue(name)) and type(name) == "string" and name ~= "" then
        return name, names and names[3] or info and info.classFile
    end
    if names then return names[locale == "ruRU" and 1 or 2], names[3] end
end

local function validUiMapID(id)
    return perksNumber(id) and id > 0 and id % 1 == 0
end

local function nativeMapInfo(id)
    if not validUiMapID(id) or not C_Map or not C_Map.GetMapInfo then return end
    local info = C_Map.GetMapInfo(id)
    if type(info) == "table" and not (issecretvalue and issecretvalue(info)) and info.mapID == id then return info end
end

local uiMaps = atlas.sourceUiMaps or {}
-- Exact journal names and acquisition-route aliases for verified UiMaps.
local reviewedMapNames = {
    [24] = { "Обитель Света", "Sanctum of Light" }, -- ATT SANCTUM_OF_LIGHT = LIGHTS_HOPE_CHAPEL.
    [141] = { "Око Вечности", "Eye of Eternity" },
    [319] = { "Храм Ан'Киража", "Temple of Ahn'Qiraj" }, -- JournalInstance 744, UiMap 319.
    [334] = { "Око (Крепость Бурь)", "The Eye, Tempest Keep", "Крепость Бурь · Око", "Tempest Keep · The Eye" },
    [500] = { 'Потасовочная "У Бизмо"', "Bizmo's Brawlpub" }, -- ATT DEEPRUN_TRAM_BIZMOS_BRAWLPUB.
    [794] = { "Возвращение в Каражан", "Return to Karazhan" },
    [942] = { "Stormsong" },
    [2133] = { "Заралек" },
    [2200] = { "Изумрудный Сон" },
    [2248] = { "The Isle of Dorn" },
}
local routeMapNames = {
    -- Gilnean Prowler, q78189 in the Ruins of Gilneas. Other maps share the ruRU name.
    [1949] = { spell = 430225, map = 217, names = { "Гилнеас", "Gilneas" } },
}
local mapsByName
local function mapNameKey(name)
    if not (issecretvalue and issecretvalue(name)) and type(name) == "string" then
        local key = atlas.searchKey(name)
        if key ~= "" and key ~= "—" then return key end
    end
end

local function mapCandidates(key)
    if not mapsByName then
        mapsByName = {}
        local function index(id, names, count)
            local seen = {}
            for i = 1, count or #names do
                local key = mapNameKey(names[i])
                if key and not seen[key] then
                    seen[key] = true
                    local ids = mapsByName[key] or {}
                    ids[#ids + 1] = id
                    mapsByName[key] = ids
                end
            end
        end
        for id, row in pairs(uiMaps) do
            index(id, row, 2)
        end
        -- Explicit reviewed aliases identify the playable map even when a
        -- same-name scenario is also present in UiMap.
        local aliases = {}
        for id, names in pairs(reviewedMapNames) do
            for _, name in ipairs(names) do
                local key = mapNameKey(name)
                if aliases[key] == nil then aliases[key] = id
                elseif aliases[key] ~= id then aliases[key] = false end
            end
        end
        for name, id in pairs(aliases) do
            if id then mapsByName[name] = { id } end
        end
    end
    return mapsByName[key]
end

local function mapMatchesName(id, key, info)
    local row = uiMaps[id]
    if not key then return false end
    if mapNameKey(info and info.name) == key or row and (mapNameKey(row[1]) == key or mapNameKey(row[2]) == key) then return true end
    for _, name in ipairs(reviewedMapNames[id] or {}) do
        if mapNameKey(name) == key then return true end
    end
    return false
end

function atlas.matchesDropMapName(id, name)
    local key = mapNameKey(name)
    -- The outdoor journal uses the short name also used by the Mechagon dungeon.
    if id == 1462 and (key == "мехагон" or key == "mechagon") then return true end
    return mapMatchesName(id, key, nativeMapInfo(id))
end

local function mapChildOf(id, parent)
    while validUiMapID(id) do
        if id == parent then return true end
        local row = uiMaps[id]
        local nextID = row and row[3]
        if id == nextID then return end
        id = nextID
    end
end

local function uniqueNamedMap(key, parentKey)
    local eligible = {}
    for _, id in ipairs(mapCandidates(key) or {}) do
        if not parentKey then
            eligible[#eligible + 1] = id
        else
            for _, parent in ipairs(mapCandidates(parentKey) or {}) do
                if id ~= parent and mapChildOf(id, parent) then eligible[#eligible + 1] = id; break end
            end
        end
    end
    -- When names repeat along one parent/child chain, the parent is the
    -- territory map. A same-name orphan sharing its parent is not a second
    -- geographic zone. Other siblings need explicit source context.
    for _, id in ipairs(eligible) do
        local parent = true
        local map = uiMaps[id]
        for _, other in ipairs(eligible) do
            local replica = uiMaps[other]
            local orphan = map and map[4] == 3 and replica and replica[4] == 6 and replica[3] == map[3]
            if not orphan and not mapChildOf(other, id) then parent = false; break end
        end
        if parent then return nativeMapInfo(id) and id or nil end
    end
end

function atlas.mapName(id, nativeOnly)
    local info = nativeMapInfo(id)
    if not info then return end
    local name = info.name
    if not (issecretvalue and issecretvalue(name)) and type(name) == "string" and name ~= "" then return name end
    if nativeOnly then return end
    local row = uiMaps[id]
    return row and atlas.fieldCaption(row[1], row[2])
end

function atlas.instanceEntrancePoints(view)
    local instance = view.journalInstance
    local kind = view.sourcePlaceKind or view.kind
    if not instance and (kind == "Рейд" or kind == "Подземелье") then
        local floorInstances = atlas.instanceEntranceBySourceMap or {}
        for _, map in ipairs(sourceMaps(view)) do
            local known = floorInstances[map]
            if known then
                if instance and instance ~= known then return end
                instance = known
            end
        end
    end
    local fallback
    if kind == "Вылазка" then
        fallback = atlas.delveEntranceWaypoints and atlas.delveEntranceWaypoints[view.sourceMap]
        if not fallback then return end
    elseif instance then
        fallback = atlas.instanceEntranceWaypoints and atlas.instanceEntranceWaypoints[instance]
        if not fallback and kind ~= "Рейд" and kind ~= "Подземелье" then return end
        fallback = fallback or {}
    else return end
    local phaseMaps = kind ~= "Вылазка" and atlas.instanceEntrancePhaseMaps and atlas.instanceEntrancePhaseMaps[instance]
    local otherPhases = {}
    if phaseMaps then
        for _, map in ipairs(phaseMaps) do otherPhases[map] = true end
        local current = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
        local visited = {}
        while validUiMapID(current) and not otherPhases[current] and not visited[current] do
            visited[current] = true
            local info = nativeMapInfo(current)
            current = info and info.parentMapID
        end
        local preferred = validUiMapID(current) and otherPhases[current] and current or phaseMaps[1]
        otherPhases[preferred] = nil
    end
    local maps, seenMaps, fallbackCounts, specificMaps, eligible = {}, {}, {}, {}, {}
    local faction, factionRestricted = UnitFactionGroup and UnitFactionGroup("player"), false
    local function addMap(map)
        if not otherPhases[map] and not seenMaps[map] then
            seenMaps[map] = true
            maps[#maps + 1] = map
        end
    end
    for _, point in ipairs(fallback) do
        factionRestricted = factionRestricted or point.faction ~= nil
        if not otherPhases[point.map] and atlas.hasSourceCoordinates(point) and (not point.faction or point.faction == faction) then
            addMap(point.map)
            eligible[#eligible + 1] = point
            fallbackCounts[point.map] = (fallbackCounts[point.map] or 0) + 1
            if point.specific then specificMaps[point.map] = true end
        end
    end

    local points, nativeCounts, seenPoints = {}, {}, {}
    local english = atlas.getLocale() ~= "ruRU"
    local title = instance and EJ_GetInstanceInfo and EJ_GetInstanceInfo(instance)
    if not sourceTargetKey(title) then title = english and view.englishPlace or view.place end
    local function addPoint(map, x, y)
        local point = { map = map, x = x, y = y, boss = title, place = atlas.mapName(map), entrance = true,
            condition = atlas.L("SOURCE_ENTRANCE") }
        if not point.place or not atlas.hasSourceCoordinates(point) then return end
        local key = ("%d:%.1f:%.1f"):format(map, x * 100, y * 100)
        if seenPoints[key] then return end
        seenPoints[key] = true
        points[#points + 1] = point
        return true
    end

    if instance and C_EncounterJournal and C_EncounterJournal.GetDungeonEntrancesForMap then
        -- Query only confirmed entrance maps and the nearest outdoor map of known instance floors.
        local zoneType = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
        local visited = {}
        if not factionRestricted then
            for _, sourceMap in ipairs(sourceMaps(view)) do
                local map = sourceMap
                while map and map > 0 and not visited[map] do
                    visited[map] = true
                    local info = nativeMapInfo(map)
                    if not info then break end
                    local row = uiMaps[map]
                    if (info.mapType or row and row[4]) == zoneType then addMap(map); break end
                    map = info.parentMapID
                end
            end
        end
        for _, map in ipairs(maps) do
            if not specificMaps[map] then
                for _, entry in ipairs(C_EncounterJournal.GetDungeonEntrancesForMap(map) or {}) do
                    if entry.journalInstanceID == instance and entry.position then
                        local x, y = entry.position:GetXY()
                        if addPoint(map, x, y) then nativeCounts[map] = (nativeCounts[map] or 0) + 1 end
                    end
                end
            end
        end
    end
    for _, point in ipairs(eligible) do
        if not (fallbackCounts[point.map] == 1 and nativeCounts[point.map] == 1) then
            addPoint(point.map, point.x, point.y)
        end
    end
    return #points > 0 and points or nil
end

function atlas.sourceMapID(place, point, mount)
    if not mapNameKey(place) then return end
    place = atlas.sourceDifficultySuffix and atlas.sourceDifficultySuffix(place) or place
    local first, second = place:match("^(.-) · (.-)$")
    if first then
        local parent, child = mapNameKey(first), mapNameKey(second)
        if not parent or not child then return end
        for _, pair in ipairs(atlas.sourceAddressParts or {}) do
            if (parent == mapNameKey(pair.parent) or parent == mapNameKey(pair.englishParent))
                and (child == mapNameKey(pair.child) or child == mapNameKey(pair.englishChild)) then
                local id = pair.childMap or pair.parentMap
                if id then return nativeMapInfo(id) and id or nil end
                return uniqueNamedMap(parent) -- Reviewed subzone with no separate UiMap.
            end
        end
        return uniqueNamedMap(mapNameKey(place)) or uniqueNamedMap(child, parent)
    end
    local key = mapNameKey(place)
    local function matches(id)
        local info = nativeMapInfo(id)
        return info and mapMatchesName(id, key, info) and id or nil
    end
    local active = matches(point and point.map)
    if active then return active end
    local reviewed = mount and routeMapNames[mount.id]
    if reviewed and mount.spell == reviewed.spell and nativeMapInfo(reviewed.map) then
        for _, name in ipairs(reviewed.names) do
            if key == mapNameKey(name) then return reviewed.map end
        end
    end
    local info = mount and not mount.difficultyLocalOnly and atlas.dropSourceInfo and atlas.dropSourceInfo[mount.id]
    local map = matches(mount and mount.sourceMap) or matches(info and info.map)
        or uniqueNamedMap(key)
    if map then return map end
    local name, parent = place:match("^(.-)%s+%(([^()]+)%)$")
    if not name then name, parent = place:match("^([^,]+),%s*([^,]+)$") end
    local nameKey, parentKey = mapNameKey(name), mapNameKey(parent)
    if nameKey and parentKey then return uniqueNamedMap(nameKey, parentKey) end
end

function atlas.openMap(id)
    if type(OpenWorldMap) ~= "function" or not nativeMapInfo(id) then return false end
    local disabled = Enum and Enum.GameRule and Enum.GameRule.WorldMapDisabled
    if disabled and C_GameRules and C_GameRules.IsGameRuleActive and C_GameRules.IsGameRuleActive(disabled) then return false end
    local opened, result = pcall(OpenWorldMap, id)
    return opened and result ~= false
end

function atlas.hasSourceCoordinates(point)
    return point and type(point.map) == "number" and point.map > 0 and point.map % 1 == 0
        and type(point.x) == "number" and point.x >= 0 and point.x <= 1
        and type(point.y) == "number" and point.y >= 0 and point.y <= 1
end

function atlas.tomTomAvailable()
    return type(TomTom) == "table" and type(TomTom.AddWaypoint) == "function"
end

function atlas.waypointPreference()
    local account = MountAtlasAccountDB
    local settings = type(account) == "table" and account.settings
    local preference = type(settings) == "table" and settings.waypointProvider
    if preference == "wow" or preference == "tomtom" then return preference end
end

function atlas.waypointProvider()
    if atlas.waypointPreference() ~= "wow" and atlas.tomTomAvailable() then return "tomtom" end
    return "wow"
end

function atlas.setWaypointProvider(provider)
    if provider ~= "wow" and provider ~= "tomtom" then return false end
    if type(MountAtlasAccountDB) ~= "table" then MountAtlasAccountDB = {} end
    local account = MountAtlasAccountDB
    if type(account.settings) ~= "table" then account.settings = {} end
    account.settings.waypointProvider = provider
    return true
end

function atlas.hasTomTomWaypoints()
    return atlas.waypointProvider() == "tomtom"
end

function atlas.bulkWaypointUnavailableText()
    return atlas.L(atlas.tomTomAvailable() and "UI_SELECT_TOMTOM_HINT" or "UI_MULTIPLE_WAYPOINTS_REQUIRE_TOMTOM")
end

local function waypointTitle(mount, point)
    local event = atlas.eventPointSource and atlas.eventPointSource(mount, point)
    local name = event and atlas.eventSourceBoss(event)
    if name then return name end
    local label = atlas.fieldCaption(point.boss, point.englishBoss) or point.name
    local fallback = label and atlas.displayName(label, "target")
    if point.questNavigation and atlas.sourceNpcLabel then
        name = atlas.sourceNpcLabel(point.npc, fallback)
    elseif atlas.pointTargetLabel then
        name = atlas.pointTargetLabel(point, fallback)
    end
    return name or fallback or atlas.sourcePlaceLabel and atlas.sourcePlaceLabel(point.map, point.place, point.englishPlace) or ""
end

function atlas.addSourceWaypoints(points, mount)
    if not atlas.hasTomTomWaypoints() then return 0 end
    local count, seen = 0, {}
    for _, point in ipairs(points) do
        if point.navigation ~= false and atlas.hasSourceCoordinates(point) then
            local key = ("%d:%.17g:%.17g"):format(point.map, point.x, point.y)
            if not seen[key] then
                seen[key] = true
                local title = waypointTitle(mount, point)
                local exists = TomTom.WaypointExists and TomTom:WaypointExists(point.map, point.x, point.y, title)
                if not exists and TomTom:AddWaypoint(point.map, point.x, point.y,
                    { title = title, persistent = false, crazy = false, silent = true }) then
                    count = count + 1
                end
            end
        end
    end
    return count
end

function atlas.openSource(mount, point)
    if mount.unavailable then return atlas.L("SOURCE_NO_LONGER_OBTAINABLE") end
    if mount.journalEncounter then
        if InCombatLockdown() then return atlas.L("SOURCE_GUIDE_AFTER_COMBAT") end
        if not EncounterJournal_OpenJournal then C_AddOns.LoadAddOn("Blizzard_EncounterJournal") end
        if not EncounterJournal_OpenJournal then return atlas.L("SOURCE_GUIDE_UNAVAILABLE") end
        EncounterJournal_OpenJournal(mount.journalDifficulty or next(mount.difficulties or {}), mount.journalInstance, mount.journalEncounter)
        MountAtlasWindow:Hide()
        return
    end

    if point and point.navigation == false then return end
    if not atlas.hasSourceCoordinates(point) then return atlas.L("SOURCE_LOCATION_UNKNOWN") end
    local boss = waypointTitle(mount, point)
    local destination = ("%s · %.1f, %.1f"):format(boss, point.x * 100, point.y * 100)
    if atlas.hasTomTomWaypoints() then
        local uid = TomTom:AddWaypoint(point.map, point.x, point.y,
            { title = boss, persistent = false, crazy = true })
        if uid then
            -- AddWaypoint reuses an existing waypoint without retargeting its arrow.
            if TomTom.SetCrazyArrow then TomTom:SetCrazyArrow(uid, uid.arrivaldistance, boss) end
            return "TomTom · " .. destination
        end
    end
    if C_Map and C_Map.CanSetUserWaypointOnMap and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates
        and C_Map.CanSetUserWaypointOnMap(point.map)
        and C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(point.map, point.x, point.y)) then
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then C_SuperTrack.SetSuperTrackedUserWaypoint(true) end
        return atlas.L("SOURCE_MAP_PIN", destination)
    end
    if mount.inlineWaypoint then atlas.openMap(point.map) end
    local event = atlas.eventPointSource and atlas.eventPointSource(mount, point)
    local place = event and atlas.eventSourcePlace(event)
        or atlas.sourcePlaceLabel and atlas.sourcePlaceLabel(point.map, point.place, point.englishPlace)
        or atlas.displayName(atlas.getLocale() ~= "ruRU" and point.englishPlace or point.place)
    return atlas.L("SOURCE_LOCATION_DETAILS", place, destination)
end
