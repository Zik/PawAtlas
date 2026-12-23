local _, atlas = ...
local npcNames = atlas.referenceNames.npc

local function guidePoint(map, x, y, name, englishName, npc, place, englishPlace)
    local zone = atlas.sourceUiMaps[map]
    return { map = map, x = x, y = y, boss = name, englishBoss = englishName,
        place = place or zone[1], englishPlace = englishPlace or zone[2], npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName }
end

local factoryPoints = {
    guidePoint(1698, .524, .384, npcNames[161909][1], npcNames[161909][2], 161909),
    guidePoint(1698, .480, .502, npcNames[162222][1], npcNames[162222][2], 162222),
    guidePoint(1536, .550, .688, npcNames[167042][1], npcNames[167042][2], 167042),
    guidePoint(1536, .551, .688, npcNames[167150][1], npcNames[167150][2], 167150),
}

local constructPoints = {
    factoryPoints[1], factoryPoints[2], factoryPoints[3], factoryPoints[4],
    guidePoint(1536, .701, .408, npcNames[175510][1], npcNames[175510][2], 175510),
    guidePoint(1536, .245, .315, atlas.localizedField("GUIDE_COVENANT_ETHERIC_VAULT_ENTRANCE"), atlas.localeText("enUS", "GUIDE_COVENANT_ETHERIC_VAULT_ENTRANCE")),
    guidePoint(1536, .535, .693, npcNames[161668][1], npcNames[161668][2], 161668),
}

-- https://www.wowhead.com/quest=60041
-- https://warcraft.wiki.gg/wiki/Abominable_Stitching
local unlockFactory = { key = "Open the Abomination Factory", title = atlas.localizedField("GUIDE_TITLE_OPEN_ABOMINATION_FACTORY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_ABOMINATION_FACTORY"),
    progressQuest = { id = 60041, point = 4 },
    text = atlas.localizedField("GUIDE_COVENANT_OPEN_ABOMINATION_FACTORY_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_COVENANT_OPEN_ABOMINATION_FACTORY_TEXT") }

