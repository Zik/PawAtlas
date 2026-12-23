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

-- https://www.wowhead.com/npc=170548/sundancer
-- https://us.support.blizzard.com/en/article/278153
-- https://www.wowhead.com/spell=332461/echo-of-dresaelus
-- https://www.wowhead.com/guide/kyrian-path-of-ascension-kalisthene-strategies-in-ascension-coliseum-11971
-- https://www.wowhead.com/news/a-look-at-changes-with-sundancer-from-hotfixes-increased-drop-rate-for-glider-320490
-- https://www.wowhead.com/news/sundancer-twelve-days-of-mounts-day-10-325410
atlas.mountGuides[1307] = {
    spell = 312765,
    points = {
        point(1533, .6004, .9397, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_ANCIENT_MEMORIAL"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_ANCIENT_MEMORIAL")),
        point(1533, .6137, .8267, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_LEDGE_ABOVE_SUNDANCERS_PATROL"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_LEDGE_ABOVE_SUNDANCERS_PATROL")),
        point(1533, .6004, .9397, npcNames[170548][1], npcNames[170548][2], 170548),
    },
    sections = {
        { key = "Get the glider and the blessing", title = atlas.localizedField("GUIDE_TITLE_GET_GLIDER_BLESSING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_GLIDER_BLESSING"),
            text = atlas.localizedField("GUIDE_1307_GET_GLIDER_BLESSING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1307_GET_GLIDER_BLESSING_TEXT") },
        { key = "Soothe Sundancer in flight", title = atlas.localizedField("GUIDE_TITLE_SOOTHE_SUNDANCER_FLIGHT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SOOTHE_SUNDANCER_FLIGHT"), completionAchievement = 14733,
            text = atlas.localizedField("GUIDE_1307_SOOTHE_SUNDANCER_FLIGHT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1307_SOOTHE_SUNDANCER_FLIGHT_TEXT") },
        { key = "Win the duel", title = atlas.localizedField("GUIDE_TITLE_WIN_DUEL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WIN_DUEL"), completionCriterion = { achievement = 14307, id = 50601 },
            text = atlas.localizedField("GUIDE_1307_WIN_DUEL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1307_WIN_DUEL_TEXT") },
    },
}

-- All five vespers share one five-minute window. Achievement 14734 can retain credit across attempts.
-- https://www.wowhead.com/npc=170899/ascended-council
-- https://www.wowhead.com/object=354175/cache-of-the-ascended
atlas.mountGuides[1426] = {
    spell = 342335,
    points = {
        point(1533, .3338, .5977, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_VESPER_COURAGE"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_VESPER_COURAGE")),
        point(1533, .3216, .1782, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_VESPER_LOYALTY"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_VESPER_LOYALTY")),
        point(1533, .3913, .2040, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_VESPER_WISDOM"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_VESPER_WISDOM")),
        point(1533, .7187, .3887, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_VESPER_HUMILITY"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_VESPER_HUMILITY")),
        point(1533, .6432, .6980, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_VESPER_PURITY"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_VESPER_PURITY")),
        point(1533, .5350, .8837, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_COUNCIL_ARENA"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_COUNCIL_ARENA")),
        point(1533, .535, .887, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_CACHE_ASCENDED"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_CACHE_ASCENDED")),
    },
    sections = {
        { key = "Ring five vespers within five minutes", title = atlas.localizedField("GUIDE_TITLE_RING_FIVE_VESPERS_WITHIN_FIVE_MINUTES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RING_FIVE_VESPERS_WITHIN_FIVE_MINUTES"),
            text = atlas.localizedField("GUIDE_1426_RING_FIVE_VESPERS_WITHIN_FIVE_MINUTES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1426_RING_FIVE_VESPERS_WITHIN_FIVE_MINUTES_TEXT") },
        { key = "Defeat the Ascended Council", title = atlas.localizedField("GUIDE_TITLE_DEFEAT_ASCENDED_COUNCIL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEAT_ASCENDED_COUNCIL"), completionCriterion = { achievement = 14307, id = 50619 },
            text = atlas.localizedField("GUIDE_1426_DEFEAT_ASCENDED_COUNCIL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1426_DEFEAT_ASCENDED_COUNCIL_TEXT") },
        { key = "Find the skymane in the cache", title = atlas.localizedField("GUIDE_TITLE_FIND_SKYMANE_CACHE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_SKYMANE_CACHE"), completionMount = 1426,
            text = atlas.localizedField("GUIDE_1426_FIND_SKYMANE_CACHE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1426_FIND_SKYMANE_CACHE_TEXT") },
    },
}

