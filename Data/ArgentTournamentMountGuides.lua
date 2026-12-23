local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://worldofwarcraft.blizzard.com/en-us/news/23507736
-- https://www.wowhead.com/guide/world-events/championing-the-argent-tournament
-- https://www.warcraftmounts.com/expansionfeatures.php
local mariel = { npc = 33817, map = 118, x = .696, y = .228,
    npcName = npcNames[33817][1], englishNpcName = npcNames[33817][2],
    place = atlas.sourceUiMaps[118][1], englishPlace = atlas.sourceUiMaps[118][2] }
mariel.boss, mariel.englishBoss = mariel.npcName, mariel.englishNpcName
local seal = "{currency:241}"
local function step(key, titleKey, text, englishText)
    return { key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), text = text, englishText = englishText }
end

local function factionLink(side, kind, alliance, horde)
    local function link(faction, id)
        return ("{side:%s} {%s:%d}"):format(faction, kind, id)
    end
    if side == "Alliance" then return link("Alliance", alliance) end
    if side == "Horde" then return link("Horde", horde) end
    return link("Alliance", alliance) .. " / " .. link("Horde", horde)
end

-- Each exercise has an Alliance and a Horde quest. Finishing all three completes the introduction.
local exercises = { Alliance = { 13828, 13835, 13837 }, Horde = { 13829, 13838, 13839 },
    Either = { { 13828, 13829 }, { 13835, 13838 }, { 13837, 13839 } } }
-- A Champion Rises has a separate ID for the first city represented.
local rises = { Alliance = { 13702, 13732, 13733, 13734, 13735 }, Horde = { 13736, 13737, 13738, 13739, 13740 } }
rises.Either = { rises.Alliance, rises.Horde }

