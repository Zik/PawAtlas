local _, atlas = ...

-- Reference names are bilingual. A partial third translation uses English game fallbacks.
local useEnglishNames = atlas.getLocale() ~= "ruRU" and atlas.getLocale() ~= "enUS"

-- Blizzard Game Data: is_repeatable with a direct mount reward. Only a
-- personal turn-in proves this milestone, never a recurring loot/reset flag.
atlas.repeatableMountRewards = {
    [32617] = true, -- Bone-White Primal Raptor (mount 537, item 94290)
}

-- Blizzard UiMap child/parent pairs, and the journal's named Ardenweald subzone.
atlas.sourceAddressParts = {
    { parent = "Остров Дорн", englishParent = "Isle of Dorn", child = "Дорногал", englishChild = "Dornogal",
        parentMap = 2248, childMap = 2339 },
    { parent = "Аз-Кахет", englishParent = "Azj-Kahet", child = "Город Нитей", englishChild = "City of Threads",
        parentMap = 2255, childMap = 2213 },
    { parent = "Расколотые острова", englishParent = "Broken Isles", child = "Даларан", englishChild = "Dalaran",
        parentMap = 619, childMap = 627 },
    { parent = "Арденвельд", englishParent = "Ardenweald", child = "Чащоба Туманной Завесы", englishChild = "Mistveil Tangle" },
}

