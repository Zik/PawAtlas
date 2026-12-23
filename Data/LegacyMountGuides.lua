local _, atlas = ...
local npcNames = atlas.referenceNames.npc

local function point(map, x, y, boss, englishBoss, place, englishPlace, npc, displayID, approximate, names)
    return { map = map, x = x, y = y, boss = boss, englishBoss = englishBoss,
        place = place, englishPlace = englishPlace, npc = npc, displayID = displayID, approximate = approximate,
        npcName = npc and (names and names[1] or boss), englishNpcName = npc and (names and names[2] or englishBoss) }
end

local function mapPoint(map, x, y, boss, englishBoss, ...)
    local zone = atlas.sourceUiMaps[map]
    return point(map, x, y, boss, englishBoss, zone[1], zone[2], ...)
end

-- https://www.wowhead.com/guide/a-guide-to-the-molten-front-and-respective-quests-58
-- https://www.wowhead.com/quest=29272/need-water-badly
-- https://www.wowhead.com/quest=29245/the-mysterious-seed
-- https://github.com/Questie/Questie/tree/v10.10.2/Database/Cata (NPC and object positions)
atlas.mountGuides[413] = {
    spell = 97359,
    points = {
        mapPoint(198, .272, .626, npcNames[52669][1], npcNames[52669][2], 52669),
        mapPoint(198, .275, .560, atlas.localizedField("GUIDE_LEGACY_NORDUNE_RIDGE_PORTAL"), atlas.localeText("enUS", "GUIDE_LEGACY_NORDUNE_RIDGE_PORTAL")),
        mapPoint(338, .470, .914, npcNames[52135][1], npcNames[52135][2], 52135),
        mapPoint(198, .435, .459, npcNames[40997][1], npcNames[40997][2], 40997),
        mapPoint(338, .456, .858, npcNames[52824][1], npcNames[52824][2], 52824),
        point(338, .519, .309, npcNames[53233][1], npcNames[53233][2], atlas.localizedField("GUIDE_LEGACY_MOLTEN_FLOW"), atlas.localeText("enUS", "GUIDE_LEGACY_MOLTEN_FLOW"), 53233),
        mapPoint(338, .516, .855, npcNames[52477][1], npcNames[52477][2], 52477),
        mapPoint(198, .268, .622, npcNames[52844][1], npcNames[52844][2], 52844),
        mapPoint(338, .682, .413, atlas.localizedField("GUIDE_LEGACY_DRUIDS_SOLAR_CORE"), atlas.localeText("enUS", "GUIDE_LEGACY_DRUIDS_SOLAR_CORE"), nil, nil, true),
        mapPoint(338, .507, .873, npcNames[52489][1], npcNames[52489][2], 52489),
        mapPoint(338, .535, .907, atlas.localizedField("GUIDE_LEGACY_UNGORO_SOIL"), atlas.localeText("enUS", "GUIDE_LEGACY_UNGORO_SOIL")),
        mapPoint(338, .444, .888, npcNames[53882][1], npcNames[53882][2], 53882),
        mapPoint(198, .261, .611, npcNames[52906][1], npcNames[52906][2], 52906),
        mapPoint(338, .469, .900, npcNames[53214][1], npcNames[53214][2], 53214),
        mapPoint(338, .441, .863, npcNames[53881][1], npcNames[53881][2], 53881),
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionFlag = { id = 25372 },
            account = false, liveProgress = true,
            text = atlas.localizedField("GUIDE_413_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_GETTING_STARTED_TEXT") },
        { key = "Defend the Sanctuary of Malorne", title = atlas.localizedField("GUIDE_TITLE_DEFEND_SANCTUARY_MALORNE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_SANCTUARY_MALORNE"),
            completionCriterion = { achievement = 5866, asset = 29198 },
            text = atlas.localizedField("GUIDE_413_DEFEND_SANCTUARY_MALORNE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_DEFEND_SANCTUARY_MALORNE_TEXT") },
        { key = "Open the portal", title = atlas.localizedField("GUIDE_TITLE_OPEN_PORTAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_PORTAL"),
            completionCriterion = { achievement = 5866, asset = 29201 },
            text = atlas.localizedField("GUIDE_413_OPEN_PORTAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_OPEN_PORTAL_TEXT") },
        { key = "Druids of the Talon", title = atlas.localizedField("GUIDE_TITLE_DRUIDS_TALON"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DRUIDS_TALON"),
            completionCriterion = { achievement = 5866, asset = 29181 },
            text = atlas.localizedField("GUIDE_413_DRUIDS_TALON_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_DRUIDS_TALON_TEXT") },
        { key = "Rescue Anren", title = atlas.localizedField("GUIDE_TITLE_RESCUE_ANREN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RESCUE_ANREN"),
            completionCriterion = { achievement = 5866, asset = 29272 },
            text = atlas.localizedField("GUIDE_413_RESCUE_ANREN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_RESCUE_ANREN_TEXT") },
        { key = "The Shadow Wardens", title = atlas.localizedField("GUIDE_TITLE_SHADOW_WARDENS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SHADOW_WARDENS"),
            completionCriterion = { achievement = 5866, asset = 29214 },
            text = atlas.localizedField("GUIDE_413_SHADOW_WARDENS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_SHADOW_WARDENS_TEXT") },
        { key = "Find the Crimson Lasher", title = atlas.localizedField("GUIDE_TITLE_FIND_CRIMSON_LASHER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_CRIMSON_LASHER"),
            completionCriterion = { achievement = 5866, asset = 29254 },
            text = atlas.localizedField("GUIDE_413_FIND_CRIMSON_LASHER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_FIND_CRIMSON_LASHER_TEXT") },
        { key = "Call the Ancients", title = atlas.localizedField("GUIDE_TITLE_CALL_ANCIENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CALL_ANCIENTS"),
            completionCriterion = { achievement = 5866, asset = 29283 },
            text = atlas.localizedField("GUIDE_413_CALL_ANCIENTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_CALL_ANCIENTS_TEXT") },
        { key = "Recruit the armorer", title = atlas.localizedField("GUIDE_TITLE_RECRUIT_ARMORER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RECRUIT_ARMORER"),
            completionCriterion = { achievement = 5866, asset = 29281 },
            text = atlas.localizedField("GUIDE_413_RECRUIT_ARMORER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_RECRUIT_ARMORER_TEXT") },
        { key = "Fill the moonwell", title = atlas.localizedField("GUIDE_TITLE_FILL_MOONWELL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FILL_MOONWELL"),
            completionCriterion = { achievement = 5866, asset = 29279 },
            text = atlas.localizedField("GUIDE_413_FILL_MOONWELL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_FILL_MOONWELL_TEXT") },
        { key = "Reward", title = atlas.localizedField("GUIDE_TITLE_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REWARD"), completionMount = 413,
            text = atlas.localizedField("GUIDE_413_REWARD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_413_REWARD_TEXT") },
    },
}

-- https://www.wowhead.com/guide/honeyback-hive-reputation-bee-mount-rewards
-- The hive (2395) and the bee's own growth (2398) use separate standings.
-- https://www.wowhead.com/faction=2398/honeyback-harvester
atlas.mountGuides[1013] = { spell = 259741,
    points = {
        mapPoint(942, .6926, .6418, npcNames[153393][1], npcNames[153393][2], 153393),
        mapPoint(942, .6293, .2658, atlas.localizedField("GUIDE_LEGACY_HONEYBACK_HIVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_HONEYBACK_HIVE_ENTRANCE")),
        mapPoint(942, .6320, .2844, atlas.localizedField("GUIDE_LEGACY_FIRST_JELLY_DEPOSIT"), atlas.localeText("enUS", "GUIDE_LEGACY_FIRST_JELLY_DEPOSIT")),
        mapPoint(942, .6042, .1852, npcNames[154154][1], npcNames[154154][2], 154154),
        mapPoint(942, .625, .263, npcNames[155745][1], npcNames[155745][2], 155745),
    },
    sections = {
        { key = "Choose a bee companion", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_BEE_COMPANION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_BEE_COMPANION"), completionPet = { 2442, 2404 },
            text = atlas.localizedField("GUIDE_1013_CHOOSE_BEE_COMPANION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1013_CHOOSE_BEE_COMPANION_TEXT") },
        { key = "Unlock the hive and feed the harvester", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_HIVE_FEED_HARVESTER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_HIVE_FEED_HARVESTER"),
            completionFriendship = { factionID = 2398, threshold = 1 },
            text = atlas.localizedField("GUIDE_1013_UNLOCK_HIVE_FEED_HARVESTER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1013_UNLOCK_HIVE_FEED_HARVESTER_TEXT") },
        { key = "Reach Exalted with Honeyback Hive", title = atlas.localizedField("GUIDE_TITLE_REACH_EXALTED_HONEYBACK_HIVE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_EXALTED_HONEYBACK_HIVE"),
            completionStanding = { factionID = 2395, rank = 8 },
            text = atlas.localizedField("GUIDE_1013_REACH_EXALTED_HONEYBACK_HIVE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1013_REACH_EXALTED_HONEYBACK_HIVE_TEXT") },
        { key = "Raise a mature harvester", title = atlas.localizedField("GUIDE_TITLE_RAISE_MATURE_HARVESTER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RAISE_MATURE_HARVESTER"),
            completionFriendship = { factionID = 2398, threshold = 10500 },
            text = atlas.localizedField("GUIDE_1013_RAISE_MATURE_HARVESTER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1013_RAISE_MATURE_HARVESTER_TEXT") },
        { key = "Leaving the Hive", title = atlas.localizedField("GUIDE_TITLE_LEAVING_HIVE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LEAVING_HIVE"), completionFlag = { id = 56108, account = false },
            text = atlas.localizedField("GUIDE_1013_LEAVING_HIVE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1013_LEAVING_HIVE_TEXT") },
    },
}

local function portal(map, x, y)
    return mapPoint(map, x, y, atlas.localizedField("OBJECT_239828"), atlas.localeText("enUS", "OBJECT_239828"))
end

