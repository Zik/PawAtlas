local _, atlas = ...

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
        source = "Задание: {quest:92082}",
        englishSource = "Quest: {quest:92082}",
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
        source = "Зона: Утроба\nСобери пять колец. В Разломе {zone:1543:Утробы} тебя ждёт {npcID:179572}. Надень на неё кольца, затем выполни её задание."
            .. "\nЗадание: {quest:64202}",
        englishSource = "Zone: The Maw\nCollect five rings and place them on the {npcID:179572} in the Rift of {zone:1543:the Maw}, then complete its quest."
            .. "\nQuest: {quest:64202}",
    },
}
atlas.questGiverNames[179572] = { name = "Рука Нилганихмата", englishName = "Hand of Nilganihmaht" }
atlas.questGiverWaypoints[64202] = { { map = 1543, x = .2550, y = .3680, npc = 179572 } }

-- https://www.wowhead.com/quest=64292/maelie-the-wanderer
atlas.questMountRewards[1511].journalDetail = {
    spell = 354362, replacesKind = "Добыча", alternateKind = "Квест", kind = "Квест",
    replacesSource = { "Зона: Кортия", "Zone: Korthia" },
    source = "Задание: {quest:64292}\nЗона: Кортия",
    englishSource = "Quest: {quest:64292}\nZone: Korthia",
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
        rewardLine = "Награда — |cffffd200Щедрые дары Графини|r или |cffffd200Экстравагантные дары Графини|r",
        englishRewardLine = "Reward — |cffffd200The Countess' Substantial Tribute|r or |cffffd200The Countess' Extravagant Tribute|r",
        condition = "До приёма — стань лучшим другом Графини.\nНа приёме — пригласи её снова. Настроение к концу: „Очень счастлива“ или „Восторг“.",
        englishCondition = "Before the Court — become Best Friends with the Countess.\nAt the Court — invite her again. Finish with her mood at Very Happy or Elated.",
        guaranteed = true },
    -- https://www.warcraftmounts.com/mounts/battlegargonsilessa.php
    [1389] = { spell = 333023, item = 183798, covenant = 2, tier = 3, feature = "TravelPortals", replacesSource = venthyrRevendrethSource,
        map = 1525, place = "Ревендрет", englishPlace = "Revendreth", boss = "Позабытый сундук", englishBoss = "Forgotten Chest",
        condition = "Почини зеркало и открой позабытый сундук за ним.",
        englishCondition = "Repair a broken mirror and open the Forgotten Chest behind it.",
        trackingCompatible = true },
    -- https://www.wowhead.com/guide/kyrian-path-of-ascension-mad-mortimer-strategies-in-ascension-coliseum-12151
    [1394] = { spell = 334382, item = 180761, covenant = 1, tier = 2, kind = "Добыча",
        -- Ortim opens the three-part Mortimer encounter. Use his model only for the portrait.
        -- https://www.wowhead.com/spell=336374/burning-glob
        portraitNpc = 172101,
        replacesSource = { "Ковенант: кирии\nЗона: Бастион", "Covenant: Kyrian\nZone: Bastion" },
        map = 1707, place = "Элизийская цитадель", englishPlace = "Elysian Hold",
        boss = "Безумный Мортимер", englishBoss = "Mad Mortimer",
        condition = "Победи Безумного Мортимера на сложности „Верность“.",
        englishCondition = "Defeat Mad Mortimer on Loyalty difficulty.", guaranteed = true },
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
        gold = 200, reputation = "Крылья Пустоты", englishReputation = "Netherwing",
        condition = "Получи одного дракона Пустоты в Шаттрате.",
        englishCondition = "Claim one Netherwing drake in Shattrath.",
        items = { [186] = 32857, [187] = 32858, [188] = 32859, [189] = 32860, [190] = 32861, [191] = 32862 },
        exclusiveColours = true },
    { npc = 58414, name = "Сань Рыжая Чешуя", englishName = "San Redscale",
        map = 371, x = .567, y = .443, place = "Нефритовый лес", englishPlace = "The Jade Forest",
        gold = 3000, reputation = "Орден Облачного Змея", englishReputation = "Order of the Cloud Serpent",
        items = { [448] = 79802, [464] = 85430, [465] = 85429 }, exclusiveColours = true },
    { npc = 10618, name = "Риверн Холодный Ветер", englishName = "Rivern Frostwind",
        map = 83, x = .466, y = .176, place = "Зимние Ключи", englishPlace = "Winterspring",
        gold = 100, reputation = "Укротители ледопардов", englishReputation = "Wintersaber Trainers",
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
            items = skitterflies, renown = 25, reputation = "Драконья экспедиция", englishReputation = "Dragonscale Expedition",
            price = skitterflyPrice, englishPrice = englishSkitterflyPrice },
        { npc = 189226, name = "Каталогизатор Джейкс", englishName = "Cataloger Jakes",
            map = 2022, x = .471, y = .826, place = "Лагерь Драконьей экспедиции", englishPlace = "Dragonscale Basecamp",
            items = skitterflies, renown = 25, reputation = "Драконья экспедиция", englishReputation = "Dragonscale Expedition",
            price = skitterflyPrice, englishPrice = englishSkitterflyPrice },
        { npc = 186462, name = "Татто", englishName = "Tatto",
            map = 2024, x = .132, y = .488, place = "Искара", englishPlace = "Iskaara",
            items = ottuks, offers = ottukOffers, reputation = "Искарские клыкарры", englishReputation = "Iskaara Tuskarr" },
        { npc = 193006, name = "Мурик", englishName = "Murik",
            map = 2024, x = .1316, y = .492, place = "Искара", englishPlace = "Iskaara",
            items = ottuks, offers = ottukOffers, reputation = "Искарские клыкарры", englishReputation = "Iskaara Tuskarr" },
        { npc = 200559, name = "Трейш", englishName = "Treysh",
            map = 2151, x = .356, y = .595, place = "Запретный край", englishPlace = "The Forbidden Reach",
            items = vorquins, gold = 40,
            alternate = { npc = 198429, map = 2118, x = .453, y = .613, condition = "Стартовая зона драктиров после задания «Без кавалерии никуда».",
                englishCondition = "Dracthyr starting zone after Cavalry Has Its Place." } },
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
        condition = "Репутация: Нат Пэгл — лучший друг. Повысь рыбацкую хижину до 3-го уровня и пригласи Ната в гарнизон.",
        englishCondition = "Reputation: Nat Pagle — Best Friend. Upgrade the Fishing Shack to level 3 and recruit Nat to your garrison.",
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
        condition = "Угощения можно купить на аукционе.",
        englishCondition = "You can buy the treats at the Auction House.",
        native = { "Торговец: Зон'воги\nЗона: Лазурный Простор", "Vendor: Zon'Wogi\nZone: The Azure Span" } },
    -- Blizzard 24257260 and ATT Holidays: the event journal gives the token price without naming the vendors.
    [1941] = { spell = 427777, item = 210973, priceItem = 49927, amount = 270,
        merchants = atlas.journalVendorCorrections[431].variants,
        condition = "Событие: Любовная лихорадка", englishCondition = "World Event: Love is in the Air",
        native = {
            "Событие: Любовная лихорадка\nЦена: 270 |Hitem:49927|h|TInterface\\ICONS\\INV_ValentinesCard01.BLP:0|t|h",
            "World Event: Love is in the Air\nCost: 270 |Hitem:49927|h|TInterface\\ICONS\\INV_ValentinesCard01.BLP:0|t|h",
        } },
    -- Blizzard 24201420; ATT Zones (Wrathion) and ExpansionFeatures (Torie). The vendors use separate currencies.
    [1321] = { spell = 316340, item = 174770, individualPrices = true, merchants = {
            { npc = 155496, name = "Гневион", englishName = "Wrathion", map = 1473, x = .462, y = .64,
                place = "Зал Сердца", englishPlace = "Chamber of Heart",
                currency = 1719, amount = 100000, currencyName = "Зараженные реликвии", englishCurrencyName = "Corrupted Mementos",
                condition = "Достижение: |Hachievement:14061|hМы знаем технологию|h",
                englishCondition = "Achievement: |Hachievement:14061|hWe Have the Technology|h" },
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
        condition = "Ассортимент меняется ежедневно.", englishCondition = "Stock rotates daily.",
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
        condition = "Требуется 10-й уровень пути загонщика.", englishCondition = "Requires Preyhunter's Journey rank 10.",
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
        condition = "Репутация: Анклав акироведов (Превознесение)", englishCondition = "Reputation: Aqir Research Enclave (Exalted)",
        native = {
            "Торговец: Эстелия Небесная Хранительница\nЗона: Луносвет\nЦена: 2500|Hcurrency:3316|h|TInterface\\ICONS\\INV_112_RaidTrinkets_VoidPrism.BLP:0|t|h",
            "Vendor: Estelia Archtender\nZone: Silvermoon City\nCost: 2500|Hcurrency:3316|h|TInterface\\ICONS\\INV_112_RaidTrinkets_VoidPrism.BLP:0|t|h",
        } },
    -- https://us.forums.blizzard.com/en/wow/t/sporebearer-fungal-strider-mount-coming-in-1215/2344404/1
    -- https://www.wowhead.com/npc=274363/showena
    [3137] = { spell = 1313788, item = 282414, npc = 274363, map = 2576, x = .618, y = .6773,
        name = "Шоуэна", englishName = "Showena", place = "Харандар · Логово", englishPlace = "Harandar · The Den", gold = 5000000,
        saleNote = { sinceInterface = 120105, untilInterface = 130000,
            name = "Продаётся до окончания дополнения Midnight.", englishName = "Available to purchase until the end of Midnight." },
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
            condition = "Репутация: Гильдия (Превознесение)", englishCondition = "Reputation: Guild (Exalted)" }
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
    condition = "Репутация: Двор Ночи (Почтение)", englishCondition = "Reputation: Court of Night (Revered)" }

