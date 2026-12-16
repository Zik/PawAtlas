local _, atlas = ...

-- https://www.wowhead.com/achievement=40539/the-derby-dash
-- https://www.wowhead.com/guide/the-war-within/professions/fishing-overview
-- https://www.wowhead.com/guide/the-war-within/professions/the-hallowfall-fishing-derby
-- Criteria use the fishing credit quests, not the weekly trophy quest or item ownership.
do
    local points = {
        { map = 2215, x = .442, y = .616, npc = 226846 },
        { map = 2215, x = .498, y = .705, approximate = true, boss = "Река к югу от Мерельдара", englishBoss = "River south of Mereldar" },
        { map = 2215, x = .431, y = .441, approximate = true, boss = "Водоёмы к северу от Мерельдара", englishBoss = "Waters north of Mereldar" },
        { map = 2248, x = .506, y = .706, approximate = true, boss = "Река на юге острова", englishBoss = "River on the southern Isle of Dorn" },
        { map = 2248, x = .748, y = .494, approximate = true, boss = "Восточный берег острова", englishBoss = "Eastern shore of the Isle of Dorn" },
        { map = 2255, x = .554, y = .687, approximate = true, boss = "Слияние рек", englishBoss = "River confluence" },
    }
    local sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            text = "В субботу на берегу к югу от Мерельдара в {zone:2215} тебя ждёт {npc:1} {point:1}. Изучи у неё рыбную ловлю Каз Алгара. До старта запасись 10 × {item:220139} для целаканта. Их можно купить на аукционе, но для зачёта самого вида придётся поймать ещё одного.\n\nВозьми задание недели, например {quest:82778}. С этого момента на час действует {spell:456024}. Три трофейные рыбы меняются каждую неделю. Для {achievement:40539} лови все 20 видов, пока действует эффект. После сдачи задания оставшееся время тоже идёт в зачёт.",
            englishText = "On Saturday, find {npc:1} {point:1} on the shore south of Mereldar in {zone:2215}. Learn Khaz Algar Fishing from her. Before starting, stock up on 10 × {item:220139} for the coelacanth. You can buy them on the Auction House, but you still need to catch one yourself for credit.\n\nPick up this week's quest, such as {quest:82778}. This starts the one-hour {spell:456024} buff. The three trophy fish rotate weekly. For {achievement:40539}, catch all 20 species while the buff is active. Catches still count after you turn in the quest until the buff expires." },
        { title = "Маршрут по водоёмам", englishTitle = "Fishing route",
            text = "Сначала облети реки {zone:2215:Тайносводья} {point:2} {point:3}. Затем на {zone:2248:острове Дорн} проверь реку на юге {point:4} и восточный берег {point:5}. В {zone:2255:Аз-Кахете} начни у слияния рек {point:6}. Точки отмечают участки поиска. Если нужного косяка нет, лети вдоль берега с включённым поиском рыбы. Сначала ищи косяки для трёх трофеев своего задания.",
            englishText = "Follow the rivers of {zone:2215} {point:2} {point:3}. On the {zone:2248}, check the southern river {point:4} and the east coast {point:5}. In {zone:2255}, start where the rivers meet {point:6}. The markers are search areas. If a pool is missing, follow the shoreline with fish tracking enabled. Prioritize pools for your quest's three trophies." },
    }
    local function fish(asset, item, name, englishName, location, spot, englishSpot)
        local map = points[location].map
        sections[#sections + 1] = {
            title = name, englishTitle = englishName, completionCriterion = { achievement = 40539, asset = asset },
            text = ("{zone:%d} {point:%d} · {item:%d}\n%s"):format(map, location, item, spot),
            englishText = ("{zone:%d} {point:%d} · {item:%d}\n%s"):format(map, location, item, englishSpot),
        }
    end
    fish(82918, 220135, "Кровоокунь", "Bloody Perch", 2,
        "Ищи {object:451678} или {object:451670}. Оставь улов для катрана.",
        "Fish in {object:451678} or {object:451670}. Save your catch for the dogfish.")
    fish(82928, 220145, "Араторская рыба-молот", "Arathor Hammerfish", 2,
        "Проверь реки внутри Тайносводья. Нужен косяк {object:451678}.",
        "Check inland rivers in Hallowfall for {object:451678}.")
    fish(82932, 220149, "Кровавый катран", "Sanguine Dogfish", 2,
        "У косяка {object:451678} брось обратно до 10 × {item:220135}. Лови с места, иначе спадёт {spell:456157}.",
        "At {object:451678}, throw back up to 10 × {item:220135}. Stay still while fishing or you will lose {spell:456157}.")
    fish(82927, 220144, "Ревущий ловец удильщиков", "Roaring Anglerseeker", 2,
        "Ищи {object:451675} вдоль реки. Такие косяки есть и в {zone:2214:Гулких глубинах}.",
        "Follow the river for an {object:451675}. You can also find these pools in {zone:2214}.")
    fish(82933, 220150, "Колючий морской ворон", "Spiked Sea Raven", 2,
        "Облавливай {object:451675}. На {zone:2248:острове Дорн} проверь ещё {object:451669} и {object:451672}.",
        "Fish in an {object:451675}. On the {zone:2248}, also try a {object:451669} or {object:451672}.")
    fish(82935, 220152, "Проклятая упырыба", "Cursed Ghoulfish", 3,
        "Может попасться в любом косяке Каз Алгара. Пока нужна эта рыба, дождись окончания эффекта {spell:456587}.",
        "Any Khaz Algar pool can yield this fish. Let {spell:456587} wear off before trying for it.")
    fish(82929, 220146, "Монарший псевдохром", "Regal Dottyback", 3,
        "Ищи {object:451680}. Проверь также слияние рек в {zone:2255:Аз-Кахете} {point:6}. Оставь рыбу для чертовки.",
        "Look for a {object:451680}. Also check the confluence in {zone:2255} {point:6}. Save this fish for the lurefish.")
    fish(82934, 220151, "Королевская чертовка", "Queen's Lurefish", 3,
        "У косяка {object:451680} брось в воду {item:220146}. Пока действует {spell:456587}, шанс выше.",
        "Throw back a {item:220146} at a {object:451680}. Fish while {spell:456587} is active for a better chance.")
    fish(82947, 220134, "Сонливый елец", "Dilly-Dally Dace", 4,
        "Проверь {object:451670} в реке или {object:451677} у берега {point:5}.",
        "Try a {object:451670} in the river or a coastal {object:451677} {point:5}.")
    fish(82921, 220138, "Кусачая минога", "Nibbling Minnow", 4,
        "Лови в косяке {object:451670}. Подойдут все четыре зоны Каз Алгара.",
        "Fish in a {object:451670} in any of the four Khaz Algar zones.")
    fish(82926, 220143, "Дорнийская щука", "Dornish Pike", 4,
        "Ищи {object:451670} на острове или в {zone:2214:Гулких глубинах}.",
        "Look for a {object:451670} on the island or in {zone:2214}.")
    fish(82925, 220142, "Бесшумный речной окунь", "Quiet River Bass", 4,
        "Ищи {object:451674} на реках острова и в {zone:2214:Гулких глубинах}.",
        "Follow the rivers on the island or in {zone:2214} to find a {object:451674}.")
    local glimmer = "Ищи {object:451669} на острове или в {zone:2214:Гулких глубинах}."
    local englishGlimmer = "Look for a {object:451669} on the island or in {zone:2214}."
    fish(82919, 220136, "Кристаллический осетр", "Crystalline Sturgeon", 4, glimmer, englishGlimmer)
    fish(82920, 220137, "Висмутовый горчак", "Bismuth Bitterling", 4, glimmer, englishGlimmer)
    fish(82924, 220141, "Блестящая радужная рыбка", "Specular Rainbowfish", 4, glimmer, englishGlimmer)
    fish(82923, 222533, "Златожаберка", "Goldengill Trout", 4,
        "Облавливай {object:451669} и {object:451677} у восточного берега {point:5}.",
        "Try a {object:451669} or a {object:451677} along the east coast {point:5}.")
    fish(82922, 220139, "Шепчущий звездочет", "Whispering Stargazer", 5,
        "Проверь побережье и острова на северо-востоке. Ищи {object:451672}. Для целаканта пригодятся десять рыб.",
        "Check the coast and the northeastern islets for a {object:451672}. Save ten fish for the coelacanth.")
    fish(82931, 220148, "Бледная пусторыба", "Pale Huskfish", 6,
        "Ищи {object:451679} вдоль рек или {object:451677} у берегов {zone:2248:острова Дорн} {point:5}.",
        "Look for an {object:451679} along the rivers or a {object:451677} off the {zone:2248} coast {point:5}.")
    fish(82930, 220147, "Кахетская трущобная акула", "Kaheti Slum Shark", 6,
        "Ищи {object:451681}. Если не нашёл, проверь {object:451678} в {zone:2215} {point:2}.",
        "Look for a {object:451681}. You can also try {object:451678} in {zone:2215} {point:2}.")
    fish(82936, 220153, "Пробужденный целакант", "Awoken Coelacanth", 6,
        "В Аз-Кахете брось в воду подряд 10 × {item:220139}. Дождись эффекта {spell:456595} и забрасывай удочку в открытую воду за пределами косяков. Для этой зоны рекомендуется навык рыбной ловли Каз Алгара 375 с бонусами.",
        "In Azj-Kahet, throw 10 × {item:220139} back into the water in succession. Wait for {spell:456595}, then cast into open water outside pools. A Khaz Algar Fishing skill of 375 including bonuses is recommended here.")
    sections[#sections + 1] = { title = "Награда", englishTitle = "Reward", completionMount = 2188,
        text = "Вернись к {npc:1} {point:1} с тремя трофеями. Если {spell:456024} уже закончился, в следующую субботу снова возьми задание и долови недостающие виды. Прогресс {achievement:40539} сохраняется на весь отряд. Награда за 20 видов — {mount:2188}.",
        englishText = "Return to {npc:1} {point:1} with the three trophies. If {spell:456024} has expired, take the quest again next Saturday and catch the missing species. Your Warband keeps its progress on {achievement:40539}. All 20 species earn you {mount:2188}." }
    atlas.mountGuides[2188] = { spell = 448850, points = points, sections = sections }
end

-- https://worldofwarcraft.blizzard.com/en-us/news/24226324
-- https://www.wowhead.com/guide/the-war-within/ecological-succession-unlocking-rewards
-- https://www.wowhead.com/ru/achievement=41808
-- https://www.wowhead.com/achievement=41811/ecological-stability
-- https://www.wowhead.com/quest=88976/the-hope-of-karesh
-- https://www.wowhead.com/quest=85460/ecological-succession
-- https://warcraft.wiki.gg/wiki/Wriggling_Pinnacle_Cache
do
    local points = {
        { map = 2472, x = .394, y = .242, npc = 238212, boss = "Ом'талад", englishBoss = "Om'talad",
            npcName = "Ом'талад", englishNpcName = "Om'talad" },
        { map = 2371, x = .759, y = .342, npc = 231820, boss = "Ве'нари", englishBoss = "Ve'nari",
            npcName = "Ве'нари", englishNpcName = "Ve'nari", place = "К'ареш · Оазис", englishPlace = "K'aresh · The Oasis" },
        { map = 2371, x = .7298, y = .3672, boss = "Место для нового улья", englishBoss = "New hive site",
            place = "К'ареш · Оазис", englishPlace = "K'aresh · The Oasis" },
        { map = 2371, x = .759, y = .341, boss = "Пульт «Оазиса»", englishBoss = "The Oasis Console",
            place = "К'ареш · Оазис", englishPlace = "K'aresh · The Oasis" },
    }

    local unlockOasis = { title = "Открой Оазис", englishTitle = "Unlock the Oasis",
        liveProgress = true, completionFlag = { id = 87340 },
        text = "Если ещё не начал кампанию К'ареша, возьми {quest:84956} в Дорногале. Пройди четвёртую главу до {quest:85037}. В Тазавеше у таверны найди {npc:1} и возьми {quest:87290}. Лети к {npc:2} в Оазис {point:2} и пройди вступление до {quest:87340}.",
        englishText = "If you haven't started the K'aresh campaign, pick up {quest:84956} in Dornogal. Finish chapter four through {quest:85037}. Get {quest:87290} from {npc:1} near the inn in outdoor Tazavesh {point:1}. Fly to {npc:2} in the Oasis {point:2} and finish the introduction through {quest:87340}." }

    local introduceBees = { title = "Засели Оазис пчёлами", englishTitle = "Bring bees to the Oasis",
        liveProgress = true, completionFlag = { id = 85262 },
        text = "Начни {quest:85075} в Оазисе {point:2}. Пройди цепочку «Дела пчелиные», чтобы привезти медоносных пчёл и пригласить ботаника. В финале {quest:85262} помоги матке устроить новый улей {point:3}. После этого в Оазисе появится {quest:85460}.",
        englishText = "Start {quest:85075} in the Oasis {point:2}. Follow The Bees Knees to bring back honey bees and recruit a botanist. Finish {quest:85262} by helping the queen find a new hive site {point:3}. This unlocks {quest:85460} in the Oasis." }

    atlas.mountGuides[2505] = { spell = 1221132, points = points,
        sections = {
            unlockOasis,
            introduceBees,
            { title = "Засели Оазис остальными видами", englishTitle = "Introduce the remaining species",
                completionAchievement = 41808,
                text = "Продолжай сюжет у команды Оазиса {point:2} тем же персонажем. Для {achievement:41808} пройди все восемь сюжетов: «Дела пчелиные», «Скитающийся дракон», «Лисицы-плясуньи», «Крошки-букашки», «Солнечные скаты», «Эрнестуэевы потребности», «К'аррухнуть камнем» и «Змеящиеся змейки». Если журнал просит вернуться позже, проверь Оазис после обновления заданий.",
                englishText = "Keep doing the Oasis story quests with the same character {point:2}. Finish all eight storylines for {achievement:41808}: The Bees Knees, Roaming Free, Fox-strut, Lil' Lapbugs, Rays of Sunshine, Nesingwary Necessities, Hard K'arroc, and A Slither of Snakes. If the quest log asks you to return later, check the Oasis after the quests rotate." },
            { title = "Стабилизируй экосистему", englishTitle = "Stabilize the ecosystem",
                completionAchievement = 41811,
                text = "Делай синие повторяемые задания специалистов для каждого из семи видов. Прогресс общий на отряд: те же задания можно выполнить другими персонажами. У пульта «Оазиса» {point:4} проверяй, какие популяции стали основой экосистемы. Когда все семь зачтены в {achievement:41811}, возвращайся к {npc:2}.",
                englishText = "Do the experts' blue repeatable quests for each of the seven species. Progress is shared across your Warband, so you can do the same quests on alts. Check which populations have become foundation species at the Oasis Console {point:4}. Return to {npc:2} once all seven are credited in {achievement:41811}." },
            { title = "Получи к'арруха", englishTitle = "Claim the k'arroc", completionFlag = { id = 88976, point = 2 },
                text = "После сюжетной ветки змей сдай {quest:88974}. На том же персонаже возьми {quest:88976} у {npc:2} {point:2}. Поговори с {npcID:235353}, {npcID:232385}, {npcID:234316}, {npcID:230736} и {npcID:231820}. Награда за задание — {item:242713}.",
                englishText = "Finish {quest:88974} after the snake storyline. On that same character, take {quest:88976} from {npc:2} {point:2}. Speak to {npcID:235353}, {npcID:232385}, {npcID:234316}, {npcID:230736}, and {npcID:231820}. Turn in the quest to receive the {item:242713}." },
        },
    }

    atlas.mountGuides[2561] = { spell = 1233561, points = points,
        sections = {
            unlockOasis,
            introduceBees,
            { title = "Заполни недельную шкалу", englishTitle = "Fill the weekly progress bar",
                liveProgress = true, completionFlag = { id = 85460, weeklyFlag = 85460 },
                text = "Заполни шкалу {quest:85460} в Оазисе. Бери синие задания у пульта {point:4}, например {quest:90545}, если она доступна. Во время вторжения {npcID:231229} может оставить {item:232467}. Сдай {quest:85722} у {npc:2} и получишь 20% прогресса. Остаток добери на месте: вылови {item:241353}, разровняй {object:487199}, собери данные у {npcID:233187} или полей цветы из {item:236641}.",
                englishText = "Fill the {quest:85460} bar in the Oasis. Take blue quests by the console {point:4}, such as {quest:90545} when available. If {npcID:231229} drops {item:232467}, turn in {quest:85722} to {npc:2} for 20% progress. To finish, fish up {item:241353}, level {object:487199}, collect data from a {npcID:233187}, or water flowers with a {item:236641}." },
            { title = "Получи сланцеспина из тайника", englishTitle = "Get the slateback from the cache",
                completionMount = 2561,
                text = "За заполнение шкалы {quest:85460} получишь {item:245611}. Шанс на {item:242734} есть в первом тайнике недели на весь отряд. Если маунт не выпал, повтори после недельного сброса.",
                englishText = "At 100%, {quest:85460} awards a {item:245611}. The first cache your Warband opens each week has a chance to contain the {item:242734}. Try again after the weekly reset if it doesn't drop." },
        },
    }
end

-- https://www.method.gg/guides/mounts/translocated-gorger-mount-guide
-- https://www.wowhead.com/guide/the-war-within/karesh-zone-unlocking-flying-treasures
-- https://www.wowhead.com/quest=84957/return-to-the-veiled-market
-- https://warcraft.wiki.gg/wiki/Devoured_Energy-Pod
-- https://github.com/kemayo/wow-handynotes-warwithin/blob/a71c395a639864298b9d921f96cef1e6e36196fb/zones/Karesh.lua
local gorgerCollection = { completionMount = 2602 }
local function gorgerAssembled()
    return atlas.hasBagItem(246159) or atlas.progressGuideSectionCompleted(gorgerCollection)
end