-- https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-fishing-shack
-- https://warcraft.wiki.gg/wiki/Draenor_Angler
do
    local function fishingPoints()
        return {
            mapPoint(582, .539, .134, npcNames[77733][1], npcNames[77733][2], 77733),
            mapPoint(590, .381, .722, npcNames[79892][1], npcNames[79892][2], 79892),
        }
    end
    local shack = { key = "Fishing Shack", title = atlas.localizedField("GUIDE_TITLE_FISHING_SHACK"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FISHING_SHACK"), completionStep = { 36202, 36132 },
        text = atlas.localizedField("GUIDE_LEGACY_FISHING_SHACK_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_FISHING_SHACK_TEXT") }
    local upgrade = { key = "Level 3 Fishing Shack", title = atlas.localizedField("GUIDE_TITLE_LEVEL_3_FISHING_SHACK"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LEVEL_3_FISHING_SHACK"),
        text = atlas.localizedField("GUIDE_LEGACY_LEVEL_3_FISHING_SHACK_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_LEVEL_3_FISHING_SHACK_TEXT") }
    local bait = { key = "Bait from the pond", title = atlas.localizedField("GUIDE_TITLE_BAIT_POND"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BAIT_POND"),
        text = atlas.localizedField("GUIDE_LEGACY_BAIT_POND_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_BAIT_POND_TEXT") }
    local cave = { key = "Cavedweller", title = atlas.localizedField("GUIDE_TITLE_CAVEDWELLER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CAVEDWELLER"),
        text = atlas.localizedField("GUIDE_LEGACY_CAVEDWELLER_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_CAVEDWELLER_TEXT") }
    atlas.mountGuides[125] = { spell = 30174, points = fishingPoints(), sections = { shack, upgrade, bait, cave } }
    atlas.mountGuides[312] = { spell = 64731, points = fishingPoints(), sections = {
        { key = "Two fishing routes", title = atlas.localizedField("GUIDE_TITLE_TWO_FISHING_ROUTES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TWO_FISHING_ROUTES"),
            text = atlas.localizedField("GUIDE_312_TWO_FISHING_ROUTES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_312_TWO_FISHING_ROUTES_TEXT") },
        shack, upgrade, bait, cave,
    } }

    -- https://warcraft.wiki.gg/wiki/Reins_of_the_Crimson_Water_Strider
    local points = fishingPoints()
    points[3] = mapPoint(418, .684, .435, npcNames[63721][1], npcNames[63721][2], 63721)
    atlas.mountGuides[488] = { spell = 127271, points = points, sections = {
        shack, upgrade,
        { key = "Luring Nat", title = atlas.localizedField("GUIDE_TITLE_LURING_NAT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LURING_NAT"), completionStep = { 36870, 36612 },
            text = atlas.localizedField("GUIDE_488_LURING_NAT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_488_LURING_NAT_TEXT") },
        { key = "A trip to Pandaria", title = atlas.localizedField("GUIDE_TITLE_TRIP_PANDARIA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRIP_PANDARIA"),
            progressQuest = { id = 36608, point = 3 },
            text = atlas.localizedField("GUIDE_488_TRIP_PANDARIA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_488_TRIP_PANDARIA_TEXT") },
        { key = "Recruit Nat", title = atlas.localizedField("GUIDE_TITLE_RECRUIT_NAT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RECRUIT_NAT"),
            progressQuest = { id = 36616 },
            text = atlas.localizedField("GUIDE_488_RECRUIT_NAT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_488_RECRUIT_NAT_TEXT") },
        { key = "Friendship and coins", title = atlas.localizedField("GUIDE_TITLE_FRIENDSHIP_COINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FRIENDSHIP_COINS"),
            text = atlas.localizedField("GUIDE_488_FRIENDSHIP_COINS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_488_FRIENDSHIP_COINS_TEXT") },
    } }
end

-- https://www.wowhead.com/quest=59615/every-dog-has-its-day
atlas.mountGuides[1366] = { spell = 332457,
    points = {
        mapPoint(1536, .701, .408, npcNames[175510][1], npcNames[175510][2], 175510),
        mapPoint(1536, .693, .406, npcNames[162151][1], npcNames[162151][2], 162151),
        mapPoint(1536, .550, .688, npcNames[167042][1], npcNames[167042][2], 167042),
        mapPoint(1536, .442, .512, npcNames[162586][1], npcNames[162586][2], 162586),
        mapPoint(1536, .551, .688, npcNames[167150][1], npcNames[167150][2], 167150),
    },
    sections = {
        { key = "Abomination Factory", title = atlas.localizedField("GUIDE_TITLE_ABOMINATION_FACTORY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ABOMINATION_FACTORY"),
            text = atlas.localizedField("GUIDE_1366_ABOMINATION_FACTORY_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1366_ABOMINATION_FACTORY_TEXT") },
        { key = "Free Neena", title = atlas.localizedField("GUIDE_TITLE_FREE_NEENA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FREE_NEENA"),
            progressQuest = { id = 59615, point = 2 },
            text = atlas.localizedField("GUIDE_1366_FREE_NEENA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1366_FREE_NEENA_TEXT") },
        { key = "Stitch Neena's body", title = atlas.localizedField("GUIDE_TITLE_STITCH_NEENAS_BODY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_STITCH_NEENAS_BODY"),
            text = atlas.localizedField("GUIDE_1366_STITCH_NEENAS_BODY_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1366_STITCH_NEENAS_BODY_TEXT") },
        { key = "Hunt with Neena", title = atlas.localizedField("GUIDE_TITLE_HUNT_NEENA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HUNT_NEENA"),
            text = atlas.localizedField("GUIDE_1366_HUNT_NEENA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1366_HUNT_NEENA_TEXT") },
    },
}

-- https://warcraft.wiki.gg/wiki/Harika_the_Horrid
atlas.mountGuides[1310] = { spell = 332882,
    points = {
        mapPoint(1525, .463, .777, npcNames[165327][1], npcNames[165327][2], 165327),
        mapPoint(1525, .432, .777, atlas.localizedField("GUIDE_LEGACY_DREDHOLLOW_BOLT"), atlas.localeText("enUS", "GUIDE_LEGACY_DREDHOLLOW_BOLT"), nil, nil, true),
        mapPoint(1525, .460, .785, npcNames[165290][1], npcNames[165290][2], 165290),
    },
    sections = {
        { key = "Wanecrypt Hill", title = atlas.localizedField("GUIDE_TITLE_WANECRYPT_HILL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WANECRYPT_HILL"),
            text = atlas.localizedField("GUIDE_1310_WANECRYPT_HILL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1310_WANECRYPT_HILL_TEXT") },
        { key = "A bolt for the ballista", title = atlas.localizedField("GUIDE_TITLE_BOLT_BALLISTA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BOLT_BALLISTA"),
            text = atlas.localizedField("GUIDE_1310_BOLT_BALLISTA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1310_BOLT_BALLISTA_TEXT") },
        { key = "Bring Harika down", title = atlas.localizedField("GUIDE_TITLE_BRING_HARIKA_DOWN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_HARIKA_DOWN"),
            text = atlas.localizedField("GUIDE_1310_BRING_HARIKA_DOWN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1310_BRING_HARIKA_DOWN_TEXT") },
    },
}

-- https://warcraft.wiki.gg/wiki/Sabriel_the_Bonecleaver
atlas.mountGuides[1370] = { spell = 332466,
    points = {
        mapPoint(1536, .536, .476, npcNames[159830][1], npcNames[159830][2], 159830),
        mapPoint(1536, .507, .474, npcNames[168147][1], npcNames[168147][2], 168147),
    },
    sections = {
        { key = "Theater of Pain", title = atlas.localizedField("GUIDE_TITLE_THEATER_PAIN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_THEATER_PAIN"),
            text = atlas.localizedField("GUIDE_1370_THEATER_PAIN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1370_THEATER_PAIN_TEXT") },
        { key = "Five contenders", title = atlas.localizedField("GUIDE_TITLE_FIVE_CONTENDERS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIVE_CONTENDERS"),
            text = atlas.localizedField("GUIDE_1370_FIVE_CONTENDERS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1370_FIVE_CONTENDERS_TEXT") },
        { key = "Fight Sabriel", title = atlas.localizedField("GUIDE_TITLE_FIGHT_SABRIEL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIGHT_SABRIEL"),
            completionCriterion = { achievement = 14802, id = 48874 },
            text = atlas.localizedField("GUIDE_1370_FIGHT_SABRIEL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1370_FIGHT_SABRIEL_TEXT") },
    },
}

-- https://www.wowhead.com/quest=29032/get-them-while-theyre-young
-- https://www.wowhead.com/quest=29034/they-grow-up-so-fast
atlas.mountGuides[55] = { spell = 17229,
    points = {
        mapPoint(83, .466, .176, npcNames[10618][1], npcNames[10618][2], 10618, 10190),
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
            progressQuest = { id = 29032, point = 1 },
            text = atlas.localizedField("GUIDE_55_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_55_GETTING_STARTED_TEXT") },
        { key = "Daily care", title = atlas.localizedField("GUIDE_TITLE_DAILY_CARE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAILY_CARE"),
            text = atlas.localizedField("GUIDE_55_DAILY_CARE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_55_DAILY_CARE_TEXT") },
        { key = "Turn in the quest and claim the reins", title = atlas.localizedField("GUIDE_TITLE_TURN_QUEST_CLAIM_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TURN_QUEST_CLAIM_REINS"),
            completionFlag = { id = 29034, point = 1 },
            text = atlas.localizedField("GUIDE_55_TURN_QUEST_CLAIM_REINS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_55_TURN_QUEST_CLAIM_REINS_TEXT") },
    },
}

-- https://www.wowhead.com/quest=13850/toxic-tolerance
-- https://www.wowhead.com/quest=13887/venomhide-eggs
-- https://www.wowhead.com/quest=13906/they-grow-up-so-fast
atlas.mountGuides[311] = { spell = 64659,
    points = {
        mapPoint(78, .714, .738, npcNames[11701][1], npcNames[11701][2], 11701, 11667),
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
            progressQuest = { id = 13850, point = 1 },
            text = atlas.localizedField("GUIDE_311_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_311_GETTING_STARTED_TEXT") },
        { key = "Venomhide eggs", title = atlas.localizedField("GUIDE_TITLE_VENOMHIDE_EGGS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_VENOMHIDE_EGGS"),
            progressQuest = { id = 13887, point = 1 },
            text = atlas.localizedField("GUIDE_311_VENOMHIDE_EGGS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_311_VENOMHIDE_EGGS_TEXT") },
        { key = "Daily care", title = atlas.localizedField("GUIDE_TITLE_DAILY_CARE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAILY_CARE"),
            text = atlas.localizedField("GUIDE_311_DAILY_CARE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_311_DAILY_CARE_TEXT") },
        { key = "Turn in the quest and claim the whistle", title = atlas.localizedField("GUIDE_TITLE_TURN_QUEST_CLAIM_WHISTLE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TURN_QUEST_CLAIM_WHISTLE"),
            completionFlag = { id = 13906, point = 1 },
            text = atlas.localizedField("GUIDE_311_TURN_QUEST_CLAIM_WHISTLE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_311_TURN_QUEST_CLAIM_WHISTLE_TEXT") },
    },
}

-- https://news.blizzard.com/en-us/article/23405210/visions-of-nzoth-mounts-pets-and-more
-- https://www.wowhead.com/npc=162765/friendly-alpaca
-- https://www.wowhead.com/item=174858/gersahl-greens
-- https://www.wowhead.com/npc=162419/zidormi
do
    local function alpaca(x, y)
        return mapPoint(1527, x, y, npcNames[162765][1], npcNames[162765][2], 162765, 87967)
    end
    atlas.mountGuides[1329] = { spell = 316802,
        points = {
            mapPoint(1527, .590, .630, atlas.localizedField("GUIDE_LEGACY_GERSAHL_GREENS"), atlas.localeText("enUS", "GUIDE_LEGACY_GERSAHL_GREENS")),
            mapPoint(1527, .596, .7993, atlas.localizedField("GUIDE_LEGACY_GERSAHL_GREENS"), atlas.localeText("enUS", "GUIDE_LEGACY_GERSAHL_GREENS")),
            alpaca(.152, .620), alpaca(.248, .094), alpaca(.282, .496), alpaca(.308, .290),
            alpaca(.388, .096), alpaca(.426, .700), alpaca(.464, .486), alpaca(.536, .184),
            alpaca(.556, .706), alpaca(.636, .150), alpaca(.636, .526), alpaca(.706, .390), alpaca(.766, .682),
            point(249, .560, .352, npcNames[162419][1], npcNames[162419][2], atlas.localizedField("GUIDE_SHARED_RAMKAHEN"), atlas.localeText("enUS", "GUIDE_SHARED_RAMKAHEN"), 162419, 27756),
        },
        sections = {
            { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
                text = atlas.localizedField("GUIDE_1329_GETTING_STARTED_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1329_GETTING_STARTED_TEXT") },
            { key = "Find and feed the alpaca", title = atlas.localizedField("GUIDE_TITLE_FIND_FEED_ALPACA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_FEED_ALPACA"),
                text = atlas.localizedField("GUIDE_1329_FIND_FEED_ALPACA_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1329_FIND_FEED_ALPACA_TEXT") },
            { key = "Claim the reins", title = atlas.localizedField("GUIDE_TITLE_CLAIM_REINS_2"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_REINS_2"), completionFlag = { id = 58887 },
                text = atlas.localizedField("GUIDE_1329_CLAIM_REINS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1329_CLAIM_REINS_TEXT") },
        },
    }
end

-- https://www.wowhead.com/npc=173468/dead-blanchy
-- https://www.wowhead.com/item=182614/blanchys-reins
-- https://github.com/kemayo/wow-handynotes-shadowlandstreasures/blob/d2eae12836b230bc60d5881ea3ad0c64bfeadf94/zones/Revendreth.lua#L228-L246
atlas.mountGuides[1414] = { spell = 339588,
    points = {
        mapPoint(1525, .6313, .4311, npcNames[173468][1], npcNames[173468][2], 173468, 98448),
        mapPoint(52, .5514, .2742, atlas.localizedField("GUIDE_LEGACY_SACK_OATS"), atlas.localeText("enUS", "GUIDE_LEGACY_SACK_OATS")),
        mapPoint(52, .5626, .3017, atlas.localizedField("GUIDE_LEGACY_SACK_OATS"), atlas.localeText("enUS", "GUIDE_LEGACY_SACK_OATS")),
        mapPoint(52, .5216, .3356, atlas.localizedField("GUIDE_LEGACY_SACK_OATS"), atlas.localeText("enUS", "GUIDE_LEGACY_SACK_OATS")),
        mapPoint(52, .5102, .3908, atlas.localizedField("GUIDE_LEGACY_SACK_OATS"), atlas.localeText("enUS", "GUIDE_LEGACY_SACK_OATS")),
        mapPoint(52, .4657, .3779, atlas.localizedField("GUIDE_LEGACY_SACK_OATS"), atlas.localeText("enUS", "GUIDE_LEGACY_SACK_OATS")),
        point(1525, .6339, .6175, npcNames[173570][1], npcNames[173570][2], atlas.localizedField("GUIDE_LEGACY_DARKHAVEN"), atlas.localeText("enUS", "GUIDE_LEGACY_DARKHAVEN"), 173570, 92384),
        mapPoint(1525, .7033, .5905, atlas.localizedField("GUIDE_LEGACY_HORSESHOE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORSESHOE")),
        mapPoint(1525, .7452, .5784, atlas.localizedField("GUIDE_LEGACY_HORSESHOE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORSESHOE")),
        mapPoint(1525, .6422, .5842, atlas.localizedField("GUIDE_LEGACY_HORSESHOE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORSESHOE")),
        mapPoint(1525, .6518, .7411, atlas.localizedField("GUIDE_LEGACY_HORSESHOE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORSESHOE")),
        mapPoint(1525, .6814, .6886, atlas.localizedField("GUIDE_LEGACY_HORSESHOE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORSESHOE")),
        mapPoint(1525, .6128, .6941, atlas.localizedField("GUIDE_LEGACY_HORSESHOE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORSESHOE")),
        mapPoint(1525, .6320, .6572, atlas.localizedField("GUIDE_LEGACY_HORSESHOE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORSESHOE")),
        point(1525, .6332, .6159, atlas.localizedField("GUIDE_LEGACY_EMPTY_WATER_BUCKET"), atlas.localeText("enUS", "GUIDE_LEGACY_EMPTY_WATER_BUCKET"), atlas.localizedField("GUIDE_LEGACY_DARKHAVEN"), atlas.localeText("enUS", "GUIDE_LEGACY_DARKHAVEN")),
        atlas.localizedPoint(mapPoint(1565, .5317, .3511), "GUIDE_LEGACY_FILL_BUCKET"),
        point(1525, .5113, .788, npcNames[171808][1], npcNames[171808][2], atlas.localizedField("GUIDE_LEGACY_NIGHT_MARKET"), atlas.localeText("enUS", "GUIDE_LEGACY_NIGHT_MARKET"), 171808, 93583),
        point(1525, .4085, .4667, npcNames[167815][1], npcNames[167815][2], atlas.localizedField("GUIDE_LEGACY_HOLE_WALL"), atlas.localeText("enUS", "GUIDE_LEGACY_HOLE_WALL"), 167815, 98050),
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
            text = atlas.localizedField("GUIDE_1414_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1414_GETTING_STARTED_TEXT") },
        { key = "1. Oats", title = atlas.localizedField("GUIDE_TITLE_1_OATS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_1_OATS"), completionFlag = { id = 62038 },
            text = atlas.localizedField("GUIDE_1414_1_OATS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1414_1_OATS_TEXT") },
        { key = "2. Brush", title = atlas.localizedField("GUIDE_TITLE_2_BRUSH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_2_BRUSH"), completionFlag = { id = 62042 },
            text = atlas.localizedField("GUIDE_1414_2_BRUSH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1414_2_BRUSH_TEXT") },
        { key = "3. Horseshoes", title = atlas.localizedField("GUIDE_TITLE_3_HORSESHOES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_3_HORSESHOES"), completionFlag = { id = 62047 },
            text = atlas.localizedField("GUIDE_1414_3_HORSESHOES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1414_3_HORSESHOES_TEXT") },
        { key = "4. Water", title = atlas.localizedField("GUIDE_TITLE_4_WATER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_4_WATER"), completionFlag = { id = 62049 },
            text = atlas.localizedField("GUIDE_1414_4_WATER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1414_4_WATER_TEXT") },
        { key = "5. Saddle blanket", title = atlas.localizedField("GUIDE_TITLE_5_SADDLE_BLANKET"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_5_SADDLE_BLANKET"), completionFlag = { id = 62048 },
            text = atlas.localizedField("GUIDE_1414_5_SADDLE_BLANKET_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1414_5_SADDLE_BLANKET_TEXT") },
        { key = "6. Apples and reins", title = atlas.localizedField("GUIDE_TITLE_6_APPLES_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_6_APPLES_REINS"), completionFlag = { id = 62050 },
            text = atlas.localizedField("GUIDE_1414_6_APPLES_REINS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1414_6_APPLES_REINS_TEXT") },
    },
}

-- https://www.wowhead.com/guide/voidtalon-of-the-dark-star-mount
-- https://warcraft-secrets.com/guides/voidtalon-of-the-dark-star
-- https://www.noob-club.ru/index.php?topic=35395.0
atlas.mountGuides[682] = { spell = 179478,
    points = {
        portal(539, .517, .748),
        portal(539, .503, .715),
        portal(539, .488, .702),
        portal(539, .466, .702),
        portal(539, .436, .713),
        portal(539, .419, .756),
        portal(525, .480, .274),
        portal(525, .511, .199),
        portal(525, .524, .182),
        portal(525, .538, .173),
        portal(543, .432, .342),
        portal(543, .516, .386),
        portal(543, .540, .458),
        portal(543, .560, .406),
        portal(535, .399, .556),
        portal(535, .462, .525),
        portal(535, .471, .488),
        portal(535, .521, .411),
        portal(535, .527, .344),
        portal(535, .509, .324),
        portal(535, .522, .259),
        portal(550, .572, .265),
        portal(550, .440, .308),
        portal(550, .405, .476),
        portal(542, .609, .112),
        portal(542, .468, .202),
        portal(542, .364, .183),
        portal(542, .504, .063),
    },
    sections = {
        { key = "Finding the portal", title = atlas.localizedField("GUIDE_TITLE_FINDING_PORTAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FINDING_PORTAL"),
            text = atlas.localizedField("GUIDE_682_FINDING_PORTAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_682_FINDING_PORTAL_TEXT") },
        { key = "Shadowmoon Valley and Frostfire Ridge", title = atlas.localizedField("GUIDE_TITLE_SHADOWMOON_VALLEY_FROSTFIRE_RIDGE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SHADOWMOON_VALLEY_FROSTFIRE_RIDGE"),
            text = "{zone:539} {point:1} {point:2} {point:3} {point:4} {point:5} {point:6}\n{zone:525} {point:7} {point:8} {point:9} {point:10}",
            englishText = "{zone:539} {point:1} {point:2} {point:3} {point:4} {point:5} {point:6}\n{zone:525} {point:7} {point:8} {point:9} {point:10}" },
        { key = "Gorgrond and Talador", title = atlas.localizedField("GUIDE_TITLE_GORGROND_TALADOR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GORGROND_TALADOR"),
            text = "{zone:543} {point:11} {point:12} {point:13} {point:14}\n{zone:535} {point:15} {point:16} {point:17} {point:18} {point:19} {point:20} {point:21}",
            englishText = "{zone:543} {point:11} {point:12} {point:13} {point:14}\n{zone:535} {point:15} {point:16} {point:17} {point:18} {point:19} {point:20} {point:21}" },
        { key = "Nagrand and Spires of Arak", title = atlas.localizedField("GUIDE_TITLE_NAGRAND_SPIRES_ARAK"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NAGRAND_SPIRES_ARAK"),
            text = "{zone:550} {point:22} {point:23} {point:24}\n{zone:542} {point:25} {point:26} {point:27} {point:28}",
            englishText = "{zone:550} {point:22} {point:23} {point:24}\n{zone:542} {point:25} {point:26} {point:27} {point:28}" },
        { key = "Entering and looting the egg", title = atlas.localizedField("GUIDE_TITLE_ENTERING_LOOTING_EGG"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ENTERING_LOOTING_EGG"), completionMount = 682,
            text = atlas.localizedField("GUIDE_682_ENTERING_LOOTING_EGG_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_682_ENTERING_LOOTING_EGG_TEXT") },
    },
}

-- https://www.wowhead.com/guide/kosumoth-the-hungering-secret-mount-pet
-- https://warcraft-secrets.com/guides/kosumoth-the-hungering
-- https://www.noob-club.ru/index.php?topic=42565.0
atlas.mountGuides[838] = { spell = 223018,
    points = {
        mapPoint(646, .3745, .7164, npcNames[102695][1], npcNames[102695][2], 102695, 71795),
        mapPoint(646, .585, .541, atlas.localizedField("GUIDE_SHARED_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_CAVE_ENTRANCE")),
        mapPoint(630, .380, .374, atlas.localizedField("GUIDE_LEGACY_ORB_1_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_1_ENTRANCE")),
        mapPoint(634, .339, .759, atlas.localizedField("GUIDE_LEGACY_ORB_2_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_2_ENTRANCE")),
        mapPoint(641, .415, .813, atlas.localizedField("GUIDE_LEGACY_ORB_3_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_3_ENTRANCE")),
        mapPoint(646, .292, .784, atlas.localizedField("GUIDE_LEGACY_ORB_4_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_4_ENTRANCE")),
        mapPoint(630, .593, .131, atlas.localizedField("GUIDE_LEGACY_ORB_5_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_5_ENTRANCE")),
        mapPoint(619, .673, .148, atlas.localizedField("GUIDE_LEGACY_ORB_6_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_6_ENTRANCE")),
        mapPoint(650, .558, .385, atlas.localizedField("GUIDE_LEGACY_ORB_7_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_7_ENTRANCE")),
        mapPoint(630, .540, .261, atlas.localizedField("GUIDE_LEGACY_ORB_8_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ORB_8_ENTRANCE")),
        atlas.localizedPoint(mapPoint(790, .792, .891), "GUIDE_LEGACY_SHIPWRECK"),
        mapPoint(790, .4696, .5009, npcNames[111573][1], npcNames[111573][2], 111573, 71850),
        mapPoint(641, .416, .818, npcNames[111509][1], npcNames[111509][2], 111509, 61125),
    },
    sections = {
        { key = "Broken Shore · Drak'thul", title = atlas.localizedField("GUIDE_TITLE_BROKEN_SHORE_DRAKTHUL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BROKEN_SHORE_DRAKTHUL"), completionFlag = { id = 43729 },
            text = atlas.localizedField("GUIDE_838_BROKEN_SHORE_DRAKTHUL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_838_BROKEN_SHORE_DRAKTHUL_TEXT") },
        { key = "Orbs 1–3", title = atlas.localizedField("GUIDE_TITLE_ORBS_1_3"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ORBS_1_3"), completionFlag = { id = 43732 },
            text = atlas.localizedField("GUIDE_838_ORBS_1_3_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_838_ORBS_1_3_TEXT") },
        { key = "Orbs 4–6", title = atlas.localizedField("GUIDE_TITLE_ORBS_4_6"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ORBS_4_6"), completionFlag = { id = 43735 },
            text = atlas.localizedField("GUIDE_838_ORBS_4_6_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_838_ORBS_4_6_TEXT") },
        { key = "Orbs 7–9", title = atlas.localizedField("GUIDE_TITLE_ORBS_7_9"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ORBS_7_9"), completionFlag = { id = 43760 },
            text = atlas.localizedField("GUIDE_838_ORBS_7_9_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_838_ORBS_7_9_TEXT") },
        { key = "Orb 10 · Drak’thul", title = atlas.localizedField("GUIDE_TITLE_ORB_10_DRAKTHUL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ORB_10_DRAKTHUL"), completionFlag = { id = 43761 },
            text = atlas.localizedField("GUIDE_838_ORB_10_DRAKTHUL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_838_ORB_10_DRAKTHUL_TEXT") },
        { title = atlas.localizedField("GUIDE_TITLE_KOSUMOTHS_WORLD_QUEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_KOSUMOTHS_WORLD_QUEST"), key = "Orb 10 and the world quest",
            text = atlas.localizedField("GUIDE_838_KOSUMOTHS_WORLD_QUEST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_838_KOSUMOTHS_WORLD_QUEST_TEXT") },
    },
}

-- https://www.wowhead.com/guide/return-to-karazhan-dungeon-strategy
-- https://www.wowhead.com/npc=114895/nightbane
-- https://www.youtube.com/watch?v=fuXmvMLsyTc
atlas.mountGuides[883] = { spell = 231428,
    points = {
        atlas.localizedPoint(mapPoint(42, .470, .699), "GUIDE_LEGACY_RETURN_KARAZHAN_ENTRANCE"),
        point(812, .836, .500, npcNames[113971][1], npcNames[113971][2], atlas.localizedField("GUIDE_LEGACY_RETURN_KARAZHAN"), atlas.localeText("enUS", "GUIDE_LEGACY_RETURN_KARAZHAN"), 113971, 16198),
        point(811, .271, .639, npcNames[114312][1], npcNames[114312][2], atlas.localizedField("GUIDE_LEGACY_RETURN_KARAZHAN"), atlas.localeText("enUS", "GUIDE_LEGACY_RETURN_KARAZHAN"), 114312, 16540),
        point(817, .486, .705, npcNames[114247][1], npcNames[114247][2], atlas.localizedField("GUIDE_LEGACY_RETURN_KARAZHAN"), atlas.localeText("enUS", "GUIDE_LEGACY_RETURN_KARAZHAN"), 114247, 16958),
    },
    sections = {
        { key = "Mythic · Starting the timer", title = atlas.localizedField("GUIDE_TITLE_MYTHIC_STARTING_TIMER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MYTHIC_STARTING_TIMER"),
            text = atlas.localizedField("GUIDE_883_MYTHIC_STARTING_TIMER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_883_MYTHIC_STARTING_TIMER_TEXT") },
        { key = "Fragments 1–3 · Opera, chambers and Moroes", title = atlas.localizedField("GUIDE_TITLE_FRAGMENTS_1_3_OPERA_CHAMBERS_MOROES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FRAGMENTS_1_3_OPERA_CHAMBERS_MOROES"),
            text = atlas.localizedField("GUIDE_883_FRAGMENTS_1_3_OPERA_CHAMBERS_MOROES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_883_FRAGMENTS_1_3_OPERA_CHAMBERS_MOROES_TEXT") },
        { key = "Fragments 4–5 · Spiders and the Curator", title = atlas.localizedField("GUIDE_TITLE_FRAGMENTS_4_5_SPIDERS_CURATOR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FRAGMENTS_4_5_SPIDERS_CURATOR"),
            text = atlas.localizedField("GUIDE_883_FRAGMENTS_4_5_SPIDERS_CURATOR_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_883_FRAGMENTS_4_5_SPIDERS_CURATOR_TEXT") },
        { key = "Master's Terrace · Nightbane", title = atlas.localizedField("GUIDE_TITLE_MASTERS_TERRACE_NIGHTBANE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MASTERS_TERRACE_NIGHTBANE"),
            text = atlas.localizedField("GUIDE_883_MASTERS_TERRACE_NIGHTBANE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_883_MASTERS_TERRACE_NIGHTBANE_TEXT") },
    },
}

-- https://warcraft-secrets.com/guides/mrrls-secret-stash
-- https://www.wowhead.com/guide/mrrls-trading-game-obtaining-crimson-tidestallion
-- https://warcraft.wiki.gg/wiki/Crimson_Tidestallion
atlas.mountGuides[1260] = { spell = 300153,
    points = {
        mapPoint(1355, .481, .453, atlas.localizedField("GUIDE_LEGACY_WOUNDED_MRRL"), atlas.localeText("enUS", "GUIDE_LEGACY_WOUNDED_MRRL"), 152084, 86470, nil, npcNames[152084]),
        mapPoint(1355, .463, .326, atlas.localizedField("GUIDE_LEGACY_MURLOCOS_HIDEAWAY"), atlas.localeText("enUS", "GUIDE_LEGACY_MURLOCOS_HIDEAWAY"), 152593, 31, nil, npcNames[152593]),
        mapPoint(1355, .391, .543, atlas.localizedField("GUIDE_LEGACY_MRRL_MEZZAMERE"), atlas.localeText("enUS", "GUIDE_LEGACY_MRRL_MEZZAMERE"), 152084, 86470, nil, npcNames[152084]),
        mapPoint(1355, .470, .616, atlas.localizedField("GUIDE_LEGACY_MRRL_NEWHOME"), atlas.localeText("enUS", "GUIDE_LEGACY_MRRL_NEWHOME"), 152084, 86470, nil, npcNames[152084]),
        mapPoint(1355, .398, .534, atlas.localizedField("GUIDE_LEGACY_FLRGRRL_MEZZAMERE"), atlas.localeText("enUS", "GUIDE_LEGACY_FLRGRRL_MEZZAMERE"), 151952, 86465, nil, npcNames[151952]),
        mapPoint(1355, .470, .624, atlas.localizedField("GUIDE_LEGACY_FLRGRRL_NEWHOME"), atlas.localeText("enUS", "GUIDE_LEGACY_FLRGRRL_NEWHOME"), 151952, 86465, nil, npcNames[151952]),
        mapPoint(1355, .386, .544, atlas.localizedField("GUIDE_LEGACY_HURLGRL_MEZZAMERE"), atlas.localeText("enUS", "GUIDE_LEGACY_HURLGRL_MEZZAMERE"), 151953, 32311, nil, npcNames[151953]),
        mapPoint(1355, .478, .630, atlas.localizedField("GUIDE_LEGACY_HURLGRL_NEWHOME"), atlas.localeText("enUS", "GUIDE_LEGACY_HURLGRL_NEWHOME"), 151953, 32311, nil, npcNames[151953]),
        mapPoint(1355, .375, .535, atlas.localizedField("GUIDE_LEGACY_GRRMRLG_MEZZAMERE"), atlas.localeText("enUS", "GUIDE_LEGACY_GRRMRLG_MEZZAMERE"), 151951, 76076, nil, npcNames[151951]),
        mapPoint(1355, .476, .616, atlas.localizedField("GUIDE_LEGACY_GRRMRLG_NEWHOME"), atlas.localeText("enUS", "GUIDE_LEGACY_GRRMRLG_NEWHOME"), 151951, 76076, nil, npcNames[151951]),
        mapPoint(1355, .388, .548, atlas.localizedField("GUIDE_LEGACY_MRRGLRLR_MEZZAMERE"), atlas.localeText("enUS", "GUIDE_LEGACY_MRRGLRLR_MEZZAMERE"), 151950, 86469, nil, npcNames[151950]),
        mapPoint(1355, .486, .626, atlas.localizedField("GUIDE_LEGACY_MRRGLRLR_NEWHOME"), atlas.localeText("enUS", "GUIDE_LEGACY_MRRGLRLR_NEWHOME"), 151950, 86469, nil, npcNames[151950]),
    },
    sections = {
        { key = "Nazjatar · Unlock the vendors", title = atlas.localizedField("GUIDE_TITLE_NAZJATAR_UNLOCK_VENDORS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NAZJATAR_UNLOCK_VENDORS"), completionFlag = { id = 55529 },
            text = atlas.localizedField("GUIDE_1260_NAZJATAR_UNLOCK_VENDORS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1260_NAZJATAR_UNLOCK_VENDORS_TEXT") },
        { key = "Vendors in each faction hub", title = atlas.localizedField("GUIDE_TITLE_VENDORS_EACH_FACTION_HUB"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_VENDORS_EACH_FACTION_HUB"),
            text = atlas.localizedField("GUIDE_1260_VENDORS_EACH_FACTION_HUB_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1260_VENDORS_EACH_FACTION_HUB_TEXT") },
        { key = "Benthic cloak and secret stock", title = atlas.localizedField("GUIDE_TITLE_BENTHIC_CLOAK_SECRET_STOCK"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BENTHIC_CLOAK_SECRET_STOCK"),
            text = atlas.localizedField("GUIDE_1260_BENTHIC_CLOAK_SECRET_STOCK_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1260_BENTHIC_CLOAK_SECRET_STOCK_TEXT") },
        { key = "Taco · Rescue Murloco", title = atlas.localizedField("GUIDE_TITLE_TACO_RESCUE_MURLOCO"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TACO_RESCUE_MURLOCO"),
            text = atlas.localizedField("GUIDE_1260_TACO_RESCUE_MURLOCO_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1260_TACO_RESCUE_MURLOCO_TEXT") },
        { key = "Barter · Two blood stones", title = atlas.localizedField("GUIDE_TITLE_BARTER_TWO_BLOOD_STONES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BARTER_TWO_BLOOD_STONES"),
            text = atlas.localizedField("GUIDE_1260_BARTER_TWO_BLOOD_STONES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1260_BARTER_TWO_BLOOD_STONES_TEXT") },
        { key = "Barter · Four fingers", title = atlas.localizedField("GUIDE_TITLE_BARTER_FOUR_FINGERS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BARTER_FOUR_FINGERS"),
            text = atlas.localizedField("GUIDE_1260_BARTER_FOUR_FINGERS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1260_BARTER_FOUR_FINGERS_TEXT") },
        { key = "Mrrl · Buy the tidestallion", title = atlas.localizedField("GUIDE_TITLE_MRRL_BUY_TIDESTALLION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MRRL_BUY_TIDESTALLION"), completionAchievement = 13707,
            text = atlas.localizedField("GUIDE_1260_MRRL_BUY_TIDESTALLION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1260_MRRL_BUY_TIDESTALLION_TEXT") },
    },
}

-- https://warcraft-secrets.com/guides/deepstar-aurelid
-- https://www.wowhead.com/npc=180978/hirukon
-- https://www.noob-club.ru/index.php?topic=73938.0
atlas.mountGuides[1434] = { spell = 342680,
    points = {
        mapPoint(1970, .5186, .7431, atlas.localizedField("GUIDE_LEGACY_HIRUKONS_POOL"), atlas.localeText("enUS", "GUIDE_LEGACY_HIRUKONS_POOL"), 180978, 104736, nil, npcNames[180978]),
        mapPoint(1536, .576, .920, npcNames[182194][1], npcNames[182194][2], 182194, 96138),
        mapPoint(102, .504, .409, atlas.localizedField("GUIDE_LEGACY_COILFANG_RESERVOIR_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_COILFANG_RESERVOIR_ENTRANCE")),
        mapPoint(102, .522, .379, atlas.localizedField("GUIDE_LEGACY_PUNGENT_BLOBFISH_CLUSTER"), atlas.localeText("enUS", "GUIDE_LEGACY_PUNGENT_BLOBFISH_CLUSTER")),
        mapPoint(1355, .728, .243, atlas.localizedField("GUIDE_LEGACY_FLIPPER_FISH_SCHOOL"), atlas.localeText("enUS", "GUIDE_LEGACY_FLIPPER_FISH_SCHOOL")),
        mapPoint(205, .347, .750, atlas.localizedField("GUIDE_LEGACY_COILCLUTCH_VINE"), atlas.localeText("enUS", "GUIDE_LEGACY_COILCLUTCH_VINE")),
    },
    sections = {
        { key = "Zereth Mortis · Strange Goop", title = atlas.localizedField("GUIDE_TITLE_ZERETH_MORTIS_STRANGE_GOOP"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ZERETH_MORTIS_STRANGE_GOOP"),
            text = atlas.localizedField("GUIDE_1434_ZERETH_MORTIS_STRANGE_GOOP_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1434_ZERETH_MORTIS_STRANGE_GOOP_TEXT") },
        { key = "Three ingredients", title = atlas.localizedField("GUIDE_TITLE_THREE_INGREDIENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_THREE_INGREDIENTS"),
            text = atlas.localizedField("GUIDE_1434_THREE_INGREDIENTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1434_THREE_INGREDIENTS_TEXT") },
        { key = "The lure and summoning Hirukon", title = atlas.localizedField("GUIDE_TITLE_LURE_SUMMONING_HIRUKON"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LURE_SUMMONING_HIRUKON"),
            text = atlas.localizedField("GUIDE_1434_LURE_SUMMONING_HIRUKON_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1434_LURE_SUMMONING_HIRUKON_TEXT") },
        { key = "Looting the mount", title = atlas.localizedField("GUIDE_TITLE_LOOTING_MOUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOTING_MOUNT"), completionMount = 1434,
            text = atlas.localizedField("GUIDE_1434_LOOTING_MOUNT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1434_LOOTING_MOUNT_TEXT") },
    },
}

local function maw(x, y, boss, englishBoss, npc, displayID, approximate, names)
    return mapPoint(1543, x, y, boss, englishBoss, npc, displayID, approximate, names)
end

-- https://warcraft-secrets.com/guides/bound-shadehound
-- https://www.wowhead.com/news/bound-shadehound-mount-craftable-maw-mount-in-patch-9-0-5-320988
-- https://www.noob-club.ru/index.php?topic=65730.0
atlas.mountGuides[1441] = { spell = 344577,
    points = {
        maw(.469, .417, npcNames[162804][1], npcNames[162804][2], 162804, 95004),
        maw(.231, .684, atlas.localizedField("GUIDE_LEGACY_FIRST_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_FIRST_GRAPPLE")),
        maw(.242, .758, atlas.localizedField("GUIDE_LEGACY_RUNED_CHEST"), atlas.localeText("enUS", "GUIDE_LEGACY_RUNED_CHEST")),
        maw(.488, .846, atlas.localizedField("GUIDE_SHARED_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_CAVE_ENTRANCE")),
        maw(.516, .840, atlas.localizedField("GUIDE_LEGACY_PAGE_FORGING"), atlas.localeText("enUS", "GUIDE_LEGACY_PAGE_FORGING")),
        maw(.272, .723, atlas.localizedField("GUIDE_LEGACY_PAGE_SOULS"), atlas.localeText("enUS", "GUIDE_LEGACY_PAGE_SOULS"), 170731, 100037, nil, npcNames[170731]),
        maw(.276, .174, atlas.localizedField("GUIDE_LEGACY_RUNE_TELEPORTER"), atlas.localeText("enUS", "GUIDE_LEGACY_RUNE_TELEPORTER")),
        maw(.246, .126, atlas.localizedField("GUIDE_LEGACY_PAGE_BINDING"), atlas.localeText("enUS", "GUIDE_LEGACY_PAGE_BINDING")),
        maw(.358, .426, npcNames[166398][1], npcNames[166398][2], 166398, 92416),
        maw(.180, .538, atlas.localizedField("GUIDE_LEGACY_STRAY_SOUL_ROUTE_START"), atlas.localeText("enUS", "GUIDE_LEGACY_STRAY_SOUL_ROUTE_START"), 177195, 52601, nil, npcNames[177195]),
        maw(.542, .132, atlas.localizedField("GUIDE_LEGACY_STRAY_SOUL_ROUTE_END"), atlas.localeText("enUS", "GUIDE_LEGACY_STRAY_SOUL_ROUTE_END"), 177195, 52601, nil, npcNames[177195]),
        maw(.222, .711, atlas.localizedField("GUIDE_LEGACY_SECOND_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_SECOND_GRAPPLE")),
        maw(.222, .708, atlas.localizedField("GUIDE_LEGACY_THIRD_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_THIRD_GRAPPLE")),
        maw(.205, .678, atlas.localizedField("GUIDE_LEGACY_FOURTH_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_FOURTH_GRAPPLE")),
        maw(.200, .668, atlas.localizedField("GUIDE_LEGACY_SOULSTEEL_ANVIL"), atlas.localeText("enUS", "GUIDE_LEGACY_SOULSTEEL_ANVIL")),
        maw(.452, .483, atlas.localizedField("GUIDE_LEGACY_BINDING_ALTAR"), atlas.localeText("enUS", "GUIDE_LEGACY_BINDING_ALTAR")),
    },
    sections = {
        { key = "The Maw · Preparation", title = atlas.localizedField("GUIDE_TITLE_MAW_PREPARATION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MAW_PREPARATION"),
            text = atlas.localizedField("GUIDE_1441_MAW_PREPARATION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1441_MAW_PREPARATION_TEXT") },
        { key = "Altar of Domination · Runed Chest", title = atlas.localizedField("GUIDE_TITLE_ALTAR_DOMINATION_RUNED_CHEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ALTAR_DOMINATION_RUNED_CHEST"), completionFlag = { id = 63611 },
            text = atlas.localizedField("GUIDE_1441_ALTAR_DOMINATION_RUNED_CHEST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1441_ALTAR_DOMINATION_RUNED_CHEST_TEXT") },
        { key = "The codex and its three pages", title = atlas.localizedField("GUIDE_TITLE_CODEX_THREE_PAGES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CODEX_THREE_PAGES"),
            text = atlas.localizedField("GUIDE_1441_CODEX_THREE_PAGES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1441_CODEX_THREE_PAGES_TEXT") },
        { key = "Rhovus, the wolf soul and Stygia materials", title = atlas.localizedField("GUIDE_TITLE_RHOVUS_WOLF_SOUL_STYGIA_MATERIALS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RHOVUS_WOLF_SOUL_STYGIA_MATERIALS"),
            text = atlas.localizedField("GUIDE_1441_RHOVUS_WOLF_SOUL_STYGIA_MATERIALS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1441_RHOVUS_WOLF_SOUL_STYGIA_MATERIALS_TEXT") },
        { key = "The anvil and the binding", title = atlas.localizedField("GUIDE_TITLE_ANVIL_BINDING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ANVIL_BINDING"), completionFlag = { id = 63684 },
            text = atlas.localizedField("GUIDE_1441_ANVIL_BINDING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1441_ANVIL_BINDING_TEXT") },
    },
}

-- https://warcraft-secrets.com/guides/hand-of-nilganihmaht
-- https://www.wowhead.com/item=186603/nilganihmahts-stone-ring
-- https://www.wowhead.com/spell=354354/hand-of-nilganihmaht
-- https://www.noob-club.ru/index.php?topic=68227.0
atlas.mountGuides[1503] = { spell = 354354,
    points = {
        maw(.338, .548, npcNames[177072][1], npcNames[177072][2], 177072, 96443),
        maw(.371, .634, npcNames[177175][1], npcNames[177175][2], 177175, 96348),
        maw(.350, .697, atlas.localizedField("GUIDE_LEGACY_RAMPART_CACHE_FRAGMENT"), atlas.localeText("enUS", "GUIDE_LEGACY_RAMPART_CACHE_FRAGMENT")),
        maw(.278, .616, atlas.localizedField("GUIDE_LEGACY_RAMPART_CACHE_FRAGMENT"), atlas.localeText("enUS", "GUIDE_LEGACY_RAMPART_CACHE_FRAGMENT")),
        maw(.303, .558, atlas.localizedField("GUIDE_LEGACY_RAMPART_CACHE_MAP"), atlas.localeText("enUS", "GUIDE_LEGACY_RAMPART_CACHE_MAP")),
        maw(.322, .674, atlas.localizedField("GUIDE_LEGACY_RAMPART_CACHE_MAP"), atlas.localeText("enUS", "GUIDE_LEGACY_RAMPART_CACHE_MAP")),
        maw(.336, .662, atlas.localizedField("GUIDE_LEGACY_FRAGMENT_VASES"), atlas.localeText("enUS", "GUIDE_LEGACY_FRAGMENT_VASES")),
        atlas.localizedPoint(maw(.378, .579), "GUIDE_LEGACY_FRAGMENT_GROUND"),
        atlas.localizedPoint(maw(.407, .622), "GUIDE_LEGACY_FRAGMENT_GROUND"),
        maw(.389, .398, atlas.localizedField("GUIDE_LEGACY_SOULSTEEL_FORGE"), atlas.localeText("enUS", "GUIDE_LEGACY_SOULSTEEL_FORGE")),
        maw(.276, .250, npcNames[179735][1], npcNames[179735][2], 179735, 97777),
        maw(.231, .684, atlas.localizedField("GUIDE_LEGACY_FIRST_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_FIRST_GRAPPLE")),
        maw(.222, .711, atlas.localizedField("GUIDE_LEGACY_SECOND_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_SECOND_GRAPPLE")),
        maw(.222, .708, atlas.localizedField("GUIDE_LEGACY_THIRD_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_THIRD_GRAPPLE")),
        maw(.206, .694, npcNames[170303][1], npcNames[170303][2], 170303, 97236),
        maw(.648, .522, atlas.localizedField("GUIDE_LEGACY_MALDRAXXI_DEFECTORS"), atlas.localeText("enUS", "GUIDE_LEGACY_MALDRAXXI_DEFECTORS"), 177134, 95546, nil, npcNames[177134]),
        maw(.669, .563, atlas.localizedField("GUIDE_LEGACY_KEY_RING_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_KEY_RING_ENTRANCE")),
        maw(.657, .600, atlas.localizedField("GUIDE_LEGACY_HARROWERS_KEY_RING"), atlas.localeText("enUS", "GUIDE_LEGACY_HARROWERS_KEY_RING")),
        maw(.634, .520, atlas.localizedField("GUIDE_LEGACY_HELGARDE_SUPPLY_CACHE"), atlas.localeText("enUS", "GUIDE_LEGACY_HELGARDE_SUPPLY_CACHE")),
        maw(.664, .422, npcNames[177444][1], npcNames[177444][2], 177444, 96790),
        maw(.661, .575, atlas.localizedField("GUIDE_LEGACY_DOMINATION_SEALED_CHEST"), atlas.localeText("enUS", "GUIDE_LEGACY_DOMINATION_SEALED_CHEST")),
        maw(.189, .380, atlas.localizedField("GUIDE_LEGACY_MOUNTAIN_GRAPPLE"), atlas.localeText("enUS", "GUIDE_LEGACY_MOUNTAIN_GRAPPLE")),
        maw(.192, .323, atlas.localizedField("GUIDE_LEGACY_GOLD_BAND"), atlas.localeText("enUS", "GUIDE_LEGACY_GOLD_BAND")),
        maw(.255, .326, atlas.localizedField("GUIDE_SHARED_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_CAVE_ENTRANCE")),
        maw(.255, .368, npcNames[179572][1], npcNames[179572][2], 179572, 98544),
        maw(.310, .650, atlas.localizedField("GUIDE_LEGACY_MAW_MAD_CONSTRUCT_PATROL_AREA"), atlas.localeText("enUS", "GUIDE_LEGACY_MAW_MAD_CONSTRUCT_PATROL_AREA"), 179601, 94759, true, npcNames[179601]),
        maw(.469, .417, npcNames[162804][1], npcNames[162804][2], 162804, 95004),
    },
    sections = {
        { key = "Preparation · The Maw and the Rift", title = atlas.localizedField("GUIDE_TITLE_PREPARATION_MAW_RIFT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PREPARATION_MAW_RIFT"),
            text = atlas.localizedField("GUIDE_1503_PREPARATION_MAW_RIFT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_PREPARATION_MAW_RIFT_TEXT") },
        { key = "Stone Ring · Necrolord Assault", title = atlas.localizedField("GUIDE_TITLE_STONE_RING_COVENANT_4_ASSAULT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_STONE_RING_COVENANT_4_ASSAULT"),
            text = atlas.localizedField("GUIDE_1503_STONE_RING_COVENANT_4_ASSAULT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_STONE_RING_COVENANT_4_ASSAULT_TEXT") },
        { key = "Place the Stone Ring", title = atlas.localizedField("GUIDE_TITLE_PLACE_STONE_RING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PLACE_STONE_RING"), completionFlag = { id = 64197 },
            text = atlas.localizedField("GUIDE_1503_PLACE_STONE_RING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_PLACE_STONE_RING_TEXT") },
        { key = "Place the Runed Band", title = atlas.localizedField("GUIDE_TITLE_PLACE_RUNED_BAND"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PLACE_RUNED_BAND"), completionFlag = { id = 64198 },
            text = atlas.localizedField("GUIDE_1503_PLACE_RUNED_BAND_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_PLACE_RUNED_BAND_TEXT") },
        { key = "Place the Signet Ring", title = atlas.localizedField("GUIDE_TITLE_PLACE_SIGNET_RING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PLACE_SIGNET_RING"), completionFlag = { id = 64201 },
            text = atlas.localizedField("GUIDE_1503_PLACE_SIGNET_RING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_PLACE_SIGNET_RING_TEXT") },
        { key = "Place the Silver Ring", title = atlas.localizedField("GUIDE_TITLE_PLACE_SILVER_RING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PLACE_SILVER_RING"), completionFlag = { id = 64200 },
            text = atlas.localizedField("GUIDE_1503_PLACE_SILVER_RING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_PLACE_SILVER_RING_TEXT") },
        { key = "Place the Gold Band", title = atlas.localizedField("GUIDE_TITLE_PLACE_GOLD_BAND"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PLACE_GOLD_BAND"), completionFlag = { id = 64199 },
            text = atlas.localizedField("GUIDE_1503_PLACE_GOLD_BAND_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_PLACE_GOLD_BAND_TEXT") },
        { key = "Obtain the Hand of Nilganihmaht", title = atlas.localizedField("GUIDE_TITLE_OBTAIN_HAND_NILGANIHMAHT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OBTAIN_HAND_NILGANIHMAHT"), completionFlag = { id = 64202 },
            text = atlas.localizedField("GUIDE_1503_OBTAIN_HAND_NILGANIHMAHT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1503_OBTAIN_HAND_NILGANIHMAHT_TEXT") },
    },
}

-- https://www.wowhead.com/guide/rare-mounts-in-wow
-- https://www.wowhead.com/npc=64403/alani
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Thundering_Ruby_Cloud_Serpent
atlas.mountGuides[517] = {
    spell = 132036,
    points = {
        mapPoint(1530, .810, .296, npcNames[163463][1], npcNames[163463][2], 163463),
        mapPoint(390, .228, .275, atlas.localizedField("GUIDE_LEGACY_ENTRANCE_GUO_LAI_HALLS"), atlas.localeText("enUS", "GUIDE_LEGACY_ENTRANCE_GUO_LAI_HALLS")),
        atlas.navigationPoints[517][1], atlas.navigationPoints[517][2],
    },
    sections = {
        { key = "Choose the Vale's phase", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_VALES_PHASE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_VALES_PHASE"),
            text = atlas.localizedField("GUIDE_517_CHOOSE_VALES_PHASE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_517_CHOOSE_VALES_PHASE_TEXT") },
        { key = "Make a Sky Crystal", title = atlas.localizedField("GUIDE_TITLE_MAKE_SKY_CRYSTAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MAKE_SKY_CRYSTAL"),
            text = atlas.localizedField("GUIDE_517_MAKE_SKY_CRYSTAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_517_MAKE_SKY_CRYSTAL_TEXT") },
        { key = "Break Alani's shroud", title = atlas.localizedField("GUIDE_TITLE_BREAK_ALANIS_SHROUD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BREAK_ALANIS_SHROUD"),
            text = atlas.localizedField("GUIDE_517_BREAK_ALANIS_SHROUD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_517_BREAK_ALANIS_SHROUD_TEXT") },
        { key = "Buy the reins", title = atlas.localizedField("GUIDE_TITLE_BUY_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_REINS"),
            text = atlas.localizedField("GUIDE_517_BUY_REINS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_517_BUY_REINS_TEXT") },
    },
}

-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L123162-L123169
-- https://warcraft.wiki.gg/wiki/Flayedwing_Transporter
-- https://www.wowhead.com/quest=63714/to-the-vault
do
    local function starterProgress(item, quest)
        local section = { progressQuest = quest }
        return function()
            return atlas.hasBagItem(item) or atlas.progressGuideSectionActive(section)
                or atlas.questProgressStepCompleted(quest, false)
        end
    end
    local core = { id = 64529, account = false, point = 3 }
    local crystal = { id = 64530, account = false, point = 4 }
    local transporter = point(1961, .608, .285, npcNames[180548][1], npcNames[180548][2], atlas.localizedField("GUIDE_LEGACY_KEEPERS_RESPITE"), atlas.localeText("enUS", "GUIDE_LEGACY_KEEPERS_RESPITE"), 180548)
    local vault = { key = "Reach the Vault of Secrets", title = atlas.localizedField("GUIDE_TITLE_REACH_VAULT_SECRETS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_VAULT_SECRETS"),
        text = atlas.localizedField("GUIDE_LEGACY_REACH_VAULT_SECRETS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_REACH_VAULT_SECRETS_TEXT") }
    local worldcracker = mapPoint(1961, .471, .355, npcNames[180032][1], npcNames[180032][2], 180032)
    local reliwik = point(1961, .563, .662, npcNames[180160][1], npcNames[180160][2], atlas.localizedField("GUIDE_LEGACY_VAULT_SECRETS"), atlas.localeText("enUS", "GUIDE_LEGACY_VAULT_SECRETS"), 180160)

    -- https://trueendgame.com/forsworn-aquilon/
    -- https://warcraft.wiki.gg/wiki/Wild_Worldcracker
    -- https://www.wowhead.com/quest=64529/intact-aquilon-core
    -- https://www.wowhead.com/npc=180339/deos
    atlas.mountGuides[1493] = { spell = 353877,
        points = {
            mapPoint(1961, .568, .326, npcNames[180028][1], npcNames[180028][2], 180028),
            worldcracker,
            point(1961, .620, .248, npcNames[180339][1], npcNames[180339][2], atlas.localizedField("GUIDE_LEGACY_KEEPERS_RESPITE"), atlas.localeText("enUS", "GUIDE_LEGACY_KEEPERS_RESPITE"), 180339),
        },
        sections = {
            { key = "Escort Popo", title = atlas.localizedField("GUIDE_TITLE_ESCORT_POPO"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ESCORT_POPO"),
                text = atlas.localizedField("GUIDE_1493_ESCORT_POPO_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1493_ESCORT_POPO_TEXT") },
            { key = "Loot the core", title = atlas.localizedField("GUIDE_TITLE_LOOT_CORE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_CORE"),
                liveProgress = true, countComplete = starterProgress(187282, core),
                text = atlas.localizedField("GUIDE_1493_LOOT_CORE_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1493_LOOT_CORE_TEXT") },
            { key = "Take the core to Deos", title = atlas.localizedField("GUIDE_TITLE_TAKE_CORE_DEOS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TAKE_CORE_DEOS"), completionFlag = core,
                text = atlas.localizedField("GUIDE_1493_TAKE_CORE_DEOS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1493_TAKE_CORE_DEOS_TEXT") },
        },
    }

    -- https://trueendgame.com/mastercraft-gravewing/
    -- https://warcraft.wiki.gg/wiki/Gravewing_Crystal
    -- https://www.wowhead.com/quest=64530/gravewing-crystal
    -- https://www.wowhead.com/npc=180334/the-stonewright
    atlas.mountGuides[803] = { spell = 215545,
        points = {
            transporter,
            point(1961, .465, .796, npcNames[179974][1], npcNames[179974][2], atlas.localizedField("GUIDE_LEGACY_VAULT_SECRETS"), atlas.localeText("enUS", "GUIDE_LEGACY_VAULT_SECRETS"), 179974),
            point(1961, .457, .800, npcNames[179985][1], npcNames[179985][2], atlas.localizedField("GUIDE_LEGACY_VAULT_SECRETS"), atlas.localeText("enUS", "GUIDE_LEGACY_VAULT_SECRETS"), 179985),
            point(1961, .620, .248, npcNames[180334][1], npcNames[180334][2], atlas.localizedField("GUIDE_LEGACY_KEEPERS_RESPITE"), atlas.localeText("enUS", "GUIDE_LEGACY_KEEPERS_RESPITE"), 180334),
        },
        sections = {
            vault,
            { key = "Defend the repairs", title = atlas.localizedField("GUIDE_TITLE_DEFEND_REPAIRS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEND_REPAIRS"),
                text = atlas.localizedField("GUIDE_803_DEFEND_REPAIRS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_803_DEFEND_REPAIRS_TEXT") },
            { key = "Loot the crystal", title = atlas.localizedField("GUIDE_TITLE_LOOT_CRYSTAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_CRYSTAL"),
                liveProgress = true, countComplete = starterProgress(187283, crystal),
                text = atlas.localizedField("GUIDE_803_LOOT_CRYSTAL_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_803_LOOT_CRYSTAL_TEXT") },
            { key = "Take the crystal to the Stonewright", title = atlas.localizedField("GUIDE_TITLE_TAKE_CRYSTAL_STONEWRIGHT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TAKE_CRYSTAL_STONEWRIGHT"), completionFlag = crystal,
                text = atlas.localizedField("GUIDE_803_TAKE_CRYSTAL_STONEWRIGHT_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_803_TAKE_CRYSTAL_STONEWRIGHT_TEXT") },
        },
    }

    -- https://trueendgame.com/garnet-razorwing/
    -- https://www.wowhead.com/object=369435/uncorrupted-razorwing-egg
    -- https://warcraft.wiki.gg/wiki/Reliwik_the_Defiant
    atlas.mountGuides[1509] = { spell = 354360,
        points = { transporter, reliwik },
        sections = {
            vault,
            { key = "Check the nest", title = atlas.localizedField("GUIDE_TITLE_CHECK_NEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHECK_NEST"),
                text = atlas.localizedField("GUIDE_1509_CHECK_NEST_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1509_CHECK_NEST_TEXT") },
            { key = "Obtain the Garnet Razorwing", title = atlas.localizedField("GUIDE_TITLE_OBTAIN_GARNET_RAZORWING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OBTAIN_GARNET_RAZORWING"), completionMount = 1509,
                text = atlas.localizedField("GUIDE_1509_OBTAIN_GARNET_RAZORWING_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1509_OBTAIN_GARNET_RAZORWING_TEXT") },
        },
    }

    -- https://warcraft.wiki.gg/wiki/Konthrogz_the_Obliterator
    -- https://www.wowhead.com/npc=179472/konthrogz-the-obliterator#comments
    -- https://www.wowhead.com/ru/npc=179472#comments
    atlas.mountGuides[1514] = { spell = 356501,
        points = {
            mapPoint(1961, .526, .216, npcNames[177903][1], npcNames[177903][2], 177903),
            mapPoint(1961, .446, .296, npcNames[179684][1], npcNames[179684][2], 179684),
            worldcracker, reliwik,
        },
        sections = {
            { key = "Look for a portal after a kill", title = atlas.localizedField("GUIDE_TITLE_LOOK_PORTAL_AFTER_KILL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOK_PORTAL_AFTER_KILL"),
                text = atlas.localizedField("GUIDE_1514_LOOK_PORTAL_AFTER_KILL_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1514_LOOK_PORTAL_AFTER_KILL_TEXT") },
            { key = "Watch for the zone announcement", title = atlas.localizedField("GUIDE_TITLE_WATCH_ZONE_ANNOUNCEMENT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WATCH_ZONE_ANNOUNCEMENT"),
                text = atlas.localizedField("GUIDE_1514_WATCH_ZONE_ANNOUNCEMENT_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1514_WATCH_ZONE_ANNOUNCEMENT_TEXT") },
            { key = "Obtain the Rampaging Mauler", title = atlas.localizedField("GUIDE_TITLE_OBTAIN_RAMPAGING_MAULER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OBTAIN_RAMPAGING_MAULER"), completionMount = 1514,
                text = atlas.localizedField("GUIDE_1514_OBTAIN_RAMPAGING_MAULER_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1514_OBTAIN_RAMPAGING_MAULER_TEXT") },
        },
    }
end

-- https://news.blizzard.com/en-us/article/23722476/shadowlands-mounts-pets-and-more-part-2
-- https://warcraft.wiki.gg/wiki/Dusklight_Razorwing
-- https://www.wowhead.com/item=187054/lost-razorwing-egg
-- https://www.wowhead.com/object=369246/razorwing-nest
local returnedEggs = { id = 64274, label = "UI_RETURNED_EGGS" }
atlas.mountGuides[1510] = {
    spell = 354361, actionGoal = returnedEggs,
    points = {
        mapPoint(1961, .378, .488, atlas.localizedField("GUIDE_LEGACY_WESTERN_DEVOURERS"), atlas.localeText("enUS", "GUIDE_LEGACY_WESTERN_DEVOURERS")),
        mapPoint(1961, .548, .203, atlas.localizedField("GUIDE_LEGACY_NORTHERN_DEVOURERS"), atlas.localeText("enUS", "GUIDE_LEGACY_NORTHERN_DEVOURERS")),
        atlas.navigationPoints[1510][1],
    },
    sections = {
        { key = "Recover the lost eggs", title = atlas.localizedField("GUIDE_TITLE_RECOVER_LOST_EGGS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RECOVER_LOST_EGGS"),
            text = atlas.localizedField("GUIDE_1510_RECOVER_LOST_EGGS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1510_RECOVER_LOST_EGGS_TEXT") },
        { key = "Return ten eggs to the nest", title = atlas.localizedField("GUIDE_TITLE_RETURN_TEN_EGGS_NEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RETURN_TEN_EGGS_NEST"), completionFlag = returnedEggs,
            text = atlas.localizedField("GUIDE_1510_RETURN_TEN_EGGS_NEST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1510_RETURN_TEN_EGGS_NEST_TEXT") },
    },
}

-- https://warcraft.wiki.gg/wiki/Invasive_Mawshroom
-- https://www.wowhead.com/object=369329/invasive-mawshroom
-- https://www.wowhead.com/item=187153/tasty-mawshroom
-- https://www.wowhead.com/item=186646/darkmaul#comments
-- https://warcraft.wiki.gg/wiki/Darkmaul_(Korthia)
do
    local points, route = { atlas.navigationPoints[1507][1] }, {}
    -- Alternate spawns of the five daily treasures, grouped by object ID.
    local mushroomGroups = {
        { { .607, .382 }, { .603, .416 }, { .582, .405 }, { .573, .394 }, { .542, .412 }, { .568, .515 } },
        { { .537, .379 }, { .514, .468 }, { .485, .412 }, { .494, .407 }, { .499, .325 }, { .495, .317 } },
        { { .551, .164 }, { .524, .250 }, { .456, .343 }, { .436, .366 }, { .423, .346 }, { .421, .358 } },
        { { .420, .325 }, { .395, .307 }, { .397, .348 }, { .388, .338 }, { .374, .347 }, { .357, .311 } },
        { { .396, .300 }, { .412, .449 }, { .452, .479 }, { .465, .485 }, { .434, .563 }, { .548, .555 } },
    }
    for group, spawns in ipairs(mushroomGroups) do
        local links = {}
        for _, xy in ipairs(spawns) do
            points[#points + 1] = mapPoint(1961, xy[1], xy[2], atlas.localizedField("GUIDE_LEGACY_INVASIVE_MAWSHROOM"), atlas.localeText("enUS", "GUIDE_LEGACY_INVASIVE_MAWSHROOM"))
            links[#links + 1] = "{point:" .. #points .. "}"
        end
        route[group] = group .. ". " .. table.concat(links, ", ")
    end
    local routeText = "\n\n" .. table.concat(route, "\n")
    local feedings = { id = 64376, label = "UI_FEEDINGS" }
    atlas.mountGuides[1507] = {
        spell = 354358, points = points, actionGoal = feedings,
        sections = {
            { key = "Search the trees for mawshrooms", title = atlas.localizedField("GUIDE_TITLE_SEARCH_TREES_MAWSHROOMS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SEARCH_TREES_MAWSHROOMS"),
                text = atlas.localizedField("GUIDE_1507_SEARCH_TREES_MAWSHROOMS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1507_SEARCH_TREES_MAWSHROOMS_TEXT") },
            { key = "Search from east to west", title = atlas.localizedField("GUIDE_TITLE_SEARCH_EAST_WEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SEARCH_EAST_WEST"),
                text = atlas.localizedField("GUIDE_1507_SEARCH_EAST_WEST_TEXT"):format(routeText),
                englishText = atlas.localeText("enUS", "GUIDE_1507_SEARCH_EAST_WEST_TEXT"):format(routeText) },
            { key = "Feed Darkmaul ten times", title = atlas.localizedField("GUIDE_TITLE_FEED_DARKMAUL_TEN_TIMES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FEED_DARKMAUL_TEN_TIMES"), completionFlag = feedings,
                text = atlas.localizedField("GUIDE_1507_FEED_DARKMAUL_TEN_TIMES_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_1507_FEED_DARKMAUL_TEN_TIMES_TEXT") },
        },
    }
end

-- https://warcraft.wiki.gg/wiki/Halaa
-- https://warcraft.wiki.gg/wiki/Mysteries_of_Lok-rath
-- https://www.wowhead.com/guide/lord-of-the-reins-the-complete-mount-collecting-guide-3822
do
    local vendors = {
        point(107, .428, .426, npcNames[21485][1], npcNames[21485][2], atlas.localizedField("GUIDE_LEGACY_HALAA_NAGRAND"), atlas.localeText("enUS", "GUIDE_LEGACY_HALAA_NAGRAND"), 21485),
        point(107, .428, .426, npcNames[21474][1], npcNames[21474][2], atlas.localizedField("GUIDE_LEGACY_HALAA_NAGRAND"), atlas.localeText("enUS", "GUIDE_LEGACY_HALAA_NAGRAND"), 21474),
        point(107, .420, .420, atlas.localizedField("GUIDE_LEGACY_HALAA"), atlas.localeText("enUS", "GUIDE_LEGACY_HALAA"), atlas.localizedField("GUIDE_LEGACY_NAGRAND_OUTLAND"), atlas.localeText("enUS", "GUIDE_LEGACY_NAGRAND_OUTLAND")),
    }
    vendors[1].faction, vendors[2].faction = "Alliance", "Horde"
    local control = { key = "Take control of Halaa", title = atlas.localizedField("GUIDE_TITLE_TAKE_CONTROL_HALAA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TAKE_CONTROL_HALAA"),
        text = atlas.localizedField("GUIDE_LEGACY_TAKE_CONTROL_HALAA_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_TAKE_CONTROL_HALAA_TEXT") }
    local tokens = { key = "Collect Halaa tokens", title = atlas.localizedField("GUIDE_TITLE_COLLECT_HALAA_TOKENS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLLECT_HALAA_TOKENS"),
        text = atlas.localizedField("GUIDE_LEGACY_COLLECT_HALAA_TOKENS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_COLLECT_HALAA_TOKENS_TEXT") }
    local mission = { key = "Get tokens from a garrison mission", title = atlas.localizedField("GUIDE_TITLE_GET_TOKENS_GARRISON_MISSION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_TOKENS_GARRISON_MISSION"),
        text = atlas.localizedField("GUIDE_LEGACY_GET_TOKENS_GARRISON_MISSION_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_LEGACY_GET_TOKENS_GARRISON_MISSION_TEXT") }
    local function talbuk(id, spell, battle, research)
        local reward = atlas.mountRewardItems[id][1]
        local price = "%d × {item:26045} + %d × {item:26044}"
        local buy = { key = "Buy the reins in Halaa", title = atlas.localizedField("GUIDE_TITLE_BUY_REINS_HALAA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_REINS_HALAA"), completionMount = id,
            text = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}\n\n"
                .. atlas.localizedField("GUIDE_LEGACY_BUY_REINS_HALAA_TEXT"):format(reward.item)
                .. price:format(battle, research) .. ".",
            englishText = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}\n\n"
                .. atlas.localeText("enUS", "GUIDE_LEGACY_BUY_REINS_HALAA_TEXT"):format(reward.item)
                .. price:format(battle, research) .. "." }
        atlas.mountGuides[id] = { spell = spell, points = vendors, sections = { control, tokens, mission, buy } }
    end
    talbuk(151, 34790, 100, 20)
    talbuk(171, 39316, 70, 15)
end

-- https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-trading-post
-- https://news.blizzard.com/en-us/article/23442725/warlords-of-draenor-mounts-pets-and-more
-- https://www.wowhead.com/faction=1710/shatari-defense
-- https://www.warcraftmounts.com/mounts/ironsidewarwolf.php
do
    local function tradingPost(id, factionID, farmPoint, repText, englishRepText)
        local vendor, reward = atlas.journalVendorCorrections[id], atlas.mountRewardItems[id][1]
        local build = { key = "Open the Trading Post", title = atlas.localizedField("GUIDE_TITLE_OPEN_TRADING_POST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_TRADING_POST"), completionTradingPost = id,
            text = atlas.localizedField("GUIDE_LEGACY_OPEN_TRADING_POST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_LEGACY_OPEN_TRADING_POST_TEXT") }
        local grind = { key = "Reach Exalted", title = atlas.localizedField("GUIDE_TITLE_REACH_EXALTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_EXALTED"),
            completionStanding = { factionID = factionID, rank = 8 },
            text = atlas.localizedField("GUIDE_LEGACY_REACH_EXALTED_TEXT"):format(repText),
            englishText = atlas.localeText("enUS", "GUIDE_LEGACY_REACH_EXALTED_TEXT"):format(englishRepText) }
        local buy = { key = "Buy the mount at your Trading Post", title = atlas.localizedField("GUIDE_TITLE_BUY_MOUNT_TRADING_POST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_MOUNT_TRADING_POST"),
            text = atlas.localizedField("GUIDE_LEGACY_BUY_MOUNT_TRADING_POST_TEXT"):format(vendor.faction, vendor.npc, reward.item),
            englishText = atlas.localeText("enUS", "GUIDE_LEGACY_BUY_MOUNT_TRADING_POST_TEXT"):format(vendor.faction, vendor.npc, reward.item) }
        atlas.mountGuides[id] = { spell = vendor.spell, points = { farmPoint }, sections = { build, grind, buy } }
    end
    tradingPost(618, 1710, mapPoint(535, .690, .040, atlas.localizedField("GUIDE_LEGACY_BLADEFURYS_COMMAND"), atlas.localeText("enUS", "GUIDE_LEGACY_BLADEFURYS_COMMAND")),
        atlas.localizedField("GUIDE_LEGACY_TEXT_SIDE_ALLIANCE_KILL_IRON_HORDE_TROOPS_BLADEFURYS"),
        atlas.localeText("enUS", "GUIDE_LEGACY_TEXT_SIDE_ALLIANCE_KILL_IRON_HORDE_TROOPS_BLADEFURYS"))
    tradingPost(645, 1708, mapPoint(543, .475, .301, atlas.localizedField("GUIDE_SHARED_PIT"), atlas.localeText("enUS", "GUIDE_SHARED_PIT")),
        atlas.localizedField("GUIDE_LEGACY_TEXT_SIDE_HORDE_RAISE_REPUTATION_LAUGHING_SKULL_ORCS"),
        atlas.localeText("enUS", "GUIDE_LEGACY_TEXT_SIDE_HORDE_RAISE_REPUTATION_LAUGHING_SKULL_ORCS"))
end

-- https://www.wowhead.com/news/nazjatar-spotlight-bodyguards-how-to-level-and-rank-rewards-293819
-- https://www.wowhead.com/guide/mount-collecting-battle-for-azeroth
-- https://warcraft.wiki.gg/wiki/Wild_Tame
-- https://warcraft.wiki.gg/wiki/Good_Girl
do
    -- Intro credit accepts any ally. A personal reward quest also confirms the named companion.
    -- https://www.wowhead.com/achievement=13753 and https://www.wowhead.com/achievement=13749 (rank 20)
    local function snapdragon(id, basePoint, factionID, personalQuests, introID, startText, englishStart, ally, englishAlly)
        local source = atlas.questMountRewards[id]
        local quest = source.quests[1]
        local train = { key = "Raise your ally to rank 20", title = atlas.localizedField("GUIDE_TITLE_RAISE_ALLY_RANK_20"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RAISE_ALLY_RANK_20"),
            completionFriendship = { factionID = factionID, threshold = 5700 },
            text = atlas.localizedField("GUIDE_LEGACY_RAISE_ALLY_RANK_20_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_LEGACY_RAISE_ALLY_RANK_20_TEXT") }
        local start = { key = "Choose your combat ally", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_COMBAT_ALLY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_COMBAT_ALLY"),
            autoKey = "companion:" .. factionID, completionAll = { introID, personalQuests },
            text = atlas.localizedField("GUIDE_LEGACY_CHOOSE_COMBAT_ALLY_TEXT", { startText, introID }, { englishStart, introID }),
            englishText = atlas.localeText("enUS", "GUIDE_LEGACY_CHOOSE_COMBAT_ALLY_TEXT", englishStart, introID) }
        local gift = { key = "Accept your ally's gift", title = atlas.localizedField("GUIDE_TITLE_ACCEPT_ALLYS_GIFT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ACCEPT_ALLYS_GIFT"),
            completionFlag = { id = quest.id },
            text = atlas.localizedField("GUIDE_LEGACY_ACCEPT_ALLYS_GIFT_TEXT"):format(ally, quest.id, quest.item),
            englishText = atlas.localeText("enUS", "GUIDE_LEGACY_ACCEPT_ALLYS_GIFT_TEXT"):format(englishAlly, quest.id, quest.item) }
        atlas.mountGuides[id] = { spell = source.spell, points = { basePoint }, sections = { start, train, gift } }
    end
    snapdragon(1255, point(1355, .394, .535, atlas.localizedField("OBJECT_332622"), atlas.localeText("enUS", "OBJECT_332622"), atlas.localizedField("GUIDE_LEGACY_MEZZAMERE"), atlas.localeText("enUS", "GUIDE_LEGACY_MEZZAMERE")),
        2375, { 56777, 56778, 56779, 56780, 56217 }, 57006,
        atlas.localizedField("GUIDE_LEGACY_TEXT_SIDE_ALLIANCE_START_NAZJATAR_CAMPAIGN_BORALUS_FOLLOW"),
        atlas.localeText("enUS", "GUIDE_LEGACY_TEXT_SIDE_ALLIANCE_START_NAZJATAR_CAMPAIGN_BORALUS_FOLLOW"),
        atlas.localizedField("GUIDE_LEGACY_HUNTER_AKANA"), atlas.localeText("enUS", "GUIDE_LEGACY_HUNTER_AKANA"))
    snapdragon(1256, point(1355, .498, .646, atlas.localizedField("OBJECT_322805"), atlas.localeText("enUS", "OBJECT_322805"), atlas.localizedField("GUIDE_LEGACY_NEWHOME"), atlas.localeText("enUS", "GUIDE_LEGACY_NEWHOME")),
        2389, { 56813, 56814, 56815, 56816, 56817, 56214 }, 57005,
        atlas.localizedField("GUIDE_LEGACY_TEXT_SIDE_HORDE_START_NAZJATAR_CAMPAIGN_DAZARALOR_FOLLOW"),
        atlas.localeText("enUS", "GUIDE_LEGACY_TEXT_SIDE_HORDE_START_NAZJATAR_CAMPAIGN_DAZARALOR_FOLLOW"),
        atlas.localizedField("GUIDE_LEGACY_NERI_SHARPFIN"), atlas.localeText("enUS", "GUIDE_LEGACY_NERI_SHARPFIN"))
end

-- https://www.method.gg/guides/mounts/ochre-dreamtalon-mount-guide
-- https://www.wowhead.com/item=210774/reins-of-the-ochre-dreamtalon
-- https://www.wowhead.com/quest=77711/and-a-pinch-of-magic
atlas.mountGuides[1834] = {
    spell = 427041,
    points = {
        mapPoint(2200, .4868, .6790, npcNames[209253][1], npcNames[209253][2], 209253),
        point(2200, .4959, .6281, npcNames[208337][1], npcNames[208337][2], atlas.localizedField("GUIDE_LEGACY_CENTRAL_ENCAMPMENT"), atlas.localeText("enUS", "GUIDE_LEGACY_CENTRAL_ENCAMPMENT"), 208337),
        atlas.localizedPoint(mapPoint(2200, .5111, .6570), "GUIDE_LEGACY_FILL_BUCKET_2"),
        point(2200, .510, .310, atlas.localizedField("GUIDE_LEGACY_FISH_BONES"), atlas.localeText("enUS", "GUIDE_LEGACY_FISH_BONES"), atlas.localizedField("GUIDE_LEGACY_EYE_YSERA"), atlas.localeText("enUS", "GUIDE_LEGACY_EYE_YSERA"), nil, nil, true),
        point(2200, .4987, .6165, npcNames[207627][1], npcNames[207627][2], atlas.localizedField("GUIDE_LEGACY_CENTRAL_ENCAMPMENT"), atlas.localeText("enUS", "GUIDE_LEGACY_CENTRAL_ENCAMPMENT"), 207627),
        mapPoint(2200, .4115, .7597, atlas.localizedField("GUIDE_LEGACY_TURTLE_EGGS"), atlas.localeText("enUS", "GUIDE_LEGACY_TURTLE_EGGS"), nil, nil, true),
        mapPoint(2200, .5646, .5518, atlas.localizedField("GUIDE_LEGACY_LASHERS"), atlas.localeText("enUS", "GUIDE_LEGACY_LASHERS"), nil, nil, true),
        mapPoint(2200, .630, .520, atlas.localizedField("GUIDE_LEGACY_FLAME_CORRUPTED_PLANTS"), atlas.localeText("enUS", "GUIDE_LEGACY_FLAME_CORRUPTED_PLANTS"), nil, nil, true),
        mapPoint(2200, .487, .680, npcNames[209571][1], npcNames[209571][2], 209571),
    },
    sections = {
        { key = "Some Water...", title = atlas.localizedField("GUIDE_TITLE_SOME_WATER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SOME_WATER"),
            progressQuest = { id = 77677, point = 1 },
            text = atlas.localizedField("GUIDE_1834_SOME_WATER_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1834_SOME_WATER_TEXT") },
        { key = "A Dash of Minerals...", title = atlas.localizedField("GUIDE_TITLE_DASH_MINERALS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DASH_MINERALS"),
            progressQuest = { id = 78398, point = 2 },
            text = atlas.localizedField("GUIDE_1834_DASH_MINERALS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1834_DASH_MINERALS_TEXT") },
        { key = "The Right Food...", title = atlas.localizedField("GUIDE_TITLE_RIGHT_FOOD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RIGHT_FOOD"),
            progressQuest = { id = 77697, point = 1 },
            text = atlas.localizedField("GUIDE_1834_RIGHT_FOOD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1834_RIGHT_FOOD_TEXT") },
        { key = "And a Pinch of Magic", title = atlas.localizedField("GUIDE_TITLE_PINCH_MAGIC"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PINCH_MAGIC"),
            progressQuest = { id = 77711, point = 2 },
            text = atlas.localizedField("GUIDE_1834_PINCH_MAGIC_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1834_PINCH_MAGIC_TEXT") },
        { key = "A Little Hope is Never Without Worth", title = atlas.localizedField("GUIDE_TITLE_LITTLE_HOPE_NEVER_WITHOUT_WORTH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LITTLE_HOPE_NEVER_WITHOUT_WORTH"),
            progressQuest = { id = 77762, point = 2 },
            text = atlas.localizedField("GUIDE_1834_LITTLE_HOPE_NEVER_WITHOUT_WORTH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1834_LITTLE_HOPE_NEVER_WITHOUT_WORTH_TEXT") },
    },
}

-- https://www.wowhead.com/guide/the-war-within/siren-isle-rewards-guide
-- https://www.method.gg/guides/mounts/prismatic-snapdragon-mount-guide
-- https://www.method.gg/guides/how-the-storm-works-on-siren-isle
atlas.mountGuides[2469] = {
    spell = 474086,
    points = {
        mapPoint(2369, .7095, .4866, npcNames[235216][1], npcNames[235216][2], 235216),
        mapPoint(2369, .7123, .4745, npcNames[233694][1], npcNames[233694][2], 233694),
        mapPoint(2369, .6920, .4922, npcNames[227815][1], npcNames[227815][2], 227815),
        mapPoint(2339, .418, .262, npcNames[232132][1], npcNames[232132][2], 232132),
        mapPoint(2369, .6920, .4585, npcNames[228099][1], npcNames[228099][2], 228099),
        mapPoint(2369, .4449, .2270, atlas.localizedField("GUIDE_SHARED_FORGOTTEN_VAULT_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_FORGOTTEN_VAULT_ENTRANCE")),
        mapPoint(2369, .7095, .4866, npcNames[235237][1], npcNames[235237][2], 235237),
        mapPoint(2369, .7095, .4866, npcNames[235243][1], npcNames[235243][2], 235243),
        mapPoint(2369, .7095, .4866, npcNames[235250][1], npcNames[235250][2], 235250),
    },
    sections = {
        { key = "A Lifeline", title = atlas.localizedField("GUIDE_TITLE_LIFELINE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LIFELINE"),
            progressQuest = { id = 86482, point = 1 },
            text = atlas.localizedField("GUIDE_2469_LIFELINE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2469_LIFELINE_TEXT") },
        { key = "Snap To It", title = atlas.localizedField("GUIDE_TITLE_SNAP"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SNAP"),
            progressQuest = { id = 86483, point = 7 },
            text = atlas.localizedField("GUIDE_2469_SNAP_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2469_SNAP_TEXT") },
        { key = "Temper Like A Tempest", title = atlas.localizedField("GUIDE_TITLE_TEMPER_LIKE_TEMPEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TEMPER_LIKE_TEMPEST"),
            progressQuest = { id = 86484, point = 8 },
            text = atlas.localizedField("GUIDE_2469_TEMPER_LIKE_TEMPEST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2469_TEMPER_LIKE_TEMPEST_TEXT") },
        { key = "A Loyal Friend", title = atlas.localizedField("GUIDE_TITLE_LOYAL_FRIEND"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOYAL_FRIEND"),
            progressQuest = { id = 86485, point = 9 },
            text = atlas.localizedField("GUIDE_2469_LOYAL_FRIEND_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2469_LOYAL_FRIEND_TEXT") },
        { key = "Colors from conversations and caches", title = atlas.localizedField("GUIDE_TITLE_COLORS_CONVERSATIONS_CACHES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLORS_CONVERSATIONS_CACHES"),
            text = atlas.localizedField("GUIDE_2469_COLORS_CONVERSATIONS_CACHES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2469_COLORS_CONVERSATIONS_CACHES_TEXT") },
        { key = "Colors from invasions and the storm", title = atlas.localizedField("GUIDE_TITLE_COLORS_INVASIONS_STORM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLORS_INVASIONS_STORM"),
            text = atlas.localizedField("GUIDE_2469_COLORS_INVASIONS_STORM_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_2469_COLORS_INVASIONS_STORM_TEXT") },
    },
}

-- https://www.wowhead.com/guide/how-to-skip-intro-campaigns-and-unlock-world-quests-for-alts-in-every-expansion-34723
-- https://www.wowhead.com/item=168827/scrapforged-mechaspider
-- https://trueendgame.com/scrapforged-mechaspider/
-- https://www.wow-pro.com/mechagon-neutral/
atlas.mountGuides[1253] = {
    spell = 299159,
    points = {
        point(1462, .715, .388, npcNames[150573][1], npcNames[150573][2], atlas.localizedField("GUIDE_LEGACY_RUSTBOLT"), atlas.localeText("enUS", "GUIDE_LEGACY_RUSTBOLT"), 150573),
        mapPoint(1161, .674, .156, npcNames[150208][1], npcNames[150208][2], 150208),
        mapPoint(1165, .531, .433, npcNames[152504][1], npcNames[152504][2], 152504),
        point(1462, .6334, .4292, npcNames[152321][1], npcNames[152321][2], atlas.localizedField("GUIDE_LEGACY_MECHAGON_BONDOS_YARD"), atlas.localeText("enUS", "GUIDE_LEGACY_MECHAGON_BONDOS_YARD"), 152321),
        point(1462, .801, .558, atlas.localizedField("GUIDE_LEGACY_CRABS_SHORE"), atlas.localeText("enUS", "GUIDE_LEGACY_CRABS_SHORE"), atlas.localizedField("GUIDE_LEGACY_MECHAGON"), atlas.localeText("enUS", "GUIDE_LEGACY_MECHAGON"), nil, nil, true),
        point(1462, .8668, .2832, npcNames[152315][1], npcNames[152315][2], atlas.localizedField("GUIDE_LEGACY_MECHAGON"), atlas.localeText("enUS", "GUIDE_LEGACY_MECHAGON"), 152315, nil, true),
        point(1462, .6099, .4316, atlas.localizedField("GUIDE_LEGACY_STEELARM_PILLAGERS"), atlas.localeText("enUS", "GUIDE_LEGACY_STEELARM_PILLAGERS"), atlas.localizedField("GUIDE_LEGACY_MECHAGON"), atlas.localeText("enUS", "GUIDE_LEGACY_MECHAGON"), nil, nil, true),
        point(1462, .600, .267, atlas.localizedField("GUIDE_LEGACY_SCRAPBONE_DEN"), atlas.localeText("enUS", "GUIDE_LEGACY_SCRAPBONE_DEN"), atlas.localizedField("GUIDE_LEGACY_MECHAGON"), atlas.localeText("enUS", "GUIDE_LEGACY_MECHAGON"), nil, nil, true),
        point(1462, .5583, .6263, atlas.localizedField("GUIDE_LEGACY_RECYCLERIZER_DX_82"), atlas.localeText("enUS", "GUIDE_LEGACY_RECYCLERIZER_DX_82"), atlas.localizedField("GUIDE_LEGACY_MECHAGON"), atlas.localeText("enUS", "GUIDE_LEGACY_MECHAGON")),
        point(1462, .714, .324, npcNames[150359][1], npcNames[150359][2], atlas.localizedField("GUIDE_LEGACY_RUSTBOLT"), atlas.localeText("enUS", "GUIDE_LEGACY_RUSTBOLT"), 150359),
        point(1462, .612, .373, atlas.localizedField("GUIDE_LEGACY_CHARGING_STATION"), atlas.localeText("enUS", "GUIDE_LEGACY_CHARGING_STATION"), atlas.localizedField("GUIDE_LEGACY_MECHAGON"), atlas.localeText("enUS", "GUIDE_LEGACY_MECHAGON")),
    },
    sections = {
        { key = "Unlock Mechagon", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_MECHAGON"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_MECHAGON"), completionFlag = { id = 55736 },
            text = atlas.localizedField("GUIDE_1253_UNLOCK_MECHAGON_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_UNLOCK_MECHAGON_TEXT") },
        { key = "Shop Project", title = atlas.localizedField("GUIDE_TITLE_SHOP_PROJECT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SHOP_PROJECT"),
            progressQuest = { id = 55608, point = 1 },
            text = atlas.localizedField("GUIDE_1253_SHOP_PROJECT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_SHOP_PROJECT_TEXT") },
        { key = "Right Bot for the Job", title = atlas.localizedField("GUIDE_TITLE_RIGHT_BOT_JOB"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RIGHT_BOT_JOB"),
            progressQuest = { id = 54086, point = 1 },
            text = atlas.localizedField("GUIDE_1253_RIGHT_BOT_JOB_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_RIGHT_BOT_JOB_TEXT") },
        { key = "Ready to Rumble", title = atlas.localizedField("GUIDE_TITLE_READY_RUMBLE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_READY_RUMBLE"),
            progressQuest = { id = 54929, point = 1 },
            text = atlas.localizedField("GUIDE_1253_READY_RUMBLE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_READY_RUMBLE_TEXT") },
        { key = "Knock 'Em Out The Box", title = atlas.localizedField("GUIDE_TITLE_KNOCK_EM_OUT_BOX"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_KNOCK_EM_OUT_BOX"),
            progressQuest = { id = 55373, point = 1 },
            text = atlas.localizedField("GUIDE_1253_KNOCK_EM_OUT_BOX_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_KNOCK_EM_OUT_BOX_TEXT") },
        { key = "A Little Leg Work", title = atlas.localizedField("GUIDE_TITLE_LITTLE_LEG_WORK"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LITTLE_LEG_WORK"),
            progressQuest = { id = 55697, point = 1 },
            text = atlas.localizedField("GUIDE_1253_LITTLE_LEG_WORK_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_LITTLE_LEG_WORK_TEXT") },
        { key = "The Nuts and Bolts of It", title = atlas.localizedField("GUIDE_TITLE_NUTS_BOLTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NUTS_BOLTS"),
            progressQuest = { id = 54922, point = 1 },
            text = atlas.localizedField("GUIDE_1253_NUTS_BOLTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_NUTS_BOLTS_TEXT") },
        { key = "Factory Refurbished", title = atlas.localizedField("GUIDE_TITLE_FACTORY_REFURBISHED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FACTORY_REFURBISHED"),
            progressQuest = { id = 56168, point = 1 },
            text = atlas.localizedField("GUIDE_1253_FACTORY_REFURBISHED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_FACTORY_REFURBISHED_TEXT") },
        { key = "Grease The Wheels", title = atlas.localizedField("GUIDE_TITLE_GREASE_WHEELS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GREASE_WHEELS"),
            progressQuest = { id = 54083, point = 1 },
            text = atlas.localizedField("GUIDE_1253_GREASE_WHEELS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_GREASE_WHEELS_TEXT") },
        { key = "Emission Free", title = atlas.localizedField("GUIDE_TITLE_EMISSION_FREE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EMISSION_FREE"),
            progressQuest = { id = 56175, point = 1 },
            text = atlas.localizedField("GUIDE_1253_EMISSION_FREE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_EMISSION_FREE_TEXT") },
        { key = "Test Drive", title = atlas.localizedField("GUIDE_TITLE_TEST_DRIVE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TEST_DRIVE"),
            progressQuest = { id = 55696, point = 1 },
            text = atlas.localizedField("GUIDE_1253_TEST_DRIVE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_TEST_DRIVE_TEXT") },
        { key = "Knock His Bot Off", title = atlas.localizedField("GUIDE_TITLE_KNOCK_HIS_BOT_OFF"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_KNOCK_HIS_BOT_OFF"),
            progressQuest = { id = 55753, point = 1 },
            text = atlas.localizedField("GUIDE_1253_KNOCK_HIS_BOT_OFF_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_KNOCK_HIS_BOT_OFF_TEXT") },
        { key = "Drive It Away Today", title = atlas.localizedField("GUIDE_TITLE_DRIVE_AWAY_TODAY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DRIVE_AWAY_TODAY"),
            progressQuest = { id = 55622, point = 1 },
            text = atlas.localizedField("GUIDE_1253_DRIVE_AWAY_TODAY_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1253_DRIVE_AWAY_TODAY_TEXT") },
    },
}

-- https://www.wowhead.com/guide/obtaining-legendary-items-59
-- https://www.wowhead.com/item=51315/sealed-chest
-- https://www.wowhead.com/quest=24915/mograines-reunion
atlas.mountGuides[366] = {
    spell = 73313,
    points = {
        mapPoint(186, .426, .224, npcNames[37120][1], npcNames[37120][2], 37120, 30869),
        mapPoint(115, .74, .23, atlas.localizedField("GUIDE_LEGACY_LIGHTS_VENGEANCE_CAVE"), atlas.localeText("enUS", "GUIDE_LEGACY_LIGHTS_VENGEANCE_CAVE"), nil, nil, true),
    },
    sections = {
        { key = "Choose a route", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_ROUTE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_ROUTE"),
            text = atlas.localizedField("GUIDE_366_CHOOSE_ROUTE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_366_CHOOSE_ROUTE_TEXT") },
        { key = "Forge Shadow's Edge", title = atlas.localizedField("GUIDE_TITLE_FORGE_SHADOWS_EDGE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FORGE_SHADOWS_EDGE"), account = false,
            completionFlag = { id = 24743, point = 1 },
            text = atlas.localizedField("GUIDE_366_FORGE_SHADOWS_EDGE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_366_FORGE_SHADOWS_EDGE_TEXT") },
        { key = "Feed the weapon souls", title = atlas.localizedField("GUIDE_TITLE_FEED_WEAPON_SOULS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FEED_WEAPON_SOULS"), account = false,
            completionFlag = { id = 24547, point = 1 },
            text = atlas.localizedField("GUIDE_366_FEED_WEAPON_SOULS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_366_FEED_WEAPON_SOULS_TEXT") },
        { key = "Complete the three infusions", title = atlas.localizedField("GUIDE_TITLE_COMPLETE_THREE_INFUSIONS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPLETE_THREE_INFUSIONS"), account = false,
            completionAll = { 24749, 24756, 24757 },
            text = atlas.localizedField("GUIDE_366_COMPLETE_THREE_INFUSIONS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_366_COMPLETE_THREE_INFUSIONS_TEXT") },
        { key = "Claim Shadowmourne", title = atlas.localizedField("GUIDE_TITLE_CLAIM_SHADOWMOURNE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_SHADOWMOURNE"), account = false,
            completionFlag = { id = 24549, point = 1 },
            text = atlas.localizedField("GUIDE_366_CLAIM_SHADOWMOURNE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_366_CLAIM_SHADOWMOURNE_TEXT") },
        { key = "Exchange the Lich King's chest", title = atlas.localizedField("GUIDE_TITLE_EXCHANGE_LICH_KINGS_CHEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EXCHANGE_LICH_KINGS_CHEST"), account = false,
            completionFlag = { id = 24914, point = 1 },
            text = atlas.localizedField("GUIDE_366_EXCHANGE_LICH_KINGS_CHEST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_366_EXCHANGE_LICH_KINGS_CHEST_TEXT") },
        { key = "Turn in the shard for the reins", title = atlas.localizedField("GUIDE_TITLE_TURN_SHARD_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TURN_SHARD_REINS"), account = false,
            completionFlag = { id = 24915, point = 1 },
            text = atlas.localizedField("GUIDE_366_TURN_SHARD_REINS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_366_TURN_SHARD_REINS_TEXT") },
    },
}

-- https://warcraft.wiki.gg/wiki/Canopic_Jar
-- https://www.wowhead.com/item=67538/recipe-vial-of-the-sands
-- https://www.wowhead.com/npc=49406/yasmin
atlas.mountGuides[407] = {
    spell = 93326,
    points = {
        mapPoint(249, .2663, .0724, npcNames[49406][1], npcNames[49406][2], 49406),
    },
    sections = {
        { key = "Buy a finished vial", title = atlas.localizedField("GUIDE_TITLE_BUY_FINISHED_VIAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_FINISHED_VIAL"),
            text = atlas.localizedField("GUIDE_407_BUY_FINISHED_VIAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_407_BUY_FINISHED_VIAL_TEXT") },
        { key = "Find the recipe in a Canopic Jar", title = atlas.localizedField("GUIDE_TITLE_FIND_RECIPE_CANOPIC_JAR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_RECIPE_CANOPIC_JAR"),
            text = atlas.localizedField("GUIDE_407_FIND_RECIPE_CANOPIC_JAR_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_407_FIND_RECIPE_CANOPIC_JAR_TEXT") },
        { key = "Gather the reagents", title = atlas.localizedField("GUIDE_TITLE_GATHER_REAGENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_REAGENTS"),
            text = atlas.localizedField("GUIDE_407_GATHER_REAGENTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_407_GATHER_REAGENTS_TEXT") },
        { key = "Obtain the Vial of the Sands", title = atlas.localizedField("GUIDE_TITLE_OBTAIN_VIAL_SANDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OBTAIN_VIAL_SANDS"), completionMount = 407,
            text = atlas.localizedField("GUIDE_407_OBTAIN_VIAL_SANDS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_407_OBTAIN_VIAL_SANDS_TEXT") },
    },
}

-- https://www.wowhead.com/item=161135/schematic-mecha-mogul-mk2
-- https://www.wowhead.com/guide/mythic-plus-dungeons/the-war-within-season-2/the-motherlode
-- https://www.wowhead.com/npc=140319/hobart-grapplehammer
atlas.mountGuides[1028] = {
    spell = 261437,
    points = {
        mapPoint(862, .393, .716, atlas.localizedField("GUIDE_LEGACY_ALLIANCE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_ALLIANCE_ENTRANCE")),
        mapPoint(1165, .446, .927, atlas.localizedField("GUIDE_LEGACY_HORDE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_LEGACY_HORDE_ENTRANCE")),
    },
    sections = {
        { key = "Buy a finished Mecha-Mogul", title = atlas.localizedField("GUIDE_TITLE_BUY_FINISHED_MECHA_MOGUL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_FINISHED_MECHA_MOGUL"),
            text = atlas.localizedField("GUIDE_1028_BUY_FINISHED_MECHA_MOGUL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1028_BUY_FINISHED_MECHA_MOGUL_TEXT") },
        { key = "Loot the schematic", title = atlas.localizedField("GUIDE_TITLE_LOOT_SCHEMATIC"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_SCHEMATIC"),
            text = atlas.localizedField("GUIDE_1028_LOOT_SCHEMATIC_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1028_LOOT_SCHEMATIC_TEXT") },
        { key = "Collect parts in the dungeon", title = atlas.localizedField("GUIDE_TITLE_COLLECT_PARTS_DUNGEON"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLLECT_PARTS_DUNGEON"),
            text = atlas.localizedField("GUIDE_1028_COLLECT_PARTS_DUNGEON_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1028_COLLECT_PARTS_DUNGEON_TEXT") },
        { key = "Get ore and Expulsom", title = atlas.localizedField("GUIDE_TITLE_GET_ORE_EXPULSOM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_ORE_EXPULSOM"),
            text = atlas.localizedField("GUIDE_1028_GET_ORE_EXPULSOM_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1028_GET_ORE_EXPULSOM_TEXT") },
        { key = "Obtain the Mecha-Mogul Mk2", title = atlas.localizedField("GUIDE_TITLE_OBTAIN_MECHA_MOGUL_MK2"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OBTAIN_MECHA_MOGUL_MK2"), completionMount = 1028,
            text = atlas.localizedField("GUIDE_1028_OBTAIN_MECHA_MOGUL_MK2_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1028_OBTAIN_MECHA_MOGUL_MK2_TEXT") },
    },
}
