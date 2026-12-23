local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://warcraft.wiki.gg/wiki/The_Sons_of_Hodir_quest_chain
-- https://www.wowhead.com/quest=13425/the-aberrations-must-die
-- https://warcraft.wiki.gg/wiki/Reins_of_the_White_Polar_Bear
-- https://www.wowhead.com/faction=1119/the-sons-of-hodir
-- https://www.wowhead.com/item=129943/commendation-of-the-sons-of-hodir
local function npcPoint(id, name, englishName, map, x, y, place, englishPlace)
    return { npc = id, npcName = name, englishNpcName = englishName, boss = name, englishBoss = englishName,
        map = map, x = x, y = y, place = place, englishPlace = englishPlace }
end

local gretchen = npcPoint(29473, npcNames[29473][1], npcNames[29473][2], 120, .411, .861, atlas.localizedField("GUIDE_STORM_PEAKS_K3"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_K3"))
local gretta = npcPoint(29796, npcNames[29796][1], npcNames[29796][2], 120, .508, .656, atlas.localizedField("GUIDE_STORM_PEAKS_BRUNNHILDAR_VILLAGE"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_BRUNNHILDAR_VILLAGE"))
local thyra = npcPoint(30041, npcNames[30041][1], npcNames[30041][2], 120, .484, .721, atlas.localizedField("GUIDE_STORM_PEAKS_BRUNNHILDAR_VILLAGE"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_BRUNNHILDAR_VILLAGE"))
local thorim = npcPoint(29445, npcNames[29445][1], npcNames[29445][2], 120, .334, .580, atlas.localizedField("GUIDE_STORM_PEAKS_TEMPLE_STORMS"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_TEMPLE_STORMS"))
local lillehoff = npcPoint(32540, npcNames[32540][1], npcNames[32540][2], 120, .661, .614, atlas.localizedField("GUIDE_STORM_PEAKS_DUN_NIFFELEM"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_DUN_NIFFELEM"))
local auzin = npcPoint(98690, npcNames[98690][1], npcNames[98690][2], 125, .505, .462, atlas.localizedField("GUIDE_STORM_PEAKS_DALARAN_NORTHREND"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_DALARAN_NORTHREND"))

local rescue = {
    key = "Start the quest line in K3", title = atlas.localizedField("GUIDE_TITLE_START_QUEST_LINE_K3"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_START_QUEST_LINE_K3"),
    progressQuest = { id = 12843, point = 1 },
    text = atlas.localizedField("GUIDE_STORM_PEAKS_START_QUEST_LINE_K3_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_START_QUEST_LINE_K3_TEXT"),
}

atlas.mountGuides[237] = { spell = 54753, points = { gretchen, gretta, thyra }, sections = {
    rescue,
    { key = "Unlock the Brunnhildar dailies", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_BRUNNHILDAR_DAILIES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_BRUNNHILDAR_DAILIES"),
        progressQuest = { id = 12886, point = 2 },
        text = atlas.localizedField("GUIDE_237_UNLOCK_BRUNNHILDAR_DAILIES_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_237_UNLOCK_BRUNNHILDAR_DAILIES_TEXT") },
    { key = "Unlock the egg daily", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_EGG_DAILY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_EGG_DAILY"),
        progressQuest = { id = 12925, point = 3 },
        text = atlas.localizedField("GUIDE_237_UNLOCK_EGG_DAILY_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_237_UNLOCK_EGG_DAILY_TEXT") },
    { key = "Open the Hyldnir Spoils", title = atlas.localizedField("GUIDE_TITLE_OPEN_HYLDNIR_SPOILS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_HYLDNIR_SPOILS"),
        text = atlas.localizedField("GUIDE_237_OPEN_HYLDNIR_SPOILS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_237_OPEN_HYLDNIR_SPOILS_TEXT") },
} }

local openDunNiffelem = {
    key = "Help Thorim", title = atlas.localizedField("GUIDE_TITLE_HELP_THORIM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HELP_THORIM"),
    progressQuest = { id = 12956 },
    text = atlas.localizedField("GUIDE_STORM_PEAKS_HELP_THORIM_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_HELP_THORIM_TEXT"),
}
local alliance = {
    key = "Unlock Dun Niffelem", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_DUN_NIFFELEM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_DUN_NIFFELEM"),
    progressQuest = { id = 12924, point = 2 },
    text = atlas.localizedField("GUIDE_STORM_PEAKS_UNLOCK_DUN_NIFFELEM_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_UNLOCK_DUN_NIFFELEM_TEXT"),
}

local function standingStep(rank, key, titleKey)
    return { key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey),
        completionStanding = { factionID = 1119, rank = rank },
        text = atlas.localizedField("GUIDE_STORM_PEAKS_TEXT_DO_DAILIES_DUN_NIFFELEM_REPEATABLE_TURN_BRING"),
        englishText = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_TEXT_DO_DAILIES_DUN_NIFFELEM_REPEATABLE_TURN_BRING"),
    }
end

local revered = standingStep(7, "Reach Revered with the Sons of Hodir", "GUIDE_STORM_PEAKS_REACH_REVERED_SONS_HODIR")
local exalted = standingStep(8, "Reach Exalted with the Sons of Hodir", "GUIDE_STORM_PEAKS_REACH_EXALTED_SONS_HODIR")
local mammothPoints = { gretchen, thorim, lillehoff, auzin }
local function mammoth(id, spell, side, standing, price, englishPrice)
    local reins = atlas.mountRewardItems[id][1]
    local buy = { key = "Buy the reins from the quartermaster", title = atlas.localizedField("GUIDE_TITLE_BUY_REINS_QUARTERMASTER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_REINS_QUARTERMASTER"),
        text = atlas.localizedField("GUIDE_STORM_PEAKS_BUY_REINS_QUARTERMASTER_TEXT"):format(side, reins.item, price),
        englishText = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_BUY_REINS_QUARTERMASTER_TEXT"):format(side, reins.item, englishPrice) }
    atlas.mountGuides[id] = { spell = spell, points = mammothPoints, sections = { rescue, openDunNiffelem, alliance, standing, buy } }
end

local icePrice = atlas.localizedField("GUIDE_STORM_PEAKS_TEXT_BASE_PRICE_GOLD_1000_STANDARD_REPUTATION_DISCOUNT")
local englishIcePrice = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_TEXT_BASE_PRICE_GOLD_1000_STANDARD_REPUTATION_DISCOUNT")
local grandPrice = atlas.localizedField("GUIDE_STORM_PEAKS_TEXT_BASE_PRICE_GOLD_10000_REQUIRED_EXALTED_DISCOUNT")
local englishGrandPrice = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_TEXT_BASE_PRICE_GOLD_10000_REQUIRED_EXALTED_DISCOUNT")
mammoth(258, 59797, "Horde", revered, icePrice, englishIcePrice)
mammoth(259, 59799, "Alliance", revered, icePrice, englishIcePrice)
mammoth(288, 61469, "Horde", exalted, grandPrice, englishGrandPrice)
mammoth(289, 61470, "Alliance", exalted, grandPrice, englishGrandPrice)

local function spawnPoint(map, x, y, boss, englishBoss)
    local zone = atlas.sourceUiMaps[map]
    return { map = map, x = x, y = y, boss = boss, englishBoss = englishBoss, place = zone[1], englishPlace = zone[2] }
end

local function drakeLoot(id, npc)
    local reins = atlas.mountRewardItems[id][1]
    return { key = "Loot the reins", title = atlas.localizedField("GUIDE_TITLE_LOOT_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_REINS"), completionMount = id,
        text = atlas.localizedField("GUIDE_STORM_PEAKS_LOOT_REINS_TEXT"):format(npc, reins.item),
        englishText = atlas.localeText("enUS", "GUIDE_STORM_PEAKS_LOOT_REINS_TEXT"):format(npc, reins.item) }
end

-- https://www.wowhead.com/guide/time-lost-proto-drake-mount
-- https://warcraft-secrets.com/guides/time-lost-proto-drake
-- https://warcraft-secrets.com/wp-content/uploads/TLPD-Flight-Routes.jpg
atlas.mountGuides[265] = { spell = 60002,
    points = {
        spawnPoint(120, .315, .700, atlas.localizedField("GUIDE_STORM_PEAKS_FROZEN_LAKE"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_FROZEN_LAKE")),
        spawnPoint(120, .511, .712, atlas.localizedField("GUIDE_STORM_PEAKS_BRUNNHILDAR_VILLAGE"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_BRUNNHILDAR_VILLAGE")),
        spawnPoint(120, .350, .765, atlas.localizedField("GUIDE_STORM_PEAKS_WATERFALL"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_WATERFALL")),
        spawnPoint(120, .523, .350, atlas.localizedField("GUIDE_STORM_PEAKS_ULDUAR_RAVINE"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_ULDUAR_RAVINE")),
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
            text = atlas.localizedField("GUIDE_265_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_265_GETTING_STARTED_TEXT") },
        { key = "Four spawn points and flight paths", title = atlas.localizedField("GUIDE_TITLE_FOUR_SPAWN_POINTS_FLIGHT_PATHS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FOUR_SPAWN_POINTS_FLIGHT_PATHS"),
            text = atlas.localizedField("GUIDE_265_FOUR_SPAWN_POINTS_FLIGHT_PATHS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_265_FOUR_SPAWN_POINTS_FLIGHT_PATHS_TEXT") },
        drakeLoot(265, 32491),
    },
}

-- https://www.wowhead.com/guide/aeonaxx-mount
-- https://warcraft-secrets.com/guides/phosphorescent-stone-drake
atlas.mountGuides[393] = { spell = 88718,
    points = {
        spawnPoint(207, .420, .436, atlas.localizedField("GUIDE_STORM_PEAKS_NORTHWEST"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_NORTHWEST")),
        spawnPoint(207, .430, .508, atlas.localizedField("GUIDE_STORM_PEAKS_WEST"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_WEST")),
        spawnPoint(207, .491, .556, atlas.localizedField("GUIDE_STORM_PEAKS_CENTER"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_CENTER")),
        spawnPoint(207, .505, .635, atlas.localizedField("GUIDE_STORM_PEAKS_SOUTH"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_SOUTH")),
        spawnPoint(207, .537, .397, atlas.localizedField("GUIDE_STORM_PEAKS_NORTHEAST"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_NORTHEAST")),
        spawnPoint(207, .550, .541, atlas.localizedField("GUIDE_STORM_PEAKS_EAST"), atlas.localeText("enUS", "GUIDE_STORM_PEAKS_EAST")),
    },
    sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
            text = atlas.localizedField("GUIDE_393_GETTING_STARTED_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_393_GETTING_STARTED_TEXT") },
        { key = "Six spawn points", title = atlas.localizedField("GUIDE_TITLE_SIX_SPAWN_POINTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SIX_SPAWN_POINTS"),
            text = atlas.localizedField("GUIDE_393_SIX_SPAWN_POINTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_393_SIX_SPAWN_POINTS_TEXT") },
        drakeLoot(393, 50062),
    },
}
