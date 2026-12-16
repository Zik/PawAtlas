local _, atlas = ...

-- https://worldofwarcraft.blizzard.com/en-us/news/20732233/riddle-me-this-an-inside-look-at-the-riddle-of-the-mind-seekers
-- https://www.wowhead.com/guide/riddlers-mind-worm-secret-mount
-- https://warcraft-secrets.com/guides/riddlers-mind-worm
-- https://lostwow.com/RiddlersMindWorm.shtml (Firelands entrance)
-- https://www.wowhead.com/guide/dungeon-and-raid-entrances-8974 (Caverns of Time entrance)
-- https://www.curseforge.com/wow/addons/secretchecklist/files/7808252 (Westfall chest tracking flag)
atlas.mountGuides[947] = { spell = 243025,
    points = {
        { map = 627, x = .4883, y = .4208, boss = "Страница 9", englishBoss = "Page 9" },
        { map = 47, x = .492, y = .340, boss = "Страница 78", englishBoss = "Page 78" },
        { map = 198, x = .478, y = .777, boss = "Вход в Огненные Просторы", englishBoss = "Firelands entrance" },
        { map = 249, x = .704, y = .780, boss = "Страница 655", englishBoss = "Page 655" },
        { map = 390, x = .740, y = .420, boss = "Вход в Осаду Оргриммара", englishBoss = "Siege of Orgrimmar entrance" },
        { map = 71, x = .650, y = .500, boss = "Вход в Пещеры Времени", englishBoss = "Caverns of Time entrance" },
        { map = 379, x = .3464, y = .5088, boss = "Страница 2351", englishBoss = "Page 2351" },
        { map = 249, x = .764, y = .536, boss = "Страница 5555", englishBoss = "Page 5555" },
        { map = 52, x = .304, y = .274, boss = "Дар искателей разума", englishBoss = "Gift of the Mind-Seekers", place = "Западный Край", englishPlace = "Westfall" },
    },
    sections = {
        { title = "Даларан · страница 9", englishTitle = "Dalaran · Page 9", completionFlag = { id = 45470 },
            text = "Читай восемь страниц по порядку одним персонажем. Следующая появится после прочтения предыдущей. Начни в {zone:627:Даларане Расколотых островов}. {object:148502} лежит на книжной полке на первом этаже таверны «Приют фокусника» {point:1}.",
            englishText = "Read all eight pages in order on one character. Each page becomes available after you read the previous one. Start in {zone:627:Broken Isles Dalaran}. {object:148502} is on a bookshelf on the ground floor of the Legerdemain Lounge {point:1}." },
        { title = "Сумеречный лес · страница 78", englishTitle = "Duskwood · Page 78", completionFlag = { id = 47207 },
            text = "Ищи {object:209270} на скамье у лунного колодца в Сумеречной роще в {zone:47:Сумеречном лесу} {point:2}.",
            englishText = "Find {object:209270} on a bench by the moonwell in the Twilight Grove in {zone:47} {point:2}." },
        { title = "Огненные Просторы · страница 161", englishTitle = "Firelands · Page 161", completionFlag = { id = 47208 },
            text = "Войди в {journal:78} на {zone:198:горе Хиджал} {point:3}. Пройди к площадке, где появляется {npcID:52409}, и прочитай {object:245216} на левом краю площадки рядом с жаровней.",
            englishText = "Enter {journal:78} on {zone:198} {point:3}. Reach {npcID:52409}’s platform and read {object:245216} on its left edge near a brazier." },
        { title = "Ульдум · страница 655", englishTitle = "Uldum · Page 655", completionFlag = { id = 47209 },
            text = "Если в Ульдуме идёт вторжение, попроси {npcID:162419} в Рамкахене показать {zone:249} времён Катаклизма. Прочитай {object:251564} между двумя маленькими пальмами к юго-востоку от Затерянного города Тол'вир {point:4}.",
            englishText = "If Uldum is under assault, ask {npcID:162419} in Ramkahen to show you Cataclysm-era {zone:249}. Find {object:251564} between two small palm trees southeast of the Lost City of the Tol’vir {point:4}." },
        { title = "Осада Оргриммара · страница 845", englishTitle = "Siege of Orgrimmar · Page 845", completionFlag = { id = 47210 },
            text = "Войди в {journal:369:Осаду Оргриммара} у дворца Могу'шан в {zone:390:Вечноцветущем доле} {point:5}. В фазе вторжения вход находится под водой. {npcID:163463} на балконе дворца может вернуть прежнюю фазу. Пройди до зала {npcID:71734}. {object:220821} лежит в юго-западном углу по карте зала. Свиток пропуска у входа ведёт сразу на бой, где ждёт {npcID:71865}, поэтому иди через первых боссов.",
            englishText = "Enter {journal:369} by Mogu’shan Palace in the {zone:390} {point:5}. The entrance is underwater in the assault phase. {npcID:163463} on the palace balcony can restore the earlier phase. Reach the {npcID:71734}’s room. {object:220821} is in the southwest corner on the room map. Go through the first bosses, since the scroll at the entrance skips straight to {npcID:71865}." },
        { title = "Источник Вечности · страница 1127", englishTitle = "Well of Eternity · Page 1127", completionFlag = { id = 47211 },
            text = "Спустись в Пещеры Времени в {zone:71:Танарисе} {point:6} и войди в самый западный портал подземелий. В {zone:398:Источнике Вечности} заверши бой, в котором тебя ждёт {npcID:54853}, и перенесись на бронзовом драконе к Источнику. {object:220820} лежит справа у подножия первой лестницы к воде.",
            englishText = "Descend into the Caverns of Time in {zone:71} {point:6} and take the westernmost dungeon portal. In {zone:398}, finish {npcID:54853}’s encounter and ride the bronze dragon to the Well. {object:220820} is at the right end of the first staircase down to the water." },
        { title = "Вершина Кунь-Лай · страница 2351", englishTitle = "Kun-Lai Summit · Page 2351", completionFlag = { id = 47212 },
            text = "Найди {object:19023} у основания крайней левой статуи тигра снаружи монастыря Шадо-Пан на {zone:379:Вершине Кунь-Лай} {point:7}.",
            englishText = "Find {object:19023} at the base of the leftmost tiger statue outside Shado-Pan Monastery in {zone:379} {point:7}." },
        { title = "Ульдум · страница 5555", englishTitle = "Uldum · Page 5555", completionFlag = { id = 47213 },
            text = "Вернись в {zone:249} времён Катаклизма. {object:244678} лежит у основания второй слева статуи хранителя у Чертогов Созидания {point:8}.",
            englishText = "Return to Cataclysm-era {zone:249}. {object:244678} is at the foot of the second watcher statue from the left near the Halls of Origination {point:8}." },
        { title = "Западный Край · сундук", englishTitle = "Westfall · The chest", completionFlag = { id = 47214 },
            text = "После восьмой страницы открой {object:269830} среди обломков корабля на западном берегу {zone:52:Западного Края} {point:9}. Внутри лежит {item:147835}.",
            englishText = "After reading all eight pages, open the {object:269830} among the wreckage on {zone:52}’s western shore {point:9}. It contains {item:147835}." },
    },
}

