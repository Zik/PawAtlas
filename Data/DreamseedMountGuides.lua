local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://worldofwarcraft.blizzard.com/en-us/news/24017020/
-- https://warcraft.wiki.gg/wiki/Emerald_Bounty
-- https://www.wowhead.com/quest=78821/blooming-dreamseeds
-- https://www.wowhead.com/item=210219/gigantic-dreamy-bounty
-- https://www.wowhead.com/quest=78388/gigantic-dreamseeds
-- https://warcraft.wiki.gg/wiki/Talisa_Whisperbloom
-- https://warcraft.wiki.gg/wiki/Sylvia_Whisperbloom
local function point(map, x, y, name, englishName, npc)
    local zone = atlas.sourceUiMaps[map]
    return { map = map, x = x, y = y, boss = name, englishBoss = englishName,
        npc = npc, npcName = npc and name, englishNpcName = npc and englishName,
        place = zone[1], englishPlace = zone[2] }
end

local entrance = point(2023, .186, .518, atlas.localizedField("GUIDE_DREAMSEED_ENTRANCE_EMERALD_DREAM"), atlas.localeText("enUS", "GUIDE_DREAMSEED_ENTRANCE_EMERALD_DREAM"))
local soilByCamp = point(2200, .511, .586, atlas.localizedField("GUIDE_DREAMSEED_FERTILE_SOIL_NEAR_CENTRAL_ENCAMPMENT"), atlas.localeText("enUS", "GUIDE_DREAMSEED_FERTILE_SOIL_NEAR_CENTRAL_ENCAMPMENT"))
local soilEast = point(2200, .592, .587, atlas.localizedField("GUIDE_DREAMSEED_FERTILE_SOIL_EAST_ENCAMPMENT"), atlas.localeText("enUS", "GUIDE_DREAMSEED_FERTILE_SOIL_EAST_ENCAMPMENT"))
local soilSouth = point(2200, .545, .676, atlas.localizedField("GUIDE_DREAMSEED_FERTILE_SOIL_SOUTH_ENCAMPMENT"), atlas.localeText("enUS", "GUIDE_DREAMSEED_FERTILE_SOIL_SOUTH_ENCAMPMENT"))
local talisa = point(2200, .4977, .6211, npcNames[212797][1], npcNames[212797][2], 212797)
local sylvia = point(2200, .5975, .1689, npcNames[211265][1], npcNames[211265][2], 211265)

local enterDream = {
    key = "Reach the Emerald Dream", title = atlas.localizedField("GUIDE_TITLE_REACH_EMERALD_DREAM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_EMERALD_DREAM"), completionStep = 76318,
    text = atlas.localizedField("GUIDE_DREAMSEED_REACH_EMERALD_DREAM_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_DREAMSEED_REACH_EMERALD_DREAM_TEXT"),
}

local harvestGigantic = {
    key = "Harvest a Gigantic Dreamseed", title = atlas.localizedField("GUIDE_TITLE_HARVEST_GIGANTIC_DREAMSEED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HARVEST_GIGANTIC_DREAMSEED"),
    text = atlas.localizedField("GUIDE_DREAMSEED_HARVEST_GIGANTIC_DREAMSEED_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_DREAMSEED_HARVEST_GIGANTIC_DREAMSEED_TEXT"),
}

local earnSeedbloom = {
    key = "Earn a Seedbloom for the purchase", title = atlas.localizedField("GUIDE_TITLE_EARN_SEEDBLOOM_PURCHASE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EARN_SEEDBLOOM_PURCHASE"),
    text = atlas.localizedField("GUIDE_DREAMSEED_EARN_SEEDBLOOM_PURCHASE_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_DREAMSEED_EARN_SEEDBLOOM_PURCHASE_TEXT"),
}

local vendorPoints = { entrance, soilByCamp, soilEast, soilSouth, talisa, sylvia }
for _, id in ipairs({ 1808, 1810, 1816, 1817, 1833, 1835 }) do
    local reward = atlas.mountRewardItems[id][1]
    local requirement = atlas.vendorRenownRequirements[id]
    local purchase = {
        key = "Buy these specific reins", title = atlas.localizedField("GUIDE_TITLE_BUY_THESE_SPECIFIC_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_THESE_SPECIFIC_REINS"),
        text = atlas.localizedField("GUIDE_DREAMSEED_BUY_THESE_SPECIFIC_REINS_TEXT"):format(requirement.level, reward.item),
        englishText = atlas.localeText("enUS", "GUIDE_DREAMSEED_BUY_THESE_SPECIFIC_REINS_TEXT"):format(requirement.level, reward.item),
    }
    atlas.mountGuides[id] = { spell = requirement.spell, points = vendorPoints,
        sections = { enterDream, harvestGigantic, earnSeedbloom, purchase } }
end

-- https://www.wowhead.com/item=210059/reins-of-the-winter-night-dreamsaber
atlas.mountGuides[1815] = { spell = 424476, points = { entrance, soilByCamp, soilEast, soilSouth }, sections = {
    enterDream,
    { key = "Find a growing Dreamseed", title = atlas.localizedField("GUIDE_TITLE_FIND_GROWING_DREAMSEED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_GROWING_DREAMSEED"), completionStep = 78206,
        text = atlas.localizedField("GUIDE_1815_FIND_GROWING_DREAMSEED_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1815_FIND_GROWING_DREAMSEED_TEXT") },
    { key = "Nurture the plant and loot the cache", title = atlas.localizedField("GUIDE_TITLE_NURTURE_PLANT_LOOT_CACHE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_NURTURE_PLANT_LOOT_CACHE"),
        text = atlas.localizedField("GUIDE_1815_NURTURE_PLANT_LOOT_CACHE_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1815_NURTURE_PLANT_LOOT_CACHE_TEXT") },
} }