-- https://www.wowhead.com/item=180724/enchanted-winterborn-runestag
-- https://www.warcraftmounts.com/mount.php?mountid=1314
-- https://www.wowhead.com/quest=57583/through-the-veil
atlas.reviewedVendorOffers[1359] = { spell = 332248, item = 180724, covenant = 3,
    npc = 174766, map = 1819, x = .561, y = .513, name = "Паутинник", englishName = "Cortinarius",
    zone = "Арденвельд", englishZone = "Ardenweald", place = "Арденвельд · Кольцо", englishPlace = "Ardenweald · The Ring",
    currency = 1813, amount = 5000, currencyName = "Запасенная анима", englishCurrencyName = "Reservoir Anima",
    condition = "Репутация: Чесночник (Почтение)\nУсловие: выполнить {quest:57583}.",
    englishCondition = "Reputation: Marasmius (Revered)\nRequirement: Complete {quest:57583}." }
local flutterwing = {}
for key, value in pairs(atlas.reviewedVendorOffers[1359]) do flutterwing[key] = value end
flutterwing.spell, flutterwing.item = 342667, 183801
flutterwing.native = { "Торговец: Паутинник\nЗона: Арденвельд", "Vendor: Cortinarius\nZone: Ardenweald" }
atlas.reviewedVendorOffers[1429] = flutterwing