-- https://www.wowhead.com/quest=92082/someone-like-me
-- https://www.wowhead.com/npc=245344/zoturu
atlas.questMountRewards[1482] = { spell = 353264,
    quests = { { id = 92082, account = true, hideQuestProgress = true, name = "Родственные души", englishName = "Someone Like Me", item = 186639, givers = { 245344 },
        rewardItem = { item = 186639, name = "Техноглайдер попечителя картеля Зи", englishName = "Xy Trustee's Gearglider",
            icon = "Interface\\Icons\\inv_brokermount_light", quality = 4 },
    } },
    journalDetail = { spell = 353264, kind = "Квест", replacesKind = "Добыча",
        replacesSource = { "Источник: [ДАННЫЕ ИЗЪЯТЫ]", "Source: [REDACTED]" },
        source = atlas.localizedField("CATALOG_SOURCE_QUEST_QUEST_92082"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_QUEST_QUEST_92082"),
    },
}
-- Both rewards are turned in to the same Zo'turu outside the raid.
atlas.questGiverWaypoints[92082] = atlas.questGiverWaypoints[91487]

-- The final quest uses the adult Kua'fon at the verified Zuldazar waypoint.
-- https://www.wowhead.com/quest=50944/down-but-not-out
atlas.questMountRewards[1043].quests[1].givers = { 135744 }

-- Time to Fly is offered automatically. These are the quest turn-in NPCs.
-- https://www.wowhead.com/quest=75874/time-to-fly
-- https://www.wowhead.com/quest=75877/time-to-fly
atlas.questInteractionWaypoints[75874] = { { map = 1165, x = .458, y = .362, npc = 122696, faction = "Horde" } }
atlas.questInteractionWaypoints[75877] = { { map = 1161, x = .696, y = .130, npc = 142073, faction = "Alliance" } }
atlas.questGiverNames[122696] = { name = "Дрессировщик Калатак", englishName = "Beast Handler Kalatak" }
atlas.questGiverNames[142073] = { name = "Лейла Стаффорд", englishName = "Leila Stafford" }

-- At rank 20 the active Nazjatar companion offers the reward while following the player.
-- https://warcraft.wiki.gg/wiki/Wild_Tame
-- https://warcraft.wiki.gg/wiki/Good_Girl
atlas.questMountRewards[1255].quests[1].givers = { 149804 }
atlas.questMountRewards[1255].quests[1].rewardItem = { item = 169200, name = "Коралловый морской варан",
    englishName = "Deepcoral Snapdragon", icon = "Interface\\Icons\\inv_snapdragonmount03", quality = 4 }
atlas.questMountRewards[1256].quests[1].givers = { 150209 }
atlas.questGiverNames[150209] = { name = "Нери Остроерш", englishName = "Neri Sharpfin" }
atlas.questMountRewards[1256].quests[1].rewardItem = { item = 169199, name = "Морской варан из леса водорослей",
    englishName = "Snapdragon Kelpstalker", icon = "Interface\\Icons\\inv_snapdragonmount02", quality = 4 }

-- https://www.wowhead.com/quest=64202/gotta-hand-it-to-ya
-- The five flags mark rings placed on the hand in the Rift.
-- https://github.com/kemayo/wow-handynotes-shadowlandstreasures/blob/main/zones/Maw.lua#L894-L917
atlas.questMountRewards[1503] = { spell = 354354,
    quests = { { id = 64202, name = "Рука помощи", englishName = "Gotta Hand It To Ya", item = 186713, givers = { 179572 } } },
    progressQuests = {}, -- Rings are tracked separately in the walkthrough.
    journalDetail = { spell = 354354, kind = "Квест", replacesKind = "Добыча", alternateKind = "Журнал",
        replacesSource = { "Зона: Утроба", "Zone: The Maw" },
        source = atlas.localizedField("CATALOG_HAND_OF_NILGANIHMAHT"),
        englishSource = atlas.localeText("enUS", "CATALOG_HAND_OF_NILGANIHMAHT"),
    },
}
atlas.questGiverNames[179572] = { name = "Рука Нилганихмата", englishName = "Hand of Nilganihmaht" }
atlas.questGiverWaypoints[64202] = { { map = 1543, x = .2550, y = .3680, npc = 179572 } }

-- https://www.wowhead.com/quest=64292/maelie-the-wanderer
atlas.questMountRewards[1511].journalDetail = {
    spell = 354362, replacesKind = "Добыча", alternateKind = "Квест", kind = "Квест",
    replacesSource = { "Зона: Кортия", "Zone: Korthia" },
    source = atlas.localizedField("CATALOG_SOURCE_QUEST_QUEST_64292_NZONE_KORTHIA"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_QUEST_QUEST_64292_NZONE_KORTHIA"),
}

-- One-time prerequisites of the exact reward quests, keyed by the final quest ID.
-- ATT Retail sourceQuests, bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2, and Wowhead quest series.
-- Required parallel quests in the tracked chains. The key is the next checkpoint.
-- Each column is one path; a list inside a path is a set of concurrent quests.
-- https://github.com/ATTWoWAddon/AllTheThings/tree/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories
-- https://github.com/Breeni/BtWQuestsDragonflight/blob/mainline/10.2.5.lua
atlas.questParallelBranches = {
    [30138] = { { 30135 }, { 30136 }, { 30137 } },
    [32400] = { { 32336 }, { 32337 }, { 32338 } },
    [45354] = { { 45845 }, { 45846 }, { 45847 } },
    [46241] = { { 46238 }, { 46239 }, { 46240 } },
    [47311] = { { 47259 }, { 48527 } },
    [51990] = { { 47311 }, { 47272 }, { 47312 } },
    [47418] = { { 51990 }, { 51998 } },
    [58180] = { { 58176 }, { 58177 }, { 58179 } },
    [58421] = { { 58325, 58372 }, { 58326 }, { 58337 } },
    [58440] = { { 58421, 60673 }, { 58424 }, { 58428 } },
    [58939] = { { 58937 }, { 58938 } },
    [60193] = { { 60190 }, { 60191 }, { 60192 } },
    [63484] = { { 63482 }, { 63483 } },
    [63487] = { { 63485, 63522 }, { 63486, 63519 } },
    [65848] = { { 65844 }, { 65845 }, { 65846 } },
    [66001] = { { 65998 }, { 65999 }, { 66000 } },
    [66258] = { { 66242 }, { 66256 }, { 66257 } },
    [66660] = { { 66028, { 66030, 66031 }, 66032, 66033, { 66035, 66036 }, 70373, 66037 }, { 66029 } },
    [73199] = { { 73197 }, { 73198 } },
    [74542] = { { 74538 }, { 74539 }, { 74540 } },
    [78182] = { { 78180 }, { 78181 } },
    [78185] = { { 78183 }, { 78184 } },
    [78188] = { { 78186 }, { 78187 } },
    [85002] = { { 84998 }, { 85001 } },
    [85186] = { { 85184 }, { 85185 } },
    [88919] = { { 88929 }, { 88930 } },
    [92136] = { { 86843 }, { 86844 } },
}

do
    local netherwing = { 10804, 10811, 10814, 10836, 10837, 10854, 10858, { 10866, 10872 }, { 10870, 10871 },
        11012, 11013, 11014, 11053, 11084, 11092, 11107, 11108 }
    local cloudSerpent = { 30134, 30135, 30136, 30137, 30138, { 30139, 30140, 30141 }, 30142 }
    local dreadInfiltrators = { 46103 }
    -- The class-specific summons are alternatives. Both artifact routes are required.
    local ghostlands = { { 63479, 65652 }, 63480, 63481, 63482, 63483, 63484, 63485, 63486, 63522, 63519,
        63487, 63488, 63489 }
    local progress = {
        [11109] = netherwing, [11110] = netherwing, [11111] = netherwing,
        [11112] = netherwing, [11113] = netherwing, [11114] = netherwing,
        [13906] = { 13850, 13887 },
        [24915] = { 24545, 24743, 24547, 24749, 24756, 24757, 24548, 24549, 24914 },
        [25371] = { 25477 },
        [29034] = { 29032 },
        -- The egg colours share the Pandaria intro, independently of reputation and flight training.
        [30188] = cloudSerpent, [31810] = cloudSerpent, [31811] = cloudSerpent,
        [31277] = { 31266 },
        [32399] = { 32412, 32413, 32398 },
        [32455] = { 32336, 32337, 32338, 32400, 32401 },
        -- The dedicated class mount sequences follow the class and Broken Shore campaigns.
        [45354] = { 45844, 45845, 45846, 45847 },
        [45372] = { 44719, 45417, 45420 },
        [45770] = { 46069, { 46070, 94847 }, 46071, { 46083, 91618 }, 46074 },
        [45789] = { 45788 },
        [46089] = dreadInfiltrators, [46178] = dreadInfiltrators,
        [46207] = { 46208 },
        [46243] = { 46237, { 46238, 94850 }, 46239, 46240, 46241, 46242 },
        [46334] = { 46333 },
        [46337] = { 46336 },
        [46350] = { 46353, 46341, 46342, 46343, 46344, 46346, 46347, 46348, 46349 },
        [46792] = { 46791 },
        [55622] = { 55608, 54086, 54929, 55373, 55697, 54922, 56168, 54083, 56175, 55696, 55753 },
        -- Chapter quests directly leading to each covenant reward.
        [58159] = { 61475, 61479, 58104, 58157, 58158 },
        [58181] = { 58176, 58177, 58179, 58180, 58178, 58182, 58183 },
        [58407] = { 60183, 57729, 57646, 58406 },
        -- Avarice through Mirror, Mirror...; Return to Sinfall follows the reward.
        [58440] = { 60935, 58842, 58325, 58326, 58337, 58372, 58421, 58424, 58428, 60673 },
        [59020] = { 61756, 61757, 61758, 61759, 61760, 61761, 62391, 58833 },
        [59555] = { 62448 }, -- The House of Eyes begins with Securing the House.
        [60108] = { 60189, 60190, 60191, 60192, 60193, 60194 },
        [61697] = { 58937, 58938, 58939, 58857, 58995, 58997, 61135 },
        [63490] = ghostlands, [65653] = ghostlands,
        [65564] = { 63494, 63498, 63501, 63502, 65563 },
        -- https://github.com/Breeni/BtWQuestsDragonflight/tree/mainline
        [66027] = { 65844, 65845, 65846, 65848, 65847, 65849, 66210, 65850, 65911 },
        -- The two faction-specific quests in Azmerloth each share one checkpoint.
        -- https://legacyofwarcraft.com/db/retail/quests/azmerloth.html
        [66040] = { 66028, 66029, 66030, 66031, 66032, 66033, 66035,
            { { id = 66036, faction = "Alliance" }, { id = 66704, faction = "Horde" } },
            { { id = 70373, faction = "Alliance" }, { id = 70371, faction = "Horde" } },
            66037, 66660, 66038, 66039 },
        [68795] = { 65998, 65999, 66000, 66001, 66114 },
        [70220] = { 66236, 66242, 66256, 66257, 66258, 66259, 66327, 70244, 66329, 66328, 66344 },
        [72512] = { 65901, 65907, 65770, 65761, 65711, 66676 },
        -- Otto's dance and barrel are recorded as hidden completion flags.
        [72738] = {},
        [73199] = { 73197, 73198 },
        [74563] = { 74393, 74538, 74539, 74540, 74542, 74557 },
        [75598] = { 74787 },
        [76318] = { 76317 },
        [76465] = { 76460, 76461, 77195, 76462, 77197, 76463, 77198, 76464 },
        -- https://github.com/Breeni/BtWQuestsDragonflight/blob/mainline/10.2.5.lua
        [78189] = {
            { { id = 78177, faction = "Alliance" }, { id = 78178, faction = "Horde" } },
            78180, 78181, 78182, 78183, 78184, 78185, 78186, 78187, 78188,
        },
        [83722] = { 83627, 83719, 83720, 83721, 84246 },
        [84025] = { 84020, 84021, 84023, 84024 },
        -- Each placed runekey is a distinct hidden flag. The Snapdragon feeding daily resets.
        [85811] = {},
        [86485] = { 86482, 86483, 86484 },
        [86902] = { 86842, 86843, 86844, 92136 },
        [88769] = { 88928, 88929, 88930, 88919, 88942 },
        [88976] = { { id = 88974, name = "Экоустойчивость", englishName = "Eco-Stability" } },
        [90867] = { 90861, 90862 },
        [92899] = { 92895 },
    }
    local questCovenants = {
        [58181] = 1, [61697] = 1, -- Kyrian
        [58407] = 2, [58440] = 2, -- Venthyr
        [58159] = 3, [60108] = 3, -- Night Fae
        [59020] = 4, [59555] = 4, -- Necrolord
    }
    for _, reward in pairs(atlas.questMountRewards) do
        local shared = progress[reward.quests[1].id]
        for _, quest in ipairs(reward.quests) do
            local steps = progress[quest.id]
            if steps then
                quest.progressQuests = steps
                quest.progressIsQuestChain = true
            end
            if questCovenants[quest.id] then reward.covenant = questCovenants[quest.id] end
            if steps ~= shared then shared = nil end
        end
        if shared then reward.progressQuests = shared end
    end
end

-- Both Ghostlands endings award the same mount, with a different quest for Blood Elf paladins.
-- https://www.wowhead.com/item=191566/elusive-emerald-hawkstrider#reward-from-q
for _, quest in ipairs(atlas.questMountRewards[1600].quests) do
    quest.faction, quest.race = "Horde", 10
    if quest.id == 63490 then quest.class = 2 end
    if quest.id == 65653 then quest.excludedClass = 2 end
end


-- The Warning, from Dornogal to the mount reward. ATT Zones.lua, sourceQuests for 85213.
-- https://www.wowhead.com/quest=92405/meet-arator
-- https://www.wowhead.com/item=242715/karroc-swiftwing
atlas.questMountRewards[2550].prerequisites = {
    { id = 92405, name = "Встреча с Аратором", englishName = "Meet Arator", givers = { 250839 } },
    { id = 84996, name = "История Верисы", englishName = "Vereesa's Tale" },
    { id = 84997, name = "То, что может произойти", englishName = "What Might Come" },
    { id = 84998, name = "Вестник Бездны", englishName = "Bringer of the Void" },
    { id = 85001, name = "Будь благословен", englishName = "Blessings Be Upon You" },
    { id = 85002, name = "В Тазавеш", englishName = "Off to Tazavesh" },
    { id = 85011, name = "И где же на К'ареше находится Аллерия Ветрокрылая?", englishName = "Where in K'aresh is Alleria Windrunner?" },
    { id = 85804, name = "Ловушка родительницы", englishName = "The Parent Trap" },
    { id = 85151, name = "В ее тени", englishName = "In Her Shadow" },
    { id = 85155, name = "Клетки не найдется?", englishName = "Do You Have a Spare?" },
    { id = 85184, name = "Кто забрал, тот и хозяин", englishName = "Repossession is Nine-Tenths of the Law" },
    { id = 85185, name = "И эти тоже", englishName = "Those As Well" },
    { id = 85186, name = "Клетка для Аллерии", englishName = "A Cage for Alleria" },
    { id = 85196, name = "Тебя осалили!", englishName = "Tag, You're It" },
    { id = 85212, name = "Проверка силы воли Бездны", englishName = "A Void Test of Wills" },
}
atlas.questGiverNames[250839] = { name = "Оруженосец из ордена Серебряной Длани", englishName = "Silver Hand Squire" }
atlas.questGiverWaypoints[92405] = { { map = 2339, x = .515, y = .458, npc = 250839 } }
atlas.questGiverWaypoints[84996] = { { map = 2248, x = .286, y = .447, npc = 231039 } }
atlas.questGiverWaypoints[84997] = { { map = 2248, x = .266, y = .423, npc = 233252 } }
atlas.questGiverWaypoints[84998] = { { map = 2248, x = .266, y = .423, npc = 233314 } }
atlas.questGiverWaypoints[85001] = { { map = 2248, x = .266, y = .423, npc = 233312 } }
atlas.questGiverWaypoints[85002] = atlas.questGiverWaypoints[85001]
atlas.questGiverWaypoints[85011] = { { map = 2472, x = .601, y = .913, npc = 231266 } }
atlas.questGiverWaypoints[85804] = { { map = 2472, x = .514, y = .198, npc = 234263 } }
atlas.questGiverWaypoints[85151] = { { map = 2371, x = .552, y = .279, npc = 231987 } }
atlas.questGiverWaypoints[85155] = atlas.questGiverWaypoints[85151]
for _, questID in ipairs({ 85184, 85185, 85186, 88974 }) do
    atlas.questGiverWaypoints[questID] = atlas.questGiverWaypoints[88976]
end
atlas.questGiverWaypoints[85196] = { { map = 2371, x = .609, y = .283, npc = 232110 } }
atlas.questGiverWaypoints[85212] = { { map = 2371, x = .608, y = .280, npc = 233885 } }
atlas.sourceNpcDisplayIDs[250839] = 140019 -- https://www.wowhead.com/npc=250839/silver-hand-squire

-- https://www.wowhead.com/quest=77677/some-water
-- The growth timers between these quests are not additional steps.
atlas.questMountRewards[1834].prerequisites = {
    { id = 77677, name = "Воды!..", englishName = "Some Water...", givers = { 209292 } },
    { id = 78398, name = "Порция минералов", englishName = "A Dash of Minerals..." },
    { id = 77697, name = "Правильное питание", englishName = "The Right Food..." },
    { id = 77711, name = "Щепотка магии", englishName = "And a Pinch of Magic" },
}
atlas.questGiverNames[209292] = { name = "Росток", englishName = "Sprout" }
atlas.questGiverWaypoints[77677] = { { map = 2200, x = .4868, y = .6790, npc = 209292 } }
-- https://www.wowhead.com/item=210774/reins-of-the-ochre-dreamtalon
atlas.questMountRewards[1834].quests[1].rewardItem = { item = 210774,
    name = "Поводья охряного ящера из Сна", englishName = "Reins of the Ochre Dreamtalon",
    icon = "Interface\\Icons\\inv_sabretoothraptormount_green", quality = 4 }

-- Retail covenant sanctum upgrade reward groups, checked against ATT
-- bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2 and Blizzard UiMap IDs.
atlas.covenantVariantSources = {
    -- Minimum tiers indexed by covenant ID (Kyrian, Venthyr, Night Fae, Necrolord).
    [1376] = { spell = 312777, item = 181316, tiers = { 3, 1, 5, 1 }, spirit = 178882, achievement = 14858, name = "Проклятие жажды",
        englishName = "Curse of Thirst" },
    [1392] = { spell = 334365, item = 180726, tiers = { 3, 3, 5, 1 }, spirit = 177698, achievement = 14860, name = "Ничего лишнего", englishName = "Bare Necessities",
        chests = { { 356712, "Экстравагантные дары капитана-егеря Корейн", "Hunt-Captain Korayn's Extravagant Tribute" },
            { 356709, "Экстравагантные дары леди Лунной Ягоды", "Lady Moonberry's Extravagant Tribute" } } },
    [1408] = { spell = 336039, item = 181300, tiers = { 2, 3, 5, 1 }, spirit = 178874, achievement = 14853, name = "Все оттенки боли",
        englishName = "All The Colors of the Painbow",
        chests = { { 356697, "Экстравагантные дары Александроса Могрейна", "Alexandros Mograine's Extravagant Tribute" },
            { 356693, "Экстравагантные дары баронессы Вайш", "Baroness Vashj's Extravagant Tribute" } } },
    [1413] = { spell = 336064, item = 181317, tiers = { 4, 3, 5, 1 }, spirit = 178881,
        chests = { { 356728, "Экстравагантные дары Миканикоса", "Mikanikos' Extravagant Tribute" },
            { 356725, "Экстравагантные дары полемарха Адреста", "Polemarch Adrestes' Extravagant Tribute" } } },
}

local venthyrRevendrethSource = { "Ковенант: вентиры\nЗона: Ревендрет", "Covenant: Venthyr\nZone: Revendreth" }
local nightFaeArdenwealdSource = { "Ковенант: ночной народец\nЗона: Арденвельд", "Covenant: Night Fae\nZone: Ardenweald" }
atlas.singleCovenantMountSources = {
    -- https://www.wowhead.com/guide/night-fae-covenant-ardenweald-rewards
    -- https://www.wowhead.com/item=180414/wakeners-runestag
    [1355] = { spell = 332244, item = 180414, covenant = 3, spirit = 177698, tier = 2, grains = 2, replacesSource = nightFaeArdenwealdSource },
    -- https://www.warcraftmounts.com/mount.php?mountid=1251
    [1358] = { spell = 332247, item = 180723, covenant = 3, tier = 5, spirit = 177698, replacesSource = nightFaeArdenwealdSource },
    -- https://www.wowhead.com/news/desires-battle-gargon-mount-found-reward-from-the-countess-at-the-ember-court-321356
    [1387] = { spell = 332949, item = 182209, covenant = 2, tier = 4, replacesSource = venthyrRevendrethSource,
        portraitNpc = 165269,
        map = 1644, place = "Пепельный двор", englishPlace = "Ember Court", boss = "Графиня", englishBoss = "The Countess",
        rewardLine = atlas.localizedField("CATALOG_REWARDLINE_REWARD_CFFFFD200THE_COUNTESS_SUBSTANTIAL_TRIBUTE_R_OR"), englishRewardLine = atlas.localeText("enUS", "CATALOG_REWARDLINE_REWARD_CFFFFD200THE_COUNTESS_SUBSTANTIAL_TRIBUTE_R_OR"),
        condition = atlas.localizedField("CATALOG_CONDITION_BEFORE_THE_COURT_BECOME_BEST_FRIENDS_WITH"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_BEFORE_THE_COURT_BECOME_BEST_FRIENDS_WITH"),
        guaranteed = true },
    -- https://www.warcraftmounts.com/mounts/battlegargonsilessa.php
    [1389] = { spell = 333023, item = 183798, covenant = 2, tier = 3, feature = "TravelPortals", replacesSource = venthyrRevendrethSource,
        map = 1525, place = "Ревендрет", englishPlace = "Revendreth", boss = "Позабытый сундук", englishBoss = "Forgotten Chest",
        condition = atlas.localizedField("CATALOG_CONDITION_REPAIR_A_BROKEN_MIRROR_AND_OPEN_THE"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REPAIR_A_BROKEN_MIRROR_AND_OPEN_THE"),
        trackingCompatible = true },
    -- https://www.wowhead.com/guide/kyrian-path-of-ascension-mad-mortimer-strategies-in-ascension-coliseum-12151
    [1394] = { spell = 334382, item = 180761, covenant = 1, tier = 2, kind = "Добыча",
        -- Ortim opens the three-part Mortimer encounter. Use his model only for the portrait.
        -- https://www.wowhead.com/spell=336374/burning-glob
        portraitNpc = 172101,
        replacesSource = { "Ковенант: кирии\nЗона: Бастион", "Covenant: Kyrian\nZone: Bastion" },
        map = 1707, place = "Элизийская цитадель", englishPlace = "Elysian Hold",
        boss = "Безумный Мортимер", englishBoss = "Mad Mortimer",
        condition = atlas.localizedField("CATALOG_CONDITION_DEFEAT_MAD_MORTIMER_ON_LOYALTY_DIFFICULTY"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_DEFEAT_MAD_MORTIMER_ON_LOYALTY_DIFFICULTY"), guaranteed = true },
}

atlas.covenantVariantVendors = {
    [1] = { npc = 171973, name = "Бинкира", englishName = "Binkiros", map = 1707, x = .316, y = .480, anima = 2500,
        place = "Элизийская цитадель", englishPlace = "Elysian Hold" },
    [2] = { npc = 164966, name = "Темель", englishName = "Temel", map = 1525, x = .280, y = .430, anima = 5000,
        place = "Ревендрет", englishPlace = "Revendreth",
        reputation = { id = 2445, name = "Пепельный двор", englishName = "The Ember Court" },
        alternate = { npc = 172531, map = 1699, x = .588, y = .800, place = "Грехопад", englishPlace = "Sinfall" } },
    [4] = { npc = 159238, name = "Аттикус", englishName = "Atticus", map = 1698, x = .488, y = .150, anima = 5000,
        place = "Престол Примаса", englishPlace = "Seat of the Primus",
        reputation = { id = 2462, name = "Штопальщики", englishName = "Stitchmasters" } },
}

-- Only the matching source needs this upgrade. A conductor may be used by another player.
-- https://warcraft.wiki.gg/wiki/Anima_Conductor
-- https://www.wowhead.com/guide/night-fae-covenant-transportation-network-marasmius
atlas.sanctumRequirements = {
    [1310] = { spell = 332882, route = "loot", covenant = 2, feature = "AnimaDiversion", tier = 1, summon = true },
    [1370] = { spell = 332466, route = "loot", covenant = 4, feature = "AnimaDiversion", tier = 3, summon = true },
    [1393] = { spell = 334366, route = "loot", covenant = 3, feature = "AnimaDiversion", tier = 3, summon = true },
    [1395] = { spell = 334386, route = "loot", covenant = 1, feature = "AnimaDiversion", tier = 1 },
    [1411] = { spell = 336045, route = "loot", covenant = 4, feature = "AnimaDiversion", tier = 1, summon = true },
    [1359] = { spell = 332248, route = "purchase", covenant = 3, feature = "TravelPortals", tier = 1 },
    [1429] = { spell = 342667, route = "purchase", covenant = 3, feature = "TravelPortals", tier = 1 },
    [1366] = { spell = 332457, route = "loot", covenant = 4, tier = 2 },
    [1367] = { spell = 332460, route = "achievement", covenant = 4, tier = 5 },
    [1371] = { spell = 332467, route = "achievement", covenant = 4, tier = 5 },
    [1409] = { spell = 336041, route = "profession", covenant = 4, tier = 5 },
    [1401] = { spell = 334408, route = "purchase", covenant = 1, tier = 4 },
    [1402] = { spell = 334409, route = "purchase", covenant = 1, tier = 4 },
}

-- These merchants sell the exact quest reward items. Choosing one free colour
-- in Shattrath or the Arboretum does not grant the other colours.
atlas.questRewardVendors = {
    { npc = 23489, name = "Продавец драконов Харлунк", englishName = "Drake Dealer Hurlunk",
        map = 104, x = .656, y = .859, place = "Долина Призрачной Луны", englishPlace = "Shadowmoon Valley",
        gold = 200, reputation = atlas.localizedField("CATALOG_REPUTATION_NETHERWING"), englishReputation = atlas.localeText("enUS", "CATALOG_REPUTATION_NETHERWING"),
        condition = atlas.localizedField("CATALOG_CONDITION_CLAIM_ONE_NETHERWING_DRAKE_IN_SHATTRATH"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_CLAIM_ONE_NETHERWING_DRAKE_IN_SHATTRATH"),
        items = { [186] = 32857, [187] = 32858, [188] = 32859, [189] = 32860, [190] = 32861, [191] = 32862 },
        exclusiveColours = true },
    { npc = 58414, name = "Сань Рыжая Чешуя", englishName = "San Redscale",
        map = 371, x = .567, y = .443, place = "Нефритовый лес", englishPlace = "The Jade Forest",
        gold = 3000, reputation = atlas.localizedField("CATALOG_REPUTATION_ORDER_OF_THE_CLOUD_SERPENT"), englishReputation = atlas.localeText("enUS", "CATALOG_REPUTATION_ORDER_OF_THE_CLOUD_SERPENT"),
        items = { [448] = 79802, [464] = 85430, [465] = 85429 }, exclusiveColours = true },
    { npc = 10618, name = "Риверн Холодный Ветер", englishName = "Rivern Frostwind",
        map = 83, x = .466, y = .176, place = "Зимние Ключи", englishPlace = "Winterspring",
        gold = 100, reputation = atlas.localizedField("CATALOG_REPUTATION_WINTERSABER_TRAINERS"), englishReputation = atlas.localeText("enUS", "CATALOG_REPUTATION_WINTERSABER_TRAINERS"),
        faction = "Alliance", items = { [55] = 13086 } },
}

-- ATT Standard Zones and WoWthing vendor snapshots at bab4c3d / befe8b4.
do
    local skitterflies = { [1615] = 192761, [1616] = 192762 }
    local ottuks = { [1653] = 201426, [1655] = 201425, [1657] = 198872, [1659] = 200118 }
    local vorquins = { [1683] = 201702, [1684] = 201704, [1685] = 201720, [1686] = 201719 }
    local skitterflyPrice = "5 {item:201401} + 20 {item:193053}"
        .. " + 750 |Hcurrency:2003|h[Припасы Драконьих островов]|h"
    local englishSkitterflyPrice = "5 {item:201401} + 20 {item:193053}"
        .. " + 750 |Hcurrency:2003|h[Dragon Isles Supplies]|h"
    local ottukOffers = {}
    for id in pairs(ottuks) do
        local war = id == 1653 or id == 1655
        local parts, supplies = war and 5 or 2, war and 1000 or 750
        ottukOffers[id] = {
            renown = war and 30 or 25,
            price = ("%d {item:201403} + %d {item:201400} + %d |Hcurrency:2003|h[Припасы Драконьих островов]|h"):format(parts, parts, supplies),
            englishPrice = ("%d {item:201403} + %d {item:201400} + %d |Hcurrency:2003|h[Dragon Isles Supplies]|h"):format(parts, parts, supplies),
        }
    end
    local records = {
        { npc = 187408, name = "Дедушка Баки", englishName = "Granpap Whiskers",
            map = 2022, x = .476, y = .832, place = "Лагерь Драконьей экспедиции", englishPlace = "Dragonscale Basecamp",
            items = skitterflies, renown = 25, reputation = atlas.localizedField("CATALOG_REPUTATION_DRAGONSCALE_EXPEDITION"), englishReputation = atlas.localeText("enUS", "CATALOG_REPUTATION_DRAGONSCALE_EXPEDITION"),
            price = skitterflyPrice, englishPrice = englishSkitterflyPrice },
        { npc = 189226, name = "Каталогизатор Джейкс", englishName = "Cataloger Jakes",
            map = 2022, x = .471, y = .826, place = "Лагерь Драконьей экспедиции", englishPlace = "Dragonscale Basecamp",
            items = skitterflies, renown = 25, reputation = atlas.localizedField("CATALOG_REPUTATION_DRAGONSCALE_EXPEDITION"), englishReputation = atlas.localeText("enUS", "CATALOG_REPUTATION_DRAGONSCALE_EXPEDITION"),
            price = skitterflyPrice, englishPrice = englishSkitterflyPrice },
        { npc = 186462, name = "Татто", englishName = "Tatto",
            map = 2024, x = .132, y = .488, place = "Искара", englishPlace = "Iskaara",
            items = ottuks, offers = ottukOffers, reputation = atlas.localizedField("CATALOG_REPUTATION_ISKAARA_TUSKARR"), englishReputation = atlas.localeText("enUS", "CATALOG_REPUTATION_ISKAARA_TUSKARR") },
        { npc = 193006, name = "Мурик", englishName = "Murik",
            map = 2024, x = .1316, y = .492, place = "Искара", englishPlace = "Iskaara",
            items = ottuks, offers = ottukOffers, reputation = atlas.localizedField("CATALOG_REPUTATION_ISKAARA_TUSKARR"), englishReputation = atlas.localeText("enUS", "CATALOG_REPUTATION_ISKAARA_TUSKARR") },
        { npc = 200559, name = "Трейш", englishName = "Treysh",
            map = 2151, x = .356, y = .595, place = "Запретный край", englishPlace = "The Forbidden Reach",
            items = vorquins, gold = 40,
            alternate = { npc = 198429, map = 2118, x = .453, y = .613, condition = atlas.localizedField("CATALOG_CONDITION_DRACTHYR_STARTING_ZONE_AFTER_CAVALRY_HAS_ITS"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_DRACTHYR_STARTING_ZONE_AFTER_CAVALRY_HAS_ITS") } },
        { npc = 196637, name = "Теталаш", englishName = "Tethalash",
            map = 2112, x = .256, y = .338, place = "Вальдраккен", englishPlace = "Valdrakken",
            items = vorquins, gold = 40 },
    }
    for _, record in ipairs(records) do atlas.questRewardVendors[#atlas.questRewardVendors + 1] = record end
end

-- Retail offers whose journal text omits the location or still names an old route.
atlas.reviewedVendorOffers = {
    -- https://warcraft.wiki.gg/wiki/Reins_of_the_Crimson_Water_Strider
    [488] = { spell = 127271, item = 87791, priceItem = 117397, amount = 100,
        merchants = {
            { npc = 85984, name = "Нат Пэгл", englishName = "Nat Pagle", faction = "Alliance",
                map = 582, x = .538, y = .152, place = "Зашедшая Луна", englishPlace = "Lunarfall" },
            { npc = 85984, name = "Нат Пэгл", englishName = "Nat Pagle", faction = "Horde",
                map = 590, x = .388, y = .730, place = "Ледяные скалы", englishPlace = "Frostwall" },
        },
        condition = atlas.localizedField("CATALOG_CONDITION_REPUTATION_NAT_PAGLE_BEST_FRIEND_UPGRADE_THE"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REPUTATION_NAT_PAGLE_BEST_FRIEND_UPGRADE_THE"),
        native = {
            "Торговец: Нат Пэгл\nЗона: гарнизон: рыбацкая хижина\nФракция: Нат Пэгл – уважение\nЦена: 100|Hitem:117397|h|TINTERFACE\\ICONS\\INV_Misc_Coin_19.blp:0|t|h",
            "Vendor: Nat Pagle\nZone: Garrison: Fishing Shack\nFaction: Nat Pagle - Honored\nCost: 100|Hitem:117397|h|TINTERFACE\\ICONS\\INV_Misc_Coin_19.blp:0|t|h",
        },
    },
    -- https://www.wowhead.com/news/how-to-obtain-the-temperamental-skyclaw-secret-mount-in-dragonflight-330267
    -- https://raw.githubusercontent.com/ATTWoWAddon/AllTheThings/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
    [1674] = { spell = 385738, item = 201454, npc = 190892, map = 2024, x = .190, y = .240,
        name = "Зон'воги", englishName = "Zon'Wogi", place = "Лазурный Простор", englishPlace = "The Azure Span",
        redemption = "barter", rewardIcon = "Interface\\Icons\\inv_foxwyvernmountred", itemCosts = {
            { item = 201422, amount = 20 },
            { item = 201420, amount = 20 },
            { item = 201421, amount = 20 },
        },
        condition = atlas.localizedField("CATALOG_CONDITION_YOU_CAN_BUY_THE_TREATS_AT_THE"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_YOU_CAN_BUY_THE_TREATS_AT_THE"),
        native = { "Торговец: Зон'воги\nЗона: Лазурный Простор", "Vendor: Zon'Wogi\nZone: The Azure Span" } },
    -- Blizzard 24257260 and ATT Holidays: the event journal gives the token price without naming the vendors.
    [1941] = { spell = 427777, item = 210973, priceItem = 49927, amount = 270,
        merchants = atlas.journalVendorCorrections[431].variants,
        condition = atlas.localizedField("CATALOG_CONDITION_WORLD_EVENT_LOVE_IS_IN_THE_AIR"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_WORLD_EVENT_LOVE_IS_IN_THE_AIR"),
        native = {
            "Событие: Любовная лихорадка\nЦена: 270 |Hitem:49927|h|TInterface\\ICONS\\INV_ValentinesCard01.BLP:0|t|h",
            "World Event: Love is in the Air\nCost: 270 |Hitem:49927|h|TInterface\\ICONS\\INV_ValentinesCard01.BLP:0|t|h",
        } },
    -- Blizzard 24201420; ATT Zones (Wrathion) and ExpansionFeatures (Torie). The vendors use separate currencies.
    [1321] = { spell = 316340, item = 174770, individualPrices = true, merchants = {
            { npc = 155496, name = "Гневион", englishName = "Wrathion", map = 1473, x = .462, y = .64,
                place = "Зал Сердца", englishPlace = "Chamber of Heart",
                currency = 1719, amount = 100000, currencyName = "Зараженные реликвии", englishCurrencyName = "Corrupted Mementos",
                condition = atlas.localizedField("CATALOG_CONDITION_ACHIEVEMENT_HACHIEVEMENT_14061_HWE_HAVE_THE_TECHNOLOGY"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_ACHIEVEMENT_HACHIEVEMENT_14061_HWE_HAVE_THE_TECHNOLOGY") },
            { npc = 238138, name = "Тори", englishName = "Torie", map = 2339, x = .344, y = .684,
                place = "Дорногал", englishPlace = "Dornogal", currency = 3149, amount = 20000,
                currencyName = "Потерянные зараженные реликвии", englishCurrencyName = "Displaced Corrupted Mementos" },
        }, native = {
            "Торговец: Гневион\nЗона: Зал Сердца\nЦена: 100 000|Hcurrency:1719|h|TInterface\\ICONS\\Archaeology_5_0_MoguCoin.blp:0|t|h",
            "Vendor: Wrathion\nZone: Chamber of Heart\nCost: 100000|Hcurrency:1719|h|TInterface\\ICONS\\Archaeology_5_0_MoguCoin.blp:0|t|h",
        } },
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/0dd6b075fab29aacadc1fd80550577b3e30d1286/.contrib/.db/standard/02%20-%20Outdoor%20Zones/08%20Broken%20Isles/1%20-%20Dalaran/Vendors.lua#L1653-L1657
    [847] = { spell = 227956, item = 141713, npc = 107109, map = 627, x = .488, y = .135,
        name = "Ксур'иос", englishName = "Xur'ios", place = "Расколотые острова · Даларан", englishPlace = "Broken Isles · Dalaran",
        currency = 1275, amount = 150, currencyName = "Занятная монетка", englishCurrencyName = "Curious Coin",
        condition = atlas.localizedField("CATALOG_CONDITION_STOCK_ROTATES_DAILY"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_STOCK_ROTATES_DAILY"),
        native = { "Торговец: Ксур'иос", "Vendor: Xur'ios" } },
    -- https://www.wowhead.com/item=219391/delvers-dirigible
    -- https://warcraft.wiki.gg/wiki/Ship_It%21
    [2144] = { spell = 446052, item = 219391, npc = 226250, map = 2339, x = .476, y = .450, sinceInterface = 120001,
        name = "Рено Джексон", englishName = "Reno Jackson", place = "Остров Дорн · Дорногал", englishPlace = "Isle of Dorn · Dornogal",
        currency = 2815, amount = 10000, currencyName = "Кристаллы-резонаторы", englishCurrencyName = "Resonance Crystals",
        formerQuest = { id = 81510, name = "Прямо по адресу!", englishName = "Ship It!" },
        native = { 'Задание: "Прямо по адресу!"\nЗона: остров Дорн', "Quest: Ship It!\nZone: Isle of Dorn" } },
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/0dd6b075fab29aacadc1fd80550577b3e30d1286/.contrib/.db/standard/02%20-%20Delves/11%20-%20The%20War%20Within/Delves.lua#L2433-L2437
    [2296] = { spell = 466133, item = 229974, npc = 226250, map = 2339, x = .476, y = .450, sinceInterface = 120001,
        name = "Рено Джексон", englishName = "Reno Jackson", place = "Остров Дорн · Дорногал", englishPlace = "Isle of Dorn · Dornogal",
        currency = 2815, amount = 10000, currencyName = "Кристаллы-резонаторы", englishCurrencyName = "Resonance Crystals",
        formerQuest = { id = 85243, name = "Верните мне шляпу", englishName = "I Want My Hat Back" },
        native = { 'Локальное задание: "Верните мне шляпу"\nЗона: остров Дорн\nЗона: Дорногал',
            "World Quest: I Want My Hat Back\nZone: Isle of Dorn\nZone: Dornogal" } },
    -- https://worldofwarcraft.blizzard.com/en-us/news/24257262
    -- https://www.wowhead.com/item=238051/delvers-mana-skimmer
    [2512] = { spell = 1224048, item = 238051, npc = 226250, map = 2339, x = .476, y = .450, sinceInterface = 120001,
        name = "Рено Джексон", englishName = "Reno Jackson", place = "Остров Дорн · Дорногал", englishPlace = "Isle of Dorn · Dornogal",
        currency = 2815, amount = 10000, currencyName = "Кристаллы-резонаторы", englishCurrencyName = "Resonance Crystals",
        formerQuest = { id = 91782, name = "Изъято!", englishName = "Repossessed!" },
        native = { 'Задание: "Изъято!"\nЗона: остров Дорн', "Quest: Repossessed!\nZone: Isle of Dorn" } },
    -- https://worldofwarcraft.blizzard.com/en-us/news/24257262
    -- https://www.wowhead.com/item=246237/oc91-chariot
    [2604] = { spell = 1241263, item = 246237, npc = 226250, map = 2339, x = .476, y = .450, sinceInterface = 120001,
        name = "Рено Джексон", englishName = "Reno Jackson", place = "Остров Дорн · Дорногал", englishPlace = "Isle of Dorn · Dornogal",
        currency = 2815, amount = 10000, currencyName = "Кристаллы-резонаторы", englishCurrencyName = "Resonance Crystals",
        native = {
            "Торговец: сэр Финли Мрргглтон\nЗона: Дорногал\nЦена: 15 000|Hcurrency:2803|h|TInterface\\ICONS\\INV_Misc_ElvenCoins.blp:0|t|h",
            "Vendor: Sir Finley Mrrgglton\nZone: Dornogal\nCost: 15000|Hcurrency:2803|h|TInterface\\ICONS\\INV_Misc_ElvenCoins.blp:0|t|h",
        } },
    -- https://www.wowhead.com/item=262502/elven-arcane-guardian#sold-by
    -- ATT Delves lists Naleidea's Undercoin offer separately from the journal's Astrandis price.
    [2841] = { spell = 1268926, item = 262502, individualPrices = true,
        merchants = {
            { npc = 242398, map = 2393, x = .526, y = .780,
                name = "Налейдея Речной Блеск", englishName = "Naleidea Rivergleam", place = "Луносвет", englishPlace = "Silvermoon City",
                currency = 2803, amount = 10000, currencyName = "Подземная монета", englishCurrencyName = "Undercoin" },
            { npc = 242399, map = 2393, x = .525, y = .789,
                name = "Телемант Астрандис", englishName = "Telemancer Astrandis", place = "Луносвет", englishPlace = "Silvermoon City",
                currency = 3316, amount = 10000, currencyName = "Мракозарный мергель", englishCurrencyName = "Voidlight Marl" },
        },
        native = {
            "Торговец: телемант Астрандис\nЗона: Луносвет\nЦена: 10 000|Hcurrency:3316|h|TInterface\\ICONS\\INV_112_RaidTrinkets_VoidPrism.BLP:0|t|h",
            "Vendor: Telemancer Astrandis\nZone: Silvermoon City\nCost: 10000|Hcurrency:3316|h|TInterface\\ICONS\\INV_112_RaidTrinkets_VoidPrism.BLP:0|t|h",
        } },
    -- https://www.wowhead.com/ru/item=275660
    -- https://www.wowhead.com/npc=252956/construct-vanore
    [3032] = { spell = 1297408, item = 275660, npc = 252956, map = 2393, x = .557, y = .659,
        name = "Голем В'аноре", englishName = "Construct V'anore", place = "Луносвет", englishPlace = "Silvermoon City",
        currency = 3392, amount = 2250, currencyName = "Отголосок страдания", englishCurrencyName = "Remnant of Anguish",
        condition = atlas.localizedField("CATALOG_CONDITION_REQUIRES_PREYHUNTER_S_JOURNEY_RANK_10"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REQUIRES_PREYHUNTER_S_JOURNEY_RANK_10"),
        native = {
            "Торговец: голем В'аноре\nЗона: Луносвет\nЦена: 2250|Hcurrency:3392|h|TInterface\\ICONS\\INV_10_ElementalCombinedFoozles_Blood.BLP:0|t|h",
            "Vendor: Construct V'anore\nZone: Silvermoon City\nCost: 2250|Hcurrency:3392|h|TInterface\\ICONS\\INV_10_ElementalCombinedFoozles_Blood.BLP:0|t|h",
        } },
    -- The 12.1.7 PTR changes the price and removes the reputation requirement.
    -- https://www.wowhead.com/ru/npc=266188
    -- https://www.wowhead.com/ru/item=276926
    [3066] = { spell = 1301331, item = 276926, npc = 266188, map = 2393, x = .393, y = .8022,
        sinceInterface = 120105, untilInterface = 120107,
        name = "Эстелия Небесная Хранительница", englishName = "Estelia Archtender", place = "Луносвет", englishPlace = "Silvermoon City",
        currency = 3316, amount = 2500, currencyName = "Мракозарный мергель", englishCurrencyName = "Voidlight Marl",
        condition = atlas.localizedField("CATALOG_CONDITION_REPUTATION_AQIR_RESEARCH_ENCLAVE_EXALTED"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REPUTATION_AQIR_RESEARCH_ENCLAVE_EXALTED"),
        native = {
            "Торговец: Эстелия Небесная Хранительница\nЗона: Луносвет\nЦена: 2500|Hcurrency:3316|h|TInterface\\ICONS\\INV_112_RaidTrinkets_VoidPrism.BLP:0|t|h",
            "Vendor: Estelia Archtender\nZone: Silvermoon City\nCost: 2500|Hcurrency:3316|h|TInterface\\ICONS\\INV_112_RaidTrinkets_VoidPrism.BLP:0|t|h",
        } },
    -- https://us.forums.blizzard.com/en/wow/t/sporebearer-fungal-strider-mount-coming-in-1215/2344404/1
    -- https://www.wowhead.com/npc=274363/showena
    [3137] = { spell = 1313788, item = 282414, npc = 274363, map = 2576, x = .618, y = .6773,
        name = "Шоуэна", englishName = "Showena", place = "Харандар · Логово", englishPlace = "Harandar · The Den", gold = 5000000,
        saleNote = { sinceInterface = 120105, untilInterface = 130000,
            name = atlas.localizedField("CATALOG_SALE_NOTE_UNTIL_END_OF_MIDNIGHT"),
            englishName = atlas.localeText("enUS", "CATALOG_SALE_NOTE_UNTIL_END_OF_MIDNIGHT") },
        native = {
            "Торговец: Шоуэна\nЗона: Харандар\nЦена: 5 000 000|TINTERFACE\\MONEYFRAME\\UI-GOLDICON.BLP:0|t",
            "Vendor: Showena\nZone: Harandar\nCost: 5,000,000|TINTERFACE\\MONEYFRAME\\UI-GOLDICON.BLP:0|t",
        } },
}

-- ATT Holidays: shared vendor stock. Use the same verified locations as the
-- sellers' expansion-specific rewards.
do
    local weeks = {
        [234555] = 1508, [98685] = 559, [98690] = 562, [101759] = 587, [118828] = 643,
        [151955] = 1056, [151987] = 1056, [180899] = 1263, [239840] = 1669,
        [252687] = 1703, [255019] = 1722,
    }
    local vendors, seen = {}, {}
    for index, row in ipairs(atlas.journalVendorWaypoints) do
        local npc = row[5][1][1]
        local key = npc .. ":" .. row[4]
        if weeks[npc] and not seen[key] then
            local point = row[5][1]
            seen[key] = true
            local merchant = { npc = npc, name = point[5], englishName = point[6],
                place = row[3], englishPlace = row[4], timewalking = weeks[npc],
                faction = npc == 151955 and "Alliance" or npc == 151987 and "Horde" or nil }
            -- Multi-location lookups must use the same seller spelling as the
            -- waypoint row. The localized display title comes from the point.
            if #row[5] > 1 then merchant.name, merchant.englishName = row[1], row[2]
            else merchant.map, merchant.x, merchant.y = point[2], point[3], point[4] end
            vendors[#vendors + 1] = { merchant = merchant, waypoint = index }
        end
    end
    for _, route in ipairs(atlas.journalVendorCorrections[2224].variants) do
        local merchant = { npc = route.npc, name = route.name, englishName = route.englishName,
            place = route.place, englishPlace = route.englishPlace, faction = route.faction,
            map = route.map, x = route.x, y = route.y, timewalking = weeks[route.npc] }
        vendors[#vendors + 1] = { merchant = merchant }
    end
    local badge = "|Hcurrency:1166|h|TInterface\\ICONS\\PVECurrency-Justice.blp:0|t|h"
    local function timewalkingOffer(spell, item, sellers)
        local merchants, waypointRoute = {}, { spell }
        for _, vendor in ipairs(vendors) do
            if not sellers or sellers[vendor.merchant.npc] then
                merchants[#merchants + 1] = vendor.merchant
                if vendor.waypoint then waypointRoute[#waypointRoute + 1] = vendor.waypoint end
            end
        end
        return { spell = spell, item = item, merchants = merchants, waypointRoute = waypointRoute,
            currency = 1166, amount = 5000, currencyName = "Искаженный временем знак", englishCurrencyName = "Timewarped Badge",
            native = {
                "Торговец: любой продавец товаров для путешественников во времени\nЦена: 5000" .. badge,
                "Vendor: Any Timewalking Vendor\nCost: 5000" .. badge,
            } }
    end
    for id, stock in pairs(atlas.sharedTimewalkingMounts) do
        atlas.reviewedVendorOffers[id] = timewalkingOffer(stock.spell, stock.item)
    end
    -- Retail item 258884: https://www.wowhead.com/ru/item=258884#sold-by
    local vyranoth = timewalkingOffer(1264184, 258884,
        { [98690] = true, [101759] = true, [118828] = true, [151955] = true, [151987] = true,
            [239840] = true, [252687] = true, [255019] = true })
    vyranoth.formerAchievement = { id = 61463, name = "Укротитель бурных потоков времени V", englishName = "Master of the Turbulent Timeways V" }
    vyranoth.native[#vyranoth.native + 1] = 'Достижение: "Укротитель бурных потоков времени V"\nКатегория: путешествия во времени'
    vyranoth.native[#vyranoth.native + 1] = "Achievement: Master of the Turbulent Timeways V\nCategory: Timewalking"
    atlas.reviewedVendorOffers[2806] = vyranoth
end

-- ATT Standard Zones: 92489 shares 32216's stock. The Retail items list both sellers.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L88669-L88671
-- https://worldofwarcraft.blizzard.com/en-us/news/23507736
do
    local meiFrancis = {
        { name = "Мей Франкис", englishName = "Mei Francis", npc = 32216,
            map = 125, x = .578, y = .425, place = "лес Хрустальной Песни", englishPlace = "Crystalsong Forest" },
        { name = "Мей Франкис", englishName = "Mei Francis", npc = 92489,
            map = 627, x = .573, y = .424, place = "Даларан", englishPlace = "Dalaran" },
    }
    local function meiOffer(spell, item, gold)
        local price = gold .. "|TINTERFACE\\MONEYFRAME\\UI-GOLDICON.BLP:0|t"
        return { spell = spell, item = item, gold = gold, merchants = meiFrancis, native = {
            "Торговец: Мей Франкис\nЗона: лес Хрустальной Песни\nЦена: " .. price,
            "Vendor: Mei Francis\nZone: Crystalsong Forest\nCost: " .. price,
        } }
    end
    atlas.reviewedVendorOffers[269] = meiOffer(60114, 44225, 750)
    atlas.reviewedVendorOffers[270] = meiOffer(60116, 44226, 750)
    atlas.reviewedVendorOffers[280] = meiOffer(61425, 44235, 20000)
    atlas.reviewedVendorOffers[284] = meiOffer(61447, 44234, 20000)
end

-- https://www.wowhead.com/npc=46602/shay-pressler
-- https://www.wowhead.com/npc=46572/goram
-- https://www.wowhead.com/item=116666/blacksteel-battleboar
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Character.lua#L7085-L7091
do
    local shay = { npc = 46602, map = 84, x = .642, y = .770, faction = "Alliance",
        name = "Шей Пресслер", englishName = "Shay Pressler", place = "Штормград", englishPlace = "Stormwind City" }
    local goram = { npc = 46572, map = 85, x = .482, y = .756, faction = "Horde",
        name = "Горам", englishName = "Goram", place = "Оргриммар", englishPlace = "Orgrimmar" }
    local guildVendors = { shay, goram }
    local coin = "|TINTERFACE\\MONEYFRAME\\UI-GOLDICON.BLP:0|t"
    local function guildOffer(id, spell, item, gold, merchants, native, achievement)
        atlas.reviewedVendorOffers[id] = { spell = spell, item = item, gold = gold, merchants = merchants,
            native = native, achievement = achievement,
            condition = atlas.localizedField("CATALOG_CONDITION_REPUTATION_GUILD_EXALTED"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REPUTATION_GUILD_EXALTED") }
    end
    guildOffer(401, 88990, 63125, 3000, guildVendors, {
        "Торговец: гильдейский торговец\nЦена: 3000" .. coin,
        "Vendor: Guild Vendors\nCost: 3000" .. coin,
    }, { id = 4988, name = "Слава рейдеру Cataclysm (гильдия)", englishName = "Guild Glory of the Cataclysm Raider" })
    guildOffer(403, 90621, 62298, 1500, { shay }, {
        "Торговец: торговцы в игровых зонах\nЦена: 1500" .. coin,
        "Vendor: World Vendors\nCost: 1500" .. coin,
    })
    guildOffer(409, 93644, 67107, 1500, { goram }, {
        "Торговец: Горам\nЗона: Оргриммар\nЦена: 1500" .. coin,
        "Vendor: Goram\nZone: Orgrimmar\nCost: 1500" .. coin,
    })
    guildOffer(466, 124408, 85666, 3000, guildVendors, {
        "Торговец: Шей Пресслер (Альянс)\nЗона: Штормград\nЦена: 3000" .. coin .. "\n\n"
            .. "Торговец: Горам (Орда)\nЗона: Оргриммар\nЦена: 3000" .. coin,
        "Vendor: Shay Pressler (Alliance)\nZone: Stormwind City\nCost: 3000" .. coin .. "\n\n"
            .. "Vendor: Goram (Horde)\nZone: Orgrimmar\nCost: 3000" .. coin,
    }, { id = 6682, name = "Слава рейдеру Пандарии (гильдия)", englishName = "Guild Glory of the Pandaria Raider" })
    guildOffer(619, 171627, 116666, 4000, guildVendors, {
        'Достижение: "Слава рейдеру Дренора (гильдия)"',
        "Achievement: Guild Glory of the Draenor Raider",
    }, { id = 9669, name = "Слава рейдеру Дренора (гильдия)", englishName = "Guild Glory of the Draenor Raider" })
end

-- The Renown Quartermasters' current item listings:
-- https://www.wowhead.com/npc=174937/adjutant-galos
-- https://www.wowhead.com/npc=174710/chachi-the-artiste
-- https://www.wowhead.com/npc=174914/elwyn
-- https://www.wowhead.com/npc=172176/su-zettai
local covenantQuartermasters = {
    { npc = 174937, map = 1708, x = .6291, y = .3090, name = "Адъютант Галос", englishName = "Adjutant Galos",
        place = "Элизийская цитадель", englishPlace = "Elysian Hold", zone = "Бастион", englishZone = "Bastion" },
    { npc = 174710, map = 1699, x = .5368, y = .2490, name = "Чачи Артист", englishName = "Chachi the Artiste",
        place = "Грехопад", englishPlace = "Sinfall", zone = "Ревендрет", englishZone = "Revendreth" },
    { npc = 174914, map = 1701, x = .6014, y = .3597, name = "Элвина", englishName = "Elwyn", journalVendorName = "Элвин",
        place = "Сердце леса", englishPlace = "Heart of the Forest", zone = "Арденвельд", englishZone = "Ardenweald" },
    { npc = 172176, map = 1698, x = .5221, y = .4074, name = "Су Зеттай", englishName = "Su Zettai",
        place = "Престол Примаса", englishPlace = "Seat of the Primus", zone = "Малдраксус", englishZone = "Maldraxxus" },
}
local function covenantOffer(spell, item, covenant, renown, anima, offerings)
    local offer = { spell = spell, item = item, covenant = covenant, renown = renown, offerings = offerings,
        currency = 1813, amount = anima, currencyName = "Запасенная анима", englishCurrencyName = "Reservoir Anima" }
    for field, value in pairs(covenantQuartermasters[covenant]) do offer[field] = value end
    return offer
end
local function covenantRenownOffer(id, ...)
    atlas.reviewedVendorOffers[id] = covenantOffer(...)
end
covenantRenownOffer(1398, 334398, 180764, 1, 23, 5000)
covenantRenownOffer(1384, 332927, 183715, 2, 23, 5000)
covenantRenownOffer(1354, 332243, 180413, 3, 23, 5000)
covenantRenownOffer(1365, 332456, 182076, 4, 23, 5000)
covenantRenownOffer(1399, 334403, 180765, 1, 39, 100, 50)
covenantRenownOffer(1388, 333021, 182332, 2, 39, 100, 50)
covenantRenownOffer(1357, 332246, 180722, 3, 39, 100, 40)
covenantRenownOffer(1369, 332464, 181821, 4, 39, 100, 50)
covenantRenownOffer(1494, 353880, 186485, 1, 70, 7500)
covenantRenownOffer(1489, 353866, 186478, 2, 70, 7500)
covenantRenownOffer(1485, 353857, 186494, 3, 70, 7500)
covenantRenownOffer(1496, 353884, 186488, 4, 70, 7500)

-- These vendors sell the same reward items as the loot routes.
-- https://warcraft.wiki.gg/wiki/Chachi_the_Artiste
-- https://warcraft.wiki.gg/wiki/Elwyn
-- https://www.wowhead.com/item=181815/armored-bonehoof-tauralus
-- https://www.wowhead.com/item=180762/phalynx-of-humility
atlas.covenantPurchaseAlternatives = {
    [1310] = covenantOffer(332882, 180461, 2, 1, 5000, 100),
    [1370] = covenantOffer(332466, 181815, 4, 1, 5000, 100),
    [1393] = covenantOffer(334366, 180730, 3, 3, 5000, 75),
    [1395] = covenantOffer(334386, 180762, 1, nil, 5000, 100),
}

-- Retail item and merchant listings resolve these covenant-only journal entries.
-- https://www.wowhead.com/item=180415/winterborn-runestag
atlas.reviewedVendorOffers[1356] = { spell = 332245, item = 180415, covenant = 3,
    npc = 162447, map = 1565, x = .596, y = .529, name = "Веретенос", englishName = "Spindlenose",
    zone = "Арденвельд", englishZone = "Ardenweald", place = "Арденвельд", englishPlace = "Ardenweald",
    currency = 1813, amount = 5000, offerings = 5, currencyName = "Запасенная анима", englishCurrencyName = "Reservoir Anima",
    condition = atlas.localizedField("CATALOG_CONDITION_REPUTATION_COURT_OF_NIGHT_REVERED"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REPUTATION_COURT_OF_NIGHT_REVERED") }

-- https://www.wowhead.com/item=180724/enchanted-winterborn-runestag
-- https://www.warcraftmounts.com/mount.php?mountid=1314
-- https://www.wowhead.com/quest=57583/through-the-veil
atlas.reviewedVendorOffers[1359] = { spell = 332248, item = 180724, covenant = 3,
    npc = 174766, map = 1819, x = .561, y = .513, name = "Паутинник", englishName = "Cortinarius",
    zone = "Арденвельд", englishZone = "Ardenweald", place = "Арденвельд · Кольцо", englishPlace = "Ardenweald · The Ring",
    currency = 1813, amount = 5000, currencyName = "Запасенная анима", englishCurrencyName = "Reservoir Anima",
    condition = atlas.localizedField("CATALOG_CONDITION_REPUTATION_MARASMIUS_REVERED_NREQUIREMENT_COMPLETE_QUEST_57583"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REPUTATION_MARASMIUS_REVERED_NREQUIREMENT_COMPLETE_QUEST_57583") }
local flutterwing = {}
for key, value in pairs(atlas.reviewedVendorOffers[1359]) do flutterwing[key] = value end
flutterwing.spell, flutterwing.item = 342667, 183801
flutterwing.native = { "Торговец: Паутинник\nЗона: Арденвельд", "Vendor: Cortinarius\nZone: Ardenweald" }
atlas.reviewedVendorOffers[1429] = flutterwing

-- https://www.wowhead.com/item=182954/inquisition-gargon
atlas.reviewedVendorOffers[1382] = { spell = 332923, item = 182954, covenant = 2,
    zone = "Ревендрет", englishZone = "Revendreth", currency = 1816, amount = 2000,
    currencyName = "Фрагменты камня грехов", englishCurrencyName = "Sinstone Fragments",
    condition = atlas.localizedField("CATALOG_CONDITION_REPUTATION_THE_AVOWED_EXALTED"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REPUTATION_THE_AVOWED_EXALTED"),
    merchants = {
        { npc = 173705, map = 1525, x = .730, y = .520, name = "Архивариус Джанира", englishName = "Archivist Janeera",
            place = "Ревендрет", englishPlace = "Revendreth" },
        { npc = 176368, map = 1670, x = .461, y = .777, name = "Архивариус Леонара", englishName = "Archivist Leonara",
            place = "Орибос", englishPlace = "Oribos" },
    } }

-- https://www.wowhead.com/npc=171973/binkiros
do
    local merchant = atlas.covenantVariantVendors[1]
    for _, mount in ipairs({
        { 1401, 334408, 180767, 14863, "Четыре лика одной личины", "Death Foursworn" },
        { 1402, 334409, 180768, 14861, "Учиться у мастеров", "Learning from the Masters" },
    }) do
        local id, spell, item, achievement, name, englishName = unpack(mount)
        local link = "|Hachievement:%d|h%s|h"
        atlas.reviewedVendorOffers[id] = { spell = spell, item = item, covenant = 1,
            npc = merchant.npc, map = merchant.map, x = merchant.x, y = merchant.y,
            name = merchant.name, englishName = merchant.englishName, place = merchant.place, englishPlace = merchant.englishPlace,
            zone = "Бастион", englishZone = "Bastion",
            currency = 1813, amount = merchant.anima, currencyName = "Запасенная анима", englishCurrencyName = "Reservoir Anima",
            searchNames = { name, englishName },
            condition = atlas.localizedField("UI_ACHIEVEMENT") .. ": " .. link:format(achievement, useEnglishNames and englishName or name),
            englishCondition = atlas.localeText("enUS", "UI_ACHIEVEMENT") .. ": " .. link:format(achievement, englishName) }
    end
end

-- The journal lists these purchases without their Renown requirements. Match
-- the teaching spell and the actual merchant so other routes keep their terms.
atlas.vendorRenownRequirements = {}
local function vendorRenown(faction, sellers, mounts)
    for id, mount in pairs(mounts) do
        atlas.vendorRenownRequirements[id] = { spell = mount[1], level = mount[2], faction = faction, sellers = sellers }
    end
end

local dreams = { id = 2574, name = "Стражи Сна", englishName = "Dream Wardens" }
local niffen = { id = 2564, name = "Лоаммские ниффы", englishName = "Loamm Niffen" }
-- https://www.wowhead.com/guide/reputation/dream-wardens-renown-rewards
vendorRenown(dreams, { "жрица луны Ласара", "Moon Priestess Lasara" }, {
    [1809] = { 423873, 17 }, [1811] = { 423891, 17 },
})
vendorRenown(dreams, { "Талиса Шелестоцвет", "Talisa Whisperbloom", "Сильвия Шелестоцвет", "Sylvia Whisperbloom" }, {
    [1808] = { 423871, 18 }, [1810] = { 423877, 18 }, [1816] = { 424479, 18 },
    [1817] = { 424482, 18 }, [1833] = { 426955, 18 }, [1835] = { 427043, 18 },
})
-- https://www.wowhead.com/guide/reputation/loamm-niffen-renown-rewards
-- https://www.wowhead.com/guide/zaralek-cavern
vendorRenown(niffen, { "Гарлоу Марл", "Harlowe Marl" }, { [1738] = { 408655, 18 } })
vendorRenown(niffen, { "Понзо", "Ponzo" }, { [1736] = { 408653, 3 } })
-- Renown 12 unlocks the quest. Turning it in changes this character's prices.
-- https://www.wowhead.com/item=205209/boulder-hauler-reins#comments
-- https://www.wowhead.com/quest=75728/bartering-boulders#comments
atlas.vendorRenownRequirements[1736].alternative = {
    npc = 204693, quest = 75728, price = "170 {item:204985}", journalPrice = "85 {item:205188}",
}

-- https://www.wowhead.com/guide/collections/the-war-within/mounts
vendorRenown({ id = 2590, name = "Совет Дорногала", englishName = "Council of Dornogal" },
    { "ревизор Балвурз", "Auditor Balwurz" }, { [2213] = { 449418, 18 }, [2148] = { 447057, 23 } })
vendorRenown({ id = 2570, name = "Арати Тайносводья", englishName = "Hallowfall Arathi" },
    { "Ауралия Стилстрайк", "Auralia Steelstrike" }, { [2193] = { 448978, 21 }, [2191] = { 448939, 23 } })
vendorRenown({ id = 2600, name = "Отрезанные нити", englishName = "The Severed Threads" },
    { "леди Виназиан", "Lady Vinazian", "И'теки", "Y'tekhi" },
    { [2184] = { 447957, 22 }, [2177] = { 447185, 23 } })
vendorRenown({ id = 2594, name = "Ассамблея глубин", englishName = "The Assembly of the Deeps" },
    { "воскоделец Пик-пик", "Waxmonger Squick" }, { [2209] = { 449269, 19 }, [2162] = { 447176, 23 } })
-- https://www.wowhead.com/guide/the-war-within/patch-11-1-cartels-of-undermine-renown-guide
vendorRenown({ id = 2653, name = "Картели Нижней Шахты", englishName = "The Cartels of Undermine" },
    { "Смакс Накипьсниммс", "Smaks Topskimmer" }, { [2277] = { 466002, 15 }, [2280] = { 466016, 19 } })
-- https://www.wowhead.com/npc=235621/ando-the-gat
vendorRenown({ id = 2685, name = "Клуб лояльности Галаджио", englishName = "Gallagio Loyalty Rewards Club" },
    { "Андо Пуля", "Ando the Gat" }, { [2276] = { 466000, 17 }, [2278] = { 466011, 20 }, [2279] = { 466012, 8 } })
-- https://www.wowhead.com/npc=235252/omsirik
vendorRenown({ id = 2658, name = "Концерн К'ареша", englishName = "The K'aresh Trust" },
    { "Ом'сирик", "Om'sirik" }, { [2556] = { 1233546, 15 }, [2510] = { 1223187, 19 } })
-- https://worldofwarcraft.blizzard.com/en-us/news/24198669
vendorRenown({ id = 2688, name = "Сияние Пламени", englishName = "Flame's Radiance" },
    { "Ларс Бронсмэльт", "Lars Bronsmaelt" }, { [2519] = { 1226421, 9 } })

-- https://www.wowhead.com/guide/collections/midnight-mounts-locations-appearances
vendorRenown({ id = 2710, name = "Двор Луносвета", englishName = "Silvermoon Court" },
    { "Церис Чистый Рассвет", "Caeris Fairdawn" }, { [2761] = { 1261322, 17 }, [2753] = { 1261291, 19 } })
vendorRenown({ id = 2696, name = "Племя Амани", englishName = "Amani Tribe" },
    { "Магову", "Magovu" }, { [2776] = { 1261357, 17 }, [2694] = { 1251630, 19 } })
-- https://www.wowhead.com/npc=240407/naynar
vendorRenown({ id = 2704, name = "Хара'ти", englishName = "Hara'ti" },
    { "Найнар", "Naynar" }, { [2614] = { 1243593, 16 }, [2710] = { 1253929, 19 } })
vendorRenown({ id = 2699, name = "Сингулярность", englishName = "The Singularity" },
    { "исследователь Бездны Аномандер", "Void Researcher Anomander" },
    { [2789] = { 1261579, 17 }, [2828] = { 1266702, 19 } })
-- https://www.wowhead.com/guide/midnight/zuljarras-forces-renown-reputation-farming-rewards
vendorRenown({ id = 2772, name = "Силы Зул'джарры", englishName = "Zul'jarra's Forces" },
    { "Джан'сари Внимательная", "Jan'sari the Watchful" }, { [3060] = { 1300778, 17 }, [3054] = { 1299963, 19 } })

-- These levels unlock the quests. The reward still comes from quest completion.
-- https://www.wowhead.com/quest=71196/to-tame-a-thunderspine
-- https://www.wowhead.com/quest=72512/a-whispering-breeze
local maruuk = { id = 2503, name = "Кентавры Маруук", englishName = "Maruuk Centaur" }
atlas.questRenownRequirements = {
    [1482] = { spell = 353264, level = 8, faction = { id = 2736, name = "Крушители манагорнов", englishName = "Manaforge Vandals" } },
    [1729] = { spell = 408313, level = 7, faction = niffen },
    [1545] = { spell = 395644, level = 25, faction = maruuk },
    [1639] = { spell = 374247, level = 9, faction = maruuk },
}

-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/06%20-%20Expansion%20Features/07%20-%20Legion/Legion%20Class%20Halls/Sanctum%20Of%20Light%20%28Paladin%29.lua#L963-L978
-- https://nether.wowhead.com/tooltip/npc/99976?dataEnv=1&locale=0 (area 139 floor 20 is the order hall, UiMap 24).
for id, reward in pairs({ [892] = { 231587, 143503 }, [893] = { 231588, 143504 }, [894] = { 231589, 143505 } }) do
    atlas.reviewedVendorOffers[id] = {
        spell = reward[1], item = reward[2], npc = 99976, map = 24, x = .514, y = .740,
        name = "Командир рыцарей Далфорс", englishName = "Crusader Lord Dalfors",
        place = "Обитель Света", englishPlace = "Sanctum of Light",
        currency = 1220, amount = 1000, currencyName = "Ресурсы оплота класса", englishCurrencyName = "Order Resources",
        condition = atlas.localizedField("CATALOG_CONDITION_REQUIREMENT_COMPLETE_QUEST_45770"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_REQUIREMENT_COMPLETE_QUEST_45770"),
        native = { "Торговец: командир рыцарей Далфорс\nЗона: Обитель Света",
            "Vendor: Crusader Lord Dalfors\nZone: Sanctum of Light" },
    }
end

-- Retail Brawler's Guild offer identities and separate faction maps (ATT).
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/07%20-%20Events/Brawler%27s%20Guild/Brawler%27s%20Guild.lua#L1571-L1607
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/07%20-%20Events/Brawler%27s%20Guild/Brawler%27s%20Guild.lua#L1730-L1766
local brawlerQuartermasters = {
    { npc = 68363, map = 500, x = .543, y = .252, faction = "Alliance",
        name = "Квакенбуш", englishName = "Quackenbush", place = 'Потасовочная "У Бизмо"', englishPlace = "Bizmo's Brawlpub" },
    { npc = 68364, map = 503, x = .508, y = .294, faction = "Horde",
        name = "Пол Норт", englishName = "Paul North", place = 'Арена "Морд\'Бой"', englishPlace = "Brawl'gar Arena" },
}
local function brawlerOffer(spell, item, rank, gold, nativeRussianPrice)
    local coin = "|TInterface/MONEYFRAME/UI-GoldIcon.blp:0|t"
    return { spell = spell, item = item, gold = gold, merchants = brawlerQuartermasters,
        condition = (atlas.localizedField("CATALOG_BRAWLERS_GUILD_RANK")):format(rank),
        englishCondition = (atlas.localeText("enUS", "CATALOG_BRAWLERS_GUILD_RANK")):format(rank),
        native = {
            'Торговец: Улаани\nЗона: потасовочная "У Бизмо"\n\nТорговец: Тиана Безрассветная\nЗона: арена "Морд\'Бой"\n\n'
                .. ("Фракция: бойцовская гильдия (%d-й ранг)\nЦена: %s%s"):format(rank, nativeRussianPrice, coin),
            "Vendor: Ulaani\nZone: Bizmo's Brawlpub\n\nVendor: Tiana Nevermorn\nZone: Brawl'gar Arena\n\n"
                .. ("Faction: Brawler's Guild (Rank %d)\nCost: %d%s"):format(rank, gold, coin),
        },
    }
end
atlas.reviewedVendorOffers[2807] = brawlerOffer(1264621, 259227, 6, 4000, "4000")
atlas.reviewedVendorOffers[2808] = brawlerOffer(1264643, 259238, 8, 10000, "10 000")

-- The hidden unlock quest is distinct from the seven visible quests.
-- https://www.wowhead.com/quest=61839/nipping-at-the-undergrowth
-- https://www.wowhead.com/quest=62046/a-new-pack
atlas.questAcquisitionChains = {
    -- https://www.wowhead.com/quest=64530/gravewing-crystal
    [803] = { spell = 215545, npc = 179985, starter = 187283, firstQuest = 64530,
        finalQuest = 64530, reward = 186479, guaranteedReward = true, name = "Кристалл танатокрыла", englishName = "Gravewing Crystal",
        rewardName = "Танатокрыл искусной работы", englishRewardName = "Mastercraft Gravewing",
        condition = atlas.localizedField("CATALOG_CONDITION_AS_COVENANT_2_OBTAIN_THE_CRYSTAL_FROM"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_AS_COVENANT_2_OBTAIN_THE_CRYSTAL_FROM") },
    [1391] = { spell = 333027, npc = 160821, starter = 180583, unlock = 61188, firstQuest = 61839,
        finalQuest = 62046, reward = 182589, guaranteedReward = true, name = "Новая стая", englishName = "A New Pack",
        quests = { 61839, 61840, 61842, 61844, 62044, 62045, 62046 },
        rewardName = "Верный пожиратель", englishRewardName = "Loyal Gorger" },
    -- https://www.wowhead.com/quest=64528/wilderling-saddle
    [1487] = { spell = 353859, npc = 180014, toastItem = 187278, starter = 187281, firstQuest = 64528,
        finalQuest = 64528, reward = 186492, guaranteedReward = true, name = "Седло чащобника", englishName = "Wilderling Saddle",
        rewardName = "Упряжь летнего чащобника", englishRewardName = "Summer Wilderling Harness",
        condition = atlas.localizedField("CATALOG_CONDITION_AS_COVENANT_3_OBTAIN_THE_SADDLE_AFTER"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_AS_COVENANT_3_OBTAIN_THE_SADDLE_AFTER") },
    -- https://www.wowhead.com/quest=64529/intact-aquilon-core
    [1493] = { spell = 353877, npc = 180032, starter = 187282, firstQuest = 64529,
        finalQuest = 64529, reward = 186483, guaranteedReward = true, name = "Невредимый сердечник аквилона", englishName = "Intact Aquilon Core",
        rewardName = "Аквилон раскольников", englishRewardName = "Forsworn Aquilon" },
    -- The five identically named quests precede the single reward in 71209.
    -- https://www.wowhead.com/quest=71196/to-tame-a-thunderspine
    -- https://www.wowhead.com/quest=71209/beast-of-the-plains
    [1639] = { spell = 374247, npc = 190014, firstQuest = 71196, finalQuest = 71209,
        reward = 192799, guaranteedReward = true, name = "Дитя равнин", englishName = "Beast of the Plains",
        quests = { 71196, 71197, 71198, 71199, 71195, 71209 },
        stageTitle = { name = "Приручение громоспина", englishName = "To Tame a Thunderspine" },
        prerequisite = { id = 66676, name = "Скрытное проникновение", englishName = "Sneaking In",
            group = atlas.localizedField("CATALOG_GROUP_INITIATE_S_DAY_OUT"), englishGroup = atlas.localeText("enUS", "CATALOG_GROUP_INITIATE_S_DAY_OUT") },
        rewardName = "Поводья Яши", englishRewardName = "Lizi's Reins" },
}
-- The journal captions and creature names differ for these exact NPCs.
-- https://www.wowhead.com/ru/npc=95054
-- https://www.wowhead.com/ru/npc=157466
atlas.journalNPCSourceNames = { [95054] = "Воздаяние", [157466] = "Ан-дэ Верный" }

-- Rarity and WoWthing pins for the same encounter site. Keep distinct phases and approaches.
-- https://github.com/ThingEngineering/wowthing-data/tree/befe8b4a548a8ba94b9100609b1c155154b1d2db/zone-maps
atlas.sourceWaypointAliases = {
    [14] = {
        [142739] = { x = .4927, y = .4005, alternateX = .489, alternateY = .400 },
        [142741] = { x = .5397, y = .5696, alternateX = .536, alternateY = .576 },
    },
    [62] = {
        [149652] = { x = .492, y = .248, alternateX = .487, alternateY = .251 },
    },
    [525] = {
        [81001] = { x = .131, y = .504, alternateX = .138, alternateY = .514 },
    },
    [534] = {
        [95044] = { x = .146, y = .630, alternateX = .150, alternateY = .630 },
        [95053] = { x = .232, y = .404, alternateX = .230, alternateY = .402 },
        [95054] = { x = .326, y = .738, alternateX = .324, alternateY = .738 },
        [95056] = { x = .470, y = .526, alternateX = .468, alternateY = .526 },
    },
    -- Argus rare sites and their associated world quests.
    -- https://www.wowhead.com/guide/argus-rares-mounts-pets-toys
    [830] = {
        [126419] = { x = .705, y = .337, alternateX = .710, alternateY = .324 },
    },
    [882] = {
        [126852] = { x = .5565, y = .5995, alternateX = .556, alternateY = .606 },
        [126867] = { x = .3401, y = .4783, alternateX = .338, alternateY = .474 },
        [126898] = { x = .4355, y = .4919, alternateX = .440, alternateY = .486 },
        [126912] = { x = .4979, y = .094, alternateX = .500, alternateY = .094 },
    },
    [885] = {
        [122958] = { x = .6178, y = .3697, alternateX = .618, alternateY = .376 },
        [126199] = { x = .5306, y = .3612, alternateX = .532, alternateY = .358 },
    },
    [1462] = {
        [151934] = { x = .526, y = .410, alternateX = .529, alternateY = .409, inheritCondition = true },
        [152182] = { x = .658, y = .796, alternateX = .656, alternateY = .785 },
    },
    -- The covenant routes use the same summon events or reward conditions.
    -- https://www.wowhead.com/guide/lord-of-the-reins-shadowlands-zone-mount-guide-10975
    [1525] = {
        [165290] = { x = .460, y = .785, alternateX = .458, alternateY = .791, inheritCondition = true },
        [166521] = { x = .620, y = .470, alternateX = .625, alternateY = .472 },
    },
    [1527] = {
        [157146] = { x = .6823, y = .3197, alternateX = .686, alternateY = .320 },
    },
    [1536] = {
        [162586] = { x = .442, y = .512, alternateX = .442, alternateY = .513, inheritCondition = true },
        [162690] = { x = .658, y = .353, alternateX = .660, alternateY = .353 },
        [162741] = { x = .314, y = .356, alternateX = .316, alternateY = .354, inheritCondition = true },
        [162819] = { x = .336, y = .806, alternateX = .337, alternateY = .802 },
    },
    [1565] = {
        [168647] = { x = .304, y = .552, alternateX = .301, alternateY = .554, inheritCondition = true },
    },
    [1970] = {
        [180978] = { x = .520, y = .750, alternateX = .523, alternateY = .754 },
    },
}

-- A single map pin does not represent these acquisition routes.
atlas.mountSourcesWithoutWaypoints = {
    [656] = 171850,   -- quest starts with the invitation
    [1395] = 334386,  -- treasure route starts with the Anima Conductor
    [1441] = 344577,  -- multi-step puzzle throughout the Maw
    [2561] = 1233561, -- quest reward cache
    [2749] = 1260356, -- shards drop throughout Harandar
}

local goldCoin = "|TInterface\\MoneyFrame\\UI-GoldIcon:14:14|t"
atlas.acquisitionNotes = {
    -- https://warcraft.wiki.gg/wiki/Reins_of_the_Bronze_Drake
    [248] = { spell = 59569, route = "loot", finalRewardItem = 43951,
        text = atlas.localizedField("CATALOG_TEXT_ON_HEROIC_DEFEAT_THE_INFINITE_CORRUPTOR_WITHIN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ON_HEROIC_DEFEAT_THE_INFINITE_CORRUPTOR_WITHIN") },
    -- https://www.wowhead.com/guide/aeonaxx-mount
    [393] = { spell = 88718, route = "loot", finalRewardItem = 63042,
        text = atlas.localizedField("CATALOG_TEXT_NPCID_50062_IS_A_RARE_SPAWN_THE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_NPCID_50062_IS_A_RARE_SPAWN_THE") },
    -- https://warcraft.wiki.gg/wiki/Amani_Battle_Bear
    [419] = { spell = 98204, route = "loot", finalRewardItem = 69747,
        sourceNames = { "Сумка Кайши", "Kasha's Bag" },
        text = atlas.localizedField("CATALOG_TEXT_IN_HEROIC_ZUL_AMAN_RESCUE_ALL_FOUR"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_IN_HEROIC_ZUL_AMAN_RESCUE_ALL_FOUR") },
    -- https://warcraftmounts.com/mounts/subduedseahorse.php
    [420] = { spell = 98718, route = "loot", finalRewardItem = 67151,
        text = atlas.localizedField("CATALOG_TEXT_THE_REINS_DROP_FROM_NPCID_50005_LOOK"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THE_REINS_DROP_FROM_NPCID_50005_LOOK") },
    -- https://warcraft-secrets.com/guides/voidtalon-of-the-dark-star
    [682] = { spell = 179478, route = "loot", finalRewardItem = 121815,
        sourceNames = { "Яйцо Когтя Бездны", "Voidtalon Egg" },
        text = atlas.localizedField("CATALOG_TEXT_THE_PORTAL_IS_A_RARE_SPAWN_THE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THE_PORTAL_IS_A_RARE_SPAWN_THE") },
    -- https://warcraft-secrets.com/guides/kosumoth-the-hungering
    [838] = { spell = 223018, route = "loot", worldQuest = 43798, worldQuestItem = 138201,
        text = atlas.localizedField("CATALOG_TEXT_CHECK_THE_MAP_REWARD_FOR_QUEST_43798"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CHECK_THE_MAP_REWARD_FOR_QUEST_43798") },
    -- https://warcraft.wiki.gg/wiki/Shadowy_Reins_of_the_Accursed_Wrathsteed
    [931] = { spell = 238454, route = "loot", finalRewardItem = 142233,
        text = atlas.localizedField("CATALOG_TEXT_DEFEAT_THE_RARE_ON_A_WARLOCK_WHO"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_DEFEAT_THE_RARE_ON_A_WARLOCK_WHO") },
    -- https://www.wowhead.com/guide/mount-collecting-battle-for-azeroth
    [1057] = { spell = 275623, route = "loot", finalRewardItem = 161479,
        text = atlas.localizedField("CATALOG_TEXT_THE_PLAYER_WHO_SUMMONS_THE_ADHERENT_OF"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THE_PLAYER_WHO_SUMMONS_THE_ADHERENT_OF") },
    -- https://www.wowhead.com/guide/rewards-from-the-darkshore-warfront
    [1201] = { spell = 288499, route = "loot", finalRewardItem = 166433,
        sourceNames = { "Испуганный кодо", "Frightened Kodo" },
        text = atlas.localizedField("CATALOG_TEXT_IN_THE_BATTLE_FOR_AZEROTH_PHASE_OF"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_IN_THE_BATTLE_FOR_AZEROTH_PHASE_OF") },
    -- https://www.wowhead.com/news/fabious-mount-solved-selfie-picture-required-292687
    [1258] = { spell = 300150, route = "loot", finalRewardItem = 169201,
        text = atlas.localizedField("CATALOG_TEXT_TAKE_A_PICTURE_OF_NPCID_65090_USING"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_TAKE_A_PICTURE_OF_NPCID_65090_USING") },
    -- https://www.wowhead.com/guide/lord-of-the-reins-shadowlands-zone-mount-guide-10975
    [1306] = { spell = 312767, route = "loot", finalRewardItem = 180728,
        text = atlas.localizedField("CATALOG_TEXT_THE_ITEM_178675_LETS_YOU_ENTER_NIGHT"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THE_ITEM_178675_LETS_YOU_ENTER_NIGHT") },
    [1362] = { spell = 334364, route = "loot", finalRewardItem = 180725,
        text = atlas.localizedField("CATALOG_TEXT_LOOK_FOR_THE_RARE_RIDER_AMONG_THE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_LOOK_FOR_THE_RARE_RIDER_AMONG_THE") },
    -- https://warcraft.wiki.gg/wiki/Wildseed_Cradle
    [1397] = { spell = 334352, route = "loot", finalRewardItem = 180731,
        sourceNames = { "Тайник луны", "Cache of the Moon" },
        text = atlas.localizedField("CATALOG_TEXT_RETURN_THE_GARDENER_S_TOOLS_TO_GAIN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_RETURN_THE_GARDENER_S_TOOLS_TO_GAIN") },
    -- https://www.wowhead.com/item=180772/silverwind-larion
    [1404] = { spell = 334433, route = "loot", finalRewardItem = 180772,
        sourceNames = { "Дар Серебряного Ветра", "Gift of the Silver Wind" },
        text = atlas.localizedField("CATALOG_TEXT_COLLECT_50_ANIMA_SHARDS_OBTAIN_THE_MALLET"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_COLLECT_50_ANIMA_SHARDS_OBTAIN_THE_MALLET") },
    -- https://www.warcraftmounts.com/mounts/arborealgulper.php
    [1415] = { spell = 339632, route = "loot", finalRewardItem = 182650,
        text = atlas.localizedField("CATALOG_TEXT_PLANT_AN_ITEM_175247_IN_THE_DAMP"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_PLANT_AN_ITEM_175247_IN_THE_DAMP") },
    -- https://warcraft.wiki.gg/wiki/Slime_Serpent
    [1445] = { spell = 346141, route = "loot", directUnlock = true,
        sourceNames = { "Слизистая змея", "Slime Serpent" },
        text = atlas.localizedField("CATALOG_TEXT_SOLO_PLAGUEFALL_ON_HEROIC_OR_MYTHIC_THEN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_SOLO_PLAGUEFALL_ON_HEROIC_OR_MYTHIC_THEN") },
    -- https://warcraft.wiki.gg/wiki/Seething_Slug
    [1623] = { spell = 374138, route = "loot", finalRewardItem = 192779,
        sourceNames = { "Бурлящий тайник", "Seething Cache" },
        text = atlas.localizedField("CATALOG_TEXT_COLLECT_THREE_SEETHING_ORBS_THEN_OPEN_THE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_COLLECT_THREE_SEETHING_ORBS_THEN_OPEN_THE") },
    -- https://www.warcraftmounts.com/mounts/untaintedgrovecrawler.php
    [2747] = { spell = 1260354, route = "loot", finalRewardItem = 256423,
        sourceNames = { "Спороцветный сундук", "Sporespawned Cache" },
        text = atlas.localizedField("CATALOG_TEXT_PICK_UP_THE_FUNGAL_MALLET_IN_FUNGARA"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_PICK_UP_THE_FUNGAL_MALLET_IN_FUNGARA") },
    -- https://www.wowhead.com/guide/collections/midnight-mounts-locations-appearances
    [2778] = { spell = 1261360, route = "loot", finalRewardItem = 257223,
        sourceNames = { "Сундук почетного воина", "Honored Warrior's Cache" },
        text = atlas.localizedField("CATALOG_TEXT_INSPECT_THE_CACHE_THEN_COLLECT_FOUR_TROPHIES"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_INSPECT_THE_CACHE_THEN_COLLECT_FOUR_TROPHIES") },
    -- https://www.method.gg/guides/mounts/insatiable-shredclaw-mount-guide
    [2790] = { spell = 1261583, route = "loot", finalRewardItem = 257446,
        sourceNames = { "Последняя кладка Предаксаса", "Final Clutch of Predaxas" },
        text = atlas.localizedField("CATALOG_TEXT_IN_THE_DEN_OF_PREDAXAS_MOVE_BETWEEN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_IN_THE_DEN_OF_PREDAXAS_MOVE_BETWEEN") },
    -- https://www.wowhead.com/news/get-the-delvers-arcane-golem-quickly-in-patch-12-1-382433
    -- https://warcraft.wiki.gg/wiki/Gnarldor_Isle_(delve)
    [2839] = { spell = 1268919, route = "loot", finalRewardItem = 262496,
        sourceNames = { "Прочный сундук", "Sturdy Chest" },
        sourcePlaces = { "Остров Дряздор", "Gnarldor Isle" },
        text = atlas.localizedField("CATALOG_TEXT_IN_THE_GNARLDOR_ISLE_DELVE_OPEN_THE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_IN_THE_GNARLDOR_ISLE_DELVE_OPEN_THE") },
    [16] = { spell = 3363, route = "fishing",
        text = atlas.localizedField("CATALOG_TEXT_YOU_CAN_ALSO_FIND_THE_EGG_IN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_YOU_CAN_ALSO_FIND_THE_EGG_IN") },
    -- https://warcraft.wiki.gg/wiki/Mysterious_Egg
    [278] = { spell = 61294, route = "loot", price = "3" .. goldCoin,
        reputation = { id = 1105, name = "Оракулы", englishName = "The Oracles", standing = 7 },
        text = atlas.localizedField("CATALOG_TEXT_ITEM_ITEM_39878"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ITEM_ITEM_39878") },
    [1407] = { spell = 336038, route = "loot",
        text = atlas.localizedField("CATALOG_TEXT_THE_EGG_DROPS_FROM_CREATURES_SUCH_AS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THE_EGG_DROPS_FROM_CREATURES_SUCH_AS") },
    [1043] = { spell = 267270, route = "quest",
        text = atlas.localizedField("CATALOG_TEXT_SIDE_HORDE_THE_EGG_DROPS_FROM_CREATURES"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_SIDE_HORDE_THE_EGG_DROPS_FROM_CREATURES") },
    -- https://warcraft.wiki.gg/wiki/Lost_Razorwing_Egg
    [1510] = { spell = 354361, route = "progress",
        text = atlas.localizedField("CATALOG_TEXT_THE_EGGS_DROP_FROM_DEVOURERS_IN_KORTHIA"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THE_EGGS_DROP_FROM_DEVOURERS_IN_KORTHIA") },
    -- https://github.com/kemayo/wow-handynotes-shadowlandstreasures/blob/main/zones/Korthia.lua
    [1511] = { spell = 354362, route = "quest", points = atlas.questGiverWaypoints[64292],
        text = atlas.localizedField("CATALOG_TEXT_WHEN_NPCID_179912_GOES_MISSING_FROM_KEEPER"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_WHEN_NPCID_179912_GOES_MISSING_FROM_KEEPER") },
    -- https://warcraft-secrets.com/guides/riddlers-mind-worm
    [947] = { spell = 243025, route = "loot", finalRewardItem = 147835,
        points = {
            { map = 627, x = .487, y = .418, boss = "Первая страница", englishBoss = "First page", place = "Даларан", englishPlace = "Dalaran" },
            { map = 52, x = .305, y = .280, boss = "Дар искателей разума", englishBoss = "Gift of the Mind-Seekers", place = "Западный Край", englishPlace = "Westfall" },
        },
        text = atlas.localizedField("CATALOG_TEXT_READ_8_PAGES_IN_ORDER_START_AT"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_READ_8_PAGES_IN_ORDER_START_AT") },
    -- https://warcraft-secrets.com/guides/lucid-nightmare
    [961] = { spell = 247402, route = "loot", finalRewardItem = 151623,
        points = { { map = 627, x = .508, y = .540, boss = "Неприметная записка", englishBoss = "Inconspicuous Note",
            place = "Даларан", englishPlace = "Dalaran" } },
        gettingStarted = true,
        text = atlas.localizedField("CATALOG_TEXT_READ_THE_NOTE_UPSTAIRS_IN_CURIOSITIES_MOORE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_READ_THE_NOTE_UPSTAIRS_IN_CURIOSITIES_MOORE") },
    -- https://warcraft-secrets.com/guides/the-hivemind
    -- https://www.wowhead.com/guide/the-hivemind (Lady Chaton at 50, 69 on Court of Stars UiMap 761)
    -- https://www.wowhead.com/guide/dungeon-entrances-wow-kalimdor
    -- https://www.wowhead.com/zone=6988/skyreach
    -- https://www.wowhead.com/guide/raid-entrances-of-the-burning-crusade-6076
    -- https://www.wowhead.com/zone=8079/court-of-stars
    [1025] = { spell = 261395, route = "loot", finalRewardItem = 156798,
        points = {
            { map = 111, x = .658, y = .682, npc = 19227, displayID = 18664, npcName = "Жуль", englishNpcName = "Griftah",
                boss = "Жуль", englishBoss = "Griftah", place = "Шаттрат", englishPlace = "Shattrath" },
            { map = 680, x = .719, y = .626, boss = "Крайки", englishBoss = "Rikei", place = "Сурамар", englishPlace = "Suramar" },
            { map = 680, x = .469, y = .286, boss = "Свет'ун", englishBoss = "Blom'an", place = "Сурамар", englishPlace = "Suramar" },
            { map = 680, x = .203, y = .464, boss = "Зилузуи", englishBoss = "Giluzui", place = "Сурамар", englishPlace = "Suramar" },
            { map = 680, x = .436, y = .818, boss = "Жорилан", englishBoss = "Yorilan", place = "Сурамар", englishPlace = "Suramar" },
            { map = 680, x = .410, y = .695, boss = "Барьер", englishBoss = "Barrier", place = "Сурамар", englishPlace = "Suramar" },
            { map = 114, x = .275, y = .271, boss = "Синий монокль", englishBoss = "Blue monocle", place = "Борейская тундра", englishPlace = "Borean Tundra" },
            { map = 205, x = .440, y = .200, boss = "Сэр Финли Мрргглтон", englishBoss = "Sir Finley Mrrgglton", place = "Мерцающий простор", englishPlace = "Shimmering Expanse" },
            { map = 650, x = .574, y = .279, boss = "Письмо", englishBoss = "Letter", place = "Крутогорье", englishPlace = "Highmountain" },
            { map = 198, x = .444, y = .466, boss = "Письмо", englishBoss = "Letter", place = "Хиджал", englishPlace = "Mount Hyjal" },
            { map = 118, x = .707, y = .733, boss = "Письмо", englishBoss = "Letter", place = "Ледяная Корона", englishPlace = "Icecrown" },
            { map = 388, x = .377, y = .630, boss = "Письмо", englishBoss = "Letter", place = "Танлунские степи", englishPlace = "Townlong Steppes" },
            { map = 204, x = .388, y = .795, boss = "Нестабильная лиловая чешуя", englishBoss = "Volatile Violetscale", place = "Бездонные глубины", englishPlace = "Abyssal Depths" },
            { map = 205, x = .527, y = .221, boss = "Скат-звездочет", englishBoss = "Manta Stargazer", place = "Мерцающий простор", englishPlace = "Shimmering Expanse" },
            { map = 205, x = .683, y = .480, boss = "Китеныш", englishBoss = "Lil' Whaley", place = "Мерцающий простор", englishPlace = "Shimmering Expanse" },
            { map = 204, x = .661, y = .427, boss = "Мрачный Синий Плавник", englishBoss = "Gloomy Bluefin", place = "Бездонные глубины", englishPlace = "Abyssal Depths" },
            { map = 201, x = .600, y = .590, boss = "Старина Вонючик", englishBoss = "Ol' Fishbreath", place = "Лес Келп'тар", englishPlace = "Kelp'thar Forest" },
            { map = 204, x = .454, y = .176, boss = "Карпик", englishBoss = "Little Carp", place = "Бездонные глубины", englishPlace = "Abyssal Depths" },
            { map = 205, x = .534, y = .890, boss = "Алая рыба ярости", englishBoss = "Crimson Angerfish", place = "Мерцающий простор", englishPlace = "Shimmering Expanse" },
            { map = 204, x = .156, y = .830, boss = "Чернорыбица", englishBoss = "The Blackfish", place = "Бездонные глубины", englishPlace = "Abyssal Depths" },
            { map = 542, x = .356, y = .336, boss = "Вход в Небесный Путь", englishBoss = "Skyreach entrance", place = "Пики Арака", englishPlace = "Spires of Arak" },
            { map = 249, x = .7231, y = .5211, boss = "Вход в Чертоги Созидания", englishBoss = "Halls of Origination entrance", place = "Ульдум", englishPlace = "Uldum" },
            { map = 42, x = .470, y = .749, boss = "Вход в рейд Каражан", englishBoss = "Karazhan raid entrance", place = "Перевал Мертвого Ветра", englishPlace = "Deadwind Pass" },
            { map = 64, x = .493, y = .264, boss = "Вход в Курганы Иглошкурых", englishBoss = "Razorfen Downs entrance", place = "Тысяча Игл", englishPlace = "Thousand Needles" },
            { map = 680, x = .507, y = .655, boss = "Вход в Квартал Звезд", englishBoss = "Court of Stars entrance", place = "Сурамар", englishPlace = "Suramar" },
            -- https://wowtools.work/db/creature/api?id=132599
            { map = 761, x = .500, y = .690, npc = 132599, displayID = 82500,
                npcName = "Леди Чатон", englishNpcName = "Lady Chaton", boss = "Леди Чатон", englishBoss = "Lady Chaton", place = "Квартал Звезд", englishPlace = "Court of Stars" },
        },
        gettingStarted = true,
        text = atlas.localizedField("CATALOG_TEXT_BUY_THE_ITEM_27944_FROM_NPC_1"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_BUY_THE_ITEM_27944_FROM_NPC_1") },
    -- https://www.warcrafttavern.com/wow/guides/x-995-mechanocat-guide/
    [1239] = { spell = 294143, route = "purchase", finalRewardItem = 167751, vendorNPC = 150359,
        points = { { map = 1462, x = .6334, y = .4292, npc = 152321, displayID = 92052, npcName = "Корк Разохран", englishNpcName = "Cork Stuttguard",
            boss = "Корк Разохран", englishBoss = "Cork Stuttguard", place = "Мехагон · двор Бондо", englishPlace = "Mechagon · Bondo's Yard" } },
        text = atlas.localizedField("CATALOG_MECHANOCAT"):format(goldCoin),
        englishText = atlas.localeText("enUS", "CATALOG_MECHANOCAT"):format(goldCoin) },
    -- https://warcraft.wiki.gg/wiki/Magmammoth_Harness
    [1612] = { spell = 373859, route = "purchase", finalRewardItem = 192601, vendorNPC = 191135,
        text = atlas.localizedField("CATALOG_MAGMAMMOTH"):format(goldCoin),
        englishText = atlas.localeText("enUS", "CATALOG_MAGMAMMOTH"):format(goldCoin) },
    -- https://www.warcraftmounts.com/mount.php?mountid=1503
    [1634] = { spell = 374194, route = "loot", finalRewardItem = 192790,
        text = atlas.localizedField("CATALOG_TEXT_COMBINE_ITEM_204360_ITEM_204369_NADD_IN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_COMBINE_ITEM_204360_ITEM_204369_NADD_IN") },
    -- https://www.wowhead.com/quest=74787/come-snail-away
    [1729] = { spell = 408313, route = "quest", friendship = 2568, rank = 5,
        text = atlas.localizedField("CATALOG_TEXT_GLIMMEROGG_RACER"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_GLIMMEROGG_RACER") },
    -- https://warcraft-secrets.com/guides/secrets-of-azeroth-world-event
    -- https://www.wowhead.com/quest=77282/artifact-secured
    [1813] = { spell = 424082, route = "event", finalRewardItem = 210022,
        quest = { id = 77282, account = true, name = "Артефакт сохранен", englishName = "Artifact Secured",
            tooltip = atlas.localizedField("CATALOG_TOOLTIP_REWARDS_THE_TORCH_OF_PYRRETH_USED_TO"), englishTooltip = atlas.localeText("enUS", "CATALOG_TOOLTIP_REWARDS_THE_TORCH_OF_PYRRETH_USED_TO") },
        text = atlas.localizedField("CATALOG_TEXT_COMBINE_THREE_BOOSTERS_AT_THE_ARCANE_FORGE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_COMBINE_THREE_BOOSTERS_AT_THE_ARCANE_FORGE") },
}

-- https://www.wowhead.com/guide/vanity-collections/warlords-of-draenor-mount-collectors-guide
for id, reward in pairs({
    [612] = {171620, 116659}, [614] = {171622, 116661}, [627] = {171636, 116674},
    [630] = {171824, 116767}, [636] = {171830, 116773}, [655] = {171849, 116792},
}) do
    atlas.acquisitionNotes[id] = {
        spell = reward[1], route = "loot", finalRewardItem = reward[2],
        text = atlas.localizedField("CATALOG_TEXT_EACH_PLAYER_WHO_GETS_CREDIT_FOR_DEFEATING"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_EACH_PLAYER_WHO_GETS_CREDIT_FOR_DEFEATING"),
    }
end

for _, id in ipairs({ 248, 393, 420, 612, 614, 627, 630, 636, 655, 838, 931, 1057, 1258, 1306, 1362, 1415 }) do
    local boss = atlas.dropSourceInfo[id]
    atlas.acquisitionNotes[id].sourceNames = { boss.boss, boss.englishBoss }
end

-- https://worldofwarcraft.blizzard.com/en-us/news/22864566/the-not-so-secret-life-of-the-hivemind
-- https://warcraft-secrets.com/guides/the-hivemind (Retail platform route)
-- https://www.wowhead.com/guide/the-hivemind (Vashj'ir trades and letter locations)
local platformMoves = "A95 B94 A85 B84 C95 C94 B83 A86 A87 D95 D85 D75 B82 B72 E95 E85 C84 E95 E94 C83 C82 B73\n"
    .. "E100 E97 A88 A78 D76 E87 D66 D56 D55 B63 D45 A68 D46 B64\n"
    .. "E100 E91 E81 A69 E71 E61 E62 B54 B53 E61 E51 B43 D47 B33 D37\n"
    .. "C100 C97 C87 C77 C67 C57 A59 A58 E41 A48 E42 E43 E44 D36 A38 E34 B23 B22 E24 D26 C56 A39 A29 B21 E14 D27 A28 D17\n"
    .. "C100 C91 C81 C71 C61 C51 E15 C41 C31 B11 A18 C21 C22 C12"

local function hivemindTradeSection(key, title, englishTitle, shells, trades, closing)
    local text = { (atlas.localizedField("CATALOG_HIVEMIND_TRADE")):format(shells) }
    local englishText = { (atlas.localeText("enUS", "CATALOG_HIVEMIND_TRADE")):format(shells) }
    for _, trade in ipairs(trades) do
        local index, quantity, item, englishItem = unpack(trade)
        text[#text + 1] = ("{npc:%d} — %d × %s"):format(index, quantity, item)
        englishText[#englishText + 1] = ("{npc:%d} — %d × %s"):format(index, quantity, englishItem)
    end
    if closing then
        text[#text + 1] = "\n" .. closing[1]
        englishText[#englishText + 1] = "\n" .. closing[2]
    end
    return { key = key, title = title, englishTitle = englishTitle,
        text = table.concat(text, "\n"), englishText = table.concat(englishText, "\n") }
end

-- https://www.wowhead.com/guide/the-hivemind (NPCs and their Retail model previews)
local hivemindGuidePoints = {}
local hivemindNPCs = {
    [2] = { npc = 132595, displayID = 82496 }, [3] = { npc = 132596, displayID = 82498 },
    [4] = { npc = 132597, displayID = 82497 }, [5] = { npc = 132598, displayID = 82499 }, [8] = { npc = 132583, displayID = 1995 },
    [13] = { npc = 132568, displayID = 82484 }, [14] = { npc = 132570, displayID = 82486 }, [15] = { npc = 132569, displayID = 82485 },
    [16] = { npc = 132572, displayID = 32263 }, [17] = { npc = 132562, displayID = 37179 }, [18] = { npc = 132571, displayID = 82487 },
    [19] = { npc = 132565, displayID = 82482 }, [20] = { npc = 132566, displayID = 82483 },
}
for index, point in ipairs(atlas.acquisitionNotes[1025].points) do
    local npc = hivemindNPCs[index]
    if npc then
        local guidePoint = {}
        for key, value in pairs(point) do guidePoint[key] = value end
        guidePoint.npc, guidePoint.displayID = npc.npc, npc.displayID
        guidePoint.npcName, guidePoint.englishNpcName = point.boss, point.englishBoss
        hivemindGuidePoints[index] = guidePoint
    else
        hivemindGuidePoints[index] = point
    end
end

-- Step keys are persisted independently of translated headings.
atlas.mountGuides = {
    -- https://www.wowhead.com/mission=679/breaker-two
    [762] = { spell = 189364, sections = {
        { key = "Getting started", title = atlas.localizedField("CATALOG_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_GETTING_STARTED"), completionMount = 762,
            text = atlas.localizedField("CATALOG_TEXT_FOR_THE_RARE_MISSION_IN_A_LEVEL"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_FOR_THE_RARE_MISSION_IN_A_LEVEL") },
    } },
    [1025] = { spell = 261395, points = hivemindGuidePoints, sections = {
        { key = "Getting started", title = atlas.localizedField("CATALOG_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_GETTING_STARTED"),
            text = atlas.localizedField("CATALOG_TEXT_BUY_AND_EQUIP_ITEM_27944_FROM_NPC"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_BUY_AND_EQUIP_ITEM_27944_FROM_NPC") },
        { key = "Green monocle · Skyreach", title = atlas.localizedField("CATALOG_TITLE_GREEN_MONOCLE_SKYREACH"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_GREEN_MONOCLE_SKYREACH"),
            text = atlas.localizedField("CATALOG_TEXT_ENTER_SKYREACH_IN_THE_ZONE_542_ON"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ENTER_SKYREACH_IN_THE_ZONE_542_ON") },
        { key = "Yellow monocle · Halls of Origination", title = atlas.localizedField("CATALOG_TITLE_YELLOW_MONOCLE_HALLS_OF_ORIGINATION"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_YELLOW_MONOCLE_HALLS_OF_ORIGINATION"),
            text = atlas.localizedField("CATALOG_TEXT_ENTER_THE_HALLS_OF_ORIGINATION_ON_THE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ENTER_THE_HALLS_OF_ORIGINATION_ON_THE") },
        { key = "Blue monocle · Letters", title = atlas.localizedField("CATALOG_TITLE_BLUE_MONOCLE_LETTERS"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_BLUE_MONOCLE_LETTERS"),
            text = atlas.localizedField("CATALOG_TEXT_READ_THE_LETTERS_IN_ORDER_N1_ON"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_READ_THE_LETTERS_IN_ORDER_N1_ON") },
        { key = "Red monocle · Vashj’ir", title = atlas.localizedField("CATALOG_TITLE_RED_MONOCLE_VASHJ_IR"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_RED_MONOCLE_VASHJ_IR"),
            text = atlas.localizedField("CATALOG_HIVEMIND_SHELLS", goldCoin),
            englishText = atlas.localeText("enUS", "CATALOG_HIVEMIND_SHELLS"):format(goldCoin) },
        hivemindTradeSection("Vashj’ir · Glittergill Glitter", atlas.localizedField("CATALOG_HIVEMIND_TRADE_500"), atlas.localeText("enUS", "CATALOG_HIVEMIND_TRADE_500"), 500, {
            { 13, 100, "{item:156780}", "{item:156780}" },
            { 14, 50, "{item:156786}", "{item:156786}" },
            { 15, 250, "{item:156783}", "{item:156783}" },
            { 16, 10, "{item:156782}", "{item:156782}" },
            { 17, 50, "{item:156790}", "{item:156790}" },
        }),
        hivemindTradeSection("Vashj’ir · Plankton and lotion", atlas.localizedField("CATALOG_HIVEMIND_TRADE_80"), atlas.localeText("enUS", "CATALOG_HIVEMIND_TRADE_80"), 80, {
            { 16, 2, "{item:156775}", "{item:156775}" },
            { 18, 4, "{item:156776}", "{item:156776}" },
            { 13, 1, "{item:156773}", "{item:156773}" },
            { 19, 3, "{item:156774}", "{item:156774}" },
            { 14, 40, "{item:156789}", "{item:156789}" },
        }, {
            atlas.localizedField("CATALOG_HIVEMIND_PLANKTON"),
            atlas.localeText("enUS", "CATALOG_HIVEMIND_PLANKTON"),
        }),
        hivemindTradeSection("Vashj’ir · Gastropod gloop", atlas.localizedField("CATALOG_HIVEMIND_TRADE_300"), atlas.localeText("enUS", "CATALOG_HIVEMIND_TRADE_300"), 300, {
            { 17, 30, "{item:156771}", "{item:156771}" },
            { 20, 30, "{item:156770}", "{item:156770}" },
            { 13, 3, "{item:156767}", "{item:156767}" },
            { 18, 6, "{item:156788}", "{item:156788}" },
        }, {
            atlas.localizedField("CATALOG_MONOCLE_GLOOP"),
            atlas.localeText("enUS", "CATALOG_MONOCLE_GLOOP"),
        }),
        hivemindTradeSection("Vashj’ir · Cavitation bubbles", atlas.localizedField("CATALOG_HIVEMIND_TRADE_1500"), atlas.localeText("enUS", "CATALOG_HIVEMIND_TRADE_1500"), 1500, {
            { 15, 300, "{item:156761}", "{item:156761}" },
            { 17, 100, "{item:156758}", "{item:156758}" },
            { 19, 20, "{item:156764}", "{item:156764}" },
            { 20, 5, "{item:156787}", "{item:156787}" },
        }),
        { key = "Vashj’ir · Claim the monocle", title = atlas.localizedField("CATALOG_TITLE_VASHJ_IR_CLAIM_THE_MONOCLE"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_VASHJ_IR_CLAIM_THE_MONOCLE"),
            text = atlas.localizedField("CATALOG_TEXT_AT_NPC_8_TRADE_THREE_GOODS_FOR"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_AT_NPC_8_TRADE_THREE_GOODS_FOR") },
        { key = "The Suramar barrier", title = atlas.localizedField("CATALOG_TITLE_THE_SURAMAR_BARRIER"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_THE_SURAMAR_BARRIER"),
            text = atlas.localizedField("CATALOG_TEXT_FOUR_PLAYERS_EQUIP_THEIR_MONOCLES_AND_FIND"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_FOUR_PLAYERS_EQUIP_THEIR_MONOCLES_AND_FIND") },
        { key = "Kittens · Court of Stars", title = atlas.localizedField("CATALOG_TITLE_KITTENS_COURT_OF_STARS"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_KITTENS_COURT_OF_STARS"),
            text = atlas.localizedField("CATALOG_TEXT_MEET_AS_A_GROUP_OF_FIVE_AT"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_MEET_AS_A_GROUP_OF_FIVE_AT") },
        { key = "Phaseshifting platforms", title = atlas.localizedField("CATALOG_TITLE_PHASESHIFTING_PLATFORMS"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_PHASESHIFTING_PLATFORMS"),
            text = atlas.localizedField("CATALOG_HIVEMIND_PLATFORM_MOVES"):format(platformMoves),
            englishText = atlas.localeText("enUS", "CATALOG_HIVEMIND_PLATFORM_MOVES"):format(platformMoves) },
        { key = "The crossing", title = atlas.localizedField("CATALOG_TITLE_THE_CROSSING"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_THE_CROSSING"),
            text = atlas.localizedField("CATALOG_TEXT_BEYOND_THE_DOOR_WALK_TO_THE_STAIRS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_BEYOND_THE_DOOR_WALK_TO_THE_STAIRS") },
        { key = "The Hivemind", title = atlas.localizedField("CATALOG_TITLE_THE_HIVEMIND"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_THE_HIVEMIND"), completionMount = 1025,
            text = atlas.localizedField("CATALOG_TEXT_IN_THE_LAST_ROOM_EACH_PLAYER_STANDS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_IN_THE_LAST_ROOM_EACH_PLAYER_STANDS") },
    } },
}

-- https://warcraft-secrets.com/guides/xy-trustees-gearglider
-- https://warcraft.wiki.gg/wiki/Xy_Trustee%27s_Gearglider (approximate dead-drop positions)
-- https://www.method.gg/guides/mounts/xy-trustees-gearglider-mount-guide
atlas.mountGuides[1482] = { spell = 353264, points = {
    { map = 2371, x = .419, y = .215, boss = "Вход в Манагорн Омега", englishBoss = "Manaforge Omega entrance", place = "К'ареш", englishPlace = "K’aresh" },
    { map = 2460, x = .64, y = .46, approximate = true, boss = "Тайник Ба", englishBoss = "Cartel Ba dead drop", place = "Ядро манагорна", englishPlace = "The Forge Core" },
    { map = 2463, x = .36, y = .20, approximate = true, boss = "Тайник Зо", englishBoss = "Cartel Zo dead drop", place = "Терраса техномантов", englishPlace = "Technomancers’ Terrace" },
    { map = 2465, x = .59, y = .11, approximate = true, boss = "Тайник Ом", englishBoss = "Cartel Om dead drop", place = "Пустоши К'ареша", englishPlace = "Wastes of K’aresh" },
    { map = 2371, x = .420, y = .221, npc = 245344, boss = "Зо'туру", englishBoss = "Zo'turu", place = "К'ареш", englishPlace = "K’aresh" },
}, sections = {
    { key = "Getting started", title = atlas.localizedField("CATALOG_TITLE_GETTING_STARTED"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_GETTING_STARTED"),
        text = atlas.localizedField("CATALOG_TEXT_REACH_RENOWN_8_WITH_THE_MANAFORGE_VANDALS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_REACH_RENOWN_8_WITH_THE_MANAFORGE_VANDALS") },
    { key = "Cartel Ba dead drop", title = atlas.localizedField("CATALOG_TITLE_CARTEL_BA_DEAD_DROP"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_CARTEL_BA_DEAD_DROP"), completionFlag = { id = 92080, account = true },
        text = atlas.localizedField("CATALOG_TEXT_USE_ITEM_249702_AND_ENTER_THE_RAID"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_USE_ITEM_249702_AND_ENTER_THE_RAID") },
    { key = "Cartel Zo dead drop", title = atlas.localizedField("CATALOG_TITLE_CARTEL_ZO_DEAD_DROP"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_CARTEL_ZO_DEAD_DROP"), completionFlag = { id = 92079, account = true },
        text = atlas.localizedField("CATALOG_TEXT_ENTER_MANAFORGE_OMEGA_POINT_1_WITH_ITEM"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ENTER_MANAFORGE_OMEGA_POINT_1_WITH_ITEM") },
    { key = "Cartel Om dead drop", title = atlas.localizedField("CATALOG_TITLE_CARTEL_OM_DEAD_DROP"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_CARTEL_OM_DEAD_DROP"), completionFlag = { id = 92081, account = true },
        text = atlas.localizedField("CATALOG_TEXT_ENTER_THE_RAID_POINT_1_WITH_ITEM"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ENTER_THE_RAID_POINT_1_WITH_ITEM") },
    { key = "Someone Like Me", title = atlas.localizedField("CATALOG_TITLE_SOMEONE_LIKE_ME"), englishTitle = atlas.localeText("enUS", "CATALOG_TITLE_SOMEONE_LIKE_ME"), completionFlag = { id = 92082, account = true, point = 5 },
        text = atlas.localizedField("CATALOG_TEXT_AFTER_COLLECTING_ALL_THREE_DEAD_DROPS_LEAVE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_AFTER_COLLECTING_ALL_THREE_DEAD_DROPS_LEAVE") },
} }

atlas.questRouteGuides = {
    -- https://warcraft.wiki.gg/wiki/Torn_Invitation
    -- https://www.wowhead.com/quest=44057/a-noble-event
    [656] = { spell = 171850,
        starter = {
            text = atlas.localizedField("CATALOG_TEXT_CAN_DROP_FROM_THE_FINAL_WITHERED_ARMY"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CAN_DROP_FROM_THE_FINAL_WITHERED_ARMY"),
        },
        quest = {
            text = atlas.localizedField("CATALOG_TEXT_COMPLETE_FOUR_FOLLOWER_MISSIONS_IN_YOUR_CLASS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_COMPLETE_FOUR_FOLLOWER_MISSIONS_IN_YOUR_CLASS"),
        },
    },
    -- https://warcraft-secrets.com/guides/bound-shadehound
    [1441] = { spell = 344577,
        text = atlas.localizedField("CATALOG_TEXT_REACH_APPRECIATIVE_WITH_NPCID_162804_SOLVE_THE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_REACH_APPRECIATIVE_WITH_NPCID_162804_SOLVE_THE"),
    },
    -- https://warcraft-secrets.com/guides/voidfire-deathcycle
    -- https://worldofwarcraft.blizzard.com/en-us/news/24244442
    [1948] = { spell = 428068,
        text = atlas.localizedField("CATALOG_TEXT_ENTER_THE_ZONE_2404_REVISITED_VISION_OF"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ENTER_THE_ZONE_2404_REVISITED_VISION_OF"),
    },
}

-- Direct grants whose native journal fields name the activity but do not
-- identify how the mount is awarded. Keep existing prices and prerequisites.
atlas.directMountGrants = {
    -- https://www.wowhead.com/quest=12687/into-the-realm-of-shadows
    [221] = { spell = 48778, kind = "Класс", key = "quest",
        source = { "Trainer: Death Knight", "Класс: рыцарь смерти" },
        text = atlas.localizedField("CATALOG_TEXT_COMPLETE_QUEST_12687_IN_THE_DEATH_KNIGHT"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_COMPLETE_QUEST_12687_IN_THE_DEATH_KNIGHT"),
        alternative = { key = "progress",
            text = atlas.localizedField("CATALOG_TEXT_ALLIED_RACE_AND_PANDAREN_DEATH_KNIGHTS_RECEIVE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ALLIED_RACE_AND_PANDAREN_DEATH_KNIGHTS_RECEIVE") } },
    -- Mission 615 awards item 116769 upon success.
    -- https://www.wowhead.com/mission=615/its-a-boat-its-a-plane-its-just-a-riverbeast
    [631] = { spell = 171826, kind = "Квест", key = "quest", source = {
        "Задание гарнизона: Это корабль... нет, самолет... Нет, это просто речное чудище.",
        "Garrison Mission: It's a Boat, It's a Plane, It's... Just a Riverbeast.",
    },
        text = atlas.localizedField("CATALOG_TEXT_GARRISON_MISSION_MISSION_615_IT_S_A"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_GARRISON_MISSION_MISSION_615_IT_S_A") },
    -- https://www.wowhead.com/mission=679/breaker-two
    [762] = { spell = 189364, kind = "Квест", key = "quest", source = {
        "Задание гарнизона: Разрушительная пара", "Garrison Mission: Breaker Two",
    },
        text = atlas.localizedField("CATALOG_TEXT_GARRISON_MISSION_MISSION_679_BREAKER_TWO"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_GARRISON_MISSION_MISSION_679_BREAKER_TWO") },
    -- https://www.wowhead.com/quest=40378/enter-the-illidari-ashtongue
    [780] = { spell = 200175, kind = "Класс", key = "quest",
        source = { "Класс: охотник на демонов", "Class: Demon Hunter" },
        text = atlas.localizedField("CATALOG_TEXT_ACCEPT_ILLIDAN_S_GIFT_AND_INTERACT_WITH"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ACCEPT_ILLIDAN_S_GIFT_AND_INTERACT_WITH") },
    -- https://warcraft.wiki.gg/wiki/Renown_(Shadowlands)#Necrolord
    -- https://worldofwarcraft.blizzard.com/en-gb/news/23691032/new-covenant-mounts-coming-in-chains-of-domination
    [1484] = { spell = 353856, kind = "Добыча", key = "progress", subtype = "Известность", covenant = 3, renown = 45 },
    [1490] = { spell = 353872, kind = "Добыча", key = "progress", subtype = "Известность", covenant = 2, renown = 45 },
    [1492] = { spell = 353875, kind = "Добыча", key = "progress", subtype = "Известность", covenant = 1, renown = 45 },
    [1495] = { spell = 353883, kind = "Добыча", key = "progress", subtype = "Известность", covenant = 4, renown = 45 },
    -- https://worldofwarcraft.blizzard.com/en-us/news/24294369/
    [2821] = { spell = 1266211, kind = "Достижение", key = "pvp", subtype = "Арена", seasonal = true,
        source = { 'Достижение: "Гладиатор: 2-й сезон Midnight"\nКатегория: PvP',
            'Achievement: "Gladiator: Midnight Season 2"\nCategory: PvP',
            'Achievement: "Gladiator: Midnight Season 2"\nCategory: Player vs. Player',
            'Achievement: Gladiator: Midnight Season 2\nCategory: Player vs. Player' } },
    -- https://news.blizzard.com/en-us/article/24316983/last-call-to-pre-purchase-craft-new-adventures-with-d-d-world-of-warcraft
    [3133] = { spell = 1311627, kind = "Акция", key = "promotion", state = "unknown",
        source = { "Промоакция", "Promotion" },
        text = atlas.localizedField("CATALOG_TEXT_THE_CODE_COMES_WITH_LIMITED_RUN_D"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THE_CODE_COMES_WITH_LIMITED_RUN_D") },
}

for _, id in ipairs({ 1357, 1369, 1388, 1399 }) do
    local offer = atlas.reviewedVendorOffers[id]
    atlas.directMountGrants[id] = { spell = offer.spell, kind = "Торговец", key = "progress", subtype = "Известность",
        covenant = offer.covenant, renown = offer.renown, alternate = true }
end

-- https://www.warcraftmounts.com/class.php
local function classLevelGrant(spells, source, text, englishText)
    for id, spell in pairs(spells) do
        atlas.directMountGrants[id] = { spell = spell, kind = "Класс", key = "progress",
            source = source, text = text, englishText = englishText }
    end
end
classLevelGrant({
    [41] = 13819, [84] = 23214, [149] = 34767, [150] = 34769, [350] = 69820, [351] = 69826,
    [367] = 73629, [368] = 73630, [1046] = 270562, [1047] = 270564, [1225] = 290608,
    [1568] = 363613, [2233] = 453785,
}, { "Паладин", "Paladin", "Старинное", "Legacy", "Задание.", "Quest" },
    atlas.localizedField("CATALOG_CLASS_PALADIN"),
    atlas.localeText("enUS", "CATALOG_CLASS_PALADIN"))
classLevelGrant({ [17] = 5784, [83] = 23161 }, { "Класс: чернокнижник", "Class: Warlock" },
    atlas.localizedField("CATALOG_CLASS_WARLOCK"), atlas.localeText("enUS", "CATALOG_CLASS_WARLOCK"))

-- The exact journal amount and seller delimit each missing price link.
do
    local function offer(spell, name, englishName, legacyPrice, price)
        return { spell = spell, name = name, englishName = englishName, legacyPrice = legacyPrice, price = price }
    end
    local function iconPrice(amount, resource, texture)
        return ("%d|H%s|h|TInterface\\ICONS\\%s:0|t|h"):format(amount, resource, texture)
    end
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/08%20-%20PvP/Battlegrounds/Alterac%20Valley.lua
    local function honorOffer(spell, faction, name, englishName)
        return offer(spell, name, englishName, "2000|tinterface\\pvpframe\\pvpcurrency-honor-" .. faction .. ".blp:0|t",
            iconPrice(15, "item:137642", "Ability_PVP_GladiatorMedallion.BLP"))
    end
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/f2c9335ec4eeafc87c83d0e525ad84f6c4d5491f/.contrib/.db/standard/08%20-%20PvP/Mounts.lua
    local function saddleOffer(spell, alliance)
        return offer(spell, alliance and "некролорд Сайп" or "страж смерти Нетариан",
            alliance and "Necrolord Sipe" or "Deathguard Netharian",
            "1|tinterface\\icons\\achievement_bg_kill_on_mount.blp:0|t",
            iconPrice(1, "item:103533", "ACHIEVEMENT_BG_KILL_ON_MOUNT.BLP"))
    end
    local function marlOffer(spell, name, englishName, amount)
        return offer(spell, name, englishName, tostring(amount),
            iconPrice(amount, "currency:3316", "INV_112_RaidTrinkets_VoidPrism.BLP"))
    end
    local coin = "|TINTERFACE\\MONEYFRAME\\UI-GOLDICON.BLP:0|t"
    local function goldCorrection(spell, item, name, englishName, place, englishPlace, oldGold, newGold, extra)
        local old = oldGold .. coin
        local review = offer(spell, name, englishName, old:lower(), newGold .. coin .. (extra or ""))
        review.item = item
        review.native = {
            "Торговец: " .. name .. "\nЗона: " .. place .. "\nЦена: " .. old,
            "Vendor: " .. englishName .. "\nZone: " .. englishPlace .. "\nCost: " .. old,
        }
        return review
    end
    local function swiftGryphon(spell, item)
        return goldCorrection(spell, item, "Таннек Каменный Клюв", "Tannec Stonebeak", "Штормград",
            "Stormwind City", 50, 100)
    end
    local function tournamentOffer(spell, item, name, englishName)
        return goldCorrection(spell, item, name, englishName, "Ледяная Корона", "Icecrown",
            500, 500, " + " .. iconPrice(5, "currency:241", "Ability_Paladin_ArtofWar.BLP"))
    end
    atlas.reviewedMerchantPrices = {
        -- Blizzard ItemSparse base prices and Retail merchant stock for the exact teaching items.
        [93] = goldCorrection(23229, 18777, "Кейти Стокс", "Katie Stokx", "Штормград", "Stormwind City", 1, 10),
        [104] = goldCorrection(23250, 18796, "Огунаро Волкопас", "Ogunaro Wolfrunner", "Оргриммар", "Orgrimmar", 1, 10),
        [108] = honorOffer(23509, "horde", "Джорек Железнобок", "Jorek Ironside"),
        [109] = honorOffer(23510, "alliance", "Тантальдис Снегоблеск", "Thanthaldis Snowgleam"),
        [132] = swiftGryphon(32242, 25473),
        [137] = swiftGryphon(32289, 25527),
        [138] = swiftGryphon(32290, 25528),
        [139] = swiftGryphon(32292, 25529),
        -- ATT Argent Tournament and Retail merchant stock include five Champion's Seals.
        -- https://www.wowhead.com/currency=241/champions-seal
        [318] = tournamentOffer(65637, 46745, "Иризи", "Irisee"),
        [319] = tournamentOffer(65638, 46744, "Руок Хищная Хватка", "Rook Hawkfist"),
        [320] = tournamentOffer(65639, 46751, "Треллис Утреннее Солнце", "Trellis Morningsun"),
        [321] = tournamentOffer(65640, 46752, "капрал Артур Флю", "Corporal Arthur Flew"),
        [322] = tournamentOffer(65641, 46750, "Дору Громовой Рог", "Doru Thunderhorn"),
        [323] = tournamentOffer(65642, 46747, "Рилли Веретень", "Rillie Spindlenut"),
        [324] = tournamentOffer(65643, 46748, "Деррик Пегобород", "Derrick Brindlebeard"),
        [325] = tournamentOffer(65644, 46743, "Самамба", "Samamba"),
        [326] = tournamentOffer(65645, 46746, "Элиза Киллиан", "Eliza Killian"),
        [327] = tournamentOffer(65646, 46749, "Фрека Кровавый Топор", "Freka Bloodaxe"),
        -- https://worldofwarcraft.blizzard.com/en-us/news/9135375
        -- https://www.wowhead.com/item=44791/noblegarden-chocolate
        [430] = offer(102349, "торговец Сада чудес", "Noblegarden Merchant",
            "500|tinterface\\icons\\achievement_noblegarden_chocolate_egg.blp:0|t",
            iconPrice(500, "item:44791", "ACHIEVEMENT_NOBLEGARDEN_CHOCOLATE_EGG.BLP")),
        [755] = saddleOffer(183889, true),
        [844] = saddleOffer(223578, true),
        [873] = saddleOffer(229487, true),
        [876] = saddleOffer(229512, true),
        [900] = saddleOffer(232523, true),
        [901] = saddleOffer(232525, false),
        [945] = saddleOffer(242896, true),
        [1027] = saddleOffer(261433, true),
        [1045] = saddleOffer(270560, false),
        [1050] = saddleOffer(272481, true),
        [1196] = saddleOffer(281890, false),
        [1197] = saddleOffer(281889, false),
        -- Blizzard 12.1.5.70688 Mount.db2 includes the currency ID on all four prices.
        -- https://worldofwarcraft.blizzard.com/en-us/news/24244461
        [2915] = marlOffer(1271698, "сержант Ворнин", "Sergeant Vornin", 6000),
        [2988] = marlOffer(1294648, "Кифаан", "Kifaan", 15),
        [2990] = marlOffer(1294663, "Кифаан", "Kifaan", 15),
        [3033] = marlOffer(1297427, "Кифаан", "Kifaan", 15),
    }
    for id, review in pairs(atlas.journalVendorPriceCorrections or {}) do
        atlas.reviewedMerchantPrices[id] = review
    end

    local function sellerPrice(name, englishName, price)
        return { name = name, englishName = englishName, price = price }
    end
    local function missingPrice(spell, name, englishName, price, native)
        return { spell = spell, native = native or { "Торговец: " .. name, "Vendor: " .. englishName },
            prices = { sellerPrice(name, englishName, price) } }
    end
    local function missingZonePrice(spell, name, englishName, price, zone, englishZone)
        return missingPrice(spell, name, englishName, price, {
            "Торговец: " .. name .. "\nЗона: " .. zone,
            "Vendor: " .. englishName .. "\nZone: " .. englishZone,
        })
    end
    local function goldPrice(amount)
        return amount .. "|TInterface\\MoneyFrame\\UI-GoldIcon.blp:0|t"
    end
    local orderResources = iconPrice(1000, "currency:1220", "INV_OrderHall_OrderResources")
    local anima = iconPrice(5000, "currency:1813", "Spell_AnimaBastion_Orb.BLP")
    -- ATT Standard Zones lists the 2,500 gold base cost for both 128526 and 128527.
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L86761-L86790
    local felboarGold = goldPrice(2500)
    local denjai = sellerPrice("темный охотник Дэнжай", "Shadow Hunter Denjai", felboarGold)
    local krethos = sellerPrice("воздаятель Кретос", "Vindicator Krethos", felboarGold)
    -- Exact Blizzard Mount.db2 12.1.5 source blocks with no Cost field.
    atlas.reviewedMissingMerchantPrices = {
        -- https://www.wowhead.com/currency=391/tol-barad-commendation
        [394] = missingPrice(88741, "интендант Брейзи", "Quartermaster Brazie",
            iconPrice(200, "currency:391", "Achievement_Zone_TolBarad.blp"), {
                "Торговец: интендант Брейзи\nЗона: полуостров Тол Барад\nФракция: защитники Тол Барада – превознесение",
                "Vendor: Quartermaster Brazie\nZone: Tol Barad Peninsula\nFaction: Baradin's Wardens - Exalted",
            }),
        -- https://www.wowhead.com/item=87774/reins-of-the-heavenly-golden-cloud-serpent
        [475] = missingPrice(127164, "ткач туманов Ку", "Mistweaver Ku", iconPrice(100000, "currency:777", "TimelessCoin"), {
            "Торговец: ткач туманов Ку\nЗона: Вневременный остров\nФракция: император Шаохао - превознесение",
            "Vendor: Mistweaver Ku\nZone: Timeless Isle\nFaction: Emperor Shaohao - Exalted",
        }),
        -- https://www.wowhead.com/guide/legion-mounts
        [663] = missingPrice(213115, "безумный торговец", "The Mad Merchant", goldPrice(2000000)),
        [768] = { spell = 190977, prices = { denjai, krethos }, native = {
            "Торговец: темный охотник Дэнжай\nЗона: Танаанские джунгли\nФракция: Охотники за головами - превознесение"
                .. "\n\nТорговец: воздаятель Кретос\nЗона: Танаанские джунгли\nФракция: Длань Пророка - превознесение",
            "Vendor: Shadow Hunter Denjai\nZone: Tanaan Jungle\nFaction: Vol'jin's Headhunters - Exalted"
                .. "\n\nVendor: Vindicator Krethos\nZone: Tanaan Jungle\nFaction: Hand of the Prophet - Exalted",
        } },
        -- https://www.wowhead.com/item=142398/darkwater-skate
        [855] = missingZonePrice(228919, "Галисса Солнечная Роса", "Galissa Sundew",
            iconPrice(500, "item:124669", "INV_Misc_Fish_51"), "остров Новолуния", "Darkmoon Island"),
        -- https://www.wowhead.com/npc=100661/pan-the-kind-hand
        [870] = missingZonePrice(229438, "Пань Добрые Руки", "Pan the Kind Hand", orderResources, "Приют Стрелка", "Trueshot Lodge"),
        [872] = missingZonePrice(229439, "Пань Добрые Руки", "Pan the Kind Hand", orderResources, "Приют Стрелка", "Trueshot Lodge"),
        -- https://www.wowhead.com/spell=231434/shadowblades-murderous-omen
        [889] = missingZonePrice(231523, "Зан Кругореззик", "Zan Shivsproket", orderResources, "Даларан", "Dalaran"),
        [890] = missingZonePrice(231524, "Зан Кругореззик", "Zan Shivsproket", orderResources, "Даларан", "Dalaran"),
        [891] = missingZonePrice(231525, "Зан Кругореззик", "Zan Shivsproket", orderResources, "Даларан", "Dalaran"),
        -- https://www.wowhead.com/item=143637/hellblazing-reins-of-the-brimstone-wrathsteed
        [930] = missingZonePrice(238452, "Калид", "Calydus", orderResources, "разлом Зловещего Шрама", "Dreadscar Rift"),
        -- https://www.wowhead.com/currency=1813/reservoir-anima
        -- https://www.wowhead.com/guide/grateful-offering-anima-conductor-currency-shadowlands
        [1420] = missingZonePrice(340503, "Веретенос", "Spindlenose",
            anima .. " + " .. iconPrice(5, "currency:1885", "INV_Misc_OrnateBox"), "Арденвельд", "Ardenweald"),
        -- https://www.wowhead.com/item=232901/lunar-launcher
        [2327] = missingPrice(472253, "Лунный фестиваль", "Lunar Festival",
            iconPrice(75, "item:21100", "INV_Misc_ElvenCoins"), { "Продавец: Лунный фестиваль", "Vendor: Lunar Festival" }),
        -- https://www.wowhead.com/item=233058/soweezis-vintage-waveshredder
        [2333] = missingPrice(473137, "Спокс", "Soweezi", iconPrice(10000, "currency:3090", "INV_Siren_Isle_FlameBlessed_Iron"),
            { "Зона: остров Сирен\nПродавец: Спокс", "Zone: Siren Isle\nVendor: Soweezi" }),
        -- https://www.wowhead.com/guide/collections/the-war-within/mounts
        [2519] = missingZonePrice(1226421, "Ларс Бронсмэльт", "Lars Bronsmaelt",
            iconPrice(8125, "currency:2815", "Spell_Azerite_Essence14.BLP"), "Тайносводье", "Hallowfall"),
        -- https://www.wowhead.com/currency=3546/coiled-filament
        [3019] = missingZonePrice(1297216, "вторая помощница Склизз", "Second Mate Sluggs",
            iconPrice(2500, "currency:3546", "INV_12_Profession_QuestandCrafting_SparkShard_Green"), "Спиральный остров", "The Coiled Isle"),
    }
end

-- Vicious Saddle merchant stock, matched to the Retail teaching spells.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/f2c9335ec4eeafc87c83d0e525ad84f6c4d5491f/.contrib/.db/standard/08%20-%20PvP/Mounts.lua#L5-L167
local saddleMerchants = {
    Alliance = { npc = 73190, map = 84, x = .768, y = .656, name = "Некролорд Сайп", englishName = "Necrolord Sipe",
        place = "Штормград", englishPlace = "Stormwind City" },
    Horde = { npc = 73151, map = 85, x = .418, y = .730, name = "Страж смерти Нетариан", englishName = "Deathguard Netharian",
        place = "Оргриммар", englishPlace = "Orgrimmar" },
}
atlas.saddlePurchases = {}
local function saddlePurchase(expansion, season, alliance, horde)
    for faction, reward in pairs({ Alliance = alliance, Horde = horde }) do
        atlas.saddlePurchases[reward[1]] = {
            spell = reward[2], item = reward[3], faction = faction,
            merchant = saddleMerchants[faction], expansion = expansion, season = season,
        }
    end
end
saddlePurchase("Shadowlands", 1, { 1351, 327407, 184014 }, { 1352, 327408, 184013 })
saddlePurchase("Shadowlands", 2, { 1460, 348770, 186178 }, { 1459, 348769, 186179 })
saddlePurchase("Shadowlands", 3, { 1452, 347256, 187681 }, { 1451, 347255, 187680 })
saddlePurchase("Shadowlands", 4, { 1465, 349824, 187644 }, { 1466, 349823, 187642 })
saddlePurchase("Dragonflight", 1, { 1688, 394737, 201789 }, { 1689, 394738, 201788 })
saddlePurchase("Dragonflight", 2, { 1740, 409034, 205246 }, { 1741, 409032, 205245 })
saddlePurchase("Dragonflight", 3, { 1819, 424534, 210070 }, { 1820, 424535, 210069 })
saddlePurchase("Dragonflight", 4, { 2056, 434470, 213439 }, { 2057, 434477, 213440 })
saddlePurchase("The War Within", 1, { 2211, 449325, 223511 }, { 2150, 447405, 221813 })
saddlePurchase("The War Within", 2, { 2300, 466146, 229989 }, { 2299, 466145, 229988 })
saddlePurchase("The War Within", 3, { 2570, 1234820, 243157 }, { 2571, 1234821, 243159 })
saddlePurchase(nil, nil, { 422, 100332, 70909 }, { 423, 100333, 70910 })

-- Quest IDs linked in scrolls. A resettable turn-in is not permanent progress,
-- even when the quest is no longer in the log and its frequency is unavailable.
-- ATT bab4c3d, db/Standard/Categories: isDaily, isWeekly, isMonthly, isWorldQuest, repeatable.
atlas.repeatableGuideQuests = {
    [6983] = true, [7043] = true, -- You're a Mean One... (Winter Veil)
    [11050] = true, [13425] = true, [13559] = true, [13889] = true, [13903] = true, [13904] = true,
    [13905] = true, [29035] = true, [29037] = true, [29038] = true, [29040] = true, [42922] = true,
    [43798] = true, [43943] = true, [44892] = true, [44893] = true, [44894] = true, [44895] = true,
    [56335] = true, [57008] = true, [58454] = true, [58879] = true, [59607] = true, [60283] = true,
    [63545] = true, [63594] = true, [63753] = true, [63772] = true, [64867] = true, [65089] = true,
    [65840] = true, [66042] = true, [66419] = true, [77281] = true, [78319] = true, [78821] = true,
    [83333] = true, -- Gearing Up for Trouble, separate from the four weekly cache flags.
    [84993] = true, [85460] = true, [85722] = true, [85806] = true, [85807] = true, [85808] = true,
    [85809] = true, [85810] = true, [85869] = true, [85879] = true, [86447] = true, [86464] = true,
    [86465] = true, [86486] = true, [87001] = true, [87343] = true, [87345] = true, [87405] = true,
    [87546] = true, [89354] = true, [89490] = true, [90122] = true, [90123] = true, [90124] = true,
    [90125] = true, [90126] = true, [90127] = true, [90545] = true, [91093] = true, [91197] = true,
    [94492] = true,
}

-- Repeatable quest steps needed for acquisition, not the final reward quest
-- or the NPC's loot lockout. Unlisted mounts have unknown frequency.
-- Sources: https://www.warcraftmounts.com/mounts/<slug>.php
atlas.questFrequencies = {
    [55] = "daily",    -- winterspringfrostsaber
    [311] = "daily",   -- venomhideravasaur
    [1329] = "daily",  -- springfuralpaca
    [1391] = "daily",  -- loyalgorger
    [1414] = "daily",  -- sinrunnerblanchy
    [1511] = "daily",  -- maeliethewanderer
    [2561] = "weekly", -- curiousslateback (quest reward cache)
}

local function stablesTraining(spell, alliance, horde)
    local function training(route)
        local capture, first, last = unpack(route)
        local quests = { capture }
        for id = first, last do quests[#quests + 1] = id end
        return { quests = quests, finalQuest = last }
    end
    return { spell = spell, variants = {
        Alliance = training(alliance), Horde = training(horde),
    } }
end

atlas.periodicQuestChains = {
    -- The taming quest precedes the daily training sequence.
    -- https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-stables
    [609] = stablesTraining(171617, { 36916, 36983, 36994 }, { 36912, 37048, 37059 }),
    [615] = stablesTraining(171623, { 36915, 37015, 37021 }, { 36946, 37063, 37069 }),
    [628] = stablesTraining(171637, { 36913, 36995, 37004 }, { 36944, 37032, 37041 }),
    [629] = stablesTraining(171638, { 36918, 37005, 37013 }, { 36945, 37071, 37079 }),
    [637] = stablesTraining(171831, { 36911, 36971, 36982 }, { 36917, 37093, 37104 }),
    [647] = stablesTraining(171841, { 36914, 37022, 37028 }, { 36950, 37105, 37111 }),
    -- Each falcosaur has one capital visit with alternatives in Alliance, Horde order.
    -- https://www.wowhead.com/guide/falcosaur-obtaining-falcosaur-mounts-pets-toys-4788
    [793] = { spell = 213158, finalQuest = 45020, quests = {
        44990, { 44991, 44993 }, 44996, 44998, 45000, 45002, 45004, 45006, 45008, 45010, 45012, 45014, 45016, 45018, 45020,
    } },
    [794] = { spell = 213164, finalQuest = 44988, quests = {
        44973, { 44974, 44975 }, 44976, 44977, 44978, 44979, 44980, 44981, 44982, 44983, 44984, 44985, 44986, 44987, 44988,
    } },
    [795] = { spell = 213163, finalQuest = 44969, quests = {
        44948, { 44949, 44971 }, 44950, 44953, 44954, 44956, 44957, 44958, 44959, 44960, 44961, 44962, 44967, 44968, 44969,
    } },
    [796] = { spell = 213165, finalQuest = 45019, quests = {
        44989, { 44992, 44994 }, 44995, 44997, 44999, 45001, 45003, 45005, 45007, 45009, 45011, 45013, 45015, 45017, 45019,
    } },
    -- https://www.wowhead.com/guide/raising-kuafon-your-loyal-pterrordax-companion-6122
    [1043] = { spell = 267270, faction = "Horde", finalQuest = 50944, quests = {
        50393, 50394, 50402, 52305, 50395, 50401, 50412, 52447, 50396,
        50886, 50887, 50900, 52748, 50397, 50940, 50942, 50943, 50944,
    } },
    -- https://www.wowhead.com/quest=47226/the-orphaned-hatchling
    -- https://www.wowhead.com/quest=55462/the-wanderers-call
    [1249] = { spell = 297560, faction = "Horde", finalQuest = 55798, quests = {
        47226, 47259, 48527, 47311, 47272, 47312, 51990, 51998, 47418,
        47261, 48581, 47310, 47260, 52855, 52857, 55254, 55252, 55253, 55258,
        55462, 55504, 55503, 55506, 55505, 55507, 55247, 55795, 55796, 55797, 55798,
    } },
    -- Fixed quests in the egg, larva, hatchling and saddle stages.
    -- https://www.wowhead.com/guide/shadowbarb-drone-mount-pet-toy
    [1320] = { spell = 316339, finalQuest = 58866, quests = {
        58802, 58803, 58804, 58810, 58811, 58812, 58813, 58829, 58830, 58863, 58865, 58866,
    } },
    [1391] = { spell = 333027, chain = true },
    -- The seven feedings and the immediate reward quest.
    -- https://www.wowhead.com/quest=65732/the-patient-bufonid
    [1569] = { spell = 363701, finalQuest = 65732, quests = { 65727, 65725, 65726, 65728, 65729, 65730, 65731, 65732 } },
    [1639] = { spell = 374247, chain = true },
    -- The six quests are split across four daily batches.
    -- https://www.wowhead.com/quest=90769/a-blue-for-you
    [2560] = { spell = 1233559, finalQuest = 90769, quests = { 90663, 90729, 90747, 90773, 90770, 90769 } },
    -- Use the one-time quests, whose names are reused by the post-reward dailies.
    -- https://worldofwarcraft.blizzard.com/en-gb/news/24293963
    -- https://www.wowhead.com/quest=96305/the-innocent-essence
    [2980] = { spell = 1292668, finalQuest = 96305, quests = { 96267, 96276, 96273, 96275, 96271, 96305 } },
}
for mountID in pairs(atlas.periodicQuestChains) do atlas.questFrequencies[mountID] = "daily" end

-- Reviewed acquisition types and details for incomplete journal entries.
local shopSource = { "Внутриигровой магазин", "In-Game Shop" }
local standaloneShop = { atlas.localizedField("CATALOG_SHOP_STANDALONE"), atlas.localeText("enUS", "CATALOG_SHOP_STANDALONE") }
atlas.standaloneShopSource = standaloneShop

-- Edition rewards also sold separately. This does not track current stock or prices.
-- https://worldofwarcraft.blizzard.com/en-us/news/24247008/gear-up-for-the-holidays-with-big-savings
-- https://www.wowhead.com/news/world-of-warcraft-summer-sale-save-up-to-50-off-select-mounts-pets-toys-and-381903
atlas.editionShopOffers = {
    [468] = { spell = 124659, standalone = true },
    [600] = { spell = 155741, standalone = true },
    [1289] = { spell = 307932, standalone = true },
    [1556] = { spell = 359843, standalone = true },
    [1792] = { spell = 417888, standalone = true },
}

-- https://worldofwarcraft.blizzard.com/en-us/news/24242435
local outlandPacks = {
    native = { "Событие: Burning Crusade Classic", "Промоакция: Burning Crusade Classic", "Promotion: Burning Crusade Classic" },
    source = atlas.localizedField("CATALOG_SOURCE_INCLUDED_IN_THE_OUTLAND_HEROIC_PACK_AND"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_INCLUDED_IN_THE_OUTLAND_HEROIC_PACK_AND"),
}
-- https://worldofwarcraft.blizzard.com/en-us/news/24177508
local pandariaPacks = {
    native = { "Промоакция: Mists of Pandaria Classic", "Promotion: Mists of Pandaria Classic" },
    source = atlas.localizedField("CATALOG_SOURCE_INCLUDED_IN_THE_SHA_INFUSED_HEROIC_PACK"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_INCLUDED_IN_THE_SHA_INFUSED_HEROIC_PACK"),
}
local function classicPackReward(spell, packs)
    return { spell = spell, replacesKind = "Акция", alternateKind = "Событие", kind = "Магазин",
        replacesSource = packs.native, source = packs.source, englishSource = packs.englishSource }
end
local alteracAchievement = {
    'Достижение: "И все дружно до Альтерака..."\nКатегория: Альтеракская долина',
    'Достижение: "А вот раньше на Альтераке..."\nКатегория: Альтеракская долина',
    "Achievement: Alterac Valley of Olde\nCategory: Alterac Valley",
}
local korrakSource = atlas.L("SOURCE_KORRAKS_REVENGE")

-- The anniversary world bosses have separate daily loot flags. Quest 60215
-- is the weekly turn-in for defeating all three, not their loot lockout.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/84596b1/.contrib/.db/standard/21%20-%20Holidays/WoW%20Anniversary.lua
-- https://news.blizzard.com/en-us/article/24316098/join-the-world-of-warcraft-22nd-anniversary-celebration
local anniversaryDoomwalker = { kind = "loot", map = 71, place = "Танарис", englishPlace = "Tanaris",
    npc = 167749, boss = "Предвестник Рока", englishBoss = "Doomwalker",
    x = .621, y = .584, frequency = "daily", quest = 60214 }
local anniversaryArchavon = { kind = "loot", map = 71, place = "Танарис", englishPlace = "Tanaris",
    npc = 227257, boss = "Аркавон Страж Камня", englishBoss = "Archavon the Stone Watcher",
    x = .460, y = .289, frequency = "daily", quest = 84256,
    ordinaryRateReference = true, alternatives = { anniversaryDoomwalker } }
local function anniversaryLoot(source, spell, item, eventOnly, faction)
    local route = {}
    for key, value in pairs(source) do route[key] = value end
    route.spell, route.item, route.eventOnly = spell, item, eventOnly
    route.faction = faction
    return route
end
local function korrakReward(spell, item, faction)
    -- https://news.blizzard.com/en-us/article/23873404/updated-nov-10-celebrate-18-years-of-world-of-warcraft
    return { kind = "pvp", spell = spell, item = item, quest = 63953, map = 1537,
        place = "Альтеракская долина", englishPlace = "Alterac Valley", name = "Месть Коррака",
        englishName = "Korrak's Revenge", currency = 1166, required = 200, faction = faction, eventOnly = true }
end
-- Reviewed vendor offers for the Doomwalker rewards are keyed by the same mountIDs.
atlas.anniversaryRoutes = {
    [286] = anniversaryLoot(anniversaryArchavon, 61465, 43959, nil, "Alliance"),
    [287] = anniversaryLoot(anniversaryArchavon, 61467, 44083, nil, "Horde"),
    [293] = anniversaryLoot(anniversaryDoomwalker, 62048, 186469, true),
    [473] = { kind = "loot", spell = 127158, item = 87771, map = 71, place = "Танарис", englishPlace = "Tanaris",
        npc = 226646, boss = "Ша Злости", englishBoss = "Sha of Anger", x = .337, y = .556,
        frequency = "daily", quest = 84282, ordinaryRateReference = true },
    [1285] = korrakReward(306421, 172023, "Horde"),
    [1292] = korrakReward(308250, 172022, "Alliance"),
    [1798] = anniversaryLoot(anniversaryDoomwalker, 420097, 208572, true),
}
-- Estimated attempts per drop for the anniversary cards. Wowhead pools multiple anniversaries.
-- https://www.wowhead.com/npc=167749/doomwalker#drops (2026-11-30)
atlas.anniversaryLootRates = {
    [167749] = {
        [293] = 10, [1798] = 100,
    },
}
local function sourceRequirement(spell, detail, replacesSource)
    local rewardToken = ("{item:%d}"):format(detail.reward.item)
    return { spell = spell, replacesKind = detail.replacesKind or "Исследование", kind = detail.kind or "Исследование",
        requirements = detail, replacesSource = replacesSource or { "Зона: " .. detail.place, "Zone: " .. detail.englishPlace },
        source = atlas.localizedField("CATALOG_SOURCE_REQUIREMENTS"):format(
            useEnglishNames and detail.englishPlace or detail.place, detail.condition, rewardToken),
        englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_REQUIREMENTS", detail.englishPlace, detail.englishCondition, rewardToken),
    }
end
local covenantQuestRegions = {
    kyrian = { "кирии", "Kyrian", "Бастион", "Bastion" },
    venthyr = { "вентиры", "Venthyr", "Ревендрет", "Revendreth" },
    nightFae = { "ночной народец", "Night Fae", "Арденвельд", "Ardenweald" },
    necrolord = { "некролорды", "Necrolord", "Малдраксус", "Maldraxxus" },
}
local function covenantQuestReward(spell, item, quest, covenant, renown, originalKind)
    local link = ("{quest:%d}"):format(quest)
    local name, englishName, place, englishPlace = unpack(covenantQuestRegions[covenant])
    local russian = "Ковенант: " .. name .. "\nЗона: " .. place
    local english = "Covenant: " .. englishName .. "\nZone: " .. englishPlace
    local requirement = renown and atlas.localizedField("CATALOG_RENOWN_SUFFIX"):format(renown) or ""
    local englishRequirement = renown and atlas.localeText("enUS", "CATALOG_RENOWN_SUFFIX", renown) or ""
    return { spell = spell, item = item, quests = { quest }, kind = "Квест",
        replacesKind = originalKind or "Добыча", replacesSource = { russian, english },
        source = atlas.localizedField("CATALOG_COVENANT_QUEST"):format(link,
            useEnglishNames and englishName or name, useEnglishNames and englishPlace or place) .. requirement,
        englishSource = atlas.localeText("enUS", "CATALOG_COVENANT_QUEST", link, englishName, englishPlace) .. englishRequirement }
end

-- https://www.wowhead.com/item=180727/shimmermist-runner
-- https://www.wowhead.com/npc=171767/shizgher
local function shimmermistRunnerSource()
    local condition = atlas.localizedField("CATALOG_SHIMMERMIST_RUNNER")
    local englishCondition = atlas.localeText("enUS", "CATALOG_SHIMMERMIST_RUNNER")
    local detail = sourceRequirement(332252, {
        npc = 171767, name = "Шизгер", englishName = "Shizgher",
        place = "Арденвельд", englishPlace = "Ardenweald", replacesKind = "Добыча",
        condition = condition, englishCondition = englishCondition,
        guarantee = { condition = condition, englishCondition = englishCondition },
        reward = { item = 180727, name = "Мерцающий туманный бегун", englishName = "Shimmermist Runner" },
    }, { "Область: чащоба Туманной Завесы\nЗона: Арденвельд", "Area: Mistveil Tangle\nZone: Ardenweald" })
    detail.alternateKind = "Журнал"
    detail.source = atlas.localizedField("CATALOG_SHIMMERMIST_AREA") .. detail.source
    detail.englishSource = atlas.localeText("enUS", "CATALOG_SHIMMERMIST_AREA") .. detail.englishSource
    return detail
end

-- https://www.wowhead.com/item=94295/primal-egg
local function primalEggSource(spell)
    local russian = "Источник: треснутое древнее яйцо"
    local english = "Drop: Cracked Primal Egg"
    return { spell = spell, kind = "Добыча", replacesKind = "Добыча", replacesSource = { russian, english },
        source = atlas.localizedField("CATALOG_PRIMAL_EGG"),
        englishSource = atlas.localeText("enUS", "CATALOG_PRIMAL_EGG") }
end

-- https://www.wowhead.com/guide/garrisons/garrison-invasions
-- The faction quests award the gold bag. Gold's weekly loot flag is shared by the two quest IDs.
local invasionGoldQuests = {
    Alliance = { id = 37307, weeklyFlag = 37640, name = "Золотая победа", englishName = "Gold Victory" },
    Horde = { id = 35788, weeklyFlag = 37640, name = "Золотая победа", englishName = "Gold Victory" },
}
local function invasionSpoils(spell)
    return { spell = spell, kind = "Добыча", replacesKind = "Добыча",
        replacesSource = { "Источник: забытые припасы налетчика", "Drop: Invader's Forgotten Treasure" },
        weeklyRewardQuests = invasionGoldQuests,
        source = atlas.localizedField("CATALOG_INVASION_SPOILS"),
        englishSource = atlas.localeText("enUS", "CATALOG_INVASION_SPOILS"),
    }
end

local promotionHeadings = { "Промоакция", "Промоакция:", "Promotion", "Promotion:" }
if BATTLE_PET_SOURCE_8 then
    for _, suffix in ipairs({ "", ":", "：" }) do promotionHeadings[#promotionHeadings + 1] = BATTLE_PET_SOURCE_8 .. suffix end
end
local function promotionReward(spell, kind, source, englishSource, headings)
    return { spell = spell, replacesKind = "Акция", replacesSource = headings or promotionHeadings,
        kind = kind, source = source, englishSource = englishSource }
end
local function chinaPurchase(spell, kind, source, englishSource)
    local detail = promotionReward(spell, kind, source, englishSource)
    detail.region = 5 -- Cfg_Regions.Region_ID for mainland China Retail.
    return detail
end
local function chinaTrade(spell)
    return chinaPurchase(spell, "Покупка", atlas.localizedField("CATALOG_CHINA_AUCTION"), atlas.localeText("enUS", "CATALOG_CHINA_AUCTION"))
end
local retiredRecruit = { "Пригласи друга", "Recruit-a-Friend" }
local retiredScroll = { "Промоакция: Свиток воскрешения", "Promotion: Scroll of Resurrection" }

-- https://warcraft.wiki.gg/wiki/Necroray_Egg
-- https://warcraft.wiki.gg/wiki/Tribute_of_the_Ambitious
-- https://warcraft.wiki.gg/wiki/Tribute_of_the_Duty-Bound
local function necrorayEggSource(spell)
    return { spell = spell, kind = "Добыча", replacesKind = "Добыча",
        replacesSource = { "Источник: сочащееся яйцо некроската", "Drop: Oozing Necroray Egg" },
        source = atlas.localizedField("CATALOG_NECRORAY_EGG"),
        englishSource = atlas.localeText("enUS", "CATALOG_NECRORAY_EGG") }
end

-- These journal labels name the mount. Its source is the creature that grants it.
local function namedDropSource(id, spell, journalName)
    local npc = atlas.dropSourceInfo[id]
    return { spell = spell, kind = "Добыча", replacesKind = "Добыча",
        replacesSource = {
            "Источник: " .. journalName .. "\nЗона: " .. npc.place,
            "Drop: " .. atlas.englishNames[id] .. "\nZone: " .. npc.englishPlace,
        },
        source = atlas.localizedField("CATALOG_NAMED_DROP"):format(
            useEnglishNames and npc.englishBoss or npc.boss, useEnglishNames and npc.englishPlace or npc.place),
        englishSource = atlas.localeText("enUS", "CATALOG_NAMED_DROP", npc.englishBoss, npc.englishPlace) }
end

-- https://news.blizzard.com/ru-ru/article/24315206/vstrette-30-letie-battle-net-s-vernuvshimisya-hitami
-- The original Recruit A Friend requirements remain in the source history.
local function explorerBundle(spell)
    return { spell = spell, replacesKind = "Акция", kind = "Акция",
        replacesSource = { "Пригласи друга", "Recruit-a-Friend", "Recruit A Friend" },
        source = atlas.localizedField("CATALOG_SOURCE_WORLD_OF_WARCRAFT_CELEBRATION_BUNDLE_IN_THE"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_WORLD_OF_WARCRAFT_CELEBRATION_BUNDLE_IN_THE") }
end

atlas.journalSourceDetails = {
    [1287] = explorerBundle(307256),
    [1288] = explorerBundle(307263),
    -- https://www.wowhead.com/npc=132609/the-hivemind
    [1025] = { spell = 261395, kind = "Добыча", replacesKind = "Добыча", portraitNpc = 132609,
        replacesSource = { "Добыча: коллективный разум", "Drop: The Hivemind" } },
    [1438] = necrorayEggSource(344574),
    [1439] = necrorayEggSource(344576),
    [1440] = necrorayEggSource(344575),
    [1445] = namedDropSource(1445, 346141, "слизистая змея"),
    [2498] = namedDropSource(2498, 1218306, "зараженная Бездной мать стаи"),
    [2499] = namedDropSource(2499, 1218307, "зараженный Бездной ветрокрыл"),
    -- The journal lists the egg rather than the rare that drops it.
    -- https://warcraft.wiki.gg/wiki/Zenet_Avis
    [1672] = { spell = 385266, kind = "Рарка", replacesKind = "Добыча",
        source = atlas.localizedField("CATALOG_SOURCE_DROP_ZENET_AVIS_NZONE_OHN_AHRAN_PLAINS"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_DROP_ZENET_AVIS_NZONE_OHN_AHRAN_PLAINS") },
    -- Previous Trading Post rotations; only C_PerksProgram confirms a current offer.
    -- https://worldofwarcraft.blizzard.com/en-us/news/24022618
    -- https://worldofwarcraft.blizzard.com/en-us/news/24295383
    -- https://worldofwarcraft.blizzard.com/en-gb/news/24294061
    [224] = promotionReward(49322, "Торговая лавка", atlas.localizedField("SOURCE_TRADING_POST"), atlas.localeText("enUS", "SOURCE_TRADING_POST"), retiredRecruit),
    [440] = promotionReward(107516, "Торговая лавка", atlas.localizedField("SOURCE_TRADING_POST"), atlas.localeText("enUS", "SOURCE_TRADING_POST"), retiredScroll),
    [441] = promotionReward(107517, "Торговая лавка", atlas.localizedField("SOURCE_TRADING_POST"), atlas.localeText("enUS", "SOURCE_TRADING_POST"), retiredScroll),
    [454] = promotionReward(171847, "Торговая лавка", atlas.localizedField("SOURCE_TRADING_POST"), atlas.localeText("enUS", "SOURCE_TRADING_POST"), retiredRecruit),
    [1947] = promotionReward(428067, "Торговая лавка", atlas.localizedField("SOURCE_TRADING_POST"), atlas.localeText("enUS", "SOURCE_TRADING_POST")),
    -- https://eu.shop.battle.net/en-us/product/warcraft-remastered-battle-chest
    [1193] = promotionReward(281554, "Магазин", atlas.localizedField("CATALOG_OFFER_281554"), atlas.localeText("enUS", "CATALOG_OFFER_281554")),
    -- https://eu.shop.battle.net/en-us/product/wow-classic-dark-portal-pack
    -- https://eu.shop.battle.net/en-gb/product/world-of-warcraft-mount-viridian-phase-hunter
    [1444] = promotionReward(346136, "Магазин", atlas.localizedField("CATALOG_OFFER_346136") .. standaloneShop[1], atlas.localeText("enUS", "CATALOG_OFFER_346136") .. standaloneShop[2]),
    -- https://eu.shop.battle.net/en-us/product/world-of-warcraft-mount-sapphire-skyblazer
    [1456] = promotionReward(347812, "Магазин", unpack(standaloneShop)),
    -- https://news.blizzard.com/en-gb/article/23732452
    [1513] = promotionReward(356488, "Акция", atlas.localizedField("CATALOG_OFFER_356488"), atlas.localeText("enUS", "CATALOG_OFFER_356488")),
    -- Unbound Retail item 227362 remained tradable after the 2025 box.
    -- https://www.wowhead.com/item=227362  https://news.17173.com/content/02042026/172858171.shtml
    [2255] = chinaTrade(459784),
    -- https://www.warcraftmounts.com/mounts/voidforgedoverseer.php
    [2612] = chinaPurchase(1243589, "Магазин", atlas.localizedField("CATALOG_OFFER_1243589"), atlas.localeText("enUS", "CATALOG_OFFER_1243589")),
    -- https://www.wowhead.com/item=269012  https://www.wowhead.com/item=269640
    -- https://news.17173.com/content/04252026/095736375.shtml
    [2949] = chinaTrade(1284679),
    [2951] = chinaTrade(1285897),
    -- https://gl.ali213.net/html/2026-3/1751697.html  https://www.wowhead.com/item=276245
    [3044] = chinaTrade(1299156),
    -- https://worldofwarcraft.blizzard.com/en-us/news/24245217
    [2567] = promotionReward(1234303, "Магазин", atlas.localizedField("CATALOG_OFFER_1234303"), atlas.localeText("enUS", "CATALOG_OFFER_1234303")),
    [2568] = promotionReward(1234305, "Магазин", atlas.localizedField("CATALOG_OFFER_1234305"), atlas.localeText("enUS", "CATALOG_OFFER_1234305")),
    [2598] = promotionReward(1239138, "Магазин", atlas.localizedField("CATALOG_OFFER_1234303"), atlas.localeText("enUS", "CATALOG_OFFER_1234303")),
    -- https://worldofwarcraft.blizzard.com/en-us/forever
    -- https://worldofwarcraft.blizzard.com/en-us/news/24301508
    [3107] = promotionReward(1309109, "Магазин", atlas.localizedField("CATALOG_OFFER_1309109"), atlas.localeText("enUS", "CATALOG_OFFER_1309109")),
    [3125] = promotionReward(1309376, "Магазин", atlas.localizedField("CATALOG_OFFER_1309376"), atlas.localeText("enUS", "CATALOG_OFFER_1309376")),
    -- The mount journal names the anniversary; the reward is achievement 40976.
    [2261] = { spell = 463133, replacesKind = "Событие", kind = "Достижение",
        source = atlas.localizedField("CATALOG_SOURCE_ACHIEVEMENT_A_COOL_TWENTY_YEARS_NWORLD_EVENT"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_ACHIEVEMENT_A_COOL_TWENTY_YEARS_NWORLD_EVENT") },
    [616] = invasionSpoils(171624),
    [626] = invasionSpoils(171635),
    [642] = invasionSpoils(171836),
    [649] = invasionSpoils(171843),
    [221] = { spell = 48778, replacesKind = "Торговец", kind = "Класс",
        replacesSource = { "Trainer: Death Knight" } },
    -- https://www.wowhead.com/spell=73630/summon-great-exarchs-elekk
    [368] = { spell = 73630, replacesKind = "Квест", kind = "Класс",
        source = atlas.localizedField("SOURCE_DRAENEI_PALADIN"), englishSource = atlas.localeText("enUS", "SOURCE_DRAENEI_PALADIN") },
    [538] = primalEggSource(138641),
    [539] = primalEggSource(138642),
    [540] = primalEggSource(138643),
    -- https://www.wowhead.com/guide/reins-of-the-long-forgotten-hippogryph-mount
    [802] = sourceRequirement(215159, {
        name = "Эфемерный кристалл", englishName = "Ephemeral Crystal", place = "Азсуна", englishPlace = "Azsuna",
        respawn = { min = 120, max = 480, condition = atlas.L("SOURCE_RESPAWN_CRYSTALS") },
        condition = atlas.localizedField("CATALOG_CONDITION_BE_THE_FIRST_TO_ACTIVATE_FIVE_DIFFERENT"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_BE_THE_FIRST_TO_ACTIVATE_FIVE_DIFFERENT"),
        guarantee = { condition = atlas.localizedField("CATALOG_CONDITION_THE_REINS_GO_TO_THE_FIRST_PLAYER"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_THE_REINS_GO_TO_THE_FIRST_PLAYER") },
        reward = { item = 138258, name = "Поводья давно брошенного гиппогрифа", englishName = "Reins of the Long-Forgotten Hippogryph" },
    }),
    -- Nazjatar's two faction paragon caches, linked to item 169198 by Rarity CE.
    -- https://www.warcraftmounts.com/mounts/royalsnapdragon.php
    [1237] = { spell = 294038, kind = "Добыча", replacesKind = "Добыча",
        replacesSource = { "Источник: припасы анкоа\nИсточник: припасы Освобожденных",
            "Drop: Ankoan Supplies\nDrop: Unshackled Supplies" },
        source = atlas.localizedField("CATALOG_SOURCE_ALLIANCE_NDROP_ANKOAN_SUPPLIES_NZONE_NAZJATAR_N"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_ALLIANCE_NDROP_ANKOAN_SUPPLIES_NZONE_NAZJATAR_N") },
    -- Blizzard 23873404 corrected the mount reward to the battleground bonus objective.
    -- https://www.wowhead.com/quest=63953/korraks-revenge
    [1285] = { spell = 306421, quests = { 63953 }, replacesKind = "Достижение", kind = "Квест",
        replacesSource = alteracAchievement, source = korrakSource },
    [1292] = { spell = 308250, quests = { 63953 }, replacesKind = "Достижение", kind = "Квест",
        replacesSource = alteracAchievement, source = korrakSource },
    -- Campaign chapter gates: https://www.wowhead.com/guide/renown-shadowlands-covenant-progression-rewards
    -- Final quest of Venthyr chapter 9: https://www.wowhead.com/quest=58407/the-medallion-of-dominion
    [1299] = covenantQuestReward(312754, 180948, 58407, "venthyr", 22),
    -- https://www.wowhead.com/quest=58159/whats-my-motivation
    [1302] = covenantQuestReward(312759, 180263, 58159, "nightFae"),
    -- https://www.wowhead.com/quest=60108/drust-and-ashes
    [1303] = covenantQuestReward(312761, 180721, 60108, "nightFae", 22),
    -- https://www.wowhead.com/news/visions-of-nzoth-mount-preview-elusive-quickhoof-302589
    [1324] = sourceRequirement(316493, {
        npc = 162681, name = "Неуловимый быстроног", englishName = "Elusive Quickhoof", place = "Вол'дун", englishPlace = "Vol'dun",
        condition = atlas.localizedField("CATALOG_CONDITION_BUY_ITEM_161128_FROM_A_FOOD_VENDOR"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_BUY_ITEM_161128_FROM_A_FOOD_VENDOR"),
        guarantee = { condition = atlas.localizedField("CATALOG_CONDITION_YOU_RECEIVE_THE_REINS_WHEN_YOU_FIND"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_YOU_RECEIVE_THE_REINS_WHEN_YOU_FIND") },
        reward = { item = 174860, name = "Поводья неуловимого быстронога", englishName = "Reins of the Elusive Quickhoof" },
    }),
    [1360] = shimmermistRunnerSource(),
    -- Necrolord chapter 3: https://www.wowhead.com/guide/necrolords-covenant-campaign-story-rewards
    [1364] = covenantQuestReward(332455, 182077, 59555, "necrolord", 5),
    -- https://www.wowhead.com/quest=59020/the-third-fall-of-kelthuzad
    [1368] = covenantQuestReward(332462, 181822, 59020, "necrolord", 22),
    -- Venthyr chapter 5: https://www.wowhead.com/guide/venthyr-covenant-campaign-story-rewards
    [1385] = covenantQuestReward(332932, 180945, 58440, "venthyr", 11, "Квест"),
    -- https://www.wowhead.com/object=356818/penitence-of-purity
    [1395] = { spell = 334386, kind = "Добыча", replacesKind = "Добыча", alternateKind = "Журнал",
        replacesSource = { "Ковенант: кирии\nЗона: Бастион", "Covenant: Kyrian\nZone: Bastion" },
        source = atlas.localizedField("CATALOG_SOURCE_TREASURE_PENITENCE_OF_PURITY_NZONE_BASTION_NCOVENANT"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_TREASURE_PENITENCE_OF_PURITY_NZONE_BASTION_NCOVENANT") },
    -- Kyrian chapters 4 and 7: https://www.wowhead.com/guide/kyrian-covenant-campaign-story-rewards
    [1396] = covenantQuestReward(334391, 180763, 58181, "kyrian", 8),
    -- https://www.wowhead.com/quest=61697/a-new-age
    [1400] = covenantQuestReward(334406, 180766, 61697, "kyrian", 17),
    -- https://www.wowhead.com/npc=173468/dead-blanchy
    -- https://www.wowhead.com/item=182614/blanchys-reins
    [1414] = sourceRequirement(339588, {
        kind = "Взаимодействие", replacesKind = "Добыча", npc = 173468,
        name = "Мертвая Савраска", englishName = "Dead Blanchy", place = "Ревендрет", englishPlace = "Revendreth",
        condition = atlas.localizedField("CATALOG_CONDITION_MAKE_SIX_OFFERINGS_TO_NPCID_173468_ONE"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_MAKE_SIX_OFFERINGS_TO_NPCID_173468_ONE"),
        guarantee = { condition = atlas.localizedField("CATALOG_CONDITION_NPCID_173468_GIVES_YOU_THE_REINS_FOR"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_NPCID_173468_GIVES_YOU_THE_REINS_FOR") },
        reward = { item = 182614, name = "Поводья Савраски", englishName = "Blanchy's Reins" },
    }, { "NPC: мертвая Савраска\nЗона: Ревендрет", "NPC: Dead Blanchy\nZone: Revendreth" }),
    -- https://news.blizzard.com/en-us/article/23891317/dragonflight-mounts-pets-and-more-await-in-the-dragon-isles
    [1469] = sourceRequirement(350219, {
        kind = "Взаимодействие", replacesKind = "Добыча", npc = 199010,
        name = "Усиленная улитка", englishName = "Empowered Snail", place = "Берега Пробуждения", englishPlace = "The Waking Shores",
        condition = atlas.localizedField("CATALOG_CONDITION_OBTAIN_AN_ITEM_201883_AND_BRING_IT"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_OBTAIN_AN_ITEM_201883_AND_BRING_IT"),
        guarantee = { condition = atlas.localizedField("CATALOG_CONDITION_A_NPCID_193138_CAN_DROP_THE_SHELL"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_A_NPCID_193138_CAN_DROP_THE_SHELL") },
        reward = { item = 192777, name = "Магмапанцирь", englishName = "Magmashell" },
    }, { "Предмет: пустой магмовый панцирь\nЗона: Берега Пробуждения", "Item: Empty Magma Shell\nZone: The Waking Shores" }),
    -- Alternate final rewards: quest63490 for paladins, quest65653 for other classes.
    -- https://worldofwarcraft.blizzard.com/en-gb/news/23801631
    [1600] = { spell = 370620, quests = { 63490, 65653 }, replacesKind = "Квест", kind = "Квест", replacesSource = {
        'Задание: "Рыцарь крови"\nЗона: Призрачные земли\n\nЗадание: "Слава син\'дорай"\nЗона: Призрачные земли',
        "Quest: Blood Knight\nZone: Ghostlands\n\nQuest: Victory for the Sin'dorei\nZone: Ghostlands",
        'Quest: "Blood Knight"\nZone: Ghostlands\n\nQuest: "Victory for the Sin\'dorei"\nZone: Ghostlands',
    }, source = atlas.localizedField("SOURCE_GHOSTLANDS_QUEST"), englishSource = atlas.localeText("enUS", "SOURCE_GHOSTLANDS_QUEST") },
    -- The journal names the start of Lizi's chain; quest 71209 gives the mount.
    -- https://www.wowhead.com/quest=71196/to-tame-a-thunderspine
    [1639] = { spell = 374247, quests = { 71196 }, replacesSource = {
        'Задание: "Приручение громоспина"\nЗона: равнины Он\'ары',
        "Quest: To Tame A Thunderspine\nZone: Ohn'ahran Plains",
    } },
    -- https://worldofwarcraft.blizzard.com/en-gb/recruit-a-friend
    [1698] = { spell = 400733, replacesKind = "Магазин", kind = "Акция",
        replacesSource = { "Пригласи друга", "Recruit-a-Friend", "Внутриигровой магазин", "In-Game Shop" },
        source = atlas.localizedField("SOURCE_RECRUIT_A_FRIEND"), englishSource = atlas.localeText("enUS", "SOURCE_RECRUIT_A_FRIEND") },
    -- https://warcraft-secrets.com/guides/naxxramas-ancient-secrets
    [1774] = { spell = 413922, kind = "Добыча", replacesKind = "Добыча", finalRewardItem = 206585,
        replacesSource = { "Открытие: Отвага\nЗона: Наксрамас", "Discovery: Valiance\nLocation: Naxxramas" },
        source = atlas.localizedField("CATALOG_NAXXRAMAS_HORSE"),
        englishSource = atlas.localeText("enUS", "CATALOG_NAXXRAMAS_HORSE") },
    -- https://shop.battle.net/product/world-of-warcraft-mount-runebound-firelord
    [1812] = { spell = 424009, replacesKind = "Акция", kind = "Магазин",
        replacesSource = { "Промоакция: Cataclysm Classic", "Promotion: Cataclysm Classic" },
        source = standaloneShop[1], englishSource = standaloneShop[2] },
    -- ATT: item211089 is awarded after attaching parts to the frame (quest90136).
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/b2d15612a1319d450ffe844ee6b9ef708aa9d2c9/.contrib/.db/standard/06%20-%20Expansion%20Features/11%20-%20The%20War%20Within/Revisited%20Horrific%20Visions.lua
    -- https://news.blizzard.com/en-us/article/24179881/the-making-of-ratts-revenge-deciphering-incognitro-the-indecipherable-felcycle
    -- https://www.wowhead.com/guide/secrets/ratts-revenge-incognitro-felcycle-guide
    [1943] = { spell = 428013, replacesKind = "Событие", kind = "Исследование", finalRewardItem = 229348,
        replacesSource = { "Событие: 20-я годовщина World of Warcraft?", "World Event: WoW's 20th Anniversary?" },
        source = atlas.localizedField("CATALOG_SOURCE_RATTS_REVENGE_PUZZLES_NUSE_THE_DETECTIVE_TITLE"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_RATTS_REVENGE_PUZZLES_NUSE_THE_DETECTIVE_TITLE") },
    [1948] = { spell = 428068, replacesKind = "Торговец", kind = "Квест", finalRewardItem = 211089, replacesSource = {
        "Зона: видение Штормграда (возвращение)\nЗона: видение Оргриммара (возвращение)",
        "Zone: Vision of Stormwind (Revisited)\nZone: Vision of Orgrimmar (Revisited)",
    } },
    -- Blizzard 24295383 confirms the Trading Post route, without a current offer.
    [1958] = { spell = 431360, replacesKind = "Журнал", kind = "Торговая лавка", replacesSource = { "" },
        source = atlas.localizedField("SOURCE_TWILIGHT_SKY_PROWLER"), englishSource = atlas.localeText("enUS", "SOURCE_TWILIGHT_SKY_PROWLER") },
    -- ATT: five runekeys lead to quest85811 and item232639.
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/b2d15612a1319d450ffe844ee6b9ef708aa9d2c9/.contrib/.db/standard/02%20-%20Outdoor%20Zones/15%20Khaz%20Algar/Siren%20Isle/Seafury%20Tempest%20(Storm).lua
    [2322] = { spell = 471562, replacesKind = "Журнал", kind = "Квест",
        replacesSource = { "Зона: остров Сирен", "Zone: Siren Isle" },
        source = atlas.localizedField("CATALOG_SOURCE_DURING_THE_STORM_USE_FIVE_DIFFERENT_RUNEKEYS"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_DURING_THE_STORM_USE_FIVE_DIFFERENT_RUNEKEYS") },
    [2476] = classicPackReward(1216422, pandariaPacks),
    [2477] = classicPackReward(1216430, pandariaPacks),
    [2719] = classicPackReward(1255246, outlandPacks),
    [2732] = classicPackReward(1256677, outlandPacks),
    -- https://www.wowhead.com/news/how-to-obtain-the-echo-of-alnsharan-mount-in-midnight-380704
    [2749] = { spell = 1260356, quests = { 90467 }, replacesKind = "Добыча", kind = "Квест",
        source = atlas.localizedField("SOURCE_TALES_OF_THE_SKY"), englishSource = atlas.localeText("enUS", "SOURCE_TALES_OF_THE_SKY") },
    -- ATT: ritual triggers and exact reward/material IDs.
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/b2d15612a1319d450ffe844ee6b9ef708aa9d2c9/.contrib/.db/standard/06%20-%20Expansion%20Features/12%20-%20Midnight/Lingering%20Shadows/Ritual%20Sites.lua
    [2779] = { spell = 1261362, replacesKind = "Добыча", kind = "Добыча",
        replacesSource = { "Место проведения ритуалов: Разрушенный трон", "Ritual Site: Broken Throne" },
        source = atlas.localizedField("SOURCE_BROKEN_THRONE_MEAT"), englishSource = atlas.localeText("enUS", "SOURCE_BROKEN_THRONE_MEAT") },
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/0dd6b075fab29aacadc1fd80550577b3e30d1286/.contrib/.db/standard/17%20-%20NYI/Unsorted.lua#L620
    [2781] = { spell = 1261369, replacesKind = "Журнал", kind = "Журнал", replacesSource = { "" },
        unknownSourceNote = atlas.L("SOURCE_UNRELEASED_HINT") },
    [2961] = { spell = 1286606, replacesKind = "Добыча", kind = "Добыча",
        replacesSource = { "Место проведения ритуалов: Разрушенный трон", "Ritual Site: Broken Throne" },
        source = atlas.localizedField("SOURCE_BROKEN_THRONE_SKULL"), englishSource = atlas.localeText("enUS", "SOURCE_BROKEN_THRONE_SKULL") },
    -- https://www.wowhead.com/npc=263617/void-touched-snapdragon
    -- The kelp roll is random. The mount is guaranteed only after the rare appears and is defeated.
    [2964] = { spell = 1287357, replacesKind = "Журнал", kind = "Добыча", finalRewardItem = 270041,
        replacesSource = { "Место проведения ритуалов: Высота Пронзающего Гребня", "Ritual Site: Daggerspine Point" },
        source = atlas.localizedField("SOURCE_DAGGERSPINE_SEARCH"), englishSource = atlas.localeText("enUS", "SOURCE_DAGGERSPINE_SEARCH") },
    [2965] = { spell = 1287359, replacesKind = "Журнал", kind = "Профессия",
        replacesSource = { "Места проведения ритуалов: сокровища и редкие трофеи", "Ritual Sites: Treasure and Rare Spoils" },
        source = atlas.localizedField("SOURCE_CRAFT_HARNESS"), englishSource = atlas.localeText("enUS", "SOURCE_CRAFT_HARNESS") },
    -- These achievements unlock a purchase. Retain the journal's own vendor,
    -- price links and requirements, and let a changed live source take priority.
    -- https://github.com/ThingEngineering/wowthing-data/tree/27dcab420fb2f17880635fceb9974805544adbb5/db/11-midnight
    -- https://news.blizzard.com/en-gb/article/24244461 and the purchase requirements on item 264348.
    [2915] = { spell = 1271698, replacesKind = "Достижение", kind = "Торговец",
        additionalRequirement = { npc = 255503, achievement = 62562, name = "Обезвреживание ритуалов", englishName = "Ritual Site Disruptor" },
        replacesSource = {
            'Достижение: "Команда безднореагирования"\nТорговец: сержант Ворнин\nЗона: Луносвет\nЦена: 6000',
            "Achievement: Void Response Team\nVendor: Sergeant Vornin\nZone: Silvermoon City\nCost: 6000",
        } },
    [2988] = { spell = 1294648, replacesKind = "Достижение", kind = "Торговец", replacesSource = {
        'Достижение: "Кругозвездное путешествие"\nЗона: Вал\nТорговец: Кифаан\nЦена: 15',
        "Achievement: A Trip Around the Stars\nZone: Val\nVendor: Kifaan\nCost: 15",
    } },
    [2990] = { spell = 1294663, replacesKind = "Достижение", kind = "Торговец", replacesSource = {
        'Достижение: "Межзвездное путешествие"\nЗона: Найтал\nТорговец: Кифаан\nЦена: 15',
        "Achievement: A Trip Through the Stars\nZone: Naigtal\nVendor: Kifaan\nCost: 15",
    } },
    [3033] = { spell = 1297427, replacesKind = "Достижение", kind = "Торговец", replacesSource = {
        'Зоны: Вал и Найтал\nДостижение: "Героические решающие сражения"\nТорговец: Кифаан\nЦена: 15',
        "Zones: Val and Naigtal\nAchievement: Heroic Showdowns\nVendor: Kifaan\nCost: 15",
    } },
    -- https://worldofwarcraft.blizzard.com/en-gb/news/24310658
    [3106] = { spell = 1305612, replacesKind = "Магазин", replacesSource = shopSource, kind = "Акция",
        source = atlas.localizedField("SOURCE_SUBSCRIPTION_12_MONTHS"), englishSource = atlas.localeText("enUS", "SOURCE_SUBSCRIPTION_12_MONTHS") },
    [3143] = { spell = 1314189, replacesKind = "Магазин", replacesSource = shopSource, kind = "Акция",
        source = atlas.localizedField("SOURCE_SUBSCRIPTION_12_MONTHS"), englishSource = atlas.localeText("enUS", "SOURCE_SUBSCRIPTION_12_MONTHS") },
    -- https://news.blizzard.com/en-gb/article/24315750/the-festive-feast-of-winter-veil-fun-has-begun
    -- https://www.wowhead.com/quest=7043/youre-a-mean-one (Alliance), quest 6983 (Horde).
    [3172] = { spell = 1321944, replacesKind = "Событие", kind = "Событие",
        replacesSource = { "Событие: Зимний Покров\nИсточник: Гринч", "World Event: Feast of Winter Veil\nDrop: Greench" },
        source = atlas.localizedField("CATALOG_SOURCE_WORLD_EVENT_FEAST_OF_WINTER_VEIL_NITEM"), englishSource = atlas.localeText("enUS", "CATALOG_SOURCE_WORLD_EVENT_FEAST_OF_WINTER_VEIL_NITEM"),
        dailyRewardQuests = {
            Alliance = { id = 7043, daily = true, name = "Прохладное чувство юмора", englishName = "You're a Mean One...",
                map = 87, place = "Стальгорн", englishPlace = "Ironforge" },
            Horde = { id = 6983, daily = true, name = "Прохладное чувство юмора", englishName = "You're a Mean One...",
                map = 85, place = "Оргриммар", englishPlace = "Orgrimmar" },
        },
    },
}

-- https://www.wowhead.com/news/mounts-from-adventure-table-missions-and-venture-plan-addon-spotlight-320112
local adventureSources = { "Приключения: Темные Земли", "Adventures: Shadowlands" }
local adventureCampaign = { currency = 1889, required = 16 }
for id, reward in pairs({ [1305] = {312763, 183052}, [1309] = {312776, 183617},
    [1422] = {341766, 183615}, [1423] = {341776, 183618} }) do
    atlas.journalSourceDetails[id] = { spell = reward[1], finalRewardItem = reward[2], kind = "Добыча", replacesKind = "Добыча",
        replacesSource = adventureSources, adventureCampaign = adventureCampaign,
        source = atlas.localizedField("CATALOG_ADVENTURES_CAMPAIGN"),
        englishSource = atlas.localeText("enUS", "CATALOG_ADVENTURES_CAMPAIGN") }
end
