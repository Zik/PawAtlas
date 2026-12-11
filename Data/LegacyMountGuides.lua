local _, atlas = ...

local function point(map, x, y, boss, englishBoss, place, englishPlace, npc, displayID, approximate, names)
    return { map = map, x = x, y = y, boss = boss, englishBoss = englishBoss,
        place = place, englishPlace = englishPlace, npc = npc, displayID = displayID, approximate = approximate,
        npcName = npc and (names and names[1] or boss), englishNpcName = npc and (names and names[2] or englishBoss) }
end

local function portal(map, x, y, place, englishPlace)
    return point(map, x, y, "Грань реальности", "Edge of Reality", place, englishPlace)
end

-- https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-fishing-shack
-- https://warcraft.wiki.gg/wiki/Draenor_Angler
do
    local function fishingPoints()
        return {
            point(582, .539, .134, "Рон Эштон", "Ron Ashton", "Зашедшая Луна", "Lunarfall", 77733),
            point(590, .381, .722, "Мак'джин", "Mak'jin", "Ледяные скалы", "Frostwall", 79892),
        }
    end
    local shack = { title = "Рыбацкая хижина", englishTitle = "Fishing Shack", completionStep = { 36202, 36132 },
        text = "Развей гарнизон до 2-го уровня и изучи рыбную ловлю Дренора. Выполни цепочку у пруда.\n{side:Alliance} {npc:1} — от {quest:34194:Поиск помощников} до {quest:36202:Рыбалка в нашем гарнизоне}.\n{side:Horde} {npc:2} — от {quest:34758:Поиск помощников} до {quest:36132:Гарнизонная рыбалка}.",
        englishText = "Upgrade your garrison to level 2 and learn Draenor Fishing. Complete the quest chain by the pond.\n{side:Alliance} {npc:1} — from {quest:34194:Looking For Help} to {quest:36202:Anglin' In Our Garrison}.\n{side:Horde} {npc:2} — from {quest:34758:Looking For Help} to {quest:36132:Anglin' In Our Garrison}." }
    local upgrade = { title = "Хижина 3-го уровня", englishTitle = "Level 3 Fishing Shack",
        text = "Повысь гарнизон до 3-го уровня. Лови огромную рыбу семи видов для достижения {achievement:9462:Рыболов Дренора}. Купи у торговца чертежами {item:111928:Рыбацкая хижина, уровень 3}. Изучи чертёж, закажи улучшение за столом архитектора и заверши строительство у хижины.",
        englishText = "Upgrade your garrison to level 3. Catch all seven kinds of enormous fish for {achievement:9462:Draenor Angler}. Buy {item:111928:Fishing Shack, Level 3} from the blueprint vendor. Learn it, order the upgrade at the architect's table and finalize construction at the shack." }
    local bait = { title = "Наживка из пруда", englishTitle = "Bait from the pond",
        text = "Рыбачь в пруду гарнизона, пока не попадётся нужная рыба.\n{side:Alliance} {item:116158:Карп Зашедшей Луны}.\n{side:Horde} {item:112633:Ледоспинка студеных глубин}.",
        englishText = "Fish in the garrison pond until you catch the bait for your faction.\n{side:Alliance} {item:116158:Lunarfall Carp}.\n{side:Horde} {item:112633:Frostdeep Minnow}." }
    local cave = { title = "Обитатель пещер", englishTitle = "Cavedweller",
        text = "Используй рыбу у пруда и победи появившегося противника.\n{side:Alliance} {npcID:85715:Обитатель пещер Зашедшей Луны}.\n{side:Horde} {npcID:81171:Обитатель ледяных пещер}.\nВ добыче могут быть {item:46109:Морская черепаха} и {item:23720:Верховая черепаха}. Если не повезло, поймай ещё одну рыбу и повтори призыв.",
        englishText = "Use the fish by the pond and defeat the creature that appears.\n{side:Alliance} {npcID:85715:Lunarfall Cavedweller}.\n{side:Horde} {npcID:81171:Frostdeep Cavedweller}.\nBoth can drop the {item:46109:Sea Turtle} and the {item:23720:Riding Turtle}. If you miss out, catch another fish and summon again." }
    atlas.mountGuides[125] = { spell = 30174, points = fishingPoints(), sections = { shack, upgrade, bait, cave } }
    atlas.mountGuides[312] = { spell = 64731, points = fishingPoints(), sections = {
        { title = "Два способа ловли", englishTitle = "Two fishing routes",
            text = "Морскую черепаху можно выловить прямо из рыбных косяков Нордскола, Пандарии и зон Катаклизма. Для этого гарнизон не нужен. Следующие этапы описывают второй способ — призыв обитателей пещер в гарнизоне Дренора.",
            englishText = "You can fish up the Sea Turtle directly from schools in Northrend, Pandaria and Cataclysm zones without a garrison. The remaining steps cover the alternative route of summoning cavedwellers in your Draenor garrison." },
        shack, upgrade, bait, cave,
    } }

    -- https://warcraft.wiki.gg/wiki/Reins_of_the_Crimson_Water_Strider
    local points = fishingPoints()
    points[3] = point(418, .684, .435, "Нат Пэгл", "Nat Pagle", "Красарангские джунгли", "Krasarang Wilds", 63721)
    atlas.mountGuides[488] = { spell = 127271, points = points, sections = {
        shack, upgrade,
        { title = "Приманка для Ната", englishTitle = "Luring Nat", completionStep = { 36870, 36612 },
            text = "Доведи навык рыбной ловли Дренора до 100. Возьми задание в хижине и поймай особую рыбу.\n{side:Alliance} {npcID:85708:Сегуми} даёт {quest:36870:Приманка для Ната}. Рыбачь в {zone:539:Долине Призрачной Луны}.\n{side:Horde} {npcID:79971:Рак'джин} даёт {quest:36612:Наживка для Ната}. Рыбачь на {zone:525:Хребте Ледяного Огня}.",
            englishText = "Reach 100 Draenor Fishing. Pick up the quest at the shack and catch the special fish.\n{side:Alliance} Get {quest:36870:Luring Nat} from {npcID:85708:Segumi}. Fish in {zone:539:Shadowmoon Valley}.\n{side:Horde} Get {quest:36612:Luring Nat} from {npcID:79971:Rak'jin}. Fish in {zone:525:Frostfire Ridge}." },
        { title = "Поездка в Пандарию", englishTitle = "A trip to Pandaria",
            progressQuest = { id = 36608, name = "Поиски Ната Пэгла", englishName = "Finding Nat Pagle", point = 3 },
            text = "Возьми {quest:36608:Поиски Ната Пэгла} и отправляйся в {zone:418:Красарангские джунгли}. На причале Рыболовов тебя ждёт {npc:3}. Покажи ему улов и вернись в гарнизон.",
            englishText = "Accept {quest:36608:Finding Nat Pagle} and travel to {zone:418:Krasarang Wilds}. Show your catch to {npc:3} at Anglers Wharf and return to your garrison." },
        { title = "Нат в команде", englishTitle = "Recruit Nat",
            progressQuest = { id = 36616, name = "Рыбак в команде", englishName = "An Angler on Our Team" },
            text = "У хижины возьми {quest:36611:Настоящий дренорский рыбак}. Поймай по одной особой рыбе в каждой указанной зоне. Заверши {quest:36616:Рыбак в команде} и назначь Ната в рыбацкую хижину.",
            englishText = "Pick up {quest:36611:A True Draenor Angler} at the shack. Catch one lunker in each listed zone. Complete {quest:36616:An Angler on Our Team} and assign Nat to the Fishing Shack." },
        { title = "Дружба и монетки", englishTitle = "Friendship and coins",
            text = "Лови гигантскую рыбу в водоёмах Дренора за пределами гарнизона и сдавай её Нату в хижине. Стань его лучшим другом и накопи 100 × {item:117397:Счастливая монетка Ната}. За них {npcID:85984:Нат Пэгл} продаст {item:87791:Поводья багрового водного долгонога}.",
            englishText = "Fish for lunkers in Draenor outside the garrison and turn them in to Nat at the shack. Reach Best Friend and collect 100 × {item:117397:Nat's Lucky Coin} to buy {item:87791:Reins of the Crimson Water Strider} from {npcID:85984:Nat Pagle}." },
    } }
end

-- https://www.wowhead.com/quest=59615/every-dog-has-its-day
atlas.mountGuides[1366] = { spell = 332457,
    points = {
        point(1536, .701, .408, "Жнец душ Анка", "Soul Harvester Anka", "Малдраксус", "Maldraxxus", 175510),
        point(1536, .693, .406, "Ниина", "Neena", "Малдраксус", "Maldraxxus", 162151),
        point(1536, .550, .688, "Стол для сшивания поганищ", "Abominable Stitching Table", "Малдраксус", "Maldraxxus", 167042),
        point(1536, .442, .512, "Тахонта", "Tahonta", "Малдраксус", "Maldraxxus", 162586),
        point(1536, .551, .688, "Рафан", "Rathan", "Малдраксус", "Maldraxxus", 167150),
    },
    sections = {
        { title = "Фабрика поганищ", englishTitle = "Abomination Factory",
            text = "Вступи в ковенант некролордов в {zone:1536:Малдраксусе}. Развей фабрику поганищ до 2-го уровня и пройди обучение сшиванию поганищ.",
            englishText = "Join the Necrolords in {zone:1536:Maldraxxus}. Upgrade the Abomination Factory to rank 2 and finish the Abominable Stitching introduction." },
        { title = "Освободи Ниину", englishTitle = "Free Neena",
            progressQuest = { id = 59615, name = "Где собака зарыта", englishName = "Every Dog Has Its Day", point = 2 },
            text = "Тебе нужен {item:184354:Ключ жнеца душ}. Его носит {npc:1}. Открой клетку рядом с ней. На холме тебя будет ждать {npc:2}. Возьми {quest:59615:Где собака зарыта} и расспроси Ниину о будущем теле. На фабрике задание примет {npc:5}.",
            englishText = "Defeat {npc:1} for the {item:184354:Soul Harvester Key}. Unlock the nearby cage and follow {npc:2} to the hill. Accept {quest:59615:Every Dog Has Its Day} and ask Neena about her new body. Turn the quest in to {npc:5} at the factory." },
        { title = "Сшей тело Ниины", englishTitle = "Stitch Neena's body",
            text = "Собери 20 × {item:178061:Податливая плоть}. На фабрике используй {npc:3}. Выбери рецепт {spell:326379:Тело кадавра: \"Ниина\"}.",
            englishText = "Gather 20 × {item:178061:Malleable Flesh}. Use the {npc:3} at the factory to craft {spell:326379:Construct Body: \"Neena\"}." },
        { title = "На охоту с Нииной", englishTitle = "Hunt with Neena",
            text = "Призови Ниину и убедись, что она сопровождает тебя. Твоя цель — {npc:4}. Победи её с активной Нииной и проверь добычу на {item:182075:Костекопытный таурал}.",
            englishText = "Summon Neena and make sure she is following you. Defeat {npc:4} with Neena active and check the loot for the {item:182075:Bonehoof Tauralus}." },
    },
}

-- https://warcraft.wiki.gg/wiki/Harika_the_Horrid
atlas.mountGuides[1310] = { spell = 332882,
    points = {
        point(1525, .463, .777, "Крылобой", "Wingsmash", "Ревендрет", "Revendreth", 165327),
        point(1525, .432, .777, "Болт из Жуткой Лощины", "Dredhollow Bolt", "Ревендрет", "Revendreth", nil, nil, true),
        point(1525, .460, .785, "Харика Ужасающая", "Harika the Horrid", "Ревендрет", "Revendreth", 165290),
    },
    sections = {
        { title = "Холм Сумрачной Крипты", englishTitle = "Wanecrypt Hill",
            text = "В святилище вентиров открой проводник анимы 1-го уровня и направь аниму на холм Сумрачной Крипты в {zone:1525:Ревендрете}. Если другой игрок уже начал событие, присоединяйся к бою.",
            englishText = "Unlock the rank 1 Anima Conductor in the Venthyr sanctum and channel anima to Wanecrypt Hill in {zone:1525:Revendreth}. If another player has already started the event, join the fight." },
        { title = "Болт для баллисты", englishTitle = "A bolt for the ballista",
            text = "У баллисты ждёт {npc:1}. Возьми {quest:59607:Убить чудовище}. Ищи {item:176397:Болт из Жуткой Лощины} на земле в Жуткой Лощине {point:2}. Место появления меняется.",
            englishText = "Accept {quest:59607:Takin' Down the Beast} from {npc:1} by the ballista. Look for a {item:176397:Dredhollow Bolt} on the ground in Dredhollow {point:2}. Its location varies." },
        { title = "Выстрел по Харике", englishTitle = "Bring Harika down",
            text = "Отдай болт Крылобою и поговори с ним ещё раз, чтобы он выстрелил. Когда {npc:3} спустится, победи её и проверь добычу на {item:180461:Ужасающий грознокрыл}.",
            englishText = "Give Wingsmash the bolt and speak to him again to fire the ballista. When {npc:3} lands, defeat her and check for the {item:180461:Horrid Dredwing}." },
    },
}

