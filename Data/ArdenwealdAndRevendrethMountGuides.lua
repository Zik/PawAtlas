local _, atlas = ...
local npcNames = atlas.referenceNames.npc

local places = atlas.sourceUiMaps

local function point(map, x, y, name, englishName, npc)
    return {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
end

local function step(key, titleKey, text, englishText, flag)
    return { key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), text = text, englishText = englishText,
        completionFlag = flag and { id = flag } }
end

-- https://www.warcraftmounts.com/mounts/swiftgloomhoof.php
-- https://www.wowhead.com/npc=168135/night-mare
-- Ardenweald treasure flags and Night Mare criterion: HandyNotes Shadowlands, zones/ardenweald.lua.
atlas.mountGuides[1306] = {
    spell = 312767,
    points = {
        point(1565, .1967, .6347, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_CRACKED_SOULWEB"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_CRACKED_SOULWEB")),
        point(1565, .1805, .6207, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_LEDGE_ABOVE_ROOTS"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_LEDGE_ABOVE_ROOTS")),
        point(1565, .5044, .3306, npcNames[165704][1], npcNames[165704][2], 165704),
        point(1565, .511, .338, npcNames[158345][1], npcNames[158345][2], 158345),
        point(1565, .477, .537, npcNames[165997][1], npcNames[165997][2], 165997),
        point(1565, .5787, .4983, npcNames[168135][1], npcNames[168135][2], 168135),
        point(1565, .6244, .5355, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_EASTERN_END_PATROL"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_EASTERN_END_PATROL")),
    },
    sections = {
        step("Find the soulweb by the broken cart", "GUIDE_ARDENWEALD_AND_REVENDRETH_FIND_SOULWEB_BROKEN_CART",
            atlas.localizedField("GUIDE_1306_FIND_SOULWEB_BROKEN_CART_TEXT"),
            atlas.localeText("enUS", "GUIDE_1306_FIND_SOULWEB_BROKEN_CART_TEXT")),
        step("Repair the soulweb", "GUIDE_ARDENWEALD_AND_REVENDRETH_REPAIR_SOULWEB",
            atlas.localizedField("GUIDE_1306_REPAIR_SOULWEB_TEXT"),
            atlas.localeText("enUS", "GUIDE_1306_REPAIR_SOULWEB_TEXT")),
        step("Have Ysera enchant the soulweb", "GUIDE_ARDENWEALD_AND_REVENDRETH_HAVE_YSERA_ENCHANT_SOULWEB",
            atlas.localizedField("GUIDE_1306_HAVE_YSERA_ENCHANT_SOULWEB_TEXT"),
            atlas.localeText("enUS", "GUIDE_1306_HAVE_YSERA_ENCHANT_SOULWEB_TEXT")),
        { key = "Track down Night Mare", title = atlas.localizedField("GUIDE_TITLE_TRACK_DOWN_NIGHT_MARE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRACK_DOWN_NIGHT_MARE"),
            completionCriterion = { achievement = 14309, id = 48793 },
            text = atlas.localizedField("GUIDE_1306_TRACK_DOWN_NIGHT_MARE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1306_TRACK_DOWN_NIGHT_MARE_TEXT") },
    },
}

-- https://www.method.gg/guides/mounts/shimmermist-runner-mount-guide
-- https://www.wowhead.com/item=180727/shimmermist-runner
atlas.mountGuides[1360] = {
    spell = 332252,
    points = {
        point(1565, .3104, .5449, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_MAZE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_MAZE_ENTRANCE")),
        point(1565, .2960, .5576, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_FIRST_FORK"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_FIRST_FORK")),
        point(1565, .3002, .5749, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_SECOND_FORK"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_SECOND_FORK")),
        point(1565, .2956, .5791, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_THIRD_FORK"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_THIRD_FORK")),
        point(1565, .2931, .5910, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_FOURTH_FORK"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_FOURTH_FORK")),
        point(1565, .2859, .5853, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_FIFTH_FORK"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_FIFTH_FORK")),
        point(1565, .2756, .5785, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_SIXTH_FORK"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_SIXTH_FORK")),
        point(1565, .2635, .5900, npcNames[171767][1], npcNames[171767][2], 171767),
        point(1565, .263, .5897, npcNames[171699][1], npcNames[171699][2], 171699),
    },
    sections = {
        step("Follow the six forks", "GUIDE_ARDENWEALD_AND_REVENDRETH_FOLLOW_SIX_FORKS",
            atlas.localizedField("GUIDE_1360_FOLLOW_SIX_FORKS_TEXT"),
            atlas.localeText("enUS", "GUIDE_1360_FOLLOW_SIX_FORKS_TEXT"), 61198),
        step("Free the runner", "GUIDE_ARDENWEALD_AND_REVENDRETH_FREE_RUNNER",
            atlas.localizedField("GUIDE_1360_FREE_RUNNER_TEXT"),
            atlas.localeText("enUS", "GUIDE_1360_FREE_RUNNER_TEXT"), 61192),
    },
}

