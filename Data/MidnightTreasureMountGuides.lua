local _, atlas = ...

-- Achievement assets (including hidden quests), names and rewards:
-- https://www.wowhead.com/achievement=61263/treasures-of-harandar
-- https://www.wowhead.com/achievement=63359/treasures-of-the-coiled-isle
-- https://github.com/ATTWoWAddon/AllTheThings/blob/master/.contrib/.db/standard/02%20-%20Outdoor%20Zones/16%20Quel'Thalas/Harandar/Treasures.lua
-- https://github.com/ATTWoWAddon/AllTheThings/blob/master/.contrib/.db/standard/02%20-%20Outdoor%20Zones/16%20Quel'Thalas/The%20Coiled%20Isle/Treasures.lua
local places = atlas.sourceUiMaps

-- Some criteria track a quest or a different copy of the object in the world.
local treasureObjects = {
    [92431] = { 573095, "Потерянные рисовальные принадлежности Реликвария", "Reliquary's Lost Paint Supplies" },
    [94569] = { 619906, "Покинутый тайник аманийского пирата", "Abandoned Amani Privateer's Cache" },
    [95563] = { 642021, "Потускневшая аманийская глефа", "A Tarnished Amani Glaive" },
    [95571] = { 642205, "Забытое сокровище", "Forgotten Treasure" },
    [385515] = { 644813, "Курящиеся благовония", "Smoldering Incense" },
}

local function route(guide, map, achievement)
    local points, sections = {}, {}
    guide.points, guide.sections = points, sections
    local function point(x, y, name, englishName, npc, floor)
        local zone = floor or map
        points[#points + 1] = {
            map = zone, x = x, y = y, place = places[zone][1], englishPlace = places[zone][2],
            boss = name, englishBoss = englishName, npc = npc,
            npcName = npc and name, englishNpcName = npc and englishName,
        }
        return #points
    end
    local function treasure(id, asset, x, y, title, englishTitle, hint, englishHint, ...)
        local index = point(x, y, title, englishTitle)
        local object = treasureObjects[asset]
        local objectID = object and object[1] or asset
        atlas.referenceNames.object[objectID] = object and { object[2], object[3] } or { title, englishTitle }
        hint, englishHint = hint:format(...), englishHint:format(...)
        sections[#sections + 1] = {
            key = "treasure:" .. asset, point = index, title = title, englishTitle = englishTitle,
            liveProgress = true, completionCriterion = { achievement = achievement, id = id, asset = asset },
            hint = hint, englishHint = englishHint,
            text = ("{object:%d} {point:%d}. %s"):format(objectID, index, hint),
            englishText = ("{object:%d} {point:%d}. %s"):format(objectID, index, englishHint),
        }
    end
    return point, treasure
end

-- https://www.method.gg/guides/treasures-of-harandar-locations-and-rewards
-- https://www.wowhead.com/guide/midnight/harandar-rares-treasures-locations-tips-rewards
-- https://github.com/kemayo/wow-handynotes-midnight/blob/main/zones/Harandar.lua
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/harandar.lua
atlas.mountGuides[2912] = {
    spell = 1270673,
    collection = {
        key = "collection:intro", title = "Сокровища", englishTitle = "Treasures",
        introText = "Открой все 9 тайников в {zone:2413:Харандаре} в любом порядке. Находки общие для отряда. Наведи курсор на название тайника, чтобы узнать, как его открыть. Награда за {achievement:61263} — {item:263579}.",
        englishIntroText = "Loot all 9 treasures in {zone:2413} in any order. Your Warband shares progress. Hover over a treasure’s name to see how to open it. Completing {achievement:61263} awards the {item:263579}.",
        groups = {
            { key = "collection:harandar", first = 1, last = 5, title = "Простые находки", englishTitle = "Simple finds" },
            { key = "collection:harandar-puzzles", first = 6, last = 9, title = "Тайники с условиями", englishTitle = "Treasures to unlock" },
        },
    },
}

local point, treasure = route(atlas.mountGuides[2912], 2413, 61263)
treasure(109033, 572958, .7169, .3101, "Сумка грибного прыгуна-неудачника", "Failed Shroom Jumper's Satchel",
    "У корней Нордрассила поднимись на вершину утёса над рекой. Осмотри край обрыва.",
    "At Nordrassil Roots, land on the cliff above the river and check the edge.")