-- https://www.wowhead.com/spell=338052/bonesewn-fleshroc
-- https://www.wowhead.com/guide/necrolord-covenant-abominable-stitching
atlas.mountGuides[1409] = { spell = 336041, points = factoryPoints, sections = {
    unlockFactory,
    { key = "Upgrade the factory to rank 5", title = atlas.localizedField("GUIDE_TITLE_UPGRADE_FACTORY_RANK_5"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UPGRADE_FACTORY_RANK_5"), completionGarrisonTalent = 1100,
        text = atlas.localizedField("GUIDE_1409_UPGRADE_FACTORY_RANK_5_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1409_UPGRADE_FACTORY_RANK_5_TEXT") },
    { key = "Gather the reagents", title = atlas.localizedField("GUIDE_TITLE_GATHER_REAGENTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_REAGENTS"),
        text = atlas.localizedField("GUIDE_1409_GATHER_REAGENTS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1409_GATHER_REAGENTS_TEXT") },
    { key = "Craft the Bonesewn Fleshroc", title = atlas.localizedField("GUIDE_TITLE_CRAFT_BONESEWN_FLESHROC"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CRAFT_BONESEWN_FLESHROC"), completionMount = 1409,
        text = atlas.localizedField("GUIDE_1409_CRAFT_BONESEWN_FLESHROC_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1409_CRAFT_BONESEWN_FLESHROC_TEXT") },
} }

-- https://www.wowhead.com/achievement=14751/the-gangs-all-here
local stitchConstructs = { key = "Stitch every construct", title = atlas.localizedField("GUIDE_TITLE_STITCH_EVERY_CONSTRUCT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_STITCH_EVERY_CONSTRUCT"), completionAchievement = 14751,
    text = atlas.localizedField("GUIDE_COVENANT_STITCH_EVERY_CONSTRUCT_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_COVENANT_STITCH_EVERY_CONSTRUCT_TEXT") }

-- Hidden construct flags 58411 / 58413 require the hide and oil, respectively.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/06%20-%20Expansion%20Features/09%20-%20Shadowlands/01%20Covenants/Covenant%20-%20Necrolord/Sanctum%20Upgrades/Abomination%20Factory.lua
-- https://www.wowhead.com/quest=59615/every-dog-has-its-day
-- https://www.wowhead.com/quest=59747/a-lost-soul
-- https://www.wowhead.com/item=183519/necromantic-oil
local specialConstructs = { key = "Unlock the special recipes", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_SPECIAL_RECIPES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_SPECIAL_RECIPES"), completionAll = { 59615, 60264, 58411, 58413 },
    text = atlas.localizedField("GUIDE_COVENANT_UNLOCK_SPECIAL_RECIPES_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_COVENANT_UNLOCK_SPECIAL_RECIPES_TEXT") }

-- https://www.wowhead.com/quest=61637/unity
local unity = { key = "Complete Unity", title = atlas.localizedField("GUIDE_TITLE_COMPLETE_UNITY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPLETE_UNITY"),
    progressQuest = { id = 61637, point = 4 },
    text = atlas.localizedField("GUIDE_COVENANT_COMPLETE_UNITY_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_COVENANT_COMPLETE_UNITY_TEXT") }

atlas.mountGuides[1367] = { spell = 332460, points = constructPoints, sections = {
    unlockFactory, stitchConstructs, specialConstructs, unity,
    { key = "Earn the Chosen Tauralus", title = atlas.localizedField("GUIDE_TITLE_EARN_CHOSEN_TAURALUS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EARN_CHOSEN_TAURALUS"), completionAchievement = 14751,
        text = atlas.localizedField("GUIDE_1367_EARN_CHOSEN_TAURALUS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1367_EARN_CHOSEN_TAURALUS_TEXT") },
} }

-- https://www.wowhead.com/achievement=14752/things-to-do-when-youre-dead
-- https://www.wowhead.com/achievement=14684/abominable-lives
-- https://www.wowhead.com/achievement=14748/wardrobe-makeover
-- https://www.wowhead.com/achievement=14753/its-a-wrap
atlas.mountGuides[1371] = { spell = 332467, points = constructPoints, sections = {
    unlockFactory, stitchConstructs, specialConstructs, unity,
    { key = "Finish the constructs' weekly quests", title = atlas.localizedField("GUIDE_TITLE_FINISH_CONSTRUCTS_WEEKLY_QUESTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FINISH_CONSTRUCTS_WEEKLY_QUESTS"), completionAchievement = 14684,
        text = atlas.localizedField("GUIDE_1371_FINISH_CONSTRUCTS_WEEKLY_QUESTS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1371_FINISH_CONSTRUCTS_WEEKLY_QUESTS_TEXT") },
    { key = "Craft 25 different accessories", title = atlas.localizedField("GUIDE_TITLE_CRAFT_25_DIFFERENT_ACCESSORIES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CRAFT_25_DIFFERENT_ACCESSORIES"), completionAchievement = 14748,
        text = atlas.localizedField("GUIDE_1371_CRAFT_25_DIFFERENT_ACCESSORIES_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1371_CRAFT_25_DIFFERENT_ACCESSORIES_TEXT") },
    { key = "Turn in 100 wraps", title = atlas.localizedField("GUIDE_TITLE_TURN_100_WRAPS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TURN_100_WRAPS"), completionAchievement = 14753,
        text = atlas.localizedField("GUIDE_1371_TURN_100_WRAPS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1371_TURN_100_WRAPS_TEXT") },
    { key = "Earn the Armored Chosen Tauralus", title = atlas.localizedField("GUIDE_TITLE_EARN_ARMORED_CHOSEN_TAURALUS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EARN_ARMORED_CHOSEN_TAURALUS"), completionAchievement = 14752,
        text = atlas.localizedField("GUIDE_1371_EARN_ARMORED_CHOSEN_TAURALUS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1371_EARN_ARMORED_CHOSEN_TAURALUS_TEXT") },
} }

-- https://www.wowhead.com/guide/kyrian-covenant-path-of-ascension
-- https://www.wowhead.com/achievement=14863/death-foursworn
-- https://www.wowhead.com/achievement=14861/learning-from-the-masters
local function vendorPoint(covenant)
    local v = atlas.covenantVariantVendors[covenant]
    return guidePoint(v.map, v.x, v.y, v.name, v.englishName, v.npc, v.place, v.englishPlace)
end

local points = {
    guidePoint(1707, .426, .531, npcNames[167745][1], npcNames[167745][2], 167745),
    guidePoint(1707, .299, .388, npcNames[168430][1], npcNames[168430][2], 168430),
    guidePoint(1707, .282, .424, npcNames[168427][1], npcNames[168427][2], 168427),
    vendorPoint(1), vendorPoint(2), vendorPoint(4), factoryPoints[1], factoryPoints[3],
}

local path = { key = "Open the Path of Ascension", title = atlas.localizedField("GUIDE_TITLE_OPEN_PATH_ASCENSION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_PATH_ASCENSION"),
    progressQuest = { id = 60498, point = 3 },
    text = atlas.localizedField("GUIDE_COVENANT_OPEN_PATH_ASCENSION_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_COVENANT_OPEN_PATH_ASCENSION_TEXT") }

local function buyKyrian(mountID)
    return { completionMount = mountID, key = "Buy the mount in Elysian Hold", title = atlas.localizedField("GUIDE_TITLE_BUY_MOUNT_ELYSIAN_HOLD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_MOUNT_ELYSIAN_HOLD"),
        text = atlas.localizedField("GUIDE_COVENANT_BUY_MOUNT_ELYSIAN_HOLD_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_COVENANT_BUY_MOUNT_ELYSIAN_HOLD_TEXT") }
end

-- Path of Ascension tracks a permanent flag for each opponent and difficulty.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/06%20-%20Expansion%20Features/09%20-%20Shadowlands/01%20Covenants/Covenant%20-%20Kyrian/Sanctum%20Upgrades/Path%20of%20Ascension.lua
local function laterMemories(questID)
    return { completionStep = questID, key = "Unlock the next memories", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_NEXT_MEMORIES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_NEXT_MEMORIES"),
        text = atlas.localizedField("GUIDE_COVENANT_UNLOCK_NEXT_MEMORIES_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_COVENANT_UNLOCK_NEXT_MEMORIES_TEXT") }
end

atlas.mountGuides[1401] = { spell = 334408, points = points, sections = {
    path, laterMemories(61017),
    { key = "Destroy all four phylacteries", title = atlas.localizedField("GUIDE_TITLE_DESTROY_FOUR_PHYLACTERIES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DESTROY_FOUR_PHYLACTERIES"), completionAchievement = 14863,
        text = atlas.localizedField("GUIDE_1401_DESTROY_FOUR_PHYLACTERIES_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1401_DESTROY_FOUR_PHYLACTERIES_TEXT") },
    buyKyrian(1401),
} }

-- ATT maps the six Wisdom criteria to individual hidden quest flags.
local masters = { path, laterMemories(61015),
    { key = "Prepare all three soulbinds", title = atlas.localizedField("GUIDE_TITLE_PREPARE_THREE_SOULBINDS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PREPARE_THREE_SOULBINDS"),
        text = atlas.localizedField("GUIDE_COVENANT_PREPARE_THREE_SOULBINDS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_COVENANT_PREPARE_THREE_SOULBINDS_TEXT") },
}
-- Quest flags are in soulbind order, not numeric order for Athanos.
local bosses = {
    { key = "Kalisthene", atlas.localizedField("GUIDE_COVENANT_KALISTHENE"), atlas.localeText("enUS", "GUIDE_COVENANT_KALISTHENE"), { 63093, 63094, 63095 } },
    { key = "Athanos", atlas.localizedField("GUIDE_COVENANT_ATHANOS"), atlas.localeText("enUS", "GUIDE_COVENANT_ATHANOS"), { 63097, 63096, 63098 } },
}
local souls = {
    { key = "Pelagos", atlas.localizedField("GUIDE_COVENANT_PELAGOS"), atlas.localeText("enUS", "GUIDE_COVENANT_PELAGOS") },
    { key = "Kleia", atlas.localizedField("GUIDE_COVENANT_KLEIA"), atlas.localeText("enUS", "GUIDE_COVENANT_KLEIA") },
    { key = "Mikanikos", atlas.localizedField("GUIDE_SHARED_MIKANIKOS"), atlas.localeText("enUS", "GUIDE_SHARED_MIKANIKOS") },
}
for _, boss in ipairs(bosses) do
    for i, soul in ipairs(souls) do
        masters[#masters + 1] = {
            key = boss.key .. " · " .. soul.key,
            title = boss[1] .. " · " .. soul[1], englishTitle = boss[2] .. " · " .. soul[2],
            completionFlag = { id = boss[3][i] },
            text = atlas.localizedField("GUIDE_COVENANT_TEXT_ENTER_TRIAL_WISDOM_AGAINST_AFTER_WINNING_CHECK"):format(boss[1], soul[1]),
            englishText = atlas.localeText("enUS", "GUIDE_COVENANT_TEXT_ENTER_TRIAL_WISDOM_AGAINST_AFTER_WINNING_CHECK"):format(boss[2], soul[2]),
        }
    end
end
masters[#masters + 1] = buyKyrian(1402)
atlas.mountGuides[1402] = { spell = 334409, points = points, sections = masters }

-- https://www.wowhead.com/guide/venthyr-covenant-ember-court
-- https://www.wowhead.com/guide/night-fae-covenant-queens-conservatory
-- https://www.warcraftmounts.com/expansionfeatures.php
local trials = {
    [1376] = { key = "Let Corinth absorb two orbs", title = atlas.localizedField("GUIDE_TITLE_LET_CORINTH_ABSORB_TWO_ORBS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LET_CORINTH_ABSORB_TWO_ORBS"), completionAchievement = 14858,
        text = atlas.localizedField("GUIDE_1376_LET_CORINTH_ABSORB_TWO_ORBS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1376_LET_CORINTH_ABSORB_TWO_ORBS_TEXT") },
    [1392] = { key = "Win without soulbind equipment", title = atlas.localizedField("GUIDE_TITLE_WIN_WITHOUT_SOULBIND_EQUIPMENT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WIN_WITHOUT_SOULBIND_EQUIPMENT"), completionAchievement = 14860,
        text = atlas.localizedField("GUIDE_1392_WIN_WITHOUT_SOULBIND_EQUIPMENT_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1392_WIN_WITHOUT_SOULBIND_EQUIPMENT_TEXT") },
    [1408] = { key = "Get all three of Mortimer's effects", title = atlas.localizedField("GUIDE_TITLE_GET_THREE_MORTIMERS_EFFECTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_THREE_MORTIMERS_EFFECTS"), completionAchievement = 14853,
        text = atlas.localizedField("GUIDE_1408_GET_THREE_MORTIMERS_EFFECTS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1408_GET_THREE_MORTIMERS_EFFECTS_TEXT") },
    [1413] = { key = "Defeat Azaruux", title = atlas.localizedField("GUIDE_TITLE_DEFEAT_AZARUUX"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEAT_AZARUUX"), completionStep = 61024,
        text = atlas.localizedField("GUIDE_1413_DEFEAT_AZARUUX_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1413_DEFEAT_AZARUUX_TEXT") },
}

local guests = {
    [1392] = { atlas.localizedField("GUIDE_COVENANT_HUNT_CAPTAIN_KORAYN"), atlas.localizedField("GUIDE_COVENANT_LADY_MOONBERRY"), atlas.localeText("enUS", "GUIDE_COVENANT_HUNT_CAPTAIN_KORAYN"), atlas.localeText("enUS", "GUIDE_COVENANT_LADY_MOONBERRY") },
    [1408] = { atlas.localizedField("GUIDE_COVENANT_ALEXANDROS_MOGRAINE"), atlas.localizedField("GUIDE_COVENANT_BARONESS_VASHJ"), atlas.localeText("enUS", "GUIDE_COVENANT_ALEXANDROS_MOGRAINE"), atlas.localeText("enUS", "GUIDE_COVENANT_BARONESS_VASHJ") },
    [1413] = { atlas.localizedField("GUIDE_COVENANT_POLEMARCH_ADRESTES"), atlas.localizedField("GUIDE_SHARED_MIKANIKOS"), atlas.localeText("enUS", "GUIDE_COVENANT_POLEMARCH_ADRESTES"), atlas.localeText("enUS", "GUIDE_SHARED_MIKANIKOS") },
}
local function court(guest)
    if not guest then
        return {
            { key = "Reach Exalted with the Ember Court", title = atlas.localizedField("GUIDE_TITLE_REACH_EXALTED_EMBER_COURT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_EXALTED_EMBER_COURT"), completionStanding = { factionID = 2445, rank = 8 },
                text = atlas.localizedField("GUIDE_COVENANT_REACH_EXALTED_EMBER_COURT_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_COVENANT_REACH_EXALTED_EMBER_COURT_TEXT") },
            { key = "Buy the dredwing", title = atlas.localizedField("GUIDE_TITLE_BUY_DREDWING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_DREDWING"),
                text = atlas.localizedField("GUIDE_COVENANT_BUY_DREDWING_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_COVENANT_BUY_DREDWING_TEXT") },
        }
    end
    return {
        { key = "Choose your Ember Court guests", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_EMBER_COURT_GUESTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_EMBER_COURT_GUESTS"),
            text = atlas.localizedField("GUIDE_COVENANT_CHOOSE_EMBER_COURT_GUESTS_TEXT", { guest[1], guest[2] }, { guest[3], guest[4] }),
            englishText = atlas.localeText("enUS", "GUIDE_COVENANT_CHOOSE_EMBER_COURT_GUESTS_TEXT"):format(guest[3], guest[4]) },
        { key = "Open the Extravagant Tribute", title = atlas.localizedField("GUIDE_TITLE_OPEN_EXTRAVAGANT_TRIBUTE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OPEN_EXTRAVAGANT_TRIBUTE"),
            text = atlas.localizedField("GUIDE_COVENANT_OPEN_EXTRAVAGANT_TRIBUTE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_COVENANT_OPEN_EXTRAVAGANT_TRIBUTE_TEXT") },
    }
end

local function garden(entry)
    return {
        { key = "Prepare four catalysts", title = atlas.localizedField("GUIDE_TITLE_PREPARE_FOUR_CATALYSTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PREPARE_FOUR_CATALYSTS"),
            text = atlas.localizedField("GUIDE_COVENANT_PREPARE_FOUR_CATALYSTS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_COVENANT_PREPARE_FOUR_CATALYSTS_TEXT") },
        { key = "Plant the spirit and collect the cache", title = atlas.localizedField("GUIDE_TITLE_PLANT_SPIRIT_COLLECT_CACHE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PLANT_SPIRIT_COLLECT_CACHE"),
            text = atlas.localizedField("GUIDE_COVENANT_PLANT_SPIRIT_COLLECT_CACHE_TEXT"):format(entry.spirit),
            englishText = atlas.localeText("enUS", "GUIDE_COVENANT_PLANT_SPIRIT_COLLECT_CACHE_TEXT"):format(entry.spirit) },
    }
end

local stitchmasters = {
    { key = "Unlock the Stitchmasters' quests", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_STITCHMASTERS_QUESTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_STITCHMASTERS_QUESTS"), completionStep = 60041,
        text = atlas.localizedField("GUIDE_COVENANT_UNLOCK_STITCHMASTERS_QUESTS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_COVENANT_UNLOCK_STITCHMASTERS_QUESTS_TEXT") },
    { key = "Reach Exalted and buy the mount", title = atlas.localizedField("GUIDE_TITLE_REACH_EXALTED_BUY_MOUNT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_EXALTED_BUY_MOUNT"),
        text = atlas.localizedField("GUIDE_COVENANT_REACH_EXALTED_BUY_MOUNT_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_COVENANT_REACH_EXALTED_BUY_MOUNT_TEXT") },
}

-- Keep one stable section list for automatic and manual marks. The open
-- scroll and its data prefetch use only the selected covenant's sections.
for id, trial in pairs(trials) do
    local entry = atlas.covenantVariantSources[id]
    local kyrian = { path }
    if id == 1408 then kyrian[#kyrian + 1] = laterMemories(61364) end
    if id == 1413 then kyrian[#kyrian + 1] = laterMemories(61373) end
    kyrian[#kyrian + 1] = trial
    if entry.achievement then kyrian[#kyrian + 1] = buyKyrian() end
    local guide = { spell = entry.spell, points = points, sections = {}, byCovenant = {} }
    for covenant, sections in ipairs({ kyrian, court(guests[id]), garden(entry), stitchmasters }) do
        guide.byCovenant[covenant] = { spell = entry.spell, covenant = covenant, points = points, sections = sections }
        for _, section in ipairs(sections) do guide.sections[#guide.sections + 1] = section end
    end
    atlas.mountGuides[id] = guide
end
