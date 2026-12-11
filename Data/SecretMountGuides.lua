local _, atlas = ...

-- https://worldofwarcraft.blizzard.com/en-us/news/20732233/riddle-me-this-an-inside-look-at-the-riddle-of-the-mind-seekers
-- https://www.wowhead.com/guide/riddlers-mind-worm-secret-mount
-- https://warcraft-secrets.com/guides/riddlers-mind-worm
-- https://lostwow.com/RiddlersMindWorm.shtml (Firelands entrance)
-- https://www.wowhead.com/guide/dungeon-and-raid-entrances-8974 (Caverns of Time entrance)
-- https://www.curseforge.com/wow/addons/secretchecklist/files/7808252 (Westfall chest tracking flag)
atlas.mountGuides[947] = { spell = 243025,
    points = {
        { map = 627, x = .4883, y = .4208, boss = "Страница 9", englishBoss = "Page 9", place = "Даларан", englishPlace = "Dalaran" },
        { map = 47, x = .492, y = .340, boss = "Страница 78", englishBoss = "Page 78", place = "Сумеречный лес", englishPlace = "Duskwood" },
        { map = 198, x = .478, y = .777, boss = "Вход в Огненные Просторы", englishBoss = "Firelands entrance", place = "Гора Хиджал", englishPlace = "Mount Hyjal" },
        { map = 249, x = .704, y = .780, boss = "Страница 655", englishBoss = "Page 655", place = "Ульдум", englishPlace = "Uldum" },
        { map = 390, x = .740, y = .420, boss = "Вход в Осаду Оргриммара", englishBoss = "Siege of Orgrimmar entrance", place = "Вечноцветущий дол", englishPlace = "Vale of Eternal Blossoms" },
        { map = 71, x = .650, y = .500, boss = "Вход в Пещеры Времени", englishBoss = "Caverns of Time entrance", place = "Танарис", englishPlace = "Tanaris" },
        { map = 379, x = .3464, y = .5088, boss = "Страница 2351", englishBoss = "Page 2351", place = "Вершина Кунь-Лай", englishPlace = "Kun-Lai Summit" },
        { map = 249, x = .764, y = .536, boss = "Страница 5555", englishBoss = "Page 5555", place = "Ульдум", englishPlace = "Uldum" },
        { map = 52, x = .304, y = .274, boss = "Дар искателей разума", englishBoss = "Gift of the Mind-Seekers", place = "Западный Край", englishPlace = "Westfall" },
    },
    sections = {
        { title = "Даларан · страница 9", englishTitle = "Dalaran · Page 9", completionFlag = { id = 45470 },
            text = "Читай восемь страниц по порядку одним персонажем. Следующая появится после прочтения предыдущей. Начни в {zone:627:Даларане Расколотых островов}. {object:148502:Страница 9} лежит на книжной полке на первом этаже таверны «Приют фокусника» {point:1}.",
            englishText = "Read all eight pages in order on one character. Each page becomes available after you read the previous one. Start in {zone:627:Broken Isles Dalaran}. {object:148502:Page 9} is on a bookshelf on the ground floor of the Legerdemain Lounge {point:1}." },
        { title = "Сумеречный лес · страница 78", englishTitle = "Duskwood · Page 78", completionFlag = { id = 47207 },
            text = "Ищи {object:209270:Страница 78} на скамье у лунного колодца в Сумеречной роще в {zone:47:Сумеречном лесу} {point:2}.",
            englishText = "Find {object:209270:Page 78} on a bench by the moonwell in the Twilight Grove in {zone:47:Duskwood} {point:2}." },
        { title = "Огненные Просторы · страница 161", englishTitle = "Firelands · Page 161", completionFlag = { id = 47208 },
            text = "Войди в Огненные Просторы на {zone:198:горе Хиджал} {point:3}. Пройди к площадке, где появляется {npcID:52409:Рагнарос}, и прочитай {object:245216:Страница 161} на левом краю площадки рядом с жаровней.",
            englishText = "Enter Firelands on {zone:198:Mount Hyjal} {point:3}. Reach {npcID:52409:Ragnaros}’s platform and read {object:245216:Page 161} on its left edge near a brazier." },
        { title = "Ульдум · страница 655", englishTitle = "Uldum · Page 655", completionFlag = { id = 47209 },
            text = "Если в Ульдуме идёт вторжение, попроси {npcID:162419:Зидорми} в Рамкахене показать {zone:249:Ульдум} времён Катаклизма. Прочитай {object:251564:Страница 655} между двумя маленькими пальмами к юго-востоку от Затерянного города Тол'вир {point:4}.",
            englishText = "If Uldum is under assault, ask {npcID:162419:Zidormi} in Ramkahen to show you Cataclysm-era {zone:249:Uldum}. Find {object:251564:Page 655} between two small palm trees southeast of the Lost City of the Tol’vir {point:4}." },
        { title = "Осада Оргриммара · страница 845", englishTitle = "Siege of Orgrimmar · Page 845", completionFlag = { id = 47210 },
            text = "Войди в Осаду Оргриммара у дворца Могу'шан в {zone:390:Вечноцветущем доле} {point:5}. В фазе вторжения вход находится под водой. {npcID:163463:Зидорми} на балконе дворца может вернуть прежнюю фазу. Пройди до зала {npcID:71734:Ша Гордыни}. {object:220821:Страница 845} лежит в юго-западном углу по карте зала. Свиток пропуска у входа ведёт сразу на бой, где ждёт {npcID:71865:Гаррош Адский Крик}, поэтому иди через первых боссов.",
            englishText = "Enter Siege of Orgrimmar by Mogu’shan Palace in the {zone:390:Vale of Eternal Blossoms} {point:5}. The entrance is underwater in the assault phase. {npcID:163463:Zidormi} on the palace balcony can restore the earlier phase. Reach the {npcID:71734:Sha of Pride}’s room. {object:220821:Page 845} is in the southwest corner on the room map. Go through the first bosses, since the scroll at the entrance skips straight to {npcID:71865:Garrosh Hellscream}." },
        { title = "Источник Вечности · страница 1127", englishTitle = "Well of Eternity · Page 1127", completionFlag = { id = 47211 },
            text = "Спустись в Пещеры Времени в {zone:71:Танарисе} {point:6} и войди в самый западный портал подземелий. В {zone:398:Источнике Вечности} заверши бой, в котором тебя ждёт {npcID:54853:Королева Азшара}, и перенесись на бронзовом драконе к Источнику. {object:220820:Страница 1127} лежит справа у подножия первой лестницы к воде.",
            englishText = "Descend into the Caverns of Time in {zone:71:Tanaris} {point:6} and take the westernmost dungeon portal. In {zone:398:Well of Eternity}, finish {npcID:54853:Queen Azshara}’s encounter and ride the bronze dragon to the Well. {object:220820:Page 1127} is at the right end of the first staircase down to the water." },
        { title = "Вершина Кунь-Лай · страница 2351", englishTitle = "Kun-Lai Summit · Page 2351", completionFlag = { id = 47212 },
            text = "Найди {object:19023:Страница 2351} у основания крайней левой статуи тигра снаружи монастыря Шадо-Пан на {zone:379:Вершине Кунь-Лай} {point:7}.",
            englishText = "Find {object:19023:Page 2351} at the base of the leftmost tiger statue outside Shado-Pan Monastery in {zone:379:Kun-Lai Summit} {point:7}." },
        { title = "Ульдум · страница 5555", englishTitle = "Uldum · Page 5555", completionFlag = { id = 47213 },
            text = "Вернись в {zone:249:Ульдум} времён Катаклизма. {object:244678:Страница 5555} лежит у основания второй слева статуи хранителя у Чертогов Созидания {point:8}.",
            englishText = "Return to Cataclysm-era {zone:249:Uldum}. {object:244678:Page 5555} is at the foot of the second watcher statue from the left near the Halls of Origination {point:8}." },
        { title = "Западный Край · сундук", englishTitle = "Westfall · The chest", completionFlag = { id = 47214 },
            text = "После восьмой страницы открой {object:269830:Дар искателей разума} среди обломков корабля на западном берегу {zone:52:Западного Края} {point:9}. Внутри лежит {item:147835:Мозговой червь любителя загадок}.",
            englishText = "After reading all eight pages, open the {object:269830:Gift of the Mind-Seekers} among the wreckage on {zone:52:Westfall}’s western shore {point:9}. It contains {item:147835:Riddler’s Mind-Worm}." },
    },
}

