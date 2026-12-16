local _, atlas = ...

-- https://www.wowhead.com/item=192601/loyal-magmammoth
-- https://www.wowhead.com/quest=66419/allegiance-to-one
-- https://www.wowhead.com/npc=198150/tame-magmammoth
do
    local note = atlas.acquisitionNotes[1612]
    note.condition = "Максимальная дружба с {faction:2517} и {faction:2518}."
    note.englishCondition = "True Friend with {faction:2517} and {faction:2518}."
    note.points = {
        { map = 2022, x = .2472, y = .5678, npc = 188623, boss = "Самия Недомолвка", englishBoss = "Samia Inkling",
            npcName = "Самия Недомолвка", englishNpcName = "Samia Inkling",
            place = "Обсидиановая цитадель, верхний уровень", englishPlace = "Obsidian Citadel, upper level" },
        { map = 2022, x = .2518, y = .5584, npc = 188625, boss = "Лорена Белль", englishBoss = "Lorena Belle",
            npcName = "Лорена Белль", englishNpcName = "Lorena Belle",
            place = "Обсидиановая цитадель, верхний уровень", englishPlace = "Obsidian Citadel, upper level" },
        { map = 2022, x = .2640, y = .5540, npc = 191135, boss = "Ирьес Легкие Пальцы", englishBoss = "Yries Lightfingers",
            npcName = "Ирьес Легкие Пальцы", englishNpcName = "Yries Lightfingers",
            place = "Обсидиановая цитадель, верхний уровень", englishPlace = "Obsidian Citadel, upper level" },
        { map = 2022, x = .3343, y = .7207, npc = 198150, boss = "Ручной магмонт", englishBoss = "Tame Magmammoth",
            npcName = "Ручной магмонт", englishNpcName = "Tame Magmammoth",
            place = "Берега Пробуждения", englishPlace = "Burning Ascent, The Waking Shores" },
        { map = 2022, x = .2670, y = .6260, npc = 187284, boss = "Гневион", englishBoss = "Wrathion",
            npcName = "Гневион", englishNpcName = "Wrathion",
            place = "Обсидиановая цитадель", englishPlace = "Obsidian Citadel" },
        { map = 2022, x = .2761, y = .5653, npc = 187447, boss = "Сабеллиан", englishBoss = "Sabellian",
            npcName = "Сабеллиан", englishNpcName = "Sabellian",
            place = "Обсидиановая цитадель", englishPlace = "Obsidian Citadel" },
    }
    atlas.mountGuides[1612] = { spell = 373859, points = note.points, sections = {
        { title = "Подружись с обоими драконами", englishTitle = "Befriend both dragons", completionFriendship = { factionID = 2517, andFactionID = 2518, threshold = 42000 },
            text = "Открой локальные задания {zone:1978:Драконьих островов}. Если в Обсидиановой цитадели ещё нет {quest:66419}, заверши сюжет {zone:2022:Берегов Пробуждения} до задания {quest:65793} включительно. На верхней площадке у трона {point:1} выбери, кому присягнуть на эту неделю. Выполняй местные задания и собирай из частей {item:191264}. После недельной сдачи ключа дополнительные ключи принимают {npc:5} и {npc:6}. Достигни максимальной дружбы с {faction:2517} и {faction:2518}.",
            englishText = "Unlock {zone:1978} world quests. If {quest:66419} is still missing from the Obsidian Citadel, finish {zone:2022:the Waking Shores} story through {quest:65793}. Choose a dragon for the week on the upper platform by the throne {point:1}. Complete local quests and combine fragments into a {item:191264}. After the weekly key turn-in, bring extra keys to {npc:5} {point:5} or {npc:6} {point:6}. Reach True Friend with both {faction:2517} and {faction:2518}." },
        { title = "Купи сапоги и очки", englishTitle = "Buy the boots and glasses",
            text = "Вернись на верхнюю площадку у Обсидианового трона. {npc:1} продаёт {item:201839}, а {npc:2} — {item:201840}. Купи оба предмета. Каждый предмет стоит {gold:800}.",
            englishText = "Return to the upper platform by the Obsidian Throne. Buy the {item:201839} from {npc:1} {point:1} and the {item:201840} from {npc:2} {point:2}. Each item costs {gold:800}." },
        { title = "Обменяй покупки на упряжь", englishTitle = "Trade for the harness",
            text = "Иди на восток по верхней площадке к краю стены. {npc:3} {point:3} обменяет сапоги и очки на {item:201837}.",
            englishText = "Head east along the upper platform toward the battlement. {npc:3} {point:3} trades the boots and glasses for the {item:201837}." },
        { title = "Оседлай магмамонта", englishTitle = "Ride the magmammoth", completionAchievement = 16736,
            text = "Лети на юго-восток от цитадели. {npc:4} {point:4} стоит между лавовыми озёрами за поваленным деревом. Рядом стоит {npcID:186109}. Убей его, сядь на магмонта и используй {item:201837} из сумки, пока сидишь верхом. Маунт сразу добавится в коллекцию.",
            englishText = "Fly southeast of the citadel. The {npc:4} {point:4} stands behind a fallen tree between the lava pools. Defeat the {npcID:186109} beside it, click the magmammoth to ride it, then use the {item:201837} from your bags while mounted. The mount goes straight into your collection." },
    } }
end