treasure(109035, 573050, .7365, .6535, "Бойцовский приз споролорда", "Sporelord's Fight Prize",
    "К востоку от арены найди двух спящих стражей. Забери приз между ними.",
    "Look just east of the fighting ring. Take the prize from between the two sleeping guards.")
treasure(109036, 92431, .6291, .5125, "Потерянный кистелист реликвария", "Reliquary's Lost Paintbrush",
    "Осмотри воду у маленького островка на реке. Подбери {object:573095}.",
    "Check the water by the small river island. Pick up the {object:573095}.")
treasure(109037, 573307, .5569, .3943, "Кипящий котел Кемета", "Kemet's Simmering Cauldron",
    "К северу от Логова спустись на островок посреди реки и загляни в котёл.",
    "Land on the little island in the middle of the river north of the Den and loot the cauldron.")
treasure(109034, 572998, .4706, .5025, "Горящая ветвь Древа Жизни", "Burning Branch of the World Tree",
    "Под горящими корнями Тельдрассила приземлись на крышу шатра. Ветвь лежит на самом верху.",
    "Land on the tent beneath the burning roots of Teldrassil. Pick up the branch from its roof.")

treasure(110257, 614483, .4064, .2802, "Необычный котел", "Peculiar Cauldron",
    "Плыви по реке от {point:%d} до {point:%d}. Ищи на дне и у берегов {object:616052}. На мини-карте его не видно.\nСобери 150 × {item:260531} и открой котёл под мостом.",
    "Follow the river from {point:%d} to {point:%d}. Look for {object:616052} on the riverbed and along the banks. It does not appear on the minimap.\nBring 150 × {item:260531} to the cauldron under the bridge.",
    point(.3993, .2267, "Начало речного маршрута", "Start of the river route"),
    point(.4704, .4863, "Нижний участок реки", "Lower stretch of the river"))
treasure(110254, 591054, .5121, .5293, "Дар цикла", "Gift of the Cycle",
    "Медитируй у каждого алтаря на высотах вокруг Логова. Поговори с появившимся духом, найди его вещь и отдай ему.\nАлтарь невинности {point:%d} — {item:256882} {point:%d}.\nАлтарь бодрости {point:%d} — {item:257024} {point:%d}.\nАлтарь мудрости {point:%d} — {item:257054} {point:%d}.\nЗатем спустись на нижний ярус Логова и нырни на дно водоёма. На карте Логова дар лежит в точке {point:%d}.",
    "Meditate at each altar on the heights around the Den. Speak to the spirit that appears, find its keepsake and return it to that spirit.\nAltar of Innocence {point:%d} — {item:256882} {point:%d}.\nAltar of Vigor {point:%d} — {item:257024} {point:%d}.\nAltar of Wisdom {point:%d} — {item:257054} {point:%d}.\nGo to the lowest level of the Den. Dive to the bottom of the pool at {point:%d} on the Den map.",
    point(.5115, .4755, "Алтарь невинности", "Altar of Innocence"),
    point(.5110, .5049, "Рваный мяч", "A Tattered Ball"),
    point(.4718, .5314, "Алтарь бодрости", "Altar of Vigor"),
    point(.4514, .5412, "Потерянный охотничий нож", "A Lost Hunting Knife"),
    point(.5115, .5856, "Алтарь мудрости", "Altar of Wisdom"),
    point(.5139, .5600, "Свернутая подушка", "A Rolled-Up Pillow"),
    point(.4723, .5078, "Дар цикла", "Gift of the Cycle", nil, 2576))
treasure(110256, 615963, .4665, .6778, "Спороцветный сундук", "Sporespawned Cache",
    "В деревне Фунгара спустись к оранжевой двери в скале {point:%d}. Нажми на {object:615908}. Эффект {spell:1266347} длится 5 минут. За это время долети до метки и ударь в {object:615907}. Открой появившийся рядом сундук.",
    "In Fungara Village, drop down to the orange door in the cliff at {point:%d}. Pick up the {object:615908}. You have 5 minutes to ring the {object:615907} at the marker while the {spell:1266347} buff lasts. Loot the chest that appears beside it.",
    point(.4131, .6800, "Грибная колотушка", "Fungal Mallet"))
