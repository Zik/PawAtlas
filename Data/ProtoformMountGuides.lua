local _, atlas = ...

local function pt(x, y, name, englishName, npc, map, place, englishPlace)
    return {
        map = map or atlas.protoformForgeMapID, place = place or "Зерет Мортис", englishPlace = englishPlace or "Zereth Mortis",
        x = x, y = y, boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
end

-- https://www.wowhead.com/quest=64829 and https://www.wowhead.com/quest=65427
local commonPoints = {
    pt(.338, .495, "Шифровальная консоль", "Cypher Console"),
    pt(.614, .515, "Старейшина Амир", "Elder Amir", 180630),
    pt(.684, .302, "Вход в кузницу транспорта", "Mount forge entrance"),
    pt(.702, .286, "Кузница транспорта", "Mount synthesis forge"),
}
local unlock = {
    title = "С чего начать", englishTitle = "Getting started",
    text = "Если кузница транспорта уже открыта, переходи к схеме. Чтобы открыть её впервые, заверши третью главу кампании {zone:1970:Зерет Мортиса}. На шифровальной консоли {point:1} изучи «Понимание сопранийского». {npc:2} даст задание {quest:64829:В поисках Тали}. Пройди его цепочку. Затем выполни {quest:65426:Утраченный компонент} и {quest:65427:Новый архитектор}. Если продолжения ещё нет, вернись после ежедневного сброса.",
    englishText = "If you already have the mount forge, skip to the schematic. To unlock it, finish chapter three of the {zone:1970:Zereth Mortis} campaign and research Sopranian Understanding at the Cypher Console {point:1}. Accept {quest:64829:Finding Tahli} from {npc:2:Elder Amir} and finish the quest line. Follow up with {quest:65426:The Lost Component} and {quest:65427:A New Architect}. If the follow-up is unavailable, return after the daily reset.",
}

local function materials(slots, route, english)
    local function line(slot, instructions)
        local count, item = slot[1], slot[2]
        local label = atlas.protoformReagentNames[item]
        return ("%d × {item:%d:%s} — %s"):format(count, item, english and label.englishName or label.name, instructions)
    end
    return table.concat({
        line(slots[1], english and "loot creatures throughout {zone:1970:Zereth Mortis}." or "добыча с существ по всему {zone:1970:Зерет Мортису}."),
        line(slots[3], english and route.englishLattice or route.lattice),
        line(slots[2], english and route.englishRare or route.rare),
    }, "\n")
end

local function register(id, spell, route)
    local reward = atlas.mountRewardItems[id][1]
    local slots = atlas.protoformMountRecipes[reward.item].slots
    local points = { unpack(commonPoints) }
    for _, point in ipairs(route.points) do points[#points + 1] = point end
    atlas.mountGuides[id] = {
        spell = spell, points = points,
        sections = {
            unlock,
            { title = "Где взять схему", englishTitle = "Find the schematic",
                text = route.schematicItem .. "\n" .. route.schematic,
                englishText = route.englishSchematicItem .. "\n" .. route.englishSchematic },
            { title = "Что собрать", englishTitle = "Gather the materials",
                text = materials(slots, route, false), englishText = materials(slots, route, true) },
            { title = "Собрать маунта", englishTitle = "Synthesize the mount",
                text = ("Войди в хранилище {point:3}. У кузницы транспорта {point:4} сдай %s, чтобы изучить рецепт. Выбери его в меню кузницы, создай {item:%d:%s} и используй предмет из сумки."):format(route.questLink, reward.item, reward.name),
                englishText = ("Enter the Protoform Repository {point:3}. At the mount forge inside {point:4}, turn in %s to learn the recipe. Select it in the forge menu, synthesize {item:%d:%s}, then use the item in your bags."):format(route.englishQuestLink, reward.item, reward.englishName) },
        },
    }
end

-- https://www.wowhead.com/item=189458 · https://www.wowhead.com/item=189180 · https://www.wowhead.com/item=189150
register(1430, 342668, {
    schematicItem = "{item:189458:Схема: крылатый охотник пустыни}", englishSchematicItem = "{item:189458:Schematic: Desertwing Hunter}",
    questLink = "{quest:65381:Воссоздание схемы «Крылатый охотник пустыни»}", englishQuestLink = "{quest:65381:Schematic Reassimilation: Desertwing Hunter}",
    points = {
        pt(.620, .435, "Схема на колонне", "Schematic on the pillar"),
        pt(.609, .430, "Вороватая раптора", "Thieving Raptora", 185266),
        pt(.752, .495, "Улучшенный авиан", "Enhanced Avian", 182096),
    },
    schematic = "Подлети к вершине высокой колонны {point:5} и забери схему. Если рецепт уже виден в кузнице, переходи к материалам.",
    englishSchematic = "Fly to the top of the tall pillar in the Plain of Actualization {point:5} and pick up the schematic. If the recipe is already listed in your forge, go straight to the materials.",
    lattice = "добыча с раптор. Подойдёт {npc:6}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot raptoras such as the {npc:6:Thieving Raptora}, or buy the lattice at the Auction House.",
    rare = "источник на острове Гробницы Предвечных — {npc:7}.",
    englishRare = "loot enemies named {npc:7} on the island of the Sepulcher of the First Ones.",
})

-- https://www.wowhead.com/achievement=15402
-- https://www.wowhead.com/item=189455 (Servitor Interface 181135 replaces the schematic)
-- https://www.wowhead.com/item=189176 and https://www.wowhead.com/item=187635
register(1431, 342671, {
    schematicItem = "{item:189455:Схема: светлый королевский сервид}", englishSchematicItem = "{item:189455:Schematic: Pale Regal Cervid}",
    questLink = "{quest:65375:Воссоздание схемы «Светлый королевский сервид»}", englishQuestLink = "{quest:65375:Schematic Reassimilation: Pale Regal Cervid}",
    points = {
        pt(.702, .286, "Интерфейс сервитора", "Servitor Interface", 181135),
        pt(.466, .110, "Подчиненный разрушитель миров", "Dominated Worldbreaker", 183249),
        pt(.500, .680, "Читали Старейший", "Chitali the Eldest", 183596),
    },
    schematic = "Заверши все исследования на шифровальной консоли {point:1}, чтобы получить |cffffff00|Hachievement:15402|h[Шифры Предвечных]|h|r. Проверь почту персонажа, завершившего исследование. Если письма со схемой нет, в кузнице транспорта её бесплатно выдаст {npc:5}.",
    englishSchematic = "Complete every research at the Cypher Console {point:1} to earn |cffffff00|Hachievement:15402|h[Cyphers of the First Ones]|h|r. Check the mailbox on the character who finished the research. If the schematic is missing, pick it up for free from the {npc:5:Servitor Interface} at the mount forge.",
    rare = "добыча с подчинённых автомов на северо-западном острове. Одна из целей — {npc:6}.",
    englishRare = "loot dominated automa on Antecedent Isle, including enemies named {npc:6}.",
    lattice = "добыча с сервидов вдоль южной части кольцевой дороги. Одна из целей — {npc:7}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot cervids along the southern stretch of the ring road, including {npc:7:Chitali the Eldest}, or buy it at the Auction House.",
})

-- https://www.wowhead.com/item=189472 and https://www.wowhead.com/quest=65395
-- https://www.wowhead.com/guide/protoform-synthesis-crafting-system-mounts-pets-zereth-mortis (climb)
-- https://www.wowhead.com/item=189180 and https://www.wowhead.com/item=189154
register(1433, 342678, {
    schematicItem = "{item:189472:Схема: Веспоид-стрекотун}", englishSchematicItem = "{item:189472:Schematic: Vespoid Flutterer}",
    questLink = "{quest:65395:Воссоздание схемы «Веспоид-стрекотун»}", englishQuestLink = "{quest:65395:Schematic Reassimilation: Vespoid Flutterer}",
    points = {
        pt(.503, .271, "Схема на верхней площадке", "Schematic on the upper platform"),
        pt(.504, .285, "Начало подъёма", "Start of the climb"),
        pt(.502, .290, "Сломанная колонна", "Broken pillar"),
        pt(.500, .284, "Парящая сфера", "Floating orb"),
        pt(.503, .272, "Верхняя площадка", "Upper platform"),
        pt(.772, .466, "Улучшенный авиан", "Enhanced Avian", 182096),
        pt(.526, .262, "Веспоид-рабочий", "Vespoid Worker", 178158),
    },
    schematic = "Подлети к верхней площадке {point:5} на Пиках Отголосков. Она на высоте первого локуса. Без полёта можно подняться «Вратами теней»: начни {point:6}, переместись на сломанную колонну {point:7}, затем на парящую сферу {point:8} и на площадку {point:9}. Схема лежит рядом.",
    englishSchematic = "Fly to the upper platform {point:5} in the Resonant Peaks. It is level with the Primus Locus. Without flying, use Door of Shadows to climb from {point:6} to the broken pillar {point:7}, then the floating orb {point:8} and the platform {point:9}. Pick up the schematic nearby.",
    rare = "источник на острове Гробницы Предвечных — {npc:10}.",
    englishRare = "loot enemies named {npc:10} on the island of the Sepulcher of the First Ones.",
    lattice = "добыча с веспоидов у ульев на Пиках Отголосков. Подойдёт {npc:11}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot vespoids around the Resonant Peaks hives, including the {npc:11}, or buy it at the Auction House.",
})

-- https://www.wowhead.com/object=375905 and https://www.wowhead.com/quest=65384
-- ATT Instances: map 2047, 45.4, 32.6; ATT Zones and Wowhead item 189172: outdoor echo spawns
-- https://www.wowhead.com/item=189145 and https://www.wowhead.com/npc=185487
register(1448, 346719, {
    schematicItem = "{item:189461:Схема: серенада}", englishSchematicItem = "{item:189461:Schematic: Serenade}",
    questLink = "{quest:65384:Воссоздание схемы «Серенада»}", englishQuestLink = "{quest:65384:Schematic Reassimilation: Serenade}",
    points = {
        pt(.809, .534, "Вход в Гробницу Предвечных", "Sepulcher of the First Ones entrance"),
        pt(.454, .326, "Схема на цепи", "Schematic on the chain", nil, 2047, "Гробница Предвечных", "Sepulcher of the First Ones"),
        pt(.776, .590, "Пещера у водопада", "Waterfall cave"),
        pt(.774, .454, "Вершина водопада", "Top of the waterfall"),
        pt(.586, .899, "Водопад под дальней сферой", "Waterfall beneath the distant orb"),
        pt(.556, .690, "Переросший хелицид", "Overgrown Helicid", 185487),
    },
    schematic = "Войди в Гробницу Предвечных {point:5}. В первом зале спустись в воду под северо-восточной шестиугольной платформой. Схема висит вертикально на звене цепи {point:6}. Забрать её можно до боя с Бдительным Стражем или после победы над ним.",
    englishSchematic = "Enter the Sepulcher of the First Ones {point:5}. In the first room, drop into the water beneath the northeastern hexagonal platform. The schematic hangs vertically on a chain link {point:6}. You can collect it before fighting the Vigilant Guardian or after defeating it.",
    rare = "подбери кристалл у водопадов снаружи рейда. Проверь пещеру {point:7}, вершину водопада {point:8} и водопад под дальней сферой {point:9}. Рядом с кристаллом слышна музыка.",
    englishRare = "pick up a crystal by the waterfalls outside the raid. Check the cave {point:7}, the top of the waterfall {point:8} and the falls beneath the distant orb {point:9}. Listen for music near the spawn.",
    lattice = "добыча с хелицидов. Одна из целей у сферы — {npc:10}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot helicids, including the {npc:10:Overgrown Helicid} near the orb, or buy it at the Auction House.",
})

-- https://www.wowhead.com/object=375907 and https://www.wowhead.com/item=189476
-- ATT Instances: map 2061, 63.2, 51.9; https://www.wowhead.com/item=189172; https://www.wowhead.com/item=189156
register(1523, 359230, {
    schematicItem = "{item:189476:Схема: нюхач кристаллов}", englishSchematicItem = "{item:189476:Schematic: Curious Crystalsniffer}",
    questLink = "{quest:65399:Воссоздание схемы «Любопытный нюхач кристаллов»}", englishQuestLink = "{quest:65399:Schematic Reassimilation: Curious Crystalsniffer}",
    points = {
        pt(.809, .534, "Вход в Гробницу Предвечных", "Sepulcher of the First Ones entrance"),
        pt(.6318, .5192, "Схема во втором зале", "Schematic in the second room", nil, 2061, "Гробница Предвечных", "Sepulcher of the First Ones"),
        pt(.776, .590, "Пещера у водопада", "Waterfall cave"),
        pt(.774, .454, "Вершина водопада", "Top of the waterfall"),
        pt(.586, .899, "Водопад под дальней сферой", "Waterfall beneath the distant orb"),
        pt(.402, .712, "Вомбата-матриарх", "Vombata Matron", 178935),
    },
    schematic = "Войди в Гробницу Предвечных {point:5}. На обычной сложности или выше порядок такой: {npcID:180773:Бдительный Страж}, затем {npcID:183937:Сколекс} и {npcID:183501:Изобретатель Зи'мокс}. Следующий босс — {npcID:184915:Галондрий}. После победы над Галондрием сразу вернись в зал второй фазы, пока рейд не сбросился. Схема лежит на северной стороне зала, рядом с наполовину погружённой в грунт сферой {point:6}. После сброса проходы между залами закроются.",
    englishSchematic = "Enter the Sepulcher of the First Ones {point:5}. On Normal or higher, defeat the {npcID:180773:Vigilant Guardian}, {npcID:183937:Skolex} and {npcID:183501:Artificer Xy'mox} to open the route to {npcID:184915:Halondrus}. After defeating Halondrus, head straight back to the second-phase room before the raid resets. The schematic is on the north side by a half-buried sphere {point:6}. The passages between rooms close again after a reset.",
    rare = "подбери кристалл у водопадов снаружи рейда. Проверь пещеру {point:7}, вершину водопада {point:8} и водопад под дальней сферой {point:9}. Рядом с кристаллом слышна музыка.",
    englishRare = "pick up a crystal by the waterfalls outside the raid. Check the cave {point:7}, the top of the waterfall {point:8} and the falls beneath the distant orb {point:9}. Listen for music near the spawn.",
    lattice = "добыча с вомбат к юго-востоку от Укрытия. Одна из целей — {npc:10}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot vombata southeast of Haven, including the {npc:10}, or buy it at the Auction House.",
})

-- https://www.wowhead.com/object=375388 and https://www.wowhead.com/quest=65400
-- ATT Instances: Xy'pro 185032 and High Value Cache 375893 at map 2061, 22.0, 38.0.
-- https://www.wowhead.com/item=189175 and https://www.wowhead.com/item=187781
register(1524, 359231, {
    schematicItem = "{item:189477:Схема: потемневшая вомбата}", englishSchematicItem = "{item:189477:Schematic: Darkened Vombata}",
    questLink = "{quest:65400:Воссоздание схемы «Потемневшая вомбата»}", englishQuestLink = "{quest:65400:Schematic Reassimilation: Darkened Vombata}",
    points = {
        pt(.642, .356, "Схема в верхней клетке", "Schematic in the upper cage"),
        pt(.809, .534, "Вход в Гробницу Предвечных", "Sepulcher of the First Ones entrance"),
        pt(.220, .380, "Надсмотрщик Зи'про", "Taskmaster Xy'pro", 185032, 2061, "Гробница Предвечных", "Sepulcher of the First Ones"),
        pt(.372, .447, "Олеа Ману", "Olea Manu", 183962),
        pt(.402, .712, "Вомбата-матриарх", "Vombata Matron", 178935),
    },
    schematic = "Подлети к обломку колонны рядом с подвешенной клеткой {point:5}. Перейди с колонны в верхнюю клетку и забери схему внутри. Без полёта до колонны можно добраться «Вратами теней» или с помощью гоблинского планера.",
    englishSchematic = "Fly to the broken pillar beside the suspended cage {point:5}. Step from the pillar into the upper cage and collect the schematic inside. Without flying, you can reach the pillar with Door of Shadows or a Goblin Glider Kit.",
    rare = "войди в Гробницу Предвечных {point:6} на обычной сложности или выше. После Бдительного Стража пройди к залу Зи'мокса. Твоя цель — {npc:7}. Подведи к нему как минимум трёх брокеров. Убей его, когда на нём появится эффект отключения защиты, и открой ближайший Тайник с ценностями с помощью {item:190727:Сфера отключения защиты}. Альтернатива — случайная добыча из {item:187781:Припасы Олеа} у {npc:8} после цепочки {quest:65219:Джиро – герой!}.",
    englishRare = "enter the Sepulcher of the First Ones {point:6} on Normal or higher. After the Vigilant Guardian, head toward Xy'mox's room. Bring at least three broker enemies close to {npc:7:Taskmaster Xy'pro}. Kill him while Security Override is active and open the nearby High Value Cache with the {item:190727:Security Override Orb}. Alternatively, try the {item:187781:Olea Cache} sold by {npc:8:Olea Manu} after the {quest:65219:Jiro to Hero} quest line.",
    lattice = "добыча с вомбат к юго-востоку от Укрытия. Одна из целей — {npc:9}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot vombata southeast of Haven, including the {npc:9}, or buy it at the Auction House.",
})

-- https://www.wowhead.com/object=375484 and https://www.wowhead.com/npc=185293
-- https://www.wowhead.com/quest=65401, https://www.wowhead.com/item=189174 and https://www.wowhead.com/item=189156
register(1525, 359232, {
    schematicItem = "{item:189478:Схема: роскошная вомбата}", englishSchematicItem = "{item:189478:Schematic: Adorned Vombata}",
    questLink = "{quest:65401:Воссоздание схемы «Роскошная вомбата»}", englishQuestLink = "{quest:65401:Schematic Reassimilation: Adorned Vombata}",
    points = {
        pt(.3834, .7798, "Вход в долину", "Way into the valley"),
        pt(.372, .782, "Та Фен", "Tah Fen", 185293),
        pt(.371, .783, "Благодарственный дар", "Grateful Boon"),
        pt(.348, .642, "Вило", "Vilo", 182257),
        pt(.402, .712, "Вомбата-матриарх", "Vombata Matron", 178935),
    },
    schematic = "Перелети через скалы и спустись в долину {point:5}. Погладь всех 12 встревоженных животных: пять вомбат, четырёх сервидов и трёх люпинов. Проверь вершину сферы и боковой уступ. Когда {npc:6} откроет Благодарственный дар {point:7}, забери схему. Если дар уже открыт, схема лежит на месте сундука.",
    englishSchematic = "Fly over the cliffs and down into the valley {point:5}. Pet all 12 agitated animals: five vombata, four cervids and three lupines. Check the top of the orb and the ledge to the side. Loot the schematic from the Grateful Boon {point:7} when {npc:6:Tah Fen} reveals it. If you have already opened the treasure, pick up the schematic where it stood.",
    rare = "купи у {npc:8} в Укрытии, когда достигнешь Почтения с Просветленными.",
    englishRare = "buy it from {npc:8:Vilo} in Haven once you reach Revered with the Enlightened.",
    lattice = "добыча с вомбат к юго-востоку от Укрытия. Одна из целей — {npc:9}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot vombata southeast of Haven, including the {npc:9}, or buy it at the Auction House.",
})

-- https://www.wowhead.com/quest=65427 and https://www.wowhead.com/quest=65380
-- https://www.wowhead.com/item=189178 and https://www.wowhead.com/item=187635
register(1526, 359278, {
    schematicItem = "{item:189457:Схема: бегущий со смертью}", englishSchematicItem = "{item:189457:Schematic: Deathrunner}",
    questLink = "{quest:65380:Воссоздание схемы «Бегущий со смертью»}", englishQuestLink = "{quest:65380:Schematic Reassimilation: Deathrunner}",
    points = {
        pt(.706, .273, "Хранилище репозитория", "Repository Vault"),
        pt(.809, .534, "Вход в Гробницу Предвечных", "Sepulcher of the First Ones entrance"),
        pt(.372, .447, "Олеа Ману", "Olea Manu", 183962),
        pt(.500, .680, "Читали Старейший", "Chitali the Eldest", 183596),
    },
    schematic = "Схема выдаётся за {quest:65427:Новый архитектор}, который открывает кузницу транспорта. Для задания возьми {item:189500:Матрица сервида} из хранилища {point:5}, собери 3 × {item:189501:Инструмент протосинтеза} со столов в том же зале и вернись к кузнице {point:4}. При первом выполнении на аккаунте квест даёт и все материалы для маунта.",
    englishSchematic = "The schematic comes from {quest:65427:A New Architect}, which unlocks the mount forge. For the quest, take the {item:189500:Cervid Lattice} from the vault {point:5}, collect 3 × {item:189501:Protoform Tool} from the tables in the same room and return to the forge {point:4}. Your first completion on the account also gives all the crafting materials for the mount.",
    rare = "выдаётся при первом выполнении {quest:65427:Новый архитектор} на аккаунте. Если потратил инструмент, его можно добыть снова. Первый источник — {npcID:184901:Лихувим} в Гробнице Предвечных {point:6}. Второй — {item:187781:Припасы Олеа} от {npc:7} после цепочки {quest:65219:Джиро – герой!}.",
    englishRare = "your first account completion of {quest:65427:A New Architect} awards it. If you used it, defeat {npcID:184901:Lihuvim} in the Sepulcher of the First Ones {point:6} or try the {item:187781:Olea Cache} sold by {npc:7:Olea Manu} after the {quest:65219:Jiro to Hero} quest line.",
    lattice = "выдаётся при первом выполнении {quest:65427:Новый архитектор} на аккаунте. Если матрица уже потрачена, добудь её с сервидов на южном участке кольцевой дороги или купи на аукционе. Одна из целей — {npc:8}.",
    englishLattice = "your first account completion of {quest:65427:A New Architect} awards it. If you used it, loot cervids along the southern stretch of the ring road, including {npc:8:Chitali the Eldest}, or buy it at the Auction House.",
})

-- https://www.wowhead.com/object=375889, https://www.wowhead.com/item=189456 and https://www.wowhead.com/quest=65379
-- ATT Instances: Xy'pro 185032 and High Value Cache 375893 at map 2061, 22.0, 38.0.
-- https://www.wowhead.com/item=189175 and https://www.wowhead.com/item=187635
register(1528, 359277, {
    schematicItem = "{item:189456:Схема: расколотый зеретский бегун}", englishSchematicItem = "{item:189456:Schematic: Sundered Zerethsteed}",
    questLink = "{quest:65379:Воссоздание схемы «Расколотый зеретский бегун»}", englishQuestLink = "{quest:65379:Schematic Reassimilation: Sundered Zerethsteed}",
    points = {
        pt(.606, .305, "Тайник Верных Утробе", "Mawsworn Cache"),
        pt(.809, .534, "Вход в Гробницу Предвечных", "Sepulcher of the First Ones entrance"),
        pt(.220, .380, "Надсмотрщик Зи'про", "Taskmaster Xy'pro", 185032, 2061, "Гробница Предвечных", "Sepulcher of the First Ones"),
        pt(.372, .447, "Олеа Ману", "Olea Manu", 183962),
        pt(.500, .680, "Читали Старейший", "Chitali the Eldest", 183596),
    },
    schematic = "В Бескрайних песках расчисти проход между двумя клетками и открой Тайник Верных Утробе {point:5}. Если тайник уже открыт, ищи схему на земле между клетками.",
    englishSchematic = "Clear the enemies between two cages in the Endless Sands and open the Mawsworn Cache {point:5}. If you've already opened the treasure, look for the schematic on the ground between the cages.",
    rare = "войди в Гробницу Предвечных {point:6} на обычной сложности или выше. После Бдительного Стража пройди к залу Зи'мокса. Твоя цель — {npc:7}. Подведи к нему как минимум трёх брокеров. Убей его, когда на нём появится эффект отключения защиты, и открой ближайший Тайник с ценностями с помощью {item:190727:Сфера отключения защиты}. Альтернатива — случайная добыча из {item:187781:Припасы Олеа} у {npc:8} после цепочки {quest:65219:Джиро – герой!}.",
    englishRare = "enter the Sepulcher of the First Ones {point:6} on Normal or higher. After the Vigilant Guardian, head toward Xy'mox's room. Bring at least three broker enemies close to {npc:7:Taskmaster Xy'pro}. Kill him while Security Override is active and open the nearby High Value Cache with the {item:190727:Security Override Orb}. Alternatively, try the {item:187781:Olea Cache} sold by {npc:8:Olea Manu} after the {quest:65219:Jiro to Hero} quest line.",
    lattice = "добыча с сервидов вдоль южной части кольцевой дороги. Одна из целей — {npc:9}. Матрицу также можно купить на аукционе.",
    englishLattice = "loot cervids along the southern stretch of the ring road, including {npc:9:Chitali the Eldest}, or buy it at the Auction House.",
})

-- Forged Spiteflyer: schematic object 375389, reagent and lattice drops 189173 and 189154.
-- https://www.wowhead.com/object=375389 https://www.wowhead.com/item=189173 https://www.wowhead.com/item=189154
register(1533, 359367, {
    schematicItem = "{item:189475:Схема: выкованный злыдень}", englishSchematicItem = "{item:189475:Schematic: Forged Spiteflyer}",
    questLink = "{quest:65398:Воссоздание схемы «Выкованный злыдень»}", englishQuestLink = "{quest:65398:Schematic Reassimilation: Forged Spiteflyer}",
    points = {
        pt(.533, .257, "Схема в гнезде веспоидов", "Schematic in the vespoid hive"),
        pt(.482, .100, "Подчиненный рунодел", "Dominated Runeshaper", 183253),
        pt(.508, .292, "Веспоид-рабочий", "Vespoid Worker", 178158),
    },
    schematic = "У подножия Пиков Отголосков найди гнездо веспоидов {point:5}. Схема торчит из нижней части гнезда у земли.",
    englishSchematic = "Find the vespoid hive at the foot of the Resonant Peaks {point:5}. Look for the schematic sticking out of the hive near ground level.",
    rare = "добыча с элитных автомов на северном острове. Одна из целей — {npc:6}.",
    englishRare = "Kill elite automa on Antecedent Isle, including enemies named {npc:6}.",
    lattice = "добыча с веспоидов к югу от гнезда. Подойдёт {npc:7}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill vespoids south of the hive, including the {npc:7}, or buy it at the Auction House.",
})

-- Buzz: relic sites and encounter from ATT object 375403 and the player report on NPC 185502.
-- https://www.wowhead.com/item=189474 https://www.wowhead.com/npc=185502 https://www.wowhead.com/item=189176
register(1534, 359366, {
    schematicItem = "{item:189474:Схема: Жужа}", englishSchematicItem = "{item:189474:Schematic: Buzz}",
    questLink = "{quest:65397:Воссоздание схемы «Жужа»}", englishQuestLink = "{quest:65397:Schematic Reassimilation: Buzz}",
    points = {
        pt(.420, .342, "Измазанная реликвия", "Pulp-Covered Relic"),
        pt(.534, .258, "Измазанная реликвия", "Pulp-Covered Relic"),
        pt(.504, .412, "Измазанная реликвия", "Pulp-Covered Relic"),
        pt(.528, .458, "Измазанная реликвия", "Pulp-Covered Relic"),
        pt(.644, .634, "Измазанная реликвия", "Pulp-Covered Relic"),
        pt(.480, .092, "Подчиненный разрушитель миров", "Dominated Worldbreaker", 183249),
        pt(.504, .412, "Веспоид-рабочий", "Vespoid Worker", 183258),
    },
    schematic = "Проверь места появления «Измазанной реликвии» у гнёзд веспоидов {point:5} {point:6} {point:7} {point:8} {point:9}. Трижды активируй реликвию и отбивай каждую волну веспоидов. Открой ставший доступным тайник и проверь добычу. Схема выпадает случайно.",
    englishSchematic = "Check the Pulp-Covered Relic spawn sites near vespoid nests {point:5} {point:6} {point:7} {point:8} {point:9}. Interact with the relic three times and defeat each wave of vespoids. Open the treasure when it becomes lootable for a chance at the schematic.",
    rare = "добыча с подчинённых автомов на северном острове. Одна из целей — {npc:10}.",
    englishRare = "Kill dominated automa on Antecedent Isle, including enemies named {npc:10}.",
    lattice = "добыча с веспоидов у мест появления реликвии. Одна из целей — {npc:11}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill vespoids near the relic spawn sites, including the {npc:11}, or buy it at the Auction House.",
})

-- Spell 366670: Restore Genesis Potencies (ruRU: Восстановление способностей генезиса).
-- Bronzewing Vespoid: ATT object 375391 on map 2029. Ingot route from ATT object 375189,
-- NPC 185261, weekly flag 65532 and https://www.wowhead.com/item=189179.
-- https://www.wowhead.com/item=189473 https://www.wowhead.com/item=187663
register(1535, 359364, {
    schematicItem = "{item:189473:Схема: Веспоид-бронзокрыл}", englishSchematicItem = "{item:189473:Schematic: Bronzewing Vespoid}",
    questLink = "{quest:65396:Воссоздание схемы «Веспоид-бронзокрыл»}", englishQuestLink = "{quest:65396:Schematic Reassimilation: Bronzewing Vespoid}",
    points = {
        pt(.506, .319, "Вход в Приют Отягощенных", "Gravid Repose entrance"),
        pt(.4893, .4047, "Схема в конце подъёма", "Schematic at the top of the ramp", nil, 2029, "Приют Отягощенных", "Gravid Repose"),
        pt(.496, .311, "Конфигурация постоянного алькова", "Repertory Alcove Arrangement"),
        pt(.313, .650, "Снабженец по экипировке", "Requisites Originator", 185261, 2029, "Приют Отягощенных", "Gravid Repose"),
        pt(.508, .292, "Веспоид-рабочий", "Vespoid Worker", 178158),
    },
    schematic = "Войди в {zone:2029:Приют Отягощенных} через проход {point:5}. Сразу поверни направо и поднимись по пандусу. Забери схему из небольшой треугольной конструкции наверху {point:6}.",
    englishSchematic = "Enter {zone:2029:Gravid Repose} {point:5}, turn right and follow the ramp up. Loot the schematic inside the small triangular structure at the top {point:6}.",
    rare = "Заверши шестую главу до {quest:65328:Будущий Арбитр} и изучи «Понимание метрического» и «Понимание аэлического». Активируй «Конфигурацию постоянного алькова» на левой стене пещеры {point:7}. Набери 60 космической энергии возле {zone:2029:Приюта Отягощенных} {point:5}. Переместись во внутренний локус, затем через дальний кристалл — в постоянный альков. В центре комнаты стоит {npc:8}. В диалоге выбери четвёртый пункт «{spellName:366670:Восстановление способностей генезиса}». Попробовать можно раз в неделю.",
    englishRare = "Finish chapter six through {quest:65328:Arbiter in the Making} and research Metrial and Aealic Understanding. Activate the Repertory Alcove Arrangement on the left wall of the cave {point:7}. Gather 60 Cosmic Energy near {zone:2029:Gravid Repose} {point:5}. Take the Locus Shift to Interior Locus, then use the second teleporter to reach Repertory Alcove. Choose the fourth dialogue option, {spellName:366670:Restore Genesis Potencies}, from the {npc:8:Requisites Originator} for a weekly chance at the drop.",
    lattice = "добыча с веспоидов у {zone:2029:Приюта Отягощенных}. Одна из целей — {npc:9}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill vespoids near {zone:2029:Gravid Repose}, including the {npc:9}, or buy it at the Auction House.",
})

-- Mawdapted Raptora: ATT NPC 181412, raid chest 375893 on map 2061, orb 190727 and weekly flag 66285.
-- https://www.wowhead.com/item=189459 https://www.wowhead.com/item=189175 https://www.wowhead.com/item=190727
register(1536, 359372, {
    schematicItem = "{item:189459:Схема: раптора Утробы}", englishSchematicItem = "{item:189459:Schematic: Mawdapted Raptora}",
    questLink = "{quest:65382:Воссоздание схемы «Раптора Утробы»}", englishQuestLink = "{quest:65382:Schematic Reassimilation: Mawdapted Raptora}",
    points = {
        pt(.614, .240, "Верный Утробе верзила", "Mawsworn Hulk", 181412),
        pt(.220, .380, "Надсмотрщик Зи'про", "Taskmaster Xy'pro", 185032, 2061, "Гробница Предвечных", "Sepulcher of the First Ones"),
        pt(.608, .430, "Вороватая раптора", "Thieving Raptora", 185266),
    },
    schematic = "Твоя цель в Бескрайних песках — {npc:5}. Проверь дорожки вокруг метки, чтобы найти больше верзил. Схема выпадает случайно.",
    englishSchematic = "Kill enemies named {npc:5} in the Endless Sands. Follow the paths around the marker to find more hulks, each with a chance to drop the schematic.",
    rare = "Войди в Гробницу Предвечных на обычной сложности и победи Бдительного стража. На Эфемерных равнинах перед залом Зи'мокса стоит {npc:6}. Подведи к нему три живых ближайших противника и добей его, когда на нём появится эффект отключения защиты от трёх зарядов синергии. Подбери {item:190727:Сфера отключения защиты}, используй её у ближайшего «Тайника с ценностями» и открой тайник. Добыча из тайника доступна раз в неделю.",
    englishRare = "Enter Sepulcher of the First Ones on Normal and defeat the Vigilant Guardian. Find {npc:6:Taskmaster Xy'pro} on the Ephemeral Plains before Xy'mox's room. Bring three nearby enemies to him, keep them alive and kill him while three stacks of Synergy grant him Security Override. Loot the {item:190727:Security Override Orb}, use it beside the High Value Cache and open the cache. You can loot the cache once per week.",
    lattice = "добыча с раптор. Одна из целей — {npc:7}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill raptoras such as the {npc:7}, or buy it at the Auction House.",
})

-- Raptora Swooper: ATT object 375371, Wowhead reports on item 187668 and exact loot sources.
-- https://www.wowhead.com/item=187668 https://www.wowhead.com/item=189173 https://www.wowhead.com/item=189150
register(1537, 359373, {
    schematicItem = "{item:189460:Схема: раптора-охотница}", englishSchematicItem = "{item:189460:Schematic: Raptora Swooper}",
    questLink = "{quest:65383:Воссоздание схемы «Раптора-охотница»}", englishQuestLink = "{quest:65383:Schematic Reassimilation: Raptora Swooper}",
    points = {
        pt(.6574, .3593, "Вход в зал формовки", "Chamber of Shaping entrance"),
        pt(.674, .402, "Схема на столе", "Schematic on the table"),
        pt(.482, .100, "Подчиненный рунодел", "Dominated Runeshaper", 183253),
        pt(.608, .430, "Вороватая раптора", "Thieving Raptora", 185266),
    },
    schematic = "Войди в зал формовки {point:5}, пройди по коридору в центральное помещение и забери схему со стола в глубине зала {point:6}.",
    englishSchematic = "Enter the Chamber of Shaping {point:5}, follow the corridor to the central room and pick up the schematic from the table at the back {point:6}.",
    rare = "добыча с элитных автомов на северном острове. Одна из целей — {npc:7}.",
    englishRare = "Kill elite automa on Antecedent Isle, including enemies named {npc:7}.",
    lattice = "добыча с раптор. Одна из целей — {npc:8}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill raptoras such as the {npc:8}, or buy it at the Auction House.",
})

-- Bronze Helicid: ATT quest 66042, reward cache 191139, quest prerequisite 65305.
-- https://www.wowhead.com/quest=66042 https://www.wowhead.com/item=191139 https://www.wowhead.com/item=189179
register(1538, 359376, {
    schematicItem = "{item:189462:Схема: бронзовый хелицид}", englishSchematicItem = "{item:189462:Schematic: Bronze Helicid}",
    questLink = "{quest:65385:Воссоздание схемы «Бронзовый хелицид»}", englishQuestLink = "{quest:65385:Schematic Reassimilation: Bronze Helicid}",
    points = {
        pt(.350, .648, "Верховный лорд Болвар Фордрагон", "Highlord Bolvar Fordragon", 181183),
        pt(.496, .311, "Конфигурация постоянного алькова", "Repertory Alcove Arrangement"),
        pt(.506, .319, "Вход в Приют Отягощенных", "Gravid Repose entrance"),
        pt(.313, .650, "Снабженец по экипировке", "Requisites Originator", 185261, 2029, "Приют Отягощенных", "Gravid Repose"),
        pt(.554, .684, "Переросший хелицид", "Overgrown Helicid", 185487),
    },
    schematic = "В Укрытии {npc:5} даёт еженедельное задание {quest:66042:Закономерности в закономерностях}. Если задания ещё нет, заверши третью главу до {quest:65305:Дальнейший путь} включительно. Заполняй шкалу локальными заданиями, редкими противниками и сокровищами {zone:1970:Зерет Мортиса}. Сдай задание и открой {item:191139:Дар старейшин Просветленных}, из которого может выпасть схема.",
    englishSchematic = "In Haven, take the weekly {quest:66042:Patterns Within Patterns} from {npc:5:Highlord Bolvar Fordragon}. If it is unavailable, finish chapter three through {quest:65305:The Way Forward}. Complete world quests, defeat rares and loot treasures in {zone:1970:Zereth Mortis} to fill the bar. Turn in the quest and open the {item:191139:Tribute of the Enlightened Elders} for a chance at the schematic.",
    rare = "Заверши шестую главу до {quest:65328:Будущий Арбитр} и изучи «Понимание метрического» и «Понимание аэлического». Активируй «Конфигурацию постоянного алькова» на левой стене пещеры {point:6}. Набери 60 космической энергии возле {zone:2029:Приюта Отягощенных} {point:7}. Переместись во внутренний локус, затем через дальний кристалл — в постоянный альков. В центре комнаты стоит {npc:8}. В диалоге выбери четвёртый пункт «{spellName:366670:Восстановление способностей генезиса}». Попробовать можно раз в неделю.",
    englishRare = "Finish chapter six through {quest:65328:Arbiter in the Making} and research Metrial and Aealic Understanding. Activate the Repertory Alcove Arrangement on the left wall of the cave {point:6}. Gather 60 Cosmic Energy near {zone:2029:Gravid Repose} {point:7}. Take the Locus Shift to Interior Locus, then use the second teleporter to reach Repertory Alcove. Choose the fourth dialogue option, {spellName:366670:Restore Genesis Potencies}, from the {npc:8:Requisites Originator} for a weekly chance at the drop.",
    lattice = "добыча с хелицидов на юге {zone:1970:Зерет Мортиса}. Одна из целей — {npc:9}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill helicids in southern {zone:1970:Zereth Mortis}, including the {npc:9}, or buy it at the Auction House.",
})

-- Fleetpod: ATT object 375746 on map 2029, quest 65651 and mount-creation requirement on object 375188.
-- https://www.wowhead.com/object=375188 https://www.wowhead.com/object=375746 https://www.wowhead.com/item=189178
-- LFR wing: https://worldofwarcraft.blizzard.com/ru-ru/news/23774003, NPC 205959 in Oribos.
register(1539, 359377, {
    schematicItem = "{item:189463:Схема: неудачный прототип быстронога}", englishSchematicItem = "{item:189463:Schematic: Unsuccessful Prototype Fleetpod}",
    questLink = "{quest:65386:Воссоздание схемы «Неудачный прототип быстронога»}", englishQuestLink = "{quest:65386:Schematic Reassimilation: Unsuccessful Prototype Fleetpod}",
    points = {
        pt(.477, .346, "Конфигурация выступающего алькова", "Camber Alcove Arrangement"),
        pt(.506, .319, "Вход в Приют Отягощенных", "Gravid Repose entrance"),
        pt(.514, .800, "Безжизненный прототип", "Inert Prototype", 184900, 2029, "Приют Отягощенных", "Gravid Repose"),
        pt(.490, .731, "Чертёж прототипа", "Prototype Schematic", nil, 2029, "Приют Отягощенных", "Gravid Repose"),
        pt(.415, .712, "Та'эльфар", "Ta'elfar", 205959, 1670, "Орибос", "Oribos"),
        pt(.554, .684, "Переросший хелицид", "Overgrown Helicid", 185487),
    },
    schematic = "Заверши шестую главу «Цель и средства» до {quest:65328:Будущий Арбитр} и открой кузницу транспорта. На шифровальной консоли изучи «Понимание метрического», «Понимание аэлического», «Понимание деалического» и «Понимание сопранийского». Подлети к внешней задней стене зала Сосуда и активируй «Конфигурацию выступающего алькова» {point:5}. Набери 60 космической энергии около {zone:2029:Приюта Отягощенных} {point:6}, войди внутрь и выбери внутренний локус у Сдвига Локуса. На северо-западной платформе внутреннего зала воспользуйся вторым телепортом и отправься в выступающий альков. Внутри находится {npc:7}. Садись на улитку и проведи её через пять светящихся колец, объезжая кучи пыли, и подбери появившийся на полу чертёж {point:8}.",
    englishSchematic = "Finish chapter six, A Means to an End, through {quest:65328:Arbiter in the Making} and unlock the mount forge. Research Metrial, Aealic, Dealic and Sopranian Understanding at the Cypher Console. Fly to the outside back wall of the Vessel's room and activate the Camber Alcove Arrangement {point:5}. Gather 60 Cosmic Energy near {zone:2029:Gravid Repose} {point:6}, enter the cavern and choose Interior Locus at the Locus Shift. On the northwest platform of the inner chamber, use the second teleporter to reach Camber Alcove. Enter the {npc:7:Inert Prototype}, steer the snail through five glowing rings while avoiding the dust piles, then loot the schematic that appears on the floor {point:8}.",
    rare = "Источник в Гробнице Предвечных — {npcID:184901:Лихувим}. В {zone:1670:Орибосе} {npc:9} предложит выбрать крыло поиска рейда. Выбери «Фундамент Созидания». Он третий босс крыла.",
    englishRare = "Defeat {npcID:184901:Lihuvim}, Principal Architect, in Sepulcher of the First Ones. For Raid Finder, speak to {npc:9:Ta'elfar} in {zone:1670:Oribos} and choose Cornerstone of Creation. He is the third boss of that wing.",
    lattice = "добыча с хелицидов на юге {zone:1970:Зерет Мортиса}. Одна из целей — {npc:10}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill helicids in southern {zone:1970:Zereth Mortis}, including the {npc:10}, or buy it at the Auction House.",
})

-- Scarlet Helicid: ATT object 375981 and Protector 180746, whose consoles require matching sigils.
-- https://www.wowhead.com/object=375981 https://www.wowhead.com/npc=180746 https://www.wowhead.com/item=189145
register(1540, 359378, {
    schematicItem = "{item:189464:Схема: алый хелицид}", englishSchematicItem = "{item:189464:Schematic: Scarlet Helicid}",
    questLink = "{quest:65387:Воссоздание схемы «Алый хелицид»}", englishQuestLink = "{quest:65387:Schematic Reassimilation: Scarlet Helicid}",
    points = {
        pt(.477, .096, "Схема на вершине арки", "Schematic on top of the arch"),
        pt(.395, .268, "Защитник Предвечных", "Protector of the First Ones", 180746),
        pt(.430, .215, "Тайный знак", "Mysterious Sigil"),
        pt(.449, .224, "Тайный знак", "Mysterious Sigil"),
        pt(.468, .233, "Тайный знак", "Mysterious Sigil"),
        pt(.484, .241, "Тайный знак", "Mysterious Sigil"),
        pt(.554, .684, "Переросший хелицид", "Overgrown Helicid", 185487),
    },
    schematic = "Подлети к вершине большой арки на северном острове {zone:1970:Зерет Мортиса} и забери схему с верхней площадки {point:5}.",
    englishSchematic = "Fly to the top of the large arch on Antecedent Isle in northern {zone:1970:Zereth Mortis} and loot the schematic from the upper ledge {point:5}.",
    rare = "твоя цель — {npc:6} в пещере. Если проход закрыт, посмотри на символы двух консолей у входа и вместе со вторым игроком подбери подходящие знаки {point:7} {point:8} {point:9} {point:10}. Одновременно активируйте каждый свою консоль, чтобы снять барьер.",
    englishRare = "Defeat the {npc:6:Protector of the First Ones} inside the cave. If the entrance is blocked, check the symbols on the two consoles and collect the matching sigils {point:7} {point:8} {point:9} {point:10} with a second player. Activate both consoles together to remove the barrier.",
    lattice = "добыча с хелицидов на юге {zone:1970:Зерет Мортиса}. Одна из целей — {npc:11}. Матрицу также можно купить на аукционе.",
    englishLattice = "Kill helicids in southern {zone:1970:Zereth Mortis}, including the {npc:11}, or buy it at the Auction House.",
})

-- ATT: q(65388), o(375950). https://www.wowhead.com/item=189465/schematic-genesis-crawler
-- https://www.wowhead.com/object=375950/bauble-of-pure-innovation
-- https://www.wowhead.com/npc=181685/tarachnid
register(1541, 359401, {
    schematicItem = "{item:189465:Схема: сотворенный ползун}", englishSchematicItem = "{item:189465:Schematic: Genesis Crawler}",
    questLink = "{quest:65388:Воссоздание схемы «Сотворенный ползун»}", englishQuestLink = "{quest:65388:Schematic Reassimilation: Genesis Crawler}",
    points = {
        pt(.315, .503, "Схема над входом", "Schematic above the doorway"),
        pt(.345, .497, "Лежанка в пещере Фирима", "Pet bed in Firim's cave"),
        pt(.536, .270, "Тарахнид", "Tarachnid", 181685),
    },
    schematic = "Заберись на треугольный вход в альков к западу от пещеры Фирима {point:5}. Схема лежит снаружи над дверью. Поднимись по скалам слева от входа или подлети к выступу.",
    englishSchematic = "Climb onto the triangular doorway to the Genesis Alcove west of Firim's cave {point:5}. The schematic is outside above the door. Climb the rocks to the left of the entrance or fly up to the ledge.",
    rare = "Осмотри лежанку питомца в пещере Фирима {point:6}. Если предмета на лежанке нет, проверь это место позже.",
    englishRare = "Check the pet bed inside Firim's cave {point:6}. If the object is missing from the bed, check again later.",
    lattice = "источник — {npc:7}. Матрицу также можно купить на аукционе.",
    englishLattice = "Loot it from enemies named {npc:7} or buy it at the Auction House.",
})

-- ATT: q(65389), n(180746). https://www.wowhead.com/item=189466/schematic-tarachnid-creeper
-- https://www.wowhead.com/npc=180746/protector-of-the-first-ones
-- https://www.wowhead.com/item=189177/revelation-key
register(1542, 359402, {
    schematicItem = "{item:189466:Схема: тарахнид-ползун}", englishSchematicItem = "{item:189466:Schematic: Tarachnid Creeper}",
    questLink = "{quest:65389:Воссоздание схемы «Тарахнид-ползун»}", englishQuestLink = "{quest:65389:Schematic Reassimilation: Tarachnid Creeper}",
    points = {
        pt(.629, .220, "Вход в здание", "Building entrance"),
        pt(.630, .215, "Схема на полу", "Schematic on the floor"),
        pt(.390, .276, "Защитник Предвечных", "Protector of the First Ones", 180746),
        pt(.430, .215, "Руна V", "V-shaped sigil"),
        pt(.449, .224, "Руна с ромбами", "Diamond-shaped sigil"),
        pt(.468, .233, "Руна M", "M-shaped sigil"),
        pt(.484, .241, "Руна H", "H-shaped sigil"),
        pt(.536, .270, "Тарахнид", "Tarachnid", 181685),
    },
    schematic = "Войди в небольшое здание в Бескрайних песках {point:5}. Осмотри пол справа от входа {point:6}.",
    englishSchematic = "Enter the small building in the Endless Sands {point:5}. Look on the floor to the right as you enter {point:6}.",
    rare = "твоя цель — {npc:7} в пещере за барьером. Если проход закрыт, приведи второго игрока и посмотрите, какие руны светятся над двумя консолями. По одному подберите нужные руны из четырёх {point:8} {point:9} {point:10} {point:11} и активируйте соответствующие консоли.",
    englishRare = "Kill the {npc:7:Protector of the First Ones} inside the cave behind the barrier. If the entrance is blocked, bring a second player and check which sigils glow above the two consoles. Each player takes one matching sigil from these four {point:8} {point:9} {point:10} {point:11} and activates the corresponding console.",
    lattice = "источник — {npc:12}. Матрицу также можно купить на аукционе.",
    englishLattice = "Loot it from enemies named {npc:12} or buy it at the Auction House.",
})

-- ATT: q(65390), n(185092). https://www.wowhead.com/item=189467/schematic-ineffable-skitterer
-- https://www.wowhead.com/npc=185092/shade-of-irik-tu
-- https://www.wowhead.com/npc=183184/dominated-laborer
register(1543, 359403, {
    schematicItem = "{item:189467:Схема: непостижимый быстролап}", englishSchematicItem = "{item:189467:Schematic: Ineffable Skitterer}",
    questLink = "{quest:65390:Воссоздание схемы «Непостижимый быстролап»}", englishQuestLink = "{quest:65390:Schematic Reassimilation: Ineffable Skitterer}",
    points = {
        pt(.348, .488, "Тень Ирик-ту", "Shade of Irik-tu", 185092),
        pt(.474, .132, "Подчиненный работник", "Dominated Laborer", 183184),
        pt(.536, .270, "Тарахнид", "Tarachnid", 181685),
    },
    schematic = "Погибни рядом с пещерой Фирима и вернись в неё духом. Слева у портала в глубине пещеры появится {npc:5}. Начни разговор и согласись уйти, чтобы получить схему, затем воскресни.",
    englishSchematic = "Die near Firim's cave and return to it as a ghost. At the back of the cave near the portal on the left, speak to the {npc:5:Shade of Irik-tu}. Agree to leave to receive the schematic, then resurrect.",
    rare = "одна из целей на северном острове {zone:1970:Зерет Мортиса} — {npc:6}.",
    englishRare = "Loot it from enemies named {npc:6} on Antecedent Isle in northern {zone:1970:Zereth Mortis}.",
    lattice = "источник — {npc:7}. Матрицу также можно купить на аукционе.",
    englishLattice = "Loot it from enemies named {npc:7} or buy it at the Auction House.",
})

-- ATT: q(65391), crs(178803), o(375950). https://www.wowhead.com/item=189468/schematic-goldplate-bufonid
-- https://www.wowhead.com/npc=178803/accelerated-bufonid
-- https://www.wowhead.com/object=375950/bauble-of-pure-innovation
register(1547, 359413, {
    schematicItem = "{item:189468:Схема: золотой буфонид}", englishSchematicItem = "{item:189468:Schematic: Goldplate Bufonid}",
    questLink = "{quest:65391:Воссоздание схемы «Золотой буфонид»}", englishQuestLink = "{quest:65391:Schematic Reassimilation: Goldplate Bufonid}",
    points = {
        pt(.518, .758, "Ускоренный буфонид", "Accelerated Bufonid", 178803),
        pt(.345, .497, "Лежанка в пещере Фирима", "Pet bed in Firim's cave"),
        pt(.772, .528, "Ускоренный буфонид", "Accelerated Bufonid", 178803),
    },
    schematic = "Схему может оставить {npc:5} у водоёма на юге {zone:1970:Зерет Мортиса}. На острове Гробницы Предвечных её также может оставить {npc:7}.",
    englishSchematic = "Kill enemies named {npc:5} by the pool in southern {zone:1970:Zereth Mortis} or on the Sepulcher of the First Ones island {point:7}. The schematic can drop in either location.",
    rare = "Осмотри лежанку питомца в пещере Фирима {point:6}. Если предмета на лежанке нет, проверь это место позже.",
    englishRare = "Check the pet bed inside Firim's cave {point:6}. If the object is missing from the bed, check again later.",
    lattice = "источник тот же — {npc:5}. Матрицу также можно купить на аукционе.",
    englishLattice = "Keep killing enemies named {npc:5} or buy it at the Auction House.",
})

-- ATT: q(65393), o(373561), e(2461), i(187781). https://www.wowhead.com/item=189469/schematic-prototype-leaper
-- https://www.wowhead.com/object=373561/forgotten-proto-vault
-- https://www.wowhead.com/item=189178/tools-of-incomprehensible-experimentation
-- https://www.wowhead.com/npc=183962/olea-manu
register(1570, 363703, {
    schematicItem = "{item:189469:Схема: прототип прыгуна}", englishSchematicItem = "{item:189469:Schematic: Prototype Leaper}",
    questLink = "{quest:65393:Воссоздание схемы «Прототип прыгуна»}", englishQuestLink = "{quest:65393:Schematic Reassimilation: Prototype Leaper}",
    points = {
        pt(.670, .694, "Забытое протохранилище", "Forgotten Proto-Vault"),
        pt(.600, .688, "Начало локального задания", "World quest start"),
        pt(.8061, .5341, "Вход в Гробницу Предвечных", "Sepulcher of the First Ones entrance"),
        pt(.372, .447, "Олеа Ману", "Olea Manu", 183962),
        pt(.518, .758, "Ускоренный буфонид", "Accelerated Bufonid", 178803),
    },
    schematic = "Проверь вершину горы {point:5}. Если ты уже открывал Забытое протохранилище до открытия кузницы, ищи схему на земле у сундука. Для первого открытия сундука дождись локального задания {quest:65089:Полный ква-вардак}. Подлети к вершине или оседлай буфонида у начала задания {point:6} и поднимись прыжками.",
    englishSchematic = "Check the mountaintop {point:5}. If you looted the Forgotten Proto-Vault before unlocking the forge, look for the schematic on the ground by the chest. To open the chest for the first time, wait for the world quest {quest:65089:Frog'it}. Fly to the summit or mount the bufonid at the quest start {point:6} and hop up.",
    rare = "Источник в рейде — {npcID:184901:Лихувим}. Вход в Гробницу Предвечных {point:7}. К нему можно пройти после победы над Пантеоном прототипов. Альтернатива — открыть {item:187781:Припасы Олеа}, которые продаёт {npc:8} после {quest:65219:Джиро – герой!}.",
    englishRare = "Loot it from {npcID:184901:Lihuvim} in the Sepulcher of the First Ones raid {point:7}. Lihuvim is accessible after defeating the Prototype Pantheon. Alternatively, open an {item:187781:Olea Cache} sold by {npc:8:Olea Manu} after {quest:65219:Jiro to Hero}.",
    lattice = "источник — {npc:9}. Матрицу также можно купить на аукционе.",
    englishLattice = "Loot it from enemies named {npc:9} or buy it at the Auction House.",
})

-- ATT: q(65394), q(64867), n(182257). https://www.wowhead.com/quest=64867/supplies-from-the-enlightened
-- https://www.wowhead.com/item=187780/enlightened-broker-supplies
-- https://www.wowhead.com/item=189174/lens-of-focused-intention
register(1571, 363706, {
    schematicItem = "{item:189471:Схема: терракотовый буфонид}", englishSchematicItem = "{item:189471:Schematic: Russet Bufonid}",
    questLink = "{quest:65394:Воссоздание схемы «Терракотовый буфонид»}", englishQuestLink = "{quest:65394:Schematic Reassimilation: Russet Bufonid}",
    points = {
        pt(.348, .641, "Вило", "Vilo", 182257),
        pt(.518, .758, "Ускоренный буфонид", "Accelerated Bufonid", 178803),
    },
    schematic = "Достигни превознесения с Просветленными и продолжай выполнять локальные и еженедельные задания. За каждые 10 000 репутации после превознесения сдай {quest:64867:Припасы Просветленных} у {npc:5} и открой {item:187780:Припасы просветленных брокеров}. Схема может выпасть из этих припасов.",
    englishSchematic = "Reach Exalted with the Enlightened and keep completing world quests and weekly quests. For every 10,000 reputation after Exalted, turn in {quest:64867:Supplies from The Enlightened} to {npc:5:Vilo} and open the {item:187780:Enlightened Broker Supplies} for a chance at the schematic.",
    rare = "Достигни почтения с Просветленными и купи у {npc:5}.",
    englishRare = "Reach Revered with the Enlightened and buy it from {npc:5:Vilo}.",
    lattice = "источник — {npc:6}. Матрицу также можно купить на аукционе.",
    englishLattice = "Loot it from enemies named {npc:6} or buy it at the Auction House.",
})

-- ATT: q(65680), crs(179939), o(375974). https://www.wowhead.com/item=190585/schematic-heartbond-lupine
-- https://www.wowhead.com/npc=179939/maw-frenzied-lupine
-- https://www.wowhead.com/object=375974/crystallized-echo-of-the-first-song
register(1580, 367673, {
    schematicItem = "{item:190585:Схема: верный люпин}", englishSchematicItem = "{item:190585:Schematic: Heartbond Lupine}",
    questLink = "{quest:65680:Воссоздание схемы «Верный люпин»}", englishQuestLink = "{quest:65680:Schematic Reassimilation: Heartbond Lupine}",
    points = {
        pt(.518, .627, "Вход в пещеру", "Cave entrance"),
        pt(.528, .636, "Неистовый люпин Утробы", "Maw-Frenzied Lupine", 179939),
        pt(.774, .454, "Эхо у водопада", "Echo by the waterfall"),
        pt(.775, .590, "Эхо в пещере", "Echo in the cave"),
        pt(.776, .604, "Эхо у южного водопада", "Echo by the southern waterfall"),
    },
    schematic = "Войди в пещеру {point:5} и спустись вглубь по проходу. В глубине обитает {npc:6}. Победи его ради шанса получить схему.",
    englishSchematic = "Enter Choral Residium {point:5} and follow the passage down into the cave. The schematic can drop from the {npc:6:Maw-Frenzied Lupine}.",
    rare = "Ищи светящиеся ноты у водопадов на острове Гробницы Предвечных {point:7} {point:8} {point:9}. Подбери кристалл, если он появился рядом с нотами.",
    englishRare = "Look for floating musical notes by the waterfalls on the Sepulcher of the First Ones island {point:7} {point:8} {point:9}. Pick up the crystal if it has spawned by the notes.",
    lattice = "источник тот же — {npc:6}. Матрицу также можно купить на аукционе.",
    englishLattice = "Loot it from the same {npc:6:Maw-Frenzied Lupine} or buy it at the Auction House.",
})