-- https://warcraft.wiki.gg/wiki/Sabriel_the_Bonecleaver
atlas.mountGuides[1370] = { spell = 332466,
    points = {
        point(1536, .536, .476, "Ау'нарим", "Au'narim", "Малдраксус", "Maldraxxus", 159830),
        point(1536, .507, .474, "Сабриэль Косторуб", "Sabriel the Bonecleaver", "Малдраксус", "Maldraxxus", 168147),
    },
    sections = {
        { title = "Театр Боли", englishTitle = "Theater of Pain",
            text = "В святилище некролордов повысь проводник анимы до 3-го уровня. Направь аниму в Театр Боли в {zone:1536:Малдраксусе}. Отправляйся на открытую арену у входа в подземелье.",
            englishText = "Upgrade the Anima Conductor in the Necrolord sanctum to rank 3. Channel anima to the Theater of Pain in {zone:1536:Maldraxxus}. Go to the outdoor arena by the dungeon entrance." },
        { title = "Пять противников", englishTitle = "Five contenders",
            text = "Ежедневное задание {quest:58454:Задира} выдаёт {npc:1}. Выйди на арену и победи пятерых претендентов.",
            englishText = "Accept the daily quest {quest:58454:Spoiling For A Fight} from {npc:1}. Enter the arena and defeat five contenders." },
        { title = "Бой с Сабриэль", englishTitle = "Fight Sabriel",
            completionCriterion = { achievement = 14802, id = 48874 },
            text = "Останься на арене. После пятой победы появится {npc:2}. Победи её и проверь добычу на {item:181815:Бронированный костекопытный таурал}.",
            englishText = "Stay in the arena. After the fifth victory, {npc:2} appears. Defeat her and check the loot for the {item:181815:Armored Bonehoof Tauralus}." },
    },
}

-- https://www.wowhead.com/quest=29032/get-them-while-theyre-young
-- https://www.wowhead.com/quest=29034/they-grow-up-so-fast
atlas.mountGuides[55] = { spell = 17229,
    points = {
        point(83, .466, .176, "Риверн Холодный Ветер", "Rivern Frostwind", "Зимние Ключи", "Winterspring", 10618, 10190),
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            progressQuest = { id = 29032, name = "Начни тренировки, пока они еще маленькие", englishName = "Get Them While They're Young", point = 1 },
            text = "{side:Alliance} Отправляйся на Скалу Ледопардов в {zone:83:Зимних Ключах}. Задание выдаёт {npc:1}. Возьми {quest:29032:Начни тренировки, пока они еще маленькие}. Собери восемь детенышей у ближайших логовищ и отнеси их Риверну.",
            englishText = "{side:Alliance} Go to Frostsaber Rock in {zone:83:Winterspring}. Accept {quest:29032:Get Them While They're Young} from {npc:1:Rivern Frostwind}. Gather eight cubs from the nearby dens and return them to Rivern." },
        { title = "Ежедневный уход", englishTitle = "Daily care",
            text = "Возьми финальное задание {quest:29034:Они так быстро растут} и используй {item:68646:Детеныш ледопарда Зимних Ключей} в {zone:83:Зимних Ключах}. Призывай детеныша после ежедневного сброса. Он предложит одно из заданий для этой зоны: {quest:29035:Аппетит детеныша ледопарда}, {quest:29037:\"Взять взаймы\" у фурболгов Зимней Спячки}, {quest:29038:Практика охоты} или {quest:29040:Первая игрушка детеныша ледопарда}. Сдавай его детенышу, чтобы получить 1 × {item:68644:Ус детеныша ледопарда Зимних Ключей}.",
            englishText = "Accept the final quest {quest:29034:They Grow Up So Fast} and use the {item:68646:Winterspring Cub} in {zone:83:Winterspring}. Summon the cub after each daily reset. It offers one of four quests in the zone: {quest:29035:A Cub's Cravings}, {quest:29037:'Borrowing' From the Winterfall}, {quest:29038:Hunting Practice}, or {quest:29040:Cub's First Toy}. Turn it in to the cub for 1 × {item:68644:Winterspring Cub Whisker}." },
        { title = "Сдать задание и забрать поводья", englishTitle = "Turn in the quest and claim the reins",
            completionFlag = { id = 29034, point = 1 },
            text = "{npc:1} ждёт последние припасы. Принеси ему 20 × {item:68644:Ус детеныша ледопарда Зимних Ключей}, 20 × {item:14047:Руническая ткань}, 20 × {item:8170:Грубая кожа} и {gold:80}. Сдай {quest:29034:Они так быстро растут} и используй {item:13086:Поводья ледопарда Зимних Ключей}.",
            englishText = "Bring {npc:1:Rivern Frostwind} 20 × {item:68644:Winterspring Cub Whisker}, 20 × {item:14047:Runecloth}, 20 × {item:8170:Rugged Leather}, and {gold:80}. Turn in {quest:29034:They Grow Up So Fast} and use the {item:13086:Reins of the Winterspring Frostsaber}." },
    },
}

-- https://www.wowhead.com/quest=13850/toxic-tolerance
-- https://www.wowhead.com/quest=13887/venomhide-eggs
-- https://www.wowhead.com/quest=13906/they-grow-up-so-fast
atlas.mountGuides[311] = { spell = 64659,
    points = {
        point(78, .714, .738, "Мор'век", "Mor'vek", "Кратер Ун'Горо", "Un'Goro Crater", 11701, 11667),
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            progressQuest = { id = 13850, name = "Иммунитет к яду", englishName = "Toxic Tolerance", point = 1 },
            text = "{side:Horde} Отправляйся на юго-восток {zone:78:Кратера Ун'Горо}. Там {npc:1} выдаёт задание {quest:13850:Иммунитет к яду}. Атакуй ближайших ядошкурых равазавров, пока их яд не подействует на тебя 20 раз. Если они гибнут от одного удара, сними оружие и бей без способностей.",
            englishText = "{side:Horde} Find {npc:1:Mor'vek} in southeastern {zone:78:Un'Goro Crater} and accept {quest:13850:Toxic Tolerance}. Attack nearby venomhide ravasaurs until their poison affects you 20 times. If they die in one hit, unequip your weapon and use basic attacks." },
        { title = "Яйца равазавра", englishTitle = "Venomhide eggs",
            progressQuest = { id = 13887, name = "Яйца ядошкурого равазавра", englishName = "Venomhide Eggs", point = 1 },
            text = "{npc:1} предлагает {quest:13887:Яйца ядошкурого равазавра}. Собери 4 × {item:46364:Яйцо ядошкурого равазавра} в Заболоченных землях рядом с ним. Ищи светлые яйца в гнездах и возвращайся к наставнику.",
            englishText = "Accept {quest:13887:Venomhide Eggs} from {npc:1:Mor'vek}. Pick up 4 × {item:46364:Venomhide Ravasaur Egg} in the nearby Marshlands. Look for pale eggs in the nests, then return to your trainer." },
        { title = "Ежедневный уход", englishTitle = "Daily care",
            text = "Возьми {quest:13906:Они так быстро растут} и призови {item:46362:Равазаврик}. Предмет работает в {zone:78:Кратере Ун'Горо}, {zone:71:Танарисе} и {zone:81:Силитусе}. После ежедневного сброса равазаврик предложит одно задание: {quest:13889:Бедный, голодный равазаврик}, {quest:13903:Обед из улья Гориши}, {quest:13904:Всмятку, в мешочек или сырые?} или {quest:13905:Перья опаляющего руха}. Сдавай задание равазаврику, чтобы получить 1 × {item:47196:Молочный зуб равазавра}.",
            englishText = "Accept {quest:13906:They Grow Up So Fast} and summon the {item:46362:Venomhide Hatchling}. The item works in {zone:78:Un'Goro Crater}, {zone:71:Tanaris}, and {zone:81:Silithus}. After each daily reset, the hatchling offers one quest: {quest:13889:Hungry, Hungry Hatchling}, {quest:13903:Gorishi Grub}, {quest:13904:Poached, Scrambled, Or Raw?}, or {quest:13905:Searing Roc Feathers}. Turn the quest in to the hatchling for 1 × {item:47196:Venomhide Baby Tooth}." },
        { title = "Сдать задание и забрать свисток", englishTitle = "Turn in the quest and claim the whistle",
            completionFlag = { id = 13906, point = 1 },
            text = "{npc:1} ждёт последние припасы. Принеси ему 20 × {item:47196:Молочный зуб равазавра}, 20 × {item:14047:Руническая ткань}, 20 × {item:8170:Грубая кожа} и {gold:80}. Сдай {quest:13906:Они так быстро растут} и используй {item:46102:Свисток ядошкурого равазавра}.",
            englishText = "Bring {npc:1:Mor'vek} 20 × {item:47196:Venomhide Baby Tooth}, 20 × {item:14047:Runecloth}, 20 × {item:8170:Rugged Leather}, and {gold:80}. Turn in {quest:13906:They Grow Up So Fast} and use the {item:46102:Whistle of the Venomhide Ravasaur}." },
    },
}

-- https://news.blizzard.com/en-us/article/23405210/visions-of-nzoth-mounts-pets-and-more
-- https://www.wowhead.com/npc=162765/friendly-alpaca
-- https://www.wowhead.com/item=174858/gersahl-greens
-- https://www.wowhead.com/npc=162419/zidormi
do
    local function alpaca(x, y)
        return point(1527, x, y, "Дружелюбная альпака", "Friendly Alpaca", "Ульдум", "Uldum", 162765, 87967)
    end
    atlas.mountGuides[1329] = { spell = 316802,
        points = {
            point(1527, .590, .630, "Побеги герсали", "Gersahl Greens", "Ульдум", "Uldum"),
            point(1527, .596, .7993, "Побеги герсали", "Gersahl Greens", "Ульдум", "Uldum"),
            alpaca(.152, .620), alpaca(.248, .094), alpaca(.282, .496), alpaca(.308, .290),
            alpaca(.388, .096), alpaca(.426, .700), alpaca(.464, .486), alpaca(.536, .184),
            alpaca(.556, .706), alpaca(.636, .150), alpaca(.636, .526), alpaca(.706, .390), alpaca(.766, .682),
            point(249, .560, .352, "Зидорми", "Zidormi", "Рамкахен", "Ramkahen", 162419, 27756),
        },
        sections = {
            { title = "С чего начать", englishTitle = "Getting started",
                text = "Отправляйся в {zone:1527:Ульдум} в фазе «Видения Н'Зота». Если Ульдум в старой фазе, поговори с {npc:16} у Рамкахена. Если фаза недоступна, начни кампанию «Видения Н'Зота» и открой нападения в Ульдуме. Собери вдоль реки Вир'наал 7 × {item:174858:Побеги герсали}. Примеры мест сбора {point:1} {point:2}. Профессия не нужна.",
                englishText = "Go to {zone:1527:Uldum} in the Visions of N'Zoth phase. If you are in the older phase, speak to {npc:16:Zidormi} near Ramkahen. If the phase is unavailable, start the Visions of N'Zoth campaign and unlock Uldum assaults. Gather 7 × {item:174858:Gersahl Greens} along the Vir'naal River. Example gathering spots {point:1} {point:2}. No profession is required." },
            { title = "Найти и покормить альпаку", englishTitle = "Find and feed the alpaca",
                text = "{npc:3} появляется в одной из отмеченных точек. Облети их {point:4} {point:5} {point:6} {point:7} {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14} {point:15}. Она задерживается ненадолго. Сдай ей {quest:58879:Добряк среди альпак} за 1 × {item:174858:Побеги герсали}. Повтори одним персонажем семь раз в разные дни.",
                englishText = "Fly around the spawn points for the {npc:3:Friendly Alpaca} {point:4} {point:5} {point:6} {point:7} {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14} {point:15}. The alpaca appears briefly at one of these spots anywhere in the zone. Turn in {quest:58879:Alpaca It Up} for 1 × {item:174858:Gersahl Greens}. Do this seven times on different days with the same character." },
            { title = "Забрать поводья", englishTitle = "Claim the reins", completionFlag = { id = 58887 },
                text = "После седьмого кормления снова поговори с альпакой. Возьми и сразу сдай {quest:58887:Альпачиный взгляд}, затем используй {item:174859:Поводья курчавой альпаки}.",
                englishText = "After the seventh feeding, speak to the alpaca again. Accept and turn in {quest:58887:Alpaca It In}, then use the {item:174859:Reins of the Springfur Alpaca}." },
        },
    }
end

