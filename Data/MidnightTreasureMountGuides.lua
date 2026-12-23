local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- Achievement assets (including hidden quests), names and rewards:
-- https://www.wowhead.com/achievement=61263/treasures-of-harandar
-- https://www.wowhead.com/achievement=63359/treasures-of-the-coiled-isle
-- https://github.com/ATTWoWAddon/AllTheThings/blob/master/.contrib/.db/standard/02%20-%20Outdoor%20Zones/16%20Quel'Thalas/Harandar/Treasures.lua
-- https://github.com/ATTWoWAddon/AllTheThings/blob/master/.contrib/.db/standard/02%20-%20Outdoor%20Zones/16%20Quel'Thalas/The%20Coiled%20Isle/Treasures.lua
local places = atlas.sourceUiMaps

-- Some criteria track a quest or a different copy of the object in the world.
local treasureObjects = {
    [92431] = { 573095, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_RELIQUARYS_LOST_PAINT_SUPPLIES"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_RELIQUARYS_LOST_PAINT_SUPPLIES") },
    [94569] = { 619906, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_ABANDONED_AMANI_PRIVATEERS_CACHE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_ABANDONED_AMANI_PRIVATEERS_CACHE") },
    [95563] = { 642021, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_TARNISHED_AMANI_GLAIVE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_TARNISHED_AMANI_GLAIVE") },
    [95571] = { 642205, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_TREASURE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_TREASURE") },
    [385515] = { 644813, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SMOLDERING_INCENSE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SMOLDERING_INCENSE") },
}

local function route(guide, map, achievement)
    local points, sections = {}, {}
    guide.points, guide.sections = points, sections
    local function point(x, y, name, englishName, npc, floor)
        local zone = floor or map
        points[#points + 1] = {
            map = zone, x = x, y = y, place = places[zone][1], englishPlace = places[zone][2],
            boss = name, englishBoss = englishName, npc = npc,
            npcName = npc and name, englishNpcName = npc and englishName,
        }
        return #points
    end
    local function treasure(id, asset, x, y, title, englishTitle, hint, englishHint, ...)
        local index = point(x, y, title, englishTitle)
        local object = treasureObjects[asset]
        local objectID = object and object[1] or asset
        atlas.referenceNames.object[objectID] = object and { object[2], object[3] } or { title, englishTitle }
        hint, englishHint = hint:format(...), englishHint:format(...)
        sections[#sections + 1] = {
            key = "treasure:" .. asset, point = index, title = title, englishTitle = englishTitle,
            liveProgress = true, completionCriterion = { achievement = achievement, id = id, asset = asset },
            hint = hint, englishHint = englishHint,
            text = ("{object:%d} {point:%d}. %s"):format(objectID, index, hint),
            englishText = ("{object:%d} {point:%d}. %s"):format(objectID, index, englishHint),
        }
    end
    return point, treasure
end

-- https://www.method.gg/guides/treasures-of-harandar-locations-and-rewards
-- https://www.wowhead.com/guide/midnight/harandar-rares-treasures-locations-tips-rewards
-- https://github.com/kemayo/wow-handynotes-midnight/blob/main/zones/Harandar.lua
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/harandar.lua
atlas.mountGuides[2912] = {
    spell = 1270673,
    collection = {
        key = "collection:intro", title = atlas.localizedField("GUIDE_TITLE_TREASURES_2"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TREASURES_2"),
        introText = atlas.localizedField("GUIDE_2912_TREASURES_TEXT"),
        englishIntroText = atlas.localeText("enUS", "GUIDE_2912_TREASURES_TEXT"),
        groups = {
            { key = "collection:harandar", first = 1, last = 5, title = atlas.localizedField("GUIDE_TITLE_SIMPLE_FINDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SIMPLE_FINDS") },
            { key = "collection:harandar-puzzles", first = 6, last = 9, title = atlas.localizedField("GUIDE_TITLE_TREASURES_UNLOCK"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TREASURES_UNLOCK") },
        },
    },
}

local point, treasure = route(atlas.mountGuides[2912], 2413, 61263)
treasure(109033, 572958, .7169, .3101, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FAILED_SHROOM_JUMPERS_SATCHEL"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FAILED_SHROOM_JUMPERS_SATCHEL"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FAILED_SHROOM_JUMPERS_SATCHEL_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FAILED_SHROOM_JUMPERS_SATCHEL_TEXT"))
treasure(109035, 573050, .7365, .6535, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SPORELORDS_FIGHT_PRIZE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SPORELORDS_FIGHT_PRIZE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SPORELORDS_FIGHT_PRIZE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SPORELORDS_FIGHT_PRIZE_TEXT"))
treasure(109036, 92431, .6291, .5125, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_RELIQUARYS_LOST_PAINTBRUSH"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_RELIQUARYS_LOST_PAINTBRUSH"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_RELIQUARYS_LOST_PAINTBRUSH_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_RELIQUARYS_LOST_PAINTBRUSH_TEXT"))
treasure(109037, 573307, .5569, .3943, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_KEMETS_SIMMERING_CAULDRON"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_KEMETS_SIMMERING_CAULDRON"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_KEMETS_SIMMERING_CAULDRON_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_KEMETS_SIMMERING_CAULDRON_TEXT"))
treasure(109034, 572998, .4706, .5025, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BURNING_BRANCH_WORLD_TREE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BURNING_BRANCH_WORLD_TREE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BURNING_BRANCH_WORLD_TREE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BURNING_BRANCH_WORLD_TREE_TEXT"))

treasure(110257, 614483, .4064, .2802, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_PECULIAR_CAULDRON"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_PECULIAR_CAULDRON"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_PECULIAR_CAULDRON_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_PECULIAR_CAULDRON_TEXT"),
    point(.3993, .2267, atlas.localizedField("GUIDE_SHARED_START_RIVER_ROUTE"), atlas.localeText("enUS", "GUIDE_SHARED_START_RIVER_ROUTE")),
    point(.4704, .4863, atlas.localizedField("GUIDE_SHARED_LOWER_STRETCH_RIVER"), atlas.localeText("enUS", "GUIDE_SHARED_LOWER_STRETCH_RIVER")))
treasure(110254, 591054, .5121, .5293, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_GIFT_CYCLE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_GIFT_CYCLE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_GIFT_CYCLE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_GIFT_CYCLE_TEXT"),
    point(.5115, .4755, atlas.localizedField("OBJECT_588929"), atlas.localeText("enUS", "OBJECT_588929")),
    point(.5110, .5049, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_TATTERED_BALL"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_TATTERED_BALL")),
    point(.4718, .5314, atlas.localizedField("OBJECT_589202"), atlas.localeText("enUS", "OBJECT_589202")),
    point(.4514, .5412, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_LOST_HUNTING_KNIFE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_LOST_HUNTING_KNIFE")),
    point(.5115, .5856, atlas.localizedField("OBJECT_590789"), atlas.localeText("enUS", "OBJECT_590789")),
    point(.5139, .5600, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_ROLLED_PILLOW"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_ROLLED_PILLOW")),
    point(.4723, .5078, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_GIFT_CYCLE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_GIFT_CYCLE"), nil, 2576))
treasure(110256, 615963, .4665, .6778, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SPORESPAWNED_CACHE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SPORESPAWNED_CACHE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SPORESPAWNED_CACHE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SPORESPAWNED_CACHE_TEXT"),
    point(.4131, .6800, atlas.localizedField("GUIDE_SHARED_FUNGAL_MALLET"), atlas.localeText("enUS", "GUIDE_SHARED_FUNGAL_MALLET")))
treasure(110255, 613392, .2673, .6759, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_IMPENETRABLY_SEALED_GOURD"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_IMPENETRABLY_SEALED_GOURD"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_IMPENETRABLY_SEALED_GOURD_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_IMPENETRABLY_SEALED_GOURD_TEXT"),
    point(.2753, .6797, atlas.localizedField("GUIDE_SHARED_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_CAVE_ENTRANCE")),
    point(.2708, .6775, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_DANGLING_JUG"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_DANGLING_JUG")),
    point(.2669, .6801, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_HANGING_FLASK"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_HANGING_FLASK")),
    point(.2657, .6794, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_DURABLE_VASE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_DURABLE_VASE")))

-- https://www.method.gg/guides/treasures-of-the-coiled-isle-locations-in-wow-midnight
-- https://www.icy-veins.com/wow/the-coiled-isle-guide
-- https://github.com/kemayo/wow-handynotes-midnight/blob/main/zones/CoiledIsle.lua
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/coiled_isles.lua
atlas.mountGuides[3023] = {
    spell = 1297224,
    collection = {
        key = "collection:intro", title = atlas.localizedField("GUIDE_TITLE_TREASURES_2"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TREASURES_2"),
        introText = atlas.localizedField("GUIDE_3023_TREASURES_TEXT"),
        englishIntroText = atlas.localeText("enUS", "GUIDE_3023_TREASURES_TEXT"),
        groups = {
            { key = "collection:north", first = 1, last = 10, title = atlas.localizedField("GUIDE_TITLE_NORTH_CENTER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NORTH_CENTER") },
            { key = "collection:east", first = 11, last = 17, title = atlas.localizedField("GUIDE_TITLE_EASTERN_COAST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EASTERN_COAST") },
            { key = "collection:south", first = 18, last = 22, title = atlas.localizedField("GUIDE_TITLE_SOUTH_WEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SOUTH_WEST") },
        },
    },
}

point, treasure = route(atlas.mountGuides[3023], 2512, 63359)
treasure(115290, 645208, .6544, .0560, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SUNKEN_DIVERS_CHEST"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SUNKEN_DIVERS_CHEST"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SUNKEN_DIVERS_CHEST_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SUNKEN_DIVERS_CHEST_TEXT"))
treasure(115299, 644665, .6694, .2805, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_ORNATE_BOTTLE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_ORNATE_BOTTLE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_ORNATE_BOTTLE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_ORNATE_BOTTLE_TEXT"))
treasure(115298, 644654, .6472, .3665, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_VENOMJADE_NECKLACE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_VENOMJADE_NECKLACE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_VENOMJADE_NECKLACE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_VENOMJADE_NECKLACE_TEXT"))
treasure(115307, 95563, .5521, .3796, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_TARNISHED_AMANI_GLAIVE_2"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_TARNISHED_AMANI_GLAIVE_2"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_TARNISHED_AMANI_GLAIVE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_TARNISHED_AMANI_GLAIVE_TEXT"))
treasure(115301, 644791, .4948, .3198, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_WATERLOGGED_BASKET"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_WATERLOGGED_BASKET"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_WATERLOGGED_BASKET_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_WATERLOGGED_BASKET_TEXT"))
treasure(115296, 642322, .4686, .2957, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_DAMAGED_LOA_TRINKET"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_DAMAGED_LOA_TRINKET"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_DAMAGED_LOA_TRINKET_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_DAMAGED_LOA_TRINKET_TEXT"))
treasure(115297, 642786, .4396, .2649, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_ZULJANS_STASH"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_ZULJANS_STASH"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_ZULJANS_STASH_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_ZULJANS_STASH_TEXT"))
treasure(115300, 644681, .5309, .4310, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_STINKING_VESSEL"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_STINKING_VESSEL"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_STINKING_VESSEL_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_STINKING_VESSEL_TEXT"))
treasure(115312, 642316, .5814, .4355, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_CRACKED_SKULL"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_CRACKED_SKULL"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_CRACKED_SKULL_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_CRACKED_SKULL_TEXT"))
treasure(115293, 648564, .5819, .4572, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_VULZAHNS_SMUGGLED_TREASURE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_VULZAHNS_SMUGGLED_TREASURE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_VULZAHNS_SMUGGLED_TREASURE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_VULZAHNS_SMUGGLED_TREASURE_TEXT"),
    point(.5800, .4876, npcNames[262204][1], npcNames[262204][2], 262204),
    point(.5722, .4844, npcNames[253837][1], npcNames[253837][2], 253837))

treasure(115291, 645549, .6726, .4846, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_GRAVE_SOMEONE_FORGOTTEN"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_GRAVE_SOMEONE_FORGOTTEN"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_GRAVE_SOMEONE_FORGOTTEN_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_GRAVE_SOMEONE_FORGOTTEN_TEXT"),
    point(.7042, .5841, npcNames[263242][1], npcNames[263242][2], 263242),
    point(.6642, .5724, npcNames[263243][1], npcNames[263243][2], 263243),
    point(.6906, .5269, npcNames[263241][1], npcNames[263241][2], 263241))
treasure(115308, 641984, .7349, .5655, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_CRUMBLING_URN"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_CRUMBLING_URN"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_CRUMBLING_URN_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_CRUMBLING_URN_TEXT"))
treasure(115310, 95571, .6805, .6590, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_LOST_SPIRIT"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_LOST_SPIRIT"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_LOST_SPIRIT_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_LOST_SPIRIT_TEXT"),
    point(.7023, .6448, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_TRINKET"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_TRINKET")))
treasure(115289, 94569, .7188, .6666, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_AMANI_PRIVATEERS_CACHE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_AMANI_PRIVATEERS_CACHE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_AMANI_PRIVATEERS_CACHE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_AMANI_PRIVATEERS_CACHE_TEXT"),
    point(.7342, .6614, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_GRISLY_COD_POOL"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_GRISLY_COD_POOL")),
    point(.7251, .6723, npcNames[258076][1], npcNames[258076][2], 258076),
    point(.7309, .6698, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_WATERLOGGED_CRATE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_WATERLOGGED_CRATE")),
    point(.7241, .6841, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BROKEN_URN"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BROKEN_URN")))
treasure(115306, 629421, .7537, .6833, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_MALFUNCTIONING_STAFF"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_MALFUNCTIONING_STAFF"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_MALFUNCTIONING_STAFF_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_MALFUNCTIONING_STAFF_TEXT"))
treasure(115294, 649085, .7063, .7663, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BRINE_CRUSTED_CHEST"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BRINE_CRUSTED_CHEST"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BRINE_CRUSTED_CHEST_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BRINE_CRUSTED_CHEST_TEXT"),
    point(.6958, .8248, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BUBBLING_CLAM"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BUBBLING_CLAM")),
    point(.7096, .8167, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BUBBLING_CLAM"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BUBBLING_CLAM")),
    point(.7133, .8330, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_BUBBLING_CLAM"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_BUBBLING_CLAM")),
    point(.7019, .7704, atlas.localizedField("GUIDE_SHARED_CAVE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_SHARED_CAVE_ENTRANCE")))
treasure(115314, 642307, .6491, .7889, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_MASK"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_MASK"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_MASK_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FORGOTTEN_MASK_TEXT"))

treasure(115309, 642071, .6043, .5946, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_JAKTUS_CURSED_BLADE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_JAKTUS_CURSED_BLADE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_JAKTUS_CURSED_BLADE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_JAKTUS_CURSED_BLADE_TEXT"))
treasure(115313, 645410, .4591, .6628, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FANGBOUND_SACK"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FANGBOUND_SACK"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_FANGBOUND_SACK_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_FANGBOUND_SACK_TEXT"))
treasure(115292, 645422, .4364, .6738, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_PROFANE_RITUAL_SPOILS"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_PROFANE_RITUAL_SPOILS"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_PROFANE_RITUAL_SPOILS_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_PROFANE_RITUAL_SPOILS_TEXT"))
treasure(115302, 385515, .2954, .6723, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SMOLDERING_INCENSE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SMOLDERING_INCENSE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_SMOLDERING_INCENSE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_SMOLDERING_INCENSE_TEXT"))
treasure(115295, 656678, .3143, .8349, atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_POSSESSED_VASE"), atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_POSSESSED_VASE"),
    atlas.localizedField("GUIDE_MIDNIGHT_TREASURE_POSSESSED_VASE_TEXT"),
    atlas.localeText("enUS", "GUIDE_MIDNIGHT_TREASURE_POSSESSED_VASE_TEXT"))