treasure(110255, 613392, .2673, .6759, "Намертво запечатанная тыква", "Impenetrably Sealed Gourd",
    "Войди в пещеру {point:%d}. На нижнем ярусе собери две жидкости.\n{object:615936} {point:%d} — {item:260251}.\n{object:615930} {point:%d} — {item:260250}.\nНаверху выбери {object:614560} {point:%d} и смешай обе жидкости. Примени {item:260266} к тыкве справа от вазы.",
    "Enter the cave at {point:%d}. Collect two fluids on the lower level.\n{object:615936} {point:%d} — {item:260251}.\n{object:615930} {point:%d} — {item:260250}.\nUpstairs, mix both in the {object:614560} {point:%d}. Use the {item:260266} on the gourd to the right of the vase.",
    point(.2753, .6797, "Вход в пещеру", "Cave entrance"),
    point(.2708, .6775, "Висящий кувшин", "Dangling Jug"),
    point(.2669, .6801, "Подвесная фляга", "Hanging Flask"),
    point(.2657, .6794, "Прочная ваза", "Durable Vase"))

-- https://www.method.gg/guides/treasures-of-the-coiled-isle-locations-in-wow-midnight
-- https://www.icy-veins.com/wow/the-coiled-isle-guide
-- https://github.com/kemayo/wow-handynotes-midnight/blob/main/zones/CoiledIsle.lua
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/12_Midnight/zones/coiled_isles.lua
atlas.mountGuides[3023] = {
    spell = 1297224,
    collection = {
        key = "collection:intro", title = "Сокровища", englishTitle = "Treasures",
        introText = "Открой все 22 тайника на {zone:2512:Спиральном острове} в любом порядке. Находки общие для отряда. Для тайника аманийского пирата понадобится рыбная ловля Midnight. Наведи курсор на название тайника, чтобы увидеть решение. Награда за {achievement:63359} — {item:275656}.",
        englishIntroText = "Loot all 22 treasures on {zone:2512:the Coiled Isle} in any order. Your Warband shares progress. You’ll need Midnight Fishing for the Amani Privateer’s Cache. Hover over a treasure’s name for the solution. Completing {achievement:63359} awards the {item:275656}.",
        groups = {
            { key = "collection:north", first = 1, last = 10, title = "Север и центр острова", englishTitle = "North and center" },
            { key = "collection:east", first = 11, last = 17, title = "Восточное побережье", englishTitle = "Eastern coast" },
            { key = "collection:south", first = 18, last = 22, title = "Юг и запад острова", englishTitle = "South and west" },
        },
    },
}

point, treasure = route(atlas.mountGuides[3023], 2512, 63359)
treasure(115290, 645208, .6544, .0560, "Сундук утонувшего ныряльщика", "Sunken Diver's Chest",
    "Нырни у северной арки. Твоя цель — {npcID:263081}. Добудь с рыб возле сундука 3 × {item:271424}. Щёлкни по стопке правой кнопкой мыши. Получишь {item:271423} для сундука.",
    "Dive beneath Diver’s Arch. Kill the {npcID:263081} swimming around the chest for 3 × {item:271424}. Right-click the stack to assemble the {item:271423}, then open the chest.")
treasure(115299, 644665, .6694, .2805, "Раскрашенная бутылка", "Ornate Bottle",
    "Заберись внутрь разбитого корабля. Бутылку держит в руке скелет.",
    "Go inside the wreck of the Torga’s Beak. Take the bottle from the skeleton’s hand.")
treasure(115298, 644654, .6472, .3665, "Ожерелье из ядовитого нефрита", "Venomjade Necklace",
    "Зайди в каменный храм на болоте. Осмотри углы алтаря лоа внутри.",
    "Enter the stone temple in the mire and check the corners of the loa altar inside.")
treasure(115307, 95563, .5521, .3796, "Потускневшая аманийская глефа", "Tarnished Amani Glaive",
    "На мосту к северу от поселения найди груду костей. Из неё торчит глефа.",
    "Land on the bridge north of Tokka’s Landing. Pull the glaive out of the pile of bones.")
treasure(115301, 644791, .4948, .3198, "Отсыревшая корзина", "Waterlogged Basket",
    "Спустись под мост. Корзина застряла между рёбрами огромной рыбы.",
    "Go under the bridge and look between the ribs of the giant fish skeleton.")
treasure(115296, 642322, .4686, .2957, "Поврежденный талисман лоа", "Damaged Loa Trinket",
    "Осмотри груду костей к югу от главного алтаря на террасе.",
    "Search the pile of bones just south of the main altar on the Blistering Terrace.")