-- https://www.wowhead.com/npc=173468/dead-blanchy
-- https://www.wowhead.com/item=182614/blanchys-reins
-- https://github.com/kemayo/wow-handynotes-shadowlandstreasures/blob/d2eae12836b230bc60d5881ea3ad0c64bfeadf94/zones/Revendreth.lua#L228-L246
atlas.mountGuides[1414] = { spell = 339588,
    points = {
        point(1525, .6313, .4311, "Мертвая Савраска", "Dead Blanchy", "Ревендрет", "Revendreth", 173468, 98448),
        point(52, .5514, .2742, "Мешок с овсом", "Sack of Oats", "Западный Край", "Westfall"),
        point(52, .5626, .3017, "Мешок с овсом", "Sack of Oats", "Западный Край", "Westfall"),
        point(52, .5216, .3356, "Мешок с овсом", "Sack of Oats", "Западный Край", "Westfall"),
        point(52, .5102, .3908, "Мешок с овсом", "Sack of Oats", "Западный Край", "Westfall"),
        point(52, .4657, .3779, "Мешок с овсом", "Sack of Oats", "Западный Край", "Westfall"),
        point(1525, .6339, .6175, "Смехорез", "Snickersnee", "Темный Приют", "Darkhaven", 173570, 92384),
        point(1525, .7033, .5905, "Подкова", "Horseshoe", "Ревендрет", "Revendreth"),
        point(1525, .7452, .5784, "Подкова", "Horseshoe", "Ревендрет", "Revendreth"),
        point(1525, .6422, .5842, "Подкова", "Horseshoe", "Ревендрет", "Revendreth"),
        point(1525, .6518, .7411, "Подкова", "Horseshoe", "Ревендрет", "Revendreth"),
        point(1525, .6814, .6886, "Подкова", "Horseshoe", "Ревендрет", "Revendreth"),
        point(1525, .6128, .6941, "Подкова", "Horseshoe", "Ревендрет", "Revendreth"),
        point(1525, .6320, .6572, "Подкова", "Horseshoe", "Ревендрет", "Revendreth"),
        point(1525, .6332, .6159, "Пустое ведро для воды", "Empty Water Bucket", "Темный Приют", "Darkhaven"),
        point(1565, .5317, .3511, "Набрать воду", "Fill the bucket", "Арденвельд", "Ardenweald"),
        point(1525, .5113, .788, "Та'тру", "Ta'tru", "Ночной рынок", "Night Market", 171808, 93583),
        point(1525, .4085, .4667, "Мимс", "Mims", "Лазейка", "Hole in the Wall", 167815, 98050),
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            text = "Собери припасы заранее. {npc:1} появляется в {zone:1525:Ревендрете} к северу от Темного Приюта. Когда она побежит вдоль реки, встань у нее на пути. Она остановится при столкновении с игроком, и с ней можно будет поговорить. Принеси подношения по порядку одним персонажем, по одному после каждого ежедневного сброса. Дни можно пропускать.",
            englishText = "Gather the supplies ahead of time. Wait for {npc:1:Dead Blanchy} in {zone:1525:Revendreth} north of Darkhaven. When she runs along the river, get in her path. She stops when she runs into a player, and you can speak to her. Bring the offerings in order on one character, one per daily reset. You can skip days." },
        { title = "1. Овес", englishTitle = "1. Oats", completionFlag = { id = 62038 },
            text = "Собери 8 × {item:182581:Горсть овса}. У полей ищи {object:357515:Мешок овса} в {zone:52:Западном Крае} {point:2} {point:3} {point:4} {point:5} {point:6}. Овёс ждёт {npc:1}. Отдай ей собранное.",
            englishText = "Collect 8 × {item:182581:Handful of Oats} by looting the {object:357515:Sack of Oats} in the fields of {zone:52:Westfall} {point:2} {point:3} {point:4} {point:5} {point:6}. Give the oats to {npc:1:Dead Blanchy}." },
        { title = "2. Щетка", englishTitle = "2. Brush", completionFlag = { id = 62042 },
            text = "{npc:7} в Темном Приюте даст {item:182585:Щетка для груминга}. Её ждёт {npc:1}.",
            englishText = "Ask {npc:7:Snickersnee} in Darkhaven for a {item:182585:Grooming Brush} and take it to {npc:1:Dead Blanchy}." },
        { title = "3. Подковы", englishTitle = "3. Horseshoes", completionFlag = { id = 62047 },
            text = "Подбери 4 × {item:182595:Прочная подкова} у дорог к югу и востоку от Темного Приюта {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14}. Подковы ждёт {npc:1}. Отнеси их ей.",
            englishText = "Pick up 4 × {item:182595:Sturdy Horseshoe} along the roads south and east of Darkhaven {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14}. Take them to {npc:1:Dead Blanchy}." },
        { title = "4. Вода", englishTitle = "4. Water", completionFlag = { id = 62049 },
            text = "Подбери {item:182620:Пустое ведро для воды} рядом с повозкой в Темном Приюте {point:15}. Используй его у воды в {zone:1533:Бастионе} или {zone:1565:Арденвельде} {point:16}, чтобы получить {item:182599:Ведро с чистой водой}. Воду ждёт {npc:1}. Отнеси ведро ей.",
            englishText = "Pick up the {item:182620:Empty Water Bucket} by the carriage in Darkhaven {point:15}. Use it at water in {zone:1533:Bastion} or {zone:1565:Ardenweald} {point:16} to get a {item:182599:Bucket of Clean Water}. Take it to {npc:1:Dead Blanchy}." },
        { title = "5. Чепрак", englishTitle = "5. Saddle blanket", completionFlag = { id = 62048 },
            text = "Купи {item:182597:Удобный чепрак} у {npc:17} на Ночном рынке. Проверь в его торговом окне, какие материалы или валюту он принимает. Чепрак ждёт {npc:1}. Отнеси его ей.",
            englishText = "Buy a {item:182597:Comfortable Saddle Blanket} from {npc:17:Ta'tru} in the Night Market. Check the merchant window for the materials or currency he accepts. Take the blanket to {npc:1:Dead Blanchy}." },
        { title = "6. Яблоки и поводья", englishTitle = "6. Apples and reins", completionFlag = { id = 62050 },
            text = "{npc:18} продаёт яблоки. Купи 3 × {item:179271:Яблоко Жуткой Лощины}. Вход к торговцу проходит между ног великана над точкой полета «Обугленные бастионы». Яблоки ждёт {npc:1}. Отдай их ей и забери {item:182614:Поводья Савраски}.",
            englishText = "Buy 3 × {item:179271:Dredhollow Apple} from {npc:18:Mims}. To reach him, go uphill from the Charred Ramparts flight point and pass between the giant's legs. Give the apples to {npc:1:Dead Blanchy} for {item:182614:Blanchy's Reins}." },
    },
}

-- https://www.wowhead.com/guide/voidtalon-of-the-dark-star-mount
-- https://warcraft-secrets.com/guides/voidtalon-of-the-dark-star
-- https://www.noob-club.ru/index.php?topic=35395.0
atlas.mountGuides[682] = { spell = 179478,
    points = {
        portal(539, .517, .748, "Долина Призрачной Луны", "Shadowmoon Valley"),
        portal(539, .503, .715, "Долина Призрачной Луны", "Shadowmoon Valley"),
        portal(539, .488, .702, "Долина Призрачной Луны", "Shadowmoon Valley"),
        portal(539, .466, .702, "Долина Призрачной Луны", "Shadowmoon Valley"),
        portal(539, .436, .713, "Долина Призрачной Луны", "Shadowmoon Valley"),
        portal(539, .419, .756, "Долина Призрачной Луны", "Shadowmoon Valley"),
        portal(525, .480, .274, "Хребет Ледяного Огня", "Frostfire Ridge"),
        portal(525, .511, .199, "Хребет Ледяного Огня", "Frostfire Ridge"),
        portal(525, .524, .182, "Хребет Ледяного Огня", "Frostfire Ridge"),
        portal(525, .538, .173, "Хребет Ледяного Огня", "Frostfire Ridge"),
        portal(543, .432, .342, "Горгронд", "Gorgrond"),
        portal(543, .516, .386, "Горгронд", "Gorgrond"),
        portal(543, .540, .458, "Горгронд", "Gorgrond"),
        portal(543, .560, .406, "Горгронд", "Gorgrond"),
        portal(535, .399, .556, "Таладор", "Talador"),
        portal(535, .462, .525, "Таладор", "Talador"),
        portal(535, .471, .488, "Таладор", "Talador"),
        portal(535, .521, .411, "Таладор", "Talador"),
        portal(535, .527, .344, "Таладор", "Talador"),
        portal(535, .509, .324, "Таладор", "Talador"),
        portal(535, .522, .259, "Таладор", "Talador"),
        portal(550, .572, .265, "Награнд", "Nagrand"),
        portal(550, .440, .308, "Награнд", "Nagrand"),
        portal(550, .405, .476, "Награнд", "Nagrand"),
        portal(542, .609, .112, "Пики Арака", "Spires of Arak"),
        portal(542, .468, .202, "Пики Арака", "Spires of Arak"),
        portal(542, .364, .183, "Пики Арака", "Spires of Arak"),
        portal(542, .504, .063, "Пики Арака", "Spires of Arak"),
    },
    sections = {
        { title = "Поиск портала", englishTitle = "Finding the portal",
            text = "В Дреноре времён Warlords of Draenor ищи небольшой фиолетовый портал «Грань реальности». Он ненадолго появляется в одной из отмеченных точек. Если хочешь караулить небольшой участок, начни с тесной группы точек на {zone:525:Хребте Ледяного Огня} или в {zone:539:Долине Призрачной Луны}. Режим войны и время Хроми влияют на фазу. После сброса зоны жди хотя бы 48 часов. После исчезновения портала следующее появление возможно не раньше чем через 2 часа, если его не использовали, и через 8 часов, если использовали.",
            englishText = "Look for a small purple Edge of Reality portal in Warlords of Draenor zones. It appears briefly at one of the marked spots. To camp a compact area, start with the close clusters in {zone:525:Frostfire Ridge} or {zone:539:Shadowmoon Valley}. War Mode and Chromie Time affect your phase. Allow at least 48 hours after a zone reset. Once a portal disappears, the earliest possible respawn is two hours if nobody used it or eight hours if someone claimed it." },
        { title = "Долина Призрачной Луны и Хребет Ледяного Огня", englishTitle = "Shadowmoon Valley and Frostfire Ridge",
            text = "{zone:539:Долина Призрачной Луны} {point:1} {point:2} {point:3} {point:4} {point:5} {point:6}\n{zone:525:Хребет Ледяного Огня} {point:7} {point:8} {point:9} {point:10}",
            englishText = "{zone:539:Shadowmoon Valley} {point:1} {point:2} {point:3} {point:4} {point:5} {point:6}\n{zone:525:Frostfire Ridge} {point:7} {point:8} {point:9} {point:10}" },
        { title = "Горгронд и Таладор", englishTitle = "Gorgrond and Talador",
            text = "{zone:543:Горгронд} {point:11} {point:12} {point:13} {point:14}\n{zone:535:Таладор} {point:15} {point:16} {point:17} {point:18} {point:19} {point:20} {point:21}",
            englishText = "{zone:543:Gorgrond} {point:11} {point:12} {point:13} {point:14}\n{zone:535:Talador} {point:15} {point:16} {point:17} {point:18} {point:19} {point:20} {point:21}" },
        { title = "Награнд и Пики Арака", englishTitle = "Nagrand and Spires of Arak",
            text = "{zone:550:Награнд} {point:22} {point:23} {point:24}\n{zone:542:Пики Арака} {point:25} {point:26} {point:27} {point:28}",
            englishText = "{zone:550:Nagrand} {point:22} {point:23} {point:24}\n{zone:542:Spires of Arak} {point:25} {point:26} {point:27} {point:28}" },
        { title = "Вход и яйцо", englishTitle = "Entering and looting the egg", completionMount = 682,
            text = "Нажми на портал сразу, как увидишь. Им может воспользоваться один игрок. Внутри подойди к телу птицы и забери из яйца {item:121815:Коготь Бездны Темной Звезды} до выхода из сценария. Если портал закрылся при попытке входа из группы, проверь внутриигровую почту.",
            englishText = "Click the portal as soon as you see it. One player can claim it. Inside, approach the fallen bird and loot {item:121815:Voidtalon of the Dark Star} from the egg before leaving the scenario. If the portal closes as you try to enter while grouped, check your in-game mailbox." },
    },
}

