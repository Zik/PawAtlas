local _, atlas = ...
local npcNames = atlas.referenceNames.npc

local function point(map, x, y, name, englishName, npc)
    local place = atlas.sourceUiMaps[map]
    return { map = map, x = x / 100, y = y / 100, place = place[1], englishPlace = place[2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName }
end

local function step(achievement, key, titleKey, text, englishText)
    return { key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), text = text, englishText = englishText,
        completionAchievement = achievement, liveProgress = achievement and true or nil }
end

-- https://www.wowhead.com/achievement=15035 (four, not all nine)
-- https://www.icy-veins.com/wow/on-the-offensive-achievement-guide-for-multiple-shadowlands-mounts
-- https://www.wowhead.com/npc=179321/duchess-mynx
local function assault(id, spell)
    local points = { point(1961, 63.5, 23.3, npcNames[179321][1], npcNames[179321][2], 179321) }
    local function locations(name, english, coords)
        local tags = {}
        for _, xy in ipairs(coords) do
            points[#points + 1] = point(1543, xy[1], xy[2], name, english)
            tags[#tags + 1] = "{point:" .. #points .. "}"
        end
        return table.concat(tags, " ")
    end
    local parasol = locations(atlas.localizedField("GUIDE_CHALLENGE_PARASOL"), atlas.localeText("enUS", "GUIDE_CHALLENGE_PARASOL"), { {31.9,42.5}, {35.2,43.5}, {39.8,40.7} })
    local wall = locations(atlas.localizedField("GUIDE_CHALLENGE_RAMPART_CACHE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_RAMPART_CACHE"), {
        {27.7,61.6}, {30,65}, {30.3,55.8}, {32.8,65}, {33.5,70.4}, {33.8,57.4}, {34,61.6} })
    local rift = locations(atlas.localizedField("GUIDE_CHALLENGE_RIFT_CACHE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_RIFT_CACHE"), {
        {20,47}, {25,49}, {29,42}, {26,37}, {23,35}, {25,27}, {19,33}, {20,29}, {24,36}, {22,46} })
    atlas.mountGuides[id] = { spell = spell, points = points, sections = {
        step(15000, "Four assaults", "GUIDE_CHALLENGE_FOUR_ASSAULTS",
            atlas.localizedField("GUIDE_CHALLENGE_FOUR_ASSAULTS_TEXT"),
            atlas.localeText("enUS", "GUIDE_CHALLENGE_FOUR_ASSAULTS_TEXT")),
        step(15041, "Dance at the forges", "GUIDE_CHALLENGE_DANCE_FORGES",
            atlas.localizedField("GUIDE_CHALLENGE_DANCE_FORGES_TEXT"):format(parasol),
            atlas.localeText("enUS", "GUIDE_CHALLENGE_DANCE_FORGES_TEXT"):format(parasol)),
        step(15043, "Objects from the portal", "GUIDE_CHALLENGE_OBJECTS_PORTAL",
            atlas.localizedField("GUIDE_CHALLENGE_OBJECTS_PORTAL_TEXT"),
            atlas.localeText("enUS", "GUIDE_CHALLENGE_OBJECTS_PORTAL_TEXT")),
        step(15039, "Rampart caches", "GUIDE_CHALLENGE_RAMPART_CACHES",
            atlas.localizedField("GUIDE_CHALLENGE_RAMPART_CACHES_TEXT"):format(wall),
            atlas.localeText("enUS", "GUIDE_CHALLENGE_RAMPART_CACHES_TEXT"):format(wall)),
        step(15001, "Rift caches", "GUIDE_CHALLENGE_RIFT_CACHES",
            atlas.localizedField("GUIDE_CHALLENGE_RIFT_CACHES_TEXT"):format(rift),
            atlas.localeText("enUS", "GUIDE_CHALLENGE_RIFT_CACHES_TEXT"):format(rift)),
    } }
end
assault(1491, 353873)
assault(1497, 353885)
assault(1436, 343550)
assault(1486, 353858)

-- https://www.wowhead.com/guide/the-war-within/revisited-horrific-visions-masks-strategy
-- Revisited mask quest starters differ from the original BfA items.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/ExpansionFeatures.lua
local function questStep(quests, ...)
    local section = step(nil, ...)
    section.completionStep = quests
    return section
end

local function visions()
    return {
        point(2339, 34.7, 68.8, atlas.localizedField("GUIDE_CHALLENGE_SORIDORMIS_CAMP"), atlas.localeText("enUS", "GUIDE_CHALLENGE_SORIDORMIS_CAMP")),
        point(2339, 42.5, 28.4, npcNames[238129][1], npcNames[238129][2], 238129),
    }
end

local eight = visions()
eight[3] = point(2404, 71, 70, atlas.localizedField("GUIDE_CHALLENGE_OLD_TOWN_CANAL"), atlas.localeText("enUS", "GUIDE_CHALLENGE_OLD_TOWN_CANAL"))
eight[4] = point(2404, 55.8, 75.2, npcNames[241698][1], npcNames[241698][2], 241698)
eight[5] = point(2403, 54.7, 79, npcNames[241702][1], npcNames[241702][2], 241702)
atlas.mountGuides[2500] = { spell = 1218314, points = eight, sections = {
    questStep(86155, "Your first mask", "GUIDE_CHALLENGE_FIRST_MASK",
        atlas.localizedField("GUIDE_2500_TEXT_START_QUEST_86706_NPC_2_POINT_2"),
        atlas.localeText("enUS", "GUIDE_2500_TEXT_START_QUEST_86706_NPC_2_POINT_2")),
    { key = "Four district masks", title = atlas.localizedField("GUIDE_TITLE_FOUR_DISTRICT_MASKS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FOUR_DISTRICT_MASKS"),
        completionAll = {86151, 86152, 86153, 86154},
        text = atlas.localizedField("GUIDE_2500_FOUR_DISTRICT_MASKS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_2500_FOUR_DISTRICT_MASKS_TEXT") },
    questStep(88903, "Stormwind canal", "GUIDE_CHALLENGE_STORMWIND_CANAL",
        atlas.localizedField("GUIDE_2500_TEXT_MASK_ACTIVE_KILL_CASTERS_CANAL_BETWEEN_TRADE"),
        atlas.localeText("enUS", "GUIDE_2500_TEXT_MASK_ACTIVE_KILL_CASTERS_CANAL_BETWEEN_TRADE")),
    questStep(88652, "Shards from both cities", "GUIDE_CHALLENGE_SHARDS_CITIES",
        atlas.localizedField("GUIDE_2500_TEXT_KEEP_MASK_ACTIVE_CITIES_STORMWIND_CLICK_WANTED"),
        atlas.localeText("enUS", "GUIDE_2500_TEXT_KEEP_MASK_ACTIVE_CITIES_STORMWIND_CLICK_WANTED")),
    questStep(86801, "Leave no enemy alive", "GUIDE_CHALLENGE_LEAVE_NO_ENEMY_ALIVE",
        atlas.localizedField("GUIDE_2500_TEXT_ITEM_235414_FINISH_FIVE_OBJECTIVES_KILL_EVERY"),
        atlas.localeText("enUS", "GUIDE_2500_TEXT_ITEM_235414_FINISH_FIVE_OBJECTIVES_KILL_EVERY")),
    step(41964, "Eight-mask Stormwind", "GUIDE_CHALLENGE_EIGHT_MASK_STORMWIND",
        atlas.localizedField("GUIDE_2500_EIGHT_MASK_STORMWIND_TEXT"),
        atlas.localeText("enUS", "GUIDE_2500_EIGHT_MASK_STORMWIND_TEXT")),
    step(41965, "Eight-mask Orgrimmar", "GUIDE_CHALLENGE_EIGHT_MASK_ORGRIMMAR",
        atlas.localizedField("GUIDE_2500_EIGHT_MASK_ORGRIMMAR_TEXT"),
        atlas.localeText("enUS", "GUIDE_2500_EIGHT_MASK_ORGRIMMAR_TEXT")),
} }

-- https://www.wowhead.com/achievement=41929 and https://www.wowhead.com/achievement=13994
local routes = visions()
routes[3] = point(2339, 35.2, 68.6, npcNames[238136][1], npcNames[238136][2], 238136)
atlas.mountGuides[1282] = { spell = 305182, points = routes, sections = {
    step(41929, "Dornogal route", "GUIDE_CHALLENGE_DORNOGAL_ROUTE",
        atlas.localizedField("GUIDE_1282_DORNOGAL_ROUTE_TEXT"),
        atlas.localeText("enUS", "GUIDE_1282_DORNOGAL_ROUTE_TEXT")),
    step(13994, "Chamber of Heart route", "GUIDE_CHALLENGE_CHAMBER_HEART_ROUTE",
        atlas.localizedField("GUIDE_1282_CHAMBER_HEART_ROUTE_TEXT"),
        atlas.localeText("enUS", "GUIDE_1282_CHAMBER_HEART_ROUTE_TEXT")),
} }

-- https://www.wowhead.com/guide/garrisons/shipyard
-- https://www.wowhead.com/mission=615/its-a-boat-its-a-plane-its-just-a-riverbeast
atlas.mountGuides[631] = { spell = 171826, points = {
    point(539, 28.2, 11.6, npcNames[93822][1], npcNames[93822][2], 93822),
    point(525, 42.1, 71, npcNames[94789][1], npcNames[94789][2], 94789),
}, sections = {
    questStep({38253, 38567, 40418, 40417}, "War council", "GUIDE_CHALLENGE_WAR_COUNCIL",
        atlas.localizedField("GUIDE_631_TEXT_START_TANAAN_INVASION_CAMPAIGN_LEVEL_3_GARRISON"),
        atlas.localeText("enUS", "GUIDE_631_TEXT_START_TANAAN_INVASION_CAMPAIGN_LEVEL_3_GARRISON")),
    questStep({39067, 39245}, "Expand your fleet", "GUIDE_CHALLENGE_EXPAND_FLEET",
        atlas.localizedField("GUIDE_631_TEXT_FINISH_SHIPYARD_TUTORIAL_BREAK_FIRST_BLOCKADE_LEVEL"),
        atlas.localeText("enUS", "GUIDE_631_TEXT_FINISH_SHIPYARD_TUTORIAL_BREAK_FIRST_BLOCKADE_LEVEL")),
} }

-- https://www.icy-veins.com/wow/news/the-breakers-song-guide/
-- https://trueendgame.com/breakers-song/
-- https://www.wowhead.com/achievement=41046/clean-up-on-isle-siren
atlas.mountGuides[2332] = { spell = 472752, points = {
    point(2339, 41.8, 26.1, npcNames[232132][1], npcNames[232132][2], 232132),
    point(2339, 72.5, 5.3, atlas.localizedField("GUIDE_CHALLENGE_ZEPPELIN"), atlas.localeText("enUS", "GUIDE_CHALLENGE_ZEPPELIN")),
    point(2369, 69.3, 42.9, atlas.localizedField("GUIDE_CHALLENGE_COMMAND_MAP"), atlas.localeText("enUS", "GUIDE_CHALLENGE_COMMAND_MAP")),
    point(2369, 34.2, 65, atlas.localizedField("GUIDE_CHALLENGE_NERATHOR_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_NERATHOR_CAVE_ENTRANCE")),
    point(2369, 63.4, 76.9, atlas.localizedField("GUIDE_CHALLENGE_GRAVESLUDGE_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_GRAVESLUDGE_CAVE_ENTRANCE")),
    point(2369, 45.3, 57.7, atlas.localizedField("GUIDE_CHALLENGE_STALAGNAROK_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_STALAGNAROK_CAVE_ENTRANCE")),
    point(2369, 69.2, 49.2, npcNames[227815][1], npcNames[227815][2], 227815),
    point(2369, 43.9, 23, atlas.localizedField("GUIDE_SHARED_FORGOTTEN_VAULT_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_FORGOTTEN_VAULT_ENTRANCE")),
    point(2369, 63.8, 87.2, nil, nil, 230137),
    point(2369, 32.4, 74.1, nil, nil, 227545),
    point(2369, 62.2, 90.9, nil, nil, 229852),
    point(2369, 56.6, 84.6, nil, nil, 229853),
    point(2369, 60.5, 89, nil, nil, 228580),
    point(2369, 66.4, 85.5, nil, nil, 228583),
    point(2369, 65.8, 42, atlas.localizedField("GUIDE_CHALLENGE_CITRINE_VENDOR"), atlas.localeText("enUS", "GUIDE_CHALLENGE_CITRINE_VENDOR")),
}, sections = {
    step(41045, "Expedition from Dornogal", "GUIDE_CHALLENGE_EXPEDITION_DORNOGAL",
        atlas.localizedField("GUIDE_2332_EXPEDITION_DORNOGAL_TEXT"),
        atlas.localeText("enUS", "GUIDE_2332_EXPEDITION_DORNOGAL_TEXT")),
    { key = "Invasions and rare targets", title = atlas.localizedField("GUIDE_TITLE_INVASIONS_RARE_TARGETS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_INVASIONS_RARE_TARGETS"),
        completionAllAchievements = {41042, 41046}, liveProgress = true,
        text = atlas.localizedField("GUIDE_2332_INVASIONS_RARE_TARGETS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_2332_INVASIONS_RARE_TARGETS_TEXT") },
    step(41043, "Fund the excavations", "GUIDE_CHALLENGE_FUND_EXCAVATIONS",
        atlas.localizedField("GUIDE_2332_FUND_EXCAVATIONS_TEXT"),
        atlas.localeText("enUS", "GUIDE_2332_FUND_EXCAVATIONS_TEXT")),
    step(41131, "Follow the wind", "GUIDE_CHALLENGE_FOLLOW_WIND",
        atlas.localizedField("GUIDE_2332_FOLLOW_WIND_TEXT"),
        atlas.localeText("enUS", "GUIDE_2332_FOLLOW_WIND_TEXT")),
    step(41050, "Twelve citrines", "GUIDE_CHALLENGE_TWELVE_CITRINES",
        atlas.localizedField("GUIDE_2332_TWELVE_CITRINES_TEXT"),
        atlas.localeText("enUS", "GUIDE_2332_TWELVE_CITRINES_TEXT")),
} }

-- https://www.icy-veins.com/wow/torghast-score-system-guide
local function flawless(id, spell, layer, meta, reward)
    local score = step(meta, "How to reach 200 points", "GUIDE_CHALLENGE_HOW_REACH_200_POINTS",
        atlas.localizedField("GUIDE_CHALLENGE_HOW_REACH_200_POINTS_TEXT"):format(meta, layer, reward),
        atlas.localeText("enUS", "GUIDE_CHALLENGE_HOW_REACH_200_POINTS_TEXT"):format(meta, layer, reward))
    atlas.mountGuides[id] = { spell = spell, sections = { score } }
end
flawless(1416, 339956, 12, 15089, 186655)
flawless(1564, 363297, 16, 15322, 188736)

-- https://wago.tools/db2/Criteria?build=12.1.7.71240
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
-- The client identifies each criterion by a hidden quest (type 27).
-- The world object is a different ID, used only for the link and label.
local function treasures(guide, achievement)
    local sections, points = guide.sections, guide.points
    return function(criterion, quest, object, map, x, y, ru, en, hint, englishHint)
        local index = #points + 1
        points[index] = point(map, x, y, ru, en)
        atlas.referenceNames.object[object] = { ru, en }
        local link = ("{object:%d} {point:%d}. "):format(object, index)
        sections[#sections + 1] = {
            key = "treasure:" .. object, title = ru, englishTitle = en, point = index,
            hint = hint, englishHint = englishHint, text = link .. hint, englishText = link .. englishHint,
            liveProgress = true, completionCriterion = { achievement = achievement, id = criterion, asset = quest },
        }
    end
end

-- https://www.wowhead.com/achievement=15099/treasures-of-korthia
-- https://www.icy-veins.com/wow/breaking-the-chains-achievement-guide-how-to-get-the-hand-of-salaranga-mount
local korthia = {
    spell = 354355, sections = {}, points = {},
    collection = {
        key = "collection:intro", title = atlas.localizedField("GUIDE_TITLE_TREASURES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TREASURES"),
        introText = atlas.localizedField("GUIDE_CHALLENGE_TREASURES_TEXT"),
        englishIntroText = atlas.localeText("enUS", "GUIDE_CHALLENGE_TREASURES_TEXT"),
        groups = {
            { key = "collection:cliffs", first = 1, last = 4, title = atlas.localizedField("GUIDE_TITLE_CLIFFS_CAVE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLIFFS_CAVE") },
            { key = "collection:access", first = 5, last = 8, title = atlas.localizedField("GUIDE_TITLE_SPECIAL_ACCESS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SPECIAL_ACCESS") },
            { key = "collection:maw", first = 9, last = 10, titleMap = 1543, title = atlas.sourceUiMaps[1543][1], englishTitle = atlas.sourceUiMaps[1543][2] },
        },
    },
}
atlas.mountGuides[1504] = korthia
local treasure = treasures(korthia, 15099)
treasure(52236, 64222, 369148, 1961, 38.3, 42.8, atlas.localizedField("GUIDE_CHALLENGE_GLITTERING_NEST_MATERIAL"), atlas.localeText("enUS", "GUIDE_CHALLENGE_GLITTERING_NEST_MATERIAL"),
    atlas.localizedField("GUIDE_CHALLENGE_GLITTERING_NEST_MATERIAL_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_GLITTERING_NEST_MATERIAL_TEXT"))
treasure(52238, 64238, 369172, 1961, 52.9, 14.7, atlas.localizedField("GUIDE_CHALLENGE_LOST_MEMENTO"), atlas.localeText("enUS", "GUIDE_CHALLENGE_LOST_MEMENTO"),
    atlas.localizedField("GUIDE_CHALLENGE_LOST_MEMENTO_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_LOST_MEMENTO_TEXT"))
treasure(52241, 64244, 369194, 1961, 29.5, 53.5, atlas.localizedField("GUIDE_CHALLENGE_ANIMA_LADEN_EGG"), atlas.localeText("enUS", "GUIDE_CHALLENGE_ANIMA_LADEN_EGG"),
    atlas.localizedField("GUIDE_CHALLENGE_ANIMA_LADEN_EGG_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_ANIMA_LADEN_EGG_TEXT"))
treasure(52245, 64264, 369225, 1961, 40.1, 59, atlas.localizedField("GUIDE_CHALLENGE_INFESTED_VESTIGE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_INFESTED_VESTIGE"),
    atlas.localizedField("GUIDE_CHALLENGE_INFESTED_VESTIGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_INFESTED_VESTIGE_TEXT"))
treasure(52237, 64234, 369149, 1961, 68.9, 29.9, atlas.localizedField("GUIDE_CHALLENGE_FORGOTTEN_FEATHER"), atlas.localeText("enUS", "GUIDE_CHALLENGE_FORGOTTEN_FEATHER"),
    atlas.localizedField("GUIDE_CHALLENGE_FORGOTTEN_FEATHER_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_FORGOTTEN_FEATHER_TEXT"))
treasure(52240, 64241, 369183, 1961, 47.5, 29.2, atlas.localizedField("GUIDE_CHALLENGE_DISLODGED_NEST"), atlas.localeText("enUS", "GUIDE_CHALLENGE_DISLODGED_NEST"),
    atlas.localizedField("GUIDE_CHALLENGE_DISLODGED_NEST_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_DISLODGED_NEST_TEXT"))
treasure(52242, 64252, 369204, 1961, 50.47, 84.38, atlas.localizedField("GUIDE_CHALLENGE_DISPLACED_RELIC"), atlas.localeText("enUS", "GUIDE_CHALLENGE_DISPLACED_RELIC"),
    atlas.localizedField("GUIDE_CHALLENGE_DISPLACED_RELIC_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_DISPLACED_RELIC_TEXT"))
treasure(52246, 64268, 369232, 1961, 45.3, 67.1, atlas.localizedField("GUIDE_CHALLENGE_OFFERING_BOX"), atlas.localeText("enUS", "GUIDE_CHALLENGE_OFFERING_BOX"),
    atlas.localizedField("GUIDE_CHALLENGE_OFFERING_BOX_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_OFFERING_BOX_TEXT"))
treasure(52243, 64256, 369216, 1543, 66.07, 48.31, atlas.localizedField("GUIDE_CHALLENGE_HELSWORN_CHEST"), atlas.localeText("enUS", "GUIDE_CHALLENGE_HELSWORN_CHEST"),
    atlas.localizedField("GUIDE_CHALLENGE_HELSWORN_CHEST_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_HELSWORN_CHEST_TEXT"))
treasure(52244, 64261, 369224, 1543, 66.5, 62.2, atlas.localizedField("GUIDE_CHALLENGE_JEWELED_HEART_EZEKIEL"), atlas.localeText("enUS", "GUIDE_CHALLENGE_JEWELED_HEART_EZEKIEL"),
    atlas.localizedField("GUIDE_CHALLENGE_JEWELED_HEART_EZEKIEL_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_JEWELED_HEART_EZEKIEL_TEXT"))

korthia.points[11] = point(1961, 42.72, 59.59, atlas.localizedField("GUIDE_CHALLENGE_INFESTED_VESTIGE_CAVE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_INFESTED_VESTIGE_CAVE"))
korthia.points[12] = point(1961, 63.8, 28.9, atlas.localizedField("GUIDE_CHALLENGE_GLIDE_FEATHER"), atlas.localeText("enUS", "GUIDE_CHALLENGE_GLIDE_FEATHER"))
korthia.points[13] = point(1961, 44.11, 30.9, atlas.localizedField("GUIDE_CHALLENGE_MOTH"), atlas.localeText("enUS", "GUIDE_CHALLENGE_MOTH"))
korthia.points[14] = point(1961, 47.4, 78.3, atlas.localizedField("GUIDE_CHALLENGE_START_DEBRIS_PATH"), atlas.localeText("enUS", "GUIDE_CHALLENGE_START_DEBRIS_PATH"))
korthia.points[15] = point(1961, 43.55, 67.7, atlas.localizedField("GUIDE_CHALLENGE_KEY"), atlas.localeText("enUS", "GUIDE_CHALLENGE_KEY"))
korthia.points[16] = point(1961, 62.73, 22.56, npcNames[178257][1], npcNames[178257][2], 178257)
korthia.sections[11] = step(15099, "Access points", "GUIDE_CHALLENGE_ACCESS_POINTS",
    atlas.localizedField("GUIDE_CHALLENGE_ACCESS_POINTS_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_ACCESS_POINTS_TEXT"))
korthia.sections[12] = step(15069, "Codex", "GUIDE_CHALLENGE_CODEX",
    atlas.localizedField("GUIDE_CHALLENGE_CODEX_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_CODEX_TEXT"))
korthia.sections[13] = step(15035, "Assaults", "GUIDE_CHALLENGE_ASSAULTS",
    atlas.localizedField("GUIDE_CHALLENGE_ASSAULTS_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_ASSAULTS_TEXT"))
korthia.sections[14] = step(15054, "Events", "GUIDE_CHALLENGE_EVENTS",
    atlas.localizedField("GUIDE_CHALLENGE_EVENTS_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_EVENTS_TEXT"))

-- https://www.wowhead.com/guide/rare-spawn-treasure-locations-loot-zereth-mortis
-- https://www.wowhead.com/achievement=15331/treasures-of-zereth-mortis
-- Cave entrances use outdoor coordinates, not coordinates on interior maps.
local zereth = {
    spell = 359381, points = {}, sections = {},
    collection = {
        key = "collection:intro", title = atlas.localizedField("GUIDE_TITLE_TREASURES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TREASURES"),
        introText = atlas.localizedField("GUIDE_CHALLENGE_TREASURES_TEXT_2"),
        englishIntroText = atlas.localeText("enUS", "GUIDE_CHALLENGE_TREASURES_TEXT_2"),
        groups = {
            { key = "collection:heights", first = 1, last = 13, title = atlas.localizedField("GUIDE_TITLE_OUTDOOR_FINDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OUTDOOR_FINDS") },
            { key = "collection:puzzles", first = 14, last = 21, title = atlas.localizedField("GUIDE_TITLE_KEYS_PUZZLES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_KEYS_PUZZLES") },
            { key = "collection:research", first = 22, last = 27, title = atlas.localizedField("GUIDE_TITLE_RESEARCH_MACHINERY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RESEARCH_MACHINERY") },
        },
    },
}
atlas.mountGuides[1551] = zereth
treasure = treasures(zereth, 15331)
treasure(52965, 64667, 370140, 1970, 38.2, 37.2, atlas.localizedField("GUIDE_CHALLENGE_DAMAGED_JIRO_STASH"), atlas.localeText("enUS", "GUIDE_CHALLENGE_DAMAGED_JIRO_STASH"),
    atlas.localizedField("GUIDE_CHALLENGE_DAMAGED_JIRO_STASH_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_DAMAGED_JIRO_STASH_TEXT"))
treasure(52967, 65178, 373561, 1970, 67, 69.4, atlas.localizedField("GUIDE_SHARED_FORGOTTEN_PROTO_VAULT"), atlas.localeText("enUS", "GUIDE_SHARED_FORGOTTEN_PROTO_VAULT"),
    atlas.localizedField("GUIDE_CHALLENGE_FORGOTTEN_PROTO_VAULT_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_FORGOTTEN_PROTO_VAULT_TEXT"))
treasure(52969, 65441, 375272, 1970, 60.6, 30.8, atlas.localizedField("GUIDE_SHARED_MAWSWORN_CACHE"), atlas.localeText("enUS", "GUIDE_SHARED_MAWSWORN_CACHE"),
    atlas.localizedField("GUIDE_CHALLENGE_MAWSWORN_CACHE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_MAWSWORN_CACHE_TEXT"))
treasure(52970, 65447, 375281, 1970, 37.9, 65.2, atlas.localizedField("GUIDE_CHALLENGE_STOLEN_RELIC"), atlas.localeText("enUS", "GUIDE_CHALLENGE_STOLEN_RELIC"),
    atlas.localizedField("GUIDE_CHALLENGE_STOLEN_RELIC_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_STOLEN_RELIC_TEXT"))
treasure(53016, 65487, 375376, 1970, 51.6, 9.9, atlas.localizedField("GUIDE_CHALLENGE_FALLEN_VAULT"), atlas.localeText("enUS", "GUIDE_CHALLENGE_FALLEN_VAULT"),
    atlas.localizedField("GUIDE_CHALLENGE_FALLEN_VAULT_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_FALLEN_VAULT_TEXT"))
treasure(53017, 65480, 375369, 1970, 39, 73.2, atlas.localizedField("GUIDE_CHALLENGE_GNAWED_VALISE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_GNAWED_VALISE"),
    atlas.localizedField("GUIDE_CHALLENGE_GNAWED_VALISE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_GNAWED_VALISE_TEXT"))
treasure(53052, 65503, 375405, 1970, 49.8, 87.3, atlas.localizedField("GUIDE_CHALLENGE_FILCHED_ARTIFACT"), atlas.localeText("enUS", "GUIDE_CHALLENGE_FILCHED_ARTIFACT"),
    atlas.localizedField("GUIDE_CHALLENGE_FILCHED_ARTIFACT_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_FILCHED_ARTIFACT_TEXT"))
treasure(53056, 65536, 375422, 1970, 35.2, 44.1, atlas.localizedField("GUIDE_CHALLENGE_OVERGROWN_PROTOFRUIT"), atlas.localeText("enUS", "GUIDE_CHALLENGE_OVERGROWN_PROTOFRUIT"),
    atlas.localizedField("GUIDE_CHALLENGE_OVERGROWN_PROTOFRUIT_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_OVERGROWN_PROTOFRUIT_TEXT"))
treasure(53062, 65537, 375423, 1970, 34.8, 56.1, atlas.localizedField("GUIDE_CHALLENGE_OFFERING_FIRST_ONES"), atlas.localeText("enUS", "GUIDE_CHALLENGE_OFFERING_FIRST_ONES"),
    atlas.localizedField("GUIDE_CHALLENGE_OFFERING_FIRST_ONES_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_OFFERING_FIRST_ONES_TEXT"))
treasure(53063, 65540, 375478, 1970, 46.6, 31, atlas.localizedField("GUIDE_CHALLENGE_PROTOMINERAL_EXTRACTOR"), atlas.localeText("enUS", "GUIDE_CHALLENGE_PROTOMINERAL_EXTRACTOR"),
    atlas.localizedField("GUIDE_CHALLENGE_PROTOMINERAL_EXTRACTOR_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_PROTOMINERAL_EXTRACTOR_TEXT"))
treasure(53064, 65542, 375481, 1970, 60.8, 42.9, atlas.localizedField("GUIDE_CHALLENGE_PILFERED_CURIO"), atlas.localeText("enUS", "GUIDE_CHALLENGE_PILFERED_CURIO"),
    atlas.localizedField("GUIDE_CHALLENGE_PILFERED_CURIO_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_PILFERED_CURIO_TEXT"))
treasure(53065, 65543, 375483, 1970, 34, 67.6, atlas.localizedField("GUIDE_CHALLENGE_STOLEN_SCROLL"), atlas.localeText("enUS", "GUIDE_CHALLENGE_STOLEN_SCROLL"),
    atlas.localizedField("GUIDE_CHALLENGE_STOLEN_SCROLL_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_STOLEN_SCROLL_TEXT"))
treasure(53067, 65546, 375485, 1970, 52.8, 71.4, atlas.localizedField("GUIDE_CHALLENGE_PROTOFLORA_HARVESTER"), atlas.localeText("enUS", "GUIDE_CHALLENGE_PROTOFLORA_HARVESTER"),
    atlas.localizedField("GUIDE_CHALLENGE_PROTOFLORA_HARVESTER_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_PROTOFLORA_HARVESTER_TEXT"))
treasure(52887, 65173, 373543, 1970, 58.9, 77, atlas.localizedField("GUIDE_CHALLENGE_LIBRARY_VAULT"), atlas.localeText("enUS", "GUIDE_CHALLENGE_LIBRARY_VAULT"),
    atlas.localizedField("GUIDE_CHALLENGE_LIBRARY_VAULT_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_LIBRARY_VAULT_TEXT"))
treasure(52964, 64545, 369757, 1970, 58.8, 73.1, atlas.localizedField("GUIDE_CHALLENGE_SUBMERGED_CHEST"), atlas.localeText("enUS", "GUIDE_CHALLENGE_SUBMERGED_CHEST"),
    atlas.localizedField("GUIDE_CHALLENGE_SUBMERGED_CHEST_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_SUBMERGED_CHEST_TEXT"))
treasure(52966, 65175, 373548, 1970, 58.02, 44.55, atlas.localizedField("GUIDE_CHALLENGE_TEMPLATE_ARCHIVE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_TEMPLATE_ARCHIVE"),
    atlas.localizedField("GUIDE_CHALLENGE_TEMPLATE_ARCHIVE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_TEMPLATE_ARCHIVE_TEXT"))
treasure(52968, 65270, 374976, 1970, 52.7, 63, atlas.localizedField("GUIDE_CHALLENGE_SYMPHONIC_VAULT"), atlas.localeText("enUS", "GUIDE_CHALLENGE_SYMPHONIC_VAULT"),
    atlas.localizedField("GUIDE_CHALLENGE_SYMPHONIC_VAULT_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_SYMPHONIC_VAULT_TEXT"))
treasure(53018, 65465, 375354, 1970, 60, 18, atlas.localizedField("GUIDE_CHALLENGE_DOMINATION_CACHE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_DOMINATION_CACHE"),
    atlas.localizedField("GUIDE_CHALLENGE_DOMINATION_CACHE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_DOMINATION_CACHE_TEXT"))
treasure(53054, 65489, 375382, 1970, 56.8, 64.2, atlas.localizedField("GUIDE_CHALLENGE_CRUSHED_SUPPLY_CRATE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_CRUSHED_SUPPLY_CRATE"),
    atlas.localizedField("GUIDE_CHALLENGE_CRUSHED_SUPPLY_CRATE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_CRUSHED_SUPPLY_CRATE_TEXT"))
treasure(53060, 65522, 375411, 1970, 53.6, 72.2, atlas.localizedField("GUIDE_CHALLENGE_MISTAKEN_OVOID"), atlas.localeText("enUS", "GUIDE_CHALLENGE_MISTAKEN_OVOID"),
    atlas.localizedField("GUIDE_CHALLENGE_MISTAKEN_OVOID_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_MISTAKEN_OVOID_TEXT"))
treasure(53066, 65545, 375484, 1970, 37.2, 78.2, atlas.localizedField("GUIDE_SHARED_GRATEFUL_BOON"), atlas.localeText("enUS", "GUIDE_SHARED_GRATEFUL_BOON"),
    atlas.localizedField("GUIDE_CHALLENGE_GRATEFUL_BOON_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_GRATEFUL_BOON_TEXT"))
treasure(53053, 65520, 375408, 1970, 61.2, 37.2, atlas.localizedField("GUIDE_CHALLENGE_ARCHITECTS_RESERVE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_ARCHITECTS_RESERVE"),
    atlas.localizedField("GUIDE_CHALLENGE_ARCHITECTS_RESERVE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_ARCHITECTS_RESERVE_TEXT"))
treasure(53061, 65523, 375413, 1970, 34.8, 69.9, atlas.localizedField("GUIDE_CHALLENGE_DROWNED_BROKER_SUPPLIES"), atlas.localeText("enUS", "GUIDE_CHALLENGE_DROWNED_BROKER_SUPPLIES"),
    atlas.localizedField("GUIDE_CHALLENGE_DROWNED_BROKER_SUPPLIES_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_DROWNED_BROKER_SUPPLIES_TEXT"))
treasure(53069, 65566, 375493, 1970, 63.61, 73.69, atlas.localizedField("GUIDE_CHALLENGE_RIPENED_PROTOPEAR"), atlas.localeText("enUS", "GUIDE_CHALLENGE_RIPENED_PROTOPEAR"),
    atlas.localizedField("GUIDE_CHALLENGE_RIPENED_PROTOPEAR_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_RIPENED_PROTOPEAR_TEXT"))
treasure(53068, 65565, 375492, 1970, 77.49, 58.23, atlas.localizedField("GUIDE_CHALLENGE_SYNTACTIC_VAULT"), atlas.localeText("enUS", "GUIDE_CHALLENGE_SYNTACTIC_VAULT"),
    atlas.localizedField("GUIDE_CHALLENGE_SYNTACTIC_VAULT_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_SYNTACTIC_VAULT_TEXT"))
treasure(53070, 65572, 375495, 1970, 49.6, 77.8, atlas.localizedField("GUIDE_CHALLENGE_UNDULATING_FOLIAGE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_UNDULATING_FOLIAGE"),
    atlas.localizedField("GUIDE_CHALLENGE_UNDULATING_FOLIAGE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_UNDULATING_FOLIAGE_TEXT"))
treasure(53071, 65573, 375496, 1970, 47.5, 95.2, atlas.localizedField("GUIDE_CHALLENGE_BUSHEL_PROGENITOR_PRODUCE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_BUSHEL_PROGENITOR_PRODUCE"),
    atlas.localizedField("GUIDE_CHALLENGE_BUSHEL_PROGENITOR_PRODUCE_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_BUSHEL_PROGENITOR_PRODUCE_TEXT"))

zereth.points[28] = point(1970, 33.8, 49.5, npcNames[181397][1], npcNames[181397][2], 181397)
zereth.points[29] = point(1970, 61.4, 51.5, npcNames[180630][1], npcNames[180630][2], 180630)
zereth.points[30] = point(1970, 63.2, 26, atlas.localizedField("GUIDE_CHALLENGE_DUNE_DOMINANCE_RARES"), atlas.localeText("enUS", "GUIDE_CHALLENGE_DUNE_DOMINANCE_RARES"))
zereth.points[31] = point(1970, 78.06, 53.39, atlas.localizedField("GUIDE_CHALLENGE_UNDER_PLATFORM"), atlas.localeText("enUS", "GUIDE_CHALLENGE_UNDER_PLATFORM"))
zereth.points[32] = point(1970, 76.92, 46.67, atlas.localizedField("GUIDE_CHALLENGE_NORTHERN_RUNE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_NORTHERN_RUNE"))
zereth.points[33] = point(1970, 81.26, 50.45, atlas.localizedField("GUIDE_CHALLENGE_BEHIND_NORTHERN_WALL"), atlas.localeText("enUS", "GUIDE_CHALLENGE_BEHIND_NORTHERN_WALL"))
zereth.points[34] = point(1970, 80.93, 56.26, atlas.localizedField("GUIDE_CHALLENGE_BEHIND_SOUTHERN_WALL"), atlas.localeText("enUS", "GUIDE_CHALLENGE_BEHIND_SOUTHERN_WALL"))
zereth.points[35] = point(1970, 77.05, 60.32, atlas.localizedField("GUIDE_CHALLENGE_SOUTHERN_RUNE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_SOUTHERN_RUNE"))
zereth.points[36] = point(1970, 76.31, 59.59, atlas.localizedField("GUIDE_CHALLENGE_SIXTH_RUNE_CAVE"), atlas.localeText("enUS", "GUIDE_CHALLENGE_SIXTH_RUNE_CAVE"))
zereth.sections[28] = step(15402, "Research", "GUIDE_CHALLENGE_RESEARCH",
    atlas.localizedField("GUIDE_CHALLENGE_RESEARCH_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_RESEARCH_TEXT"))
zereth.sections[29] = step(15407, "Synthesis", "GUIDE_CHALLENGE_SYNTHESIS",
    atlas.localizedField("GUIDE_CHALLENGE_SYNTHESIS_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_SYNTHESIS_TEXT"))
zereth.sections[30] = step(15392, "Dunes", "GUIDE_CHALLENGE_DUNES",
    atlas.localizedField("GUIDE_CHALLENGE_DUNES_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_DUNES_TEXT"))
zereth.sections[31] = step(15331, "Runes and locks", "GUIDE_CHALLENGE_RUNES_LOCKS",
    atlas.localizedField("GUIDE_CHALLENGE_RUNES_LOCKS_TEXT"),
    atlas.localeText("enUS", "GUIDE_CHALLENGE_RUNES_LOCKS_TEXT"))
