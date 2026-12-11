local _, atlas = ...

-- Shard tracking quests, floor coordinates and landmarks:
-- https://github.com/zarillion/handynotes-plugins/blob/7b6315dc2ac5789905bd6b4f7bdbd17a3e1b5eef/plugins/09_Shadowlands/zones/bastion.lua
-- https://www.wowhead.com/achievement=14339/shard-labor
-- https://www.wowhead.com/ru/object=355435
-- https://news.blizzard.com/ru-ru/article/23537373/znakomstvo-s-kovenantami-shadowlands
-- Outdoor object IDs were matched to the coordinates of the individual Wowhead objects.
-- Mallet, vesper and chest quest flags: AllTheThings, Bastion / Achievements / Shard Labor.
-- https://github.com/DFortun81/AllTheThings/blob/bacba6209940b0e08a60cda699313d22450830cc/.contrib/.db/standard/02%20-%20Outdoor%20Zones/13%20Shadowlands/Bastion/Achievements.lua
local places = {
    [1533] = { "Бастион", "Bastion" },
    [1666] = { "Смертельная тризна", "The Necrotic Wake" },
    [1693] = { "Шпили Перерождения: Сады Отдохновения", "Spires of Ascension: Gardens of Repose" },
    [1694] = { "Шпили Перерождения: Источник Преданности", "Spires of Ascension: Font of Fealty" },
}
local points, sections = {}, {}