-- https://www.wowhead.com/guide/kosumoth-the-hungering-secret-mount-pet
-- https://warcraft-secrets.com/guides/kosumoth-the-hungering
-- https://www.noob-club.ru/index.php?topic=42565.0
atlas.mountGuides[838] = { spell = 223018,
    points = {
        point(646, .3745, .7164, "Драк'тул", "Drak'thul", "Расколотый берег", "Broken Shore", 102695, 71795),
        point(646, .585, .541, "Вход в пещеру", "Cave entrance", "Расколотый берег", "Broken Shore"),
        point(630, .380, .374, "Вход к сфере 1", "Orb 1 entrance", "Азсуна", "Azsuna"),
        point(634, .339, .759, "Вход к сфере 2", "Orb 2 entrance", "Штормхейм", "Stormheim"),
        point(641, .415, .813, "Вход к сфере 3", "Orb 3 entrance", "Валь'шара", "Val'sharah"),
        point(646, .292, .784, "Вход к сфере 4", "Orb 4 entrance", "Расколотый берег", "Broken Shore"),
        point(630, .593, .131, "Вход к сфере 5", "Orb 5 entrance", "Азсуна", "Azsuna"),
        point(619, .673, .148, "Вход к сфере 6", "Orb 6 entrance", "Расколотые острова", "Broken Isles"),
        point(650, .558, .385, "Вход к сфере 7", "Orb 7 entrance", "Крутогорье", "Highmountain"),
        point(630, .540, .261, "Вход к сфере 8", "Orb 8 entrance", "Азсуна", "Azsuna"),
        point(790, .792, .891, "Затонувший корабль", "Shipwreck", "Око Азшары", "Eye of Azshara"),
        point(790, .4696, .5009, "Косумот Алчущий", "Kosumoth the Hungering", "Око Азшары", "Eye of Azshara", 111573, 71850),
        point(641, .416, .818, "Чародейский прислужник", "Arcane Servitor", "Валь'шара", "Val'sharah", 111509, 61125),
    },
    sections = {
        { title = "Расколотый берег · Драк'тул", englishTitle = "Broken Shore · Drak'thul", completionFlag = { id = 43729 },
            text = "Открой локальные задания Legion и проходи загадку одним персонажем. {npc:1} ждёт на берегу. Поговори с ним. Войди в пещеру {point:2}, дойди до конца и открой {object:252412:Куча грязи} и подбери {item:139783:Видавшая виды реликвия}. Вернись к нему и перебери все варианты разговора. После этого нажимай на сферы строго по порядку.",
            englishText = "Unlock Legion world quests and complete the puzzle on a single character. Speak with {npc:1:Drak'thul}. Enter the cave {point:2} and click the {object:252412:Mound of Dirt} at the back to get the {item:139783:Weathered Relic}. Return to him and exhaust his dialogue. Then click the orbs in order." },
        { title = "Сферы 1–3", englishTitle = "Orbs 1–3", completionFlag = { id = 43732 },
            text = "1. {zone:630:Азсуна} {point:3}. У деревьев пролезь сквозь кусты в скрытую пещеру, где лежит {object:252434:Алчущая сфера}.\n2. {zone:634:Штормхейм} {point:4}. Вход скрыт за деревом. {object:252557:Алчущая сфера} лежит за призраком.\n3. {zone:641:Валь'шара} {point:5}. Вход закрыт кустами. У круглого столика перепрыгни камни слева и проверь пол за тем местом, где стоит {npc:13}. Там лежит {object:252558:Алчущая сфера}.",
            englishText = "1. {zone:630:Azsuna} {point:3}. Push past the brush near the trees to enter the hidden cave and click the {object:252434:Hungering Orb}.\n2. {zone:634:Stormheim} {point:4}. The entrance is behind a tree, and the {object:252557:Hungering Orb} is behind the ghost.\n3. {zone:641:Val'sharah} {point:5}. Enter through the brush. At the round table, jump over the rocks on the left and look for the {object:252558:Hungering Orb} behind the {npc:13:Arcane Servitor}." },
        { title = "Сферы 4–6", englishTitle = "Orbs 4–6", completionFlag = { id = 43735 },
            text = "4. {zone:646:Расколотый берег} {point:6}. Нырни в проход между камнями и обходи гейзеры. В конце пещеры лежит {object:252559:Алчущая сфера}.\n5. {zone:630:Азсуна} {point:7}. Ищи бурые кусты между кристаллами. {object:252560:Алчущая сфера} лежит внутри круглого обломка на полу.\n6. К северу от {zone:635:острова Брошенного Щита} {point:8}. Переключись на карту {zone:619:Расколотых островов}. Нырни ниже большой белой акулы ко входу в пещеру. Внутри лежит {object:252561:Алчущая сфера}.",
            englishText = "4. {zone:646:Broken Shore} {point:6}. Dive into the opening between the rocks and avoid the geysers on the way to the {object:252559:Hungering Orb}.\n5. {zone:630:Azsuna} {point:7}. Look for brown brush among the crystals. The {object:252560:Hungering Orb} is tucked inside a round object on the cave floor.\n6. North of {zone:635:Shield's Rest} {point:8}. Use the {zone:619:Broken Isles} map and dive below the great white shark to reach the cave containing the {object:252561:Hungering Orb}." },
        { title = "Сферы 7–9", englishTitle = "Orbs 7–9", completionFlag = { id = 43760 },
            text = "7. {zone:650:Крутогорье} {point:9}. Войди через кусты правее открытой пещеры. {object:252562:Алчущая сфера} лежит внутри черепа.\n8. {zone:630:Азсуна} {point:10}. Вход в пещеру скрыт кустами. Внутри тоже спрятана {object:252563:Алчущая сфера}.\n9. {zone:790:Око Азшары в открытом мире} {point:11}. Заплыви в затонувший корабль снизу, поднимись внутри и проплыви через узкие проёмы. В конце корабля нырни к водорослям слева. За ними пещера, где справа между сталагмитами лежит {object:252564:Алчущая сфера}. Пригодится подводное дыхание.",
            englishText = "7. {zone:650:Highmountain} {point:9}. Take the hidden entrance in the brush to the right of the open cave. The {object:252562:Hungering Orb} is inside a skull.\n8. {zone:630:Azsuna} {point:10}. Brush hides both the cave entrance and the {object:252563:Hungering Orb}.\n9. {zone:790:Open-world Eye of Azshara} {point:11}. Enter the wreck from below, swim up through the interior, then pass through the narrow openings. At the far end, dive towards the kelp on the left. There is a cave behind it with the {object:252564:Hungering Orb} between stalagmites on the right. Water breathing helps." },
        { title = "Сфера 10 · у Драк’тула", englishTitle = "Orb 10 · Drak’thul", completionFlag = { id = 43761 },
            text = "На столе за {npc:1} лежит {object:252565:Алчущая сфера}. Нажми на неё.",
            englishText = "Click the {object:252565:Hungering Orb} on the table behind {npc:1:Drak'thul}." },
        { title = "Локальное задание Косумота", englishTitle = "Kosumoth’s world quest", key = "Orb 10 and the world quest",
            text = "Снова поговори с {npc:1}. В {zone:790:открытом мире Ока Азшары} появится задание {quest:43798:ОЧЕНЬ ОПАСЕН: Косумот Алчущий}. Посмотри награду на карте. Если указан {item:138201:Обитатель глубин}, цель задания — {npc:12}. Победи его. Если указан питомец, проверяй награду после смены двухнедельного цикла. В пределах региона награда одна для всех персонажей.",
            englishText = "Speak to {npc:1:Drak'thul} again to unlock {quest:43798:DANGER: Kosumoth the Hungering} in {zone:790:open-world Eye of Azshara}. Check the quest reward on the map. When it shows {item:138201:Fathom Dweller}, kill {npc:12} to complete the quest. If it shows the pet, check again after the two-week rotation. The reward is shared across the region." },
    },
}

-- https://www.wowhead.com/guide/return-to-karazhan-dungeon-strategy
-- https://www.wowhead.com/npc=114895/nightbane
-- https://www.youtube.com/watch?v=fuXmvMLsyTc
atlas.mountGuides[883] = { spell = 231428,
    points = {
        point(42, .470, .699, "Вход в Возвращение в Каражан", "Return to Karazhan entrance", "Перевал Мертвого Ветра", "Deadwind Pass"),
        point(812, .836, .500, "Благочестивая дева", "Maiden of Virtue", "Возвращение в Каражан", "Return to Karazhan", 113971, 16198),
        point(811, .271, .639, "Мороуз", "Moroes", "Возвращение в Каражан", "Return to Karazhan", 114312, 16540),
        point(817, .486, .705, "Смотритель", "The Curator", "Возвращение в Каражан", "Return to Karazhan", 114247, 16958),
    },
    sections = {
        { title = "Эпохальный режим · старт таймера", englishTitle = "Mythic · Starting the timer",
            text = "Выставь эпохальную сложность и войди в подземелье «Возвращение в Каражан» через портал на мостике башни в {zone:42:Перевале Мертвого Ветра} {point:1}. Для этого маршрута ключ не нужен. Таймер начинается, когда открываешь первую дверь и в чате появляется сообщение о холоде. До первого осколка восемь минут.",
            englishText = "Set your dungeon difficulty to Mythic and use the portal on the tower bridge in {zone:42} to enter Return to Karazhan {point:1}. Leave the keystone interface alone. The timer starts when you open the first door and see the message about a chill in chat. You have eight minutes to reach the first fragment." },
        { title = "Осколки 1–3 · Опера, покои и Мороуз", englishTitle = "Fragments 1–3 · Opera, chambers and Moroes",
            text = "1. Заверши событие Оперы. Пройди за сцену, затем через оркестровую яму в зрительный зал. Нажми на осколок у зрительских мест перед сценой, чтобы получить «Отголосок Медива» на 6 минут. Следующие осколки добавляют по 5 минут, пока не соберёшь все пять.\n2. В гостевых покоях находится {npc:2}. Осколок в боковой комнате слева перед её залом. Бой с Девой можно пропустить.\n3. В банкетном зале ждёт {npc:3}. Убей его. Следующий осколок лежит за столом в банкетном зале.",
            englishText = "1. Finish the Opera event. Take the backstage route through the pit to the audience and click the fragment by the seats in front of the stage for six minutes of Medivh's Echo. Later fragments add five minutes until you collect all five.\n2. Enter the Guest Chambers towards the {npc:2:Maiden of Virtue}. The fragment is in a side room on the left before her hall. You can skip the Maiden.\n3. Kill {npc:3:Moroes} and click the fragment behind the table in the Banquet Hall." },
        { title = "Осколки 4–5 · Пауки и Смотритель", englishTitle = "Fragments 4–5 · Spiders and the Curator",
            text = "4. Спустись под банкетный зал в комнаты слуг. Ищи осколок в глубине комнаты с пауками. Воспользуйся порталом рядом с ним, чтобы вернуться ко входу.\n5. Поднимись в зверинец, где находится {npc:4}, и убей его. Нажми на осколок, который появится после боя. Пять осколков превращают «Отголосок Медива» в «Присутствие Медива».",
            englishText = "4. Go down from the Banquet Hall to the Servants' Quarters. Find the fragment at the back of the spider room. Take the portal next to it back to the entrance.\n5. Go upstairs to the Menagerie and kill {npc:4}. Click the fragment that spawns after the fight. With all five fragments, Medivh's Echo becomes Medivh's Presence." },
        { title = "Терраса Хозяина · Ночная Погибель", englishTitle = "Master's Terrace · Nightbane",
            text = "Пока действует «Присутствие Медива», вернись вниз на Террасу Хозяина. Там появится {npcID:115038:Проекция Медива}. Поговори с ней, чтобы появилась {npcID:114895:Ночная Погибель}. Убей её и забери добычу. {item:142552:Пылающий угольный змей} выпадает с шансом. Попытка получить добычу доступна раз в неделю на персонажа.",
            englishText = "While Medivh's Presence is active, go back down to the Master's Terrace and speak to the {npcID:115038:Image of Medivh}. The image summons {npcID:114895:Nightbane}. Defeat and loot him for a chance at {item:142552:Smoldering Ember Wyrm}. Each character can loot the encounter once per week." },
    },
}

