local _, atlas = ...

local function point(map, x, y, boss, englishBoss, place, englishPlace, npc, displayID, approximate, names)
    return { map = map, x = x, y = y, boss = boss, englishBoss = englishBoss,
        place = place, englishPlace = englishPlace, npc = npc, displayID = displayID, approximate = approximate,
        npcName = npc and (names and names[1] or boss), englishNpcName = npc and (names and names[2] or englishBoss) }
end

-- https://www.wowhead.com/guide/a-guide-to-the-molten-front-and-respective-quests-58
-- https://www.wowhead.com/quest=29272/need-water-badly
-- https://www.wowhead.com/quest=29245/the-mysterious-seed
-- https://github.com/Questie/Questie/tree/v10.10.2/Database/Cata (NPC and object positions)
atlas.mountGuides[413] = {
    spell = 97359,
    points = {
        point(198, .272, .626, "Мата Коготь", "Matoclaw", "Гора Хиджал", "Mount Hyjal", 52669),
        point(198, .275, .560, "Портал на утесе Нордун", "Nordune Ridge portal", "Гора Хиджал", "Mount Hyjal"),
        point(338, .470, .914, "Малфурион Ярость Бури", "Malfurion Stormrage", "Огненная передовая", "Molten Front", 52135),
        point(198, .435, .459, "Повелитель небес Омнурон", "Skylord Omnuron", "Гора Хиджал", "Mount Hyjal", 40997),
        point(338, .456, .858, "Генерал Талдрис Закат Луны", "General Taldris Moonfall", "Огненная передовая", "Molten Front", 52824),
        point(338, .519, .309, "Анрен Искатель Теней", "Anren Shadowseeker", "Расплавленный поток", "The Molten Flow", 53233),
        point(338, .516, .855, "Толо Белое Копыто", "Tholo Whitehoof", "Огненная передовая", "Molten Front", 52477),
        point(198, .268, .622, "Капитан Сайна Нагоняющая Грозу", "Captain Saynna Stormrunner", "Гора Хиджал", "Mount Hyjal", 52844),
        point(338, .682, .413, "Друиды у солнечного ядра", "Druids by the Solar Core", "Огненная передовая", "Molten Front", nil, nil, true),
        point(338, .507, .873, "Аврилла", "Avrilla", "Огненная передовая", "Molten Front", 52489),
        point(338, .535, .907, "Почва Ун'Горо", "Un'Goro Soil", "Огненная передовая", "Molten Front"),
        point(338, .444, .888, "Варлан Высокая Ветвь", "Varlan Highbough", "Огненная передовая", "Molten Front", 53882),
        point(198, .261, .611, "Старокрон", "Elderlimb", "Гора Хиджал", "Mount Hyjal", 52906),
        point(338, .469, .900, "Дамек Цветобород", "Damek Bloombeard", "Огненная передовая", "Molten Front", 53214),
        point(338, .441, .863, "Айла Темная Буря", "Ayla Shadowstorm", "Огненная передовая", "Molten Front", 53881),
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionFlag = { id = 25372 },
            account = false, liveProgress = true,
            text = "На {zone:198:горе Хиджал} пройди сюжет от Нордрассила до задания {quest:25372} включительно. Если в святилище Малорна {npc:1} {point:1} уже предлагает {quest:29145}, переходи к защите святилища. Продолжай на одном персонаже, чтобы сохранить доступ к открытым этапам.",
            englishText = "Follow the {zone:198} story from Nordrassil through {quest:25372}. If {npc:1} at the Sanctuary of Malorne {point:1} already offers {quest:29145}, move on to defending the sanctuary. Stay on the same character to keep access to the phases you unlock." },
        { title = "Защити святилище Малорна", englishTitle = "Defend the Sanctuary of Malorne",
            completionCriterion = { achievement = 5866, asset = 29198 },
            text = "Задание {quest:29145} выдаёт {npc:1} {point:1}. Поднимись на утёс Нордун {point:2} и отрази нападение в задании {quest:29195}. Вернись по заданию {quest:29196}, спаси союзников в {quest:29197} и защити Малфуриона в {quest:29198}.",
            englishText = "Take {quest:29145} from {npc:1} {point:1}. Fly up to Nordune Ridge {point:2} and repel the attackers in {quest:29195}. Return for {quest:29196}, rescue the allies in {quest:29197} and defend Malfurion in {quest:29198}." },
        { title = "Открой портал", englishTitle = "Open the portal",
            completionCriterion = { achievement = 5866, asset = 29201 },
            text = "В святилище {point:1} выполни {quest:29199} за 20 × {currency:416}. Недостающее добери ежедневными заданиями у святилища. Заверши {quest:29200} и возьми у Малфуриона {quest:29201}. Войди в портал на утёсе {point:2} и помоги закрепиться на Огненной передовой {point:3}.",
            englishText = "At the sanctuary {point:1}, turn in 20 × {currency:416} for {quest:29199}. Earn any missing marks from sanctuary dailies. Complete {quest:29200} and pick up {quest:29201} from Malfurion. Enter the portal on the ridge {point:2} and help establish a foothold on the Molten Front {point:3}." },
        { title = "Друиды-вороны", englishTitle = "Druids of the Talon",
            completionCriterion = { achievement = 5866, asset = 29181 },
            text = "На аванпосте {npc:3} {point:3} предлагает две ветки. Открой обе в любом порядке. Собирай знаки за ежедневные задания в святилище и на передовой. Для {quest:29181} отнеси 150 × {currency:416} в святилище Авианы на {zone:198:горе Хиджал}. На верхнем этаже ждёт {npc:4} {point:4}.",
            englishText = "At the Breach, {npc:3} {point:3} offers two branches. Unlock both in either order. Earn marks from dailies at the sanctuary and on the Front. For {quest:29181}, take 150 × {currency:416} to {npc:4} {point:4} on the upper floor of the Shrine of Aviana in {zone:198}." },
        { title = "Спаси Анрена", englishTitle = "Rescue Anren",
            completionCriterion = { achievement = 5866, asset = 29272 },
            text = "Вернись к {npc:1} {point:1} за заданием {quest:29182}. После ежедневных заданий аванпоста {npc:5} {point:5} предложит {quest:29206}. За день можно пройти только одну из двух веток.\n\nПроводи призывателя ветров и спустись в Расплавленный поток. От {npcID:52444} иди налево, мимо спящих гончих, к дальним камням в лаве. Там лежит {npc:6} {point:6}. Возьми {quest:29272}, проводи Анрена к выходу из пещеры. Задание принимает {npc:7} {point:7}.",
            englishText = "Return to {npc:1} {point:1} for {quest:29182}. After the Breach dailies, take {quest:29206} from {npc:5} {point:5}. You can run only one branch per day.\n\nEscort the Windcaller and drop into the Molten Flow. Turn left at {npcID:52444}, go past the sleeping hounds and cross the rocks in the lava at the back. Find {npc:6} {point:6}, take {quest:29272} and escort him to the cave entrance. Turn it in to {npc:7} {point:7}." },
        { title = "Темные стражницы", englishTitle = "The Shadow Wardens",
            completionCriterion = { achievement = 5866, asset = 29214 },
            text = "На аванпосте {npc:3} {point:3} выдаёт {quest:29214}. На эту ветку отдельно собери 150 × {currency:416}. Вернись через портал в святилище Малорна на {zone:198:горе Хиджал}. К северу от статуи оленя стоит {npc:8} {point:8}. Сдай ей задание.",
            englishText = "Take {quest:29214} from {npc:3} at the Breach {point:3}. This branch costs a separate 150 × {currency:416}. Return through the portal to the Sanctuary of Malorne in {zone:198}. Turn in the quest to {npc:8} just north of the stag statue {point:8}." },
        { title = "Найди багрового плеточника", englishTitle = "Find the Crimson Lasher",
            completionCriterion = { achievement = 5866, asset = 29254 },
            text = "Возьми у {npc:1} {point:1} задание {quest:29215}. После ежедневных заданий аванпоста выбери у {npc:5} {point:5} задание {quest:29205}. Если сегодня уже пошёл с друидами, вернись после сброса.\n\nУ солнечного ядра {point:9} убивай друидов пламени на земле. Рядом с телом появится {object:208535}. Нажми на него, чтобы взять {quest:29245}. На аванпосте {npc:10} {point:10} выдаст {quest:29249}. Посади {item:69675} в {object:208537} за порталом {point:11}. Вернись с плеточником к Аврилле и сдай {quest:29254}.",
            englishText = "Pick up {quest:29215} from {npc:1} {point:1}. After the Breach dailies, choose {quest:29205} from {npc:5} {point:5}. If you already joined the druids today, come back after the reset.\n\nKill Druids of the Flame on the ground near the Solar Core {point:9}. Click the {object:208535} beside a corpse to start {quest:29245}. Return to {npc:10} at the Breach {point:10} for {quest:29249}. Plant the {item:69675} in the {object:208537} behind the portal {point:11}. Bring the lasher back to Avrilla and turn in {quest:29254}." },
        { title = "Призови древних", englishTitle = "Call the Ancients",
            completionCriterion = { achievement = 5866, asset = 29283 },
            text = "Заверши {quest:29182} и {quest:29215}. У дерева на аванпосте откроются три задания. На все три нужно 375 × {currency:416}. Начни с древних, чтобы открыть ещё одно ежедневное задание.\n\nЗадание {quest:29283} выдаёт {npc:12} {point:12}. В святилище Малорна на {zone:198:горе Хиджал} тебя ждёт {npc:13} {point:13}. Передай ему 125 × {currency:416}.",
            englishText = "Complete {quest:29182} and {quest:29215}. Three quests open up by the tree at the Breach. They cost 375 × {currency:416} in total. Start with the Ancients to unlock another daily.\n\nPick up {quest:29283} from {npc:12} {point:12}. Deliver 125 × {currency:416} to {npc:13} {point:13} at the Sanctuary of Malorne in {zone:198}." },
        { title = "Привлеки оружейника", englishTitle = "Recruit the armorer",
            completionCriterion = { achievement = 5866, asset = 29281 },
            text = "На аванпосте Малфуриона {npc:14} {point:14} выдаёт {quest:29281}. Собери 125 × {currency:416}. Вернись в святилище Малорна на {zone:198:горе Хиджал}. Задание принимает {npc:1} {point:1}.",
            englishText = "Pick up {quest:29281} from {npc:14} at Malfurion's Breach {point:14}. Take 125 × {currency:416} to {npc:1} {point:1} at the Sanctuary of Malorne in {zone:198}." },
        { title = "Наполни лунный колодец", englishTitle = "Fill the moonwell",
            completionCriterion = { achievement = 5866, asset = 29279 },
            text = "У колодца на аванпосте {npc:15} {point:15} выдаёт {quest:29279}. Собери 125 × {currency:416}. В святилище Малорна на {zone:198:горе Хиджал} задание принимает {npc:1} {point:1}.",
            englishText = "At the Breach moonwell, pick up {quest:29279} from {npc:15} {point:15}. Take 125 × {currency:416} to {npc:1} {point:1} at the Sanctuary of Malorne in {zone:198}." },
        { title = "Награда", englishTitle = "Reward", completionMount = 413,
            text = "Когда зачтены все девять условий {achievement:5866}, забери из почты и изучи {item:69213}.",
            englishText = "Once all nine criteria of {achievement:5866} are complete, collect the {item:69213} from your mailbox and learn it." },
    },
}

