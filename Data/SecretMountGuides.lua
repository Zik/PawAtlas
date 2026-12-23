local _, atlas = ...
local npcNames = atlas.referenceNames.npc

-- https://worldofwarcraft.blizzard.com/en-us/news/20732233/riddle-me-this-an-inside-look-at-the-riddle-of-the-mind-seekers
-- https://www.wowhead.com/guide/riddlers-mind-worm-secret-mount
-- https://warcraft-secrets.com/guides/riddlers-mind-worm
-- https://lostwow.com/RiddlersMindWorm.shtml (Firelands entrance)
-- https://www.wowhead.com/guide/dungeon-and-raid-entrances-8974 (Caverns of Time entrance)
-- https://www.curseforge.com/wow/addons/secretchecklist/files/7808252 (Westfall chest tracking flag)
atlas.mountGuides[947] = { spell = 243025,
    points = {
        { map = 627, x = .4883, y = .4208, boss = atlas.localizedField("GUIDE_SECRET_PAGE_9"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_PAGE_9") },
        { map = 47, x = .492, y = .340, boss = atlas.localizedField("GUIDE_SECRET_PAGE_78"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_PAGE_78") },
        { map = 198, x = .478, y = .777, boss = atlas.localizedField("GUIDE_SHARED_FIRELANDS_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_FIRELANDS_ENTRANCE") },
        { map = 249, x = .704, y = .780, boss = atlas.localizedField("GUIDE_SECRET_PAGE_655"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_PAGE_655") },
        { map = 390, x = .740, y = .420, boss = atlas.localizedField("GUIDE_SECRET_SIEGE_ORGRIMMAR_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_SIEGE_ORGRIMMAR_ENTRANCE") },
        { map = 71, x = .650, y = .500, boss = atlas.localizedField("GUIDE_SECRET_CAVERNS_TIME_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_CAVERNS_TIME_ENTRANCE") },
        { map = 379, x = .3464, y = .5088, boss = atlas.localizedField("GUIDE_SECRET_PAGE_2351"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_PAGE_2351") },
        { map = 249, x = .764, y = .536, boss = atlas.localizedField("GUIDE_SECRET_PAGE_5555"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_PAGE_5555") },
        { map = 52, x = .304, y = .274, boss = atlas.localizedField("GUIDE_SECRET_GIFT_MIND_SEEKERS"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_GIFT_MIND_SEEKERS"), place = atlas.sourceUiMaps[52][1], englishPlace = atlas.sourceUiMaps[52][2] },
    },
    sections = {
        { key = "Dalaran · Page 9", title = atlas.localizedField("GUIDE_TITLE_DALARAN_PAGE_9"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DALARAN_PAGE_9"), completionFlag = { id = 45470 },
            text = atlas.localizedField("GUIDE_947_DALARAN_PAGE_9_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_DALARAN_PAGE_9_TEXT") },
        { key = "Duskwood · Page 78", title = atlas.localizedField("GUIDE_TITLE_DUSKWOOD_PAGE_78"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DUSKWOOD_PAGE_78"), completionFlag = { id = 47207 },
            text = atlas.localizedField("GUIDE_947_DUSKWOOD_PAGE_78_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_DUSKWOOD_PAGE_78_TEXT") },
        { key = "Firelands · Page 161", title = atlas.localizedField("GUIDE_TITLE_FIRELANDS_PAGE_161"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIRELANDS_PAGE_161"), completionFlag = { id = 47208 },
            text = atlas.localizedField("GUIDE_947_FIRELANDS_PAGE_161_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_FIRELANDS_PAGE_161_TEXT") },
        { key = "Uldum · Page 655", title = atlas.localizedField("GUIDE_TITLE_ULDUM_PAGE_655"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUM_PAGE_655"), completionFlag = { id = 47209 },
            text = atlas.localizedField("GUIDE_947_ULDUM_PAGE_655_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_ULDUM_PAGE_655_TEXT") },
        { key = "Siege of Orgrimmar · Page 845", title = atlas.localizedField("GUIDE_TITLE_SIEGE_ORGRIMMAR_PAGE_845"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SIEGE_ORGRIMMAR_PAGE_845"), completionFlag = { id = 47210 },
            text = atlas.localizedField("GUIDE_947_SIEGE_ORGRIMMAR_PAGE_845_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_SIEGE_ORGRIMMAR_PAGE_845_TEXT") },
        { key = "Well of Eternity · Page 1127", title = atlas.localizedField("GUIDE_TITLE_WELL_ETERNITY_PAGE_1127"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WELL_ETERNITY_PAGE_1127"), completionFlag = { id = 47211 },
            text = atlas.localizedField("GUIDE_947_WELL_ETERNITY_PAGE_1127_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_WELL_ETERNITY_PAGE_1127_TEXT") },
        { key = "Kun-Lai Summit · Page 2351", title = atlas.localizedField("GUIDE_TITLE_KUN_LAI_SUMMIT_PAGE_2351"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_KUN_LAI_SUMMIT_PAGE_2351"), completionFlag = { id = 47212 },
            text = atlas.localizedField("GUIDE_947_KUN_LAI_SUMMIT_PAGE_2351_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_KUN_LAI_SUMMIT_PAGE_2351_TEXT") },
        { key = "Uldum · Page 5555", title = atlas.localizedField("GUIDE_TITLE_ULDUM_PAGE_5555"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUM_PAGE_5555"), completionFlag = { id = 47213 },
            text = atlas.localizedField("GUIDE_947_ULDUM_PAGE_5555_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_ULDUM_PAGE_5555_TEXT") },
        { key = "Westfall · The chest", title = atlas.localizedField("GUIDE_TITLE_WESTFALL_CHEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WESTFALL_CHEST"), completionFlag = { id = 47214 },
            text = atlas.localizedField("GUIDE_947_WESTFALL_CHEST_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_947_WESTFALL_CHEST_TEXT") },
    },
}

-- https://worldofwarcraft.blizzard.com/en-us/news/21115833/riddle-me-this-decrypting-the-lucid-nightmare
-- https://www.wowhead.com/guide/lucid-nightmare-secret-mount
-- https://warcraft-secrets.com/guides/lucid-nightmare
-- https://lostwow.com/LucidNightmare.shtml (crypt directions)
local scrapyardLights = "1, 20 > 8–13\n2, 19 > 5, 8–13, 16\n3, 18 > 4–6, 8–13, 15–17\n4, 6, 15, 17 > 3–18\n5, 16 > 2–19\n7, 14 > 4–17\n8–13 > 1–20"
atlas.mountGuides[961] = { spell = 247402,
    points = {
        { map = 627, x = .485, y = .575, boss = atlas.localizedField("GUIDE_SECRET_CURIOSITIES_MOORE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_CURIOSITIES_MOORE") },
        { map = 120, x = .412, y = .217, boss = atlas.localizedField("GUIDE_SECRET_ULDUAR_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_ULDUAR_ENTRANCE") },
        atlas.localizedPoint({ map = 327, x = .468, y = .075, place = atlas.sourceUiMaps[327][1], englishPlace = atlas.sourceUiMaps[327][2] }, "GUIDE_SECRET_TEMPLE_AHNQIRAJ_ENTRANCE"),
        { map = 207, x = .583, y = .255, boss = atlas.localizedField("GUIDE_SECRET_CRUMBLING_DEPTHS_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_CRUMBLING_DEPTHS_ENTRANCE") },
        { map = 207, x = .638, y = .225, boss = atlas.localizedField("GUIDE_SECRET_DARK_FISSURE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_DARK_FISSURE") },
        { map = 27, x = .310, y = .374, boss = atlas.localizedField("GUIDE_SECRET_GNOMEREGAN_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_GNOMEREGAN_ENTRANCE") },
        { map = 50, x = .368, y = .510, boss = atlas.localizedField("GUIDE_SECRET_GNOMEREGAN_TELEPORTER"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_GNOMEREGAN_TELEPORTER") },
        { map = 641, x = .665, y = .365, boss = atlas.localizedField("GUIDE_SECRET_NIGHTMARE_TUMOR_HOUSE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_NIGHTMARE_TUMOR_HOUSE"), place = atlas.sourceUiMaps[641][1], englishPlace = atlas.sourceUiMaps[641][2] },
        { map = 379, x = .533, y = .493, boss = atlas.localizedField("GUIDE_SECRET_TOMB_SECRETS_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_TOMB_SECRETS_ENTRANCE") },
        { map = 379, x = .528, y = .521, boss = atlas.localizedField("GUIDE_SECRET_URN"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_URN") },
        { map = 42, x = .398, y = .736, boss = atlas.localizedField("GUIDE_SHARED_FORGOTTEN_CRYPT_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_FORGOTTEN_CRYPT_ENTRANCE") },
    },
    sections = {
        { key = "Dalaran · First note", title = atlas.localizedField("GUIDE_TITLE_DALARAN_FIRST_NOTE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DALARAN_FIRST_NOTE"), completionFlag = { id = 47826 },
            text = atlas.localizedField("GUIDE_961_DALARAN_FIRST_NOTE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_961_DALARAN_FIRST_NOTE_TEXT") },
        { key = "Ulduar · Scrapyard lights", title = atlas.localizedField("GUIDE_TITLE_ULDUAR_SCRAPYARD_LIGHTS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUAR_SCRAPYARD_LIGHTS"), completionFlag = { id = 47837 },
            text = atlas.localizedField("GUIDE_961_ULDUAR_SCRAPYARD_LIGHTS_TEXT", scrapyardLights),
            englishText = atlas.localeText("enUS", "GUIDE_961_ULDUAR_SCRAPYARD_LIGHTS_TEXT"):format(scrapyardLights) },
        { key = "Temple of Ahn’Qiraj · Mind Larva", title = atlas.localizedField("GUIDE_TITLE_TEMPLE_AHNQIRAJ_MIND_LARVA"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TEMPLE_AHNQIRAJ_MIND_LARVA"), completionFlag = { id = 47841 },
            text = atlas.localizedField("GUIDE_961_TEMPLE_AHNQIRAJ_MIND_LARVA_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_961_TEMPLE_AHNQIRAJ_MIND_LARVA_TEXT") },
        { key = "Deepholm · Skull on the chair", title = atlas.localizedField("GUIDE_TITLE_DEEPHOLM_SKULL_CHAIR"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEEPHOLM_SKULL_CHAIR"), completionFlag = { id = 47850 },
            text = atlas.localizedField("GUIDE_961_DEEPHOLM_SKULL_CHAIR_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_961_DEEPHOLM_SKULL_CHAIR_TEXT") },
        { key = "Gnomeregan · Numerical consoles", title = atlas.localizedField("GUIDE_TITLE_GNOMEREGAN_NUMERICAL_CONSOLES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_GNOMEREGAN_NUMERICAL_CONSOLES"), completionFlag = { id = 47852 },
            text = atlas.localizedField("GUIDE_961_GNOMEREGAN_NUMERICAL_CONSOLES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_961_GNOMEREGAN_NUMERICAL_CONSOLES_TEXT") },
        { key = "Val’sharah · Nightmare lines", title = atlas.localizedField("GUIDE_TITLE_VALSHARAH_NIGHTMARE_LINES"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_VALSHARAH_NIGHTMARE_LINES"), completionFlag = { id = 47863 },
            text = atlas.localizedField("GUIDE_961_VALSHARAH_NIGHTMARE_LINES_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_961_VALSHARAH_NIGHTMARE_LINES_TEXT") },
        { key = "Kun-Lai Summit · Endless Halls", title = atlas.localizedField("GUIDE_TITLE_KUN_LAI_SUMMIT_ENDLESS_HALLS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_KUN_LAI_SUMMIT_ENDLESS_HALLS"), completionFlag = { id = 47881 },
            text = atlas.localizedField("GUIDE_961_KUN_LAI_SUMMIT_ENDLESS_HALLS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_961_KUN_LAI_SUMMIT_ENDLESS_HALLS_TEXT") },
        { key = "Deadwind Pass · Forgotten Crypt", title = atlas.localizedField("GUIDE_TITLE_DEADWIND_PASS_FORGOTTEN_CRYPT"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEADWIND_PASS_FORGOTTEN_CRYPT"), completionFlag = { id = 47885 },
            text = atlas.localizedField("GUIDE_961_DEADWIND_PASS_FORGOTTEN_CRYPT_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_961_DEADWIND_PASS_FORGOTTEN_CRYPT_TEXT") },
    },
}

-- https://warcraft-secrets.com/guides/secrets-of-azeroth-world-event
-- https://www.wowhead.com/guide/world-events/secrets-of-azeroth
-- https://warcraft.wiki.gg/wiki/Second_Booster_Part
-- https://warcraft-secrets.com/guides/guest-relations-world-event
-- https://www.wowhead.com/quest=84393/da-stick-of-revealing
-- https://www.wowhead.com/item=210022/mimirons-jumpjets (component tracking flags)
atlas.mountGuides[1813] = { spell = 424082,
    points = {
        { map = 2112, x = .476, y = .482, npc = 206864, displayID = 113479, npcName = npcNames[206864][1], englishNpcName = npcNames[206864][2], boss = atlas.localizedField("GUIDE_NPC_206864_ROASTED_RAM"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_206864_ROASTED_RAM") },
        { map = 2022, x = .566, y = .203, boss = atlas.localizedField("GUIDE_SECRET_ANCIENT_LEVER"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_ANCIENT_LEVER") },
        { map = 2022, x = .577, y = .238, boss = atlas.localizedField("GUIDE_SECRET_ANCIENT_LEVER"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_ANCIENT_LEVER") },
        { map = 2022, x = .571, y = .256, boss = atlas.localizedField("GUIDE_SECRET_ANCIENT_LEVER"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_ANCIENT_LEVER") },
        { map = 2022, x = .546, y = .204, boss = atlas.localizedField("GUIDE_SHARED_TORCH_PYRRETH"), englishBoss = atlas.localeText("enUS", "GUIDE_SHARED_TORCH_PYRRETH") },
        { map = 210, x = .594, y = .790, npc = 210398, displayID = 111976, npcName = npcNames[210398][1], englishNpcName = npcNames[210398][2], boss = atlas.localizedField("GUIDE_NPC_210398_JAGUERO_ISLE_BRAZIERS"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_210398_JAGUERO_ISLE_BRAZIERS") },
        { map = 77, x = .501, y = .262, boss = atlas.localizedField("GUIDE_SECRET_SECOND_BOOSTER_PART"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_SECOND_BOOSTER_PART") },
        { map = 17, x = .5484, y = .5217, boss = atlas.localizedField("GUIDE_SECRET_THIRD_BOOSTER_PART"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_THIRD_BOOSTER_PART") },
        { map = 2112, x = .3642, y = .6220, boss = atlas.localizedField("GUIDE_SECRET_EMPOWERED_ARCANE_FORGE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_EMPOWERED_ARCANE_FORGE") },
        { map = 71, x = .620, y = .515, boss = atlas.localizedField("GUIDE_SECRET_HISTORIC_TALES"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_HISTORIC_TALES") },
        { map = 71, x = .621, y = .518, boss = atlas.localizedField("GUIDE_SECRET_RED_HAIR"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_RED_HAIR") },
        { map = 71, x = .640, y = .517, boss = atlas.localizedField("GUIDE_SECRET_VULPERA_CLUE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_VULPERA_CLUE") },
        { map = 71, x = .637, y = .480, boss = atlas.localizedField("GUIDE_SECRET_STRANGE_TORCH"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_STRANGE_TORCH") },
        { map = 71, x = .373, y = .789, boss = atlas.localizedField("GUIDE_SECRET_BRAZIER_RUINS_ULDUM"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_BRAZIER_RUINS_ULDUM") },
        { map = 71, x = .630, y = .502, npc = 226683, displayID = 120920, npcName = npcNames[226683][1], englishNpcName = npcNames[226683][2], boss = atlas.localizedField("GUIDE_NPC_226683_CELEBRATION_PAVILION"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_226683_CELEBRATION_PAVILION") },
        { map = 71, x = .632, y = .524, npc = 226684, displayID = 120921, npcName = npcNames[226684][1], englishNpcName = npcNames[226684][2], boss = atlas.localizedField("GUIDE_NPC_226684_LEEROYS_CHICKEN"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_226684_LEEROYS_CHICKEN") },
        { map = 71, x = .351, y = .782, boss = atlas.localizedField("GUIDE_SECRET_RUINS_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_RUINS_ENTRANCE") },
        { map = 2112, x = .474, y = .466, npc = 185562, displayID = 106448, npcName = npcNames[185562][1], englishNpcName = npcNames[185562][2], boss = atlas.localizedField("GUIDE_NPC_206864_ROASTED_RAM"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_206864_ROASTED_RAM") },
        { map = 71, x = .632, y = .522, npc = 158192, displayID = 57227, npcName = npcNames[158192][1], englishNpcName = npcNames[158192][2], boss = atlas.localizedField("GUIDE_NPC_158192_CHICKEN_STALL"), englishBoss = atlas.localeText("enUS", "GUIDE_NPC_158192_CHICKEN_STALL") },
    },
    questRoutes = {
        entry = "questProgress", toy = { item = 208092, quality = 3, name = atlas.localizedField("GUIDE_SHARED_TORCH_PYRRETH"), englishName = atlas.localeText("enUS", "GUIDE_SHARED_TORCH_PYRRETH"),
            icon = "Interface\\Icons\\inv_misc_1h_torchbearersflame_b_01_blue" },
        branches = {
            { name = atlas.localizedField("GUIDE_SECRET_SECRETS_AZEROTH"), englishName = atlas.localeText("enUS", "GUIDE_SECRET_SECRETS_AZEROTH"), rewardQuest = atlas.acquisitionNotes[1813].quest },
            { name = atlas.localizedField("GUIDE_SECRET_ANNIVERSARY_TANARIS"), englishName = atlas.localeText("enUS", "GUIDE_SECRET_ANNIVERSARY_TANARIS"), rewardQuest = {
                id = 84393, account = true, name = atlas.localizedField("GUIDE_SECRET_DA_STICK_REVEALING"), englishName = atlas.localeText("enUS", "GUIDE_SECRET_DA_STICK_REVEALING") } },
        },
        sections = {
            { branch = 1, progressQuest = { id = 77281, account = true, point = 18 } },
            { branch = 1, progressQuest = { id = 77282, account = true, point = 5 } },
            { branch = 2, progressQuest = { id = 84143, account = true, point = 15 } },
            { branch = 2, progressQuest = { id = 84144, account = true, point = 16 } },
            { branch = 2, progressQuest = { id = 84419, account = true, point = 16 } },
            { branch = 2, progressQuest = { id = 84393, account = true, point = 17 } },
        },
    },
    sections = {
        { key = "Torch · option 1: Secrets of Azeroth", title = atlas.localizedField("GUIDE_TITLE_TORCH_OPTION_1_SECRETS_AZEROTH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TORCH_OPTION_1_SECRETS_AZEROTH"), completionFlag = { id = 77282, account = true },
            text = atlas.localizedField("GUIDE_1813_TORCH_OPTION_1_SECRETS_AZEROTH_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1813_TORCH_OPTION_1_SECRETS_AZEROTH_TEXT") },
        { key = "Torch · option 2: Anniversary in Tanaris", title = atlas.localizedField("GUIDE_TITLE_TORCH_OPTION_2_ANNIVERSARY_TANARIS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_TORCH_OPTION_2_ANNIVERSARY_TANARIS"), completionFlag = { id = 84393, account = true },
            text = atlas.localizedField("GUIDE_1813_TORCH_OPTION_2_ANNIVERSARY_TANARIS_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1813_TORCH_OPTION_2_ANNIVERSARY_TANARIS_TEXT") },
        { key = "First Booster Part · Jaguero Isle", title = atlas.localizedField("GUIDE_TITLE_FIRST_BOOSTER_PART_JAGUERO_ISLE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIRST_BOOSTER_PART_JAGUERO_ISLE"), completionFlag = { id = 78098 },
            text = atlas.localizedField("GUIDE_1813_FIRST_BOOSTER_PART_JAGUERO_ISLE_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1813_FIRST_BOOSTER_PART_JAGUERO_ISLE_TEXT") },
        { key = "Second Booster Part · Felwood", title = atlas.localizedField("GUIDE_TITLE_SECOND_BOOSTER_PART_FELWOOD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SECOND_BOOSTER_PART_FELWOOD"), completionFlag = { id = 78099 },
            text = atlas.localizedField("GUIDE_1813_SECOND_BOOSTER_PART_FELWOOD_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1813_SECOND_BOOSTER_PART_FELWOOD_TEXT") },
        { key = "Third Booster Part · The Dark Portal", title = atlas.localizedField("GUIDE_TITLE_THIRD_BOOSTER_PART_DARK_PORTAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_THIRD_BOOSTER_PART_DARK_PORTAL"), completionFlag = { id = 78100 },
            text = atlas.localizedField("GUIDE_1813_THIRD_BOOSTER_PART_DARK_PORTAL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1813_THIRD_BOOSTER_PART_DARK_PORTAL_TEXT") },
        { key = "Assembly · Valdrakken", title = atlas.localizedField("GUIDE_TITLE_ASSEMBLY_VALDRAKKEN"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ASSEMBLY_VALDRAKKEN"), completionMount = 1813,
            text = atlas.localizedField("GUIDE_1813_ASSEMBLY_VALDRAKKEN_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1813_ASSEMBLY_VALDRAKKEN_TEXT") },
    },
}

-- The route lists use the same coordinate links as the individual guide steps.
local function addSearchRoutes(guide, map, target, englishTarget, groups)
    local zone = atlas.sourceUiMaps[map]
    for _, group in ipairs(groups) do
        local links = {}
        for _, coordinates in ipairs(group.coordinates) do
            local index = #guide.points + 1
            guide.points[index] = {
                map = map, x = coordinates[1], y = coordinates[2],
                place = zone[1], englishPlace = zone[2], boss = target, englishBoss = englishTarget,
            }
            links[#links + 1] = ("{point:%d}"):format(index)
        end
        local markers = table.concat(links, "    ")
        guide.sections[#guide.sections + 1] = {
            key = group.key, titleMap = group.titleMap, title = group.title, englishTitle = group.englishTitle,
            text = markers, englishText = markers,
        }
    end
end

-- https://www.wowhead.com/guide/grey-riding-camel-mount (50 spawn points in Cataclysm Uldum)
-- https://warcraft-secrets.com/guides/grey-riding-camel
-- https://www.wowhead.com/spell=93269/dormus-rage
do
    local guide = { spell = 88750,
        points = {
            { map = 1527, x = .559, y = .351, npc = 162419, displayID = 27756,
                npcName = npcNames[162419][1], englishNpcName = npcNames[162419][2], place = atlas.localizedField("GUIDE_SHARED_RAMKAHEN"), englishPlace = atlas.localeText("enUS", "GUIDE_SHARED_RAMKAHEN") },
            { map = 69, x = .690, y = .730, approximate = true, npc = 50245, displayID = 33949,
                npcName = npcNames[50245][1], englishNpcName = npcNames[50245][2] },
        },
        sections = {
            { key = "cataclysm-uldum", title = atlas.localizedField("GUIDE_TITLE_SWITCH_CATACLYSM_ULDUM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SWITCH_CATACLYSM_ULDUM"),
                text = atlas.localizedField("GUIDE_SECRET_SWITCH_CATACLYSM_ULDUM_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_SECRET_SWITCH_CATACLYSM_ULDUM_TEXT") },
            { key = "figurines", title = atlas.localizedField("GUIDE_TITLE_FIND_REAL_FIGURINE"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_FIND_REAL_FIGURINE"),
                text = atlas.localizedField("GUIDE_SECRET_FIND_REAL_FIGURINE_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_SECRET_FIND_REAL_FIGURINE_TEXT") },
        },
    }
    addSearchRoutes(guide, 249, atlas.localizedField("GUIDE_SECRET_MYSTERIOUS_CAMEL_FIGURINE"), atlas.localeText("enUS", "GUIDE_SECRET_MYSTERIOUS_CAMEL_FIGURINE"), {
        { key = "north", title = atlas.localizedField("GUIDE_TITLE_ULDUM_NORTH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUM_NORTH"), coordinates = {
            { .5047, .3154 }, { .5223, .2804 }, { .4524, .1604 }, { .3432, .1963 }, { .3438, .2127 },
            { .3368, .2538 }, { .3323, .2809 }, { .2990, .2490 }, { .2985, .2045 },
        } },
        { key = "west", title = atlas.localizedField("GUIDE_TITLE_ULDUM_WEST_SOUTHWEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUM_WEST_SOUTHWEST"), coordinates = {
            { .3196, .4529 }, { .3273, .4763 }, { .2540, .5107 }, { .2444, .5996 }, { .2209, .6406 },
            { .2559, .6589 }, { .2627, .6509 }, { .2851, .6374 }, { .3061, .6050 }, { .3042, .6267 },
            { .3099, .6637 }, { .3098, .6752 }, { .3150, .6926 }, { .3321, .7204 }, { .3327, .6778 },
            { .3320, .6283 }, { .3308, .6013 }, { .3713, .6408 }, { .3828, .6070 }, { .3849, .5493 },
        } },
        { key = "center", title = atlas.localizedField("GUIDE_TITLE_ULDUM_CENTRAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUM_CENTRAL"), coordinates = {
            { .4084, .4975 }, { .3997, .4500 }, { .4010, .4340 }, { .4016, .3841 }, { .4625, .4458 },
            { .4817, .4640 }, { .5180, .4934 }, { .5103, .5080 }, { .5048, .5065 }, { .5147, .5116 },
            { .5214, .5121 },
        } },
        { key = "south", title = atlas.localizedField("GUIDE_TITLE_ULDUM_SOUTH_COAST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUM_SOUTH_COAST"), coordinates = {
            { .5192, .7081 }, { .5042, .7222 }, { .5024, .7367 }, { .4913, .7591 }, { .4728, .7669 },
            { .5114, .7979 }, { .7344, .7361 },
        } },
        { key = "east", title = atlas.localizedField("GUIDE_TITLE_ULDUM_EAST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_ULDUM_EAST"), coordinates = {
            { .6987, .5813 }, { .7202, .4388 }, { .6466, .3027 },
        } },
    })
    guide.sections[#guide.sections + 1] = {
        key = "dormus", title = atlas.localizedField("GUIDE_TITLE_DEFEAT_DORMUS_FERALAS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_DEFEAT_DORMUS_FERALAS"), completionMount = 400,
        text = atlas.localizedField("GUIDE_SECRET_DEFEAT_DORMUS_FERALAS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_SECRET_DEFEAT_DORMUS_FERALAS_TEXT"),
    }
    atlas.mountGuides[400] = guide
end

-- https://www.wowhead.com/guide/reins-of-the-long-forgotten-hippogryph-mount
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Long-Forgotten_Hippogryph
-- https://github.com/kemayo/wow-handynotes-longforgottenhippogryph/blob/6b78c61e605f69744db5c3bfa46506ed114d13af/nodes.lua (Azsuna and Oceanus Cove locations)
do
    local guide = { spell = 215159, points = {},
        sections = {
            { key = "crystal-hunt", title = atlas.localizedField("GUIDE_TITLE_HOW_FIND_FIVE_CRYSTALS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_HOW_FIND_FIVE_CRYSTALS"),
                text = atlas.localizedField("GUIDE_SECRET_HOW_FIND_FIVE_CRYSTALS_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_SECRET_HOW_FIND_FIVE_CRYSTALS_TEXT") },
            { key = "crystal-reset", title = atlas.localizedField("GUIDE_TITLE_WHEN_RESTART"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_WHEN_RESTART"),
                text = atlas.localizedField("GUIDE_SECRET_WHEN_RESTART_TEXT"),
                englishText = atlas.localeText("enUS", "GUIDE_SECRET_WHEN_RESTART_TEXT") },
        },
    }
    addSearchRoutes(guide, 630, atlas.localizedField("OBJECT_251168"), atlas.localeText("enUS", "OBJECT_251168"), {
        { key = "west", title = atlas.localizedField("GUIDE_TITLE_AZSUNA_WEST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_AZSUNA_WEST"), coordinates = {
            { .2990, .2655 }, { .3030, .2395 }, { .2985, .3587 }, { .3491, .1715 }, { .3480, .3530 },
            { .3460, .3570 }, { .3500, .2200 }, { .3572, .2507 }, { .3660, .1220 }, { .3600, .2300 },
            { .3560, .3780 }, { .3600, .3600 }, { .3700, .2175 }, { .3750, .3290 }, { .3869, .0931 },
            { .4030, .3280 }, { .4055, .3760 }, { .4072, .3590 }, { .4140, .3100 }, { .4150, .3100 },
        } },
        { key = "north", title = atlas.localizedField("GUIDE_TITLE_AZSUNA_NORTH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_AZSUNA_NORTH"), coordinates = {
            { .4220, .0850 }, { .4266, .1806 }, { .4550, .1720 }, { .4655, .0536 }, { .4656, .0853 },
            { .4690, .1775 }, { .4710, .2580 }, { .4900, .0800 }, { .4940, .2400 }, { .4939, .2770 },
            { .5050, .1640 }, { .5050, .2030 }, { .5240, .1340 }, { .5229, .2510 }, { .5336, .2608 },
            { .5433, .2603 }, { .5410, .2760 },
        } },
        { key = "central", title = atlas.localizedField("GUIDE_TITLE_AZSUNA_CENTRAL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_AZSUNA_CENTRAL"), coordinates = {
            { .4300, .2800 }, { .4542, .4542 }, { .4720, .3300 }, { .4888, .4561 }, { .4930, .3150 },
            { .5000, .3310 }, { .5140, .3760 }, { .5215, .3185 }, { .5296, .3594 }, { .5370, .2805 },
            { .5308, .3603 }, { .5480, .2800 }, { .5450, .3350 },
        } },
        { key = "south", title = atlas.localizedField("GUIDE_TITLE_AZSUNA_SOUTH"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_AZSUNA_SOUTH"), coordinates = {
            { .4220, .6230 }, { .4410, .5980 }, { .4500, .5360 }, { .4690, .4900 }, { .4658, .5360 },
            { .4730, .6190 }, { .4800, .4800 }, { .4805, .5270 }, { .4857, .5728 }, { .4930, .5055 },
            { .4918, .5354 }, { .4967, .5535 }, { .4928, .5803 }, { .5073, .4989 }, { .5048, .5699 },
            { .5100, .6500 }, { .5100, .7500 }, { .5180, .5760 }, { .5270, .5790 }, { .5200, .7100 },
            { .5361, .6336 }, { .5485, .5225 },
        } },
        { key = "northeast", title = atlas.localizedField("GUIDE_TITLE_AZSUNA_NORTHEAST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_AZSUNA_NORTHEAST"), coordinates = {
            { .5555, .1030 }, { .5590, .2940 }, { .5556, .3272 }, { .5600, .1200 }, { .5690, .3884 },
            { .5692, .2600 }, { .5740, .1679 }, { .5750, .2660 }, { .5700, .3100 }, { .5822, .2465 },
            { .5975, .2784 }, { .5970, .3770 }, { .5906, .3748 }, { .5930, .3830 }, { .6000, .1700 },
            { .6010, .3500 }, { .6110, .3040 }, { .6190, .3090 }, { .6225, .3590 }, { .6400, .3400 },
            { .6540, .2950 }, { .6540, .3840 }, { .6770, .3280 }, { .6700, .3370 }, { .6820, .2430 },
        } },
        { key = "southeast", title = atlas.localizedField("GUIDE_TITLE_AZSUNA_SOUTHEAST"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_AZSUNA_SOUTHEAST"), coordinates = {
            { .5500, .5500 }, { .5598, .4282 }, { .5600, .4000 }, { .5769, .4231 }, { .5881, .4502 },
            { .6020, .5460 }, { .6040, .4670 }, { .6000, .4900 }, { .6010, .5320 }, { .6160, .4010 },
            { .6230, .4050 }, { .6265, .5246 }, { .6220, .5470 }, { .6338, .4614 }, { .6348, .5400 },
            { .6400, .3900 }, { .6550, .4240 }, { .6515, .5082 }, { .6700, .4600 }, { .6710, .5200 },
        } },
    })
    addSearchRoutes(guide, 632, atlas.localizedField("OBJECT_251168"), atlas.localeText("enUS", "OBJECT_251168"), {
        { key = "oceanus", titleMap = 632, title = atlas.sourceUiMaps[632][1], englishTitle = atlas.sourceUiMaps[632][2], coordinates = {
            { .4583, .3076 }, { .5089, .7734 }, { .8113, .8155 },
        } },
    })
    guide.sections[#guide.sections + 1] = {
        key = "hippogryph", title = atlas.localizedField("GUIDE_TITLE_RECEIVE_REINS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RECEIVE_REINS"), completionMount = 802,
        text = atlas.localizedField("GUIDE_SECRET_RECEIVE_REINS_TEXT"),
        englishText = atlas.localeText("enUS", "GUIDE_SECRET_RECEIVE_REINS_TEXT"),
    }
    atlas.mountGuides[802] = guide
end

-- https://www.wowhead.com/dungeon-journal/plaguefall
-- https://www.wowhead.com/news/help-your-friends-obtain-the-slime-serpent-instance-share-discovered-for-the-321941 (return teleporter and boss requirements)
-- https://warcraft.wiki.gg/wiki/Slime_Serpent (serpent location)
atlas.mountGuides[1445] = { spell = 346141,
    points = {
        { map = 1536, x = .593, y = .648, boss = atlas.localizedField("GUIDE_SECRET_PLAGUEFALL_ENTRANCE"), englishBoss = atlas.localeText("enUS", "GUIDE_SECRET_PLAGUEFALL_ENTRANCE") },
        { map = 1674, x = .520, y = .700, approximate = true, npc = 158626, displayID = 97160,
            npcName = npcNames[158626][1], englishNpcName = npcNames[158626][2] },
    },
    sections = {
        { key = "solo-plaguefall", title = atlas.localizedField("GUIDE_TITLE_SOLO_PLAGUEFALL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SOLO_PLAGUEFALL"),
            text = atlas.localizedField("GUIDE_1445_SOLO_PLAGUEFALL_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1445_SOLO_PLAGUEFALL_TEXT") },
        { key = "pet-serpent", title = atlas.localizedField("GUIDE_TITLE_RETURN_DOMINAS_PLATFORM"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_RETURN_DOMINAS_PLATFORM"), completionMount = 1445,
            text = atlas.localizedField("GUIDE_1445_RETURN_DOMINAS_PLATFORM_TEXT"),
            englishText = atlas.localeText("enUS", "GUIDE_1445_RETURN_DOMINAS_PLATFORM_TEXT"),
        },
    },
}
