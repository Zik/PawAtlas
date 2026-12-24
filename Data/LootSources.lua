local _, atlas = ...

-- Bag indicator and optional next action. Only the attempt stage controls a pause.
atlas.heldItemNotes = {
    -- Geen sells the unique egg. Only opening its cracked form is a roll.
    -- https://warcraft.wiki.gg/wiki/Mysterious_Egg
    [39883] = { incubating = 39878 },
    [39878] = { item = 39878, name = "Таинственное яйцо", englishName = "Mysterious Egg" },
    -- These eggs can be carried together. The native tooltip shows the hatch timer.
    [268730] = {}, -- Nether-Warped Egg
    [184104] = { ready = { item = 184103, name = "Треснувшее зараженное чумой яйцо", englishName = "Cracked Blight-Touched Egg" } },
    [153190] = { ready = { item = 153191, name = "Треснувшее отмеченное Скверной яйцо", englishName = "Cracked Fel-Spotted Egg" } },
    [200879] = {}, -- Unique Zenet Egg, no separate attempt stage.
    -- Unique in bags, but another egg from a tribute can be mailed.
    -- https://www.wowhead.com/item=184159/necroray-egg#comments
    [184159] = { ready = atlas.lootItems[1438] },
    -- https://warcraft.wiki.gg/wiki/Primal_Egg
    [94295] = {
        ready = { item = 94296, name = "Треснутое древнее яйцо", englishName = "Cracked Primal Egg" },
        text = atlas.localizedField("CATALOG_TEXT_YOU_CAN_ONLY_CARRY_ONE_UNHATCHED_EGG"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_YOU_CAN_ONLY_CARRY_ONE_UNHATCHED_EGG"),
    },
    [157782] = {
        text = atlas.localizedField("CATALOG_TEXT_START_QUEST_50393_AND_TAKE_THE_EGG"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_START_QUEST_50393_AND_TAKE_THE_EGG"),
    },
    [174927] = {
        text = atlas.localizedField("CATALOG_TEXT_DURING_A_MOGU_ASSAULT_USE_THE_LASSO"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_DURING_A_MOGU_ASSAULT_USE_THE_LASSO"),
    },
    [174230] = {
        text = atlas.localizedField("CATALOG_TEXT_TRADE_THE_SCALE_TO_NPCID_160711_IN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_TRADE_THE_SCALE_TO_NPCID_160711_IN"),
    },
    [187283] = {
        text = atlas.localizedField("CATALOG_TEXT_START_THE_QUEST_FROM_THE_CRYSTAL_AND"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_START_THE_QUEST_FROM_THE_CRYSTAL_AND"),
    },
    [187181] = { ready = { item = 187182, name = "Проклевывающееся яйцо трупной мухи", englishName = "Hatching Corpsefly Egg" } },
    [187054] = {}, -- Lost Razorwing Eggs are returned to the nest, not incubated.
    [187281] = {
        text = atlas.localizedField("CATALOG_TEXT_START_QUEST_64528_AND_TAKE_THE_SADDLE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_START_QUEST_64528_AND_TAKE_THE_SADDLE"),
    },
    [187282] = {
        text = atlas.localizedField("CATALOG_TEXT_START_THE_QUEST_FROM_THE_CORE_AND"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_START_THE_QUEST_FROM_THE_CORE_AND"),
    },
    [226683] = {}, -- Malfunctioning Mechsuit, non-unique quest starter.
}

-- A barter reagent has a separate source from the mount sold by the vendor.
-- https://www.wowhead.com/ru/npc=157162 and ATT Battle for Azeroth Expansion Features.
atlas.vendorReagentSources = {
    [1313] = { spell = 315427, item = 174230, npc = 157162,
        boss = "Жэй Лунь", englishBoss = "Rei Lun",
        map = 1530, x = .219, y = .124,
        place = "Вечноцветущий дол", englishPlace = "Vale of Eternal Blossoms" },
}

-- Drops shared by multiple creatures, zones, or instances.
-- Battle for Azeroth zone drops: Rarity CE's BattleForAzeroth.lua.
-- Nesting Swarmite spawn: https://www.wowhead.com/npc=239581
local zoneCreatures = { text = atlas.localizedField("CATALOG_TEXT_CREATURES_IN_THE_ZONE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CREATURES_IN_THE_ZONE") }
atlas.zoneDropNotes = {
    -- https://warcraft.wiki.gg/wiki/Profession_mounts
    [46109] = { route = "fishing",
        text = atlas.localizedField("CATALOG_TEXT_FISH_IN_SCHOOLS_IN_NORTHREND_PANDARIA_OR"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_FISH_IN_SCHOOLS_IN_NORTHREND_PANDARIA_OR") },
    [152912] = { route = "fishing",
        text = atlas.localizedField("CATALOG_TEXT_FISH_IN_FEL_POOLS_ON_ZONE_905"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_FISH_IN_FEL_POOLS_ON_ZONE_905") },
    [163131] = { route = "fishing",
        text = atlas.localizedField("CATALOG_TEXT_FISH_IN_COASTAL_WATERS_AROUND_KUL_TIRAS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_FISH_IN_COASTAL_WATERS_AROUND_KUL_TIRAS") },
    -- https://warcraft.wiki.gg/wiki/Mail_Muncher
    [174653] = {
        text = atlas.localizedField("CATALOG_TEXT_OPEN_MAILBOXES_IN_THE_HORRIFIC_VISIONS_OF"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_OPEN_MAILBOXES_IN_THE_HORRIFIC_VISIONS_OF") },
    -- https://worldofwarcraft.blizzard.com/en-us/news/19913791/623-patch-preview
    [133543] = { route = "event", text = atlas.localizedField("CATALOG_TEXT_CAN_DROP_FROM_ANY_TIMEWALKING_DUNGEON_BOSS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CAN_DROP_FROM_ANY_TIMEWALKING_DUNGEON_BOSS") },
    [163576] = zoneCreatures,
    [163575] = zoneCreatures,
    [163574] = zoneCreatures,
    [163573] = zoneCreatures,
    -- https://www.method.gg/guides/mounts/nesting-swarmite-mount-guide
    [223265] = { text = atlas.localizedField("CATALOG_TEXT_SEARCH_THE_TRASH_PILES_IN_THE_REVISITED"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_SEARCH_THE_TRASH_PILES_IN_THE_REVISITED") },
}

-- Retail salvage vendors and prices: https://www.wowhead.com/npc=161091 and
-- https://www.wowhead.com/npc=161067. Their assortment rotates weekly.
-- The vendor uses the CurrencyTypes entry: https://www.wowhead.com/currency=1710
atlas.islandSalvage = {
    currency = 1710, currencyName = "Дублон мореплавателя", englishCurrencyName = "Seafarer's Dubloon",
    merchants = {
        { npc = 161091, name = "Капитан Ночной Вестник", englishName = "Captain Nightrunner",
          place = "Боралус", englishPlace = "Boralus", faction = "Alliance", map = 1161, x = 0.662, y = 0.322 },
        { npc = 161067, name = "Капитан Китт", englishName = "Captain Kitt",
          place = "Дазар'алор", englishPlace = "Dazar'alor", faction = "Horde", map = 1165, x = 0.444, y = 0.942 },
    },
    containers = {
        [173949] = { name = "Утиль из Оков Ужаса", englishName = "Dread Chain Salvage", amount = 175, rotating = true },
        [173950] = { name = "Утиль с острова Отчаяния", englishName = "Crestfall Salvage", amount = 175, rotating = true },
        [173988] = { name = "Утиль из Тихой Сени", englishName = "Havenswood Salvage", amount = 175, rotating = true },
        [173989] = { name = "Утиль из Йорундалля", englishName = "Jorundall Salvage", amount = 175, rotating = true },
        [173990] = { name = "Утиль с Раскаленного острова", englishName = "Molten Cay Salvage", amount = 120, rotating = true },
        [173991] = { name = "Утиль из Гниющей трясины", englishName = "Rotting Mire Salvage", amount = 175, rotating = true },
        [173992] = { name = "Утиль из Паучьей лощины", englishName = "Skittering Hollow Salvage", amount = 175, rotating = true },
        [173993] = { name = "Утиль из Цветущей Зимы", englishName = "Snowblossom Salvage", amount = 175, rotating = true },
        [173994] = { name = "Утиль из руин Ун'гол", englishName = "Un'gol Ruins Salvage", amount = 120, rotating = true },
        [173996] = { name = "Утиль из Зеленых дебрей", englishName = "Verdant Wilds Salvage", amount = 120, rotating = true },
        [173997] = { name = "Утиль с Шепчущего рифа", englishName = "Whispering Reef Salvage", amount = 120, rotating = true },
    },
    mounts = atlas.islandSalvageMounts,
}

-- Spawn and loot conditions for the NPC, independent of its possible coordinates.
-- https://www.wowhead.com/news/how-to-farm-for-the-beledars-spawn-mount-in-the-war-within-346104
-- Stromgarde control phases are listed on the exact NPC coordinates in Rarity CE's BattleForAzeroth.lua.
atlas.rareEncounterNotes = {
    -- https://warcraft.wiki.gg/wiki/Zandalari_Warbringer
    [69841] = {
        text = atlas.localizedField("CATALOG_TEXT_THESE_REINS_CAN_ONLY_DROP_FROM_A"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THESE_REINS_CAN_ONLY_DROP_FROM_A"),
    },
    [69769] = {
        text = atlas.localizedField("CATALOG_TEXT_THESE_REINS_CAN_ONLY_DROP_FROM_A_2"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THESE_REINS_CAN_ONLY_DROP_FROM_A_2"),
    },
    [69842] = {
        text = atlas.localizedField("CATALOG_TEXT_THESE_REINS_CAN_ONLY_DROP_FROM_A_3"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_THESE_REINS_CAN_ONLY_DROP_FROM_A_3"),
    },
    [142739] = {
        text = atlas.localizedField("CATALOG_TEXT_ALDRIN_SPAWNS_WHEN_THE_HORDE_CONTROLS_STROMGARDE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_ALDRIN_SPAWNS_WHEN_THE_HORDE_CONTROLS_STROMGARDE"),
        hint = atlas.localizedField("CATALOG_HINT_ARATHI_HIGHLANDS_PHASE_THE_HORDE_CONTROLS_STROMGARDE"), englishHint = atlas.localeText("enUS", "CATALOG_HINT_ARATHI_HIGHLANDS_PHASE_THE_HORDE_CONTROLS_STROMGARDE"),
    },
    [142741] = {
        text = atlas.localizedField("CATALOG_TEXT_HELGRIM_SPAWNS_WHEN_THE_ALLIANCE_CONTROLS_STROMGARDE"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_HELGRIM_SPAWNS_WHEN_THE_ALLIANCE_CONTROLS_STROMGARDE"),
        hint = atlas.localizedField("CATALOG_HINT_ARATHI_HIGHLANDS_PHASE_THE_ALLIANCE_CONTROLS_STROMGARDE"), englishHint = atlas.localeText("enUS", "CATALOG_HINT_ARATHI_HIGHLANDS_PHASE_THE_ALLIANCE_CONTROLS_STROMGARDE"),
    },
    -- https://warcraft.wiki.gg/wiki/Bonehoof_Tauralus
    [162586] = {
        text = atlas.localizedField("CATALOG_TEXT_NPCID_162151_MUST_BE_YOUR_ACTIVE_COMPANION"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_NPCID_162151_MUST_BE_YOUR_ACTIVE_COMPANION"),
    },
    -- https://warcraft.wiki.gg/wiki/Gieger
    [162741] = {
        text = atlas.localizedField("CATALOG_TEXT_CHANNEL_ANIMA_TO_THE_HOUSE_OF_CONSTRUCTS"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CHANNEL_ANIMA_TO_THE_HOUSE_OF_CONSTRUCTS"),
    },
    -- https://warcraft.wiki.gg/wiki/Harika_the_Horrid
    [165290] = {
        text = atlas.localizedField("CATALOG_TEXT_CHANNEL_ANIMA_TO_WANECRYPT_HILL_AND_HELP"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CHANNEL_ANIMA_TO_WANECRYPT_HILL_AND_HELP"),
    },
    -- https://warcraft.wiki.gg/wiki/Sabriel_the_Bonecleaver
    [168147] = {
        text = atlas.localizedField("CATALOG_TEXT_CHANNEL_ANIMA_TO_THE_THEATER_OF_PAIN"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CHANNEL_ANIMA_TO_THE_THEATER_OF_PAIN"),
    },
    -- https://www.wowhead.com/npc=168647/valfir-the-unrelenting
    [168647] = {
        text = atlas.localizedField("CATALOG_TEXT_CHANNEL_ANIMA_TO_TIRNA_SCITHE_PICK_UP"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_CHANNEL_ANIMA_TO_TIRNA_SCITHE_PICK_UP"),
    },
    [207802] = {
        text = atlas.localizedField("CATALOG_TEXT_WHEN_BELEDAR_DARKENS_THE_RARE_APPEARS_AT"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_WHEN_BELEDAR_DARKENS_THE_RARE_APPEARS_AT"),
    },
}

-- Retail crafting spell by output item. The spell's live schematic supplies
-- quantities and reagent choices (https://www.wowhead.com/spell=93328).
atlas.mountCraftRecipes = {
    [34060] = 44155, [34061] = 44157, [41508] = 60866, [44413] = 60867,
    [44554] = 60969, [44558] = 60971, [54797] = 75597, [65891] = 93328,
    [82453] = 120045, [83087] = 121841, [83088] = 121844, [83089] = 121843,
    [83090] = 121842, [87250] = 127138, [87251] = 127139, [95416] = 139192,
    [108883] = 171291, [115363] = 168850, [129962] = 194780, [137686] = 213916,
    [153594] = 265935, -- https://www.wowhead.com/spell=265935/create-xiwyllag-atv
    [161134] = 274621,
    [182078] = 338052, -- https://www.wowhead.com/spell=338052/bonesewn-fleshroc
    [221967] = 447373,
    [235712] = 1226650, -- https://www.wowhead.com/spell=1226650/void-crystal-panther
    [270058] = 1291046, -- https://www.wowhead.com/spell=1291046/rope-lynx-harness
}

-- Protoform Synthesis recipes by created itemID, verified against the Retail
-- spell records (e.g. https://www.wowhead.com/spell=365047).
-- Each slot starts with its required quantity, followed by its itemID.
atlas.protoformForgeMapID = 1970 -- Zereth Mortis, shared by all mount synthesis recipes.
-- Mount forge unlock: https://www.wowhead.com/quest=64829 and https://www.wowhead.com/quest=65427
atlas.protoformForgeQuest = {
    id = 64829, name = "В поисках Тали", englishName = "Finding Tahli",
    tooltip = atlas.localizedField("CATALOG_TOOLTIP_RESEARCH_CFF9FDDEBSOPRANIAN_UNDERSTANDING_R_THEN_ACCEPT_THE"), englishTooltip = atlas.localeText("enUS", "CATALOG_TOOLTIP_RESEARCH_CFF9FDDEBSOPRANIAN_UNDERSTANDING_R_THEN_ACCEPT_THE"),
}
atlas.protoformMountRecipes = {
    [187630] = { spell = 365064, slots = { {400, 188957}, {1, 189172}, {1, 189156} } },
    [187631] = { spell = 365065, slots = { {450, 188957}, {1, 189175}, {1, 189156} } },
    [187632] = { spell = 365068, slots = { {450, 188957}, {1, 189174}, {1, 189156} } },
    [187638] = { spell = 365045, slots = { {450, 188957}, {1, 189178}, {1, 187635} } },
    [187639] = { spell = 365040, slots = { {400, 188957}, {1, 189176}, {1, 187635} } },
    [187641] = { spell = 365042, slots = { {300, 188957}, {1, 189175}, {1, 187635} } },
    [187660] = { spell = 365046, slots = { {400, 188957}, {1, 189180}, {1, 189154} } },
    [187663] = { spell = 365047, slots = { {350, 188957}, {1, 189179}, {1, 189154} } },
    [187664] = { spell = 365049, slots = { {450, 188957}, {1, 189173}, {1, 189154} } },
    [187665] = { spell = 365048, slots = { {500, 188957}, {1, 189176}, {1, 189154} } },
    [187666] = { spell = 365050, slots = { {400, 188957}, {1, 189180}, {1, 189150} } },
    [187667] = { spell = 365051, slots = { {350, 188957}, {1, 189175}, {1, 189150} } },
    [187668] = { spell = 365052, slots = { {450, 188957}, {1, 189173}, {1, 189150} } },
    [187669] = { spell = 365072, slots = { {500, 188957}, {1, 189172}, {1, 189145} } },
    [187670] = { spell = 365073, slots = { {400, 188957}, {1, 189179}, {1, 189145} } },
    [187671] = { spell = 365074, slots = { {300, 188957}, {1, 189178}, {1, 189145} } },
    [187672] = { spell = 365076, slots = { {350, 188957}, {1, 189177}, {1, 189145} } },
    [187677] = { spell = 365055, slots = { {400, 188957}, {1, 189171}, {1, 189152} } },
    [187678] = { spell = 365056, slots = { {450, 188957}, {1, 189177}, {1, 189152} } },
    [187679] = { spell = 365057, slots = { {500, 188957}, {1, 189176}, {1, 189152} } },
    [187683] = { spell = 365058, slots = { {400, 188957}, {1, 189171}, {1, 187633} } },
    [188809] = { spell = 365062, slots = { {350, 188957}, {1, 189178}, {1, 187633} } },
    [188810] = { spell = 365063, slots = { {350, 188957}, {1, 189174}, {1, 187633} } },
    [190580] = { spell = 367704, slots = { {500, 188957}, {1, 189172}, {1, 190388} } },
}

-- Retail item names and icon paths available before item data loads.
atlas.protoformReagentNames = {
    [187633] = { name = "Матрица буфонида", englishName = "Bufonid Lattice", icon = "inv_misc_celestial-map" },
    [187635] = { name = "Матрица сервида", englishName = "Cervid Lattice", icon = "inv_misc_celestial-map" },
    [188957] = { name = "Частица творения", englishName = "Genesis Mote", icon = "inv_progenitor_protoformsynthesis" },
    [189145] = { name = "Матрица хелицида", englishName = "Helicid Lattice", icon = "inv_misc_celestial-map" },
    [189150] = { name = "Матрица рапторы", englishName = "Raptora Lattice", icon = "inv_misc_celestial-map" },
    [189152] = { name = "Матрица тарахнида", englishName = "Tarachnid Lattice", icon = "inv_misc_celestial-map" },
    [189154] = { name = "Матрица веспоидов", englishName = "Vespoid Lattice", icon = "inv_misc_celestial-map" },
    [189156] = { name = "Матрица вомбаты", englishName = "Vombata Lattice", icon = "inv_misc_celestial-map" },
    [189171] = { name = "Шар чистой изобретательности", englishName = "Bauble of Pure Innovation", icon = "inv_7_0raid_trinket_07a" },
    [189172] = { name = "Кристаллизованное эхо первой песни", englishName = "Crystallized Echo of the First Song", icon = "inv_misc_qirajicrystal_01" },
    [189173] = { name = "Вечная жемчужина гнева", englishName = "Eternal Ragepearl", icon = "inv_misc_enchantedpearld" },
    [189174] = { name = "Линза настойчивого упорства", englishName = "Lens of Focused Intention", icon = "inv_jewelcrafting_815_focusinglens" },
    [189175] = { name = "Узда из металла Утробы", englishName = "Mawforged Bridle", icon = "inv_neck_mawraid_02_blue" },
    [189176] = { name = "Корона проторазума", englishName = "Protoform Sentience Crown", icon = "inv_helm_crown_c_02" },
    [189177] = { name = "Ключ откровения", englishName = "Revelation Key", icon = "inv_blacksmithing_skeletonkey" },
    [189178] = { name = "Инструменты для непостижимых исследований", englishName = "Tools of Incomprehensible Experimentation",
        icon = "trade_archaeology_hairpinsilvermalachite" },
    [189179] = { name = "Чистый бронзовый слиток", englishName = "Unalloyed Bronze Ingot", icon = "inv_ingot_bronze" },
    [189180] = { name = "Бесконечный зов ветра", englishName = "Wind's Infinite Call", icon = "inv_tradeskillitem_sorcererswind" },
    [190388] = { name = "Матрица люпина", englishName = "Lupine Lattice", icon = "inv_misc_celestial-map" },
}
for itemID, recipe in pairs(atlas.protoformMountRecipes) do
    atlas.mountCraftRecipes[itemID] = recipe.spell
end

-- Required materials from the Retail spell tooltips referenced by mountCraftRecipes.
-- https://www.wowhead.com/spell=139192; spell records list tools separately.
atlas.mountCraftFallbackSlots = {
    [34060] = { {2, 23782}, {20, 23781}, {20, 23783}, {8, 11291} },
    [34061] = { {4, 23784}, {8, 23786}, {8, 23787}, {1, 34249} },
    [41508] = { {12, 37663}, {40, 39681}, {2, 44128}, {1, 44499}, {8, 44501}, {1, 44500} },
    [44413] = { {12, 37663}, {40, 39681}, {2, 44128}, {1, 44499}, {8, 44501}, {1, 44500} },
    [44554] = { {6, 41511}, {4, 42253}, {4, 2605}, {5, 8343} },
    [44558] = { {12, 41511}, {4, 36930}, {4, 2604}, {2, 4341}, {4, 42253} },
    [54797] = { {1, 41594}, {1, 41595}, {1, 41593}, {4, 43102} },
    [65891] = { {1, 65892}, {8, 65893}, {12, 58480}, {8, 58087}, {8, 58088}, {8, 56850} },
    [82453] = { {1, 83089}, {1, 83088}, {1, 83087}, {1, 83090} },
    [83087] = { {1, 83092}, {20, 76131}, {4, 72104}, {2, 76734} },
    [83088] = { {1, 83092}, {20, 76139}, {4, 72104}, {2, 76734} },
    [83089] = { {1, 83092}, {20, 76142}, {4, 72104}, {2, 76734} },
    [83090] = { {1, 83092}, {20, 76138}, {4, 72104}, {2, 76734} },
    [87250] = { {12, 72104}, {200, 72093}, {3, 83092}, {12, 77468}, {12, 76061}, {20, 77467} },
    [87251] = { {12, 72104}, {12, 72095}, {12, 76061}, {20, 77467}, {3, 83092} },
    [95416] = { {30, 94113}, {30, 72104} },
    [108883] = { {100, 110611}, {20, 113264} },
    [115363] = { {100, 111556}, {20, 113264} },
    [129962] = { {50, 124113}, {25, 124124}, {10, 124116} },
    [137686] = { {100, 124461}, {50, 124124}, {10, 124444}, {10, 124116} },
    [153594] = { {1, 158886}, {1, 158887} },
    [161134] = { {50, 152513}, {100, 152579}, {20, 152668}, {20, 161136}, {20, 161137}, {20, 161132}, {1, 161131}, {1, 161129} },
    [182078] = { {50, 178061}, {5, 183744} },
    [221967] = { {1000, 227769}, {200, 227770}, {80, 227771}, {50, 227772}, {20, 227773}, {1, 227774} },
    [235712] = { {1, 238924}, {1, 239105}, {20, 239106}, {4, 239107} },
    [270058] = { {1, 272392}, {40, 236950}, {1, 244634}, {2, 244636} },
}

-- The stitching table charges Reservoir Anima in addition to the item slots.
-- https://www.wowhead.com/guide/necrolord-covenant-abominable-stitching
atlas.mountCraftAnima = { [182078] = 3500 }

atlas.craftReagentInfo = {
    [2604] = { name = "Красная краска", englishName = "Red Dye", icon = "inv_potion_11" },
    [2605] = { name = "Зеленая краска", englishName = "Green Dye", icon = "inv_potion_12" },
    [4341] = { name = "Желтая краска", englishName = "Yellow Dye", icon = "inv_potion_12" },
    [8343] = { name = "Толстая шелковая нить", englishName = "Heavy Silken Thread", icon = "inv_fabric_silk_02" },
    [11291] = { name = "Звездная древесина", englishName = "Star Wood", icon = "inv_tradeskillitem_03" },
    [23781] = { name = "Взрывчатое вещество стихий", englishName = "Elemental Blasting Powder", icon = "inv_misc_ammo_gunpowder_07" },
    [23782] = { name = "Обшивка из оскверненного железа", englishName = "Fel Iron Casing", icon = "inv_gizmo_felironcasing" },
    [23783] = { name = "Горсть винтов из оскверненного железа", englishName = "Handful of Fel Iron Bolts", icon = "inv_gizmo_felironbolts" },
    [23784] = { name = "Адамантитовая рамка", englishName = "Adamantite Frame", icon = "inv_gizmo_adamantiteframe" },
    [23786] = { name = "Кориевое силовое ядро", englishName = "Khorium Power Core", icon = "inv_gizmo_khoriumpowercore" },
    [23787] = { name = "Стабилизатор из оскверненной стали", englishName = "Felsteel Stabilizer", icon = "inv_gizmo_felstabilizer" },
    [34249] = { name = "Кукла-танцовщица", englishName = "Hula Girl Doll", icon = "inv_misc_toy_07" },
    [36930] = { name = "Императорский топаз", englishName = "Monarch Topaz", icon = "inv_jewelcrafting_gem_02" },
    [37663] = { name = "Слиток титановой стали", englishName = "Titansteel Bar", icon = "inv_ingot_titansteel_blue" },
    [39681] = { name = "Пригоршня кобальтовых болтов", englishName = "Handful of Cobalt Bolts", icon = "inv_misc_enggizmos_29" },
    [41511] = { name = "Рулон прочной ледяной ткани", englishName = "Bolt of Imbued Frostweave", icon = "inv_fabric_frostweave_imbuedbolt" },
    [41593] = { name = "Иссиня-черная ткань", englishName = "Ebonweave", icon = "inv_fabric_ebonweave" },
    [41594] = { name = "Лунный тюль", englishName = "Moonshroud", icon = "inv_fabric_moonshroud" },
    [41595] = { name = "Колдовская ткань", englishName = "Spellweave", icon = "inv_fabric_spellweave" },
    [42253] = { name = "Паутина паука-ледопряда", englishName = "Iceweb Spider Silk", icon = "inv_misc_web_01" },
    [43102] = { name = "Ледяной шар", englishName = "Frozen Orb", icon = "spell_frost_frozencore" },
    [44128] = { name = "Арктический мех", englishName = "Arctic Fur", icon = "inv_misc_pelt_14" },
    [44499] = { name = "Трофейные части железного голема", englishName = "Salvaged Iron Golem Parts", icon = "inv_misc_enggizmos_19" },
    [44500] = { name = "Покрытая элементиумом выхлопная труба", englishName = "Elementium-Plated Exhaust Pipe", icon = "inv_gizmo_pipe_02" },
    [44501] = { name = "Гоблинский поршень", englishName = "Goblin-Machined Piston", icon = "inv_rod_platinum" },
    [56850] = { name = "Масло окаменения", englishName = "Deepstone Oil", icon = "inv_potionf_1" },
    [58087] = { name = "Настой ветров", englishName = "Flask of the Winds", icon = "inv_potione_2" },
    [58088] = { name = "Настой силы титанов", englishName = "Flask of Titanic Strength", icon = "inv_potione_6" },
    [58480] = { name = "Истинное золото", englishName = "Truegold", icon = "inv_misc_truegold" },
    [65892] = { name = "Отделанная пирием кристаллиновая колба", englishName = "Pyrium-Laced Crystalline Vial", icon = "inv_alchemy_enchantedvial" },
    [65893] = { name = "Пески времени", englishName = "Sands of Time", icon = "inv_misc_dust_06" },
    [72093] = { name = "Кипарит", englishName = "Kyparite", icon = "inv_ore_manticyte" },
    [72095] = { name = "Слиток триллия", englishName = "Trillium Bar", icon = "inv_ingot_trillium" },
    [72104] = { name = "Живая сталь", englishName = "Living Steel", icon = "inv_ingot_livingsteel" },
    [76061] = { name = "Дух гармонии", englishName = "Spirit of Harmony", icon = "inv_elemental_spiritofharmony_2" },
    [76131] = { name = "Первозданный рубин", englishName = "Primordial Ruby", icon = "inv_misc_gem_x4_rare_uncut_red" },
    [76138] = { name = "Сердце реки", englishName = "River's Heart", icon = "inv_misc_gem_x4_rare_uncut_blue" },
    [76139] = { name = "Самородный нефрит", englishName = "Wild Jade", icon = "inv_misc_gem_x4_rare_uncut_green" },
    [76142] = { name = "Солнцесвет", englishName = "Sun's Radiance", icon = "inv_misc_gem_x4_rare_uncut_yellow" },
    [76734] = { name = "Змеиный глаз", englishName = "Serpent's Eye", icon = "creatureportrait_sc_eyeofacherus_02" },
    [77467] = { name = "Болты из призрачного железа", englishName = "Ghost Iron Bolts", icon = "inv_misc_enggizmos_40" },
    [77468] = { name = "Порох с повышенной взрывоопасностью", englishName = "High-Explosive Gunpowder", icon = "inv_misc_enggizmos_41" },
    [83087] = { name = "Рубиновая пантера", englishName = "Ruby Panther", icon = "ability_mount_onyxpanther_red" },
    [83088] = { name = "Нефритовая пантера", englishName = "Jade Panther", icon = "ability_mount_onyxpanther_green" },
    [83089] = { name = "Пантера из солнечного камня", englishName = "Sunstone Panther", icon = "ability_mount_onyxpanther_yellow" },
    [83090] = { name = "Сапфировая пантера", englishName = "Sapphire Panther", icon = "ability_mount_onyxpanther_blue" },
    [83092] = { name = "Таинственная сфера", englishName = "Orb of Mystery", icon = "inv_misc_enchantedpearla" },
    [94113] = { name = "Необычный источник энергии Цзарда", englishName = "Jard's Peculiar Energy Source", icon = "inv_battery_01" },
    [110611] = { name = "Блестящая кожа", englishName = "Burnished Leather", icon = "inv_misc_startannedleather" },
    [111556] = { name = "Отрез волшебной ткани", englishName = "Hexweave Cloth", icon = "inv_tailoring_hexweavethread" },
    [113264] = { name = "Волшебный воздух", englishName = "Sorcerous Air", icon = "inv_tradeskillitem_sorcererswind_tong" },
    [124113] = { name = "Твердокаменная кожа", englishName = "Stonehide Leather", icon = "inv_misc_leatherstonehide" },
    [124116] = { name = "Пропитанная Скверной шкура", englishName = "Felhide", icon = "inv_misc_leatherfelhide" },
    [124124] = { name = "Кровь Саргераса", englishName = "Blood of Sargeras", icon = "inv_blood-of-sargeras" },
    [124444] = { name = "Инфернальная сера", englishName = "Infernal Brimstone", icon = "inv_infernalbrimstone" },
    [124461] = { name = "Слиток демонической стали", englishName = "Demonsteel Bar", icon = "inv_blacksmithing_70_demonsteelbar" },
    [152513] = { name = "Платиновая руда", englishName = "Platinum Ore", icon = "inv_ore_platinum" },
    [152579] = { name = "Руда штормового серебра", englishName = "Storm Silver Ore", icon = "inv_ore_stormsilver" },
    [152668] = { name = "Дистиллиум", englishName = "Expulsom", icon = "inv_expulsom" },
    [158886] = { name = "Двигатель с турбонаддувом", englishName = "Super-Charged Engine", icon = "inv_eng_superchargedengine" },
    [158887] = { name = "Усиленная монелитовая рама", englishName = "Monelite Reinforced Chassis", icon = "inv_blacksmithing_chassis" },
    [161129] = { name = "Устройство управления \"Шефовозкой-1\"", englishName = "Mecha-Mogul Mk1 Remote Activation Device", icon = "inv_gizmo_goblingtonkcontroller" },
    [161131] = { name = "Едва стабильный азеритовый реактор", englishName = "Barely Stable Azerite Reactor", icon = "inv_gizmo_khoriumpowercore" },
    [161132] = { name = "Прочный стабилизатор", englishName = "Crush Resistant Stabilizer", icon = "inv_rod_platinum" },
    [161136] = { name = "Закаленная в азерите броневая пластина", englishName = "Azerite Forged Protection Plating", icon = "inv_gizmo_mithrilcasing_02" },
    [161137] = { name = "Сгоревший электрический сервопривод", englishName = "Blast-Fired Electric Servomotor", icon = "inv_misc_enggizmos_30" },
    [178061] = { name = "Податливая плоть", englishName = "Malleable Flesh", icon = "inv_skinning_80_tempesthide" },
    [183744] = { name = "Качественные части", englishName = "Superior Parts", icon = "tradeskill_abominationstitching_bodyparts" },
    [227769] = { name = "Изобилие болтов", englishName = "Bountiful Bolts", icon = "spell_mekkatorque_bot_yellowbolt" },
    [227770] = { name = "Набор вертушек", englishName = "Assorted Whirligigs", icon = "inv_eng_superchargedengine" },
    [227771] = { name = "Жидкость для фар", englishName = "Blinker Fluid", icon = "inv_10_alchemy_engineersgrease_color2" },
    [227772] = { name = "Катастрофический конвертор", englishName = "Cataclysmic Converter", icon = "inv_10_engineering2_pvpflaregun_color1" },
    [227773] = { name = "Противоударная броня", englishName = "Pummel-Proof Plating", icon = "inv_10_engineering_manufacturedparts_reavesbattery_frost" },
    [227774] = { name = "Разрешение на разборки", englishName = "Pummel Permit", icon = "inv_misc_ticket_tarot_madness" },
    [236950] = { name = "Частица изначальной энергии", englishName = "Mote of Primal Energy", icon = "inv_12_profession_thematicfoozles_moteofprimalenergy_darkorange" },
    [238924] = { name = "Скованная Бездной таинственная сфера", englishName = "Void-Bound Orb of Mystery", icon = "inv_misc_gem_pearl_07" },
    [239105] = { name = "Необычные самоцветы", englishName = "Unusual Gems", icon = "inv_misc_gem_crystal_03" },
    [239106] = { name = "Насыщенный Тьмой оникс", englishName = "Shadow-Infused Onyx", icon = "inv_misc_gem_x4_uncommon_cut_purple" },
    [239107] = { name = "Насыщенный черной кровью слиток", englishName = "Black Blood Infused Bar", icon = "inv_blacksmithing_70_demonsteelbar" },
    [244634] = { name = "Насыщенная чешуйчатая шкура", englishName = "Infused Scalewoven Hide", icon = "inv_12_profession_leatherworking_combo_hide_magical_lightbloom" },
    [244636] = { name = "Луносветская окантовка доспеха", englishName = "Sin'dorei Armor Banding", icon = "inv_12_profession_leatherworking_armor_banding_red" },
    [272392] = { name = "Рваный поводок рыси", englishName = "Broken Lynx Leash", icon = "inv_leatherworking_70_petleash" },
}

-- Guaranteed final rewards, separate from the drop chance of a prerequisite.
-- `rate` uses the same denominator convention as lootItems (1 = 100%). It is
-- conditional, never an inferred current eligibility flag or a cumulative chance.
-- `item` is the mount reward; `reagent` is a prerequisite, not the reward itself.
-- Consumers must keep lootItems intact: its rate can describe a starter item,
-- container or reagent and must not be replaced with this final-reward rate.
atlas.guaranteedRewards = {
    -- Reviewed collection/egg rewards; quantities are prerequisites, not odds.
    -- https://news.blizzard.com/en-us/article/23988136/unite-and-face-the-onslaught-of-the-dreamsurge
    -- https://www.wowdb.com/items/209419-charred-elemental-remains
    -- https://ptr.wowdb.com/spells/422739-combine-elemental-remains
    [1645] = {
        rate = 1, item = 192807, method = "collection",
        reagent = { item = 209419, required = 20 },
        condition = atlas.localizedField("CATALOG_CONDITION_LOOT_THE_REMAINS_FROM_FLAME_LIEUTENANTS_IN"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_LOOT_THE_REMAINS_FROM_FLAME_LIEUTENANTS_IN"),
    },
    -- https://github.com/zarillion/handynotes-plugins/blob/17bebd289705e3580880d10327416976659d0ef2/plugins/11_TheWarWithin/zones/karesh.lua
    [2602] = {
        rate = 1, item = 246159, method = "collection",
        reagent = { item = 246240, required = 20 },
        condition = atlas.L("SOURCE_PODS_WEEKLY"),
    },
    -- https://github.com/kemayo/wow-handynotes-midnight/blob/8e3f20ab4d66cf27726242582bcd1860a5f578dc/zones/Harandar.lua
    [2713] = {
        rate = 1, item = 252017, method = "collection",
        reagent = { item = 260531, required = 150 },
        condition = atlas.L("SOURCE_RESIN_FRAGMENTS"),
    },
    -- https://github.com/kemayo/wow-handynotes-midnight/blob/8e3f20ab4d66cf27726242582bcd1860a5f578dc/zones/Zulaman.lua
    [2786] = {
        rate = 1, item = 257444, method = "collection",
        reagent = { item = 259361, required = 1000 },
        condition = atlas.L("SOURCE_VILE_ESSENCE"),
    },
    -- https://www.wowhead.com/news/zenet-hatchling-twelve-days-of-mounts-day-3-336902
    [1672] = {
        rate = 1, item = 198825, method = "egg",
        reagent = { item = 200879, required = 1 },
        condition = atlas.L("SOURCE_EGG_HATCH"),
    },
    -- https://www.wowhead.com/item=268730/nether-warped-egg
    -- https://www.wowhead.com/guide/midnight/professions/fishing-overview-trainer-locations-pools-tools
    [16] = {
        rate = 1, item = 260916, method = "egg",
        reagent = { item = 268730, required = 1 },
        condition = atlas.localizedField("CATALOG_CONDITION_FISH_UP_THE_EGG_IN_VOIDSTORM_OR"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_FISH_UP_THE_EGG_IN_VOIDSTORM_OR"),
    },
    -- https://worldofwarcraft.blizzard.com/en-us/news/23612219
    -- https://www.wowhead.com/item=184103/cracked-blight-touched-egg
    [1407] = {
        rate = 1, item = 181818, method = "egg",
        reagent = { item = 184104, required = 1 },
        condition = atlas.localizedField("CATALOG_CONDITION_LOOT_THE_EGG_FROM_FLAYEDWINGS_IN_MALDRAXXUS"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_LOOT_THE_EGG_FROM_FLAYEDWINGS_IN_MALDRAXXUS"),
    },
    -- https://worldofwarcraft.blizzard.com/en-us/news/23722476
    -- https://www.wowhead.com/item=187182/hatching-corpsefly-egg
    [1449] = {
        rate = 1, item = 186489, method = "egg",
        reagent = { item = 187181, required = 1 },
        condition = atlas.localizedField("CATALOG_CONDITION_AS_A_COVENANT_4_NECROLORD_LOOT_THE"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_AS_A_COVENANT_4_NECROLORD_LOOT_THE"),
    },
    -- Blizzard news24272110: one snack per week per account, combine four.
    [2950] = {
        rate = 1, item = 269240, method = "collection",
        reagent = { item = 269245, required = 4 },
        condition = atlas.L("SOURCE_SPORESNACKS"),
    },
    -- The shard grind unlocks a guaranteed interaction, not a roll on the mount.
    -- https://www.wowhead.com/news/how-to-obtain-the-echo-of-alnsharan-mount-in-midnight-380704
    [2749] = {
        rate = 1, item = 256424, personal = true, method = "collection",
        reagent = { item = 255826, required = 500 },
        condition = atlas.L("SOURCE_ALNSHARAN"),
    },
    -- Alunira: only the player who breaks the shield receives the guaranteed mount.
    -- Rarity COLLECTION chance=10 is the number of shards, not a drop denominator.
    -- https://www.wowhead.com/news/how-to-obtain-the-alunira-mount-in-the-war-within-alani-like-grind-346159
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/default/DB/Mounts/TheWarWithin.lua
    [2176] = {
        rate = 1, item = 223270, personal = true, method = "summon",
        reagent = { item = 224025, required = 10, useItem = 224026 },
        condition = atlas.L("SOURCE_ALUNIRA"),
    },
    -- Retail awards the item directly to the Sky Crystal user. Old Classic/group
    -- loot instructions do not apply to this route.
    -- https://www.wowhead.com/npc=64403/alani#comments
    [517] = {
        rate = 1, item = 90655, personal = true, method = "use", npc = 64403,
        reagent = { item = 86547, required = 10, useItem = 86546 },
        condition = atlas.L("SOURCE_ALANI"),
    },
    -- https://www.wowhead.com/item=174752/ivory-cloud-serpent
    [1311] = {
        rate = 1, item = 174752, personal = true, method = "use",
        reagent = { item = 174927, required = 1 },
        condition = atlas.localizedField("CATALOG_CONDITION_LOOT_THE_LASSO_FROM_MOGU_IN_THE"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_LOOT_THE_LASSO_FROM_MOGU_IN_THE"),
    },
    -- https://us.support.blizzard.com/en/article/278153 describes eligibility, without a numeric drop rate.
    -- https://www.warcraftmounts.com/mounts/sundancer.php documents the expected conditional reward.
    [1307] = {
        rate = 1, item = 180773, personal = true, method = "summon",
        condition = atlas.localizedField("CATALOG_CONDITION_PLAYERS_REPORT_A_100_CHANCE_IF_YOU"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_PLAYERS_REPORT_A_100_CHANCE_IF_YOU"),
    },
    -- Rarity labels the other players' 1/100 estimate "Blind guess"; it is not a
    -- verified nonSummonerRate. The guaranteed route is the summoner's own lure.
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/default/DB/Mounts/Shadowlands.lua
    -- https://warcraft-secrets.com/guides/deepstar-aurelid
    [1434] = {
        rate = 1, item = 187676, personal = true, method = "summon",
        reagent = { item = 187923, required = 1 },
        condition = atlas.L("SOURCE_HIRUKON"),
    },
    -- A rare starter unlocks the deterministic final quest reward.
    -- https://www.wowhead.com/news/how-to-get-the-loyal-gorger-mount-in-revendreth-319597
    [1391] = {
        rate = 1, item = 182589, personal = true, method = "quest",
        reagent = { item = 180583, required = 1, completionQuest = 61188 },
        condition = atlas.L("SOURCE_ENDMIRE_GORGER"),
        pickupNote = atlas.L("SOURCE_ITEM_DISAPPEARS"),
    },
    -- https://www.wowhead.com/quest=64529/intact-aquilon-core
    [1493] = {
        rate = 1, item = 186483, personal = true, method = "quest",
        reagent = { item = 187282, required = 1 },
        condition = atlas.L("SOURCE_AQUILON_CORE"),
    },
    -- Every COLLECTION entry in the imported catalog was reviewed individually.
    -- Amounts below are costs/turn-ins, never a probability of finding a reagent.
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/default/DB/Mounts/Shadowlands.lua
    [1507] = {
        rate = 1, item = 186646, personal = true, method = "collection",
        reagent = { item = 187153, required = 10 },
        condition = atlas.L("SOURCE_DARKMAUL"),
    },
    [1510] = {
        rate = 1, item = 186651, personal = true, method = "collection",
        reagent = { item = 187054, required = 10 },
        condition = atlas.L("SOURCE_RAZORWING_EGGS"),
    },
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/default/DB/Mounts/Dragonflight.lua
    -- https://www.wowhead.com/item=204352/leftover-elemental-slime
    [1627] = {
        rate = 1, item = 192785, personal = true, method = "collection",
        reagent = { item = 204352, required = 50 },
        condition = atlas.L("SOURCE_FROSTSTONE_SLIME"),
    },
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/default/DB/Mounts/MistsOfPandaria.lua
    [537] = {
        rate = 1, item = 94290, personal = true, method = "quest",
        reagent = { item = 94288, required = 9999, hideLootMessage = true },
        condition = atlas.L("SOURCE_DINOSAUR_BONES"),
    },
    -- Vendor rewards also require reputation, not merely the listed currency.
    -- https://www.icy-veins.com/wow/garrison-fishing-shack-guide
    [488] = {
        rate = 1, item = 87791, personal = true, method = "vendor",
        reagent = { item = 117397, required = 100 },
        condition = atlas.L("SOURCE_NAT_PAGLE"),
    },
    -- Costs and reputations are also supplied by Blizzard's mount journal.
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/default/DB/Mounts/WarlordsOfDraenor.lua
    [624] = {
        rate = 1, item = 116671, personal = true, method = "vendor",
        reagent = { item = 124099, required = 1000 },
        condition = atlas.L("SOURCE_SABERSTALKERS_HONORED"),
    },
    [765] = {
        rate = 1, item = 128481, personal = true, method = "vendor",
        reagent = { item = 124099, required = 5000 },
        condition = atlas.L("SOURCE_SABERSTALKERS_EXALTED"),
    },
    -- The figurine's chance to lead to Dormus is separate from his mount reward.
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/default/DB/Mounts/Cataclysm.lua
    [400] = {
        rate = 1, item = 63046, personal = true, method = "encounter",
        condition = atlas.L("SOURCE_CAMEL_FIGURINE"),
    },
    -- Ritual-site puzzles; the imported chance=1 is the final boss reward.
    -- https://www.icy-veins.com/wow/midnight-mounts-patch1205
    [2779] = {
        rate = 1, item = 257225, personal = true, method = "encounter",
        condition = atlas.L("SOURCE_BROKEN_THRONE_TIER"),
    },
    [2961] = {
        rate = 1, item = 269828, personal = true, method = "encounter",
        condition = atlas.L("SOURCE_BROKEN_THRONE_OFFERING"),
    },
}

-- Keep deterministic collection ingredients visible without assigning drop rates.
atlas.lootItems[517] = { item = 86547, basis = "ingredient", required = 10, name = "Осколок небес", englishName = "Skyshard" }
atlas.lootItems[1645] = { item = 209419, basis = "ingredient", required = atlas.guaranteedRewards[1645].reagent.required,
    name = "Обугленные останки элементалей", englishName = "Charred Elemental Remains" }
local magmammothReagent = atlas.lootItems[1645]
atlas.attemptStages[1645] = {
    item = { key = "item:209419", item = magmammothReagent.item, method = "COLLECTION", required = magmammothReagent.required,
        name = magmammothReagent.name, englishName = magmammothReagent.englishName },
}
atlas.lootItems[1672] = { item = 200879, basis = "egg", name = "Яйцо Зенет", englishName = "Zenet Egg" }
for _, id in ipairs({ 16, 1407, 1449 }) do
    local stages = atlas.attemptStages[id]
    local starter = stages and stages.item
    if starter and starter.item == atlas.guaranteedRewards[id].reagent.item then
        atlas.lootItems[id] = { item = starter.item, basis = "egg", name = starter.name, englishName = starter.englishName }
    end
end

function atlas.lootFrequency(mount)
    local accountSource = atlas.accountLootSources and atlas.accountLootSources[mount.id]
    if accountSource then return accountSource.frequency end
    local worldBoss = atlas.worldBossLocks and atlas.worldBossLocks[mount.id]
    if worldBoss then return worldBoss.frequency end
    local explicit = atlas.lootFrequencies[mount.id]
    if explicit then return explicit end
    if (mount.isRaid or mount.kind == "Рейд") and (mount.kind == "Рейд" or mount.kind == "Добыча") then
        return "weekly"
    end
end

-- WorldBossLockout IDs are neither NPC IDs nor journal encounter IDs.
-- Client WorldBossLockout.db2; Rarity CE loot quests; SavedInstances WorldBoss.lua.
-- https://wago.tools/db2/WorldBossLockout/csv?build=12.1.5.70688&locale=enUS
-- https://github.com/SavedInstances/SavedInstances/blob/master/SavedInstances/Modules/WorldBoss.lua
atlas.worldBossLocks = {
    [473] = { id = 1, quest = 32099, frequency = "weekly" }, -- Sha of Anger
    [515] = { id = 2, quest = 32098, frequency = "weekly" }, -- Galleon
    [542] = { id = 3, quest = 32518, frequency = "weekly" }, -- Nalak
    [533] = { id = 4, quest = 32519, frequency = "weekly" }, -- Oondasta
    [634] = { id = 9, quest = 37464, frequency = "weekly" }, -- Rukhmar
    [1250] = { quest = 53000, worldQuest = 52196, frequency = "weekly" }, -- Dunegorger Kraulok (no worldBossID)
}

-- Native encounter-loot events confirm receipt; character raid saves do not
-- establish an account-wide item lock. No unverified hidden quest is used.
atlas.accountLootSources = { [2950] = { item = 269245, frequency = "weekly" } }
atlas.lootItems[2950] = { item = 269245, basis = "ingredient", required = 4,
    name = "Вкусное споровое угощение", englishName = "Delicious Sporesnack" }

-- Loot eligibility of the listed source, not its respawn timer or current availability.
-- Daily/weekly limits are per character. Missing IDs have no verified classification.
-- Do not infer a reset from an expansion, the rare flag, or a daily summoning quest.
atlas.lootFrequencies = {
    [3172] = "daily", -- The daily pays out a Stolen Present per character.
    -- Each eligible AQ trash corpse is a loot roll, not one roll per raid week.
    -- https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/bc8f0dba08f0012e0c38ede4f5810b9d0be225fb/DB/Mounts/Classic.lua
    -- https://www.wowhead.com/item=21218/blue-qiraji-resonating-crystal
    [117] = "repeatable", [118] = "repeatable", [119] = "repeatable", [120] = "repeatable",
    -- Original Karazhan / Tempest Keep raids and Heroic Sethekk Halls.
    -- https://warcraft.wiki.gg/wiki/Instance_lock
    -- https://trueendgame.com/raven-lord/
    [168] = "weekly", -- Fiery Warhorse
    [183] = "weekly", -- Ashes of Al'ar
    [185] = "daily", -- Raven Lord

    -- Huolon and the three Zandalari Warbringers have no loot lockout.
    -- https://www.wowhead.com/guide/rare-mounts-in-wow
    [561] = "repeatable", -- Thundering Onyx Cloud Serpent
    [534] = "repeatable", -- Amber Primordial Direhorn
    [535] = "repeatable", -- Slate Primordial Direhorn
    [536] = "repeatable", -- Jade Primordial Direhorn

    -- Nok-Karosh can award the mount more than once per day.
    -- https://www.wowhead.com/item=116794/garn-nighthowl#comments
    [657] = "repeatable", -- Garn Nighthowl

    -- https://www.wowhead.com/achievement=11066/underbelly-tycoon
    [804] = "repeatable", -- Ratstallion: cumulative Sightless Eyes

    -- Tanaan rares: each rare has its own daily chance at a Rattling Iron Cage.
    -- https://www.wowhead.com/guide/rare-mounts-in-wow
    [611] = "daily", -- Tundra Icehoof
    [622] = "daily", -- Armored Razorback
    [643] = "daily", -- Warsong Direfang

    -- Argus rares, including the three Fel-Spotted Egg sources, are daily.
    -- The egg incubation time does not change the source's loot reset.
    -- https://www.wowhead.com/guide/rare-mounts-in-wow
    [906] = "daily", -- Darkspore Mana Ray
    [955] = "daily", -- Vile Fiend
    [970] = "daily", -- Maddened Chaosrunner
    [973] = "daily", -- Lambent Mana Ray
    [974] = "daily", -- Vibrant Mana Ray
    [975] = "daily", -- Felglow Mana Ray
    [976] = "daily", -- Scintillating Mana Ray
    [979] = "daily", -- Crimson Slavermaw
    [980] = "daily", -- Acid Belcher
    [981] = "daily", -- Biletooth Gnasher

    -- Arathi and Darkshore reset with faction control, not daily or weekly.
    -- https://www.method.gg/things-to-do-before-shadowlands
    [1173] = "warfront", -- Broken Highland Mustang
    [1174] = "warfront", -- Highland Mustang
    [1180] = "warfront", -- Swift Albino Raptor
    [1182] = "warfront", -- Lil' Donkey
    [1183] = "warfront", -- Skullripper
    [1185] = "warfront", -- Witherbark Direwing
    [1199] = "warfront", -- Blackpaw
    [1200] = "warfront", -- Ashenvale Chimaera
    [1203] = "warfront", -- Umber Nightsaber
    [1205] = "warfront", -- Kaldorei Nightsaber

    -- Mechagon, Soundless, and N'Zoth assault rares have daily loot lockouts.
    -- https://www.method.gg/things-to-do-before-shadowlands
    [1229] = "daily", -- Rusty Mechanocrawler
    [1248] = "daily", -- Junkheap Drifter
    [1257] = "daily", -- Silent Glider
    [1297] = "daily", -- Clutch of Ha-Li
    [1314] = "daily", -- Drake of the Four Winds
    [1317] = "daily", -- Waste Marauder
    [1319] = "daily", -- Malevolent Drone
    [1327] = "daily", -- Ren's Stalwart Hound
    [1328] = "daily", -- Xinlao

    -- Shadowlands rares: explicit source checks, not an expansion-wide default.
    -- https://www.wowhead.com/item=182084/gorespine#comments
    -- https://www.wowhead.com/item=181815/armored-bonehoof-tauralus#comments
    -- https://www.wowhead.com/item=182075/bonehoof-tauralus#comments
    -- https://trueendgame.com/hulking-deathroc/
    -- https://trueendgame.com/battle-bound-warhound/
    -- https://playerassist.com/world-of-warcraft-shadowlands-10-rare-mounts-that-can-be-farmed-daily/
    [1366] = "daily", -- Bonehoof Tauralus
    [1370] = "daily", -- Armored Bonehoof Tauralus
    [1372] = "daily", -- Blisterback Bloodtusk
    [1373] = "daily", -- Gorespine
    [1410] = "daily", -- Hulking Deathroc
    [1437] = "daily", -- Battle-Bound Warhound (shared arena daily eligibility)

    -- Covenant prerequisites are separate from daily loot eligibility.
    -- https://www.wowhead.com/guide/venthyr-covenant-anima-conductor-rewards-enhancements-reputations
    -- https://www.wowhead.com/news/wild-glimmerfur-prowler-mount-nerf-valfir-only-spawns-with-rank-3-night-fae-319802
    -- https://wow.gg/guides/predatory-plagueroc-mount-guide
    -- https://wow.gg/guides/hopecrusher-gargon-mount-guide
    -- https://trueendgame.com/endmire-flyer/
    -- https://www.wowhead.com/item=182589/loyal-gorger#comments
    -- https://www.wowhead.com/item=183741/ascended-skymane#comments
    [1298] = "daily", -- Hopecrusher Gargon
    [1310] = "daily", -- Horrid Dredwing
    [1379] = "daily", -- Endmire Flyer
    [1391] = "daily", -- Loyal Gorger: daily starter drop, then a daily quest chain
    [1393] = "daily", -- Wild Glimmerfur Prowler
    [1411] = "daily", -- Predatory Plagueroc
    [1426] = "daily", -- Ascended Skymane: Cache of the Ascended

    -- Korthia, Fallen Charger, and the two Zereth Mortis mount sources.
    -- https://www.wowhead.com/guide/korthia-comprehensive-guide
    -- https://www.wowhead.com/item=186645/crimson-shardhide#comments
    -- https://www.wowhead.com/news/fallen-charger-hotfix-update-now-has-daily-lockout-but-3-times-drop-rate-323417
    -- https://trueendgame.com/deepstar-aurelid/
    -- https://trueendgame.com/colossal-plaguespew-mawrat/
    -- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L123458-L123460
    [803] = "daily", -- Mastercraft Gravewing: Gravewing Crystal from Stygian Stonecrusher
    [1434] = "daily", -- Deepstar Aurelid, including the summoner's guaranteed drop
    [1493] = "daily", -- Forsworn Aquilon: Intact Aquilon Core from Wild Worldcracker
    [1502] = "daily", -- Fallen Charger
    [1506] = "daily", -- Crimson Shardhide
    [1509] = "daily", -- Garnet Razorwing
    [1514] = "daily", -- Rampaging Mauler
    [1584] = "daily", -- Colossal Plaguespew Mawrat: Rhuv, separately from Iska

    -- Hunts rotate twice a week; the Shadehounds hunt is not always active.
    -- https://www.wowhead.com/news/shadehound-hunt-in-the-maw-now-available-for-na-chance-at-the-maw-mount-320440
    [1304] = "rotation", -- Mawsworn Soulhunter

    -- Dragonflight sources have different rules even within the same expansion.
    -- https://trueendgame.com/liberated-slyvern/
    -- https://www.wowhead.com/item=192772/ancient-salamanther#comments
    -- https://trueendgame.com/cobalt-shalewing/
    -- https://trueendgame.com/clayscale-hornstrider/
    [1553] = "repeatable", -- Liberated Slyvern
    [1732] = "rotation", -- Cobalt Shalewing: four-day Zaralek rare rotation
    [2038] = "repeatable", -- Clayscale Hornstrider: Big Dig / Doomshadow

    -- The War Within: independent daily, weekly, and repeatable sources.
    -- https://www.wowhead.com/item=223315/beledars-spawn#comments
    -- https://trueendgame.com/ol-mole-rufus/
    -- https://www.wowhead.com/item=229953/salvaged-goblin-gazillionaires-flying-machine#comments
    -- https://trueendgame.com/darkfuse-spy-eye/
    -- https://www.method.gg/guides/mounts/pearlescent-krolusk-mount-guide
    -- https://www.method.gg/guides/mounts/sthaarbss-last-lunch-mount-guide
    [2192] = "daily", -- Beledar's Spawn
    [2205] = "daily", -- Ol' Mole Rufus
    [2291] = "repeatable", -- Salvaged Goblin Gazillionaire's Flying Machine
    [2293] = "weekly", -- Darkfuse Spy-Eye
    [2601] = "daily", -- Pearlescent Krolusk
    [2603] = "weekly", -- Sthaarbs's Last Lunch

    -- Treasure Goblin attempts during the relevant Greedy Emissary event.
    -- A boosted first daily chance is not a daily loot lockout.
    -- https://warcraft.wiki.gg/wiki/Treasure_Goblin_(mob)
    -- https://www.wowhead.com/npc=205490/treasure-goblin#comments
    [439] = "repeatable", -- Tyrael's Charger (event availability is separate)
    [2605] = "repeatable", -- Inarius' Charger

    -- Midnight zone rares: each eligible rare can be looted once per day.
    -- https://www.method.gg/guides/mounts/amani-sharptalon-witherbark-pango-mount-guide
    -- https://www.method.gg/guides/mounts/cerulean-hawkstrider-cobalt-dragonhawk-mount-guide
    -- https://www.method.gg/guides/mounts/rootstalker-grimlynx-vibrant-petalwing-mount-guide
    -- https://www.method.gg/guides/mounts/augmented-stormray-sanguine-harrower-mount-guide
    [2615] = "daily", -- Rootstalker Grimlynx
    [2708] = "daily", -- Vibrant Petalwing
    [2751] = "daily", -- Augmented Stormray
    [2758] = "daily", -- Cobalt Dragonhawk
    [2760] = "daily", -- Amani Sharptalon
    [2762] = "daily", -- Cerulean Hawkstrider
    [2775] = "daily", -- Witherbark Pango
    [2827] = "daily", -- Sanguine Harrower

    -- Coiled Isle rares and Cursed Surge bosses also have daily mount chances.
    -- https://www.icy-veins.com/wow/news/these-23-mounts-are-landing-in-wow-with-patch-12-1-next-week/
    -- https://www.wowhead.com/news/complete-cursed-surge-world-events-in-patch-12-1-382344
    [3051] = "daily", -- Topaz Skyfang
    [3061] = "daily", -- Ruby Writhe

    -- Ral'kala can be summoned/looted repeatedly after contributing a relic.
    -- https://www.icy-veins.com/wow/news/the-fastest-way-to-farm-ralkalas-hexflame-reaver-mount-in-wow-midnight/
    [3031] = "repeatable", -- Hexflame Reaver
}

-- These six arena bosses share one daily mount attempt (quest 62786).
-- https://trueendgame.com/battle-bound-warhound/
-- Both Arachnoid Harvester NPC aliases use loot quest 55512.
-- Defeating the Ascended Council (quest 60933) reveals one shared cache with its own loot flag (60977).
atlas.sharedLootLockouts = { [1437] = "theaterOfPain", [1229] = "arachnoidHarvester", [1426] = "ascendedCouncil" }

-- The faction allowed to attack each rare, not the NPC's own allegiance.
-- https://www.wowhead.com/npc=257199/hardin-steellock
-- https://www.wowhead.com/npc=257231/garchak-skullcleave
atlas.npcSourceFactions = {
    [142739] = "Horde", [142741] = "Alliance", -- Arathi
    [149652] = "Alliance", [149660] = "Horde", -- Blackpaw
    [147701] = "Alliance", [148037] = "Horde", -- Umber Nightsaber
    [149655] = "Alliance", [149663] = "Horde", -- Kaldorei Nightsaber
    [213665] = "Alliance", [218738] = "Horde", -- Daetan Swiftplume, Noblegarden
    [257199] = "Horde", [257231] = "Alliance",
}

-- Horde contribution IDs. ATT ExpansionFeatures.lua (bab4c3d) assigns questIDA/H
-- explicitly. Rarity CE BattleForAzeroth.lua supplies the matching NPC variants.
-- https://github.com/StevenSeegal/WarfrontRareTracker/blob/HEAD/WarfrontRareTracker.lua
atlas.warfrontLoot = {
    [1173] = { front = 11, Horde = 53088 },
    [1174] = { front = 11, Alliance = 53085 },
    [1180] = { front = 11, Alliance = 53083, Horde = 53504 },
    [1182] = { front = 11, Alliance = 53014, Horde = 53518 },
    [1183] = { front = 11, Alliance = 53022, Horde = 53526 },
    [1185] = { front = 11, Alliance = 53091, Horde = 53517 },
    [1199] = { front = 118, Alliance = 54883, Horde = 54890 },
    [1200] = { front = 118, Alliance = 54695, Horde = 54696 },
    [1203] = { front = 118, Alliance = 54277, Horde = 54431 },
    [1205] = { front = 118, Alliance = 54886, Horde = 54892 },
}

-- Rarity CE and ATT Zones.lua (bab4c3d). Hunt completion (63180) and
-- Karokta's other quest (75334) are not personal mount loot flags.
-- https://worldofwarcraft.blizzard.com/en-us/news/23580183/hotfixes-january-11-2021
-- https://worldofwarcraft.blizzard.com/en-us/news/23948562
atlas.rotationLoot = {
    [1304] = { npc = 174861, quest = 63433, hunt = 63180, vignette = 4460 },
    [1732] = { npc = 203625, quest = 75333, window = "glimmerogg" },
}

-- Ancient Salamanther (1619): Rarity provides no reset/loot quest, and reports
-- of additional same-day mount drops conflict with a strict daily limit.
-- Leave its reset unknown instead of claiming all sixteen rares are exhausted.

-- Display-only reward lookup. The original lootItems table still owns drop
-- denominators and prerequisite/container semantics used by the counters.
function atlas.rewardItem(mount, location, includeTeachingItem)
    if mount and atlas.vendorTokenSource then
        local _, offer = atlas.vendorTokenSource(mount)
        if offer then
            return { item = offer.item, name = offer.name, englishName = offer.englishName, basis = "drop" }
        end
    end
    local choices = mount and atlas.mountRewardItems and atlas.mountRewardItems[mount.id]
    if not choices then return nil end
    local condition = location and location.condition or ""
    local faction = condition:find("Альянс", 1, true) and "Alliance"
        or condition:find("Орда", 1, true) and "Horde"
        or condition:find("Alliance", 1, true) and "Alliance"
        or condition:find("Horde", 1, true) and "Horde"
    if not faction and UnitFactionGroup then faction = UnitFactionGroup("player") end
    local npc = location and location.npc
    local function matchesNPC(choice)
        if npc then
            for _, id in ipairs(choice.npcs or {}) do if npc == id then return true end end
        end
        return false
    end
    local useNPC = false
    for _, choice in ipairs(choices) do if matchesNPC(choice) then useNPC = true; break end end
    local selected
    local directSource = ({ ["Квест"] = true, ["Достижение"] = true, ["Магазин"] = true,
        ["Акция"] = true, ["Торговая лавка"] = true })[mount.kind]
    for _, choice in ipairs(choices) do
        local eligible = useNPC and matchesNPC(choice) or not useNPC
            and (not choice.requiresAlliance or faction == "Alliance")
            and (not choice.requiresHorde or faction == "Horde")
        eligible = eligible and (not directSource or choice.rarityReward or includeTeachingItem)
        if eligible then
            if selected and selected.item ~= choice.item then return nil end
            selected = choice
        end
    end
    if not selected then return nil end
    local nativeName = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(selected.item)
    local basis = includeTeachingItem and (directSource or mount.covenantSourceOnly)
        and not selected.rarityReward and "teaching" or "drop"
    return { item = selected.item, name = nativeName or selected.name,
        englishName = not nativeName and selected.englishName or nil, basis = basis }
end

-- Intentionally unclassified: 265 Time-Lost Proto-Drake, 400 Grey Riding Camel,
-- and 2176 Alunira. These guaranteed/summon-gated drops are not assumed daily;
-- the reviewed sources did not establish a reliable current loot reset for them.

-- BEGIN reward item metadata
-- Teaching effects: Blizzard ItemEffect / ItemXItemEffect, build 12.1.7.71423.
-- Source alternatives: Rarity CE and SimpleArmory, pinned in tools/import_rares.py.
-- Item names: actual ruRU item tooltips (locale7); English fallback: same-build ItemSparse.
-- No probabilities: these IDs must not replace reagent/container attempt stages.
atlas.mountRewardItems = {
    [6] = { { item = 5656, basis = "drop", name = "Узда гнедого коня", englishName = "Brown Horse Bridle" } },
    [7] = { { item = 1134, basis = "drop", englishName = "Horn of the Gray Wolf" } },
    [9] = { { item = 2411, basis = "drop", name = "Узда вороного жеребца", englishName = "Black Stallion Bridle" } },
    [11] = { { item = 2414, basis = "drop", name = "Узда пегого коня", englishName = "Pinto Bridle" } },
    [14] = { { item = 1132, basis = "drop", name = "Рог лесного волка", englishName = "Horn of the Timber Wolf" } },
    [15] = { { item = 1133, basis = "drop", englishName = "Horn of the Winter Wolf" } },
    [16] = { { item = 260916, basis = "drop", rarityReward = true, name = "Дракон-скиталец Пустоты", englishName = "Nether-Swept Drake" } },
    [18] = { { item = 5655, basis = "drop", name = "Узда гнедой кобылы", englishName = "Chestnut Mare Bridle" } },
    [19] = { { item = 5665, basis = "drop", name = "Рог лютого волка", englishName = "Horn of the Dire Wolf" } },
    [20] = { { item = 5668, basis = "drop", name = "Рог бурого волка", englishName = "Horn of the Brown Wolf" } },
    [21] = { { item = 5864, basis = "drop", name = "Серый баран", englishName = "Gray Ram" } },
    [22] = { { item = 5874, basis = "drop", englishName = "Harness: Black Ram" } },
    [24] = { { item = 5873, basis = "drop", name = "Белый баран", englishName = "White Ram" } },
    [25] = { { item = 5872, basis = "drop", name = "Бурый баран", englishName = "Brown Ram" } },
    [26] = { { item = 8631, basis = "drop", name = "Поводья полосатого ледопарда", englishName = "Reins of the Striped Frostsaber" } },
    [27] = { { item = 8588, basis = "drop", name = "Свисток изумрудного ящера", englishName = "Whistle of the Emerald Raptor" } },
    [28] = { { item = 8583, basis = "drop", englishName = "Horn of the Skeletal Mount" } },
    [31] = { { item = 8632, basis = "drop", name = "Поводья пятнистого ледопарда", englishName = "Reins of the Spotted Frostsaber" } },
    [34] = { { item = 8629, basis = "drop", name = "Поводья полосатого ночного саблезуба", englishName = "Reins of the Striped Nightsaber" } },
    [36] = { { item = 8591, basis = "drop", name = "Свисток бирюзового ящера", englishName = "Whistle of the Turquoise Raptor" } },
    [38] = { { item = 8592, basis = "drop", name = "Свисток фиолетового ящера", englishName = "Whistle of the Violet Raptor" } },
    [39] = { { item = 8563, basis = "drop", name = "Красный механодолгоног", englishName = "Red Mechanostrider" } },
    [40] = { { item = 8595, basis = "drop", name = "Синий механодолгоног", englishName = "Blue Mechanostrider" } },
    [42] = { { item = 13326, basis = "drop", name = "Белый механодолгоног модель Б", englishName = "White Mechanostrider Mod B" } },
    [45] = { { item = 12303, basis = "drop", name = "Поводья ночного саблезуба", englishName = "Reins of the Nightsaber" } },
    [46] = { { item = 12302, basis = "drop", name = "Поводья ледопарда", englishName = "Reins of the Ancient Frostsaber" } },
    [50] = { { item = 12330, basis = "drop", name = "Рог рыжего волка", englishName = "Horn of the Red Wolf" } },
    [51] = { { item = 12351, basis = "drop", name = "Рог полярного волка", englishName = "Horn of the Arctic Wolf" } },
    [52] = { { item = 12354, basis = "drop", name = "Узда игреневого коня", englishName = "Palomino Bridle" } },
    [53] = { { item = 12353, basis = "drop", name = "Узда белого жеребца", englishName = "White Stallion Bridle" } },
    [54] = { { item = 8586, basis = "drop", name = "Свисток красного крапчатого ящера", englishName = "Whistle of the Mottled Red Raptor" } },
    [56] = { { item = 13317, basis = "drop", name = "Свисток палевого ящера", englishName = "Whistle of the Ivory Raptor" } },
    [57] = { { item = 13321, basis = "drop", name = "Зеленый механодолгоног", englishName = "Green Mechanostrider" } },
    [58] = { { item = 13322, basis = "drop", name = "Некрашеный механодолгоног", englishName = "Unpainted Mechanostrider" } },
    [62] = { { item = 13327, basis = "drop", name = "Льдисто-синий механодолгоног модель А", englishName = "Icy Blue Mechanostrider Mod A" } },
    [63] = { { item = 13329, basis = "drop", name = "Снежный баран", englishName = "Frost Ram" } },
    [64] = { { item = 13328, basis = "drop", name = "Черный баран", englishName = "Black Ram" } },
    [65] = { { item = 13331, basis = "drop", name = "Красный конь-скелет", englishName = "Red Skeletal Horse" } },
    [66] = { { item = 13332, basis = "drop", name = "Синий конь-скелет", englishName = "Blue Skeletal Horse" } },
    [67] = { { item = 13333, basis = "drop", name = "Гнедой конь-скелет", englishName = "Brown Skeletal Horse" } },
    [68] = { { item = 13334, basis = "drop", name = "Зеленый боевой конь-скелет", englishName = "Green Skeletal Warhorse" } },
    [69] = { { item = 13335, basis = "drop", rarityReward = true, name = "Поводья коня смерти", englishName = "Deathcharger's Reins" } },
    [70] = { { item = 14062, basis = "drop", englishName = "Kodo Mount" } },
    [71] = { { item = 15277, basis = "drop", name = "Серый кодо", englishName = "Gray Kodo" } },
    [72] = { { item = 15290, basis = "drop", name = "Бурый кодо", englishName = "Brown Kodo" } },
    [73] = { { item = 15292, basis = "drop", name = "Зеленый кодо", englishName = "Green Kodo" } },
    [74] = { { item = 15293, basis = "drop", name = "Бирюзовый кодо", englishName = "Teal Kodo" } },
    [75] = { { item = 29468, basis = "drop", name = "Узда вороного боевого скакуна", englishName = "Black War Steed Bridle" } },
    [76] = { { item = 29466, basis = "drop", name = "Черный боевой кодо", englishName = "Black War Kodo" } },
    [77] = { { item = 29465, basis = "drop", name = "Черный боевой механодолгоног", englishName = "Black Battlestrider" } },
    [78] = { { item = 29467, basis = "drop", name = "Черный боевой баран", englishName = "Black War Ram" } },
    [79] = { { item = 29472, basis = "drop", name = "Черный боевой ящер", englishName = "Whistle of the Black War Raptor" } },
    [80] = { { item = 29470, basis = "drop", name = "Красный боевой конь-скелет", englishName = "Red Skeletal Warhorse" } },
    [81] = { { item = 29471, basis = "drop", name = "Поводья черного боевого саблезуба", englishName = "Reins of the Black War Tiger" } },
    [82] = { { item = 29469, basis = "drop", name = "Черный боевой волк", englishName = "Horn of the Black War Wolf" } },
    [85] = { { item = 18767, basis = "drop", name = "Поводья стремительного туманного саблезуба", englishName = "Reins of the Swift Mistsaber" } },
    [87] = { { item = 18766, basis = "drop", name = "Поводья стремительного ледопарда", englishName = "Reins of the Swift Frostsaber" } },
    [88] = { { item = 18774, basis = "drop", name = "Стремительный желтый механодолгоног", englishName = "Swift Yellow Mechanostrider" } },
    [89] = { { item = 18773, basis = "drop", name = "Стремительный белый механодолгоног", englishName = "Swift White Mechanostrider" } },
    [90] = { { item = 18772, basis = "drop", name = "Стремительный зеленый механодолгоног", englishName = "Swift Green Mechanostrider" } },
    [91] = { { item = 18776, basis = "drop", name = "Стремительный игреневый конь", englishName = "Swift Palomino" } },
    [92] = { { item = 18778, basis = "drop", name = "Стремительный белый рысак", englishName = "Swift White Steed" } },
    [93] = { { item = 18777, basis = "drop", name = "Стремительный гнедой рысак", englishName = "Swift Brown Steed" } },
    [94] = { { item = 18786, basis = "drop", name = "Стремительный бурый баран", englishName = "Swift Brown Ram" } },
    [95] = { { item = 18787, basis = "drop", name = "Стремительный серый баран", englishName = "Swift Gray Ram" } },
    [96] = { { item = 18785, basis = "drop", name = "Стремительный белый баран", englishName = "Swift White Ram" } },
    [97] = { { item = 18788, basis = "drop", name = "Стремительный синий ящер", englishName = "Swift Blue Raptor" } },
    [98] = { { item = 18789, basis = "drop", name = "Стремительный оливковый ящер", englishName = "Swift Olive Raptor" } },
    [99] = { { item = 18790, basis = "drop", name = "Стремительный оранжевый ящер", englishName = "Swift Orange Raptor" } },
    [100] = { { item = 18791, basis = "drop", name = "Лиловый боевой конь-скелет", englishName = "Purple Skeletal Warhorse" } },
    [101] = { { item = 18793, basis = "drop", name = "Огромный белый кодо", englishName = "Great White Kodo" } },
    [102] = { { item = 18795, basis = "drop", name = "Огромный серый кодо", englishName = "Great Gray Kodo" } },
    [103] = { { item = 18794, basis = "drop", name = "Огромный бурый кодо", englishName = "Great Brown Kodo" } },
    [104] = { { item = 18796, basis = "drop", name = "Рог стремительного бурого волка", englishName = "Horn of the Swift Brown Wolf" } },
    [105] = { { item = 18797, basis = "drop", name = "Рог стремительного лесного волка", englishName = "Horn of the Swift Timber Wolf" } },
    [106] = { { item = 18798, basis = "drop", name = "Рог стремительного серого волка", englishName = "Horn of the Swift Gray Wolf" } },
    [107] = { { item = 18902, basis = "drop", name = "Поводья стремительного грозового саблезуба", englishName = "Reins of the Swift Stormsaber" } },
    [108] = { { item = 19029, basis = "drop", name = "Рог верхового северного волка", englishName = "Horn of the Frostwolf Howler" } },
    [109] = { { item = 19030, basis = "drop", name = "Боевой скакун клана Грозовой Вершины", englishName = "Stormpike Battle Charger" } },
    [110] = { { item = 19872, basis = "drop", name = "Стремительный ящер Раззаши", englishName = "Swift Razzashi Raptor" } },
    [111] = { { item = 19902, basis = "drop", name = "Стремительный зульский тигр", englishName = "Swift Zulian Tiger" } },
    [117] = { { item = 21218, basis = "drop", name = "Синий киражский резонирующий кристалл", englishName = "Blue Qiraji Resonating Crystal" } },
    [118] = { { item = 21321, npcs = { 15311, 15250, 15247, 15246, 15264, 15262, 15277, 15312, 15252, 15249 }, basis = "drop", rarityReward = true, name = "Красный киражский резонирующий кристалл", englishName = "Red Qiraji Resonating Crystal" } },
    [119] = { { item = 21324, basis = "drop", name = "Желтый киражский резонирующий кристалл", englishName = "Yellow Qiraji Resonating Crystal" } },
    [120] = { { item = 21323, basis = "drop", name = "Зеленый киражский резонирующий кристалл", englishName = "Green Qiraji Resonating Crystal" } },
    [122] = { { item = 21176, basis = "drop", name = "Черный киражский резонирующий кристалл", englishName = "Black Qiraji Resonating Crystal" } },
    [125] = { { item = 23720, npcs = { 81171, 85715 }, basis = "drop", rarityReward = true, name = "Верховая черепаха", englishName = "Riding Turtle" } },
    [129] = { { item = 25470, basis = "drop", name = "Золотистый грифон", englishName = "Golden Gryphon" } },
    [130] = { { item = 25471, basis = "drop", name = "Вороной грифон", englishName = "Ebon Gryphon" } },
    [131] = { { item = 25472, basis = "drop", name = "Белоснежный грифон", englishName = "Snowy Gryphon" } },
    [132] = { { item = 25473, basis = "drop", name = "Стремительный синий грифон", englishName = "Swift Blue Gryphon" } },
    [133] = { { item = 25474, basis = "drop", name = "Рыжий ветрокрыл", englishName = "Tawny Wind Rider" } },
    [134] = { { item = 25475, basis = "drop", name = "Синий ветрокрыл", englishName = "Blue Wind Rider" } },
    [135] = { { item = 25476, basis = "drop", name = "Зеленый ветрокрыл", englishName = "Green Wind Rider" } },
    [136] = { { item = 25477, basis = "drop", name = "Стремительный красный ветрокрыл", englishName = "Swift Red Wind Rider" } },
    [137] = { { item = 25527, basis = "drop", name = "Стремительный красный грифон", englishName = "Swift Red Gryphon" } },
    [138] = { { item = 25528, basis = "drop", name = "Стремительный зеленый грифон", englishName = "Swift Green Gryphon" } },
    [139] = { { item = 25529, basis = "drop", name = "Стремительный лиловый грифон", englishName = "Swift Purple Gryphon" } },
    [140] = { { item = 25531, basis = "drop", name = "Стремительный зеленый ветрокрыл", englishName = "Swift Green Wind Rider" } },
    [141] = { { item = 25532, basis = "drop", name = "Стремительный желтый ветрокрыл", englishName = "Swift Yellow Wind Rider" } },
    [142] = { { item = 25533, basis = "drop", name = "Стремительный лиловый ветрокрыл", englishName = "Swift Purple Wind Rider" } },
    [146] = { { item = 28936, basis = "drop", name = "Стремительный розовый крылобег", englishName = "Swift Pink Hawkstrider" } },
    [147] = { { item = 28481, basis = "drop", name = "Бурый элекк", englishName = "Brown Elekk" } },
    [151] = { { item = 29228, basis = "drop", name = "Поводья черного боевого талбука", englishName = "Reins of the Dark War Talbuk" } },
    [152] = { { item = 28927, basis = "drop", name = "Красный крылобег", englishName = "Red Hawkstrider" } },
    [153] = { { item = 29227, basis = "drop", name = "Поводья кобальтового боевого талбука", englishName = "Reins of the Cobalt War Talbuk" } },
    [154] = { { item = 29231, basis = "drop", name = "Поводья белого боевого талбука", englishName = "Reins of the White War Talbuk" } },
    [155] = { { item = 29229, basis = "drop", name = "Поводья серебристого боевого талбука", englishName = "Reins of the Silver War Talbuk" } },
    [156] = { { item = 29230, basis = "drop", name = "Поводья рыжего боевого талбука", englishName = "Reins of the Tan War Talbuk" } },
    [157] = { { item = 29222, basis = "drop", name = "Лиловый крылобег", englishName = "Purple Hawkstrider" } },
    [158] = { { item = 29220, basis = "drop", name = "Синий крылобег", englishName = "Blue Hawkstrider" } },
    [159] = { { item = 29221, basis = "drop", name = "Черный крылобег", englishName = "Black Hawkstrider" } },
    [160] = { { item = 29223, basis = "drop", name = "Стремительный зеленый крылобег", englishName = "Swift Green Hawkstrider" } },
    [161] = { { item = 29224, basis = "drop", name = "Стремительный лиловый крылобег", englishName = "Swift Purple Hawkstrider" } },
    [162] = { { item = 34129, basis = "drop", name = "Стремительный боевой крылобег", englishName = "Swift Warstrider" } },
    [163] = { { item = 29744, basis = "drop", name = "Серый элекк", englishName = "Gray Elekk" } },
    [164] = { { item = 29743, basis = "drop", name = "Лиловый элекк", englishName = "Purple Elekk" } },
    [165] = { { item = 29746, basis = "drop", name = "Большой зеленый элекк", englishName = "Great Green Elekk" } },
    [166] = { { item = 29745, basis = "drop", name = "Большой синий элекк", englishName = "Great Blue Elekk" } },
    [167] = { { item = 29747, basis = "drop", name = "Большой лиловый элекк", englishName = "Great Purple Elekk" } },
    [168] = { { item = 30480, npcs = { 16152 }, basis = "drop", rarityReward = true, name = "Поводья огненного боевого коня", englishName = "Fiery Warhorse's Reins" } },
    [170] = { { item = 31830, basis = "drop", name = "Поводья кобальтового верхового талбука", englishName = "Reins of the Cobalt Riding Talbuk" } },
    [171] = { { item = 28915, basis = "drop", name = "Поводья черного верхового талбука", englishName = "Reins of the Dark Riding Talbuk" } },
    [172] = { { item = 31832, basis = "drop", name = "Поводья серебристого верхового талбука", englishName = "Reins of the Silver Riding Talbuk" } },
    [173] = { { item = 31834, basis = "drop", name = "Поводья рыжего верхового талбука", englishName = "Reins of the Tan Riding Talbuk" } },
    [174] = { { item = 31836, basis = "drop", name = "Поводья белого верхового талбука", englishName = "Reins of the White Riding Talbuk" } },
    [176] = { { item = 32314, basis = "drop", name = "Зеленый верховой скат Пустоты", englishName = "Green Riding Nether Ray" } },
    [177] = { { item = 32317, basis = "drop", name = "Красный верховой скат Пустоты", englishName = "Red Riding Nether Ray" } },
    [178] = { { item = 32316, basis = "drop", name = "Лиловый верховой скат Пустоты", englishName = "Purple Riding Nether Ray" } },
    [179] = { { item = 32318, basis = "drop", name = "Серебряный верховой скат Пустоты", englishName = "Silver Riding Nether Ray" } },
    [180] = { { item = 32319, basis = "drop", name = "Синий верховой скат Пустоты", englishName = "Blue Riding Nether Ray" } },
    [183] = { { item = 32458, basis = "drop", rarityReward = true, name = "Пепел Ал'ара", englishName = "Ashes of Al'ar" } },
    [185] = { { item = 32768, npcs = { 23035 }, basis = "drop", rarityReward = true, name = "Поводья повелителя воронов", englishName = "Reins of the Raven Lord" } },
    [196] = { { item = 49283, basis = "drop", name = "Поводья призрачного тигра", englishName = "Reins of the Spectral Tiger" } },
    [197] = { { item = 49284, basis = "drop", name = "Поводья резвого призрачного тигра", englishName = "Reins of the Swift Spectral Tiger" } },
    [199] = { { item = 33809, basis = "drop", name = "Аманийский боевой медведь", englishName = "Amani War Bear" } },
    [202] = { { item = 33977, basis = "drop", rarityReward = true, name = "Стремительный баран Хмельного фестиваля", englishName = "Swift Brewfest Ram" } },
    [203] = { { item = 33999, basis = "drop", name = "Кенарийский боевой гиппогриф", englishName = "Cenarion War Hippogryph" } },
    [204] = { { item = 34061, basis = "drop", name = "Турбоветролет", englishName = "Turbo-Charged Flying Machine" } },
    [205] = { { item = 34060, basis = "drop", name = "Ветролет", englishName = "Flying Machine" } },
    [211] = { { item = 49285, basis = "drop", name = "Ракета Пустоты X-51", englishName = "X-51 Nether-Rocket" } },
    [212] = { { item = 49286, basis = "drop", name = "ИКС-ключительная ракета Пустоты X-51", englishName = "X-51 Nether-Rocket X-TREME" } },
    [213] = { { item = 35513, npcs = { 24664 }, basis = "drop", rarityReward = true, name = "Стремительный белый крылобег", englishName = "Swift White Hawkstrider" } },
    [219] = { { item = 37012, basis = "drop", rarityReward = true, name = "Поводья скакуна Всадника без головы", englishName = "The Horseman's Reins" } },
    [220] = { { item = 35906, basis = "drop", name = "Черный боевой элекк", englishName = "Reins of the Black War Elekk" } },
    [226] = { { item = 37828, basis = "drop", rarityReward = true, name = "Большой кодо Хмельного фестиваля", englishName = "Great Brewfest Kodo" } },
    [230] = { { item = 49282, basis = "drop", name = "Большой боевой медведь", englishName = "Big Battle Bear" } },
    [236] = { { item = 40775, basis = "drop", name = "Крылатый скакун Черного Клинка", englishName = "Winged Steed of the Ebon Blade" } },
    [237] = { { item = 43962, basis = "drop", rarityReward = true, name = "Поводья белого северного медведя", englishName = "Reins of the White Polar Bear" } },
    [240] = { { item = 41508, basis = "drop", name = "Механоцикл", englishName = "Mechano-Hog" } },
    [241] = { { item = 43516, basis = "drop", name = "Жестокий дракон Пустоты", englishName = "Brutal Nether Drake" } },
    [246] = { { item = 43952, basis = "drop", rarityReward = true, name = "Поводья лазурного дракона", englishName = "Reins of the Azure Drake" } },
    [247] = { { item = 43953, basis = "drop", rarityReward = true, name = "Поводья синего дракона", englishName = "Reins of the Blue Drake" } },
    [248] = { { item = 43951, basis = "drop", name = "Поводья бронзового дракона", englishName = "Reins of the Bronze Drake" } },
    [249] = { { item = 43955, basis = "drop", name = "Поводья красного дракона", englishName = "Reins of the Red Drake" } },
    [250] = { { item = 43954, basis = "drop", name = "Поводья сумеречного дракона", englishName = "Reins of the Twilight Drake" } },
    [251] = { { item = 43964, basis = "drop", name = "Поводья черного северного медведя", englishName = "Reins of the Black Polar Bear" } },
    [253] = { { item = 43986, basis = "drop", name = "Поводья черного дракона", englishName = "Reins of the Black Drake" } },
    [254] = { { item = 43956, basis = "drop", name = "Поводья черного боевого мамонта", englishName = "Reins of the Black War Mammoth" } },
    [255] = { { item = 44077, basis = "drop", name = "Поводья черного боевого мамонта", englishName = "Reins of the Black War Mammoth" } },
    [256] = { { item = 44230, basis = "drop", name = "Поводья шерстистого мамонта", englishName = "Reins of the Wooly Mammoth" } },
    [257] = { { item = 44231, basis = "drop", name = "Поводья шерстистого мамонта", englishName = "Reins of the Wooly Mammoth" } },
    [258] = { { item = 44080, basis = "drop", name = "Поводья ледяного мамонта", englishName = "Reins of the Ice Mammoth" } },
    [259] = { { item = 43958, basis = "drop", name = "Поводья ледяного мамонта", englishName = "Reins of the Ice Mammoth" } },
    [263] = { { item = 44164, basis = "drop", name = "Поводья черного протодракона", englishName = "Reins of the Black Proto-Drake" } },
    [264] = { { item = 44151, npcs = { 26693, 174062 }, basis = "drop", rarityReward = true, name = "Поводья синего протодракона", englishName = "Reins of the Blue Proto-Drake" } },
    [265] = { { item = 44168, npcs = { 32491, 32630 }, basis = "drop", rarityReward = true, name = "Поводья затерянного во времени протодракона", englishName = "Reins of the Time-Lost Proto-Drake" } },
    [269] = { { item = 44225, basis = "drop", name = "Поводья бронированного бурого медведя", englishName = "Reins of the Armored Brown Bear" } },
    [270] = { { item = 44226, basis = "drop", name = "Поводья бронированного бурого медведя", englishName = "Reins of the Armored Brown Bear" } },
    [275] = { { item = 44413, basis = "drop", name = "Анжинерский чоппер", englishName = "Mekgineer's Chopper" } },
    [276] = { { item = 44689, basis = "drop", name = "Бронированный белоснежный грифон", englishName = "Armored Snowy Gryphon" } },
    [277] = { { item = 44690, basis = "drop", name = "Бронированный синий ветрокрыл", englishName = "Armored Blue Wind Rider" } },
    [278] = { { item = 44707, basis = "drop", rarityReward = true, name = "Поводья зеленого протодракона", englishName = "Reins of the Green Proto-Drake" } },
    [279] = { { item = 44558, basis = "drop", name = "Великолепный ковер-самолет", englishName = "Magnificent Flying Carpet" } },
    [280] = { { item = 44235, basis = "drop", name = "Поводья тундрового мамонта для путешествующих", englishName = "Reins of the Traveler's Tundra Mammoth" } },
    [284] = { { item = 44234, basis = "drop", name = "Поводья тундрового мамонта для путешествующих", englishName = "Reins of the Traveler's Tundra Mammoth" } },
    [285] = { { item = 44554, basis = "drop", name = "Ковер-самолет", englishName = "Flying Carpet" } },
    [286] = { { item = 43959, requiresAlliance = true, basis = "drop", rarityReward = true, name = "Поводья большого черного боевого мамонта", englishName = "Reins of the Grand Black War Mammoth" } },
    [287] = { { item = 44083, requiresHorde = true, basis = "drop", rarityReward = true, name = "Поводья большого черного боевого мамонта", englishName = "Reins of the Grand Black War Mammoth" } },
    [288] = { { item = 44086, basis = "drop", name = "Поводья большого ледяного мамонта", englishName = "Reins of the Grand Ice Mammoth" } },
    [289] = { { item = 43961, basis = "drop", name = "Поводья большого ледяного мамонта", englishName = "Reins of the Grand Ice Mammoth" } },
    [293] = { { item = 186469, basis = "drop", name = "Иллидарский Предвестник Рока", englishName = "Illidari Doomhawk" } },
    [294] = { { item = 45125, basis = "drop", name = "Штормградский скакун", englishName = "Stormwind Steed" } },
    [295] = { { item = 45593, basis = "drop", name = "Ящер племени Черного Копья", englishName = "Darkspear Raptor" } },
    [296] = { { item = 45586, basis = "drop", name = "Стальгорнский баран", englishName = "Ironforge Ram" } },
    [297] = { { item = 45591, basis = "drop", name = "Дарнасский ночной саблезуб", englishName = "Darnassian Nightsaber" } },
    [298] = { { item = 45589, basis = "drop", name = "Гномреганский механодолгоног", englishName = "Gnomeregan Mechanostrider" } },
    [299] = { { item = 45590, basis = "drop", name = "Экзодарский элекк", englishName = "Exodar Elekk" } },
    [300] = { { item = 45595, basis = "drop", name = "Оргриммарский волк", englishName = "Orgrimmar Wolf" } },
    [301] = { { item = 45592, basis = "drop", name = "Кодо из Громового Утеса", englishName = "Thunder Bluff Kodo" } },
    [302] = { { item = 45596, basis = "drop", name = "Крылобег из Луносвета", englishName = "Silvermoon Hawkstrider" } },
    [303] = { { item = 45597, basis = "drop", name = "Боевой конь Отрекшихся", englishName = "Forsaken Warhorse" } },
    [304] = { { item = 45693, npcs = { 33288 }, basis = "drop", rarityReward = true, name = "Голова Мимирона", englishName = "Mimiron's Head" } },
    [305] = { { item = 45725, basis = "drop", name = "Гиппогриф Серебряного Авангарда", englishName = "Argent Hippogryph" } },
    [308] = { { item = 46101, basis = "drop", name = "Синий боевой конь-скелет", englishName = "Blue Skeletal Warhorse" } },
    [309] = { { item = 46100, basis = "drop", name = "Белый кодо", englishName = "White Kodo" } },
    [310] = { { item = 46099, basis = "drop", name = "Рог черного волка", englishName = "Horn of the Black Wolf" } },
    [312] = { { item = 46109, basis = "drop", rarityReward = true, name = "Морская черепаха", englishName = "Sea Turtle" } },
    [313] = { { item = 46708, basis = "drop", name = "Ледяной змей смертоносного гладиатора", englishName = "Deadly Gladiator's Frost Wyrm" } },
    [314] = { { item = 46308, basis = "drop", name = "Черный конь-скелет", englishName = "Black Skeletal Horse" } },
    [317] = { { item = 46171, basis = "drop", name = "Ледяной змей гневного гладиатора", englishName = "Furious Gladiator's Frost Wyrm" } },
    [318] = { { item = 46745, basis = "drop", name = "Большой красный элекк", englishName = "Great Red Elekk" } },
    [319] = { { item = 46744, basis = "drop", name = "Стремительный лунопард", englishName = "Swift Moonsaber" } },
    [320] = { { item = 46751, basis = "drop", name = "Стремительный красный крылобег", englishName = "Swift Red Hawkstrider" } },
    [321] = { { item = 46752, basis = "drop", name = "Стремительный мышастый конь", englishName = "Swift Gray Steed" } },
    [322] = { { item = 46750, basis = "drop", name = "Большой золотистый кодо", englishName = "Great Golden Kodo" } },
    [323] = { { item = 46747, basis = "drop", name = "Турбодолгоног", englishName = "Turbostrider" } },
    [324] = { { item = 46748, basis = "drop", name = "Стремительный лиловый баран", englishName = "Swift Violet Ram" } },
    [325] = { { item = 46743, basis = "drop", name = "Стремительный лиловый ящер", englishName = "Swift Purple Raptor" } },
    [326] = { { item = 46746, basis = "drop", name = "Белый боевой конь-скелет", englishName = "White Skeletal Warhorse" } },
    [327] = { { item = 46749, basis = "drop", name = "Стремительный пурпурный волк", englishName = "Swift Burgundy Wolf" } },
    [328] = { { item = 49290, basis = "drop", name = "Яйцо волшебного петуха", englishName = "Magic Rooster Egg" } },
    [329] = { { item = 46813, basis = "drop", name = "Гиппогриф Серебряного Союза", englishName = "Silver Covenant Hippogryph" } },
    [330] = { { item = 46814, basis = "drop", name = "Дракондор Похитителей Солнца", englishName = "Sunreaver Dragonhawk" } },
    [331] = { { item = 46815, basis = "drop", name = "Кель'дорайский скакун", englishName = "Quel'dorei Steed" } },
    [332] = { { item = 46816, basis = "drop", name = "Крылобег Похитителей Солнца", englishName = "Sunreaver Hawkstrider" } },
    [336] = { { item = 47101, basis = "drop", name = "Коричневый боевой конь-скелет", englishName = "Ochre Skeletal Warhorse" } },
    [337] = { { item = 47100, basis = "drop", name = "Поводья полосатого рассветного саблезуба", englishName = "Reins of the Striped Dawnsaber" } },
    [338] = { { item = 47179, basis = "drop", name = "Скакун Серебряного Авангарда", englishName = "Argent Charger" } },
    [341] = { { item = 47180, basis = "drop", name = "Боевой конь Серебряного Авангарда", englishName = "Argent Warhorse" } },
    [342] = { { item = 49046, basis = "drop", name = "Стремительный ордынский волк", englishName = "Swift Horde Wolf" } },
    [343] = { { item = 49044, basis = "drop", name = "Стремительный скакун Альянса", englishName = "Swift Alliance Steed" } },
    [349] = { { item = 49636, basis = "drop", rarityReward = true, name = "Поводья дракона Ониксии", englishName = "Reins of the Onyxian Drake" } },
    [352] = { { item = 50250, basis = "drop", rarityReward = true, name = "\"Сердцеед\" X-45", englishName = "X-45 Heartbreaker" } },
    [363] = { { item = 50818, basis = "drop", rarityReward = true, name = "Поводья Непобедимого", englishName = "Invincible's Reins" } },
    [371] = { { item = 54069, basis = "drop", name = "Пламенеющий гиппогриф", englishName = "Blazing Hippogryph" } },
    [372] = { { item = 54068, basis = "drop", name = "Белый шерстистый носорог", englishName = "Wooly White Rhino" } },
    [375] = { { item = 54797, basis = "drop", name = "Заиндевевший ковер-самолет", englishName = "Frosty Flying Carpet" } },
    [386] = { { item = 60954, basis = "drop", rarityReward = true, name = "Ископаемый ящер", englishName = "Fossilized Raptor" } },
    [388] = { { item = 62461, basis = "drop", name = "Ключ от гоблинского трицикла", englishName = "Goblin Trike Key" } },
    [389] = { { item = 62462, basis = "drop", name = "Ключ от гоблинского турботрицикла", englishName = "Goblin Turbo-Trike Key" } },
    [393] = { { item = 63042, basis = "drop", name = "Поводья светящегося дракона", englishName = "Reins of the Phosphorescent Stone Drake" } },
    [394] = { { item = 65356, basis = "drop", name = "Поводья дракона западного ветра", englishName = "Reins of the Drake of the West Wind" } },
    [395] = { { item = 63040, npcs = { 43873 }, basis = "drop", rarityReward = true, name = "Поводья дракона северного ветра", englishName = "Reins of the Drake of the North Wind" } },
    [396] = { { item = 63041, basis = "drop", rarityReward = true, name = "Поводья дракона южного ветра", englishName = "Reins of the Drake of the South Wind" } },
    [397] = { { item = 63043, basis = "drop", rarityReward = true, name = "Поводья камнешкурого дракона", englishName = "Reins of the Vitreous Stone Drake" } },
    [398] = { { item = 63044, basis = "drop", name = "Поводья темного ездового верблюда", englishName = "Reins of the Brown Riding Camel" } },
    [399] = { { item = 63045, basis = "drop", name = "Поводья палевого ездового верблюда", englishName = "Reins of the Tan Riding Camel" } },
    [400] = { { item = 63046, npcs = { 50409, 50410 }, basis = "drop", rarityReward = true, name = "Поводья серого ездового верблюда", englishName = "Reins of the Grey Riding Camel" } },
    [401] = { { item = 63125, basis = "drop", name = "Поводья темного феникса", englishName = "Reins of the Dark Phoenix" } },
    [403] = { { item = 62298, basis = "drop", name = "Поводья золотистого льва", englishName = "Reins of the Golden King" } },
    [404] = { { item = 64883, basis = "drop", rarityReward = true, name = "Скипетр Аз'Акира", englishName = "Scepter of Azj'Aqir" } },
    [405] = { { item = 64998, basis = "drop", name = "Поводья призрачного скакуна", englishName = "Reins of the Spectral Steed" } },
    [406] = { { item = 64999, basis = "drop", name = "Поводья волка-призрака", englishName = "Reins of the Spectral Wolf" } },
    [407] = { { item = 65891, basis = "drop", name = "Фиал песков", englishName = "Vial of the Sands" } },
    [408] = { { item = 68008, basis = "drop", name = "Пятнистый дракон", englishName = "Mottled Drake" } },
    [409] = { { item = 67107, basis = "drop", name = "Поводья кор'кронского уничтожителя", englishName = "Reins of the Kor'kron Annihilator" } },
    [410] = { { item = 68823, npcs = { 52151 }, basis = "drop", rarityReward = true, name = "Бронированный ящер Раззаши", englishName = "Armored Razzashi Raptor" } },
    [411] = { { item = 68824, npcs = { 52059 }, basis = "drop", rarityReward = true, name = "Стремительная зульская пантера", englishName = "Swift Zulian Panther" } },
    [412] = { { item = 68825, basis = "drop", name = "Аманийский дракондор", englishName = "Amani Dragonhawk" } },
    [415] = { { item = 69224, basis = "drop", rarityReward = true, name = "Дымящееся яйцо Миллазор", englishName = "Smoldering Egg of Millagazor" } },
    [418] = { { item = 69228, basis = "drop", name = "Дикий ящер", englishName = "Savage Raptor" } },
    [419] = { { item = 69747, basis = "drop", name = "Аманийский боевой медведь", englishName = "Amani Battle Bear" } },
    [420] = { { item = 67151, basis = "drop", name = "Поводья Посейдуса", englishName = "Reins of Poseidus" } },
    [425] = { { item = 71665, basis = "drop", rarityReward = true, name = "Пламенное Крыло Алисразор", englishName = "Flametalon of Alysrazor" } },
    [426] = { { item = 71718, basis = "drop", name = "Стремительный береговой долгоног", englishName = "Swift Shorestrider" } },
    [429] = { { item = 72140, basis = "drop", name = "Стремительный лесной долгоног", englishName = "Swift Forest Strider" } },
    [430] = { { item = 72145, basis = "drop", name = "Стремительный весенний долгоног", englishName = "Swift Springstrider" } },
    [432] = { { item = 72575, basis = "drop", name = "Белый ездовой верблюд", englishName = "White Riding Camel" } },
    [433] = { { item = 72582, basis = "drop", name = "Оскверненный гиппогриф", englishName = "Corrupted Hippogryph" } },
    [434] = { { item = 73766, basis = "drop", name = "Пляшущий медведь ярмарки Новолуния", englishName = "Darkmoon Dancing Bear" } },
    [435] = { { item = 73838, basis = "drop", name = "Горный конь", englishName = "Mountain Horse" } },
    [436] = { { item = 73839, basis = "drop", name = "Стремительный горный конь", englishName = "Swift Mountain Horse" } },
    [439] = { { item = 76755, npcs = { 205490 }, basis = "drop", rarityReward = true, name = "Скакун Тираэля", englishName = "Tyrael's Charger" } },
    [442] = { { item = 77067, basis = "drop", rarityReward = true, name = "Поводья пылающего дракона", englishName = "Reins of the Blazing Drake" } },
    [444] = { { item = 77069, basis = "drop", rarityReward = true, name = "Служанка Хранительницы жизни", englishName = "Life-Binder's Handmaiden" } },
    [445] = { { item = 78919, basis = "drop", rarityReward = true, name = "Эксперимент 12-Б", englishName = "Experiment 12-B" } },
    [447] = { { item = 79771, basis = "drop", name = "Дракон Скверны", englishName = "Feldrake" } },
    [449] = { { item = 81354, basis = "drop", name = "Поводья лазурного водного долгонога", englishName = "Reins of the Azure Water Strider" } },
    [451] = { { item = 82453, basis = "drop", name = "Драгоценная ониксовая пантера", englishName = "Jeweled Onyx Panther" } },
    [452] = { { item = 91004, basis = "drop", name = "Поводья зеленой драконьей черепахи", englishName = "Reins of the Green Dragon Turtle" } },
    [453] = { { item = 91010, basis = "drop", name = "Поводья большой красной драконьей черепахи", englishName = "Reins of the Great Red Dragon Turtle" } },
    [456] = { { item = 83090, basis = "drop", name = "Сапфировая пантера", englishName = "Sapphire Panther" } },
    [457] = { { item = 83088, basis = "drop", name = "Нефритовая пантера", englishName = "Jade Panther" } },
    [458] = { { item = 83087, basis = "drop", name = "Рубиновая пантера", englishName = "Ruby Panther" } },
    [459] = { { item = 83089, basis = "drop", name = "Пантера из солнечного камня", englishName = "Sunstone Panther" } },
    [460] = { { item = 84101, basis = "drop", name = "Поводья большого экспедиционного яка", englishName = "Reins of the Grand Expedition Yak" } },
    [463] = { { item = 85262, basis = "drop", name = "Поводья янтарного скорпиона", englishName = "Reins of the Amber Scorpion" } },
    [466] = { { item = 85666, basis = "drop", name = "Поводья грозового нефритового облачного змея", englishName = "Reins of the Thundering Jade Cloud Serpent" } },
    [467] = { { item = 85785, basis = "drop", name = "Сумеречный дракон гладиатора Катаклизма", englishName = "Cataclysmic Gladiator's Twilight Drake" } },
    [469] = { { item = 87250, basis = "drop", name = "Ракета на обедненном кипарии", englishName = "Depleted-Kyparium Rocket" } },
    [470] = { { item = 87251, basis = "drop", name = "Геосинхронный вращатель мира", englishName = "Geosynchronous World Spinner" } },
    [473] = { { item = 87771, basis = "drop", rarityReward = true, name = "Поводья небесного ониксового облачного змея", englishName = "Reins of the Heavenly Onyx Cloud Serpent" } },
    [475] = { { item = 87774, basis = "drop", name = "Поводья небесного золотистого облачного змея", englishName = "Reins of the Heavenly Golden Cloud Serpent" } },
    [476] = { { item = 87775, basis = "drop", name = "Юй'лэй, дочь Нефритовой Змеи", englishName = "Yu'lei, Daughter of Jade" } },
    [478] = { { item = 87777, basis = "drop", rarityReward = true, name = "Поводья астрального облачного змея", englishName = "Reins of the Astral Cloud Serpent" } },
    [479] = { { item = 87781, basis = "drop", name = "Поводья лазурного ездового журавля", englishName = "Reins of the Azure Riding Crane" } },
    [480] = { { item = 87782, basis = "drop", name = "Поводья золотистого ездового журавля", englishName = "Reins of the Golden Riding Crane" } },
    [481] = { { item = 87783, basis = "drop", name = "Поводья королевского ездового журавля", englishName = "Reins of the Regal Riding Crane" } },
    [486] = { { item = 87788, basis = "drop", name = "Поводья серого ездового яка", englishName = "Reins of the Grey Riding Yak" } },
    [487] = { { item = 87789, basis = "drop", name = "Поводья белого ездового яка", englishName = "Reins of the Blonde Riding Yak" } },
    [488] = { { item = 87791, basis = "drop", rarityReward = true, name = "Поводья багрового водного долгонога", englishName = "Reins of the Crimson Water Strider" } },
    [492] = { { item = 91008, basis = "drop", name = "Поводья черной драконьей черепахи", englishName = "Reins of the Black Dragon Turtle" } },
    [493] = { { item = 91009, basis = "drop", name = "Поводья синей драконьей черепахи", englishName = "Reins of the Blue Dragon Turtle" } },
    [494] = { { item = 91005, basis = "drop", name = "Поводья бурой драконьей черепахи", englishName = "Reins of the Brown Dragon Turtle" } },
    [495] = { { item = 91006, basis = "drop", name = "Поводья лиловой драконьей черепахи", englishName = "Reins of the Purple Dragon Turtle" } },
    [496] = { { item = 91007, basis = "drop", name = "Поводья красной драконьей черепахи", englishName = "Reins of the Red Dragon Turtle" } },
    [497] = { { item = 91012, basis = "drop", name = "Поводья большой зеленой драконьей черепахи", englishName = "Reins of the Great Green Dragon Turtle" } },
    [498] = { { item = 91011, basis = "drop", name = "Поводья большой черной драконьей черепахи", englishName = "Reins of the Great Black Dragon Turtle" } },
    [499] = { { item = 91013, basis = "drop", name = "Поводья большой синей драконьей черепахи", englishName = "Reins of the Great Blue Dragon Turtle" } },
    [500] = { { item = 91014, basis = "drop", name = "Поводья большой бурой драконьей черепахи", englishName = "Reins of the Great Brown Dragon Turtle" } },
    [501] = { { item = 91015, basis = "drop", name = "Поводья большой лиловой драконьей черепахи", englishName = "Reins of the Great Purple Dragon Turtle" } },
    [503] = { { item = 89154, basis = "drop", name = "Поводья багрового пандаренского феникса", englishName = "Reins of the Crimson Pandaren Phoenix" } },
    [504] = { { item = 89304, basis = "drop", name = "Поводья грозового августейшего облачного змея", englishName = "Reins of the Thundering August Cloud Serpent" } },
    [505] = { { item = 89305, basis = "drop", name = "Поводья зеленого верхового тигра Шадо-Пан", englishName = "Reins of the Green Shado-Pan Riding Tiger" } },
    [506] = { { item = 89307, basis = "drop", name = "Поводья синего верхового тигра Шадо-Пан", englishName = "Reins of the Blue Shado-Pan Riding Tiger" } },
    [507] = { { item = 89306, basis = "drop", name = "Поводья красного верхового тигра Шадо-Пан", englishName = "Reins of the Red Shado-Pan Riding Tiger" } },
    [508] = { { item = 89362, basis = "drop", name = "Поводья бурого ездового козла", englishName = "Reins of the Brown Riding Goat" } },
    [509] = { { item = 89363, basis = "drop", name = "Диск красного парящего облака", englishName = "Disc of the Red Flying Cloud" } },
    [510] = { { item = 89390, basis = "drop", name = "Поводья белого ездового козла", englishName = "Reins of the White Riding Goat" } },
    [511] = { { item = 89391, basis = "drop", name = "Поводья черного ездового козла", englishName = "Reins of the Black Riding Goat" } },
    [515] = { { item = 89783, basis = "drop", rarityReward = true, name = "Седло сына Галеона", englishName = "Son of Galleon's Saddle" } },
    [517] = { { item = 90655, basis = "drop", rarityReward = true, name = "Поводья грозового рубинового облачного змея", englishName = "Reins of the Thundering Ruby Cloud Serpent" } },
    [518] = { { item = 90710, basis = "drop", name = "Поводья пепельного пандаренского феникса", englishName = "Reins of the Ashen Pandaren Phoenix" } },
    [519] = { { item = 90711, basis = "drop", name = "Поводья изумрудного пандаренского феникса", englishName = "Reins of the Emerald Pandaren Phoenix" } },
    [520] = { { item = 90712, basis = "drop", name = "Поводья лилового пандаренского феникса", englishName = "Reins of the Violet Pandaren Phoenix" } },
    [522] = { { item = 95416, basis = "drop", name = "Небесный голем", englishName = "Sky Golem" } },
    [526] = { { item = 93168, basis = "drop", name = "Величественный бронированный грифон", englishName = "Grand Armored Gryphon" } },
    [527] = { { item = 93169, basis = "drop", name = "Величественная бронированная виверна", englishName = "Grand Armored Wyvern" } },
    [531] = { { item = 93666, basis = "drop", rarityReward = true, name = "Порождение Хорридона", englishName = "Spawn of Horridon" } },
    [532] = { { item = 93671, basis = "drop", name = "Череп эфемерного скакуна", englishName = "Ghastly Charger's Skull" } },
    [533] = { { item = 94228, basis = "drop", rarityReward = true, name = "Поводья кобальтового доисторического дикорога", englishName = "Reins of the Cobalt Primordial Direhorn" } },
    [534] = { { item = 94230, npcs = { 69841 }, basis = "drop", rarityReward = true, name = "Поводья янтарного доисторического дикорога", englishName = "Reins of the Amber Primordial Direhorn" } },
    [535] = { { item = 94229, npcs = { 69769 }, basis = "drop", rarityReward = true, name = "Поводья сланцевого доисторического дикорога", englishName = "Reins of the Slate Primordial Direhorn" } },
    [536] = { { item = 94231, npcs = { 69842 }, basis = "drop", rarityReward = true, name = "Поводья нефритового доисторического дикорога", englishName = "Reins of the Jade Primordial Direhorn" } },
    [537] = { { item = 94290, basis = "drop", rarityReward = true, name = "Поводья древнего ящера цвета кости", englishName = "Reins of the Bone-White Primal Raptor" } },
    [538] = { { item = 94291, basis = "drop", rarityReward = true, name = "Поводья красного древнего ящера", englishName = "Reins of the Red Primal Raptor" } },
    [539] = { { item = 94292, basis = "drop", rarityReward = true, name = "Поводья черного древнего ящера", englishName = "Reins of the Black Primal Raptor" } },
    [540] = { { item = 94293, basis = "drop", rarityReward = true, name = "Поводья зеленого древнего ящера", englishName = "Reins of the Green Primal Raptor" } },
    [542] = { { item = 95057, basis = "drop", rarityReward = true, name = "Поводья грозового кобальтового облачного змея", englishName = "Reins of the Thundering Cobalt Cloud Serpent" } },
    [543] = { { item = 95059, basis = "drop", rarityReward = true, name = "Дитя Цзи-Кунь", englishName = "Clutch of Ji-Kun" } },
    [545] = { { item = 95564, basis = "drop", name = "Поводья золотистого древнего дикорога", englishName = "Reins of the Golden Primal Direhorn" } },
    [546] = { { item = 95565, basis = "drop", name = "Поводья багрового древнего дикорога", englishName = "Reins of the Crimson Primal Direhorn" } },
    [550] = { { item = 98405, basis = "drop", name = "Величественный мушан бойца", englishName = "Brawler's Burly Mushan Beast" } },
    [552] = { { item = 129922, basis = "drop", name = "Узда призрачного железного скакуна", englishName = "Bridle of the Ironbound Wraithcharger" } },
    [554] = { { item = 102514, basis = "drop", name = "Поводья яростного боевого саблезуба", englishName = "Reins of the Vicious Warsaber" } },
    [555] = { { item = 102533, basis = "drop", name = "Поводья яростного боевого коня-скелета", englishName = "Reins of the Vicious Skeletal Warhorse" } },
    [559] = { { item = 104253, basis = "drop", rarityReward = true, name = "Кор'кронский крушитель", englishName = "Kor'kron Juggernaut" } },
    [560] = { { item = 103638, basis = "drop", name = "Поводья пеплошкурого дикого мушана", englishName = "Reins of the Ashhide Mushan Beast" } },
    [561] = { { item = 104269, npcs = { 73167 }, basis = "drop", rarityReward = true, name = "Поводья грозового ониксового облачного змея", englishName = "Reins of the Thundering Onyx Cloud Serpent" } },
    [563] = { { item = 104326, basis = "drop", name = "Облачный змей бездушного гладиатора", englishName = "Grievous Gladiator's Cloud Serpent" } },
    [603] = { { item = 115363, basis = "drop", name = "Ползучий ковер", englishName = "Creeping Carpet" } },
    [608] = { { item = 116655, basis = "drop", name = "Толстошкурый утесопотам", englishName = "Witherhide Cliffstomper" } },
    [609] = { { item = 116656, basis = "drop", name = "Обученный ледяной копытень", englishName = "Trained Icehoof" } },
    [611] = { { item = 116658, npcs = { 95044, 95054, 95053, 95056 }, basis = "drop", rarityReward = true, name = "Тундровый ледяной копытень", englishName = "Tundra Icehoof" } },
    [612] = { { item = 116659, basis = "drop", name = "Самец-кровокопыт", englishName = "Bloodhoof Bull" } },
    [613] = { { item = 116660, basis = "drop", rarityReward = true, name = "Разрушитель-железноног", englishName = "Ironhoof Destroyer" } },
    [614] = { { item = 116661, basis = "drop", name = "Пятнистый лугопотам", englishName = "Mottled Meadowstomper" } },
    [616] = { { item = 116663, basis = "drop", rarityReward = true, name = "Темный жемчужношкурый элекк", englishName = "Shadowhide Pearltusk" } },
    [617] = { { item = 116664, basis = "drop", name = "Пыльный камнешкур", englishName = "Dusty Rockhide" } },
    [618] = { { item = 116665, basis = "drop", name = "Бронированный железнобивень", englishName = "Armored Irontusk" } },
    [619] = { { item = 116666, basis = "drop", name = "Закованный в вороненую сталь боевой вепрь", englishName = "Blacksteel Battleboar" } },
    [620] = { { item = 116667, basis = "drop", name = "Камнеклыкий боевой вепрь", englishName = "Rocktusk Battleboar" } },
    [622] = { { item = 116669, npcs = { 95044, 95054, 95053, 95056 }, basis = "drop", rarityReward = true, name = "Бронированный шипастый кабан", englishName = "Armored Razorback" } },
    [624] = { { item = 116671, basis = "drop", rarityReward = true, name = "Дикий кровоклык", englishName = "Wild Goretusk" } },
    [625] = { { item = 116672, basis = "drop", name = "Одомашненный шипастый кабан", englishName = "Domesticated Razorback" } },
    [626] = { { item = 116673, basis = "drop", rarityReward = true, name = "Огромный хладнорылый вепрь", englishName = "Giant Coldsnout" } },
    [627] = { { item = 116674, basis = "drop", name = "Огромный сероклык", englishName = "Great Greytusk" } },
    [630] = { { item = 116767, basis = "drop", name = "Сапфировое речное чудище", englishName = "Sapphire Riverbeast" } },
    [632] = { { item = 116768, basis = "drop", name = "Мохошкурый грязеплав", englishName = "Mosshide Riverwallow" } },
    [633] = { { item = 137575, basis = "drop", rarityReward = true, name = "Злодейское ядро адского пламени", englishName = "Fiendish Hellfire Core" } },
    [634] = { { item = 116771, basis = "drop", rarityReward = true, name = "Солнечный ястреб пиков", englishName = "Solar Spirehawk" } },
    [635] = { { item = 116772, basis = "drop", name = "Тенегривый скакун", englishName = "Shadowmane Charger" } },
    [636] = { { item = 116773, basis = "drop", name = "Быстрый ветробег", englishName = "Swift Breezestrider" } },
    [638] = { { item = 116775, basis = "drop", name = "Самец ветробега", englishName = "Breezestrider Stallion" } },
    [639] = { { item = 116776, basis = "drop", name = "Бледный шипоед", englishName = "Pale Thorngrazer" } },
    [640] = { { item = 116777, basis = "drop", name = "Яростный боевой баран", englishName = "Vicious War Ram" } },
    [641] = { { item = 116778, basis = "drop", name = "Яростный боевой ящер", englishName = "Vicious War Raptor" } },
    [642] = { { item = 116779, basis = "drop", rarityReward = true, name = "Закованный в броню гарн", englishName = "Garn Steelmaw" } },
    [643] = { { item = 116780, npcs = { 95044, 95054, 95053, 95056 }, basis = "drop", rarityReward = true, name = "Лютоклык клана Песни Войны", englishName = "Warsong Direfang" } },
    [645] = { { item = 116782, basis = "drop", name = "Закованный в броню боевой волк", englishName = "Ironside Warwolf" } },
    [648] = { { item = 116785, basis = "drop", name = "Быстрый северный волк", englishName = "Swift Frostwolf" } },
    [649] = { { item = 116786, basis = "drop", rarityReward = true, name = "Дымчатый лютый волк", englishName = "Smoky Direwolf" } },
    [650] = { { item = 108883, basis = "drop", name = "Упряжь ездового животного", englishName = "Riding Harness" } },
    [652] = { { item = 116789, basis = "drop", name = "Мегацикл чемпиона", englishName = "Champion's Treadblade" } },
    [655] = { { item = 116792, basis = "drop", name = "Солнечношкурый малый гронн", englishName = "Sunhide Gronnling" } },
    [656] = { { item = 137573, basis = "drop", rarityReward = true, name = "Поводья ллотиенского хищника", englishName = "Reins of the Llothien Prowler" } },
    [657] = { { item = 116794, npcs = { 81001 }, basis = "drop", rarityReward = true, name = "Воющий в ночи гарн", englishName = "Garn Nighthowl" } },
    [663] = { { item = 137570, basis = "drop", name = "Кокон кровавого клыка", englishName = "Bloodfang Cocoon" } },
    [682] = { { item = 121815, basis = "drop", name = "Коготь Бездны Темной Звезды", englishName = "Voidtalon of the Dark Star" } },
    [751] = { { item = 123890, basis = "drop", rarityReward = true, name = "Аннигилятор из оскверненной стали", englishName = "Felsteel Annihilator" } },
    [753] = { { item = 123974, basis = "drop", name = "Поводья оскверненного грознокрыла", englishName = "Reins of the Corrupted Dreadwing" } },
    [755] = { { item = 124089, basis = "drop", name = "Яростный боевой механодолгоног", englishName = "Vicious War Mechanostrider" } },
    [756] = { { item = 124540, basis = "drop", name = "Яростный боевой кодо", englishName = "Vicious War Kodo" } },
    [762] = { { item = 128311, basis = "drop", name = "Малый гронн клана Черного Кулака", englishName = "Coalfist Gronnling" } },
    [765] = { { item = 128481, basis = "drop", rarityReward = true, name = "Щетинистый адский вепрь", englishName = "Bristling Hellboar" } },
    [768] = { { item = 128527, basis = "drop", name = "Скверносвин-смертоклык", englishName = "Deathtusk Felboar" } },
    [769] = { { item = 128671, basis = "drop", rarityReward = true, name = "Прислужник Ворчуна", englishName = "Minion of Grumpus" } },
    [778] = { { item = 129923, basis = "drop", name = "Поводья затмевающего солнце дракондора", englishName = "Reins of the Eclipse Dragonhawk" } },
    [779] = { { item = 131734, basis = "drop", name = "Дух Эче'ро", englishName = "Spirit of Eche'ro" } },
    [781] = { { item = 133543, basis = "drop", rarityReward = true, name = "Поводья попирателя времен из рода Бесконечности", englishName = "Reins of the Infinite Timereaver" } },
    [791] = { { item = 137574, basis = "drop", rarityReward = true, name = "Живое ядро инфернала", englishName = "Living Infernal Core" } },
    [797] = { { item = 137686, basis = "drop", name = "Упряжь закованного в сталь пожирателя", englishName = "Steelbound Harness" } },
    [800] = { { item = 138811, basis = "drop", name = "Морской донный падальщик", englishName = "Brinedeep Bottom-Feeder" } },
    [803] = { { item = 186479, basis = "drop", name = "Танатокрыл искусной работы", englishName = "Mastercraft Gravewing" } },
    [838] = { { item = 138201, basis = "drop", name = "Обитатель глубин", englishName = "Fathom Dweller" } },
    [841] = { { item = 140353, basis = "drop", name = "Яростный боевой гилнеасский конь", englishName = "Vicious Gilnean Warhorse" } },
    [842] = { { item = 140354, basis = "drop", name = "Яростный боевой трицикл", englishName = "Vicious War Trike" } },
    [843] = { { item = 140348, basis = "drop", name = "Яростный крылобег", englishName = "Vicious Warstrider" } },
    [844] = { { item = 140350, basis = "drop", name = "Яростный боевой элекк", englishName = "Vicious War Elekk" } },
    [847] = { { item = 141713, basis = "drop", name = "Аркадийская боевая черепаха", englishName = "Arcadian War Turtle" } },
    [854] = { { item = 129962, basis = "drop", name = "Упряжь ездового старорога", englishName = "Elderhorn Riding Harness" } },
    [855] = { { item = 142398, basis = "drop", name = "Скат Темной воды", englishName = "Darkwater Skate" } },
    [870] = { { item = 142226, basis = "drop", name = "Призыв яростного звероястреба", englishName = "Trust of a Fierce Wolfhawk" } },
    [872] = { { item = 142228, basis = "drop", name = "Призыв лютого звероястреба", englishName = "Trust of a Dire Wolfhawk" } },
    [873] = { { item = 142234, basis = "drop", name = "Яростный боевой медведь", englishName = "Vicious War Bear" } },
    [874] = { { item = 142235, basis = "drop", name = "Яростный боевой медведь", englishName = "Vicious War Bear" } },
    [875] = { { item = 142236, npcs = { 114262 }, basis = "drop", rarityReward = true, name = "Вечные поводья Полночи", englishName = "Midnight's Eternal Reins" } },
    [876] = { { item = 142237, basis = "drop", name = "Яростный боевой лев", englishName = "Vicious War Lion" } },
    [877] = { { item = 142369, basis = "drop", name = "Палевый крылобег", englishName = "Ivory Hawkstrider" } },
    [878] = { { item = 142403, basis = "drop", name = "Величественный василиск бойца", englishName = "Brawler's Burly Basilisk" } },
    [882] = { { item = 142437, basis = "drop", name = "Яростный боевой скорпион", englishName = "Vicious War Scorpion" } },
    [883] = { { item = 142552, npcs = { 114895 }, basis = "drop", rarityReward = true, name = "Пылающий угольный змей", englishName = "Smoldering Ember Wyrm" } },
    [889] = { { item = 143492, basis = "drop", name = "Угольно-черные поводья темного предвестника", englishName = "Midnight Black Reins of Dark Portent" } },
    [890] = { { item = 143491, basis = "drop", name = "Ядовитые поводья темного предвестника", englishName = "Mephitic Reins of Dark Portent" } },
    [891] = { { item = 143490, basis = "drop", name = "Кровавые поводья темного предвестника", englishName = "Bloody Reins of Dark Portent" } },
    [892] = { { item = 143503, basis = "drop", name = "Грубые поводья мстительного скакуна", englishName = "Harsh Reins of the Vengeful Charger" } },
    [893] = { { item = 143504, basis = "drop", name = "Крепкие поводья бдительного скакуна", englishName = "Stoic Reins of the Vigilant Charger" } },
    [894] = { { item = 143505, basis = "drop", name = "Расписные поводья доблестного скакуна", englishName = "Heraldic Reins of the Valorous Charger" } },
    [899] = { { item = 143643, basis = "drop", rarityReward = true, name = "Червь бездны", englishName = "Abyss Worm" } },
    [900] = { { item = 143648, basis = "drop", name = "Яростная боевая черепаха", englishName = "Vicious War Turtle" } },
    [901] = { { item = 143649, basis = "drop", name = "Яростная боевая черепаха", englishName = "Vicious War Turtle" } },
    [905] = { { item = 143764, basis = "drop", rarityReward = true, name = "Сотканный силой ковер-самолет", englishName = "Leywoven Flying Carpet" } },
    [906] = { { item = 152843, basis = "drop", rarityReward = true, name = "Темный манаскат", englishName = "Darkspore Mana Ray" } },
    [926] = { { item = 161773, basis = "drop", name = "Поводья алебастровой гиены", englishName = "Reins of the Alabaster Hyena" } },
    [928] = { { item = 163576, npcs = { 128682, 123774, 136191, 134429, 129778, 134427, 129652, 134560, 134103, 128678, 123773, 134559, 123775, 128749, 127406, 122746, 123864, 136545, 122782, 123863 }, basis = "drop", rarityReward = true, name = "Пойманный дюнный падальщик", englishName = "Captured Dune Scavenger" } },
    [930] = { { item = 143637, basis = "drop", name = "Адские поводья серного скакуна гнева", englishName = "Hellblazing Reins of the Brimstone Wrathsteed" } },
    [931] = { { item = 142233, basis = "drop", name = "Темные поводья проклятого скакуна гнева", englishName = "Shadowy Reins of the Accursed Wrathsteed" } },
    [932] = { { item = 152788, basis = "drop", name = "Экзоскелет озаренных", englishName = "Lightforged Warframe" } },
    [939] = { { item = 152791, basis = "drop", name = "Поводья чернорогого аргусского скитальца", englishName = "Reins of the Sable Ruinstrider" } },
    [941] = { { item = 147807, basis = "drop", rarityReward = true, name = "Старорог Крутогорья", englishName = "Highmountain Elderhorn" } },
    [942] = { { item = 147804, basis = "drop", rarityReward = true, name = "Дикий сноходец", englishName = "Wild Dreamrunner" } },
    [943] = { { item = 147806, basis = "drop", rarityReward = true, name = "Тучекрылый гиппогриф", englishName = "Cloudwing Hippogryph" } },
    [944] = { { item = 147805, basis = "drop", rarityReward = true, name = "Штормокрыл валарьяров", englishName = "Valarjar Stormwing" } },
    [945] = { { item = 152870, basis = "drop", name = "Яростный боевой лис", englishName = "Vicious War Fox" } },
    [946] = { { item = 152869, basis = "drop", name = "Яростный боевой лис", englishName = "Vicious War Fox" } },
    [947] = { { item = 147835, basis = "drop", name = "Мозговой червь любителя загадок", englishName = "Riddler's Mind-Worm" } },
    [954] = { { item = 152789, basis = "drop", rarityReward = true, name = "Укрощенный ур'зул", englishName = "Shackled Ur'zul" } },
    [955] = { { item = 152790, npcs = { 127288 }, basis = "drop", rarityReward = true, name = "Злобное отродье", englishName = "Vile Fiend" } },
    [956] = { { item = 163575, npcs = { 126888, 126187, 133077, 122239, 127919, 120607, 136639, 127224, 136293, 133279, 133063, 128734, 127928, 120606, 124547, 124688 }, basis = "drop", rarityReward = true, name = "Поводья дрессированного кровососа", englishName = "Reins of a Tamed Bloodfeaster" } },
    [958] = { { item = 161664, basis = "drop", name = "Поводья призрачного террокрыла", englishName = "Reins of the Spectral Pterrorwing" } },
    [961] = { { item = 151623, basis = "drop", name = "Осознанный кошмар", englishName = "Lucid Nightmare" } },
    [962] = { { item = 153485, basis = "drop", name = "Дриблежабль Новолуния", englishName = "Darkmoon Dirigible" } },
    [964] = { { item = 152794, basis = "drop", name = "Поводья аметистового аргусского скитальца", englishName = "Reins of the Amethyst Ruinstrider" } },
    [965] = { { item = 152797, basis = "drop", name = "Поводья лазурного аргусского скитальца", englishName = "Reins of the Cerulean Ruinstrider" } },
    [966] = { { item = 152795, basis = "drop", name = "Поводья бериллового аргусского скитальца", englishName = "Reins of the Beryl Ruinstrider" } },
    [967] = { { item = 152796, basis = "drop", name = "Поводья коричневого аргусского скитальца", englishName = "Reins of the Umber Ruinstrider" } },
    [968] = { { item = 152793, basis = "drop", name = "Поводья каштанового аргусского скитальца", englishName = "Reins of the Russet Ruinstrider" } },
    [970] = { { item = 152814, npcs = { 126852 }, basis = "drop", rarityReward = true, name = "Обезумевший скакун хаоса", englishName = "Maddened Chaosrunner" } },
    [971] = { { item = 152816, basis = "drop", rarityReward = true, name = "Огнедышащая гончая из Анторуса", englishName = "Antoran Charhound" } },
    [973] = { { item = 152844, npcs = { 126867 }, basis = "drop", rarityReward = true, name = "Сияющий манаскат", englishName = "Lambent Mana Ray" } },
    [974] = { { item = 152842, basis = "drop", rarityReward = true, name = "Пурпурный манаскат", englishName = "Vibrant Mana Ray" } },
    [975] = { { item = 152841, basis = "drop", rarityReward = true, name = "Манаскат сияющей Скверны", englishName = "Felglow Mana Ray" } },
    [976] = { { item = 152840, basis = "drop", rarityReward = true, name = "Мерцающий манаскат", englishName = "Scintillating Mana Ray" } },
    [979] = { { item = 152905, npcs = { 122958 }, basis = "drop", rarityReward = true, name = "Багровый рабоглот", englishName = "Crimson Slavermaw" } },
    [980] = { { item = 152904, npcs = { 126912 }, basis = "drop", rarityReward = true, name = "Кислотный изрыгатель", englishName = "Acid Belcher" } },
    [981] = { { item = 152903, npcs = { 126040, 126199 }, basis = "drop", rarityReward = true, name = "Желчнозубый костеглод", englishName = "Biletooth Gnasher" } },
    [982] = { { item = 152912, basis = "drop", rarityReward = true, name = "Прудовый крапивник", englishName = "Pond Nettle" } },
    [983] = { { item = 153042, basis = "drop", rarityReward = true, name = "Великолепный сквернопотам", englishName = "Glorious Felcrusher" } },
    [984] = { { item = 153043, basis = "drop", rarityReward = true, name = "Благословленный сквернопотам", englishName = "Blessed Felcrusher" } },
    [985] = { { item = 153044, basis = "drop", rarityReward = true, name = "Мстительный сквернопотам", englishName = "Avenging Felcrusher" } },
    [993] = { { item = 163586, basis = "drop", rarityReward = true, name = "Чирик", englishName = "Squawks" } },
    [994] = { { item = 233242, basis = "drop", name = "Синий морской попугай", englishName = "Royal Seafeather" } },
    [995] = { { item = 159842, npcs = { 126983 }, basis = "drop", rarityReward = true, name = "Любимые печеньки Живца", englishName = "Sharkbait's Favorite Crackers" } },
    [999] = { { item = 153594, basis = "drop", name = "Везделет \"Скивиллаг\"", englishName = "Xiwyllag ATV" } },
    [1010] = { { item = 161911, basis = "drop", name = "Поводья адмиралтейского скакуна", englishName = "Reins of the Admiralty Stallion" } },
    [1012] = { { item = 163183, basis = "drop", name = "Зеленый болотный прыгун", englishName = "Green Marsh Hopper" } },
    [1015] = { { item = 161912, basis = "drop", name = "Поводья серого в яблоках скакуна", englishName = "Reins of the Dapple Gray" } },
    [1016] = { { item = 161910, basis = "drop", name = "Поводья дымчатого жеребца", englishName = "Reins of the Smoky Charger" } },
    [1018] = { { item = 163574, npcs = { 131534, 133892, 133889, 141642, 131519, 137134, 133736, 131530, 131529 }, basis = "drop", rarityReward = true, name = "Изжеванная уздечка испуганного мула", englishName = "Chewed-On Reins of the Terrified Pack Mule" } },
    [1019] = { { item = 163573, npcs = { 129750, 131646, 135585, 138167, 138332, 141143, 137202, 138168, 130641, 131166, 138226, 130897, 135584, 140209, 137893, 138170, 137156, 130006, 131404, 136158, 130039, 132226, 138340, 137155, 130531 }, basis = "drop", rarityReward = true, name = "Уздечка Златогривки", englishName = "Goldenmane's Reins" } },
    [1025] = { { item = 156798, basis = "drop", name = "Коллективный разум", englishName = "The Hivemind" } },
    [1026] = { { item = 163121, basis = "drop", name = "Норовистый боевой василиск", englishName = "Vicious War Basilisk" } },
    [1027] = { { item = 163122, basis = "drop", name = "Норовистый боевой василиск", englishName = "Vicious War Basilisk" } },
    [1028] = { { item = 161134, basis = "drop", name = "Шефовозка-2", englishName = "Mecha-Mogul Mk2" } },
    [1039] = { { item = 163042, basis = "drop", name = "Поводья могучего вьючного брутозавра", englishName = "Reins of the Mighty Caravan Brutosaur" } },
    [1040] = { { item = 159921, basis = "drop", rarityReward = true, name = "Мумифицированный череп ящера", englishName = "Mummified Raptor Skull" } },
    [1042] = { { item = 166745, basis = "drop", name = "Илокрылый альбатрос", englishName = "Siltwing Albatross" } },
    [1045] = { { item = 163124, basis = "drop", name = "Норовистый боевой копытень", englishName = "Vicious War Clefthoof" } },
    [1050] = { { item = 163123, basis = "drop", name = "Яростное боевое речное чудище", englishName = "Vicious War Riverbeast" } },
    [1053] = { { item = 160829, basis = "drop", rarityReward = true, name = "Упряжь крога из Подгнилья", englishName = "Underrot Crawg Harness" } },
    [1057] = { { item = 161479, basis = "drop", name = "Назжатарский кровозмей", englishName = "Nazjatar Blood Serpent" } },
    [1058] = { { item = 161665, basis = "drop", name = "Поводья кобальтового терродактиля", englishName = "Reins of the Cobalt Pterrordax" } },
    [1059] = { { item = 161666, basis = "drop", name = "Поводья пойманного болотного охотника", englishName = "Reins of the Captured Swampstalker" } },
    [1060] = { { item = 161667, basis = "drop", name = "Поводья вол'дунского дюнобрюха", englishName = "Reins of the Voldunai Dunescraper" } },
    [1061] = { { item = 161774, basis = "drop", name = "Поводья экспедиционного кровавого роевика", englishName = "Reins of the Expedition Bloodswarmer" } },
    [1062] = { { item = 161908, basis = "drop", name = "Поводья сумеречного грифона Уэйкрестов", englishName = "Reins of the Dusky Waycrest Gryphon" } },
    [1063] = { { item = 161909, basis = "drop", name = "Поводья патрульного грифона долины Штормов", englishName = "Reins of the Stormsong Coastwatcher" } },
    [1064] = { { item = 161879, basis = "drop", name = "Поводья морского разведчика Праудмуров", englishName = "Reins of the Proudmoore Sea Scout" } },
    [1166] = { { item = 163131, basis = "drop", rarityReward = true, name = "Скат Великого моря", englishName = "Great Sea Ray" } },
    [1169] = { { item = 163585, basis = "drop", rarityReward = true, name = "Медуза-волнолов", englishName = "Surf Jelly" } },
    [1173] = { { item = 163578, requiresHorde = true, npcs = { 142739 }, basis = "drop", rarityReward = true, name = "Объезженный нагорный мустанг", englishName = "Broken Highland Mustang" } },
    [1174] = { { item = 163579, requiresAlliance = true, npcs = { 142741 }, basis = "drop", rarityReward = true, name = "Нагорный мустанг", englishName = "Highland Mustang" } },
    [1175] = { { item = 163584, basis = "drop", rarityReward = true, name = "Сумеречный мститель", englishName = "Twilight Avenger" } },
    [1176] = { { item = 163583, basis = "drop", rarityReward = true, name = "Крепкорогий скальный прыгун", englishName = "Craghorn Chasm-Leaper" } },
    [1178] = { { item = 163582, basis = "drop", rarityReward = true, name = "Бессмертная гончая Циньшо", englishName = "Qinsho's Eternal Hound" } },
    [1179] = { { item = 163589, basis = "drop", name = "Поводья бледношкурого дикорога", englishName = "Reins of the Palehide Direhorn" } },
    [1180] = { { item = 163644, npcs = { 142709 }, basis = "drop", rarityReward = true, name = "Стремительный ящер-альбинос", englishName = "Swift Albino Raptor" } },
    [1182] = { { item = 163646, npcs = { 142423 }, basis = "drop", rarityReward = true, name = "Ослик", englishName = "Lil' Donkey" } },
    [1183] = { { item = 163645, npcs = { 142437 }, basis = "drop", rarityReward = true, name = "Головокуска", englishName = "Skullripper" } },
    [1185] = { { item = 163706, npcs = { 142692 }, basis = "drop", rarityReward = true, name = "Лютокрыл племени Сухокожих", englishName = "Witherbark Direwing" } },
    [1194] = { { item = 173714, basis = "drop", name = "Яростный белый боевой саблезуб", englishName = "Vicious White Warsaber" } },
    [1195] = { { item = 165019, basis = "drop", name = "Яростный черный боевой саблезуб", englishName = "Vicious Black Warsaber" } },
    [1196] = { { item = 165020, basis = "drop", name = "Яростный черный конь погибели", englishName = "Vicious Black Bonesteed" } },
    [1197] = { { item = 173713, basis = "drop", name = "Яростный белый конь погибели", englishName = "Vicious White Bonesteed" } },
    [1199] = { { item = 166438, requiresAlliance = true, npcs = { 149652 }, basis = "drop", rarityReward = true, name = "Медведь в клетке", englishName = "Caged Bear" }, { item = 166428, requiresHorde = true, npcs = { 149660 }, basis = "drop", rarityReward = true, name = "Чернолап", englishName = "Blackpaw" } },
    [1200] = { { item = 166432, npcs = { 148787 }, basis = "drop", rarityReward = true, name = "Химера из Ясеневого леса", englishName = "Ashenvale Chimaera" } },
    [1201] = { { item = 166433, basis = "drop", name = "Испуганный кодо", englishName = "Frightened Kodo" } },
    [1203] = { { item = 166803, requiresHorde = true, npcs = { 148037 }, basis = "drop", rarityReward = true, name = "Темный ночной саблезуб", englishName = "Umber Nightsaber" }, { item = 166434, requiresAlliance = true, npcs = { 147701 }, basis = "drop", rarityReward = true, name = "Пойманный темный ночной саблезуб", englishName = "Captured Umber Nightsaber" } },
    [1204] = { { item = 166436, basis = "drop", name = "Песчаный ночной саблезуб", englishName = "Sandy Nightsaber" } },
    [1205] = { { item = 166437, requiresAlliance = true, npcs = { 149655 }, basis = "drop", rarityReward = true, name = "Пойманный калдорайский ночной саблезуб", englishName = "Captured Kaldorei Nightsaber" }, { item = 166435, requiresHorde = true, npcs = { 149663 }, basis = "drop", rarityReward = true, name = "Калдорайский ночной саблезуб", englishName = "Kaldorei Nightsaber" } },
    [1206] = { { item = 166442, basis = "drop", name = "Синий болотный прыгун", englishName = "Blue Marsh Hopper" } },
    [1207] = { { item = 166443, basis = "drop", name = "Желтый болотный прыгун", englishName = "Yellow Marsh Hopper" } },
    [1208] = { { item = 166471, basis = "drop", name = "Солоноводный морской конек", englishName = "Saltwater Seahorse" } },
    [1209] = { { item = 166470, basis = "drop", rarityReward = true, name = "Камнешкурый старорог", englishName = "Stonehide Elderhorn" } },
    [1210] = { { item = 166469, basis = "drop", name = "Кровожадный грознокрыл", englishName = "Bloodthirsty Dreadwing" } },
    [1211] = { { item = 166468, basis = "drop", rarityReward = true, name = "Напившийся крови охотник", englishName = "Bloodgorged Hunter" } },
    [1212] = { { item = 166467, basis = "drop", rarityReward = true, name = "Островной дракон из стаи Громовой Чешуи", englishName = "Island Thunderscale" } },
    [1213] = { { item = 166466, basis = "drop", rarityReward = true, name = "Оживленный скакун", englishName = "Risen Mare" } },
    [1214] = { { item = 166465, basis = "drop", name = "Лазурепанцирный кролуск", englishName = "Azureshell Krolusk" } },
    [1215] = { { item = 166464, basis = "drop", name = "Рубинопанцирный кролуск", englishName = "Rubyshell Krolusk" } },
    [1216] = { { item = 166463, basis = "drop", name = "Лунопард жрицы", englishName = "Priestess' Moonsaber" } },
    [1217] = { { item = 166518, basis = "drop", rarityReward = true, name = "ГМЖС", englishName = "G.M.O.D." } },
    [1219] = { { item = 166705, basis = "drop", rarityReward = true, name = "Ледяной шквал", englishName = "Glacial Tidestorm" } },
    [1227] = { { item = 168830, basis = "drop", name = "Воздушное судно R-21/X", englishName = "Aerial Unit R-21/X" } },
    [1229] = { { item = 168823, npcs = { 154342, 151934 }, basis = "drop", rarityReward = true, name = "Ржавый механопаук", englishName = "Rusty Mechanocrawler" } },
    [1230] = { { item = 167170, basis = "drop", name = "Скат-волнорез Освобожденных", englishName = "Unshackled Waveray" } },
    [1231] = { { item = 167167, basis = "drop", name = "Скат-волнорез анкоа", englishName = "Ankoan Waveray" } },
    [1237] = { { item = 169198, basis = "drop", rarityReward = true, name = "Королевский морской варан", englishName = "Royal Snapdragon" } },
    [1239] = { { item = 167751, basis = "drop", name = "Лазерная указка для механокота", englishName = "Mechanocat Laser Pointer" } },
    [1242] = { { item = 167894, basis = "drop", name = "Железнобивень Повелителя Зверей", englishName = "Beastlord's Irontusk" } },
    [1243] = { { item = 167895, basis = "drop", name = "Боевой волк Повелителя Зверей", englishName = "Beastlord's Warwolf" } },
    [1248] = { { item = 168370, npcs = { 152182 }, basis = "drop", rarityReward = true, name = "Ржавые ключи от \"Свалочного скитальца\"", englishName = "Rusted Keys to the Junkheap Drifter" } },
    [1250] = { { item = 174842, npcs = { 138794 }, basis = "drop", rarityReward = true, name = "Немного отсыревшая куча меха", englishName = "Slightly Damp Pile of Fur" } },
    [1252] = { { item = 168826, npcs = { 150190 }, basis = "drop", rarityReward = true, name = "Мехагонский миротворец", englishName = "Mechagon Peacekeeper" } },
    [1254] = { { item = 168829, basis = "drop", name = "Ржавоболтский резистор", englishName = "Rustbolt Resistor" } },
    [1257] = { { item = 169163, npcs = { 152290 }, basis = "drop", rarityReward = true, name = "Бесшумный скат", englishName = "Silent Glider" } },
    [1258] = { { item = 169201, basis = "drop", name = "Чудний", englishName = "Fabious" } },
    [1259] = { { item = 233243, basis = "drop", name = "Серебряный бурунный конек", englishName = "Silver Tidestallion" } },
    [1260] = { { item = 169202, basis = "drop", name = "Багровый бурунный конек", englishName = "Crimson Tidestallion" } },
    [1262] = { { item = 169203, basis = "drop", name = "Чернильный конек", englishName = "Inkscale Deepseeker" } },
    [1293] = { { item = 174872, basis = "drop", rarityReward = true, name = "Всевидец из Ни'алоты", englishName = "Ny'alotha Allseer" } },
    [1297] = { { item = 173887, npcs = { 157153 }, basis = "drop", rarityReward = true, name = "Дитя Ха-Ли", englishName = "Clutch of Ha-Li" } },
    [1298] = { { item = 180581, npcs = { 166679 }, basis = "drop", rarityReward = true, name = "Гаргон Сокрушитель Надежд", englishName = "Hopecrusher Gargon" } },
    [1299] = { { item = 180948, basis = "drop", name = "Боевой гаргон Вредник", englishName = "Battle Gargon Vrednic" } },
    [1302] = { { item = 180263, basis = "drop", name = "Рунический олень светлых грез", englishName = "Dreamlight Runestag" } },
    [1303] = { { item = 180721, basis = "drop", name = "Зачарованный олень светлых грез", englishName = "Enchanted Dreamlight Runestag" } },
    [1304] = { { item = 184167, npcs = { 174861 }, basis = "drop", rarityReward = true, name = "Верный Утробе ловец душ", englishName = "Mawsworn Soulhunter" } },
    [1305] = { { item = 183052, basis = "drop", name = "Твердоспин из Темного лабиринта", englishName = "Darkwarren Hardshell" } },
    [1306] = { { item = 180728, basis = "drop", name = "Быстрая чернокопытная лошадь", englishName = "Swift Gloomhoof" } },
    [1307] = { { item = 180773, basis = "drop", name = "Солнечный Танцор", englishName = "Sundancer" } },
    [1309] = { { item = 183617, basis = "drop", name = "Скрежещущий анимаклещ", englishName = "Chittering Animite" } },
    [1310] = { { item = 180461, npcs = { 165290 }, basis = "drop", rarityReward = true, name = "Ужасающий грознокрыл", englishName = "Horrid Dredwing" } },
    [1311] = { { item = 174752, basis = "drop", name = "Палевый облачный змей", englishName = "Ivory Cloud Serpent" } },
    [1313] = { { item = 174649, basis = "drop", name = "Боевой змей клана Раджани", englishName = "Rajani Warserpent" } },
    [1314] = { { item = 174641, npcs = { 157134 }, basis = "drop", rarityReward = true, name = "Поводья дракона Четырех Ветров", englishName = "Reins of the Drake of the Four Winds" } },
    [1315] = { { item = 174653, npcs = { 160708 }, basis = "drop", rarityReward = true, name = "Письмоед", englishName = "Mail Muncher" } },
    [1317] = { { item = 174753, npcs = { 157146 }, basis = "drop", rarityReward = true, name = "Пустынный мародер", englishName = "Waste Marauder" } },
    [1318] = { { item = 174754, basis = "drop", name = "Ужас небес Скитальцев Пустыни", englishName = "Wastewander Skyterror" } },
    [1319] = { { item = 174769, npcs = { 162147 }, basis = "drop", rarityReward = true, name = "Злобный трутень", englishName = "Malevolent Drone" } },
    [1321] = { { item = 174770, basis = "drop", name = "Зловредный роевик", englishName = "Wicked Swarmer" } },
    [1327] = { { item = 174841, npcs = { 157160 }, basis = "drop", rarityReward = true, name = "Верная гончая Жэня", englishName = "Ren's Stalwart Hound" } },
    [1328] = { { item = 174840, npcs = { 157466 }, basis = "drop", rarityReward = true, name = "Синьлао", englishName = "Xinlao" } },
    [1332] = { { item = 180748, basis = "drop", name = "Шелковистый мерцающий мотылек", englishName = "Silky Shimmermoth" } },
    [1350] = { { item = 182081, basis = "drop", rarityReward = true, name = "Поводья колоссального когтевателя", englishName = "Reins of the Colossal Slaughterclaw" } },
    [1354] = { { item = 180413, basis = "drop", name = "Тенелиственный рунический олень", englishName = "Shadeleaf Runestag" } },
    [1355] = { { item = 180414, basis = "drop", name = "Рунический олень пробудителя", englishName = "Wakener's Runestag" } },
    [1356] = { { item = 180415, basis = "drop", name = "Зиморожденный рунический олень", englishName = "Winterborn Runestag" } },
    [1357] = { { item = 180722, basis = "drop", name = "Зачарованный тенелиственный олень", englishName = "Enchanted Shadeleaf Runestag" } },
    [1358] = { { item = 180723, basis = "drop", name = "Зачарованный олень пробудителя", englishName = "Enchanted Wakener's Runestag" } },
    [1359] = { { item = 180724, basis = "drop", name = "Зачарованный зиморожденный олень", englishName = "Enchanted Winterborn Runestag" } },
    [1360] = { { item = 180727, basis = "drop", name = "Мерцающий туманный бегун", englishName = "Shimmermist Runner" } },
    [1361] = { { item = 180729, basis = "drop", name = "Сумеречный арденвельдский мотылек", englishName = "Duskflutter Ardenmoth" } },
    [1362] = { { item = 180725, basis = "drop", name = "Иглобрюх-древоточец", englishName = "Spinemaw Gladechewer" } },
    [1364] = { { item = 182077, basis = "drop", name = "Боевой таурал", englishName = "War-Bred Tauralus" } },
    [1365] = { { item = 182076, basis = "drop", name = "Зачумленный таурал", englishName = "Plaguerot Tauralus" } },
    [1366] = { { item = 182075, npcs = { 162586 }, basis = "drop", rarityReward = true, name = "Костекопытный таурал", englishName = "Bonehoof Tauralus" } },
    [1368] = { { item = 181822, basis = "drop", name = "Поводья бронированного боевого таурала", englishName = "Armored War-Bred Tauralus" } },
    [1369] = { { item = 181821, basis = "drop", name = "Бронированный зачумленный таурал", englishName = "Armored Plaguerot Tauralus" } },
    [1370] = { { item = 181815, npcs = { 168147 }, basis = "drop", rarityReward = true, name = "Бронированный костекопытный таурал", englishName = "Armored Bonehoof Tauralus" } },
    [1372] = { { item = 182085, npcs = { 162819 }, basis = "drop", rarityReward = true, name = "Обугленный кровобивень", englishName = "Blisterback Bloodtusk" } },
    [1373] = { { item = 182084, npcs = { 162690 }, basis = "drop", rarityReward = true, name = "Кровоспин", englishName = "Gorespine" } },
    [1374] = { { item = 182083, basis = "drop", name = "Черепосвин Косторуба", englishName = "Bonecleaver's Skullboar" } },
    [1375] = { { item = 182082, basis = "drop", name = "Мрачный кровобивень", englishName = "Lurid Bloodtusk" } },
    [1376] = { { item = 181316, basis = "drop", name = "Серебристый грознокрыл", englishName = "Silvertip Dredwing" } },
    [1378] = { { item = 185996, basis = "drop", rarityReward = true, name = "Седло грознокрыла Жнеца", englishName = "Harvester's Dredwing Saddle" } },
    [1379] = { { item = 180582, npcs = { 166521 }, basis = "drop", rarityReward = true, name = "Привязь летуна из Гиблотопи", englishName = "Endmire Flyer Tether" } },
    [1382] = { { item = 182954, basis = "drop", name = "Инквизиторский гаргон", englishName = "Inquisition Gargon" } },
    [1384] = { { item = 183715, basis = "drop", name = "Грехопадский гаргон", englishName = "Sinfall Gargon" } },
    [1387] = { { item = 182209, basis = "drop", name = "Боевой гаргон Жнеца Желания", englishName = "Desire's Battle Gargon" } },
    [1388] = { { item = 182332, basis = "drop", name = "Боевой доспех из могильного камня", englishName = "Gravestone Battle Armor" } },
    [1389] = { { item = 183798, basis = "drop", rarityReward = true, name = "Боевая упряжь Силессы", englishName = "Silessa's Battle Harness" } },
    [1392] = { { item = 180726, basis = "drop", name = "Бледный желчеплюй", englishName = "Pale Acidmaw" } },
    [1393] = { { item = 180730, npcs = { 168647 }, basis = "drop", rarityReward = true, name = "Дикий мерцающий лисохвост", englishName = "Wild Glimmerfur Prowler" } },
    [1394] = { { item = 180761, basis = "drop", name = "Анимапард Верности", englishName = "Phalynx of Loyalty" } },
    [1395] = { { item = 180762, basis = "drop", rarityReward = true, name = "Анимапард Смирения", englishName = "Phalynx of Humility" } },
    [1396] = { { item = 180763, basis = "drop", name = "Анимапард Отваги", englishName = "Phalynx of Courage" } },
    [1397] = { { item = 180731, basis = "drop", name = "Колыбель дикого семени", englishName = "Wildseed Cradle" } },
    [1398] = { { item = 180764, basis = "drop", name = "Анимапард Чистоты", englishName = "Phalynx of Purity" } },
    [1399] = { { item = 180765, basis = "drop", name = "Вечный анимапард Чистоты", englishName = "Eternal Phalynx of Purity" } },
    [1400] = { { item = 180766, basis = "drop", name = "Вечный анимапард Отваги", englishName = "Eternal Phalynx of Courage" } },
    [1401] = { { item = 180767, basis = "drop", name = "Вечный анимапард Верности", englishName = "Eternal Phalynx of Loyalty" } },
    [1402] = { { item = 180768, basis = "drop", name = "Вечный анимапард Смирения", englishName = "Eternal Phalynx of Humility" } },
    [1404] = { { item = 180772, basis = "drop", name = "Ларион Серебряного Ветра", englishName = "Silverwind Larion" } },
    [1406] = { { item = 181819, basis = "drop", rarityReward = true, name = "Поводья Костезубки", englishName = "Marrowfang's Reins" } },
    [1407] = { { item = 181818, basis = "drop", name = "Изгрызенные поводья неоперившегося костекрыла", englishName = "Chewed Reins of the Callow Flayedwing" } },
    [1408] = { { item = 181300, basis = "drop", name = "Чудовищный костекрыл", englishName = "Gruesome Flayedwing" } },
    [1409] = { { item = 182078, basis = "drop", name = "Костервятник", englishName = "Bonesewn Fleshroc" } },
    [1410] = { { item = 182079, npcs = { 157309 }, basis = "drop", rarityReward = true, name = "Покрытые слизью поводья громадного некроруха", englishName = "Slime-Covered Reins of the Hulking Deathroc" } },
    [1411] = { { item = 182080, npcs = { 162741 }, basis = "drop", rarityReward = true, name = "Хищный чумной рух", englishName = "Predatory Plagueroc" } },
    [1413] = { { item = 181317, basis = "drop", name = "Неустрашимый темный бегун", englishName = "Dauntless Duskrunner" } },
    [1414] = { { item = 182614, basis = "drop", name = "Поводья Савраски", englishName = "Blanchy's Reins" } },
    [1415] = { { item = 182650, basis = "drop", name = "Древесный мешкорот", englishName = "Arboreal Gulper" } },
    [1420] = { { item = 183053, basis = "drop", name = "Темный рогач", englishName = "Umbral Scythehorn" } },
    [1421] = { { item = 183518, basis = "drop", name = "Благородный кошмарный конь", englishName = "Court Sinrunner" } },
    [1422] = { { item = 183615, basis = "drop", name = "Боевой пес тьмы", englishName = "Warstitched Darkhound" } },
    [1423] = { { item = 183618, basis = "drop", name = "Поднебесный темногрив", englishName = "Highwind Darkmane" } },
    [1425] = { { item = 183740, basis = "drop", name = "Золоченый хищник", englishName = "Gilded Prowler" } },
    [1426] = { { item = 183741, basis = "drop", rarityReward = true, name = "Перерожденный небогрив", englishName = "Ascended Skymane" } },
    [1428] = { { item = 183800, basis = "drop", rarityReward = true, name = "Янтарный арденвельдский мотылек", englishName = "Amber Ardenmoth" } },
    [1429] = { { item = 183801, basis = "drop", name = "Энергичная пухокрылка", englishName = "Vibrant Flutterwing" } },
    [1430] = { { item = 187666, basis = "drop", name = "Крылатый охотник пустыни", englishName = "Desertwing Hunter" } },
    [1431] = { { item = 187639, basis = "drop", name = "Светлый королевский сервид", englishName = "Pale Regal Cervid" } },
    [1433] = { { item = 187660, basis = "drop", name = "Веспоид-стрекотун", englishName = "Vespoid Flutterer" } },
    [1434] = { { item = 187676, npcs = { 180978 }, basis = "drop", rarityReward = true, name = "Полип звездных глубин", englishName = "Deepstar Polyp" } },
    [1436] = { { item = 186480, basis = "drop", name = "Закаленный в боях аквилон", englishName = "Battle-Hardened Aquilon" } },
    [1437] = { { item = 184062, npcs = { 162873, 162880, 162875, 162853, 162874, 162872 }, basis = "drop", rarityReward = true, name = "Погрызенные поводья закаленного бойцовского пса", englishName = "Gnawed Reins of the Battle-Bound Warhound" } },
    [1438] = { { item = 184160, basis = "drop", rarityReward = true, name = "Разбухший некроскат", englishName = "Bulbous Necroray" } },
    [1439] = { { item = 184161, basis = "drop", rarityReward = true, name = "Зараженный некроскат", englishName = "Infested Necroray" } },
    [1440] = { { item = 184162, basis = "drop", rarityReward = true, name = "Моровой некроскат", englishName = "Pestilent Necroray" } },
    [1448] = { { item = 187669, basis = "drop", name = "Серенада", englishName = "Serenade" } },
    [1449] = { { item = 186489, basis = "drop", name = "Повелитель трупных мух", englishName = "Lord of the Corpseflies" } },
    [1450] = { { item = 186648, basis = "drop", name = "Парящий острокрыл", englishName = "Soaring Razorwing" } },
    [1454] = { { item = 186641, basis = "drop", rarityReward = true, name = "Упряжь ручного терзателя", englishName = "Tamed Mauler Harness" } },
    [1455] = { { item = 186644, basis = "drop", rarityReward = true, name = "Берилловый кристаллошкур", englishName = "Beryl Shardhide" } },
    [1467] = { { item = 204382, basis = "drop", name = "Величавый зуброн", englishName = "Noble Bruffalon" } },
    [1469] = { { item = 192777, basis = "drop", name = "Магмапанцирь", englishName = "Magmashell" } },
    [1470] = { { item = 192778, basis = "drop", name = "Раскаленный магмовый слизень", englishName = "Liquid Hot Magma Slug" } },
    [1471] = { { item = 186642, basis = "drop", rarityReward = true, name = "Поводья Отмщения", englishName = "Vengeance's Reins" } },
    [1475] = { { item = 185973, basis = "drop", rarityReward = true, name = "Цепь Бахметры", englishName = "Chain of Bahmethra" } },
    [1476] = { { item = 186000, basis = "drop", rarityReward = true, name = "Военная упряжь жвальника", englishName = "Legsplitter War Harness" } },
    [1477] = { { item = 186103, basis = "drop", rarityReward = true, name = "Упряжь бессмертной гончей тьмы", englishName = "Undying Darkhound's Harness" } },
    [1478] = { { item = 192800, basis = "drop", name = "Синешкурый длиннорог", englishName = "Skyskin Hornstrider" } },
    [1481] = { { item = 186638, npcs = { 180863 }, basis = "drop", rarityReward = true, name = "Техноглайдер главы картеля", englishName = "Cartel Master's Gearglider" } },
    [1484] = { { item = 186493, basis = "drop", name = "Упряжь арденвельдского чащобника", englishName = "Ardenweald Wilderling Harness" } },
    [1485] = { { item = 186494, basis = "drop", name = "Упряжь осеннего чащобника", englishName = "Autumnal Wilderling Harness" } },
    [1486] = { { item = 186495, basis = "drop", name = "Упряжь зимнего чащобника", englishName = "Winter Wilderling Harness" } },
    [1487] = { { item = 186492, basis = "drop", name = "Упряжь летнего чащобника", englishName = "Summer Wilderling Harness" } },
    [1489] = { { item = 186478, basis = "drop", name = "Обсидиановый танатокрыл", englishName = "Obsidian Gravewing" } },
    [1490] = { { item = 186476, basis = "drop", name = "Грехопадский танатокрыл", englishName = "Sinfall Gravewing" } },
    [1491] = { { item = 186477, basis = "drop", name = "Бледный танатокрыл", englishName = "Pale Gravewing" } },
    [1492] = { { item = 186482, basis = "drop", name = "Элизийский аквилон", englishName = "Elysian Aquilon" } },
    [1493] = { { item = 186483, basis = "drop", name = "Аквилон раскольников", englishName = "Forsworn Aquilon" } },
    [1494] = { { item = 186485, basis = "drop", name = "Аквилон перерожденного", englishName = "Ascendant's Aquilon" } },
    [1495] = { { item = 186487, basis = "drop", name = "Упряжь малдраксийской трупной мухи", englishName = "Maldraxxian Corpsefly Harness" } },
    [1496] = { { item = 186488, basis = "drop", name = "Упряжь королевской трупной мухи", englishName = "Regal Corpsefly Harness" } },
    [1497] = { { item = 186490, basis = "drop", name = "Упряжь боевого роевика", englishName = "Battlefield Swarmer Harness" } },
    [1500] = { { item = 186656, basis = "drop", rarityReward = true, name = "Поводья темного скакуна из Святилища", englishName = "Sanctum Gloomcharger's Reins" } },
    [1501] = { { item = 186657, basis = "drop", rarityReward = true, name = "Поводья скованного узами души темного скакуна", englishName = "Soulbound Gloomcharger's Reins" } },
    [1502] = { { item = 186659, npcs = { 179460 }, basis = "drop", rarityReward = true, name = "Поводья павшего боевого коня", englishName = "Fallen Charger's Reins" } },
    [1503] = { { item = 186713, basis = "drop", name = "Управляющее кольцо Нилганихмата", englishName = "Nilganihmaht Control Ring" } },
    [1505] = { { item = 186647, basis = "drop", name = "Янтарный кристаллошкур", englishName = "Amber Shardhide" } },
    [1506] = { { item = 186645, npcs = { 179684 }, basis = "drop", rarityReward = true, name = "Багровый кристаллошкур", englishName = "Crimson Shardhide" } },
    [1507] = { { item = 186646, basis = "drop", rarityReward = true, name = "Темная Лапа", englishName = "Darkmaul" } },
    [1508] = { { item = 186649, basis = "drop", rarityReward = true, name = "Яростный острокрыл", englishName = "Fierce Razorwing" } },
    [1509] = { { item = 186652, npcs = { 180160 }, basis = "drop", rarityReward = true, name = "Гранатовый острокрыл", englishName = "Garnet Razorwing" } },
    [1510] = { { item = 186651, basis = "drop", rarityReward = true, name = "Закатный острокрыл", englishName = "Dusklight Razorwing" } },
    [1514] = { { item = 187183, npcs = { 179472 }, basis = "drop", rarityReward = true, name = "Буйный терзатель", englishName = "Rampaging Mauler" } },
    [1521] = { { item = 187595, basis = "drop", name = "Расположение гиппогрифа Валь'шары", englishName = "Favor of the Val'sharah Hippogryph" } },
    [1522] = { { item = 187629, basis = "drop", name = "Златосердный камень", englishName = "Heartlight Stone" } },
    [1523] = { { item = 187630, basis = "drop", name = "Любопытный нюхач кристаллов", englishName = "Curious Crystalsniffer" } },
    [1524] = { { item = 187631, basis = "drop", name = "Потемневшая вомбата", englishName = "Darkened Vombata" } },
    [1525] = { { item = 187632, basis = "drop", name = "Роскошная вомбата", englishName = "Adorned Vombata" } },
    [1526] = { { item = 187638, basis = "drop", name = "Бегущий со смертью", englishName = "Deathrunner" } },
    [1528] = { { item = 187641, basis = "drop", name = "Поводья расколотого зеретского бегуна", englishName = "Reins of the Sundered Zerethsteed" } },
    [1529] = { { item = 187640, basis = "drop", name = "Поводья освященного протооленя", englishName = "Anointed Protostag Reins" } },
    [1533] = { { item = 187664, basis = "drop", name = "Выкованный злыдень", englishName = "Forged Spiteflyer" } },
    [1534] = { { item = 187665, basis = "drop", name = "Жужа", englishName = "Buzz" } },
    [1535] = { { item = 187663, basis = "drop", name = "Веспоид-бронзокрыл", englishName = "Bronzewing Vespoid" } },
    [1536] = { { item = 187667, basis = "drop", name = "Раптора Утробы", englishName = "Mawdapted Raptora" } },
    [1537] = { { item = 187668, basis = "drop", name = "Раптора-охотница", englishName = "Raptora Swooper" } },
    [1538] = { { item = 187670, basis = "drop", name = "Бронзовый хелицид", englishName = "Bronze Helicid" } },
    [1539] = { { item = 187671, basis = "drop", name = "Неудачный прототип быстронога", englishName = "Unsuccessful Prototype Fleetpod" } },
    [1540] = { { item = 187672, basis = "drop", name = "Алый хелицид", englishName = "Scarlet Helicid" } },
    [1541] = { { item = 187677, basis = "drop", name = "Сотворенный ползун", englishName = "Genesis Crawler" } },
    [1542] = { { item = 187678, basis = "drop", name = "Тарахнид-ползун", englishName = "Tarachnid Creeper" } },
    [1543] = { { item = 187679, basis = "drop", name = "Непостижимый быстролап", englishName = "Ineffable Skitterer" } },
    [1546] = { { item = 198871, basis = "drop", name = "Выдрек искарского торговца", englishName = "Iskaara Trader's Ottuk" } },
    [1547] = { { item = 187683, basis = "drop", name = "Золотой буфонид", englishName = "Goldplate Bufonid" } },
    [1553] = { { item = 201440, npcs = { 195353 }, basis = "drop", rarityReward = true, name = "Поводья освобожденной лисы-виверны", englishName = "Reins of the Liberated Slyvern" } },
    [1565] = { { item = 188700, npcs = { 179526, 179433, 176578, 169859, 159755, 153165, 171422, 153451, 159190, 151329, 151331, 155945, 170418, 156239, 155250, 155251, 157122, 153174, 156015, 185026, 185027, 185028, 153011 }, basis = "drop", rarityReward = true, name = "Упряжь крысы Утробы из прочного серебра", englishName = "Sturdy Silver Mawrat Harness" } },
    [1570] = { { item = 188809, basis = "drop", name = "Прототип прыгуна", englishName = "Prototype Leaper" } },
    [1571] = { { item = 188810, basis = "drop", name = "Терракотовый буфонид", englishName = "Russet Bufonid" } },
    [1580] = { { item = 190580, basis = "drop", name = "Верный люпин", englishName = "Heartbond Lupine" } },
    [1584] = { { item = 190765, npcs = { 182120 }, basis = "drop", rarityReward = true, name = "Узда Иски для крысы Утробы", englishName = "Iska's Mawrat Leash" } },
    [1585] = { { item = 190766, basis = "drop", rarityReward = true, name = "Хвост призрачной крысы Утробы", englishName = "Spectral Mawrat's Tail" } },
    [1587] = { { item = 190768, basis = "drop", rarityReward = true, name = "Фрактальный шифр зеретского смотрителя", englishName = "Fractal Cypher of the Zereth Overseer" } },
    [1603] = { { item = 191838, basis = "drop", name = "Подземный магмонт", englishName = "Subterranean Magmammoth" } },
    [1612] = { { item = 192601, basis = "drop", name = "Преданный магмамонт", englishName = "Loyal Magmammoth" } },
    [1615] = { { item = 192761, basis = "drop", name = "Прирученная стрекотуха", englishName = "Tamed Skitterfly" } },
    [1616] = { { item = 192762, basis = "drop", name = "Лазурная стрекотуха", englishName = "Azure Skitterfly" } },
    [1617] = { { item = 192764, basis = "drop", rarityReward = true, name = "Зеленая стрекотуха", englishName = "Verdant Skitterfly" } },
    [1619] = { { item = 192772, npcs = { 201181, 200960, 200584, 200904, 200956, 201013, 200610, 200721, 200911, 200600, 200717, 200978, 200885, 200681, 200579, 200537 }, basis = "drop", rarityReward = true, name = "Древняя саламантера", englishName = "Ancient Salamanther" } },
    [1622] = { { item = 192775, basis = "drop", name = "Штормовая саламантера", englishName = "Stormhide Salamanther" } },
    [1623] = { { item = 192779, basis = "drop", name = "Бурлящий слизень", englishName = "Seething Slug" } },
    [1627] = { { item = 192785, basis = "drop", rarityReward = true, name = "Липкий улиткоменталь", englishName = "Gooey Snailemental" } },
    [1629] = { { item = 192786, basis = "drop", name = "Дремлющая раковина мирулитки", englishName = "Slumbering Worldsnail Shell" } },
    [1634] = { { item = 192790, basis = "drop", name = "Мшистый мамонт", englishName = "Mossy Mammoth" } },
    [1635] = { { item = 192791, basis = "drop", rarityReward = true, name = "Вьючный равнинный мамонт", englishName = "Plainswalker Bearer" } },
    [1638] = { { item = 192796, basis = "drop", name = "Камнешкурый ящер исследователя", englishName = "Explorer's Stonehide Packbeast" } },
    [1645] = { { item = 192807, basis = "drop", name = "Обновленный магмонт", englishName = "Renewed Magmammoth" } },
    [1653] = { { item = 201426, basis = "drop", name = "Бурый боевой выдрек", englishName = "Brown War Ottuk" } },
    [1655] = { { item = 201425, basis = "drop", name = "Желтый боевой выдрек", englishName = "Yellow War Ottuk" } },
    [1657] = { { item = 198872, basis = "drop", name = "Бурый выдрек-разведчик", englishName = "Brown Scouting Ottuk" } },
    [1658] = { { item = 198873, basis = "drop", name = "Палевый выдрек торговца", englishName = "Ivory Trader's Ottuk" } },
    [1659] = { { item = 200118, basis = "drop", name = "Желтый выдрек-разведчик", englishName = "Yellow Scouting Ottuk" } },
    [1664] = { { item = 198808, basis = "drop", name = "Ворквин-страж", englishName = "Guardian Vorquin" } },
    [1665] = { { item = 198810, basis = "drop", name = "Бронированный стремительный ворквин", englishName = "Swift Armored Vorquin" } },
    [1667] = { { item = 198809, basis = "drop", name = "Бронированный силовой ворквин", englishName = "Armored Vorquin Leystrider" } },
    [1668] = { { item = 198811, basis = "drop", name = "Бронированный величественный ворквин", englishName = "Majestic Armored Vorquin" } },
    [1671] = { { item = 198824, basis = "drop", name = "Тенекрылый охун", englishName = "Duskwing Ohuna" } },
    [1672] = { { item = 198825, basis = "drop", name = "Птенец Зенета", englishName = "Zenet Hatchling" } },
    [1674] = { { item = 201454, basis = "drop", name = "Темпераментный небесный коготь", englishName = "Temperamental Skyclaw" } },
    [1683] = { { item = 201702, basis = "drop", name = "Багровый ворквин", englishName = "Crimson Vorquin" } },
    [1684] = { { item = 201704, basis = "drop", name = "Сапфирный ворквин", englishName = "Sapphire Vorquin" } },
    [1685] = { { item = 201720, basis = "drop", name = "Бронзовый ворквин", englishName = "Bronze Vorquin" } },
    [1686] = { { item = 201719, basis = "drop", name = "Обсидиановый ворквин", englishName = "Obsidian Vorquin" } },
    [1710] = { { item = 210140, basis = "drop", name = "Черношкурый бакар", englishName = "Black-Furred Bakar" } },
    [1730] = { { item = 205197, basis = "drop", name = "Пылающий глинокрыл", englishName = "Igneous Shalewing" } },
    [1732] = { { item = 205203, npcs = { 203625 }, basis = "drop", rarityReward = true, name = "Кобальтовый глинокрыл", englishName = "Cobalt Shalewing" } },
    [1735] = { { item = 205204, basis = "drop", rarityReward = true, name = "Огненный глинокрыл – образец 01", englishName = "Flaming Shalewing Subject 01" } },
    [1736] = { { item = 205209, basis = "drop", name = "Поводья носильщика булыжников", englishName = "Boulder Hauler Reins" } },
    [1737] = { { item = 205208, basis = "drop", name = "Песчаный глинокрыл", englishName = "Sandy Shalewing" } },
    [1738] = { { item = 205207, basis = "drop", name = "Поводья Носатого Обжоры", englishName = "Morsel Sniffer Reins" } },
    [1774] = { { item = 206585, basis = "drop", name = "Поводья Отваги", englishName = "Reins of Valiance" } },
    [1776] = { { item = 206673, requiresHorde = true, basis = "drop", rarityReward = true, name = "Рог белого боевого волка", englishName = "Horn of the White War Wolf" } },
    [1777] = { { item = 206674, requiresAlliance = true, basis = "drop", rarityReward = true, name = "Поводья прожорливого черного грифона", englishName = "Reins of the Ravenous Black Gryphon" } },
    [1778] = { { item = 206675, basis = "drop", rarityReward = true, name = "Златолапый альбатрос", englishName = "Gold-Toed Albatross" } },
    [1779] = { { item = 206676, basis = "drop", rarityReward = true, name = "Дракон бури Скверны", englishName = "Felstorm Dragon" } },
    [1781] = { { item = 206678, basis = "drop", rarityReward = true, name = "Поводок cерной гончей", englishName = "Sulfur Hound's Leash" } },
    [1782] = { { item = 206679, basis = "drop", rarityReward = true, name = "Отлаженный исполин", englishName = "Perfected Juggernaut" } },
    [1783] = { { item = 206680, basis = "drop", rarityReward = true, name = "Поводья покорителя Плети", englishName = "Reins of the Scourgebound Vanquisher" } },
    [1798] = { { item = 208572, basis = "drop", name = "Лазурный ледокрушитель миров", englishName = "Azure Worldchiller" } },
    [1808] = { { item = 209947, basis = "drop", rarityReward = true, name = "Поводья цветущего оленя из Сна", englishName = "Reins of the Blossoming Dreamstag" } },
    [1809] = { { item = 209949, basis = "drop", name = "Поводья лучезарного оленя из Сна", englishName = "Reins of the Suntouched Dreamstag" } },
    [1810] = { { item = 209950, basis = "drop", rarityReward = true, name = "Поводья пламенеющего оленя из Сна", englishName = "Reins of the Rekindled Dreamstag" } },
    [1811] = { { item = 209951, basis = "drop", name = "Поводья лунного оленя из Сна", englishName = "Reins of the Lunar Dreamstag" } },
    [1815] = { { item = 210059, basis = "drop", rarityReward = true, name = "Поводья зимнего саблезуба из Сна", englishName = "Reins of the Winter Night Dreamsaber" } },
    [1816] = { { item = 210058, basis = "drop", rarityReward = true, name = "Поводья закатного саблезуба из Сна", englishName = "Reins of the Evening Sun Dreamsaber" } },
    [1817] = { { item = 210057, basis = "drop", rarityReward = true, name = "Поводья утреннего саблезуба из Сна", englishName = "Reins of the Morning Flourish Dreamsaber" } },
    [1818] = { { item = 210061, basis = "drop", rarityReward = true, name = "Поводья Ану'релоса, Наставления Пламени", englishName = "Reins of Anu'relos, Flame's Guidance" } },
    [1833] = { { item = 210769, basis = "drop", rarityReward = true, name = "Поводья весеннего ящера из Сна", englishName = "Reins of the Springtide Dreamtalon" } },
    [1835] = { { item = 210775, basis = "drop", rarityReward = true, name = "Поводья снежного ящера из Сна", englishName = "Reins of the Snowfluff Dreamtalon" } },
    [1837] = { { item = 210831, basis = "drop", name = "Затопень", englishName = "Delugen" } },
    [1838] = { { item = 210833, basis = "drop", name = "Когонт", englishName = "Talont" } },
    [1839] = { { item = 210945, basis = "drop", name = "Звездный Странник", englishName = "Stargrazer" } },
    [1938] = { { item = 210946, basis = "drop", name = "Маммиф", englishName = "Mammyth" } },
    [1939] = { { item = 210948, basis = "drop", name = "Мнимокрыл", englishName = "Imagiwing" } },
    [1940] = { { item = 210969, basis = "drop", name = "Сонномантера", englishName = "Salatrancer" } },
    [1944] = { { item = 211084, basis = "drop", name = "Золотой резонирующий кристалл", englishName = "Gold Resonating Crystal" } },
    [1948] = { { item = 211089, basis = "drop", name = "Смертоцикл сквернобота", englishName = "Felreaver Deathcycle" } },
    [2023] = { { item = 212599, basis = "drop", rarityReward = true, name = "Чудесный ковер-самолет", englishName = "Noble Flying Carpet" } },
    [2038] = { { item = 212645, npcs = { 208029 }, basis = "drop", rarityReward = true, name = "Глиношкурый длиннорог", englishName = "Clayscale Hornstrider" } },
    [2090] = { { item = 233240, basis = "drop", name = "Пернатый Роджер", englishName = "Polly Roger" } },
    [2116] = { { item = 217985, basis = "drop", name = "Золотистый грифон из воспоминания", englishName = "Remembered Golden Gryphon" } },
    [2117] = { { item = 217987, basis = "drop", name = "Ветрокрыл из воспоминания", englishName = "Remembered Wind Rider" } },
    [2148] = { { item = 221753, basis = "drop", name = "Тлеющая золопчела", englishName = "Smoldering Cinderbee" } },
    [2158] = { { item = 221967, basis = "drop", name = "\"Толпогон 2-30\"", englishName = "Crowd Pummeler 2-30" } },
    [2159] = { { item = 223269, basis = "drop", rarityReward = true, name = "Оборонительный модуль 1-11", englishName = "Machine Defense Unit 1-11" } },
    [2162] = { { item = 222989, basis = "drop", name = "Бирюзовый светлячок", englishName = "Cyan Glowmite" } },
    [2165] = { { item = 223153, basis = "drop", name = "Поводья парящей медопчелы", englishName = "Reins of the Soaring Meaderbee" } },
    [2171] = { { item = 223276, basis = "drop", name = "Подземный ползун вдовы", englishName = "Widow's Undercrawler" } },
    [2172] = { { item = 223278, basis = "drop", name = "Ползун армии Наследия", englishName = "Heritage Undercrawler" } },
    [2174] = { { item = 223279, basis = "drop", name = "Королевский подземный ползун", englishName = "Royal Court Undercrawler" } },
    [2176] = { { item = 223270, basis = "drop", rarityReward = true, name = "Алунира", englishName = "Alunira" } },
    [2177] = { { item = 223264, basis = "drop", name = "Аквамариновый летающий роевик", englishName = "Aquamarine Swarmite" } },
    [2178] = { { item = 223265, npcs = { 239581 }, basis = "drop", rarityReward = true, name = "Гнездящийся роевик", englishName = "Nesting Swarmite" } },
    [2184] = { { item = 223274, basis = "drop", name = "Яростный червегрыз", englishName = "Ferocious Jawcrawler" } },
    [2191] = { { item = 223314, basis = "drop", name = "Скованная тень", englishName = "Shackled Shadow" } },
    [2192] = { { item = 223315, npcs = { 207802 }, basis = "drop", rarityReward = true, name = "Порождение Беледар", englishName = "Beledar's Spawn" } },
    [2193] = { { item = 223317, basis = "drop", name = "Красно-рыжая императорская рысь", englishName = "Vermillion Imperial Lynx" } },
    [2194] = { { item = 223318, basis = "drop", rarityReward = true, name = "Неустрашимая императорская рысь", englishName = "Dauntless Imperial Lynx" } },
    [2204] = { { item = 225548, basis = "drop", rarityReward = true, name = "Поводок Фитиля", englishName = "Wick's Lead" } },
    [2205] = { { item = 223501, npcs = { 220285 }, basis = "drop", rarityReward = true, name = "Переваренные поводья крота", englishName = "Regurgitated Mole Reins" } },
    [2209] = { { item = 223505, basis = "drop", name = "Алый грязенос", englishName = "Crimson Mudnose" } },
    [2213] = { { item = 223571, basis = "drop", name = "Сланцевый баранолит", englishName = "Shale Ramolith" } },
    [2219] = { { item = 224147, basis = "drop", rarityReward = true, name = "Поводья суреки – рассекателя небес", englishName = "Reins of the Sureki Skyrazor" } },
    [2220] = { { item = 224148, basis = "drop", name = "Переобученный рассекатель небес", englishName = "Retrained Skyrazor" } },
    [2223] = { { item = 224151, basis = "drop", rarityReward = true, name = "Поводья вознесенного рассекателя небес", englishName = "Reins of the Ascendant Skyrazor" } },
    [2224] = { { item = 224398, basis = "drop", name = "Поводья блеклоперого гиппогрифа", englishName = "Reins of the Frayfeather Hippogryph" } },
    [2225] = { { item = 224399, basis = "drop", name = "Поводья аманийского охотничьего медведя", englishName = "Reins of the Amani Hunting Bear" } },
    [2272] = { { item = 229935, basis = "drop", name = "Багровый бронированный зубоскал", englishName = "Crimson Armored Growler" } },
    [2274] = { { item = 229937, basis = "drop", rarityReward = true, name = "Черепогрыз Черноводья", englishName = "Blackwater Bonecrusher" } },
    [2276] = { { item = 229924, basis = "drop", name = "Хламоглот Мрачных Минеров", englishName = "Darkfuse Chompactor" } },
    [2277] = { { item = 229936, basis = "drop", name = "Фиолетовый бронированный зубоскал", englishName = "Violet Armored Growler" } },
    [2278] = { { item = 229940, basis = "drop", name = "Пламендо Неистовый", englishName = "Flarendo the Furious" } },
    [2279] = { { item = 229945, basis = "drop", name = "Громосбойная ракета", englishName = "Thunderdrum Misfire" } },
    [2280] = { { item = 229944, basis = "drop", name = "Фирменная ракета Накипьсниммса", englishName = "The Topskimmer Special" } },
    [2281] = { { item = 229943, basis = "drop", rarityReward = true, englishName = "Steamwheedle Supplier" } },
    [2283] = { { item = 229941, basis = "drop", name = "Исследователь инноваций", englishName = "Innovation Investigator" } },
    [2284] = { { item = 229946, basis = "drop", name = "Охряная ракета курьера", englishName = "Ochre Delivery Rocket" } },
    [2286] = { { item = 229948, basis = "drop", name = "Элитный крошшер Черноводья II", englishName = "Blackwater Shredder Deluxe Mk 2" } },
    [2287] = { { item = 229950, basis = "drop", name = "Мастодонт Мрачных Минеров", englishName = "Darkfuse Demolisher" } },
    [2288] = { { item = 229949, basis = "drop", rarityReward = true, englishName = "Personalized Goblin S.C.R.A.P.per" } },
    [2289] = { { item = 229951, basis = "drop", rarityReward = true, name = "Координатор Торговой компании", englishName = "Venture Co-ordinator" } },
    [2290] = { { item = 229952, basis = "drop", name = "Апеллянт активов", englishName = "Asset Advocator" } },
    [2291] = { { item = 229953, npcs = { 234621 }, basis = "drop", rarityReward = true, name = "Восстановленный ветролет гоблина-триллиардера", englishName = "Salvaged Goblin Gazillionaire's Flying Machine" } },
    [2292] = { { item = 229954, basis = "drop", name = "Маржевый манипулятор", englishName = "Margin Manipulator" } },
    [2293] = { { item = 229955, npcs = { 231310 }, basis = "drop", rarityReward = true, name = "Шпионолет Мрачных Минеров", englishName = "Darkfuse Spy-Eye" } },
    [2294] = { { item = 229956, basis = "drop", name = "Злой зеленый ветролет", englishName = "Mean Green Flying Machine" } },
    [2295] = { { item = 229957, basis = "drop", rarityReward = true, name = "Торпедник Трюмных Вод", englishName = "Bilgewater Bombardier" } },
    [2303] = { { item = 229947, basis = "drop", name = "Фиолетовый гоблинский крошшер", englishName = "Violet Goblin Shredder" } },
    [2317] = { { item = 231374, basis = "drop", name = "Зачарованный ковер из колдовской ткани", englishName = "Enchanted Spellweave Carpet" } },
    [2321] = { { item = 232624, basis = "drop", name = "Своевременная пчела-жужжалка", englishName = "Timely Buzzbee" } },
    [2324] = { { item = 233241, basis = "drop", name = "Когтекрюк", englishName = "Hooktalon" } },
    [2327] = { { item = 232901, basis = "drop", name = "Лунная пусковая установка", englishName = "Lunar Launcher" } },
    [2328] = { { item = 232926, basis = "drop", rarityReward = true, name = "Метла ведьмы любви", englishName = "Love Witch's Sweeper" } },
    [2333] = { { item = 233058, basis = "drop", name = "Старомодный волнокрошшер Спокса", englishName = "Soweezi's Vintage Waveshredder" } },
    [2334] = { { item = 233064, basis = "drop", rarityReward = true, name = "Бронзовый гоблинский волнокрошшер", englishName = "Bronze Goblin Waveshredder" } },
    [2470] = { { item = 234716, basis = "drop", name = "Поводья сумеречного небесного разбойника", englishName = "Nightfall Skyreaver's Reins" } },
    [2471] = { { item = 234721, basis = "drop", name = "Узда ур'зула-шкуродера", englishName = "Ur'zul Fleshripper Bridle" } },
    [2473] = { { item = 234730, basis = "drop", name = "Детеныш Синестры", englishName = "Broodling of Sinestra" } },
    [2474] = { { item = 234740, basis = "drop", name = "Поводья медногривого цийлиня", englishName = "Copper-Maned Quilen Reins" } },
    [2487] = { { item = 235626, basis = "drop", rarityReward = true, name = "Ключи от \"Большого Гэ\"", englishName = "Keys to the Big G" } },
    [2492] = { { item = 235658, basis = "drop", rarityReward = true, name = "Весенняя бабочка", englishName = "Spring Butterfly" } },
    [2496] = { { item = 235700, basis = "drop", name = "Поводья зараженного Бездной грифона", englishName = "Reins of the Void-Scarred Gryphon" } },
    [2497] = { { item = 235705, basis = "drop", name = "Поводья кованного в Бездне жеребца", englishName = "Void-Forged Stallion's Reins" } },
    [2498] = { { item = 235706, basis = "drop", name = "Упряжь зараженной Бездной матери стаи", englishName = "Void-Scarred Pack Mother's Harness" } },
    [2499] = { { item = 235707, basis = "drop", name = "Поводья зараженного Бездной ветрокрыла", englishName = "Reins of the Void-Scarred Windrider" } },
    [2501] = { { item = 235711, basis = "drop", name = "Порча Аспектов", englishName = "Corruption of the Aspects" } },
    [2502] = { { item = 235712, basis = "drop", name = "Пантера из кристалла Бездны", englishName = "Void-Crystal Panther" } },
    [2507] = { { item = 236960, basis = "drop", rarityReward = true, name = "Прототип АСМР", englishName = "Prototype A.S.M.R." } },
    [2510] = { { item = 237484, basis = "drop", name = "Ужас пустошей", englishName = "Terror of the Wastes" } },
    [2518] = { { item = 238739, basis = "drop", name = "Хронокорсар", englishName = "Chrono Corsair" } },
    [2519] = { { item = 238829, basis = "drop", name = "Сияющая императорская рысь", englishName = "Radiant Imperial Lynx" } },
    [2535] = { { item = 239563, basis = "drop", rarityReward = true, name = "Поводок связи Тьмы", englishName = "Shadowbound Leash" } },
    [2552] = { { item = 242717, basis = "drop", name = "Лиловый к'аррух", englishName = "Lavender K'arroc" } },
    [2556] = { { item = 242729, basis = "drop", name = "Рубиновый шаркун Бездны", englishName = "Ruby Void Creeper" } },
    [2557] = { { item = 242730, basis = "drop", name = "Кислотный шаркун Бездны", englishName = "Acidic Void Creeper" } },
    [2561] = { { item = 242734, basis = "drop", rarityReward = true, name = "Любопытный сланцеспин", englishName = "Curious Slateback" } },
    [2569] = { { item = 243061, basis = "drop", rarityReward = true, name = "Неприкаянный пожиратель звезд", englishName = "Unbound Star-Eater" } },
    [2586] = { { item = 245695, basis = "drop", name = "Поводья лунного ночного саблезуба", englishName = "Reins of the Moonlit Nightsaber" } },
    [2587] = { { item = 245694, basis = "drop", name = "Поводья палевого лютогрива", englishName = "Reins of the Ivory Savagemane" } },
    [2601] = { { item = 246067, npcs = { 232195 }, basis = "drop", rarityReward = true, name = "Перламутровый кролуск", englishName = "Pearlescent Krolusk" } },
    [2602] = { { item = 246159, basis = "drop", name = "Перемещенный проглот", englishName = "Translocated Gorger" } },
    [2603] = { { item = 246160, npcs = { 234845 }, basis = "drop", rarityReward = true, name = "Последний обед Стаарбса", englishName = "Sthaarbs's Last Lunch" } },
    [2604] = { { item = 246237, basis = "drop", name = "Шагоход ОС91", englishName = "OC91 Chariot" } },
    [2605] = { { item = 246264, npcs = { 205490 }, basis = "drop", rarityReward = true, name = "Скакун Инария", englishName = "Inarius' Charger" } },
    [2607] = { { item = 246590, basis = "drop", rarityReward = true, name = "Пепел Бело'рена", englishName = "Ashes of Belo'ren" } },
    [2614] = { { item = 246734, basis = "drop", name = "Свирепая мракорысь", englishName = "Fierce Grimlynx" } },
    [2615] = { { item = 246735, npcs = { 248741, 249849, 249962, 250086, 250226, 250246, 250321, 250358, 249844, 249902, 249997, 250180, 250231, 250317, 250347 }, basis = "drop", rarityReward = true, name = "Рыщущая в корнях мракорысь", englishName = "Rootstalker Grimlynx" } },
    [2623] = { { item = 247721, basis = "drop", rarityReward = true, name = "Жуткий скакун Всадника без головы", englishName = "The Headless Horseman's Ghoulish Charger" } },
    [2640] = { { item = 248761, basis = "drop", rarityReward = true, name = "Бомбардировщик Хмельного фестиваля", englishName = "Brewfest Bomber" } },
    [2693] = { { item = 250782, basis = "drop", name = "Солнцеперый орел Амани", englishName = "Amani Sunfeather" } },
    [2694] = { { item = 250889, basis = "drop", name = "Аманийский призыватель ветров", englishName = "Amani Windcaller" } },
    [2708] = { { item = 252012, npcs = { 248741, 249849, 249962, 250086, 250226, 250246, 250321, 250358, 249844, 249902, 249997, 250180, 250231, 250317, 250347 }, basis = "drop", rarityReward = true, name = "Красочный перецветник", englishName = "Vibrant Petalwing" } },
    [2710] = { { item = 252014, basis = "drop", name = "Лазурный споролет", englishName = "Cerulean Sporeglider" } },
    [2713] = { { item = 252017, basis = "drop", name = "Рыжий споролет", englishName = "Ruddy Sporeglider" } },
    [2747] = { { item = 256423, basis = "drop", name = "Нетронутый ползун рощи", englishName = "Untainted Grove Crawler" } },
    [2749] = { { item = 256424, basis = "drop", name = "Эхо Альн'ашарана", englishName = "Echo of Aln'sharan" } },
    [2751] = { { item = 257085, npcs = { 257231, 257199, 241443, 248068, 248823, 248791, 248700, 248459, 244272, 256923, 256925, 256808, 256770, 245044, 238498, 256922, 256924, 256926, 257027, 245182, 256821 }, basis = "drop", rarityReward = true, name = "Усиленный штормовой скат", englishName = "Augmented Stormray" } },
    [2753] = { { item = 257142, basis = "drop", name = "Огненный дракондор", englishName = "Fiery Dragonhawk" } },
    [2758] = { { item = 257147, npcs = { 246332, 240129, 250719, 250754, 250841, 250826, 255302, 255348, 246633, 250582, 250683, 250876, 250780, 250806, 255329 }, basis = "drop", rarityReward = true, name = "Кобальтовый дракондор", englishName = "Cobalt Dragonhawk" } },
    [2760] = { { item = 257152, npcs = { 242023, 242025, 245975, 242031, 242033, 242035, 242027, 245692, 242024, 242028, 247976, 242032, 242034, 242026, 245691 }, basis = "drop", rarityReward = true, name = "Аманийский острокоготь", englishName = "Amani Sharptalon" } },
    [2761] = { { item = 257154, basis = "drop", name = "Багровый крылобег из Луносвета", englishName = "Crimson Silvermoon Hawkstrider" } },
    [2762] = { { item = 257156, npcs = { 246332, 240129, 250719, 250754, 250841, 250826, 255302, 255348, 246633, 250582, 250683, 250876, 250780, 250806, 255329 }, basis = "drop", rarityReward = true, name = "Лазурный крылобег", englishName = "Cerulean Hawkstrider" } },
    [2764] = { { item = 257176, basis = "drop", rarityReward = true, name = "Лютосумрачный боронитель", englishName = "Duskbrute Harrower" } },
    [2767] = { { item = 257180, basis = "drop", rarityReward = true, name = "Поводья обузданного штормарионского защитника", englishName = "Reins of the Contained Stormarion Defender" } },
    [2769] = { { item = 257191, basis = "drop", name = "Гордыня охотника", englishName = "Preyseeker's Hubris" } },
    [2770] = { { item = 257192, basis = "drop", name = "Гнев охотника", englishName = "Preyseeker's Wrath" } },
    [2772] = { { item = 257197, basis = "drop", name = "Благословенный аманийский копатель", englishName = "Blessed Amani Burrower" } },
    [2775] = { { item = 257200, npcs = { 242023, 242025, 245975, 242031, 242033, 242035, 242027, 245692, 242024, 242028, 247976, 242032, 242034, 242026, 245691 }, basis = "drop", rarityReward = true, name = "Сбежавший панго Сухокожих", englishName = "Escaped Witherbark Pango" } },
    [2776] = { { item = 257219, basis = "drop", name = "Благословенный аманийский медведь", englishName = "Amani Blessed Bear" } },
    [2778] = { { item = 257223, basis = "drop", name = "Боевой медведь предков", englishName = "Ancestral War Bear" } },
    [2779] = { { item = 257225, npcs = { 263381 }, basis = "drop", rarityReward = true, name = "Упряжь боевой медведицы Сухокожих", englishName = "Witherbark Warbear Harness" } },
    [2786] = { { item = 257444, basis = "drop", name = "Проклятый злобоперый орел", englishName = "Hexed Vilefeather Eagle" } },
    [2789] = { { item = 257445, basis = "drop", name = "Прожорливый саблекоготь", englishName = "Ravenous Shredclaw" } },
    [2790] = { { item = 257446, basis = "drop", name = "Поводья ненасытного саблекогтя", englishName = "Reins of the Insatiable Shredclaw" } },
    [2791] = { { item = 257447, basis = "drop", name = "Крадущийся саблекоготь", englishName = "Prowling Shredclaw" } },
    [2792] = { { item = 257448, basis = "drop", name = "Бешеный саблекоготь", englishName = "Frenzied Shredclaw" } },
    [2795] = { { item = 257511, basis = "drop", name = "Упряжь бронзового чащобника", englishName = "Bronze Wilderling Harness" } },
    [2796] = { { item = 257513, basis = "drop", name = "Упряжь бронзового аквилона", englishName = "Bronze Aquilon Harness" } },
    [2797] = { { item = 257514, basis = "drop", name = "Упряжь бронзовой трупной мухи", englishName = "Bronze Corpsefly Harness" } },
    [2798] = { { item = 257516, basis = "drop", name = "Упряжь бронзового танатокрыла", englishName = "Bronze Gravewing Harness" } },
    [2803] = { { item = 258488, basis = "drop", name = "Небеснолапый мерцающий лисохвост", englishName = "Skypaw Glimmerfur" } },
    [2804] = { { item = 258515, basis = "drop", name = "Багровый люпин", englishName = "Crimson Lupine" } },
    [2805] = { { item = 262914, basis = "drop", rarityReward = true, name = "Призрачный крылобег", englishName = "Spectral Hawkstrider" } },
    [2806] = { { item = 258884, basis = "drop", name = "Порождение Виранот", englishName = "Spawn of Vyranoth" } },
    [2807] = { { item = 259227, basis = "drop", name = "Боец Бруно", englishName = "Brawlin' Bruno" } },
    [2808] = { { item = 259238, basis = "drop", name = "Быстроходный Бронко", englishName = "Ballistic Bronco" } },
    [2815] = { { item = 259463, basis = "drop", name = "Снежнолапый мерцающий лисохвост", englishName = "Snowpaw Glimmerfur Prowler" } },
    [2817] = { { item = 260231, basis = "drop", rarityReward = true, name = "Светоносный крылобег", englishName = "Lucent Hawkstrider" } },
    [2827] = { { item = 260635, npcs = { 257231, 257199, 241443, 248068, 248823, 248791, 248700, 248459, 244272, 256923, 256925, 256808, 256770, 245044, 238498, 256922, 256924, 256926, 257027, 245182, 256821 }, basis = "drop", rarityReward = true, name = "Кровавый боронитель", englishName = "Sanguine Harrower" } },
    [2828] = { { item = 260696, basis = "drop", name = "Безднородный штормовой скат", englishName = "Voidbound Stormray" } },
    [2839] = { { item = 262496, basis = "drop", name = "Чародейский голем участника вылазки", englishName = "Delver's Arcane Golem" } },
    [2840] = { { item = 262500, basis = "drop", name = "Луносветский чародейский защитник", englishName = "Silvermoon's Arcane Defender" } },
    [2841] = { { item = 262502, basis = "drop", name = "Эльфийский чародейский страж", englishName = "Elven Arcane Guardian" } },
    [2842] = { { item = 263222, basis = "drop", rarityReward = true, name = "Голем чародейской Бездны", englishName = "Arcanovoid Construct" } },
    [2933] = { { item = 268481, basis = "drop", name = "Соты премудрой пчелы магистра", englishName = "Magister's Spell Bee Comb" } },
    [2935] = { { item = 268578, basis = "drop", name = "Меченный Бездной крылобег", englishName = "Void-Touched Hawkstrider" } },
    [2950] = { { item = 269240, basis = "drop", name = "Светящийся споролет", englishName = "Luminous Sporeglider" } },
    [2961] = { { item = 269828, npcs = { 263527 }, basis = "drop", rarityReward = true, name = "Зараженный Бездной орлиный коготь", englishName = "Void-Corrupted Eagle Talon" } },
    [2964] = { { item = 270041, npcs = { 263617 }, basis = "drop", rarityReward = true, name = "Меченный Бездной морской варан", englishName = "Void-Touched Snapdragon" } },
    [2965] = { { item = 270058, basis = "drop", rarityReward = true, name = "Веревочная узда рыси", englishName = "Rope Lynx Harness" } },
    [3005] = { { item = 275440, basis = "drop", name = "Лазурный вестник смерти", englishName = "Cerulean Deathwalker" } },
    [3006] = { { item = 275442, basis = "drop", name = "Аметистовый мехакостюм", englishName = "Amethyst Mechsuit" } },
    [3007] = { { item = 275444, basis = "drop", name = "Танкокрошшер \"Голубая фишка", englishName = "Blue-Chip Shreddertank" } },
    [3008] = { { item = 275445, basis = "drop", name = "Танкокрошшер \"Зеленый куш", englishName = "Profit-Green Shreddertank" } },
    [3009] = { { item = 275447, basis = "drop", name = "Спекулятивный танкокрошшер", englishName = "Speculative Shreddertank" } },
    [3010] = { { item = 275446, basis = "drop", name = "Высокодоходный танкокрошшер", englishName = "High-Yield Shreddertank" } },
    [3019] = { { item = 275653, basis = "drop", name = "Островной морской змей", englishName = "Sea-Dwelling Isle Serpent" } },
    [3020] = { { item = 275654, basis = "drop", name = "Кислотный ядоклык", englishName = "Caustic Venomfang" } },
    [3030] = { { item = 275658, basis = "drop", rarityReward = true, name = "Доисторический доброзмей", englishName = "Primeval Skyfriend" } },
    [3031] = { { item = 275659, npcs = { 258928 }, basis = "drop", rarityReward = true, name = "Разоритель заговоренного пламени", englishName = "Hexflame Reaver" } },
    [3032] = { { item = 275660, basis = "drop", name = "Фурия загонщика", englishName = "Preyhunter's Fury" } },
    [3036] = { { item = 275464, basis = "drop", rarityReward = true, name = "Расписной рух фестиваля Солнца", englishName = "Sun Festival's Painted Roc" } },
    [3043] = { { item = 276162, basis = "drop", name = "Изъеденный сокрушитель душ", englishName = "Corroded Soul Crusher" } },
    [3051] = { { item = 276549, npcs = { 263456, 258920, 256631, 261142, 264854, 268090, 265262, 258916, 257906, 261109, 268049, 265237, 255088, 258254, 255087, 257863, 255927 }, basis = "drop", rarityReward = true, name = "Топазовый небесный клык", englishName = "Topaz Skyfang" } },
    [3054] = { { item = 276551, basis = "drop", name = "Лиловоспинный небесный клык", englishName = "Violet-Backed Skyfang" } },
    [3058] = { { item = 276804, basis = "drop", rarityReward = true, name = "Извивающийся выводок", englishName = "The Writhing Brood" } },
    [3060] = { { item = 276802, basis = "drop", name = "Фиолетовый извивающийся ужас", englishName = "Indigo Coiled Horror" } },
    [3061] = { { item = 276803, npcs = { 263456, 258920, 256631, 261142, 264854, 268090, 265262, 258916, 257906, 261109, 268049, 265237, 255088, 258254, 255087, 257863, 255927 }, basis = "drop", rarityReward = true, name = "Рубиновый скользмей", englishName = "Ruby Writhe" } },
    [3066] = { { item = 276926, basis = "drop", name = "Падший роевик", englishName = "Corrupted Swarmer" } },
    [3137] = { { item = 282414, basis = "drop", name = "Спороносный грибной долгоног", englishName = "Sporebearer Fungal Strider" } },
    [3172] = { { item = 287092, basis = "drop", name = "Елкоприводный карамельный аппарат Зимаррргла", englishName = "Winterrrgl's Pine-Powered Candy Cane Contraption" } },
}
atlas.mountCovenantSources = {
    [1355] = 3,
    [1358] = 3,
    [1359] = 3,
    [1367] = 4,
    [1371] = 4,
    [1387] = 2,
    [1389] = 2,
    [1394] = 1,
    [1401] = 1,
    [1402] = 1,
    [1409] = 4,
    [1429] = 3,
}
-- END reward item metadata

-- These two eggs turn directly into the item that teaches the mount.
atlas.heldItemNotes[268730].ready = atlas.mountRewardItems[16][1]
atlas.heldItemNotes[200879].ready = atlas.mountRewardItems[1672][1]

-- BEGIN Legacy source metadata
-- Verified acquisition routes; Legacy alone does not mean unavailable.
-- Applies to reviewed MountID/source-spell pairs, including non-Legacy journal sources.
-- Source pins, exceptions and review date: tools/import_rares.py.
atlas.legacySources = {
    [42] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 15779, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [45] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 16055, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [46] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 16056, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [50] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 16080, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [51] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 16081, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [52] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 16082, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [53] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 16083, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [54] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 16084, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [56] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 17450, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [62] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 17459, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [63] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 17460, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [64] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 17461, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [73] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 18991, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [74] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 18992, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ORIGINAL_WOW_BEFORE_PATCH_1_4_2005"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AN_ORIGINAL_EPIC_RACIAL_MOUNT_FROM"), historyReferences = { "https://www.warcraftmounts.com/mounts/mottledredraptor.php" }, historyKey = "purchase" },
    [110] = { state = "blackmarket", item = 19872, source = "Чёрный рынок: лот с маунтом.", routes = { { kind = "blackmarket", item = 19872 } }, references = { "https://warcraftmounts.com/bmah.php", "https://www.wowhead.com/item=19872/swift-razzashi-raptor" }, spell = 24242, reviewed = "2026-11-09", period = atlas.localizedField("CATALOG_PERIOD_20_PLAYER_ZUL_GURUB_BEFORE_PATCH_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_20_PLAYER_ZUL_GURUB_BEFORE_PATCH_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DROPPED_BY_BLOODLORD_MANDOKIR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DROPPED_BY_BLOODLORD_MANDOKIR"), historyReferences = { "https://www.wowhead.com/item=19872/swift-razzashi-raptor" }, historyKey = "loot" },
    [111] = { state = "blackmarket", item = 19902, source = atlas.L("SOURCE_BLACK_MARKET_CONTAINER"), routes = { { kind = "blackmarket", item = 19902 }, { kind = "blackmarketContainer", item = 19902, container = 169430 } }, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://warcraftmounts.com/bmah.php", "https://www.wowhead.com/item=19902", "https://www.wowhead.com/item=169430" }, spell = 24252, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_20_PLAYER_ZUL_GURUB_BEFORE_PATCH_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_20_PLAYER_ZUL_GURUB_BEFORE_PATCH_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DROPPED_BY_HIGH_PRIEST_THEKAL_CURRENT_BLACK"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DROPPED_BY_HIGH_PRIEST_THEKAL_CURRENT_BLACK"), historyReferences = { "https://www.wowhead.com/item=19902/swift-zulian-tiger" }, historyKey = "loot" },
    [122] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/00-classic/unavailable.yml" }, spell = 26656, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_OPENING_OF_THE_GATES_OF_AHN"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_OPENING_OF_THE_GATES_OF_AHN"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_THE_SCEPTER_OF_THE_SHIFTING_SANDS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_THE_SCEPTER_OF_THE_SHIFTING_SANDS"), historyReferences = { "https://www.wowhead.com/item=21176/black-qiraji-resonating-crystal", "https://www.warcraftmounts.com/mount.php?mountid=129" } },
    [125] = { spell = 30174, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_TRADING_POST_JUNE_2024_FEBRUARY_AND_SEPTEMBER"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_TRADING_POST_JUNE_2024_FEBRUARY_AND_SEPTEMBER"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24102309", "https://worldofwarcraft.blizzard.com/en-us/news/24246205", "https://worldofwarcraft.blizzard.com/en-us/news/24295383" }, tradingPost = true, references = { "https://www.bluetracker.gg/wow/topic/us-en/85662250-frequently-asked-questions-read-me/", "https://worldofwarcraft.blizzard.com/en-us/news/10734217/world-of-warcraft-trading-card-game" } },
    [169] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 37015, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [199] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/01-the-burning-crusade/unavailable.yml" }, spell = 43688, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_BURNING_CRUSADE_PATCHES_2_3_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_BURNING_CRUSADE_PATCHES_2_3_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_THE_FOURTH_HOSTAGE_RESCUE_CHEST_WITHIN_THE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_THE_FOURTH_HOSTAGE_RESCUE_CHEST_WITHIN_THE"), historyReferences = { "https://www.wowhead.com/wotlk/item=33809/amani-war-bear" }, historyKey = "loot" },
    [201] = { state = "conditional", item = 33976, source = atlas.L("SOURCE_BREWFEST_2007"), routes = { { kind = "vendor", item = 33976, npcs = { 24468, 24510 }, prerequisiteYear = 2007, holiday = 372, prerequisiteQuests = { 11400, 11419 } } }, references = { "https://www.wowhead.com/guide/world-events/holidays/brewfest", "https://www.wowhead.com/item=33976/brewfest-ram" }, spell = 43899, reviewed = "2026-12-14", period = atlas.localizedField("CATALOG_PERIOD_BREWFEST_2007"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BREWFEST_2007"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_THE_BREWFEST_RIDING_RAMS_QUEST_STARTED"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_THE_BREWFEST_RIDING_RAMS_QUEST_STARTED"), historyReferences = { "https://www.wowhead.com/item=33976/brewfest-ram", "https://www.wowhead.com/quest=11400/brewfest-riding-rams", "https://www.wowhead.com/quest=11419/brewfest-riding-rams", "https://www.wowhead.com/item=33978" } },
    [207] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 44744, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [223] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 49193, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [224] = { spell = 49322, reviewed = "2026-12-04", history = atlas.localizedField("CATALOG_HISTORY_FORMER_RECRUIT_A_FRIEND_PROGRAM_NTRADING_POST"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_FORMER_RECRUIT_A_FRIEND_PROGRAM_NTRADING_POST"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/23127426/recruit-a-friend-is-now-live", "https://worldofwarcraft.blizzard.com/en-us/news/24022618", "https://worldofwarcraft.blizzard.com/en-us/news/24295383" }, tradingPost = true },
    [230] = { spell = 51412, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_PRIME_GAMING_MARCH_30_APRIL_27_2023"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_PRIME_GAMING_MARCH_30_APRIL_27_2023"), historyReferences = { "https://us.forums.blizzard.com/en/wow/t/wow-loot-for-prime-gaming-members-get-the-big-battle-bear/1558098", "https://worldofwarcraft.blizzard.com/en-us/news/23922954" } },
    [241] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 58615, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_BURNING_CRUSADE_ARENA_SEASON_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [263] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/02-wrath-of-the-lich-king/unavailable.yml" }, spell = 59976, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_BEFORE_PATCH"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_BEFORE_PATCH"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_GLORY_OF_THE_RAIDER_25_PLAYER"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_GLORY_OF_THE_RAIDER_25_PLAYER"), historyReferences = { "https://www.warcraftmounts.com/mounts/blackprotodrake.php", "https://www.wowhead.com/item=44175/reins-of-the-plagued-proto-drake" }, historyKey = "achievement" },
    [266] = { state = "blackmarket", item = 44175, source = "Чёрный рынок: лот с маунтом.", routes = { { kind = "blackmarket", item = 44175 } }, historicalRoutes = { { kind = "blackmarketContainer", item = 44175, container = 97565 } }, containerStatus = "unverifiedCurrentPool", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://warcraftmounts.com/bmah.php", "https://www.warcraftmounts.com/mounts/plaguedprotodrake", "https://www.wowhead.com/item=44175" }, spell = 60021, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_BEFORE_PATCH"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_BEFORE_PATCH"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_GLORY_OF_THE_RAIDER_10_PLAYER"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_GLORY_OF_THE_RAIDER_10_PLAYER"), historyReferences = { "https://www.warcraftmounts.com/mounts/blackprotodrake.php", "https://www.wowhead.com/item=44175/reins-of-the-plagued-proto-drake" }, historyKey = "achievement" },
    [313] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 64927, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [317] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 65439, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [340] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 67336, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [342] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/02-wrath-of-the-lich-king/unavailable.yml" }, spell = 68056, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_FINISH_10_PLAYER_TRIAL_OF_THE_GRAND"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_FINISH_10_PLAYER_TRIAL_OF_THE_GRAND"), historyReferences = { "https://www.wowhead.com/item=49044/swift-alliance-steed" }, historyKey = "loot" },
    [343] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/02-wrath-of-the-lich-king/unavailable.yml" }, spell = 68057, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_FINISH_10_PLAYER_TRIAL_OF_THE_GRAND"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_FINISH_10_PLAYER_TRIAL_OF_THE_GRAND"), historyReferences = { "https://www.wowhead.com/item=49044/swift-alliance-steed" }, historyKey = "loot" },
    [344] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/02-wrath-of-the-lich-king/unavailable.yml" }, spell = 68187, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_A_TRIBUTE_TO_IMMORTALITY_25_PLAYER_TRIAL"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_A_TRIBUTE_TO_IMMORTALITY_25_PLAYER_TRIAL"), historyReferences = { "https://www.wowhead.com/achievement=4156/a-tribute-to-immortality" }, historyKey = "achievement" },
    [345] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/02-wrath-of-the-lich-king/unavailable.yml" }, spell = 68188, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_PATCHES_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_A_TRIBUTE_TO_IMMORTALITY_25_PLAYER_TRIAL"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_A_TRIBUTE_TO_IMMORTALITY_25_PLAYER_TRIAL"), historyReferences = { "https://www.wowhead.com/achievement=4156/a-tribute-to-immortality" }, historyKey = "achievement" },
    [358] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 71810, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_ARENA_SEASON_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [367] = { state = "available", source = atlas.L("SOURCE_DRAENEI_PALADIN"), routes = { { kind = "class", classID = 2, raceID = 11 } }, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/spell=73629/summon-exarchs-elekk" }, spell = 73629, reviewed = "2026-11-07" },
    [371] = { spell = 74856, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_TRADING_POST_MAY_2024_FEBRUARY_AND_SEPTEMBER"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_TRADING_POST_MAY_2024_FEBRUARY_AND_SEPTEMBER"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24072109", "https://worldofwarcraft.blizzard.com/en-us/news/24246205", "https://worldofwarcraft.blizzard.com/en-us/news/24295383", "https://news.blizzard.com/en-us/article/23938290/updated-dragonflight-twitch-drops-get-your-blazing-hippogryph-now" }, tradingPost = true },
    [421] = { state = "unknown", reviewReason = "announcedTradingPostReturn", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mounts/wingedguardian.php" }, spell = 98727, reviewed = "2026-11-07" },
    [424] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 101282, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_CATACLYSM_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_CATACLYSM_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [426] = { spell = 101573, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_PRIME_GAMING_JUNE_29_JULY_27_2023"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_PRIME_GAMING_JUNE_29_JULY_27_2023"), historyReferences = { "https://news.blizzard.com/en-us/article/23972664/prime-gaming-loot-get-the-swift-shorestrider-mount" } },
    [428] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 101821, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_CATACLYSM_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_CATACLYSM_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [432] = { spell = 102488, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_TWITCH_DROPS_NOVEMBER_14_21_2023"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_TWITCH_DROPS_NOVEMBER_14_21_2023"), historyReferences = { "https://news.blizzard.com/en-us/article/23987093/dragonflight-twitch-drops-get-the-dottie-pet-and-white-riding-camel-mount-now-live" } },
    [439] = { state = "conditional", source = "Торговая лавка", routes = { { kind = "tradingpost", item = 76755, currency = 2032, required = 500 } }, references = { "https://news.blizzard.com/en-us/article/24295383/last-call-september-is-a-great-month-to-celebrate-friendship-at-the-trading-post", "https://www.warcraftmounts.com/mount.php?mountid=336" }, spell = 107203, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_PASS_2011_2012_SHOP_2022_2023"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_PASS_2011_2012_SHOP_2022_2023"), conditions = atlas.localizedField("CATALOG_CONDITIONS_SUBSCRIPTION_PURCHASE_OR_TREASURE_GOBLIN_DROP_THE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_SUBSCRIPTION_PURCHASE_OR_TREASURE_GOBLIN_DROP_THE"), historyReferences = { "https://news.blizzard.com/en-us/article/23952373/world-of-warcraft-pays-homage-to-diablo-with-the-greedy-emissary-event", "https://news.blizzard.com/en-us/article/24295383/last-call-september-is-a-great-month-to-celebrate-friendship-at-the-trading-post", "https://www.warcraftmounts.com/mount.php?mountid=336" } },
    [440] = { spell = 107516, reviewed = "2026-12-04", history = atlas.localizedField("CATALOG_HISTORY_SCROLL_OF_RESURRECTION_UNTIL_2014_NTRADING_POST"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_SCROLL_OF_RESURRECTION_UNTIL_2014_NTRADING_POST"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/10017009/lets-talk-updated-scroll-of-resurrection", "https://worldofwarcraft.blizzard.com/en-us/news/12850026/the-scroll-of-resurrection-retires", "https://worldofwarcraft.blizzard.com/en-us/news/24022618" }, tradingPost = true },
    [441] = { spell = 107517, reviewed = "2026-12-04", history = atlas.localizedField("CATALOG_HISTORY_SCROLL_OF_RESURRECTION_UNTIL_2014_NTRADING_POST"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_SCROLL_OF_RESURRECTION_UNTIL_2014_NTRADING_POST"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/10017009/lets-talk-updated-scroll-of-resurrection", "https://worldofwarcraft.blizzard.com/en-us/news/12850026/the-scroll-of-resurrection-retires", "https://worldofwarcraft.blizzard.com/en-us/news/24022618" }, tradingPost = true },
    [447] = { spell = 113120, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_TWITCH_DROPS_NOVEMBER_28_DECEMBER_1_2022"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_TWITCH_DROPS_NOVEMBER_28_DECEMBER_1_2022"), historyReferences = { "https://news.blizzard.com/en-us/article/23876531/whats-playing-on-battle-net-news-and-notable-events-in-late-november-2022" } },
    [454] = { spell = 171847, reviewed = "2026-12-04", history = atlas.localizedField("CATALOG_HISTORY_FORMER_RECRUIT_A_FRIEND_PROGRAM_NTRADING_POST_2"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_FORMER_RECRUIT_A_FRIEND_PROGRAM_NTRADING_POST_2"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/18089480", "https://worldofwarcraft.blizzard.com/en-us/news/23127426/recruit-a-friend-is-now-live", "https://worldofwarcraft.blizzard.com/en-us/news/24295383" }, tradingPost = true },
    [455] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/11524458", "https://news.blizzard.com/en-us/article/23127426/recruit-a-friend-is-now-live" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 121820, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_RECRUIT_A_FRIEND_BEFORE_ITS_2019_REPLACEMENT"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_RECRUIT_A_FRIEND_BEFORE_ITS_2019_REPLACEMENT"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CHOOSE_THE_MOUNT_AFTER_A_RECRUIT_PURCHASED"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CHOOSE_THE_MOUNT_AFTER_A_RECRUIT_PURCHASED"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/11524458", "https://news.blizzard.com/en-us/article/23127426/recruit-a-friend-is-now-live" }, historyKey = "promotion" },
    [462] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 123182, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [467] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 124550, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_CATACLYSM_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_CATACLYSM_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [482] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 127178, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [484] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 127209, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [485] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 127213, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [503] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/04-mists-of-pandaria/unavailable.yml" }, spell = 129552, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/12930280/challenge-mode-end-of-season-early-warning" } },
    [518] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/04-mists-of-pandaria/unavailable.yml" }, spell = 132117, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/12930280/challenge-mode-end-of-season-early-warning" } },
    [519] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/04-mists-of-pandaria/unavailable.yml" }, spell = 132118, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/12930280/challenge-mode-end-of-season-early-warning" } },
    [520] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/04-mists-of-pandaria/unavailable.yml" }, spell = 132119, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_BEFORE_PATCH_6_0"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_PANDARIA"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/12930280/challenge-mode-end-of-season-early-warning" } },
    [523] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=423", "https://www.wowhead.com/guide/wow-digital-collectibles-tcg-collector-editions-blizzard-shop-mounts-pets" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 134573, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BLIZZARD_SHOP_LATER_THE_PRIME_GAMING_PROMOTION"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BLIZZARD_SHOP_LATER_THE_PRIME_GAMING_PROMOTION"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_SHOP_MOUNT_OR_CLAIM_THE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_SHOP_MOUNT_OR_CLAIM_THE"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=423", "https://www.wowhead.com/guide/wow-digital-collectibles-tcg-collector-editions-blizzard-shop-mounts-pets" } },
    [532] = { spell = 136505, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_TRADING_POST_OCTOBER_2026_NTWITCH_DROPS_AUGUST"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_TRADING_POST_OCTOBER_2026_NTWITCH_DROPS_AUGUST"), historyReferences = { "https://github.com/ThingEngineering/wowthing-data/blob/27dcab420fb2f17880635fceb9974805544adbb5/db/trading-post/2026/10.yml", "https://worldofwarcraft.blizzard.com/en-us/news/24126707" }, tradingPost = true },
    [541] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 139407, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [544] = { state = "unknown", reviewReason = "returningPartnerPromotions", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24017506/prime-gaming-loot-get-the-armored-bloodwing-mount" }, spell = 139595, reviewed = "2026-11-07" },
    [550] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/04-mists-of-pandaria/unavailable.yml" }, spell = 142641, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BRAWLER_S_GUILD_SEASONS_1_AND_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BRAWLER_S_GUILD_SEASONS_1_AND_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_AFTER_REACHING_RANK_10_IN_SEASON"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_AFTER_REACHING_RANK_10_IN_SEASON"), historyReferences = { "https://www.wowhead.com/news/brawlers-guild-in-warlords-of-draenor-treasure-chests-and-sounds-added-to-243411" }, historyKey = "purchase" },
    [558] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/04-mists-of-pandaria/unavailable.yml" }, spell = 148396, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_PATCHES_5_4_6"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_PATCHES_5_4_6"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DEFEAT_GARROSH_IN_SIEGE_OF_ORGRIMMAR_ON"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DEFEAT_GARROSH_IN_SIEGE_OF_ORGRIMMAR_ON"), historyReferences = { "https://www.wowhead.com/news/preparing-for-6-0-guide-to-removed-mounts-pets-transmog-gear-titles-achievements-242815" } },
    [562] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 148618, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [563] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 148619, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [564] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 148620, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_ARENA_SEASON_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [568] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/11524458", "https://news.blizzard.com/en-us/article/23127426/recruit-a-friend-is-now-live" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 149801, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_RECRUIT_A_FRIEND_BEFORE_ITS_2019_REPLACEMENT"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_RECRUIT_A_FRIEND_BEFORE_ITS_2019_REPLACEMENT"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CHOOSE_THE_MOUNT_AFTER_A_RECRUIT_PURCHASED"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CHOOSE_THE_MOUNT_AFTER_A_RECRUIT_PURCHASED"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/11524458", "https://news.blizzard.com/en-us/article/23127426/recruit-a-friend-is-now-live" }, historyKey = "promotion" },
    [606] = { state = "blackmarket", item = 115484, source = "Чёрный рынок: лот с маунтом.", routes = { { kind = "blackmarket", item = 115484 } }, references = { "https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/13%20-%20Black%20Market%20Auction%20House/Black%20Market%20Auction%20House.lua#L247-L273" }, spell = 170347, reviewed = "2026-11-19", period = atlas.localizedField("CATALOG_PERIOD_WORLD_OF_WARCRAFT_S_10TH_AND_20TH"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WORLD_OF_WARCRAFT_S_10TH_AND_20TH"), conditions = atlas.localizedField("CATALOG_CONDITIONS_AT_THE_10TH_ANNIVERSARY_EARN_BOLDLY_YOU"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_AT_THE_10TH_ANNIVERSARY_EARN_BOLDLY_YOU"), historyReferences = { "https://www.wowhead.com/achievement=9550/boldly-you-sought-the-power-of-ragnaros", "https://news.blizzard.com/en-us/article/24147266/the-world-of-warcraft-20th-anniversary-celebration-update-is-now-live" }, historyKey = "event" },
    [651] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/04-mists-of-pandaria/unavailable.yml" }, spell = 171845, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_AZEROTH_CHOPPERS_PROMOTION_AUGUST_SEPTEMBER_2014"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_AZEROTH_CHOPPERS_PROMOTION_AUGUST_SEPTEMBER_2014"), conditions = atlas.localizedField("CATALOG_CONDITIONS_LOG_IN_TO_WOW_DURING_THE_PROMOTION"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_LOG_IN_TO_WOW_DURING_THE_PROMOTION"), historyReferences = { "https://www.warcraftmounts.com/mounts/warlordsdeathwheel.php" }, historyKey = "promotion" },
    [654] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/05-warlords-of-draenor/unavailable.yml" }, spell = 171848, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARLORDS_OF_DRAENOR_BEFORE_THE_LEGION_PRE"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARLORDS_OF_DRAENOR_BEFORE_THE_LEGION_PRE"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_DRAENOR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_SILVER_OR_BETTER_IN_EVERY_DRAENOR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/20175676/time-s-running-out" } },
    [759] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 186828, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARLORDS_OF_DRAENOR_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARLORDS_OF_DRAENOR_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [760] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 189043, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARLORDS_OF_DRAENOR_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARLORDS_OF_DRAENOR_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [761] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 189044, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARLORDS_OF_DRAENOR_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARLORDS_OF_DRAENOR_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [764] = { state = "conditional", item = 128422, source = atlas.L("SOURCE_REMNANT_OF_CHAOS"), routes = { { kind = "quest", item = 128422, quest = 40962, startQuest = 40904, prerequisiteItem = 133762 } }, references = { "https://worldofwarcraft.blizzard.com/en-us/news/20175676/time-s-running-out", "https://www.wowhead.com/item=133762/remnant-of-chaos" }, spell = 189999, reviewed = "2026-12-14", period = atlas.localizedField("CATALOG_PERIOD_FROM_PATCH_6_2_3_UNTIL_LEGION"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_FROM_PATCH_6_2_3_UNTIL_LEGION"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DEFEAT_ARCHIMONDE_ON_HEROIC_OR_MYTHIC_AND"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DEFEAT_ARCHIMONDE_ON_HEROIC_OR_MYTHIC_AND"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/20175676/time-s-running-out" } },
    [848] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 227986, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [849] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 227988, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [850] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 227989, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [851] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 227991, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_ARENA_SEASON_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_ARENA_SEASON_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [852] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 227994, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_ARENA_SEASON_5"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_ARENA_SEASON_5"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [853] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 227995, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_ARENA_SEASON_6"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_ARENA_SEASON_6"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [878] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/06-legion/unavailable.yml" }, spell = 230844, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BRAWLER_S_GUILD_SEASON_3_LEGION"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BRAWLER_S_GUILD_SEASON_3_LEGION"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_FROM_THE_QUARTERMASTER_AFTER_REACHING_BRAWLER"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_FROM_THE_QUARTERMASTER_AFTER_REACHING_BRAWLER"), historyReferences = { "https://www.wowhead.com/item=142403/brawlers-burly-basilisk" }, historyKey = "purchase" },
    [896] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-gb/article/20532383/update-for-azeroth-event-temporarily-reactivated" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 232405, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_FOR_AZEROTH_PROMOTION_FEBRUARY_MARCH_2017_REOPENED"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_FOR_AZEROTH_PROMOTION_FEBRUARY_MARCH_2017_REOPENED"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PLAY_15_HEROES_OF_THE_STORM_MATCHES"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PLAY_15_HEROES_OF_THE_STORM_MATCHES"), historyReferences = { "https://news.blizzard.com/en-gb/article/20532383/update-for-azeroth-event-temporarily-reactivated" }, historyKey = "promotion" },
    [937] = { state = "conditional", source = atlas.L("SOURCE_SCARAB_LORD"), routes = { { kind = "legacyTitle", title = "Scarab Lord" } }, references = { "https://www.warcraftmounts.com/mount.php?mountid=906", "https://www.wowhead.com/spell=239770" }, spell = 239770, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_FROM_PATCH_7_3_5_2018_FOR"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_FROM_PATCH_7_3_5_2018_FOR"), conditions = atlas.localizedField("CATALOG_CONDITIONS_HOLD_THE_SCARAB_LORD_TITLE_EARNED_DURING"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_HOLD_THE_SCARAB_LORD_TITLE_EARNED_DURING"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=906" } },
    [948] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 243201, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_ARENA_SEASON_7"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_ARENA_SEASON_7"), conditions = atlas.localizedField("CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_EARN_THE_GLADIATOR_REWARD_AT_THE_END"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/3039491/pvp-season-10-begins" }, historyKey = "pvp" },
    [959] = { spell = 245723, reviewed = "2026-12-23", promotionEnded = true, promotionEvent = "Blizzcon 2017", references = { "https://warcraft.wiki.gg/wiki/Stormwind_Skychaser" } },
    [960] = { spell = 245725, reviewed = "2026-12-23", promotionEnded = true, promotionEvent = "Blizzcon 2017", references = { "https://warcraft.wiki.gg/wiki/Orgrimmar_Interceptor" } },
    [978] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/06-legion/unavailable.yml" }, spell = 253639, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_LEGION_UNTIL_BATTLE_FOR_AZEROTH_LAUNCHED_AGAIN"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_LEGION_UNTIL_BATTLE_FOR_AZEROTH_LAUNCHED_AGAIN"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DEFEAT_ARGUS_ON_HEROIC_OR_MYTHIC_AND"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DEFEAT_ARGUS_ON_HEROIC_OR_MYTHIC_AND"), historyReferences = { "https://www.wowhead.com/spell=253639/violet-spellwing", "https://news.blizzard.com/en-us/article/24242738/embrace-the-chaos-of-the-final-weekend-of-legion-remix" } },
    [994] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 254812, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, historyKey = "purchase" },
    [1030] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 262022, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1031] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 262023, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1032] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 262024, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1035] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 262027, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BATTLE_FOR_AZEROTH_ARENA_SEASON_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1039] = { state = "blackmarket", item = 163042, source = atlas.L("SOURCE_BLACK_MARKET_CONTAINER"), routes = { { kind = "blackmarket", item = 163042 }, { kind = "blackmarketContainer", item = 163042, container = 169430 } }, references = { "https://news.blizzard.com/en-us/article/23529209/shadowlands-content-update-notes", "https://news.blizzard.com/en-us/article/23691036/hotfixes-november-1-2021", "https://www.wowhead.com/item=169430/unclaimed-black-market-container" }, spell = 264058, reviewed = "2026-11-19", period = atlas.localizedField("CATALOG_PERIOD_BATTLE_FOR_AZEROTH_BEFORE_THE_SHADOWLANDS_PRE"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BATTLE_FOR_AZEROTH_BEFORE_THE_SHADOWLANDS_PRE"), conditions = atlas.localizedField("CATALOG_CONDITIONS_TALUTU_IN_DAZAR_ALOR_HORDE_AND_TRICKY"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_TALUTU_IN_DAZAR_ALOR_HORDE_AND_TRICKY"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/23485198/updated-july-24-time-runs-short-battle-for-azeroth" }, historyKey = "purchase" },
    [1049] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/06-legion/unavailable.yml" }, spell = 272472, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WAR_OF_THE_THORNS_BEFORE_BATTLE_FOR"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WAR_OF_THE_THORNS_BEFORE_BATTLE_FOR"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_WAR_OF_THE_THORNS_CHAPTER_2"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_WAR_OF_THE_THORNS_CHAPTER_2"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/21964421" } },
    [1054] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/06-legion/unavailable.yml" }, spell = 274610, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WAR_OF_THE_THORNS_BEFORE_BATTLE_FOR"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WAR_OF_THE_THORNS_BEFORE_BATTLE_FOR"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_WAR_OF_THE_THORNS_CHAPTER_2"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_WAR_OF_THE_THORNS_CHAPTER_2"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/21964421" } },
    [1168] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24072150" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 278966, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_HEARTHSTONE_10TH_ANNIVERSARY_MARCH_11_MAY_14"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_HEARTHSTONE_10TH_ANNIVERSARY_MARCH_11_MAY_14"), conditions = atlas.localizedField("CATALOG_CONDITIONS_LOG_INTO_HEARTHSTONE_ON_THE_LINKED_BATTLE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_LOG_INTO_HEARTHSTONE_ON_THE_LINKED_BATTLE"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24072150" }, historyKey = "promotion" },
    [1220] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/07-battle-for-azeroth/unavailable.yml" }, spell = 289639, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BRAWLER_S_GUILD_SEASON_4_BATTLE_FOR"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BRAWLER_S_GUILD_SEASON_4_BATTLE_FOR"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_THE_BRAWLER_S_GUILD_MURDER_MYSTERY"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_THE_BRAWLER_S_GUILD_MURDER_MYSTERY"), historyReferences = { "https://www.wowhead.com/item=166724/bruce" }, historyKey = "quest" },
    [1240] = { state = "blackmarket", item = 172012, source = "Чёрный рынок: лот с маунтом.", routes = { { kind = "blackmarket", item = 172012 } }, references = { "https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/13%20-%20Black%20Market%20Auction%20House/Black%20Market%20Auction%20House.lua#L247-L273" }, spell = 294197, reviewed = "2026-11-19", period = atlas.localizedField("CATALOG_PERIOD_WORLD_OF_WARCRAFT_S_15TH_AND_20TH"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WORLD_OF_WARCRAFT_S_15TH_AND_20TH"), conditions = atlas.localizedField("CATALOG_CONDITIONS_AT_THE_15TH_ANNIVERSARY_EARN_MEMORIES_OF"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_AT_THE_15TH_ANNIVERSARY_EARN_MEMORIES_OF"), historyReferences = { "https://www.wowhead.com/achievement=13931/memories-of-fel-frost-and-fire", "https://news.blizzard.com/en-us/article/24147266/the-world-of-warcraft-20th-anniversary-celebration-update-is-now-live" }, historyKey = "event" },
    [1259] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 300154, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, historyKey = "purchase" },
    [1265] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/23529209/shadowlands-content-update-notes" }, spell = 302143, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BATTLE_FOR_AZEROTH_PATCH_8_3_UNTIL"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BATTLE_FOR_AZEROTH_PATCH_8_3_UNTIL"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DEFEAT_N_ZOTH_ON_HEROIC_OR_MYTHIC"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DEFEAT_N_ZOTH_ON_HEROIC_OR_MYTHIC"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/23529209/shadowlands-content-update-notes" } },
    [1266] = { spell = 302361, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_IN_GAME_SHOP_AUGUST_2019_NTRADING_POST"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_IN_GAME_SHOP_AUGUST_2019_NTRADING_POST"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/23086690", "https://news.blizzard.com/en-us/article/24064542/green-is-good-during-marchs-trading-post", "https://worldofwarcraft.blizzard.com/en-us/news/24295383" }, tradingPost = true },
    [1267] = { spell = 302362, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_IN_GAME_SHOP_AUGUST_2019_NTRADING_POST"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_IN_GAME_SHOP_AUGUST_2019_NTRADING_POST"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/23086690", "https://news.blizzard.com/en-us/article/24064542/green-is-good-during-marchs-trading-post", "https://worldofwarcraft.blizzard.com/en-us/news/24295383" }, tradingPost = true },
    [1287] = { state = "conditional", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/news/blizzard-clarifies-availability-of-previous-recruit-a-friend-reward-track-332019", "https://www.warcraftmounts.com/mount.php?mountid=1179", "https://news.blizzard.com/en-us/article/24319209/get-the-world-of-warcraft-celebration-bundle" }, spell = 307256, reviewed = "2026-12-14", period = atlas.localizedField("CATALOG_PERIOD_PREVIOUS_RECRUIT_A_FRIEND_TRACK_RECRUITS_ADDED"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_PREVIOUS_RECRUIT_A_FRIEND_TRACK_RECRUITS_ADDED"), conditions = atlas.localizedField("CATALOG_CONDITIONS_NINE_PAID_RECRUIT_MONTHS_THE_OLD_TRACK"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_NINE_PAID_RECRUIT_MONTHS_THE_OLD_TRACK"), historyReferences = { "https://www.wowhead.com/news/blizzard-clarifies-availability-of-previous-recruit-a-friend-reward-track-332019", "https://www.warcraftmounts.com/mount.php?mountid=1179" } },
    [1288] = { state = "conditional", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/news/blizzard-clarifies-availability-of-previous-recruit-a-friend-reward-track-332019", "https://www.warcraftmounts.com/mount.php?mountid=1180", "https://news.blizzard.com/en-us/article/24319209/get-the-world-of-warcraft-celebration-bundle" }, spell = 307263, reviewed = "2026-12-14", period = atlas.localizedField("CATALOG_PERIOD_PREVIOUS_RECRUIT_A_FRIEND_TRACK_RECRUITS_ADDED"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_PREVIOUS_RECRUIT_A_FRIEND_TRACK_RECRUITS_ADDED"), conditions = atlas.localizedField("CATALOG_CONDITIONS_THREE_PAID_RECRUIT_MONTHS_THE_OLD_TRACK"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_THREE_PAID_RECRUIT_MONTHS_THE_OLD_TRACK"), historyReferences = { "https://www.wowhead.com/news/blizzard-clarifies-availability-of-previous-recruit-a-friend-reward-track-332019", "https://www.warcraftmounts.com/mount.php?mountid=1180" } },
    [1312] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1553", "https://www.warcraftmounts.com/mount.php?mountid=1554" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 315132, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2022"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2022"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1553", "https://www.warcraftmounts.com/mount.php?mountid=1554" }, historyKey = "promotion" },
    [1363] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 332400, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1424] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1339" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 341821, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BLIZZARD_30TH_ANNIVERSARY_PACKS_UNTIL_FEBRUARY_20"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BLIZZARD_30TH_ANNIVERSARY_PACKS_UNTIL_FEBRUARY_20"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_HEROIC_OR_EPIC_BLIZZARD_ANNIVERSARY"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_HEROIC_OR_EPIC_BLIZZARD_ANNIVERSARY"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1339" }, historyKey = "purchase" },
    [1458] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/23639755/updated-march-8-9-0-5-update-notes", "https://www.warcraftmounts.com/mount.php?mountid=1341" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 348162, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_SHADOWLANDS_FROM_PATCH_9_0_5_2021"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_SHADOWLANDS_FROM_PATCH_9_0_5_2021"), conditions = atlas.localizedField("CATALOG_CONDITIONS_OWN_A_PURCHASED_COPY_OF_SHADOWLANDS_ON"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_OWN_A_PURCHASED_COPY_OF_SHADOWLANDS_ON"), historyReferences = { "https://news.blizzard.com/en-us/article/23639755/updated-march-8-9-0-5-update-notes", "https://www.warcraftmounts.com/mount.php?mountid=1341" } },
    [1480] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 353036, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1517] = { spell = 358072, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_BLIZZCON_2023_THE_MOUNT_CAME_WITH_THE"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_BLIZZCON_2023_THE_MOUNT_CAME_WITH_THE"), historyReferences = { "https://news.blizzard.com/en-us/article/24009160/the-blizzcon-collection-is-on-sale-now" }, promotionEnded = true },
    [1552] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/08-shadowlands/unavailable.yml" }, spell = 359545, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_SHADOWLANDS_PATCH_9_2_UNTIL_DRAGONFLIGHT_LAUNCHED"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_SHADOWLANDS_PATCH_9_2_UNTIL_DRAGONFLIGHT_LAUNCHED"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DEFEAT_THE_JAILER_ON_HEROIC_OR_MYTHIC"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DEFEAT_THE_JAILER_ON_HEROIC_OR_MYTHIC"), historyReferences = { "https://news.blizzard.com/en-gb/article/23850853/updated-nov-17-things-to-do-in-the-shadowlands-when-you-re-mostly-dead" } },
    [1572] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 365559, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1576] = { state = "conditional", item = 190170, source = atlas.L("SOURCE_ANTIQUE_BRONZE_BULLION"), routes = { { kind = "vendor", item = 190170, reagent = 213089, required = 3 } }, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/item=190170/jigglesworth-sr", "https://news.blizzard.com/en-us/article/24073146/dragonflight-season-4-is-now-live" }, spell = 366791, reviewed = "2026-12-14", period = atlas.localizedField("CATALOG_PERIOD_SHADOWLANDS_SEASON_4_2022_AGAIN_IN_DRAGONFLIGHT"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_SHADOWLANDS_SEASON_4_2022_AGAIN_IN_DRAGONFLIGHT"), conditions = atlas.localizedField("CATALOG_CONDITIONS_ACHIEVEMENT_CFFFFD200_HACHIEVEMENT_15684_H_FATES_OF"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_ACHIEVEMENT_CFFFFD200_HACHIEVEMENT_15684_H_FATES_OF"), historyReferences = { "https://news.blizzard.com/en-gb/article/23850853/updated-nov-17-things-to-do-in-the-shadowlands-when-you-re-mostly-dead", "https://news.blizzard.com/en-us/article/24073146/dragonflight-season-4-is-now-live" }, historyKey = "achievement" },
    [1577] = { spell = 366962, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_IN_GAME_SHOP_MARCH_1_31_2024"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_IN_GAME_SHOP_MARCH_1_31_2024"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24064543", "https://worldofwarcraft.blizzard.com/en-us/news/24295383" }, tradingPost = true },
    [1579] = { spell = 367620, reviewed = "2026-12-04", history = atlas.localizedField("CATALOG_HISTORY_FROM_DECEMBER_2024_SELECT_RAZER_DEVICES_CAME"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_FROM_DECEMBER_2024_SELECT_RAZER_DEVICES_CAME"), historyReferences = { "https://news.blizzard.com/en-gb/article/24167166", "https://gleam.io/giveaways/NTMlJ" } },
    [1583] = { spell = 367875, reviewed = "2026-11-11", history = atlas.localizedField("CATALOG_HISTORY_IN_GAME_SHOP_JULY_2023"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_IN_GAME_SHOP_JULY_2023"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/23978156" } },
    [1596] = { state = "unknown", reviewReason = "diabloPurchaseEntitlement", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/item=191114" }, spell = 369476, reviewed = "2026-11-07" },
    [1599] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 370346, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_SHADOWLANDS_ARENA_SEASON_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1602] = { state = "unknown", reviewReason = "classicUpgradeEntitlement", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/spell=370770", "https://worldofwarcraft.blizzard.com/en-us/news/23846694" }, spell = 370770, reviewed = "2026-12-23", promotionNote = atlas.localizedField("CATALOG_PROMOTIONNOTE_INCLUDED_WITH_THE_NORTHREND_EPIC_UPGRADE_FOR"), englishPromotionNote = atlas.localeText("enUS", "CATALOG_PROMOTIONNOTE_INCLUDED_WITH_THE_NORTHREND_EPIC_UPGRADE_FOR"), promotionEnded = true },
    [1660] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 377071, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1662] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1553", "https://www.warcraftmounts.com/mount.php?mountid=1554" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 381529, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2022"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2022"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1553", "https://www.warcraftmounts.com/mount.php?mountid=1554" }, historyKey = "promotion" },
    [1679] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-gb/article/23850853/updated-nov-17-things-to-do-in-the-shadowlands-when-you-re-mostly-dead" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 386452, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_CLASSIC_PROMOTION"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WRATH_OF_THE_LICH_KING_CLASSIC_PROMOTION"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_THE_DEATH_KNIGHT_STARTING_EXPERIENCE_IN"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_THE_DEATH_KNIGHT_STARTING_EXPERIENCE_IN"), historyReferences = { "https://news.blizzard.com/en-gb/article/23850853/updated-nov-17-things-to-do-in-the-shadowlands-when-you-re-mostly-dead" }, historyKey = "promotion" },
    [1699] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1660", "https://www.warcraftmounts.com/mount.php?mountid=1617" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 400976, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_IN_2023_2024"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_IN_2023_2024"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1660", "https://www.warcraftmounts.com/mount.php?mountid=1617" }, historyKey = "promotion" },
    [1739] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 408977, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1797] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1660", "https://www.warcraftmounts.com/mount.php?mountid=1617" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 419567, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_IN_2023_2024"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_IN_2023_2024"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1660", "https://www.warcraftmounts.com/mount.php?mountid=1617" }, historyKey = "promotion" },
    [1822] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 424539, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_4"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_4"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1831] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 425416, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DRAGONFLIGHT_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [1946] = { spell = 428065, reviewed = "2026-12-04", promotionNote = atlas.localizedField("CATALOG_PROMOTIONNOTE_THE_JOURNAL_LISTS_A_PROMOTION_NO_REQUIREMENTS"), englishPromotionNote = atlas.localeText("enUS", "CATALOG_PROMOTIONNOTE_THE_JOURNAL_LISTS_A_PROMOTION_NO_REQUIREMENTS"), references = { "https://www.warcraftmounts.com/mount.php?mountid=1658" } },
    [1947] = { spell = 428067, reviewed = "2026-12-04", history = atlas.localizedField("CATALOG_HISTORY_TRADING_POST_AUGUST_2026"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_TRADING_POST_AUGUST_2026"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24294061" }, tradingPost = true },
    [1959] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24072150" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 431992, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_HEARTHSTONE_10TH_ANNIVERSARY_MARCH_11_22_2024"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_HEARTHSTONE_10TH_ANNIVERSARY_MARCH_11_22_2024"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DROP_FROM_DR_BOOM_DURING_ANNIVERSARY_ENCOUNTERS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DROP_FROM_DR_BOOM_DURING_ANNIVERSARY_ENCOUNTERS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24072150" }, historyKey = "loot" },
    [2060] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435044, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2063] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435082, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2064] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435084, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2065] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435108, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2067] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435107, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2068] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435103, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2069] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435109, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2070] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435115, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2071] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435118, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2072] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435123, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2073] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435128, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2074] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435127, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2075] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435126, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2076] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435124, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2077] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435125, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2078] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435131, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2080] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435133, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2081] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435145, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2083] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435146, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2084] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435147, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2085] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435149, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2086] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435150, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2087] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435153, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2088] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435160, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2089] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 435161, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2090] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 437162, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_PLUNDERSTORM_MARCH_MAY_2024_JANUARY_FEBRUARY_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_PLUNDERSTORM_MARCH_MAY_2024_JANUARY_FEBRUARY_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_FIRST_EVENT_REWARD_PROGRESSION_PURCHASE_WITH_PLUNDER"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_FIRST_EVENT_REWARD_PROGRESSION_PURCHASE_WITH_PLUNDER"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24166265" } },
    [2091] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24115320" }, spell = 439138, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_DRAGONFLIGHT_SEASON_4_UNTIL_THE_WAR_WITHIN"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DRAGONFLIGHT_SEASON_4_UNTIL_THE_WAR_WITHIN"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLEAR_ALL_THREE_AWAKENED_DRAGONFLIGHT_RAIDS_ON"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLEAR_ALL_THREE_AWAKENED_DRAGONFLIGHT_RAIDS_ON"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24115320" } },
    [2116] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24057483/the-war-within-radiant-echoes-event-overview" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 441324, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_RADIANT_ECHOES_JULY_30_AUGUST_26_2024"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_RADIANT_ECHOES_JULY_30_AUGUST_26_2024"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_FROM_THE_EVENT_VENDOR_FOR_20"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_FROM_THE_EVENT_VENDOR_FOR_20"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24057483/the-war-within-radiant-echoes-event-overview" }, historyKey = "purchase" },
    [2117] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24057483/the-war-within-radiant-echoes-event-overview" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 441325, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_RADIANT_ECHOES_JULY_30_AUGUST_26_2024"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_RADIANT_ECHOES_JULY_30_AUGUST_26_2024"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_FROM_THE_EVENT_VENDOR_FOR_20"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_FROM_THE_EVENT_VENDOR_FOR_20"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24057483/the-war-within-radiant-echoes-event-overview" }, historyKey = "purchase" },
    [2118] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 441794, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_PANDARIA_REMIX_VENDORS"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "purchase" },
    [2142] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 446017, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_ACHIEVEMENT_CFFFFD200_HACHIEVEMENT_20593_H_TIME_TRIAL"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_ACHIEVEMENT_CFFFFD200_HACHIEVEMENT_20593_H_TIME_TRIAL"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "achievement" },
    [2143] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_MISTS_OF_PANDARIA"), spell = 446022, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_MISTS_OF_PANDARIA_MAY_AUGUST"), conditions = atlas.localizedField("CATALOG_CONDITIONS_ACHIEVEMENT_CFFFFD200_HACHIEVEMENT_19876_H_VALE_OF"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_ACHIEVEMENT_CFFFFD200_HACHIEVEMENT_19876_H_VALE_OF"), historyReferences = { "https://news.blizzard.com/en-us/article/24123573/world-of-warcraft-remix-mists-of-pandaria-ends-soon", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/pandaria.yml" }, historyKey = "achievement" },
    [2145] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1715" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 446352, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_TROPICAL_WAVE_PACK_IN_THE_SHOP_UNTIL"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_TROPICAL_WAVE_PACK_IN_THE_SHOP_UNTIL"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_TROPICAL_WAVE_PACK"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_TROPICAL_WAVE_PACK"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1715" }, historyKey = "purchase" },
    [2199] = { state = "unknown", reviewReason = "regionalPromotionReturn", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/news/customizable-mecha-panthers-and-first-flying-vendor-mount-coming-in-chinese-379297" }, spell = 449132, reviewed = "2026-12-23", promotionEnded = true, promotionReturnRegion = 5 },
    [2203] = { state = "unknown", reviewReason = "regionalPromotionReturn", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/news/customizable-mecha-panthers-and-first-flying-vendor-mount-coming-in-chinese-379297" }, spell = 449142, reviewed = "2026-12-23", promotionEnded = true, promotionReturnRegion = 5 },
    [2218] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/10-the-war-within/unavailable.yml" }, spell = 449466, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_WAR_WITHIN_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_WAR_WITHIN_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [2220] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24257262/what-to-tackle-in-the-war-within-before-the-launch-of-midnight", "https://worldofwarcraft.blizzard.com/en-gb/news/24247523" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 451487, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MIDNIGHT_PRE_EXPANSION_EVENT_JANUARY_27_MARCH"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MIDNIGHT_PRE_EXPANSION_EVENT_JANUARY_27_MARCH"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_FROM_THE_EVENT_VENDOR_FOR_100"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_FROM_THE_EVENT_VENDOR_FOR_100"), historyReferences = { "https://news.blizzard.com/en-us/article/24257262/what-to-tackle-in-the-war-within-before-the-launch-of-midnight", "https://worldofwarcraft.blizzard.com/en-gb/news/24247523" }, historyKey = "purchase" },
    [2232] = { spell = 453255, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_A_CODE_CAME_WITH_THE_2024_STEELSERIES"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_A_CODE_CAME_WITH_THE_2024_STEELSERIES"), historyReferences = { "https://steelseries.com/press/146-steelseries-x-blizzard-entertainment-unite-for-a-limited-edition-world", "https://www.wowhead.com/item=224574/savage-ebony-battle-turtle" }, promotionEnded = true },
    [2235] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1818", "https://www.warcraftmounts.com/mount.php?mountid=1735" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 454682, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2024"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2024"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1818", "https://www.warcraftmounts.com/mount.php?mountid=1735" }, historyKey = "promotion" },
    [2240] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 457656, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, historyKey = "purchase" },
    [2255] = { spell = 459784, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_2025_THE_PHOENIX_WAS_A"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_2025_THE_PHOENIX_WAS_A"), historyReferences = { "https://wow.blizzard.cn/news/20250114/40570_1206486.html", "https://news.17173.com/content/01292026/143628754.shtml" }, promotionEnded = true },
    [2259] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1818", "https://www.warcraftmounts.com/mount.php?mountid=1735" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 463025, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2024"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2024"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1818", "https://www.warcraftmounts.com/mount.php?mountid=1735" }, historyKey = "promotion" },
    [2261] = { state = "conditional", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24316098/join-the-world-of-warcraft-22nd-anniversary-celebration", "https://www.icy-veins.com/wow/coldflame-tempest-mount-guide" }, spell = 463133, reviewed = "2026-12-14", period = atlas.localizedField("CATALOG_PERIOD_DURING_THE_WOW_ANNIVERSARY_CELEBRATION_IN_TANARIS"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DURING_THE_WOW_ANNIVERSARY_CELEBRATION_IN_TANARIS"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_THE_EIGHT_ANNIVERSARY_ACHIEVEMENTS_FOR_A"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_THE_EIGHT_ANNIVERSARY_ACHIEVEMENTS_FOR_A"), historyReferences = { "https://news.blizzard.com/en-us/article/24316098/join-the-world-of-warcraft-22nd-anniversary-celebration", "https://www.icy-veins.com/wow/coldflame-tempest-mount-guide" } },
    [2262] = { spell = 464443, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_AUGUST_OCTOBER_2024_PLAYERS_CLAIMED"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_AUGUST_OCTOBER_2024_PLAYERS_CLAIMED"), historyReferences = { "https://wow.blizzard.cn/news/23850855/", "https://news.17173.com/content/10092024/021509083.shtml" }, promotionEnded = true },
    [2265] = { state = "unknown", reviewReason = "returningShopOffer", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1819" }, spell = 465235, reviewed = "2026-11-07" },
    [2298] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/pvp/unavailable.yml" }, spell = 466144, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_WAR_WITHIN_ARENA_SEASON_2"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_WAR_WITHIN_ARENA_SEASON_2"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [2304] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 466811, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, historyKey = "purchase" },
    [2305] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 466812, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, historyKey = "purchase" },
    [2307] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 466838, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, historyKey = "purchase" },
    [2308] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 466845, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WARCRAFT_30TH_ANNIVERSARY_SHOP_BUNDLE_2024_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_WARCRAFT_30TH_ANNIVERSARY_MOUNT_BUNDLE"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1820", "https://www.warcraftmounts.com/mount.php?mountid=1821", "https://www.warcraftmounts.com/mount.php?mountid=1822", "https://www.warcraftmounts.com/mount.php?mountid=1823" }, historyKey = "purchase" },
    [2324] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 471696, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_PLUNDERSTORM_JANUARY_FEBRUARY_2025_UNTIL_PATCH_11"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_PLUNDER_FROM_THE_PLUNDERSTORE"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24166265" }, historyKey = "purchase" },
    [2326] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24244426" }, spell = 472157, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_WAR_WITHIN_ARENA_SEASON_3"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_WAR_WITHIN_ARENA_SEASON_3"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [2330] = { state = "unknown", reviewReason = "shopRotation", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/item=233020" }, spell = 472488, reviewed = "2026-11-07" },
    [2331] = { state = "unknown", reviewReason = "shopRotation", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/item=233019" }, spell = 472489, reviewed = "2026-11-07" },
    [2478] = { spell = 1216542, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_JANUARY_15_FEBRUARY_27_2025"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_JANUARY_15_FEBRUARY_27_2025"), historyReferences = { "https://wow.blizzard.cn/news/20250113/40565_1206145.html", "https://www.ali213.net/news/html/2025-1/900061.html" }, promotionEnded = true },
    [2526] = { state = "unknown", reviewReason = "shopOrTradingPostRotation", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24201771" }, spell = 1226851, reviewed = "2026-11-07" },
    [2531] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/item=239020/tyrannotorts-treat", "https://www.warcraftmounts.com/retired.php" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1227076, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_DASTARDLY_DUOS_JUNE_JULY_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DASTARDLY_DUOS_JUNE_JULY_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_THE_FOURTH_WEEK_EVENT_QUEST_THEN"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_THE_FOURTH_WEEK_EVENT_QUEST_THEN"), historyReferences = { "https://www.wowhead.com/item=239020/tyrannotorts-treat", "https://www.warcraftmounts.com/retired.php" }, historyKey = "purchase" },
    [2542] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1229276, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2544] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1229283, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2546] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1229288, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2573] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1980", "https://www.warcraftmounts.com/mount.php?mountid=2020" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1234971, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1980", "https://www.warcraftmounts.com/mount.php?mountid=2020" }, historyKey = "promotion" },
    [2574] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1235513, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2582] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24213954" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1236262, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MISTS_OF_PANDARIA_CLASSIC_PROMOTION_JULY_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MISTS_OF_PANDARIA_CLASSIC_PROMOTION_JULY_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_COMPLETE_THE_PANDAREN_STARTING_EXPERIENCE_IN_MISTS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_COMPLETE_THE_PANDAREN_STARTING_EXPERIENCE_IN_MISTS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24213954" }, historyKey = "promotion" },
    [2593] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1238729, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2605] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24213953/now-live-stop-greedy-goblins-for-diabolical-goodies" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1241429, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_A_GREEDY_EMISSARY_JULY_1_29_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_A_GREEDY_EMISSARY_JULY_1_29_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DROP_FROM_TREASURE_GOBLINS_DURING_THE_EVENT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DROP_FROM_TREASURE_GOBLINS_DURING_THE_EVENT"), historyReferences = { "https://news.blizzard.com/en-us/article/24213953/now-live-stop-greedy-goblins-for-diabolical-goodies" }, historyKey = "loot" },
    [2606] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/10-the-war-within/unavailable.yml" }, spell = 1242272, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_THE_WAR_WITHIN_PATCH_11_2_UNTIL"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_THE_WAR_WITHIN_PATCH_11_2_UNTIL"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DEFEAT_DIMENSIUS_ON_HEROIC_OR_MYTHIC_AND"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DEFEAT_DIMENSIUS_ON_HEROIC_OR_MYTHIC_AND"), historyReferences = { "https://warcraftmounts.com/mounts/royalvoidwing.php" } },
    [2608] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://news.blizzard.com/en-us/article/24257262/what-to-tackle-in-the-war-within-before-the-launch-of-midnight", "https://worldofwarcraft.blizzard.com/en-gb/news/24247523" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1243003, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MIDNIGHT_PRE_EXPANSION_EVENT_JANUARY_27_MARCH"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MIDNIGHT_PRE_EXPANSION_EVENT_JANUARY_27_MARCH"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DEFEAT_EVERY_SUMMONED_EVENT_BOSS_FOR_TWO"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DEFEAT_EVERY_SUMMONED_EVENT_BOSS_FOR_TWO"), historyReferences = { "https://news.blizzard.com/en-us/article/24257262/what-to-tackle-in-the-war-within-before-the-launch-of-midnight", "https://worldofwarcraft.blizzard.com/en-gb/news/24247523" }, historyKey = "achievement" },
    [2612] = { spell = 1243589, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_AUGUST_7_SEPTEMBER_16_2025"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_AUGUST_7_SEPTEMBER_16_2025"), historyReferences = { "https://wow.17173.com/content/08052025/215159779.shtml", "https://www.warcraftmounts.com/mounts/voidforgedoverseer.php" }, promotionEnded = true },
    [2620] = { state = "unknown", reviewReason = "shopOrTradingPostRotation", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.wowhead.com/item=246920/void-razed-elekk" }, spell = 1244260, reviewed = "2026-11-07" },
    [2632] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1980", "https://www.warcraftmounts.com/mount.php?mountid=2020" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1245604, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2025"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_ANNUAL_SUBSCRIPTION_PROMOTION_INTRODUCED_IN_2025"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_THE_ELIGIBLE_12_MONTH_SUBSCRIPTION_OR"), historyReferences = { "https://www.warcraftmounts.com/mount.php?mountid=1980", "https://www.warcraftmounts.com/mount.php?mountid=2020" }, historyKey = "promotion" },
    [2651] = { state = "unknown", reviewReason = "shopOrTradingPostRotation", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://www.warcraftmounts.com/mount.php?mountid=1985" }, spell = 1250288, reviewed = "2026-11-07" },
    [2653] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1250482, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2660] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1250879, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2661] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1250880, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2662] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1250881, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2663] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1250882, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2664] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1250884, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2665] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1250886, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2666] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251255, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2670] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251265, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2671] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251279, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2672] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251281, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2673] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251283, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2674] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251284, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2675] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251295, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2676] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251297, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2677] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251298, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2678] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251300, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2679] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251305, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2681] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251307, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2682] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251309, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2683] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251311, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2686] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251396, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2688] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251397, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2689] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251398, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2690] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251399, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2691] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1251400, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2705] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1253129, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2706] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1253130, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_WITH_BRONZE_FROM_LEGION_REMIX_VENDORS"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, historyKey = "purchase" },
    [2720] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255264, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2721] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255431, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2723] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255456, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2724] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255463, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2725] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255467, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2726] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255471, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2727] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255475, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2728] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255477, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2729] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255478, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2730] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255480, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2731] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), event = atlas.localizedField("CATALOG_EVENT_WOW_REMIX_LEGION"), englishEvent = atlas.localeText("enUS", "CATALOG_EVENT_WOW_REMIX_LEGION"), spell = 1255482, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_WOW_REMIX_LEGION_OCTOBER_2025_JANUARY_19"), conditions = atlas.localizedField("CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_CLASS_ACHIEVEMENT_REWARD_IN_LEGION_REMIX_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24242738", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/remix/legion.yml" } },
    [2793] = { state = "unknown", reviewReason = "futureViciousSaddleAvailability", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24293280" }, spell = 1261629, reviewed = "2026-11-07" },
    [2794] = { state = "unknown", reviewReason = "futureViciousSaddleAvailability", references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24293280" }, spell = 1261648, reviewed = "2026-11-07" },
    [2801] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/11-midnight/unavailable.yml" }, spell = 1262840, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MIDNIGHT_ARENA_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MIDNIGHT_ARENA_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WIN_50_RATED_3V3_ARENA_GAMES_AT"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24215413" }, historyKey = "pvp" },
    [2805] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24293280/", "https://worldofwarcraft.blizzard.com/en-us/news/24294369/" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), seasonalKeystone = true, spell = 1263635, reviewed = "2026-11-19", period = atlas.localizedField("CATALOG_PERIOD_MIDNIGHT_MYTHIC_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MIDNIGHT_MYTHIC_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DROP_FROM_THE_RESTLESS_HEART_ON_MYTHIC"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DROP_FROM_THE_RESTLESS_HEART_ON_MYTHIC"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24293280/", "https://worldofwarcraft.blizzard.com/en-us/news/24294369/" }, historyKey = "loot" },
    [2817] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-gb/news/24293280/", "https://worldofwarcraft.blizzard.com/en-us/news/24294369/" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), seasonalKeystone = true, spell = 1265784, reviewed = "2026-11-19", period = atlas.localizedField("CATALOG_PERIOD_MIDNIGHT_MYTHIC_SEASON_1"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MIDNIGHT_MYTHIC_SEASON_1"), conditions = atlas.localizedField("CATALOG_CONDITIONS_DROP_FROM_DEGENTRIUS_ON_MYTHIC_DIFFICULTY_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_DROP_FROM_DEGENTRIUS_ON_MYTHIC_DIFFICULTY_OR"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-gb/news/24293280/", "https://worldofwarcraft.blizzard.com/en-us/news/24294369/" }, historyKey = "loot" },
    [2821] = { state = "available", references = { "https://news.blizzard.com/en-us/article/24294369/midnight-season-2-is-now-live" }, spell = 1266211, reviewed = "2026-11-07" },
    [2832] = { spell = 1266982, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_APRIL_23_MAY_23_2026"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_APRIL_23_MAY_23_2026"), historyReferences = { "https://www.sina.cn/news/detail/5290808942005982.html", "https://warcraft.wiki.gg/wiki/Crimson_Tide_Treasure" }, promotionEnded = true },
    [2837] = { spell = 1267077, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_APRIL_23_MAY_23_2026"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_APRIL_23_MAY_23_2026"), historyReferences = { "https://www.sina.cn/news/detail/5290808942005982.html", "https://warcraft.wiki.gg/wiki/Crimson_Tide_Treasure" }, promotionEnded = true },
    [2838] = { spell = 1268809, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_FANTA_AND_XBOX_2026_PARTICIPANTS_SELECTED_THE"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_FANTA_AND_XBOX_2026_PARTICIPANTS_SELECTED_THE"), historyReferences = { "https://news.xbox.com/en-us/2026/03/31/xbox-fanta-collaboration-prizes-rewards/", "https://www.coca-cola.com/us/en/legal/wanta-fanta-come-get-it-sweepstakes", "https://www.coca-cola.com/nz/en/legal/terms-and-conditions-fanta-in-game" }, promotionEnded = true },
    [2843] = { spell = 1269181, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_APRIL_23_MAY_23_2026_2"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_APRIL_23_MAY_23_2026_2"), historyReferences = { "https://www.sina.cn/news/detail/5290808942005982.html", "https://warcraft.wiki.gg/wiki/Crimson_Tide_Treasure" }, promotionEnded = true },
    [2849] = { spell = 1269556, reviewed = "2026-12-04", promotionNote = atlas.localizedField("CATALOG_PROMOTIONNOTE_THE_JOURNAL_LISTS_A_PROMOTION_NO_PUBLIC"), englishPromotionNote = atlas.localeText("enUS", "CATALOG_PROMOTIONNOTE_THE_JOURNAL_LISTS_A_PROMOTION_NO_PUBLIC"), references = { "https://www.warcraftmounts.com/mounts/hypospeedx6000.php" } },
    [2850] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://blizzcon.com/en-us/viewership-guide/" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1270520, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_BLIZZCON_2026_TWITCH_SEPTEMBER_12_27_YOUTUBE"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_BLIZZCON_2026_TWITCH_SEPTEMBER_12_27_YOUTUBE"), conditions = atlas.localizedField("CATALOG_CONDITIONS_WATCH_ELIGIBLE_STREAMS_FOR_8_HOURS_OR"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_WATCH_ELIGIBLE_STREAMS_FOR_8_HOURS_OR"), historyReferences = { "https://blizzcon.com/en-us/viewership-guide/" }, historyKey = "promotion" },
    [2914] = { spell = 1271549, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_AUGUST_6_SEPTEMBER_11_2026"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_AUGUST_6_SEPTEMBER_11_2026"), historyReferences = { "https://wow.blizzard.cn/h5/20260806/21years/", "https://news.17173.com/content/09102026/192550970.shtml" }, promotionEnded = true },
    [2933] = { state = "unavailable", temporary = true, references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://worldofwarcraft.blizzard.com/en-us/news/24271369/", "https://www.wowhead.com/news/earn-this-arcane-infused-bee-mount-from-decor-duels-in-patch-12-0-5-381333" }, source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), spell = 1282471, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_DECOR_DUELS_PATCH_12_0_5_UNTIL"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_DECOR_DUELS_PATCH_12_0_5_UNTIL"), conditions = atlas.localizedField("CATALOG_CONDITIONS_PURCHASE_FROM_THE_VENDOR_WITH_COINS_EARNED"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_PURCHASE_FROM_THE_VENDOR_WITH_COINS_EARNED"), historyReferences = { "https://worldofwarcraft.blizzard.com/en-us/news/24271369/", "https://www.wowhead.com/news/earn-this-arcane-infused-bee-mount-from-decor-duels-in-patch-12-0-5-381333" }, historyKey = "purchase" },
    [2949] = { spell = 1284679, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_2026_THIS_MOUNT_WAS_A"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_2026_THIS_MOUNT_WAS_A"), historyReferences = { "https://news.17173.com/content/04252026/095736375.shtml", "https://www.sina.cn/news/detail/5310101247493954.html", "https://news.17173.com/content/10012026/192559709.shtml" }, promotionEnded = true },
    [2951] = { spell = 1285897, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_2026_THIS_MOUNT_WAS_A"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_2026_THIS_MOUNT_WAS_A"), historyReferences = { "https://news.17173.com/content/04252026/095736375.shtml", "https://www.sina.cn/news/detail/5310101247493954.html", "https://news.17173.com/content/10012026/192559709.shtml" }, promotionEnded = true },
    [2984] = { spell = 1293456, reviewed = "2026-12-23", promotionEnded = true, promotionEvent = "BlizzCon 2026", references = { "https://news.blizzard.com/en-us/article/24294065" } },
    [3044] = { spell = 1299156, reviewed = "2026-12-23", history = atlas.localizedField("CATALOG_HISTORY_MAINLAND_CHINA_MARCH_5_AUGUST_5_AND"), englishHistory = atlas.localeText("enUS", "CATALOG_HISTORY_MAINLAND_CHINA_MARCH_5_AUGUST_5_AND"), historyReferences = { "https://wow.blizzard.cn/news/20260313/40565_1290974.html", "https://wow.blizzard.cn/h5/20260813/winback/", "https://news.17173.com/content/11252026/232254978.shtml" }, promotionEnded = true },
    [3069] = { state = "unavailable", source = atlas.L("SOURCE_NO_LONGER_OBTAINABLE"), references = { "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/mounts/11-midnight/unavailable.yml" }, spell = 1301775, reviewed = "2026-11-07", period = atlas.localizedField("CATALOG_PERIOD_MIDNIGHT_MYTHIC_SEASON_1_2026"), englishPeriod = atlas.localeText("enUS", "CATALOG_PERIOD_MIDNIGHT_MYTHIC_SEASON_1_2026"), conditions = atlas.localizedField("CATALOG_CONDITIONS_FINISH_THE_SEASON_IN_THE_TOP_1"), englishConditions = atlas.localeText("enUS", "CATALOG_CONDITIONS_FINISH_THE_SEASON_IN_THE_TOP_1"), historyReferences = { "https://www.wowhead.com/news/umbral-ashes-1-mount-now-being-awarded-to-players-382905" } },
}
-- END Legacy source metadata