-- https://www.wowhead.com/object=355041/cache-of-the-moon
-- https://www.warcraftmounts.com/mounts/wildseedcradle.php
atlas.mountGuides[1397] = {
    spell = 334352,
    points = {
        point(1565, .4030, .5265, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_BASKET_POOL"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_BASKET_POOL")),
        point(1565, .3976, .5446, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_HAMMER_CART"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_HAMMER_CART")),
        point(1565, .4011, .5370, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_PATH_TREE"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_PATH_TREE")),
        point(1565, .3899, .5699, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_DIARY_UPPER_PLATFORM"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_DIARY_UPPER_PLATFORM")),
        point(1565, .3849, .5807, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_FLUTE_GROUND"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_FLUTE_GROUND")),
        point(1565, .3886, .6005, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_WAND_UNDER_CART"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_WAND_UNDER_CART")),
        point(1565, .6390, .3753, npcNames[171360][1], npcNames[171360][2], 171360),
        point(1565, .6389, .3778, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_CACHE_MOON"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_CACHE_MOON")),
    },
    sections = {
        step("Pick up the basket and hammer", "GUIDE_ARDENWEALD_AND_REVENDRETH_PICK_BASKET_HAMMER",
            atlas.localizedField("GUIDE_1397_PICK_BASKET_HAMMER_TEXT"),
            atlas.localeText("enUS", "GUIDE_1397_PICK_BASKET_HAMMER_TEXT")),
        step("Climb up for the diary", "GUIDE_ARDENWEALD_AND_REVENDRETH_CLIMB_DIARY",
            atlas.localizedField("GUIDE_1397_CLIMB_DIARY_TEXT"),
            atlas.localeText("enUS", "GUIDE_1397_CLIMB_DIARY_TEXT")),
        step("Collect the flute and wand", "GUIDE_ARDENWEALD_AND_REVENDRETH_COLLECT_FLUTE_WAND",
            atlas.localizedField("GUIDE_1397_COLLECT_FLUTE_WAND_TEXT"),
            atlas.localeText("enUS", "GUIDE_1397_COLLECT_FLUTE_WAND_TEXT")),
        step("Open the cache behind the gardener", "GUIDE_ARDENWEALD_AND_REVENDRETH_OPEN_CACHE_BEHIND_GARDENER",
            atlas.localizedField("GUIDE_1397_OPEN_CACHE_BEHIND_GARDENER_TEXT"),
            atlas.localeText("enUS", "GUIDE_1397_OPEN_CACHE_BEHIND_GARDENER_TEXT"), 61074),
    },
}

-- https://www.wowhead.com/news/how-to-get-the-loyal-gorger-mount-in-revendreth-319597
-- https://www.wowhead.com/quest=61839/nipping-at-the-undergrowth
-- https://warcraft.wiki.gg/wiki/Impressionable_Gorger_Spawn
-- https://www.wowhead.com/quest=62046/a-new-pack
atlas.mountGuides[1391] = {
    spell = 333027,
    points = {
        point(1525, .386, .722, npcNames[160821][1], npcNames[160821][2], 160821),
        point(1525, .600, .570, npcNames[174475][1], npcNames[174475][2], 174475),
        point(1525, .4735, .6576, atlas.localizedField("GUIDE_ARDENWEALD_AND_REVENDRETH_GORGER_HUNTING_GROUND"), atlas.localeText("enUS", "GUIDE_ARDENWEALD_AND_REVENDRETH_GORGER_HUNTING_GROUND")),
        point(1525, .6511, .6352, npcNames[168618][1], npcNames[168618][2], 168618),
    },
    sections = {
        step("Find the spawn", "GUIDE_ARDENWEALD_AND_REVENDRETH_FIND_SPAWN",
            atlas.localizedField("GUIDE_1391_FIND_SPAWN_TEXT"),
            atlas.localeText("enUS", "GUIDE_1391_FIND_SPAWN_TEXT"), 61188),
        -- Optional tip from player reports, separate from the seven daily quests.
        -- https://us.forums.blizzard.com/en/wow/t/impressionable-gorger-spawn-drop-prerequisite-found/1040653
        step("If the spawn is not dropping", "GUIDE_ARDENWEALD_AND_REVENDRETH_IF_SPAWN_NOT_DROPPING",
            atlas.localizedField("GUIDE_1391_IF_SPAWN_NOT_DROPPING_TEXT"),
            atlas.localeText("enUS", "GUIDE_1391_IF_SPAWN_NOT_DROPPING_TEXT"), 60480),
        { key = "Days 1 and 2. Vineroots", title = atlas.localizedField("GUIDE_TITLE_DAYS_1_2_VINEROOTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAYS_1_2_VINEROOTS"), completionAll = { 61839, 61840 },
            text = atlas.localizedField("GUIDE_1391_DAYS_1_2_VINEROOTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1391_DAYS_1_2_VINEROOTS_TEXT") },
        { key = "Days 3 and 4. Fruit", title = atlas.localizedField("GUIDE_TITLE_DAYS_3_4_FRUIT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAYS_3_4_FRUIT"), completionAll = { 61842, 61844 },
            text = atlas.localizedField("GUIDE_1391_DAYS_3_4_FRUIT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1391_DAYS_3_4_FRUIT_TEXT") },
        { key = "Days 5 and 6. The hunt", title = atlas.localizedField("GUIDE_TITLE_DAYS_5_6_HUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DAYS_5_6_HUNT"), completionAll = { 62044, 62045 },
            text = atlas.localizedField("GUIDE_1391_DAYS_5_6_HUNT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1391_DAYS_5_6_HUNT_TEXT") },
        step("Day 7. A new pack", "GUIDE_ARDENWEALD_AND_REVENDRETH_DAY_7_NEW_PACK",
            atlas.localizedField("GUIDE_1391_DAY_7_NEW_PACK_TEXT"),
            atlas.localeText("enUS", "GUIDE_1391_DAY_7_NEW_PACK_TEXT"), 62046),
    },
}
