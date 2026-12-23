local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-stables
-- https://www.wowhead.com/guide/a-graduality-in-your-garrison-farming-draenor-mounts-and-pets-at-max-level-2760
-- Retail NPC and quest tooltips: https://nether.wowhead.com/tooltip/quest/36983?dataEnv=1&locale=7
local function point(map, x, y, npc, name, englishName)
    local zone = atlas.sourceUiMaps[map]
    return { map = map, x = x, y = y, npc = npc, npcName = name, englishNpcName = englishName,
        boss = name, englishBoss = englishName, place = zone[1], englishPlace = zone[2] }
end

local trainingKeys = {
    [87083] = "Great-Tusk",
    [87085] = "Rakkiri",
    [87084] = "Riplash",
    [87086] = "Gezz'ran",
    [87087] = "Bulbapore",
    [87147] = "Gorian Beast-Lasher",
    [87088] = "Darkwing Roc",
    [87177] = "Moth of Wrath",
    [87102] = "Thundercall",
    [87090] = "Ironbore",
    [87165] = "Karak the Great Hunter",
    [87170] = "Maimclaw",
}
local trainingTargets = {
    point(539, .628, .390, 87083, npcNames[87083][1], npcNames[87083][2]),
    point(525, .728, .698, 87085, npcNames[87085][1], npcNames[87085][2]),
    point(543, .502, .380, 87084, npcNames[87084][1], npcNames[87084][2]),
    point(535, .316, .546, 87086, npcNames[87086][1], npcNames[87086][2]),
    point(542, .666, .756, 87087, npcNames[87087][1], npcNames[87087][2]),
    point(550, .792, .716, 87147, npcNames[87147][1], npcNames[87147][2]),
    point(550, .686, .206, 87088, npcNames[87088][1], npcNames[87088][2]),
    point(550, .430, .691, 87177, npcNames[87177][1], npcNames[87177][2]),
    point(550, .906, .236, 87102, npcNames[87102][1], npcNames[87102][2]),
    point(550, .532, .776, 87090, npcNames[87090][1], npcNames[87090][2]),
    point(550, .690, .343, 87165, npcNames[87165][1], npcNames[87165][2]),
    point(550, .630, .800, 87170, npcNames[87170][1], npcNames[87170][2]),
}

local keegan = 86973
local fanny = 86974
local tormak = 86979
local paluna = 87242

local function addStablesGuide(mountID, entry)
    local chain = atlas.periodicQuestChains[mountID]
    local alliance, horde = chain.variants.Alliance, chain.variants.Horde
    local points, locations = { entry.target }, {}
    local captureQuests = { alliance.quests[1], horde.quests[1] }
    local finalQuests = { alliance.quests[#alliance.quests], horde.quests[#horde.quests] }
    local count = #alliance.quests - 1
    local firstTarget = #trainingTargets - count + 1

    for i = firstTarget, #trainingTargets do
        local target = trainingTargets[i]
        points[#points + 1] = target
        locations[#locations + 1] = ("{zone:%d} · {npc:%d} {point:%d}"):format(target.map, #points, #points)
    end

    local function itemLink(item) return ("{item:%d}"):format(item) end
    local function captureLink(faction, npc, questID)
        return ("{npcID:%d} · {side:%s} {quest:%d}"):format(npc, faction, questID)
    end
    local trainingLocations = table.concat(locations, "\n")
    local captureLocation = ("{zone:%d} · {npc:1} {point:1}. "):format(entry.target.map)

    atlas.mountGuides[mountID] = { spell = chain.spell, points = points, sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionStep = captureQuests,
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_GETTING_STARTED_TEXT", { captureLink("Alliance", entry.allianceTrainer, alliance.quests[1]), captureLink("Horde", entry.hordeTrainer, horde.quests[1]) }),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_GETTING_STARTED_TEXT"):format(captureLink("Alliance", entry.allianceTrainer, alliance.quests[1]), captureLink("Horde", entry.hordeTrainer, horde.quests[1])) },
        { key = "Capture", title = atlas.localizedField("GUIDE_TITLE_CAPTURE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CAPTURE"), completionStep = captureQuests,
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_CAPTURE_TEXT"):format(captureLocation, itemLink(entry.lasso)),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_CAPTURE_TEXT"):format(captureLocation, itemLink(entry.lasso)) },
        { key = "Training", title = atlas.localizedField("GUIDE_TITLE_TRAINING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRAINING"), completionStep = finalQuests,
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_TRAINING_TEXT"):format(
                count, itemLink(entry.whistle), trainingLocations),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TRAINING_TEXT"):format(
                count, itemLink(entry.whistle), trainingLocations) },
        { key = "Reward", title = atlas.localizedField("GUIDE_TITLE_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REWARD"), completionStep = finalQuests,
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_REWARD_TEXT", { #points, itemLink(entry.reward) }),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_REWARD_TEXT"):format(#points, itemLink(entry.reward)) },
    } }
end

