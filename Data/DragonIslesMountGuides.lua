local _, atlas = ...

-- https://www.wowhead.com/item=192601/loyal-magmammoth
-- https://www.wowhead.com/quest=66419/allegiance-to-one
-- https://www.wowhead.com/npc=198150/tame-magmammoth
do
    local note = atlas.acquisitionNotes[1612]
    note.condition = "Максимальная дружба с {faction:2517:Гневион} и {faction:2518:Сабеллиан}."
    note.englishCondition = "True Friend with {faction:2517:Wrathion} and {faction:2518:Sabellian}."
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
            text = "Открой локальные задания {zone:1978:Драконьих островов}. Если в Обсидиановой цитадели ещё нет {quest:66419:Присяга}, заверши сюжет {zone:2022:Берегов Пробуждения} до задания {quest:65793:Черновой план} включительно. На верхней площадке у трона {point:1} выбери, кому присягнуть на эту неделю. Выполняй местные задания и собирай из частей {item:191264:Собранный обсидиановый ключ}. После недельной сдачи ключа дополнительные ключи принимают {npc:5} и {npc:6}. Достигни максимальной дружбы с {faction:2517:Гневион} и {faction:2518:Сабеллиан}.",
            englishText = "Unlock {zone:1978:Dragon Isles} world quests. If {quest:66419:Allegiance to One} is still missing from the Obsidian Citadel, finish {zone:2022:the Waking Shores} story through {quest:65793:Black Wagon Flight}. Choose a dragon for the week on the upper platform by the throne {point:1}. Complete local quests and combine fragments into a {item:191264:Restored Obsidian Key}. After the weekly key turn-in, bring extra keys to {npc:5} {point:5} or {npc:6} {point:6}. Reach True Friend with both {faction:2517:Wrathion} and {faction:2518:Sabellian}." },
        { title = "Купи сапоги и очки", englishTitle = "Buy the boots and glasses",
            text = "Вернись на верхнюю площадку у Обсидианового трона. {npc:1} продаёт {item:201839:Лавонепроницаемые сапоги из кузни Пустоты}, а {npc:2} — {item:201840:Прочные обсидиановые очки}. Купи оба предмета. Каждый предмет стоит {gold:800}.",
            englishText = "Return to the upper platform by the Obsidian Throne. Buy the {item:201839:Netherforged Lavaproof Boots} from {npc:1} {point:1} and the {item:201840:Sturdy Obsidian Glasses} from {npc:2} {point:2}. Each item costs {gold:800}." },
        { title = "Обменяй покупки на упряжь", englishTitle = "Trade for the harness",
            text = "Иди на восток по верхней площадке к краю стены. {npc:3} {point:3} обменяет сапоги и очки на {item:201837:Упряжь магмонта}.",
            englishText = "Head east along the upper platform toward the battlement. {npc:3} {point:3} trades the boots and glasses for the {item:201837:Magmammoth Harness}." },
        { title = "Оседлай магмамонта", englishTitle = "Ride the magmammoth", completionAchievement = 16736,
            text = "Лети на юго-восток от цитадели. {npc:4} {point:4} стоит между лавовыми озёрами за поваленным деревом. Рядом стоит {npcID:186109:Куалаши-хребтолом}. Убей его, сядь на магмонта и используй {item:201837:Упряжь магмонта} из сумки, пока сидишь верхом. Маунт сразу добавится в коллекцию.",
            englishText = "Fly southeast of the citadel. The {npc:4} {point:4} stands behind a fallen tree between the lava pools. Defeat the {npcID:186109:Qalashi Necksnapper} beside it, click the magmammoth to ride it, then use the {item:201837:Magmammoth Harness} from your bags while mounted. The mount goes straight into your collection." },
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
        npcName = "Первопроходец Джеб", englishNpcName = "Pathfinder Jeb",
        place = "Запретный край", englishPlace = "The Forbidden Reach" },
    { map = 2151, x = .3432, y = .5996, npc = 200566, boss = "Каталогизатор Даэла", englishBoss = "Cataloger Daela",
        npcName = "Каталогизатор Даэла", englishNpcName = "Cataloger Daela",
        place = "Деревня Моркут", englishPlace = "Morqut Village" },
    { map = 2151, x = .292, y = .530, npc = 200041, boss = "Первопроходец Тача", englishBoss = "Pathfinder Tacha",
        npcName = "Первопроходец Тача", englishNpcName = "Pathfinder Tacha" },
}, sections = {
    { title = "Открой Зкерские хранилища", englishTitle = "Unlock the Zskera Vaults", completionFlag = { id = 73159 },
        text = "Если {zone:2151:Запретный край} ещё закрыт, на крыше башни Аспектов в {zone:2112:Вальдраккене} {npc:1} предложит {quest:74381:Скрытое наследие}. Пройди вступление или воспользуйся пропуском, если он доступен.\n\nВ деревне Моркут {npc:2} выдаёт {quest:73160:Когтистая рука помощи}. Лети на юг к месту кораблекрушения {point:3}, спаси разведчиков и собери шесть ящиков с припасами. Вернись к дракомандиру и возьми {quest:73159:Изучение нашего прошлого}. Обогни остров на северо-запад к наземному входу {point:4}.",
        englishText = "If {zone:2151:the Forbidden Reach} is still locked, start {quest:74381:Hidden Legacies} with {npc:1} {point:1} on the roof of the Seat of the Aspects in {zone:2112:Valdrakken}. Finish the intro or take the skip if available.\n\nIn Morqut Village, pick up {quest:73160:Helping Hand and Claw} from {npc:2} {point:2}. Head south to the shipwreck {point:3}, rescue the pathfinders and collect six crates of supplies. Return to {npc:2} for {quest:73159:Exploring Our Past}, then go northwest around the island to the ground-level entrance {point:4}." },
    { title = "Найди реагенты в комнатах", englishTitle = "Find reagents behind the doors",
        text = "У входа {npc:4} выдаёт {quest:72953:Зкерское хранилище Аз}, а {npc:6} — {quest:74294:Незаменимые ключи} на первые 6 × {item:202196:Ключ от Зкерского хранилища}. Чтобы войти, снова поговори с Джебом. Если ключи закончатся, {npc:5} продаёт их за 50 × {currency:2003:Припасы Драконьих островов} за штуку. Ключи также можно найти у редких противников и в сокровищах {zone:2151:Запретного края}.\n\nВнутри зачисти центральный зал, открывай двери (один ключ на дверь) и обыскивай сундуки за ними. Поднимись на второй этаж по паутине. Задание внутри примет {npcID:202218:Первопроходец Джеб}. Для верхних ярусов поищи в открытых комнатах позиционный перемещатель: брось его на нужный балкон и нажми кнопку ещё раз, чтобы перенестись туда. Комнаты и добыча меняются, поэтому при нехватке реагентов возвращайся после недельного сброса. Собирай цепочку на одном персонаже.",
        englishText = "At the entrance, take {quest:72953:Zskera Vault: Az} from {npc:4} and {quest:74294:The Keys You Need} from {npc:6} for the first 6 × {item:202196:Zskera Vault Key}. Speak to Jeb to enter. If you run out, buy keys from {npc:5} {point:5} for 50 × {currency:2003:Dragon Isles Supplies} each or look for them in {zone:2151:Forbidden Reach} treasures and on rare enemies.\n\nClear the central chamber, open doors (one key each), and loot the chests behind them. Climb the web to the second floor and turn in the quest to {npcID:202218:Pathfinder Jeb} inside. Look for a Positional Displacer in the unlocked rooms to reach the upper levels. Throw it onto a balcony, then press the button again to teleport there. The rooms and loot vary. Return after the weekly reset if you are missing reagents, and keep your progress on one character." },
    { title = "Собери мамонта по шагам", englishTitle = "Assemble the mammoth in order", completionMount = 1634,
        text = "Используй первый предмет каждой пары, когда второй лежит в сумке.\n"
            .. "1. {item:204360:Странная застывшая сфера} + {item:204369:Ненужные чешуйки черного дракона}.\n"
            .. "2. {item:204363:Удивительно обычное яйцо} + {item:204371:Капля магии синих драконов}.\n"
            .. "3. {item:204364:Магически трансформированное яйцо} + {item:204375:Негасимые рубиновые угли}.\n"
            .. "4. {item:204366:Яйцо неизвестного зверя} + {item:204372:Крупица бронзовой пыли}.\n"
            .. "5. {item:204367:Спящий древний мамонт} + {item:204374:Брошь изумрудных драконов}.\n"
            .. "После пятой пары получишь {item:192790:Мшистый мамонт}.",
        englishText = "Use the first item in each pair while the second is in your bags.\n"
            .. "1. {item:204360:Strange Petrified Orb} + {item:204369:Scrap of Black Dragonscales}.\n"
            .. "2. {item:204363:Particularly Ordinary Egg} + {item:204371:Drop of Blue Dragon Magic}.\n"
            .. "3. {item:204364:Magically Altered Egg} + {item:204375:Everburning Ruby Coals}.\n"
            .. "4. {item:204366:Egg of Unknown Contents} + {item:204372:Speck of Bronze Dust}.\n"
            .. "5. {item:204367:Sleeping Ancient Mammoth} + {item:204374:Emerald Dragon Brooch}.\n"
            .. "The fifth pair yields the {item:192790:Mossy Mammoth}." },
} }

