local _, atlas = ...
local npcNames = atlas.referenceNames.npc

local places = atlas.sourceUiMaps
local locale = atlas.getLocale()
local placeIndex = (locale == "ruRU" or locale == "enUS") and 1 or 2

local function point(map, x, y, name, englishName, npc)
    return {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
end

local function step(key, titleKey, text, englishText, completionMount)
    return { key = key, title = atlas.localizedField(titleKey), englishTitle = atlas.localeText("enUS", titleKey), text = text, englishText = englishText, completionMount = completionMount }
end

-- Entry and choice of city:
-- https://news.blizzard.com/en-us/article/24204919/revisit-horrific-visions-for-new-challenges-and-rewards
-- https://news.blizzard.com/en-us/article/24244442/the-warning-content-update-notes
-- https://www.wowhead.com/quest=86706
local camp = point(2339, .347, .688, atlas.localizedField("GUIDE_REVISITED_VISION_SORIDORMIS_CAMP_COREWAY"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_SORIDORMIS_CAMP_COREWAY"))
local onermu = point(2339, .425, .284, npcNames[238129][1], npcNames[238129][2], 238129)
local masks = {
    [0] = { atlas.localizedField("GUIDE_REVISITED_VISION_TEXT_SWARMITE_APPEAR_NO_FACELESS_MASKS_ACTIVE"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_TEXT_SWARMITE_APPEAR_NO_FACELESS_MASKS_ACTIVE") },
    [1] = { atlas.localizedField("GUIDE_REVISITED_VISION_TEXT_ACTIVATE_LEAST_ONE_FACELESS_MASK_ALTAR_STARTING"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_TEXT_ACTIVATE_LEAST_ONE_FACELESS_MASK_ALTAR_STARTING") },
    [2] = { atlas.localizedField("GUIDE_REVISITED_VISION_TEXT_ACTIVATE_LEAST_TWO_FACELESS_MASKS_ALTARS_STARTING"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_TEXT_ACTIVATE_LEAST_TWO_FACELESS_MASKS_ALTARS_STARTING") },
}
local function register(id, spell, minimumMasks, points, sections)
    local campIndex, onermuIndex = #points + 1, #points + 2
    points[campIndex], points[onermuIndex] = camp, onermu
    local city = places[points[1].map]
    local queue = id == 2178 and atlas.localizedField("GUIDE_REVISITED_VISION_USE_PORTAL_QUEUE_EITHER_CITY")
        or atlas.localizedField("GUIDE_REVISITED_VISION_USE_PORTAL_QUEUE"):format(city[placeIndex])
    local englishQueue = id == 2178 and atlas.localeText("enUS", "GUIDE_REVISITED_VISION_USE_PORTAL_QUEUE_EITHER_CITY") or atlas.localeText("enUS", "GUIDE_REVISITED_VISION_USE_PORTAL_QUEUE"):format(city[2])
    local entrance = step("Enter the vision", "GUIDE_REVISITED_VISION_ENTER_VISION",
        atlas.localizedField("GUIDE_REVISITED_VISION_ENTER_VISION_TEXT"):format(campIndex, onermuIndex, queue, masks[minimumMasks][1]),
        atlas.localeText("enUS", "GUIDE_REVISITED_VISION_ENTER_VISION_TEXT"):format(campIndex, onermuIndex, englishQueue, masks[minimumMasks][2]))
    -- The gryphon's food must be packed before entering the instance.
    table.insert(sections, id == 2496 and 2 or 1, entrance)
    atlas.mountGuides[id] = { spell = spell, points = points, sections = sections }
end

-- Each coordinate in navigationPoints[2178] matches a Trash Pile on the revisited city map.
-- https://warcraft-secrets.com/guides/nesting-swarmite
-- https://www.wowhead.com/guide/collections/the-war-within/mounts
local trashPiles = {}
for index, location in ipairs(atlas.navigationPoints[2178]) do
    trashPiles[index] = point(location.map, location.x, location.y, atlas.localizedField("GUIDE_REVISITED_VISION_TRASH_PILE"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_TRASH_PILE"))
end
register(2178, 447189, 0, trashPiles, {
    step("Search the trash piles", "GUIDE_REVISITED_VISION_SEARCH_TRASH_PILES",
        atlas.localizedField("GUIDE_2178_SEARCH_TRASH_PILES_TEXT"),
        atlas.localeText("enUS", "GUIDE_2178_SEARCH_TRASH_PILES_TEXT")),
    step("Orgrimmar route", "GUIDE_REVISITED_VISION_ORGRIMMAR_ROUTE",
        atlas.localizedField("GUIDE_2178_ORGRIMMAR_ROUTE_TEXT"),
        atlas.localeText("enUS", "GUIDE_2178_ORGRIMMAR_ROUTE_TEXT")),
    step("Stormwind route", "GUIDE_REVISITED_VISION_STORMWIND_ROUTE",
        atlas.localizedField("GUIDE_2178_STORMWIND_ROUTE_TEXT"),
        atlas.localeText("enUS", "GUIDE_2178_STORMWIND_ROUTE_TEXT")),
})

-- Live mask requirement and both notes: https://www.wowhead.com/news/void-scarred-gryphon-mount-requirements-updated-on-live-servers-376964
-- Bowl waypoint on UiMapID 2404: https://warcraft-secrets.com/guides/void-scarred-gryphon
-- Ripped Note variants have the same localized label: 516145/516146 by the well; 516141–516144 at the top.
-- In-game readings 68.13,73.41 and 68.22,73.44:
-- https://www.wowhead.com/npc=237918/claw-marked-bowl#comments
-- https://www.youtube.com/watch?v=eLXeWNB3ec8
register(2496, 1218229, 2, {
    point(2404, .657, .716, atlas.localizedField("GUIDE_REVISITED_VISION_RIPPED_NOTE_WELL"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_RIPPED_NOTE_WELL")),
    point(2404, .686, .733, atlas.localizedField("GUIDE_REVISITED_VISION_RIPPED_NOTE_TOP_RAMP"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_RIPPED_NOTE_TOP_RAMP")),
    point(2404, .682, .734, npcNames[237918][1], npcNames[237918][2], 237918),
}, {
    step("Pack food for the gryphon", "GUIDE_REVISITED_VISION_PACK_FOOD_GRYPHON",
        atlas.localizedField("GUIDE_2496_PACK_FOOD_GRYPHON_TEXT"),
        atlas.localeText("enUS", "GUIDE_2496_PACK_FOOD_GRYPHON_TEXT")),
    step("Read both notes", "GUIDE_REVISITED_VISION_READ_NOTES",
        atlas.localizedField("GUIDE_2496_READ_NOTES_TEXT"),
        atlas.localeText("enUS", "GUIDE_2496_READ_NOTES_TEXT")),
    step("Find the bowl and call the gryphon", "GUIDE_REVISITED_VISION_FIND_BOWL_CALL_GRYPHON",
        atlas.localizedField("GUIDE_2496_FIND_BOWL_CALL_GRYPHON_TEXT"),
        atlas.localeText("enUS", "GUIDE_2496_FIND_BOWL_CALL_GRYPHON_TEXT")),
})

-- https://warcraft-secrets.com/guides/void-scarred-pack-mother
-- https://warcraft.wiki.gg/wiki/Void-Scarred_Pack_Mother%27s_Harness
-- Wolf saddle, tack and rug are game objects 519487, 519559 and 519562.
register(2498, 1218306, 1, {
    point(2403, .674, .362, atlas.localizedField("GUIDE_REVISITED_VISION_WORN_WOLF_SADDLE"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_WORN_WOLF_SADDLE")),
    point(2403, .392, .496, atlas.localizedField("GUIDE_REVISITED_VISION_BAG_WOLF_TACK"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_BAG_WOLF_TACK")),
    point(2403, .608, .551, atlas.localizedField("GUIDE_REVISITED_VISION_WOLF_SKIN_RUG"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_WOLF_SKIN_RUG")),
}, {
    step("Activate a mask and pick up the saddle", "GUIDE_REVISITED_VISION_ACTIVATE_MASK_PICK_SADDLE",
        atlas.localizedField("GUIDE_2498_ACTIVATE_MASK_PICK_SADDLE_TEXT"),
        atlas.localeText("enUS", "GUIDE_2498_ACTIVATE_MASK_PICK_SADDLE_TEXT")),
    step("Collect the tack in the Valley of Wisdom", "GUIDE_REVISITED_VISION_COLLECT_TACK_VALLEY_WISDOM",
        atlas.localizedField("GUIDE_2498_COLLECT_TACK_VALLEY_WISDOM_TEXT"),
        atlas.localeText("enUS", "GUIDE_2498_COLLECT_TACK_VALLEY_WISDOM_TEXT")),
    step("Burn the rug and defeat the wolf", "GUIDE_REVISITED_VISION_BURN_RUG_DEFEAT_WOLF",
        atlas.localizedField("GUIDE_2498_BURN_RUG_DEFEAT_WOLF_TEXT"),
        atlas.localeText("enUS", "GUIDE_2498_BURN_RUG_DEFEAT_WOLF_TEXT")),
})

-- https://www.wowhead.com/guide/the-war-within/revisited-horrific-visions-rewards
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Void-Scarred_Windrider
-- https://warcraft-secrets.com/guides/void-scarred-windrider
register(2499, 1218307, 2, {
    point(2403, .467, .528, atlas.localizedField("GUIDE_REVISITED_VISION_VALLEY_WISDOM_ELEVATOR"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_VALLEY_WISDOM_ELEVATOR")),
    point(2403, .496, .570, npcNames[238054][1], npcNames[238054][2], 238054),
}, {
    step("Activate two masks and clear the valley", "GUIDE_REVISITED_VISION_ACTIVATE_TWO_MASKS_CLEAR_VALLEY",
        atlas.localizedField("GUIDE_2499_ACTIVATE_TWO_MASKS_CLEAR_VALLEY_TEXT"),
        atlas.localeText("enUS", "GUIDE_2499_ACTIVATE_TWO_MASKS_CLEAR_VALLEY_TEXT")),
    step("Take the elevator to the roost", "GUIDE_REVISITED_VISION_TAKE_ELEVATOR_ROOST",
        atlas.localizedField("GUIDE_2499_TAKE_ELEVATOR_ROOST_TEXT"),
        atlas.localeText("enUS", "GUIDE_2499_TAKE_ELEVATOR_ROOST_TEXT")),
    step("Defeat the Wyvern Matriarch", "GUIDE_REVISITED_VISION_DEFEAT_WYVERN_MATRIARCH",
        atlas.localizedField("GUIDE_2499_DEFEAT_WYVERN_MATRIARCH_TEXT"),
        atlas.localeText("enUS", "GUIDE_2499_DEFEAT_WYVERN_MATRIARCH_TEXT"), 2499),
})

-- Four horseshoes, the forge and the one-mask requirement:
-- https://warcraft-secrets.com/guides/void-forged-stallion
-- https://www.icy-veins.com/wow/news/void-forged-stallion-mount-guide/
-- https://www.wowsaga.com/exclusive-content/step-by-step-guide-how-to-get-the-void-forged-stallions-reins-mount
register(2497, 1218305, 1, {
    point(2404, 0.5605, 0.5546, atlas.localizedField("GUIDE_REVISITED_VISION_HORSESHOE_FOUNTAIN"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_HORSESHOE_FOUNTAIN")),
    point(2404, 0.5097, 0.8407, atlas.localizedField("GUIDE_REVISITED_VISION_HORSESHOE_UNDER_TREE"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_HORSESHOE_UNDER_TREE")),
    point(2404, 0.6153, 0.7556, atlas.localizedField("GUIDE_REVISITED_VISION_HORSESHOE_TRADE_DISTRICT_INN"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_HORSESHOE_TRADE_DISTRICT_INN")),
    point(2404, 0.7558, 0.5679, atlas.localizedField("GUIDE_REVISITED_VISION_HORSESHOE_OLD_TOWN_TAVERN"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_HORSESHOE_OLD_TOWN_TAVERN")),
    point(2404, 0.6295, 0.3715, npcNames[238549][1], npcNames[238549][2], 238549),
}, {
    step("Collect four horseshoes", "GUIDE_REVISITED_VISION_COLLECT_FOUR_HORSESHOES",
        atlas.localizedField("GUIDE_2497_COLLECT_FOUR_HORSESHOES_TEXT"),
        atlas.localeText("enUS", "GUIDE_2497_COLLECT_FOUR_HORSESHOES_TEXT")),
    step("Melt the horseshoes and defeat the stallion", "GUIDE_REVISITED_VISION_MELT_HORSESHOES_DEFEAT_STALLION",
        atlas.localizedField("GUIDE_2497_MELT_HORSESHOES_DEFEAT_STALLION_TEXT"),
        atlas.localeText("enUS", "GUIDE_2497_MELT_HORSESHOES_DEFEAT_STALLION_TEXT")),
})

-- Each puzzle encounter awards one mount to the party per summon.
for id, sourceName in pairs({
    [2496] = atlas.localeText("ruRU", "GUIDE_VISION_SOURCE_2496"), [2497] = atlas.localeText("ruRU", "GUIDE_VISION_SOURCE_2497"),
    [2498] = atlas.localeText("ruRU", "GUIDE_VISION_SOURCE_2498"), [2499] = atlas.localeText("ruRU", "GUIDE_VISION_SOURCE_2499"),
}) do
    atlas.acquisitionNotes[id] = {
        spell = atlas.mountGuides[id].spell, route = "loot", finalRewardItem = atlas.mountRewardItems[id][1].item,
        sourceNames = { sourceName, atlas.englishNames[id] },
        text = atlas.localizedField("GUIDE_REVISITED_VISION_TEXT_DEFEATING_SUMMONED_ENEMY_AWARDS_ONE_MOUNT_ENTIRE"),
        englishText = atlas.localeText("enUS", "GUIDE_REVISITED_VISION_TEXT_DEFEATING_SUMMONED_ENEMY_AWARDS_ONE_MOUNT_ENTIRE"),
    }
end

-- Masked reagent routes and crafting orders:
-- https://warcraft-secrets.com/guides/void-crystal-panther
-- https://www.method.gg/guides/mounts/void-crystal-panther
-- https://warcraft.wiki.gg/wiki/Design%3A_Void-Crystal_Panther
-- https://www.wowhead.com/item=238922/design-void-crystal-panther
register(2502, 1218317, 1, {
    point(2403, 0.724, 0.348, npcNames[241024][1], npcNames[241024][2], 241024),
    point(2403, 0.450, 0.528, atlas.localizedField("GUIDE_REVISITED_VISION_BAR_ALTAR"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_BAR_ALTAR")),
    point(2404, 0.638, 0.372, atlas.localizedField("GUIDE_REVISITED_VISION_BAR_FORGE"), atlas.localeText("enUS", "GUIDE_REVISITED_VISION_BAR_FORGE")),
    point(2339, 0.580, 0.565, npcNames[215258][1], npcNames[215258][2], 215258),
}, {
    step("Start with the orb in Orgrimmar", "GUIDE_REVISITED_VISION_START_ORB_ORGRIMMAR",
        atlas.localizedField("GUIDE_2502_START_ORB_ORGRIMMAR_TEXT"),
        atlas.localeText("enUS", "GUIDE_2502_START_ORB_ORGRIMMAR_TEXT")),
    step("Get the gems from Valeera's chest", "GUIDE_REVISITED_VISION_GET_GEMS_VALEERAS_CHEST",
        atlas.localizedField("GUIDE_2502_GET_GEMS_VALEERAS_CHEST_TEXT"),
        atlas.localeText("enUS", "GUIDE_2502_GET_GEMS_VALEERAS_CHEST_TEXT")),
    step("Collect twenty onyx", "GUIDE_REVISITED_VISION_COLLECT_TWENTY_ONYX",
        atlas.localizedField("GUIDE_2502_COLLECT_TWENTY_ONYX_TEXT"),
        atlas.localeText("enUS", "GUIDE_2502_COLLECT_TWENTY_ONYX_TEXT")),
    step("Pick up four bars", "GUIDE_REVISITED_VISION_PICK_FOUR_BARS",
        atlas.localizedField("GUIDE_2502_PICK_FOUR_BARS_TEXT"),
        atlas.localeText("enUS", "GUIDE_2502_PICK_FOUR_BARS_TEXT")),
    step("Craft or commission the panther", "GUIDE_REVISITED_VISION_CRAFT_COMMISSION_PANTHER",
        atlas.localizedField("GUIDE_2502_CRAFT_COMMISSION_PANTHER_TEXT"),
        atlas.localeText("enUS", "GUIDE_2502_CRAFT_COMMISSION_PANTHER_TEXT"), 2502),
})
