local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://worldofwarcraft.blizzard.com/en-us/news/23523203
-- https://www.wowhead.com/quest=10804/kindness
-- https://www.wowhead.com/quest=10858/karynaku
-- https://www.wowhead.com/quest=10866/zuluhed-the-whacked
-- https://www.wowhead.com/quest=11013/in-service-of-the-illidari
-- https://www.wowhead.com/quest=11050/accepting-all-eggs
-- https://www.wowhead.com/quest=11107/bow-to-the-highlord
-- https://www.wowhead.com/quest=11108/lord-illidan-stormrage
-- https://www.wowhead.com/npc=23489/drake-dealer-hurlunk
-- NPC display data: https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/base/db_world/creature_template_model.sql
local camp, englishCamp = atlas.localizedField("GUIDE_NETHERWING_DRAGONMAW_BASE_CAMP_OUTLAND"), atlas.localeText("enUS", "GUIDE_NETHERWING_DRAGONMAW_BASE_CAMP_OUTLAND")
local shattrath, englishShattrath = atlas.localizedField("GUIDE_NETHERWING_LOWER_CITY_SHATTRATH"), atlas.localeText("enUS", "GUIDE_NETHERWING_LOWER_CITY_SHATTRATH")
local points = {
    { map = 104, x = .606, y = .582, npc = 22113, displayID = 20813, boss = npcNames[22113][1], englishBoss = npcNames[22113][2],
        npcName = npcNames[22113][1], englishNpcName = npcNames[22113][2],
        place = atlas.localizedField("GUIDE_PLACE_NETHERWING_FIELDS_OUTLAND"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_NETHERWING_FIELDS_OUTLAND") },
    { map = 104, x = .662, y = .856, npc = 23139, displayID = 21274, boss = npcNames[23139][1], englishBoss = npcNames[23139][2],
        npcName = npcNames[23139][1], englishNpcName = npcNames[23139][2],
        place = camp, englishPlace = englishCamp },
    { map = 104, x = .660, y = .864, npc = 23140, displayID = 21275, boss = npcNames[23140][1], englishBoss = npcNames[23140][2],
        npcName = npcNames[23140][1], englishNpcName = npcNames[23140][2],
        place = camp, englishPlace = englishCamp },
    { map = 104, x = .660, y = .866, npc = 23141, displayID = 21276, boss = npcNames[23141][1], englishBoss = npcNames[23141][2],
        npcName = npcNames[23141][1], englishNpcName = npcNames[23141][2],
        place = camp, englishPlace = englishCamp },
    { map = 111, x = .666, y = .168, npc = 23433, displayID = 21504, boss = npcNames[23433][1], englishBoss = npcNames[23433][2],
        npcName = npcNames[23433][1], englishNpcName = npcNames[23433][2],
        place = shattrath, englishPlace = englishShattrath },
    { map = 104, x = .656, y = .860, npc = 23489, displayID = atlas.sourceNpcDisplayIDs[23489],
        boss = npcNames[23489][1], englishBoss = npcNames[23489][2], npcName = npcNames[23489][1], englishNpcName = npcNames[23489][2],
        place = camp, englishPlace = englishCamp },
    { map = 104, x = .619, y = .600, npc = 21657, boss = npcNames[21657][1], englishBoss = npcNames[21657][2],
        npcName = npcNames[21657][1], englishNpcName = npcNames[21657][2],
        place = atlas.localizedField("GUIDE_PLACE_NETHERWING_FIELDS_OUTLAND"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_NETHERWING_FIELDS_OUTLAND") },
    { map = 104, x = .698, y = .614, npc = 22112, boss = npcNames[22112][1], englishBoss = npcNames[22112][2],
        npcName = npcNames[22112][1], englishNpcName = npcNames[22112][2],
        place = atlas.localizedField("GUIDE_PLACE_DRAGONMAW_FORTRESS_OUTLAND"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_DRAGONMAW_FORTRESS_OUTLAND") },
    { map = 104, x = .710, y = .626, approximate = true, npc = 11980, displayID = 11996,
        boss = npcNames[11980][1], englishBoss = npcNames[11980][2],
        npcName = npcNames[11980][1], englishNpcName = npcNames[11980][2],
        place = atlas.localizedField("GUIDE_PLACE_DRAGONMAW_FORTRESS_OUTLAND"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_DRAGONMAW_FORTRESS_OUTLAND") },
}

local progressSections = {}
local function progressQuest(id, point)
    progressSections[#progressSections + 1] = { progressQuest = { id = id, point = point } }
end

progressQuest(10804, 1)
progressQuest(10811, 1)
progressQuest(10814, 7)
progressQuest(10836, 7)
progressQuest(10837, 7)
progressQuest(10854, 7)
progressQuest(10858, 7)
progressQuest(10866, 8)
progressQuest(10872, 8)
progressQuest(10870, 8)
progressQuest(10871, 8)
progressQuest(11012, 1)
progressQuest(11013, 1)
progressQuest(11014, 2)
progressQuest(11053, 3)
progressQuest(11084, 3)
progressQuest(11092, 3)
progressQuest(11107, 3)
progressQuest(11108, 2)

local rewardLines, freeDrakeQuests = {}, {}
for mountID = 186, 191 do
    local reward = atlas.questMountRewards[mountID]
    local quest = reward.quests[1]
    local npc = quest.givers[1]
    local location = atlas.questGiverWaypoints[quest.id][1]
    local names = atlas.questGiverNames[npc]
    local index = #points + 1
    points[index] = { map = location.map, x = location.x, y = location.y, npc = npc,
        displayID = atlas.sourceNpcDisplayIDs[npc], boss = names.name, englishBoss = names.englishName,
        npcName = names.name, englishNpcName = names.englishName,
        place = shattrath, englishPlace = englishShattrath }
    freeDrakeQuests[#freeDrakeQuests + 1] = quest.id
    progressQuest(quest.id, index)
    rewardLines[#rewardLines + 1] = ("{npc:%d} · {quest:%d}"):format(index, quest.id)
end

local rewards = table.concat(rewardLines, "\n")
local sections = {
    { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionStep = 10804,
        text = atlas.localizedField("GUIDE_NETHERWING_GETTING_STARTED_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_NETHERWING_GETTING_STARTED_TEXT") },
    { key = "Free Karynaku", title = atlas.localizedField("GUIDE_TITLE_FREE_KARYNAKU"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FREE_KARYNAKU"), completionStep = 10870,
        text = atlas.localizedField("GUIDE_NETHERWING_FREE_KARYNAKU_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_NETHERWING_FREE_KARYNAKU_TEXT") },
    { key = "Unlock Dragonmaw Base Camp", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_DRAGONMAW_BASE_CAMP"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_DRAGONMAW_BASE_CAMP"), completionStep = 11014,
        text = atlas.localizedField("GUIDE_NETHERWING_UNLOCK_DRAGONMAW_BASE_CAMP_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_NETHERWING_UNLOCK_DRAGONMAW_BASE_CAMP_TEXT") },
    { key = "Reach Exalted", title = atlas.localizedField("GUIDE_SHARED_REACH_EXALTED"), englishTitle = atlas.localeText("enUS", "GUIDE_SHARED_REACH_EXALTED"), completionStanding = { factionID = 1015, rank = 8 },
        text = atlas.localizedField("GUIDE_NETHERWING_REACH_EXALTED_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_NETHERWING_REACH_EXALTED_TEXT") },
    { key = "Finish the Netherwing story", title = atlas.localizedField("GUIDE_TITLE_FINISH_NETHERWING_STORY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FINISH_NETHERWING_STORY"), completionStep = 11108,
        text = atlas.localizedField("GUIDE_NETHERWING_FINISH_NETHERWING_STORY_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_NETHERWING_FINISH_NETHERWING_STORY_TEXT") },
    { key = "Choose your free drake", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_FREE_DRAKE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_FREE_DRAKE"), completionStep = freeDrakeQuests,
        text = atlas.localizedField("GUIDE_NETHERWING_CHOOSE_FREE_DRAKE_TEXT"):format(rewards),
        englishText = atlas.localeText("enUS", "GUIDE_NETHERWING_CHOOSE_FREE_DRAKE_TEXT"):format(rewards) },
    { key = "Buy the remaining colors", title = atlas.localizedField("GUIDE_TITLE_BUY_REMAINING_COLORS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_REMAINING_COLORS"),
        text = atlas.localizedField("GUIDE_NETHERWING_BUY_REMAINING_COLORS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_NETHERWING_BUY_REMAINING_COLORS_TEXT") },
}

for mountID = 186, 191 do
    atlas.mountGuides[mountID] = { spell = atlas.questMountRewards[mountID].spell, points = points,
        sections = sections, progressSections = progressSections }
end