-- https://worldofwarcraft.blizzard.com/en-us/news/21115833/riddle-me-this-decrypting-the-lucid-nightmare
-- https://www.wowhead.com/guide/lucid-nightmare-secret-mount
-- https://warcraft-secrets.com/guides/lucid-nightmare
-- https://lostwow.com/LucidNightmare.shtml (crypt directions)
local scrapyardLights = "1, 20 > 8–13\n2, 19 > 5, 8–13, 16\n3, 18 > 4–6, 8–13, 15–17\n4, 6, 15, 17 > 3–18\n5, 16 > 2–19\n7, 14 > 4–17\n8–13 > 1–20"
atlas.mountGuides[961] = { spell = 247402,
    points = {
        { map = 627, x = .485, y = .575, boss = "Диковины и редкости", englishBoss = "Curiosities & Moore", place = "Даларан", englishPlace = "Dalaran" },
        { map = 120, x = .412, y = .217, boss = "Вход в Ульдуар", englishBoss = "Ulduar entrance", place = "Грозовая гряда", englishPlace = "The Storm Peaks" },
        { map = 327, x = .468, y = .075, boss = "Вход в храм Ан'Киража", englishBoss = "Temple of Ahn’Qiraj entrance", place = "Ан'Кираж: Павшее Королевство", englishPlace = "Ahn’Qiraj: The Fallen Kingdom" },
        { map = 207, x = .583, y = .255, boss = "Вход в Гремящие глубины", englishBoss = "Crumbling Depths entrance", place = "Подземье", englishPlace = "Deepholm" },
        { map = 207, x = .638, y = .225, boss = "Тёмный разлом", englishBoss = "Dark Fissure", place = "Подземье", englishPlace = "Deepholm" },
        { map = 27, x = .310, y = .374, boss = "Вход в Гномреган", englishBoss = "Gnomeregan entrance", place = "Дун Морог", englishPlace = "Dun Morogh" },
        { map = 50, x = .368, y = .510, boss = "Телепорт в Гномреган", englishBoss = "Gnomeregan teleporter", place = "Северная Тернистая долина", englishPlace = "Northern Stranglethorn" },
        { map = 641, x = .665, y = .365, boss = "Дом с кошмарной опухолью", englishBoss = "Nightmare Tumor house", place = "Валь'шара", englishPlace = "Val’sharah" },
        { map = 379, x = .533, y = .493, boss = "Вход в Гробницу Секретов", englishBoss = "Tomb of Secrets entrance", place = "Вершина Кунь-Лай", englishPlace = "Kun-Lai Summit" },
        { map = 379, x = .528, y = .521, boss = "Урна", englishBoss = "Urn", place = "Вершина Кунь-Лай", englishPlace = "Kun-Lai Summit" },
        { map = 42, x = .398, y = .736, boss = "Вход в Забытый склеп", englishBoss = "Forgotten Crypt entrance", place = "Перевал Мертвого Ветра", englishPlace = "Deadwind Pass" },
    },
    sections = {
        { title = "Даларан · первая записка", englishTitle = "Dalaran · First note", completionFlag = { id = 47826 },
            text = "В {zone:627:Даларане Расколотых островов} войди в лавку «Диковины и редкости» {point:1}. Поднимись по лестнице и прочитай {object:270855:Неприметная записка} на столе рядом с книжной полкой. На каждом этапе нажимай на появившуюся записку перед уходом. Для этапа в {zone:207:Подземье} заранее купи или изготовь {item:10025:Тенетканая маска}.",
            englishText = "Enter Curiosities & Moore in {zone:627:Broken Isles Dalaran} {point:1}. Go upstairs and read the {object:270855:Inconspicuous Note} on the table beside the bookshelf. Click each new note before leaving its puzzle. Buy or craft a {item:10025:Shadoweave Mask} ahead of the {zone:207:Deepholm} step." },
        { title = "Ульдуар · огни на свалке", englishTitle = "Ulduar · Scrapyard lights", completionFlag = { id = 47837 },
            text = "Войди в Ульдуар на {zone:120:Грозовой гряде} {point:2}. Тебя ждут два босса: {npcID:33113:\"Огненный Левиафан\"} и {npcID:33293:Разрушитель XT-002}. Победи обоих, затем дёрни {object:187562:Ржавый рычаг} в северо-западном углу свалки. На поле 20 × 20 нумеруй ряды сверху вниз и столбцы слева направо от 1 до 20. Слева указаны ряды, справа — столбцы, которые нужно зажечь.\n\n" .. scrapyardLights .. "\n\nКогда огни исчезнут, прочитай {object:272039:Неприметная записка} в центре поля.",
            englishText = "Enter Ulduar in {zone:120:the Storm Peaks} {point:2}. Defeat {npcID:33113:Flame Leviathan} and {npcID:33293:XT-002 Deconstructor}, then pull the {object:187562:Rusty Lever} in the scrapyard’s northwest corner. On the 20 × 20 grid, number rows from top to bottom and columns from left to right. Rows are on the left and the columns to light are on the right.\n\n" .. scrapyardLights .. "\n\nWhen the lights disappear, read the {object:272039:Inconspicuous Note} at the centre." },
        { title = "Храм Ан'Киража · личинка", englishTitle = "Temple of Ahn’Qiraj · Mind Larva", completionFlag = { id = 47841 },
            text = "Войди в рейд «Храм Ан'Киража» {point:3} и пройди до зала, где находится {npcID:15727:К'Тун}. Перед его залом сверни в проход к трём драконам и поднимись по лестнице за ними. Нажми на объект {object:272046:Мозговая личинка} на алтаре и собери пять мозгов в ряд по горизонтали или вертикали. После победы прочитай {object:272061:Неприметная записка} справа от личинки.",
            englishText = "Enter Temple of Ahn’Qiraj {point:3} and clear the raid as far as {npcID:15727:C'Thun}’s room. Take the side passage to the three dragons just before his room and go upstairs behind them. Click the {object:272046:Mind Larva} on the altar and make a horizontal or vertical line of five brains. Read the {object:272061:Inconspicuous Note} to the larva’s right after winning." },
        { title = "Подземье · череп на стуле", englishTitle = "Deepholm · Skull on the chair", completionFlag = { id = 47850 },
            text = "Войди в пещеру {zone:729:Гремящие глубины} {point:4}. Обойди гигантского червя и найди {object:290822:Темный разлом} за камнем {point:5}. Надень {item:10025:Тенетканая маска}, которая создаётся по {item:10463:Выкройка: тенетканая маска}, и подтверди спуск. Внизу нажми на {object:272163:Странный череп} на стуле и прочитай {object:272165:Неприметная записка}. Для выхода используй камень возвращения или портал.",
            englishText = "Enter the {zone:729:Crumbling Depths} {point:4}. Pass the giant gyreworm and find the {object:290822:Dark Fissure} behind a rock {point:5}. Equip a {item:10025:Shadoweave Mask}, crafted using {item:10463:Pattern: Shadoweave Mask}, and confirm the drop. Click the {object:272163:Strange Skull} on the chair and read the {object:272165:Inconspicuous Note}. Leave using a Hearthstone or a portal." },
        { title = "Гномреган · числовые пульты", englishTitle = "Gnomeregan · Numerical consoles", completionFlag = { id = 47852 },
            text = "Войди в Гномреган через {zone:27:Дун Морог} {point:6}. {side:Horde} Есть и другой путь через телепорт в лагере Гром'гол {point:7}. Из зала, где находится {npcID:7079:Липкая муть}, иди длинным проходом к пусковой площадке. Спрыгни на нижний уровень и найди десять пультов в конце юго-восточного коридора. Выставь слева направо 1 2 2 2 1 7 6 5 9 7 и прочитай {object:272172:Неприметная записка}.",
            englishText = "Enter Gnomeregan from {zone:27:Dun Morogh} {point:6}. {side:Horde} You can also take the teleporter in Grom’gol Base Camp {point:7}. From {npcID:7079:Viscous Fallout}’s room, take the long corridor to the Launch Bay. Drop to the lower level and find the ten consoles at the end of the southeast corridor. Set them left to right to 1 2 2 2 1 7 6 5 9 7 and read the {object:272172:Inconspicuous Note}." },
        { title = "Валь'шара · линии Кошмара", englishTitle = "Val’sharah · Nightmare lines", completionFlag = { id = 47863 },
            text = "Зайди в дом с фиолетовой крышей неподалёку от входа в Чащу Тёмного Сердца {point:8}. Нажми на {object:272173:Кошмарная опухоль} слева от входа. Нажимай на два глаза, чтобы поменять их местами. Распутывай линии от краёв к центру, пока все не станут синими. Прочитай {object:272181:Неприметная записка} под опухолью.",
            englishText = "Enter the purple-roofed house near Darkheart Thicket {point:8}. Click the {object:272173:Nightmare Tumor} to the left of the door. Click two eyes to swap their positions. Untangle the lines from the outside in until every line turns blue. Read the {object:272181:Inconspicuous Note} below the tumor." },
        { title = "Вершина Кунь-Лай · Бесконечные залы", englishTitle = "Kun-Lai Summit · Endless Halls", completionFlag = { id = 47881 },
            text = "Войди в Гробницу Секретов на {zone:379:Вершине Кунь-Лай} {point:9}, пройди к объекту {object:272249:Урна} у статуи {point:10} и подтверди вход в лабиринт. Найди пять цветных сфер и доставь каждую к руне того же цвета. Можно нести одну сферу за раз. Рисуй карту проходов и отмечай сферы и руны. Края лабиринта соединяются со смещением, а одна из комнат переносит в другое место. После пятой пары пройди через любой выход и прочитай {object:272220:Неприметная записка} в последнем зале.",
            englishText = "Enter the Tomb of Secrets in {zone:379:Kun-Lai Summit} {point:9}, find the {object:272249:Urn} by the statue {point:10}, and confirm entry to the maze. Find five coloured orbs and carry each one to the matching rune. You can carry one orb at a time. Map the exits and mark orbs and runes as you go. The maze wraps around with an offset, and one room teleports you elsewhere. After matching all five pairs, take any exit and read the {object:272220:Inconspicuous Note} in the final room." },
        { title = "Перевал Мертвого Ветра · Забытый склеп", englishTitle = "Deadwind Pass · Forgotten Crypt", completionFlag = { id = 47885 },
            text = "Войди в склеп за Каражаном на {zone:42:Перевале Мертвого Ветра} {point:11}. Пройди прямо мимо гроба, в следующем зале держись правой стены до широкого прохода, затем иди налево вдоль стены с костями. У зелёной воды нырни, развернись и проплыви через низкую арку под цепями. Дальше иди мимо наклонной колонны в зал с грудой костей. Сундук {object:272270:Страсть любителя загадок} с {item:151623:Осознанный кошмар} стоит на вершине груды.",
            englishText = "Enter the crypt behind Karazhan in {zone:42:Deadwind Pass} {point:11}. Go straight past the coffin, keep right in the next room to the wide opening, then turn left along the bone-lined wall. Dive into the green water, turn around, and swim through the low arch beneath the chains. Continue past the leaning pillar to the room with a heap of bones. Climb it and loot {item:151623:Lucid Nightmare} from {object:272270:Puzzler's Desire}." },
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
        { map = 2112, x = .476, y = .482, npc = 206864, displayID = 113479, npcName = "Оберегательница Катос", englishNpcName = "Preservationist Kathos", boss = "Таверна «Жареный барашек»", englishBoss = "The Roasted Ram", place = "Вальдраккен", englishPlace = "Valdrakken" },
        { map = 2022, x = .566, y = .203, boss = "Древний рычаг", englishBoss = "Ancient Lever", place = "Берега Пробуждения", englishPlace = "The Waking Shores" },
        { map = 2022, x = .577, y = .238, boss = "Древний рычаг", englishBoss = "Ancient Lever", place = "Берега Пробуждения", englishPlace = "The Waking Shores" },
        { map = 2022, x = .571, y = .256, boss = "Древний рычаг", englishBoss = "Ancient Lever", place = "Берега Пробуждения", englishPlace = "The Waking Shores" },
        { map = 2022, x = .546, y = .204, boss = "Факел Пиррета", englishBoss = "Torch of Pyrreth", place = "Берега Пробуждения", englishPlace = "The Waking Shores" },
        { map = 210, x = .594, y = .790, npc = 210398, displayID = 111976, npcName = "Страж тайн", englishNpcName = "Enigma Ward", boss = "Жаровни на острове Жагуаро", englishBoss = "Jaguero Isle braziers", place = "Мыс Тернистой долины", englishPlace = "The Cape of Stranglethorn" },
        { map = 77, x = .501, y = .262, boss = "Второй усилитель", englishBoss = "Second Booster Part", place = "Оскверненный лес", englishPlace = "Felwood" },
        { map = 17, x = .5484, y = .5217, boss = "Третий усилитель", englishBoss = "Third Booster Part", place = "Выжженные земли", englishPlace = "Blasted Lands" },
        { map = 2112, x = .3642, y = .6220, boss = "Усиленная чародейская кузня", englishBoss = "Empowered Arcane Forge", place = "Вальдраккен", englishPlace = "Valdrakken" },
        { map = 71, x = .620, y = .515, boss = "Исторические рассказы", englishBoss = "Historic Tales", place = "Танарис", englishPlace = "Tanaris" },
        { map = 71, x = .621, y = .518, boss = "Рыжий волос", englishBoss = "Red Hair", place = "Танарис", englishPlace = "Tanaris" },
        { map = 71, x = .640, y = .517, boss = "Улика у вульперы", englishBoss = "Vulpera clue", place = "Танарис", englishPlace = "Tanaris" },
        { map = 71, x = .637, y = .480, boss = "Странный факел", englishBoss = "Strange Torch", place = "Танарис", englishPlace = "Tanaris" },
        { map = 71, x = .373, y = .789, boss = "Жаровня у Руин Ульдума", englishBoss = "Brazier at the Ruins of Uldum", place = "Танарис", englishPlace = "Tanaris" },
        { map = 71, x = .630, y = .502, npc = 226683, displayID = 120920, npcName = "Аликс", englishNpcName = "Alyx", boss = "Праздничный павильон", englishBoss = "Celebration Pavilion", place = "Танарис", englishPlace = "Tanaris" },
        { map = 71, x = .632, y = .524, npc = 226684, displayID = 120921, npcName = "Мару", englishNpcName = "Maru", boss = "У курицы Лироя", englishBoss = "By Leeroy’s chicken", place = "Танарис", englishPlace = "Tanaris" },
        { map = 71, x = .351, y = .782, boss = "Вход в руины", englishBoss = "Ruins entrance", place = "Танарис", englishPlace = "Tanaris" },
        { map = 2112, x = .474, y = .466, npc = 185562, displayID = 106448, npcName = "Титрис", englishNpcName = "Tithris", boss = "Таверна «Жареный барашек»", englishBoss = "The Roasted Ram", place = "Вальдраккен", englishPlace = "Valdrakken" },
        { map = 71, x = .632, y = .522, npc = 158192, displayID = 57227, npcName = "Лирой Дженкинс", englishNpcName = "Leeroy Jenkins", boss = "Куриная лавка", englishBoss = "Chicken stall", place = "Танарис", englishPlace = "Tanaris" },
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
            { branch = 1, title = "Охрана артефакта", englishTitle = "Securing an Artifact", progressQuest = { id = 77281, account = true, point = 18 } },
            { branch = 1, title = "Артефакт сохранен", englishTitle = "Artifact Secured", progressQuest = { id = 77282, account = true, point = 5 } },
            { branch = 2, title = "Ни минуты покоя", englishTitle = "Lost and Busy", progressQuest = { id = 84143, account = true, point = 15 } },
            { branch = 2, title = "Большой злюка", englishTitle = "Tat Big Meanie", progressQuest = { id = 84144, account = true, point = 16 } },
            { branch = 2, title = "Руины ждут!", englishTitle = "To da Ruins!", progressQuest = { id = 84419, account = true, point = 16 } },
            { branch = 2, title = "Палка-искалка", englishTitle = "Da Stick of Revealing", progressQuest = { id = 84393, account = true, point = 17 } },
        },
    },
    sections = {
        { title = "Факел · способ 1: Тайны Азерота", englishTitle = "Torch · option 1: Secrets of Azeroth", completionFlag = { id = 77282, account = true },
            text = "Если {item:208092:Факел Пиррета} уже есть в коллекции, переходи к усилителям. В таверне {zone:2112:Вальдраккена} {npc:18} выдаёт {quest:77281:Охрана артефакта}. В Обсерватории Хранительницы Жизни на {zone:2022:Берегах Пробуждения} дёрни {object:405510:Древний рычаг} {point:2}, {object:405511:Древний рычаг} {point:3} и {object:405512:Древний рычаг} {point:4}. Подбери {object:405513:Факел Пиррета} {point:5}, возьми {quest:77282:Артефакт сохранен} и вернись с находкой в таверну. Там {npc:1} выдаст игрушку.",
            englishText = "If you already own {item:208092:Torch of Pyrreth}, go straight to the boosters. Take {quest:77281:Securing an Artifact} from {npc:18:Tithris} at the {zone:2112:Valdrakken} inn {point:18}. At the Life-Binder Conservatory in {zone:2022:the Waking Shores}, pull {object:405510:Ancient Lever} {point:2}, {object:405511:Ancient Lever} {point:3} and {object:405512:Ancient Lever} {point:4}. Pick up the {object:405513:Torch of Pyrreth} {point:5}, accept {quest:77282:Artifact Secured} and return it to {npc:1:Preservationist Kathos} at the inn {point:1} to receive the toy." },
        { title = "Факел · способ 2: юбилей в Танарисе", englishTitle = "Torch · option 2: Anniversary in Tanaris", completionFlag = { id = 84393, account = true },
            text = "Во время юбилейного события с заданиями для гостей факел можно получить в {zone:71:Танарисе}. В праздничном павильоне {npc:15} выдаёт {quest:84143:Ни минуты покоя}. Затем найди {npc:16} рядом с прилавком, где {npc:19} продаёт курицу. В задании {quest:84144:Большой злюка} найди четыре улики с помощью идола {point:10}, {point:11}, {point:12} и {point:13}. Выполни {quest:84419:Руины ждут!}, затем в задании {quest:84393:Палка-искалка} иди туда, куда направляется {npc:16} и примени особую кнопку возле жаровни {point:14}. За задание дают {item:208092:Факел Пиррета}.",
            englishText = "When Anniversary Guest Relations is active, you can earn the torch in {zone:71:Tanaris}. Take {quest:84143:Lost and Busy} from {npc:15:Alyx} at the Celebration Pavilion {point:15} and find {npc:16} by the chicken stall run by {npc:19}. In {quest:84144:Tat Big Meanie}, use the idol to uncover four clues {point:10}, {point:11}, {point:12} and {point:13}. Finish {quest:84419:To da Ruins!}, then follow {npc:16:Maru} during {quest:84393:Da Stick of Revealing} and use the extra action button at the brazier {point:14}. The quest rewards {item:208092:Torch of Pyrreth}." },
        { title = "Первый усилитель · остров Жагуаро", englishTitle = "First Booster Part · Jaguero Isle", completionFlag = { id = 78098 },
            text = "Доберись до трёх жаровен на острове Жагуаро {point:6}. Для призыва трое игроков с {item:208092:Факел Пиррета} встают по одному у каждой жаровни и зажигают их одновременно. Появится {npc:6}. Победи его и забери {item:208984:Первый усилитель}.",
            englishText = "Find the three braziers on Jaguero Isle {point:6}. To summon the guardian, three players with {item:208092:Torch of Pyrreth} each stand at a different brazier and light them together. Defeat the {npc:6:Enigma Ward} and loot the {item:208984:First Booster Part}." },
        { title = "Второй усилитель · Осквернённый лес", englishTitle = "Second Booster Part · Felwood", completionFlag = { id = 78099 },
            text = "Лети к озеру в Железнолесье {point:7}. Подбери с земли деталь Мимирона, чтобы получить {item:209781:Второй усилитель}. Этот этап можно пройти одному.",
            englishText = "Fly to the lake in Irontree Woods {point:7}. Loot Mimiron’s part on the ground to obtain the {item:209781:Second Booster Part}. You can do this step solo." },
        { title = "Третий усилитель · Тёмный портал", englishTitle = "Third Booster Part · The Dark Portal", completionFlag = { id = 78100 },
            text = "В {zone:17:Выжженных землях} найди деталь на ступенях Тёмного портала {point:8}. Забери {item:209055:Третий усилитель} вне боя. Если пушки Легиона прерывают сбор, уничтожь обе. Можно зависнуть на летающем маунте над деталью или попросить других игроков отвлечь противников.",
            englishText = "Find the part on the Dark Portal steps in the {zone:17:Blasted Lands} {point:8}. Loot the {item:209055:Third Booster Part} while out of combat. Destroy both Legion cannons if they interrupt you. You can hover above the part on a flying mount or have other players keep enemies busy." },
        { title = "Сборка · Вальдраккен", englishTitle = "Assembly · Valdrakken", completionMount = 1813,
            text = "Принеси {item:208984:Первый усилитель}, {item:209781:Второй усилитель} и {item:209055:Третий усилитель} к усиленной чародейской кузне на Ремесленном рынке {zone:2112:Вальдраккена} {point:9}. Используй любую из трёх деталей у кузни, чтобы получить {item:210022:Прыжковые двигатели Мимирона}. Кузня уже заряжена. Зарядка кузни в общем событии была условием временного великого подвига.",
            englishText = "Bring the {item:208984:First Booster Part}, {item:209781:Second Booster Part} and {item:209055:Third Booster Part} to the Empowered Arcane Forge at {zone:2112:Valdrakken}’s Artisan’s Market {point:9}. Use any booster near the forge to create {item:210022:Mimiron’s Jumpjets}. The forge is already empowered. Charging it during the community event was required for the limited-time Feat of Strength." },
    },
}