-- https://www.wowhead.com/npc=165146/pool-of-mixed-monstrosities
-- https://www.wowhead.com/npc=157309/violet-mistake
-- https://www.wowhead.com/item=182079/slime-covered-reins-of-the-hulking-deathroc
atlas.mountGuides[1410] = {
    spell = 336042,
    points = { point(1536, .5821, .7423, npcNames[165146][1], npcNames[165146][2], 165146) },
    sections = {
        { key = "Gather red and blue ingredients", title = atlas.localizedField("GUIDE_TITLE_GATHER_RED_BLUE_INGREDIENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_RED_BLUE_INGREDIENTS"),
            text = atlas.localizedField("GUIDE_1410_GATHER_RED_BLUE_INGREDIENTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1410_GATHER_RED_BLUE_INGREDIENTS_TEXT") },
        { key = "Mix 30 portions", title = atlas.localizedField("GUIDE_TITLE_MIX_30_PORTIONS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MIX_30_PORTIONS"),
            text = atlas.localizedField("GUIDE_1410_MIX_30_PORTIONS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1410_MIX_30_PORTIONS_TEXT") },
        { key = "Defeat Violet Mistake", title = atlas.localizedField("GUIDE_TITLE_DEFEAT_VIOLET_MISTAKE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEAT_VIOLET_MISTAKE"), completionCriterion = { achievement = 14721, id = 48861 },
            text = atlas.localizedField("GUIDE_1410_DEFEAT_VIOLET_MISTAKE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1410_DEFEAT_VIOLET_MISTAKE_TEXT") },
    },
}

-- https://www.wowhead.com/npc=179729/caretaker-kah-kay
-- https://www.wowhead.com/npc=179684/malbog
-- Trail coordinates: https://github.com/zarillion/handynotes-plugins/blob/master/plugins/09_Shadowlands/zones/korthia.lua
atlas.mountGuides[1506] = {
    spell = 354357,
    points = {
        point(1961, .6066, .2311, npcNames[179729][1], npcNames[179729][2], 179729),
        point(1961, .5832, .2193, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_START_TRAIL"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_START_TRAIL")),
        point(1961, .5737, .2692, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_SOUTHERN_TURN"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_SOUTHERN_TURN")),
        point(1961, .5406, .2809, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_WESTBOUND_TRACKS"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_WESTBOUND_TRACKS")),
        point(1961, .4831, .2755, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_FINAL_TURN"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_FINAL_TURN")),
        point(1961, .4427, .2940, atlas.localizedField("GUIDE_SHADOWLANDS_EVENT_FLESHY_REMAINS"), atlas.localeText("enUS", "GUIDE_SHADOWLANDS_EVENT_FLESHY_REMAINS")),
        point(1961, .4535, .3034, npcNames[179684][1], npcNames[179684][2], 179684),
    },
    sections = {
        { key = "Pick up the trail in Keeper's Respite", title = atlas.localizedField("GUIDE_TITLE_PICK_TRAIL_KEEPERS_RESPITE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PICK_TRAIL_KEEPERS_RESPITE"),
            text = atlas.localizedField("GUIDE_1506_PICK_TRAIL_KEEPERS_RESPITE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1506_PICK_TRAIL_KEEPERS_RESPITE_TEXT") },
        { key = "Follow the tracks to the remains", title = atlas.localizedField("GUIDE_TITLE_FOLLOW_TRACKS_REMAINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FOLLOW_TRACKS_REMAINS"),
            text = atlas.localizedField("GUIDE_1506_FOLLOW_TRACKS_REMAINS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1506_FOLLOW_TRACKS_REMAINS_TEXT") },
        { key = "Defeat Malbog", title = atlas.localizedField("GUIDE_TITLE_DEFEAT_MALBOG"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEAT_MALBOG"), completionCriterion = { achievement = 15107, id = 52283 },
            text = atlas.localizedField("GUIDE_1506_DEFEAT_MALBOG_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1506_DEFEAT_MALBOG_TEXT") },
    },
}

-- https://www.wowhead.com/npc=180009/alluring-drum
-- https://warcraft.wiki.gg/wiki/Escaped_Wilderling
-- https://www.wowhead.com/item=187281/wilderling-saddle
-- https://www.wowhead.com/quest=64528/wilderling-saddle
atlas.mountGuides[1487] = {
    spell = 353859,
    points = {
        point(1961, .3318, .3938, npcNames[180009][1], npcNames[180009][2], 180009),
        point(1961, .606, .210, npcNames[180340][1], npcNames[180340][2], 180340),
    },
    sections = {
        { key = "Lure the wilderling with the drum", title = atlas.localizedField("GUIDE_TITLE_LURE_WILDERLING_DRUM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LURE_WILDERLING_DRUM"),
            text = atlas.localizedField("GUIDE_1487_LURE_WILDERLING_DRUM_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1487_LURE_WILDERLING_DRUM_TEXT") },
        { key = "Complete the wilderling event", title = atlas.localizedField("GUIDE_TITLE_COMPLETE_WILDERLING_EVENT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPLETE_WILDERLING_EVENT"), completionCriterion = { achievement = 15107, id = 52298 },
            text = atlas.localizedField("GUIDE_1487_COMPLETE_WILDERLING_EVENT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1487_COMPLETE_WILDERLING_EVENT_TEXT") },
        { key = "Deliver the saddle to Reldorn", title = atlas.localizedField("GUIDE_TITLE_DELIVER_SADDLE_RELDORN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DELIVER_SADDLE_RELDORN"), completionFlag = { id = 64528, point = 2 },
            text = atlas.localizedField("GUIDE_1487_DELIVER_SADDLE_RELDORN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1487_DELIVER_SADDLE_RELDORN_TEXT") },
    },
}