-- https://www.wowhead.com/guide/honeyback-hive-reputation-bee-mount-rewards
-- The hive (2395) and the bee's own growth (2398) use separate standings.
-- https://www.wowhead.com/faction=2398/honeyback-harvester
atlas.mountGuides[1013] = { spell = 259741,
    points = {
        point(942, .6926, .6418, "Барри", "Barry", "Долина Штормов", "Stormsong Valley", 153393),
        point(942, .6293, .2658, "Вход в улей Медокрылов", "Honeyback Hive entrance", "Долина Штормов", "Stormsong Valley"),
        point(942, .6320, .2844, "Первая сота", "First jelly deposit", "Долина Штормов", "Stormsong Valley"),
        point(942, .6042, .1852, "Медодав", "Honey Smasher", "Долина Штормов", "Stormsong Valley", 154154),
        point(942, .625, .263, "Фуражир из улья Медокрылов", "Honeyback Harvester", "Долина Штормов", "Stormsong Valley", 155745),
    },
    sections = {
        { title = "Выбери пчелу-питомца", englishTitle = "Choose a bee companion", completionPet = { 2442, 2404 },
            text = "{side:Alliance} Для открытия улья нужен персонаж Альянса и один из двух питомцев.\n{npcID:143176} продаётся на аукционе. Второй вариант — {npcID:143730} за достижение {achievement:13062}.",
            englishText = "{side:Alliance} You need an Alliance character and one of two pets to unlock the hive.\nBuy a {npcID:143176} on the Auction House or earn {npcID:143730} from {achievement:13062}." },
        { title = "Открой улей и покорми фуражира", englishTitle = "Unlock the hive and feed the harvester",
            completionFriendship = { factionID = 2398, threshold = 1 },
            text = "У медоварни Милденхоллов в {zone:942:долине Штормов} тебя ждёт {npc:1}. Призови пчелу рядом с ним и дождись диалога. По зелёному следу лети ко входу в улей {point:2}.\nПредложи матери улья 1 × {item:168822} из ближайшей соты {point:3}. Поговори с Барри и дождись конца танца. Иди за ним внутрь, снова поговори и отдай {item:168822} пчеле в медовом бассейне слева — {npcID:154023}.",
            englishText = "Find {npc:1} by Mildenhall Meadery in {zone:942}. Summon your bee beside him and wait for the dialogue. Follow the green trail to the hive entrance {point:2}.\nOffer the Hivemother 1 × {item:168822} from the nearby deposit {point:3}. Talk to Barry and wait for his dance to end. Follow him inside, speak to him again and feed {item:168822} to the {npcID:154023} in the honey pool on the left." },
        { title = "Добейся превознесения с ульем", englishTitle = "Reach Exalted with Honeyback Hive",
            completionStanding = { factionID = 2395, rank = 8 },
            text = "По всей {zone:942:долине Штормов} встречается {object:327230}. Собирай молочко из сот или покупай его на аукционе и корми фуражира в улье.\nРаз в день за репутацией отправляйся на север, где бродит {npc:4}. У цветов в долине ищи пчелу {npcID:155069}. Поговори с ней и отбивай волны врагов, затем забери молочко.\nС почтения Барри продаёт {item:169109} за 20 × {item:168825}. Они показывают соты на миникарте в течение часа.",
            englishText = "Look for {object:327230} nodes across {zone:942} or buy jelly on the Auction House. Feed the harvester in the hive.\nFor extra reputation, kill {npc:4} once a day on the northern patrol route. Talk to a {npcID:155069} near flowers in the valley, fend off waves of enemies and collect the jelly.\nAt Revered, Barry sells {item:169109} for 20 × {item:168825}. They show deposits on the minimap for one hour." },
        { title = "Вырасти взрослого фуражира", englishTitle = "Raise a mature harvester",
            completionFriendship = { factionID = 2398, threshold = 10500 },
            text = "У пчелы своя шкала роста. Проверяй её при кормлении в улье {point:2}, даже если уже достиг превознесения. Для первой стадии нужно 3 500 очков, затем ещё 7 000.\nЗа одно кормление без бонусов получишь 5 очков за {item:168822}, 20 за {item:168825} или 40 за {item:168828}.",
            englishText = "Your bee has its own growth bar. Check it when feeding the bee in the hive {point:2}, even at Exalted. The first stage takes 3,500 points and the next takes another 7,000.\nEach feeding grants 5 points for {item:168822}, 20 for {item:168825} or 40 for {item:168828} before bonuses." },
        { title = "Покидая улей", englishTitle = "Leaving the Hive", completionFlag = { id = 56108, account = false },
            text = "Когда пчела вырастет, задание {quest:56108} выдаст {npc:5}. Поговори с Барри в улье. Выйди из пещеры и сдай {quest:56108} фуражиру в сбруе у входа {point:2}. Награда — {item:170069}.",
            englishText = "Once the bee is mature, accept {quest:56108} from the {npc:5}. Speak to Barry in the hive. Go outside and turn in {quest:56108} to the harnessed harvester at the entrance {point:2} for {item:170069}." },
    },
}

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
        text = "Развей гарнизон до 2-го уровня и изучи рыбную ловлю Дренора. Выполни цепочку у пруда.\n{side:Alliance} {npc:1} — от {quest:34194} до {quest:36202}.\n{side:Horde} {npc:2} — от {quest:34758} до {quest:36132}.",
        englishText = "Upgrade your garrison to level 2 and learn Draenor Fishing. Complete the quest chain by the pond.\n{side:Alliance} {npc:1} — from {quest:34194} to {quest:36202}.\n{side:Horde} {npc:2} — from {quest:34758} to {quest:36132}." }
    local upgrade = { title = "Хижина 3-го уровня", englishTitle = "Level 3 Fishing Shack",
        text = "Повысь гарнизон до 3-го уровня. Лови огромную рыбу семи видов для достижения {achievement:9462}. Купи у торговца чертежами {item:111928}. Изучи чертёж, закажи улучшение за столом архитектора и заверши строительство у хижины.",
        englishText = "Upgrade your garrison to level 3. Catch all seven kinds of enormous fish for {achievement:9462}. Buy {item:111928} from the blueprint vendor. Learn it, order the upgrade at the architect's table and finalize construction at the shack." }
    local bait = { title = "Наживка из пруда", englishTitle = "Bait from the pond",
        text = "Рыбачь в пруду гарнизона, пока не попадётся нужная рыба.\n{side:Alliance} {item:116158}.\n{side:Horde} {item:112633}.",
        englishText = "Fish in the garrison pond until you catch the bait for your faction.\n{side:Alliance} {item:116158}.\n{side:Horde} {item:112633}." }
    local cave = { title = "Обитатель пещер", englishTitle = "Cavedweller",
        text = "Используй рыбу у пруда и победи появившегося противника.\n{side:Alliance} {npcID:85715}.\n{side:Horde} {npcID:81171}.\nВ добыче могут быть {item:46109} и {item:23720}. Если не повезло, поймай ещё одну рыбу и повтори призыв.",
        englishText = "Use the fish by the pond and defeat the creature that appears.\n{side:Alliance} {npcID:85715}.\n{side:Horde} {npcID:81171}.\nBoth can drop the {item:46109} and the {item:23720}. If you miss out, catch another fish and summon again." }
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
            text = "Доведи навык рыбной ловли Дренора до 100. Возьми задание в хижине и поймай особую рыбу.\n{side:Alliance} {npcID:85708} даёт {quest:36870}. Рыбачь в {zone:539:Долине Призрачной Луны}.\n{side:Horde} {npcID:79971} даёт {quest:36612}. Рыбачь на {zone:525:Хребте Ледяного Огня}.",
            englishText = "Reach 100 Draenor Fishing. Pick up the quest at the shack and catch the special fish.\n{side:Alliance} Get {quest:36870} from {npcID:85708}. Fish in {zone:539}.\n{side:Horde} Get {quest:36612} from {npcID:79971}. Fish in {zone:525}." },
        { title = "Поездка в Пандарию", englishTitle = "A trip to Pandaria",
            progressQuest = { id = 36608, point = 3 },
            text = "Возьми {quest:36608} и отправляйся в {zone:418}. На причале Рыболовов тебя ждёт {npc:3}. Покажи ему улов и вернись в гарнизон.",
            englishText = "Accept {quest:36608} and travel to {zone:418}. Show your catch to {npc:3} at Anglers Wharf and return to your garrison." },
        { title = "Нат в команде", englishTitle = "Recruit Nat",
            progressQuest = { id = 36616 },
            text = "У хижины возьми {quest:36611}. Поймай по одной особой рыбе в каждой указанной зоне. Заверши {quest:36616} и назначь Ната в рыбацкую хижину.",
            englishText = "Pick up {quest:36611} at the shack. Catch one lunker in each listed zone. Complete {quest:36616} and assign Nat to the Fishing Shack." },
        { title = "Дружба и монетки", englishTitle = "Friendship and coins",
            text = "Лови гигантскую рыбу в водоёмах Дренора за пределами гарнизона и сдавай её Нату в хижине. Стань его лучшим другом и накопи 100 × {item:117397}. За них {npcID:85984} продаст {item:87791}.",
            englishText = "Fish for lunkers in Draenor outside the garrison and turn them in to Nat at the shack. Reach Best Friend and collect 100 × {item:117397} to buy {item:87791} from {npcID:85984}." },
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
            text = "Вступи в ковенант {covenant:4:Некролордов} в {zone:1536:Малдраксусе}. Развей фабрику поганищ до 2-го уровня и пройди обучение сшиванию поганищ.",
            englishText = "Join the {covenant:4} in {zone:1536}. Upgrade the Abomination Factory to rank 2 and finish the Abominable Stitching introduction." },
        { title = "Освободи Ниину", englishTitle = "Free Neena",
            progressQuest = { id = 59615, point = 2 },
            text = "Тебе нужен {item:184354}. Его носит {npc:1}. Открой клетку рядом с ней. На холме тебя будет ждать {npc:2}. Возьми {quest:59615} и расспроси Ниину о будущем теле. На фабрике задание примет {npc:5}.",
            englishText = "Defeat {npc:1} for the {item:184354}. Unlock the nearby cage and follow {npc:2} to the hill. Accept {quest:59615} and ask Neena about her new body. Turn the quest in to {npc:5} at the factory." },
        { title = "Сшей тело Ниины", englishTitle = "Stitch Neena's body",
            text = "Собери 20 × {item:178061}. На фабрике используй {npc:3}. Выбери рецепт {spell:326379}.",
            englishText = "Gather 20 × {item:178061}. Use the {npc:3} at the factory to craft {spell:326379}." },
        { title = "На охоту с Нииной", englishTitle = "Hunt with Neena",
            text = "Призови Ниину и убедись, что она сопровождает тебя. Твоя цель — {npc:4}. Победи её с активной Нииной и проверь добычу на {item:182075}.",
            englishText = "Summon Neena and make sure she is following you. Defeat {npc:4} with Neena active and check the loot for the {item:182075}." },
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
            text = "В святилище {covenant:2:Вентиров} открой проводник анимы 1-го уровня и направь аниму на холм Сумрачной Крипты в {zone:1525:Ревендрете}. Если другой игрок уже начал событие, присоединяйся к бою.",
            englishText = "Unlock the rank 1 Anima Conductor in the {covenant:2} sanctum and channel anima to Wanecrypt Hill in {zone:1525}. If another player has already started the event, join the fight." },
        { title = "Болт для баллисты", englishTitle = "A bolt for the ballista",
            text = "У баллисты ждёт {npc:1}. Возьми {quest:59607}. Ищи {item:176397} на земле в Жуткой Лощине {point:2}. Место появления меняется.",
            englishText = "Accept {quest:59607} from {npc:1} by the ballista. Look for a {item:176397} on the ground in Dredhollow {point:2}. Its location varies." },
        { title = "Выстрел по Харике", englishTitle = "Bring Harika down",
            text = "Отдай болт Крылобою и поговори с ним ещё раз, чтобы он выстрелил. Когда {npc:3} спустится, победи её и проверь добычу на {item:180461}.",
            englishText = "Give Wingsmash the bolt and speak to him again to fire the ballista. When {npc:3} lands, defeat her and check for the {item:180461}." },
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
            text = "В святилище {covenant:4:Некролордов} повысь проводник анимы до 3-го уровня. Направь аниму в Театр Боли в {zone:1536:Малдраксусе}. Отправляйся на открытую арену у входа в подземелье.",
            englishText = "Upgrade the Anima Conductor in the {covenant:4:Necrolord} sanctum to rank 3. Channel anima to the Theater of Pain in {zone:1536}. Go to the outdoor arena by the dungeon entrance." },
        { title = "Пять противников", englishTitle = "Five contenders",
            text = "Ежедневное задание {quest:58454} выдаёт {npc:1}. Выйди на арену и победи пятерых претендентов.",
            englishText = "Accept the daily quest {quest:58454} from {npc:1}. Enter the arena and defeat five contenders." },
        { title = "Бой с Сабриэль", englishTitle = "Fight Sabriel",
            completionCriterion = { achievement = 14802, id = 48874 },
            text = "Останься на арене. После пятой победы появится {npc:2}. Победи её и проверь добычу на {item:181815}.",
            englishText = "Stay in the arena. After the fifth victory, {npc:2} appears. Defeat her and check the loot for the {item:181815}." },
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
            progressQuest = { id = 29032, point = 1 },
            text = "{side:Alliance} Отправляйся на Скалу Ледопардов в {zone:83:Зимних Ключах}. Задание выдаёт {npc:1}. Возьми {quest:29032}. Собери восемь детенышей у ближайших логовищ и отнеси их Риверну.",
            englishText = "{side:Alliance} Go to Frostsaber Rock in {zone:83}. Accept {quest:29032} from {npc:1}. Gather eight cubs from the nearby dens and return them to Rivern." },
        { title = "Ежедневный уход", englishTitle = "Daily care",
            text = "Возьми финальное задание {quest:29034} и используй {item:68646} в {zone:83:Зимних Ключах}. Призывай детеныша после ежедневного сброса. Он предложит одно из заданий для этой зоны: {quest:29035}, {quest:29037}, {quest:29038} или {quest:29040}. Сдавай его детенышу, чтобы получить 1 × {item:68644}.",
            englishText = "Accept the final quest {quest:29034} and use the {item:68646} in {zone:83}. Summon the cub after each daily reset. It offers one of four quests in the zone: {quest:29035}, {quest:29037}, {quest:29038}, or {quest:29040}. Turn it in to the cub for 1 × {item:68644}." },
        { title = "Сдать задание и забрать поводья", englishTitle = "Turn in the quest and claim the reins",
            completionFlag = { id = 29034, point = 1 },
            text = "{npc:1} ждёт последние припасы. Принеси ему 20 × {item:68644}, 20 × {item:14047}, 20 × {item:8170} и {gold:80}. Сдай {quest:29034} и используй {item:13086}.",
            englishText = "Bring {npc:1} 20 × {item:68644}, 20 × {item:14047}, 20 × {item:8170}, and {gold:80}. Turn in {quest:29034} and use the {item:13086}." },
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
            progressQuest = { id = 13850, point = 1 },
            text = "{side:Horde} Отправляйся на юго-восток {zone:78:Кратера Ун'Горо}. Там {npc:1} выдаёт задание {quest:13850}. Атакуй ближайших ядошкурых равазавров, пока их яд не подействует на тебя 20 раз. Если они гибнут от одного удара, сними оружие и бей без способностей.",
            englishText = "{side:Horde} Find {npc:1} in southeastern {zone:78} and accept {quest:13850}. Attack nearby venomhide ravasaurs until their poison affects you 20 times. If they die in one hit, unequip your weapon and use basic attacks." },
        { title = "Яйца равазавра", englishTitle = "Venomhide eggs",
            progressQuest = { id = 13887, point = 1 },
            text = "{npc:1} предлагает {quest:13887}. Собери 4 × {item:46364} в Заболоченных землях рядом с ним. Ищи светлые яйца в гнездах и возвращайся к наставнику.",
            englishText = "Accept {quest:13887} from {npc:1}. Pick up 4 × {item:46364} in the nearby Marshlands. Look for pale eggs in the nests, then return to your trainer." },
        { title = "Ежедневный уход", englishTitle = "Daily care",
            text = "Возьми {quest:13906} и призови {item:46362}. Предмет работает в {zone:78:Кратере Ун'Горо}, {zone:71:Танарисе} и {zone:81:Силитусе}. После ежедневного сброса равазаврик предложит одно задание: {quest:13889}, {quest:13903}, {quest:13904} или {quest:13905}. Сдавай задание равазаврику, чтобы получить 1 × {item:47196}.",
            englishText = "Accept {quest:13906} and summon the {item:46362}. The item works in {zone:78}, {zone:71}, and {zone:81}. After each daily reset, the hatchling offers one quest: {quest:13889}, {quest:13903}, {quest:13904}, or {quest:13905}. Turn the quest in to the hatchling for 1 × {item:47196}." },
        { title = "Сдать задание и забрать свисток", englishTitle = "Turn in the quest and claim the whistle",
            completionFlag = { id = 13906, point = 1 },
            text = "{npc:1} ждёт последние припасы. Принеси ему 20 × {item:47196}, 20 × {item:14047}, 20 × {item:8170} и {gold:80}. Сдай {quest:13906} и используй {item:46102}.",
            englishText = "Bring {npc:1} 20 × {item:47196}, 20 × {item:14047}, 20 × {item:8170}, and {gold:80}. Turn in {quest:13906} and use the {item:46102}." },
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
                text = "Отправляйся в {zone:1527} в фазе «Видения Н'Зота». Если Ульдум в старой фазе, поговори с {npc:16} у Рамкахена. Если фаза недоступна, начни кампанию «Видения Н'Зота» и открой нападения в Ульдуме. Собери вдоль реки Вир'наал 7 × {item:174858}. Примеры мест сбора {point:1} {point:2}. Профессия не нужна.",
                englishText = "Go to {zone:1527} in the Visions of N'Zoth phase. If you are in the older phase, speak to {npc:16} near Ramkahen. If the phase is unavailable, start the Visions of N'Zoth campaign and unlock Uldum assaults. Gather 7 × {item:174858} along the Vir'naal River. Example gathering spots {point:1} {point:2}. No profession is required." },
            { title = "Найти и покормить альпаку", englishTitle = "Find and feed the alpaca",
                text = "{npc:3} появляется в одной из отмеченных точек. Облети их {point:4} {point:5} {point:6} {point:7} {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14} {point:15}. Она задерживается ненадолго. Сдай ей {quest:58879} за 1 × {item:174858}. Повтори одним персонажем семь раз в разные дни.",
                englishText = "Fly around the spawn points for the {npc:3} {point:4} {point:5} {point:6} {point:7} {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14} {point:15}. The alpaca appears briefly at one of these spots anywhere in the zone. Turn in {quest:58879} for 1 × {item:174858}. Do this seven times on different days with the same character." },
            { title = "Забрать поводья", englishTitle = "Claim the reins", completionFlag = { id = 58887 },
                text = "После седьмого кормления снова поговори с альпакой. Возьми и сразу сдай {quest:58887}, затем используй {item:174859}.",
                englishText = "After the seventh feeding, speak to the alpaca again. Accept and turn in {quest:58887}, then use the {item:174859}." },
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
            englishText = "Gather the supplies ahead of time. Wait for {npc:1} in {zone:1525} north of Darkhaven. When she runs along the river, get in her path. She stops when she runs into a player, and you can speak to her. Bring the offerings in order on one character, one per daily reset. You can skip days." },
        { title = "1. Овес", englishTitle = "1. Oats", completionFlag = { id = 62038 },
            text = "Собери 8 × {item:182581}. У полей ищи {object:357515} в {zone:52:Западном Крае} {point:2} {point:3} {point:4} {point:5} {point:6}. Овёс ждёт {npc:1}. Отдай ей собранное.",
            englishText = "Collect 8 × {item:182581} by looting the {object:357515} in the fields of {zone:52} {point:2} {point:3} {point:4} {point:5} {point:6}. Give the oats to {npc:1}." },
        { title = "2. Щетка", englishTitle = "2. Brush", completionFlag = { id = 62042 },
            text = "{npc:7} в Темном Приюте даст {item:182585}. Её ждёт {npc:1}.",
            englishText = "Ask {npc:7} in Darkhaven for a {item:182585} and take it to {npc:1}." },
        { title = "3. Подковы", englishTitle = "3. Horseshoes", completionFlag = { id = 62047 },
            text = "Подбери 4 × {item:182595} у дорог к югу и востоку от Темного Приюта {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14}. Подковы ждёт {npc:1}. Отнеси их ей.",
            englishText = "Pick up 4 × {item:182595} along the roads south and east of Darkhaven {point:8} {point:9} {point:10} {point:11} {point:12} {point:13} {point:14}. Take them to {npc:1}." },
        { title = "4. Вода", englishTitle = "4. Water", completionFlag = { id = 62049 },
            text = "Подбери {item:182620} рядом с повозкой в Темном Приюте {point:15}. Используй его у воды в {zone:1533:Бастионе} или {zone:1565:Арденвельде} {point:16}, чтобы получить {item:182599}. Воду ждёт {npc:1}. Отнеси ведро ей.",
            englishText = "Pick up the {item:182620} by the carriage in Darkhaven {point:15}. Use it at water in {zone:1533} or {zone:1565} {point:16} to get a {item:182599}. Take it to {npc:1}." },
        { title = "5. Чепрак", englishTitle = "5. Saddle blanket", completionFlag = { id = 62048 },
            text = "Купи {item:182597} у {npc:17} на Ночном рынке. Проверь в его торговом окне, какие материалы или валюту он принимает. Чепрак ждёт {npc:1}. Отнеси его ей.",
            englishText = "Buy a {item:182597} from {npc:17} in the Night Market. Check the merchant window for the materials or currency he accepts. Take the blanket to {npc:1}." },
        { title = "6. Яблоки и поводья", englishTitle = "6. Apples and reins", completionFlag = { id = 62050 },
            text = "{npc:18} продаёт яблоки. Купи 3 × {item:179271}. Вход к торговцу проходит между ног великана над точкой полета «Обугленные бастионы». Яблоки ждёт {npc:1}. Отдай их ей и забери {item:182614}.",
            englishText = "Buy 3 × {item:179271} from {npc:18}. To reach him, go uphill from the Charred Ramparts flight point and pass between the giant's legs. Give the apples to {npc:1} for {item:182614}." },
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
            englishText = "Look for a small purple Edge of Reality portal in Warlords of Draenor zones. It appears briefly at one of the marked spots. To camp a compact area, start with the close clusters in {zone:525} or {zone:539}. War Mode and Chromie Time affect your phase. Allow at least 48 hours after a zone reset. Once a portal disappears, the earliest possible respawn is two hours if nobody used it or eight hours if someone claimed it." },
        { title = "Долина Призрачной Луны и Хребет Ледяного Огня", englishTitle = "Shadowmoon Valley and Frostfire Ridge",
            text = "{zone:539} {point:1} {point:2} {point:3} {point:4} {point:5} {point:6}\n{zone:525} {point:7} {point:8} {point:9} {point:10}",
            englishText = "{zone:539} {point:1} {point:2} {point:3} {point:4} {point:5} {point:6}\n{zone:525} {point:7} {point:8} {point:9} {point:10}" },
        { title = "Горгронд и Таладор", englishTitle = "Gorgrond and Talador",
            text = "{zone:543} {point:11} {point:12} {point:13} {point:14}\n{zone:535} {point:15} {point:16} {point:17} {point:18} {point:19} {point:20} {point:21}",
            englishText = "{zone:543} {point:11} {point:12} {point:13} {point:14}\n{zone:535} {point:15} {point:16} {point:17} {point:18} {point:19} {point:20} {point:21}" },
        { title = "Награнд и Пики Арака", englishTitle = "Nagrand and Spires of Arak",
            text = "{zone:550} {point:22} {point:23} {point:24}\n{zone:542} {point:25} {point:26} {point:27} {point:28}",
            englishText = "{zone:550} {point:22} {point:23} {point:24}\n{zone:542} {point:25} {point:26} {point:27} {point:28}" },
        { title = "Вход и яйцо", englishTitle = "Entering and looting the egg", completionMount = 682,
            text = "Нажми на портал сразу, как увидишь. Им может воспользоваться один игрок. Внутри подойди к телу птицы и забери из яйца {item:121815} до выхода из сценария. Если портал закрылся при попытке входа из группы, проверь внутриигровую почту.",
            englishText = "Click the portal as soon as you see it. One player can claim it. Inside, approach the fallen bird and loot {item:121815} from the egg before leaving the scenario. If the portal closes as you try to enter while grouped, check your in-game mailbox." },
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
            text = "Открой локальные задания Legion и проходи загадку одним персонажем. {npc:1} ждёт на берегу. Поговори с ним. Войди в пещеру {point:2}, дойди до конца и открой {object:252412} и подбери {item:139783}. Вернись к нему и перебери все варианты разговора. После этого нажимай на сферы строго по порядку.",
            englishText = "Unlock Legion world quests and complete the puzzle on a single character. Speak with {npc:1}. Enter the cave {point:2} and click the {object:252412} at the back to get the {item:139783}. Return to him and exhaust his dialogue. Then click the orbs in order." },
        { title = "Сферы 1–3", englishTitle = "Orbs 1–3", completionFlag = { id = 43732 },
            text = "1. {zone:630} {point:3}. У деревьев пролезь сквозь кусты в скрытую пещеру, где лежит {object:252434}.\n2. {zone:634} {point:4}. Вход скрыт за деревом. {object:252557} лежит за призраком.\n3. {zone:641} {point:5}. Вход закрыт кустами. У круглого столика перепрыгни камни слева и проверь пол за тем местом, где стоит {npc:13}. Там лежит {object:252558}.",
            englishText = "1. {zone:630} {point:3}. Push past the brush near the trees to enter the hidden cave and click the {object:252434}.\n2. {zone:634} {point:4}. The entrance is behind a tree, and the {object:252557} is behind the ghost.\n3. {zone:641} {point:5}. Enter through the brush. At the round table, jump over the rocks on the left and look for the {object:252558} behind the {npc:13}." },
        { title = "Сферы 4–6", englishTitle = "Orbs 4–6", completionFlag = { id = 43735 },
            text = "4. {zone:646} {point:6}. Нырни в проход между камнями и обходи гейзеры. В конце пещеры лежит {object:252559}.\n5. {zone:630} {point:7}. Ищи бурые кусты между кристаллами. {object:252560} лежит внутри круглого обломка на полу.\n6. К северу от {zone:635:острова Брошенного Щита} {point:8}. Переключись на карту {zone:619:Расколотых островов}. Нырни ниже большой белой акулы ко входу в пещеру. Внутри лежит {object:252561}.",
            englishText = "4. {zone:646} {point:6}. Dive into the opening between the rocks and avoid the geysers on the way to the {object:252559}.\n5. {zone:630} {point:7}. Look for brown brush among the crystals. The {object:252560} is tucked inside a round object on the cave floor.\n6. North of {zone:635} {point:8}. Use the {zone:619} map and dive below the great white shark to reach the cave containing the {object:252561}." },
        { title = "Сферы 7–9", englishTitle = "Orbs 7–9", completionFlag = { id = 43760 },
            text = "7. {zone:650} {point:9}. Войди через кусты правее открытой пещеры. {object:252562} лежит внутри черепа.\n8. {zone:630} {point:10}. Вход в пещеру скрыт кустами. Внутри тоже спрятана {object:252563}.\n9. {zone:790:Око Азшары в открытом мире} {point:11}. Заплыви в затонувший корабль снизу, поднимись внутри и проплыви через узкие проёмы. В конце корабля нырни к водорослям слева. За ними пещера, где справа между сталагмитами лежит {object:252564}. Пригодится подводное дыхание.",
            englishText = "7. {zone:650} {point:9}. Take the hidden entrance in the brush to the right of the open cave. The {object:252562} is inside a skull.\n8. {zone:630} {point:10}. Brush hides both the cave entrance and the {object:252563}.\n9. {zone:790:Open-world Eye of Azshara} {point:11}. Enter the wreck from below, swim up through the interior, then pass through the narrow openings. At the far end, dive towards the kelp on the left. There is a cave behind it with the {object:252564} between stalagmites on the right. Water breathing helps." },
        { title = "Сфера 10 · у Драк’тула", englishTitle = "Orb 10 · Drak’thul", completionFlag = { id = 43761 },
            text = "На столе за {npc:1} лежит {object:252565}. Нажми на неё.",
            englishText = "Click the {object:252565} on the table behind {npc:1}." },
        { title = "Локальное задание Косумота", englishTitle = "Kosumoth’s world quest", key = "Orb 10 and the world quest",
            text = "Снова поговори с {npc:1}. В {zone:790:открытом мире Ока Азшары} появится задание {quest:43798}. Посмотри награду на карте. Если указан {item:138201}, цель задания — {npc:12}. Победи его. Если указан питомец, проверяй награду после смены двухнедельного цикла. В пределах региона награда одна для всех персонажей.",
            englishText = "Speak to {npc:1} again to unlock {quest:43798} in {zone:790:open-world Eye of Azshara}. Check the quest reward on the map. When it shows {item:138201}, kill {npc:12} to complete the quest. If it shows the pet, check again after the two-week rotation. The reward is shared across the region." },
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
            text = "Выставь эпохальную сложность и войди в подземелье {journal:860} через портал на мостике башни в {zone:42:Перевале Мертвого Ветра} {point:1}. Для этого маршрута ключ не нужен. Таймер начинается, когда открываешь первую дверь и в чате появляется сообщение о холоде. До первого осколка восемь минут.",
            englishText = "Set your dungeon difficulty to Mythic and use the portal on the tower bridge in {zone:42} to enter {journal:860} {point:1}. Leave the keystone interface alone. The timer starts when you open the first door and see the message about a chill in chat. You have eight minutes to reach the first fragment." },
        { title = "Осколки 1–3 · Опера, покои и Мороуз", englishTitle = "Fragments 1–3 · Opera, chambers and Moroes",
            text = "1. Заверши событие Оперы. Пройди за сцену, затем через оркестровую яму в зрительный зал. Нажми на осколок у зрительских мест перед сценой, чтобы получить «Отголосок Медива» на 6 минут. Следующие осколки добавляют по 5 минут, пока не соберёшь все пять.\n2. В гостевых покоях находится {npc:2}. Осколок в боковой комнате слева перед её залом. Бой с Девой можно пропустить.\n3. В банкетном зале ждёт {npc:3}. Убей его. Следующий осколок лежит за столом в банкетном зале.",
            englishText = "1. Finish the Opera event. Take the backstage route through the pit to the audience and click the fragment by the seats in front of the stage for six minutes of Medivh's Echo. Later fragments add five minutes until you collect all five.\n2. Enter the Guest Chambers towards the {npc:2}. The fragment is in a side room on the left before her hall. You can skip the Maiden.\n3. Kill {npc:3} and click the fragment behind the table in the Banquet Hall." },
        { title = "Осколки 4–5 · Пауки и Смотритель", englishTitle = "Fragments 4–5 · Spiders and the Curator",
            text = "4. Спустись под банкетный зал в комнаты слуг. Ищи осколок в глубине комнаты с пауками. Воспользуйся порталом рядом с ним, чтобы вернуться ко входу.\n5. Поднимись в зверинец, где находится {npc:4}, и убей его. Нажми на осколок, который появится после боя. Пять осколков превращают «Отголосок Медива» в «Присутствие Медива».",
            englishText = "4. Go down from the Banquet Hall to the Servants' Quarters. Find the fragment at the back of the spider room. Take the portal next to it back to the entrance.\n5. Go upstairs to the Menagerie and kill {npc:4}. Click the fragment that spawns after the fight. With all five fragments, Medivh's Echo becomes Medivh's Presence." },
        { title = "Терраса Хозяина · Ночная Погибель", englishTitle = "Master's Terrace · Nightbane",
            text = "Пока действует «Присутствие Медива», вернись вниз на Террасу Хозяина. Там появится {npcID:115038}. Поговори с ней, чтобы появилась {npcID:114895}. Убей её и забери добычу. {item:142552} выпадает с шансом. Попытка получить добычу доступна раз в неделю на персонажа.",
            englishText = "While Medivh's Presence is active, go back down to the Master's Terrace and speak to the {npcID:115038}. The image summons {npcID:114895}. Defeat and loot him for a chance at {item:142552}. Each character can loot the encounter once per week." },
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
            text = "Пройди вступительные задания {zone:1355:Назжатара} до открытия локальных заданий. {npc:1} ранен. Найди его, возьми задание {side:Alliance} {quest:55983} или {side:Horde} {quest:55530} и сопроводи его в лагерь своей фракции. Выполни {quest:55529}, чтобы познакомиться с четырьмя торговцами.",
            englishText = "Finish {zone:1355}'s introductory story through the unlock of world quests. Find wounded {npc:1}, accept {side:Alliance} {quest:55983} or {side:Horde} {quest:55530}, and escort him to your faction hub. Complete {quest:55529} to meet the four vendors." },
        { title = "Торговцы в лагерях фракций", englishTitle = "Vendors in each faction hub",
            text = "{side:Alliance} Меззамер: {npc:5}, {npc:7}, {npc:9}, {npc:11}.\n{side:Horde} Новый Дом: {npc:6}, {npc:8}, {npc:10}, {npc:12}.",
            englishText = "{side:Alliance} Mezzamere: {npc:5}, {npc:7}, {npc:9}, {npc:11}.\n{side:Horde} Newhome: {npc:6}, {npc:8}, {npc:10}, {npc:12}." },
        { title = "Бентосный плащ и тайный ассортимент", englishTitle = "Benthic cloak and secret stock",
            text = "Получай и открывай {item:169481}, пока не выпадет {item:169489}. Цена плаща — 5 × {currency:1721} у торговца бентосной экипировкой. Надень нужный плащ и поговори с торговцем. {npc:3} ждёт в Меззамере, {npc:4} — в Новом Доме. Ассортимент меняется ежедневно, а конёк есть только в отдельные дни. В день продажи понадобятся 4 × {item:169783}, 2 × {item:169780} и 1 × {item:170100}.",
            englishText = "Open {item:169481} tokens until you get the {item:169489}. Each token costs 5 × {currency:1721} at a Benthic gear vendor. Equip the cape before speaking with {npc:3} in Mezzamere or {npc:4} in Newhome. His stock rotates daily, and the mount is only offered on certain days. On the day it appears, bring 4 × {item:169783}, 2 × {item:169780} and 1 × {item:170100}." },
        { title = "Тако · выручить Мурлоко", englishTitle = "Taco · Rescue Murloco",
            text = "Тако можно купить заранее. {npc:2} находится в укрытии. Дождись, пока наги запрут его в клетке. Убей стражей и отбей следующие волны. В экипированном плаще купи {item:170100} за {gold:666}. После спасения он торгует около пяти минут.",
            englishText = "You can buy the taco ahead of time. At the hideaway of {npc:2}, look for the event where naga lock him in a cage. Kill the guards and fend off the next waves. With the cape equipped, buy {item:170100} for {gold:666}. He sells it for about five minutes after the rescue." },
        { title = "Обмен · 2 камня крови", englishTitle = "Barter · Two blood stones",
            text = "Меняй товары в день продажи конька. Первые товары в каждой цепочке покупаются за золото.\n{npcID:151952} > 288 × {item:167912} > {npcID:151953} > 48 × {item:167916}. В воде используй носки, чтобы получить {item:167923}, затем {npcID:151951} обменяет чистые носки на 16 × {item:167908}.\n{npcID:151950} > 210 × {item:167896} > {npcID:151951} > 70 × {item:167905} > {npcID:151953} > 14 × {item:167913}.\n{npcID:151950} обменяет {item:167908} и {item:167913} на 2 × {item:169780}.",
            englishText = "Trade on a day when the mount is for sale. Buy the first item in each chain with gold.\n{npcID:151952} > 288 × {item:167912} > {npcID:151953} > 48 × {item:167916}. Use the socks in the water to make {item:167923}, then trade them to {npcID:151951} for 16 × {item:167908}.\n{npcID:151950} > 210 × {item:167896} > {npcID:151951} > 70 × {item:167905} > {npcID:151953} > 14 × {item:167913}.\nTrade {item:167908} and {item:167913} to {npcID:151950} for 2 × {item:169780}." },
        { title = "Обмен · 4 мизинца", englishTitle = "Barter · Four fingers",
            text = "{npcID:151953} > 128 × {item:167915} > {npcID:151952} > 32 × {item:167911} > {npcID:151950} > 16 × {item:167904}.\n{npcID:151950} > 504 × {item:167896} > {npcID:151951} > 168 × {item:167905} > {npcID:151952} > 28 × {item:167909}.\n{npcID:151953} обменяет {item:167904} и {item:167909} на 4 × {item:169783}.",
            englishText = "{npcID:151953} > 128 × {item:167915} > {npcID:151952} > 32 × {item:167911} > {npcID:151950} > 16 × {item:167904}.\n{npcID:151950} > 504 × {item:167896} > {npcID:151951} > 168 × {item:167905} > {npcID:151952} > 28 × {item:167909}.\nTrade {item:167904} and {item:167909} to {npcID:151953} for 4 × {item:169783}." },
        { title = "Мррл · купить конька", englishTitle = "Mrrl · Buy the tidestallion", completionAchievement = 13707,
            text = "Надень нужный плащ и вернись к торговцу. {npc:3} ждёт в Меззамере, {npc:4} — в Новом Доме. Обменяй 4 × {item:169783}, 2 × {item:169780} и 1 × {item:170100} на {item:169202}. У камней и мизинцев есть срок хранения, так что заверши покупку в день обмена.",
            englishText = "Return to {npc:3} in Mezzamere or {npc:4} in Newhome wearing the cape. Trade 4 × {item:169783}, 2 × {item:169780} and 1 × {item:170100} for {item:169202}. The stones and fingers expire, so finish the purchase on the day you trade." },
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
            text = "Лови рыбу в открытой воде там, где появляется {npc:1}, пока не получишь {item:187662}. Можно купить её на аукционе. {npc:2} рыбачит на юге {zone:1536:Малдраксуса}. Отнеси ей жижу. Она попросит три компонента для наживки.",
            englishText = "Fish in open water by {npc:1} until you get {item:187662}. You can also buy it on the Auction House. Take it to {npc:2} at her fishing spot in southern {zone:1536}. She will ask for three ingredients." },
        { title = "Три компонента", englishTitle = "Three ingredients",
            text = "{zone:102} {point:3}. Проплыви по подводной трубе в Резервуар Кривого Клыка. В общей пещере до порталов подземелий найди скопление {point:4} и вылови {item:187915}.\n{zone:1499} в {zone:1355:Назжатаре} {point:5}. Вылови {item:187922} из косяка. Он выскочит из сумки, поэтому сразу нажми на рыбу рядом с собой.\nТерраса Нар'шолы в {zone:205:Мерцающем просторе} {point:6}. Осмотри балкон башни на втором уровне подводных руин. {item:187916} скрыта среди зелени.",
            englishText = "{zone:102} {point:3}. Swim down the pipe into Coilfang Reservoir. Find the cluster in the shared cavern before the dungeon portals {point:4} and fish up the {item:187915}.\n{zone:1499} in {zone:1355} {point:5}. Fish the {item:187922} out of its school. It slips away, so immediately click the fish flopping beside you.\nNar'shola Terrace in the {zone:205} {point:6}. Look at the tower balcony on the second level of the submerged ruins for the {item:187916} among the greenery." },
        { title = "Наживка и призыв Гирукона", englishTitle = "The lure and summoning Hirukon",
            text = "{npc:2} примет жижу и компоненты и выдаст {item:187923}. Применяй наживку, если {npc:1} сегодня ещё не погибал в бою с тобой. Используй наживку у этого водоёма и забрось удочку в появившееся скопление аурелидов. Забери улов, дождись, пока он выйдет на поверхность, и убей его.",
            englishText = "Return to {npc:2} with the goop and ingredients for an {item:187923}. Before using it, make sure you have not killed {npc:1} that day. Use the lure at that pool and cast into the Aurelid Cluster that appears. Loot your catch, wait for him to surface and defeat him." },
        { title = "Добыча", englishTitle = "Looting the mount", completionMount = 1434,
            text = "Если {npc:1} появился по твоему призыву, ты получишь {item:187676} гарантированно за первое убийство за день. У остальных участников при первом убийстве за день есть шанс на полип. После недельного сброса {npc:2} выдаст новую наживку.",
            englishText = "The player who summons {npc:1} gets {item:187676} on their first kill of the day. Other players have a chance at the mount on their first kill of the day. After using a lure, you can return to {npc:2} after the weekly reset for another one." },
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
            text = "Открой {zone:1543:Утробу} и выполни у {npc:1} задания {quest:60284} и {quest:60285} для доступа к Цитадели Вечных Мук и Загонам. Достигни у неё Признания. Купи {item:184870} за 1500 × {currency:1767} и, если ещё не умеешь пользоваться крюками, купи и используй {item:184653}. Отложи 2000 × {currency:1767} на кодекс.",
            englishText = "Unlock {zone:1543} and complete {quest:60284} and {quest:60285} for {npc:1} to access Perdition Hold and the Beastwarrens. Reach Appreciative with her. Buy a {item:184870} for 1,500 × {currency:1767}. If you have yet to unlock grappling, buy and use the {item:184653}. Set aside 2,000 × {currency:1767} for the codex." },
        { title = "Алтарь Господства · сундук с рунами", englishTitle = "Altar of Domination · Runed Chest", completionFlag = { id = 63611 },
            text = "Во время атаки {covenant:4:Некролордов} платформа недоступна. В остальное время зацепись за крюк {point:2}, иди на юго-восток вверх по ступеням и используй следующий крюк к платформе в зелёной дымке {point:3}. Нажми дополнительную кнопку действия. Стоя лицом к сундуку, запиши шесть рун на столбах, начав со столба слева и двигаясь по часовой стрелке. Нажимай на пары рун над сундуком, чтобы расставить их в этом порядке за четыре обмена. Забери {item:185056}. Если исчерпаешь ходы, повторить можно через два часа.",
            englishText = "The platform is inaccessible during the {covenant:4:Necrolord} Assault. Otherwise, use the grapple {point:2}, head southeast up the steps and take the next grapple to the platform in the green haze {point:3}. Press the extra action button. Facing the chest, record the six pillar runes, starting on your left and moving clockwise. Click pairs of runes above the chest to arrange them in that order within four swaps. Loot the {item:185056}. If you run out of swaps, you can retry in two hours." },
        { title = "Кодекс и три страницы", englishTitle = "The codex and its three pages",
            text = "Купи у {npc:1} {item:185350} за 2000 × {currency:1767}.\nКовка. Войди в пещеру в Загонах {point:4} и подбери страницу в глубине {point:5}.\nДуши. Осмотри платформу в Цитадели Вечных Мук, где стоит {npc:6}.\nПривязывание. Используй рунический телепорт {point:7} и забери страницу на платформе над Тремакулумом {point:8}.\nДобавь страницы в {item:185350}, чтобы получить {item:185632}.",
            englishText = "Buy the {item:185350} from {npc:1} for 2,000 × {currency:1767}.\nForging. Enter the Beastwarrens cave {point:4} and pick up the page at the back {point:5}.\nSouls. Check the platform of {npc:6} in Perdition Hold.\nBinding. Use the rune teleporter {point:7} and collect the page on the platform above the Tremaculum {point:8}.\nAdd the pages to your {item:185350} to get the {item:185632}." },
        { title = "Ровус, душа волка и стигийские материалы", englishTitle = "Rhovus, the wolf soul and Stygia materials",
            text = "{npc:9} оставляет {item:185473}, если при тебе {item:185632}. Убей его. У него суточное ограничение добычи, и он отсутствует во время атаки {covenant:1:Кирий}.\n{npc:10} — призрачный волк. Он движется вдоль реки душ от точки появления к {point:11}. Пройди ему навстречу и взаимодействуй с ним, чтобы получить {item:185471}.\nИспользуй {item:184870}, чтобы собрать из нексусов {zone:1543:Утробы} по 200 × {item:185618} и {item:185617}. Ищи нексусы на мини-карте, например в Загонах.",
            englishText = "With the {item:185632}, kill {npc:9} for {item:185473}. He has a daily loot lockout and is absent during the {covenant:1} Assault.\nFind the {npc:10}, a spectral wolf that follows the River of Souls from his spawn to {point:11}. Walk against its route and interact to get the {item:185471}.\nUse the {item:184870} on nexuses in {zone:1543:the Maw} to collect 200 × {item:185618} and 200 × {item:185617}. Look for nexuses on the minimap, including in the Beastwarrens." },
        { title = "Наковальня и ритуал", englishTitle = "The anvil and the binding", completionFlag = { id = 63684 },
            text = "Поднимись по крюкам {point:2} {point:12} {point:13} {point:14} к наковальне {point:15}. Выплавь 20 × {item:185630}, затем используй их и {item:185473} для создания {item:185474}.\nУ алтаря {point:16} для ритуала нужны остов и {item:185471}. Соедини их, чтобы создать {item:185475}. Используй предмет на ровной площадке подальше от обрыва. Порядок рун подскажет {item:185056}. Нажимай их в той же последовательности на панели гончей. После ошибки следующая попытка доступна примерно через минуту. Заверши задание и получи {item:184168}.",
            englishText = "Follow the grapples {point:2} {point:12} {point:13} {point:14} to the anvil {point:15}. Forge 20 × {item:185630}, then use them and the {item:185473} to craft the {item:185474}.\nAt the altar {point:16}, combine the husk with the {item:185471} to create the {item:185475}. Use it on flat ground away from cliffs. Press the runes on its vehicle bar in the order shown on the {item:185056}. If you make a mistake, you can retry after about a minute. Finish the quest to receive the {item:184168}." },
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
            text = "Открой {zone:1961:Кортию} и атаки ковенантов в кампании «Цепи Господства». Собирай пять колец одним персонажем. Купи у {npc:27} и используй {item:184653}, чтобы открылись крюки. Для входа в Разлом используй {item:186969} в {zone:1543:Утробе} или открой разлом в {zone:1961:Кортии} с помощью {item:186731} и перейди в {zone:1543:Утробу}, оставаясь в этой фазе.\nВ Разломе войди в пещеру {point:24} и найди цель {npc:25}. Нажми на руку, чтобы надеть собранные кольца на её пальцы.",
            englishText = "Unlock {zone:1961} and Covenant Assaults in the Chains of Domination campaign. Collect all five rings on one character. Buy the {item:184653} from {npc:27} and use it to learn to grapple. To enter the Rift, use a {item:186969} in {zone:1543:the Maw} or open a Rift Portal in {zone:1961} with a {item:186731} and travel to {zone:1543:the Maw} without leaving the phase.\nIn the Rift, enter the cave {point:24} and interact with the {npc:25} to place the rings on its fingers." },
        { key = "Stone Ring · Necrolord Assault", title = "Каменное кольцо · атака {covenant:4:Некролордов}", englishTitle = "Stone Ring · {covenant:4:Necrolord} Assault",
            text = "Во время атаки {covenant:4:Некролордов} {npc:1} предлагает {quest:63772}. Выполни это задание. Затем {npc:2} может предложить {quest:63545}. Проверь, доступно ли оно. Если он предлагает {quest:63753}, дождись следующей атаки этого ковенанта. Сдай это задание перед тем, как открывать тайники на стенах. Прыгай наверх способностью перегруженного центуриона или цепляйся крюками.",
            englishText = "During a {covenant:4:Necrolord} Assault, pick up {quest:63772} from {npc:1} and complete it. Ask {npc:2} for {quest:63545}. If he offers {quest:63753}, wait for this covenant's next assault. Turn it in before looting the rampart caches. Use the Overcharged Centurion's jump or the grapple points to reach the walls." },
        { title = "Надеть каменное кольцо", englishTitle = "Place the Stone Ring", completionFlag = { id = 64197 },
            text = "1. Забери фрагмент из тайника на стене {point:3} или {point:4}.\n2. Найди {item:186573} в тайниках {point:5} {point:6} и выполни {quest:63594}. Награда — второй фрагмент. Если тайники уже открыты, дождись суточного сброса, пока атака ещё идёт, или попроси поделиться заданием.\n3. После сбора первого фрагмента появится {npc:26}. Поймай и убей его. Он бегает в центре Цитадели Вечных Мук, выкрикивает твоё имя и быстро исчезает.\n4. Подбери фрагмент на земле, например у ваз {point:7}. Если там пусто, проверь другие места {point:8} {point:9}. Он меняет местоположение.\nСоедини четыре фрагмента у кузни {point:10}, чтобы получить {item:186603}.",
            englishText = "1. Loot a fragment from a rampart cache {point:3} or {point:4}.\n2. Look for a {item:186573} in the caches {point:5} {point:6} and finish {quest:63594} for the second fragment. If you already opened the caches, wait for the daily reset while the assault is still active, or ask someone to share the quest.\n3. Once you have a fragment, catch and kill the {npc:26}. It runs through central Perdition Hold, shouts your name and disappears quickly.\n4. Pick up the ground fragment, for example by the vases {point:7}. Check other spawns {point:8} {point:9} if it is absent. It moves between locations.\nReforge the four fragments at the forge {point:10} for {item:186603}." },
        { title = "Надеть руническое кольцо", englishTitle = "Place the Runed Band", completionFlag = { id = 64198 },
            text = "В Разломе появляется {npc:11}. Убей его и забери {item:186605}.",
            englishText = "In the Rift, kill {npc:11} for {item:186605}." },
        { title = "Надеть перстень-печатку", englishTitle = "Place the Signet Ring", completionFlag = { id = 64201 },
            text = "В обычной {zone:1543:Утробе} поднимись по крюкам {point:12} {point:13} {point:14} на площадку, где находится {npc:15}. Для маршрута с крюками держи при себе {item:184870}. Другой путь — портал от {item:182329}, который собирается из начертаний трёх глашатаев. Для призыва этих глашатаев нужны четыре игрока. Убей глашатая и забери {item:186606}.",
            englishText = "In the normal {zone:1543:Maw}, follow the grapples {point:12} {point:13} {point:14} to {npc:15}. Bring a {item:184870} for the grapple route. You can also open a portal with {item:182329}, made from three heralds' etchings. Summoning those heralds takes four players. Kill the herald for {item:186606}." },
        { title = "Надеть серебряный перстень", englishTitle = "Place the Silver Ring", completionFlag = { id = 64200 },
            text = "Собери четыре ключа {item:186727} в Дезмотероне.\n1. Убивай элитных противников с именем {npc:16}. Если их нет, пройди главу «Последняя печать» кампании «Цепи Господства».\n2. Войди в здание {point:17} и осмотри связку ключей на стене {point:18}.\n3. Открывай {object:369145}, например {point:19}.\n4. Найди цель {npc:20}. Убей её, затем используй {item:186970}.\nОткрой клетку с печатью Господства и ларь внутри {point:21}. Забери {item:186607}.",
            englishText = "Collect four {item:186727} items in Desmotaeron.\n1. Kill the elite enemies named {npc:16}. If they are absent, complete The Last Sigil chapter of Chains of Domination.\n2. Enter the building {point:17} and check the key ring on the wall {point:18}.\n3. Open a {object:369145}, for example {point:19}.\n4. Kill {npc:20}, then use the {item:186970}.\nUnlock the Domination Sealed Cage and loot the chest inside {point:21} for {item:186607}." },
        { title = "Надеть золотое кольцо", englishTitle = "Place the Gold Band", completionFlag = { id = 64199 },
            text = "Используй крюк {point:22} и продолжай подниматься по тропе. На вершине {point:23} подбери {item:186608}.",
            englishText = "Use the grapple {point:22} and follow the trail up the mountain. At the summit {point:23}, pick up {item:186608}." },
        { title = "Получить Руку Нилганихмата", englishTitle = "Obtain the Hand of Nilganihmaht", completionFlag = { id = 64202 },
            text = "Когда все пять колец будут на пальцах, {npc:25} предложит задание {quest:64202}. Возьми и сдай его для получения {item:186713}.",
            englishText = "After placing all five rings, accept and turn in {quest:64202} at the {npc:25} for the {item:186713}." },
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
            text = "Убивай противников в доле, например могу в руинах у входа в залы Го-Лай {point:2}. Иногда выпадает {item:86547}. Собери десять и нажми на стопку в сумке, чтобы получить {item:86546}.",
            englishText = "Kill enemies in the Vale, such as the mogu in the ruins by the Guo-Lai Halls {point:2}. They can drop a {item:86547}. Once you have ten, use the stack to create a {item:86546}." },
        { title = "Сними защиту Алани", englishTitle = "Break Alani's shroud",
            text = "Ищи {npcID:64403} в воздухе над долом. {point:3} и {point:4} — места на её маршруте. Выбери змея с защитным облаком, подлети на расстояние применения и используй {item:86546}. Змей исчезнет, а {item:90655} попадут в сумку игрока, применившего хрусталь.",
            englishText = "Look above the Vale for {npcID:64403}. Sightings along her patrol include {point:3} and {point:4}. Target her while Nimbus Shroud is active, get in range and use the {item:86546}. She disappears and the {item:90655} go into the crystal user's bags." },
        { title = "Покупка поводьев", englishTitle = "Buy the reins",
            text = "Готовые {item:90655} можно передать другому игроку или купить на обычном аукционе. Они также изредка появляются на Чёрном рынке.",
            englishText = "Players can trade the {item:90655} or list them on the Auction House. They also occasionally appear on the Black Market Auction House." },
    },
}