treasure(115297, 642786, .4396, .2649, "Тайник Зул'джана", "Zul'jan's Stash",
    "Поднимись на террасу и обойди главный алтарь. Тайник спрятан за ним.",
    "Climb onto the Blistering Terrace and walk around the main altar. The stash is hidden behind it.")
treasure(115300, 644681, .5309, .4310, "Вонючий сосуд", "Stinking Vessel",
    "У входа в гробницу осмотри верхнюю площадку постамента. На ней стоит целый сосуд.",
    "Look on top of the pedestal beside the entrance to the Tomb of the Lost Priest. Loot the intact vessel.")
treasure(115312, 642316, .5814, .4355, "Треснувший череп", "Cracked Skull",
    "Дойди до кладбища к северу от поселения. Ищи треснувший череп у могил.",
    "Check the graves in the cemetery just north of Tokka’s Landing for a cracked skull.")
treasure(115293, 648564, .5819, .4572, "Украденное сокровище Вул'зана", "Vul'zahn's Smuggled Treasure",
    "Слева от таверны стоит {npcID:263265}. Спроси его о сундуке.\nЗатем найди повара и попроси еды. {npc:%d} пожалуется на головную боль.\n{npc:%d} выдаст {item:271791}. Отнеси его повару.\nВернись к сундуку и отдай Вул'зану {item:271788}. Взамен он даст {item:271792}. Открой им сундук.",
    "Ask {npcID:263265} about the chest to the left of the inn. Ask the {npc:%d} for food.\nOnce the cook mentions a headache, visit {npc:%d}. Bring the {item:271791} back to the cook.\nTrade the {item:271788} to Vul’zahn for the {item:271792} and unlock the chest.",
    point(.5800, .4876, "Повар из племени Сухокожих", "Witherbark Cook", 262204),
    point(.5722, .4844, "Аптекарь Дези", "Apothecary Dezi", 253837))

treasure(115291, 645549, .6726, .4846, "Могила забытого неизвестного", "Grave of Someone Forgotten",
    "На утёсе поговори с забытым солдатом и прочти надпись на безымянной могиле. Расспроси о Джин'та трёх духов по порядку.\n1. {npc:%d} — на колонне у арены.\n2. {npc:%d} — наверху арки ворот.\n3. {npc:%d} — у стены напротив торговцев.\nВернись на утёс и обыщи могилу.",
    "Speak to the forgotten soldier on the cliff and read the nameless grave. Ask three spirits about Jin’ta in order.\n1. {npc:%d} on a pillar overlooking the arena.\n2. {npc:%d} on the arch above the gates.\n3. {npc:%d} by the wall opposite the vendors.\nReturn to the cliff and loot the grave.",
    point(.7042, .5841, "Зан'джа", "Zan'ja", 263242),
    point(.6642, .5724, "Ру'ко", "Ru'ko", 263243),
    point(.6906, .5269, "Зузан", "Zuzan", 263241))
treasure(115308, 641984, .7349, .5655, "Хрупкая урна", "Crumbling Urn",
    "На кладбище к востоку от арены найди святилище. Урна стоит рядом с ним.",
    "Find the shrine in the graveyard east of the Ring of Glory. The urn is beside it.")
treasure(115310, 95571, .6805, .6590, "Заблудший дух", "Lost Spirit",
    "Осмотри урну у подножия лестницы. Слева от входа к алтарю на столбе лежит {item:269935} {point:%d}. Вернись к духу и выбери новую реплику. Когда дух исчезнет, забери {object:642205}.",
    "Check the urn at the foot of the stairs. Pick up the {item:269935} {point:%d} on the pillar left of the altar entrance. Return to the spirit and choose the new dialogue option. Loot the {object:642205} left behind.",
    point(.7023, .6448, "Забытый талисман", "Forgotten Trinket"))