-- https://worldofwarcraft.blizzard.com/en-us/news/23923482/dragonflight-return-to-the-forbidden-reach
-- https://www.wowhead.com/guide/forbidden-reach/zskera-vault
-- https://www.wowhead.com/item=202196/zskera-vault-key
-- https://www.wowhead.com/item=192790/mossy-mammoth
atlas.mountGuides[1634] = { spell = 374194, points = {
    { map = 2112, x = .610, y = .266, npc = 201398, boss = "Куразидайя", englishBoss = "Kurazidaia",
        npcName = "Куразидайя", englishNpcName = "Kurazidaia",
        place = "Вальдраккен, вершина башни Аспектов", englishPlace = "Valdrakken, top of the Seat of the Aspects" },
    { map = 2151, x = .3461, y = .5770, npc = 199201, boss = "Дракомандир Виридия", englishBoss = "Scalecommander Viridia",
        npcName = "Дракомандир Виридия", englishNpcName = "Scalecommander Viridia",
        place = "Деревня Моркут", englishPlace = "Morqut Village" },
    { map = 2151, x = .3713, y = .7917, boss = "Место кораблекрушения", englishBoss = "Shipwreck",
        place = "Запретный край", englishPlace = "Sharpscale Coast" },
    { map = 2151, x = .2915, y = .5306, npc = 200040, boss = "Вход в Зкерские хранилища", englishBoss = "Zskera Vaults entrance",
        npcName = "Первопроходец Джеб", englishNpcName = "Pathfinder Jeb" },
    { map = 2151, x = .3432, y = .5996, npc = 200566, boss = "Каталогизатор Даэла", englishBoss = "Cataloger Daela",
        npcName = "Каталогизатор Даэла", englishNpcName = "Cataloger Daela",
        place = "Деревня Моркут", englishPlace = "Morqut Village" },
    { map = 2151, x = .292, y = .530, npc = 200041, boss = "Первопроходец Тача", englishBoss = "Pathfinder Tacha",
        npcName = "Первопроходец Тача", englishNpcName = "Pathfinder Tacha" },
}, sections = {
    { title = "Открой Зкерские хранилища", englishTitle = "Unlock the Zskera Vaults", completionFlag = { id = 73159 },
        text = "Если {zone:2151} ещё закрыт, на крыше башни Аспектов в {zone:2112:Вальдраккене} {npc:1} предложит {quest:74381}. Пройди вступление или воспользуйся пропуском, если он доступен.\n\nВ деревне Моркут {npc:2} выдаёт {quest:73160}. Лети на юг к месту кораблекрушения {point:3}, спаси разведчиков и собери шесть ящиков с припасами. Вернись к дракомандиру и возьми {quest:73159}. Обогни остров на северо-запад к наземному входу {point:4}.",
        englishText = "If {zone:2151:the Forbidden Reach} is still locked, start {quest:74381} with {npc:1} {point:1} on the roof of the Seat of the Aspects in {zone:2112}. Finish the intro or take the skip if available.\n\nIn Morqut Village, pick up {quest:73160} from {npc:2} {point:2}. Head south to the shipwreck {point:3}, rescue the pathfinders and collect six crates of supplies. Return to {npc:2} for {quest:73159}, then go northwest around the island to the ground-level entrance {point:4}." },
    { title = "Найди реагенты в комнатах", englishTitle = "Find reagents behind the doors",
        text = "У входа {npc:4} выдаёт {quest:72953}, а {npc:6} — {quest:74294} на первые 6 × {item:202196}. Чтобы войти, снова поговори с Джебом. Если ключи закончатся, {npc:5} продаёт их за 50 × {currency:2003} за штуку. Ключи также можно найти у редких противников и в сокровищах {zone:2151:Запретного края}.\n\nВнутри зачисти центральный зал, открывай двери (один ключ на дверь) и обыскивай сундуки за ними. Поднимись на второй этаж по паутине. Задание внутри примет {npcID:202218}. Для верхних ярусов поищи в открытых комнатах позиционный перемещатель: брось его на нужный балкон и нажми кнопку ещё раз, чтобы перенестись туда. Комнаты и добыча меняются, поэтому при нехватке реагентов возвращайся после недельного сброса. Собирай цепочку на одном персонаже.",
        englishText = "At the entrance, take {quest:72953} from {npc:4} and {quest:74294} from {npc:6} for the first 6 × {item:202196}. Speak to Jeb to enter. If you run out, buy keys from {npc:5} {point:5} for 50 × {currency:2003} each or look for them in {zone:2151:Forbidden Reach} treasures and on rare enemies.\n\nClear the central chamber, open doors (one key each), and loot the chests behind them. Climb the web to the second floor and turn in the quest to {npcID:202218} inside. Look for a Positional Displacer in the unlocked rooms to reach the upper levels. Throw it onto a balcony, then press the button again to teleport there. The rooms and loot vary. Return after the weekly reset if you are missing reagents, and keep your progress on one character." },
    { title = "Собери мамонта по шагам", englishTitle = "Assemble the mammoth in order", completionMount = 1634,
        text = "Используй первый предмет каждой пары, когда второй лежит в сумке.\n"
            .. "1. {item:204360} + {item:204369}.\n"
            .. "2. {item:204363} + {item:204371}.\n"
            .. "3. {item:204364} + {item:204375}.\n"
            .. "4. {item:204366} + {item:204372}.\n"
            .. "5. {item:204367} + {item:204374}.\n"
            .. "После пятой пары получишь {item:192790}.",
        englishText = "Use the first item in each pair while the second is in your bags.\n"
            .. "1. {item:204360} + {item:204369}.\n"
            .. "2. {item:204363} + {item:204371}.\n"
            .. "3. {item:204364} + {item:204375}.\n"
            .. "4. {item:204366} + {item:204372}.\n"
            .. "5. {item:204367} + {item:204374}.\n"
            .. "The fifth pair yields the {item:192790}." },
} }

-- https://worldofwarcraft.blizzard.com/en-gb/news/23934660
-- https://www.wowhead.com/quest=75725/off-to-the-track
-- https://www.wowhead.com/quest=73708/pay-to-play
-- https://www.wowhead.com/quest=73709/favor-on-the-side
-- https://www.wowhead.com/quest=74787/come-snail-away
-- https://www.wowhead.com/quest=75598/snailed-it
atlas.mountGuides[1729] = { spell = 408313, points = {
    { map = 2151, x = .768, y = .382, npc = 200277, boss = "Абиссиан", englishBoss = "Ebyssian",
        npcName = "Абиссиан", englishNpcName = "Ebyssian" },
    { map = 2133, x = .5644, y = .5674, npc = 205127, boss = "Почт-и", englishBoss = "Newsy",
        npcName = "Почт-и", englishNpcName = "Newsy",
        place = "Лоамм, у почтового ящика", englishPlace = "Loamm, near the mailbox" },
    { map = 2133, x = .438, y = .830, npc = 201098, boss = "Брогг Зверь", englishBoss = "Brogg the Beast",
        npcName = "Брогг Зверь", englishNpcName = "Brogg the Beast",
        place = "Мерцающий Огг", englishPlace = "Glimmerogg" },
    { map = 2133, x = .442, y = .800, npc = 201752, boss = "Бриггуль", englishBoss = "Briggul",
        npcName = "Бриггуль", englishNpcName = "Briggul",
        place = "Мерцающий Огг, гоночная трасса", englishPlace = "Glimmerogg racetrack" },
    { map = 2133, x = .442, y = .800, npc = 202731, boss = "Большой Склизь", englishBoss = "Big Slick in the City",
        npcName = "Большой Склизь", englishNpcName = "Big Slick in the City" },
}, sections = {
    { title = "Открой доступ к гонкам", englishTitle = "Unlock snail racing", completionFlag = { id = 75725 },
        text = "Если {zone:2133:пещера Заралек} ещё закрыта, {npc:1} в {zone:2151:Запретном крае} выдаёт {quest:75456}. Пройди вступительную главу до знакомства с Лоаммом. Достигни 7-го уровня известности у фракции {faction:2564}.",
        englishText = "If {zone:2133} is still locked, start {quest:75456} with {npc:1} {point:1} in {zone:2151:the Forbidden Reach} and follow the opening chapter through your introduction to Loamm. Reach Renown 7 with the {faction:2564}." },
    { title = "Сбежать на бега", englishTitle = "Off to the Track", progressQuest = { id = 75725, point = 2 },
        text = "Возьми {quest:75725} у улитки {npc:2} {point:2} рядом с почтовым ящиком в Лоамме. Задание примет {npc:4} на трассе на юге пещеры.",
        englishText = "Pick up {quest:75725} from {npc:2} the snail {point:2} near the Loamm mailbox. Turn it in to {npc:4} {point:4} at the racetrack in the south of the cavern." },
    { title = "Плата за игру", englishTitle = "Pay to Play", progressQuest = { id = 73708, point = 3 },
        text = "В Мерцающем Огге {npc:3} выдаёт {quest:73708}. Собери 4 × {item:205169} и 4 × {item:204803} в окрестностях и отнеси их ему.",
        englishText = "Take {quest:73708} from {npc:3} {point:3} in Glimmerogg. Gather 4 × {item:205169} and 4 × {item:204803} nearby, then bring them back to {npc:3}." },
    { title = "Дополнительная услуга", englishTitle = "Favor on the Side", progressQuest = { id = 73709, point = 3 },
        text = "{npc:3} выдаёт {quest:73709}. Отыщи шестерых нарушителей на площадке игр и сдай задание ему.",
        englishText = "Pick up {quest:73709} from {npc:3} {point:3}. Expose six intruders at the games, then turn in the quest to {npc:3}." },
    { title = "Верховая улитка", englishTitle = "Come Snail Away", progressQuest = { id = 74787, point = 4 },
        text = "После заданий Брогга иди на север до гоночной трассы. {npc:4} выдаёт {quest:74787}. Рядом стоит {npc:5}, большая фиолетовая улитка. Поговори с ней и сдай задание тренеру.",
        englishText = "After Brogg's quests, head north to the racetrack. Take {quest:74787} from {npc:4} {point:4} and speak to the large purple {npc:5} beside her. Turn the quest in to {npc:4}." },
    { title = "Набери 2 800 очков репутации", englishTitle = "Earn 2,800 reputation", completionFriendship = { factionID = 2568, threshold = 2800 },
        text = "{npc:4} выдаёт ежедневное задание на тренировку улитки {npc:5}. Выполняй его. Оно даёт 100 очков репутации {faction:2568}. Можешь дополнительно показывать тренеру подходящих боевых улиток 25-го уровня. Призови улитку рядом с ним и сдай появившееся разовое задание за 100 очков. Всего он принимает до 15 разных улиток.",
        englishText = "Do {npc:4}'s daily {npc:5} training quest for 100 {faction:2568} reputation. You can also show him eligible level 25 snail battle pets. Summon one beside him and turn in the one-time quest it unlocks for 100 reputation. He accepts up to 15 different snails." },
    { title = "Улитколепно", englishTitle = "Snailed It", progressQuest = { id = 75598, point = 4 },
        text = "На 5-м ранге дружбы (2 800 очков) {npc:4} предложит {quest:75598}. Выполни задание и используй награду {item:205155}.",
        englishText = "At friendship rank 5 (Professional, 2,800 reputation), complete {quest:75598} with {npc:4} {point:4} and use the {item:205155} reward." },
} }