-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua#L123162-L123169
-- https://warcraft.wiki.gg/wiki/Flayedwing_Transporter
-- https://www.wowhead.com/quest=63714/to-the-vault
do
    local function starterProgress(item, quest)
        local section = { progressQuest = quest }
        return function()
            return atlas.hasBagItem(item) or atlas.progressGuideSectionActive(section)
                or atlas.questProgressStepCompleted(quest, false)
        end
    end
    local core = { id = 64529, account = false, point = 3 }
    local crystal = { id = 64530, account = false, point = 4 }
    local transporter = point(1961, .608, .285, "Транспортный костекрыл", "Flayedwing Transporter", "Приют хранителя", "Keeper's Respite", 180548)
    local vault = { title = "Доберись до Хранилища тайн", englishTitle = "Reach the Vault of Secrets",
        text = "В Приюте хранителя в {zone:1961:Кортии} найди лагерь {covenant:4:Некролордов}. На южный остров тебя доставит {npc:1}. Если перелёт ещё не открыт, пройди кампанию «Цепи Господства» до задания {quest:63714} и лети с указанного в задании перекрёстка.",
        englishText = "Find the {covenant:4:Necrolord} camp in Keeper's Respite in {zone:1961}. Ride the {npc:1} to the southern island. If the flight is locked, follow the Chains of Domination campaign to {quest:63714} and fly from the crossroads marked for that quest." }
    local worldcracker = point(1961, .471, .355, "Дикий раскалыватель миров", "Wild Worldcracker", "Кортия", "Korthia", 180032)
    local reliwik = point(1961, .563, .662, "Реливик Непокорный", "Reliwik the Defiant", "Хранилище тайн", "Vault of Secrets", 180160)

    -- https://trueendgame.com/forsworn-aquilon/
    -- https://warcraft.wiki.gg/wiki/Wild_Worldcracker
    -- https://www.wowhead.com/quest=64529/intact-aquilon-core
    -- https://www.wowhead.com/npc=180339/deos
    atlas.mountGuides[1493] = { spell = 353877,
        points = {
            point(1961, .568, .326, "Попо", "Popo", "Кортия", "Korthia", 180028),
            worldcracker,
            point(1961, .620, .248, "Деос", "Deos", "Приют хранителя", "Keeper's Respite", 180339),
        },
        sections = {
            { title = "Сопроводи Попо", englishTitle = "Escort Popo",
                text = "Только {covenant:1} могут начать событие и получить {item:187282}. В {zone:1961:Кортии} найди у дороги {npc:1} и предложи помощь. Сопровождай группу на запад и отбивай нападения на каждой остановке. Если группа уже ушла, догоняй её по дороге.",
                englishText = "Only {covenant:1:Kyrians} can start the event and loot the {item:187282}. Find {npc:1} by the road in {zone:1961} and offer to help. Escort the group west and fight off attackers at each stop. If the group has already left, follow the road west to catch up." },
            { title = "Добудь сердечник", englishTitle = "Loot the core",
                liveProgress = true, countComplete = starterProgress(187282, core),
                text = "В конце пути из портала выйдет {npc:2}. Убей его и проверь добычу. Если {item:187282} не выпал, повтори попытку этим персонажем после ежедневного сброса.",
                englishText = "At the end of the escort, the {npc:2} emerges from a portal. Kill it and check the loot. If the {item:187282} doesn't drop, try again on this character after the daily reset." },
            { title = "Отнеси сердечник Деосу", englishTitle = "Take the core to Deos", completionFlag = core,
                text = "Используй {item:187282}, чтобы начать {quest:64529}. В Приюте хранителя задание принимает {npc:3}. В награду получишь {item:186483}. Если задание недоступно, проверь, завершена ли {quest:64556} в кампании Кортии.",
                englishText = "Use the {item:187282} to start {quest:64529}. Turn it in to {npc:3} in Keeper's Respite for the {item:186483}. If the quest is unavailable, check that you've completed {quest:64556} in the Korthia campaign." },
        },
    }

    -- https://trueendgame.com/mastercraft-gravewing/
    -- https://warcraft.wiki.gg/wiki/Gravewing_Crystal
    -- https://www.wowhead.com/quest=64530/gravewing-crystal
    -- https://www.wowhead.com/npc=180334/the-stonewright
    atlas.mountGuides[803] = { spell = 215545,
        points = {
            transporter,
            point(1961, .465, .796, "Капкап", "Drippy", "Хранилище тайн", "Vault of Secrets", 179974),
            point(1961, .457, .800, "Стигийский крушитель камня", "Stygian Stonecrusher", "Хранилище тайн", "Vault of Secrets", 179985),
            point(1961, .620, .248, "Камнетворица", "The Stonewright", "Приют хранителя", "Keeper's Respite", 180334),
        },
        sections = {
            vault,
            { title = "Защити ремонтников", englishTitle = "Defend the repairs",
                text = "Только {covenant:2} могут начать событие и получить {item:187283}. На юго-западе острова тебя ждёт {npc:2}. Предложи защиту и отбивай волны врагов, пока ремонтники чинят механизм {npcID:179969}. Если ремонт уже идёт, присоединяйся к защите.",
                englishText = "Only {covenant:2} can start the event and loot the {item:187283}. Talk to {npc:2} on the southwest side of the island and offer protection. Fight off waves of enemies while the crew repairs the {npcID:179969}. If repairs are underway, join the defense." },
            { title = "Добудь кристалл", englishTitle = "Loot the crystal",
                liveProgress = true, countComplete = starterProgress(187283, crystal),
                text = "Когда шкала ремонта заполнится, появится {npc:3}. Убей его и проверь добычу. Если {item:187283} не выпал, повтори попытку этим персонажем после ежедневного сброса.",
                englishText = "Once the repair bar fills, the {npc:3} appears. Kill it and check the loot. If the {item:187283} doesn't drop, try again on this character after the daily reset." },
            { title = "Отнеси кристалл Камнетворице", englishTitle = "Take the crystal to the Stonewright", completionFlag = crystal,
                text = "Используй {item:187283}, чтобы начать {quest:64530}. В Приюте хранителя задание принимает {npc:4}. В награду получишь {item:186479}. Если задание недоступно, проверь, завершена ли {quest:64556} в кампании Кортии.",
                englishText = "Use the {item:187283} to start {quest:64530}. Turn it in to {npc:4} in Keeper's Respite for the {item:186479}. If the quest is unavailable, check that you've completed {quest:64556} in the Korthia campaign." },
        },
    }

    -- https://trueendgame.com/garnet-razorwing/
    -- https://www.wowhead.com/object=369435/uncorrupted-razorwing-egg
    -- https://warcraft.wiki.gg/wiki/Reliwik_the_Defiant
    atlas.mountGuides[1509] = { spell = 354360,
        points = { transporter, reliwik },
        sections = {
            vault,
            { title = "Проверь гнездо", englishTitle = "Check the nest",
                text = "Иди на северо-восточный край острова {point:2}. Если гнезда нет, {npcID:180160} сегодня не появится. Проверь место после ежедневного сброса. Если в гнезде два яйца, дождись третьего — {object:369435}.",
                englishText = "Go to the northeastern edge of the island {point:2}. If the nest is missing, {npcID:180160} won't spawn today. Check again after the daily reset. If there are two eggs in the nest, wait for the third one, the {object:369435}." },
            { title = "Добудь гранатового острокрыла", englishTitle = "Obtain the Garnet Razorwing", completionMount = 1509,
                text = "Нажми на {object:369435}. К гнезду спустится {npc:2}. Победи его и проверь добычу. Шанс получить {item:186652} есть раз в день на персонажа.",
                englishText = "Click the {object:369435} to draw {npc:2} down to the nest. Defeat the rare and check the loot. Each character has one chance per day to loot the {item:186652}." },
        },
    }

    -- https://warcraft.wiki.gg/wiki/Konthrogz_the_Obliterator
    -- https://www.wowhead.com/npc=179472/konthrogz-the-obliterator#comments
    -- https://www.wowhead.com/ru/npc=179472#comments
    atlas.mountGuides[1514] = { spell = 356501,
        points = {
            point(1961, .526, .216, "Подчиненный защитник", "Dominated Protector", "Кортия", "Korthia", 177903),
            point(1961, .446, .296, "Малбог", "Malbog", "Кортия", "Korthia", 179684),
            worldcracker, reliwik,
        },
        sections = {
            { title = "Ищи портал после боя", englishTitle = "Look for a portal after a kill",
                text = "После гибели другого редкого противника в {zone:1961:Кортии} рядом с ним может открыться портал. Вот несколько подходящих целей.\nНа севере — {npc:1} и {npc:2}.\nВ центре — {npc:3}.\nНа южном острове — {npc:4}.",
                englishText = "When another rare dies in {zone:1961}, a portal may open nearby. Here are some targets to try.\nNorth — {npc:1} and {npc:2}.\nCenter — {npc:3}.\nSouthern island — {npc:4}." },
            { title = "Следи за сообщением в чате", englishTitle = "Watch for the zone announcement",
                text = "Когда в чате появится сообщение «Огромный пожиратель создает разрыв, ведущий в Кортию», спеши к месту события на карте. Нужный портал — {npcID:179464}. Сообщение о слуге Утробы относится к другому событию.",
                englishText = "When you see “A massive devourer tears an opening into Korthia” in chat, hurry to the event location shown on your map. Look for the {npcID:179464}. A message about a Mawsworn signals a different event." },
            { title = "Добудь буйного терзателя", englishTitle = "Obtain the Rampaging Mauler", completionMount = 1514,
                text = "Уничтожай врагов, выходящих из портала. Среди них — {npcID:180044} и {npcID:180045}. Последним выйдет {npcID:179472}. Победи его и проверь добычу. Шанс получить {item:187183} есть раз в день на персонажа.",
                englishText = "Defeat the waves coming through the portal, including the {npcID:180044} and {npcID:180045}. The last enemy is {npcID:179472}. Defeat it and check the loot. Each character has one chance per day to loot the {item:187183}." },
        },
    }