-- https://warcraft-secrets.com/guides/mrrls-secret-stash
-- https://www.wowhead.com/guide/mrrls-trading-game-obtaining-crimson-tidestallion
-- https://warcraft.wiki.gg/wiki/Crimson_Tidestallion
atlas.mountGuides[1260] = { spell = 300153,
    points = {
        point(1355, .481, .453, "Раненый Мррл", "Wounded Mrrl", "Назжатар", "Nazjatar", 152084, 86470, nil, { "Мррл", "Mrrl" }),
        point(1355, .463, .326, "Укрытие Мурлоко", "Murloco's Hideaway", "Назжатар", "Nazjatar", 152593, 31, nil, { "Мурлоко", "Murloco" }),
        point(1355, .391, .543, "Мррл · Меззамер", "Mrrl · Mezzamere", "Назжатар", "Nazjatar", 152084, 86470, nil, { "Мррл", "Mrrl" }),
        point(1355, .470, .616, "Мррл · Новый Дом", "Mrrl · Newhome", "Назжатар", "Nazjatar", 152084, 86470, nil, { "Мррл", "Mrrl" }),
        point(1355, .398, .534, "Флргррл · Меззамер", "Flrgrrl · Mezzamere", "Назжатар", "Nazjatar", 151952, 86465, nil, { "Флргррл", "Flrgrrl" }),
        point(1355, .470, .624, "Флргррл · Новый Дом", "Flrgrrl · Newhome", "Назжатар", "Nazjatar", 151952, 86465, nil, { "Флргррл", "Flrgrrl" }),
        point(1355, .386, .544, "Хырлгрл · Меззамер", "Hurlgrl · Mezzamere", "Назжатар", "Nazjatar", 151953, 32311, nil, { "Хырлгрл", "Hurlgrl" }),
        point(1355, .478, .630, "Хырлгрл · Новый Дом", "Hurlgrl · Newhome", "Назжатар", "Nazjatar", 151953, 32311, nil, { "Хырлгрл", "Hurlgrl" }),
        point(1355, .375, .535, "Гррмрлг · Меззамер", "Grrmrlg · Mezzamere", "Назжатар", "Nazjatar", 151951, 76076, nil, { "Гррмрлг", "Grrmrlg" }),
        point(1355, .476, .616, "Гррмрлг · Новый Дом", "Grrmrlg · Newhome", "Назжатар", "Nazjatar", 151951, 76076, nil, { "Гррмрлг", "Grrmrlg" }),
        point(1355, .388, .548, "Мррглрлр · Меззамер", "Mrrglrlr · Mezzamere", "Назжатар", "Nazjatar", 151950, 86469, nil, { "Мррглрлр", "Mrrglrlr" }),
        point(1355, .486, .626, "Мррглрлр · Новый Дом", "Mrrglrlr · Newhome", "Назжатар", "Nazjatar", 151950, 86469, nil, { "Мррглрлр", "Mrrglrlr" }),
    },
    sections = {
        { title = "Назжатар · открыть торговлю", englishTitle = "Nazjatar · Unlock the vendors", completionFlag = { id = 55529 },
            text = "Пройди вступительные задания {zone:1355:Назжатара} до открытия локальных заданий. {npc:1} ранен. Найди его, возьми задание {side:Alliance} {quest:55983:Новое убежище} или {side:Horde} {quest:55530:Новое убежище} и сопроводи его в лагерь своей фракции. Выполни {quest:55529:Сделка есть сделка}, чтобы познакомиться с четырьмя торговцами.",
            englishText = "Finish {zone:1355:Nazjatar}'s introductory story through the unlock of world quests. Find wounded {npc:1:Mrrl}, accept {side:Alliance} {quest:55983:A Safer Place} or {side:Horde} {quest:55530:A Safer Place}, and escort him to your faction hub. Complete {quest:55529:No Backs} to meet the four vendors." },
        { title = "Торговцы в лагерях фракций", englishTitle = "Vendors in each faction hub",
            text = "{side:Alliance} Меззамер: {npc:5}, {npc:7}, {npc:9}, {npc:11}.\n{side:Horde} Новый Дом: {npc:6}, {npc:8}, {npc:10}, {npc:12}.",
            englishText = "{side:Alliance} Mezzamere: {npc:5:Flrgrrl}, {npc:7:Hurlgrl}, {npc:9:Grrmrlg}, {npc:11:Mrrglrlr}.\n{side:Horde} Newhome: {npc:6:Flrgrrl}, {npc:8:Hurlgrl}, {npc:10:Grrmrlg}, {npc:12:Mrrglrlr}." },
        { title = "Бентосный плащ и тайный ассортимент", englishTitle = "Benthic cloak and secret stock",
            text = "Получай и открывай {item:169481:Бентосный плащ}, пока не выпадет {item:169489:Плащ азш'ари - призывательницы бурь}. Цена плаща — 5 × {currency:1721:Радужная манажемчужина} у торговца бентосной экипировкой. Надень нужный плащ и поговори с торговцем. {npc:3} ждёт в Меззамере, {npc:4} — в Новом Доме. Ассортимент меняется ежедневно, а конёк есть только в отдельные дни. В день продажи понадобятся 4 × {item:169783:Мизинец сектанта}, 2 × {item:169780:Пульсирующий Камень Крови} и 1 × {item:170100:Тако голодного глашатая из щупалец}.",
            englishText = "Open {item:169481:Benthic Cloak} tokens until you get the {item:169489:Azsh'ari Stormsurger Cape}. Each token costs 5 × {currency:1721:Prismatic Manapearl} at a Benthic gear vendor. Equip the cape before speaking with {npc:3:Mrrl} in Mezzamere or {npc:4:Mrrl} in Newhome. His stock rotates daily, and the mount is only offered on certain days. On the day it appears, bring 4 × {item:169783:Cultist Pinky Finger}, 2 × {item:169780:Pulsating Blood Stone} and 1 × {item:170100:Hungry Herald's Tentacle Taco}." },
        { title = "Тако · выручить Мурлоко", englishTitle = "Taco · Rescue Murloco",
            text = "Тако можно купить заранее. {npc:2} находится в укрытии. Дождись, пока наги запрут его в клетке. Убей стражей и отбей следующие волны. В экипированном плаще купи {item:170100:Тако голодного глашатая из щупалец} за {gold:666}. После спасения он торгует около пяти минут.",
            englishText = "You can buy the taco ahead of time. At the hideaway of {npc:2:Murloco}, look for the event where naga lock him in a cage. Kill the guards and fend off the next waves. With the cape equipped, buy {item:170100:Hungry Herald's Tentacle Taco} for {gold:666}. He sells it for about five minutes after the rescue." },
        { title = "Обмен · 2 камня крови", englishTitle = "Barter · Two blood stones",
            text = "Меняй товары в день продажи конька. Первые товары в каждой цепочке покупаются за золото.\n{npcID:151952:Флргррл} > 288 × {item:167912:Непонятная масса} > {npcID:151953:Хырлгрл} > 48 × {item:167916:Грязный мурлочий носок}. В воде используй носки, чтобы получить {item:167923:Чистый мурлочий носок}, затем {npcID:151951:Гррмрлг} обменяет чистые носки на 16 × {item:167908:Пыль из-под ног морского великана}.\n{npcID:151950:Мррглрлр} > 210 × {item:167896:Склизкий глаз наги} > {npcID:151951:Гррмрлг} > 70 × {item:167905:Рожок любопытного мурлока} > {npcID:151953:Хырлгрл} > 14 × {item:167913:Здоровый мурлочий обед}.\n{npcID:151950:Мррглрлр} обменяет {item:167908:Пыль из-под ног морского великана} и {item:167913:Здоровый мурлочий обед} на 2 × {item:169780:Пульсирующий Камень Крови}.",
            englishText = "Trade on a day when the mount is for sale. Buy the first item in each chain with gold.\n{npcID:151952:Flrgrrl} > 288 × {item:167912:Unidentified Mass} > {npcID:151953:Hurlgrl} > 48 × {item:167916:Dirty Murloc Sock}. Use the socks in the water to make {item:167923:Clean Murloc Sock}, then trade them to {npcID:151951:Grrmrlg} for 16 × {item:167908:Sea Giant Foot Dust}.\n{npcID:151950:Mrrglrlr} > 210 × {item:167896:Slimy Naga Eyeball} > {npcID:151951:Grrmrlg} > 70 × {item:167905:Curious Murloc Horn} > {npcID:151953:Hurlgrl} > 14 × {item:167913:Healthy Murloc Lunch}.\nTrade {item:167908:Sea Giant Foot Dust} and {item:167913:Healthy Murloc Lunch} to {npcID:151950:Mrrglrlr} for 2 × {item:169780:Pulsating Blood Stone}." },
        { title = "Обмен · 4 мизинца", englishTitle = "Barter · Four fingers",
            text = "{npcID:151953:Хырлгрл} > 128 × {item:167915:Сладкий морской овощ} > {npcID:151952:Флргррл} > 32 × {item:167911:Просто масло} > {npcID:151950:Мррглрлр} > 16 × {item:167904:Вонючая куча слизи}.\n{npcID:151950:Мррглрлр} > 504 × {item:167896:Склизкий глаз наги} > {npcID:151951:Гррмрлг} > 168 × {item:167905:Рожок любопытного мурлока} > {npcID:151952:Флргррл} > 28 × {item:167909:Призрачная пища}.\n{npcID:151953:Хырлгрл} обменяет {item:167904:Вонючая куча слизи} и {item:167909:Призрачная пища} на 4 × {item:169783:Мизинец сектанта}.",
            englishText = "{npcID:151953:Hurlgrl} > 128 × {item:167915:Sweet Sea Vegetable} > {npcID:151952:Flrgrrl} > 32 × {item:167911:Just Regular Butter} > {npcID:151950:Mrrglrlr} > 16 × {item:167904:Smelly Pile of Gloop}.\n{npcID:151950:Mrrglrlr} > 504 × {item:167896:Slimy Naga Eyeball} > {npcID:151951:Grrmrlg} > 168 × {item:167905:Curious Murloc Horn} > {npcID:151952:Flrgrrl} > 28 × {item:167909:Ghost Food}.\nTrade {item:167904:Smelly Pile of Gloop} and {item:167909:Ghost Food} to {npcID:151953:Hurlgrl} for 4 × {item:169783:Cultist Pinky Finger}." },
        { title = "Мррл · купить конька", englishTitle = "Mrrl · Buy the tidestallion", completionAchievement = 13707,
            text = "Надень нужный плащ и вернись к торговцу. {npc:3} ждёт в Меззамере, {npc:4} — в Новом Доме. Обменяй 4 × {item:169783:Мизинец сектанта}, 2 × {item:169780:Пульсирующий Камень Крови} и 1 × {item:170100:Тако голодного глашатая из щупалец} на {item:169202:Багровый бурунный конек}. У камней и мизинцев есть срок хранения, так что заверши покупку в день обмена.",
            englishText = "Return to {npc:3:Mrrl} in Mezzamere or {npc:4:Mrrl} in Newhome wearing the cape. Trade 4 × {item:169783:Cultist Pinky Finger}, 2 × {item:169780:Pulsating Blood Stone} and 1 × {item:170100:Hungry Herald's Tentacle Taco} for {item:169202:Crimson Tidestallion}. The stones and fingers expire, so finish the purchase on the day you trade." },
    },
}

-- https://warcraft-secrets.com/guides/deepstar-aurelid
-- https://www.wowhead.com/npc=180978/hirukon
-- https://www.noob-club.ru/index.php?topic=73938.0
atlas.mountGuides[1434] = { spell = 342680,
    points = {
        point(1970, .5186, .7431, "Водоём Гирукона", "Hirukon's pool", "Зерет Мортис", "Zereth Mortis", 180978, 104736, nil, { "Гирукон", "Hirukon" }),
        point(1536, .576, .920, "Баронесса Вайш", "Baroness Vashj", "Малдраксус", "Maldraxxus", 182194, 96138),
        point(102, .504, .409, "Вход в Резервуар Кривого Клыка", "Coilfang Reservoir entrance", "Зангартопь", "Zangarmarsh"),
        point(102, .522, .379, "Скопление едких рыб-капель", "Pungent Blobfish Cluster", "Зангартопь", "Zangarmarsh"),
        point(1355, .728, .243, "Косяк плавунцов", "Flipper Fish School", "Назжатар", "Nazjatar"),
        point(205, .347, .750, "Пружинная лоза", "Coilclutch Vine", "Мерцающий простор", "Shimmering Expanse"),
    },
    sections = {
        { title = "Зерет Мортис · странная жижа", englishTitle = "Zereth Mortis · Strange Goop",
            text = "Лови рыбу в открытой воде там, где появляется {npc:1}, пока не получишь {item:187662:Странная жижа}. Можно купить её на аукционе. {npc:2} рыбачит на юге {zone:1536:Малдраксуса}. Отнеси ей жижу. Она попросит три компонента для наживки.",
            englishText = "Fish in open water by {npc:1:Hirukon} until you get {item:187662:Strange Goop}. You can also buy it on the Auction House. Take it to {npc:2:Baroness Vashj} at her fishing spot in southern {zone:1536:Maldraxxus}. She will ask for three ingredients." },
        { title = "Три компонента", englishTitle = "Three ingredients",
            text = "{zone:102:Зангартопь} {point:3}. Проплыви по подводной трубе в Резервуар Кривого Клыка. В общей пещере до порталов подземелий найди скопление {point:4} и вылови {item:187915:Едкая рыба-капля}.\n{zone:1499:Зин-Азшари} в {zone:1355:Назжатаре} {point:5}. Вылови {item:187922:Плавунец} из косяка. Он выскочит из сумки, поэтому сразу нажми на рыбу рядом с собой.\nТерраса Нар'шолы в {zone:205:Мерцающем просторе} {point:6}. Осмотри балкон башни на втором уровне подводных руин. {item:187916:Пружинная лоза} скрыта среди зелени.",
            englishText = "{zone:102:Zangarmarsh} {point:3}. Swim down the pipe into Coilfang Reservoir. Find the cluster in the shared cavern before the dungeon portals {point:4} and fish up the {item:187915:Pungent Blobfish}.\n{zone:1499:Zin-Azshari} in {zone:1355:Nazjatar} {point:5}. Fish the {item:187922:Flipper Fish} out of its school. It slips away, so immediately click the fish flopping beside you.\nNar'shola Terrace in the {zone:205:Shimmering Expanse} {point:6}. Look at the tower balcony on the second level of the submerged ruins for the {item:187916:Coilclutch Vine} among the greenery." },
        { title = "Наживка и призыв Гирукона", englishTitle = "The lure and summoning Hirukon",
            text = "{npc:2} примет жижу и компоненты и выдаст {item:187923:Наживка на аурелида}. Применяй наживку, если {npc:1} сегодня ещё не погибал в бою с тобой. Используй наживку у этого водоёма и забрось удочку в появившееся скопление аурелидов. Забери улов, дождись, пока он выйдет на поверхность, и убей его.",
            englishText = "Return to {npc:2} with the goop and ingredients for an {item:187923:Aurelid Lure}. Before using it, make sure you have not killed {npc:1:Hirukon} that day. Use the lure at that pool and cast into the Aurelid Cluster that appears. Loot your catch, wait for him to surface and defeat him." },
        { title = "Добыча", englishTitle = "Looting the mount", completionMount = 1434,
            text = "Если {npc:1} появился по твоему призыву, ты получишь {item:187676:Полип звездных глубин} гарантированно за первое убийство за день. У остальных участников при первом убийстве за день есть шанс на полип. После недельного сброса {npc:2} выдаст новую наживку.",
            englishText = "The player who summons {npc:1:Hirukon} gets {item:187676:Deepstar Polyp} on their first kill of the day. Other players have a chance at the mount on their first kill of the day. After using a lure, you can return to {npc:2} after the weekly reset for another one." },
    },
}

local function maw(x, y, boss, englishBoss, npc, displayID, approximate, names)
    return point(1543, x, y, boss, englishBoss, "Утроба", "The Maw", npc, displayID, approximate, names)
end