-- https://worldofwarcraft.blizzard.com/en-us/news/21115833/riddle-me-this-decrypting-the-lucid-nightmare
-- https://www.wowhead.com/guide/lucid-nightmare-secret-mount
-- https://warcraft-secrets.com/guides/lucid-nightmare
-- https://lostwow.com/LucidNightmare.shtml (crypt directions)
local scrapyardLights = "1, 20 > 8–13\n2, 19 > 5, 8–13, 16\n3, 18 > 4–6, 8–13, 15–17\n4, 6, 15, 17 > 3–18\n5, 16 > 2–19\n7, 14 > 4–17\n8–13 > 1–20"
atlas.mountGuides[961] = { spell = 247402,
    points = {
        { map = 627, x = .485, y = .575, boss = "Диковины и редкости", englishBoss = "Curiosities & Moore" },
        { map = 120, x = .412, y = .217, boss = "Вход в Ульдуар", englishBoss = "Ulduar entrance" },
        { map = 327, x = .468, y = .075, boss = "Вход в храм Ан'Киража", englishBoss = "Temple of Ahn’Qiraj entrance", place = "Ан'Кираж: Павшее Королевство", englishPlace = "Ahn’Qiraj: The Fallen Kingdom" },
        { map = 207, x = .583, y = .255, boss = "Вход в Гремящие глубины", englishBoss = "Crumbling Depths entrance" },
        { map = 207, x = .638, y = .225, boss = "Тёмный разлом", englishBoss = "Dark Fissure" },
        { map = 27, x = .310, y = .374, boss = "Вход в Гномреган", englishBoss = "Gnomeregan entrance" },
        { map = 50, x = .368, y = .510, boss = "Телепорт в Гномреган", englishBoss = "Gnomeregan teleporter" },
        { map = 641, x = .665, y = .365, boss = "Дом с кошмарной опухолью", englishBoss = "Nightmare Tumor house", place = "Валь'шара", englishPlace = "Val’sharah" },
        { map = 379, x = .533, y = .493, boss = "Вход в Гробницу Секретов", englishBoss = "Tomb of Secrets entrance" },
        { map = 379, x = .528, y = .521, boss = "Урна", englishBoss = "Urn" },
        { map = 42, x = .398, y = .736, boss = "Вход в Забытый склеп", englishBoss = "Forgotten Crypt entrance" },
    },
    sections = {
        { title = "Даларан · первая записка", englishTitle = "Dalaran · First note", completionFlag = { id = 47826 },
            text = "В {zone:627:Даларане Расколотых островов} войди в лавку «Диковины и редкости» {point:1}. Поднимись по лестнице и прочитай {object:270855} на столе рядом с книжной полкой. На каждом этапе нажимай на появившуюся записку перед уходом. Для этапа в {zone:207} заранее купи или изготовь {item:10025}.",
            englishText = "Enter Curiosities & Moore in {zone:627:Broken Isles Dalaran} {point:1}. Go upstairs and read the {object:270855} on the table beside the bookshelf. Click each new note before leaving its puzzle. Buy or craft a {item:10025} ahead of the {zone:207} step." },
        { title = "Ульдуар · огни на свалке", englishTitle = "Ulduar · Scrapyard lights", completionFlag = { id = 47837 },
            text = "Войди в {journal:759} на {zone:120:Грозовой гряде} {point:2}. Тебя ждут два босса: {npcID:33113} и {npcID:33293}. Победи обоих, затем дёрни {object:187562} в северо-западном углу свалки. На поле 20 × 20 нумеруй ряды сверху вниз и столбцы слева направо от 1 до 20. Слева указаны ряды, справа — столбцы, которые нужно зажечь.\n\n" .. scrapyardLights .. "\n\nКогда огни исчезнут, прочитай {object:272039} в центре поля.",
            englishText = "Enter {journal:759} in {zone:120:the Storm Peaks} {point:2}. Defeat {npcID:33113} and {npcID:33293}, then pull the {object:187562} in the scrapyard’s northwest corner. On the 20 × 20 grid, number rows from top to bottom and columns from left to right. Rows are on the left and the columns to light are on the right.\n\n" .. scrapyardLights .. "\n\nWhen the lights disappear, read the {object:272039} at the centre." },
        { title = "Храм Ан'Киража · личинка", englishTitle = "Temple of Ahn’Qiraj · Mind Larva", completionFlag = { id = 47841 },
            text = "Войди в рейд {journal:744} {point:3} и пройди до зала, где находится {npcID:15727}. Перед его залом сверни в проход к трём драконам и поднимись по лестнице за ними. Нажми на объект {object:272046} на алтаре и собери пять мозгов в ряд по горизонтали или вертикали. После победы прочитай {object:272061} справа от личинки.",
            englishText = "Enter {journal:744} {point:3} and clear the raid as far as {npcID:15727}’s room. Take the side passage to the three dragons just before his room and go upstairs behind them. Click the {object:272046} on the altar and make a horizontal or vertical line of five brains. Read the {object:272061} to the larva’s right after winning." },
        { title = "Подземье · череп на стуле", englishTitle = "Deepholm · Skull on the chair", completionFlag = { id = 47850 },
            text = "Войди в пещеру {zone:729} {point:4}. Обойди гигантского червя и найди {object:290822} за камнем {point:5}. Надень {item:10025}, которая создаётся по {item:10463}, и подтверди спуск. Внизу нажми на {object:272163} на стуле и прочитай {object:272165}. Для выхода используй камень возвращения или портал.",
            englishText = "Enter the {zone:729} {point:4}. Pass the giant gyreworm and find the {object:290822} behind a rock {point:5}. Equip a {item:10025}, crafted using {item:10463}, and confirm the drop. Click the {object:272163} on the chair and read the {object:272165}. Leave using a Hearthstone or a portal." },
        { title = "Гномреган · числовые пульты", englishTitle = "Gnomeregan · Numerical consoles", completionFlag = { id = 47852 },
            text = "Войди в {journal:231} через {zone:27} {point:6}. {side:Horde} Есть и другой путь через телепорт в лагере Гром'гол {point:7}. Из зала, где находится {npcID:7079}, иди длинным проходом к пусковой площадке. Спрыгни на нижний уровень и найди десять пультов в конце юго-восточного коридора. Выставь слева направо 1 2 2 2 1 7 6 5 9 7 и прочитай {object:272172}.",
            englishText = "Enter {journal:231} from {zone:27} {point:6}. {side:Horde} You can also take the teleporter in Grom’gol Base Camp {point:7}. From {npcID:7079}’s room, take the long corridor to the Launch Bay. Drop to the lower level and find the ten consoles at the end of the southeast corridor. Set them left to right to 1 2 2 2 1 7 6 5 9 7 and read the {object:272172}." },
        { title = "Валь'шара · линии Кошмара", englishTitle = "Val’sharah · Nightmare lines", completionFlag = { id = 47863 },
            text = "Зайди в дом с фиолетовой крышей неподалёку от входа в Чащу Тёмного Сердца {point:8}. Нажми на {object:272173} слева от входа. Нажимай на два глаза, чтобы поменять их местами. Распутывай линии от краёв к центру, пока все не станут синими. Прочитай {object:272181} под опухолью.",
            englishText = "Enter the purple-roofed house near Darkheart Thicket {point:8}. Click the {object:272173} to the left of the door. Click two eyes to swap their positions. Untangle the lines from the outside in until every line turns blue. Read the {object:272181} below the tumor." },
        { title = "Вершина Кунь-Лай · Бесконечные залы", englishTitle = "Kun-Lai Summit · Endless Halls", completionFlag = { id = 47881 },
            text = "Войди в Гробницу Секретов на {zone:379:Вершине Кунь-Лай} {point:9}, пройди к объекту {object:272249} у статуи {point:10} и подтверди вход в лабиринт. Найди пять цветных сфер и доставь каждую к руне того же цвета. Можно нести одну сферу за раз. Рисуй карту проходов и отмечай сферы и руны. Края лабиринта соединяются со смещением, а одна из комнат переносит в другое место. После пятой пары пройди через любой выход и прочитай {object:272220} в последнем зале.",
            englishText = "Enter the Tomb of Secrets in {zone:379} {point:9}, find the {object:272249} by the statue {point:10}, and confirm entry to the maze. Find five coloured orbs and carry each one to the matching rune. You can carry one orb at a time. Map the exits and mark orbs and runes as you go. The maze wraps around with an offset, and one room teleports you elsewhere. After matching all five pairs, take any exit and read the {object:272220} in the final room." },
        { title = "Перевал Мертвого Ветра · Забытый склеп", englishTitle = "Deadwind Pass · Forgotten Crypt", completionFlag = { id = 47885 },
            text = "Войди в склеп за Каражаном на {zone:42:Перевале Мертвого Ветра} {point:11}. Пройди прямо мимо гроба, в следующем зале держись правой стены до широкого прохода, затем иди налево вдоль стены с костями. У зелёной воды нырни, развернись и проплыви через низкую арку под цепями. Дальше иди мимо наклонной колонны в зал с грудой костей. Сундук {object:272270} с {item:151623} стоит на вершине груды.",
            englishText = "Enter the crypt behind Karazhan in {zone:42} {point:11}. Go straight past the coffin, keep right in the next room to the wide opening, then turn left along the bone-lined wall. Dive into the green water, turn around, and swim through the low arch beneath the chains. Continue past the leaning pillar to the room with a heap of bones. Climb it and loot {item:151623} from {object:272270}." },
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
        { map = 2112, x = .476, y = .482, npc = 206864, displayID = 113479, npcName = "Оберегательница Катос", englishNpcName = "Preservationist Kathos", boss = "Таверна «Жареный барашек»", englishBoss = "The Roasted Ram" },
        { map = 2022, x = .566, y = .203, boss = "Древний рычаг", englishBoss = "Ancient Lever" },
        { map = 2022, x = .577, y = .238, boss = "Древний рычаг", englishBoss = "Ancient Lever" },
        { map = 2022, x = .571, y = .256, boss = "Древний рычаг", englishBoss = "Ancient Lever" },
        { map = 2022, x = .546, y = .204, boss = "Факел Пиррета", englishBoss = "Torch of Pyrreth" },
        { map = 210, x = .594, y = .790, npc = 210398, displayID = 111976, npcName = "Страж тайн", englishNpcName = "Enigma Ward", boss = "Жаровни на острове Жагуаро", englishBoss = "Jaguero Isle braziers" },
        { map = 77, x = .501, y = .262, boss = "Второй усилитель", englishBoss = "Second Booster Part" },
        { map = 17, x = .5484, y = .5217, boss = "Третий усилитель", englishBoss = "Third Booster Part" },
        { map = 2112, x = .3642, y = .6220, boss = "Усиленная чародейская кузня", englishBoss = "Empowered Arcane Forge" },
        { map = 71, x = .620, y = .515, boss = "Исторические рассказы", englishBoss = "Historic Tales" },
        { map = 71, x = .621, y = .518, boss = "Рыжий волос", englishBoss = "Red Hair" },
        { map = 71, x = .640, y = .517, boss = "Улика у вульперы", englishBoss = "Vulpera clue" },
        { map = 71, x = .637, y = .480, boss = "Странный факел", englishBoss = "Strange Torch" },
        { map = 71, x = .373, y = .789, boss = "Жаровня у Руин Ульдума", englishBoss = "Brazier at the Ruins of Uldum" },
        { map = 71, x = .630, y = .502, npc = 226683, displayID = 120920, npcName = "Аликс", englishNpcName = "Alyx", boss = "Праздничный павильон", englishBoss = "Celebration Pavilion" },
        { map = 71, x = .632, y = .524, npc = 226684, displayID = 120921, npcName = "Мару", englishNpcName = "Maru", boss = "У курицы Лироя", englishBoss = "By Leeroy’s chicken" },
        { map = 71, x = .351, y = .782, boss = "Вход в руины", englishBoss = "Ruins entrance" },
        { map = 2112, x = .474, y = .466, npc = 185562, displayID = 106448, npcName = "Титрис", englishNpcName = "Tithris", boss = "Таверна «Жареный барашек»", englishBoss = "The Roasted Ram" },
        { map = 71, x = .632, y = .522, npc = 158192, displayID = 57227, npcName = "Лирой Дженкинс", englishNpcName = "Leeroy Jenkins", boss = "Куриная лавка", englishBoss = "Chicken stall" },
    },
    questRoutes = {
        entry = "questProgress", toy = { item = 208092, quality = 3, name = "Факел Пиррета", englishName = "Torch of Pyrreth",
            icon = "Interface\\Icons\\inv_misc_1h_torchbearersflame_b_01_blue" },
        branches = {
            { name = "Тайны Азерота", englishName = "Secrets of Azeroth", rewardQuest = atlas.acquisitionNotes[1813].quest },
            { name = "Юбилей в Танарисе", englishName = "Anniversary in Tanaris", rewardQuest = {
                id = 84393, account = true, name = "Палка-искалка", englishName = "Da Stick of Revealing" } },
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
        { title = "Факел · способ 1: Тайны Азерота", englishTitle = "Torch · option 1: Secrets of Azeroth", completionFlag = { id = 77282, account = true },
            text = "Если {item:208092} уже есть в коллекции, переходи к усилителям. В таверне {zone:2112:Вальдраккена} {npc:18} выдаёт {quest:77281}. В Обсерватории Хранительницы Жизни на {zone:2022:Берегах Пробуждения} дёрни {object:405510} {point:2}, {object:405511} {point:3} и {object:405512} {point:4}. Подбери {object:405513} {point:5}, возьми {quest:77282} и вернись с находкой в таверну. Там {npc:1} выдаст игрушку.",
            englishText = "If you already own {item:208092}, go straight to the boosters. Take {quest:77281} from {npc:18} at the {zone:2112} inn {point:18}. At the Life-Binder Conservatory in {zone:2022:the Waking Shores}, pull {object:405510} {point:2}, {object:405511} {point:3} and {object:405512} {point:4}. Pick up the {object:405513} {point:5}, accept {quest:77282} and return it to {npc:1} at the inn {point:1} to receive the toy." },
        { title = "Факел · способ 2: юбилей в Танарисе", englishTitle = "Torch · option 2: Anniversary in Tanaris", completionFlag = { id = 84393, account = true },
            text = "Во время юбилейного события с заданиями для гостей факел можно получить в {zone:71:Танарисе}. В праздничном павильоне {npc:15} выдаёт {quest:84143}. Затем найди {npc:16} рядом с прилавком, где {npc:19} продаёт курицу. В задании {quest:84144} найди четыре улики с помощью идола {point:10}, {point:11}, {point:12} и {point:13}. Выполни {quest:84419}, затем в задании {quest:84393} иди туда, куда направляется {npc:16} и примени особую кнопку возле жаровни {point:14}. За задание дают {item:208092}.",
            englishText = "When Anniversary Guest Relations is active, you can earn the torch in {zone:71}. Take {quest:84143} from {npc:15} at the Celebration Pavilion {point:15} and find {npc:16} by the chicken stall run by {npc:19}. In {quest:84144}, use the idol to uncover four clues {point:10}, {point:11}, {point:12} and {point:13}. Finish {quest:84419}, then follow {npc:16} during {quest:84393} and use the extra action button at the brazier {point:14}. The quest rewards {item:208092}." },
        { title = "Первый усилитель · остров Жагуаро", englishTitle = "First Booster Part · Jaguero Isle", completionFlag = { id = 78098 },
            text = "Доберись до трёх жаровен на острове Жагуаро {point:6}. Для призыва трое игроков с {item:208092} встают по одному у каждой жаровни и зажигают их одновременно. Появится {npc:6}. Победи его и забери {item:208984}.",
            englishText = "Find the three braziers on Jaguero Isle {point:6}. To summon the guardian, three players with {item:208092} each stand at a different brazier and light them together. Defeat the {npc:6} and loot the {item:208984}." },
        { title = "Второй усилитель · Осквернённый лес", englishTitle = "Second Booster Part · Felwood", completionFlag = { id = 78099 },
            text = "Лети к озеру в Железнолесье {point:7}. Подбери с земли деталь Мимирона, чтобы получить {item:209781}. Этот этап можно пройти одному.",
            englishText = "Fly to the lake in Irontree Woods {point:7}. Loot Mimiron’s part on the ground to obtain the {item:209781}. You can do this step solo." },
        { title = "Третий усилитель · Тёмный портал", englishTitle = "Third Booster Part · The Dark Portal", completionFlag = { id = 78100 },
            text = "В {zone:17:Выжженных землях} найди деталь на ступенях Тёмного портала {point:8}. Забери {item:209055} вне боя. Если пушки Легиона прерывают сбор, уничтожь обе. Можно зависнуть на летающем маунте над деталью или попросить других игроков отвлечь противников.",
            englishText = "Find the part on the Dark Portal steps in the {zone:17} {point:8}. Loot the {item:209055} while out of combat. Destroy both Legion cannons if they interrupt you. You can hover above the part on a flying mount or have other players keep enemies busy." },
        { title = "Сборка · Вальдраккен", englishTitle = "Assembly · Valdrakken", completionMount = 1813,
            text = "Принеси {item:208984}, {item:209781} и {item:209055} к усиленной чародейской кузне на Ремесленном рынке {zone:2112:Вальдраккена} {point:9}. Используй любую из трёх деталей у кузни, чтобы получить {item:210022}. Кузня уже заряжена. Зарядка кузни в общем событии была условием временного великого подвига.",
            englishText = "Bring the {item:208984}, {item:209781} and {item:209055} to the Empowered Arcane Forge at {zone:2112}’s Artisan’s Market {point:9}. Use any booster near the forge to create {item:210022}. The forge is already empowered. Charging it during the community event was required for the limited-time Feat of Strength." },
    },
}

-- The route lists use the same coordinate links as the individual guide steps.
local function addSearchRoutes(guide, map, place, englishPlace, target, englishTarget, groups)
    for _, group in ipairs(groups) do
        local links = {}
        for _, coordinates in ipairs(group.coordinates) do
            local index = #guide.points + 1
            guide.points[index] = {
                map = map, x = coordinates[1], y = coordinates[2],
                place = place, englishPlace = englishPlace, boss = target, englishBoss = englishTarget,
            }
            links[#links + 1] = ("{point:%d}"):format(index)
        end
        local markers = table.concat(links, "    ")
        guide.sections[#guide.sections + 1] = {
            key = group.key, title = group.title, englishTitle = group.englishTitle,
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
                npcName = "Зидорми", englishNpcName = "Zidormi", place = "Рамкахен", englishPlace = "Ramkahen" },
            { map = 69, x = .690, y = .730, approximate = true, npc = 50245, displayID = 33949,
                npcName = "Дормус Погонщик Верблюдов", englishNpcName = "Dormus the Camel-Hoarder" },
        },
        sections = {
            { key = "cataclysm-uldum", title = "Переключи фазу Ульдума", englishTitle = "Switch to Cataclysm Uldum",
                text = "Фигурки появляются в {zone:249:Ульдуме} времён Катаклизма. Если видишь вторжения Н'Зота, поговори с {npc:1} в Рамкахене и попроси показать прошлое. Точки ниже открываются на карте старого Ульдума.",
                englishText = "Figurines spawn in the Cataclysm version of {zone:249}. If you see N'Zoth's assaults, speak to {npc:1} in Ramkahen and ask to see the past. The route points below use the original Uldum map." },
            { key = "figurines", title = "Найди настоящую фигурку", englishTitle = "Find the real figurine",
                text = "Облети точки из списков ниже и нажми на найденную фигурку. Обе выглядят одинаково и появляются в одних и тех же местах.\nНастоящая {npcID:50409} (ID 50409) перенесёт тебя в Фералас к Дормусу.\nЛожная {npcID:50410} (ID 50410) рассыплется, и ты получишь {item:67444}.\nЕсли нашёл ложную, отметь время. Следующая фигурка в этой фазе обычно появляется через 2–8 часов.",
                englishText = "Check the points below and click the figurine you find. Both look identical and share the same spawn points.\nThe real {npcID:50409} (ID 50409) teleports you to Dormus in Feralas.\nThe fake {npcID:50410} (ID 50410) crumbles, leaving you with {item:67444}.\nIf you find a fake, note the time. The next figurine in that phase usually spawns in 2–8 hours." },
        },
    }
    addSearchRoutes(guide, 249, "Ульдум", "Uldum", "Странная фигурка верблюда", "Mysterious Camel Figurine", {
        { key = "north", title = "Ульдум · север", englishTitle = "Uldum · North", coordinates = {
            { .5047, .3154 }, { .5223, .2804 }, { .4524, .1604 }, { .3432, .1963 }, { .3438, .2127 },
            { .3368, .2538 }, { .3323, .2809 }, { .2990, .2490 }, { .2985, .2045 },
        } },
        { key = "west", title = "Ульдум · запад и юго-запад", englishTitle = "Uldum · West and southwest", coordinates = {
            { .3196, .4529 }, { .3273, .4763 }, { .2540, .5107 }, { .2444, .5996 }, { .2209, .6406 },
            { .2559, .6589 }, { .2627, .6509 }, { .2851, .6374 }, { .3061, .6050 }, { .3042, .6267 },
            { .3099, .6637 }, { .3098, .6752 }, { .3150, .6926 }, { .3321, .7204 }, { .3327, .6778 },
            { .3320, .6283 }, { .3308, .6013 }, { .3713, .6408 }, { .3828, .6070 }, { .3849, .5493 },
        } },
        { key = "center", title = "Ульдум · центр", englishTitle = "Uldum · Central", coordinates = {
            { .4084, .4975 }, { .3997, .4500 }, { .4010, .4340 }, { .4016, .3841 }, { .4625, .4458 },
            { .4817, .4640 }, { .5180, .4934 }, { .5103, .5080 }, { .5048, .5065 }, { .5147, .5116 },
            { .5214, .5121 },
        } },
        { key = "south", title = "Ульдум · южное побережье", englishTitle = "Uldum · South coast", coordinates = {
            { .5192, .7081 }, { .5042, .7222 }, { .5024, .7367 }, { .4913, .7591 }, { .4728, .7669 },
            { .5114, .7979 }, { .7344, .7361 },
        } },
        { key = "east", title = "Ульдум · восток", englishTitle = "Uldum · East", coordinates = {
            { .6987, .5813 }, { .7202, .4388 }, { .6466, .3027 },
        } },
    })
    guide.sections[#guide.sections + 1] = {
        key = "dormus", title = "Победи Дормуса в Фераласе", englishTitle = "Defeat Dormus in Feralas", completionMount = 400,
        text = "После переноса оставайся у водоёмов в {zone:69:Фераласе}. Пока действует {spell:93269}, у тебя есть 20 минут, чтобы убить {npc:2} и забрать {item:63046}. Переносится только игрок, нажавший на фигурку.",
        englishText = "After the teleport, stay at the Steam Pools in {zone:69}. While {spell:93269} is active, you have 20 minutes to kill {npc:2} and loot the {item:63046}. Only the player who clicked the figurine is teleported.",
    }
    atlas.mountGuides[400] = guide