end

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
            text = "В {zone:1961:Кортии} охоться на пожирателей у {point:1} или {point:2}. Твои цели — например, {npcID:177295} и {npcID:177582}. С них может выпасть {item:187054}. За день один персонаж может добыть до двух яиц.",
            englishText = "Hunt devourers in {zone:1961} around {point:1} or {point:2}. The {npcID:177295} and the {npcID:177582} can both drop a {item:187054}. The same character can loot up to two eggs per day." },
        { title = "Верни десять яиц в гнездо", englishTitle = "Return ten eggs to the nest", completionFlag = { id = 64274 },
            text = "Отнеси яйца на западный край Кортии. На уступе находится {object:369246} {point:3}, над ним кружит {npcID:179871}. Нажимай на гнездо, чтобы вернуть по одному яйцу. Можно прилетать после каждой находки или принести несколько сразу. После десятого яйца матриарх спустится и подарит {item:186651}.",
            englishText = "Bring the eggs to western Korthia. The {object:369246} is on a ledge {point:3} below the circling {npcID:179871}. Click the nest to return one egg at a time. You can make several trips or bring a stack. After the tenth egg, the matriarch descends and gives you the {item:186651}." },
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
                text = "В {zone:1961:Кортии} осматривай стволы поваленных деревьев, ветви и костяные выступы. Там растёт {object:369329}. Нажми на него — внутри иногда попадается {item:187153}. За день персонаж может обыскать пять таких сокровищ. У каждого есть несколько возможных мест появления.",
                englishText = "In {zone:1961}, look along fallen trunks, branches and bony outcrops for an {object:369329}. Click it for a chance at a {item:187153}. Your character can loot five of these treasures per day. Each has several possible spawn locations." },
            { title = "Маршрут с востока на запад", englishTitle = "Search from east to west",
                text = "Начни на востоке и проверяй места по группам. В каждой строке — возможные места одного сокровища. После удачного сбора переходи к следующей строке." .. routeText,
                englishText = "Start in the east and check the groups in turn. Each line lists possible locations for one treasure. After looting it, move to the next line." .. routeText },
            { title = "Покорми Темную Лапу десять раз", englishTitle = "Feed Darkmaul ten times", completionFlag = { id = 64376 },
                text = "Спящий зверь лежит у дороги на северо-западе Кортии {point:1}. Выбери {npcID:180063} и используй {item:187153}. Зверь проснётся и позволит на нём прокатиться. Когда поездка закончится, можно предложить следующий гриб. Кормления одного персонажа накапливаются между визитами. После десятого он получит {item:186646}.",
                englishText = "Find the sleeping shardhide by the road in northwestern Korthia {point:1}. Target {npcID:180063} and use a {item:187153}. Darkmaul wakes up and takes you for a ride. Once the ride ends, you can offer the next mushroom. Feedings on the same character carry over between visits. The tenth awards {item:186646}." },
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
        englishText = "Fly to Halaa, the plateau in central {zone:107} in Outland {point:3}. If the town is neutral, stand by the central flag until you capture it. If the other faction holds it, kill the 15 guards first. Your faction needs to outnumber the enemy at the flag. Your vendors appear when you take control." }
    local tokens = { title = "Собери знаки Халаа", englishTitle = "Collect Halaa tokens",
        text = "За победы над игроками противоположной фракции в районе Халаа дают {item:26045}. Чтобы получить {item:26044}, собери с существ Награнда 10 × {item:26043} и сдай их исследователю своей фракции в Халаа. Обмен можно повторять.",
        englishText = "Earn {item:26045} from enemy player kills around Halaa. For a {item:26044}, loot 10 × {item:26043} from creatures in Outland's Nagrand and hand them to your faction's researcher in Halaa. The hand-in is repeatable." }
    local mission = { title = "Знаки с задания гарнизона", englishTitle = "Get tokens from a garrison mission",
        text = "Проверь стол заданий соратников в гарнизоне Дренора. За успешное выполнение редкого задания в Лок-рате дают 100 × {item:26045} и 40 × {item:26044}. Этого хватит на любого одного талбука. Для обоих нужны 170 × {item:26045} и 35 × {item:26044}.",
        englishText = "Check your Draenor garrison's follower mission table for the rare mission Mysteries of Lok-rath. A successful mission awards 100 × {item:26045} and 40 × {item:26044}, enough for either talbuk. Together they cost 170 × {item:26045} and 35 × {item:26044}." }
    local function talbuk(id, spell, battle, research)
        local reward = atlas.mountRewardItems[id][1]
        local price = "%d × {item:26045} + %d × {item:26044}"
        local buy = { title = "Купи поводья в Халаа", englishTitle = "Buy the reins in Halaa", completionMount = id,
            text = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}\n\n"
                .. ("Купи {item:%d} у торговца своей фракции за "):format(reward.item)
                .. price:format(battle, research) .. ".",
            englishText = "{side:Alliance} {npc:1} {point:1}\n{side:Horde} {npc:2} {point:2}\n\n"
                .. ("Buy the {item:%d} from your faction's vendor for "):format(reward.item)
                .. price:format(battle, research) .. "." }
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
            text = "В гарнизоне Дренора у стола архитектора построй торговую лавку на среднем участке. Изучи чертёж {item:111986} у торговца чертежами гарнизона, улучши здание и заверши строительство у таблички на участке. Внутри появится интендант твоей фракции.",
            englishText = "At the architect's table in your Draenor garrison, build a Trading Post on a medium plot. Learn the {item:111986} blueprint from the garrison blueprint vendor, upgrade the building and finalize construction at its plot marker. Your faction's quartermaster appears inside." }
        local grind = { title = "Добейся превознесения", englishTitle = "Reach Exalted",
            completionStanding = { factionID = factionID, rank = 8 },
            text = repText .. " {point:1}\n\nДля покупки также понадобятся апекситовые кристаллы. Их дают, например, за ежедневные задания на штурм со стола в ратуше гарнизона.",
            englishText = englishRepText .. " {point:1}\n\nYou will also need Apexis Crystals for the purchase. One source is the daily assault from the war planning table in your garrison's town hall." }
        local buy = { title = "Купи маунта в своей лавке", englishTitle = "Buy the mount at your Trading Post",
            text = ("{side:%s} Войди в свою торговую лавку. Там тебя ждёт {npcID:%d}. В карточке покупки метка продавца учитывает участок, на котором ты построил лавку. Базовая цена {item:%d} — {gold:5000} и 5 000 × {currency:823}. Проверь цену в окне торговца с учётом своих скидок. После изучения появится и вариант для другой фракции."):format(vendor.faction, vendor.npc, reward.item),
            englishText = ("{side:%s} Visit {npcID:%d} inside your Trading Post. The vendor marker on the purchase source follows your own building plot. The base price of the {item:%d} is {gold:5000} and 5,000 × {currency:823}. Check the merchant window for your discounted gold price. Learning it also unlocks the other faction's counterpart."):format(vendor.faction, vendor.npc, reward.item) }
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
    local function snapdragon(id, basePoint, factionID, personalQuests, introID, startText, englishStart, ally, englishAlly)
        local source = atlas.questMountRewards[id]
        local quest = source.quests[1]
        local train = { title = "Подними ранг спутника до 20", englishTitle = "Raise your ally to rank 20",
            completionFriendship = { factionID = factionID, threshold = 5700 },
            text = "Каждый день выбирай того же спутника. На карте Назжатара появятся три его ежедневных задания, каждое даёт 100 опыта спутника. Выполняй их с выбранным спутником. Если добудешь {item:170176}, передай его спутнику, чтобы получить ещё 50 опыта.",
            englishText = "Choose the same ally each day. Three ally dailies appear on your Nazjatar map. Complete them with that ally for 100 ally experience each. If you find a {item:170176}, give it to the ally for another 50 experience." }
        local start = { title = "Выбери боевого спутника", englishTitle = "Choose your combat ally",
            autoKey = "companion:" .. factionID, completionAll = { introID, personalQuests },
            text = startText .. (" {point:1}. Во время {quest:%d} выбери спутника и выполни три его задания."):format(introID),
            englishText = englishStart .. (" {point:1}. During {quest:%d}, choose your ally and complete three ally quests."):format(introID) }
        local gift = { title = "Прими подарок спутника", englishTitle = "Accept your ally's gift",
            completionFlag = { id = quest.id },
            text = ("Когда у спутника будет 20-й ранг, поговори с ним в Назжатаре. Если спутник ещё не с тобой, выбери его в лагере {point:1}. %s предложит {quest:%d}. Сдай задание спутнику и получи {item:%d}. В коллекции другой фракции откроется её вариант варана."):format(ally, quest.id, quest.item),
            englishText = ("With your ally at rank 20, speak to them in Nazjatar. If they are not with you, select them at your camp {point:1}. %s offers {quest:%d}. Turn it in to your companion for the {item:%d}. This also unlocks the other faction's snapdragon."):format(englishAlly, quest.id, quest.item) }
        atlas.mountGuides[id] = { spell = source.spell, points = { basePoint }, sections = { start, train, gift } }
    end
    snapdragon(1255, point(1355, .394, .535, "Костёр Глубинного Пламени", "Deepflame Campfire", "Меззамер", "Mezzamere"),
        2375, { 56777, 56778, 56779, 56780, 56217 }, 57006,
        "{side:Alliance} Начни кампанию Назжатара в Боралусе и следуй по сюжету до открытия спутников в Меззамере. Выбирай {npcID:149804} у костра Глубинного Пламени",
        "{side:Alliance} Start the Nazjatar campaign in Boralus and follow the story until combat allies unlock in Mezzamere. Choose {npcID:149804} at the Deepflame Campfire",
        "Мастер охоты Акана", "Hunter Akana")
    snapdragon(1256, point(1355, .498, .646, "Призывная раковина", "Calling Conch", "Новый Дом", "Newhome"),
        2389, { 56813, 56814, 56815, 56816, 56817, 56214 }, 57005,
        "{side:Horde} Начни кампанию Назжатара в Дазар'алоре и следуй по сюжету до открытия спутников в Новом Доме. Выбирай {npcID:150209} с помощью раковины",
        "{side:Horde} Start the Nazjatar campaign in Dazar'alor and follow the story until combat allies unlock in Newhome. Choose {npcID:150209} at the Calling Conch",
        "Нери Остроерш", "Neri Sharpfin")