local function addPoint(map, x, y, name, englishName, npc)
    points[#points + 1] = {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
    return #points
end

local function shard(map, x, y, quest, object, title, englishTitle, hint, englishHint)
    local index = addPoint(map, x, y, title, englishTitle)
    sections[#sections + 1] = {
        key = "shard:" .. quest, point = index, title = title, englishTitle = englishTitle,
        hint = hint, englishHint = englishHint,
        text = ("{object:%d:Осколок кристалла анимы} {point:%d}. %s"):format(object, index, hint),
        englishText = ("{object:%d:Anima Crystal Shard} {point:%d}. %s"):format(object, index, englishHint),
        completionFlag = { id = quest, account = true },
    }
end

shard(1533, 0.3905, 0.7704, 61225, 353835,
    "Под мостом у Горнила", "Beneath the Crucible bridge",
    "Под мостом между Горнилом претендентов и Преддверием Вечности есть нижняя площадка. Спустись на неё со стороны утёса.",
    "Find the lower platform under the bridge between Aspirant’s Crucible and the Vestibule of Eternity. Approach it from the cliff.")
shard(1533, 0.4363, 0.7622, 61235, 355534,
    "Уступ у водопада", "Waterfall ledge",
    "Спустись от верхней кромки водопада к среднему уступу над водой.",
    "From the top of the falls, drop onto the middle ledge above the water.")
shard(1533, 0.4842, 0.7273, 61236, 355535,
    "Арка Обители претендентов", "Aspirant’s Rest arch",
    "Ищи на высокой арке, примерно посередине фасада. Залети на неё или спустись сверху.",
    "Look on the high arch halfway up the building at Aspirant’s Rest. Land on it from above.")
shard(1533, 0.5267, 0.7555, 61237, 355536,
    "Скальный выступ у воды", "Ledge at the waterline",
    "Обогни основание скалы. Осколок лежит на маленьком выступе чуть выше воды.",
    "Follow the base of the cliff to a small rocky shelf just above the water.")
shard(1533, 0.5331, 0.7362, 61238, 355537,
    "Мостик над ручьём", "Under the footbridge",
    "Нырни под небольшой мост и осмотри дно.",
    "Dive beneath the little bridge and look on the bottom.")
shard(1533, 0.5349, 0.8060, 61239, 355539,
    "Одинокая колонна", "Solitary pillar",
    "Приземлись на плоскую верхушку тонкой каменной колонны.",
    "Land on the flat tip of the narrow stone pillar.")
shard(1533, 0.5596, 0.8666, 61241, 355540,
    "Над входом в зал", "Above the chamber entrance",
    "Ищи на краю скалы прямо над округлым входом в Зал Первого Созерцания.",
    "Look along the cliff rim directly above the round entrance to the Chamber of First Reflection.")
shard(1533, 0.6104, 0.8566, 61244, 355542,
    "Камень на отвесной стене", "Rock on the cliff face",
    "Перелети через край утёса. На его внешней стене выступает небольшой камень с осколком.",
    "Go over the cliff edge and look for the small rock jutting out from its outer face.")
shard(1533, 0.5810, 0.8008, 61245, 355543,
    "Скала над каскадом", "Rock above the cascade",
    "У водоёма найди небольшой водопад. Осколок лежит на камне над ним.",
    "Find the little waterfall by the pool and check the rock above it.")
shard(1533, 0.5687, 0.7498, 61247, 355544,
    "Стена над фонтаном", "Wall above the fountain",
    "Спустись с верхней террасы на стену над струёй воды.",
    "Descend from the upper terrace onto the wall directly above the water spout.")
shard(1533, 0.6552, 0.7192, 61249, 355545,
    "Верхний ярус Вершины Чистоты", "Purity’s Pinnacle upper tier",
    "На верхнем ярусе обойди каменный столб и загляни за него.",
    "On the upper level, circle the stone pillar and look behind it.")
shard(1533, 0.5815, 0.6391, 61250, 355546,
    "За лестницей у водопада", "Behind the waterfall stairs",
    "Пройди справа от лестницы к подножию маленького водопада. Осмотри стену за ступенями.",
    "Take the passage right of the stairs to the foot of the little waterfall. Check the wall behind the stairs.")
shard(1533, 0.5400, 0.5970, 61251, 355548,
    "Колокол у подножия водопада", "Bell at the foot of the falls",
    "У подножия водопада сверни к святилищу слева. Ищи под маленьким колоколом.",
    "At the foot of the falls, turn to the shrine on the left and look beneath the small bell.")
shard(1533, 0.4670, 0.6595, 61253, 355549,
    "Обломок арки", "Fallen arch",
    "Поднимись на упавшую каменную арку. Осколок на её верхнем крае.",
    "Climb onto the fallen stone arch and follow its top edge.")
shard(1533, 0.5068, 0.5614, 61254, 355551,
    "Балка на крыше", "Hut roof beam",
    "Приземлись на узкую балку, которая выступает над деревянной крышей.",
    "Land on the narrow beam that sticks up above the wooden roof.")
shard(1533, 0.3484, 0.6578, 61257, 355552,
    "Уступ за Эпистасией", "Ledge behind Epistasia",
    "На верхней площадке стоит {npcID:162523:Эпистасия}. Спустись на маленький уступ за её спиной.",
    "Find {npcID:162523:Epistasia} on the upper platform. Drop to the small ledge behind her.")
shard(1533, 0.5167, 0.4802, 61258, 355553,
    "Нижняя кромка Обители Героев", "Hero’s Rest lower rim",
    "Осмотри нижнюю кромку площадки Обители Героев со стороны лестницы.",
    "Follow the lower lip of the Hero’s Rest platform on the side facing the stairs.")
shard(1533, 0.4708, 0.4923, 61260, 355555,
    "Средний ярус утёса", "Middle cliff tier",
    "Загляни под выступающую площадку на среднем ярусе. Осколок лежит на земле.",
    "On the middle tier, look on the ground underneath the overhanging platform.")
shard(1533, 0.4139, 0.4663, 61261, 355556,
    "Над пещерой Дионы", "Above Dionae’s cave",
    "Спустись сбоку на выступ прямо над входом в пещеру, где живёт {npcID:163460:Диона}.",
    "Approach from the side and drop onto the ledge directly above the cave of {npcID:163460:Dionae}.")
shard(1533, 0.4004, 0.5912, 61263, 355558,
    "Столб под обрывом", "Pillar below the bluff",
    "Спустись с края утёса на вершину отдельно стоящего столба.",
    "From the cliff edge, drop onto the top of the isolated stone pillar.")
shard(1533, 0.3852, 0.5326, 61264, 355559,
    "Наклонённая руина", "Tilted ruin",
    "Поднимись по наклонённой каменной конструкции к её верхнему концу.",
    "Follow the leaning stone structure up to its highest end.")
shard(1533, 0.5764, 0.5567, 61270, 355564,
    "Корни над пещерой", "Roots above the cave",
    "Над пещерой растёт дерево. Поднимись на вершину скалы и осмотри его корни.",
    "Find the tree on top of the cliff above the cave and look among its roots.")
shard(1533, 0.6525, 0.4288, 61271, 355565,
    "Книжная полка на террасе", "Upper terrace bookcase",
    "Поднимись на верхнюю площадку. Осколок лежит на книжной полке.",
    "Go up to the upper platform and check the shelves of the bookcase.")
shard(1533, 0.7238, 0.4029, 61273, 355566,
    "Под выступом скалы", "Under the overhang",
    "Пройди по нижнему уступу вокруг скалы, пока не окажешься под навесом.",
    "Follow the lower ledge around the rock until you reach the overhang.")
shard(1533, 0.6689, 0.2692, 61274, 355567,
    "Под северным краем площадки", "North edge of the platform",
    "Встань лицом на север и спустись с левого края. Обернись и загляни под площадку.",
    "Face north and drop from the left edge. Turn back and look underneath the platform.")
shard(1533, 0.5755, 0.3827, 61275, 355568,
    "Бочки в Зале Зверей", "Barrels in the Hall of Beasts",
    "Войди в зал и пройди до дальней стены. Осколок спрятан за бочками.",
    "Enter the hall, go to the back wall and look behind the barrels.")
shard(1533, 0.5216, 0.3939, 61277, 355569,
    "Колонна у гребня", "Pillar beside the ridge",
    "С гребня переберись на верхушку тонкой каменной колонны.",
    "From the ridge, move onto the tip of the narrow stone column.")
shard(1533, 0.4999, 0.3826, 61278, 355570,
    "Камень под мостом", "Rock below the bridge",
    "Со скал западнее моста спустись на камень прямо под пролётом.",
    "Approach from the cliffs west of the bridge and drop onto the rock beneath its span.")
shard(1533, 0.4848, 0.3491, 61279, 355571,
    "Колонна под гребнем", "Column below the ridge",
    "Спустись с утёса на верхушку узкой колонны.",
    "Drop from the cliff onto the narrow column below.")
shard(1533, 0.5672, 0.2884, 61280, 355572,
    "Стол за бастионом", "Table behind the bulwark",
    "За укреплением осмотри угол маленького стола.",
    "Behind the Gilded Bulwark, check the corner of the small table.")
shard(1533, 0.5620, 0.1731, 61281, 355573,
    "Уступ над памятником", "Ledge above the memorial",
    "Под верхним навесом скалы найди уступ прямо над площадкой памятника.",
    "Look under the upper overhang for the ledge overlooking the memorial.")
shard(1533, 0.5988, 0.1391, 61282, 355574,
    "Камень под краем хребта", "Rock beneath the ridge",
    "Чуть ниже гребня есть уступ. Спустись на камень рядом с ним.",
    "Look for the shelf just below the ridge and drop onto the rock beside it.")
shard(1533, 0.5244, 0.0942, 61283, 355575,
    "Бочки под часовней Мири", "Barrels beneath Miri’s Chapel",
    "Войди в мастерскую в пещере под часовней и загляни за бочки.",
    "Enter the workshop in the cave under the chapel and look behind the barrels.")
shard(1533, 0.4669, 0.1804, 61284, 355576,
    "За статуей распорядителя", "Beyond the steward statue",
    "Пройди мимо статуи распорядителя вдоль края скалы к уступу под навесом.",
    "Follow the edge past the steward statue to the rocky ledge under the overhang.")
shard(1533, 0.4494, 0.2845, 61285, 355577,
    "Дальний уступ у водопада", "Far ledge by the falls",
    "У водопада держись правой стороны. Пройди до дальнего конца нижнего уступа.",
    "At the waterfall, keep right and follow the lower shelf all the way to its far end.")
shard(1533, 0.4230, 0.2402, 61286, 355580,
    "Арка над дорогой", "Arch above the road",
    "Перейди по арке к уступу, нависающему над дорогой.",
    "Cross the arch to the ledge overlooking the path.")
shard(1533, 0.3710, 0.2468, 61287, 355581,
    "Край малого водопада", "Lip of the small falls",
    "Подойди с запада и пройди по краю скалы до места прямо над небольшим водопадом.",
    "Approach from the west and follow the rim until you are directly above the little waterfall.")
shard(1533, 0.4281, 0.3321, 61288, 355582,
    "Кончик скального выступа", "Tip of the rock shelf",
    "Пройди по узкому уступу до самого конца и посмотри вниз.",
    "Follow the narrow shelf to its outer tip and look down.")
shard(1533, 0.4271, 0.3940, 61289, 355583,
    "Крыша беседки", "Gazebo roof",
    "Приземлись на крыше беседки у синего кристалла.",
    "Land on the gazebo roof by the blue crystal.")
shard(1533, 0.3303, 0.3762, 61290, 355584,
    "Узкий карниз", "Narrow cliff ledge",
    "Осмотри дальний конец узкого каменного карниза.",
    "Look at the far end of the narrow rocky ledge.")
shard(1533, 0.3100, 0.2747, 61291, 355585,
    "Пруд у статуи", "Pond by the statue",
    "Нырни в пруд у подножия статуи. Осколок на дне.",
    "Dive to the bottom of the pond at the statue’s feet.")
shard(1533, 0.3061, 0.2373, 61292, 355586,
    "Вершина каменной арки", "Top of the stone arch",
    "Поднимись на самый верх каменной арки.",
    "Climb or fly to the very top of the stone arch.")
shard(1533, 0.2464, 0.2298, 61293, 355587,
    "Колонна нижней площадки", "Lower platform pillar",
    "На нижней площадке найди тонкую колонну. Осколок лежит на её верхушке.",
    "On the lower platform, look on top of the thin pillar.")
shard(1533, 0.2615, 0.2262, 61294, 355588,
    "Штабель бочек", "Stack of barrels",
    "Обойди штабель и осмотри пространство за бочками.",
    "Circle the stack and look in the gap behind the barrels.")
shard(1533, 0.2437, 0.1821, 61295, 355594,
    "Полка за Каллиопой", "Shelf behind Kalliope",
    "У книжной полки стоит {npcID:156889:Настоятельница Каллиопа}. Загляни на полку за её спиной.",
    "Look for {npcID:156889:Rector Kalliope} and check the bookshelf behind her.")
shard(1666, 0.5250, 0.8860, 61296, 355595,
    "Упавший колокол", "Fallen bell",
    "После первого босса поднимись по ступеням. Справа на площадке лежит большой упавший колокол. Обойди его.",
    "After Blightbone, go up the stairs. Circle the large fallen bell on the right side of the platform.")
shard(1666, 0.3620, 0.2280, 61297, 355596,
    "Сломанная колонна", "Broken pillar",
    "Перед вторым боссом пройди к северному краю верхней площадки. За большой сломанной колонной стоит столб пониже. Ищи за ним.",
    "Before Amarth, go to the north end of the upper platform. Pass the large broken pillar and look behind the shorter column.")
shard(1693, 0.4660, 0.5310, 61298, 355597,
    "За лежанкой у фонтана", "Behind the lounge chair by the fountain",
    "Этаж — {zone:1693:Сады Отдохновения}. После Кин-Тары дойди до фонтана. Слева от него стоит лежанка, осколок спрятан за ней.",
    "On the {zone:1693:Gardens of Repose} floor, find the fountain after Kin-Tara. Look behind the lounge chair on its left.")
shard(1693, 0.6940, 0.3870, 61299, 355598,
    "За левой жаровней", "Behind the left brazier",
    "После Вентунакса дойди до крылатого стража, который переносит к Источнику Преданности. Перед перелётом загляни за левую жаровню.",
    "After Ventunax, approach the winged guardian who carries you to the Font of Fealty. Look behind the left brazier before flying up.")
shard(1694, 0.4980, 0.4690, 61300, 355599,
    "На краю чаши", "On the rim of the font",
    "Этаж — {zone:1694:Источник Преданности}. На площадке Орифриона встань лицом к стражу, который переносит дальше. Осмотри край большой чаши перед собой.",
    "On the {zone:1694:Font of Fealty} floor, face the guardian who carries you onward from Oryphrion’s platform. Look along the rim of the large font in front of you.")

local smith = addPoint(1533, .593, .314, "Автоматург Гефесий", "Forgelite Hephaesius", 171732)
local bell = addPoint(1533, .361, .266, "Колокол Серебряного Ветра", "Vesper of the Silver Wind")
local gift = addPoint(1533, .361, .266, "Дар Серебряного Ветра", "Gift of the Silver Wind")

sections[#sections + 1] = {
    key = "mallet", title = "Забери молот у автоматурга", englishTitle = "Claim the crystal mallet",
    text = ("После сбора всех 50 осколков отправляйся в амфитеатр Вечных Гимнов. На верхней площадке тебя ждёт {npc:%d}. Поговори с ним и забери {item:180858:Кристальный молот глашатая}."):format(smith),
    englishText = ("Once you have all 50 shards, go to the Seat of Eternal Hymns. Speak to {npc:%d} on the upper platform and claim the {item:180858:Crystal Mallet of Heralds}."):format(smith),
    completionFlag = { id = 61229 },
}
sections[#sections + 1] = {
    key = "vesper", title = "Ударь в колокол", englishTitle = "Ring the vesper",
    text = ("К северо-западу от Приюта Мудрецов найди {object:355435:Колокол Серебряного Ветра} {point:%d}. Возьми с собой {item:180858:Кристальный молот глашатая} и нажми на колокол."):format(bell),
    englishText = ("Go to the Shrine of the Silver Wind, northwest of Sagehaven. With the {item:180858:Crystal Mallet of Heralds} in your bags, click the {object:355435:Vesper of the Silver Wind} {point:%d}."):format(bell),
    completionFlag = { id = 61191 },
}
sections[#sections + 1] = {
    key = "gift", title = "Открой дар лариона", englishTitle = "Open the larion’s gift",
    text = ("После звона обернись. Ларион принесёт сундук {object:355449:Дар Серебряного Ветра} {point:%d}. Открой его и забери награду {item:180772:Ларион Серебряного Ветра}."):format(gift),
    englishText = ("Turn around after ringing the vesper. The larion brings a chest, the {object:355449:Gift of the Silver Wind} {point:%d}. Open it to claim the {item:180772:Silverwind Larion}."):format(gift),
    completionFlag = { id = 61183 },
}

local function approach(index, x, y, name, englishName)
    local marker = addPoint(1533, x, y, name, englishName)
    local section = sections[index]
    section.text = section.text .. (" %s {point:%d}."):format(name, marker)
    section.englishText = section.englishText .. (" %s {point:%d}."):format(englishName, marker)
end

approach(11, .6346, .7240, "Перенос на верхний ярус", "Gateway to the upper level")
approach(24, .714, .389, "Начало уступа", "Start of the ledge")
approach(26, .5569, .4287, "Вход в зал", "Hall entrance")
approach(33, .5365, .0953, "Вход в мастерскую", "Workshop entrance")
approach(34, .455, .203, "Начало тропы у статуи", "Path past the statue")
approach(35, .456, .252, "Спуск к водопаду", "Approach to the falls")
approach(36, .438, .216, "Начало арки", "Start of the arch")
approach(37, .351, .232, "Западный край", "Western approach")
approach(38, .436, .338, "Начало выступа", "Start of the shelf")

atlas.mountGuides[1404] = {
    spell = 334433, points = points, sections = sections,
    collection = {
        key = "collection:intro",
        title = "Осколки анимы", englishTitle = "Anima Crystal Shards",
        introText = "Персонажем 60-го уровня или выше найди {object:353835:Осколок кристалла анимы} в каждой из 50 точек для достижения {achievement:14339:Осколки былой славы}. Находки общие для отряда. Искать можно в любом порядке. Собрав все 50, вернись в Бастион за маунтом.",
        englishIntroText = "On a level 60 or higher character, find an {object:353835:Anima Crystal Shard} at each of the 50 locations for {achievement:14339:Shard Labor}. Your Warband shares the finds, so you can collect them in any order. Once you have all 50, return to Bastion for the mount.",
        groups = {
            { key = "collection:bastion", first = 1, last = 45, title = "Бастион", englishTitle = "Bastion" },
            { key = "collection:necrotic-wake", first = 46, last = 47, title = "Смертельная тризна", englishTitle = "The Necrotic Wake" },
            { key = "collection:spires-of-ascension", first = 48, last = 50, title = "Шпили Перерождения", englishTitle = "Spires of Ascension" },
        },
    },
}