-- https://www.wowhead.com/item=182954/inquisition-gargon
atlas.reviewedVendorOffers[1382] = { spell = 332923, item = 182954, covenant = 2,
    zone = "Ревендрет", englishZone = "Revendreth", currency = 1816, amount = 2000,
    currencyName = "Фрагменты камня грехов", englishCurrencyName = "Sinstone Fragments",
    condition = "Репутация: Нераскаявшиеся (Превознесение)", englishCondition = "Reputation: The Avowed (Exalted)",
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
            condition = "Достижение: " .. link:format(achievement, name),
            englishCondition = "Achievement: " .. link:format(achievement, englishName) }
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
        condition = "Условие: выполнить {quest:45770}.",
        englishCondition = "Requirement: Complete {quest:45770}.",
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
        condition = ("Фракция: Бойцовская гильдия (%d-й ранг)"):format(rank),
        englishCondition = ("Faction: Brawler's Guild (Rank %d)"):format(rank),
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
        condition = "{covenant:2:Вентирам} нужно добыть кристалл у Стигийского крушителя камня и выполнить задание.",
        englishCondition = "As {covenant:2}, obtain the crystal from Stygian Stonecrusher and complete the quest." },
    [1391] = { spell = 333027, npc = 160821, starter = 180583, unlock = 61188, firstQuest = 61839,
        finalQuest = 62046, reward = 182589, guaranteedReward = true, name = "Новая стая", englishName = "A New Pack",
        quests = { 61839, 61840, 61842, 61844, 62044, 62045, 62046 },
        rewardName = "Верный пожиратель", englishRewardName = "Loyal Gorger" },
    -- https://www.wowhead.com/quest=64528/wilderling-saddle
    [1487] = { spell = 353859, npc = 180014, toastItem = 187278, starter = 187281, firstQuest = 64528,
        finalQuest = 64528, reward = 186492, guaranteedReward = true, name = "Седло чащобника", englishName = "Wilderling Saddle",
        rewardName = "Упряжь летнего чащобника", englishRewardName = "Summer Wilderling Harness",
        condition = "{covenant:3:Ночному народцу} нужно получить седло после укрощения беглого чащобника и выполнить задание.",
        englishCondition = "As {covenant:3}, obtain the saddle after taming the Escaped Wilderling and complete the quest." },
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
            group = "Выходной посвященной", englishGroup = "Initiate's Day Out" },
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
        text = "В героическом режиме победи осквернителя за 25 минут от первой волны Плети. Выпадает один маунт на группу.",
        englishText = "On Heroic, defeat the Infinite Corruptor within 25 minutes of the first Scourge wave. One mount drops for the party." },
    -- https://www.wowhead.com/guide/aeonaxx-mount
    [393] = { spell = 88718, route = "loot", finalRewardItem = 63042,
        text = "{npcID:50062} появляется редко. Поводья выпадают с самого дракона.",
        englishText = "{npcID:50062} is a rare spawn. The reins are a guaranteed drop from the dragon." },
    -- https://warcraft.wiki.gg/wiki/Amani_Battle_Bear
    [419] = { spell = 98204, route = "loot", finalRewardItem = 69747,
        sourceNames = { "Сумка Кайши", "Kasha's Bag" },
        text = "В героическом Зул’Амане освободи четырёх пленников до истечения таймера. В сумке Кайши лежит один маунт на группу.",
        englishText = "In Heroic Zul’Aman, rescue all four prisoners before time runs out. Kasha’s Bag contains one mount for the party." },
    -- https://warcraftmounts.com/mounts/subduedseahorse.php
    [420] = { spell = 98718, route = "loot", finalRewardItem = 67151,
        text = "Цель — {npcID:50005}. Ищи его в Бездонных глубинах и Мерцающем просторе.",
        englishText = "The reins drop from {npcID:50005}. Look for him in the Abyssal Depths and the Shimmering Expanse." },
    -- https://warcraft-secrets.com/guides/voidtalon-of-the-dark-star
    [682] = { spell = 179478, route = "loot", finalRewardItem = 121815,
        sourceNames = { "Яйцо Когтя Бездны", "Voidtalon Egg" },
        text = "Портал появляется редко. Первый вошедший может забрать маунта из яйца.",
        englishText = "The portal is a rare spawn. The first player to enter can claim the mount from the egg." },
    -- https://warcraft-secrets.com/guides/kosumoth-the-hungering
    [838] = { spell = 223018, route = "loot", worldQuest = 43798, worldQuestItem = 138201,
        text = "Проверь награду {quest:43798} на карте. Маунт достанется за выполнение, только если он указан наградой в этом цикле.",
        englishText = "Check the map reward for {quest:43798}. Completing it awards the mount only when it is this rotation’s reward." },
    -- https://warcraft.wiki.gg/wiki/Shadowy_Reins_of_the_Accursed_Wrathsteed
    [931] = { spell = 238454, route = "loot", finalRewardItem = 142233,
        text = "Победи редкого противника чернокнижником, который уже получил основного классового маунта оплота.",
        englishText = "Defeat the rare on a warlock who has already earned the class hall’s Netherlord’s Chaotic Wrathsteed." },
    -- https://www.wowhead.com/guide/mount-collecting-battle-for-azeroth
    [1057] = { spell = 275623, route = "loot", finalRewardItem = 161479,
        text = "Маунта получает игрок, который сам призвал служителя глубин.",
        englishText = "The player who summons the Adherent of the Abyss receives the mount." },
    -- https://www.wowhead.com/guide/rewards-from-the-darkshore-warfront
    [1201] = { spell = 288499, route = "loot", finalRewardItem = 166433,
        sourceNames = { "Испуганный кодо", "Frightened Kodo" },
        text = "В версии Тёмных берегов времён Четвёртой войны первым подойди к кодо и успокой его.",
        englishText = "In the Battle for Azeroth phase of Darkshore, be the first player to interact with the frightened kodo." },
    -- https://www.wowhead.com/news/fabious-mount-solved-selfie-picture-required-292687
    [1258] = { spell = 300150, route = "loot", finalRewardItem = 169201,
        text = "Когда в кадре появится {npcID:65090}, сделай снимок. Подойдёт {item:122637} или её улучшенная версия. Каждый игрок может сделать свой снимок.",
        englishText = "Take a picture of {npcID:65090} using your {item:122637} or its upgraded version. Each player can take their own photo." },
    -- https://www.wowhead.com/guide/lord-of-the-reins-shadowlands-zone-mount-guide-10975
    [1306] = { spell = 312767, route = "loot", finalRewardItem = 180728,
        text = "{item:178675} позволяет войти в фазу ночной кобылы и сразиться с ней. Маунт выпадает после победы.",
        englishText = "The {item:178675} lets you enter Night Mare’s phase and fight her. Defeating her awards the mount." },
    [1362] = { spell = 334364, route = "loot", finalRewardItem = 180725,
        text = "Найди редкого наездника среди патрулей. Маунт выпадает после победы над самим укротителем гормов.",
        englishText = "Look for the rare rider among the patrols. The mount drops from Gormtamer Tizo himself." },
    -- https://warcraft.wiki.gg/wiki/Wildseed_Cradle
    [1397] = { spell = 334352, route = "loot", finalRewardItem = 180731,
        sourceNames = { "Тайник луны", "Cache of the Moon" },
        text = "Верни садовнице инструменты и получи лунное зрение. Оно откроет тайник с маунтом.",
        englishText = "Return the gardener’s tools to gain Moonsight, then open the Cache of the Moon for the mount." },
    -- https://www.wowhead.com/item=180772/silverwind-larion
    [1404] = { spell = 334433, route = "loot", finalRewardItem = 180772,
        sourceNames = { "Дар Серебряного Ветра", "Gift of the Silver Wind" },
        text = "Собери 50 осколков анимы, получи молот и ударь в колокол Серебряного Ветра.",
        englishText = "Collect 50 anima shards, obtain the mallet, and ring the Vesper of the Silver Wind." },
    -- https://www.warcraftmounts.com/mounts/arborealgulper.php
    [1415] = { spell = 339632, route = "loot", finalRewardItem = 182650,
        text = "Посади {item:175247} в сырую почву. Маунт выпадает с появившегося противника.",
        englishText = "Plant an {item:175247} in the Damp Loam. The summoned enemy drops the mount." },
    -- https://warcraft.wiki.gg/wiki/Slime_Serpent
    [1445] = { spell = 346141, route = "loot", directUnlock = true,
        sourceNames = { "Слизистая змея", "Slime Serpent" },
        text = "Пройди Чумные каскады в одиночку в героическом или эпохальном режиме. Вернись к площадке предпоследнего босса. Рядом в слизи ждёт {npcID:158626}. Погладь её.",
        englishText = "Solo Plaguefall on Heroic or Mythic, then return to Domina’s platform and pet the {npcID:158626}." },
    -- https://warcraft.wiki.gg/wiki/Seething_Slug
    [1623] = { spell = 374138, route = "loot", finalRewardItem = 192779,
        sourceNames = { "Бурлящий тайник", "Seething Cache" },
        text = "Собери три бурлящие сферы. С тремя зарядами эффекта открой бурлящий тайник.",
        englishText = "Collect three Seething Orbs, then open the Seething Cache while you have all three stacks." },
    -- https://www.warcraftmounts.com/mounts/untaintedgrovecrawler.php
    [2747] = { spell = 1260354, route = "loot", finalRewardItem = 256423,
        sourceNames = { "Спороцветный сундук", "Sporespawned Cache" },
        text = "Подбери грибную колотушку в деревне Фунгара. Пока действует её эффект, ударь в гонг и открой появившийся сундук.",
        englishText = "Pick up the Fungal Mallet in Fungara Village. Ring the Mycelium Gong while its buff is active and open the cache that appears." },
    -- https://www.wowhead.com/guide/collections/midnight-mounts-locations-appearances
    [2778] = { spell = 1261360, route = "loot", finalRewardItem = 257223,
        sourceNames = { "Сундук почетного воина", "Honored Warrior's Cache" },
        text = "Осмотри сундук и собери четыре трофея со стражей у погребальных урн Зул’Амана. Вернись к сундуку за маунтом.",
        englishText = "Inspect the cache, then collect four trophies from the guardians at Zul’Aman’s burial urns. Return to the cache for the mount." },
    -- https://www.method.gg/guides/mounts/insatiable-shredclaw-mount-guide
    [2790] = { spell = 1261583, route = "loot", finalRewardItem = 257446,
        sourceNames = { "Последняя кладка Предаксаса", "Final Clutch of Predaxas" },
        text = "В логове Предаксаса пройди между яйцами, уклоняясь от разрядов на полу. Маунт лежит в последней кладке в конце комнаты.",
        englishText = "In the Den of Predaxas, move between the eggs while avoiding the floor shocks. The final clutch at the far end of the room contains the mount." },
    -- https://www.wowhead.com/news/get-the-delvers-arcane-golem-quickly-in-patch-12-1-382433
    -- https://warcraft.wiki.gg/wiki/Gnarldor_Isle_(delve)
    [2839] = { spell = 1268919, route = "loot", finalRewardItem = 262496,
        sourceNames = { "Прочный сундук", "Sturdy Chest" },
        sourcePlaces = { "Остров Дряздор", "Gnarldor Isle" },
        text = "В вылазке «Остров Дряздор» открой сундук на уступе разрушенной башни у лестницы (60, 68). Подходит любой уровень вылазки.",
        englishText = "In the Gnarldor Isle delve, open the chest on the ruined tower ledge beside the stairs (60, 68). Any delve tier works." },
    [16] = { spell = 3363, route = "fishing",
        text = "Яйцо также можно найти в сундуке, который появляется при рыбалке в Midnight.",
        englishText = "You can also find the egg in a Patient Treasure chest that appears while fishing in Midnight." },
    -- https://warcraft.wiki.gg/wiki/Mysterious_Egg
    [278] = { spell = 61294, route = "loot", price = "3" .. goldCoin,
        reputation = { id = 1105, name = "Оракулы", englishName = "The Oracles", standing = 7 },
        text = "Предмет: {item:39878}",
        englishText = "Item: {item:39878}" },
    [1407] = { spell = 336038, route = "loot",
        text = "Среди источников яйца — {npcID:170456} и {npcID:170893}.",
        englishText = "The egg drops from creatures such as {npcID:170456} and {npcID:170893}." },
    [1043] = { spell = 267270, route = "quest",
        text = "{side:Horde} Среди источников яйца — {npcID:122113} и {npcID:128658}.",
        englishText = "{side:Horde} The egg drops from creatures such as {npcID:122113} and {npcID:128658}." },
    -- https://warcraft.wiki.gg/wiki/Lost_Razorwing_Egg
    [1510] = { spell = 354361, route = "progress",
        text = "Яйца роняют пожиратели Кортии, например {npcID:177582}.",
        englishText = "The eggs drop from devourers in Korthia, such as the {npcID:177582}." },
    -- https://github.com/kemayo/wow-handynotes-shadowlandstreasures/blob/main/zones/Korthia.lua
    [1511] = { spell = 354362, route = "quest", points = atlas.questGiverWaypoints[64292],
        text = "Когда из Приюта Хранителя пропадает {npcID:179912}, найди и успокой её в {zone:1961:Кортии}. Повтори одним персонажем 6 раз в разные дни. В Приюте Хранителя задание принимает {npc:1}.",
        englishText = "When {npcID:179912} goes missing from Keeper's Respite, find and reassure her in {zone:1961}. Do this six times on different days with the same character, then turn in the quest to {npc:1} at Keeper's Respite." },
    -- https://warcraft-secrets.com/guides/riddlers-mind-worm
    [947] = { spell = 243025, route = "loot", finalRewardItem = 147835,
        points = {
            { map = 627, x = .487, y = .418, boss = "Первая страница", englishBoss = "First page", place = "Даларан", englishPlace = "Dalaran" },
            { map = 52, x = .305, y = .280, boss = "Дар искателей разума", englishBoss = "Gift of the Mind-Seekers", place = "Западный Край", englishPlace = "Westfall" },
        },
        text = "Прочитай 8 страниц по порядку. Первая — на книжной полке в таверне {zone:627:Даларана} на {zone:619:Расколотых островах} {point:1}. После восьмой открой сундук в {zone:52:Западном Крае} {point:2}.",
        englishText = "Read 8 pages in order. Start at the bookshelf in the Legerdemain Lounge in {zone:627} over the {zone:619} {point:1}. After the eighth, open the chest in {zone:52} {point:2}." },
    -- https://warcraft-secrets.com/guides/lucid-nightmare
    [961] = { spell = 247402, route = "loot", finalRewardItem = 151623,
        points = { { map = 627, x = .508, y = .540, boss = "Неприметная записка", englishBoss = "Inconspicuous Note",
            place = "Даларан", englishPlace = "Dalaran" } },
        gettingStarted = true,
        text = "Прочитай записку наверху в лавке «Диковины и редкости» в {zone:627:Даларане} на {zone:619:Расколотых островах} {point:1}.",
        englishText = "Read the note upstairs in Curiosities & Moore in {zone:627} over the {zone:619} {point:1}." },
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
        text = "В {zone:111:Шаттрате} {npc:1} продаёт {item:27944}. Купи талисман и надень его.",
        englishText = "Buy the {item:27944} from {npc:1} in {zone:111:Shattrath} and equip it." },
    -- https://www.warcrafttavern.com/wow/guides/x-995-mechanocat-guide/
    [1239] = { spell = 294143, route = "purchase", finalRewardItem = 167751, vendorNPC = 150359,
        points = { { map = 1462, x = .6334, y = .4292, npc = 152321, displayID = 92052, npcName = "Корк Разохран", englishNpcName = "Cork Stuttguard",
            boss = "Корк Разохран", englishBoss = "Cork Stuttguard", place = "Мехагон · двор Бондо", englishPlace = "Mechagon · Bondo's Yard" } },
        text = "На дворе Бондо в {zone:1462:Мехагоне} {npc:1} продаёт {item:167787} за 500 " .. goldCoin .. ". Чертёж и материалы принимает {npcID:150359} в Ржавоболте.\nРесурсы: 8 × {item:169610} · 5 × {item:166970} · 4 × {item:168327}",
        englishText = "Buy {item:167787} for 500 " .. goldCoin .. " from {npc:1} in Bondo’s Yard on {zone:1462:Mechagon}. Take the blueprint and materials to {npcID:150359} in Rustbolt.\nMaterials: 8 × {item:169610} · 5 × {item:166970} · 4 × {item:168327}" },
    -- https://warcraft.wiki.gg/wiki/Magmammoth_Harness
    [1612] = { spell = 373859, route = "purchase", finalRewardItem = 192601, vendorNPC = 191135,
        text = "{npc:3} принимает {item:201840} + {item:201839} (по 800 " .. goldCoin .. ").\nНайди цель: {npc:4}. Оседлай его и примени {item:201837}.",
        englishText = "Trade to {npc:3}: {item:201840} + {item:201839} (800 " .. goldCoin .. " each).\nUse the {item:201837} while riding the {npc:4}." },
    -- https://www.warcraftmounts.com/mount.php?mountid=1503
    [1634] = { spell = 374194, route = "loot", finalRewardItem = 192790,
        text = "Соедини: {item:204360} + {item:204369}.\nДобавь по порядку: {item:204371}, {item:204375}, {item:204372}, {item:204374}.",
        englishText = "Combine: {item:204360} + {item:204369}.\nAdd in order: {item:204371}, {item:204375}, {item:204372}, {item:204374}." },
    -- https://www.wowhead.com/quest=74787/come-snail-away
    [1729] = { spell = 408313, route = "quest", friendship = 2568, rank = 5,
        text = "Гонщик Мерцающего Огга", englishText = "Glimmerogg Racer" },
    -- https://warcraft-secrets.com/guides/secrets-of-azeroth-world-event
    -- https://www.wowhead.com/quest=77282/artifact-secured
    [1813] = { spell = 424082, route = "event", finalRewardItem = 210022,
        quest = { id = 77282, account = true, name = "Артефакт сохранен", englishName = "Artifact Secured",
            tooltip = "Задание на факел Пиррета для призыва стража первого усилителя.",
            englishTooltip = "Rewards the Torch of Pyrreth used to summon the guardian of the first booster." },
        text = "Собери три усилителя и соедини их у чародейской кузни в {zone:2112:Вальдраккене}.",
        englishText = "Combine three boosters at the Arcane Forge in {zone:2112}." },
}