end

-- https://www.method.gg/guides/mounts/ochre-dreamtalon-mount-guide
-- https://www.wowhead.com/item=210774/reins-of-the-ochre-dreamtalon
-- https://www.wowhead.com/quest=77711/and-a-pinch-of-magic
atlas.mountGuides[1834] = {
    spell = 427041,
    points = {
        point(2200, .4868, .6790, "Дымящийся росток", "Smoldering Sprout", "Изумрудный Сон", "Emerald Dream", 209253),
        point(2200, .4959, .6281, "Профессор Эш", "Professor Ash", "Центральный лагерь", "Central Encampment", 208337),
        point(2200, .5111, .6570, "Набрать воды", "Fill the bucket", "Изумрудный Сон", "Emerald Dream"),
        point(2200, .510, .310, "Рыбьи кости", "Fish Bones", "Око Изеры", "Eye of Ysera", nil, nil, true),
        point(2200, .4987, .6165, "Салиенна", "Saelienne", "Центральный лагерь", "Central Encampment", 207627),
        point(2200, .4115, .7597, "Черепашьи яйца", "Turtle eggs", "Изумрудный Сон", "Emerald Dream", nil, nil, true),
        point(2200, .5646, .5518, "Плеточники", "Lashers", "Изумрудный Сон", "Emerald Dream", nil, nil, true),
        point(2200, .630, .520, "Осквернённые огнём растения", "Flame-corrupted plants", "Изумрудный Сон", "Emerald Dream", nil, nil, true),
        point(2200, .487, .680, "Профессор Эш", "Professor Ash", "Изумрудный Сон", "Emerald Dream", 209571),
    },
    sections = {
        { title = "Воды!..", englishTitle = "Some Water...",
            progressQuest = { id = 77677, point = 1 },
            text = "В Изумрудном Сне спешься и найди {npcID:209253} {point:1}. Потуши его и при повторном взаимодействии очисти от сажи. Теперь {npcID:209292} предложит {quest:77677}. Обратись к травнику {npcID:208337} {point:2} и забери рядом {object:405156}. Примени {item:208779} у корней Амирдрассила {point:3}. Возьми {item:208780} и вернись к растению {npcID:209292} {point:1}. Полей его через диалог и сдай задание. На рост уйдёт 5 дней.",
            englishText = "Dismount by the {npcID:209253} in the Emerald Dream {point:1}. Put out the flames, then interact again to brush off the soot. Accept {quest:77677} from the {npcID:209292}. Speak to {npcID:208337} {point:2} and pick up the {object:405156} nearby. Use the {item:208779} by Amirdrassil's roots {point:3}. Return to the {npcID:209292} {point:1}, use the dialogue option to water it with the {item:208780}, and turn in the quest. Allow 5 days for it to grow." },
        { title = "Порция минералов", englishTitle = "A Dash of Minerals...",
            progressQuest = { id = 78398, point = 2 },
            text = "Через 5 дней {npcID:208337} в лагере {point:2} предложит {quest:78398}. Нырни в озеро у Ока Изеры {point:4} и добудь 5 × {item:210457} при охоте на скатов {npcID:209580}. Найди {npcID:209458} {point:1}, сдай задание профессору рядом с ним и подожди ещё 5 дней.",
            englishText = "After 5 days, accept {quest:78398} from {npcID:208337} at the camp {point:2}. Dive into the lake near the Eye of Ysera {point:4} and collect 5 × {item:210457} from {npcID:209580}. Turn in the quest to Ash beside the {npcID:209458} {point:1} and wait another 5 days." },
        { title = "Правильное питание", englishTitle = "The Right Food...",
            progressQuest = { id = 77697, point = 1 },
            text = "{npcID:209458} {point:1} предложит {quest:77697}. Затем обратись к травнику {npcID:208337} рядом.\n{npcID:207627} {point:5} продаёт {item:4537}. Купи 5 штук, подбери 3 × {item:209416} из яиц на земле {point:6} и добудь 5 × {item:208644} с плеточников {point:7}.\nИспользуй {item:208644}, чтобы смешать ингредиенты. Через 72 часа в сумке будет {item:208647}. Вернись к саженцу {point:1}, внеси удобрение через диалог и расскажи ему шутку или стих. Сдай задание и подожди 5 дней.",
            englishText = "Accept {quest:77697} from the {npcID:209458} {point:1} and speak with {npcID:208337} nearby.\nBuy 5 × {item:4537} from {npcID:207627} {point:5}, gather 3 × {item:209416} from the eggs on the ground {point:6}, and loot 5 × {item:208644} from the lashers {point:7}.\nUse the {item:208644} to combine the ingredients. After 72 hours you will have {item:208647} in your bags. Return to the sapling {point:1}, use the dialogue to spread the fertilizer and tell it a joke or a poem. Turn in the quest and wait 5 days." },
        { title = "Щепотка магии", englishTitle = "And a Pinch of Magic",
            progressQuest = { id = 77711, point = 2 },
            text = "{npcID:208337} выдаёт {quest:77711}. Поставь {item:208705} рядом с осквернёнными огнём растениями {point:8}. Снижай их здоровье в круге тотема, пока шкала задания не заполнится. Вернись туда, где растёт {npcID:209547} {point:1}, и сдай задание профессору. Последний рост займёт ещё 5 дней.",
            englishText = "Accept {quest:77711} from {npcID:208337}. Place the {item:208705} beside the flame-corrupted plants in the Singing Fen {point:8}. Weaken the plants inside the totem's circle until the quest bar fills. Turn the quest in to Ash beside the {npcID:209547} {point:1}. The last growth cycle takes 5 more days." },
        { title = "Даже слабая надежда не напрасна", englishTitle = "A Little Hope is Never Without Worth",
            progressQuest = { id = 77762, point = 2 },
            text = "После последнего роста {npcID:208337} в лагере {point:2} выдаст {quest:77762}. У цветущего растения {point:9} тот же {npcID:209571} вручит {item:210774}. Все периоды ожидания займут в сумме около 23 дней.",
            englishText = "After the last growth cycle, accept {quest:77762} from {npcID:208337} at the camp {point:2}. Speak to {npcID:209571} by the blooming plant {point:9} to receive the {item:210774}. The combined waiting time is about 23 days." },
    },
}