atlas.mountGuides[2602] = { spell = 1241070,
    points = {
        { map = 2371, x = .7179, y = .2823, npc = 231229, boss = "Коргот Ненасытный", englishBoss = "Korgoth the Hungerer",
            npcName = "Коргот Ненасытный", englishNpcName = "Korgoth the Hungerer", place = "К'ареш · Оазис", englishPlace = "K'aresh · The Oasis" },
        { map = 2371, x = .5055, y = .5406, npc = 234970, boss = "Гнев Миазмов", englishBoss = "Miasmawrath",
            npcName = "Гнев Миазмов", englishNpcName = "Miasmawrath", place = "К'ареш · Заповедник «Примас»", englishPlace = "K'aresh · Eco-Dome Primus" },
        { map = 2371, x = .4938, y = .6418, npc = 235087, boss = "Жнец", englishBoss = "The Harvester",
            npcName = "Жнец", englishNpcName = "The Harvester", place = "К'ареш · Атриум", englishPlace = "K'aresh · The Atrium" },
        { map = 2472, x = .2755, y = .7044, npc = 235104, boss = "Стенокрушитель", englishBoss = "The Wallbreaker",
            npcName = "Стенокрушитель", englishNpcName = "The Wallbreaker" },
    },
    sections = {
        { title = "Открой К'ареш", englishTitle = "Unlock K'aresh",
            account = true, completionFlag = { id = 84957 },
            text = "Если К'ареш ещё закрыт, начни с {quest:84956} в Дорногале и сдай {quest:84957} в Тазавеше. Нападения идут по кругу: Оазис, заповедник «Примас», Атриум, Тазавеш. Ищи значок на карте и сообщение в чате. Убивай пожирателей до заполнения шкалы, затем победи босса и забери {item:246240}. После победы отметка этого нападения может исчезнуть до сброса.",
            englishText = "If K'aresh is still locked, start with {quest:84956} in Dornogal and turn in {quest:84957} in Tazavesh. Attacks rotate through the Oasis, Eco-Dome Primus, the Atrium, and Tazavesh. Watch for the map icon and zone-wide alert. Kill devourers to fill the bar, then defeat the boss and loot a {item:246240}. Its map icon may disappear after your kill until the reset." },
        { title = "Отбей нападение на Оазис", englishTitle = "Defend the Oasis",
            account = true, liveProgress = true, completionFlag = { id = 84993, weeklyFlag = 84993 },
            text = "На северо-западном краю Оазиса в конце {quest:84993} появится {npc:1}. Забери {item:246240}.",
            englishText = "At the northwest edge of the Oasis, {npc:1} spawns at the end of {quest:84993}. Loot the {item:246240}." },
        { title = "Отбей нападение на Примас", englishTitle = "Defend Eco-Dome Primus",
            account = true, liveProgress = true, completionFlag = { id = 86447, weeklyFlag = 86447 },
            text = "У заповедника «Примас» в конце {quest:86447} появится {npc:2}. Забери {item:246240}.",
            englishText = "At Eco-Dome Primus, {npc:2} spawns at the end of {quest:86447}. Loot the {item:246240}." },
        { title = "Отбей нападение на Атриум", englishTitle = "Defend the Atrium",
            account = true, liveProgress = true, completionFlag = { id = 86464, weeklyFlag = 86464 },
            text = "На краю Атриума в конце {quest:86464} появится {npc:3}. Забери {item:246240}.",
            englishText = "At the edge of the Atrium, {npc:3} spawns at the end of {quest:86464}. Loot the {item:246240}." },
        { title = "Отбей нападение на Тазавеш", englishTitle = "Defend Tazavesh",
            account = true, liveProgress = true, completionFlag = { id = 86465, weeklyFlag = 86465 },
            text = "У западных стен открытого Тазавеша в конце {quest:86465} появится {npc:4}. Забери {item:246240}.",
            englishText = "By the western walls in outdoor Tazavesh, {npc:4} spawns at the end of {quest:86465}. Loot the {item:246240}." },
        { title = "Собери 20 капсул", englishTitle = "Collect 20 pods", liveProgress = true,
            countComplete = function() return atlas.hasBagItem(246240, 20) or gorgerAssembled() end,
            text = "Каждый босс даёт одну {item:246240} в неделю на весь отряд. Максимум — четыре за неделю, поэтому на 20 капсул уйдёт не меньше пяти недель. Сложи капсулы у одного персонажа. Их можно передавать внутри отряда.",
            englishText = "Each boss gives one {item:246240} per week across your Warband. With a weekly limit of four, collecting all 20 takes at least five weeks. Transfer the Warbound pods to one character." },
        { title = "Объедини капсулы", englishTitle = "Combine the pods", liveProgress = true, countComplete = gorgerAssembled,
            text = "Объедини 20 × {item:246240}, чтобы получить {item:246159}.",
            englishText = "Combine 20 × {item:246240} to obtain the {item:246159}." },
    },
}

-- https://www.wowhead.com/guide/the-war-within/phase-diving-unlock-rewards
-- https://www.wowhead.com/guide/the-war-within/reshii-wraps-artifact-cloak-unlock-upgrade
-- https://warcraft.wiki.gg/wiki/The_Untethered_Horror
-- https://wowvendor.com/media/wow/phase-diving-guide/
do
    local hashim = { map = 2371, x = .503, y = .363, npc = 241588, boss = "Хашим", englishBoss = "Hashim",
        npcName = "Хашим", englishNpcName = "Hashim" }
    local shadanis = { map = 2371, x = .749, y = .311, npc = 241601, boss = "Шад'анис", englishBoss = "Shad'anis",
        npcName = "Шад'анис", englishNpcName = "Shad'anis", place = "К'ареш · Оазис", englishPlace = "K'aresh · The Oasis" }
    local phaseUnlock = {
        title = "Открой фазовый переход", englishTitle = "Unlock Phase Diving",
        liveProgress = true, completionStep = { 89345, 90938 },
        text = "Начни {quest:84956} в Дорногале. Пройди кампанию К'ареша до {quest:84910} и надень {item:235499}. В Оазисе возьми {quest:89380} у {npc:1}. Продолжай до {quest:89345} на уступе Зо'Шуул.\nЕсли на другом персонаже доступен пропуск кампании, используй его в Тазавеше после {quest:84957}. Забери {item:235499} у {npc:2} по заданию {quest:90938} и надень их.",
        englishText = "Start {quest:84956} in Dornogal. Follow the K'aresh campaign through {quest:84910} and equip the {item:235499}. Take {quest:89380} from {npc:1} in the Oasis. Continue through {quest:89345} at Overlook Zo'Shuul.\nIf the campaign skip is available on an alt, use it in Tazavesh after {quest:84957}. Get the {item:235499} from {npc:2} in {quest:90938} and equip them.",
    }

    -- https://news.blizzard.com/en-gb/article/24227050/get-your-reshii-wraps-go-phase-diving-and-more
    -- https://www.wowhead.com/news/untethered-coin-mounts-twelve-days-of-mounts-day-10-379750
    -- https://www.wowhead.com/quest=91093/more-than-just-a-phase
    -- https://www.wowhead.com/item=242717/lavender-karroc
    -- https://www.wowhead.com/item=242730/acidic-void-creeper
    local vendorPoints = {
        shadanis, hashim,
        { map = 2371, x = .5038, y = .3627, npc = 241624, boss = "Шад'анис", englishBoss = "Shad'anis",
            npcName = "Шад'анис", englishNpcName = "Shad'anis" },
        { map = 2371, x = .504, y = .364, boss = "Фазовый проводник на уступе Зо'Шуул", englishBoss = "Overlook Zo'Shuul Phase Conduit" },
        { map = 2472, x = .487, y = .577, npc = 238255, boss = "Констебль Зо'ардаз", englishBoss = "Constable Zo'ardaz",
            npcName = "Констебль Зо'ардаз", englishNpcName = "Constable Zo'ardaz" },
    }

    local function phaseVendorGuide(mount, spell, item, cost)
        return { spell = spell, points = vendorPoints,
            sections = {
                phaseUnlock,
                { title = "Накопи монеты", englishTitle = "Save up coins", point = 4,
                    liveProgress = true, completionCurrency = { id = 3303, amount = cost },
                    text = ("Возьми {quest:91093} у {npc:3} {point:3} или у {npc:5} {point:5}. Используй фазовый проводник {point:4}. Пока действует {spell:1214374}, убивай противников, открывай сокровища или выполняй локальные задания. За сдачу задания дают 7 × {currency:3303} раз в неделю на отряд. Для покупки нужно %d × {currency:3303}. На обоих маунтов понадобится 17."):format(cost),
                    englishText = ("Pick up {quest:91093} from {npc:3} {point:3} or {npc:5} {point:5}. Use the Phase Conduit {point:4}. While {spell:1214374}, kill enemies, loot treasures, or complete world quests. Turning in the quest grants 7 × {currency:3303} per week per Warband. Save %d × {currency:3303} for this mount, or 17 for both."):format(cost) },
                { title = "Купи маунта", englishTitle = "Buy the mount", point = 3, completionMount = mount,
                    text = ("На уступе Зо'Шуул сними эффект {spell:1214374}, если он ещё действует. У {npc:3} {point:3} купи {item:%d} за %d × {currency:3303}."):format(item, cost),
                    englishText = ("At Overlook Zo'Shuul, remove the {spell:1214374} buff if it is still active. Buy {item:%d} for %d × {currency:3303} from {npc:3} {point:3}."):format(item, cost) },
            },
        }
    end

    atlas.mountGuides[2552] = phaseVendorGuide(2552, 1233518, 242717, 10)
    atlas.mountGuides[2557] = phaseVendorGuide(2557, 1233547, 242730, 7)

    -- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/karesh.lua
    -- https://www.wowhead.com/npc=232195/urmag
    -- https://www.method.gg/guides/mounts/pearlescent-krolusk-mount-guide
    atlas.mountGuides[2601] = { spell = 1240632,
        points = {
            shadanis, hashim,
            { map = 2371, x = .654, y = .479, boss = "Фазовый проводник у реки Лунналл", englishBoss = "Lunnall River Phase Conduit" },
            { map = 2371, x = .7014, y = .4983, npc = 232195, boss = "Урмаг", englishBoss = "Urmag",
                npcName = "Урмаг", englishNpcName = "Urmag" },
        },
        sections = {
            phaseUnlock,
            { title = "Подойди к Урмагу с запада", englishTitle = "Approach Urmag from the west", point = 3,
                text = "Воспользуйся фазовым проводником у реки Лунналл {point:3}. С эффектом {spell:1214374} иди на восток к {npc:4} {point:4}. Он патрулирует рядом с мировым боссом. Если не получается взять Урмага в цель, дождись, пока он отойдёт от мирового босса.",
                englishText = "Use the Phase Conduit by the Lunnall River {point:3}. While {spell:1214374}, head east to {npc:4} {point:4}. He patrols near the world boss. If you cannot target Urmag, wait until he moves away from the world boss." },
            { title = "Используй дневную попытку", englishTitle = "Make your daily attempt",
                point = 4, liveProgress = true, countComplete = function() return atlas.questProgressStepCompleted(90593) end,
                text = "Победи {npc:4} {point:4} в фазе {spell:1214374} и забери добычу с шансом на {item:246067}. Новая попытка доступна каждому персонажу после ежедневного сброса.",
                englishText = "Defeat {npc:4} {point:4} while {spell:1214374} and loot him for a chance at the {item:246067}. Each character gets a new attempt after the daily reset." },
        },
    }

    -- https://www.wowhead.com/news/how-to-obtain-the-sthaarbs-last-lunch-mount-in-patch-11-2-378087
    -- https://www.wowhead.com/npc=234845/sthaarbs
    -- https://www.wowhead.com/spell=1242221/phase-warp
    atlas.mountGuides[2603] = { spell = 1241076,
        points = {
            shadanis, hashim,
            { map = 2371, x = .7588, y = .3306, boss = "Фазовый проводник в Оазисе", englishBoss = "The Oasis Phase Conduit" },
            { map = 2371, x = .7581, y = .3291, boss = "Портал на платформы", englishBoss = "Portal to the platforms" },
            { map = 2371, x = .7404, y = .3254, npc = 234845, boss = "Стаарбс", englishBoss = "Sthaarbs",
                npcName = "Стаарбс", englishNpcName = "Sthaarbs" },
        },
        sections = {
            phaseUnlock,
            { title = "Поднимись на платформы", englishTitle = "Reach the platforms", point = 4,
                text = "В Оазисе воспользуйся фазовым проводником {point:3}. Под эффектом {spell:1214374} подойди к порталу слева от проводника {point:4}. У портала нажми дополнительную кнопку {spell:1242221}. Она перенесёт тебя на одну из четырёх платформ. Если {npc:5} ещё не появился, проверь значок редкого противника на карте. Обычно он возвращается примерно через час, иногда дольше.",
                englishText = "Use the Phase Conduit in the Oasis {point:3}. While {spell:1214374}, approach the portal just left of the conduit {point:4}. Press the {spell:1242221} extra action button at the portal to reach one of four platforms. If {npc:5} has yet to spawn, watch for the rare icon on the map. He usually respawns in about an hour, sometimes longer." },
            { title = "Используй недельную попытку", englishTitle = "Make your weekly attempt",
                point = 5, liveProgress = true, completionFlag = { id = 91293, weeklyFlag = 91293 },
                text = "Сражайся с {npc:5} {point:5} на платформе. Когда он направит на неё {spell:1243668}, наступи на вихрь у края, чтобы перейти на соседнюю платформу. После победы спустись и забери добычу с шансом на {item:246160}. Новая попытка доступна каждому персонажу после еженедельного сброса.",
                englishText = "Fight {npc:5} {point:5} from a platform. When he aims {spell:1243668} at it, step on a swirl at the edge to move to a neighboring platform. After the kill, land and loot him for a chance at {item:246160}. Each character gets a new attempt after the weekly reset." },
        },
    }

    -- https://www.wowhead.com/achievement=61017/phase-lost-and-found
    -- https://www.wowhead.com/item=250295/phase-lost-claw
    -- https://warcraft.wiki.gg/wiki/Phase_Diving
    -- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/karesh.lua
    atlas.mountGuides[2655] = { spell = 1250578,
        points = {
            shadanis, hashim,
            { map = 2371, x = .5040, y = .3640, boss = "Фазовый проводник у Хашима", englishBoss = "Phase Conduit near Hashim" },
            { map = 2371, x = .5380, y = .6360, boss = "Фазовый проводник на западе", englishBoss = "Western Phase Conduit" },
            { map = 2371, x = .5432, y = .6317, boss = "Фазовая сфера", englishBoss = "Phase Orb" },
            { map = 2371, x = .5491, y = .6381, boss = "Фазовая сфера", englishBoss = "Phase Orb" },
            { map = 2371, x = .5217, y = .6488, boss = "Фазовая сфера", englishBoss = "Phase Orb" },
            { map = 2371, x = .5117, y = .6774, boss = "Фазовая сфера", englishBoss = "Phase Orb" },
            { map = 2371, x = .5102, y = .6912, boss = "Фазовая сфера", englishBoss = "Phase Orb" },
        },
        sections = {
            phaseUnlock,
            { title = "Открой фазовые сферы", englishTitle = "Unlock Phase Orbs", liveProgress = true,
                countComplete = function()
                    if not (C_Traits and C_Traits.GetConfigIDByTreeID and C_Traits.GetNodeInfo) then return end
                    local ok, config = pcall(C_Traits.GetConfigIDByTreeID, 1115)
                    if not ok or (issecretvalue and issecretvalue(config)) or not config then return end
                    local loaded, node = pcall(C_Traits.GetNodeInfo, config, 105872)
                    if not loaded or (issecretvalue and issecretvalue(node)) or not node then return end
                    local rank = node.ranksPurchased
                    if not (issecretvalue and issecretvalue(rank)) and type(rank) == "number" then return rank > 0 end
                end,
                text = "У {npc:2} {point:2} улучши {item:235499} до 3-го ранга за {currency:3278}, по 3 нити за улучшение. Талант «Тайны глубин» открывает сферы в мире. Если не хватает нитей, пройди вылазки или выполни ордер. На 4-м ранге «Сферы могущества» позволяют ездить верхом во время {spell:1214374:Фазового перехода} и иногда получать сферы за убийство врагов.",
                englishText = "Spend {currency:3278} with {npc:2} {point:2} to raise {item:235499} to rank 3, at 3 strands per upgrade. Secrets of the Depths unlocks orbs in the world. Run delves or complete a Warrant if you need more strands. At rank 4, Orbs of Power lets you mount during {spell:1214374} and gives defeated enemies a chance to spawn orbs." },
            { title = "Собери недостающие облики", englishTitle = "Collect the missing appearances", completionAchievement = 61017,
                text = "Войди в {spell:1214374} на проводнике {point:3}, затем переместись к западному проводнику {point:4}. Проверь точки сфер по пути {point:5} {point:6} {point:7} {point:8} {point:9} и возвращайся к проводнику. Пробегай сквозь фиолетовые сферы и изучай полученные облики. Вместо облика могут попасться {item:250305}. Недостающие облики проверь в достижении {achievement:61017}. Среди 28 необходимых обликов есть и {item:250295}. Награда — {item:250240}.",
                englishText = "Enter {spell:1214374} at the conduit {point:3}, then teleport to the western conduit {point:4}. Check the orb spots in order {point:5} {point:6} {point:7} {point:8} {point:9} and loop back to the conduit. Run through purple orbs and learn any appearances you receive. An orb may give {item:250305} instead. Check {achievement:61017} for missing appearances. All 28 appearances, including the {item:250295}, are required for the {item:250240}." },
        },
    }
end

-- https://www.wowhead.com/achievement=41980/vigilante
-- https://www.wowhead.com/quest=87344/a-key-threat
-- https://warcraft.wiki.gg/wiki/A_Key_Threat
-- https://www.method.gg/guides/mounts/terror-of-the-night-mount-guide
-- https://www.wowhead.com/guide/the-war-within/karesh-rares-and-treasures
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/karesh.lua
atlas.mountGuides[2511] = { spell = 1223191,
    points = {
        { map = 2472, x = .4870, y = .5770, npc = 238255, npcName = "Констебль Зо'ардаз", englishNpcName = "Constable Zo'ardaz", boss = "Доска ордеров", englishBoss = "Warrant board", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .3505, y = .3647, npc = 241956, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .7113, y = .5712, npc = 238540, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2371, x = .4915, y = .2824, npc = 238144 },
        { map = 2472, x = .3115, y = .5818, npc = 238384, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2371, x = .4250, y = .5755, npc = 241920 },
        { map = 2371, x = .4844, y = .1696, npc = 238536 },
    },
    sections = {
        { title = "Открой ордера и выполни первый", englishTitle = "Unlock Warrants and complete your first", completionFlag = { id = 87344 },
            text = "Заверши первую главу кампании до {quest:84967}, достигни 3-го уровня известности у Концерна К'ареша и пройди обучение до {quest:89345}. В открытом {zone:2472:Тазавеше} возьми {quest:87344} у {npc:1} и проверь доску за ним {point:1}. После еженедельного сброса на доске доступен один из шести ордеров, цель может повториться. Пройди три поручения ордера, получи предмет для вызова и выполни задание на устранение. Если нужного ордера нет, предмет для вызова можно поискать на аукционе. После первого устранения сдай {quest:87344}.",
            englishText = "Complete chapter one through {quest:84967}, reach Renown 3 with the K'aresh Trust and finish the tutorial through {quest:89345}. In outdoor {zone:2472}, take {quest:87344} from {npc:1} and check the board behind him {point:1}. The board offers one of six Warrants after the weekly reset, and a target can repeat. Finish its three follow-up quests to earn the summoning item, then complete the elimination quest. If the Warrant you need is unavailable, look for its summoning item on the Auction House. Turn in {quest:87344} after your first elimination." },
        { title = "Торговец чарами Со'зер", englishTitle = "Arcana-Monger So'zer", completionCriterion = { achievement = 41980, id = 104424 },
            text = "Возьми {quest:89490} или купи {item:239314}. Приманка запускает {quest:90127}. На верхнем этаже здания вызови {npc:2}, победи и сдай задание.",
            englishText = "Take {quest:89490} or buy an {item:239314}. The lure starts {quest:90127}. Summon {npc:2} on the top floor of the building, defeat him, and turn in the quest." },
        { title = "Корчеватель (Землерой)", englishTitle = "Grubber", completionCriterion = { achievement = 41980, id = 104425 },
            text = "Возьми {quest:87405} или купи {item:236967}. Приманка запускает {quest:90126}. Вызови {npc:3} у метки {point:3}, победи и сдай задание.",
            englishText = "Take {quest:87405} or buy a {item:236967}. The lure starts {quest:90126}. Summon {npc:3} at {point:3}, defeat it, and turn in the quest." },
        { title = "Пульсодроб", englishTitle = "Shatterpulse", completionCriterion = { achievement = 41980, id = 104427 },
            text = "Возьми {quest:87001} или купи {item:236353}. Ключ запускает {quest:90124}. Вызови {npc:4} у метки {point:4}, победи и сдай задание.",
            englishText = "Take {quest:87001} or buy a {item:236353}. The key starts {quest:90124}. Summon {npc:4} at {point:4}, defeat it, and turn in the quest." },
        { title = "Зи'вокс Порочный", englishTitle = "Xy'vox the Twisted", completionCriterion = { achievement = 41980, id = 104429 },
            text = "Возьми {quest:87345} или купи {item:236753}. Глушитель запускает {quest:90122}. Вызови {npc:5} у метки {point:5}, победи и сдай задание.",
            englishText = "Take {quest:87345} or buy a {item:236753}. The dampener starts {quest:90122}. Summon {npc:5} at {point:5}, defeat him, and turn in the quest." },
        { title = "Лиловый Торф", englishTitle = "Purple Peat", completionCriterion = { achievement = 41980, id = 104426 },
            text = "Возьми {quest:87546} или купи {item:239276}. Ключ запускает {quest:90125}. Вызови {npc:6} у метки {point:6}, победи и сдай задание.",
            englishText = "Take {quest:87546} or buy a {item:239276}. The key starts {quest:90125}. Summon {npc:6} at {point:6}, defeat it, and turn in the quest." },
        { title = "Пустогибель", englishTitle = "Hollowbane", completionCriterion = { achievement = 41980, id = 104428 },
            text = "Возьми {quest:87343} или купи {item:236957}. Ключ запускает {quest:90123}. Вызови {npc:7} у метки {point:7}, победи и сдай задание.",
            englishText = "Take {quest:87343} or buy a {item:236957}. The key starts {quest:90123}. Summon {npc:7} at {point:7}, defeat it, and turn in the quest." },
        { title = "Забери награду", englishTitle = "Claim the reward", completionMount = 2511,
            text = "Проверь, что в достижении {achievement:41980} отмечены все шесть целей. Забери {item:237485} из почты.",
            englishText = "Check that all six targets are marked in {achievement:41980}. Collect {item:237485} from your mailbox." },
    },
}

