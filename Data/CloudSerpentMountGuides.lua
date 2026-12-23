local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://warcraft.wiki.gg/wiki/Choosing_the_One
-- https://warcraft.wiki.gg/wiki/Order_of_the_Cloud_Serpent
-- https://www.wowhead.com/guide/reputation/order-of-the-cloud-serpent-guide
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Azure_Cloud_Serpent
local function point(npc, name, englishName, x, y)
    return { map = 371, x = x, y = y, npc = npc, npcName = name, englishNpcName = englishName }
end

local vendor
for _, merchant in ipairs(atlas.questRewardVendors) do
    if merchant.npc == 58414 then vendor = merchant break end
end
local anli = atlas.questGiverWaypoints[30188][1]
local points = {
    point(anli.npc, npcNames[anli.npc][1], npcNames[anli.npc][2], anli.x, anli.y),
    point(58225, npcNames[58225][1], npcNames[58225][2], .653, .316),
    point(58228, npcNames[58228][1], npcNames[58228][2], .574, .450),
    point(58420, npcNames[58420][1], npcNames[58420][2], .586, .436),
    point(vendor.npc, vendor.name, vendor.englishName, vendor.x, vendor.y),
}

local island = {
    key = "Find your egg", title = atlas.localizedField("GUIDE_TITLE_FIND_EGG"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_EGG"),
    text = atlas.localizedField("GUIDE_CLOUD_SERPENT_FIND_EGG_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_CLOUD_SERPENT_FIND_EGG_TEXT"),
    completionFlag = { id = 30138, point = 2 },
}
local training = {
    key = "Raise your serpent to Revered", title = atlas.localizedField("GUIDE_TITLE_RAISE_SERPENT_REVERED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RAISE_SERPENT_REVERED"), completionStanding = { factionID = 1271, rank = 7 },
    text = atlas.localizedField("GUIDE_CLOUD_SERPENT_RAISE_SERPENT_REVERED_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_CLOUD_SERPENT_RAISE_SERPENT_REVERED_TEXT"),
}
local flight = {
    key = "Complete flight training", title = atlas.localizedField("GUIDE_TITLE_COMPLETE_FLIGHT_TRAINING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPLETE_FLIGHT_TRAINING"),
    text = atlas.localizedField("GUIDE_CLOUD_SERPENT_COMPLETE_FLIGHT_TRAINING_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_CLOUD_SERPENT_COMPLETE_FLIGHT_TRAINING_TEXT"),
    completionFlag = { id = 30187, point = 4 },
}

local function register(mountID, eggID, journeyID)
    local reward = atlas.questMountRewards[mountID]
    local finale = reward.quests[1]
    local egg = ("{item:%d}"):format(eggID)
    local selectEgg = {
        key = "Choose a color and hatch your egg", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_COLOR_HATCH_EGG"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_COLOR_HATCH_EGG"),
        text = atlas.localizedField("GUIDE_CLOUD_SERPENT_CHOOSE_COLOR_HATCH_EGG_TEXT"):format(egg, journeyID),
        englishText = atlas.localeText("enUS", "GUIDE_CLOUD_SERPENT_CHOOSE_COLOR_HATCH_EGG_TEXT"):format(egg, journeyID),
        autoKey = "hatched:" .. journeyID, completionAll = { journeyID, 30142 },
    }
    local claim = {
        key = "Claim the reins", title = atlas.localizedField("GUIDE_TITLE_CLAIM_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CLAIM_REINS"),
        completionMount = mountID,
        text = atlas.localizedField("GUIDE_CLOUD_SERPENT_CLAIM_REINS_TEXT"):format(egg, finale.id, finale.item, vendor.gold),
        englishText = atlas.localeText("enUS", "GUIDE_CLOUD_SERPENT_CLAIM_REINS_TEXT"):format(egg, finale.id, finale.item, vendor.gold),
    }
    atlas.mountGuides[mountID] = { spell = reward.spell, points = points,
        sections = { island, selectEgg, training, flight, claim } }
end

register(448, 78960, 30140)
register(464, 78962, 30139)
register(465, 78961, 30141)