-- https://www.wowhead.com/guide/the-war-within/siren-isle-rewards-guide
-- https://www.method.gg/guides/mounts/prismatic-snapdragon-mount-guide
-- https://www.method.gg/guides/how-the-storm-works-on-siren-isle
atlas.mountGuides[2469] = {
    spell = 474086,
    points = {
        point(2369, .7095, .4866, "Недокормленный морской варанчик", "Starving Snapdragon Runt", "Остров Сирен", "Siren Isle", 235216),
        point(2369, .7123, .4745, "Зексель Пальцещелк", "Zexel Fingersnap", "Остров Сирен", "Siren Isle", 233694),
        point(2369, .6920, .4922, "Сюзи Крутоболтикс", "Suzie Boltwrench", "Остров Сирен", "Siren Isle", 227815),
        point(2339, .418, .262, "Заря", "Dawn", "Дорногал", "Dornogal", 232132),
        point(2369, .6920, .4585, "Блинки Грязещупс", "Blinky Greasefingers", "Остров Сирен", "Siren Isle", 228099),
        point(2369, .4449, .2270, "Вход в Забытое хранилище", "Forgotten Vault entrance", "Остров Сирен", "Siren Isle"),
        point(2369, .7095, .4866, "Подрастающий морской варанчик", "Growing Snapdragon Runt", "Остров Сирен", "Siren Isle", 235237),
        point(2369, .7095, .4866, "Взрослеющий радужный морской варан", "Maturing Prismatic Snapdragon", "Остров Сирен", "Siren Isle", 235243),
        point(2369, .7095, .4866, "Взрослый радужный морской варан", "Mature Prismatic Snapdragon", "Остров Сирен", "Siren Isle", 235250),
    },
    sections = {
        { title = "Спасение диких животных", englishTitle = "A Lifeline",
            progressQuest = { id = 86482, point = 1 },
            text = "Если остров закрыт, начни с {quest:84719}. Задание выдаёт {npcID:232132} в Дорногале {point:4}. Пройди вступление до {quest:84726}.\nНа приручение уйдёт 10 дней с заданиями. В первый день {npcID:235216} {point:1} предложит {quest:86482}. На скале рядом {npcID:233694} {point:2} даст через диалог {item:234426}. Накорми варанчика.",
            englishText = "If you have yet to unlock Siren Isle, start {quest:84719} from {npcID:232132} in Dornogal {point:4}. Follow the introduction through {quest:84726}.\nTaming takes 10 days of quests. On day 1, find the {npcID:235216} {point:1} and accept {quest:86482}. Speak to {npcID:233694} on the nearby ledge {point:2} for {item:234426} and feed the runt." },
        { title = "Как приручить варана", englishTitle = "Snap To It",
            progressQuest = { id = 86483, point = 7 },
            text = "Дни 2 и 3. Сдай {quest:86486} по разу после каждого суточного сброса. Для каждой сдачи добудь 8 × {item:235368} с существ на острове. Пропущенные дни сохраняют прогресс цепочки.\nВ день 4 {npcID:235237} {point:7} даст {quest:86483}. Собери 5 × {item:234443} с противников текущего вторжения. Пираты, врайкулы и наги сменяют друг друга в обычной фазе острова.",
            englishText = "On days 2 and 3, complete {quest:86486} once per daily reset. Each turn-in needs 8 × {item:235368} from creatures on the isle. Missing a day does not reset your chain.\nOn day 4, the {npcID:235237} {point:7} offers {quest:86483}. Collect 5 × {item:234443} from the current invading forces in the normal phase. Pirates, vrykul, and naga take turns invading the isle." },
        { title = "Бурный нрав", englishTitle = "Temper Like A Tempest",
            progressQuest = { id = 86484, point = 8 },
            text = "В дни 5 и 6 снова сдавай {quest:86486} по разу, добывая каждый раз 8 × {item:235368}. В день 7 {npcID:235243} {point:8} предложит {quest:86484}. Заверши текущее еженедельное локальное задание острова и поговори с гоблинкой {npcID:227815} {point:3}, чтобы войти в фазу {spell:458069}. Добудь 5 × {item:234592} с существ в шторме. Через Сюзи вернись в обычную фазу и накорми варана.",
            englishText = "On days 5 and 6, complete {quest:86486} once each day with 8 × {item:235368} per turn-in. On day 7, accept {quest:86484} from the {npcID:235243} {point:8}. Complete the isle's current weekly world quest and speak to {npcID:227815} {point:3} to enter {spell:458069}. Collect 5 × {item:234592} from creatures in the storm. Ask Suzie to return you to the normal phase and feed the snapdragon." },
        { title = "Верный друг", englishTitle = "A Loyal Friend",
            progressQuest = { id = 86485, point = 9 },
            text = "В дни 8 и 9 сдай {quest:86486} ещё два раза, по 8 × {item:235368} за день. В день 10 возьми {quest:86485} у варана {npcID:235250} {point:9} и поговори с ним. Получишь {item:233489} и {item:233493}.",
            englishText = "On days 8 and 9, turn in {quest:86486} twice more with 8 × {item:235368} per turn-in. On day 10, accept {quest:86485} and speak to the {npcID:235250} {point:9}. You will receive the {item:233489} and a {item:233493}." },
        { title = "Цвета за разговоры и сундуки", englishTitle = "Colors from conversations and caches",
            text = "Бирюзовый окрас доступен сразу. После изучения маунта используй угощение нужной расцветки. Когда добудешь угощение впервые, {npcID:233694} {point:2} сможет продать тебе его снова за 5 × {currency:3090}.\n{item:233497}. После {quest:84547} поговори с {npcID:228099} {point:5} и попроси угощение.\n{item:233495}. Если у тебя открыто звание хламоуправителя или облик {item:168970}, скажи {npcID:229928} в лагере, что ты хламоуправитель.\n{item:233501}. Ищи {object:500690} в воде вокруг острова после {quest:85653}, который открывает {spell:470197}.",
            englishText = "Teal is the default color. Once you learn the mount, use a treat for the color you want. After you obtain each treat once, {npcID:233694} {point:2} can sell it to you again for 5 × {currency:3090}.\n{item:233497}. After {quest:84547}, ask {npcID:228099} {point:5} for a treat through his dialogue.\n{item:233495}. If you have unlocked the Trashmaster title or the {item:168970} appearance, tell {npcID:229928} in camp that you are the Trashmaster.\n{item:233501}. Look for a {object:500690} in the waters around the isle after {quest:85653}, which unlocks {spell:470197}." },
        { title = "Цвета за вторжения и шторм", englishTitle = "Colors from invasions and the storm",
            text = "{item:233500} выпадает с пиратов во время их вторжения.\n{item:233499} выпадает с наг во время их вторжения.\n{item:233494} выпадает с врайкулов в обычной фазе, в том числе у входа в Забытое хранилище {point:6}.\n{item:233498} выпадает с существ в фазе {spell:458069}.",
            englishText = "{item:233500} drops from pirates during their invasion.\n{item:233499} drops from naga during their invasion.\n{item:233494} drops from vrykul in the normal phase, including those outside the Forgotten Vault {point:6}.\n{item:233498} drops from creatures in {spell:458069}." },
    },
}