local function opening(side)
    local section = step("Getting started", "GUIDE_TITLE_GETTING_STARTED",
        atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_GETTING_STARTED_TEXT", { factionLink(side, "quest", 13667, 13668), factionLink(side, "object", 194618, 194622) }),
        atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_GETTING_STARTED_TEXT"):format(factionLink(side, "quest", 13667, 13668), factionLink(side, "object", 194618, 194622)))
    section.completionAll = exercises[side or "Either"]
    return section
end
local function training(side)
    local section = step("From Aspirant to Champion", "GUIDE_ARGENT_TOURNAMENT_ASPIRANT_CHAMPION",
        atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_ASPIRANT_CHAMPION_TEXT"):format(factionLink(side, "quest", 13672, 13678), factionLink(side, "quest", 13679, 13680)),
        atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_ASPIRANT_CHAMPION_TEXT"):format(factionLink(side, "quest", 13672, 13678), factionLink(side, "quest", 13679, 13680)))
    section.completionStep = rises[side or "Either"]
    return section
end
local earn = step("Earning Champion's Seals", "GUIDE_ARGENT_TOURNAMENT_EARNING_CHAMPIONS_SEALS",
    atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_EARNING_CHAMPIONS_SEALS_TEXT"):format(seal),
    atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_EARNING_CHAMPIONS_SEALS_TEXT"):format(seal))

local function register(id, spell, side, unlock, cost, englishCost, alternatives)
    local route = atlas.journalVendorRoutes[id]
    if not route or route[1] ~= spell then return end
    local merchant = atlas.journalVendorWaypoints[route[2]]
    local points = { mariel }
    for _, location in ipairs(merchant[5]) do
        local npc, map, x, y, name, englishName = unpack(location)
        points[#points + 1] = { npc = npc, map = map, x = x, y = y, npcName = name,
            englishNpcName = englishName, boss = name, englishBoss = englishName,
            place = merchant[3], englishPlace = merchant[4] }
    end
    local seller = "{npc:2}"
    if alternatives then
        local names = {}
        for i = 2, #points do names[#names + 1] = "{npc:" .. i .. "}" end
        seller = table.concat(names, "\n")
    end
    local purchase = step("Where to buy", "GUIDE_ARGENT_TOURNAMENT_WHERE_BUY",
        (alternatives and atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_VISIT_UNLOCKED_CITY_QUARTERMASTER_EACH_CHARGES"):format(cost, seller)
            or atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_WHERE_BUY_TEXT"):format(seller, cost)),
        (alternatives and atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_VISIT_UNLOCKED_CITY_QUARTERMASTER_EACH_CHARGES"):format(englishCost, seller)
            or atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_WHERE_BUY_TEXT"):format(seller, englishCost)))
    -- A faction-restricted mount can be granted by its opposite-faction counterpart.
    if not side then purchase.completionMount = id end
    atlas.mountGuides[id] = { spell = spell, points = points, sections = { opening(side), training(side), unlock, earn, purchase } }
end

-- Each city sells two different mounts once its tournament representative is unlocked.
local cities = {
    { "Alliance", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_STORMWIND"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_STORMWIND"), 294, 63232, 321, 65640, 2781 },
    { "Alliance", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_IRONFORGE"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_IRONFORGE"), 296, 63636, 324, 65643, 2780 },
    { "Alliance", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_DARNASSUS"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_DARNASSUS"), 297, 63637, 319, 65638, 2777 },
    { "Alliance", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_GNOMEREGAN"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_GNOMEREGAN"), 298, 63638, 323, 65642, 2779 },
    { "Alliance", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_EXODAR"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_EXODAR"), 299, 63639, 318, 65637, 2778 },
    { "Horde", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_ORGRIMMAR"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_ORGRIMMAR"), 300, 63640, 327, 65646, 2783 },
    { "Horde", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_SENJIN"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_SENJIN"), 295, 63635, 325, 65644, 2784 },
    { "Horde", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_THUNDER_BLUFF"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_THUNDER_BLUFF"), 301, 63641, 322, 65641, 2786 },
    { "Horde", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_SILVERMOON_CITY"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_SILVERMOON_CITY"), 302, 63642, 320, 65639, 2785 },
    { "Horde", atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_UNDERCITY"), atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_UNDERCITY"), 303, 63643, 326, 65645, 2787 },
}
for _, city in ipairs(cities) do
    local side, name, englishName, first, firstSpell, second, secondSpell, champion = unpack(city)
    local unlock = step("Unlock the city quartermaster", "GUIDE_ARGENT_TOURNAMENT_UNLOCK_CITY_QUARTERMASTER",
        atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_UNLOCK_CITY_QUARTERMASTER_TEXT"):format(name),
        atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_UNLOCK_CITY_QUARTERMASTER_TEXT"):format(englishName))
    unlock.completionAchievement = champion
    register(first, firstSpell, side, unlock, "100 × " .. seal, "100 × " .. seal)
    register(second, secondSpell, side, unlock, atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_5_GOLD_500_BEFORE_REPUTATION_DISCOUNTS"):format(seal),
        atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_5_GOLD_500_BEFORE_REPUTATION_DISCOUNTS"):format(seal))
end

local chooseCity = step("Choose a city", "GUIDE_ARGENT_TOURNAMENT_CHOOSE_CITY",
    atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_CHOOSE_CITY_TEXT"),
    atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_CHOOSE_CITY_TEXT"))
chooseCity.completionStep = rises.Either
register(305, 63844, nil, chooseCity, "150 × " .. seal, "150 × " .. seal, true)

local function pavilion(side, faction, ground, groundSpell, flying, flyingSpell)
    local token = "{faction:" .. faction .. "}"
    local unlock = step("Reach Exalted", "GUIDE_SHARED_REACH_EXALTED",
        atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_REACH_EXALTED_TEXT"):format(token),
        atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_REACH_EXALTED_TEXT"):format(token))
    unlock.completionAchievement = side == "Alliance" and 3676 or 3677
    register(ground, groundSpell, side, unlock, "100 × " .. seal, "100 × " .. seal)
    register(flying, flyingSpell, side, unlock, "150 × " .. seal, "150 × " .. seal)
end
pavilion("Alliance", 1094, 331, 66090, 329, 66087)
pavilion("Horde", 1124, 332, 66091, 330, 66088)

local function crusader(paladin)
    local section = step("Earn the Crusader title", "GUIDE_ARGENT_TOURNAMENT_EARN_CRUSADER_TITLE",
        atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_EARN_CRUSADER_TITLE_TEXT")
            .. (paladin and atlas.localizedField("GUIDE_ARGENT_TOURNAMENT_EARN_CRUSADER_TITLE_TEXT_2") or ""),
        atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_EARN_CRUSADER_TITLE_TEXT")
            .. (paladin and atlas.localeText("enUS", "GUIDE_ARGENT_TOURNAMENT_EARN_CRUSADER_TITLE_TEXT_2") or ""))
    section.completionAchievement = { 2817, 2816 }
    return section
end
register(338, 66906, nil, crusader(true), "100 × " .. seal, "100 × " .. seal)
register(341, 67466, nil, crusader(false), "100 × " .. seal, "100 × " .. seal)
