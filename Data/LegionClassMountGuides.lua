local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://worldofwarcraft.blizzard.com/en-us/news/23731242/updated-november-1-915-content-update-notes
-- https://github.com/ATTWoWAddon/AllTheThings/tree/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2
-- https://github.com/Breeni/BtWQuestsLegion/tree/bb61bb1a2248e59d150fd7249f48ff7ff5985cb7
local maiev = { map = 646, x = .444, y = .634, npc = 116576, name = npcNames[116576][1], englishName = npcNames[116576][2] }

-- https://www.wowhead.com/guide/obtaining-legion-class-mounts-4944
-- https://www.warcraftmounts.com/legion72.php
local function specializationColors(text, englishText)
    return atlas.localizedField("GUIDE_LEGION_CLASS_COLOR_CHANGES_ACTIVE_SPECIALIZATION"):format(text),
        atlas.localeText("enUS", "GUIDE_LEGION_CLASS_COLOR_CHANGES_ACTIVE_SPECIALIZATION"):format(englishText)
end

local function addLegionMountGuide(mountID, quests, walkthrough, englishWalkthrough, colors, englishColors)
    local points, progress, route, englishRoute = {}, {}, {}, {}
    local function addPoint(row)
        if not row.map then return end
        for i, point in ipairs(points) do
            if point.map == row.map and point.x == row.x and point.y == row.y and point.npc == row.npc then return i end
        end
        local zone = atlas.sourceUiMaps[row.map]
        points[#points + 1] = { map = row.map, x = row.x, y = row.y, npc = row.npc, approximate = row.approximate,
            phasedNpcName = row.phasedNpcName,
            boss = row.name, englishBoss = row.englishName, questID = not row.name and row[1] or nil,
            npcName = row.name, englishNpcName = row.englishName, place = zone and zone[1], englishPlace = zone and zone[2] }
        return #points
    end
    for _, row in ipairs(quests.extraPoints or {}) do addPoint(row) end
    local maievLink = ("{npc:%d}"):format(addPoint(maiev))
    for _, row in ipairs(quests) do
        local id = row[1]
        local point = addPoint(row)
        progress[#progress + 1] = { progressQuest = { id = id, point = point } }
        -- Old Remix quest IDs still count for characters who used that path.
        if not row.alternative then
            local marker = point and (row.npc and " · {npc:%d}" or " · {point:%d}"):format(point) or ""
            local label = row.faction and ("{side:%s} "):format(row.faction) or ""
            local line = label .. ("{quest:%d}"):format(id) .. marker
            route[#route + 1] = line .. (row.pickup and " · " .. row.pickup or "")
            englishRoute[#englishRoute + 1] = line .. (row.englishPickup and " · " .. row.englishPickup or "")
        end
    end
    local rewardQuests = atlas.questMountRewards[mountID].quests
    local sections = {
        { key = "Getting started", title = atlas.localizedField("GUIDE_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GETTING_STARTED"), completionStep = quests[1][1],
            text = atlas.localizedField("GUIDE_LEGION_CLASS_GETTING_STARTED_TEXT", maievLink),
            englishText = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_GETTING_STARTED_TEXT"):format(maievLink) },
        { key = "Where to pick up the quests", title = atlas.localizedField("GUIDE_TITLE_WHERE_PICK_QUESTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WHERE_PICK_QUESTS"), completionStep = rewardQuests,
            text = table.concat(route, "\n"), englishText = table.concat(englishRoute, "\n") },
        { key = "Completing the challenge", title = atlas.localizedField("GUIDE_TITLE_COMPLETING_CHALLENGE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COMPLETING_CHALLENGE"), completionStep = rewardQuests,
            text = walkthrough, englishText = englishWalkthrough },
        { key = "Mount colors", title = atlas.localizedField("GUIDE_TITLE_MOUNT_COLORS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_MOUNT_COLORS"),
            text = colors or atlas.localizedField("GUIDE_LEGION_CLASS_MOUNT_COLORS_TEXT"),
            englishText = englishColors or atlas.localeText("enUS", "GUIDE_LEGION_CLASS_MOUNT_COLORS_TEXT") },
    }
    atlas.mountGuides[mountID] = { spell = atlas.questMountRewards[mountID].spell, points = points,
        sections = sections, progressSections = progress }
end

-- Quest order: BtWQuests: Legion (bb61bb1). Questgiver IDs, positions and Remix variant: ATT (bab4c3d).

addLegionMountGuide(860, {
    { 45844, map = 646, x = .452, y = .618, npc = 117770, name = npcNames[117770][1], englishName = npcNames[117770][2] },
    { 45845, map = 735, x = .563, y = .380, npc = 108247, name = npcNames[108247][1], englishName = npcNames[108247][2] },
    { 45846, map = 735, x = .563, y = .380, npc = 108247, name = npcNames[108247][1], englishName = npcNames[108247][2] },
    { 45847, map = 735, x = .563, y = .380, npc = 108247, name = npcNames[108247][1], englishName = npcNames[108247][2] },
    { 45354, map = 735, x = .563, y = .380, npc = 108247, name = npcNames[108247][1], englishName = npcNames[108247][2] },
    extraPoints = {
        { map = 25, x = .308, y = .308, npc = 125016, name = npcNames[125016][1], englishName = npcNames[125016][2] },
        { map = 627, x = .285, y = .483, npc = 90417, name = npcNames[90417][1], englishName = npcNames[90417][2] },
        { map = 42, x = .484, y = .788, npc = 125018, name = npcNames[125018][1], englishName = npcNames[125018][2] },
        { map = 627, x = .558, y = .478, npc = 96786, name = npcNames[96786][1], englishName = npcNames[96786][2] },
        { map = 25, x = .450, y = .270, npc = 121200, name = npcNames[121200][1], englishName = npcNames[121200][2], approximate = true },
    },
}, atlas.localizedField("GUIDE_860_TEXT_NPC_8_POINT_8_OFFERS_THREE_DISC"),
    atlas.localeText("enUS", "GUIDE_860_TEXT_NPC_8_POINT_8_OFFERS_THREE_DISC"),
    specializationColors(atlas.localizedField("GUIDE_LEGION_CLASS_ARCANE_PURPLE_FIRE_ORANGE_FROST_BLUE"),
        atlas.localeText("enUS", "GUIDE_LEGION_CLASS_ARCANE_PURPLE_FIRE_ORANGE_FROST_BLUE")))

addLegionMountGuide(861, {
    { 45788, map = 646, x = .444, y = .637, npc = 118536, name = npcNames[118536][1], englishName = npcNames[118536][2] },
    { 45789, map = 702, x = .480, y = .219, npc = 102709, name = npcNames[102709][1], englishName = npcNames[102709][2] },
    extraPoints = {
        { map = 646, x = .444, y = .637, npc = 118537, name = npcNames[118537][1], englishName = npcNames[118537][2] },
        { map = 630, x = .4426, y = .5123, npc = 117694, name = npcNames[117694][1], englishName = npcNames[117694][2] },
        { map = 702, x = .4971, y = .2057, npc = 102709, name = npcNames[102709][1], englishName = npcNames[102709][2] },
    },
}, atlas.localizedField("GUIDE_861_TEXT_NPC_1_POINT_1_ALSO_GIVE_FIRST"),
    atlas.localeText("enUS", "GUIDE_861_TEXT_NPC_1_POINT_1_ALSO_GIVE_FIRST"),
    specializationColors(atlas.localizedField("GUIDE_LEGION_CLASS_DISCIPLINE_SILVER_HOLY_GOLD_SHADOW_PURPLE"),
        atlas.localeText("enUS", "GUIDE_LEGION_CLASS_DISCIPLINE_SILVER_HOLY_GOLD_SHADOW_PURPLE")))

-- https://www.wowhead.com/guide/getting-to-each-class-order-hall
-- https://www.wowhead.com/npc=112318/flamesmith-lanying
-- https://www.wowhead.com/quest=46792/gathering-of-the-storms
addLegionMountGuide(888, {
    { 46791, map = 646, x = .446, y = .616, npc = 117888, name = npcNames[117888][1], englishName = npcNames[117888][2] },
    { 46792, map = 726, x = .284, y = .450, npc = 106521, name = npcNames[106521][1], englishName = npcNames[106521][2] },
    extraPoints = {
        { map = 627, x = .6721, y = .480, name = atlas.localizedField("GUIDE_LEGION_CLASS_PORTAL_MAELSTROM"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_PORTAL_MAELSTROM") },
    },
}, atlas.localizedField("GUIDE_888_TEXT_PICK_QUEST_ZONE_646_KRASUS_LANDING_ZONE"),
    atlas.localeText("enUS", "GUIDE_888_TEXT_PICK_QUEST_ZONE_646_KRASUS_LANDING_ZONE"),
    specializationColors(atlas.localizedField("GUIDE_888_TEXT_ELEMENTAL_FIERY_RED_FIRE_ENHANCEMENT_WHITE_AIR"),
        atlas.localeText("enUS", "GUIDE_888_TEXT_ELEMENTAL_FIERY_RED_FIRE_ENHANCEMENT_WHITE_AIR")))

addLegionMountGuide(898, {
    { 46237, map = 646, x = .439, y = .632, npc = 117622, name = npcNames[117622][1], englishName = npcNames[117622][2] },
    { 46238, map = 717, x = .353, y = .385, npc = 119166, name = npcNames[119166][1], englishName = npcNames[119166][2] },
    { 94850, alternative = true, map = 717, x = .353, y = .385,
        npc = 119166, name = npcNames[119166][1], englishName = npcNames[119166][2] },
    { 46239, map = 717, x = .353, y = .385, npc = 119166, name = npcNames[119166][1], englishName = npcNames[119166][2] },
    { 46240, map = 717, x = .353, y = .385, npc = 119166, name = npcNames[119166][1], englishName = npcNames[119166][2] },
    { 46241, map = 717, x = .353, y = .385, npc = 119166, name = npcNames[119166][1], englishName = npcNames[119166][2] },
    { 46242,
        pickup = atlas.localizedField("GUIDE_898_TEXT_APPEARS_AUTOMATICALLY_AFTER_INTERROGATION_ZONE_646"),
        englishPickup = atlas.localeText("enUS", "GUIDE_898_TEXT_APPEARS_AUTOMATICALLY_AFTER_INTERROGATION_ZONE_646") },
    { 46243, map = 717, x = .356, y = .384, npc = 119166, name = npcNames[119166][1], englishName = npcNames[119166][2] },
    extraPoints = {
        { map = 717, x = .377, y = .310, npc = 101097, name = npcNames[101097][1], englishName = npcNames[101097][2] },
        { map = 646, x = .450, y = .513, npc = 119629, name = npcNames[119629][1], englishName = npcNames[119629][2] },
        { map = 646, x = .454, y = .436, npc = 119053, name = npcNames[119053][1], englishName = npcNames[119053][2] },
        { map = 646, x = .434, y = .468, npc = 119173, name = npcNames[119173][1], englishName = npcNames[119173][2] },
    },
}, atlas.localizedField("GUIDE_898_TEXT_PICK_THREE_MATERIAL_QUESTS_NPC_7_POINT"),
    atlas.localeText("enUS", "GUIDE_898_TEXT_PICK_THREE_MATERIAL_QUESTS_NPC_7_POINT"),
    atlas.localizedField("GUIDE_898_TEXT_QUEST_REWARD_GREEN_AFTER_FINALE_COLLECT_TWO"),
    atlas.localeText("enUS", "GUIDE_898_TEXT_QUEST_REWARD_GREEN_AFTER_FINALE_COLLECT_TWO"))

-- Quest routes and localized names: BtWQuests: Legion (bb61bb1) and Retail quest tooltips.
-- Questgiver and vendor positions: ATT (bab4c3d). Phase switches: Retail NPCs 259326, 141488 and 141489.
-- The fight uses the phased Ban-Lu name on NPC 120814: https://www.wowhead.com/spell=241790/piercing-cry

addLegionMountGuide(864, {
    { 46353, map = 646, x = 0.449, y = 0.620, npc = 118214, name = npcNames[118214][1], englishName = npcNames[118214][2] },
    { 46341, map = 709, x = 0.323, y = 0.433, npc = 120758, name = npcNames[120758][1], englishName = npcNames[120758][2] },
    { 46342, map = 709, x = 0.323, y = 0.433, npc = 120758, name = npcNames[120758][1], englishName = npcNames[120758][2] },
    { 46343, map = 379, x = 0.473, y = 0.417, npc = 120722, name = npcNames[120722][1], englishName = npcNames[120722][2] },
    { 46344, map = 379, x = 0.479, y = 0.490, npc = 120744, name = npcNames[120744][1], englishName = npcNames[120744][2] },
    { 46346, map = 379, x = 0.479, y = 0.488, npc = 120722, name = npcNames[120722][1], englishName = npcNames[120722][2] },
    { 46347, map = 379, x = 0.365, y = 0.482, npc = 120722, name = npcNames[120722][1], englishName = npcNames[120722][2] },
    { 46348, map = 379, x = 0.365, y = 0.483, npc = 120722, name = npcNames[120722][1], englishName = npcNames[120722][2] },
    { 46349, map = 379, x = 0.744, y = 0.887, npc = 120726, name = npcNames[120726][1], englishName = npcNames[120726][2] },
    { 46350, map = 379, x = 0.739, y = 0.889, npc = 120726, name = npcNames[120726][1], englishName = npcNames[120726][2] },
    extraPoints = {
        { map = 371, x = .234, y = .350, npc = 120814, phasedNpcName = true, name = atlas.localizedField("GUIDE_LEGION_CLASS_BAN_LU"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_BAN_LU") },
        { map = 709, x = .418, y = .252, npc = 121343, name = npcNames[121343][1], englishName = npcNames[121343][2] },
        { map = 379, x = .471, y = .405, name = atlas.localizedField("GUIDE_LEGION_CLASS_FIRST_SET_PAW_PRINTS"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_FIRST_SET_PAW_PRINTS") },
        { map = 379, x = .461, y = .400, name = atlas.localizedField("GUIDE_LEGION_CLASS_SECOND_SET_PAW_PRINTS"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_SECOND_SET_PAW_PRINTS") },
        { map = 379, x = .463, y = .424, name = atlas.localizedField("GUIDE_LEGION_CLASS_THIRD_SET_PAW_PRINTS"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_THIRD_SET_PAW_PRINTS") },
        { map = 379, x = .467, y = .449, name = atlas.localizedField("GUIDE_LEGION_CLASS_FOURTH_SET_PAW_PRINTS"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_FOURTH_SET_PAW_PRINTS") },
        { map = 379, x = .727, y = .389, name = atlas.localizedField("GUIDE_LEGION_CLASS_NORTHERN_MOON_LILY_PONDS"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_NORTHERN_MOON_LILY_PONDS") },
        { map = 379, x = .734, y = .456, name = atlas.localizedField("GUIDE_LEGION_CLASS_SOUTHERN_MOON_LILY_PONDS"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_SOUTHERN_MOON_LILY_PONDS") },
    },
},
    atlas.localizedField("GUIDE_864_TEXT_MEET_NPC_11_POINT_11_ZONE_709"),
    atlas.localeText("enUS", "GUIDE_864_TEXT_MEET_NPC_11_POINT_11_ZONE_709"))

addLegionMountGuide(865, {
    { 46336, map = 646, x = 0.438, y = 0.632, npc = 117810, name = npcNames[117810][1], englishName = npcNames[117810][2] },
    { 46337, map = 739, x = 0.429, y = 0.457, npc = 119943, name = npcNames[119943][1], englishName = npcNames[119943][2] },
    extraPoints = {
        { map = 739, x = 0.588, y = 0.318, npc = 100661, name = npcNames[100661][1], englishName = npcNames[100661][2] },
        { map = 739, x = .4976, y = .3646, npc = 119953, name = npcNames[119953][1], englishName = npcNames[119953][2] },
        { map = 739, x = .4424, y = .2147, name = atlas.localizedField("GUIDE_LEGION_CLASS_EMPTY_SADDLE"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_EMPTY_SADDLE") },
    },
},
    -- Both records supply the same client name. The campfire spawn is unconfirmed.
    atlas.localizedField("GUIDE_865_TEXT_START_QUEST_46337_READ_GOLDEN_LETTER_ZONE"),
    atlas.localeText("enUS", "GUIDE_865_TEXT_START_QUEST_46337_READ_GOLDEN_LETTER_ZONE"),
    atlas.localizedField("GUIDE_865_TEXT_QUEST_REWARD_REDDISH_BROWN_AFTER_FINALE_NPC"),
    atlas.localeText("enUS", "GUIDE_865_TEXT_QUEST_REWARD_REDDISH_BROWN_AFTER_FINALE_NPC"))

-- ATT quest 46333 lists Illidari Enforcers 118306/118307/118314/118316 at the same marker.
addLegionMountGuide(868, {
    { 46333, map = 646, x = 0.440, y = 0.627 },
    { 46334, map = 720, x = 0.601, y = 0.508, npc = 108784, name = npcNames[108784][1], englishName = npcNames[108784][2] },
},
    atlas.localizedField("GUIDE_868_TEXT_ZONE_646_POINT_2_LOOK_NPC_IDS"),
    atlas.localeText("enUS", "GUIDE_868_TEXT_ZONE_646_POINT_2_LOOK_NPC_IDS"))

-- Target areas: https://www.wow-pro.com/rogue-artifact-and-class-hall/
addLegionMountGuide(884, {
    { 46103, map = 646, x = 0.450, y = 0.640, npc = 119259, name = npcNames[119259][1], englishName = npcNames[119259][2] },
    { 46089, map = 626, x = 0.200, y = 0.214, npc = 98099, name = npcNames[98099][1], englishName = npcNames[98099][2], faction = "Alliance" },
    { 46178, map = 626, x = 0.200, y = 0.214, npc = 98099, name = npcNames[98099][1], englishName = npcNames[98099][2], faction = "Horde" },
    extraPoints = {
        { map = 626, x = 0.425, y = 0.822, npc = 121282, name = npcNames[121282][1], englishName = npcNames[121282][2] },
        { map = 23, x = 0.5382, y = 0.0861, npc = 259326, name = npcNames[259326][1], englishName = npcNames[259326][2] },
        { map = 18, x = 0.6947, y = 0.6275, npc = 141488, name = npcNames[141488][1], englishName = npcNames[141488][2] },
        { map = 62, x = 0.4862, y = 0.2426, npc = 141489, name = npcNames[141489][1], englishName = npcNames[141489][2] },
        { map = 110, x = .7563, y = .7447, npc = 118510, name = npcNames[118510][1], englishName = npcNames[118510][2] },
        { map = 90, x = .7271, y = .5528, npc = 118511, name = npcNames[118511][1], englishName = npcNames[118511][2] },
        { map = 88, x = .5680, y = .5145, npc = 118726, name = npcNames[118726][1], englishName = npcNames[118726][2] },
        { map = 85, x = .5439, y = .7351, npc = 44868, name = npcNames[44868][1], englishName = npcNames[44868][2] },
        { map = 103, x = .3945, y = .6178, npc = 118892, name = npcNames[118892][1], englishName = npcNames[118892][2] },
        { map = 89, x = .6838, y = .4563, npc = 118891, name = npcNames[118891][1], englishName = npcNames[118891][2] },
        { map = 87, x = .4284, y = .5011, npc = 118889, name = npcNames[118889][1], englishName = npcNames[118889][2] },
        { map = 84, x = .6139, y = .7044, npc = 15659, name = npcNames[15659][1], englishName = npcNames[15659][2] },
    },
},
    atlas.localizedField("GUIDE_884_TEXT_HEAR_PLAN_HALL_SHADOWS_ELIMINATE_FOUR_TARGETS"),
    atlas.localeText("enUS", "GUIDE_884_TEXT_HEAR_PLAN_HALL_SHADOWS_ELIMINATE_FOUR_TARGETS"),
    atlas.localizedField("GUIDE_884_TEXT_QUEST_REWARD_BLUE_BLACK_AFTER_FINALE_NPC"),
    atlas.localeText("enUS", "GUIDE_884_TEXT_QUEST_REWARD_BLUE_BLACK_AFTER_FINALE_NPC"))

-- Quest order and quest-giver coordinates: All The Things (bab4c3d), Legion Class Halls.
-- Quest names: Retail ruRU/enUS, cross-checked with BtWQuestsLegion (bb61bb1).
-- Dragonblight objectives and Ruby Sanctum codex: https://www.wow-pro.com/death-knight-artifact-and-class-hall/
-- Retail quest POIs: https://thewowdb.com/quest/draconic-secrets-46812/
addLegionMountGuide(866, {
    { 46719, map = 646, x = .440, y = .626,
        npc = 117573, name = npcNames[117573][1], englishName = npcNames[117573][2] },
    { 46720, map = 648, x = .581, y = .311,
        npc = 93555, name = npcNames[93555][1], englishName = npcNames[93555][2] },
    { 46812, map = 118, x = .447, y = .044,
        pickup = atlas.localizedField("GUIDE_866_TEXT_APPEARS_AUTOMATICALLY_AFTER_VISION_ICE_FLOE"),
        englishPickup = atlas.localeText("enUS", "GUIDE_866_TEXT_APPEARS_AUTOMATICALLY_AFTER_VISION_ICE_FLOE") },
    { 46813,
        pickup = atlas.localizedField("GUIDE_866_TEXT_APPEARS_AUTOMATICALLY_AFTER_COMPLETING_QUEST_RUBY_SANCTUM"),
        englishPickup = atlas.localeText("enUS", "GUIDE_866_TEXT_APPEARS_AUTOMATICALLY_AFTER_COMPLETING_QUEST_RUBY_SANCTUM") },
    extraPoints = {
        { map = 118, x = .447, y = .044, name = atlas.localizedField("GUIDE_LEGION_CLASS_ICE_FLOE_NORTH_ICECROWN"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_ICE_FLOE_NORTH_ICECROWN") },
        { map = 115, x = .603, y = .549, npc = 27938, name = npcNames[27938][1], englishName = npcNames[27938][2] },
        { map = 115, x = .579, y = .542, npc = 26443, name = npcNames[26443][1], englishName = npcNames[26443][2] },
        { map = 115, x = .5954, y = .5069, name = atlas.localizedField("GUIDE_LEGION_CLASS_DESCENT_BENEATH_TEMPLE"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_DESCENT_BENEATH_TEMPLE") },
        { map = 115, x = .6127, y = .5268, name = atlas.localizedField("GUIDE_LEGION_CLASS_RUBY_SANCTUM_ENTRANCE"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_RUBY_SANCTUM_ENTRANCE") },
        { map = 860, x = .4788, y = .7728, name = atlas.localizedField("GUIDE_LEGION_CLASS_CODEX_DRACONOMICUS"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_CODEX_DRACONOMICUS") },
    },
}, atlas.localizedField("GUIDE_866_TEXT_TAKE_PORTAL_BESIDE_TRAINER_ZONE_648_HEAR"),
    atlas.localeText("enUS", "GUIDE_866_TEXT_TAKE_PORTAL_BESIDE_TRAINER_ZONE_648_HEAR"),
    specializationColors(atlas.localizedField("GUIDE_LEGION_CLASS_BLOOD_RED_FROST_BLUE_UNHOLY_GREEN"),
        atlas.localeText("enUS", "GUIDE_LEGION_CLASS_BLOOD_RED_FROST_BLUE_UNHOLY_GREEN")))

-- https://www.wowhead.com/npc=93819/valkyr-of-odyn
addLegionMountGuide(867, {
    { 46208, map = 646, x = .436, y = .631,
        npc = 119527, name = npcNames[119527][1], englishName = npcNames[119527][2] },
    { 46207, map = 695, x = .583, y = .846,
        npc = 96469, name = npcNames[96469][1], englishName = npcNames[96469][2] },
    extraPoints = {
        { map = 646, x = .448, y = .614, name = atlas.localizedField("GUIDE_LEGION_CLASS_JUMP_SKYHOLD"), englishName = atlas.localeText("enUS", "GUIDE_LEGION_CLASS_JUMP_SKYHOLD") },
        { map = 627, x = .752, y = .471, npc = 93819, name = npcNames[93819][1], englishName = npcNames[93819][2] },
    },
}, atlas.localizedField("GUIDE_867_TEXT_ACCEPT_INVITATION_ZONE_646_STEP_POOL_LIGHT"),
    atlas.localeText("enUS", "GUIDE_867_TEXT_ACCEPT_INVITATION_ZONE_646_STEP_POOL_LIGHT"),
    specializationColors(atlas.localizedField("GUIDE_LEGION_CLASS_ARMS_RED_FURY_GRAY_PROTECTION_PURPLE"),
        atlas.localeText("enUS", "GUIDE_LEGION_CLASS_ARMS_RED_FURY_GRAY_PROTECTION_PURPLE")))

-- 94847 and 91618 were added for Legion Remix. Retail uses the original material quests.
-- https://www.wowhead.com/quest=46070/preparations-underway
-- https://www.wowhead.com/quest=46083/a-few-things-first
-- https://www.wowhead.com/quest=91618/a-few-things-first
addLegionMountGuide(885, {
    { 46069, map = 646, x = .438, y = .630,
        npc = 118376, name = npcNames[118376][1], englishName = npcNames[118376][2] },
    { 46070, map = 24, x = .523, y = .781,
        npc = 90250, name = npcNames[90250][1], englishName = npcNames[90250][2] },
    { 94847, alternative = true, map = 24, x = .523, y = .781,
        npc = 90250, name = npcNames[90250][1], englishName = npcNames[90250][2] },
    { 46071, map = 24, x = .523, y = .781,
        npc = 90250, name = npcNames[90250][1], englishName = npcNames[90250][2] },
    { 46083, map = 627, x = .450, y = .296,
        npc = 92183, name = npcNames[92183][1], englishName = npcNames[92183][2] },
    { 91618, alternative = true, map = 627, x = .444, y = .288,
        npc = 92183, name = npcNames[92183][1], englishName = npcNames[92183][2] },
    { 46074, map = 627, x = .445, y = .287,
        npc = 92183, name = npcNames[92183][1], englishName = npcNames[92183][2] },
    { 45770, map = 24, x = .523, y = .781,
        npc = 90250, name = npcNames[90250][1], englishName = npcNames[90250][2] },
    extraPoints = {
        { map = 24, x = .514, y = .740, npc = 99976, name = npcNames[99976][1], englishName = npcNames[99976][2] },
        { map = 680, x = .468, y = .658, npc = 109562, name = npcNames[109562][1], englishName = npcNames[109562][2] },
        { map = 680, x = .433, y = .787, npc = 105342, name = npcNames[105342][1], englishName = npcNames[105342][2] },
    },
}, atlas.localizedField("GUIDE_885_TEXT_SANCTUM_LIGHT_NPC_6_POINT_6_ASKS"),
    atlas.localeText("enUS", "GUIDE_885_TEXT_SANCTUM_LIGHT_NPC_6_POINT_6_ASKS"),
    atlas.localizedField("GUIDE_885_TEXT_QUEST_REWARD_GOLD_ARMOR_BLUE_CAPARISON_AFTER"),
    atlas.localeText("enUS", "GUIDE_885_TEXT_QUEST_REWARD_GOLD_ARMOR_BLUE_CAPARISON_AFTER"))