-- https://www.wowhead.com/guide/how-to-skip-intro-campaigns-and-unlock-world-quests-for-alts-in-every-expansion-34723
-- https://www.wowhead.com/item=168827/scrapforged-mechaspider
-- https://trueendgame.com/scrapforged-mechaspider/
-- https://www.wow-pro.com/mechagon-neutral/
atlas.mountGuides[1253] = {
    spell = 299159,
    points = {
        point(1462, .715, .388, "Утилизатор Хлобыстикс", "Recycler Kerchunk", "Ржавоболт", "Rustbolt", 150573),
        point(1161, .674, .156, "Мехмастер Замыкалец", "Tinkmaster Overspark", "Боралус", "Boralus", 150208),
        point(1165, .531, .433, "Газлоу", "Gazlowe", "Дазар'алор", "Dazar'alor", 152504),
        point(1462, .6334, .4292, "Корк Разохран", "Cork Stuttguard", "Мехагон · двор Бондо", "Mechagon · Bondo's Yard", 152321),
        point(1462, .801, .558, "Крабы у берега", "Crabs by the shore", "Мехагон", "Mechagon", nil, nil, true),
        point(1462, .8668, .2832, "Электропрядильщик Ом", "Sparkweaver Ohm", "Мехагон", "Mechagon", 152315, nil, true),
        point(1462, .6099, .4316, "Грабители из банды Сталеруких", "Steelarm Pillagers", "Мехагон", "Mechagon", nil, nil, true),
        point(1462, .600, .267, "Логово троггов", "Scrapbone Den", "Мехагон", "Mechagon", nil, nil, true),
        point(1462, .5583, .6263, "Утилизатор «DX-82»", "Recyclerizer DX-82", "Мехагон", "Mechagon"),
        point(1462, .714, .324, "Паскаль-К0Р0Л6", "Pascal-K1N6", "Ржавоболт", "Rustbolt", 150359),
        point(1462, .612, .373, "Зарядная станция", "Charging Station", "Мехагон", "Mechagon"),
    },
    sections = {
        { title = "Открой Мехагон", englishTitle = "Unlock Mechagon", completionFlag = { id = 55736 },
            text = "Если Мехагон ещё закрыт, начни с «Легенды о Мехагоне» у распорядителя полётов в столице своей фракции. Если задания нет, сначала открой локальные задания Кул-Тираса или Зандалара. Затем пройди вступление в Назжатар, если «Легенда о Мехагоне» ещё не появилась.\n{side:Alliance} {npc:2} в Боралусе {point:2} выдаёт {quest:54088}.\n{side:Horde} {npc:3} в Дазар'алоре {point:3} выдаёт {quest:55646}.\nНа Мехагоне пройди вступление до {quest:55736}. Затем {npc:1} в Ржавоболте {point:1} предложит цепочку сборки. Если следующий этап ещё не появился, вернись после суточного сброса.",
            englishText = "If Mechagon is still locked, start The Legend of Mechagon near your faction capital's flight master. If the quest is missing, unlock world quests in Kul Tiras or Zandalar first. If The Legend of Mechagon is still missing, complete the Nazjatar introduction.\n{side:Alliance} {npc:2} in Boralus {point:2} offers {quest:54088}.\n{side:Horde} {npc:3} in Dazar'alor {point:3} offers {quest:55646}.\nOn Mechagon, follow the introduction through {quest:55736}. Then {npc:1} in Rustbolt {point:1} offers the repair chain. If the next quest is unavailable, come back after the daily reset." },
        { title = "Проект «Список покупок»", englishTitle = "Shop Project",
            progressQuest = { id = 55608, point = 1 },
            text = "Возьми {quest:55608} у {npc:1} {point:1}. Купи {item:168115} у {npc:4} {point:4} за {gold:50}. Добудь {item:168114} у противника {npcID:152319} на восточном берегу {point:5}. {npcID:152315} {point:6} оставит {item:168113}. Принеси три детали в Ржавоболт.",
            englishText = "Accept {quest:55608} from {npc:1} {point:1}. Buy a {item:168115} from {npc:4} {point:4} for {gold:50}. Loot a {item:168114} from the {npcID:152319} on the eastern shore {point:5}, and a {item:168113} from {npcID:152315} {point:6}. Bring the three parts back to Rustbolt." },
        { title = "Бот для работ", englishTitle = "Right Bot for the Job",
            progressQuest = { id = 54086, point = 1 },
            text = "Для {quest:54086} получи у {npc:1} {spell:290600}. Дополнительной кнопкой оживи три сломанных бота на свалке к югу от Ржавоболта или у двора Бондо {point:4}. Пока они следуют за тобой, приведи их в круг у мастерской {point:1}.",
            englishText = "For {quest:54086}, get the {spell:290600} from {npc:1}. Use the extra action button to revive three broken bots in the Heaps south of Rustbolt or near Bondo's Yard {point:4}. Lead them into the circle by the workshop {point:1} while they are still following you." },
        { title = "Оглушительный грохот", englishTitle = "Ready to Rumble",
            progressQuest = { id = 54929, point = 1 },
            text = "Для {quest:54929} выйди на арену во дворе {point:4} и поговори с главарём {npcID:153782}. Оставайся в круге арены, победи 15 бойцов и главного противника {npcID:150940}. Возьми {item:167176}, открой ящик в круге и забери {item:167175}.",
            englishText = "For {quest:54929}, speak with {npcID:153782} at Bondo's Yard {point:4}. Stay inside the arena circle, defeat 15 fighters and {npcID:150940}, then use the {item:167176} to open the box in the ring for the {item:167175}." },
        { title = "Не грабь кого попало", englishTitle = "Knock 'Em Out The Box",
            progressQuest = { id = 55373, point = 1 },
            text = "В {quest:55373} нужно убить 10 противников {npcID:150997} {point:7} и собрать 10 × {item:167745}. Если деталей не хватает, сбивай летающие ящики с украденными деталями и подбирай груз.",
            englishText = "For {quest:55373}, defeat 10 {npcID:150997} enemies {point:7} and collect 10 × {item:167745}. If you need more gears, shoot down the flying cargo carriers and loot the crates they drop." },
        { title = "Ноги в руки – и вперед", englishTitle = "A Little Leg Work",
            progressQuest = { id = 55697, point = 1 },
            text = "С {quest:55697} отправляйся в логово троггов {point:8}. Подбери 4 × {item:168281} у костей и обломков. Ещё понадобятся 12 × {item:168299}. Ищи их вокруг и в добыче с троггов.",
            englishText = "For {quest:55697}, head to Scrapbone Den {point:8}. Pick up 4 × {item:168281} beside the bones and wreckage. Gather 12 × {item:168299} from the ground and from troggs." },
        { title = "Болты и гайки", englishTitle = "The Nuts and Bolts of It",
            progressQuest = { id = 54922, point = 1 },
            text = "Сдай 1 000 × {item:166846} для {quest:54922}. Собирай их с противников у переработчиков {point:9}. Там же можно начать собирать детали для следующего этапа. Для финала понадобится ещё 2 000 × {item:166846}.",
            englishText = "Turn in 1,000 × {item:166846} for {quest:54922}. Farm enemies by the Recyclerizers {point:9}, where you can also gather the components for the next quest. Save another 2,000 × {item:166846} for the finale." },
        { title = "Заводская реставрация", englishTitle = "Factory Refurbished",
            progressQuest = { id = 56168, point = 1 },
            text = "Для {quest:56168} собери у переработчиков 30 × {item:168217}, 5 × {item:168215} и 10 × {item:168216}. Объедини детали в {item:168258} и сдай {quest:56117} у {object:326027} {point:9}. Открой {item:168264}, чтобы забрать {item:169153}.",
            englishText = "For {quest:56168}, collect 30 × {item:168217}, 5 × {item:168215}, and 10 × {item:168216} around the Recyclerizers. Combine the components into a {item:168258} and turn in {quest:56117} at a {object:326027} {point:9}. Open the {item:168264} for the {item:169153}." },
        { title = "Смазка колес", englishTitle = "Grease The Wheels",
            progressQuest = { id = 54083, point = 1 },
            text = "Рядом с {npc:1} {point:1} появится {npcID:149815} с заданием {quest:54083}. Поставь {item:167076} у нефтяных слизней рядом со стоком на восточном побережье. Подводи слизней к ловушке и убивай их внутри круга, пока не соберёшь 12 порций смазки.",
            englishText = "{npcID:149815} appears near {npc:1} {point:1} with {quest:54083}. Place your {item:167076} near the oil slimes at the Outflow on the eastern coast. Pull slimes into the trap's circle and kill them there until you have collected 12 portions of grease." },
        { title = "Экологически чистый двигатель", englishTitle = "Emission Free",
            progressQuest = { id = 56175, point = 1 },
            text = "Для {quest:56175} принеси 20 × {item:166971}. Ищи {object:325665} по всему Мехагону и убивай редких противников. Заряженные {item:166970} пригодятся на финальном этапе.",
            englishText = "For {quest:56175}, bring 20 × {item:166971}. Look for {object:325665} across Mechagon and kill rare enemies. Save any charged {item:166970} for the final quest." },
        { title = "Тест-драйв", englishTitle = "Test Drive",
            progressQuest = { id = 55696, point = 1 },
            text = "В {quest:55696} садись на механопаука у мастерской {point:1}. Нажимай первую кнопку до максимальной скорости и используй вторую для торможения. Проедь через контрольные точки по карте и верни машину в Ржавоболт.",
            englishText = "For {quest:55696}, board the mechaspider by the workshop {point:1}. Use the first button to reach maximum speed and the second to brake. Follow the marked checkpoints and return the vehicle to Rustbolt." },
        { title = "Врежь этому боту", englishTitle = "Knock His Bot Off",
            progressQuest = { id = 55753, point = 1 },
            text = "В {quest:55753} вызови бойцов на арене во дворе {point:4}. Тебя ждёт {npcID:153782}. Победи механизмы в круге арены и снова поговори с Бондо, чтобы получить {item:168305}.",
            englishText = "For {quest:55753}, speak to {npcID:153782} in the yard {point:4}. Defeat the machines in the arena circle, then speak to Bondo again for the {item:168305}." },
        { title = "Прямо с конвейера", englishTitle = "Drive It Away Today",
            progressQuest = { id = 55622, point = 1 },
            text = "В {quest:55622} собери у {npc:10} {point:10} {item:167064}. Нужно 8 × {item:169610} из 2 000 × {item:166846}, 5 × {item:166970} и 8 × {item:168327}. Цепи можно добывать с редких противников и из {object:325665}. Если нужны заряженные аккумуляторы, дождись зарядной станции {point:11}. Внеси ресурсы в строительство или выполни {quest:56335}, чтобы получить {spell:300794}. Используй станцию с предметом {item:166971}. Сдай готовый сердечник {npc:1} {point:1} и получи {item:168827}.",
            englishText = "For {quest:55622}, craft the {item:167064} with {npc:10} {point:10}. It costs 8 × {item:169610} made from 2,000 × {item:166846}, 5 × {item:166970}, and 8 × {item:168327}. Loot ignitercoils from rares and {object:325665}. For charged cells, wait for the charging station {point:11}. Contribute to its construction or complete {quest:56335} for {spell:300794}. Then bring a {item:166971} to the station to charge it. Turn in the powercore to {npc:1} {point:1} to receive the {item:168827}." },
    },
}