-- https://warcraft-secrets.com/guides/divine-kiss-of-ohnahra
-- https://www.wowhead.com/quest=71091/the-highest-honor
-- https://www.wowhead.com/achievement=16405/sojourner-of-ohnahran-plains
atlas.mountGuides[1545] = { spell = 395644, points = {
    { map = 2023, x = 0.63, y = 0.34, npc = 195302, boss = "Марукай, начало цепочки", englishBoss = "Maruukai, quest chain start",
        npcName = "Жрец ветра Ордвен", englishNpcName = "Windsage Ordven" },
    { map = 2023, x = 0.562, y = 0.771, npc = 190014, boss = "Посвященная Радия", englishBoss = "Initiate Radiya",
        npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya", place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
    { map = 2023, x = 0.576, y = 0.724, npc = 190014, boss = "Посвященная Радия", englishBoss = "Initiate Radiya",
        npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya", place = "К северу от источников", englishPlace = "North of the springs" },
    { map = 2023, x = 0.534, y = 0.789, npc = 190015, boss = "Карри Мелуун", englishBoss = "Meluun's curry",
        npcName = "Он' Мелуун", englishNpcName = "Ohn Meluun" },
    { map = 2023, x = 0.604, y = 0.377, npc = 196707, boss = "Марукай, шатёр интенданта", englishBoss = "Maruukai, quartermaster's tent",
        npcName = "Интендант Хусенг", englishNpcName = "Quartermaster Huseng" },
    { map = 2023, x = 0.564, y = 0.732, npc = 190022, boss = "Годолото", englishBoss = "Godoloto",
        npcName = "Годолото", englishNpcName = "Godoloto" },
    { map = 2023, x = 0.576, y = 0.318, npc = 191248, boss = "Насест Он'ары", englishBoss = "Ohn'ahra's Roost",
        npcName = "Он'ара", englishNpcName = "Ohn'ahra" },
    { map = 2025, x = 0.6, y = 0.8, boss = "Тальдразус, песчаные элементали", englishBoss = "Thaldraszus, sand elementals" },
    { map = 2023, x = 0.6, y = 0.375, npc = 181198, boss = "Марукай, верхний этаж", englishBoss = "Maruukai, upper floor",
        npcName = "Ханам матра Сарест", englishNpcName = "Khanam Matra Sarest" },
    { map = 2023, x = .5627, y = .7593, npc = 190014, boss = "Посвященная Радия", englishBoss = "Initiate Radiya",
        npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya",
        place = "Источники Он'ири", englishPlace = "Ohn'iri Springs" },
    { map = 2023, x = .5475, y = .6639, npc = 190014, boss = "Посвященная Радия", englishBoss = "Initiate Radiya",
        npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya",
        place = "Зеркало Небес", englishPlace = "Mirror of the Sky" },
    { map = 2023, x = .5205, y = .6317, npc = 190022, boss = "Годолото", englishBoss = "Godoloto",
        npcName = "Годолото", englishNpcName = "Godoloto" },
    { map = 2023, x = .4749, y = .5418, npc = 190014, boss = "Посвященная Радия", englishBoss = "Initiate Radiya",
        npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya" },
    { map = 2023, x = .4825, y = .5655, npc = 190014, boss = "Посвященная Радия", englishBoss = "Initiate Radiya",
        npcName = "Посвященная Радия", englishNpcName = "Initiate Radiya" },
}, progressSections = {
    { progressQuest = { id = 65901, point = 10 } },
    { progressQuest = { id = 65907, point = 11 } },
    { progressQuest = { id = 65770, point = 11 } },
    { progressQuest = { id = 65761, point = 12 } },
    { progressQuest = { id = 65711, point = 13 } },
    { progressQuest = { id = 66676, point = 14 } },
    { progressQuest = { id = 72512, point = 6 } },
}, sections = {
    { title = "Открой цепочку Яши", englishTitle = "Unlock Lizi’s quests", completionFlag = { id = 71196 },
        text = "Если у тебя уже есть {item:192799}, переходи к известности. Иначе достигни 9-го уровня известности у маруукских кентавров. В Марукае на {zone:2023:Равнинах Он'ары} {npc:1} выдаёт {quest:65906}, если задание доступно. {npc:2} ждёт у источников. Пройди её историю от {quest:65901} до {quest:66676} включительно.",
        englishText = "If you already have {item:192799}, skip to the renown step. Otherwise, reach Maruuk Centaur Renown 9. Pick up {quest:65906} from {npc:1} in Maruukai on the {zone:2023} {point:1} if available. Follow {npc:2}’s story from {quest:65901} through {quest:66676}." },
    { title = "Приручи Яшу за пять дней", englishTitle = "Care for Lizi over five days", completionFlag = { id = 71209 },
        text = "{npc:2} выдаёт {quest:71196}. После каждого ежедневного сброса возвращайся за следующим заданием. На каждую сдачу приготовь 150 × {currency:2003}. По дням нужны 20 × {item:192615}, 20 × {item:192658}, 10 × {item:194966} и 20 × {item:192636}. На пятый день {npc:3} ждёт севернее {point:3}. {npc:4} продаёт {item:200598}. Принеси карри, затем сдай {quest:71209}.",
        englishText = "Start {quest:71196} with {npc:2} {point:2}, then return for the next quest after each daily reset. Bring 150 × {currency:2003} for each turn-in. In order, bring 20 × {item:192615}, 20 × {item:192658}, 10 × {item:194966} and 20 × {item:192636}. On day five, find {npc:3} north of the springs {point:3}. Get {item:200598} from {npc:4} {point:4}, then turn in {quest:71209}." },
    { title = "Заслужи высочайшую честь", englishTitle = "Earn the Highest Honor", completionFlag = { id = 71091 },
        text = "Достигни 25-го уровня известности у маруукских кентавров. В главном шатре Марукая поднимись на верхний этаж. Там {npc:9} выдаёт {quest:71091}. Выполни это задание.",
        englishText = "Reach Maruuk Centaur Renown 25. Go upstairs in the main tent at Maruukai and complete {quest:71091} with {npc:9}." },
    { title = "Собери три дара", englishTitle = "Gather the three offerings",
        text = "{npcID:188438} — последний босс подземелья {journal:1198}. Добудь с него 3 × {item:201929}. У алхимика или на аукционе возьми {item:191507} третьего качества. {npc:5} продаёт {item:201323} за 50 × {currency:2003} и 1 × {item:194562}. Песок продаётся на аукционе и добывается с элементалей {point:8}. Сохрани сущность в сумке до сдачи.",
        englishText = "Loot 3 × {item:201929} from {npcID:188438}, the final boss of {journal:1198}. Buy rank-three {item:191507} from an alchemist or the auction house. Buy {item:201323} from {npc:5} {point:5} for 50 × {currency:2003} and 1 × {item:194562}. Buy the sand or loot it from sand elementals {point:8}. Keep the essence in your bags for the turn-in." },
    { title = "Отнеси дары Он'аре", englishTitle = "Bring the offerings to Ohn’ahra", completionFlag = { id = 72512 },
        text = "Вернись с дарами к источникам. {npc:6} выдаст {quest:72512}. Лети к насесту на севере равнин, где {npc:7} примет задание и выдаст маунта.",
        englishText = "Bring the offerings to {npc:6} by the springs {point:6} and accept {quest:72512}. Fly north to Ohn’ahra’s Roost and turn the quest in to {npc:7} herself for the mount." },
} }

-- https://www.noob-club.ru/index.php?topic=81314.0
-- https://warcraft-secrets.com/guides/otto
atlas.mountGuides[1656] = { spell = 376873, points = {
    { map = 2023, x = 0.822, y = 0.732, npc = 191608, boss = "Пещера Великого рогоплава", englishBoss = "The Great Swog's cave",
        npcName = "Великий рогоплав", englishNpcName = "The Great Swog" },
    { map = 2022, x = 0.196, y = 0.365, boss = "Подводный бар «Пенная ванна»", englishBoss = "The Bubble Bath underwater bar" },
    { map = 2022, x = 0.203, y = 0.397, npc = 199563, displayID = atlas.sourceNpcDisplayIDs[199563],
        boss = "Шипящий грот", englishBoss = "Hissing Grotto", npcName = "Отто", englishNpcName = "Otto" },
    { map = 2024, x = 0.124, y = 0.5, boss = "Побережье Искары", englishBoss = "Iskaara coast" },
    { map = 2022, x = 0.33, y = 0.64, boss = "Лава у Обсидиановой цитадели", englishBoss = "Lava at the Obsidian Citadel" },
    { map = 2025, x = 0.56, y = 0.445, boss = "Пристань под Академией Алгет'ар", englishBoss = "Dock below Algeth'ar Academy" },
}, sections = {
    { title = "Раздобудь водяные очки", englishTitle = "Get the Aquatic Shades", completionToy = 202042,
        text = "Если {item:202042} уже есть среди игрушек, отправляйся в бар. Иначе лови рыбу на {zone:1978:Драконьих островах} или охоться с гарпуном у рыболовных лунок ради монет. {npc:1} ждёт в пещере. Принеси ему 1 × {item:199340}. Он меняет 15 × {item:199338} на 1 × {item:199339}, а 5 серебряных — на 1 × {item:199340}. Купи {item:202102}, открой и изучи очки.",
        englishText = "If {item:202042} are already in your Toy Box, go straight to the bar. Otherwise fish on the {zone:1978} or harpoon lunkers at fishing holes for coins. Take one {item:199340} to {npc:1} in his cave {point:1}. He trades 15 × {item:199338} for 1 × {item:199339}, and five silver for 1 × {item:199340}. Buy the {item:202102}, open it and learn the toy." },
    { title = "Дождись конца танца", englishTitle = "Finish the dance", completionFlag = { id = 72676 },
        text = "Нырни к подводному бару {point:2} на {zone:2022:Берегах Пробуждения}. Надень {item:202042} и встань на танцпол. Дождись окончания пятиминутного танца. Ты очнёшься в Шипящем гроте {point:3}. Подбери {item:202061} рядом с собой.",
        englishText = "Dive to the underwater bar {point:2} on {zone:2022:the Waking Shores}. Put on the {item:202042} and step onto the dance floor. Stay until the five-minute dance buff expires. You wake in the Hissing Grotto {point:3} and find the {item:202061} beside you. Pick it up." },
    { title = "Искара · 100 рыб", englishTitle = "Iskaara · 100 fish",
        text = "На берегу Искары {point:4} закинь удочку в открытую воду. Налови 100 × {item:202072} и сложи улов в {item:202061}. Только после этого отправляйся за карпом.",
        englishText = "Cast into open water off Iskaara {point:4}. Catch 100 × {item:202072} and use the {item:202061} to pack them before moving on to the carp." },
    { title = "Обсидиановая цитадель · 25 карпов", englishTitle = "Obsidian Citadel · 25 carp",
        text = "Лови в лаве у цитадели {point:5}, пока не соберёшь 25 × {item:202073}. Используй {item:202066}, чтобы сложить в неё карпов.",
        englishText = "Fish the lava around the citadel {point:5} until you have 25 × {item:202073}. Use the {item:202066} to pack them." },
    { title = "Академия Алгет'ар · рыбцарь", englishTitle = "Algeth’ar Academy · Kingfin", completionFlag = { id = 72808 },
        text = "В {zone:2025:Тальдразусе} спустись к пристани под академией {point:6}. Оставайся в открытом мире. Поймай {item:202074} и используй {item:202068}.",
        englishText = "In {zone:2025}, go down to the dock below the academy {point:6}. Stay outside the instance. Catch {item:202074} and use the {item:202068}." },
    { title = "Путь к сердцу Отто", englishTitle = "The Way to an Otto's Heart", completionFlag = { id = 72738, point = 3 },
        text = "Вернись в Шипящий грот {point:3}. Поставь {item:202069} туда, где лежала пустая бочка. Когда появится {npc:3}, выполни {quest:72738} и забери награду.",
        englishText = "Return to the Hissing Grotto {point:3}. Place the {item:202069} where you found the empty one. When {npc:3} appears, complete {quest:72738} for the mount." },
} }

-- https://warcraft.wiki.gg/wiki/Magmashell
-- https://www.wowhead.com/item=201883/empty-magma-shell
-- https://www.warcraftmounts.com/mounts/magmashell.php
atlas.mountGuides[1469] = { spell = 350219, points = {
    { map = 2022, x = .230, y = .710, npc = 193138, boss = "Лавовый глотатель", englishBoss = "Lavaslurper",
        place = "К югу от Обсидиановой цитадели", englishPlace = "South of the Obsidian Citadel" },
    { map = 2022, x = .710, y = .250, npc = 199010, boss = "Усиленная улитка", englishBoss = "Empowered Snail",
        npcName = "Усиленная улитка", englishNpcName = "Empowered Snail",
        place = "Лавовое озеро на севере Берегов Пробуждения", englishPlace = "Lava pool east of Scalecracker Keep" },
}, sections = {
    { title = "Добудь пустой панцирь", englishTitle = "Find an empty shell",
        text = "У лавы к югу от Обсидиановой цитадели {point:1} обитает {npcID:193138}. Убивай глотателей, пока не выпадет {item:201883}.",
        englishText = "Hunt {npcID:193138} mobs around the lava south of the Obsidian Citadel {point:1} until an {item:201883} drops." },
    { title = "Доберись до улитки в лаве", englishTitle = "Reach the snail in the lava", completionMount = 1469,
        text = "С {item:201883} лети к лавовому озеру {point:2}. {npc:2} находится под поверхностью. Для защиты от лавы заранее используй {item:200116} или попроси лекаря помочь. Нырни, нажми на улитку и дождись завершения {spell:395626} за 20 секунд. За взаимодействие получишь {item:192777}.",
        englishText = "Bring the {item:201883} to the lava pool {point:2}. The {npc:2} is below the surface. Use the {item:200116} before entering the lava or bring a healer. Dive in, interact with the snail and finish the 20-second {spell:395626} cast to receive {item:192777}." },
} }

-- https://www.wowhead.com/news/how-to-obtain-the-scrappy-worldsnail-collect-magmotes-for-magma-snail-mount-330240
-- https://www.method.gg/guides/mounts/scrappy-worldsnail-mount-guide
-- https://warcraft.wiki.gg/wiki/Same_as_the_Old_Boss
-- https://raw.githubusercontent.com/ATTWoWAddon/AllTheThings/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
atlas.mountGuides[1629] = { spell = 374162, points = {
    { map = 2022, x = .3943, y = .4833, npc = 185627, boss = "Слиток", englishBoss = "Ingot",
        npcName = "Слиток", englishNpcName = "Ingot",
        place = "Уступ над лавой", englishPlace = "Smoldering Perch" },
    { map = 2022, x = .3745, y = .4667, npc = 185628, boss = "Айясант", englishBoss = "Ayasanth",
        npcName = "Айясант", englishNpcName = "Ayasanth",
        place = "Клетка на уступе", englishPlace = "Cage on Smoldering Perch" },
    { map = 2022, x = .3575, y = .4796, boss = "Вход в пещеру", englishBoss = "Cave entrance" },
    { map = 2022, x = .3228, y = .5248, npc = 187275, boss = "Игис Верующий", englishBoss = "Igys the Believer",
        npcName = "Игис Верующий", englishNpcName = "Igys the Believer",
        place = "Лагерь разрушителей миров", englishPlace = "Worldbreaker camp" },
    { map = 2022, x = .3474, y = .4673, npc = 193310, boss = "Торговка Вексил", englishBoss = "Dealer Vexil",
        npcName = "Торговка Вексил", englishNpcName = "Dealer Vexil",
        place = "Внутри пещеры", englishPlace = "Inside the cave" },
    { map = 2022, x = .2472, y = .5678, boss = "Обсидиановый трон", englishBoss = "Obsidian Throne",
        place = "Обсидиановая цитадель, верхний уровень", englishPlace = "Obsidian Citadel, upper level" },
}, sections = {
    { title = "Пройди «Тень черных крыльев»", englishTitle = "Finish The Shadow of His Wings", completionFlag = { id = 65691 },
        text = "На уступе {npc:1} {point:1} выдаёт {quest:65687} и {quest:65690}. Победи 12 драконов разрушителей миров и найди {npc:2} {point:2}. Для {quest:65782} добудь у местных противников {item:190612} и освободи пленницу. Затем возьми {quest:65691}, войди в пещеру {point:3}, победи {npcID:186118} и вернись к Слитку.",
        englishText = "On the ledge, take {quest:65687} and {quest:65690} from {npc:1} {point:1}. Defeat 12 Worldbreaker dragonkin and find {npc:2} {point:2}. For {quest:65782}, loot a {item:190612} from local enemies and free the prisoner. Then take {quest:65691}, enter the cave {point:3}, defeat {npcID:186118} and return to Ingot." },
    { title = "Вступи в ряды разрушителей миров", englishTitle = "Join the Worldbreakers",
        text = "Если у трона {point:6} ещё нет {quest:66419}, открой локальные задания Драконьих островов и пройди сюжет Берегов Пробуждения до {quest:65793} включительно. Выбери дракона на неделю и сдай ему первый ключ. У противников цитадели собери 30 × {item:191251} и 3 × {item:193201} на каждый следующий {item:191264}. {npc:4} {point:4} выдаёт за ключ {item:201817}. Когда найдёшь в тайнике {item:199215}, используй его. {spell:386848} действует два дня и пропадает при смерти.",
        englishText = "If {quest:66419} is missing at the throne {point:6}, unlock Dragon Isles world quests and finish the Waking Shores story through {quest:65793}. Choose a dragon for the week and turn in your first key. Loot 30 × {item:191251} and 3 × {item:193201} from citadel enemies for each additional {item:191264}. Hand the keys to {npc:4} {point:4} for a {item:201817}. Use the first {item:199215} you find in a cache. The {spell:386848} effect lasts two days and ends on death." },
    { title = "Собери 1 000 магмовых частиц", englishTitle = "Collect 1,000 Magmotes",
        text = "Пока действует {spell:386848}, убивай противников вокруг Обсидиановой цитадели и сдавай {item:191264} у {npc:4} {point:4}. Рядом с Игис {npcID:191304} выдаёт {quest:65840} на 25 × {item:202173}. Квестодатель меняется каждую неделю. За 20 частиц {npc:5} {point:5} продаст запасной {item:199215}. Если эффект пропал и запасного билета нет, снова сдавай ключи Игис.",
        englishText = "While {spell:386848} is active, kill enemies around the Obsidian Citadel and turn in {item:191264} items to {npc:4} {point:4}. Nearby, {npcID:191304} offers {quest:65840}, which awards 25 × {item:202173}. The quest giver changes each week. Buy a spare {item:199215} from {npc:5} {point:5} for 20 motes. If the effect ends and you have no spare, hand in more keys to Igys." },
    { title = "Купи мирулитку", englishTitle = "Buy the worldsnail", completionMount = 1629,
        text = "С активным эффектом {spell:386848} войди в пещеру {point:3}. Внутри {npc:5} {point:5} продаёт {item:192786} за 1 000 × {item:202173}.",
        englishText = "With {spell:386848} active, enter the cave {point:3}. Inside, {npc:5} {point:5} sells the {item:192786} for 1,000 × {item:202173}." },
} }

-- https://www.warcraftmounts.com/mounts/temperamentalskyclaw.php
-- https://www.method.gg/guides/mounts/temperamental-skyclaw-mount-guide
-- https://www.wowhead.com/news/how-to-obtain-the-temperamental-skyclaw-secret-mount-in-dragonflight-330267
-- https://www.wowhead.com/item=201422/flash-frozen-meat
atlas.mountGuides[1674] = { spell = 385738, points = {
    { map = 2024, x = .5823, y = .4353, boss = "Лагерь гноллов в снегах", englishBoss = "Snowhide Camp" },
    { map = 2024, x = .2307, y = .4373, boss = "Таверна в полом дереве", englishBoss = "Inn inside a hollow tree",
        place = "Лазурный Простор", englishPlace = "Brackenhide Waterhole" },
    { map = 2024, x = .3482, y = .4533, boss = "Гноллы у пруда", englishBoss = "Gnolls at Darktooth Pond",
        place = "К северу от Лазурного архива", englishPlace = "North of the Azure Archives" },
    { map = 2024, x = .1903, y = .2399, npc = 190892, boss = "Зон'воги", englishBoss = "Zon'Wogi",
        npcName = "Зон'воги", englishNpcName = "Zon'Wogi",
        place = "Лазурный Простор", englishPlace = "Three-Falls Lookout" },
    { map = 2024, x = .3360, y = .4749, boss = "Темнозубые гноллы", englishBoss = "Darktooth gnolls",
        place = "Южный берег пруда", englishPlace = "South side of Darktooth Pond" },
}, sections = {
    { title = "Быстрозамороженное мясо ×20", englishTitle = "Flash Frozen Meat ×20",
        text = "Лети в заснеженный лагерь {point:1}. {npcID:197167} и другие Снегошкуры роняют {item:201422}. Собери 20 штук. Все три угощения можно купить на аукционе.",
        englishText = "Head to the snowy camp {point:1}. {npcID:197167} and other Snowhides drop {item:201422}. Collect 20. You can also buy all three treats on the Auction House." },
    { title = "Фирменное блюдо Гнолана ×20", englishTitle = "Gnolan's House Special ×20",
        text = "На западе Лазурного Простора ищи таверну в полом дереве {point:2}. У гноллов внутри и у входа добудь 20 × {item:201420}.",
        englishText = "Find the inn inside a hollow tree at Brackenhide Waterhole {point:2}. Kill gnolls inside and by the door for 20 × {item:201420}." },
    { title = "Клыкаррские джерки ×20", englishTitle = "Tuskarr Jerky ×20",
        text = "Обойди пруд к северу от Лазурного архива от лагеря {point:3} до южного берега {point:5}. {npcID:195270} и {npcID:197669} роняют {item:201421}. Собери 20 штук.",
        englishText = "Circle the pond north of the Azure Archives from the camp {point:3} to the south shore {point:5}. {npcID:195270} and {npcID:197669} drop {item:201421}. Collect 20." },
    { title = "Отнеси угощения Зон'воги", englishTitle = "Bring the treats to Zon'Wogi", completionMount = 1674,
        text = "Возьми по 20 × {item:201422}, {item:201420} и {item:201421}. Поговори с {npc:4} {point:4} о звере рядом с ним и предложи угощения в обмен на {item:201454}.",
        englishText = "Bring 20 apiece of {item:201422}, {item:201420} and {item:201421}. Ask {npc:4} {point:4} about the creature next to him and offer the three treats in exchange for the {item:201454}." },
} }

-- https://www.warcraftmounts.com/mounts/iskaaratradersottuk.php
-- https://news.blizzard.com/en-us/article/23891615/vault-of-the-incarnates-raid-finder-wing-3-now-live
-- https://www.wowhead.com/npc=262873/luka-ferad
-- https://www.mamytwink.com/actualite/dragonflight-localisation-du-pnj-pour-les-files-dattente-en-solo-des-raids-lfr
-- https://www.method.gg/guides/mounts/ivory-traders-ottuk-mount-guide
-- https://www.method.gg/guides/dragonflight-season-4-dungeon-entrance-locations
do
    local merchant = { map = 2024, x = .140, y = .496, npc = 199448, boss = "Таттукиака", englishBoss = "Tattukiaka",
        npcName = "Таттукиака", englishNpcName = "Tattukiaka",
        place = "Искара", englishPlace = "Iskaara" }

    atlas.mountGuides[1546] = { spell = 359409, points = {
        { map = 2025, x = .7314, y = .5560, boss = "Вход в Хранилище Воплощений", englishBoss = "Vault of the Incarnates entrance" },
        { map = 2112, x = .5844, y = .3545, npc = 262873, boss = "Поис Реда", englishBoss = "Luka Ferad",
            npcName = "Поис Реда", englishNpcName = "Luka Ferad",
            place = "Вальдраккен, башня Аспектов", englishPlace = "Valdrakken, Seat of the Aspects" },
        merchant,
    }, sections = {
        { title = "Найди два ожерелья в рейде", englishTitle = "Loot two necklaces in the raid",
            text = "В {journal:1200} {point:1} добудь {item:195502} у {npcID:190496} и {item:195496} у {npcID:189813}. Оба украшения выпадают в режиме поиска рейда и на более высоких сложностях. Для входа в поиск рейда поговори с {npc:2} {point:2}: Дафия в первом крыле, Террос во втором.",
            englishText = "In {journal:1200} {point:1}, loot {item:195502} from {npcID:190496} and the {item:195496} from {npcID:189813}. Both necklaces drop on Raid Finder and higher difficulties. Speak to {npc:2} {point:2} to enter Raid Finder: Dathea is in The Primal Bulwark and Terros is in Caverns of Infusion." },
        { title = "Обменяй ожерелья в Искаре", englishTitle = "Trade the necklaces in Iskaara", completionMount = 1546,
            text = "Принеси {npc:3} {point:3} оба ожерелья на одном персонаже. Торговец стоит за мамонтом рядом с выдреками. Он обменяет {item:195502} и {item:195496} на {item:198871}.",
            englishText = "Bring both necklaces on the same character to {npc:3} {point:3}, behind the mammoth beside the ottuks. Trade {item:195502} and the {item:195496} for the {item:198871}." },
    } }

    atlas.mountGuides[1658] = { spell = 376879, points = {
        { map = 2023, x = .6201, y = .4244, boss = "Вход в «Наступление клана Нокхуд»", englishBoss = "The Nokhud Offensive entrance" },
        { map = 2024, x = .3889, y = .6476, boss = "Вход в Лазурное хранилище", englishBoss = "The Azure Vault entrance" },
        { map = 2025, x = .5828, y = .4235, boss = "Вход в Академию Алгет'ар", englishBoss = "Algeth'ar Academy entrance" },
        { map = 2112, x = .617, y = .362, npc = 187676, boss = "Калесгос", englishBoss = "Kalecgos",
            npcName = "Калесгос", englishNpcName = "Kalecgos",
            place = "Вальдраккен, башня Аспектов", englishPlace = "Valdrakken, Seat of the Aspects" },
        merchant,
    }, sections = {
        { title = "Кольцо грозового порыва", englishTitle = "Thunderous Downburst Ring",
            text = "В подземелье {journal:1198} {point:1} добудь {item:193696} у {npcID:186615}. Можно сразу лететь на площадку босса и зачистить группы у тотемов. Кольца выпадают уже на обычной сложности.",
            englishText = "In {journal:1198} {point:1}, loot the {item:193696} from {npcID:186615}. You can fly straight to the boss's area and clear the groups around the totems. The rings can drop on Normal difficulty." },
        { title = "Нестабильное чародейское кольцо", englishTitle = "Unstable Arcane Loop",
            text = "В {journal:1203:Лазурном хранилище} {point:2} выбей {item:193633} у первого босса, {npcID:186644}. После входа держись правого коридора и обходи круги вокруг дракончиков.",
            englishText = "In {journal:1203} {point:2}, loot the {item:193633} from the first boss, {npcID:186644}. Take the right-hand corridor and stay clear of the circles around the whelps." },
        { title = "Платиновый звездный перстень", englishTitle = "Platinum Star Band",
            text = "В {journal:1201:Академии Алгет'ар} {point:3} кольцо {item:193708} выпадает у {npcID:194181}. Зачисти противников на левом мосту и перед зданием, чтобы вызвать босса. Если {npc:4} {point:4} предлагает {quest:72193}, пройди с заданием всё подземелье и выбери {item:193708} среди наград.",
            englishText = "In {journal:1201} {point:3}, {npcID:194181} drops the {item:193708}. Clear the enemies on the left bridge and in front of the building to activate the boss. If {npc:4} {point:4} offers {quest:72193}, complete the entire dungeon with the quest and choose the {item:193708} as your reward." },
        { title = "Обменяй кольца в Искаре", englishTitle = "Trade the rings in Iskaara", completionMount = 1658,
            text = "Принеси {npc:5} {point:5} три кольца на одном персонаже. Обменяй {item:193696}, {item:193633} и {item:193708} на {item:198873}.",
            englishText = "Bring all three rings on the same character to {npc:5} {point:5}. Trade the {item:193696}, {item:193633} and {item:193708} for the {item:198873}." },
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
        { map = 198, x = .478, y = .777, boss = "Вход в Огненные Просторы", englishBoss = "Firelands entrance" },
        { map = 249, x = .2663, y = .0724, npc = 49406, boss = "Ясмин", englishBoss = "Yasmin",
            npcName = "Ясмин", englishNpcName = "Yasmin", place = "Северо-запад Ульдума", englishPlace = "Northwestern Uldum" },
        { map = 114, x = .275, y = .259, boss = "Нижний портал Нексуса", englishBoss = "The Nexus, lowest portal",
            place = "Хладарра, Борейская тундра", englishPlace = "Coldarra, Borean Tundra" },
        { map = 2112, x = .614, y = .362, npc = 187676, boss = "Калесгос", englishBoss = "Kalecgos",
            npcName = "Калесгос", englishNpcName = "Kalecgos", place = "На вершине башни в Вальдраккене", englishPlace = "Seat of the Aspects, Valdrakken" },
        { map = 2024, x = .395, y = .631, npc = 190000, boss = "Калесгос", englishBoss = "Kalecgos",
            npcName = "Калесгос", englishNpcName = "Kalecgos", place = "Лазурные архивы", englishPlace = "Azure Archives" },
        { map = 2025, x = .622, y = .179, npc = 199923, boss = "Сенегос", englishBoss = "Senegos",
            npcName = "Сенегос", englishNpcName = "Senegos", place = "Остров на северо-востоке Тальдразуса", englishPlace = "The Veiled Ossuary, Thaldraszus" },
        { map = 2024, x = .393, y = .636, npc = 201125, boss = "Сенегос", englishBoss = "Senegos",
            npcName = "Сенегос", englishNpcName = "Senegos", place = "Лазурные архивы", englishPlace = "Azure Archives" },
        { map = 2025, x = .588, y = .782, boss = "Затерянные во времени существа", englishBoss = "Time-Lost creatures",
            place = "Зыбучие пески, Тальдразус", englishPlace = "The Shifting Sands, Thaldraszus" },
        { map = 2023, x = .1925, y = .479, boss = "Место посадки манастебля", englishBoss = "Manaheart planting spot",
            place = "Остров на западе равнин Он'ары", englishPlace = "The Ancient Bough, Ohn'ahran Plains" },
        { map = 2025, x = .657, y = .126, npc = 200979, boss = "Калесгос", englishBoss = "Kalecgos",
            npcName = "Калесгос", englishNpcName = "Kalecgos", place = "Могила Таресгосы, Тальдразус", englishPlace = "Tarecgosa's grave, The Veiled Ossuary" },
    },
    sections = {
        { title = "Выбери персонажа и начни цепочку посоха", englishTitle = "Choose your character and start Dragonwrath", liveProgress = true, account = false, completionFlag = { id = 29135 },
            text = "Если у тебя уже есть {item:71086}, переходи к сюжету синих драконов на владельце посоха. Облик сможет использовать только персонаж, который сам завершил {quest:73199}.\n\nЦепочка доступна жрецу, шаману, магу, чернокнижнику, друиду и пробудителю. В рейде {journal:78} {point:1} убей великана {npcID:53115}. Прими задание своей фракции — {side:Alliance} {quest:29453} или {side:Horde} {quest:29452}. Дойди до Пещер Времени. Для {quest:29135} собери с боссов рейда 25 × {item:71141}. В Ульдуме {npc:2} продаёт {item:65893}, купи 3 штуки.",
            englishText = "If you already own {item:71086}, skip to the blue dragonflight story on the staff's wielder. Only a character who has personally completed {quest:73199} can use this mount.\n\nPlay a priest, shaman, mage, warlock, druid or evoker. Kill a {npcID:53115} in {journal:78} {point:1}. Accept your faction's quest — {side:Alliance} {quest:29453} or {side:Horde} {quest:29452}. Follow the chain to the Caverns of Time. For {quest:29135}, loot 25 × {item:71141} from raid bosses and buy 3 × {item:65893} from {npc:2} in Uldum." },
        { title = "Заряди четыре предмета для «Поручения»", englishTitle = "Charge the four foci for Delegation", liveProgress = true, account = false, completionFlag = { id = 29234 },
            text = "Для {quest:29194} войди в {journal:281} через нижний портал {point:3}. Продолжай до {quest:29234}. В {journal:78:Огненных Просторах} {point:1} не убивай следующих боссов до зарядки. В каждом бою соедини три одинаковых фрагмента, положи полученный предмет на землю и подбери после срабатывания способности.\n\n• {npcID:53691}. Из разбитых кристаллических ловушек собери {item:71000}. Если ловушки не появляются, приведи ещё двух игроков. Положи {item:71001} в красный круг, пока идёт {spell:100002}.\n• {npcID:52558}. Собери {item:70997} по краю площадки. Положи {item:70996} под поднятую ногу босса перед {spell:97282}.\n• {npcID:52498}. Убей {npcID:53635}, собери {item:70999}. Поднимись по нити на паутину и положи {item:70998} перед {spell:99052}.\n• {npcID:52530}. Собери {item:70994} там, где вылупились птенцы. Когда босс упадёт, положи рядом {item:70995} до срабатывания {spell:99925}.\n\nУ портала в Круге Шипов используй {item:71015}, {item:71008}, {item:71017} и {item:71016}. Пройди внутрь, победи {npcID:53833} и забери {item:69646}.",
            englishText = "Enter {journal:281} through the lowest portal {point:3} for {quest:29194}. Continue to {quest:29234}. In {journal:78} {point:1}, keep the following bosses alive until their foci charge. In each fight combine three matching fragments, drop the focus and pick it up after the ability hits.\n\n• {npcID:53691}. Collect {item:71000} from broken crystal traps. Bring two more players if no traps appear. Drop the {item:71001} in the red circle during {spell:100002}.\n• {npcID:52558}. Collect {item:70997} around the rim. Drop the {item:70996} under his raised foot before {spell:97282}.\n• {npcID:52498}. Kill a {npcID:53635} for {item:70999}. Climb a strand and place the {item:70998} on the upper web before {spell:99052}.\n• {npcID:52530}. Pick up {item:70994} where the eggs hatch. Once she falls, place the {item:70995} beside her before {spell:99925}.\n\nAt the Circle of Thorns portal use the {item:71015}, {item:71008}, {item:71017} and {item:71016}. Go through, defeat {npcID:53833} and take the {item:69646}." },
        { title = "Получи легендарный посох", englishTitle = "Finish the legendary staff", liveProgress = true, account = false, completionStep = { 29312, 29309 },
            text = "Продолжай цепочку до {quest:29270}. Собери с боссов {journal:78:Огненных Просторов} {point:1} 1 000 × {item:69815}. После {quest:29285} возьми {side:Alliance} {quest:29307} или {side:Horde} {quest:29308}. Надень {item:71085} и применяй {spell:101140} к телам боссов. Когда накопишь 250 сущностей, победи {npcID:52409} и забери {item:69848} в центре площадки. На сбор уйдёт несколько недель. Заверши {side:Alliance} {quest:29312} или {side:Horde} {quest:29309}, чтобы получить {item:71086}.",
            englishText = "Continue to {quest:29270} and loot 1,000 × {item:69815} from the bosses of {journal:78} {point:1}. After {quest:29285} accept {side:Alliance} {quest:29307} or {side:Horde} {quest:29308}. Equip the {item:71085} and use {spell:101140} on the bosses' corpses. Once you have 250 essences, defeat {npcID:52409} and collect the {item:69848} in the center of the platform. Allow several weekly resets for these collections. Finish {side:Alliance} {quest:29312} or {side:Horde} {quest:29309} to earn {item:71086}." },
        { title = "Начни сюжет синих драконов", englishTitle = "Start the blue dragonflight story", liveProgress = true, account = false, completionFlag = { id = 72938 },
            text = "На персонаже с {item:71086} найди {quest:72900}. В Вальдраккене его выдаёт {npc:4}. Проверь также Лазурные архивы {point:5}. Если задания нет в обоих местах, включи отслеживание низкоуровневых заданий и пройди основной сюжет Лазурного Простора и Тальдразуса.\n\nНа острове к северо-востоку от Вальдраккена тебя ждёт {npc:6}. Продолжай его цепочку через Хладарру до {quest:72938}.",
            englishText = "On the wielder of {item:71086}, look for {quest:72900} from {npc:4} in Valdrakken. Also check the Azure Archives {point:5}. If neither location offers it, enable trivial quest tracking and finish the main Azure Span and Thaldraszus campaigns.\n\nMeet {npc:6} on the island northeast of Valdrakken. Follow his chain through Coldarra and complete {quest:72938}." },
        { title = "Верни пятерых синих драконов", englishTitle = "Bring the five blue dragons home", liveProgress = true, account = false, completionAll = { 74783, 74335, 73181, 74291, 74356 },
            text = "В Лазурных архивах {npc:5} предлагает {quest:72940}. Выбери на карте место поисков. После каждой поездки возвращайся к карте за следующим направлением. Проверь последние задания всех пяти веток.\n\n• Лес Хрустальной Песни — {quest:74783}.\n• Терамор — {quest:74335}.\n• Пиратская Бухта — {quest:73181}.\n• Нефритовый лес — {quest:74291}.\n• Зимние Ключи — {quest:74356}.",
            englishText = "At the Azure Archives, {npc:5} offers {quest:72940}. Pick a destination on the map and return to it after each trip. Check the last quest in each of the five branches.\n\n• Crystalsong Forest — {quest:74783}.\n• Theramore — {quest:74335}.\n• Booty Bay — {quest:73181}.\n• The Jade Forest — {quest:74291}.\n• Winterspring — {quest:74356}." },
        { title = "Попрощайся с Сенегосом", englishTitle = "Say goodbye to Senegos", liveProgress = true, account = false, completionFlag = { id = 72951 },
            text = "Продолжай общий сюжет в Лазурных архивах {point:5} до {quest:72950}. У озера {npc:7} выдаёт {quest:72951}. Заверши его на владельце {item:71086}, даже если в отряде уже есть достижение {achievement:17773}.",
            englishText = "Continue the reunited flight's story at the Azure Archives {point:5} through {quest:72950}. By the water, {npc:7} offers {quest:72951}. Complete it on the wielder of {item:71086}, even if your Warband already has {achievement:17773}." },
        { title = "Собери песок и вырасти манастебль", englishTitle = "Gather the sand and grow the Manaheart", liveProgress = true, account = false, completionAll = { 73196, 73197, 73198 },
            text = "В Лазурных архивах {npc:5} выдаёт владельцу {item:71086} задание {quest:73196}. Выслушай его и возьми оба следующих задания.\n\nДля {quest:73198} найди в отмеченной области Вактроса на востоке Лазурного Простора маленький {object:386046} на камне среди огненных элементалей. Затем загляни в Зыбучие пески {point:8}. Для {quest:73197} собери с затерянных во времени существ 20 × {item:202703}.\n\nНа острове у западного края равнин Он'ары {point:9} посади {item:203855}. Если на месте дракон, ищи землю под хвостом. Нажми на растение ещё раз и забери {item:203913}. Сдай оба задания в Тальдразусе, где у могилы уже ждёт {npc:10}.",
            englishText = "At the Azure Archives, {npc:5} offers {quest:73196} to the wielder of {item:71086}. Hear him out and take both follow-ups.\n\nFor {quest:73198}, find a tiny {object:386046} on a rock among the fire elementals in the marked part of Vakthros, eastern Azure Span. Stop at the Shifting Sands {point:8} and loot 20 × {item:202703} from Time-Lost creatures for {quest:73197}.\n\nPlant the {item:203855} on the island off the western Ohn'ahran Plains {point:9}. If the dragon is present, look beneath her tail. Click the plant again to collect the {item:203913}. Turn in both quests to {npc:10} at the grave in Thaldraszus." },
        { title = "Синяя рапсодия", englishTitle = "Rhapsody in Blue", liveProgress = true, account = false, completionFlag = { id = 73199 },
            text = "У могилы Таресгосы {npc:10} выдаёт {quest:73199}. Положи на могилу {object:388492}, встань в светящийся круг и запусти ритуал дополнительной кнопкой действия. Награда у Калесгоса — {item:206162}. Теперь этот персонаж может принимать облик дракона через журнал транспорта, даже когда {item:71086} не экипирован.",
            englishText = "Accept {quest:73199} from {npc:10} at Tarecgosa's grave. Place the {object:388492} on the grave, stand in the glowing circle and use the extra action button to start the ritual. Turn the quest in to Kalecgos for the {item:206162}. This character can now take dragon form through the Mount Journal without equipping {item:71086}." },
    },
}