-- https://warcraft-secrets.com/guides/bound-shadehound
-- https://www.wowhead.com/news/bound-shadehound-mount-craftable-maw-mount-in-patch-9-0-5-320988
-- https://www.noob-club.ru/index.php?topic=65730.0
atlas.mountGuides[1441] = { spell = 344577,
    points = {
        maw(.469, .417, "Ве'нари", "Ve'nari", 162804, 95004),
        maw(.231, .684, "Первый крюк", "First grapple"),
        maw(.242, .758, "Сундук с рунами", "Runed Chest"),
        maw(.488, .846, "Вход в пещеру", "Cave entrance"),
        maw(.516, .840, "Страница · ковка", "Page · Forging"),
        maw(.272, .723, "Страница · души", "Page · Souls", 170731, 100037, nil, { "Танассий", "Thanassos" }),
        maw(.276, .174, "Рунический телепорт", "Rune teleporter"),
        maw(.246, .126, "Страница · привязывание", "Page · Binding"),
        maw(.358, .426, "Кузнец душ Ровус", "Soulforger Rhovus", 166398, 92416),
        maw(.180, .538, "Начало пути Заблудшей души", "Stray Soul route start", 177195, 52601, nil, { "Заблудшая душа", "Stray Soul" }),
        maw(.542, .132, "Конец пути Заблудшей души", "Stray Soul route end", 177195, 52601, nil, { "Заблудшая душа", "Stray Soul" }),
        maw(.222, .711, "Второй крюк", "Second grapple"),
        maw(.222, .708, "Третий крюк", "Third grapple"),
        maw(.205, .678, "Четвёртый крюк", "Fourth grapple"),
        maw(.200, .668, "Наковальня из стали душ", "Soulsteel Anvil"),
        maw(.452, .483, "Алтарь связывания", "Binding Altar"),
    },
    sections = {
        { title = "Утроба · подготовка", englishTitle = "The Maw · Preparation",
            text = "Открой {zone:1543:Утробу} и выполни у {npc:1} задания {quest:60284:Правило 5: действовать дерзко} и {quest:60285:Правило 6: маскировка превыше всего} для доступа к Цитадели Вечных Мук и Загонам. Достигни у неё Признания. Купи {item:184870:Искатель стигии} за 1500 × {currency:1767:Стигия} и, если ещё не умеешь пользоваться крюками, купи и используй {item:184653:Оживленная летающая цепь}. Отложи 2000 × {currency:1767:Стигия} на кодекс.",
            englishText = "Unlock {zone:1543:The Maw} and complete {quest:60284:Rule 5: Be Audacious} and {quest:60285:Rule 6: Concealment is Everything} for {npc:1:Ve'nari} to access Perdition Hold and the Beastwarrens. Reach Appreciative with her. Buy a {item:184870:Stygia Dowser} for 1,500 × {currency:1767:Stygia}. If you have yet to unlock grappling, buy and use the {item:184653:Animated Levitating Chain}. Set aside 2,000 × {currency:1767:Stygia} for the codex." },
        { title = "Алтарь Господства · сундук с рунами", englishTitle = "Altar of Domination · Runed Chest", completionFlag = { id = 63611 },
            text = "Во время атаки Некролордов платформа недоступна. В остальное время зацепись за крюк {point:2}, иди на юго-восток вверх по ступеням и используй следующий крюк к платформе в зелёной дымке {point:3}. Нажми дополнительную кнопку действия. Стоя лицом к сундуку, запиши шесть рун на столбах, начав со столба слева и двигаясь по часовой стрелке. Нажимай на пары рун над сундуком, чтобы расставить их в этом порядке за четыре обмена. Забери {item:185056:Осыпающаяся стела}. Если исчерпаешь ходы, повторить можно через два часа.",
            englishText = "The platform is inaccessible during the Necrolord Assault. Otherwise, use the grapple {point:2}, head southeast up the steps and take the next grapple to the platform in the green haze {point:3}. Press the extra action button. Facing the chest, record the six pillar runes, starting on your left and moving clockwise. Click pairs of runes above the chest to arrange them in that order within four swaps. Loot the {item:185056:Crumbling Stele}. If you run out of swaps, you can retry in two hours." },
        { title = "Кодекс и три страницы", englishTitle = "The codex and its three pages",
            text = "Купи у {npc:1} {item:185350:Неполный кодекс рун} за 2000 × {currency:1767:Стигия}.\nКовка. Войди в пещеру в Загонах {point:4} и подбери страницу в глубине {point:5}.\nДуши. Осмотри платформу в Цитадели Вечных Мук, где стоит {npc:6}.\nПривязывание. Используй рунический телепорт {point:7} и забери страницу на платформе над Тремакулумом {point:8}.\nДобавь страницы в {item:185350:Неполный кодекс рун}, чтобы получить {item:185632:Полный кодекс рун}.",
            englishText = "Buy the {item:185350:Partial Rune Codex} from {npc:1:Ve'nari} for 2,000 × {currency:1767:Stygia}.\nForging. Enter the Beastwarrens cave {point:4} and pick up the page at the back {point:5}.\nSouls. Check the platform of {npc:6:Thanassos} in Perdition Hold.\nBinding. Use the rune teleporter {point:7} and collect the page on the platform above the Tremaculum {point:8}.\nAdd the pages to your {item:185350:Partial Rune Codex} to get the {item:185632:Intact Rune Codex}." },
        { title = "Ровус, душа волка и стигийские материалы", englishTitle = "Rhovus, the wolf soul and Stygia materials",
            text = "{npc:9} оставляет {item:185473:Инструменты кузнеца душ}, если при тебе {item:185632:Полный кодекс рун}. Убей его. У него суточное ограничение добычи, и он отсутствует во время атаки Кирий.\n{npc:10} — призрачный волк. Он движется вдоль реки душ от точки появления к {point:11}. Пройди ему навстречу и взаимодействуй с ним, чтобы получить {item:185471:Готовая к ритуалу душа волка}.\nИспользуй {item:184870:Искатель стигии}, чтобы собрать из нексусов {zone:1543:Утробы} по 200 × {item:185618:Стигийский порошок} и {item:185617:Осколок стигии}. Ищи нексусы на мини-карте, например в Загонах.",
            englishText = "With the {item:185632:Intact Rune Codex}, kill {npc:9:Soulforger Rhovus} for {item:185473:Soulforger's Tools}. He has a daily loot lockout and is absent during the Kyrian Assault.\nFind the {npc:10:Stray Soul}, a spectral wolf that follows the River of Souls from his spawn to {point:11}. Walk against its route and interact to get the {item:185471:Willing Wolf Soul}.\nUse the {item:184870:Stygia Dowser} on nexuses in {zone:1543:the Maw} to collect 200 × {item:185618:Stygia Dust} and 200 × {item:185617:Stygia Sliver}. Look for nexuses on the minimap, including in the Beastwarrens." },
        { title = "Наковальня и ритуал", englishTitle = "The anvil and the binding", completionFlag = { id = 63684 },
            text = "Поднимись по крюкам {point:2} {point:12} {point:13} {point:14} к наковальне {point:15}. Выплавь 20 × {item:185630:Слиток стигии}, затем используй их и {item:185473:Инструменты кузнеца душ} для создания {item:185474:Бронированный остов}.\nУ алтаря {point:16} для ритуала нужны остов и {item:185471:Готовая к ритуалу душа волка}. Соедини их, чтобы создать {item:185475:Дикая темная гончая}. Используй предмет на ровной площадке подальше от обрыва. Порядок рун подскажет {item:185056:Осыпающаяся стела}. Нажимай их в той же последовательности на панели гончей. После ошибки следующая попытка доступна примерно через минуту. Заверши задание и получи {item:184168:Подчиненная темная гончая}.",
            englishText = "Follow the grapples {point:2} {point:12} {point:13} {point:14} to the anvil {point:15}. Forge 20 × {item:185630:Stygia Bar}, then use them and the {item:185473:Soulforger's Tools} to craft the {item:185474:Armored Husk}.\nAt the altar {point:16}, combine the husk with the {item:185471:Willing Wolf Soul} to create the {item:185475:Feral Shadehound}. Use it on flat ground away from cliffs. Press the runes on its vehicle bar in the order shown on the {item:185056:Crumbling Stele}. If you make a mistake, you can retry after about a minute. Finish the quest to receive the {item:184168:Bound Shadehound}." },
    },
}

-- https://warcraft-secrets.com/guides/hand-of-nilganihmaht
-- https://www.wowhead.com/item=186603/nilganihmahts-stone-ring
-- https://www.wowhead.com/spell=354354/hand-of-nilganihmaht
-- https://www.noob-club.ru/index.php?topic=68227.0
atlas.mountGuides[1503] = { spell = 354354,
    points = {
        maw(.338, .548, "Баронесса Дрека", "Baroness Draka", 177072, 96443),
        maw(.371, .634, "Миканикос", "Mikanikos", 177175, 96348),
        maw(.350, .697, "Тайник на стене · фрагмент", "Rampart cache · fragment"),
        maw(.278, .616, "Тайник на стене · фрагмент", "Rampart cache · fragment"),
        maw(.303, .558, "Тайник на стене · карта", "Rampart cache · map"),
        maw(.322, .674, "Тайник на стене · карта", "Rampart cache · map"),
        maw(.336, .662, "Фрагмент у ваз", "Fragment by the vases"),
        maw(.378, .579, "Фрагмент на земле", "Fragment on the ground"),
        maw(.407, .622, "Фрагмент на земле", "Fragment on the ground"),
        maw(.389, .398, "Кузня из стали душ", "Soulsteel Forge"),
        maw(.276, .250, "Торгллуун", "Torglluun", 179735, 97777),
        maw(.231, .684, "Первый крюк", "First grapple"),
        maw(.222, .711, "Второй крюк", "Second grapple"),
        maw(.222, .708, "Третий крюк", "Third grapple"),
        maw(.206, .694, "Экзос, Глашатай Господства", "Exos, Herald of Domination", 170303, 97236),
        maw(.648, .522, "Дезертиры из Малдраксуса", "Maldraxxi Defectors", 177134, 95546, nil, { "Дезертир из Малдраксуса", "Maldraxxi Defector" }),
        maw(.669, .563, "Вход к связке ключей", "Key ring entrance"),
        maw(.657, .600, "Связка ключей Бронильщика", "The Harrower's Key Ring"),
        maw(.634, .520, "Сундук с припасами Хельгарда", "Helgarde Supply Cache"),
        maw(.664, .422, "Ильва", "Ylva", 177444, 96790),
        maw(.661, .575, "Ларь с печатью Господства", "Domination Sealed Chest"),
        maw(.189, .380, "Крюк на гору", "Mountain grapple"),
        maw(.192, .323, "Золотое кольцо", "Gold Band"),
        maw(.255, .326, "Вход в пещеру", "Cave entrance"),
        maw(.255, .368, "Рука Нилганихмата", "Hand of Nilganihmaht", 179572, 98544),
        maw(.310, .650, "Безумный кадавр Утробы · район патруля", "Maw Mad Construct · patrol area", 179601, 94759, true, { "Безумный кадавр Утробы", "Maw Mad Construct" }),
        maw(.469, .417, "Ве'нари", "Ve'nari", 162804, 95004),
    },
    sections = {
        { title = "Подготовка · Утроба и Разлом", englishTitle = "Preparation · The Maw and the Rift",
            text = "Открой {zone:1961:Кортию} и атаки ковенантов в кампании «Цепи Господства». Собирай пять колец одним персонажем. Купи у {npc:27} и используй {item:184653:Оживленная летающая цепь}, чтобы открылись крюки. Для входа в Разлом используй {item:186969:Коллапсирующий камень разлома} в {zone:1543:Утробе} или открой разлом в {zone:1961:Кортии} с помощью {item:186731:Восстановленный ключ Разлома} и перейди в {zone:1543:Утробу}, оставаясь в этой фазе.\nВ Разломе войди в пещеру {point:24} и найди цель {npc:25}. Нажми на руку, чтобы надеть собранные кольца на её пальцы.",
            englishText = "Unlock {zone:1961:Korthia} and Covenant Assaults in the Chains of Domination campaign. Collect all five rings on one character. Buy the {item:184653:Animated Levitating Chain} from {npc:27:Ve'nari} and use it to learn to grapple. To enter the Rift, use a {item:186969:Collapsing Riftstone} in {zone:1543:the Maw} or open a Rift Portal in {zone:1961:Korthia} with a {item:186731:Repaired Riftkey} and travel to {zone:1543:the Maw} without leaving the phase.\nIn the Rift, enter the cave {point:24} and interact with the {npc:25:Hand of Nilganihmaht} to place the rings on its fingers." },
        { title = "Каменное кольцо · атака Некролордов", englishTitle = "Stone Ring · Necrolord Assault",
            text = "Во время атаки Некролордов {npc:1} предлагает {quest:63772:Поддержка с воздуха}. Выполни это задание. Затем {npc:2} может предложить {quest:63545:Разработка плана}. Проверь, доступно ли оно. Если он предлагает {quest:63753:Марш центурионов!}, дождись другой атаки Некролордов. Сдай это задание перед тем, как открывать тайники на стенах. Прыгай наверх способностью перегруженного центуриона или цепляйся крюками.",
            englishText = "During a Necrolord Assault, pick up {quest:63772:Waiting in the Wings} from {npc:1:Baroness Draka} and complete it. Ask {npc:2:Mikanikos} for {quest:63545:Putting A Plan Together}. If he offers {quest:63753:Centurions March!}, wait for another Necrolord Assault. Turn it in before looting the rampart caches. Use the Overcharged Centurion's jump or the grapple points to reach the walls." },
        { title = "Надеть каменное кольцо", englishTitle = "Place the Stone Ring", completionFlag = { id = 64197 },
            text = "1. Забери фрагмент из тайника на стене {point:3} или {point:4}.\n2. Найди {item:186573:Карта защитных объектов} в тайниках {point:5} {point:6} и выполни {quest:63594:Зачистка стен}. Награда — второй фрагмент. Если тайники уже открыты, дождись суточного сброса, пока атака ещё идёт, или попроси поделиться заданием.\n3. После сбора первого фрагмента появится {npc:26}. Поймай и убей его. Он бегает в центре Цитадели Вечных Мук, выкрикивает твоё имя и быстро исчезает.\n4. Подбери фрагмент на земле, например у ваз {point:7}. Если там пусто, проверь другие места {point:8} {point:9}. Он меняет местоположение.\nСоедини четыре фрагмента у кузни {point:10}, чтобы получить {item:186603:Каменное кольцо Нилганихмата}.",
            englishText = "1. Loot a fragment from a rampart cache {point:3} or {point:4}.\n2. Look for a {item:186573:Defense Map} in the caches {point:5} {point:6} and finish {quest:63594:Clearing the Walls} for the second fragment. If you already opened the caches, wait for the daily reset while the assault is still active, or ask someone to share the quest.\n3. Once you have a fragment, catch and kill the {npc:26:Maw Mad Construct}. It runs through central Perdition Hold, shouts your name and disappears quickly.\n4. Pick up the ground fragment, for example by the vases {point:7}. Check other spawns {point:8} {point:9} if it is absent. It moves between locations.\nReforge the four fragments at the forge {point:10} for {item:186603:Nilganihmaht's Stone Ring}." },
        { title = "Надеть руническое кольцо", englishTitle = "Place the Runed Band", completionFlag = { id = 64198 },
            text = "В Разломе появляется {npc:11}. Убей его и забери {item:186605:Руническое кольцо Нилганихмата}.",
            englishText = "In the Rift, kill {npc:11:Torglluun} for {item:186605:Nilganihmaht's Runed Band}." },
        { title = "Надеть перстень-печатку", englishTitle = "Place the Signet Ring", completionFlag = { id = 64201 },
            text = "В обычной {zone:1543:Утробе} поднимись по крюкам {point:12} {point:13} {point:14} на площадку, где находится {npc:15}. Для маршрута с крюками держи при себе {item:184870:Искатель стигии}. Другой путь — портал от {item:182329:Зов Господства}, который собирается из начертаний трёх глашатаев. Для призыва этих глашатаев нужны четыре игрока. Убей глашатая и забери {item:186606:Перстень-печатка Нилганихмата}.",
            englishText = "In the normal {zone:1543:Maw}, follow the grapples {point:12} {point:13} {point:14} to {npc:15}. Bring a {item:184870:Stygia Dowser} for the grapple route. You can also open a portal with {item:182329:Domination's Calling}, made from three heralds' etchings. Summoning those heralds takes four players. Kill the herald for {item:186606:Nilganihmaht's Signet Ring}." },
        { title = "Надеть серебряный перстень", englishTitle = "Place the Silver Ring", completionFlag = { id = 64200 },
            text = "Собери четыре ключа {item:186727:Разбиватель печатей} в Дезмотероне.\n1. Убивай элитных противников с именем {npc:16}. Если их нет, пройди главу «Последняя печать» кампании «Цепи Господства».\n2. Войди в здание {point:17} и осмотри связку ключей на стене {point:18}.\n3. Открывай {object:369145:Хельгардский тайник с припасами}, например {point:19}.\n4. Найди цель {npc:20}. Убей её, затем используй {item:186970:Рука и ключ кормильца}.\nОткрой клетку с печатью Господства и ларь внутри {point:21}. Забери {item:186607:Серебряный перстень Нилганихмата}.",
            englishText = "Collect four {item:186727:Seal Breaker Key} items in Desmotaeron.\n1. Kill the elite enemies named {npc:16}. If they are absent, complete The Last Sigil chapter of Chains of Domination.\n2. Enter the building {point:17} and check the key ring on the wall {point:18}.\n3. Open a {object:369145:Helgarde Supply Cache}, for example {point:19}.\n4. Kill {npc:20:Ylva}, then use the {item:186970:Feeder's Hand and Key}.\nUnlock the Domination Sealed Cage and loot the chest inside {point:21} for {item:186607:Nilganihmaht's Silver Ring}." },
        { title = "Надеть золотое кольцо", englishTitle = "Place the Gold Band", completionFlag = { id = 64199 },
            text = "Используй крюк {point:22} и продолжай подниматься по тропе. На вершине {point:23} подбери {item:186608:Золотое кольцо Нилганихмата}.",
            englishText = "Use the grapple {point:22} and follow the trail up the mountain. At the summit {point:23}, pick up {item:186608:Nilganihmaht's Gold Band}." },
        { title = "Получить Руку Нилганихмата", englishTitle = "Obtain the Hand of Nilganihmaht", completionFlag = { id = 64202 },
            text = "Когда все пять колец будут на пальцах, {npc:25} предложит задание {quest:64202:Рука помощи}. Возьми и сдай его для получения {item:186713:Управляющее кольцо Нилганихмата}.",
            englishText = "After placing all five rings, accept and turn in {quest:64202:Gotta Hand It To Ya} at the {npc:25:Hand of Nilganihmaht} for the {item:186713:Nilganihmaht Control Ring}." },
    },
}

