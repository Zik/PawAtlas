local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://www.wowhead.com/item=192601/loyal-magmammoth
-- https://www.wowhead.com/quest=66419/allegiance-to-one
-- https://www.wowhead.com/npc=198150/tame-magmammoth
do
    local note = atlas.acquisitionNotes[1612]
    note.condition = atlas.localizedField("GUIDE_DRAGON_ISLES_TEXT_TRUE_FRIEND_FACTION_2517_FACTION_2518")
    note.englishCondition = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_TEXT_TRUE_FRIEND_FACTION_2517_FACTION_2518")
    note.points = {
        { map = 2022, x = .2472, y = .5678, npc = 188623, boss = npcNames[188623][1], englishBoss = npcNames[188623][2],
            npcName = npcNames[188623][1], englishNpcName = npcNames[188623][2],
            place = atlas.localizedField("GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL") },
        { map = 2022, x = .2518, y = .5584, npc = 188625, boss = npcNames[188625][1], englishBoss = npcNames[188625][2],
            npcName = npcNames[188625][1], englishNpcName = npcNames[188625][2],
            place = atlas.localizedField("GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL") },
        { map = 2022, x = .2640, y = .5540, npc = 191135, boss = npcNames[191135][1], englishBoss = npcNames[191135][2],
            npcName = npcNames[191135][1], englishNpcName = npcNames[191135][2],
            place = atlas.localizedField("GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL") },
        { map = 2022, x = .3343, y = .7207, npc = 198150, boss = npcNames[198150][1], englishBoss = npcNames[198150][2],
            npcName = npcNames[198150][1], englishNpcName = npcNames[198150][2],
            place = atlas.localizedField("GUIDE_PLACE_BURNING_ASCENT_WAKING_SHORES"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_BURNING_ASCENT_WAKING_SHORES") },
        { map = 2022, x = .2670, y = .6260, npc = 187284, boss = npcNames[187284][1], englishBoss = npcNames[187284][2],
            npcName = npcNames[187284][1], englishNpcName = npcNames[187284][2],
            place = atlas.localizedField("GUIDE_PLACE_OBSIDIAN_CITADEL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OBSIDIAN_CITADEL") },
        { map = 2022, x = .2761, y = .5653, npc = 187447, boss = npcNames[187447][1], englishBoss = npcNames[187447][2],
            npcName = npcNames[187447][1], englishNpcName = npcNames[187447][2],
            place = atlas.localizedField("GUIDE_PLACE_OBSIDIAN_CITADEL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OBSIDIAN_CITADEL") },
    }
    atlas.mountGuides[1612] = { spell = 373859, points = note.points, sections = {
        { key = "Befriend both dragons", title = atlas.localizedField("GUIDE_TITLE_BEFRIEND_DRAGONS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BEFRIEND_DRAGONS"), completionFriendship = { factionID = 2517, andFactionID = 2518, threshold = 42000 },
            text = atlas.localizedField("GUIDE_1612_BEFRIEND_DRAGONS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1612_BEFRIEND_DRAGONS_TEXT") },
        { key = "Buy the boots and glasses", title = atlas.localizedField("GUIDE_TITLE_BUY_BOOTS_GLASSES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_BOOTS_GLASSES"),
            text = atlas.localizedField("GUIDE_1612_BUY_BOOTS_GLASSES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1612_BUY_BOOTS_GLASSES_TEXT") },
        { key = "Trade for the harness", title = atlas.localizedField("GUIDE_TITLE_TRADE_HARNESS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRADE_HARNESS"),
            text = atlas.localizedField("GUIDE_1612_TRADE_HARNESS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1612_TRADE_HARNESS_TEXT") },
        { key = "Ride the magmammoth", title = atlas.localizedField("GUIDE_TITLE_RIDE_MAGMAMMOTH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RIDE_MAGMAMMOTH"), completionAchievement = 16736,
            text = atlas.localizedField("GUIDE_1612_RIDE_MAGMAMMOTH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1612_RIDE_MAGMAMMOTH_TEXT") },
    } }
end

-- https://worldofwarcraft.blizzard.com/en-us/news/23923482/dragonflight-return-to-the-forbidden-reach
-- https://www.wowhead.com/guide/forbidden-reach/zskera-vault
-- https://www.wowhead.com/item=202196/zskera-vault-key
-- https://www.wowhead.com/item=192790/mossy-mammoth
atlas.mountGuides[1634] = { spell = 374194, points = {
    { map = 2112, x = .610, y = .266, npc = 201398, boss = npcNames[201398][1], englishBoss = npcNames[201398][2],
        npcName = npcNames[201398][1], englishNpcName = npcNames[201398][2],
        place = atlas.localizedField("GUIDE_PLACE_VALDRAKKEN_TOP_SEAT_ASPECTS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_VALDRAKKEN_TOP_SEAT_ASPECTS") },
    { map = 2151, x = .3461, y = .5770, npc = 199201, boss = npcNames[199201][1], englishBoss = npcNames[199201][2],
        npcName = npcNames[199201][1], englishNpcName = npcNames[199201][2],
        place = atlas.localizedField("GUIDE_PLACE_MORQUT_VILLAGE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MORQUT_VILLAGE") },
    atlas.localizedPoint({ map = 2151, x = .3713, y = .7917 }, "GUIDE_DRAGON_ISLES_SHIPWRECK", "GUIDE_PLACE_SHARPSCALE_COAST"),
    { map = 2151, x = .2915, y = .5306, npc = 200040, boss = atlas.localizedField("GUIDE_NPC_200040_ZSKERA_VAULTS_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_200040_ZSKERA_VAULTS_ENTRANCE"),
        npcName = npcNames[200040][1], englishNpcName = npcNames[200040][2] },
    { map = 2151, x = .3432, y = .5996, npc = 200566, boss = npcNames[200566][1], englishBoss = npcNames[200566][2],
        npcName = npcNames[200566][1], englishNpcName = npcNames[200566][2],
        place = atlas.localizedField("GUIDE_PLACE_MORQUT_VILLAGE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MORQUT_VILLAGE") },
    { map = 2151, x = .292, y = .530, npc = 200041, boss = npcNames[200041][1], englishBoss = npcNames[200041][2],
        npcName = npcNames[200041][1], englishNpcName = npcNames[200041][2] },
}, sections = {
    { key = "Unlock the Zskera Vaults", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_ZSKERA_VAULTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_ZSKERA_VAULTS"), completionFlag = { id = 73159 },
        text = atlas.localizedField("GUIDE_1634_UNLOCK_ZSKERA_VAULTS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1634_UNLOCK_ZSKERA_VAULTS_TEXT") },
    { key = "Find reagents behind the doors", title = atlas.localizedField("GUIDE_TITLE_FIND_REAGENTS_BEHIND_DOORS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_REAGENTS_BEHIND_DOORS"),
        text = atlas.localizedField("GUIDE_1634_FIND_REAGENTS_BEHIND_DOORS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1634_FIND_REAGENTS_BEHIND_DOORS_TEXT") },
    { key = "Assemble the mammoth in order", title = atlas.localizedField("GUIDE_TITLE_ASSEMBLE_MAMMOTH_ORDER"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ASSEMBLE_MAMMOTH_ORDER"), completionMount = 1634,
        text = atlas.localizedField("GUIDE_1634_ASSEMBLE_MAMMOTH_ORDER_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1634_ASSEMBLE_MAMMOTH_ORDER_TEXT") },
} }

-- https://worldofwarcraft.blizzard.com/en-gb/news/23934660
-- https://www.wowhead.com/quest=75725/off-to-the-track
-- https://www.wowhead.com/quest=73708/pay-to-play
-- https://www.wowhead.com/quest=73709/favor-on-the-side
-- https://www.wowhead.com/quest=74787/come-snail-away
-- https://www.wowhead.com/quest=75598/snailed-it
atlas.mountGuides[1729] = { spell = 408313, points = {
    { map = 2151, x = .768, y = .382, npc = 200277, boss = npcNames[200277][1], englishBoss = npcNames[200277][2],
        npcName = npcNames[200277][1], englishNpcName = npcNames[200277][2] },
    { map = 2133, x = .5644, y = .5674, npc = 205127, boss = npcNames[205127][1], englishBoss = npcNames[205127][2],
        npcName = npcNames[205127][1], englishNpcName = npcNames[205127][2],
        place = atlas.localizedField("GUIDE_PLACE_LOAMM_NEAR_MAILBOX"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_LOAMM_NEAR_MAILBOX") },
    { map = 2133, x = .438, y = .830, npc = 201098, boss = npcNames[201098][1], englishBoss = npcNames[201098][2],
        npcName = npcNames[201098][1], englishNpcName = npcNames[201098][2],
        place = atlas.localizedField("GUIDE_PLACE_GLIMMEROGG"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_GLIMMEROGG") },
    { map = 2133, x = .442, y = .800, npc = 201752, boss = npcNames[201752][1], englishBoss = npcNames[201752][2],
        npcName = npcNames[201752][1], englishNpcName = npcNames[201752][2],
        place = atlas.localizedField("GUIDE_PLACE_GLIMMEROGG_RACETRACK"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_GLIMMEROGG_RACETRACK") },
    { map = 2133, x = .442, y = .800, npc = 202731, boss = npcNames[202731][1], englishBoss = npcNames[202731][2],
        npcName = npcNames[202731][1], englishNpcName = npcNames[202731][2] },
}, sections = {
    { key = "Unlock snail racing", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_SNAIL_RACING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_SNAIL_RACING"), completionFlag = { id = 75725 },
        text = atlas.localizedField("GUIDE_1729_UNLOCK_SNAIL_RACING_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1729_UNLOCK_SNAIL_RACING_TEXT") },
    { key = "Off to the Track", title = atlas.localizedField("GUIDE_TITLE_OFF_TRACK"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OFF_TRACK"), progressQuest = { id = 75725, point = 2 },
        text = atlas.localizedField("GUIDE_1729_OFF_TRACK_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1729_OFF_TRACK_TEXT") },
    { key = "Pay to Play", title = atlas.localizedField("GUIDE_TITLE_PAY_PLAY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PAY_PLAY"), progressQuest = { id = 73708, point = 3 },
        text = atlas.localizedField("GUIDE_1729_PAY_PLAY_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1729_PAY_PLAY_TEXT") },
    { key = "Favor on the Side", title = atlas.localizedField("GUIDE_TITLE_FAVOR_SIDE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FAVOR_SIDE"), progressQuest = { id = 73709, point = 3 },
        text = atlas.localizedField("GUIDE_1729_FAVOR_SIDE_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1729_FAVOR_SIDE_TEXT") },
    { key = "Come Snail Away", title = atlas.localizedField("GUIDE_TITLE_COME_SNAIL_AWAY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COME_SNAIL_AWAY"), progressQuest = { id = 74787, point = 4 },
        text = atlas.localizedField("GUIDE_1729_COME_SNAIL_AWAY_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1729_COME_SNAIL_AWAY_TEXT") },
    { key = "Earn 2,800 reputation", title = atlas.localizedField("GUIDE_TITLE_EARN_2_800_REPUTATION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EARN_2_800_REPUTATION"), completionFriendship = { factionID = 2568, threshold = 2800 },
        text = atlas.localizedField("GUIDE_1729_EARN_2_800_REPUTATION_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1729_EARN_2_800_REPUTATION_TEXT") },
    { key = "Snailed It", title = atlas.localizedField("GUIDE_TITLE_SNAILED"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SNAILED"), progressQuest = { id = 75598, point = 4 },
        text = atlas.localizedField("GUIDE_1729_SNAILED_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1729_SNAILED_TEXT") },
} }

-- https://warcraft-secrets.com/guides/divine-kiss-of-ohnahra
-- https://www.wowhead.com/quest=71091/the-highest-honor
-- https://www.wowhead.com/achievement=16405/sojourner-of-ohnahran-plains
atlas.mountGuides[1545] = { spell = 395644, points = {
    { map = 2023, x = 0.63, y = 0.34, npc = 195302, boss = atlas.localizedField("GUIDE_NPC_195302_MARUUKAI_QUEST_CHAIN_START"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_195302_MARUUKAI_QUEST_CHAIN_START"),
        npcName = npcNames[195302][1], englishNpcName = npcNames[195302][2] },
    { map = 2023, x = 0.562, y = 0.771, npc = 190014, boss = npcNames[190014][1], englishBoss = npcNames[190014][2],
        npcName = npcNames[190014][1], englishNpcName = npcNames[190014][2], place = atlas.localizedField("GUIDE_PLACE_OHNIRI_SPRINGS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OHNIRI_SPRINGS") },
    { map = 2023, x = 0.576, y = 0.724, npc = 190014, boss = npcNames[190014][1], englishBoss = npcNames[190014][2],
        npcName = npcNames[190014][1], englishNpcName = npcNames[190014][2], place = atlas.localizedField("GUIDE_PLACE_NORTH_SPRINGS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_NORTH_SPRINGS") },
    { map = 2023, x = 0.534, y = 0.789, npc = 190015, boss = atlas.localizedField("GUIDE_NPC_190015_MELUUNS_CURRY"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_190015_MELUUNS_CURRY"),
        npcName = npcNames[190015][1], englishNpcName = npcNames[190015][2] },
    { map = 2023, x = 0.604, y = 0.377, npc = 196707, boss = atlas.localizedField("GUIDE_NPC_196707_MARUUKAI_QUARTERMASTERS_TENT"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_196707_MARUUKAI_QUARTERMASTERS_TENT"),
        npcName = npcNames[196707][1], englishNpcName = npcNames[196707][2] },
    { map = 2023, x = 0.564, y = 0.732, npc = 190022, boss = npcNames[190022][1], englishBoss = npcNames[190022][2],
        npcName = npcNames[190022][1], englishNpcName = npcNames[190022][2] },
    { map = 2023, x = 0.576, y = 0.318, npc = 191248, boss = atlas.localizedField("GUIDE_NPC_191248_OHNAHRAS_ROOST"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_191248_OHNAHRAS_ROOST"),
        npcName = npcNames[191248][1], englishNpcName = npcNames[191248][2] },
    { map = 2025, x = 0.6, y = 0.8, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_THALDRASZUS_SAND_ELEMENTALS"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_THALDRASZUS_SAND_ELEMENTALS") },
    { map = 2023, x = 0.6, y = 0.375, npc = 181198, boss = atlas.localizedField("GUIDE_NPC_181198_MARUUKAI_UPPER_FLOOR"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_181198_MARUUKAI_UPPER_FLOOR"),
        npcName = npcNames[181198][1], englishNpcName = npcNames[181198][2] },
    { map = 2023, x = .5627, y = .7593, npc = 190014, boss = npcNames[190014][1], englishBoss = npcNames[190014][2],
        npcName = npcNames[190014][1], englishNpcName = npcNames[190014][2],
        place = atlas.localizedField("GUIDE_PLACE_OHNIRI_SPRINGS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OHNIRI_SPRINGS") },
    { map = 2023, x = .5475, y = .6639, npc = 190014, boss = npcNames[190014][1], englishBoss = npcNames[190014][2],
        npcName = npcNames[190014][1], englishNpcName = npcNames[190014][2],
        place = atlas.localizedField("GUIDE_PLACE_MIRROR_SKY"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_MIRROR_SKY") },
    { map = 2023, x = .5205, y = .6317, npc = 190022, boss = npcNames[190022][1], englishBoss = npcNames[190022][2],
        npcName = npcNames[190022][1], englishNpcName = npcNames[190022][2] },
    { map = 2023, x = .4749, y = .5418, npc = 190014, boss = npcNames[190014][1], englishBoss = npcNames[190014][2],
        npcName = npcNames[190014][1], englishNpcName = npcNames[190014][2] },
    { map = 2023, x = .4825, y = .5655, npc = 190014, boss = npcNames[190014][1], englishBoss = npcNames[190014][2],
        npcName = npcNames[190014][1], englishNpcName = npcNames[190014][2] },
}, progressSections = {
    { progressQuest = { id = 65901, point = 10 } },
    { progressQuest = { id = 65907, point = 11 } },
    { progressQuest = { id = 65770, point = 11 } },
    { progressQuest = { id = 65761, point = 12 } },
    { progressQuest = { id = 65711, point = 13 } },
    { progressQuest = { id = 66676, point = 14 } },
    { progressQuest = { id = 72512, point = 6 } },
}, sections = {
    { key = "Unlock Lizi’s quests", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_LIZIS_QUESTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_LIZIS_QUESTS"), completionFlag = { id = 71196 },
        text = atlas.localizedField("GUIDE_1545_UNLOCK_LIZIS_QUESTS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1545_UNLOCK_LIZIS_QUESTS_TEXT") },
    { key = "Care for Lizi over five days", title = atlas.localizedField("GUIDE_TITLE_CARE_LIZI_OVER_FIVE_DAYS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CARE_LIZI_OVER_FIVE_DAYS"), completionFlag = { id = 71209 },
        text = atlas.localizedField("GUIDE_1545_CARE_LIZI_OVER_FIVE_DAYS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1545_CARE_LIZI_OVER_FIVE_DAYS_TEXT") },
    { key = "Earn the Highest Honor", title = atlas.localizedField("GUIDE_TITLE_EARN_HIGHEST_HONOR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EARN_HIGHEST_HONOR"), completionFlag = { id = 71091 },
        text = atlas.localizedField("GUIDE_1545_EARN_HIGHEST_HONOR_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1545_EARN_HIGHEST_HONOR_TEXT") },
    { key = "Gather the three offerings", title = atlas.localizedField("GUIDE_TITLE_GATHER_THREE_OFFERINGS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_THREE_OFFERINGS"),
        text = atlas.localizedField("GUIDE_1545_GATHER_THREE_OFFERINGS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1545_GATHER_THREE_OFFERINGS_TEXT") },
    { key = "Bring the offerings to Ohn’ahra", title = atlas.localizedField("GUIDE_TITLE_BRING_OFFERINGS_OHNAHRA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_OFFERINGS_OHNAHRA"), completionFlag = { id = 72512 },
        text = atlas.localizedField("GUIDE_1545_BRING_OFFERINGS_OHNAHRA_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1545_BRING_OFFERINGS_OHNAHRA_TEXT") },
} }

-- https://www.noob-club.ru/index.php?topic=81314.0
-- https://warcraft-secrets.com/guides/otto
atlas.mountGuides[1656] = { spell = 376873, points = {
    { map = 2023, x = 0.822, y = 0.732, npc = 191608, boss = atlas.localizedField("GUIDE_NPC_191608_GREAT_SWOGS_CAVE"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_191608_GREAT_SWOGS_CAVE"),
        npcName = npcNames[191608][1], englishNpcName = npcNames[191608][2] },
    { map = 2022, x = 0.196, y = 0.365, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_BUBBLE_BATH_UNDERWATER_BAR"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_BUBBLE_BATH_UNDERWATER_BAR") },
    { map = 2022, x = 0.203, y = 0.397, npc = 199563, displayID = atlas.sourceNpcDisplayIDs[199563],
        boss = atlas.localizedField("GUIDE_NPC_199563_HISSING_GROTTO"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_199563_HISSING_GROTTO"), npcName = npcNames[199563][1], englishNpcName = npcNames[199563][2] },
    { map = 2024, x = 0.124, y = 0.5, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_ISKAARA_COAST"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_ISKAARA_COAST") },
    { map = 2022, x = 0.33, y = 0.64, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_LAVA_OBSIDIAN_CITADEL"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_LAVA_OBSIDIAN_CITADEL") },
    { map = 2025, x = 0.56, y = 0.445, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_DOCK_BELOW_ALGETHAR_ACADEMY"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_DOCK_BELOW_ALGETHAR_ACADEMY") },
}, sections = {
    { key = "Get the Aquatic Shades", title = atlas.localizedField("GUIDE_TITLE_GET_AQUATIC_SHADES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GET_AQUATIC_SHADES"), completionToy = 202042,
        text = atlas.localizedField("GUIDE_1656_GET_AQUATIC_SHADES_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1656_GET_AQUATIC_SHADES_TEXT") },
    { key = "Finish the dance", title = atlas.localizedField("GUIDE_TITLE_FINISH_DANCE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FINISH_DANCE"), completionFlag = { id = 72676 },
        text = atlas.localizedField("GUIDE_1656_FINISH_DANCE_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1656_FINISH_DANCE_TEXT") },
    { key = "Iskaara · 100 fish", title = atlas.localizedField("GUIDE_TITLE_ISKAARA_100_FISH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ISKAARA_100_FISH"),
        text = atlas.localizedField("GUIDE_1656_ISKAARA_100_FISH_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1656_ISKAARA_100_FISH_TEXT") },
    { key = "Obsidian Citadel · 25 carp", title = atlas.localizedField("GUIDE_TITLE_OBSIDIAN_CITADEL_25_CARP"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_OBSIDIAN_CITADEL_25_CARP"),
        text = atlas.localizedField("GUIDE_1656_OBSIDIAN_CITADEL_25_CARP_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1656_OBSIDIAN_CITADEL_25_CARP_TEXT") },
    { key = "Algeth’ar Academy · Kingfin", title = atlas.localizedField("GUIDE_TITLE_ALGETHAR_ACADEMY_KINGFIN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ALGETHAR_ACADEMY_KINGFIN"), completionFlag = { id = 72808 },
        text = atlas.localizedField("GUIDE_1656_ALGETHAR_ACADEMY_KINGFIN_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1656_ALGETHAR_ACADEMY_KINGFIN_TEXT") },
    { key = "The Way to an Otto's Heart", title = atlas.localizedField("GUIDE_TITLE_WAY_OTTOS_HEART"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WAY_OTTOS_HEART"), completionFlag = { id = 72738, point = 3 },
        text = atlas.localizedField("GUIDE_1656_WAY_OTTOS_HEART_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1656_WAY_OTTOS_HEART_TEXT") },
} }

-- https://warcraft.wiki.gg/wiki/Magmashell
-- https://www.wowhead.com/item=201883/empty-magma-shell
-- https://www.warcraftmounts.com/mounts/magmashell.php
atlas.mountGuides[1469] = { spell = 350219, points = {
    { map = 2022, x = .230, y = .710, npc = 193138, boss = npcNames[193138][1], englishBoss = npcNames[193138][2],
        place = atlas.localizedField("GUIDE_PLACE_SOUTH_OBSIDIAN_CITADEL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SOUTH_OBSIDIAN_CITADEL") },
    { map = 2022, x = .710, y = .250, npc = 199010, boss = npcNames[199010][1], englishBoss = npcNames[199010][2],
        npcName = npcNames[199010][1], englishNpcName = npcNames[199010][2],
        place = atlas.localizedField("GUIDE_PLACE_LAVA_POOL_EAST_SCALECRACKER_KEEP"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_LAVA_POOL_EAST_SCALECRACKER_KEEP") },
}, sections = {
    { key = "Find an empty shell", title = atlas.localizedField("GUIDE_TITLE_FIND_EMPTY_SHELL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_EMPTY_SHELL"),
        text = atlas.localizedField("GUIDE_1469_FIND_EMPTY_SHELL_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1469_FIND_EMPTY_SHELL_TEXT") },
    { key = "Reach the snail in the lava", title = atlas.localizedField("GUIDE_TITLE_REACH_SNAIL_LAVA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_REACH_SNAIL_LAVA"), completionMount = 1469,
        text = atlas.localizedField("GUIDE_1469_REACH_SNAIL_LAVA_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1469_REACH_SNAIL_LAVA_TEXT") },
} }

-- https://www.wowhead.com/news/how-to-obtain-the-scrappy-worldsnail-collect-magmotes-for-magma-snail-mount-330240
-- https://www.method.gg/guides/mounts/scrappy-worldsnail-mount-guide
-- https://warcraft.wiki.gg/wiki/Same_as_the_Old_Boss
-- https://raw.githubusercontent.com/ATTWoWAddon/AllTheThings/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
atlas.mountGuides[1629] = { spell = 374162, points = {
    { map = 2022, x = .3943, y = .4833, npc = 185627, boss = npcNames[185627][1], englishBoss = npcNames[185627][2],
        npcName = npcNames[185627][1], englishNpcName = npcNames[185627][2],
        place = atlas.localizedField("GUIDE_PLACE_SMOLDERING_PERCH"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SMOLDERING_PERCH") },
    { map = 2022, x = .3745, y = .4667, npc = 185628, boss = npcNames[185628][1], englishBoss = npcNames[185628][2],
        npcName = npcNames[185628][1], englishNpcName = npcNames[185628][2],
        place = atlas.localizedField("GUIDE_PLACE_CAGE_SMOLDERING_PERCH"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_CAGE_SMOLDERING_PERCH") },
    { map = 2022, x = .3575, y = .4796, boss = atlas.localizedField("GUIDE_SHARED_CAVE_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_CAVE_ENTRANCE") },
    { map = 2022, x = .3228, y = .5248, npc = 187275, boss = npcNames[187275][1], englishBoss = npcNames[187275][2],
        npcName = npcNames[187275][1], englishNpcName = npcNames[187275][2],
        place = atlas.localizedField("GUIDE_PLACE_WORLDBREAKER_CAMP"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_WORLDBREAKER_CAMP") },
    { map = 2022, x = .3474, y = .4673, npc = 193310, boss = npcNames[193310][1], englishBoss = npcNames[193310][2],
        npcName = npcNames[193310][1], englishNpcName = npcNames[193310][2],
        place = atlas.localizedField("GUIDE_PLACE_INSIDE_CAVE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_INSIDE_CAVE") },
    { map = 2022, x = .2472, y = .5678, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_OBSIDIAN_THRONE"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_OBSIDIAN_THRONE"),
        place = atlas.localizedField("GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_OBSIDIAN_CITADEL_UPPER_LEVEL") },
}, sections = {
    { key = "Finish The Shadow of His Wings", title = atlas.localizedField("GUIDE_TITLE_FINISH_SHADOW_HIS_WINGS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FINISH_SHADOW_HIS_WINGS"), completionFlag = { id = 65691 },
        text = atlas.localizedField("GUIDE_1629_FINISH_SHADOW_HIS_WINGS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1629_FINISH_SHADOW_HIS_WINGS_TEXT") },
    { key = "Join the Worldbreakers", title = atlas.localizedField("GUIDE_TITLE_JOIN_WORLDBREAKERS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_JOIN_WORLDBREAKERS"),
        text = atlas.localizedField("GUIDE_1629_JOIN_WORLDBREAKERS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1629_JOIN_WORLDBREAKERS_TEXT") },
    { key = "Collect 1,000 Magmotes", title = atlas.localizedField("GUIDE_TITLE_COLLECT_1_000_MAGMOTES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_COLLECT_1_000_MAGMOTES"),
        text = atlas.localizedField("GUIDE_1629_COLLECT_1_000_MAGMOTES_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1629_COLLECT_1_000_MAGMOTES_TEXT") },
    { key = "Buy the worldsnail", title = atlas.localizedField("GUIDE_TITLE_BUY_WORLDSNAIL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BUY_WORLDSNAIL"), completionMount = 1629,
        text = atlas.localizedField("GUIDE_1629_BUY_WORLDSNAIL_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1629_BUY_WORLDSNAIL_TEXT") },
} }

-- https://www.warcraftmounts.com/mounts/temperamentalskyclaw.php
-- https://www.method.gg/guides/mounts/temperamental-skyclaw-mount-guide
-- https://www.wowhead.com/news/how-to-obtain-the-temperamental-skyclaw-secret-mount-in-dragonflight-330267
-- https://www.wowhead.com/item=201422/flash-frozen-meat
atlas.mountGuides[1674] = { spell = 385738, points = {
    { map = 2024, x = .5823, y = .4353, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_SNOWHIDE_CAMP"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_SNOWHIDE_CAMP") },
    { map = 2024, x = .2307, y = .4373, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_INN_INSIDE_HOLLOW_TREE"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_INN_INSIDE_HOLLOW_TREE"),
        place = atlas.localizedField("GUIDE_PLACE_BRACKENHIDE_WATERHOLE"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_BRACKENHIDE_WATERHOLE") },
    { map = 2024, x = .3482, y = .4533, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_GNOLLS_DARKTOOTH_POND"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_GNOLLS_DARKTOOTH_POND"),
        place = atlas.localizedField("GUIDE_PLACE_NORTH_AZURE_ARCHIVES"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_NORTH_AZURE_ARCHIVES") },
    { map = 2024, x = .1903, y = .2399, npc = 190892, boss = npcNames[190892][1], englishBoss = npcNames[190892][2],
        npcName = npcNames[190892][1], englishNpcName = npcNames[190892][2],
        place = atlas.localizedField("GUIDE_PLACE_THREE_FALLS_LOOKOUT"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_THREE_FALLS_LOOKOUT") },
    { map = 2024, x = .3360, y = .4749, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_DARKTOOTH_GNOLLS"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_DARKTOOTH_GNOLLS"),
        place = atlas.localizedField("GUIDE_PLACE_SOUTH_SIDE_DARKTOOTH_POND"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SOUTH_SIDE_DARKTOOTH_POND") },
}, sections = {
    { key = "Flash Frozen Meat ×20", title = atlas.localizedField("GUIDE_TITLE_FLASH_FROZEN_MEAT_20"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FLASH_FROZEN_MEAT_20"),
        text = atlas.localizedField("GUIDE_1674_FLASH_FROZEN_MEAT_20_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1674_FLASH_FROZEN_MEAT_20_TEXT") },
    { key = "Gnolan's House Special ×20", title = atlas.localizedField("GUIDE_TITLE_GNOLANS_HOUSE_SPECIAL_20"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GNOLANS_HOUSE_SPECIAL_20"),
        text = atlas.localizedField("GUIDE_1674_GNOLANS_HOUSE_SPECIAL_20_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1674_GNOLANS_HOUSE_SPECIAL_20_TEXT") },
    { key = "Tuskarr Jerky ×20", title = atlas.localizedField("GUIDE_TITLE_TUSKARR_JERKY_20"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TUSKARR_JERKY_20"),
        text = atlas.localizedField("GUIDE_1674_TUSKARR_JERKY_20_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1674_TUSKARR_JERKY_20_TEXT") },
    { key = "Bring the treats to Zon'Wogi", title = atlas.localizedField("GUIDE_TITLE_BRING_TREATS_ZONWOGI"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_TREATS_ZONWOGI"), completionMount = 1674,
        text = atlas.localizedField("GUIDE_1674_BRING_TREATS_ZONWOGI_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_1674_BRING_TREATS_ZONWOGI_TEXT") },
} }

-- https://www.warcraftmounts.com/mounts/iskaaratradersottuk.php
-- https://news.blizzard.com/en-us/article/23891615/vault-of-the-incarnates-raid-finder-wing-3-now-live
-- https://www.wowhead.com/npc=262873/luka-ferad
-- https://www.mamytwink.com/actualite/dragonflight-localisation-du-pnj-pour-les-files-dattente-en-solo-des-raids-lfr
-- https://www.method.gg/guides/mounts/ivory-traders-ottuk-mount-guide
-- https://www.method.gg/guides/dragonflight-season-4-dungeon-entrance-locations
do
    local merchant = { map = 2024, x = .140, y = .496, npc = 199448, boss = npcNames[199448][1], englishBoss = npcNames[199448][2],
        npcName = npcNames[199448][1], englishNpcName = npcNames[199448][2],
        place = atlas.localizedField("GUIDE_PLACE_ISKAARA"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_ISKAARA") }

    atlas.mountGuides[1546] = { spell = 359409, points = {
        { map = 2025, x = .7314, y = .5560, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_VAULT_INCARNATES_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_VAULT_INCARNATES_ENTRANCE") },
        { map = 2112, x = .5844, y = .3545, npc = 262873, boss = npcNames[262873][1], englishBoss = npcNames[262873][2],
            npcName = npcNames[262873][1], englishNpcName = npcNames[262873][2],
            place = atlas.localizedField("GUIDE_PLACE_VALDRAKKEN_SEAT_ASPECTS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_VALDRAKKEN_SEAT_ASPECTS") },
        merchant,
    }, sections = {
        { key = "Loot two necklaces in the raid", title = atlas.localizedField("GUIDE_TITLE_LOOT_TWO_NECKLACES_RAID"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_LOOT_TWO_NECKLACES_RAID"),
            text = atlas.localizedField("GUIDE_1546_LOOT_TWO_NECKLACES_RAID_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1546_LOOT_TWO_NECKLACES_RAID_TEXT") },
        { key = "Trade the necklaces in Iskaara", title = atlas.localizedField("GUIDE_TITLE_TRADE_NECKLACES_ISKAARA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRADE_NECKLACES_ISKAARA"), completionMount = 1546,
            text = atlas.localizedField("GUIDE_1546_TRADE_NECKLACES_ISKAARA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1546_TRADE_NECKLACES_ISKAARA_TEXT") },
    } }

    atlas.mountGuides[1658] = { spell = 376879, points = {
        { map = 2023, x = .6201, y = .4244, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_NOKHUD_OFFENSIVE_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_NOKHUD_OFFENSIVE_ENTRANCE") },
        { map = 2024, x = .3889, y = .6476, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_AZURE_VAULT_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_AZURE_VAULT_ENTRANCE") },
        { map = 2025, x = .5828, y = .4235, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_ALGETHAR_ACADEMY_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_ALGETHAR_ACADEMY_ENTRANCE") },
        { map = 2112, x = .617, y = .362, npc = 187676, boss = npcNames[187676][1], englishBoss = npcNames[187676][2],
            npcName = npcNames[187676][1], englishNpcName = npcNames[187676][2],
            place = atlas.localizedField("GUIDE_PLACE_VALDRAKKEN_SEAT_ASPECTS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_VALDRAKKEN_SEAT_ASPECTS") },
        merchant,
    }, sections = {
        { key = "Thunderous Downburst Ring", title = atlas.localizedField("GUIDE_TITLE_THUNDEROUS_DOWNBURST_RING"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_THUNDEROUS_DOWNBURST_RING"),
            text = atlas.localizedField("GUIDE_1658_THUNDEROUS_DOWNBURST_RING_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1658_THUNDEROUS_DOWNBURST_RING_TEXT") },
        { key = "Unstable Arcane Loop", title = atlas.localizedField("GUIDE_TITLE_UNSTABLE_ARCANE_LOOP"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNSTABLE_ARCANE_LOOP"),
            text = atlas.localizedField("GUIDE_1658_UNSTABLE_ARCANE_LOOP_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1658_UNSTABLE_ARCANE_LOOP_TEXT") },
        { key = "Platinum Star Band", title = atlas.localizedField("GUIDE_TITLE_PLATINUM_STAR_BAND"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_PLATINUM_STAR_BAND"),
            text = atlas.localizedField("GUIDE_1658_PLATINUM_STAR_BAND_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1658_PLATINUM_STAR_BAND_TEXT") },
        { key = "Trade the rings in Iskaara", title = atlas.localizedField("GUIDE_TITLE_TRADE_RINGS_ISKAARA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TRADE_RINGS_ISKAARA"), completionMount = 1658,
            text = atlas.localizedField("GUIDE_1658_TRADE_RINGS_ISKAARA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1658_TRADE_RINGS_ISKAARA_TEXT") },
    } }
end

-- https://www.wowhead.com/guide/raiding/guide-to-dragonwrath-tarecgosas-rest
-- https://www.wowhead.com/quest=29234/delegation
-- https://www.wowhead.com/quest=72900/keeper-of-the-ossuary
-- https://www.wowhead.com/quest=73198/forget-her-not
-- https://warcraft.wiki.gg/wiki/Rhapsody_in_Blue
-- https://raw.githubusercontent.com/ATTWoWAddon/AllTheThings/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
atlas.mountGuides[1727] = { spell = 407555,
    points = {
        { map = 198, x = .478, y = .777, boss = atlas.localizedField("GUIDE_SHARED_FIRELANDS_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_FIRELANDS_ENTRANCE") },
        { map = 249, x = .2663, y = .0724, npc = 49406, boss = npcNames[49406][1], englishBoss = npcNames[49406][2],
            npcName = npcNames[49406][1], englishNpcName = npcNames[49406][2], place = atlas.localizedField("GUIDE_PLACE_NORTHWESTERN_ULDUM"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_NORTHWESTERN_ULDUM") },
        { map = 114, x = .275, y = .259, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_NEXUS_LOWEST_PORTAL"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_NEXUS_LOWEST_PORTAL"),
            place = atlas.localizedField("GUIDE_PLACE_COLDARRA_BOREAN_TUNDRA"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_COLDARRA_BOREAN_TUNDRA") },
        { map = 2112, x = .614, y = .362, npc = 187676, boss = npcNames[187676][1], englishBoss = npcNames[187676][2],
            npcName = npcNames[187676][1], englishNpcName = npcNames[187676][2], place = atlas.localizedField("GUIDE_PLACE_SEAT_ASPECTS_VALDRAKKEN"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SEAT_ASPECTS_VALDRAKKEN") },
        { map = 2024, x = .395, y = .631, npc = 190000, boss = npcNames[187676][1], englishBoss = npcNames[187676][2],
            npcName = npcNames[187676][1], englishNpcName = npcNames[187676][2], place = atlas.localizedField("GUIDE_PLACE_AZURE_ARCHIVES"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_AZURE_ARCHIVES") },
        { map = 2025, x = .622, y = .179, npc = 199923, boss = npcNames[199923][1], englishBoss = npcNames[199923][2],
            npcName = npcNames[199923][1], englishNpcName = npcNames[199923][2], place = atlas.localizedField("GUIDE_PLACE_VEILED_OSSUARY_THALDRASZUS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_VEILED_OSSUARY_THALDRASZUS") },
        { map = 2024, x = .393, y = .636, npc = 201125, boss = npcNames[199923][1], englishBoss = npcNames[199923][2],
            npcName = npcNames[199923][1], englishNpcName = npcNames[199923][2], place = atlas.localizedField("GUIDE_PLACE_AZURE_ARCHIVES"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_AZURE_ARCHIVES") },
        { map = 2025, x = .588, y = .782, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_TIME_LOST_CREATURES"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_TIME_LOST_CREATURES"),
            place = atlas.localizedField("GUIDE_PLACE_SHIFTING_SANDS_THALDRASZUS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_SHIFTING_SANDS_THALDRASZUS") },
        { map = 2023, x = .1925, y = .479, boss = atlas.localizedField("GUIDE_DRAGON_ISLES_MANAHEART_PLANTING_SPOT"), englishBoss = atlas.localeText("enUS", "GUIDE_DRAGON_ISLES_MANAHEART_PLANTING_SPOT"),
            place = atlas.localizedField("GUIDE_PLACE_ANCIENT_BOUGH_OHNAHRAN_PLAINS"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_ANCIENT_BOUGH_OHNAHRAN_PLAINS") },
        { map = 2025, x = .657, y = .126, npc = 200979, boss = npcNames[187676][1], englishBoss = npcNames[187676][2],
            npcName = npcNames[187676][1], englishNpcName = npcNames[187676][2], place = atlas.localizedField("GUIDE_PLACE_TARECGOSAS_GRAVE_VEILED_OSSUARY"), englishPlace = atlas.localeText("enUS", "GUIDE_PLACE_TARECGOSAS_GRAVE_VEILED_OSSUARY") },
    },
    sections = {
        { key = "Choose your character and start Dragonwrath", title = atlas.localizedField("GUIDE_TITLE_CHOOSE_CHARACTER_START_DRAGONWRATH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHOOSE_CHARACTER_START_DRAGONWRATH"), liveProgress = true, account = false, completionFlag = { id = 29135 },
            text = atlas.localizedField("GUIDE_1727_CHOOSE_CHARACTER_START_DRAGONWRATH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_CHOOSE_CHARACTER_START_DRAGONWRATH_TEXT") },
        { key = "Charge the four foci for Delegation", title = atlas.localizedField("GUIDE_TITLE_CHARGE_FOUR_FOCI_DELEGATION"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_CHARGE_FOUR_FOCI_DELEGATION"), liveProgress = true, account = false, completionFlag = { id = 29234 },
            text = atlas.localizedField("GUIDE_1727_CHARGE_FOUR_FOCI_DELEGATION_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_CHARGE_FOUR_FOCI_DELEGATION_TEXT") },
        { key = "Finish the legendary staff", title = atlas.localizedField("GUIDE_TITLE_FINISH_LEGENDARY_STAFF"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FINISH_LEGENDARY_STAFF"), liveProgress = true, account = false, completionStep = { 29312, 29309 },
            text = atlas.localizedField("GUIDE_1727_FINISH_LEGENDARY_STAFF_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_FINISH_LEGENDARY_STAFF_TEXT") },
        { key = "Start the blue dragonflight story", title = atlas.localizedField("GUIDE_TITLE_START_BLUE_DRAGONFLIGHT_STORY"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_START_BLUE_DRAGONFLIGHT_STORY"), liveProgress = true, account = false, completionFlag = { id = 72938 },
            text = atlas.localizedField("GUIDE_1727_START_BLUE_DRAGONFLIGHT_STORY_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_START_BLUE_DRAGONFLIGHT_STORY_TEXT") },
        { key = "Bring the five blue dragons home", title = atlas.localizedField("GUIDE_TITLE_BRING_FIVE_BLUE_DRAGONS_HOME"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_BRING_FIVE_BLUE_DRAGONS_HOME"), liveProgress = true, account = false, completionAll = { 74783, 74335, 73181, 74291, 74356 },
            text = atlas.localizedField("GUIDE_1727_BRING_FIVE_BLUE_DRAGONS_HOME_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_BRING_FIVE_BLUE_DRAGONS_HOME_TEXT") },
        { key = "Say goodbye to Senegos", title = atlas.localizedField("GUIDE_TITLE_SAY_GOODBYE_SENEGOS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SAY_GOODBYE_SENEGOS"), liveProgress = true, account = false, completionFlag = { id = 72951 },
            text = atlas.localizedField("GUIDE_1727_SAY_GOODBYE_SENEGOS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_SAY_GOODBYE_SENEGOS_TEXT") },
        { key = "Gather the sand and grow the Manaheart", title = atlas.localizedField("GUIDE_TITLE_GATHER_SAND_GROW_MANAHEART"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GATHER_SAND_GROW_MANAHEART"), liveProgress = true, account = false, completionAll = { 73196, 73197, 73198 },
            text = atlas.localizedField("GUIDE_1727_GATHER_SAND_GROW_MANAHEART_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_GATHER_SAND_GROW_MANAHEART_TEXT") },
        { key = "Rhapsody in Blue", title = atlas.localizedField("GUIDE_TITLE_RHAPSODY_BLUE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RHAPSODY_BLUE"), liveProgress = true, account = false, completionFlag = { id = 73199 },
            text = atlas.localizedField("GUIDE_1727_RHAPSODY_BLUE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1727_RHAPSODY_BLUE_TEXT") },
    },
}
