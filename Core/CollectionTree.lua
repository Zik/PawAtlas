local _, atlas = ...

local english = atlas.getLocale() == "enUS"
local function label(ru, en)
    return english and en or ru
end

local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local sections, expansions = {}, {}
for _, expansion in ipairs(atlas.expansions) do
    if not expansion.event and expansion.id ~= "Other" then
        local key = expansion.id
        expansions[key] = expansion.name
        sections[#sections + 1] = { key, key == "Classic" and "Classic" or expansion.name, key }
    end
end
for _, section in ipairs({
    { "Remix", "Remix" },
    { "Collections", label("Коллекции", "Collections") },
    { "Racial", label("Расовые маунты", "Racial mounts") },
    { "Professions", label("Профессии", "Professions") },
    { "PvP", "PvP" },
    { "Events", label("Игровые события", "World events") },
    { "Shop", label("Магазин и акции", "Promotion") },
    { "Unavailable", label("Наследие", "Legacy") },
    { "Other", label("Разное", "Miscellaneous") },
    { "Unknown", label("Без категории", "Uncategorized") },
}) do
    sections[#sections + 1] = section
end

local ranks = {}
local function group(ru, en, rank)
    local name = label(ru, en)
    ranks[name] = rank
    return name
end
local raid = group("Рейды", "Raids", 1)
local dungeon = group("Подземелья", "Dungeons", 2)
local rare = group("Редкие противники", "Rare enemies", 3)
local worldBoss = group("Мировые боссы", "World bosses", 4)
local achievement = group("Достижения", "Achievements", 5)
local quest = group("Задания", "Quests", 6)
local vendor = group("Торговцы", "Vendors", 7)
local loot = group("Добыча", "Drops", 8)
local other = group("Прочее", "Other", 100)
local prePatch = group("Препатч", "Pre-patch", 0)
local campaign = group("Кампания", "Campaign", 5)
local meta = group("Метадостижения", "Meta Achievement", 4)
local zones = label("Локации", "Zone")
local worldEvents = label("Игровые события", "World Events")
local reputation = label("Репутация", "Reputation")
local tradingPost = label("Торговая лавка", "Trading Post")
local store = label("Внутриигровой магазин", "In-game shop")
local remixGroups = {
    PandariaRemix = expansions.MistsOfPandaria .. " Remix",
    LegionRemix = expansions.Legion .. " Remix",
}
ranks[remixGroups.PandariaRemix], ranks[remixGroups.LegionRemix] = 1, 2
local sourceGroups = {
    ["Рейд"] = raid, ["Подземелье"] = dungeon, ["Рарка"] = rare,
    ["Вылазка"] = label("Вылазки", "Delves"),
    ["Достижение"] = achievement, ["Квест"] = quest, ["Торговец"] = vendor, ["Добыча"] = loot,
    ["Исследование"] = label("Исследование", "Exploration"),
    ["Взаимодействие"] = label("Исследование", "Exploration"),
}
local historyGroups = {
    pvp = "PvP", purchase = vendor, achievement = achievement, quest = quest, loot = loot,
    promotion = label("Акции", "Promotions"),
}

-- A vendor or achievement can be the journal's only indication of a racial or PvP mount.
-- Use stable NPC and mount IDs, never the positions of rows in the generated vendor table.
local racialVendors = {
    [1460] = "Human", [43694] = "Human", [1261] = "Dwarf", [4730] = "NightElf", [7955] = "Gnome",
    [17584] = "Draenei", [55285] = "Worgen", [3362] = "Orc", [7952] = "Troll", [4731] = "Scourge",
    [3685] = "Tauren", [16264] = "BloodElf", [48510] = "Goblin", [66022] = "Pandaren", [65068] = "Pandaren",
    [200559] = "Dracthyr", [198429] = "Dracthyr", [196637] = "Dracthyr",
}
local exceptions = {}
local function assign(section, name, ids, spellForID)
    for _, id in ipairs(ids) do
        local spell = spellForID and spellForID(id)
        if not spellForID or spell then exceptions[id] = { section, name, spell = spell } end
    end
end
assign("Racial", label("Союзные расы", "Allied races"), {
    1006, 1007, 1008, 1009, 1038, 1044, 1048, 1198, 1283, 1286, 2214,
})
assign("PvP", label("Уровни чести", "Honor levels"), { 826, 831, 832, 833, 834, 836, 1192 })
assign("PvP", achievement, { 271, 272, 775, 784, 1172, 2167 })
assign("PvP", vendor, { 75, 76, 77, 78, 79, 80, 81, 82, 108, 109, 151, 162, 171, 220, 254, 255, 1262 })
assign("Events", achievement, { 267, 1794 })
assign("Professions", label("Археология", "Archaeology"), { 386, 404, 779 })
assign("Professions", label("Рыбная ловля", "Fishing"), { 16, 312, 982, 1166 })
assign("Professions", label("Инженерное дело", "Engineering"), { 205, 204, 275, 240, 469, 470, 522, 1028, 999, 2158 })
assign("Professions", label("Ювелирное дело", "Jewelcrafting"), { 457, 458, 456, 459, 451, 2502 })
assign("Professions", label("Портняжное дело", "Tailoring"), { 285, 375, 279, 603 })
assign("Professions", label("Кожевничество", "Leatherworking"), { 650, 854, 2965 })
assign("Professions", label("Кузнечное дело", "Blacksmithing"), { 797 })
assign("Professions", label("Алхимия", "Alchemy"), { 407 })
assign("Other", label("Гильдия", "Guild"), { 401, 403, 409, 466, 619 })
assign("Other", label("Паладин", "Paladin"), { 41, 84, 150, 149, 338, 350, 351, 367, 368, 1225, 1046, 1047, 1568, 2233 })
assign("Other", label("Охотник на демонов", "Demon Hunter"), { 780 })
assign("Other", label("Чернокнижник", "Warlock"), { 17, 83 })
assign("Other", label("Рыцарь смерти", "Death Knight"), { 221, 236 })
assign("Collections", label("Маунты", "Mounts"), { 268, 292, 291, 521, 549, 548, 416, 477, 1167, 1191, 1654, 2917, 664 })
assign("Collections", label("Наследуемые предметы", "Heirlooms"), { 678, 679 })
assign("Collections", label("Игрушки", "Toys"), { 845 })
assign("Collections", reputation, { 1190 })

-- Group by the activity that unlocks a reward, independently of the journal's
-- last step (often a vendor). The character's actual status stays on the card.
-- Midnight follows the collection checklist at https://www.missingmounts.com/mounts
assign("Midnight", prePatch, { 2220, 2550, 2608 })
assign("Midnight", raid, { 2607, 2831, 2950, 3030 })
assign("Midnight", quest, { 2611, 2749, 2818, 2980 })
assign("Midnight", rare, { 2615, 2708, 2751, 2758, 2760, 2762, 2764, 2775, 2827, 3051, 3061 })
assign("Midnight", campaign, { 2616, 2785 })
assign("Midnight", worldEvents, { 2693, 2772 })
assign("Midnight", meta, { 2707 })
assign("Midnight", zones, { 2713, 2747, 2767, 2778, 2786, 2790 })
assign("Midnight", dungeon, { 2733, 2734, 2805, 2817, 3058 })
assign("Midnight", achievement, {
    2754, 2806, 2829, 2912, 2915, 2988, 2990, 3005, 3006, 3007, 3008,
    3009, 3010, 3021, 3023, 3033, 3053, 3062, 3063, 3064, 3069,
})
assign("Midnight", label("Небесный полёт", "Skyriding"), { 2756 })
assign("Midnight", label("Охота", "Prey"), { 2769, 2770, 2771, 3031, 3032 })
assign("Midnight", sourceGroups["Вылазка"], { 2773, 2839, 2840, 2841, 2842, 3029, 3043, 3144 })
assign("Midnight", label("Места проведения ритуалов", "Ritual Sites"), { 2779, 2935, 2961, 2964 })
assign("Midnight", vendor, { 3020, 3137 })
assign("Midnight", reputation, {
    2161, 2614, 2710, 2913, 2694, 2776, 2753, 2761, 2789, 2828,
    2791, 2792, 2755, 3019, 3054, 3060, 3066,
})

-- More specific activities from PawAtlas's expansion data and Simple Armory.
assign("TheWarWithin", prePatch, { 2116, 2117 })
assign("TheWarWithin", label("Жуткие видения", "Horrific Visions"), { 1948, 2178, 2496, 2497, 2498, 2499 })
assign("TheWarWithin", sourceGroups["Вылазка"], { 2144, 2296, 2512, 2604 })
assign("Dragonflight", campaign, { 1589, 1590, 1563, 1591, 1588, 1830, 1744 })
assign("Dragonflight", worldEvents, { 1635, 1627, 1735, 1645 })
assign("Dragonflight", label("Разломы времени", "Time Rifts"), { 1779, 1782, 1778, 1783, 1781, 1777, 1776 })
assign("Dragonflight", label("Энергия Сна", "Dream Infusion"), { 1837, 1838, 1839, 1938, 1939, 1940 })
assign("Dragonflight", label("Изумрудное изобилие", "Emerald Bounty"), { 1815, 1816, 1817, 1833, 1835, 1810, 1808 })
assign("Shadowlands", meta, { 2114 })
assign("Shadowlands", label("Ковенанты", "Covenants"), { 1392, 1376, 1408, 1413, 1409, 1367, 1371 })
assign("Shadowlands", label("Торгаст", "Torghast"), { 1566, 1442, 1416, 1564, 1565 })
assign("BattleForAzeroth", prePatch, { 1054, 1049 })
assign("Legion", label("Башня магов", "Mage Tower"), { 1532 })
assign("BattleForAzeroth", label("Островные экспедиции", "Island Expeditions"), { 1175, 1169, 1176, 993, 1178, 1209, 1211, 1212, 1213, 1208, 1042 })
assign("WarlordsOfDraenor", label("Стойла", "Stables"), { 647, 615, 629, 628, 637, 609, 621, 644 })
assign("WarlordsOfDraenor", label("Гарнизон", "Garrison"), { 642, 626, 649, 616, 631, 762 })

-- Reviewed Legacy placements from https://www.missingmounts.com/mounts.
-- These journal entries have no spell in the source tables below.
local journalSpells = { [593] = 163024, [646] = 171840, [1051] = 272770, [2941] = 1283910 }
local function reviewedSpell(id)
    local source = atlas.legacySources[id] or atlas.vendorTokenOffers[id] or atlas.eventReminderSources[id]
        or atlas.taleboundOffers[id]
    return source and source.spell or journalSpells[id]
end
assign("PvP", label("Гладиатор", "Gladiator"), {
    169, 207, 223, 241, 313, 317, 340, 358, 424, 428, 467, 541, 562, 563, 564,
    759, 760, 761, 848, 849, 850, 851, 852, 853, 948, 1030, 1031, 1032, 1035,
    1363, 1480, 1572, 1599, 1660, 1739, 1822, 1831, 2218, 2298, 2326, 2801,
}, reviewedSpell)
assign("TheWarWithin", atlas.sourceUiMaps[2346][english and 2 or 1], { 2605 }, reviewedSpell)
assign("TheWarWithin", raid, { 2606 }, reviewedSpell)
assign("TheWarWithin", label("Дуэль декораторов", "Decor Duel"), { 2933 }, reviewedSpell)
assign("Shadowlands", prePatch, { 1458 }, reviewedSpell)
assign("Shadowlands", achievement, { 1576 }, reviewedSpell)
assign("Shop", label("Пригласи друга", "Recruit-A-Friend"), { 455, 568 }, reviewedSpell)
assign("Shop", store, { 523, 646, 2145, 2235, 2304, 2305, 2307, 2308 }, reviewedSpell)
assign("Shop", "Heroes of the Storm", { 896 }, reviewedSpell)
assign("Shop", "Plunderstorm", { 994, 1259, 2240 }, reviewedSpell)
assign("Shop", "Hearthstone", { 1168, 1959 }, reviewedSpell)
assign("Shop", label("Подписки", "Subscriptions"), { 1312, 1662, 1699, 1797, 2259, 2632 }, reviewedSpell)
assign("Shop", "Classic", { 1679, 2582 }, reviewedSpell)
assign("Shop", "Mountain Dew", { 1947 }, reviewedSpell)
assign("Shop", tradingPost, { 2941 }, reviewedSpell)
assign("Unavailable", label("Мастер ключей", "Keystone Master"), {
    1326, 1405, 1419, 1520, 1544, 1681, 1725, 1801, 2055, 2244, 2480, 2508,
}, reviewedSpell)
assign("Unavailable", raid, { 937 }, reviewedSpell)
assign("Unavailable", label("Герой своего времени", "Ahead of the Curve"), { 764 }, reviewedSpell)
assign("Unavailable", atlas.dataName(atlas.eventReminderHolidays[372]), { 201 }, reviewedSpell)
assign("Unavailable", atlas.dataName(atlas.eventReminderHolidays[1808]), { 2261 }, reviewedSpell)
assign("Unavailable", tradingPost, {
    371, 593, 1051, 1579, 2203, 2330, 2331, 2492, 2623,
    -- Same mount and spell IDs under the new 12.1.7 Talebound names.
    2187, 2481, 2494, 2521, 2581, 2927,
}, reviewedSpell)

local function primaryVendor(mount)
    local route = atlas.journalVendorRoutes[mount.id]
    local row = route and route[1] == mount.spell and atlas.journalVendorWaypoints[route[2]]
    local point = row and row[5] and row[5][1]
    return point and point[1]
end

local function eventGroup(mount)
    local id = mount.id
    local timewalking = atlas.timewalkingRewards[id] or atlas.turbulentTimeways.rewards[id]
    if timewalking and timewalking.spell == mount.spell then
        return label("Путешествия во времени", "Timewalking")
    end
    -- These bosses also appear during the anniversary, but their regular drops stay in the expansion.
    if id == 286 or id == 287 or id == 473 or id == 1250 then return end
    local source = atlas.mountCalendarSources[id] or atlas.eventReminderSources[id]
    local holiday = source and source.spell == mount.spell and (source.holiday or source.holidays and source.holidays[1])
    if id == 201 then holiday = 372 end
    local event = atlas.eventReminderHolidays[holiday] or atlas.mountCalendarHolidays[holiday]
    if event then return label(event.name, event.englishName) end
    if mount.kind == "Событие" then return other end
end

-- These guides identify the final reward step more precisely than the journal's generic drop.
local guideGroups = {
    [838] = quest, -- Kosumoth's world quest
    [1258] = sourceGroups["Взаимодействие"], -- photograph Fabious
    [1311] = sourceGroups["Взаимодействие"], -- catch the serpent with the lasso
    [1774] = raid, -- Instructor Razuvious in Naxxramas
}

local function classify(mount, context)
    local id, kind, review = mount.id, mount.kind, mount.availability
    -- Use the same event membership as the planner tiles and journal filters.
    local remix = remixGroups[atlas.collectionCategory(mount)]
    if remix then return "Remix", remix end
    local rule = exceptions[id]
    -- A reviewed section is independent of the character's current acquisition route.
    if rule and rule.spell then
        if rule.spell == mount.spell then return rule[1], rule[2] end
        rule = nil
    end
    -- Pre-patch rewards stay with their expansion after the event ends.
    if rule and (rule[1] == "Midnight" or rule[2] == prePatch) then
        if rule[2] == reputation then return rule[1], atlas.treeReputationName(mount, context) or reputation, true end
        return unpack(rule)
    end
    if mount.unavailable then
        return "Unavailable", historyGroups[review and review.historyKey] or other
    end
    if rule then return unpack(rule) end
    if (review and review.state == "blackmarket") or atlas.hasNativeBlackMarketSource(mount) then
        return "Other", label("Чёрный рынок", "Black Market")
    end
    local tale = atlas.taleboundOffers[id]
    if tale and mount.spell == tale.spell then return "Shop", atlas.dataName(tale) end
    if mount.journalUnknownSourceNote then return "Unknown", other end
    local npc = kind == "Торговец" and primaryVendor(mount)
    if racialVendors[npc] then
        local faction = atlas.journalVendorFactions[npc]
        if npc == 66022 or npc == 65068 then return "Racial", label("Пандарены", "Pandaren") end
        if faction == "Alliance" then return "Racial", label("Альянс", "Alliance") end
        if faction == "Horde" then return "Racial", label("Орда", "Horde") end
        return "Racial", label("Драктиры", "Dracthyr")
    end
    if mount.saddlePurchase or npc == 73190 or npc == 73151 then
        if not context.saddleName then
            local name = atlas.sourceItemInfo(103533)
            if readable(name) and type(name) == "string" and name ~= "" then
                context.saddleName = name
            else
                context.saddleName = atlas.referenceNames.item[103533][english and 2 or 1]
                context.pendingItems[103533] = true
            end
        end
        return "PvP", context.saddleName
    end
    if kind == "PvP" or mount.directSourceGrant and mount.directSourceGrant.key == "pvp" then
        return "PvP", label("Сезонные награды", "Season rewards")
    end
    if kind == "Профессия" then
        if atlas.protoformMountRecipes[atlas.craftedMountItem(mount)] then
            return "Shadowlands", label("Протосинтез", "Protoform Synthesis")
        end
        return "Professions", label("Изготовление", "Crafting")
    end
    if kind == "Торговая лавка" then return "Unavailable", tradingPost end
    if kind == "Магазин" then return "Shop", store end
    if kind == "Акция" then return "Shop", historyGroups.promotion end
    if kind == "Карточная игра" or npc == 17249 then return "Shop", label("Карточная игра", "Trading Card Game") end
    local event = eventGroup(mount)
    if event then return "Events", event end

    local expansion = expansions[mount.expansion] and mount.expansion or "Other"
    if expansion ~= "Other" and (kind == "Торговец" or kind == "Квест" or atlas.vendorRenownRequirements[id]
        or atlas.questRenownRequirements[id] or mount.directSourceGrant and mount.directSourceGrant.renown) then
        local faction = atlas.treeReputationName(mount, context)
        if faction then return expansion, faction, true end
        if mount.directSourceGrant and mount.directSourceGrant.renown then return expansion, reputation, true end
    end
    if kind == "Класс" or atlas.mountClassRequirements[id] then
        return expansion, label("Классовые маунты", "Class mounts")
    end
    if kind == "Добыча" then
        if mount.isRaid then return expansion, raid end
        if sourceGroups[mount.sourcePlaceKind] then return expansion, sourceGroups[mount.sourcePlaceKind] end
        if mount.sourceKind == "Босс" then return expansion, worldBoss end
        local reward = atlas.questMountRewards[id]
        if reward and reward.spell == mount.spell and reward.nativeGap then return expansion, quest end
        local guide = guideGroups[id] and atlas.mountGuides[id]
        if guide and guide.spell == mount.spell then return expansion, guideGroups[id] end
        -- Respawn timers also exist for objects and friendly encounters. Require the
        -- same creature in both the current journal route and the reviewed drop.
        local drop = atlas.dropSourceInfo[id]
        local respawn = drop and drop.npc and atlas.journalRespawnSource(mount, mount)
        if respawn and respawn.npc == drop.npc then return expansion, rare end
    end
    return expansion, sourceGroups[kind] or other
end

local function groupOrder(a, b)
    if a.reputation ~= b.reputation then return not a.reputation end
    local left, right = ranks[a.name] or 50, ranks[b.name] or 50
    if left ~= right then return left < right end
    return a.name < b.name
end

-- A price alone does not establish access to a vendor. Keep price-only offers
-- to reviewed routes and regular sellers without a rotation or unlock chain.
local regularSellers = {
    [43768] = true, [44918] = true, -- faction flight mounts
    [32216] = true, [92489] = true, [64518] = true, -- mammoths, bears and yaks
    [87501] = true, [148810] = true, [142691] = true, [125879] = true, -- gold
    [12783] = true, [12796] = true, [13217] = true, [13219] = true, -- Marks of Honor
    [73190] = true, [73151] = true, -- Vicious Saddles
}

local function purchaseAchievement(mount, value)
    value = value:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    local id = tonumber(value:match("^|Hachievement:(%d+)[^|]*|h[^|]+|h$"))
    if id then return id end
    -- Some journal requirements are plain titles, even beside a linked second achievement.
    local source = atlas.achievementSources[mount.id]
    if not source or source.spell ~= mount.spell then return end
    local title = atlas.searchKey(value:gsub('^"(.*)"$', "%1"):gsub("^«(.*)»$", "%1"))
    for _, candidate in ipairs(source.candidates) do
        if candidate.vendorRequirement and title == atlas.searchKey(atlas.dataName(candidate)) then
            if id and id ~= candidate.id then return end
            id = candidate.id
        end
    end
    return id
end

local function formattedPrice(context, line, cost)
    local amount = atlas.displaySourceText(line):match("^[^:]+:%s*(.+)$")
    if not amount then return end
    -- Only money uses plain textures. Items and currencies need complete icon links.
    local plain = amount:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|cn[%w_]+:", ""):gsub("|r", "")
        :gsub(" ", ""):gsub(" ", ""):gsub("[,%s]", "")
        -- A discounted coin quote can contain gold, silver and copper without '+'.
        :gsub("(|T[^|]+|t)(%d)", "%1+%2")
    if cost then
        local count, id = plain:match("^(%d+)|Hcurrency:(%d+)|h|T[^|]+|t|h$")
        if tonumber(id) ~= cost.id or tonumber(count) ~= cost.amount then return end
    end
    for component in (plain .. "+"):gmatch("(.-)%+") do
        local kind = component:match("^[1-9]%d*|H(%a+):[1-9]%d*[^|]*|h|T[^|]+|t|h$")
        local texture = component:match("^[1-9]%d*(|T[^|]+|t)$")
        if kind ~= "item" and kind ~= "currency" and not (texture and atlas.priceCoinPath(texture)) then return end
    end
    for id in amount:gmatch("|Hitem:(%d+)[^|]*|h|TInterface\\Icons\\INV_Misc_QuestionMark:") do
        context.pendingItems[tonumber(id)] = true
    end
    return amount
end

local function reviewedSeller(mount, npc)
    local review = mount.reviewedVendorOffer
    if not review or review.spell ~= mount.spell then return false end
    if review.npc == npc then return true end
    for _, seller in ipairs(review.merchants or {}) do
        if seller.npc == npc then return true end
    end
    return false
end

local function vendorTerms(context, mount, offer, npc, conditions, guide)
    if offer.redemption or offer.faction and offer.faction ~= context.faction then return end
    if racialVendors[npc] and racialVendors[npc] ~= context.race then return end
    local calendar = atlas.mountCalendarSources[mount.id] or atlas.timewalkingRewards[mount.id]
    local holiday = offer.timewalking or offer.holiday or calendar and calendar.holiday
    if holiday and not context.active[holiday] then return end
    local price, faction, renown
    local requirements = {}
    local reviewed = mount.reviewedVendorOffer
    if reviewed and reviewed.spell == mount.spell and reviewed.npc == npc and reviewed.saleNote then
        if not offer.saleActive then return end
        conditions = offer.cardConditions or conditions
    end
    for line in conditions:gmatch("[^\n]+") do
        local field, value = line:match("^%s*([^:]+):%s*(.-)%s*$")
        if not value or value == "" then return end
        if field == "Цена" or field == "Стоимость" or field == "Cost" or field == "Price" then
            if price then return end
            price = line
        elseif field == "Фракция" or field == "Репутация" or field == "Faction" or field == "Reputation" then
            if faction then return end
            faction = value
        elseif field == "Известность" or field == "Renown" then
            if renown then return end
            renown = tonumber(value)
            if not renown then
                if faction then return end
                local name, rank = value:match("^(.+)%s+[Rr]ank%s+(%d+)$")
                if not name then name, rank = value:match("^(.+)%s+(%d+)%-го уровня$") end
                faction, renown = name, tonumber(rank)
                if not renown then return end
            end
        elseif field == "Достижение" or field == "Achievement" then
            local id = purchaseAchievement(mount, value)
            if not id or not GetAchievementInfo then return end
            local actual, name, _, done = GetAchievementInfo(id)
            if not readable(actual) or actual ~= id or not readable(name) or type(name) ~= "string" or name == ""
                or not readable(done) or done ~= true then return end
            requirements[#requirements + 1] = name
        elseif not (holiday and (field == "Событие" or field == "Event" or field == "Holiday"
            or field == "Праздник" or field == "Особое событие" or field == "World Event")) then
            return -- unverified condition, e.g. a rotating merchant or a covenant feature
        end
    end
    if not price then return end
    if guide and (not faction or renown or guide.points[1].npc ~= npc) then return end
    if renown then
        local info = faction and context.major[atlas.searchKey(faction)]
        if not info or renown < 1 or renown % 1 ~= 0 or info.renownLevel < renown then return end
        requirements[#requirements + 1] = ("%s · %s %d / %d"):format(info.name, atlas.L("Известность"), info.renownLevel, renown)
    elseif faction then
        local status = atlas.treeReputationMet(context, faction)
        if not status then return end
        requirements[#requirements + 1] = status
    end
    if #requirements == 0 and not (holiday or regularSellers[npc] or racialVendors[npc] or reviewedSeller(mount, npc)) then return end
    local amount = formattedPrice(context, price, guide and guide.sections[2].completionCurrency)
    if not amount then return end
    return amount, #requirements > 0 and table.concat(requirements, " · ") or nil
end

local function vendorIdentity(offer, faction)
    if offer.npc then return offer.npc, offer.name, offer.conditions end
    local selected
    for _, point in ipairs(offer.waypoints or {}) do
        if point.npc and (not point.faction or point.faction == faction) then
            if not selected or point.priceResolved then selected = point end
            if point.priceResolved then break end
        end
    end
    if selected then return selected.npc, selected.name or selected.boss or offer.name, selected.conditions or offer.conditions end
end

-- Skip inactive events and unsupported routes before resolving individual merchants and prices.
local function hasCandidate(context, mount)
    local alternatives = atlas.vendorAlternatives[mount.id]
    if alternatives then
        for _, seller in ipairs(alternatives) do
            if seller.spell == mount.spell and context.active[seller.holiday] then return true end
        end
    end
    local calendar = atlas.mountCalendarSources[mount.id] or atlas.timewalkingRewards[mount.id]
    if calendar and calendar.spell ~= mount.spell then return false end
    if calendar and calendar.holiday and calendar.holiday > 0 and not context.active[calendar.holiday] then return false end
    local sellers = mount.reviewedVendorOffer and mount.reviewedVendorOffer.merchants
    if sellers and sellers[1] and sellers[1].timewalking then
        for _, seller in ipairs(sellers) do
            if context.active[seller.timewalking] and (not seller.faction or seller.faction == context.faction) then return true end
        end
        return false
    end
    if mount.saddlePurchase then return mount.saddlePurchase.faction == context.faction end
    local npc = primaryVendor(mount)
    if racialVendors[npc] then return racialVendors[npc] == context.race end
    if regularSellers[npc] or calendar or mount.reviewedVendorOffer then return true end
    local renown = atlas.vendorRenownRequirements[mount.id]
    if renown and renown.spell == mount.spell then
        local info = context.major[renown.faction.id]
        return info and info.renownLevel >= renown.level
    end
    local source = mount.journalSource or ""
    if source:find(atlas.L("Известность") .. ":", 1, true) or source:find(atlas.L("Достижение") .. ":", 1, true) then return true end
    -- Check each faction route before asking the catalog to resolve merchants and waypoints.
    for field, value in source:gmatch("([^:\n]+):%s*([^\n]+)") do
        if (field == "Фракция" or field == "Faction" or field == "Репутация" or field == "Reputation")
            and atlas.treeReputationMet(context, value) then return true end
    end
    return false
end

local function readyOffer(context, mount, row)
    local alternatives = atlas.vendorAlternatives[mount.id]
    if mount.kind ~= "Торговец" and mount.kind ~= "Событие" and not mount.saddlePurchase and not alternatives then return end
    if mount.unavailable or mount.availability or mount.vendorTokenOffer or mount.journalUnknownSourceNote or mount.sourceReview
        or atlas.mountClassRequirements[mount.id] or not hasCandidate(context, mount) then return end
    -- For a guided purchase, accept only the complete standing, price and
    -- mount sequence. Check live standing, never a manual step or the balance.
    local guide = atlas.mountGuides[mount.id]
    if guide then
        local steps = guide.sections
        if guide.spell ~= mount.spell or not guide.points or not guide.points[1] or not steps or #steps ~= 3
            or not steps[1].completionStanding or not steps[2].completionCurrency or steps[3].completionMount ~= mount.id
            or not atlas.progressGuideSectionCompleted(steps[1]) then return end
    end
    local get = C_MountJournal and C_MountJournal.GetMountInfoByID
    if not get then return end
    local _, spell, _, _, _, _, _, restricted, faction, _, owned = get(mount.id)
    if not readable(spell) or not spell or spell ~= mount.spell or not readable(owned) or owned ~= false
        or not readable(restricted) or type(restricted) ~= "boolean" then return end
    if restricted and (not readable(faction) or not context.faction
        or (faction == 1 and "Alliance" or faction == 0 and "Horde") ~= context.faction) then return end
    local offers
    local reward = atlas.questMountRewards[mount.id]
    if alternatives or reward and reward.alternative then
        -- Use the card's supplemental prices and seasonal sellers for mixed sources.
        offers = {}
        for _, choice in ipairs(atlas.mountSourceChoices(mount)) do
            if choice.vendor then offers[#offers + 1] = choice.vendor end
        end
    else
        offers = atlas.vendorSources(mount) or {}
        local saddle = atlas.extraSaddlePurchase(mount)
        if saddle then offers[#offers + 1] = saddle end
    end
    local best
    for _, offer in ipairs(offers) do
        local npc, name, conditions = vendorIdentity(offer, context.faction)
        if npc and name and name ~= "" and conditions and (not best or offer.faction == context.faction) then
            local price, requirement = vendorTerms(context, mount, offer, npc, conditions, guide)
            if price then
                best = { id = row.id, name = row.name, icon = row.icon, spell = row.spell, collected = false,
                    price = price, vendor = name, requirement = requirement }
                if offer.faction == context.faction then break end
            end
        end
    end
    return best
end

-- Alphabetize only the visible groups. The flat catalog's other sort modes and
-- favorites should not change the order of icons in a tree section.
function atlas.sortTreeGroup(group)
    if group.sorted then return end
    for _, row in ipairs(group.mounts) do
        if not row.sortKey then row.sortKey = atlas.searchKey(row.name) end
    end
    table.sort(group.mounts, function(a, b)
        if a.sortKey ~= b.sortKey then return a.sortKey < b.sortKey end
        return a.id < b.id
    end)
    group.sorted = true
end

function atlas.collectionTreeData()
    local collection = atlas.collection
    local ready = { key = "Ready", name = label("Можно получить сейчас", "Available now"), groups = {}, total = 0, owned = 0 }
    ready.searchKey = atlas.searchKey(ready.name)
    ready.pendingItems = {}
    if not collection then return { ready } end
    local buckets, result, available = {}, { ready }, {}
    local context = atlas.treeReputations()
    local race = UnitRace and select(2, UnitRace("player"))
    if readable(race) then context.race = race end
    context.active, context.pendingItems = atlas.activeVendorHolidays(), ready.pendingItems
    -- Count only published journal entries, without sorting hidden grids on open.
    for _, mount in ipairs(atlas.mounts) do
        local owned = collection.byID[mount.id]
        if owned ~= nil then
            local key, name, isReputation = classify(mount, context)
            local groups = buckets[key] or {}
            local bucket = isReputation and "rep:" .. name or name
            local group = groups[bucket] or { name = name, searchKey = atlas.searchKey(name),
                reputation = isReputation, mounts = {}, total = 0, owned = 0 }
            buckets[key], groups[bucket] = groups, group
            local row = { id = mount.id, name = atlas.displayMountName(mount), icon = mount.icon, spell = mount.spell }
            if type(owned) == "boolean" then row.collected = owned end
            group.total = group.total + 1
            if row.collected then group.owned = group.owned + 1 end
            group.mounts[group.total] = row
            local offer = owned == false and readyOffer(context, mount, row)
            if offer then
                local offers = available[key] or {}
                available[key] = offers
                offer.vendorKey = atlas.searchKey(offer.vendor)
                offers[#offers + 1] = offer
            end
        end
    end
    for _, spec in ipairs(sections) do
        local offers = available[spec[1]]
        if offers then
            local group = { name = spec[2], searchKey = atlas.searchKey(spec[2]), mounts = offers, section = spec[1] }
            atlas.sortTreeGroup(group)
            ready.groups[#ready.groups + 1] = group
            ready.total = ready.total + #offers
        end
        local bucket = buckets[spec[1]]
        if bucket then
            local groups, total, owned = {}, 0, 0
            for _, group in pairs(bucket) do
                groups[#groups + 1] = group
                total, owned = total + group.total, owned + group.owned
            end
            table.sort(groups, groupOrder)
            result[#result + 1] = { key = spec[1], name = spec[2], searchKey = atlas.searchKey(spec[2]),
                logo = spec[3], groups = groups, total = total, owned = owned }
        end
    end
    return result
end