end

-- https://www.wowhead.com/guide/reins-of-the-long-forgotten-hippogryph-mount
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Long-Forgotten_Hippogryph
-- https://github.com/kemayo/wow-handynotes-longforgottenhippogryph/blob/6b78c61e605f69744db5c3bfa46506ed114d13af/nodes.lua (Azsuna and Oceanus Cove locations)
do
    local guide = { spell = 215159, points = {},
        sections = {
            { key = "crystal-hunt", title = "Как искать пять кристаллов", englishTitle = "How to find five crystals",
                text = "В {zone:630:Азсуне} ищи {object:251168}. Нажми на пять разных кристаллов одним персонажем раньше других игроков. Отсчёт восьми часов начинается с первого нажатия. Ищи во всех списках ниже, включая пещеры, уступы и затопленные места. Точки показывают возможные места появления. Запоминай, где уже нашёл кристалл.",
                englishText = "Be the first player to click five different {object:251168:Ephemeral Crystals} in {zone:630} on one character. The eight-hour timer starts on your first click. Use the lists below and check caves, ledges and underwater spots. The markers show possible spawn locations. Keep track of crystals you have already clicked." },
            { key = "crystal-reset", title = "Когда придётся начать заново", englishTitle = "When to restart",
                text = "Если погибнешь или за восемь часов не найдёшь все пять кристаллов, придётся начать заново. На другом игровом слое кристаллы могут стоять в других местах. Если другой игрок первым соберёт пять {object:251168:Эфемерных кристаллов}, текущий набор исчезнет. Жди нового появления.",
                englishText = "Start again if you die or fail to find all five crystals within eight hours. On a different shard the crystals may be in different locations. If someone else collects five {object:251168:Ephemeral Crystals} first, the current set disappears. Wait for a new set." },
        },
    }
    addSearchRoutes(guide, 630, "Азсуна", "Azsuna", "Эфемерный кристалл", "Ephemeral Crystal", {
        { key = "west", title = "Азсуна · запад", englishTitle = "Azsuna · West", coordinates = {
            { .2990, .2655 }, { .3030, .2395 }, { .2985, .3587 }, { .3491, .1715 }, { .3480, .3530 },
            { .3460, .3570 }, { .3500, .2200 }, { .3572, .2507 }, { .3660, .1220 }, { .3600, .2300 },
            { .3560, .3780 }, { .3600, .3600 }, { .3700, .2175 }, { .3750, .3290 }, { .3869, .0931 },
            { .4030, .3280 }, { .4055, .3760 }, { .4072, .3590 }, { .4140, .3100 }, { .4150, .3100 },
        } },
        { key = "north", title = "Азсуна · север", englishTitle = "Azsuna · North", coordinates = {
            { .4220, .0850 }, { .4266, .1806 }, { .4550, .1720 }, { .4655, .0536 }, { .4656, .0853 },
            { .4690, .1775 }, { .4710, .2580 }, { .4900, .0800 }, { .4940, .2400 }, { .4939, .2770 },
            { .5050, .1640 }, { .5050, .2030 }, { .5240, .1340 }, { .5229, .2510 }, { .5336, .2608 },
            { .5433, .2603 }, { .5410, .2760 },
        } },
        { key = "central", title = "Азсуна · центр", englishTitle = "Azsuna · Central", coordinates = {
            { .4300, .2800 }, { .4542, .4542 }, { .4720, .3300 }, { .4888, .4561 }, { .4930, .3150 },
            { .5000, .3310 }, { .5140, .3760 }, { .5215, .3185 }, { .5296, .3594 }, { .5370, .2805 },
            { .5308, .3603 }, { .5480, .2800 }, { .5450, .3350 },
        } },
        { key = "south", title = "Азсуна · юг", englishTitle = "Azsuna · South", coordinates = {
            { .4220, .6230 }, { .4410, .5980 }, { .4500, .5360 }, { .4690, .4900 }, { .4658, .5360 },
            { .4730, .6190 }, { .4800, .4800 }, { .4805, .5270 }, { .4857, .5728 }, { .4930, .5055 },
            { .4918, .5354 }, { .4967, .5535 }, { .4928, .5803 }, { .5073, .4989 }, { .5048, .5699 },
            { .5100, .6500 }, { .5100, .7500 }, { .5180, .5760 }, { .5270, .5790 }, { .5200, .7100 },
            { .5361, .6336 }, { .5485, .5225 },
        } },
        { key = "northeast", title = "Азсуна · северо-восток", englishTitle = "Azsuna · Northeast", coordinates = {
            { .5555, .1030 }, { .5590, .2940 }, { .5556, .3272 }, { .5600, .1200 }, { .5690, .3884 },
            { .5692, .2600 }, { .5740, .1679 }, { .5750, .2660 }, { .5700, .3100 }, { .5822, .2465 },
            { .5975, .2784 }, { .5970, .3770 }, { .5906, .3748 }, { .5930, .3830 }, { .6000, .1700 },
            { .6010, .3500 }, { .6110, .3040 }, { .6190, .3090 }, { .6225, .3590 }, { .6400, .3400 },
            { .6540, .2950 }, { .6540, .3840 }, { .6770, .3280 }, { .6700, .3370 }, { .6820, .2430 },
        } },
        { key = "southeast", title = "Азсуна · юго-восток", englishTitle = "Azsuna · Southeast", coordinates = {
            { .5500, .5500 }, { .5598, .4282 }, { .5600, .4000 }, { .5769, .4231 }, { .5881, .4502 },
            { .6020, .5460 }, { .6040, .4670 }, { .6000, .4900 }, { .6010, .5320 }, { .6160, .4010 },
            { .6230, .4050 }, { .6265, .5246 }, { .6220, .5470 }, { .6338, .4614 }, { .6348, .5400 },
            { .6400, .3900 }, { .6550, .4240 }, { .6515, .5082 }, { .6700, .4600 }, { .6710, .5200 },
        } },
    })
    addSearchRoutes(guide, 632, "Бухта Океания", "Oceanus Cove", "Эфемерный кристалл", "Ephemeral Crystal", {
        { key = "oceanus", title = "Бухта Океания", englishTitle = "Oceanus Cove", coordinates = {
            { .4583, .3076 }, { .5089, .7734 }, { .8113, .8155 },
        } },
    })
    guide.sections[#guide.sections + 1] = {
        key = "hippogryph", title = "Забери поводья", englishTitle = "Receive the reins", completionMount = 802,
        text = "После нажатия на пятый {object:251168} в сумках появятся {item:138258}. Если места не было, проверь почту.",
        englishText = "The fifth {object:251168} puts the {item:138258} in your bags. If your bags were full, check your mail.",
    }
    atlas.mountGuides[802] = guide
