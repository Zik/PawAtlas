local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- Quest order: ATT bab4c3d and the current Retail quest tooltips.
-- https://www.wowhead.com/guide/falcosaur-obtaining-falcosaur-mounts-pets-toys-4788
-- https://www.youtube.com/watch?v=G5mYUZBDUYA
-- https://warcraft.wiki.gg/wiki/Falcosaur_mounts

local commonObjectives = {
    [1] = {
        atlas.localizedField("GUIDE_FALCOSAUR_TEXT_RAISE_HATCHLING_LEVEL_25_THROUGH_PET_BATTLES"),
        atlas.localeText("enUS", "GUIDE_FALCOSAUR_TEXT_RAISE_HATCHLING_LEVEL_25_THROUGH_PET_BATTLES"),
    },
    [4] = {
        atlas.localizedField("GUIDE_FALCOSAUR_TEXT_COMPLETE_5_WORLD_QUESTS_THIS_ZONE_HATCHLING"),
        atlas.localeText("enUS", "GUIDE_FALCOSAUR_TEXT_COMPLETE_5_WORLD_QUESTS_THIS_ZONE_HATCHLING"),
    },
    [5] = {
        atlas.localizedField("GUIDE_FALCOSAUR_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_ZONE"),
        atlas.localeText("enUS", "GUIDE_FALCOSAUR_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_ZONE"),
    },
    [6] = {
        atlas.localizedField("GUIDE_FALCOSAUR_TEXT_COMPLETE_1_RARE_ELITE_WORLD_QUEST_ZONE"),
        atlas.localeText("enUS", "GUIDE_FALCOSAUR_TEXT_COMPLETE_1_RARE_ELITE_WORLD_QUEST_ZONE"),
    },
    [8] = {
        atlas.localizedField("GUIDE_FALCOSAUR_TEXT_COMPLETE_3_LEGION_PV_P_WORLD_QUESTS"),
        atlas.localeText("enUS", "GUIDE_FALCOSAUR_TEXT_COMPLETE_3_LEGION_PV_P_WORLD_QUESTS"),
    },
}

local function point(map, x, y, npc, name, englishName)
    local zone = atlas.sourceUiMaps[map]
    return { map = map, x = x, y = y, npc = npc, boss = name, englishBoss = englishName,
        npcName = name, englishNpcName = englishName, place = zone and zone[1], englishPlace = zone and zone[2] }
end

local fialla = point(627, .526, .344, 96784, npcNames[96784][1], npcNames[96784][2])
local silvermoonPhase = point(23, .5382, .0861, 259326, npcNames[259326][1], npcNames[259326][2])
local darnassusPhase = point(62, .4862, .2426, 141489, npcNames[141489][1], npcNames[141489][2])
local undercityPhase = point(18, .6947, .6275, 141488, npcNames[141488][1], npcNames[141488][2])