-- https://www.wowhead.com/guide/obtaining-legendary-items-59
-- https://www.wowhead.com/item=51315/sealed-chest
-- https://www.wowhead.com/quest=24915/mograines-reunion
atlas.mountGuides[366] = {
    spell = 73313,
    points = {
        point(186, .426, .224, "Верховный лорд Дарион Могрейн", "Highlord Darion Mograine",
            "Цитадель Ледяной Короны", "Icecrown Citadel", 37120, 30869),
        point(115, .74, .23, "Пещера Отмщения Света", "Light's Vengeance cave",
            "Драконий Погост", "Dragonblight", nil, nil, true),
    },
    sections = {
        { title = "Выбери способ", englishTitle = "Choose a route",
            text = "{item:52200} можно купить на аукционе или получить от другого игрока. Для самостоятельного получения начни цепочку {item:49623} воином, паладином или рыцарем смерти. Заработай дружелюбие с Пепельным союзом и выбери рейд на 25 игроков.",
            englishText = "Buy the {item:52200} at the Auction House or trade with another player. To earn them yourself, start the {item:49623} chain on a warrior, paladin, or death knight. Reach Friendly with the Ashen Verdict and choose 25-player raid size." },
        { title = "Выкуй Грань Тьмы", englishTitle = "Forge Shadow's Edge", account = false,
            completionFlag = { id = 24743, point = 1 },
            text = "Возьми {quest:24545} у {npc:1} {point:1}. Забери {item:49869} в пещере Драконьего Погоста {point:2}. Принеси 25 × {item:49908}, {item:50226} и {item:50231} из Цитадели. Следующее задание {quest:24743} даёт {item:49888}.",
            englishText = "Accept {quest:24545} from {npc:1} {point:1}. Retrieve {item:49869} from the Dragonblight cave {point:2}. Bring 25 × {item:49908}, {item:50226}, and {item:50231} from the Citadel. The follow-up {quest:24743} awards {item:49888}." },
        { title = "Накорми оружие душами", englishTitle = "Feed the weapon souls", account = false,
            completionFlag = { id = 24547, point = 1 },
            text = "Для задания {quest:24547} экипируй {item:49888} и собери 50 душ в {journal:758:Цитадели}. Сначала наложи на противника {spell:71169} и проверь эффект перед убийством. Если враги гибнут с удара, попробуй применить способность без урона.",
            englishText = "Equip {item:49888} for {quest:24547} and collect 50 souls in {journal:758:the Citadel}. Apply {spell:71169} to each target and check the debuff before killing it. If enemies die in one hit, try an ability that deals no damage." },
        { title = "Наполни оружие тремя силами", englishTitle = "Complete the three infusions", account = false,
            completionAll = { 24749, 24756, 24757 },
            text = "Во всех трёх боях держи {item:49888} экипированной и не убивай босса до выполнения цели.\n{quest:24749} — у {npcID:36678} превратись в поганище, поглоти лужи до 100 энергии и примени {spell:71516}.\n{quest:24756} — у {npcID:37955} возьми игроков для укусов. Получи {spell:70838} и, став вампиром, укуси трёх игроков.\n{quest:24757} — выживи под четырьмя атаками {spell:69649} у {npcID:36853} и заверши бой.",
            englishText = "Keep {item:49888} equipped for all three encounters and finish each objective before killing the boss.\n{quest:24749} — become an abomination at {npcID:36678}. Consume slime pools until you have 100 energy, then use {spell:71516}.\n{quest:24756} — bring other players to {npcID:37955}. Gain {spell:70838}, become a vampire, and bite three players.\n{quest:24757} — survive four casts of {spell:69649} from {npcID:36853} and finish the encounter." },
        { title = "Забери Темную Скорбь", englishTitle = "Claim Shadowmourne", account = false,
            completionFlag = { id = 24549, point = 1 },
            text = "Для задания {quest:24548} собери у боссов {journal:758:Цитадели} 50 × {item:50274} в режиме на 25 игроков. Сдай {quest:24549} у {npc:1} {point:1} и получи {item:49623}.",
            englishText = "Collect 50 × {item:50274} from {journal:758:Citadel} bosses in 25-player mode for {quest:24548}. Turn in {quest:24549} to {npc:1} {point:1} to receive {item:49623}." },
        { title = "Обменяй сундук Короля-лича", englishTitle = "Exchange the Lich King's chest", account = false,
            completionFlag = { id = 24914, point = 1 },
            text = "Возьми {quest:24748} у {npc:1}. С активным заданием и экипированной {item:49623} убей {npcID:36597} в режиме на 25 игроков. {item:51315} можно забрать один раз этим персонажем. Вернись к Могрейну по заданию {quest:24914} и открой {item:51316}.",
            englishText = "Accept {quest:24748} from {npc:1}. Keep the quest active and {item:49623} equipped while defeating {npcID:36597} in 25-player mode. That character can loot the {item:51315} once. Return to Mograine for {quest:24914}, then open the {item:51316}." },
        { title = "Сдай осколок и получи поводья", englishTitle = "Turn in the shard for the reins", account = false,
            completionFlag = { id = 24915, point = 1 },
            text = "{item:51317} начинает {quest:24915}. Сдай его у {npc:1} {point:1} за {item:52200}. Их можно передать коллекционеру. В сундуке есть ещё четыре предмета для отдельных заданий. Отнеси {item:51318} Джайне, {item:51319} Мурадину, {item:51320} Утеру и {item:51321} Сильване. Награды за эти задания тоже можно передать.",
            englishText = "The {item:51317} starts {quest:24915}. Turn it in to {npc:1} {point:1} for the tradeable {item:52200}. The chest contains four other quest starters. Return the {item:51318} to Jaina, {item:51319} to Muradin, {item:51320} to Uther, and {item:51321} to Sylvanas. Their rewards are tradeable too." },
    },
}

-- https://warcraft.wiki.gg/wiki/Canopic_Jar
-- https://www.wowhead.com/item=67538/recipe-vial-of-the-sands
-- https://www.wowhead.com/npc=49406/yasmin
atlas.mountGuides[407] = {
    spell = 93326,
    points = {
        point(249, .2663, .0724, "Ясмин", "Yasmin", "Ульдум", "Uldum", 49406),
    },
    sections = {
        { title = "Купи готовый фиал", englishTitle = "Buy a finished vial",
            text = "Поищи {item:65891} на аукционе или договорись с алхимиком. Для покупки и верховой езды алхимия и археология не нужны.",
            englishText = "Look for a {item:65891} at the Auction House or trade with an alchemist. Buying and riding the mount requires neither alchemy nor archaeology." },
        { title = "Найди рецепт в канопе", englishTitle = "Find the recipe in a Canopic Jar",
            text = "Изучи алхимию Cataclysm на том же персонаже, который занимается археологией. С навыком археологии от 450 ищи места раскопок тол’виров в Ульдуме. Используй {spell:80451}, чтобы собрать фрагменты. Когда выпадет проект {item:64657}, восстанови его за 45 фрагментов тол’виров. Из канопы алхимику может выпасть {item:67538}. Для изучения рецепта нужен навык алхимии Cataclysm 75.",
            englishText = "Learn Cataclysm Alchemy on the character who does your archaeology. With at least 450 Archaeology, look for tol'vir dig sites in Uldum. Use {spell:80451} to gather fragments. When the {item:64657} project appears, solve it with 45 tol'vir fragments. The jar can contain {item:67538} for alchemists. Learning it requires 75 Cataclysm Alchemy." },
        { title = "Собери реагенты", englishTitle = "Gather the reagents",
            text = "Купи у {npc:1} в Ульдуме {point:1} 1 × {item:65892} и 8 × {item:65893}. Базовые цены — {gold:5000} за колбу и {gold:3000} за порцию песков. Изготовь алхимией Cataclysm или купи на аукционе 12 × {item:58480}, 8 × {item:58087}, 8 × {item:58088} и 8 × {item:56850}.",
            englishText = "Buy 1 × {item:65892} and 8 × {item:65893} from {npc:1} in Uldum {point:1}. Base prices are {gold:5000} for the vial and {gold:3000} per portion of sand. Make with Cataclysm Alchemy or buy at the Auction House 12 × {item:58480}, 8 × {item:58087}, 8 × {item:58088}, and 8 × {item:56850}." },
        { title = "Получи фиал песков", englishTitle = "Obtain the Vial of the Sands", completionMount = 407,
            text = "Со всеми реагентами изготовь {spell:93328} через алхимию Cataclysm. Готовый {item:65891} можно передать другому игроку.",
            englishText = "With all the reagents, craft the {spell:93328} through Cataclysm Alchemy. You can trade the finished {item:65891} to another player." },
    },
}

-- https://www.wowhead.com/item=161135/schematic-mecha-mogul-mk2
-- https://www.wowhead.com/guide/mythic-plus-dungeons/the-war-within-season-2/the-motherlode
-- https://www.wowhead.com/npc=140319/hobart-grapplehammer
atlas.mountGuides[1028] = {
    spell = 261437,
    points = {
        point(862, .393, .716, "Вход Альянса", "Alliance entrance", "Зулдазар", "Zuldazar"),
        point(1165, .446, .927, "Вход Орды", "Horde entrance", "Дазар'алор", "Dazar'alor"),
    },
    sections = {
        { title = "Купи готовую Шефовозку", englishTitle = "Buy a finished Mecha-Mogul",
            text = "{item:161134} продаётся на аукционе и передаётся между игроками. Инженерное дело нужно для изготовления.",
            englishText = "The {item:161134} can be bought at the Auction House or traded. Engineering is required to craft it." },
        { title = "Добудь схему", englishTitle = "Loot the schematic",
            text = "Подними кул-тирасское или зандаларское инженерное дело до 150, чтобы выучить {item:161135}. Она падает с {npcID:129232}, последнего босса {journal:1012} на эпохальной сложности. Для фарма схемы и деталей выбирай обычную эпохальную сложность без ключа.\n{side:Alliance} Вход в Зулдазаре {point:1}.\n{side:Horde} Вход в Дазар'алоре {point:2}.",
            englishText = "Reach 150 Kul Tiran or Zandalari Engineering to learn {item:161135}. It drops from {npcID:129232}, the final boss of {journal:1012} on Mythic. Farm the schematic and parts on regular Mythic difficulty without a keystone.\n{side:Alliance} Enter from Zuldazar {point:1}.\n{side:Horde} Enter from Dazar'alor {point:2}." },
        { title = "Собери детали в подземелье", englishTitle = "Collect parts in the dungeon",
            text = "После сбора добычи разбирай механизмы в подземелье инженерным делом. Набери по 20 × {item:161136}, {item:161132} и {item:161137}. У {npcID:140319} в домике у площадки перед первым боссом купи {item:161131} за {gold:30000}. У {npcID:129232} добывается {item:161129}.\nЕсли устройство не падает, повысь навык до максимума. Для бонуса к навыку надень {item:158075} и инженерные очки Battle for Azeroth с открытыми азеритовыми талантами. {item:161138} может выпасть с {npcID:133430}. Выпей его перед победой над {npcID:129232}, чтобы прибавка к навыку действовала при убийстве.",
            englishText = "Loot defeated machines in the dungeon, then salvage them with Engineering. Gather 20 each of {item:161136}, {item:161132}, and {item:161137}. Buy the {item:161131} for {gold:30000} from {npcID:140319} in the hut by the plaza before the first boss. Loot the {item:161129} from {npcID:129232}.\nIf the device isn't dropping, max out your skill. Equip the {item:158075} and BfA Engineering goggles with their skill-boosting Azerite traits unlocked. {npcID:133430} can drop the {item:161138}. Drink it before defeating {npcID:129232} so the skill bonus is active at the kill." },
        { title = "Добавь руду и дистиллиум", englishTitle = "Get ore and Expulsom",
            text = "Добудь горным делом или купи на аукционе 50 × {item:152513} и 100 × {item:152579}. Собери 20 × {item:152668}, разбирая снаряжение Battle for Azeroth в утилизаторе в Боралусе или Дазар'алоре.",
            englishText = "Mine or buy 50 × {item:152513} and 100 × {item:152579} at the Auction House. Get 20 × {item:152668} by scrapping Battle for Azeroth gear at the scrapper in Boralus or Dazar'alor." },
        { title = "Получи Шефовозку-2", englishTitle = "Obtain the Mecha-Mogul Mk2", completionMount = 1028,
            text = "Когда схема выучена и детали собраны, изготовь {spell:274621} через инженерное дело Battle for Azeroth. Готовую {item:161134} можно передать другому игроку.",
            englishText = "Once you have learned the schematic and gathered the parts, craft the {spell:274621} through Battle for Azeroth Engineering. You can trade the finished {item:161134} to another player." },
    },
}