-- https://www.wowhead.com/guide/rare-mounts-in-wow
-- https://www.wowhead.com/npc=64403/alani
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Thundering_Ruby_Cloud_Serpent
atlas.mountGuides[517] = {
    spell = 132036,
    points = {
        point(1530, .810, .296, "Зидорми", "Zidormi", "Вечноцветущий дол", "Vale of Eternal Blossoms", 163463),
        point(390, .228, .275, "Вход в залы Го-Лай", "Entrance to the Guo-Lai Halls", "Вечноцветущий дол", "Vale of Eternal Blossoms"),
        atlas.navigationPoints[517][1], atlas.navigationPoints[517][2],
    },
    sections = {
        { title = "Выбери фазу дола", englishTitle = "Choose the Vale's phase",
            text = "Отправляйся в Вечноцветущий дол в Пандарии. Если видишь вторжения Н’Зота, поговори с {npc:1} на верхней террасе у дворца Могу'шан. Попроси показать дол до вторжений. В этой фазе можно и собирать осколки, и искать Алани.",
            englishText = "Travel to the Vale of Eternal Blossoms in Pandaria. If you see N'Zoth's assaults, speak to {npc:1} on the upper terrace by Mogu'shan Palace and ask to see the Vale before the invasions. You can both farm shards and look for Alani in this phase." },
        { title = "Собери небесный хрусталь", englishTitle = "Make a Sky Crystal",
            text = "Убивай противников в доле, например могу в руинах у входа в залы Го-Лай {point:2}. Иногда выпадает {item:86547:Осколок небес}. Собери десять и нажми на стопку в сумке, чтобы получить {item:86546:Небесный хрусталь}.",
            englishText = "Kill enemies in the Vale, such as the mogu in the ruins by the Guo-Lai Halls {point:2}. They can drop a {item:86547:Skyshard}. Once you have ten, use the stack to create a {item:86546:Sky Crystal}." },
        { title = "Сними защиту Алани", englishTitle = "Break Alani's shroud",
            text = "Ищи {npcID:64403:Алани} в воздухе над долом. {point:3} и {point:4} — места на её маршруте. Выбери змея с защитным облаком, подлети на расстояние применения и используй {item:86546:Небесный хрусталь}. Змей исчезнет, а {item:90655:Поводья грозового рубинового облачного змея} попадут в сумку игрока, применившего хрусталь.",
            englishText = "Look above the Vale for {npcID:64403:Alani}. Sightings along her patrol include {point:3} and {point:4}. Target her while Nimbus Shroud is active, get in range and use the {item:86546:Sky Crystal}. She disappears and the {item:90655:Reins of the Thundering Ruby Cloud Serpent} go into the crystal user's bags." },
        { title = "Покупка поводьев", englishTitle = "Buy the reins",
            text = "Готовые {item:90655:Поводья грозового рубинового облачного змея} можно передать другому игроку или купить на обычном аукционе. Они также изредка появляются на Чёрном рынке.",
            englishText = "Players can trade the {item:90655:Reins of the Thundering Ruby Cloud Serpent} or list them on the Auction House. They also occasionally appear on the Black Market Auction House." },
    },
}

-- https://news.blizzard.com/en-us/article/23722476/shadowlands-mounts-pets-and-more-part-2
-- https://warcraft.wiki.gg/wiki/Dusklight_Razorwing
-- https://www.wowhead.com/item=187054/lost-razorwing-egg
-- https://www.wowhead.com/object=369246/razorwing-nest
atlas.mountGuides[1510] = {
    spell = 354361,
    points = {
        point(1961, .378, .488, "Пожиратели на западе", "Western devourers", "Кортия", "Korthia"),
        point(1961, .548, .203, "Пожиратели на севере", "Northern devourers", "Кортия", "Korthia"),
        atlas.navigationPoints[1510][1],
    },
    sections = {
        { title = "Добудь потерянные яйца", englishTitle = "Recover the lost eggs",
            text = "В {zone:1961:Кортии} охоться на пожирателей у {point:1} или {point:2}. Твои цели — например, {npcID:177295:Колоссальный пожиратель миров} и {npcID:177582:Ловкий мародер}. С них может выпасть {item:187054:Потерянное яйцо острокрыла}. За день один персонаж может добыть до двух яиц.",
            englishText = "Hunt devourers in {zone:1961:Korthia} around {point:1} or {point:2}. The {npcID:177295:Colossal Worldeater} and the {npcID:177582:Nimble Scavenger} can both drop a {item:187054:Lost Razorwing Egg}. The same character can loot up to two eggs per day." },
        { title = "Верни десять яиц в гнездо", englishTitle = "Return ten eggs to the nest", completionFlag = { id = 64274 },
            text = "Отнеси яйца на западный край Кортии. На уступе находится {object:369246:Гнездо острокрылов} {point:3}, над ним кружит {npcID:179871:Закатный матриарх}. Нажимай на гнездо, чтобы вернуть по одному яйцу. Можно прилетать после каждой находки или принести несколько сразу. После десятого яйца матриарх спустится и подарит {item:186651:Закатный острокрыл}.",
            englishText = "Bring the eggs to western Korthia. The {object:369246:Razorwing Nest} is on a ledge {point:3} below the circling {npcID:179871:Dusklight Matriarch}. Click the nest to return one egg at a time. You can make several trips or bring a stack. After the tenth egg, the matriarch descends and gives you the {item:186651:Dusklight Razorwing}." },
    },
}