-- https://www.wowhead.com/guide/vanity-collections/warlords-of-draenor-mount-collectors-guide
for id, reward in pairs({
    [612] = {171620, 116659}, [614] = {171622, 116661}, [627] = {171636, 116674},
    [630] = {171824, 116767}, [636] = {171830, 116773}, [655] = {171849, 116792},
}) do
    atlas.acquisitionNotes[id] = {
        spell = reward[1], route = "loot", finalRewardItem = reward[2],
        text = "Маунта получает каждый игрок, которому засчитано участие в победе над редким противником.",
        englishText = "Each player who gets credit for defeating the rare receives the mount.",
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

local function hivemindTradeSection(title, englishTitle, shells, trades, closing)
    local text = { ("{npc:8} продаёт ракушки. Купи %d × {item:156791}, затем меняй товары по порядку:"):format(shells) }
    local englishText = { ("Buy %d × {item:156791} from {npc:8}. Then trade in order:"):format(shells) }
    for _, trade in ipairs(trades) do
        local index, quantity, item, englishItem = unpack(trade)
        text[#text + 1] = ("{npc:%d} — %d × %s"):format(index, quantity, item)
        englishText[#englishText + 1] = ("{npc:%d} — %d × %s"):format(index, quantity, englishItem)
    end
    if closing then
        text[#text + 1] = "\n" .. closing[1]
        englishText[#englishText + 1] = "\n" .. closing[2]
    end
    return { title = title, englishTitle = englishTitle,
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

atlas.mountGuides = {
    -- https://www.wowhead.com/mission=679/breaker-two
    [762] = { spell = 189364, sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionMount = 762,
            text = "Для задания в гарнизоне 3-го уровня игроки рекомендуют 15 активных соратников максимального уровня. Ориентир по снаряжению — семеро от 645 и трое от 675. На задание нужны три соратника.",
            englishText = "For the rare mission in a level 3 garrison, players recommend 15 active max-level followers, including seven at item level 645 or higher and three at 675 or higher. Send three followers on the mission." },
    } },
    [1025] = { spell = 261395, points = hivemindGuidePoints, sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            text = "В {zone:111:Шаттрате} {npc:1} продаёт {item:27944}. Купи талисман и надень его. Осмотри предметы за его спиной. Каждый цвет ведёт к своему моноклю.\n\nДля финала нужны пять игроков. Заранее распределите четыре цвета между четырьмя участниками. Пятый пройдёт через барьер. Наденьте талисманы и оставайтесь в одном составе до получения маунта.",
            englishText = "Buy and equip {item:27944} from {npc:1} in {zone:111:Shattrath}. Inspect the objects behind him. Each colour leads to a different monocle.\n\nBring five players for the finale. Assign one colour to each of four players. The fifth will enter the barrier. Keep your talismans equipped and stay together until everyone receives the mount." },
        { title = "Зелёный монокль · Небесный Путь", englishTitle = "Green monocle · Skyreach",
            text = "Войди в Небесный Путь в {zone:542:Пиках Арака} на {zone:572:Дреноре} {point:21}. Последний босс — {npcID:76266}. После победы над ним прочитай свиток у пульта и коснись сферы. Нажми кнопки в таком порядке:\nВправо, вверх, вниз, вверх\nВправо, вправо, вверх, влево\nВниз, вверх, влево, вниз\n\nЗабери {item:156727} из появившегося сундука.",
            englishText = "Enter Skyreach in the {zone:542} on {zone:572} {point:21}. Defeat the final boss, {npcID:76266}. Beyond him, read the scroll at the console and touch the orb. Press the buttons in order:\nRight, up, down, up\nRight, right, up, left\nDown, up, left, down\n\nLoot {item:156727} from the chest." },
        { title = "Жёлтый монокль · Чертоги Созидания", englishTitle = "Yellow monocle · Halls of Origination",
            text = "Войди в Чертоги Созидания с восточной стороны пирамиды в {zone:249:Ульдуме} {point:22}. После первого босса дойди до зала с лифтом. Иди на север и сверни на правую лестницу к устройству. Сделай все созвездия одного цвета. Угловой кристалл меняет символы по горизонтали и вертикали, зазубренный — по диагонали, круглый — соседние. Подбери цвет символа, который не меняет ни один кристалл.\n\nКогда появится сундук, забери {item:156726}. Повторное нажатие на устройство сбрасывает загадку.",
            englishText = "Enter the Halls of Origination on the east side of the pyramid in {zone:249} {point:22}. Past the first boss, reach the elevator room. Head north and take the right staircase to the device. Match every constellation to one colour. Angular crystals affect their row and column, jagged ones affect diagonals, round ones affect adjacent symbols. Match the colour of a symbol that no crystal can change.\n\nLoot {item:156726} when the chest appears. Using the device again resets the puzzle." },
        { title = "Синий монокль · Письма", englishTitle = "Blue monocle · Letters",
            text = "Читай письма строго по порядку:\n1. В {zone:111:Шаттрате} {npc:1} стоит перед столом с письмом.\n2. В палатке на {zone:650} {point:9}.\n3. На кресле в покоях Медива после шахмат. Вход в рейд Каражан у подножия башни на {zone:42:Перевале Мертвого Ветра} {point:23}.\n4. {npcID:74875} стоит перед ящиком с сеном, на котором лежит письмо. Вход в {zone:300} в {zone:64:Тысяче Игл} {point:24}.\n5. На столе в верхней комнате дерева в святилище Авианы на {zone:198:Хиджале} {point:10}.\n6. На Железной плотине в {zone:118:Ледяной Короне} {point:11}.\n7. На земле у колокола в {zone:389:храме Нюцзао} {point:12}.\n\nВ {zone:114:Борейской тундре} поднимись на вершину Нексуса снаружи {point:7} и забери из сундука {item:156724}.",
            englishText = "Read the letters in order:\n1. On the table behind {npc:1} in {zone:111:Shattrath}.\n2. In a tent in {zone:650} {point:9}.\n3. On a chair in Medivh’s Chambers after the chess encounter. Enter the Karazhan raid at the base of the tower in {zone:42} {point:23}.\n4. On a hay crate behind {npcID:74875}. Enter {zone:300} in {zone:64} {point:24}.\n5. On a table in the highest room of the tree at the Shrine of Aviana in {zone:198} {point:10}.\n6. At Ironwall Dam in {zone:118} {point:11}.\n7. On the ground by the bell at {zone:389} {point:12}.\n\nClimb to the top of the Nexus from outside in {zone:114} {point:7} and loot {item:156724} from the box." },
        { title = "Красный монокль · Вайш’ир", englishTitle = "Red monocle · Vashj’ir",
            text = "В {zone:205:Мерцающем просторе} {npc:8} ждёт в затопленной башне. За 2 380 " .. goldCoin .. " купи четыре партии {item:156791}. Бери каждую прямо перед её маршрутом: товары исчезают через 5, 30 или 60 минут. В списках ниже указано, что забрать у каждого торговца за товары с предыдущей строки.",
            englishText = "Find {npc:8} in the submerged tower in {zone:205}. Buy four batches of {item:156791} for 2,380 " .. goldCoin .. " total. Buy each batch just before its route: goods expire after 5, 30 or 60 minutes. Each row below shows what to receive in exchange for the goods on the previous row." },
        hivemindTradeSection("Вайш’ир · Сверкающие чешуйки", "Vashj’ir · Glittergill Glitter", 500, {
            { 13, 100, "{item:156780}", "{item:156780}" },
            { 14, 50, "{item:156786}", "{item:156786}" },
            { 15, 250, "{item:156783}", "{item:156783}" },
            { 16, 10, "{item:156782}", "{item:156782}" },
            { 17, 50, "{item:156790}", "{item:156790}" },
        }),
        hivemindTradeSection("Вайш’ир · Планктон и лосьон", "Vashj’ir · Plankton and lotion", 80, {
            { 16, 2, "{item:156775}", "{item:156775}" },
            { 18, 4, "{item:156776}", "{item:156776}" },
            { 13, 1, "{item:156773}", "{item:156773}" },
            { 19, 3, "{item:156774}", "{item:156774}" },
            { 14, 40, "{item:156789}", "{item:156789}" },
        }, {
            "За планктон отдай 2 × {item:156774}. {npc:8} примет 50 × {item:156790} и 40 × {item:156789} в обмен на 5 × {item:156793}.",
            "The plankton costs 2 × {item:156774}. At {npc:8}, trade 50 × {item:156790} and 40 × {item:156789} for 5 × {item:156793}.",
        }),
        hivemindTradeSection("Вайш’ир · Выделения брюхонога", "Vashj’ir · Gastropod gloop", 300, {
            { 17, 30, "{item:156771}", "{item:156771}" },
            { 20, 30, "{item:156770}", "{item:156770}" },
            { 13, 3, "{item:156767}", "{item:156767}" },
            { 18, 6, "{item:156788}", "{item:156788}" },
        }, {
            "Для монокля хватит пяти из шести.",
            "Only five of the six are needed for the monocle.",
        }),
        hivemindTradeSection("Вайш’ир · Кавитационные пузырьки", "Vashj’ir · Cavitation bubbles", 1500, {
            { 15, 300, "{item:156761}", "{item:156761}" },
            { 17, 100, "{item:156758}", "{item:156758}" },
            { 19, 20, "{item:156764}", "{item:156764}" },
            { 20, 5, "{item:156787}", "{item:156787}" },
        }),
        { title = "Вайш’ир · Получение монокля", englishTitle = "Vashj’ir · Claim the monocle",
            text = "{npc:8} обменяет три товара на {item:156725}:\n5 × {item:156793}\n5 × {item:156788}\n5 × {item:156787}.",
            englishText = "At {npc:8}, trade three goods for {item:156725}:\n5 × {item:156793}\n5 × {item:156788}\n5 × {item:156787}." },
        { title = "Барьер в Сурамаре", englishTitle = "The Suramar barrier",
            text = "Четверо надевают свои монокли и находят иссохших в {zone:680:Сурамаре}:\n{item:156725} — {npc:2}\n{item:156724} — {npc:3}\n{item:156727} — {npc:4}\n{item:156726} — {npc:5}\n\nУ всех должен быть одинаковый режим войны. Пятый ждёт на втором этаже дома у барьера {point:6}. По команде оставьте каждому иссохшему 1 ед. здоровья. Каждый луч погаснет на шесть секунд. Как только погаснут все четыре, пятый заходит за барьер и трогает игрушку за подушками. Запиши урон от игрушки в журнале боя. Прибавь поглощённый и избыточный урон, если они указаны. Сумма — код группы. Если в нём меньше пяти цифр, допишите нули слева.",
            englishText = "Four players equip their monocles and find the matching withered in {zone:680}:\n{item:156725} — {npc:2}\n{item:156724} — {npc:3}\n{item:156727} — {npc:4}\n{item:156726} — {npc:5}\n\nUse the same War Mode setting across the party. The fifth player waits by the barrier on the upper floor of the house {point:6}. Bring all four withered to 1 health together. Each beam goes out for six seconds. When all four are out, the fifth player goes inside and touches the toy behind the cushions. Check the toy’s damage in the combat log. Include any absorbed or overkill damage in your group’s code. Pad it to five digits with leading zeroes." },
        { title = "Котята · Квартал Звезд", englishTitle = "Kittens · Court of Stars",
            text = "Соберитесь впятером у входа в {zone:761} в {zone:680:Сурамаре} {point:25}. Спуститесь к порталу на лифте. В подземелье каждый использует сигнальный фонарь в конце причала и садится в гондолу. Первый босс — {npcID:104215}. После победы пройдите во двор, где ждёт {npcID:104217}. {npc:26} и котята находятся в доме к юго-западу от двора.\n\nЦифры кода слева направо задают число эффектов мурлыканья у этих котят:\n1. {npcID:132603}\n2. {npcID:132604}\n3. {npcID:132600}\n4. {npcID:132602}\n5. {npcID:132601}\n\nРаспределите котят между игроками и гладьте их по общей команде. Мурлыканье держится 15 секунд. Если цифра котёнка — ноль, пропустите его. Когда все пять значений совпадут одновременно, за спиной хозяйки котят появится сфера. Воспользуйтесь ею всей группой, чтобы попасть к платформам над пропастью.",
            englishText = "Meet as a group of five at the {zone:761} entrance in {zone:680} {point:25}. Take the elevator down to the portal. Inside, each player uses the Signal Lantern at the end of the pier and takes a gondola. Defeat {npcID:104215}, then continue to the courtyard with the second boss, {npcID:104217}. {npc:26} and her kittens are in the house southwest of {npcID:104217}.\n\nThe digits from left to right give the required Purring stacks for these kittens:\n1. {npcID:132603}\n2. {npcID:132604}\n3. {npcID:132600}\n4. {npcID:132602}\n5. {npcID:132601}\n\nAssign one kitten per player and pet them together. Purring lasts 15 seconds. Skip any kitten whose digit is zero. When all five counts match at the same time, an orb appears behind {npc:26}. Have all five players use it to reach the platforms over the chasm." },
        { title = "Платформы над пропастью", englishTitle = "Phaseshifting platforms",
            text = "После сферы встаньте на краю пропасти лицом к дальней двери. Первая видимая платформа прямо перед вами — 95. Ряды идут от 9 у старта до 1 у двери, колонки — от 1 слева до 9 справа. Сохраняйте эту ориентацию на всех ходах.\n\nНазначьте игроков A–E. A95 означает, что игрок A садится на центральную платформу ближнего ряда. B94 — игрок B садится на платформу слева от неё, когда она появится. 100 означает, что указанный игрок покидает платформу и возвращается на старт. Выполняйте ходы по одному, слева направо, строка за строкой:\n\n" .. platformMoves
                .. "\n\nКогда все окажутся в последнем ряду, покиньте платформы и подойдите впятером к двери. За ней начнётся переправа.",
            englishText = "After using the orb, stand at the edge of the chasm facing the far door. The first visible platform straight ahead is 95. Rows run from 9 at the start to 1 at the door. Columns run from 1 on the left to 9 on the right. Use that orientation for every move.\n\nAssign players A–E. A95 means player A boards the centre platform of the nearest row. B94 means player B boards the platform just to its left when it appears. 100 means the named player leaves their platform and returns to the start. Follow the moves one at a time, left to right, line by line:\n\n" .. platformMoves
                .. "\n\nWhen everyone reaches the final row, leave the platforms and gather all five players at the door. The crossing is just beyond it." },
        { title = "Переправа", englishTitle = "The crossing",
            text = "За дверью подойдите к лестнице перед мостом с магическим полем. Встаньте чуть ниже её вершины и нажмите на движущуюся платформу, когда она приблизится. Пробуйте пересечь поле парами. Найдите участника, с которым проходят разные пары: это водитель. Пробуйте тройки с водителем. Двое, с кем он проедет одновременно, — дети. Оставшиеся двое — взрослые.\n\nВодитель в каждой поездке. Порядок:\n1. Туда: оба ребёнка.\n2. Назад: один ребёнок.\n3. Туда: первый взрослый.\n4. Назад: ребёнок с дальнего берега.\n5. Туда: оба ребёнка.\n6. Назад: один ребёнок.\n7. Туда: второй взрослый.\n8. Назад: ребёнок с дальнего берега.\n9. Туда: оба ребёнка.\n\nСоберитесь впятером у двери на дальнем берегу, чтобы открыть её.",
            englishText = "Beyond the door, walk to the stairs before the bridge covered by a magical field. Stand just below the top and click the moving platform when it comes near. Test pairs until you identify the player who can cross with different partners: the driver. Try groups of three with the driver. The two who can ride together are the children. The remaining two are adults.\n\nThe driver rides every trip. Follow this order:\n1. Across: both children.\n2. Back: one child.\n3. Across: the first adult.\n4. Back: the child on the far bank.\n5. Across: both children.\n6. Back: one child.\n7. Across: the second adult.\n8. Back: the child on the far bank.\n9. Across: both children.\n\nGather all five players at the far door to open it." },
        { title = "Коллективный разум", englishTitle = "The Hivemind", completionMount = 1025,
            text = "В последней комнате каждый занимает своё фиолетовое пятно. {npcID:132609} находится в центре. Взаимодействуйте с ним одновременно. {item:156798} появится в сумках у всех пятерых.",
            englishText = "In the last room, each player stands on a different purple spot. Click {npcID:132609} in the center and channel together. All five players receive {item:156798} in their bags." },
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
    { title = "С чего начать", englishTitle = "Getting started",
        text = "Для тайников нужен 8-й уровень известности с Крушителями манагорнов. Купи договор на аукционе или закажи у начертателя. Выбери один картель на эту неделю: договор действует на весь отряд.\n\nИз {zone:2472:Тазавеша} лети на север {zone:2371:К'ареша} к рейду {point:1}. Внутри ищи тайник своего картеля. После недельного сброса заключи следующий договор. Полный маршрут занимает три недели.",
        englishText = "Reach Renown 8 with the Manaforge Vandals. Buy a deal at the Auction House or get one from a scribe. Choose one cartel for the week. Its deal applies to your Warband.\n\nFly from {zone:2472} to the raid in northern {zone:2371:K’aresh} {point:1}. Inside, find your cartel’s dead drop. Pick the next deal after the weekly reset. Collecting all three takes three weeks." },
    { title = "Тайник картеля Ба", englishTitle = "Cartel Ba dead drop", completionFlag = { id = 92080, account = true },
        text = "Используй {item:249702} и войди в рейд на севере {zone:2371:К'ареша} {point:1}. После первого босса иди к телепорту на центральное кольцо. Перед телепортом осмотри правый край платформы {point:2}.",
        englishText = "Use {item:249702} and enter the raid in northern {zone:2371:K’aresh} {point:1}. After the first boss, head towards the gate to the central ring. Search the right edge of the platform before the gate {point:2}." },
    { title = "Тайник картеля Зо", englishTitle = "Cartel Zo dead drop", completionFlag = { id = 92079, account = true },
        text = "С активным {item:249700} войди в Манагорн Омега {point:1}. Победи первых трёх боссов и пройди на {zone:2463:террасу техномантов}, пока жив {npcID:233817}. Ищи северный манаканал: пройди по трубе до тайника {point:3}.",
        englishText = "Enter Manaforge Omega {point:1} with {item:249700} active. Defeat the first three bosses and enter the {zone:2463:Technomancers’ Terrace} while {npcID:233817} is alive. Follow the pipe at the northern mana vent to its far end {point:3}." },
    { title = "Тайник картеля Ом", englishTitle = "Cartel Om dead drop", completionFlag = { id = 92081, account = true },
        text = "С активным {item:249704} войди в рейд {point:1} и дойди до шестого босса. {npcID:237861} откроет проход после победы над ним. Затем иди к зданию со спуском на арену, где ждёт {npcID:237763}. Обойди его снаружи и осмотри камень за зданием {point:4}.",
        englishText = "Enter the raid {point:1} with {item:249704} active and defeat {npcID:237861}. Head to the building with the descent towards {npcID:237763}. Walk around the outside and look for the drop on a rock behind the building {point:4}." },
    { title = "Родственные души", englishTitle = "Someone Like Me", completionFlag = { id = 92082, account = true, point = 5 },
        text = "Когда собраны все три тайника, выйди из рейда. Задание у входа со стороны {zone:2371:К'ареша} выдаёт {npc:5}. Выполни {quest:92082} и забери {item:186639} и {item:249713}.",
        englishText = "After collecting all three dead drops, leave the raid. Speak to {npc:5} just outside the entrance on {zone:2371:K’aresh}. Complete {quest:92082} to receive the {item:186639} and {item:249713}." },
} }

atlas.questRouteGuides = {
    -- https://warcraft.wiki.gg/wiki/Torn_Invitation
    -- https://www.wowhead.com/quest=44057/a-noble-event
    [656] = { spell = 171850,
        starter = {
            text = "Может выпасть из финального сундука „Строевой подготовки иссохших“, награды посланника Помраченных или тайника за репутацию сверх превознесения",
            englishText = "Can drop from the final Withered Army Training chest, the Nightfallen emissary reward, or their Paragon reputation cache",
        },
        quest = {
            text = "Выполни четыре задания соратников в оплоте класса, затем отправляйся в {zone:680}. Тебе нужен {npcID:112443}. Спаси его",
            englishText = "Complete four follower missions in your class hall, then rescue {npcID:112443} in {zone:680}",
        },
    },
    -- https://warcraft-secrets.com/guides/bound-shadehound
    [1441] = { spell = 344577,
        text = "Достигни уровня репутации «Благодарность» с {npcID:162804}. Разгадай руны у {zone:1823:Алтаря Господства} и собери страницы кодекса. Скуй оболочку для гончей, соедини её с душой волка у алтаря и укроти гончую рунами",
        englishText = "Reach Appreciative with {npcID:162804}, solve the runes at the {zone:1823}, and collect the codex pages. Forge the shadehound’s husk, bind it to a wolf soul at the altar, and tame the shadehound with runes",
    },
    -- https://warcraft-secrets.com/guides/voidfire-deathcycle
    -- https://worldofwarcraft.blizzard.com/en-us/news/24244442
    [1948] = { spell = 428068,
        text = "В {zone:2404:обновлённом видении Штормграда} с активной маской победи охранника каркаса. Его имя — {npcID:242570}. Затем отправь каркас в {zone:2339}. Собери детали в видениях обоих городов и установи их на каркас вместе с покупными или изготовленными материалами",
        englishText = "Enter the {zone:2404:Revisited Vision of Stormwind} with a mask active, defeat {npcID:242570}, and send the frame to {zone:2339}. Collect parts in both cities’ Visions and fit them onto the frame using purchased or crafted materials",
    },
}

-- Direct grants whose native journal fields name the activity but do not
-- identify how the mount is awarded. Keep existing prices and prerequisites.
atlas.directMountGrants = {
    -- https://www.wowhead.com/quest=12687/into-the-realm-of-shadows
    [221] = { spell = 48778, kind = "Класс", key = "quest",
        source = { "Trainer: Death Knight", "Класс: рыцарь смерти" },
        text = "В начальной цепочке рыцаря смерти выполни задание {quest:12687}.",
        englishText = "Complete {quest:12687} in the death knight starting experience.",
        alternative = { key = "progress",
            text = "Рыцари смерти из союзных рас и пандарены автоматически получают скакуна при первом входе.",
            englishText = "Allied race and pandaren death knights receive the mount on their first login." } },
    -- Mission 615 awards item 116769 upon success.
    -- https://www.wowhead.com/mission=615/its-a-boat-its-a-plane-its-just-a-riverbeast
    [631] = { spell = 171826, kind = "Квест", key = "quest", source = {
        "Задание гарнизона: Это корабль... нет, самолет... Нет, это просто речное чудище.",
        "Garrison Mission: It's a Boat, It's a Plane, It's... Just a Riverbeast.",
    },
        text = "Задание гарнизона: {mission:615:Это корабль… нет, самолет… нет... Это просто речное чудище.}\nУспешно заверши задание на верфи",
        englishText = "Garrison Mission: {mission:615:It's a Boat, It's a Plane, It's... Just a Riverbeast.}\nSuccessfully complete the mission at the Shipyard" },
    -- https://www.wowhead.com/mission=679/breaker-two
    [762] = { spell = 189364, kind = "Квест", key = "quest", source = {
        "Задание гарнизона: Разрушительная пара", "Garrison Mission: Breaker Two",
    },
        text = "Задание гарнизона: {mission:679:Разрушительная пара}",
        englishText = "Garrison Mission: {mission:679:Breaker Two}" },
    -- https://www.wowhead.com/quest=40378/enter-the-illidari-ashtongue
    [780] = { spell = 200175, kind = "Класс", key = "quest",
        source = { "Класс: охотник на демонов", "Class: Demon Hunter" },
        text = "Во время задания {quest:40378} в начальной цепочке охотника на демонов прими дар Иллидана и взаимодействуй с саблезубом Скверны.",
        englishText = "Accept Illidan's gift and interact with the Felsaber during {quest:40378} in the demon hunter starting experience." },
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
        text = "Код входит в печатные специздания D&D: World of Warcraft. Тираж ограничен.\nДля активации нужны учётная запись Blizzard, лицензия WoW и активная подписка.\nПредзаказ на D&D Beyond завершился 17 ноября 2026 года.",
        englishText = "The code comes with limited-run D&D: World of Warcraft print special editions.\nTo redeem it, you need a Blizzard account, a WoW license and an active subscription.\nThe D&D Beyond preorder ended on November 17, 2026." },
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
    "Открывается при повышении уровня паладина подходящей расы.",
    "Unlocked by leveling a paladin of the appropriate race.")
classLevelGrant({ [17] = 5784, [83] = 23161 }, { "Класс: чернокнижник", "Class: Warlock" },
    "Открывается при повышении уровня чернокнижника.", "Unlocked by leveling a warlock.")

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
local standaloneShop = { "Продаётся отдельно в магазине Battle.net.", "Sold separately in the Battle.net Shop." }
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
    source = "Входит в героический и эпический комплекты Запределья.",
    englishSource = "Included in the Outland Heroic Pack and the Outland Epic Pack.",
}
-- https://worldofwarcraft.blizzard.com/en-us/news/24177508
local pandariaPacks = {
    native = { "Промоакция: Mists of Pandaria Classic", "Promotion: Mists of Pandaria Classic" },
    source = "Входит в «Зараженный ша героический комплект» и «Зараженный ша эпический комплект».",
    englishSource = "Included in the Sha-Infused Heroic Pack and the Sha-Infused Epic Pack.",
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
local korrakSource = "Задание: Месть Коррака\nЗона: Альтеракская долина\nТребуется: заработать 200 искаженных временем знаков на поле боя."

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
        source = "Зона: " .. detail.place .. "\nТребуется: " .. detail.condition .. "\nНаграда: " .. rewardToken,
        englishSource = "Zone: " .. detail.englishPlace .. "\nRequires: " .. detail.englishCondition
            .. "\nReward: " .. rewardToken,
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
    local russianRequirement = renown and ("\nИзвестность: " .. renown) or ""
    local englishRequirement = renown and ("\nRenown: " .. renown) or ""
    return { spell = spell, item = item, quests = { quest }, kind = "Квест",
        replacesKind = originalKind or "Добыча", replacesSource = { russian, english },
        source = "Задание: " .. link .. "\n" .. russian .. russianRequirement,
        englishSource = "Quest: " .. link .. "\n" .. english .. englishRequirement }
end

-- https://www.wowhead.com/item=180727/shimmermist-runner
-- https://www.wowhead.com/npc=171767/shizgher
local function shimmermistRunnerSource()
    local condition = "Следуй по синим фонарям лабиринта. В конце ждёт {npcID:171767}. Победи его и взаимодействуй с бегуном."
    local englishCondition = "Follow the blue lanterns through the maze, defeat {npcID:171767}, and interact with the runner."
    local detail = sourceRequirement(332252, {
        npc = 171767, name = "Шизгер", englishName = "Shizgher",
        place = "Арденвельд", englishPlace = "Ardenweald", replacesKind = "Добыча",
        condition = condition, englishCondition = englishCondition,
        guarantee = { condition = condition, englishCondition = englishCondition },
        reward = { item = 180727, name = "Мерцающий туманный бегун", englishName = "Shimmermist Runner" },
    }, { "Область: чащоба Туманной Завесы\nЗона: Арденвельд", "Area: Mistveil Tangle\nZone: Ardenweald" })
    detail.alternateKind = "Журнал"
    detail.source = "Область: Чащоба Туманной Завесы\n" .. detail.source
    detail.englishSource = "Area: Mistveil Tangle\n" .. detail.englishSource
    return detail
end

-- https://www.wowhead.com/item=94295/primal-egg
local function primalEggSource(spell)
    local russian = "Источник: треснутое древнее яйцо"
    local english = "Drop: Cracked Primal Egg"
    return { spell = spell, kind = "Добыча", replacesKind = "Добыча", replacesSource = { russian, english },
        source = russian .. "\nЗона: Остров Великанов",
        englishSource = english .. "\nZone: Isle of Giants" }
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
        source = "Золото — {item:116980}"
            .. "\nПлатина — {item:122163}",
        englishSource = "Gold — {item:116980}"
            .. "\nPlatinum — {item:122163}",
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
    return chinaPurchase(spell, "Покупка", "Проверь аукцион китайского сервера. Предмет маунта можно купить за золото, если другой игрок выставил его на продажу.",
        "Check the Auction House on a mainland Chinese realm. You can buy the mount item for gold if another player has listed one.")
end
local retiredRecruit = { "Пригласи друга", "Recruit-a-Friend" }
local retiredScroll = { "Промоакция: Свиток воскрешения", "Promotion: Scroll of Resurrection" }

-- https://warcraft.wiki.gg/wiki/Necroray_Egg
-- https://warcraft.wiki.gg/wiki/Tribute_of_the_Ambitious
-- https://warcraft.wiki.gg/wiki/Tribute_of_the_Duty-Bound
local function necrorayEggSource(spell)
    return { spell = spell, kind = "Добыча", replacesKind = "Добыча",
        replacesSource = { "Источник: сочащееся яйцо некроската", "Drop: Oozing Necroray Egg" },
        source = "Зона: Малдраксус\nБери задания-призывы в обители своего ковенанта.\n"
            .. "{item:181732} — за призывы в Малдраксусе.\n"
            .. "{item:181733} — за «Испытания Малдраксуса» или «Буря в Утробе».",
        englishSource = "Zone: Maldraxxus\nPick up Callings in your Covenant Sanctum.\n"
            .. "{item:181732} — from Maldraxxus Callings.\n"
            .. "{item:181733} — from Challenges in Maldraxxus or Storm the Maw." }
end

-- These journal labels name the mount. Its source is the creature that grants it.
local function namedDropSource(id, spell, journalName)
    local npc = atlas.dropSourceInfo[id]
    return { spell = spell, kind = "Добыча", replacesKind = "Добыча",
        replacesSource = {
            "Источник: " .. journalName .. "\nЗона: " .. npc.place,
            "Drop: " .. atlas.englishNames[id] .. "\nZone: " .. npc.englishPlace,
        },
        source = "Источник: " .. npc.boss .. "\nЗона: " .. npc.place,
        englishSource = "Drop: " .. npc.englishBoss .. "\nZone: " .. npc.englishPlace }
end

-- https://news.blizzard.com/ru-ru/article/24315206/vstrette-30-letie-battle-net-s-vernuvshimisya-hitami
-- The original Recruit A Friend requirements remain in the source history.
local function explorerBundle(spell)
    return { spell = spell, replacesKind = "Акция", kind = "Акция",
        replacesSource = { "Пригласи друга", "Recruit-a-Friend", "Recruit A Friend" },
        source = "Праздничный набор World of Warcraft в магазине Battle.net до 5 января 2027 г.",
        englishSource = "World of Warcraft Celebration Bundle in the Battle.net Shop through January 5, 2027." }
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
        source = "Источник: Зенет Авис\nЗона: Равнины Он'ары",
        englishSource = "Drop: Zenet Avis\nZone: Ohn'ahran Plains" },
    -- Previous Trading Post rotations; only C_PerksProgram confirms a current offer.
    -- https://worldofwarcraft.blizzard.com/en-us/news/24022618
    -- https://worldofwarcraft.blizzard.com/en-us/news/24295383
    -- https://worldofwarcraft.blizzard.com/en-gb/news/24294061
    [224] = promotionReward(49322, "Торговая лавка", "Торговая лавка", "Trading Post", retiredRecruit),
    [440] = promotionReward(107516, "Торговая лавка", "Торговая лавка", "Trading Post", retiredScroll),
    [441] = promotionReward(107517, "Торговая лавка", "Торговая лавка", "Trading Post", retiredScroll),
    [454] = promotionReward(171847, "Торговая лавка", "Торговая лавка", "Trading Post", retiredRecruit),
    [1947] = promotionReward(428067, "Торговая лавка", "Торговая лавка", "Trading Post"),
    -- https://eu.shop.battle.net/en-us/product/warcraft-remastered-battle-chest
    [1193] = promotionReward(281554, "Магазин", "Входит в Warcraft Remastered Battle Chest.",
        "Included in the Warcraft Remastered Battle Chest."),
    -- https://eu.shop.battle.net/en-us/product/wow-classic-dark-portal-pack
    -- https://eu.shop.battle.net/en-gb/product/world-of-warcraft-mount-viridian-phase-hunter
    [1444] = promotionReward(346136, "Магазин", "Входит в Anniversary Dark Portal Pack для Burning Crusade Classic. " .. standaloneShop[1],
        "Included in the Burning Crusade Classic Anniversary Dark Portal Pack. " .. standaloneShop[2]),
    -- https://eu.shop.battle.net/en-us/product/world-of-warcraft-mount-sapphire-skyblazer
    [1456] = promotionReward(347812, "Магазин", unpack(standaloneShop)),
    -- https://news.blizzard.com/en-gb/article/23732452
    [1513] = promotionReward(356488, "Акция", "В Hearthstone пройди пролог режима «Наемники» и начни выполнять поручение.",
        "Complete the Mercenaries prologue in Hearthstone and start a Bounty."),
    -- Unbound Retail item 227362 remained tradable after the 2025 box.
    -- https://www.wowhead.com/item=227362  https://news.17173.com/content/02042026/172858171.shtml
    [2255] = chinaTrade(459784),
    -- https://www.warcraftmounts.com/mounts/voidforgedoverseer.php
    [2612] = chinaPurchase(1243589, "Магазин", "Маунт продаётся в китайском магазине Battle.net.",
        "Sold in the mainland Chinese Battle.net Shop."),
    -- https://www.wowhead.com/item=269012  https://www.wowhead.com/item=269640
    -- https://news.17173.com/content/04252026/095736375.shtml
    [2949] = chinaTrade(1284679),
    [2951] = chinaTrade(1285897),
    -- https://gl.ali213.net/html/2026-3/1751697.html  https://www.wowhead.com/item=276245
    [3044] = chinaTrade(1299156),
    -- https://worldofwarcraft.blizzard.com/en-us/news/24245217
    [2567] = promotionReward(1234303, "Магазин", "Входит в Midnight Epic Edition.", "Included in the Midnight Epic Edition."),
    [2568] = promotionReward(1234305, "Магазин", "Входит в Midnight Heroic Edition и Epic Edition.",
        "Included in the Midnight Heroic and Epic Editions."),
    [2598] = promotionReward(1239138, "Магазин", "Входит в Midnight Epic Edition.", "Included in the Midnight Epic Edition."),
    -- https://worldofwarcraft.blizzard.com/en-us/forever
    -- https://worldofwarcraft.blizzard.com/en-us/news/24301508
    [3107] = promotionReward(1309109, "Магазин", "Входит в Skyborne Heroic Pack и Epic Pack для WoW: Forever.",
        "Included in the Skyborne Heroic and Epic Packs for WoW: Forever."),
    [3125] = promotionReward(1309376, "Магазин", "Входит в Skyborne Epic Pack для WoW: Forever.",
        "Included in the Skyborne Epic Pack for WoW: Forever."),
    -- The mount journal names the anniversary; the reward is achievement 40976.
    [2261] = { spell = 463133, replacesKind = "Событие", kind = "Достижение",
        source = "Достижение: Славные двадцать лет\nСобытие: Годовщина WoW",
        englishSource = "Achievement: A Cool Twenty Years\nWorld Event: WoW Anniversary" },
    [616] = invasionSpoils(171624),
    [626] = invasionSpoils(171635),
    [642] = invasionSpoils(171836),
    [649] = invasionSpoils(171843),
    [221] = { spell = 48778, replacesKind = "Торговец", kind = "Класс",
        replacesSource = { "Trainer: Death Knight" } },
    -- https://www.wowhead.com/spell=73630/summon-great-exarchs-elekk
    [368] = { spell = 73630, replacesKind = "Квест", kind = "Класс",
        source = "Классовый транспорт паладина-дренея." },
    [538] = primalEggSource(138641),
    [539] = primalEggSource(138642),
    [540] = primalEggSource(138643),
    -- https://www.wowhead.com/guide/reins-of-the-long-forgotten-hippogryph-mount
    [802] = sourceRequirement(215159, {
        name = "Эфемерный кристалл", englishName = "Ephemeral Crystal", place = "Азсуна", englishPlace = "Azsuna",
        respawn = { min = 120, max = 480, condition = "Время до появления следующего набора из пяти кристаллов." },
        condition = "Первым активируй пять разных эфемерных кристаллов за восемь часов с момента первого и не погибни.",
        englishCondition = "Be the first to activate five different Ephemeral Crystals within eight hours of the first without dying.",
        guarantee = { condition = "Поводья получает тот, кто первым активирует пять кристаллов в срок и не погибнет.",
            englishCondition = "The reins go to the first player who activates five crystals in time without dying." },
        reward = { item = 138258, name = "Поводья давно брошенного гиппогрифа", englishName = "Reins of the Long-Forgotten Hippogryph" },
    }),
    -- Nazjatar's two faction paragon caches, linked to item 169198 by Rarity CE.
    -- https://www.warcraftmounts.com/mounts/royalsnapdragon.php
    [1237] = { spell = 294038, kind = "Добыча", replacesKind = "Добыча",
        replacesSource = { "Источник: припасы анкоа\nИсточник: припасы Освобожденных",
            "Drop: Ankoan Supplies\nDrop: Unshackled Supplies" },
        source = "Альянс\nИсточник: припасы анкоа\nЗона: Назжатар\n\nОрда\nИсточник: припасы Освобожденных\nЗона: Назжатар",
        englishSource = "Alliance\nDrop: Ankoan Supplies\nZone: Nazjatar\n\nHorde\nDrop: Unshackled Supplies\nZone: Nazjatar" },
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
        condition = "Купи {item:161128} у торговца едой. Твоя цель — {npcID:162681}. Покорми его.",
        englishCondition = "Buy {item:161128} from a food vendor and feed it to the {npcID:162681}.",
        guarantee = { condition = "Поводья отдаст {npcID:162681}, если покормить его: {item:161128}.",
            englishCondition = "You receive the reins when you find the {npcID:162681} and feed it {item:161128}." },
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
        source = "Сокровище: Покаяние Чистоты\nЗона: Бастион\nКовенант: кирии",
        englishSource = "Treasure: Penitence of Purity\nZone: Bastion\nCovenant: Kyrian" },
    -- Kyrian chapters 4 and 7: https://www.wowhead.com/guide/kyrian-covenant-campaign-story-rewards
    [1396] = covenantQuestReward(334391, 180763, 58181, "kyrian", 8),
    -- https://www.wowhead.com/quest=61697/a-new-age
    [1400] = covenantQuestReward(334406, 180766, 61697, "kyrian", 17),
    -- https://www.wowhead.com/npc=173468/dead-blanchy
    -- https://www.wowhead.com/item=182614/blanchys-reins
    [1414] = sourceRequirement(339588, {
        kind = "Взаимодействие", replacesKind = "Добыча", npc = 173468,
        name = "Мертвая Савраска", englishName = "Dead Blanchy", place = "Ревендрет", englishPlace = "Revendreth",
        condition = "Тебя ждёт {npcID:173468}. Сделай шесть подношений, по одному в день. Для последнего принеси {item:179271} ×3. Дни могут идти с перерывами.",
        englishCondition = "Make six offerings to {npcID:173468}, one per day. Bring {item:179271} ×3 for the final offering. The days do not have to be consecutive.",
        guarantee = { condition = "{npcID:173468} отдаст поводья за {item:179271} ×3 после пяти предыдущих ежедневных подношений.",
            englishCondition = "{npcID:173468} gives you the reins for {item:179271} ×3 after the first five daily offerings." },
        reward = { item = 182614, name = "Поводья Савраски", englishName = "Blanchy's Reins" },
    }, { "NPC: мертвая Савраска\nЗона: Ревендрет", "NPC: Dead Blanchy\nZone: Revendreth" }),
    -- https://news.blizzard.com/en-us/article/23891317/dragonflight-mounts-pets-and-more-await-in-the-dragon-isles
    [1469] = sourceRequirement(350219, {
        kind = "Взаимодействие", replacesKind = "Добыча", npc = 199010,
        name = "Усиленная улитка", englishName = "Empowered Snail", place = "Берега Пробуждения", englishPlace = "The Waking Shores",
        condition = "Добудь {item:201883}. Твоя цель в лаве — {npcID:199010}. Принеси ей панцирь.",
        englishCondition = "Obtain an {item:201883} and bring it to the {npcID:199010} in the lava.",
        guarantee = { condition = "Панцирь может уронить {npcID:193138}. Маунта выдаст {npcID:199010}, когда завершишь взаимодействие с ней.",
            englishCondition = "A {npcID:193138} can drop the shell. Complete the interaction with the {npcID:199010} to receive the mount." },
        reward = { item = 192777, name = "Магмапанцирь", englishName = "Magmashell" },
    }, { "Предмет: пустой магмовый панцирь\nЗона: Берега Пробуждения", "Item: Empty Magma Shell\nZone: The Waking Shores" }),
    -- Alternate final rewards: quest63490 for paladins, quest65653 for other classes.
    -- https://worldofwarcraft.blizzard.com/en-gb/news/23801631
    [1600] = { spell = 370620, quests = { 63490, 65653 }, replacesKind = "Квест", kind = "Квест", replacesSource = {
        'Задание: "Рыцарь крови"\nЗона: Призрачные земли\n\nЗадание: "Слава син\'дорай"\nЗона: Призрачные земли',
        "Quest: Blood Knight\nZone: Ghostlands\n\nQuest: Victory for the Sin'dorei\nZone: Ghostlands",
        'Quest: "Blood Knight"\nZone: Ghostlands\n\nQuest: "Victory for the Sin\'dorei"\nZone: Ghostlands',
    }, source = "Задание: {quest:63490} — для паладинов\nЗона: Призрачные земли\n\nЗадание: {quest:65653} — для остальных классов\nЗона: Призрачные земли" },
    -- The journal names the start of Lizi's chain; quest 71209 gives the mount.
    -- https://www.wowhead.com/quest=71196/to-tame-a-thunderspine
    [1639] = { spell = 374247, quests = { 71196 }, replacesSource = {
        'Задание: "Приручение громоспина"\nЗона: равнины Он\'ары',
        "Quest: To Tame A Thunderspine\nZone: Ohn'ahran Plains",
    } },
    -- https://worldofwarcraft.blizzard.com/en-gb/recruit-a-friend
    [1698] = { spell = 400733, replacesKind = "Магазин", kind = "Акция",
        replacesSource = { "Пригласи друга", "Recruit-a-Friend", "Внутриигровой магазин", "In-Game Shop" },
        source = "Пригласи друга" },
    -- https://warcraft-secrets.com/guides/naxxramas-ancient-secrets
    [1774] = { spell = 413922, kind = "Добыча", replacesKind = "Добыча", finalRewardItem = 206585,
        replacesSource = { "Открытие: Отвага\nЗона: Наксрамас", "Discovery: Valiance\nLocation: Naxxramas" },
        source = "Зона: Наксрамас\nОткрой тайны Наксрамаса и войди в рейд на 10 игроков."
            .. "\n{npcID:206572} продаёт {item:208068} за 30 × {item:206576}. Скорми яблоко коню: {npcID:206712}."
            .. "\nКристаллом повиновения возьми под контроль ученика и подведи его к коню."
            .. "\nВ зале босса ждёт {npcID:16061}. Приведи туда ученика верхом на коне, отпусти его и победи обоих. Забери поводья у босса.",
        englishSource = "Zone: Naxxramas\nUnlock the secrets of Naxxramas and enter the 10-player raid."
            .. "\nBuy a {item:208068} from {npcID:206572} for 30 × {item:206576} and offer it to {npcID:206712}."
            .. "\nUse an Obedience Crystal to control a Death Knight Understudy and lead it to the horse."
            .. "\nBring the rider back to {npcID:16061}, release the understudy and defeat them both. Loot the reins from the boss." },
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
        source = "Головоломки «Месть Раттс»\nВыбери звание «Детектив». В {zone:2339:Дорногале} тебя ждёт {npcID:230042}. Поговори с ней, чтобы начать «Поиски Раттс». После девятой головоломки забери {item:229348} из сундука.",
        englishSource = "Ratts' Revenge puzzles\nUse the Detective title and speak to the {npcID:230042} in {zone:2339} to start Ratts' Race. After the ninth puzzle, collect {item:229348} from the chest." },
    [1948] = { spell = 428068, replacesKind = "Торговец", kind = "Квест", finalRewardItem = 211089, replacesSource = {
        "Зона: видение Штормграда (возвращение)\nЗона: видение Оргриммара (возвращение)",
        "Zone: Vision of Stormwind (Revisited)\nZone: Vision of Orgrimmar (Revisited)",
    } },
    -- Blizzard 24295383 confirms the Trading Post route, without a current offer.
    [1958] = { spell = 431360, replacesKind = "Журнал", kind = "Торговая лавка", replacesSource = { "" },
        source = "Предмет: |cffffd200|Hitem:212229|h[Поводья сумеречного небесного хищника]|h|r" },
    -- ATT: five runekeys lead to quest85811 and item232639.
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/b2d15612a1319d450ffe844ee6b9ef708aa9d2c9/.contrib/.db/standard/02%20-%20Outdoor%20Zones/15%20Khaz%20Algar/Siren%20Isle/Seafury%20Tempest%20(Storm).lua
    [2322] = { spell = 471562, replacesKind = "Журнал", kind = "Квест",
        replacesSource = { "Зона: остров Сирен", "Zone: Siren Isle" },
        source = "Во время шторма используй пять разных рунных ключей в {zone:2375:Забытом хранилище} на {zone:2369:острове Сирен}. Когда оживёт {npcID:233582}, выполни его задание.\nПредмет: |cffffd200|Hitem:232639|h[Трайир Очи Сирены]|h|r",
        englishSource = "During the storm, use five different runekeys in the {zone:2375:Forgotten Vault} on {zone:2369}. When {npcID:233582} awakens, complete his quest.\nItem: |cffffd200|Hitem:232639|h[Thrayir, Eyes of the Siren]|h|r" },
    [2476] = classicPackReward(1216422, pandariaPacks),
    [2477] = classicPackReward(1216430, pandariaPacks),
    [2719] = classicPackReward(1255246, outlandPacks),
    [2732] = classicPackReward(1256677, outlandPacks),
    -- https://www.wowhead.com/news/how-to-obtain-the-echo-of-alnsharan-mount-in-midnight-380704
    [2749] = { spell = 1260356, quests = { 90467 }, replacesKind = "Добыча", kind = "Квест",
        source = "Квест: «Легенды о небе»\nМесто: Харандар" },
    -- ATT: ritual triggers and exact reward/material IDs.
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/b2d15612a1319d450ffe844ee6b9ef708aa9d2c9/.contrib/.db/standard/06%20-%20Expansion%20Features/12%20-%20Midnight/Lingering%20Shadows/Ritual%20Sites.lua
    [2779] = { spell = 1261362, replacesKind = "Добыча", kind = "Добыча",
        replacesSource = { "Место проведения ритуалов: Разрушенный трон", "Ritual Site: Broken Throne" },
        source = "В Разрушенном троне призови питомца {item:269836} у обглоданного мяса. Победи разозлённого медведя и накорми его, используя {item:242639} ×5." },
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/0dd6b075fab29aacadc1fd80550577b3e30d1286/.contrib/.db/standard/17%20-%20NYI/Unsorted.lua#L620
    [2781] = { spell = 1261369, replacesKind = "Журнал", kind = "Журнал", replacesSource = { "" },
        unknownSourceNote = "В справочниках отмечен как ещё не выпущенный." },
    [2961] = { spell = 1286606, replacesKind = "Добыча", kind = "Добыча",
        replacesSource = { "Место проведения ритуалов: Разрушенный трон", "Ritual Site: Broken Throne" },
        source = "В Разрушенном троне помести {item:271999} на пустой череп и нажми на свечи в центре круга. Победи появившегося орла." },
    -- https://www.wowhead.com/npc=263617/void-touched-snapdragon
    -- The kelp roll is random. The mount is guaranteed only after the rare appears and is defeated.
    [2964] = { spell = 1287357, replacesKind = "Журнал", kind = "Добыча", finalRewardItem = 270041,
        replacesSource = { "Место проведения ритуалов: Высота Пронзающего Гребня", "Ritual Site: Daggerspine Point" },
        source = "На Высоте Пронзающего Гребня обыщи {object:649380}. Варан появляется не всегда. Если он появится, победи его, чтобы получить маунта." },
    [2965] = { spell = 1287359, replacesKind = "Журнал", kind = "Профессия",
        replacesSource = { "Места проведения ритуалов: сокровища и редкие трофеи", "Ritual Sites: Treasure and Rare Spoils" },
        source = "Сшей упряжь кожевничеством или закажи её. {item:272391} и {item:272392} добываются в финальных тайниках мест проведения ритуалов. Для поводка нужна известность 8." },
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
        source = "Подписка на 12 месяцев" },
    [3143] = { spell = 1314189, replacesKind = "Магазин", replacesSource = shopSource, kind = "Акция",
        source = "Подписка на 12 месяцев" },
    -- https://news.blizzard.com/en-gb/article/24315750/the-festive-feast-of-winter-veil-fun-has-begun
    -- https://www.wowhead.com/quest=7043/youre-a-mean-one (Alliance), quest 6983 (Horde).
    [3172] = { spell = 1321944, replacesKind = "Событие", kind = "Событие",
        replacesSource = { "Событие: Зимний Покров\nИсточник: Гринч", "World Event: Feast of Winter Veil\nDrop: Greench" },
        source = "Событие: Зимний Покров\nПредмет: Украденный подарок",
        englishSource = "World Event: Feast of Winter Veil\nItem: Stolen Present",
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
        source = adventureSources[1] .. "\nЗаверши 16 приключений кампании за столом своего ковенанта. Затем успешно выполни приключение, в наградах которого указан этот маунт.",
        englishSource = adventureSources[2] .. "\nComplete 16 campaign adventures at your covenant's command table. Then complete the adventure that lists this mount as a reward." }
end