-- BEGIN acquisition route metadata
-- Reviewed alternatives supplement the journal without assigning rates to direct rewards.
-- Raid quantities are group loot, not the probability that one player receives a mount.
-- Historical event drops must not count as active acquisition routes.
atlas.rewardDropRoutes = {
    [125] = { method = "NPC", item = 23720, sourceKind = "Добыча", routes = { { boss = "Обитатель пещер Зашедшей Луны", englishBoss = "Lunarfall Cavedweller", place = "Зашедшая Луна", englishPlace = "Lunarfall", map = 582, npc = 85715, sourceKind = "Добыча", placeKind = "Гарнизон", faction = "Alliance" }, { boss = "Обитатель ледяных пещер", englishBoss = "Frostdeep Cavedweller", place = "Ледяные скалы", englishPlace = "Frostwall", map = 590, npc = 81171, sourceKind = "Добыча", placeKind = "Гарнизон", faction = "Horde" } }, condition = atlas.L("SOURCE_FISHING_SHACK"), references = { "https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-fishing-shack", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/WarlordsOfDraenor.lua" }, reviewed = "2026-11-07" },
    [312] = { method = "NPC", item = 46109, sourceKind = "Добыча", routes = { { boss = "Обитатель пещер Зашедшей Луны", englishBoss = "Lunarfall Cavedweller", place = "Зашедшая Луна", englishPlace = "Lunarfall", map = 582, npc = 85715, sourceKind = "Добыча", placeKind = "Гарнизон", faction = "Alliance" }, { boss = "Обитатель ледяных пещер", englishBoss = "Frostdeep Cavedweller", place = "Ледяные скалы", englishPlace = "Frostwall", map = 590, npc = 81171, sourceKind = "Добыча", placeKind = "Гарнизон", faction = "Horde" } }, condition = atlas.L("SOURCE_FISHING_SHACK"), references = { "https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-fishing-shack", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/issues/149" }, counterKey = "mount:312:garrison", reviewed = "2026-11-27" },
    [1808] = { method = "SPECIAL", item = 209947, boss = "Сундук семени Сна", englishBoss = "Dreamseed Cache", place = "Изумрудный Сон", englishPlace = "Emerald Dream", map = 2200, sourceKind = "Добыча", placeKind = "Открытый мир", condition = atlas.L("SOURCE_GIGANTIC_DREAMSEED"), references = { "https://worldofwarcraft.blizzard.com/en-us/news/24017020", "https://www.wowhead.com/object=406139/dreamseed-cache", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/Dragonflight.lua" }, reviewed = "2026-11-07" },
    [1810] = { method = "SPECIAL", item = 209950, boss = "Сундук семени Сна", englishBoss = "Dreamseed Cache", place = "Изумрудный Сон", englishPlace = "Emerald Dream", map = 2200, sourceKind = "Добыча", placeKind = "Открытый мир", condition = atlas.L("SOURCE_GIGANTIC_DREAMSEED"), references = { "https://worldofwarcraft.blizzard.com/en-us/news/24017020", "https://www.wowhead.com/object=406139/dreamseed-cache", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/Dragonflight.lua" }, reviewed = "2026-11-07" },
    [1816] = { method = "SPECIAL", item = 210058, boss = "Сундук семени Сна", englishBoss = "Dreamseed Cache", place = "Изумрудный Сон", englishPlace = "Emerald Dream", map = 2200, sourceKind = "Добыча", placeKind = "Открытый мир", condition = atlas.L("SOURCE_GIGANTIC_DREAMSEED"), references = { "https://worldofwarcraft.blizzard.com/en-us/news/24017020", "https://www.wowhead.com/object=406139/dreamseed-cache", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/Dragonflight.lua" }, reviewed = "2026-11-07" },
    [1817] = { method = "SPECIAL", item = 210057, boss = "Сундук семени Сна", englishBoss = "Dreamseed Cache", place = "Изумрудный Сон", englishPlace = "Emerald Dream", map = 2200, sourceKind = "Добыча", placeKind = "Открытый мир", condition = atlas.L("SOURCE_GIGANTIC_DREAMSEED"), references = { "https://worldofwarcraft.blizzard.com/en-us/news/24017020", "https://www.wowhead.com/object=406139/dreamseed-cache", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/Dragonflight.lua" }, reviewed = "2026-11-07" },
    [1833] = { method = "SPECIAL", item = 210769, boss = "Сундук семени Сна", englishBoss = "Dreamseed Cache", place = "Изумрудный Сон", englishPlace = "Emerald Dream", map = 2200, sourceKind = "Добыча", placeKind = "Открытый мир", condition = atlas.L("SOURCE_GIGANTIC_DREAMSEED"), references = { "https://worldofwarcraft.blizzard.com/en-us/news/24017020", "https://www.wowhead.com/object=406139/dreamseed-cache", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/Dragonflight.lua" }, reviewed = "2026-11-07" },
    [1835] = { method = "SPECIAL", item = 210775, boss = "Сундук семени Сна", englishBoss = "Dreamseed Cache", place = "Изумрудный Сон", englishPlace = "Emerald Dream", map = 2200, sourceKind = "Добыча", placeKind = "Открытый мир", condition = atlas.L("SOURCE_GIGANTIC_DREAMSEED"), references = { "https://worldofwarcraft.blizzard.com/en-us/news/24017020", "https://www.wowhead.com/object=406139/dreamseed-cache", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/Dragonflight.lua" }, reviewed = "2026-11-07" },
    [2293] = { method = "NPC", item = 229955, boss = "Стимулирующий реагент Мрачных Минеров", englishBoss = "Darkfuse Precipitant", place = "Нижняя Шахта", englishPlace = "Undermine", map = 2346, npc = 231310, sourceKind = "Рарка", placeKind = "Открытый мир", replacesJournalKind = "Квест", references = { "https://www.wowhead.com/npc=231310", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/TheWarWithin.lua" }, reviewed = "2026-11-07" },
    [2842] = { method = "ENCOUNTER", item = 263222, boss = "Нуллэй", englishBoss = "Nullaeus", place = "Пик мучений", englishPlace = "Torment's Rise", map = 2507, npc = 252101, sourceKind = "Босс", placeKind = "Вылазка", replacesJournalKind = "Достижение", sinceInterface = 120100, previousSource = "achievement", references = { "https://www.wowhead.com/item=263222/arcanovoid-construct", "https://github.com/kevinclement/SimpleArmory/blob/1ed7def50fe844cb440aa6dde2f6ec4b8f3ae5bd/static/data/mounts.json", "https://github.com/aSnejbjerg/Rarity-Collectors-edition/blob/7af9f7a6d199b6d20e621a51a6369be0dc857c8c/DB/Mounts/Midnight.lua" }, reviewed = "2026-11-07" },
}
atlas.raidLootRewards = {
    [2607] = { item = 246590, references = { "https://www.wowhead.com/guide/collections/midnight-mounts-locations-appearances", "https://www.wowhead.com/news/blizzard-allegedly-removing-mythic-lura-mount-from-boosted-characters-382449" }, quantity = 3, difficultyID = 16, scope = "raid", untilInterface = 130000, condition = atlas.L("SOURCE_MYTHIC_RAID_REWARD"), reviewed = "2026-11-07" },
    [3030] = { item = 275658, boss = "Ула'тек", englishBoss = "Ula'tek", place = "Отравленная бездна", englishPlace = "The Venomous Abyss", map = 2606, maps = { 2606, 2607, 2608, 2609, 2610 }, npc = 268956, sourceKind = "Босс", placeKind = "Рейд", sinceInterface = 120100, references = { "https://worldofwarcraft.blizzard.com/en-us/news/24294369/" }, quantity = 3, difficultyID = 16, scope = "raid", untilInterface = 130000, condition = atlas.L("SOURCE_MYTHIC_RAID_REWARD"), reviewed = "2026-11-07" },
}
atlas.historicalRewardRoutes = {
    [439] = { item = 76755, method = "NPC", npcs = { 205490 }, year = 2023, references = { "https://news.blizzard.com/en-us/article/23952373/world-of-warcraft-pays-homage-to-diablo-with-the-greedy-emissary-event", "https://warcraftmounts.com/mount.php?mountid=336" }, reviewed = "2026-11-07" },
}
atlas.vendorAlternatives = {
    [293] = { { spell = 62048, item = 186469, npc = 158061, map = 71, x = 0.626, y = 0.504, name = "Историк Ма'ди", englishName = "Historian Ma'di", place = "Пещеры Времени", englishPlace = "Caverns of Time", currency = 1166, currencyName = "Искаженный временем знак", englishCurrencyName = "Timewarped Badge", amount = 5000, holiday = 1808, references = { "https://news.blizzard.com/en-gb/article/24316098/join-the-world-of-warcraft-22nd-anniversary-celebration", "https://www.wowhead.com/guide/world-of-warcraft-anniversary-event-guide", "https://github.com/ATTWoWAddon/AllTheThings/blob/97074dc7e6ac/.contrib/.db/standard/21%20-%20Holidays/WoW%20Anniversary.lua" } } },
    [1798] = { { spell = 420097, item = 208572, npc = 158061, map = 71, x = 0.626, y = 0.504, name = "Историк Ма'ди", englishName = "Historian Ma'di", place = "Пещеры Времени", englishPlace = "Caverns of Time", currency = 1166, currencyName = "Искаженный временем знак", englishCurrencyName = "Timewarped Badge", amount = 5000, holiday = 1808, references = { "https://news.blizzard.com/en-gb/article/24316098/join-the-world-of-warcraft-22nd-anniversary-celebration", "https://www.wowhead.com/guide/world-of-warcraft-anniversary-event-guide", "https://github.com/ATTWoWAddon/AllTheThings/blob/97074dc7e6ac/.contrib/.db/standard/21%20-%20Holidays/WoW%20Anniversary.lua" } } },
}
-- Retail 12.1.7 Talebound store (Blizzard rewards article 24317867).
-- Currency 3361; accept these overrides only for the live Talebound journal source.
atlas.taleboundOffers = {
    [2187] = { spell = 448849, item = 223284, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 3000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [2481] = { spell = 1217340, item = 235554, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 3000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [2494] = { spell = 1218014, item = 235659, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 3000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [2521] = { spell = 1226531, item = 238900, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 2000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [2581] = { spell = 1235820, item = 243597, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 3000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [2927] = { spell = 1282274, item = 268362, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 2000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [3000] = { spell = 1296315, item = 275255, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 4000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [3134] = { spell = 1313280, item = 282271, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 2000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [3135] = { spell = 1313284, item = 282272, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 2000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
    [3136] = { spell = 1313363, item = 282278, name = "Отзвуки мифов", englishName = "Talebound", place = "Мертвословье", englishPlace = "Quillgrave", currency = 3361, amount = 2000, currencyName = "Мифическое серебро", englishCurrencyName = "Bound Silver", native = { "Отзвуки мифов", "Talebound" } },
}
-- END acquisition route metadata

-- BEGIN manual acquisition routes
-- The gift item's use teaches the other faction; it is distinct from the directly learned reward.
atlas.factionMountGifts = {
    -- https://www.wowhead.com/ru/item=207057
    [1776] = { spell = 414316, item = 207057, faction = "Alliance", basis = "teaching", quality = 4,
        icon = "Interface\\Icons\\ability_mount_whitedirewolf",
        name = "Дар белого боевого волка", englishName = "Gift of the White War Wolf" },
    -- https://www.wowhead.com/ru/item=207083
    [1777] = { spell = 414323, item = 207083, faction = "Horde", basis = "teaching", quality = 4,
        icon = "Interface\\Icons\\inv_misc_elitegryphon",
        name = "Дар прожорливого черного грифона", englishName = "Gift of the Ravenous Black Gryphon" },
}

-- The journal lists a Time Rift drop alongside the direct currency purchase.
for id, rift in pairs(atlas.timeRiftSources or {}) do
    local location = atlas.dropSourceInfo[id]
    atlas.rewardDropRoutes[id] = {
        method = "USE", item = atlas.mountRewardItems[id][1].item,
        boss = "Порталы времени", englishBoss = "Time Rifts", faction = rift.faction,
        map = location.map, place = location.place, englishPlace = location.englishPlace, sourceKind = "Добыча",
    }
end

-- These legacy encounters award one mount to the raid. They have no personal
-- drop denominator or attempt stage. The mode changes the item that drops.
for _, drake in ipairs({
    { mount = 253, spell = 59650, item = 43986, difficultyID = 3, size = 10 },
    { mount = 250, spell = 59571, item = 43954, difficultyID = 4, size = 25 },
}) do
    atlas.raidLootRewards[drake.mount] = {
        spell = drake.spell, item = drake.item, difficultyID = drake.difficultyID, scope = "raid", quantity = 1, groupRate = 1,
        boss = "Сартарион", englishBoss = "Sartharion", place = "Обсидиановое святилище", englishPlace = "The Obsidian Sanctum",
        map = 155, npc = 28860, sourceKind = "Босс", placeKind = "Рейд", size = drake.size,
        condition = (atlas.localizedField("CATALOG_SARTHARION")):format(drake.size),
        englishCondition = (atlas.localeText("enUS", "CATALOG_SARTHARION")):format(drake.size),
        references = {
            "https://worldofwarcraft.blizzard.com/en-us/news/23507736",
            "https://eu.forums.blizzard.com/en/wow/t/campaign-quests-after-level-70-and-leaving-chromie-time/626425",
            "https://us.forums.blizzard.com/en/wow/t/obsidian-sanctum-gives-wrong-mount-as-loot-and-doesnt-give-loot-to-anyone-else-in-the-party/446253",
        },
    }
end
-- END manual acquisition routes

-- https://www.wowhead.com/item=208216/reins-of-the-quantum-courser
-- https://www.wowhead.com/object=407496/challengers-cache
-- https://wago.tools/db2/MapChallengeMode?filter[ID]=464
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Quantum_Courser
-- https://wago.tools/db2/JournalEncounter?filter[ID]=2538
-- https://wago.tools/db2/JournalEncounterCreature?filter[ID]=5547
atlas.quantumCourser = {
    item = 208216, name = "Поводья квантового скакуна", englishName = "Reins of the Quantum Courser",
    icon = 2054278, quality = 4, unique = true,
    npc = 199000, npcName = "Хронолорд Дейос", englishNpcName = "Chrono-Lord Deios", displayID = 106056,
    place = "Рассвет Бесконечности", englishPlace = "Dawn of the Infinite",
    journalInstance = 1209, journalEncounter = 2538, map = 2194, x = .507889, y = .565089,
    method = "ENCOUNTER", key = "item:208216", encounters = { 2673 }, instanceID = 2579,
    keystoneChest = { objectID = 407496, challengeMapID = 464, key = "item:208216:keystone",
        place = "Подъём Дорнозму", englishPlace = "Murozond's Rise" },
    difficulties = { [23] = true }, rate = 50, rateEstimated = true,
    mounts = {
        [69] = 17481, [185] = 41252, [213] = 46628, [264] = 59996,
        [395] = 88742, [397] = 88746, [410] = 96491, [411] = 96499,
        [781] = 201098, [875] = 229499, [995] = 254813, [1040] = 266058,
        [1053] = 273541, [1252] = 299158, [1406] = 336036, [1481] = 353263,
    },
}
atlas.sourceNpcDisplayIDs[atlas.quantumCourser.npc] = atlas.quantumCourser.displayID
atlas.sourceUiMaps[2194] = { "Перекресток судьбы", "Crossroads of Fate", 2198, 4 }
atlas.sourceUiMaps[2198] = { atlas.quantumCourser.place, atlas.quantumCourser.englishPlace, 2025, 4 }

-- The cracked egg awards one of three Primal Raptors. Estimate each colour at one in three per opening.
local crackedPrimalEgg = {
    item = atlas.heldItemNotes[94295].ready.item, contentsRate = 3, mountIDs = { 538, 539, 540 },
    text = atlas.localizedField("CATALOG_TEXT_DINOSAURS_ON_THE_ISLAND_DROP_THE_PRIMAL"), englishText = atlas.localeText("enUS", "CATALOG_TEXT_DINOSAURS_ON_THE_ISLAND_DROP_THE_PRIMAL"),
}
atlas.mountRewardContainerRewards = {}
for _, mountID in ipairs(crackedPrimalEgg.mountIDs) do
    atlas.mountRewardContainerRewards[mountID] = crackedPrimalEgg
end

-- Harandar collection route; item availability is unlocked for the warband by quest90474.
-- Creature loot includes Harandar's child maps (delves and the Blinding Vale).
-- The sources do not establish one constant drop rate for all those creatures.
atlas.attemptStages[2749] = {
    item = { key = "item:255826", item = 255826, name = "Загадочные осколки небес", englishName = "Mysterious Skyshards",
        method = "ZONE", zones = { 2413 }, includeChildMaps = true, requiresAccountQuest = 90474,
        required = 500, inventoryGoal = true },
    reward = { key = "mount:2749", item = 256424, method = "SPECIAL", rate = 1,
        name = "Эхо Альн'ашарана", englishName = "Echo of Aln'sharan" },
}
atlas.lootItems[2749] = { item = 255826, basis = "ingredient", required = 500,
    name = "Загадочные осколки небес", englishName = "Mysterious Skyshards" }

-- Winter Veil 2026. A roll is the opening of the blue Stolen Present.
-- https://www.wowhead.com/item=287092/winterrrgls-pine-powered-candy-cane-contraption#comments
-- https://www.wowhead.com/item=116762/stolen-present
atlas.lootItems[3172] = { item = 116762, basis = "open", name = "Украденный подарок", englishName = "Stolen Present" }
do
    local reward, gift = atlas.mountRewardItems[3172][1], atlas.lootItems[3172]
    local event = atlas.mountCalendarSources[3172]
    atlas.eventReminderSources[3172] = { spell = event.spell, item = reward.item, holidays = { event.holiday },
        name = reward.name, englishName = reward.englishName }
    -- Provisional PawAtlas estimate per gift opening. No measured container rate yet.
    atlas.attemptStages[3172] = {
        reward = { key = "mount:3172", method = "USE", items = { gift.item }, item = reward.item, rate = 100, rateEstimated = true,
            name = reward.name, englishName = reward.englishName, searchNames = { gift.name, gift.englishName } },
    }
end

-- Permanent outdoor spawn in Kun-Lai Summit, NPC 60491.
-- https://www.wowhead.com/npc=60491/sha-of-anger
atlas.navigationPoints[473] = {
    { map = 379, x = .5381, y = .6515, npc = 60491, boss = "Ша Злости", englishBoss = "Sha of Anger",
        place = "Вершина Кунь-Лай", englishPlace = "Kun-Lai Summit" },
}

-- https://www.wowhead.com/npc=193209/zenet-avis
-- https://www.warcraftmounts.com/mount.php?mountid=1464
atlas.navigationPoints[1672] = {
    { map = 2023, x = .315, y = .640, npc = 193209, boss = "Зенет Авис", englishBoss = "Zenet Avis",
        place = "Равнины Он'ары", englishPlace = "Ohn'ahran Plains" },
}

-- Initial encounter in the Vision of Stormwind and final assembly in Dornogal.
-- https://warcraft-secrets.com/guides/voidfire-deathcycle
-- https://www.wowhead.com/npc=242602/voidfire-deathcycle
-- https://www.wowhead.com/npc=242545/voidfire-deathcycle-frame
atlas.navigationPoints[1948] = {
    { map = 2404, x = .624, y = .304, npc = 242602, boss = "Смертоцикл огня Бездны", englishBoss = "Voidfire Deathcycle",
        place = "Видение Штормграда (возвращение)", englishPlace = "Vision of Stormwind (Revisited)" },
    { map = 2339, x = .336, y = .680, npc = 242545, boss = "Каркас смертоцикла огня Бездны", englishBoss = "Voidfire Deathcycle Frame",
        place = "Дорногал", englishPlace = "Dornogal" },
}

-- Midnight treasure destinations shared by the card and the walkthrough.
-- https://github.com/zarillion/handynotes-plugins/tree/master/plugins/12_Midnight/zones
-- https://github.com/kemayo/wow-handynotes-midnight/tree/master/zones
atlas.navigationPoints[2713] = {
    { map = 2413, x = .4064, y = .2802, boss = "Необычный котел", englishBoss = "Peculiar Cauldron",
        place = "Харандар", englishPlace = "Harandar" },
}
atlas.navigationPoints[2747] = {
    { map = 2413, x = .4665, y = .6778, boss = "Спороцветный сундук", englishBoss = "Sporespawned Cache",
        place = "Харандар", englishPlace = "Harandar" },
}
atlas.navigationPoints[2778] = {
    { map = 2437, x = .4683, y = .8186, boss = "Сундук почетного воина", englishBoss = "Honored Warrior's Cache",
        place = "Зул'Аман", englishPlace = "Zul'Aman" },
}
atlas.navigationPoints[2786] = {
    { map = 2437, x = .4472, y = .4409, boss = "Брошенный ритуальный череп", englishBoss = "Abandoned Ritual Skull",
        place = "Зул'Аман", englishPlace = "Zul'Aman" },
}
-- The surface waypoint leads to the cave entrance, not the clutch behind the maze.
-- https://www.method.gg/guides/mounts/insatiable-shredclaw-mount-guide
atlas.navigationPoints[2790] = {
    { map = 2405, x = .4896, y = .7833, boss = "Вход в логово Предаксаса", englishBoss = "Den of Predaxas entrance",
        place = "Буря Бездны", englishPlace = "Voidstorm" },
}
-- https://www.wowhead.com/guide/midnight/ritual-sites-challenges-locations-rewards
atlas.navigationPoints[2964] = {
    { map = 2395, x = .349, y = .654, boss = "Вход на Высоту Пронзающего Гребня", englishBoss = "Daggerspine Point entrance",
        place = "Леса Вечной Песни", englishPlace = "Eversong Woods" },
}

-- Questgiver and offering point are different positions; neither is the flying dragon.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/02%20-%20Outdoor%20Zones/16%20Quel%27Thalas/Harandar/Quests.lua#L656-L702
-- https://www.wowhead.com/item=255826/mysterious-skyshards
atlas.navigationPoints[2749] = {
    { map = 2413, x = .678, y = .275, npc = 242358, npcName = "Кури", englishNpcName = "Kuri", quest = 90467, boss = "Кури", englishBoss = "Kuri", place = "Харандар", englishPlace = "Harandar",
        condition = atlas.localizedField("CATALOG_CONDITION_START_OF_THE_QUESTLINE_TALES_OF_THE"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_START_OF_THE_QUESTLINE_TALES_OF_THE") },
    { map = 2413, x = .6615, y = .2547, npc = 242358, npcName = "Кури", englishNpcName = "Kuri", item = 255826, boss = "Кури", englishBoss = "Kuri", place = "Харандар", englishPlace = "Harandar",
        condition = atlas.localizedField("CATALOG_CONDITION_OFFERING_500_MYSTERIOUS_SKYSHARDS"), englishCondition = atlas.localeText("enUS", "CATALOG_CONDITION_OFFERING_500_MYSTERIOUS_SKYSHARDS") },
}

-- Devourer Attacks on K'aresh. These points describe the four pod sources.
do
    local source = "https://github.com/kemayo/wow-handynotes-warwithin/blob/a71c395a639864298b9d921f96cef1e6e36196fb/zones/Karesh.lua"
    atlas.navigationPoints[2602] = {
        { map = 2371, x = .7179, y = .2823, npc = 231229, source = source },
        { map = 2371, x = .5055, y = .5406, npc = 234970, source = source },
        { map = 2371, x = .4938, y = .6418, npc = 235087, source = source },
        { map = 2472, x = .2755, y = .7044, npc = 235104, source = source },
    }
    for _, point in ipairs(atlas.navigationPoints[2602]) do
        local boss, place = atlas.referenceNames.npc[point.npc], atlas.sourceUiMaps[point.map]
        point.boss, point.englishBoss = boss[1], boss[2]
        point.place, point.englishPlace = place[1], place[2]
    end
end

-- BEGIN vendor token metadata
-- Exact reviewed vendor/item/spell links; seasonal requirements belong to the token.
-- Current price uses item279396 only; expired Season 1 item275436 is not interchangeable.
atlas.vendorTokenRules = {
    ["timelostS2"] = { item = 279396, amount = 1, npc = 197711, map = 2393, x = 0.421, y = 0.588, name = "Затерянное во времени седло", englishName = "Timelost Saddle", vendor = "Линдорми", englishVendor = "Lindormi", place = "Луносвет · Потоки времени", englishPlace = "Silvermoon City · The Timeways", achievement = 63690, achievementName = "Эпохальный герой ключей Midnight: 2-й сезон", englishAchievementName = "Midnight Keystone Myth: Season 2", quest = 98483, condition = atlas.L("SOURCE_MIDNIGHT_RATING"), expiry = atlas.L("SOURCE_MIDNIGHT_SADDLE"), sinceInterface = 120105, untilInterface = 120200, reviewed = "2026-11-08", references = { "https://www.wowhead.com/item=279396/timelost-saddle", "https://www.wowhead.com/achievement=63690", "https://news.blizzard.com/en-us/article/24307306", "https://eu.forums.blizzard.com/en/wow/t/two-new-achievements-coming-to-mythic/615988" } },
}
atlas.vendorTokenOffers = {
    [1326] = { spell = 316637, item = 174836, rule = "timelostS2", name = "Пробужденный червь сомнения", englishName = "Awakened Mindborer", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Battle for Azeroth 4-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rBattle for Azeroth Keystone Master: Season Four|n|cFFFFD200Category: |rDungeons", previousAchievement = 14145 },
    [1405] = { spell = 334482, item = 192557, rule = "timelostS2", name = "Восстановленный вестник смерти", englishName = "Restoration Deathwalker", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Shadowlands 4-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rShadowlands Keystone Master: Season Four|n|cFFFFD200Category: |rDungeons", previousAchievement = 15690 },
    [1419] = { spell = 340068, item = 182717, rule = "timelostS2", name = "Запятнанный грехом вестник смерти", englishName = "Sintouched Deathwalker", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Shadowlands 1-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rShadowlands Keystone Master: Season One|n|cFFFFD200Category: |rDungeons", previousAchievement = 14532 },
    [1520] = { spell = 358319, item = 187525, rule = "timelostS2", name = "Искаженный вестник смерти", englishName = "Soultwisted Deathwalker", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Shadowlands 2-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rShadowlands Keystone Master: Season Two|n|cFFFFD200Category: |rDungeons", previousAchievement = 15078 },
    [1544] = { spell = 359407, item = 187682, rule = "timelostS2", name = "Искаженный вестник смерти Пустошей", englishName = "Wastewarped Deathwalker", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Shadowlands 3-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rShadowlands Keystone Master: Season Three|n|cFFFFD200Category: |rDungeons", previousAchievement = 15499 },
    [1681] = { spell = 387231, item = 199412, rule = "timelostS2", name = "Штормовой бронедон", englishName = "Hailstorm Armoredon", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Dragonflight 1-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rDragonflight Keystone Master: Season One|n|cFFFFD200Category: |rDungeons", previousAchievement = 16649 },
    [1725] = { spell = 406637, item = 204798, rule = "timelostS2", name = "Инфернальный бронедон", englishName = "Inferno Armoredon", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Dragonflight 2-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rDragonflight Keystone Master: Season Two|n|cFFFFD200Category: |rDungeons", previousAchievement = 17844 },
    [1801] = { spell = 422486, item = 209060, rule = "timelostS2", name = "Изумрудный бронедон", englishName = "Verdant Armoredon", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Dragonflight 3-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rDragonflight Keystone Master: Season Three|n|cFFFFD200Category: |rDungeons", previousAchievement = 19011 },
    [2055] = { spell = 434462, item = 213438, rule = "timelostS2", name = "Бесконечный бронедон", englishName = "Infinite Armoredon", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Dragonflight 4-го сезона\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rDragonflight Keystone Master: Season Four|n|cFFFFD200Category: |rDungeons", previousAchievement = 19782 },
    [2244] = { spell = 458335, item = 226357, rule = "timelostS2", name = "Алмазный мехакостюм", englishName = "Diamond Mechsuit", journalSource = "|cFFFFD200Достижение:|r\"Мастер ключей The War Within: 1-й сезон\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rThe War Within Keystone Master: Season One|n|cFFFFD200Category: |rDungeons", previousAchievement = 20525 },
    [2480] = { spell = 1217235, item = 235549, rule = "timelostS2", name = "Багровый танкокрошшер", englishName = "Crimson Shreddertank", journalSource = "|cFFFFD200Достижение:|r\"Мастер ключей The War Within: 2-й сезон\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rThe War Within Keystone Master: Season Two|n|cFFFFD200Category: |rDungeons", previousAchievement = 41533 },
    [2508] = { spell = 1221694, item = 237141, rule = "timelostS2", name = "Предприимчивый танкокрошшер", englishName = "Enterprising Shreddertank", journalSource = "|cFFFFD200Достижение:|r\"Легенда ключей The War Within: 2-й сезон\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rThe War Within Keystone Legend: Season Two|n|cFFFFD200Category: |rDungeons", previousAchievement = 40951 },
    [2631] = { spell = 1245517, item = 247822, rule = "timelostS2", name = "Багровый летун Бездны", englishName = "Scarlet Void Flyer", journalSource = "|cFFFFD200Достижение: |r\"Легенда ключей The War Within: 3-й сезон\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rThe War Within Keystone Legend: Season Three|n|cFFFFD200Category: |rDungeons", previousAchievement = 42172 },
    [2633] = { spell = 1246781, item = 248248, rule = "timelostS2", name = "Лазурный летун Бездны", englishName = "Azure Void Flyer", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей The War Within: 3-й сезон\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rThe War Within Keystone Master: Season Three|n|cFFFFD200Category: |rDungeons", previousAchievement = 41973 },
    [2733] = { spell = 1257058, item = 262620, rule = "timelostS2", name = "Разрушительный падальщик", englishName = "Calamitous Carrion", journalSource = "|cFFFFD200Достижение: |r\"Мастер ключей Midnight: 1-й сезон\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rMidnight Keystone Master: Season One|n|cFFFFD200Category: |rDungeons", previousAchievement = 61256 },
    [2734] = { spell = 1257081, item = 262621, rule = "timelostS2", name = "Восстанавливающийся падальщик", englishName = "Convalescent Carrion", journalSource = "|cFFFFD200Достижение: |r\"Легенда ключей Midnight: 1-й сезон\"|n|cFFFFD200Категория: |rподземелья", englishJournalSource = "|cFFFFD200Achievement: |rMidnight Keystone Legend: Season One|n|cFFFFD200Category: |rDungeons", previousAchievement = 61258 },
    [3005] = { spell = 1296731, item = 275440, rule = "timelostS2", name = "Лазурный вестник смерти", englishName = "Cerulean Deathwalker", journalSource = "|cFFFFD200Торговец:|r Линдорми|n", englishJournalSource = "|cFFFFD200Vendor:|r Lindormi|n" },
    [3006] = { spell = 1296734, item = 275442, rule = "timelostS2", name = "Аметистовый мехакостюм", englishName = "Amethyst Mechsuit", journalSource = "|cFFFFD200Торговец:|r Линдорми|n", englishJournalSource = "|cFFFFD200Vendor:|r Lindormi|n" },
    [3007] = { spell = 1296756, item = 275444, rule = "timelostS2", name = "Танкокрошшер \"Голубая фишка", englishName = "Blue-Chip Shreddertank", journalSource = "|cFFFFD200Торговец:|r Линдорми|n", englishJournalSource = "|cFFFFD200Vendor:|r Lindormi|n" },
    [3008] = { spell = 1296758, item = 275445, rule = "timelostS2", name = "Танкокрошшер \"Зеленый куш", englishName = "Profit-Green Shreddertank", journalSource = "|cFFFFD200Торговец:|r Линдорми|n", englishJournalSource = "|cFFFFD200Vendor:|r Lindormi|n" },
    [3009] = { spell = 1296760, item = 275447, rule = "timelostS2", name = "Спекулятивный танкокрошшер", englishName = "Speculative Shreddertank", journalSource = "|cFFFFD200Торговец:|r Линдорми|n", englishJournalSource = "|cFFFFD200Vendor:|r Lindormi|n" },
    [3010] = { spell = 1296759, item = 275446, rule = "timelostS2", name = "Высокодоходный танкокрошшер", englishName = "High-Yield Shreddertank", journalSource = "|cFFFFD200Торговец:|r Линдорми|n", englishJournalSource = "|cFFFFD200Vendor:|r Lindormi|n" },
}
-- END vendor token metadata