-- https://warcraft.wiki.gg/wiki/Invasive_Mawshroom
-- https://www.wowhead.com/object=369329/invasive-mawshroom
-- https://www.wowhead.com/item=187153/tasty-mawshroom
-- https://www.wowhead.com/item=186646/darkmaul#comments
-- https://warcraft.wiki.gg/wiki/Darkmaul_(Korthia)
do
    local points, route = { atlas.navigationPoints[1507][1] }, {}
    -- Alternate spawns of the five daily treasures, grouped by object ID.
    local mushroomGroups = {
        { { .607, .382 }, { .603, .416 }, { .582, .405 }, { .573, .394 }, { .542, .412 }, { .568, .515 } },
        { { .537, .379 }, { .514, .468 }, { .485, .412 }, { .494, .407 }, { .499, .325 }, { .495, .317 } },
        { { .551, .164 }, { .524, .250 }, { .456, .343 }, { .436, .366 }, { .423, .346 }, { .421, .358 } },
        { { .420, .325 }, { .395, .307 }, { .397, .348 }, { .388, .338 }, { .374, .347 }, { .357, .311 } },
        { { .396, .300 }, { .412, .449 }, { .452, .479 }, { .465, .485 }, { .434, .563 }, { .548, .555 } },
    }
    for group, spawns in ipairs(mushroomGroups) do
        local links = {}
        for _, xy in ipairs(spawns) do
            points[#points + 1] = point(1961, xy[1], xy[2], "Инвазивный гриб Утробы", "Invasive Mawshroom", "Кортия", "Korthia")
            links[#links + 1] = "{point:" .. #points .. "}"
        end
        route[group] = group .. ". " .. table.concat(links, ", ")
    end
    local routeText = "\n\n" .. table.concat(route, "\n")
    atlas.mountGuides[1507] = {
        spell = 354358, points = points,
        sections = {
            { title = "Осмотри грибы на деревьях", englishTitle = "Search the trees for mawshrooms",
                text = "В {zone:1961:Кортии} осматривай стволы поваленных деревьев, ветви и костяные выступы. Там растёт {object:369329:Инвазивный гриб Утробы}. Нажми на него — внутри иногда попадается {item:187153:Вкусный гриб Утробы}. За день персонаж может обыскать пять таких сокровищ. У каждого есть несколько возможных мест появления.",
                englishText = "In {zone:1961:Korthia}, look along fallen trunks, branches and bony outcrops for an {object:369329:Invasive Mawshroom}. Click it for a chance at a {item:187153:Tasty Mawshroom}. Your character can loot five of these treasures per day. Each has several possible spawn locations." },
            { title = "Маршрут с востока на запад", englishTitle = "Search from east to west",
                text = "Начни на востоке и проверяй места по группам. В каждой строке — возможные места одного сокровища. После удачного сбора переходи к следующей строке." .. routeText,
                englishText = "Start in the east and check the groups in turn. Each line lists possible locations for one treasure. After looting it, move to the next line." .. routeText },
            { title = "Покорми Темную Лапу десять раз", englishTitle = "Feed Darkmaul ten times", completionFlag = { id = 64376 },
                text = "Спящий зверь лежит у дороги на северо-западе Кортии {point:1}. Выбери {npcID:180063:Темная Лапа} и используй {item:187153:Вкусный гриб Утробы}. Зверь проснётся и позволит на нём прокатиться. Когда поездка закончится, можно предложить следующий гриб. Кормления одного персонажа накапливаются между визитами. После десятого он получит {item:186646:Темная Лапа}.",
                englishText = "Find the sleeping shardhide by the road in northwestern Korthia {point:1}. Target {npcID:180063:Darkmaul} and use a {item:187153:Tasty Mawshroom}. Darkmaul wakes up and takes you for a ride. Once the ride ends, you can offer the next mushroom. Feedings on the same character carry over between visits. The tenth awards {item:186646:Darkmaul}." },
        },
    }
end

-- https://warcraft.wiki.gg/wiki/Halaa
-- https://warcraft.wiki.gg/wiki/Mysteries_of_Lok-rath
-- https://www.wowhead.com/guide/lord-of-the-reins-the-complete-mount-collecting-guide-3822
do
    local vendors = {
        point(107, .428, .426, "Алдраан", "Aldraan", "Халаа, Награнд", "Halaa, Nagrand", 21485),
        point(107, .428, .426, "Кориэль", "Coreiel", "Халаа, Награнд", "Halaa, Nagrand", 21474),
        point(107, .420, .420, "Халаа", "Halaa", "Награнд, Запределье", "Nagrand, Outland"),
    }
    vendors[1].faction, vendors[2].faction = "Alliance", "Horde"
    local control = { title = "Возьми Халаа под контроль", englishTitle = "Take control of Halaa",
        text = "Лети в Халаа, на плато посреди {zone:107:Награнда} в Запределье {point:3}. Если город нейтрален, стой у центрального флага до захвата. Если его удерживает другая фракция, сначала победи 15 стражников. У флага нужно численное преимущество твоей фракции. После захвата появятся ваши торговцы.",
        englishText = "Fly to Halaa, the plateau in central {zone:107:Nagrand} in Outland {point:3}. If the town is neutral, stand by the central flag until you capture it. If the other faction holds it, kill the 15 guards first. Your faction needs to outnumber the enemy at the flag. Your vendors appear when you take control." }
    local tokens = { title = "Собери знаки Халаа", englishTitle = "Collect Halaa tokens",
        text = "За победы над игроками противоположной фракции в районе Халаа дают {item:26045:Боевой знак Халаа}. Для {item:26044:Исследовательского знака Халаа} собери с существ Награнда 10 × {item:26043:Образец порошка кристалла Ошу'гуна} и сдай их исследователю своей фракции в Халаа. Обмен можно повторять.",
        englishText = "Earn {item:26045:Halaa Battle Token} from enemy player kills around Halaa. For a {item:26044:Halaa Research Token}, loot 10 × {item:26043:Oshu'gun Crystal Powder Sample} from creatures in Outland's Nagrand and hand them to your faction's researcher in Halaa. The hand-in is repeatable." }
    local mission = { title = "Знаки с задания гарнизона", englishTitle = "Get tokens from a garrison mission",
        text = "Проверь стол заданий соратников в гарнизоне Дренора. За успешное выполнение редкого задания в Лок-рате дают 100 × {item:26045:Боевой знак Халаа} и 40 × {item:26044:Исследовательский знак Халаа}. Этого хватит на любого одного талбука. Для обоих нужны 170 × {item:26045:Боевой знак Халаа} и 35 × {item:26044:Исследовательский знак Халаа}.",
        englishText = "Check your Draenor garrison's follower mission table for the rare mission Mysteries of Lok-rath. A successful mission awards 100 × {item:26045:Halaa Battle Token} and 40 × {item:26044:Halaa Research Token}, enough for either talbuk. Together they cost 170 × {item:26045:Halaa Battle Token} and 35 × {item:26044:Halaa Research Token}." }
    local function talbuk(id, spell, battle, research)
        local reward = atlas.mountRewardItems[id][1]
        local price = "%d × {item:26045:%s} + %d × {item:26044:%s}"
        local buy = { title = "Купи поводья в Халаа", englishTitle = "Buy the reins in Halaa", completionMount = id,
            text = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}\n\n"
                .. ("Купи {item:%d:%s} у торговца своей фракции за "):format(reward.item, reward.name)
                .. price:format(battle, "Боевой знак Халаа", research, "Исследовательский знак Халаа") .. ".",
            englishText = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}\n\n"
                .. ("Buy the {item:%d:%s} from your faction's vendor for "):format(reward.item, reward.englishName)
                .. price:format(battle, "Halaa Battle Token", research, "Halaa Research Token") .. "." }
        atlas.mountGuides[id] = { spell = spell, points = vendors, sections = { control, tokens, mission, buy } }
    end
    talbuk(151, 34790, 100, 20)
    talbuk(171, 39316, 70, 15)
end

-- https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-trading-post
-- https://news.blizzard.com/en-us/article/23442725/warlords-of-draenor-mounts-pets-and-more
-- https://www.wowhead.com/faction=1710/shatari-defense
-- https://www.warcraftmounts.com/mounts/ironsidewarwolf.php
do
    local function tradingPost(id, factionID, farmPoint, repText, englishRepText)
        local vendor, reward = atlas.journalVendorCorrections[id], atlas.mountRewardItems[id][1]
        local build = { title = "Открой торговую лавку", englishTitle = "Open the Trading Post", completionTradingPost = id,
            text = "В гарнизоне Дренора у стола архитектора построй торговую лавку на среднем участке. Изучи чертёж {item:111986:Торговая лавка, уровень 2} у торговца чертежами гарнизона, улучши здание и заверши строительство у таблички на участке. Внутри появится интендант твоей фракции.",
            englishText = "At the architect's table in your Draenor garrison, build a Trading Post on a medium plot. Learn the {item:111986:Trading Post, Level 2} blueprint from the garrison blueprint vendor, upgrade the building and finalize construction at its plot marker. Your faction's quartermaster appears inside." }
        local grind = { title = "Добейся превознесения", englishTitle = "Reach Exalted",
            completionStanding = { factionID = factionID, rank = 8 },
            text = repText .. " {point:1}\n\nДля покупки также понадобятся апекситовые кристаллы. Их дают, например, за ежедневные задания на штурм со стола в ратуше гарнизона.",
            englishText = englishRepText .. " {point:1}\n\nYou will also need Apexis Crystals for the purchase. One source is the daily assault from the war planning table in your garrison's town hall." }
        local buy = { title = "Купи маунта в своей лавке", englishTitle = "Buy the mount at your Trading Post",
            text = ("{side:%s} Войди в свою торговую лавку. Там тебя ждёт {npcID:%d:%s}. В карточке покупки метка продавца учитывает участок, на котором ты построил лавку. Базовая цена {item:%d:%s} — {gold:5000} и 5 000 × {currency:823:Апекситовый кристалл}. Проверь цену в окне торговца с учётом своих скидок. После изучения появится и вариант для другой фракции."):format(vendor.faction, vendor.npc, vendor.name, reward.item, reward.name),
            englishText = ("{side:%s} Visit {npcID:%d:%s} inside your Trading Post. The vendor marker on the purchase source follows your own building plot. The base price of the {item:%d:%s} is {gold:5000} and 5,000 × {currency:823:Apexis Crystal}. Check the merchant window for your discounted gold price. Learning it also unlocks the other faction's counterpart."):format(vendor.faction, vendor.npc, vendor.englishName, reward.item, reward.englishName) }
        atlas.mountGuides[id] = { spell = vendor.spell, points = { farmPoint }, sections = { build, grind, buy } }
    end
    tradingPost(618, 1710, point(535, .690, .040, "Ставка Ярости Клинка", "Bladefury's Command", "Таладор", "Talador"),
        "{side:Alliance} Убивай бойцов Железной Орды на северо-востоке Таладора или саргераев в городе и гавани Шаттрата на Дреноре. Следи за репутацией защитников Ша'тар.",
        "{side:Alliance} Kill Iron Horde troops at Bladefury's Command in northeastern Talador, or Sargerei in Draenor's Shattrath City and its harbor. Track your Sha'tari Defense reputation.")
    tradingPost(645, 1708, point(543, .475, .301, "Яма", "The Pit", "Горгронд", "Gorgrond"),
        "{side:Horde} Поднимай репутацию с кланом Веселого Черепа в Горгронде. Убивай элитных противников в Яме или существ в Зарослях Вечного Цветения.",
        "{side:Horde} Raise your reputation with the Laughing Skull Orcs in Gorgrond. Kill elites in the Pit or creatures in the Everbloom Wilds.")
end

-- https://www.wowhead.com/news/nazjatar-spotlight-bodyguards-how-to-level-and-rank-rewards-293819
-- https://www.wowhead.com/guide/mount-collecting-battle-for-azeroth
-- https://warcraft.wiki.gg/wiki/Wild_Tame
-- https://warcraft.wiki.gg/wiki/Good_Girl
do
    -- Intro credit accepts any ally. A personal reward quest also confirms the named companion.
    -- https://www.wowhead.com/achievement=13753 and https://www.wowhead.com/achievement=13749 (rank 20)
    local function snapdragon(id, basePoint, factionID, personalQuests, introID, introQuest, englishIntro, startText, englishStart, ally, englishAlly, reward, englishReward)
        local source = atlas.questMountRewards[id]
        local quest = source.quests[1]
        local train = { title = "Подними ранг спутника до 20", englishTitle = "Raise your ally to rank 20",
            completionFriendship = { factionID = factionID, threshold = 5700 },
            text = "Каждый день выбирай того же спутника. На карте Назжатара появятся три его ежедневных задания, каждое даёт 100 опыта спутника. Выполняй их с выбранным спутником. Если добудешь {item:170176:Крыло глубинного ската}, передай его спутнику, чтобы получить ещё 50 опыта.",
            englishText = "Choose the same ally each day. Three ally dailies appear on your Nazjatar map. Complete them with that ally for 100 ally experience each. If you find a {item:170176:Fathom Ray Wing}, give it to the ally for another 50 experience." }
        local start = { title = "Выбери боевого спутника", englishTitle = "Choose your combat ally",
            autoKey = "companion:" .. factionID, completionAll = { introID, personalQuests },
            text = startText .. (" {point:1}. Во время {quest:%d:%s} выбери спутника и выполни три его задания."):format(introID, introQuest),
            englishText = englishStart .. (" {point:1}. During {quest:%d:%s}, choose your ally and complete three ally quests."):format(introID, englishIntro) }
        local gift = { title = "Прими подарок спутника", englishTitle = "Accept your ally's gift",
            completionFlag = { id = quest.id },
            text = ("Когда у спутника будет 20-й ранг, поговори с ним в Назжатаре. Если спутник ещё не с тобой, выбери его в лагере {point:1}. %s предложит {quest:%d:%s}. Сдай задание спутнику и получи {item:%d:%s}. В коллекции другой фракции откроется её вариант варана."):format(ally, quest.id, quest.name, quest.item, reward),
            englishText = ("With your ally at rank 20, speak to them in Nazjatar. If they are not with you, select them at your camp {point:1}. %s offers {quest:%d:%s}. Turn it in to your companion for the {item:%d:%s}. This also unlocks the other faction's snapdragon."):format(englishAlly, quest.id, quest.englishName, quest.item, englishReward) }
        atlas.mountGuides[id] = { spell = source.spell, points = { basePoint }, sections = { start, train, gift } }
    end
    snapdragon(1255, point(1355, .394, .535, "Костёр Глубинного Пламени", "Deepflame Campfire", "Меззамер", "Mezzamere"),
        2375, { 56777, 56778, 56779, 56780, 56217 }, 57006, "Достойный союзник", "A Worthy Ally",
        "{side:Alliance} Начни кампанию Назжатара в Боралусе и следуй по сюжету до открытия спутников в Меззамере. Выбирай {npcID:149804:Мастер охоты Акана} у костра Глубинного Пламени",
        "{side:Alliance} Start the Nazjatar campaign in Boralus and follow the story until combat allies unlock in Mezzamere. Choose {npcID:149804:Hunter Akana} at the Deepflame Campfire",
        "Мастер охоты Акана", "Hunter Akana", "Коралловый морской варан", "Deepcoral Snapdragon")
    snapdragon(1256, point(1355, .498, .646, "Призывная раковина", "Calling Conch", "Новый Дом", "Newhome"),
        2389, { 56813, 56814, 56815, 56816, 56817, 56214 }, 57005, "Начало дружбы", "Becoming a Friend",
        "{side:Horde} Начни кампанию Назжатара в Дазар'алоре и следуй по сюжету до открытия спутников в Новом Доме. Выбирай {npcID:150209:Нери Остроерш} с помощью раковины",
        "{side:Horde} Start the Nazjatar campaign in Dazar'alor and follow the story until combat allies unlock in Newhome. Choose {npcID:150209:Neri Sharpfin} at the Calling Conch",
        "Нери Остроерш", "Neri Sharpfin", "Морской варан из леса водорослей", "Snapdragon Kelpstalker")
end