-- https://warcraft-secrets.com/guides/nazjatar-blood-serpent
-- https://www.wowhead.com/item=161479/nazjatar-blood-serpent
atlas.mountGuides[1057] = { spell = 275623,
    points = {
        { map = 942, x = .736, y = .233, boss = "Вход за водопадом", englishBoss = "Cave behind the waterfall" },
        { map = 942, x = .746, y = .218, boss = "Алтарь Бездны", englishBoss = "Altar of the Abyss" },
        { map = 942, x = .466, y = .362, boss = "Вход в Солекаменную шахту", englishBoss = "Saltstone Mine entrance" },
        { map = 942, x = .451, y = .368, npc = 140474, boss = "Служитель глубин", englishBoss = "Adherent of the Abyss" },
    },
    sections = {
        { title = "Собери 20 осколков", englishTitle = "Gather 20 fragments",
            text = "Собери 20 × {item:161344}. Они изредка выпадают с противников Кул-Тираса и Зандалара. Попробуй поохотиться на наг на побережье Долины Штормов или купи осколки на аукционе.",
            englishText = "Gather 20 × {item:161344}. Enemies in Kul Tiras and Zandalar have a chance to drop them. Try the naga along the Stormsong Valley coast, or buy the fragments from the Auction House." },
        { title = "Собери сущность у алтаря", englishTitle = "Combine the fragments at the altar",
            text = "В Долине Штормов пройди за водопад {point:1} к алтарю в глубине пещеры {point:2}. Рядом с алтарём используй {item:161344}. Из 20 осколков получится {item:161345}.",
            englishText = "Go behind the Stormsong Valley waterfall {point:1} and reach the Altar of the Abyss at the back of the cave {point:2}. Use an {item:161344} beside the altar. This combines 20 fragments into the {item:161345}." },
        { title = "Призови служителя глубин", englishTitle = "Summon the Adherent of the Abyss", completionMount = 1057,
            text = "Войди в Солекаменную шахту {point:3}. Твой ориентир внизу — {object:292828} {point:4}. Используй рядом с ним {item:161345}. Появится {npcID:140474}. Победи его. Награду {item:161479} получает только тот, кто сам призвал служителя.",
            englishText = "Enter Saltstone Mine {point:3}. Head down to the {object:292828} {point:4} and use the {item:161345} beside it. Defeat the {npcID:140474}. The {item:161479} is guaranteed for the player who summoned him." },
    },
}

-- https://www.wowhead.com/guide/s-e-l-f-i-e-cameras-and-the-field-photographer-achievement-2963
-- https://www.wowhead.com/news/fabious-mount-solved-selfie-picture-required-292687
-- https://www.wowhead.com/guide/hidden-secrets-of-kul-tiras
atlas.mountGuides[1258] = { spell = 300150,
    points = {
        { map = 84, x = .613, y = .227, npc = 16908, faction = "Alliance", boss = "Ариэль Ультравспышка", englishBoss = "Arielle Snapflash",
            npcName = "Ариэль Ультравспышка", englishNpcName = "Arielle Snapflash" },
        { map = 85, x = .346, y = .708, npc = 16926, faction = "Horde", boss = "Вивика Суперкадр", englishBoss = "Vivica Starshot",
            npcName = "Вивика Суперкадр", englishNpcName = "Vivica Starshot" },
        { map = 1355, x = .256, y = .293, npc = 65090, kind = "sighting", boss = "Поиск Чуднего · запад", englishBoss = "Fabious sighting · west" },
        { map = 1355, x = .385, y = .100, npc = 65090, kind = "sighting", boss = "Поиск Чуднего · север", englishBoss = "Fabious sighting · north" },
        { map = 1355, x = .780, y = .529, npc = 65090, kind = "sighting", boss = "Поиск Чуднего · восток", englishBoss = "Fabious sighting · east" },
        { map = 1355, x = .475, y = .830, npc = 65090, kind = "sighting", boss = "Поиск Чуднего · юг", englishBoss = "Fabious sighting · south" },
    },
    sections = {
        { title = "Подготовь селфи-камеру", englishTitle = "Get a S.E.L.F.I.E. Camera", completionStep = { 32470, 32471 },
            text = "Подойдёт {item:122637} или {item:122674}. Если камеры ещё нет, выполни задание своей фракции.\n{side:Alliance} {npc:1} в Штормграде {point:1} — {quest:32470}\n{side:Horde} {npc:2} в Оргриммаре {point:2} — {quest:32471}",
            englishText = "Either the {item:122637} or the {item:122674} works. If you have neither camera, do your faction's quest.\n{side:Alliance} {npc:1} in Stormwind {point:1} — {quest:32470}\n{side:Horde} {npc:2} in Orgrimmar {point:2} — {quest:32471}" },
        { title = "Найди Чуднего в Назжатаре", englishTitle = "Find Fabious in Nazjatar",
            text = "{npcID:65090} появляется ненадолго и движется вдоль берега. Проверь четыре района: запад у Деревни Кровавого Плавника {point:3}, север {point:4}, восток {point:5} и юг {point:6}. Держи камеру готовой к съёмке.",
            englishText = "{npcID:65090} appears briefly and moves along the shore. Check the west at Bloodfin Village {point:3}, the north by Chitterspine Caverns {point:4}, the east near Drowned Market {point:5}, and the south at Tide's Fall {point:6}. Have your camera ready." },
        { title = "Сделай снимок", englishTitle = "Take a selfie", completionMount = 1258,
            text = "Когда {npcID:65090} проплывёт рядом, используй {item:122637} или {item:122674}. Поймай его в кадр и нажми кнопку съёмки. Каждый игрок может сделать свой снимок и получить {item:169201}.",
            englishText = "Get close to {npcID:65090} and use the {item:122637} or {item:122674}. Frame Fabious and use the shutter button in camera mode. Each player can take their own photo to receive {item:169201}." },
    },
}

-- https://www.wowhead.com/guide/visions-of-nzoth-introduction-questline-horrific-visions-assaults
-- https://www.wowhead.com/npc=163463/zidormi
-- https://warcraft.wiki.gg/wiki/Zan-Tien_Lasso
-- https://www.warcraftmounts.com/mounts/ivorycloudserpent.php
atlas.mountGuides[1311] = { spell = 315014,
    points = {
        { map = 1530, x = .810, y = .296, npc = 163463, boss = "Зидорми", englishBoss = "Zidormi",
            npcName = "Зидорми", englishNpcName = "Zidormi" },
        { map = 1530, x = .270, y = .550, npc = 163042, kind = "sighting", boss = "Перехват облачного змея", englishBoss = "Intercept the cloud serpent" },
    },
    sections = {
        { title = "Открой нападения в Доле", englishTitle = "Unlock assaults in the Vale", completionFlag = { id = 58737 },
            text = "Для этого маршрута нужен Вечноцветущий дол времён «Видений Н'Зота». Если нападения ещё закрыты, пройди вступительную цепочку кампании до {quest:58737}. Если Дол показан в старой фазе, поговори с {npc:1} на верхней террасе у дворца Могу'шан и вернись во время нападений.",
            englishText = "Use the Visions of N'Zoth phase of the Vale of Eternal Blossoms. If assaults are still locked, follow the campaign through {quest:58737}. If the Vale is in its earlier phase, talk to {npc:1} on the upper terrace by Mogu'shan Palace to return to the assault phase." },
        { title = "Добудь лассо", englishTitle = "Loot the lasso",
            text = "Убивай могу в той же фазе Дола, пока не выпадет {item:174927}. Во время {quest:57008} на западе зоны проще найти много подходящих противников.",
            englishText = "Kill mogu in the same version of the Vale until you loot a {item:174927}. When {quest:57008} is active in the west, more suitable enemies are available." },
        { title = "Перехвати змея", englishTitle = "Intercept the serpent", completionMount = 1311,
            text = "{npcID:163042} появляется только во время {quest:57008}. Жди у точки появления {point:2} выше верхушек деревьев. Змей быстро облетает Дол по часовой стрелке. Когда он окажется рядом, выбери его, остановись в воздухе и примени {item:174927}. Успешный захват даёт {item:174752}.",
            englishText = "The {npcID:163042} appears only during {quest:57008}. Wait above the treetops near its spawn {point:2}. The serpent flies quickly clockwise around the Vale. Target it when it comes close, stop moving in the air, and use the {item:174927}. A successful capture rewards {item:174752}." },
    },
}