addStablesGuide(609, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    target = point(525, .554, .200, 86847, npcNames[86847][1], npcNames[86847][2]),
    lasso = 118181,
    whistle = 118348,
    reward = 116656,
})
addStablesGuide(615, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    target = point(550, .862, .410, 86852, npcNames[86852][1], npcNames[86852][2]),
    lasso = 118286,
    whistle = 118349,
    reward = 116662,
})
addStablesGuide(628, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    target = point(543, .460, .400, 86850, npcNames[86850][1], npcNames[86850][2]),
    lasso = 118185,
    whistle = 118351,
    reward = 116675,
})
addStablesGuide(629, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    target = point(535, .634, .554, 86848, npcNames[86848][1], npcNames[86848][2]),
    lasso = 118285,
    whistle = 118350,
    reward = 116676,
})
addStablesGuide(637, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    target = point(539, .508, .298, 86801, npcNames[86801][1], npcNames[86801][2]),
    lasso = 118179,
    whistle = 118352,
    reward = 116774,
})
addStablesGuide(647, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    target = point(550, .590, .610, 86851, npcNames[86851][1], npcNames[86851][2]),
    lasso = 118182,
    whistle = 118353,
    reward = 116784,
})

-- https://www.wowhead.com/achievement=9539/advanced-husbandry
-- https://www.wowhead.com/achievement=9706/the-stable-master
-- Each faction tracks the same six spell assets. The Darkwing Roc is a lesson only.
local stablesRoute = {
    { 9, 174379, atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_START_NORTHEASTERN_PLATEAU_WORK_THROUGH_WHISTLES_ORDER"),
        atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_START_NORTHEASTERN_PLATEAU_WORK_THROUGH_WHISTLES_ORDER") },
    { 11, 174367, atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_FLY_SOUTHWEST_STONES_PROPHECY_USE_SECOND_CHARGE"),
        atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_FLY_SOUTHWEST_STONES_PROPHECY_USE_SECOND_CHARGE") },
    { 6, 174355, atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_AFTER_SIX_KILLS_RETURN_STABLES_FRESH_WHISTLES"),
        atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_AFTER_SIX_KILLS_RETURN_STABLES_FRESH_WHISTLES") },
    { 12, 174386, atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_RAMP_PLATFORM_STARTS_EAST_POINT_7_START"),
        atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_RAMP_PLATFORM_STARTS_EAST_POINT_7_START") },
    { 10, 174392, atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_HEAD_DOWN_BEACH_WEST_PLATFORM_USE_SECOND"),
        atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_HEAD_DOWN_BEACH_WEST_PLATFORM_USE_SECOND") },
    { 8, 174373, atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_FINISH_WEST_IF_TARGET_5_OUT_6"),
        atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_FINISH_WEST_IF_TARGET_5_OUT_6") },
}

local function addStablesChallenge(mount, spell, alliance, horde, requirement, englishRequirement, reward, englishReward)
    local sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"),
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_GETTING_STARTED_TEXT_2"),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_GETTING_STARTED_TEXT_2") },
        { key = "Two challenges in 36 fights", title = atlas.localizedField("GUIDE_TITLE_TWO_CHALLENGES_36_FIGHTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TWO_CHALLENGES_36_FIGHTS"),
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_TWO_CHALLENGES_36_FIGHTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TWO_CHALLENGES_36_FIGHTS_TEXT") },
        { key = "Six whistles", title = atlas.localizedField("GUIDE_TITLE_SIX_WHISTLES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SIX_WHISTLES"),
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_SIX_WHISTLES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_SIX_WHISTLES_TEXT") },
    }
    local points = {}
    for _, target in ipairs(stablesRoute) do
        local location = trainingTargets[target[1]]
        local index = #points + 1
        points[index] = location
        sections[#sections + 1] = {
            key = trainingKeys[location.npc], point = index, npcTitle = true,
            liveProgress = true, completionCriterion = { Alliance = alliance, Horde = horde, asset = target[2] },
            text = atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_ZONE_550_NPC_POINT_DEFEAT_THIS_TARGET"):format(index, index, target[3], requirement),
            englishText = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_ZONE_550_NPC_POINT_DEFEAT_THIS_TARGET"):format(index, index, target[4], englishRequirement),
        }
    end
    points[7] = { map = 550, x = .651, y = .800, boss = atlas.localizedField("GUIDE_GARRISON_STABLES_RAMP_PLATFORM"), englishBoss = atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_RAMP_PLATFORM") }
    sections[#sections + 1] = { key = "Reward", title = atlas.localizedField("GUIDE_TITLE_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REWARD"), completionMount = mount,
        text = reward, englishText = englishReward }
    atlas.mountGuides[mount] = { spell = spell, points = points, sections = sections }
end

addStablesChallenge(621, 171629, 9539, 9705, "{item:118469}", "{item:118469}",
    atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_EARN_MOUNT_621_36_KILLS_WHILE_CARRYING"),
    atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_EARN_MOUNT_621_36_KILLS_WHILE_CARRYING"))
addStablesChallenge(644, 171838, 9540, 9706, "{item:118470}", "{item:118470}",
    atlas.localizedField("GUIDE_GARRISON_STABLES_TEXT_EARN_MOUNT_644_STABLE_MASTER_TITLE_36"),
    atlas.localeText("enUS", "GUIDE_GARRISON_STABLES_TEXT_EARN_MOUNT_644_STABLE_MASTER_TITLE_36"))