-- Entrance coordinates: ATT Instances.lua, bab4c3d.
local nighthold = point(680, .441, .597, nil, atlas.localizedField("GUIDE_FALCOSAUR_NIGHTHOLD_ENTRANCE"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_NIGHTHOLD_ENTRANCE"))
local nightmare = point(641, .563, .369, nil, atlas.localizedField("GUIDE_FALCOSAUR_EMERALD_NIGHTMARE_ENTRANCE"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_EMERALD_NIGHTMARE_ENTRANCE"))

local function questLink(id)
    return ("{quest:%d}"):format(id)
end

local function itemLink(item)
    return ("{item:%d}"):format(item)
end

local function addFalcosaurGuide(mountID, data)
    local chain = atlas.periodicQuestChains[mountID]
    local reward = atlas.questMountRewards[mountID].quests[1]
    chain.account, reward.account = true, true

    local progressSections = {}
    local route, englishRoute = { {}, {}, {} }, { {}, {}, {} }
    local function addStep(id, objective, part, faction)
        progressSections[#progressSections + 1] = { progressQuest = { id = id, account = true } }
        if objective then
            progressSections[#progressSections].searchText = atlas.fieldAlias(objective[1], objective[2])
            local lines, englishLines = route[part], englishRoute[part]
            local prefix = (faction and ("{side:%s} "):format(faction) or "") .. questLink(id) .. " — "
            lines[#lines + 1] = prefix .. objective[1]
            englishLines[#englishLines + 1] = prefix .. objective[2]
        end
    end

    for index, step in ipairs(chain.quests) do
        local part = index <= 5 and 1 or index <= 10 and 2 or 3
        if type(step) == "table" then
            addStep(step[1], data.alliance, part, "Alliance")
            addStep(step[2], data.horde, part, "Horde")
        elseif step == reward.id then
            addStep(step)
        elseif index == 9 then
            addStep(step, {
                atlas.localizedField("GUIDE_FALCOSAUR_TEXT_WHILE_QUEST_BUY_1_ZONE_627_ABOVE", itemLink(data.gift)),
                atlas.localeText("enUS", "GUIDE_FALCOSAUR_TEXT_WHILE_QUEST_BUY_1_ZONE_627_ABOVE"):format(itemLink(data.gift)),
            }, part)
        else
            addStep(step, data.objectives[index] or commonObjectives[index], part)
        end
    end

    local worldQuest = questLink(data.worldQuest)
    local zoneMap = data.points[2].map
    local function opening(template, zone, language)
        return (template:gsub("{(%w+)}", {
            food = itemLink(data.food), zone = zone, worldQuest = worldQuest,
            approach = data.approach and (" " .. data.approach[language]) or "",
        }))
    end
    local sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionPet = data.hatchling.speciesID,
            text = opening(atlas.localizedField("GUIDE_FALCOSAUR_GETTING_STARTED_TEXT"), data.zone, 1),
            englishText = opening(atlas.localeText("enUS", "GUIDE_FALCOSAUR_GETTING_STARTED_TEXT"), ("{zone:%d}"):format(zoneMap), 2),
        },
        { key = "The hatchling's first quests", title = atlas.localizedField("GUIDE_TITLE_HATCHLINGS_FIRST_QUESTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HATCHLINGS_FIRST_QUESTS"), completionStep = chain.quests[5], account = true,
            text = atlas.localizedField("GUIDE_FALCOSAUR_HATCHLINGS_FIRST_QUESTS_TEXT"):format(("{npcID:%d}"):format(data.hatchling.id), table.concat(route[1], "\n\n")),
            englishText = atlas.localeText("enUS", "GUIDE_FALCOSAUR_HATCHLINGS_FIRST_QUESTS_TEXT"):format(("{npcID:%d}"):format(data.hatchling.id), table.concat(englishRoute[1], "\n\n")),
        },
        { key = "World quests, a gift, and hunting lessons", title = atlas.localizedField("GUIDE_TITLE_WORLD_QUESTS_GIFT_HUNTING_LESSONS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WORLD_QUESTS_GIFT_HUNTING_LESSONS"), completionStep = chain.quests[10], account = true,
            text = table.concat(route[2], "\n\n"), englishText = table.concat(englishRoute[2], "\n\n"),
        },
        { key = "Dungeon, raid, and team battles", title = atlas.localizedField("GUIDE_TITLE_DUNGEON_RAID_TEAM_BATTLES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DUNGEON_RAID_TEAM_BATTLES"), completionStep = chain.quests[#chain.quests - 1], account = true,
            text = table.concat(route[3], "\n\n"), englishText = table.concat(englishRoute[3], "\n\n"),
        },
        { key = "Reunion", title = atlas.localizedField("GUIDE_TITLE_REUNION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REUNION"), completionStep = reward.id, account = true,
            text = atlas.localizedField("GUIDE_FALCOSAUR_REUNION_TEXT"):format(questLink(reward.id), data.finish[1], itemLink(data.mount)),
            englishText = atlas.localeText("enUS", "GUIDE_FALCOSAUR_REUNION_TEXT"):format(questLink(reward.id), data.finish[2], itemLink(data.mount)),
        },
    }
    atlas.mountGuides[mountID] = { spell = chain.spell, sections = sections, points = data.points,
        progressSections = progressSections }
end

addFalcosaurGuide(793, {
    zone = atlas.localizedField("GUIDE_FALCOSAUR_ZONE_630"),
    worldQuest = 44894,
    hatchling = { id = 115787, speciesID = 1977 },
    food = 128843,
    gift = 142498,
    mount = 137577,
    finish = { atlas.localizedField("GUIDE_FALCOSAUR_ALLUVANONS_DELTA_ZONE_630"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_ALLUVANONS_DELTA_ZONE_630") },
    points = {
        point(630, .4733, .4132, 109372, npcNames[109372][1], npcNames[109372][2]),
        point(630, .3557, .0566, 115674, npcNames[115674][1], npcNames[115674][2]),
        point(630, .355, .075, 115741, npcNames[115741][1], npcNames[115741][2]),
        point(627, .576, .526, 96780, npcNames[96780][1], npcNames[96780][2]),
        point(630, .355, .075, 116139, npcNames[116139][1], npcNames[116139][2]),
        silvermoonPhase,
        point(103, .594, .197, nil, atlas.localizedField("GUIDE_FALCOSAUR_EXODAR_INN"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_EXODAR_INN")),
        point(110, .796, .586, nil, atlas.localizedField("GUIDE_FALCOSAUR_OLD_SILVERMOON_CITY_INN"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_OLD_SILVERMOON_CITY_INN")),
        point(630, .612, .411, nil, atlas.localizedField("GUIDE_FALCOSAUR_EYE_AZSHARA_ENTRANCE"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_EYE_AZSHARA_ENTRANCE")),
        nighthold,
    },
    alliance = { atlas.localizedField("GUIDE_793_TEXT_TAKE_HATCHLING_INN_ZONE_103_POINT_7"), atlas.localeText("enUS", "GUIDE_793_TEXT_TAKE_HATCHLING_INN_ZONE_103_POINT_7") },
    horde = {
        atlas.localizedField("GUIDE_793_TEXT_TAKE_HATCHLING_INN_ROYAL_EXCHANGE_OLD_ZONE"),
        atlas.localeText("enUS", "GUIDE_793_TEXT_TAKE_HATCHLING_INN_ROYAL_EXCHANGE_OLD_ZONE"),
    },
    objectives = {
        [3] = { atlas.localizedField("GUIDE_793_TEXT_DEFEAT_3_ERUDITE_MANAFIENDS_ZONE_630"), atlas.localeText("enUS", "GUIDE_793_TEXT_DEFEAT_3_ERUDITE_MANAFIENDS_ZONE_630") },
        [7] = { atlas.localizedField("GUIDE_793_TEXT_DEFEAT_3_FLEDGLING_KINGFEATHERS_ZONE_630"), atlas.localeText("enUS", "GUIDE_793_TEXT_DEFEAT_3_FLEDGLING_KINGFEATHERS_ZONE_630") },
        [10] = { atlas.localizedField("GUIDE_793_TEXT_DEFEAT_3_JUVENILE_SCUTTLEBACKS_ZONE_630_HATCHLING"),
            atlas.localeText("enUS", "GUIDE_793_TEXT_DEFEAT_3_JUVENILE_SCUTTLEBACKS_ZONE_630_HATCHLING") },
        [11] = { atlas.localizedField("GUIDE_793_TEXT_ENTER_EYE_AZSHARA_DUNGEON_ZONE_630_POINT"),
            atlas.localeText("enUS", "GUIDE_793_TEXT_ENTER_EYE_AZSHARA_DUNGEON_ZONE_630_POINT") },
        [12] = { atlas.localizedField("GUIDE_793_TEXT_DEFEAT_3_FELSPIDERS_ZONE_630_HATCHLING_2"),
            atlas.localeText("enUS", "GUIDE_793_TEXT_DEFEAT_3_FELSPIDERS_ZONE_630_HATCHLING_2") },
        [13] = { atlas.localizedField("GUIDE_793_TEXT_TAKE_UNDERGROUND_PASSAGE_NIGHTHOLD_ZONE_680_POINT"),
            atlas.localeText("enUS", "GUIDE_793_TEXT_TAKE_UNDERGROUND_PASSAGE_NIGHTHOLD_ZONE_680_POINT") },
        [14] = { atlas.localizedField("GUIDE_793_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON"),
            atlas.localeText("enUS", "GUIDE_793_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON") },
    },
})

addFalcosaurGuide(794, {
    zone = atlas.localizedField("GUIDE_FALCOSAUR_ZONE_634"),
    worldQuest = 44893,
    hatchling = { id = 115785, speciesID = 1975 },
    food = 128763,
    gift = 142499,
    mount = 137579,
    finish = { atlas.localizedField("GUIDE_FALCOSAUR_GULL_ROCK_ZONE_634"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_GULL_ROCK_ZONE_634") },
    points = {
        fialla,
        point(634, .790, .760, 115671, npcNames[115671][1], npcNames[115671][2]),
        point(634, .7979, .6959, 115742, npcNames[115742][1], npcNames[115742][2]),
        point(627, .4402, .4647, 96484, npcNames[96484][1], npcNames[96484][2]),
        point(634, .7978, .6963, 116140, npcNames[116140][1], npcNames[116140][2]),
        point(87, .186, .514, nil, atlas.localizedField("GUIDE_FALCOSAUR_STONEFIRE_TAVERN"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_STONEFIRE_TAVERN")),
        point(88, .458, .644, nil, atlas.localizedField("GUIDE_FALCOSAUR_THUNDER_BLUFF_INN"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_THUNDER_BLUFF_INN")),
        point(634, .704, .694, nil, atlas.localizedField("GUIDE_FALCOSAUR_HALLS_VALOR_ENTRANCE"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_HALLS_VALOR_ENTRANCE")),
        nighthold,
    },
    approach = { atlas.localizedField("GUIDE_794_TEXT_DROP_ONTO_LEDGE_ABOVE_REACH_HATCHLING_INJURED"),
        atlas.localeText("enUS", "GUIDE_794_TEXT_DROP_ONTO_LEDGE_ABOVE_REACH_HATCHLING_INJURED") },
    alliance = { atlas.localizedField("GUIDE_794_TEXT_TAKE_HATCHLING_STONEFIRE_TAVERN_ZONE_87_POINT"),
        atlas.localeText("enUS", "GUIDE_794_TEXT_TAKE_HATCHLING_STONEFIRE_TAVERN_ZONE_87_POINT") },
    horde = { atlas.localizedField("GUIDE_794_TEXT_TAKE_HATCHLING_INN_ZONE_88_POINT_7"), atlas.localeText("enUS", "GUIDE_794_TEXT_TAKE_HATCHLING_INN_ZONE_88_POINT_7") },
    objectives = {
        [3] = { atlas.localizedField("GUIDE_794_TEXT_DEFEAT_3_ROSE_TAIPANS_ZONE_634"), atlas.localeText("enUS", "GUIDE_794_TEXT_DEFEAT_3_ROSE_TAIPANS_ZONE_634") },
        [7] = { atlas.localizedField("GUIDE_794_TEXT_DEFEAT_3_TINY_APPARITIONS_ZONE_634"), atlas.localeText("enUS", "GUIDE_794_TEXT_DEFEAT_3_TINY_APPARITIONS_ZONE_634") },
        [10] = { atlas.localizedField("GUIDE_794_TEXT_DEFEAT_3_GOLDEN_EAGLETS_ZONE_634_HATCHLING"),
            atlas.localeText("enUS", "GUIDE_794_TEXT_DEFEAT_3_GOLDEN_EAGLETS_ZONE_634_HATCHLING") },
        [11] = { atlas.localizedField("GUIDE_794_TEXT_ENTER_HALLS_VALOR_ZONE_634_POINT_8"),
            atlas.localeText("enUS", "GUIDE_794_TEXT_ENTER_HALLS_VALOR_ZONE_634_POINT_8") },
        [12] = { atlas.localizedField("GUIDE_794_TEXT_DEFEAT_3_STORMSTRUCK_BEAVERS_ZONE_634_HATCHLING"),
            atlas.localeText("enUS", "GUIDE_794_TEXT_DEFEAT_3_STORMSTRUCK_BEAVERS_ZONE_634_HATCHLING") },
        [13] = { atlas.localizedField("GUIDE_794_TEXT_TAKE_UNDERGROUND_PASSAGE_NIGHTHOLD_ZONE_680_POINT"),
            atlas.localeText("enUS", "GUIDE_794_TEXT_TAKE_UNDERGROUND_PASSAGE_NIGHTHOLD_ZONE_680_POINT") },
        [14] = { atlas.localizedField("GUIDE_794_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON"),
            atlas.localeText("enUS", "GUIDE_794_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON") },
    },
})

addFalcosaurGuide(795, {
    zone = atlas.localizedField("GUIDE_FALCOSAUR_ZONE_650"),
    worldQuest = 44892,
    hatchling = { id = 115784, speciesID = 1974 },
    food = 128839,
    gift = 142501,
    mount = 137578,
    finish = { atlas.localizedField("GUIDE_FALCOSAUR_MISTY_COAST_ZONE_650"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_MISTY_COAST_ZONE_650") },
    points = {
        point(650, .298, .400, 108504, npcNames[108504][1], npcNames[108504][2]),
        point(650, .3513, .2193, 115673, npcNames[115673][1], npcNames[115673][2]),
        point(650, .3247, .2823, 115737, npcNames[115737][1], npcNames[115737][2]),
        point(627, .524, .689, 96999, npcNames[96999][1], npcNames[96999][2]),
        point(650, .3247, .2823, 116131, npcNames[116131][1], npcNames[116131][2]),
        point(84, .606, .750, nil, atlas.localizedField("GUIDE_FALCOSAUR_GILDED_ROSE"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_GILDED_ROSE")),
        point(85, .536, .788, nil, atlas.localizedField("GUIDE_FALCOSAUR_BROKEN_TUSK"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_BROKEN_TUSK")),
        point(650, .495, .685, nil, atlas.localizedField("GUIDE_FALCOSAUR_NELTHARIONS_LAIR_ENTRANCE"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_NELTHARIONS_LAIR_ENTRANCE")),
        nightmare,
    },
    approach = { atlas.localizedField("GUIDE_795_TEXT_ORPHAN_WAITS_ROCKY_LEDGE_SOUTH_NESTS"),
        atlas.localeText("enUS", "GUIDE_795_TEXT_ORPHAN_WAITS_ROCKY_LEDGE_SOUTH_NESTS") },
    alliance = { atlas.localizedField("GUIDE_795_TEXT_TAKE_HATCHLING_GILDED_ROSE_ZONE_84_POINT"),
        atlas.localeText("enUS", "GUIDE_795_TEXT_TAKE_HATCHLING_GILDED_ROSE_ZONE_84_POINT") },
    horde = { atlas.localizedField("GUIDE_795_TEXT_TAKE_HATCHLING_BROKEN_TUSK_ZONE_85_POINT"),
        atlas.localeText("enUS", "GUIDE_795_TEXT_TAKE_HATCHLING_BROKEN_TUSK_ZONE_85_POINT") },
    objectives = {
        [3] = { atlas.localizedField("GUIDE_795_TEXT_DEFEAT_3_NORTHERN_HAWK_OWLS_ZONE_650"), atlas.localeText("enUS", "GUIDE_795_TEXT_DEFEAT_3_NORTHERN_HAWK_OWLS_ZONE_650") },
        [7] = { atlas.localizedField("GUIDE_795_TEXT_DEFEAT_3_SPIKETAIL_BEAVERS_ZONE_650"), atlas.localeText("enUS", "GUIDE_795_TEXT_DEFEAT_3_SPIKETAIL_BEAVERS_ZONE_650") },
        [10] = { atlas.localizedField("GUIDE_795_TEXT_DEFEAT_3_MUDSHELL_CONCHES_ZONE_650_HATCHLING"),
            atlas.localeText("enUS", "GUIDE_795_TEXT_DEFEAT_3_MUDSHELL_CONCHES_ZONE_650_HATCHLING") },
        [11] = { atlas.localizedField("GUIDE_795_TEXT_ENTER_ZONE_731_ZONE_650_POINT_8"),
            atlas.localeText("enUS", "GUIDE_795_TEXT_ENTER_ZONE_731_ZONE_650_POINT_8") },
        [12] = { atlas.localizedField("GUIDE_795_TEXT_DEFEAT_3_CORALBACK_FIDDLERS_ZONE_650_HATCHLING"),
            atlas.localeText("enUS", "GUIDE_795_TEXT_DEFEAT_3_CORALBACK_FIDDLERS_ZONE_650_HATCHLING") },
        [13] = { atlas.localizedField("GUIDE_795_TEXT_ENTER_EMERALD_NIGHTMARE_ROOTS_WORLD_TREE_ZONE"),
            atlas.localeText("enUS", "GUIDE_795_TEXT_ENTER_EMERALD_NIGHTMARE_ROOTS_WORLD_TREE_ZONE") },
        [14] = { atlas.localizedField("GUIDE_795_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON"),
            atlas.localeText("enUS", "GUIDE_795_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON") },
    },
})

addFalcosaurGuide(796, {
    zone = atlas.localizedField("GUIDE_FALCOSAUR_ZONE_641"),
    worldQuest = 44895,
    hatchling = { id = 115786, speciesID = 1976 },
    food = 128837,
    gift = 142500,
    mount = 137580,
    finish = { atlas.localizedField("GUIDE_FALCOSAUR_VERDANT_CLIFFS_ZONE_641"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_VERDANT_CLIFFS_ZONE_641") },
    points = {
        fialla,
        point(641, .4801, .0975, 115672, npcNames[115672][1], npcNames[115672][2]),
        point(641, .4707, .1051, 115740, npcNames[115740][1], npcNames[115740][2]),
        point(627, .486, .382, 112007, npcNames[112007][1], npcNames[112007][2]),
        point(641, .471, .105, 116141, npcNames[116141][1], npcNames[116141][2]),
        darnassusPhase,
        undercityPhase,
        point(89, .624, .328, nil, atlas.localizedField("GUIDE_FALCOSAUR_DARNASSUS_INN"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_DARNASSUS_INN")),
        point(90, .678, .386, nil, atlas.localizedField("GUIDE_FALCOSAUR_UNDERCITY_INN"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_UNDERCITY_INN")),
        point(641, .590, .313, nil, atlas.localizedField("GUIDE_FALCOSAUR_DARKHEART_THICKET_ENTRANCE"), atlas.localeText("enUS", "GUIDE_FALCOSAUR_DARKHEART_THICKET_ENTRANCE")),
        nightmare,
    },
    alliance = {
        atlas.localizedField("GUIDE_796_TEXT_TAKE_HATCHLING_INN_ZONE_89_POINT_8"),
        atlas.localeText("enUS", "GUIDE_796_TEXT_TAKE_HATCHLING_INN_ZONE_89_POINT_8"),
    },
    horde = {
        atlas.localizedField("GUIDE_796_TEXT_TAKE_HATCHLING_INN_ZONE_90_POINT_9"),
        atlas.localeText("enUS", "GUIDE_796_TEXT_TAKE_HATCHLING_INN_ZONE_90_POINT_9"),
    },
    objectives = {
        [3] = { atlas.localizedField("GUIDE_796_TEXT_DEFEAT_3_SPRING_STRIDERS_ZONE_641"), atlas.localeText("enUS", "GUIDE_796_TEXT_DEFEAT_3_SPRING_STRIDERS_ZONE_641") },
        [7] = { atlas.localizedField("GUIDE_796_TEXT_DEFEAT_3_TERROR_LARVAE_ZONE_641"), atlas.localeText("enUS", "GUIDE_796_TEXT_DEFEAT_3_TERROR_LARVAE_ZONE_641") },
        [10] = { atlas.localizedField("GUIDE_796_TEXT_DEFEAT_3_AUBURN_RINGTAILS_ZONE_641_HATCHLING"),
            atlas.localeText("enUS", "GUIDE_796_TEXT_DEFEAT_3_AUBURN_RINGTAILS_ZONE_641_HATCHLING") },
        [11] = { atlas.localizedField("GUIDE_796_TEXT_ENTER_ZONE_733_ZONE_641_POINT_10"),
            atlas.localeText("enUS", "GUIDE_796_TEXT_ENTER_ZONE_733_ZONE_641_POINT_10") },
        [12] = { atlas.localizedField("GUIDE_796_TEXT_DEFEAT_3_VALE_FLITTERS_ZONE_641_HATCHLING"),
            atlas.localeText("enUS", "GUIDE_796_TEXT_DEFEAT_3_VALE_FLITTERS_ZONE_641_HATCHLING") },
        [13] = { atlas.localizedField("GUIDE_796_TEXT_ENTER_EMERALD_NIGHTMARE_ROOTS_WORLD_TREE_ZONE"),
            atlas.localeText("enUS", "GUIDE_796_TEXT_ENTER_EMERALD_NIGHTMARE_ROOTS_WORLD_TREE_ZONE") },
        [14] = { atlas.localizedField("GUIDE_796_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON"),
            atlas.localeText("enUS", "GUIDE_796_TEXT_WIN_3_PET_BATTLE_WORLD_QUESTS_SUMMON") },
    },
})