-- https://www.wowhead.com/npc=138919/tukuku
-- https://www.warcraftmounts.com/mounts/elusivequickhoof.php
-- Use the sighting points already sourced in JournalData from HandyNotes: Battle for Azeroth.
do
    local points = {
        { map = 864, x = .620, y = .208, npc = 138919, boss = "Тукуку", englishBoss = "Tukuku",
            npcName = "Тукуку", englishNpcName = "Tukuku" },
    }
    local sightings = {}
    for _, point in ipairs(atlas.navigationPoints[1324]) do
        points[#points + 1] = point
        sightings[#sightings + 1] = ("{point:%d}"):format(#points)
    end
    sightings = table.concat(sightings, "  ")

    atlas.mountGuides[1324] = { spell = 316493, points = points,
        sections = {
            { title = "Купи салат", englishTitle = "Buy the greens",
                text = "Купи {item:161128} у {npc:1} в Убежище племени Тортака {point:1}. Он торгует с обеими фракциями. Для кормления понадобится одна порция.",
                englishText = "Buy {item:161128} from {npc:1} at Tortaka Refuge {point:1}. He sells to both factions. You only need one serving to feed the alpaca." },
            { title = "Облети точки в Вол'дуне", englishTitle = "Check sightings in Vol'dun",
                text = "Проверь места, где встречается {npcID:162681}. Альпака показывается ненадолго и может уйти с точки, поэтому осматривай и окрестности.\n" .. sightings,
                englishText = "Check the reported sightings of the {npcID:162681}. The alpaca stays up briefly and can move away from a sighting point, so check the surrounding area.\n" .. sightings },
            { title = "Покорми быстронога", englishTitle = "Feed the Quickhoof", completionMount = 1324,
                text = "Когда появится {npcID:162681}, поговори с ним и предложи {item:161128}. За одно кормление получишь {item:174860}. Пока альпака на месте, её могут покормить и другие игроки.",
                englishText = "Approach the {npcID:162681}, interact with it, and choose to feed it. It consumes one {item:161128} and gives you the {item:174860}. Other players can feed the alpaca while it is still there." },
        },
    }
end

-- https://www.method.gg/guides/mounts/stonevault-mechsuit-mount-guide
-- https://www.wowhead.com/item=221765/stonevault-mechsuit#comments
-- https://www.wowhead.com/quest=84020/a-mech-in-need
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Instances.lua
atlas.mountGuides[2119] = { spell = 442358,
    points = {
        { map = 2214, x = .426, y = .085, boss = "Каменный Свод", englishBoss = "The Stonevault" },
        { map = 2214, x = .428, y = .324, npc = 213875, boss = "Глашатай Джурлакс", englishBoss = "Speaker Jurlax",
            npcName = "Глашатай Джурлакс", englishNpcName = "Speaker Jurlax", place = "Гундаргаз", englishPlace = "Gundargaz" },
        { map = 2248, x = .766, y = .438, boss = "Искроварня", englishBoss = "Cinderbrew Meadery" },
        { map = 2214, x = .554, y = .216, boss = "Расселина Темного Пламени", englishBoss = "Darkflame Cleft" },
    },
    sections = {
        { title = "Найди неисправный мехакостюм", englishTitle = "Find the malfunctioning mechsuit",
            progressQuest = { id = 84020, point = 1, account = true },
            text = "Войди в {journal:1269} {point:1} на эпохальной сложности. Последний босс {npcID:213119} может оставить {item:226683}. С него начинается {quest:84020}. В Гундаргазе тебя ждёт {npc:2}. Сдай ему задание. Дальше цепочку можно продолжать другими персонажами отряда.",
            englishText = "Enter {journal:1269} {point:1} on Mythic difficulty. The final boss, {npcID:213119}, can drop a {item:226683}. It starts {quest:84020}. Turn it in to {npc:2} in Gundargaz. Other characters in your Warband can continue the questline." },
        { title = "Принеси метатель шестерангов", englishTitle = "Bring the Gear-a-Rang Launcher",
            progressQuest = { id = 84021, point = 2, account = true },
            text = "{npc:2} даст задание {quest:84021}. Все три аксессуара можно добыть на обычной сложности или со спутниками. Для первого выбери добычу бойца ближнего боя. Вернись в {journal:1269} {point:1}. Твоя цель — главные механики {npcID:213216} и {npcID:213217}. Отнеси {item:219301} Джурлаксу.",
            englishText = "Pick up {quest:84021} from {npc:2}. All three trinkets can drop on Normal or in Follower Dungeons. Choose a melee DPS loot specialization for the first one. Defeat the Master Machinists, {npcID:213216} and {npcID:213217}, in {journal:1269} {point:1}. Bring the {item:219301} back to Jurlax." },
        { title = "Принеси хмелегенератор", englishTitle = "Bring the Brewterializer",
            progressQuest = { id = 84023, point = 2, account = true },
            text = "Для задания {quest:84023} выбери добычу заклинателя или лекаря. На острове Дорн отправляйся в подземелье {journal:1272} {point:3}. Последний босс {npcID:214661} может оставить {item:219299}. В Гундаргазе аксессуар примет {npc:2}.",
            englishText = "For {quest:84023}, choose a caster DPS or healer loot specialization. Go to {journal:1272} {point:3} on the Isle of Dorn. The final boss, {npcID:214661}, can drop the {item:219299}. Return it to {npc:2} in Gundargaz." },
        { title = "Принеси резец", englishTitle = "Bring the burin",
            progressQuest = { id = 84024, point = 2, account = true },
            text = "Для задания {quest:84024} выбери добычу лекаря. В Гулких глубинах войди в подземелье {journal:1210} {point:4}. Третий босс {npcID:208745} может оставить {item:219306}. В Гундаргазе резец примет {npc:2}.",
            englishText = "For {quest:84024}, choose a healer loot specialization. Enter {journal:1210} {point:4} in the Ringing Deeps. The third boss, {npcID:208745}, can drop the {item:219306}. Bring it to {npc:2}." },
        { title = "Забери отремонтированный мехакостюм", englishTitle = "Claim the repaired mechsuit",
            progressQuest = { id = 84025, point = 2, account = true },
            text = "Когда сдашь все три аксессуара, {npc:2} в Гундаргазе предложит {quest:84025}. Прими и сразу сдай задание. Награда — {item:221765}.",
            englishText = "After turning in all three trinkets, speak to {npc:2} in Gundargaz again. Accept and turn in {quest:84025} on the spot to receive the {item:221765}." },
    },
}

-- https://www.method.gg/guides/awakening-the-machine-world-event-overview
-- https://www.wowhead.com/guide/the-war-within/world-and-zone-events
-- https://warcraft.wiki.gg/wiki/Machine_Defense_Unit_1-11
-- https://www.wowhead.com/object=465243/awakened-cache#contains-currency
-- https://www.wowhead.com/object=465242/awakened-cache#contains-currency
-- https://www.wowhead.com/object=465241/awakened-cache#contains-currency
-- https://www.wowhead.com/object=464938/awakened-cache#contains
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L156952-L156982
atlas.mountGuides[2159] = { spell = 448188,
    points = {
        { map = 2214, x = .433, y = .319, npc = 217128, boss = "Глашатай Кульдас", englishBoss = "Speaker Kuldas",
            npcName = "Глашатай Кульдас", englishNpcName = "Speaker Kuldas", place = "Гундаргаз", englishPlace = "Gundargaz" },
        atlas.navigationPoints[2159][1],
    },
    sections = {
        { title = "Открой и начни «Пробуждение Машины»", englishTitle = "Unlock and start Awakening the Machine",
            text = "Заверши основную кампанию Каз Алгара хотя бы одним персонажем и достигни 3-го уровня известности у фракции {faction:2594}. На персонаже 80-го уровня или выше отправляйся в Гундаргаз в Гулких глубинах. Там тебя ждёт {npc:1}. Поговори с ним, чтобы попасть в зал, затем ещё раз в центре зала, чтобы начать испытание.",
            englishText = "Finish the Khaz Algar leveling campaign on one character and reach Renown 3 with {faction:2594}. On a level 80 or higher character, go to Gundargaz in the Ringing Deeps. Talk to {npc:1} to enter the hall. Speak to him again in the center to start the event." },
        { title = "Защищай Кульдаса 20 волн подряд", englishTitle = "Protect Kuldas for 20 waves in one run",
            text = "Перехватывай врагов на пути к Кульдасу. Когда {npcID:229695} читает заклинание, прерви его. Когда погибнет {npcID:229769}, пробеги через зелёную колбу, чтобы исцелить себя и Кульдаса. Каждые пять волн говори с Кульдасом, чтобы продолжить. Если кто-то из вас погибнет, придётся начать заново. Последний противник на 20-й волне — {npcID:227161}.",
            englishText = "Intercept enemies before they reach Kuldas. Interrupt the {npcID:229695}. To heal both yourself and Kuldas, kill a {npcID:229769} and pick up the green vial. Speak to Kuldas every five waves to continue. If either of you dies, you must restart. Defeat the {npcID:227161} on wave 20." },
        { title = "Открой четыре сундука", englishTitle = "Open all four caches",
            liveProgress = true, completionAll = {
                { id = 84642, weeklyFlag = 84642 }, { id = 84644, weeklyFlag = 84644 },
                { id = 84646, weeklyFlag = 84646 }, { id = 84647, weeklyFlag = 84647 },
            },
            text = "Вернись в Гундаргаз и открой сундуки рядом с Кульдасом {point:2}. Считается лучший заход за неделю.\n5 волн — {object:465243}\n10 волн — {object:465242}\n15 волн — {object:465241}\n20 волн — {object:464938}\nДва захода по 10 волн закроют еженедельное задание {quest:83333}, но откроют только два сундука.",
            englishText = "Return to Gundargaz and open the caches beside Kuldas {point:2}. Your best run this week determines how many you unlock.\n5 waves — {object:465243}\n10 waves — {object:465242}\n15 waves — {object:465241}\n20 waves — {object:464938}\nTwo runs of 10 waves will complete the weekly quest {quest:83333} but unlock only two caches." },
        { title = "Получи оборонительный модуль", englishTitle = "Get the Machine Defense Unit", completionMount = 2159,
            text = "Обязательно открой {object:464938} за 20 волн. Из него может выпасть {item:223269}. Каждый сундук можно открыть раз в неделю на персонажа. Если маунт не выпал, пройди испытание другим персонажем или вернись после недельного сброса.",
            englishText = "Make sure to open the {object:464938} for 20 waves. It can contain the {item:223269}. You can open each cache once per character per week. If the mount doesn't drop, try on another character or return after the weekly reset." },
    },
}

-- https://www.wowhead.com/item=224553/beledars-attunement
-- https://www.wowhead.com/spell=453156/beledars-attunement (completes 82998 for the Warband)
-- https://www.wowhead.com/guide/the-war-within/renown/hallowfall-arathi
-- https://www.wowhead.com/npc=207802/beledars-spawn
-- https://github.com/zarillion/handynotes-plugins/blob/e56f8d3cbe98303d4a18715e46ceb1fffb7a38b9/plugins/11_TheWarWithin/zones/hallowfall.lua#L60-L77
do
    local points = {
        { map = 2215, x = .413, y = .531, npc = 213145, boss = "Ауралия Стилстрайк", englishBoss = "Auralia Steelstrike",
            npcName = "Ауралия Стилстрайк", englishNpcName = "Auralia Steelstrike", place = "Мерельдар · Казармы", englishPlace = "Mereldar · Barracks" },
        { map = 2215, x = .424, y = .550, npc = 213145, boss = "Ауралия Стилстрайк", englishBoss = "Auralia Steelstrike",
            npcName = "Ауралия Стилстрайк", englishNpcName = "Auralia Steelstrike", place = "Мерельдар · Фонтан", englishPlace = "Mereldar · Fountain" },
    }
    local sightings = {}
    for _, point in ipairs(atlas.navigationPoints[2192]) do
        points[#points + 1] = point
        sightings[#sightings + 1] = ("{point:%d}"):format(#points)
    end
    sightings = table.concat(sightings, "  ")

    atlas.mountGuides[2192] = { spell = 448941, points = points,
        sections = {
            { title = "Открой метку на карте по желанию", englishTitle = "Unlock the optional map marker",
                account = true, completionFlag = { id = 82998 },
                text = "На 23-м уровне известности у фракции {faction:2570} купи {item:224553} за 1 000 × {currency:2815}. В Мерельдаре {npc:1} стоит в казармах или у фонтана {point:2}. Используй предмет один раз. Пока {npcID:207802} живо, весь отряд будет видеть его на карте Тайносводья. Можно охотиться и без метки.",
                englishText = "At Renown 23 with the {faction:2570}, buy {item:224553} for 1,000 × {currency:2815}. Find {npc:1} in the Mereldar barracks or by the fountain {point:2}. Use the item once to reveal {npcID:207802} on the Hallowfall map for your Warband while it is alive. You can also hunt without the marker." },
            { title = "Дождись тёмной фазы", englishTitle = "Wait for Beledar to darken",
                text = "Заранее прилети в {zone:2215}. Раз в три часа кристалл под сводом темнеет на 30 минут. В самом начале тёмной фазы в одной из точек появляется {npcID:207802}. Начинай поиски сразу — другие игроки могут быстро его убить.",
                englishText = "Arrive in {zone:2215} early. Every three hours, the crystal overhead goes dark for 30 minutes. {npcID:207802} appears at one location as soon as the dark phase begins. Start searching right away as other players may kill it quickly." },
            { title = "Проверь места появления", englishTitle = "Check the spawn locations",
                text = "Если видишь метку на карте, лети к ней. Без метки удобнее искать в группе. Распредели точки между игроками и сообщи группе, если найдёшь цель.\n" .. sightings,
                englishText = "If you see the map marker, fly straight there. Otherwise, split the locations among your group and call out the spot as soon as someone finds the rare.\n" .. sightings },
            { title = "Забери маунта", englishTitle = "Loot the mount", completionMount = 2192,
                text = "Победи {npcID:207802} и проверь добычу. Шанс получить {item:223315} есть раз в день на персонажа. Для новой попытки смени персонажа или дождись ежедневного сброса.",
                englishText = "Defeat {npcID:207802} and check its loot. You have one chance per character per day to loot {item:223315}. Try another character or wait for the daily reset." },
        },
    }
end

-- https://www.wowhead.com/object=439318/inconspicuous-lever#comments (post-11.1 map coordinates)
-- https://www.wowhead.com/npc=220285/lurker-of-the-deeps#comments
-- https://www.wowhead.com/news/how-to-summon-the-lurker-of-the-deeps-for-the-ol-mole-rufus-mount-in-the-war-346124
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L157822-L157829
atlas.mountGuides[2205] = { spell = 449258,
    points = {
        { map = 2214, x = .4530, y = .0882, boss = "Неприметный рычаг №1", englishBoss = "Inconspicuous Lever #1" },
        { map = 2214, x = .4977, y = .2529, boss = "Неприметный рычаг №2", englishBoss = "Inconspicuous Lever #2" },
        { map = 2214, x = .5345, y = .2357, boss = "Неприметный рычаг №3", englishBoss = "Inconspicuous Lever #3" },
        { map = 2214, x = .5868, y = .4464, boss = "Неприметный рычаг №4", englishBoss = "Inconspicuous Lever #4" },
        { map = 2214, x = .5492, y = .9240, boss = "Неприметный рычаг №5", englishBoss = "Inconspicuous Lever #5" },
        atlas.navigationPoints[2205][1],
    },
    sections = {
        { title = "Распредели пять рычагов", englishTitle = "Assign the five levers",
            text = "Собери группу из пяти игроков в зоне {zone:2214}. Убедись, что все видят друг друга. Пусть каждый займёт одну точку, найдёт {object:439318} и дождётся общего сигнала.\n{point:1}  {point:2}  {point:3}  {point:4}  {point:5}",
            englishText = "Form a group of five in {zone:2214}. Make sure you can see each other. Assign one player to each location to find an {object:439318}. Wait for the group signal.\n{point:1}  {point:2}  {point:3}  {point:4}  {point:5}" },
        { title = "Дай сигнал группе", englishTitle = "Signal the group",
            text = "Запусти обратный отсчёт. На нуле все одновременно нажимают свой {object:439318}. От первого до последнего нажатия должно пройти не больше 10 секунд. При успехе в чате зоны появится сообщение о движении в озере. Если сообщения нет, дождись, пока рычаги снова станут доступны, и повтори отсчёт.",
            englishText = "Start a countdown. At zero, each player pulls their {object:439318}. All five must be activated within 10 seconds. A zone-wide message about something stirring in the lake confirms success. If there is no message, wait for the levers to become available and try again." },
        { title = "Лети к озеру за Руфусом", englishTitle = "Fly to the lake for Rufus", completionMount = 2205,
            text = "Сразу лети к озеру на юге Гулких глубин {point:6}. Примерно через минуту после сообщения появится {npcID:220285}. Победи его и проверь добычу. Шанс получить {item:223501} есть раз в день на персонажа.",
            englishText = "Fly straight to the lake in the southern Ringing Deeps {point:6}. About a minute after the message, {npcID:220285} emerges. Defeat it and check its loot. You have one chance per character per day to get the {item:223501}." },
    },
}

-- https://www.method.gg/guides/mounts/alunira-mount-guide
-- https://www.wowhead.com/news/how-to-obtain-the-alunira-mount-in-the-war-within-alani-like-grind-346159
-- https://warcraft.wiki.gg/wiki/Alunira
atlas.mountGuides[2176] = {
    spell = 447213,
    points = {
        { map = 2248, x = .7322, y = .4150, boss = "Пчёлы у медоварни", englishBoss = "Bees near the meadery" },
        atlas.navigationPoints[2176][1],
    },
    sections = {
        { title = "Собери десять осколков", englishTitle = "Gather ten shards",
            text = "С противников на острове Дорн изредка выпадает {item:224025}. Можно охотиться на пчёл снаружи медоварни на северо-востоке {point:1}. Осколки привязаны к отряду. Собери находки разных персонажей в одну стопку и используй десять осколков, чтобы создать {item:224026}.",
            englishText = "Enemies on the Isle of Dorn rarely drop a {item:224025}. One place to farm is the bee grounds outside the meadery in the northeast {point:1}. The shards are Warbound. Pool shards from your characters into one stack and use ten to make a {item:224026}." },
        { title = "Развей бурю на вершине", englishTitle = "Break the stormshroud", completionMount = 2176,
            text = "Лети к самой высокой вершине на юго-западе острова {point:2}. Над ней кружит {npcID:219281}. Приземлись, выбери птицу и используй {item:224026}, когда она подлетит достаточно близко. После снятия щита победи Алуниру и забери {item:223270}. В группе гарантированную награду получает персонаж, который применил вместилище.",
            englishText = "Fly to the highest peak in the southwest of the island {point:2}. {npcID:219281} circles the summit. Land, target her and use the {item:224026} when she comes within range. Defeat her after the shield breaks, then loot {item:223270}. In a group, the player who uses the vessel gets the guaranteed mount." },
    },
}

-- https://www.wowhead.com/guide/raising-kuafon-your-loyal-pterrordax-companion-6122
-- https://www.mamytwink.com/guides/lecole-de-la-pterreur-guide-pour-obtenir-la-monture-harnais-de-kuafon
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/.contrib/.db/standard/02%20-%20Outdoor%20Zones/11%20Zandalar/Zuldazar/Quests.lua
atlas.mountGuides[1043] = { spell = 267270,
    points = {
        { map = 862, x = .7140, y = .4920, npc = 127377, npcName = "Па'ку", englishNpcName = "Pa'ku", boss = "Гнездо Куа'фона", englishBoss = "Kua'fon's nest" },
        { map = 862, x = .6682, y = .4160, npc = 135249, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 1165, x = .4843, y = .8961, npc = 138033 },
        { map = 1165, x = .4860, y = .8709, npc = 125879 },
        { map = 1165, x = .4057, y = .1683, npc = 126329 },
        { map = 862, x = .7060, y = .5060, npc = 135744, npcName = "Куа'фон", englishNpcName = "Kua'fon", boss = "Завершение цепочки Куа'фона", englishBoss = "Kua'fon's reward turn-in" },
        { map = 1165, x = .410, y = .170, npc = 126618, place = "Занчул", englishPlace = "Zanchul" },
        { map = 862, x = .743, y = .519, npc = 133678, place = "Берег Таланджи", englishPlace = "Talanji's Rebuke" },
        { map = 862, x = .708, y = .509, npc = 135308 },
        { map = 862, x = .752, y = .494, npc = 135801, place = "Берег Таланджи", englishPlace = "Talanji's Rebuke" },
        { map = 862, x = .709, y = .508, npc = 127377 },
        { map = 862, x = .724, y = .570, npc = 135595, displayID = 80026, npcName = "Па'ку", englishNpcName = "Pa'ku", boss = "Па'ку", englishBoss = "Pa'ku" },
        { map = 862, x = .706, y = .506, npc = 135801, displayID = 78972, npcName = "Верховный ведун Раал", englishNpcName = "Hexlord Raal", boss = "Верховный ведун Раал", englishBoss = "Hexlord Raal" },
    },
    progressSections = {
        { progressQuest = { id = 50393, point = 1 } },
        { progressQuest = { id = 50394, point = 1 } },
        { progressQuest = { id = 50402, point = 1 } },
        { progressQuest = { id = 52305, point = 9 } },
        { progressQuest = { id = 50395, point = 1 } },
        { progressQuest = { id = 50401, point = 11 } },
        { progressQuest = { id = 50412, point = 8 } },
        { progressQuest = { id = 52447, point = 9 } },
        { progressQuest = { id = 50396, point = 1 } },
        { progressQuest = { id = 50886, point = 1 } },
        { progressQuest = { id = 50887, point = 9 } },
        { progressQuest = { id = 50900, point = 12 } },
        { progressQuest = { id = 52748, point = 9 } },
        { progressQuest = { id = 50397, point = 10 } },
        { progressQuest = { id = 50940, point = 10 } },
        { progressQuest = { id = 50942, point = 6 } },
        { progressQuest = { id = 50943, point = 10 } },
        { progressQuest = { id = 50944, point = 6 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 50402 },
            text = "{side:Horde} Добудь {item:157782} с птерродактилей {zone:862:Зулдазара}. В Занчуле цель — {npc:7}. У Гнездовья небесных хищников подойдёт {npcID:122113}. Предмет начинает {quest:50393}. У гнезда тебя ждёт {npc:1}. Отнеси туда яйцо и положи его в гнездо для {quest:50394}. Когда у гнезда появится {npcID:133678}, для {quest:50402} купи 1 × {item:157779}. Корм продаёт {npc:2}. Покорми детёныша.",
            englishText = "{side:Horde} Loot a {item:157782} from pterrordaxes in {zone:862}. Try the {npc:7} at Zanchul {point:7} or the {npcID:122113} at Skyrender Eyrie. The item starts {quest:50393}. Bring it to {npc:1} by the nest {point:1} and place it in the nest for {quest:50394}. When {npcID:133678} hatches, buy 1 × {item:157779} from {npc:2} {point:2} and feed him for {quest:50402}." },
        { title = "Первый полёт", englishTitle = "The first flight", completionFlag = { id = 50412 },
            text = "Для {quest:52305} выполни семь ежедневных заданий. Их выдаёт {npc:9} или сам детёныш. Корм для него — {item:157779}. После сдачи начни {quest:50395}. После неудачного полёта {npc:11} выдаёт {quest:50401}. Возьми задание. Под обломками корабля у Берега Таланджи прячется {npc:8}. Добудь 8 × {item:158885} с рыб у берега и покорми его. Возьми {quest:50412} и приведи детёныша обратно в гнездо {point:1}.",
            englishText = "Complete seven daily quests from {npc:9} {point:9} or the hatchling for {quest:52305}. The hatchling eats {item:157779}. Then start {quest:50395}. After the failed flight, take {quest:50401} from {npc:11} {point:11} and find {npc:8} under the shipwreck at Talanji's Rebuke {point:8}. Loot 8 × {item:158885} from the fish by the shore and feed him. Take {quest:50412} and lead him back to the nest {point:1}." },
        { title = "Воздушный змей", englishTitle = "The dragon kite", completionFlag = { id = 50900 },
            text = "Для {quest:52447} сделай ещё 14 ежедневных заданий у гнезда {point:1}. На этом этапе детёныш ест {item:157780}. После {quest:50396} понадобится {item:158913} для {quest:50886}. Его продаёт {npc:3} за {gold:119}. Для {quest:50887} проведи змея через кольца, обходя порывы ветра. После приземления {npc:12} выдаёт {quest:50900}. Возьми задание и вернись к гнезду на птерродактиле.",
            englishText = "Complete another 14 daily quests by the nest {point:1} for {quest:52447}. At this stage the hatchling eats {item:157780}. After {quest:50396}, buy the {item:158913} for {gold:119} from {npc:3} {point:3} for {quest:50886}. For {quest:50887}, steer the kite through the rings and avoid gusts. Once you land, take {quest:50900} from {npc:12} {point:12} and ride the pterrordax back to the nest." },
        { title = "Снаряжение и награда", englishTitle = "Gear and reward", completionFlag = { id = 50944 },
            text = "Для {quest:52748} выполни семь ежедневных заданий. Теперь детёныш ест {item:157781}. Когда шкала заполнится и цель задания изменится, поговори с {npc:12}. Вернись к гнезду {point:1}, сдай задание детёнышу и выполни {quest:50397}. Для {quest:50940} найди {npc:13} неподалёку от гнезда. Для {quest:50942} купи две вещи. {npc:4} продаёт {item:159139} за {gold:1250}, а {npc:5} продаёт {item:159138} за {gold:67}. Затем вернись на Берег Таланджи. В {quest:50943} лети рядом с тем, кто ведёт полёт. Это {npc:10}. Чередуй взмахи и планирование. Сдай {quest:50944}. Задание примет {npc:6}. В награду получишь {item:159146}.",
            englishText = "Complete seven daily quests for {quest:52748}. The hatchling now eats {item:157781}. When the bar fills and the quest objective changes, speak with {npc:12}. Return to the nest {point:1}, turn in the quest to the hatchling, and complete {quest:50397}. Find {npc:13} near the nest for {quest:50940}. For {quest:50942}, buy the {item:159139} for {gold:1250} from {npc:4} {point:4} and the {item:159138} for {gold:67} from {npc:5} {point:5}, then return to Talanji's Rebuke. For {quest:50943}, stay close to {npc:10} {point:10} and alternate flapping and soaring. Turn in {quest:50944} to {npc:6} to receive {item:159146}." },
    },
}

-- https://www.wowhead.com/quest=47226/the-orphaned-hatchling
-- https://www.wowhead.com/quest=55462/the-wanderers-call
-- https://www.wowhead.com/item=168408/child-of-torcali
atlas.mountGuides[1249] = { spell = 297560,
    points = {
        { map = 862, x = .6430, y = .4460, npc = 122939 },
        { map = 862, x = .6692, y = .4260, npc = 121706, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .6682, y = .4160, npc = 135249, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 863, x = .2330, y = .7380, npc = 151999 },
        { map = 862, x = .682, y = .418, npc = 151283, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .682, y = .297, npc = 151257, place = "Дикие земли", englishPlace = "Savagelands" },
        { map = 862, x = .668, y = .426, npc = 122129, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .682, y = .416, npc = 151999, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 863, x = .286, y = .896, npc = 151999 },
        { map = 862, x = .682, y = .418, npc = 151319, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .690, y = .407, npc = 125486, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .676, y = .434, npc = 122009, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .682, y = .417, npc = 141952, place = "Загон боевых зверей", englishPlace = "Warbeast Kraal" },
        { map = 862, x = .524, y = .232, npc = 154607 },
        { map = 1165, x = .608, y = .009, npc = 154607 },
        { map = 862, x = .620, y = .496, npc = 152115 },
        { map = 862, x = .684, y = .294, npc = 151257, displayID = 91378, npcName = "Торкали", englishNpcName = "Torcali", boss = "Торкали", englishBoss = "Torcali", place = "Дикие земли", englishPlace = "Savagelands" },
    },
    progressSections = {
        { progressQuest = { id = 47226, point = 1 } },
        { progressQuest = { id = 47259, point = 2 } },
        { progressQuest = { id = 48527, point = 2 } },
        { progressQuest = { id = 47311, point = 2 } },
        { progressQuest = { id = 47272, point = 7 } },
        { progressQuest = { id = 47312, point = 11 } },
        { progressQuest = { id = 51990, point = 2 } },
        { progressQuest = { id = 51998, point = 7 } },
        { progressQuest = { id = 47418, point = 7 } },
        { progressQuest = { id = 47261, point = 2 } },
        { progressQuest = { id = 48581, point = 12 } },
        { progressQuest = { id = 47310, point = 2 } },
        { progressQuest = { id = 47260, point = 13 } },
        { progressQuest = { id = 52855, point = 7 } },
        { progressQuest = { id = 52857, point = 7 } },
        { progressQuest = { id = 55254, point = 5 } },
        { progressQuest = { id = 55252, point = 2 } },
        { progressQuest = { id = 55253, point = 6 } },
        { progressQuest = { id = 55258, point = 5 } },
        { progressQuest = { id = 55462, point = 8 } },
        { progressQuest = { id = 55504, point = 6 } },
        { progressQuest = { id = 55503, point = 14 } },
        { progressQuest = { id = 55506, point = 15 } },
        { progressQuest = { id = 55505, point = 16 } },
        { progressQuest = { id = 55507, point = 6 } },
        { progressQuest = { id = 55247, point = 10 } },
        { progressQuest = { id = 55795, point = 10 } },
        { progressQuest = { id = 55796, point = 6 } },
        { progressQuest = { id = 55797, point = 9 } },
        { progressQuest = { id = 55798, point = 4 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 47226 },
            text = "{side:Horde} Отправляйся в {zone:862}. Там тебя ждёт {npc:1}. Возьми {quest:47226} и отведи его в Загон боевых зверей, где стоит {npc:2}. Если ищешь задание-подводку, возьми {quest:50538} в Великой Печати {zone:1165:Дазар'алора}.",
            englishText = "{side:Horde} Find the {npc:1} in {zone:862} {point:1}, take {quest:47226}, and bring it to {npc:2} in Warbeast Kraal {point:2}. If you need the breadcrumb, pick up {quest:50538} in the Great Seal in {zone:1165}." },
        { title = "Уход и тренировка", englishTitle = "Care and training", completionFlag = { id = 47418 },
            text = "{npc:2} выдаёт {quest:47259} и {quest:48527}. Скорми 9 бутонов лилии детёнышу и убей 9 диметродонов. В {quest:47311} помоги ему одолеть 12 противников. Для {quest:47272} добудь 10 × {item:150347}. Их ждёт {npc:7}. {npc:11} выдаёт {quest:47312}. Возьми задание и победи цель: {npcID:139365}. Забери 1 × {item:160945}.\nВ {quest:51990} собери 8 × {item:150272}. В {quest:51998} добудь 8 × {item:160975}. Затем скорми выданный {item:147897} для {quest:47418}.",
            englishText = "Take {quest:47259} and {quest:48527} from {npc:2}. Feed the hatchling nine lilybuds and kill nine diemetradons. In {quest:47311}, help it defeat 12 foes. For {quest:47272}, collect 10 × {item:150347} for {npc:7}. Take {quest:47312} from {npc:11} {point:11}, defeat {npcID:139365} and loot 1 × {item:160945}.\nFor {quest:51990}, collect 8 × {item:150272}. For {quest:51998}, collect 8 × {item:160975}. Then feed the provided {item:147897} to the hatchling for {quest:47418}." },
        { title = "Отдых и лекарство", englishTitle = "Rest and a remedy", completionFlag = { id = 52857 },
            text = "В Загоне боевых зверей {npc:12} выдаёт {quest:47261}. Пройди тренировку и возьми у него {quest:48581}. Твоя цель — {npcID:126732}. Усмири его и отведи детёныша в стойло для {quest:47310}. Когда {npc:13} проснётся, возьми {quest:47260}. В загоне тебя ждёт {npc:2}. Поговори с ней. Для {quest:52855} собери 1 × {item:162586} и 8 × {item:162587} с пылекрылов. Компоненты ждёт {npc:7}. Дай детёнышу его лекарство в {quest:52857}.",
            englishText = "At Warbeast Kraal, speak to {npc:12} {point:12} for {quest:47261}. Follow the training, take {quest:48581} from him, subdue {npcID:126732}, and stable the hatchling for {quest:47310}. When it wakes, take {quest:47260} from the {npc:13} {point:13} and speak to {npc:2}. For {quest:52855}, bring {npc:7} 1 × {item:162586} and 8 × {item:162587} from dustwings. Give the hatchling his remedy in {quest:52857}." },
        { title = "Первые ежедневные задания", englishTitle = "The first daily quests", completionFlag = { id = 55462 },
            text = "В Загоне боевых зверей тебя ждёт {npc:5}. Рядом с ним начни {quest:55254}. Затем выполни {quest:55252} и {quest:55253}. Цель этих заданий — {npc:6}. Для {quest:55258} купи 3 × {item:157779}. Корм продаёт {npc:3}. Накорми детёныша через диалог. Возвращайся после ежедневного сброса и выполняй доступное задание, пока шкала роста не заполнится.",
            englishText = "Begin {quest:55254} at the {npc:5} in Warbeast Kraal {point:5}, then complete {quest:55252}, {quest:55253}, with {npc:6} {point:6}. For {quest:55258}, buy 3 × {item:157779} from {npc:3} {point:3} and feed it through dialogue. Return after each daily reset and do the available quest until the growth bar fills." },
        { title = "Святилища и взросление", englishTitle = "Wayshrines and growing up", completionFlag = { id = 55247 },
            text = "{npc:8} выдаёт {quest:55462}. Возьми задание и отправляйся в Дикие земли {zone:862:Зулдазара}, где тебя ждёт {npc:6}. Восстанови северный алтарь в {quest:55504}. {npc:14} выдаёт {quest:55503}. Найди центральный алтарь. Тебе нужен {npcID:154611}. Поговори с ним. Затем {npc:15} выдаёт {quest:55506}. Восстанови южный алтарь. Затем возьми {quest:55505} у {npc:16}, захорони останки и отведи детёныша обратно в загон в {quest:55507}. Снова выполняй ежедневные задания. Теперь для кормления нужен {item:157780}, а подросшему детёнышу — {item:157781}. Оба продаёт {npc:3}.",
            englishText = "Take {quest:55462} from {npc:8}, then visit {npc:6} in the Savagelands of {zone:862} {point:6}. Restore the northern wayshrine in {quest:55504}. Take {quest:55503} from the {npc:14} {point:14}, find the central wayshrine, and confront {npcID:154611}. Take {quest:55506} from the next {npc:15} {point:15} and restore the southern wayshrine. Then take {quest:55505} from {npc:16} {point:16}, bury the remains, and lead the hatchling back to the Kraal for {quest:55507}. Resume the daily quests. For feedings, use {item:157780} at first and {item:157781} once the direhorn grows larger. Both are sold by {npc:3} {point:3}." },
        { title = "Защита перекрёстка и награда", englishTitle = "Defend the crossroads and claim the reward", completionFlag = { id = 55798 },
            text = "Когда вторая шкала заполнится, возьми {quest:55247} у {npc:10} и пройди {quest:55795} и {quest:55796}. В {zone:863:Назмире} {npc:9} выдаёт {quest:55797}. Оседлай своего дикорога и используй рывок, удар рогом и ярость. {npc:4} выдаёт {quest:55798}. Возьми задание и поговори с {npc:17}, чтобы получить {item:168408}.",
            englishText = "When the second growth bar fills, take {quest:55247} from {npc:10} {point:10} and complete {quest:55795} and {quest:55796}. For {quest:55797} from {npc:9} in {zone:863}, ride your direhorn and use Charge, Horn Thrust, and Fury of Torcali. Take {quest:55798} from {npc:4} {point:4} and speak with {npc:17} to receive {item:168408}." },
    },
}

-- https://www.wowhead.com/guide/shadowbarb-drone-mount-pet-toy
-- https://www.wowhead.com/quest=58865/otherworldly-armaments
atlas.mountGuides[1320] = { spell = 316339,
    points = {
        { map = 1527, x = .2080, y = .6200, boss = "Поражённое Бездной яйцо", englishBoss = "Voidtouched Egg" },
        { map = 1527, x = .5560, y = .3530, npc = 161738, place = "Рамкахен", englishPlace = "Ramkahen" },
        { map = 1527, x = .5410, y = .3330, npc = 164250, place = "Рамкахен", englishPlace = "Ramkahen" },
    },
    progressSections = {
        { progressQuest = { id = 58802, point = 1 } },
        { progressQuest = { id = 58803, point = 2 } },
        { progressQuest = { id = 58804, point = 2 } },
        { progressQuest = { id = 58810, point = 2 } },
        { progressQuest = { id = 58811, point = 2 } },
        { progressQuest = { id = 58812, point = 2 } },
        { progressQuest = { id = 58813, point = 2 } },
        { progressQuest = { id = 58829, point = 2 } },
        { progressQuest = { id = 58830, point = 2 } },
        { progressQuest = { id = 58863, point = 2 } },
        { progressQuest = { id = 58865, point = 3 } },
        { progressQuest = { id = 58866, point = 3 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 58803 },
            text = "Открой нападения Н'Зота в {zone:1527:Ульдуме} через вступление «Видения Н'Зота». Когда сюжет предложит {quest:56376}, продолжай до открытия нападений. В фазе Battle for Azeroth подбери яйцо на западе {zone:1527:Ульдума} {point:1} для {quest:58802} и отнеси его в Рамкахен, где тебя ждёт {npc:2}. Для {quest:58803} осмотри кладки в Храме Ульдума и у Обелиска Луны, затем вернись к нему и дождись сброса.",
            englishText = "Unlock the {zone:1527} assaults through the Visions of N'Zoth introduction. Follow the story through {quest:56376} until assaults open. In the Battle for Azeroth phase, pick up the egg in western {zone:1527} {point:1} to start {quest:58802} and bring it to {npc:2} in Ramkahen {point:2}. For {quest:58803}, inspect the clutches at the Temple of Uldum and Obelisk of the Moon, then return to him and wait for the reset." },
        { title = "Яйцо и личинка", englishTitle = "Egg and larva", completionFlag = { id = 58829 },
            text = "Начни с {quest:58804}. Собери 10 × {item:174993} у разломов в зоне нападения Черной Империи. Сдай их в Рамкахене {point:2} и бери следующие задания для яйца. Их набор зависит от нападений в {zone:1527:Ульдуме} и {zone:1530:Вечноцветущем доле}. Заполни шкалу над яйцом, дождись сброса после 4999/5000 и выполни {quest:58810}. Для {quest:58811} собери 12 × {item:175014} со зверей во время нападений. Затем выполни {quest:58812}, собрав 12 × {item:175015} с акиров или богомолов, и {quest:58813}, собрав 12 × {item:175016} со слуг Н'Зота. Заполни шкалу личинки и после сброса выполни {quest:58829}, чтобы получить боевого питомца.",
            englishText = "Start with {quest:58804}. Collect 10 × {item:174993} near fissures in the Black Empire assault area. Turn them in at Ramkahen {point:2} and keep taking egg-care quests. The available quests depend on the assaults in {zone:1527} and {zone:1530:the Vale of Eternal Blossoms}. Fill the egg's bar, wait for the reset after 4999/5000, and complete {quest:58810}. For {quest:58811}, collect 12 × {item:175014} from beasts in the assault zones. For {quest:58812}, collect 12 × {item:175015} from aqir or mantid. For {quest:58813}, collect 12 × {item:175016} from N'Zoth's minions. Fill the larva's bar, then complete {quest:58829} after the reset to receive the battle pet." },
        { title = "Тренировка детёныша", englishTitle = "Train the hatchling", completionFlag = { id = 58863 },
            text = "Для {quest:58830} вызови детёныша через {item:175055} и сражайся с ним в зоне нападения. На тренировку даётся 10 минут. Больше опыта можно получить с заданий на битвы питомцев: оставляй детёныша в своей команде. Доступные битвы зависят от активного нападения. Когда шкала заполнится, после сброса {npc:2} предложит {quest:58863}.",
            englishText = "For {quest:58830}, use {item:175055} to summon the hatchling and fight with it in an assault zone. The training lasts 10 minutes. Pet battle quests are another source of experience: keep the hatchling in your team. The available battles depend on the active assault. Once the bar is filled and the day resets, {npc:2} {point:2} offers {quest:58863}." },
        { title = "Седло и награда", englishTitle = "The saddle and reward", completionFlag = { id = 58866 },
            text = "{npc:3} выдаёт {quest:58865}. Добудь 12 × {item:175058} с культистов Черной Империи в {zone:1527:Ульдуме} или {zone:1530:Вечноцветущем доле}. После следующего сброса {npc:3} выдаст {quest:58866}. Отнеси {item:175059} в Рамкахен, где тебя ждёт {npc:2}. Награда — {item:174771}.",
            englishText = "Take {quest:58865} from {npc:3} {point:3}. Loot 12 × {item:175058} from Black Empire cultists in {zone:1527} or {zone:1530:the Vale of Eternal Blossoms}. After the next reset, take {quest:58866} from {npc:3} {point:3} and deliver the {item:175059} to {npc:2} {point:2} to receive {item:174771}." },
    },
}

-- https://www.wowhead.com/quest=65732/the-patient-bufonid
-- https://www.wowhead.com/quest=65730/the-burrowed-bufonid
atlas.mountGuides[1569] = { spell = 363701,
    points = {
        { map = 1970, x = .3434, y = .6589, npc = 180950, place = "Убежище", englishPlace = "Haven" },
        { map = 1970, x = .5260, y = .4340, boss = "Участок с веспоидами", englishBoss = "Vespoid hunting grounds" },
        { map = 1970, x = .5855, y = .4980, npc = 185748, place = "Приют пилигрима", englishPlace = "Pilgrim's Grace" },
    },
    progressSections = {
        { progressQuest = { id = 65727, point = 1 } },
        { progressQuest = { id = 65725, point = 1 } },
        { progressQuest = { id = 65726, point = 1 } },
        { progressQuest = { id = 65728, point = 1 } },
        { progressQuest = { id = 65729, point = 1 } },
        { progressQuest = { id = 65730, point = 1 } },
        { progressQuest = { id = 65731, point = 1 } },
        { progressQuest = { id = 65732, point = 1 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 65727 },
            text = "Открой {zone:1970} через {quest:64942} в {zone:1670:Орибосе} и заверши первую главу кампании зоны. У пруда в Убежище тебя ждёт {npc:1}. Она даёт семь одноразовых заданий по порядку, каждое следующее открывается после ежедневного сброса. Пропущенные дни не обнуляют прогресс.",
            englishText = "Start from {quest:64942} in {zone:1670} and finish the first chapter of the {zone:1970} campaign. Find {npc:1} by the pool in Haven {point:1}. She offers seven one-time quests in order, with the next quest opening after the daily reset. Skipping a day keeps your progress." },
        { title = "Мёд, рёбра и ткань", englishTitle = "Honey, ribs, and cloth", completionFlag = { id = 65726 },
            text = "День 1. Для {quest:65727} собери 15 × {item:190852} с веспоидов {zone:1970:Зерет Мортиса} {point:2}.\nДень 2. Для {quest:65725} принеси 30 × {item:172053} со зверей Темных Земель или с аукциона.\nДень 3. Для {quest:65726} принеси 200 × {item:173202} с гуманоидов Темных Земель или с аукциона.",
            englishText = "Day 1. For {quest:65727}, collect 15 × {item:190852} from vespoids in {zone:1970} {point:2}.\nDay 2. For {quest:65725}, bring 30 × {item:172053} from Shadowlands beasts or the Auction House.\nDay 3. For {quest:65726}, bring 200 × {item:173202} from Shadowlands humanoids or the Auction House." },
        { title = "Рыба и плоть", englishTitle = "Fish and flesh", completionFlag = { id = 65729 },
            text = "День 4. Для {quest:65728} принеси 10 × {item:173037}. Вылови рыбу в Темных Землях или купи на аукционе.\nДень 5. Для {quest:65729} принеси 5 × {item:187704} со зверей {zone:1970:Зерет Мортиса} или с аукциона.",
            englishText = "Day 4. For {quest:65728}, bring 10 × {item:173037}. Fish it up in the Shadowlands or buy it on the Auction House.\nDay 5. For {quest:65729}, bring 5 × {item:187704} from {zone:1970} beasts or the Auction House." },
        { title = "Пирог, дыня и награда", englishTitle = "Pie, melon, and the reward", completionFlag = { id = 65732 },
            text = "День 6. Для {quest:65730} купи 5 × {item:190880}. Выпечку продаёт {npc:3}.\nДень 7. Для {quest:65731} купи 1 × {item:187171} в подземелье {journal:1194} из Темных Земель. Слева от входа её продаёт {npcID:180114}. После сдачи {npc:1} сразу предложит {quest:65732}. Забери {item:188808}.",
            englishText = "Day 6. For {quest:65730}, buy 5 × {item:190880} from {npc:3} {point:3}.\nDay 7. For {quest:65731}, buy 1 × {item:187171} from the {npcID:180114} just to the left inside the entrance to the Shadowlands dungeon {journal:1194}. After that turn-in, {npc:1} {point:1} immediately offers {quest:65732}. Collect {item:188808}." },
    },
}

-- https://www.wowhead.com/quest=71195/to-tame-a-thunderspine
-- https://www.wowhead.com/quest=71209/beast-of-the-plains
-- https://www.method.gg/guides/mounts/lizi-thunderspine-tramper-mount-guide
atlas.mountGuides[1639] = { spell = 374247,
    points = {
        { map = 2023, x = .5612, y = .7701, npc = 190014, place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
        { map = 2023, x = .8220, y = .2533, boss = "Насекомые", englishBoss = "Insects" },
        { map = 2023, x = .3075, y = .5253, boss = "Растительные существа", englishBoss = "Plant creatures" },
        { map = 2023, x = .4945, y = .3693, boss = "Мохнатые звери", englishBoss = "Woolly beasts" },
        { map = 2023, x = .5767, y = .7238, npc = 190014, place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
        { map = 2023, x = .5351, y = .7898, npc = 190015, place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
        { map = 2023, x = .6313, y = .3413, npc = 195302, place = "Марукай", englishPlace = "Maruukai" },
    },
    progressSections = {
        { progressQuest = { id = 71196, point = 1 } },
        { progressQuest = { id = 71197 } },
        { progressQuest = { id = 71198 } },
        { progressQuest = { id = 71199 } },
        { progressQuest = { id = 71195, point = 5 } },
        { progressQuest = { id = 71209, point = 5 } },
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 71196 },
            text = "Достигни 9-го уровня известности у маруукских кентавров. В Марукае {npc:7} может выдать {quest:65906}. В Источниках Он'ири {npc:1} начинает цепочку. Пройди её от {quest:65901} до {quest:66676} включительно. После этого откроется цепочка Яши. Приготовь по 150 × {currency:2003} на каждое из пяти заданий. Следующее открывается после ежедневного сброса.",
            englishText = "Reach Renown 9 with the Maruuk Centaur. If available, take {quest:65906} from {npc:7} in Maruukai {point:7}. See {npc:1} in Ohn'iri Springs {point:1} and finish her chain from {quest:65901} through {quest:66676}. This unlocks Lizi's chain. Bring 150 × {currency:2003} for each of the five quests. The next quest opens after the daily reset." },
        { title = "Первые четыре дня", englishTitle = "The first four days", completionFlag = { id = 71199 },
            text = "Для {quest:71196} собери 20 × {item:192615} с насекомых {zone:1978:Драконьих островов} {point:2}.\nДля {quest:71197} добудь 20 × {item:192658} с растительных существ {point:3}.\nДля {quest:71198} вылови 10 × {item:194966} в водах {zone:1978:Драконьих островов}.\nДля {quest:71199} добудь 20 × {item:192636} с мохнатых зверей {point:4}.\nВсе четыре предмета можно купить на аукционе. Текущую позицию Радии смотри на карте: она перемещается по мере прохождения.",
            englishText = "For {quest:71196}, collect 20 × {item:192615} from {zone:1978} insects {point:2}.\nFor {quest:71197}, collect 20 × {item:192658} from plant creatures {point:3}.\nFor {quest:71198}, fish up 10 × {item:194966} in {zone:1978} waters.\nFor {quest:71199}, collect 20 × {item:192636} from woolly beasts {point:4}.\nAll four items are available on the Auction House. Check the map for Radiya's current location as she moves during the chain." },
        { title = "Последнее угощение", englishTitle = "The final treat", completionFlag = { id = 71209 },
            text = "На пятый день {npc:5} выдаёт {quest:71195}. В большом шатре {npc:6} продаёт 1 × {item:200598}. Купи карри, вернись к квестодателю, сдай задание и сразу выполни {quest:71209}, чтобы получить {item:192799}.",
            englishText = "On day five, take {quest:71195} from {npc:5} {point:5}. Then buy 1 × {item:200598} from {npc:6} in the large tent {point:6}. Turn the quest in and immediately complete {quest:71209} with {npc:5} {point:5} to receive {item:192799}." },
    },
}

-- https://www.wowhead.com/quest=90769/a-blue-for-you
-- https://www.wowhead.com/quest=90729/win-win-situation
-- https://www.method.gg/guides/mounts/blue-barry-mount-guide
-- https://worldofwarcraft.blizzard.com/en-us/news/24227050/get-your-reshii-wraps-go-phase-diving-and-more
atlas.mountGuides[2560] = { spell = 1233559,
    points = {
        { map = 2472, x = .5761, y = .5812, npc = 238016, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .4690, y = .3680, npc = 243291, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .4330, y = .3700, npc = 236265, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .4870, y = .4150, npc = 243915, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2371, x = .5580, y = .6050, boss = "Яйца пикирующих крыланов", englishBoss = "Swoopwing Eggs", place = "Ка'реш", englishPlace = "K'aresh" },
        { map = 2472, x = .4840, y = .4150, npc = 243926, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .468, y = .569, npc = 249744, place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
        { map = 2472, x = .464, y = .360, npc = 243715, displayID = 125629, npcName = "Синий Барри", englishNpcName = "Blue Barry", boss = "Синий Барри", englishBoss = "Blue Barry", place = "Тайный рынок Тазавеш", englishPlace = "Tazavesh, the Veiled Market" },
    },
    progressSections = {
        { progressQuest = { id = 90663, point = 1 } },
        { progressQuest = { id = 90729, point = 1 } },
        { progressQuest = { id = 90747, point = 2 } },
        { progressQuest = { id = 90773, point = 6 } },
        { progressQuest = { id = 90770, point = 4 } },
        { progressQuest = { id = 90769, point = 4 } },
    },
    sections = {
        { title = "Известность и пропавший груз", englishTitle = "Renown and the missing shipment", completionFlag = { id = 90663 },
            text = "Открой {zone:2371} через {quest:84956} и достигни 9-го уровня известности у Концерна К'ареша. В {zone:2472:открытом Тазавеше} возьми {quest:90663} у {npc:1}. На рынке тебя ждёт {npc:2}. Поговори с ним, победи его охранника и собери 10 × {item:242535}. Рядом стоит {npc:8}. Погрузи на него ящики и отведи его пешком туда, где ждёт {npc:1}.",
            englishText = "Unlock {zone:2371} through {quest:84956} and reach Renown 9 with the K'aresh Trust. In {zone:2472:outdoor Tazavesh}, take {quest:90663} from {npc:1} {point:1}. Speak to {npc:2} {point:2}, defeat his guard, and collect 10 × {item:242535}. Interact with {npc:8} to load the crates, then lead him back on foot to {npc:1} {point:1}." },
        { title = "День 2 · Распродажа", englishTitle = "Day 2 · Sell the goods", completionFlag = { id = 90729 },
            text = "После сброса {npc:1} даст задание {quest:90729}. Сначала поговори с первым торговцем — это {npcID:235643}. Затем купи 1 × {item:242708} и 1 × {item:242667}. Их продаёт {npc:3}. Коробку ждёт {npcID:243793}, а особое печенье — {npcID:243752}. Следующие покупатели — {npcID:243743}, {npcID:243764}, {npcID:244220} и {npcID:243747}. Если у торговца нет нужного ответа, сначала поговори с остальными. После шести сделок задание примет {npc:1}.",
            englishText = "After the reset, take {quest:90729} from {npc:1} {point:1}. Talk to {npcID:235643}, then buy 1 × {item:242708} and 1 × {item:242667} from {npc:3} {point:3}. Give the box to {npcID:243793} and the special cookie to {npcID:243752}. Offer the goods to {npcID:243743}, {npcID:243764}, {npcID:244220}, and {npcID:243747}. If a buyer lacks the dialogue option, speak with the other buyers first. Return to {npc:1} {point:1} after six sales." },
        { title = "День 3 · Сделка с поваром", englishTitle = "Day 3 · The chef's deal", completionFlag = { id = 90773 },
            text = "После сброса возьми {quest:90747} у {npc:2}. Поговори с {npc:1}. Следующая цель — {npc:6}. Для {quest:90773} добудь 12 × {item:242794} с роющих зверей и 5 × {item:242796} с охотников-крыланов у экосферы «Примус». Там же собери 5 × {item:242797} на скалах {point:5} и вернись к повару {point:6}.",
            englishText = "After the reset, take {quest:90747} from {npc:2} {point:2}. Talk to {npc:1} {point:1}, then to {npc:6} {point:6}. For {quest:90773}, loot 12 × {item:242794} from Dustback Burrowers and 5 × {item:242796} from Siltwing Hunters around Eco-Dome: Primus. Pick up 5 × {item:242797} on the rocks nearby {point:5} and return to the chef {point:6}." },
        { title = "День 4 · Подарок", englishTitle = "Day 4 · The reward", completionFlag = { id = 90769 },
            text = "После сброса возьми {quest:90770} у {npc:4}. Для этого этапа нужны {item:235499} из главы {quest:84910} и открытое погружение в фазу. Надень плащ. Для перехода в фазу нужен {npc:7}. Собери с земли 10 × {item:243049}. Первая цель у таверны — {npcID:242517}. С него нужны 3 × {item:243050} и 1 × {item:243055}. Ещё две цели — {npcID:243044} (1 × {item:243053}) и {npcID:242525} (1 × {item:243054}). Сдай добычу {npc:4} и сразу выполни {quest:90769}, чтобы получить {item:242733}.",
            englishText = "After the reset, take {quest:90770} from {npc:4} {point:4}. This step requires {item:235499} from {quest:84910} and unlocked Phase Diving. Equip the cloak and use the {npc:7} {point:7} to enter Untethered Space. Pick up 10 × {item:243049} from the ground. Hunt {npcID:242517} near the inn for 3 × {item:243050} and 1 × {item:243055}. Get 1 × {item:243053} from {npcID:243044} and 1 × {item:243054} from {npcID:242525}. Return to {npc:4} {point:4} and immediately complete {quest:90769} to receive {item:242733}." },
    },
}

-- https://news.blizzard.com/en-us/article/24244888/revelations-content-update-notes
-- https://www.wowhead.com/guide/midnight/harandar-rares-treasures-locations-tips-rewards
-- https://www.method.gg/guides/glowing-moths-harandar-renown-treasures-locations (moth coordinates)
-- https://www.wowhead.com/achievement=61052/dust-em-off
-- https://github.com/zarillion/handynotes-plugins/blob/7b6315dc2ac5789905bd6b4f7bdbd17a3e1b5eef/plugins/12_Midnight/zones/harandar.lua (per-moth tracking quests)
do
    local moths = {
        -- Renown 1
        { 3030, 7340, 92211 }, { 3190, 8180, 92203 }, { 3200, 6710, 92213 }, { 3260, 8480, 92212 }, { 3340, 6350, 92201 }, { 3340, 7560, 92202 }, { 3400, 4410, 92208 }, { 3610, 2640, 92197 }, { 3640, 4830, 92196 }, { 3840, 4740, 92207 },
        { 4040, 3460, 92300 }, { 4159, 2741, 92301 }, { 4170, 4010, 92230 }, { 4219, 6652, 92204 }, { 4325, 5365, 92210 }, { 4634, 2489, 92225 }, { 4760, 4690, 92231 }, { 4850, 5530, 92307 }, { 4929, 7554, 92235 }, { 4990, 2550, 92198 },
        { 5030, 6960, 92234 }, { 5040, 3360, 92232 }, { 5060, 4050, 92302 }, { 5241, 8079, 92205 }, { 5290, 5070, 92214 }, { 5380, 5910, 92229 }, { 5500, 2740, 92199 }, { 5514, 3283, 92227 }, { 5657, 4768, 92299 }, { 5950, 5440, 92206 },
        { 6000, 4301, 92305 }, { 6037, 4861, 92209 }, { 6235, 3709, 92226 }, { 6540, 2710, 92303 }, { 6630, 6280, 92200 }, { 6695, 5659, 92228 }, { 6776, 6886, 92306 }, { 6870, 3640, 92233 }, { 6903, 3120, 92304 }, { 7139, 5864, 92215 },
        -- Renown 4
        { 3081, 6367, 92248 }, { 3591, 7426, 92247 }, { 3607, 8144, 92249 }, { 3697, 4829, 92256 }, { 3911, 5510, 92266 }, { 4134, 6614, 92246 }, { 4140, 6800, 92265 }, { 4194, 3773, 92241 }, { 4218, 2228, 92259 }, { 4303, 3945, 92224 },
        { 4324, 4036, 92242 }, { 4397, 3810, 92223 }, { 4479, 3569, 92236 }, { 4688, 4856, 92243 }, { 4830, 5060, 92251 }, { 5139, 2031, 92237 }, { 5184, 7646, 92250 }, { 5446, 3887, 92255 }, { 5450, 5201, 92258 }, { 5559, 6428, 92219 },
        { 5578, 6669, 92218 }, { 5861, 3029, 92238 }, { 6031, 1775, 92222 }, { 6072, 4541, 92253 }, { 6120, 5047, 92252 }, { 6132, 3518, 92217 }, { 6143, 3710, 92244 }, { 6246, 5865, 92263 }, { 6248, 4078, 92245 }, { 6252, 4426, 92254 },
        { 6370, 4143, 92216 }, { 6403, 4867, 92262 }, { 6530, 5769, 92264 }, { 6588, 4466, 92261 }, { 6798, 1998, 92257 }, { 7142, 5861, 92221 }, { 7287, 3716, 92260 }, { 7369, 6171, 92240 }, { 7371, 6827, 92239 }, { 7399, 5724, 92220 },
        -- Renown 9
        { 2739, 7032, 92287 }, { 2883, 6691, 92312 }, { 2984, 8765, 92288 }, { 3448, 6899, 92296 }, { 3461, 4854, 92295 }, { 3463, 2422, 92285 }, { 3921, 1835, 92297 }, { 3936, 6137, 92308 }, { 4088, 5152, 92313 }, { 4106, 6735, 92314 },
        { 4318, 2734, 92278 }, { 4443, 4518, 92286 }, { 4501, 5808, 92273 }, { 4610, 7184, 92276 }, { 4724, 6610, 92267 }, { 4773, 3285, 92268 }, { 4776, 2338, 92284 }, { 4849, 2827, 92283 }, { 4855, 2623, 92293 }, { 4904, 7069, 92294 },
        { 5010, 8017, 92275 }, { 5242, 2921, 92269 }, { 5301, 5598, 92277 }, { 5400, 7303, 92274 }, { 5454, 3176, 92270 }, { 5602, 2452, 92282 }, { 5658, 5716, 92309 }, { 6251, 5375, 92311 }, { 6257, 6463, 92290 }, { 6514, 5085, 92289 },
        { 6650, 3310, 92279 }, { 6704, 4839, 92272 }, { 6825, 2778, 92281 }, { 6935, 6294, 92292 }, { 6944, 4898, 92315 }, { 7117, 3910, 92271 }, { 7173, 6745, 92291 }, { 7204, 3314, 92280 }, { 7409, 5339, 92310 }, { 7583, 5015, 92316 },
    }
    local function mothGuide(spell, required, lastGroup, rewardQuest, reward, englishReward)
        local points = {
            { map = 2413, x = .4926, y = .5434, npc = 251259, displayID = 136942, npcName = "Хранительница мотыльков Вью'там", englishNpcName = "Mothkeeper Wew'tam", boss = "Хранительница мотыльков Вью'там", englishBoss = "Mothkeeper Wew'tam", place = "Логово", englishPlace = "The Den" },
        }
        local sections = {
            { title = "Охота на мотыльков", englishTitle = "The moth hunt",
                completionFlag = { id = rewardQuest, account = true },
                text = ("Собери %d светящихся мотыльков в {zone:2413:Харандаре}. Прогресс общий для отряда. Мотыльки появляются группами по 40 на 1, 4 и 9 уровнях известности с Хара'ти. Значки на мини-карте открываются на 2, 6 и 11 уровнях."):format(required),
                englishText = ("Collect %d Glowing Moths across {zone:2413}. Your warband shares collection progress. Three groups of 40 become collectible at Hara'ti Renown 1, 4 and 9. Their minimap icons unlock at Renown 2, 6 and 11."):format(required) },
            { title = "Хранительница мотыльков", englishTitle = "Meet the mothkeeper", completionFlag = { id = 92448, account = true },
                text = "Со 2-го уровня известности при поимке мотылька может появиться ознакомительное задание {quest:92448}. Оно направит тебя в {zone:2576}, где тебя ждёт {npc:1}. Шкала над ней показывает, сколько мотыльков ты уже поймал.",
                englishText = "At Renown 2 or higher, catching a moth can start the introductory quest {quest:92448}. It sends you to {npc:1} in {zone:2576:the Den}. The bar above her shows how many moths you have caught." },
        }
        local renownLevels = { 1, 4, 9 }
        for group = 1, lastGroup do
            local first = (group - 1) * 10 + 1
            local last = group * 10
            local links, flags = {}, {}
            for index = first, last do
                local coordinate = moths[index]
                flags[#flags + 1] = coordinate[3]
                points[#points + 1] = { map = 2413, x = coordinate[1] / 10000, y = coordinate[2] / 10000,
                    boss = ("Светящийся мотылёк №%d"):format(index), englishBoss = ("Glowing Moth #%d"):format(index) }
                links[#links + 1] = ("{point:%d}"):format(#points)
            end
            local renown = renownLevels[math.ceil(group / 4)]
            local waypoints = table.concat(links, "\n")
            sections[#sections + 1] = {
                title = ("Известность %d · точки %d–%d"):format(renown, first, last),
                englishTitle = ("Renown %d · points %d–%d"):format(renown, first, last),
                text = waypoints, englishText = waypoints, completionAll = flags, account = true,
            }
        end
        sections[#sections + 1] = { title = "Награда Вью'там", englishTitle = "Wew'tam's reward",
            text = reward, englishText = englishReward, completionFlag = { id = rewardQuest, account = true } }
        return { spell = spell, points = points, sections = sections }
    end

    atlas.mountGuides[2161] = mothGuide(447173, 120, 12, 96510,
        "Поймай всех 120 мотыльков для достижения {achievement:61052}. В {zone:2576:Логове} тебя ждёт {npc:1}. Вернись и выполни {quest:96510}, чтобы получить {item:222988}.",
        "Catch all 120 moths for the {achievement:61052} achievement. Return to {npc:1} in {zone:2576:the Den} and complete {quest:96510} to receive {item:222988}.")
    atlas.mountGuides[2913] = mothGuide(1270675, 50, 8, 96502,
        "Для маунта хватит любых 50 мотыльков, например 40 из первой группы и 10 из второй. В {zone:2576:Логове} тебя ждёт {npc:1}. Вернись и выполни {quest:96502}, чтобы получить {item:263580}.",
        "Any 50 moths qualify, for example all 40 from the first group and 10 from the second. Return to {npc:1} in {zone:2576:the Den} and complete {quest:96502} to receive {item:263580}.")
end

-- https://www.wowhead.com/news/siesbarg-twelve-days-of-mounts-day-10-354209
-- https://www.wowhead.com/guide/the-war-within/azj-kahet-rares-and-treasures (Tka'ktath landing platform)
-- https://www.noob-club.ru/index.php?topic=96003.0
-- https://wow.gg/guides/siesbarg-mount-guide (waypoints and quest IDs)
atlas.mountGuides[2222] = { spell = 451489,
    points = {
        { map = 2255, x = .628, y = .666, npc = 216046 },
        { map = 2213, x = .454, y = .134, npc = 218171 },
        { map = 2213, x = .442, y = .136, npc = 228200, displayID = 119984, npcName = "Зисбарг", englishNpcName = "Siesbarg", boss = "Вознесение Зисбарга", englishBoss = "Siesbarg's ascension" },
    },
    progressSections = {
        { progressQuest = { id = 83627, point = 1 } },
        { progressQuest = { id = 83719, point = 2 } },
        { progressQuest = { id = 83720, point = 2 } },
        { progressQuest = { id = 83721, point = 2 } },
        { progressQuest = { id = 84246, point = 2 } },
        { progressQuest = { id = 83722, point = 3 } },
    },
    sections = {
        { title = "Флакон Тка'ктата", englishTitle = "Tka'ktath's vial", completionFlag = { id = 83627 },
            text = "На летающей площадке над {zone:2213:Городом Нитей} появляется {npc:1}. Дождись его. О его появлении сообщает зона. Победи его и используй {item:225952}, чтобы начать {quest:83627}. Чтобы {npc:2} принял задание, нужен 4-й уровень известности у Отрезанных Нитей.",
            englishText = "Wait for the rare {npc:1} on the floating platform above the {zone:2213} {point:1}. A zone-wide message announces his arrival. Defeat him and use {item:225952} to start {quest:83627}. You need Renown 4 with the Severed Threads to turn it in to {npc:2} {point:2}." },
        { title = "1500 хитина", englishTitle = "1,500 chitin", completionFlag = { id = 83719 },
            text = "{npc:2} выдаёт {quest:83719}. Собери 1500 × {item:225950}. Убивай нерубов в {zone:2255:Аз-Кахете} или выбери в поиске группы {journal:1271:Ара-Кару, Город Отголосков}, в режиме с соратниками. В подземелье зачищай группы до второго босса и повторяй забег. Отнеси хитин квестодателю.",
            englishText = "Accept {quest:83719} from {npc:2} {point:2} and collect 1,500 × {item:225950}. Kill nerubians in {zone:2255} or queue for {journal:1271} as a Follower Dungeon. In Ara-Kara, clear the packs up to the second boss and repeat the run. Turn the chitin in to {npc:2}." },
        { title = "1000 яда", englishTitle = "1,000 venom", completionFlag = { id = 83720 },
            text = "{npc:2} выдаёт {quest:83720}. Собери 1000 × {item:226135}. В {journal:1274:Городе Нитей} в режиме с соратниками зачищай нерубов в начале подземелья, до первого босса. Вернись с ядом к квестодателю.",
            englishText = "Accept {quest:83720} from {npc:2} {point:2} and collect 1,000 × {item:226135}. Queue for {journal:1274} as a Follower Dungeon and clear the nerubians at the start, up to the first boss. Bring the venom back to {npc:2}." },
        { title = "500 крови", englishTitle = "500 blood", completionFlag = { id = 83721 },
            text = "{npc:2} выдаёт {quest:83721}. Собери 500 × {item:226136}. Ищи вознесённых нерубов и рассекателей небес. Удобно проходить Ара-Кару с соратниками целиком, зачищая группы по пути. Отнеси кровь квестодателю.",
            englishText = "Accept {quest:83721} from {npc:2} {point:2} and collect 500 × {item:226136}. Target ascended nerubians and skyrazors. Full runs of Ara-Kara with followers let you clear the eligible packs along the way. Turn the blood in to {npc:2}." },
        { title = "Вознесение Зисбарга", englishTitle = "Siesbarg's ascension", completionFlag = { id = 83722 },
            text = "Возьми {quest:84246} и посмотри сцену вознесения. Затем {npc:3} примет {quest:83722} и отдаст {item:224150}.",
            englishText = "Accept {quest:84246} and watch the ascension. Then turn in {quest:83722} to {npc:3} and claim {item:224150}." },
    },
}

-- https://www.wowhead.com/quest=90474/the-legend-of-alnsharan
-- https://www.wowhead.com/item=255826/mysterious-skyshards
-- https://www.method.gg/guides/mounts/echo-of-alnsharan-mount-guide
-- https://www.noob-club.ru/index.php?topic=107143.0
atlas.mountGuides[2749] = { spell = 1260356, points = atlas.navigationPoints[2749],
    sections = {
        { title = "Легенда об Альн'ашаране", englishTitle = "The legend of Aln'sharan", completionFlag = { id = 90474 },
            text = "В Хар'куай {npc:1} выдаёт {quest:90467} и {quest:90468}. Если задания пока недоступны, продвинься по кампании {zone:2413:Харандара}. Пройди цепочку до {quest:90474}, чтобы открыть добычу осколков.",
            englishText = "Take {quest:90467} and {quest:90468} from {npc:1} in Har'kuai {point:1}. If she has no quests yet, advance the {zone:2413} campaign. Finish the chain through {quest:90474} to unlock skyshard drops." },
        { title = "500 осколков небес", englishTitle = "500 skyshards",
            text = "Собери 500 × {item:255826}. Они выпадают с обычных и редких противников {zone:2413:Харандара}, а также внутри местных вылазок. Осколки привязаны к отряду, поэтому собранное на разных персонажах можно объединить.",
            englishText = "Collect 500 × {item:255826} from regular enemies and rares in {zone:2413} or from enemies in the zone's delves. The shards are warbound, so you can pool them across characters." },
        { title = "Подношение у озера", englishTitle = "The lake offering",
            text = "Возьми 500 × {item:255826} и отправляйся к озеру в Хар'куай. Там тебя ждёт {npc:2}. Нажми появившуюся особую кнопку, чтобы бросить осколки в воду и получить благословение Альн'ашарана.",
            englishText = "Bring 500 × {item:255826} to {npc:2} at the lake in Har'kuai {point:2}. Use the extra action button to offer the shards and receive Aln'sharan's Blessing." },
        { title = "Догони Альн'ашарана", englishTitle = "Catch Aln'sharan", completionMount = 2749,
            text = "{npcID:242086} летает вдоль границ {zone:2413:Харандара}. Подлети к нему с благословением и щёлкни по нему правой кнопкой мыши. В сумках появится {item:256424}. Взаимодействие спешивает тебя, поэтому приготовься к падению.",
            englishText = "{npcID:242086} flies around the edge of {zone:2413}. With the blessing active, fly close and right-click him to receive {item:256424}. The interaction dismounts you, so prepare for the fall." },
    },
}

-- https://www.wowhead.com/faction=2770/slayers-duellum
-- https://www.wowhead.com/npc=258328/thraxadar
-- https://www.wowhead.com/quest=91197/collecting-remains and https://www.wowhead.com/object=554772/void-tainted-remains
-- https://www.wowhead.com/quest=89354/preparing-for-battle
-- https://www.wowhead.com/news/void-tier-2-armor-now-costs-voidlight-marl-and-field-accolades-381208 (Voidlight Marl sources)
-- https://wago.tools/db2/ParagonReputation (record 222) and https://www.wowhead.com/quest=94492/paragon-of-the-slayers-duellum
do
    local points = {
        { map = 2444, x = .3932, y = .8096, npc = 258328, boss = "Траксадар", englishBoss = "Thraxadar",
            npcName = "Траксадар", englishNpcName = "Thraxadar", place = "Высота непобедимых", englishPlace = "Masters' Perch" },
        { map = 2444, x = .388, y = .815, npc = 245976, boss = "Деминос Темный Транс", englishBoss = "Deminos Darktrance",
            npcName = "Деминос Темный Транс", englishNpcName = "Deminos Darktrance", place = "Высота непобедимых", englishPlace = "Masters' Perch" },
        { map = 2444, x = .45, y = .62, boss = "Тронутые Бездной останки", englishBoss = "Void-Tainted Remains" },
    }
    local reputation = { title = "Достигни превознесения", englishTitle = "Reach Exalted",
        completionStanding = { factionID = 2770, rank = 8 },
        text = "Лети на {zone:2444} в {zone:2405:Буре Бездны}. Выполняй локальные задания и задания на Высоте непобедимых с наградой в виде репутации {faction:2770}. На 90-м уровне {npc:2} выдаёт еженедельное задание {quest:89354}.\n\nДля повторяемого задания {quest:91197} ищи на земле {object:554772} {point:3}. Собери 50 × {item:245937} и вернись к Деминосу. Режим войны для сбора не нужен.",
        englishText = "Fly to {zone:2444} in {zone:2405}. Do world quests and Masters' Perch quests that award {faction:2770} reputation. At level 90, pick up the weekly {quest:89354} from {npc:2} {point:2}.\n\nFor the repeatable quest {quest:91197}, look for {object:554772} on the ground {point:3}. Gather 50 × {item:245937} and return to Deminos. You can gather them with War Mode off." }
    local currency = { title = "Накопи мергель", englishTitle = "Save up Voidlight Marl",
        liveProgress = true, completionCurrency = { id = 3316, amount = 6000 },
        text = "На одного саблекогтя нужно 6 000 × {currency:3316}. Ищи локальные задания Midnight, где он указан среди наград. За двух саблекогтей понадобится 12 000 × {currency:3316}.",
        englishText = "Save 6,000 × {currency:3316} for one shredclaw. Look for Midnight world quests that list it as a reward. Buying both shredclaws costs 12,000 × {currency:3316}." }

    local function registerShredclaw(mountID, spellID, itemID)
        atlas.mountGuides[mountID] = { spell = spellID, points = points, sections = {
            reputation,
            currency,
            { title = "Купи саблекогтя", englishTitle = "Buy the shredclaw", completionMount = mountID,
                text = ("На превознесении купи {item:%d} у {npc:1} на Высоте непобедимых {point:1} за 6 000 × {currency:3316}."):format(itemID),
                englishText = ("At Exalted, buy {item:%d} from {npc:1} at Masters' Perch {point:1} for 6,000 × {currency:3316}."):format(itemID) },
        } }
    end

    registerShredclaw(2791, 1261584, 257447)
    registerShredclaw(2792, 1261585, 257448)
    atlas.mountGuides[2764] = { spell = 1261332, points = points, sections = {
        reputation,
        { title = "Забирай сокровища за репутацию", englishTitle = "Claim reputation troves", completionMount = 2764,
            text = "Продолжай выполнять задания и сдавать {item:245937} после превознесения. За каждые 10 000 дополнительной репутации сдавай {quest:94492} у {npc:1} {point:1} и открывай {item:267299}. Из него может выпасть {item:257176}. Если маунт не выпал, продолжай набирать репутацию до следующего сокровища.",
            englishText = "Keep doing quests and turning in {item:245937} after reaching Exalted. For every 10,000 additional reputation, turn in {quest:94492} to {npc:1} {point:1} and open the {item:267299} for a chance at {item:257176}. If the mount doesn't drop, keep earning reputation toward the next trove." },
    } }
end

-- https://news.blizzard.com/en-us/article/24244461/face-new-challenges-and-disrupt-ritual-sites-in-12-0-5
-- https://www.wowhead.com/guide/midnight/ritual-sites-challenges-locations-rewards (entrances and tier unlocks)
-- https://www.noob-club.ru/index.php?topic=108048.0
local brokenThroneEntrance = { map = 2437, x = .297, y = .782, boss = "Вход в Разрушенный трон", englishBoss = "Broken Throne entrance" }
local enterBrokenThrone = { title = "Разрушенный трон", englishTitle = "Broken Throne",
    text = "На карте {zone:2437:Зул'Амана} проверь, что активен Разрушенный трон. Найди Любопытный обелиск у входа {point:1} и выбери сложность 2 или выше. Если 2-й уровень закрыт, сначала пройди любое активное место проведения ритуалов на 1-м уровне.",
    englishText = "Check the {zone:2437} map for an active Broken Throne. Use the Curious Obelisk at the entrance {point:1} and select Tier 2 or higher. If Tier 2 is locked, complete any active Ritual Site on Tier 1 first." }

-- https://www.wowhead.com/news/reunite-mother-and-cub-in-broken-throne-ritual-site-for-new-mount-and-pet-381438
-- https://www.wowhead.com/item=257225/witherbark-warbear-harness
atlas.mountGuides[2779] = { spell = 1261362,
    points = {
        brokenThroneEntrance,
        { map = 2585, x = .558, y = .496, npc = 263355, place = "Разрушенный трон", englishPlace = "Broken Throne" },
        { map = 2585, x = .558, y = .388, npc = 263381, displayID = 138071, npcName = "Разозленный аманийский боевой медведь", englishNpcName = "Angry Amani Warbear", boss = "Разозленный аманийский боевой медведь", englishBoss = "Angry Amani Warbear", place = "Разрушенный трон", englishPlace = "Broken Throne" },
    },
    sections = {
        { title = "Запасись мясом", englishTitle = "Bring meat",
            text = "Возьми с собой 6 × {item:242639}. Мясо можно купить на аукционе. Если в коллекции питомцев уже есть {npcID:261684}, хватит 5 × {item:242639}.",
            englishText = "Bring 6 × {item:242639}. You can buy it on the Auction House. If {npcID:261684} is already in your pet collection, you only need 5 × {item:242639}." },
        enterBrokenThrone,
        { title = "Пропавший медвежонок", englishTitle = "The lost bear cub", completionPet = 5019,
            text = "За деревом у северо-восточной лестницы прячется {npc:2}. Поговори с ним и дай 1 × {item:242639}. Полученного {item:269836} добавь в коллекцию питомцев.",
            englishText = "Find the stealthed {npc:2} behind a tree by the northeastern stairs {point:2}. Talk to him and feed him 1 × {item:242639}. Learn the {item:269836} pet from your bags." },
        { title = "Медведица у куч мяса", englishTitle = "The bear at the meat piles", completionMount = 2779,
            text = "Иди на север к обглоданному мясу {point:3} и призови питомца по имени {npcID:261684}. Подойди к кучам. Появится {npc:3}. Одолей противника в бою, затем поговори с ним и отдай 5 × {item:242639}. Ты получишь {item:257225}.",
            englishText = "Head north to the chewed meat {point:3} and summon {npcID:261684}. Approach the piles to bring out the {npc:3}. Subdue her, then talk to her and hand over 5 × {item:242639} to receive {item:257225}." },
    },
}

-- https://www.wowhead.com/guide/midnight/mounts-patch-12-0-5-models-locations
-- https://www.wowhead.com/item=269828/void-corrupted-eagle-talon
atlas.mountGuides[2961] = { spell = 1286606,
    points = {
        brokenThroneEntrance,
        { map = 2585, x = .506, y = .473, npc = 263527, displayID = 143737, npcName = "Зараженный Бездной проклятый орел", englishNpcName = "Void-Corrupted Hex Eagle", boss = "Ритуальный круг", englishBoss = "Ritual circle", place = "Разрушенный трон", englishPlace = "Broken Throne" },
        { map = 2585, x = .515, y = .478, boss = "Недостающая ритуальная свеча", englishBoss = "Misplaced Ritual Candle", place = "Разрушенный трон", englishPlace = "Broken Throne" },
    },
    sections = {
        enterBrokenThrone,
        { title = "Недостающая свеча", englishTitle = "The missing candle",
            text = "Найди фиолетовый ритуальный круг с четырьмя черепами {point:2}. На одном из них нет свечи. Подбери {item:271999} под соседним деревом {point:3} и поставь её на пустой череп.",
            englishText = "Find the purple ritual circle with four skulls {point:2}. One is missing its candle. Pick up the {item:271999} beneath the nearby tree {point:3} and put it on the empty skull." },
        { title = "Призыв орла", englishTitle = "Summon the eagle",
            text = "Когда на всех черепах стоят свечи, нажми на свечи в центре круга {point:2}. Появится {npc:2}. Победи его и забери {item:269828}.",
            englishText = "Once all four skulls have candles, interact with the candles in the center {point:2}. Defeat the {npc:2} and loot {item:269828}." },
    },
}

-- https://www.wowhead.com/guide/midnight/ritual-sites-challenges-locations-rewards
-- https://www.wowhead.com/quest=94383/ritual-interest
-- https://warcraft.wiki.gg/wiki/Ritual_Problems
-- https://www.wowhead.com/object=649380/washed-up-kelp
-- https://www.wowhead.com/npc=263617/void-touched-snapdragon
-- https://www.wowhead.com/item=270041/void-touched-snapdragon
-- https://www.wowhead.com/ru/item=270041 (kelp coordinates)
atlas.mountGuides[2964] = { spell = 1287357,
    points = {
        { map = 2393, x = .481, y = .497, boss = "Штаб натисков Бездны", englishBoss = "Void Assaults hub" },
        atlas.navigationPoints[2964][1],
        { map = 2594, x = .5344, y = .5542, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
        { map = 2594, x = .6598, y = .7415, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
        { map = 2594, x = .6198, y = .7712, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
        { map = 2594, x = .4785, y = .7209, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
        { map = 2594, x = .4082, y = .7261, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
        { map = 2594, x = .3797, y = .6360, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
        { map = 2594, x = .5008, y = .5511, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
        { map = 2594, x = .4659, y = .4598, boss = "Водоросли", englishBoss = "Washed Up Kelp" },
    },
    sections = {
        { title = "Встреться с госпожой Мракодол", englishTitle = "Meet Lady Darkglen", completionFlag = { id = 94383 },
            text = "На 90-м уровне отправляйся на балкон над базаром в Луносвете {point:1}. Начни с {quest:94380}, если задание доступно. У {npcID:257411} выполни {quest:96080} и {quest:94381}. Задание {quest:94383} выдаёт {npcID:257415}. Сдай его у {npcID:257416}.",
            englishText = "At level 90, go to the balcony above the Silvermoon Bazaar {point:1}. Start with {quest:94380} if available. Complete {quest:96080} and {quest:94381} from {npcID:257411}. Pick up {quest:94383} from {npcID:257415} and turn it in to {npcID:257416}." },
        { title = "Войди на Высоту Пронзающего Гребня", englishTitle = "Enter Daggerspine Point",
            text = "При первом посещении возьми у {npcID:257416} задание {quest:94382} и изучи отчёты. На карте {zone:2395:Лесов Вечной Песни} найди фиолетовый значок ритуала. Высота Пронзающего Гребня чередуется с Разрушенным троном при еженедельном сбросе. В активную неделю нажми на {npcID:260103} у входа {point:2}. Для маунта достаточно 1-го уровня сложности. Можно зайти одному или группой до 5 игроков.",
            englishText = "On your first visit, pick up {quest:94382} from {npcID:257416} and investigate the reports. Look for the purple Ritual Site icon on the {zone:2395} map. Daggerspine Point alternates with Broken Throne at the weekly reset. When Daggerspine Point is active, use the {npcID:260103} at the entrance {point:2}. Tier 1 is enough for the mount. Enter solo or in a party of up to five." },
        { title = "Обыщи водоросли у берега", englishTitle = "Search the kelp along the shore",
            text = "Внутри сценария ищи {object:649380}. За заход появляется до двух кучек. Обыщи их вне боя. Обычно появляются рядовые противники, но иногда выходит {npcID:263617}.\n{point:3}  {point:4}  {point:5}  {point:6}  {point:7}  {point:8}  {point:9}  {point:10}",
            englishText = "Look for {object:649380} inside the scenario. Up to two piles appear per run. Interact with them out of combat. They usually spawn regular enemies, but can bring out the {npcID:263617}.\n{point:3}  {point:4}  {point:5}  {point:6}  {point:7}  {point:8}  {point:9}  {point:10}" },
        { title = "Победи варана или начни новый заход", englishTitle = "Defeat the snapdragon or start a new run", completionMount = 2964,
            text = "Если появился {npcID:263617}, победи его. С него гарантированно выпадает {item:270041}. Если варан не появился, выйди из сценария сразу после осмотра водорослей и снова войди через {npcID:260103} {point:2}.",
            englishText = "Defeat the {npcID:263617} when it appears to loot the guaranteed {item:270041}. If it does not spawn, leave the instance and re-enter through the {npcID:260103} {point:2}. You can start a new run without completing the ritual." },
    },
}

-- https://www.wowhead.com/news/complete-max-renown-ritual-sites-for-leatherworking-void-lynx-mount-381446
-- https://www.wowhead.com/spell=1291046/rope-lynx-harness
-- https://www.wowhead.com/item=272391/pattern-rope-lynx-harness
atlas.mountGuides[2965] = { spell = 1287359,
    points = {
        brokenThroneEntrance,
        atlas.navigationPoints[2964][1],
    },
    sections = {
        { title = "Известность ритуалов", englishTitle = "Ritual Sites Renown", completionAchievement = 62622,
            text = "Подними известность мест проведения ритуалов до 8-го уровня. Проходи активный сценарий и открывай итоговый сундук. Места чередуются между Разрушенным троном в {zone:2437:Зул'Амане} {point:1} и Высотой Пронзающего Гребня в {zone:2395:Лесах Вечной Песни} {point:2}.",
            englishText = "Reach Renown 8 with Ritual Sites by completing the active scenario and opening its final chest. The sites alternate between Broken Throne in {zone:2437} {point:1} and Daggerspine Point in {zone:2395} {point:2}." },
        { title = "Рваный поводок", englishTitle = "The broken leash",
            text = "На 8-м уровне известности ищи {item:272392} в итоговом сундуке любого из двух сценариев. Поводок может выпасть даже на 1-м уровне сложности и становится персональным при получении.",
            englishText = "At Renown 8, look for the {item:272392} in the final chest of either site. It can drop as early as Tier 1 and binds when picked up." },
        { title = "Выкройка или заказ", englishTitle = "Pattern or crafting order",
            text = "Если у тебя есть 90 навыка кожевничества Midnight, выучи {item:272391}. Выкройка встречается в добыче мест проведения ритуалов и продаётся на аукционе. Если рецепт уже есть у другого кожевника, отправь ремесленный заказ и вложи {item:272392}.",
            englishText = "With 90 Midnight Leatherworking, learn {item:272391} from Ritual Site loot or the Auction House. If another leatherworker knows the recipe, place a crafting order and supply your {item:272392}." },
        { title = "Изготовь узду", englishTitle = "Craft the harness", completionMount = 2965,
            text = "Для {item:270058} нужны 1 × {item:272392}, 40 × {item:236950}, 1 × {item:244634} и 2 × {item:244636}.",
            englishText = "The {item:270058} needs 1 × {item:272392}, 40 × {item:236950}, 1 × {item:244634}, and 2 × {item:244636}." },
    },
}

-- https://www.wowhead.com/item=140495/torn-invitation
-- https://www.wowhead.com/object=252452/glimmering-treasure-chest
-- https://www.wowhead.com/item=146900/nightfallen-cache
-- https://www.wowhead.com/quest=44057/a-noble-event and https://www.wowhead.com/quest=44058/volpin-the-elusive
-- https://warcraft.wiki.gg/wiki/Volpin_the_Elusive_(quest)
local nobleEvent = { id = 44057, account = false }
atlas.mountGuides[656] = { spell = 171850,
    points = {
        { map = 680, x = .365, y = .467, npc = 97140, place = "Шал'Аран", englishPlace = "Shal'Aran" },
        { map = 680, x = .1742, y = .3156, npc = 112433 },
        { map = 680, x = .3007, y = .3558, npc = 112443 },
    },
    sections = {
        { title = "Добудь приглашение", englishTitle = "Find the invitation",
            countComplete = function()
                return atlas.hasBagItem(140495) or atlas.progressGuideSectionActive({ progressQuest = nobleEvent })
                    or atlas.questProgressStepCompleted(nobleEvent, false)
            end,
            text = "{item:140495} может выпасть из финального {object:252452} в сценарии {quest:43943}, из {item:137564} за поручение посланника или из {item:146900} за каждые 10 000 репутации сверх превознесения. Если сценарий ещё закрыт, продвигай сюжет {zone:680:Сурамара} до задания {quest:44636} у {npc:1} в Шал'Аране {point:1}.",
            englishText = "The {item:140495} can come from the final {object:252452} in {quest:43943}, a {item:137564} from the emissary, or a {item:146900} for each 10,000 reputation beyond Exalted. If the scenario is locked, progress the {zone:680} story until {npc:1} in Shal'Aran {point:1} offers {quest:44636}." },
        { title = "Отправь соратников на охоту", englishTitle = "Send your champions on the hunt",
            progressQuest = nobleEvent,
            text = "Открой {item:140495} и возьми {quest:44057}. За столом заданий своего оплота Legion выполни четыре миссии по очереди. Следующая появится после успешного завершения предыдущей. Собери все четыре награды и сдай задание в оплоте.\nОхота — {item:140561}.\nПриглашение на охоту — {item:140496}.\nПри полном параде — {item:140562}.\nСамое время — {item:140563}.",
            englishText = "Use the {item:140495} to accept {quest:44057}. Finish four missions in order at your Legion class hall mission table. Each unlocks after the previous mission succeeds. Collect all four rewards and turn in the quest at the class hall.\nOn the Hunt — {item:140561}.\nSecuring an Invitation — {item:140496}.\nAll Dressed Up — {item:140562}.\nJust in Time — {item:140563}." },
        { title = "Спаси Волпина", englishTitle = "Rescue Volpin", completionFlag = { id = 44058, account = false },
            text = "Возьми в оплоте {quest:44058}. В Сурамаре победи {npc:2} у охотничьих угодий {point:2}. Найди {npc:3} у основания большого дерева {point:3} и подойди, чтобы началась охота. Победи четырёх охотников, затем успокой лиса. Если появится предложение завершить задание, нажми его в журнале. Награда — {item:137573}.",
            englishText = "Accept {quest:44058} in the class hall. Defeat {npc:2} near the hunting grounds in Suramar {point:2}. Find {npc:3} at the foot of the large tree {point:3} and approach to start the hunt. Defeat the four hunters and calm the fox. If the quest tracker offers to complete the quest, click it. The reward is {item:137573}." },
    },
}

-- https://www.wowhead.com/quest=41192/the-right-path and https://www.wowhead.com/quest=41193/laying-to-rest
-- https://www.wow-pro.com/legion-profession-quests/
-- https://blizzardwatch.com/2023/02/08/get-spirit-echero-mount-legion-archeology/
atlas.mountGuides[779] = { spell = 196681,
    points = {
        { map = 627, x = .4062, y = .2598, npc = 93538 },
        { map = 750, x = .4591, y = .4508, npc = 103485 },
        { map = 750, x = .6452, y = .5021, npc = 103485, npcName = "Лесса Лунная Вода", englishNpcName = "Lessah Moonwater", boss = "Лесса Лунная Вода · место погребения", englishBoss = "Lessah Moonwater · burial site" },
    },
    sections = {
        { title = "Проверь ротацию археологии", englishTitle = "Check the archaeology rotation",
            completionFlag = { id = 41192, account = false, point = 1 },
            text = "В {zone:627:Даларане на Расколотых островах} зайди к {npc:1} {point:1} в магазин археологии. Если навык ещё не изучен, возьми его у Даринесс. С 45-го уровня ищи {quest:41192}. Это задание доступно две недели и возвращается примерно раз в полгода. Если доступно другое археологическое поручение, дождись нужного окна. Сдай {quest:41192} {npc:2} на верхнем ярусе Громового Тотема, рядом с распорядителем полётов.",
            englishText = "Visit {npc:1} in the archaeology shop in {zone:627:Broken Isles Dalaran}. Learn Archaeology from Dariness if you have not already. At level 45 or above, look for {quest:41192}. This quest is available for two weeks and returns roughly every six months. If Dariness offers a different archaeology quest, wait for the correct rotation. Turn in {quest:41192} to {npc:2} on the upper ring of Thunder Totem, near the flight master." },
        { title = "Собери 600 обломков костей", englishTitle = "Collect 600 bone fragments",
            countComplete = function() return atlas.hasBagItem(134095, 600) or atlas.questProgressStepCompleted(41193, false) end,
            text = "Возьми {quest:41193} у {npc:2} {point:2}. Включи отображение раскопок на карте и лети к активным участкам в {zone:650}. Применяй {spell:80451}, иди по направлению прибора и подбирай находки с {item:134095}. Если при раскопках появится {npcID:102773}, победи его ради дополнительных костей. После исчерпания участка переключись на следующий отмеченный на карте.",
            englishText = "Accept {quest:41193} from {npc:2} {point:2}. Show dig sites on the map and head to the active sites in {zone:650}. Use {spell:80451}, follow the instrument and loot finds for the {item:134095}. If an {npcID:102773} appears while digging, defeat it for extra fragments. Move to the next marked dig site after clearing one." },
        { title = "Заверши погребение", englishTitle = "Complete the burial",
            completionFlag = { id = 41193, account = false, point = 3 },
            text = "С 600 × {item:134095} вернись к Громовому Тотему. Поднимись по склону к пещере с местом погребения. Поговори с {npc:3}, дождись окончания обряда и сдай {quest:41193}, чтобы получить {item:131734}.",
            englishText = "With 600 × {item:134095}, return to Thunder Totem. Follow the uphill path to the burial cave. Speak to {npc:3}, watch the ceremony and turn in {quest:41193} for {item:131734}." },
    },
}

-- https://www.wowhead.com/guide/suramar
-- https://www.wowhead.com/achievement=11340/insurrection
-- https://www.wow-pro.com/suramar-guide/comment-page-2/
-- https://www.wowhead.com/quest=45417/the-nighthold-lord-of-the-shadow-council
-- https://www.wowhead.com/quest=45420/the-nighthold-the-eye-of-amanthul
-- https://warcraft.wiki.gg/wiki/Fate_of_the_Nightborne
-- https://warcraft.wiki.gg/wiki/Arcanist%27s_Manasaber (Nightborne can obtain the mount directly)
atlas.mountGuides[881] = { spell = 230987,
    points = {
        { map = 680, x = .366, y = .451, npc = 115710, place = "Шал'Аран", englishPlace = "Shal'Aran" },
        { map = 680, x = .4418, y = .6012, boss = "Вход в Цитадель Ночи", englishBoss = "The Nighthold entrance" },
        { map = 680, x = .365, y = .467, npc = 97140, place = "Шал'Аран", englishPlace = "Shal'Aran" },
    },
    sections = {
        { title = "Короткий путь для ночнорожденных", englishTitle = "Nightborne shortcut",
            text = "Если играешь за ночнорожденного, отправляйся в Шал'Аран. Там тебя ждёт {npc:3}. Открой окно торговли и бесплатно забери {item:142436}. Проходить рейд не нужно. Для других рас путь начинается со следующего шага.",
            englishText = "On a Nightborne character, go to Shal'Aran. Speak to {npc:3} and open her vendor window to get {item:142436} for free. You can skip the raid. For other races, start with the next step." },
        { title = "Открой Восстание", englishTitle = "Unlock Insurrection", completionFlag = { id = 43569, account = false },
            text = "Если ещё не начал Сурамар, в Аметистовой цитадели {zone:627:Даларана на Расколотых островах} возьми {quest:39985} у {npcID:90417}. Иди по основной кампании {zone:680:Сурамара}. Ориентир в {achievement:11124} — глава «Смена времен года», затем {quest:43569}. После неё продолжай сюжет в Шал'Аране {point:1}.",
            englishText = "If you have not started Suramar, go to the Violet Citadel in {zone:627:Broken Isles Dalaran} and take {quest:39985} from {npcID:90417}. Follow the main {zone:680} campaign. In {achievement:11124}, look for A Change of Seasons, then complete {quest:43569}. Continue the story in Shal'Aran {point:1}." },
        { title = "Пройди главы Восстания", englishTitle = "Complete the Insurrection chapters",
            progressQuest = { id = 44719, account = false, point = 1 },
            text = "Продвигай сюжет от «Изоляции» до «Штурма Цитадели Ночи». Список девяти глав есть в {achievement:11340}. В финале поговори с {npc:1} {point:1}, начни штурм и заверши {quest:44719} у входа в рейд {point:2}.",
            englishText = "Follow the story from Lockdown through Breaking the Nighthold. All nine chapters are listed under {achievement:11340}. At the end, speak to {npc:1} {point:1} to launch the assault, then complete {quest:44719} at the raid entrance {point:2}." },
        { title = "Победи Гул'дана", englishTitle = "Defeat Gul'dan",
            progressQuest = { id = 45417, account = false, point = 2 },
            text = "До входа в {journal:786} {point:2} возьми у Кадгара на площадке перед порталом {quest:45417}. Победи {npcID:105503} и сдай задание Кадгару на верхней площадке, пока находишься в рейде.",
            englishText = "Before entering {journal:786:the Nighthold} {point:2}, take {quest:45417} from Khadgar by the raid portal. Defeat {npcID:105503} and turn in the quest to Khadgar on the upper platform before leaving the raid." },
        { title = "Верни Глаз Аман'тула", englishTitle = "Return the Eye of Aman'Thul",
            progressQuest = { id = 45420, account = false },
            text = "Прими у Кадгара после Гул'дана {quest:45420}. Поговори с ним ещё раз для переноса Ока в {zone:627}. Заверши задание в Даларане, затем вернись в Шал'Аран {point:1}.",
            englishText = "Accept {quest:45420} from Khadgar after Gul'dan. Speak to him again to transport the Eye to {zone:627}. Finish the quest in Dalaran, then return to Shal'Aran {point:1}." },
        { title = "Получи манапарда у Талисры", englishTitle = "Obtain the manasaber from Thalyssra",
            completionMount = 881,
            text = "В Шал'Аране {npc:3} выдаёт {item:142436} ночнорожденным без прохождения рейда.\nЕсли идёшь по цепочке, в Шал'Аране возьми у {npc:1} {quest:45372} и снова поговори с ним, чтобы перенестись к Ночному Колодцу. Дождись разговора у колодца и сдай задание {npcID:116736}. Награда — {item:142436}.",
            englishText = "Nightborne can get {item:142436} from {npc:3} in Shal'Aran without raiding.\nOn the quest route, go to Shal'Aran, accept {quest:45372} from {npc:1} and speak to him again to travel to the Nightwell. Watch the conversation at the well and turn in the quest to {npcID:116736} for {item:142436}." },
    },
}

-- https://www.method.gg/guides/mounts/ruddy-sporeglider-mount-guide
-- https://www.wowhead.com/object=614483/peculiar-cauldron
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/harandar.lua
atlas.mountGuides[2713] = { spell = 1253938,
    points = {
        { map = 2413, x = .3993, y = .2267, boss = "Начало речного маршрута", englishBoss = "Start of the river route" },
        { map = 2413, x = .4704, y = .4863, boss = "Нижний участок реки", englishBoss = "Lower stretch of the river" },
        atlas.navigationPoints[2713][1],
    },
    sections = {
        { title = "Собери 150 фрагментов смолы", englishTitle = "Gather 150 resin fragments",
            liveProgress = true, countComplete = function() return atlas.hasBagItem(260531, 150) or atlas.questProgressStepCompleted(93587) end,
            text = "В {zone:2413:Харандаре} спустись в реку {point:1} и двигайся по течению {point:2}. Ищи {object:616052} под водой и у берегов. На мини-карте его не видно. Каждая находка даёт 2–7 фрагментов. Собери 150 × {item:260531}. Смолу можно передать внутри отряда.",
            englishText = "Enter the river in {zone:2413} {point:1} and follow it downstream {point:2}. Look underwater and along the banks for {object:616052}. It does not show on the minimap. Each deposit yields 2–7 fragments. Gather 150 × {item:260531}. You can transfer fragments within your Warband." },
        { title = "Открой котел под мостом", englishTitle = "Open the cauldron under the bridge", liveProgress = true, completionFlag = { id = 93587 },
            text = "Возьми с собой 150 × {item:260531} и открой {object:614483} под мостом на той же реке {point:3}. Забери {item:252017}.",
            englishText = "Bring 150 × {item:260531} to the bridge on the same river {point:3}. Open the {object:614483} underneath it and loot the {item:252017}." },
    },
}

-- https://www.method.gg/guides/mounts/untainted-grove-crawler-mount-guide
-- https://www.wowhead.com/ru/guide/midnight/harandar-rares-treasures-locations-tips-rewards
-- https://github.com/kemayo/wow-handynotes-midnight/blob/master/zones/Harandar.lua
atlas.mountGuides[2747] = { spell = 1260354,
    points = {
        { map = 2413, x = .4131, y = .6800, boss = "Грибная колотушка", englishBoss = "Fungal Mallet", place = "Деревня Фунгара", englishPlace = "Fungara Village" },
        atlas.navigationPoints[2747][1],
    },
    sections = {
        { title = "Возьми колотушку и ударь в гонг", englishTitle = "Pick up the mallet and ring the gong", liveProgress = true, completionFlag = { id = 93652 },
            text = "В деревне Фунгара спустись к оранжевой двери в скальной нише {point:1}. Нажми на {object:615908} у двери, чтобы получить одноимённый эффект {spell:1266347} на 5 минут. Пока он действует, лети на восток и ударь в {object:615907} {point:2}. Если время вышло, вернись за колотушкой.",
            englishText = "In Fungara Village, head down to the orange door in the rocky alcove {point:1}. Click the {object:615908} by the door to gain the {spell:1266347} buff for 5 minutes. Fly east and ring the {object:615907} {point:2} before the buff expires. If you run out of time, go back for the mallet." },
        { title = "Забери награду из сундука", englishTitle = "Loot the chest", liveProgress = true, completionFlag = { id = 93650 },
            text = "После удара рядом с {object:615907} {point:2} появится {object:615963}. Открой его и забери {item:256423}.",
            englishText = "Ringing the {object:615907} {point:2} spawns a {object:615963} beside it. Open the cache and loot the {item:256423}." },
    },
}

-- https://www.wowhead.com/object=613727/honored-warriors-cache
-- https://www.wowhead.com/news/new-amani-war-bear-mount-by-proving-your-worth-to-the-loa-honored-warriors-cache-380638
-- https://github.com/kemayo/wow-handynotes-midnight/blob/master/zones/Zulaman.lua
atlas.mountGuides[2778] = { spell = 1261360,
    points = {
        atlas.navigationPoints[2778][1],
        { map = 2437, x = .3269, y = .8350, npc = 255171 },
        { map = 2437, x = .3455, y = .3346, npc = 255232 },
        { map = 2437, x = .5478, y = .2239, npc = 255233 },
        { map = 2437, x = .5158, y = .8492, npc = 255231 },
    },
    sections = {
        { title = "Начни испытание у сундука", englishTitle = "Start the challenge at the cache", liveProgress = true, completionFlag = { id = 93560 },
            text = "В {zone:2437:Зул'Амане} найди большое дерево {point:1}. Вход в дупло с южной стороны. Нажми на {object:613727}, чтобы открыть доступ к четырём урнам. Собери все четыре трофея одним персонажем в любом порядке.",
            englishText = "Find the large tree in {zone:2437} {point:1} and enter through the opening on the south side. Click the {object:613727} to unlock the four urns. Collect all four tokens on the same character in any order." },
        { title = "Трофей Налоракка", englishTitle = "Nalorakk's token",
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259219) or atlas.questProgressStepCompleted(90793) end,
            text = "На островке под главным строением в логове Налоракка открой {object:613701}. Победи {npc:2} и забери {item:259219}.",
            englishText = "On the islet below the main structure in Nalorakk's Den, interact with the {object:613701}. Defeat {npc:2} and loot the {item:259219}." },
        { title = "Трофей Халаззи", englishTitle = "Halazzi's token",
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259223) or atlas.questProgressStepCompleted(90793) end,
            text = "На площадке над пещерой в храме Халаззи открой {object:613701}. Победи {npc:3} и забери {item:259223}.",
            englishText = "On the ledge above the cave at the Temple of Halazzi, interact with the {object:613701}. Defeat {npc:3} and loot the {item:259223}." },
        { title = "Трофей Джан'алай", englishTitle = "Jan'alai's token",
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259220) or atlas.questProgressStepCompleted(90793) end,
            text = "У обгоревшего дерева к югу от храма Джан'алай открой {object:613701}. Победи {npc:4} и забери {item:259220}.",
            englishText = "By the burnt tree south of the Temple of Jan'alai, interact with the {object:613701}. Defeat {npc:4} and loot the {item:259220}." },
        { title = "Трофей Акил'зон", englishTitle = "Akil'zon's token",
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259221) or atlas.questProgressStepCompleted(90793) end,
            text = "На горной площадке к югу от храма Акил'зон открой {object:613701}. Победи {npc:5} и забери {item:259221}.",
            englishText = "On the mountain ledge south of the Temple of Akil'zon, interact with the {object:613701}. Defeat {npc:5} and loot the {item:259221}." },
        { title = "Вернись к сундуку с трофеями", englishTitle = "Bring the tokens back to the cache", liveProgress = true, completionFlag = { id = 90793 },
            text = "Возьми с собой все четыре трофея: {item:259219}, {item:259223}, {item:259220} и {item:259221}. Вернись в дупло {point:1}, открой {object:613727} и забери {item:257223}.",
            englishText = "Bring all four tokens: {item:259219}, {item:259223}, {item:259220}, and {item:259221}. Return to the hollow tree {point:1}, open the {object:613727}, and loot the {item:257223}." },
    },
}

-- https://www.method.gg/guides/mounts/hexed-vilefeather-eagle-mount-guide
-- https://www.wowhead.com/object=539047/abandoned-ritual-skull
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/zul_aman.lua
atlas.mountGuides[2786] = { spell = 1261576,
    points = {
        { map = 2437, x = .4468, y = .4313, boss = "Противники у входа в подземелье", englishBoss = "Enemies outside the dungeon entrance" },
        atlas.navigationPoints[2786][1],
    },
    sections = {
        { title = "Собери 1 000 сущностей злобы", englishTitle = "Gather 1,000 Vile Essence",
            liveProgress = true, countComplete = function() return atlas.hasBagItem(259361, 1000) or atlas.questProgressStepCompleted(90794) end,
            text = "В {zone:2437:Зул'Амане} отправляйся ко входу в {journal:1315} {point:1}. Побеждай обычных и элитных противников снаружи, пока не соберёшь 1 000 × {item:259361}. Элитных противников удобнее бить в группе. Сущности можно передать внутри отряда.",
            englishText = "Head to the entrance to {journal:1315} in {zone:2437} {point:1}. Defeat regular and elite enemies outside until you collect 1,000 × {item:259361}. A group can make the elites easier to handle. You can transfer essence within your Warband." },
        { title = "Поднеси сущности к черепу", englishTitle = "Bring the essence to the skull", liveProgress = true, completionFlag = { id = 90794 },
            text = "С 1 000 × {item:259361} спустись в небольшую пещеру на нижнем ярусе {point:2}. Открой {object:539047} и забери {item:257444}.",
            englishText = "Bring 1,000 × {item:259361} into the small cave on the lower level {point:2}. Open the {object:539047} and loot the {item:257444}." },
    },
}

-- https://www.method.gg/guides/mounts/insatiable-shredclaw-mount-guide
-- https://www.wowhead.com/object=605169/final-clutch-of-predaxas
-- https://www.wowhead.com/spell=1270398/disruptive-ozone
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/voidstorm.lua
atlas.mountGuides[2790] = { spell = 1261583,
    points = {
        atlas.navigationPoints[2790][1],
        { map = 2405, x = .4994, y = .7936, boss = "Последняя кладка Предаксаса", englishBoss = "Final Clutch of Predaxas" },
    },
    sections = {
        { title = "Найди пещеру в логове Предаксаса", englishTitle = "Find the cave in the Den of Predaxas",
            text = "В {zone:2405:Буре Бездны} найди вход в пещеру в логове Предаксаса {point:1}. Спустись по проходу до комнаты с яйцами. {object:605169} находится за лабиринтом.",
            englishText = "Find the cave entrance in the Den of Predaxas in {zone:2405} {point:1}. Follow the passage down to the room full of eggs. The {object:605169} is beyond the maze." },
        { title = "Пройди между разрядами и забери кладку", englishTitle = "Dodge the shocks and loot the clutch", liveProgress = true, completionFlag = { id = 93237 },
            text = "В комнате {spell:1270398} блокирует способности. Посмотри, в каком порядке яйца бьют разрядами по полу. Держись правее яиц, дождись, пока круг на твоём пути погаснет, и перебеги к следующему безопасному месту. Попадание вернёт тебя к началу комнаты. В конце открой {object:605169} {point:2} и забери {item:257446}.",
            englishText = "{spell:1270398} blocks abilities in this room. Watch the order in which the eggs shock the floor. Keep to the right of the eggs, wait for the circle ahead to clear, and move to the next safe spot. Getting hit sends you back to the start of the room. Open the {object:605169} at the far end {point:2} and loot the {item:257446}." },
    },
}