-- https://worldofwarcraft.blizzard.com/en-gb/news/23934660
-- https://www.wowhead.com/quest=75725/off-to-the-track
-- https://www.wowhead.com/quest=73708/pay-to-play
-- https://www.wowhead.com/quest=73709/favor-on-the-side
-- https://www.wowhead.com/quest=74787/come-snail-away
-- https://www.wowhead.com/quest=75598/snailed-it
atlas.mountGuides[1729] = { spell = 408313, points = {
    { map = 2151, x = .768, y = .382, npc = 200277, boss = "Абиссиан", englishBoss = "Ebyssian",
        npcName = "Абиссиан", englishNpcName = "Ebyssian",
        place = "Запретный край", englishPlace = "The Forbidden Reach" },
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
        text = "Если {zone:2133:пещера Заралек} ещё закрыта, {npc:1} в {zone:2151:Запретном крае} выдаёт {quest:75456:Новости из-под земли}. Пройди вступительную главу до знакомства с Лоаммом. Достигни 7-го уровня известности у фракции {faction:2564:Лоаммские ниффы}.",
        englishText = "If {zone:2133:Zaralek Cavern} is still locked, start {quest:75456:News From Beneath} with {npc:1} {point:1} in {zone:2151:the Forbidden Reach} and follow the opening chapter through your introduction to Loamm. Reach Renown 7 with the {faction:2564:Loamm Niffen}." },
    { title = "Сбежать на бега", englishTitle = "Off to the Track", progressQuest = { id = 75725, point = 2 },
        text = "Возьми {quest:75725:Сбежать на бега} у улитки {npc:2} {point:2} рядом с почтовым ящиком в Лоамме. Задание примет {npc:4} на трассе на юге пещеры.",
        englishText = "Pick up {quest:75725:Off to the Track} from {npc:2} the snail {point:2} near the Loamm mailbox. Turn it in to {npc:4} {point:4} at the racetrack in the south of the cavern." },
    { title = "Плата за игру", englishTitle = "Pay to Play", progressQuest = { id = 73708, point = 3 },
        text = "В Мерцающем Огге {npc:3} выдаёт {quest:73708:Плата за игру}. Собери 4 × {item:205169:Мерцающий гриб} и 4 × {item:204803:Мякоть скрытня-отголоска} в окрестностях и отнеси их ему.",
        englishText = "Take {quest:73708:Pay to Play} from {npc:3} {point:3} in Glimmerogg. Gather 4 × {item:205169:Glimmer Mushroom} and 4 × {item:204803:Echoed Lurker Flesh} nearby, then bring them back to {npc:3}." },
    { title = "Дополнительная услуга", englishTitle = "Favor on the Side", progressQuest = { id = 73709, point = 3 },
        text = "{npc:3} выдаёт {quest:73709:Дополнительная услуга}. Отыщи шестерых нарушителей на площадке игр и сдай задание ему.",
        englishText = "Pick up {quest:73709:Favor on the Side} from {npc:3} {point:3}. Expose six intruders at the games, then turn in the quest to {npc:3}." },
    { title = "Верховая улитка", englishTitle = "Come Snail Away", progressQuest = { id = 74787, point = 4 },
        text = "После заданий Брогга иди на север до гоночной трассы. {npc:4} выдаёт {quest:74787:Верховая улитка}. Рядом стоит {npc:5}, большая фиолетовая улитка. Поговори с ней и сдай задание тренеру.",
        englishText = "After Brogg's quests, head north to the racetrack. Take {quest:74787:Come Snail Away} from {npc:4} {point:4} and speak to the large purple {npc:5} beside her. Turn the quest in to {npc:4}." },
    { title = "Набери 2 800 очков репутации", englishTitle = "Earn 2,800 reputation", completionFriendship = { factionID = 2568, threshold = 2800 },
        text = "{npc:4} выдаёт ежедневное задание на тренировку улитки {npc:5}. Выполняй его. Оно даёт 100 очков репутации {faction:2568:Гонщик Мерцающего Огга}. Можешь дополнительно показывать тренеру подходящих боевых улиток 25-го уровня. Призови улитку рядом с ним и сдай появившееся разовое задание за 100 очков. Всего он принимает до 15 разных улиток.",
        englishText = "Do {npc:4}'s daily {npc:5} training quest {point:4} for 100 {faction:2568:Glimmerogg Racer} reputation. You can also show him eligible level 25 snail battle pets. Summon one beside him and turn in the one-time quest it unlocks for 100 reputation. He accepts up to 15 different snails." },
    { title = "Улитколепно", englishTitle = "Snailed It", progressQuest = { id = 75598, point = 4 },
        text = "На 5-м ранге дружбы (2 800 очков) {npc:4} предложит {quest:75598:Улитколепно}. Выполни задание и используй награду {item:205155:Большой Склизь}.",
        englishText = "At friendship rank 5 (Professional, 2,800 reputation), complete {quest:75598:Snailed It} with {npc:4} {point:4} and use the {item:205155:Big Slick in the City} reward." },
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
    { title = "Незаметный побег", englishTitle = "Sneaking Out", progressQuest = { id = 65901, point = 10 } },
    { title = "Любимый фрукт", englishTitle = "Favorite Fruit", progressQuest = { id = 65907, point = 11 } },
    { title = "Обещания надо выполнять", englishTitle = "A Promise Is A Promise", progressQuest = { id = 65770, point = 11 } },
    { title = "Неожиданное продолжение приключений", englishTitle = "More Adventure Than Expected", progressQuest = { id = 65761, point = 12 } },
    { title = "Приглушенный рокот", englishTitle = "Stealing Its Thunder", progressQuest = { id = 65711, point = 13 } },
    { title = "Скрытное проникновение", englishTitle = "Sneaking In", progressQuest = { id = 66676, point = 14 } },
    { title = "Шепот ветра", englishTitle = "A Whispering Breeze", progressQuest = { id = 72512, point = 6 } },
}, sections = {
    { title = "Открой цепочку Яши", englishTitle = "Unlock Lizi’s quests", completionFlag = { id = 71196 },
        text = "Если у тебя уже есть {item:192799:Поводья Яши}, переходи к известности. Иначе достигни 9-го уровня известности у маруукских кентавров. В Марукае на {zone:2023:Равнинах Он'ары} {npc:1} выдаёт {quest:65906:Недовольная посвященная}, если задание доступно. {npc:2} ждёт у источников. Пройди её историю от {quest:65901:Незаметный побег} до {quest:66676:Скрытное проникновение} включительно.",
        englishText = "If you already have {item:192799:Lizi's Reins}, skip to the renown step. Otherwise, reach Maruuk Centaur Renown 9. Pick up {quest:65906:A Disgruntled Initiate} from {npc:1} in Maruukai on the {zone:2023:Ohn'ahran Plains} {point:1} if available. Follow {npc:2}’s story from {quest:65901:Sneaking Out} through {quest:66676:Sneaking In}." },
    { title = "Приручи Яшу за пять дней", englishTitle = "Care for Lizi over five days", completionFlag = { id = 71209 },
        text = "{npc:2} выдаёт {quest:71196:Приручение громоспина}. После каждого ежедневного сброса возвращайся за следующим заданием. На каждую сдачу приготовь 150 × {currency:2003:Припасы Драконьих островов}. По дням нужны 20 × {item:192615:Светящаяся жидкость}, 20 × {item:192658:Богатый клетчаткой лист}, 10 × {item:194966:Тысячезубая пиранья} и 20 × {item:192636:Мохнатая шкура горного зверя}. На пятый день {npc:3} ждёт севернее {point:3}. {npc:4} продаёт {item:200598:Зеленый карри Мелуун}. Принеси карри, затем сдай {quest:71209:Дитя равнин}.",
        englishText = "Start {quest:71196:To Tame a Thunderspine} with {npc:2} {point:2}, then return for the next quest after each daily reset. Bring 150 × {currency:2003:Dragon Isles Supplies} for each turn-in. In order, bring 20 × {item:192615:Fluorescent Fluid}, 20 × {item:192658:High-Fiber Leaf}, 10 × {item:194966:Thousandbite Piranha} and 20 × {item:192636:Woolly Mountain Pelt}. On day five, find {npc:3} north of the springs {point:3}. Get {item:200598:Meluun's Green Curry} from {npc:4} {point:4}, then turn in {quest:71209:Beast of the Plains}." },
    { title = "Заслужи высочайшую честь", englishTitle = "Earn the Highest Honor", completionFlag = { id = 71091 },
        text = "Достигни 25-го уровня известности у маруукских кентавров. В главном шатре Марукая поднимись на верхний этаж. Там {npc:9} выдаёт {quest:71091:Высочайшая честь}. Выполни это задание.",
        englishText = "Reach Maruuk Centaur Renown 25. Go upstairs in the main tent at Maruukai {point:9} and complete {quest:71091:The Highest Honor} with {npc:9}." },
    { title = "Собери три дара", englishTitle = "Gather the three offerings",
        text = "{npcID:188438:Хан Балакар} — последний босс подземелья «{zone:2093:Наступление клана Нокхуд}». Добудь с него 3 × {item:201929:Украденное дыхание Он'ары}. У алхимика или на аукционе возьми {item:191507:Благовония торжества} третьего качества. {npc:5} продаёт {item:201323:Сущность пробуждения} за 50 × {currency:2003:Припасы Драконьих островов} и 1 × {item:194562:Несвоевременный песок}. Песок продаётся на аукционе и добывается с элементалей {point:8}. Сохрани сущность в сумке до сдачи.",
        englishText = "Loot 3 × {item:201929:Stolen Breath of Ohn'ahra} from {npcID:188438:Balakar Khan}, the final boss of {zone:2093:The Nokhud Offensive}. Buy rank-three {item:191507:Exultant Incense} from an alchemist or the auction house. Buy {item:201323:Essence of Awakening} from {npc:5} {point:5} for 50 × {currency:2003:Dragon Isles Supplies} and 1 × {item:194562:Occasional Sand}. Buy the sand or loot it from sand elementals {point:8}. Keep the essence in your bags for the turn-in." },
    { title = "Отнеси дары Он'аре", englishTitle = "Bring the offerings to Ohn’ahra", completionFlag = { id = 72512 },
        text = "Вернись с дарами к источникам. {npc:6} выдаст {quest:72512:Шепот ветра}. Лети к насесту на севере равнин, где {npc:7} примет задание и выдаст маунта.",
        englishText = "Bring the offerings to {npc:6} by the springs {point:6} and accept {quest:72512:A Whispering Breeze}. Fly north to Ohn’ahra’s Roost {point:7} and turn the quest in to {npc:7} herself for the mount." },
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
        text = "Если {item:202042:Водяные очки} уже есть среди игрушек, отправляйся в бар. Иначе лови рыбу на {zone:1978:Драконьих островах} или охоться с гарпуном у рыболовных лунок ради монет. {npc:1} ждёт в пещере. Принеси ему 1 × {item:199340:Золотая монета островов}. Он меняет 15 × {item:199338:Медная монета островов} на 1 × {item:199339:Серебряная монета островов}, а 5 серебряных — на 1 × {item:199340:Золотая монета островов}. Купи {item:202102:Безупречный мешок сокровищ рогоплава}, открой и изучи очки.",
        englishText = "If {item:202042:Aquatic Shades} are already in your Toy Box, go straight to the bar. Otherwise fish on the {zone:1978:Dragon Isles} or harpoon lunkers at fishing holes for coins. Take one {item:199340:Gold Coin of the Isles} to {npc:1} in his cave {point:1}. He trades 15 × {item:199338:Copper Coin of the Isles} for 1 × {item:199339:Silver Coin of the Isles}, and five silver for 1 × {item:199340:Gold Coin of the Isles}. Buy the {item:202102:Immaculate Sac of Swog Treasures}, open it and learn the toy." },
    { title = "Дождись конца танца", englishTitle = "Finish the dance", completionFlag = { id = 72676 },
        text = "Нырни к подводному бару {point:2} на {zone:2022:Берегах Пробуждения}. Надень {item:202042:Водяные очки} и встань на танцпол. Дождись окончания пятиминутного танца. Ты очнёшься в Шипящем гроте {point:3}. Подбери {item:202061:Пустой бочонок для рыбы} рядом с собой.",
        englishText = "Dive to the underwater bar {point:2} on {zone:2022:the Waking Shores}. Put on the {item:202042:Aquatic Shades} and step onto the dance floor. Stay until the five-minute dance buff expires. You wake in the Hissing Grotto {point:3} and find the {item:202061:Empty Fish Barrel} beside you. Pick it up." },
    { title = "Искара · 100 рыб", englishTitle = "Iskaara · 100 fish",
        text = "На берегу Искары {point:4} закинь удочку в открытую воду. Налови 100 × {item:202072:Рыба-ропак} и сложи улов в {item:202061:Пустой бочонок для рыбы}. Только после этого отправляйся за карпом.",
        englishText = "Cast into open water off Iskaara {point:4}. Catch 100 × {item:202072:Frigid Floe Fish} and use the {item:202061:Empty Fish Barrel} to pack them before moving on to the carp." },
    { title = "Обсидиановая цитадель · 25 карпов", englishTitle = "Obsidian Citadel · 25 carp",
        text = "Лови в лаве у цитадели {point:5}, пока не соберёшь 25 × {item:202073:Бедокарп}. Используй {item:202066:Наполовину заполненная бочка для рыбы}, чтобы сложить в неё карпов.",
        englishText = "Fish the lava around the citadel {point:5} until you have 25 × {item:202073:Calamitous Carp}. Use the {item:202066:Half-Filled Fish Barrel} to pack them." },
    { title = "Академия Алгет'ар · рыбцарь", englishTitle = "Algeth’ar Academy · Kingfin", completionFlag = { id = 72808 },
        text = "В {zone:2025:Тальдразусе} спустись к пристани под академией {point:6}. Оставайся в открытом мире. Поймай {item:202074:Рыбцарь, премудрый сом} и используй {item:202068:Полный бочонок с рыбой}.",
        englishText = "In {zone:2025:Thaldraszus}, go down to the dock below the academy {point:6}. Stay outside the instance. Catch {item:202074:Kingfin, the Wise Whiskerfish} and use the {item:202068:Brimming Fish Barrel}." },
    { title = "Путь к сердцу Отто", englishTitle = "The Way to an Otto's Heart", completionFlag = { id = 72738, point = 3 },
        text = "Вернись в Шипящий грот {point:3}. Поставь {item:202069:Переполненный бочонок с рыбой} туда, где лежала пустая бочка. Когда появится {npc:3}, выполни {quest:72738:Путь к сердцу Отто} и забери награду.",
        englishText = "Return to the Hissing Grotto {point:3}. Place the {item:202069:Overflowing Fish Barrel} where you found the empty one. When {npc:3} appears, complete {quest:72738:The Way to an Otto's Heart} for the mount." },
} }