treasure(115289, 94569, .7188, .6666, "Тайник аманийского пирата", "Amani Privateer's Cache",
    "Найди {object:619768} {point:%d} и вылови {item:265525}. Нырни к метке, где плавает {npc:%d}. Успей накормить его за 2 минуты.\nЭффект {spell:1275730} длится 5 минут. За это время собери обе части ключа. Не всплывай, иначе дельфин уплывёт!\n{object:619921} {point:%d} — {item:265610}.\n{object:619908} {point:%d} — {item:265603}.\nЩёлкни по любой части правой кнопкой мыши. Получишь {item:265602} для тайника.",
    "Fish up a {item:265525} from the {object:619768} {point:%d}. Dive and feed it to the {npc:%d} within 2 minutes.\nYou have 5 minutes with {spell:1275730} to find both key halves. Stay underwater or the dolphin will leave!\n{object:619921} {point:%d} — {item:265610}.\n{object:619908} {point:%d} — {item:265603}.\nRight-click either half to assemble the {item:265602} and unlock the cache.",
    point(.7342, .6614, "Мрачный омут с треской", "Grisly Cod Pool"),
    point(.7251, .6723, "Голодный дельфин", "Hungry Dolphin", 258076),
    point(.7309, .6698, "Промокший ящик", "Waterlogged Crate"),
    point(.7241, .6841, "Разбитая урна", "Broken Urn"))
treasure(115306, 629421, .7537, .6833, "Неисправный посох", "Malfunctioning Staff",
    "Спустись на берег у болота. Посох лежит рядом с телом незадачливого шутника.",
    "Follow the marsh down to the shore and look beside the dead prankster for the staff.")
treasure(115294, 649085, .7063, .7663, "Просоленный сундук", "Brine-Crusted Chest",
    "Нырни к югу от пещеры. Ищи раковины среди водорослей у {point:%d}, {point:%d} или {point:%d}. Нужная раковина — {object:648981}. Открывай раковины, пока не найдёшь {item:271815}.\nВойди в пещеру {point:%d} и положи жемчужину под стрелкой на полу. Когда {npcID:263347} заберёт её, подними {item:271881} и открой сундук.",
    "Dive south of the cave. Look for a {object:648981} in the kelp at {point:%d}, {point:%d} or {point:%d}. Keep opening clams until you find a {item:271815}.\nEnter the cave at {point:%d} and place the pearl under the arrow on the floor. When {npcID:263347} takes it, pick up the {item:271881} and open the chest.",
    point(.6958, .8248, "Пузырчатый моллюск", "Bubbling Clam"),
    point(.7096, .8167, "Пузырчатый моллюск", "Bubbling Clam"),
    point(.7133, .8330, "Пузырчатый моллюск", "Bubbling Clam"),
    point(.7019, .7704, "Вход в пещеру", "Cave entrance"))
treasure(115314, 642307, .6491, .7889, "Забытая маска", "Forgotten Mask",
    "От входа в вылазку иди на юг по дороге. Осмотри каменную кладку у разрушенной колонны.",
    "Follow the road south from the Gnarldor Isle delve entrance. Check the broken stonework by the crumbled pillar.")

treasure(115309, 642071, .6043, .5946, "Проклятый клинок Джакту", "Jaktu's Cursed Blade",
    "Найди два дерева над морем к югу от поселения. Клинок застрял между корнями.",
    "Find the two trees overlooking the sea south of Tokka’s Landing. Pull the blade from the roots.")
treasure(115313, 645410, .4591, .6628, "Мешок Слуги Клыков", "Fangbound Sack",
    "С южной стороны восточных ворот найди тело сетрака. Мешок лежит рядом.",
    "Look beside the dead sethrak just south of the eastern gate.")
treasure(115292, 645422, .4364, .6738, "Плоды нечестивых ритуалов", "Profane Ritual Spoils",
    "Встань у стола лицом к статуе. Нажми на четыре талисмана в таком порядке — верхний правый, верхний левый, нижний правый, нижний левый. Забери появившийся сундук.",
    "Stand at the table facing the statue. Click the trinkets in this order — top right, top left, bottom right, bottom left. Loot the chest that appears.")
treasure(115302, 385515, .2954, .6723, "Курящиеся благовония", "Smoldering Incense",
    "К югу от лестницы к западным воротам зайди в разрушенную каменную хижину. Благовония внутри.",
    "Go inside the ruined stone hut just south of the stairs to the western gate. Pick up the incense.")
treasure(115295, 656678, .3143, .8349, "Одержимая ваза", "Possessed Vase",
    "У южного берега заберись на самый западный из разбитых кораблей. Ищи вазу на борту.",
    "At the shipwrecks off the southern coast, board the westernmost broken ship and loot the vase.")