end

-- https://www.wowhead.com/dungeon-journal/plaguefall
-- https://www.wowhead.com/news/help-your-friends-obtain-the-slime-serpent-instance-share-discovered-for-the-321941 (return teleporter and boss requirements)
-- https://warcraft.wiki.gg/wiki/Slime_Serpent (serpent location)
atlas.mountGuides[1445] = { spell = 346141,
    points = {
        { map = 1536, x = .593, y = .648, boss = "Вход в Чумные каскады", englishBoss = "Plaguefall entrance" },
        { map = 1674, x = .520, y = .700, approximate = true, npc = 158626, displayID = 97160,
            npcName = "Любопытная слизистая змея", englishNpcName = "Curious Slime Serpent" },
    },
    sections = {
        { key = "solo-plaguefall", title = "Пройди Чумные каскады в одиночку", englishTitle = "Solo Plaguefall",
            text = "У входа в {journal:1183} в Малдраксусе {point:1} выбери героическую или эпохальную сложность. Зайди один, без ключа. Нужно победить всех четырёх боссов. По порядку это {npcID:164255}, {npcID:164967}, {npcID:164266} и {npcID:164267}. Остальные игроки должны оставаться снаружи.",
            englishText = "At the {journal:1183} entrance in Maldraxxus {point:1}, select Heroic or standard Mythic. Enter alone without a keystone. Defeat {npcID:164255}, {npcID:164967}, {npcID:164266} and {npcID:164267}. Keep other players outside the instance." },
        { key = "pet-serpent", title = "Вернись к площадке Домины", englishTitle = "Return to Domina's platform", completionMount = 1445,
            text = "После победы над {npcID:164267} поднимись к телепорту справа и вернись наверх. У разрушенной башни рядом с площадкой {npcID:164266} осмотри лужу слизи. Погладь {npc:2}. В коллекции сразу появится {spell:346141}.",
            englishText = "After defeating {npcID:164267}, go upstairs to the teleporter on the right and return to the surface. Look in the slime by the Broken Tower next to {npcID:164266}'s platform. Pet the {npc:2} to add the {spell:346141} to your collection.",
        },
    },
}
