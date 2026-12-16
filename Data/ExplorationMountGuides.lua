local _, atlas = ...

-- Retail criterion IDs and their assets (achievement for glyphs, hidden quest for chests):
-- https://wago.tools/db2/Criteria?build=12.1.5.70688
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Delves.lua
-- https://www.wowhead.com/achievement=61584/midnight-glyph-hunter
-- https://www.wowhead.com/achievement=40702/khaz-algar-glyph-hunter

local function collection(id, spell, title, englishTitle, intro, englishIntro)
    local guide = {
        spell = spell, points = {}, sections = {},
        collection = {
            key = "collection:intro", title = title, englishTitle = englishTitle,
            introText = intro, englishIntroText = englishIntro, groups = {},
        },
    }
    atlas.mountGuides[id] = guide
    return guide
end

-- UiMap fallback for delve floors not represented in the mount journal.
local floors = {
    [2249] = { "Грибные гадости", "Fungal Folly", 2248, 4 },
    [2250] = { "Покой Кригвала", "Kriegval's Rest", 2248, 4 },
    [2251] = { "Водокачка", "The Waterworks", 2214, 4 },
    [2259] = { "Глубины Так-Ретана", "Tak-Rethan Abyss", 2255, 4 },
    [2269] = { "Шахты Землескребов", "Earthcrawl Mines", 2248, 4 },
    [2277] = { "Святыня Сумерек", "Nightfall Sanctum", 2215, 4 },
    [2299] = { "Подоплот", "The Underkeep", 2255, 4 },
    [2301] = { "Воронка", "The Sinkhole", 2215, 4 },
    [2302] = { "Яма Ужаса", "The Dread Pit", 2214, 4 },
    [2310] = { "Снующий пролом", "Skittering Breach", 2215, 4 },
    [2312] = { "Пещера микомантов", "Mycomancer Cavern", 2215, 4 },
    [2347] = { "Сплетенная Спираль", "The Spiral Weave", 2255, 4 },
    [2396] = { "Место раскопок 9", "Excavation Site 9", 2214, 4 },
    [2420] = { "Переулочный шлюз", "Sidestreet Sluice", 2346, 4 },
    [2422] = { "Переулочный шлюз", "Sidestreet Sluice", 2346, 4 },
    [2454] = { "Штурм архивов", "Archival Assault", 2371, 4 },
    [2455] = { "Штурм архивов", "Archival Assault", 2371, 4 },
    [2502] = { "Анклав Теней", "Shadow Enclave", 2395, 4 },
    [2504] = { "Сумеречные склепы", "Twilight Crypts", 2437, 4 },
    [2505] = { "Залив воспоминаний", "Gulf of Memory", 2413, 4 },
    [2506] = { "Форпост Темной Стражи", "Shadowguard Point", 2405, 4 },
    [2510] = { "Грызальня", "The Grudge Pit", 2413, 3 },
    [2525] = { "Катакомбы тьмы", "The Darkway", 2393, 4 },
    [2528] = { "Святилище Солнцеубийцы", "Sunkiller Sanctum", 2405, 4 },
    [2535] = { "Атал'Аман", "Atal'Aman", 2437, 4 },
    [2545] = { "Площадь Паргелия", "Parhelion Plaza", 2424, 4 },
    [2547] = { "Общая Беда", "Collegiate Calamity", 2393, 4 },
    [2571] = { "Святилище Солнцеубийцы", "Sunkiller Sanctum", 2405, 4 },
    [2633] = { "Арена Славы", "The Ring of Glory", 2512, 3 },
}
for map, names in pairs(floors) do atlas.sourceUiMaps[map] = atlas.sourceUiMaps[map] or names end

local function point(guide, map, x, y, title, englishTitle)
    local place = atlas.sourceUiMaps[map]
    local index = #guide.points + 1
    guide.points[index] = {
        map = map, x = x, y = y, place = place[1], englishPlace = place[2],
        boss = title, englishBoss = englishTitle,
    }
    return index
end

local function group(guide, map, achievement)
    local place = atlas.sourceUiMaps[map]
    local groups, sections = guide.collection.groups, guide.sections
    local entry = {
        key = "collection:" .. achievement, first = #sections + 1,
        title = place[1], englishTitle = place[2],
    }
    groups[#groups + 1] = entry
    return function(id, asset, x, y, title, englishTitle, hint, englishHint, floor, parent)
        local index = point(guide, floor or map, x, y, title, englishTitle)
        local link = ("{point:%d} "):format(index)
        sections[#sections + 1] = {
            key = "criterion:" .. id, point = index, title = title, englishTitle = englishTitle,
            hint = hint, englishHint = englishHint, text = link .. hint, englishText = link .. englishHint,
            liveProgress = true, completionCriterion = { achievement = parent or achievement, id = id, asset = asset },
        }
        entry.last = #sections
    end
end

-- https://www.icy-veins.com/wow/midnight-skyriding-glyphs
-- https://www.method.gg/guides/eversong-woods-skyriding-glyph-locations
-- https://www.method.gg/guides/zul-aman-skyriding-glyph-locations
-- https://www.method.gg/guides/harandar-skyriding-glyph-locations
-- https://www.method.gg/guides/voidstorm-skyriding-glyph-locations
local midnight = collection(2756, 1261298, "Символы полёта", "Skyriding glyphs",
    "Для {achievement:61584} нужны 42 символа в четырёх зонах. {zone:2512} можно пропустить. Прогресс общий для отряда.",
    "{achievement:61584} requires 42 glyphs across four zones. You can skip {zone:2512}. Progress is shared across your Warband.")

local glyph = group(midnight, 2395, 61576)
glyph(110335, 61521, .514, .082, "Шпиль на мосту", "Bridge spire",
    "Поднимись над центральной башней моста к острову. Сделай круг вокруг острия шпиля.",
    "Climb above the tower halfway across the island bridge and skim the tip of its spire.")
glyph(110337, 61523, .589, .195, "Гора над городом", "Peak above the city",
    "Перелети через восточную стену города и выйди на высоту вершины горы.",
    "Cross the eastern city wall and climb to the mountain summit.")
glyph(110336, 61522, .652, .326, "Высокий шпиль поместья", "Estate spire",
    "Держись над крышами поместья. Цель прямо над самым высоким шпилем.",
    "Follow the estate rooftops up to the tip of the tallest spire.")
glyph(110339, 61531, .495, .48, "Внутри башни на дороге", "Inside the roadside tower",
    "Залети в открытый верхний ярус башни посреди леса. Символ под крышей.",
    "Enter the open top floor of the tower in the woods. Stay below its roof.")
glyph(110345, 61527, .432, .464, "Ветвь над деревней", "Branch over the village",
    "Снизься до крон в деревне и облети ствол большого дерева вдоль ветвей.",
    "Drop to treetop level in the village and circle the trunk along its branches.")
glyph(110340, 61530, .395, .456, "Крыша у причала", "Harbour roof",
    "От деревни лети к воде и пройди над крышей у самых причалов.",
    "Glide down to the shore and skim the roof beside the docks.")
glyph(110338, 61524, .4, .596, "Шпиль прибрежной деревни", "Coastal village spire",
    "С моря хорошо видна самая высокая башня деревни. Пролети над её остриём.",
    "Approach from the sea and pass over the highest spire in the village.")
glyph(110343, 61525, .334, .654, "Здание в море", "Offshore building",
    "От берега лети на запад к одинокому зданию в воде. Проверь верх крыши.",
    "Head west offshore to the isolated building and skim its roof.")
glyph(110342, 61528, .525, .676, "Вершина над поселением", "Summit above the town",
    "Набери высоту над поселением и поднимись к вершине нависающей над ним горы.",
    "Climb past the town rooftops to the peak overlooking them.")
glyph(110344, 61526, .584, .584, "Ветвь большого дерева", "Great tree branch",
    "Держись под листвой большого дерева в деревне. Символ висит у ветви.",
    "Slip beneath the canopy of the large village tree and follow the branch.")
glyph(110341, 61529, .626, .628, "Восточная башня", "Eastern tower",
    "От дерева лети к башне на востоке. Влети между колонн под её крышей.",
    "Fly east from the tree and pass between the tower columns below the roof.")

glyph = group(midnight, 2437, 61581)
glyph(110361, 61540, .6378, .8185, "Ворота перевала", "Pass gateway",
    "На карте {zone:2395:лесов Вечной Песни} поднимись над воротами между зонами. Символ засчитывается для {zone:2437:Зул'Амана}.",
    "On the {zone:2395} map, fly above the gateway between zones. This glyph counts towards {zone:2437}.", 2395)
glyph(110353, 61542, .192, .707, "Обрыв над троном", "Ledge over the throne",
    "Вылети за край горы над разрушенным троном. Символ с внешней стороны обрыва.",
    "Fly out over the ruined throne and check just beyond the cliff edge.")
glyph(110359, 61537, .304, .848, "Водопад над медведем", "Falls above the bear",
    "Поднимись к истоку водопада над головой огромного каменного медведя.",
    "Climb to the lip of the waterfall above the giant stone bear’s head.")
glyph(110363, 61541, .427, .801, "Сломанный ствол", "Hollow trunk",
    "С востока от логова найди сломанное дерево. Снизься внутрь полого ствола.",
    "Find the broken tree east of the den and descend inside the hollow trunk.")
glyph(110362, 61539, .467, .822, "Под сломанной ветвью", "Beneath a broken limb",
    "У сломанного дерева к западу от храма пройди под нависшей ветвью.",
    "Fly beneath the overhanging branch of the broken tree west of the temple.")
glyph(110354, 61533, .536, .804, "Арка с жаровней", "Brazier arch",
    "На верхнем ярусе найди арку слева от главного входа. Пролети под подвесной жаровней.",
    "At the upper level, find the arch left of the main entrance and fly under the hanging brazier.")
glyph(110357, 61535, .532, .545, "Оборванный мост", "Broken bridge",
    "Лети по линии разрушенного моста над проливом, чуть выше настила.",
    "Follow the ruined crossing above the strait, just above the bridge deck.")
glyph(110355, 61532, .429, .344, "Макушка дерева", "Towering tree",
    "Поднимись выше леса к кроне дерева, которое возвышается над остальными.",
    "Climb clear of the forest to the crown of the tallest tree in the basin.")
glyph(110356, 61534, .515, .236, "Мостик к храму", "Temple footbridge",
    "Подлети сбоку и нырни под короткий мостик перед храмом.",
    "Approach from the side and dive beneath the short bridge to the temple.")
glyph(110358, 61536, .396, .197, "Край восточной скалы", "Eastern cliff edge",
    "Лети на уровне верхней кромки обрыва. Символ висит за краем с востока.",
    "Stay level with the cliff rim and fly just beyond its eastern edge.")
glyph(110360, 61538, .28, .285, "Над лесопилкой", "Above the lumberyard",
    "Высоко поднимись над дорогой, ведущей к лесопилке из {zone:2395:лесов Вечной Песни}.",
    "Climb high above the road leading to the lumberyard from {zone:2395}.")

glyph = group(midnight, 2413, 61582)
glyph(110365, 61544, .471, .531, "Над алтарём", "Above the altar",
    "Вылети из центрального поселения на запад. Символ прямо над алтарём.",
    "Leave the central settlement to the west and fly directly above the altar.")
glyph(110370, 61549, .446, .629, "Корни на окраине", "Roots at the village edge",
    "Пройди над переплетением светлых корней на границе грибной деревни.",
    "Skim the pale twisted roots at the edge of the mushroom village.")
glyph(110366, 61551, .265, .614, "Гриб на западе", "Western mushroom",
    "Поверни к западной границе леса. Символ над шляпкой большого гриба.",
    "Follow the western edge of the forest and fly across the large mushroom cap.")
glyph(112628, 61545, .345, .236, "Развилка корня", "Forked root",
    "Поднимись над поселением и пройди снизу под развилкой огромного корня.",
    "Climb above the settlement and fly just below the fork of the massive root.")
glyph(110368, 61547, .546, .356, "Под сплетением корней", "Under the root lattice",
    "С юга подлети к решётке из корней, оставаясь под ней.",
    "Approach the lattice from the south and stay under the roots.")
glyph(110369, 61548, .73, .258, "Пруд у водопада", "Pool above the falls",
    "Найди маленький пруд, из которого падает водопад. Пролети низко над водой.",
    "Find the small pool feeding the falls and skim its surface.")
glyph(110367, 61546, .694, .458, "Корневая арка", "Root arch",
    "Зайди с запада под большой дугообразный корень рядом с поселением.",
    "Approach from the west and pass under the tall arched root by the settlement.")
glyph(110364, 61543, .603, .444, "Между ветвями", "Between the branches",
    "К востоку от центрального поселения пройди между ветвями над верхней террасой.",
    "Fly between the branches above the upper terrace east of the central settlement.")
glyph(110371, 61550, .619, .675, "Корень над разломом", "Root above the rift",
    "Поднимись на самый высокий корень за входом в рейд.",
    "Reach the highest root directly behind the raid entrance.")

glyph = group(midnight, 2405, 61583)
glyph(110374, 61556, .357, .611, "Скала за лагерем", "Rock behind the camp",
    "Перелети через лагерь и поднимись на верхушку скалы за ним.",
    "Fly over the camp to the top of the rock immediately behind it.")
glyph(110373, 61555, .372, .5, "Под мостом", "Under the bridge",
    "Опустись ниже настила моста, ведущего к вылазке, и пройди под ним.",
    "Drop below the deck of the bridge leading to the delve and fly underneath.")
glyph(110381, 61560, .36, .374, "Портал форпоста", "Outpost portal",
    "На севере форпоста поднимись высоко над зданием, левее большого портала.",
    "At the north end of the outpost, climb high above the building, just left of the large portal.")
glyph(110377, 61564, .362, .45, "Каменные пики", "Stone pinnacles",
    "На карте {zone:2444:Зубца убийцы} найди группу гигантских сталагмитов и пролети над их верхушками.",
    "Use the {zone:2444} map and skim the tips of the cluster of giant stalagmites.", 2444)
glyph(110379, 61562, .453, .523, "Верхушка скальной гряды", "Rocky pinnacle",
    "Набери высоту над грядой между двумя укреплениями. Символ на самом верху.",
    "Climb to the very top of the crags between the two strongholds.")
glyph(110376, 61558, .549, .456, "Ущелье над вылазкой", "Ravine above the delve",
    "Пройди по центру ущелья, выше входа в вылазку.",
    "Follow the centre of the ravine above the delve entrance.")
glyph(110372, 61552, .513, .627, "Скала у шпиля", "Rock by the spire",
    "От гребня на юге лети к шпилю. Символ над вершиной скалы перед ним.",
    "Fly north from the ridge towards the spire and skim the rocky outcrop in front of it.")
glyph(110380, 61561, .651, .719, "Щупальце над цитаделью", "Tendril over the citadel",
    "Поднимись над укреплениями на северо-востоке и пройди у вершины высокого щупальца.",
    "Climb over the northeastern fortifications and fly past the tip of the tall tendril.")
glyph(110382, 61559, .492, .876, "Высоко над южной ямой", "High above the southern pit",
    "На южном краю зоны набери высоту. Символ высоко над щупальцами в котловине мирового босса.",
    "Climb high at the southern edge of the zone. The glyph hangs far above the tendrils in the world boss basin.")
glyph(110378, 61563, .389, .761, "Среди кораллов", "Among the coral",
    "Ищи над камнем между высокими коралловыми наростами к западу от лагеря.",
    "Look above the rock among tall coral growths west of the camp.")
glyph(110375, 61557, .399, .71, "Край горы", "Mountain lip",
    "От кораллов лети к вершине на севере и пройди вдоль края обрыва.",
    "Climb north from the coral to the summit and follow the cliff edge.")

-- https://www.wowhead.com/guide/skyriding/glyph-locations-khaz-algar
-- The Ringing Deeps use the revised zone map, including the eastern extension.
-- https://github.com/zarillion/handynotes-plugins/blob/master/plugins/11_TheWarWithin/zones/ringing_deeps.lua
local algar = collection(2181, 447195, "Символы полёта", "Skyriding glyphs",
    "Для {achievement:40702} нужны 40 символов в четырёх зонах. Прогресс общий для отряда. Высота и ориентиры указаны в подсказках к точкам.",
    "{achievement:40702} requires 40 glyphs across four zones. Your Warband shares progress. Each waypoint hint gives the height or a nearby landmark.")

glyph = group(algar, 2248, 40166)
glyph(69241, 40667, .479, .266, "Вершина над столицей", "Summit above the capital",
    "Лети на север от города и поднимись чуть выше острия горы.",
    "Fly north from the city and pass just over the mountain tip.")
glyph(69242, 40668, .562, .178, "Гребень над рекой", "Ridge above the river",
    "Держись у вершины горы на стороне, обращённой к реке.",
    "Follow the river-facing ridge just below the summit.")
glyph(67178, 40152, .757, .222, "Северо-восточный остров", "Northeastern island",
    "Пересеки пролив и поднимись на самую высокую точку острова.",
    "Cross the channel and climb to the island’s highest peak.")
glyph(69243, 40669, .782, .426, "Гора над медоварней", "Peak above the meadery",
    "Набери высоту над медоварней. Символ над вершиной горы.",
    "Climb above the meadery to the summit overlooking it.")
glyph(69245, 40671, .719, .472, "Под мостом у медоварни", "Meadery bridge",
    "От медоварни лети на запад и снизься под пролёт моста.",
    "Head west from the meadery and drop under the bridge span.")
glyph(69244, 40670, .621, .449, "Скала над террасами", "Rock above the terraces",
    "Пройди над утёсом южнее входа в вылазку, на уровне верхней террасы.",
    "Skim the crag south of the delve entrance by the upper terrace.")
glyph(69240, 40666, .683, .718, "Юго-восточная скала", "Southeastern crag",
    "На островке к юго-востоку от берега поднимись над одинокой скалой.",
    "Climb over the lone rock on the islet southeast of the coast.")
glyph(69239, 40665, .445, .797, "Южная башня", "Southern tower",
    "Облети верхний ярус башни с моря. Символ с южной стороны.",
    "Approach from the sea and circle the south face of the tower’s highest storey.")
glyph(69237, 40663, .231, .585, "Западный пик", "Western peak",
    "Набери высоту заранее и пройди над самой вершиной западной горы.",
    "Gain height on the approach and cross the very top of the western mountain.")
glyph(69238, 40664, .379, .409, "Под кроной на утёсе", "Clifftop canopy",
    "На верхней площадке найди дерево. Влети под крону с запада.",
    "Find the tree on the upper terrace and slip under its canopy from the west.")

glyph = group(algar, 2214, 40703)
glyph(69247, 40673, .427, .101, "Над входом в подземелье", "Dungeon roof",
    "Поднимись от входа к своду пещеры прямо над зданием.",
    "Climb from the entrance to the cavern ceiling directly above the building.")
glyph(69246, 40672, .448, .315, "Между трубами", "Among the pipes",
    "На верхнем ярусе города пройди между трубами, ведущими к главному зданию.",
    "At the top of town, weave between the pipes feeding the main building.")
glyph(69248, 40674, .531, .315, "Вершина над шахтой", "Peak over the mines",
    "От входа в шахту поднимись на самый верх горы.",
    "Follow the rock face above the mine entrance to the summit.")
glyph(69249, 40675, .653, .345, "Средний водопад", "Middle cascade",
    "Выбери средний поток и поднимись к его истоку.",
    "Follow the middle waterfall all the way up to its source.")
glyph(69250, 40676, .52, .562, "Над рельсами", "Peak above the rails",
    "От железной дороги набери высоту до вершины скалы над путями.",
    "Climb from the railway tracks to the peak above them.")
glyph(69253, 40679, .588, .661, "Постройки у свода", "Structures by the ceiling",
    "На юге шахты ищи в узком просвете между крышами и сводом.",
    "On the south side of the mine, fly between the roofs and the cavern ceiling.")
glyph(69252, 40678, .595, .95, "Южные сталагмиты", "Southern stalagmites",
    "На южном краю пещеры облети верхушки сталагмитов у раскопа.",
    "Circle the stalagmite tips by the dig at the southern end of the cavern.")
glyph(69251, 40677, .451, .662, "Водопад на нижний ярус", "Falls into the depths",
    "Поднимись к своду над водопадом, который низвергается в {zone:2255}.",
    "Climb to the ceiling above the falls leading down to {zone:2255}.")
glyph(69254, 40680, .423, .518, "Каскад над вылазкой", "Falls above the delve",
    "Поднимись вдоль водопада над входом в вылазку к самому верхнему уступу.",
    "Follow the falls above the delve entrance to the highest shelf.")

glyph = group(algar, 2215, 40704)
glyph(69258, 40684, .699, .442, "Сторожевая башня", "Watchtower",
    "На верхнем ярусе башни облети северную сторону.",
    "Circle the north side of the watchtower’s top floor.")
glyph(69256, 40682, .573, .328, "Два сталактита", "Twin stalactites",
    "Поднимись почти до свода и пройди рядом с парой длинных сталактитов.",
    "Climb close to the ceiling and skim the two long stalactites.")
glyph(69259, 40685, .628, .072, "Холм на острове", "Island hill",
    "Над северо-восточным островом снизься к вершине небольшого холма.",
    "Descend to the hilltop on the northeastern island.")
glyph(69263, 40689, .457, .124, "Северный мост", "Northern bridge",
    "Зайди с воды и пройди под мостом в северной части зоны.",
    "Approach over the water and dive below the northern bridge.")
glyph(69261, 40687, .354, .339, "Правая башня монастыря", "Right priory tower",
    "Развернись лицом ко входу и взлети к вершине правой башни.",
    "Face the priory entrance and climb to the top of the tower on your right.")
glyph(69262, 40688, .308, .516, "Обломки судна", "Shipwreck",
    "Спустись к берегу и пройди над самой высокой частью остова корабля.",
    "Glide down to the shore and skim the highest point of the wreck.")
glyph(69260, 40686, .433, .528, "Крыша у таверны", "Roof by the inn",
    "К западу от таверны пройди над крышей соседнего дома.",
    "Fly just above the roof of the house west of the inn.")
glyph(69264, 40690, .576, .646, "Под причалом дирижабля", "Under the airship dock",
    "Снизься ниже посадочной площадки и пройди под настилом у дирижабля.",
    "Drop below the landing platform and pass underneath the airship dock.")
glyph(69257, 40683, .636, .655, "Щель у свода", "Gap in the ceiling",
    "Над южным проходом поднимись между двумя сталактитами у самого свода.",
    "Above the southern passage, fly between the two stalactites at the ceiling.")
glyph(69255, 40681, .629, .518, "Каменный клык", "Stone fang",
    "От свода спустись к острию высокого сталагмита.",
    "Dive from the ceiling towards the tip of the tall stalagmite.")

glyph = group(algar, 2255, 40705)
glyph(69265, 40691, .634, .137, "Между каменными столбами", "Between the pillars",
    "Лети в просвет между двумя столбами. Обойди паутинные гнёзда по краям.",
    "Slip between the two pillars, clear of the web nests on either side.")
glyph(69266, 40692, .467, .213, "Скала над крепостью", "Rock over the fortress",
    "Поднимись высоко над нерубской крепостью, к каменному выступу у свода.",
    "Climb far above the nerubian fort to the rocky outcrop by the ceiling.")
glyph(69267, 40693, .251, .406, "Корни над озером", "Roots above the lake",
    "От озера поднимись почти к своду. Осмотри верхнюю сторону корней.",
    "Climb high above the lake and skim the roots near the ceiling.")
glyph(69269, 40695, .133, .335, "Свод над ямой", "Ceiling above the pit",
    "Используй карту {zone:2213:Города Нитей}. В западной части города взлети над ямой к своду.",
    "Use the {zone:2213} map. Climb from the pit on the west side of the city to the ceiling.", 2213)
glyph(69268, 40694, .431, .57, "Верхушка башни", "Tower tip",
    "Пройди над шпилем башни у западного края города.",
    "Skim the tower spire at the western edge of the city.")
glyph(69273, 40699, .576, .576, "Под приподнятым зданием", "Beneath the raised building",
    "Снизься к опорам и залети в просвет под зданием.",
    "Drop to the supports and fly through the opening beneath the building.")
glyph(69270, 40696, .586, .898, "Паутинный настил", "Web platform",
    "У восточного края города найди широкую паутинную площадку. Символ над ней.",
    "Find the broad web platform east of the city and skim its surface.")
glyph(69271, 40697, .663, .851, "Под паутинным мостом", "Under the web bridge",
    "У восточного входа в глубины снизься под паутинный мост.",
    "At the eastern entrance to the depths, sweep under the web bridge.")
glyph(69272, 40698, .732, .841, "Гнёзда у свода", "Nests by the ceiling",
    "Набери высоту до гнёзд под сводом, держись сбоку от паутины.",
    "Climb to the nests near the ceiling and pass beside the webs.")
glyph(69275, 40701, .654, .517, "Свод над долиной", "Ceiling above the valley",
    "Лети над серединой долины почти вплотную к своду.",
    "Cross the middle of the valley just below the cavern roof.")
glyph(69274, 40700, .705, .252, "Сталактиты у границы", "Stalactites by the border",
    "У перехода в {zone:2214} пройди между сталактитами на самом верху.",
    "Weave between the highest stalactites near the passage to {zone:2214}.")

-- Source maps, active story variants and chest routes:
-- https://www.wowhead.com/achievement=61906/glory-of-the-midnight-delver
-- https://www.wowhead.com/achievement=61901/midnight-leave-no-treasure-unfound
-- https://www.wowhead.com/guide/midnight/delves-season-companion-nemesis-rewards-locations
-- https://www.method.gg/guides/the-grudge-pit-delve-guide
-- https://www.wowhead.com/achievement=61898/the-gulf-of-memory-discoveries
-- https://www.icy-veins.com/wow/gnarldor-isle-delve-guide
-- https://www.icy-veins.com/wow/aztarec-delve-guide
-- https://www.wowhead.com/guide/the-war-within/achievements/glory-of-the-delver
-- https://www.wowhead.com/achievement=40438/glory-of-the-war-within-delver
-- https://www.wowhead.com/achievement=40506/the-war-within-leave-no-treasure-unfound
-- {story:achievementID:criteriaID} uses client IDs from https://wago.tools/db2/CriteriaTree?build=12.1.7.71240
local entrances = {}
local function delve(guide, map, discoveries, zone, x, y, criterion, stories, hint, englishHint)
    local add = group(guide, map, discoveries)
    local link = ("{achievement:%d}. "):format(stories)
    local lore = guide == atlas.mountGuides[2773] and 61741 or 40537
    add(criterion, stories, x, y, "Вход в вылазку", "Delve entrance",
        link .. hint, link .. englishHint, zone, lore)
    guide.sections[#guide.sections].storyAchievement = stories
    local entrance, place = guide.points[#guide.points], atlas.sourceUiMaps[map]
    entrance.boss, entrance.englishBoss = place[1] .. " · вход", place[2] .. " · entrance"
    entrances[discoveries] = #guide.points
    return add
end

local depths = collection(2773, 1261349, "Вылазки Midnight", "Midnight delves",
    "Наведи курсор на строку «Вход в вылазку», чтобы узнать, какие сюжеты остались для {achievement:61741}. В каждой из 12 вылазок по три прочных сундука для {achievement:61901}. Все 36 можно собрать на 1-м уровне.",
    "Hover over a delve entrance to see your story progress for {achievement:61741}. Each of the 12 delves has three Sturdy Chests for {achievement:61901}. You can collect all 36 on Tier 1.")

local chest = delve(depths, 2525, 61895, 2393, .393, .317, 111025, 61728,
    "Вход на корабле в гавани. В сюжете «{story:61728:111010}» настрой два первых кристалла и вернись в круглый зал. Все сундуки там.",
    "Board the ship in the harbour. In {story:61728:111010}, focus the first two crystals and return to the round hall for all three chests.")
chest(111272, 94027, .416, .482, "Западный край зала", "Western rim",
    "Начни у западной стены круглого зала перед боссом.",
    "Start along the west wall of the round chamber before the boss.")
chest(111273, 94045, .456, .454, "Северо-западная дуга", "Northwestern arc",
    "От западной стены двигайся по дуге на северо-восток, оставаясь в том же зале.",
    "Follow the curve northeast from the west wall without leaving the chamber.")
chest(111271, 94026, .53, .431, "Восток круглого зала", "East side of the hall",
    "Перейди на восточную сторону того же зала. До боковых коридоров идти не нужно.",
    "Cross to the east side of the hall before the side passages.")

chest = delve(depths, 2547, 61894, 2393, .405, .536, 111023, 61726,
    "Все три тайника на основном этаже. Собери их до перехода через портал, например в сюжете «{story:61726:110994}».",
    "All three chests are on the main level. Collect them before taking a portal, for example during {story:61726:110994}.")
chest(111258, 94030, .293, .547, "Западное крыло", "West wing",
    "Начни на западе главного этажа, чуть южнее середины карты.",
    "Start just south of the midpoint of the west wing on the main floor.")
chest(111256, 94018, .31, .125, "Северный край", "Northern rim",
    "Оставайся на том же этаже и иди вдоль западной стороны до северного края.",
    "Stay on this floor and follow the west side to the northern rim.")
chest(111257, 94029, .813, .32, "Восточное крыло", "East wing",
    "Перейди на противоположную сторону главного этажа, в северную часть восточного крыла.",
    "Cross the main floor and check the north end of the east wing.")

chest = delve(depths, 2545, 61893, 2424, .477, .415, 111022, 61725,
    "Удобно собрать все три в сюжете «{story:61725:110986}». Обойди здание у точки воскрешения и спускайся к южной лестнице.",
    "{story:61725:110986} works for all three. Circle the building at the respawn point and work south towards the stairs.")
chest(111260, 94019, .097, .503, "Уступ за зданием", "Ledge behind the building",
    "На западе обогни здание у точки воскрешения. За ним есть узкий выступ.",
    "On the west side, circle the building by the respawn point and check the ledge behind it.")
chest(111259, 94015, .224, .61, "Куст под деревом", "Bush under the tree",
    "У основания огромного дерева загляни за куст.",
    "Look behind the bush at the base of the enormous tree.")
chest(111261, 94033, .409, .868, "Кромка лестницы", "Staircase ledge",
    "Иди к южной лестнице и выйди на узкий выступ сбоку от ступеней.",
    "Follow the southern stairs to the narrow lip beside the steps.")

chest = delve(depths, 2502, 61892, 2395, .454, .859, 111024, 61727,
    "Вход в маленькой пещере на юге. В сюжете «{story:61727:111003}» можно обойти все тайники без темноты из сюжета «{story:61727:111005}».",
    "Enter the small cave in the south. {story:61727:111003} lets you search without the darkness of {story:61727:111005}.")
chest(111253, 94001, .547, .85, "Юг анклава", "South end",
    "Начни с южного конца карты. Остальные тайники лежат почти строго к северу.",
    "Start at the southern end of the map. The other two chests lie almost due north.")
chest(111254, 94002, .547, .485, "Середина анклава", "Central chamber",
    "Иди на север до середины карты. Проверь центр перед переходом дальше.",
    "Head north to the middle of the map and check the centre before moving on.")
chest(111255, 94028, .56, .346, "Север анклава", "North end",
    "От среднего сундука иди на север и немного вправо по карте.",
    "From the middle chest, continue north and slightly east on the map.")

chest = delve(depths, 2535, 61863, 2395, .638, .803, 111026, 61729,
    "Вход в храме на перевале. В сюжете «{story:61729:111000}» можно забрать все три сундука по пути вдоль воды.",
    "Enter the temple at the pass. {story:61729:111000} allows you to pick up all three along the water.")
chest(111250, 94014, .483, .505, "За статуей", "Behind the statue",
    "Обойди статую в центре и посмотри на её основание сзади.",
    "Circle the central statue and check the back of its base.")
chest(111150, 94000, .531, .579, "В воде под мостом", "In the water",
    "Спустись с моста прямо в воду и загляни под настил.",
    "Drop into the water and look beneath the bridge deck.")
chest(111151, 94038, .531, .653, "Уступ у воды", "Waterside ledge",
    "От моста двигайся на юг. Поднимись на уступ у самой воды.",
    "Walk south from the bridge and climb onto the ledge by the water.")

chest = delve(depths, 2504, 61896, 2437, .254, .844, 111027, 61730,
    "Ищи вход в пещере. Спустись в склепы и отключай ряды копий рычагами на стенах. Подойдёт сюжет «{story:61730:111008}».",
    "Enter the cave and descend into the crypts. Use the wall levers to retract the spears. {story:61730:111008} works for all three.")
chest(111274, 94020, .575, .845, "Южный склеп", "Southern crypt",
    "На нижней карте иди к югу. За ловушкой проверь край помещения.",
    "On the lower map, head south and check the edge of the room beyond the trap.")
chest(111276, 94037, .469, .499, "Центр склепов", "Central crypt",
    "Вернись к середине нижнего этажа. Перед переходом через копья найди рычаг.",
    "Return to the middle of the lower floor and find the lever before crossing the spear trap.")
chest(111275, 94034, .217, .362, "Западный склеп", "Western crypt",
    "От центра иди на северо-запад до крайнего западного помещения на этом этаже.",
    "Go northwest from the centre to the westernmost room on this floor.")

chest = delve(depths, 2505, 61898, 2413, .367, .496, 111028, 61731,
    "В сюжете «{story:61731:110999}» хорошо видно корни. Два соседних сундука на северо-востоке находятся на разной высоте.",
    "Try {story:61731:110999} for a clear view of the roots. The two close northeastern chests are at different heights.")
chest(111262, 94016, .398, .266, "Западный тайник", "Western cache",
    "Сначала осмотри северо-западную часть зала. Остальные два тайника к востоку, у корней.",
    "Sweep the northwest of the chamber first. The remaining pair are east by the roots.")
chest(111263, 94023, .543, .252, "У развилки корней", "Fork of the roots",
    "Ищи у северной стороны переплетённых корней. Второй сундук рядом, выше и восточнее.",
    "Look along the north side of the tangled roots. The other chest is higher and slightly farther east.")
chest(111264, 94041, .555, .262, "На верхней ветви", "High branch",
    "Взойди на корень у 50,9 / 25,7. Иди вверх по левой ветви. У 55,0 / 26,8 прижмись к внутреннему краю и открой сундук снизу.",
    "Step onto the root at 50.9 / 25.7 and follow the left branch up. Hug the inside edge at 55.0 / 26.8 to loot from below.")

chest = delve(depths, 2510, 61897, 2413, .705, .649, 111021, 61724,
    "Собери все три в сюжете «{story:61724:110982}». Начни со спуска слева, затем обойди арену по часовой стрелке.",
    "{story:61724:110982} works for all three. Start on the left side of the entrance ramp and circle clockwise.")
chest(111270, 94039, .371, .287, "Уступ слева", "Left ledge",
    "На спуске от входа сверни на левый уступ и обойди камни.",
    "Turn onto the left ledge halfway down the entrance ramp and check behind the rocks.")
chest(111269, 94022, .699, .316, "Холм у второго входа", "Hill by the side entrance",
    "В северо-восточном углу поднимись на холм справа от закрытого входа.",
    "Climb the hill to the right of the unused entrance in the northeast corner.")
chest(111268, 94021, .676, .595, "Три гриба", "Three giant mushrooms",
    "Напротив входа взойди на левый наклонный гриб. Вдоль стены переберись на правую шляпку или открой сундук снизу.",
    "Opposite the entrance, climb the sloping mushroom on the left. Follow the wall to the right cap or loot from just below it.")

chest = delve(depths, 2506, 61900, 2405, .373, .483, 111030, 61733,
    "В сюжете «{story:61733:110992}» между площадками можно перемещаться через портал. Два восточных сундука стоят по разные стороны от центра.",
    "{story:61733:110992} provides a teleporter between the platforms. The eastern pair sit on opposite sides of the centre.")
chest(111265, 94017, .418, .537, "Западная площадка", "Western platform",
    "Проверь западную сторону, чуть южнее середины карты, до перехода на восток.",
    "Search the west side just south of the midpoint before crossing east.")
chest(111266, 94025, .582, .415, "Северо-восточная площадка", "Northeastern platform",
    "Перейди на восточную сторону и сверни на север.",
    "Cross to the east and turn north.")
chest(111267, 94044, .586, .604, "Юго-восточная площадка", "Southeastern platform",
    "От предыдущего тайника иди прямо на юг по восточному краю.",
    "Head due south from the previous chest along the eastern edge.")

chest = delve(depths, 2528, 61899, 2405, .548, .47, 111029, 61732,
    "В сюжете «{story:61732:110988}» проще перемещаться между этажами. Проверь два тайника на одной карте и западный на другой.",
    "{story:61732:110988} makes it easier to switch floors. Two chests share one map and the western chest uses the other.")
chest(111278, 94042, .381, .49, "Западная сторона", "West side",
    "На карте первого яруса иди к западному краю центрального зала.",
    "Search the western side of the central hall on the first map.")
chest(111279, 94043, .497, .506, "Центр второго яруса", "Centre of the second level",
    "Смени ярус и вернись к центру карты. Координаты относятся к этому этажу.",
    "Change levels and return to the map centre. The coordinates refer to this floor.", 2571)
chest(111277, 94024, .601, .408, "Северо-восток второго яруса", "Upper northeast",
    "От центрального сундука двигайся на северо-восток на том же этаже.",
    "Head northeast from the middle chest on the same floor.", 2571)

chest = delve(depths, 2633, 63171, 2512, .712, .565, 115870, 63436,
    "Справа от входа у столба есть завеса для перемещения на другой конец вылазки. Оставь её для дальнего сундука.",
    "A veil at the pillar to the right of the entrance takes you across the delve. Save it for the far chest.")
chest(114798, 96803, .252, .737, "Западная сторона арены", "West side of the arena",
    "Осмотри юго-западную часть арены, затем двигайся к самому югу карты.",
    "Search the southwest side of the arena and continue to the southern tip of the map.")
chest(114799, 96806, .486, .949, "Южная граница", "Southern edge",
    "Дойди до самого южного края вылазки, почти по центру карты.",
    "Walk to the southernmost edge of the delve near the middle of the map.")
chest(114800, 96807, .4311, .233, "Северная сторона арены", "North side of the arena",
    "Перейди на противоположную сторону арены. Проверь северную часть чуть западнее центра.",
    "Cross the arena and check the north end slightly west of centre.")

chest = delve(depths, 2635, 63170, 2512, .644, .778, 115869, 63437,
    "Вход на островке к югу от основной зоны. Все три сундука доступны в любом сюжете.",
    "The entrance is on the small island to the south. All three chests are available in any story.")
chest(114794, 96802, .604, .682, "Юго-восток острова", "Southeastern island shore",
    "Сначала осмотри юго-восточную часть острова. Отсюда иди к середине вылазки.",
    "Start in the southeast of the island, then work towards the middle of the delve.")
chest(114795, 96804, .524, .409, "Середина острова", "Middle of the island",
    "От первого тайника иди на северо-запад до середины острова.",
    "Head northwest from the first cache to the middle of the island.")
chest(114796, 96805, .2844, .3815, "Западный берег", "Western shore",
    "От среднего сундука держись на запад. Проверь и кромку берега, и склон чуть севернее.",
    "Go west from the middle chest. Check both the shoreline and the slope just to its north.")

local names = atlas.referenceNames.npc
names[262455] = names[262455] or { "Азта'рек", "Azta'rec" }
names[221427] = names[221427] or { "Зеквир", "Zekvir" }
names[236626] = names[236626] or { "Бур-босс", "The Underpin" }
names[244753] = names[244753] or { "Принцесса Нексуса Ки'веза", "Nexus-Princess Ky'veza" }
names[210759] = names[210759] or { "Бранн Бронзобород", "Brann Bronzebeard" }

local lair = point(depths, 2512, .5123, .307, "Вход в логово", "Lair entrance")
depths.sections[#depths.sections + 1] = {
    key = "curios", title = "Боевые и полезные диковинки", englishTitle = "Combat and utility curios",
    text = "Для {achievement:61723} нужны все боевые и полезные диковинки {npcID:156837} не ниже 4-го ранга. Улучшения ищи в финальных сундуках многообещающих вылазок высоких уровней.",
    englishText = "{achievement:61723} requires all combat and utility curios for {npcID:156837} at rank 4 or higher. Look for upgrades in the final chests of high-tier Bountiful Delves.",
    completionAchievement = 61723,
}
depths.sections[#depths.sections + 1] = {
    key = "nemesis", title = "Сезонный противник", englishTitle = "Seasonal nemesis",
    text = ("Достаточно победы в одном сезоне. Во 2-м заверши вылазку 7-го уровня с запасом хотя бы в одну жизнь, затем победи {npcID:262455} в логове {point:%d} на сложности «?» для {achievement:63326}. Можно в группе."):format(lair),
    englishText = ("A win in either season counts. In Season 2, finish a Tier 7 delve with at least one revive left, then defeat {npcID:262455} in the lair {point:%d} on ? difficulty for {achievement:63326}. Groups count."):format(lair),
    liveProgress = true, completionCriterion = { achievement = 61906, assets = { 61797, 63326 } },
}

local caverns = collection(2230, 452779, "Вылазки The War Within", "The War Within delves",
    "Наведи курсор на строку «Вход в вылазку», чтобы узнать, какие сюжеты остались для {achievement:40537}. В 15 вылазках спрятаны 62 прочных сундука для {achievement:40506}. Доступ к ним зависит от сюжета дня.",
    "Hover over a delve entrance to see your story progress for {achievement:40537}. The 15 delves contain 62 Sturdy Chests for {achievement:40506}. Today's story determines which passages are open.")

chest = delve(caverns, 2250, 40807, 2248, .621, .427, 68736, 40526,
    "Первые три сундука лежат в трёх больших залах по порядку. Четвёртый ищи в коридоре к боссу.",
    "Visit the three large rooms in order, then check the passage to the boss for the fourth chest.")
chest(69525, 83665, .462, .198, "Слева в первом зале", "First room on the left",
    "Из входного коридора сразу поверни налево, в северо-западный угол.",
    "Turn left out of the entrance corridor and check the northwest corner.")
chest(69527, 83698, .623, .529, "Ящики второго зала", "Second room crates",
    "Зайди за юго-западный помост и поднимись на него по ящикам.",
    "Go behind the southwest platform and climb the crates to reach the top.")
chest(69524, 83683, .743, .702, "За точкой воскрешения", "Beyond the checkpoint",
    "В третьем зале пройди на юг от камня воскрешения до угла.",
    "In the third room, go south from the restoration stone into the corner.")
chest(69526, 83666, .699, .851, "Поворот к боссу", "Bend before the boss",
    "Проверь левый угол коридора перед последним залом.",
    "Check the left corner of the passage just before the last room.")

chest = delve(caverns, 2249, 40803, 2248, .519, .655, 68735, 40525,
    "Начни у воды, затем поднимайся по грибам. Для испытания на 8-м уровне лучше пройти отдельно, чтобы не прыгать в споры.",
    "Start by the water and use the mushrooms to climb. Save the Tier 8 challenge for another run to avoid landing among spores.")
chest(69517, 83702, .587, .468, "Между грибами", "Between the mushrooms",
    "На востоке спустись в воду между двумя огромными грибами.",
    "Drop into the water between two giant mushrooms on the east side.")
chest(69516, 83671, .327, .742, "Западный верхний ярус", "Upper west shelf",
    "Перепрыгни по грибам на самый высокий западный уступ.",
    "Bounce across the mushrooms to the highest shelf in the west.")
chest(69476, 83689, .345, .658, "За водопадом", "Behind the waterfall",
    "Спустись на нижний ярус западной части пещеры и пройди сквозь водопад.",
    "Return to the lower western level and step through the waterfall.")
chest(69518, 83452, .496, .357, "На дне водоёма", "Pool bottom",
    "Нырни в водоём ближе к центру и осмотри дно.",
    "Dive into the pool near the centre and search the bottom.")
chest(69477, 83690, .535, .417, "Верхняя площадка", "High platform",
    "Начни с пружинящего гриба у 58,3 / 56,7 и следуй по цепочке грибов наверх.",
    "Start on the springy mushroom at 58.3 / 56.7 and follow the chain of jumps to the upper platform.")

chest = delve(caverns, 2269, 40806, 2248, .386, .739, 68737, 40527,
    "Проверь левую стену от самого входа. В первом зале нужны оба яруса. Последний сундук за вагонетками у босса.",
    "Hug the left wall from the entrance. Check both levels of the first hall and the carts in the boss room.")
chest(69522, 83440, .452, .147, "Колонна у входа", "Entrance pillar",
    "Сразу у входа обойди колонну слева.",
    "Circle the pillar on the left as soon as you enter.")
chest(69521, 83438, .435, .271, "Скала до развилки", "Rock before the fork",
    "Перед правым поворотом в большой зал заберись на камень слева.",
    "Climb the rock on your left before the right turn into the main chamber.")
chest(69523, 83451, .328, .4, "Заваленная штольня", "Blocked shaft",
    "В первом зале загляни к заваленному проходу справа от подъёма на второй ярус.",
    "Check the blocked tunnel to the right of the ramp in the first hall.")
chest(69520, 83441, .363, .331, "Буровая установка", "Mining rig",
    "Поднимись наверх по рампе и спрыгни на буровую установку.",
    "Take the ramp to the upper level and jump down onto the mining rig.")
chest(69519, 83439, .531, .821, "За вагонетками", "Behind the mine carts",
    "В юго-западном углу зала босса обойди две вагонетки.",
    "Look behind the pair of mine carts in the southwest corner of the boss room.")

chest = delve(caverns, 2251, 40816, 2214, .421, .485, 68738, 40528,
    "Иди по ходу вылазки с севера на юг. Во втором зале спустись с настила в канал под колесом.",
    "Follow the route from north to south. Leave the walkway in the second room to dive under the wheel.")
chest(69560, 83684, .499, .246, "Выход из первого зала", "First room exit",
    "Проверь нишу слева перед коридором во второй зал.",
    "Check the recess on the left before the corridor into room two.")
chest(69562, 83650, .443, .382, "Под водяным колесом", "Under the waterwheel",
    "В западном канале второго зала нырни под колесо.",
    "Dive beneath the wheel in the west channel of the second chamber.")
chest(69561, 83667, .479, .535, "Под площадкой", "Beneath the platform",
    "В коридоре к третьему залу загляни под помост в восточном углу.",
    "Look under the platform in the east corner of the passage to room three.")
chest(69563, 83456, .495, .791, "Завал у рельсов", "Rubble by the tracks",
    "В зале босса у рельсов поверни налево и обойди груду камней.",
    "Turn left at the tracks in the boss room and circle the rubble pile.")

chest = delve(caverns, 2302, 40812, 2214, .699, .377, 68739, 40529,
    "Во втором зале два сундука. Первый у края сразу за подъёмом, второй за каменными шипами напротив.",
    "The second room holds two chests. Check the rim just past the ramp and the rock spires opposite it.")
chest(69544, 83677, .411, .455, "Север первого зала", "North of the first room",
    "Обойди камни у северной стены первого зала.",
    "Check behind the rocks against the north wall of the first chamber.")
chest(69546, 83658, .575, .561, "Южный край помоста", "Southern platform rim",
    "Во втором зале поверни налево сразу после подъёма. Ищи на краю площадки.",
    "Turn left at the top of the ramp into room two and look along the platform edge.")
chest(69545, 83678, .578, .277, "Три сталагмита", "Three stalagmites",
    "На северной стороне того же зала зайди за три сталагмита.",
    "Cross to the north side of the same room and walk behind the three stalagmites.")
chest(69547, 83659, .363, .167, "Два сталагмита", "Twin stalagmites",
    "В зале босса проверь северную стену за парой сталагмитов.",
    "Search behind two stalagmites by the north wall of the boss room.")

chest = delve(caverns, 2396, 41100, 2214, .81, .982, 103746, 41098,
    "От обломков титанов иди к камню призыва. Проверь уступ перед ним и раскоп сразу за ним.",
    "Follow the titan wreckage towards the summoning stone. Check the shelf before it and the dig beyond it.")
chest(102891, 86343, .734, .396, "Голова статуи", "Statue head",
    "На северо-востоке среди обломков найди лежащую голову статуи и загляни за неё.",
    "Look beside the fallen statue head among the titan debris in the northeast.")
chest(102892, 86345, .57, .468, "Скала перед камнем", "Cliff before the stone",
    "До камня призыва заберись на низкую скалу и обойди сталагмит.",
    "Before the summoning stone, climb the small crag and circle the stalagmite.")
chest(102894, 86347, .508, .613, "Раскоп за камнем", "Dig beyond the stone",
    "Пройди мимо камня призыва к месту раскопок со следами крови.",
    "Pass the summoning stone and check the bloodstained dig site.")
chest(102893, 86346, .335, .592, "Между хижинами", "Between the huts",
    "Перед последним боссом пройди между двумя гоблинскими хижинами.",
    "Walk between the two goblin huts just before the final boss.")

chest = delve(caverns, 2312, 40808, 2215, .711, .311, 68741, 40531,
    "Два восточных тайника находятся на разных ярусах. Начни с воды и поднимайся к верхним грибам.",
    "The eastern pair sit at different heights. Start in the water and climb towards the upper mushrooms.")
chest(69528, 83691, .633, .453, "Восточный водоём", "Eastern pool",
    "Нырни на восточной стороне пещеры и осмотри дно.",
    "Dive to the bottom of the pool on the east side of the cavern.")
chest(69529, 83672, .402, .621, "Скала у гриба", "Rock by the mushroom",
    "На юге заберись на камень над водой рядом с грибом.",
    "Climb the rock beside the mushroom above the water to the south.")
chest(69530, 83652, .5, .215, "Красная листва", "Red foliage",
    "Поднимись на второй ярус у северной стены. Ищи рядом с красными листьями.",
    "Climb to the second level by the north wall and look beside the red leaves.")
chest(69531, 83455, .688, .406, "Верх восточной скалы", "Upper eastern rocks",
    "На верхнем ярусе обойди камни с востока. Держись в стороне от спор.",
    "Circle the rocks on the upper east ledge, keeping clear of the spores.")

chest = delve(caverns, 2277, 40809, 2215, .346, .468, 68740, 40530,
    "У входа сначала поверни налево. Один сундук лежит в нише, к другому нужно спрыгнуть от башни.",
    "Turn left as soon as you enter. One chest is in a recess, another is a drop from the tower.")
chest(69532, 83688, .777, .362, "Ниша у входа", "Entrance alcove",
    "Загляни в маленькую нишу слева от входа.",
    "Check the small alcove immediately left of the entrance.")
chest(69533, 83670, .709, .444, "Прыжок от башни", "Tower drop",
    "Иди влево к башне. Спрыгни на высокие растения рядом со стойками и двумя копьями.",
    "Keep left towards the tower and drop onto the tall plants beside the racks and two polearms.")
chest(69535, 83454, .392, .744, "Южная оружейная", "Southern armoury",
    "В южной комнате с оружием проверь левую стену.",
    "Enter the small armoury at the southern end and check the left wall.")
chest(69534, 83701, .4, .367, "Площадка под кораблём", "Below the ship",
    "С левого борта корабля босса спрыгни на площадку у северо-западной башни.",
    "Jump off the left side of the boss ship onto the ledge by the northwest tower.")

chest = delve(caverns, 2301, 40813, 2215, .506, .532, 68742, 40532,
    "Не упусти первый сундук на дне водоёма после спуска. Следующие два стоят на противоположных краях пропасти.",
    "Dive for the first chest where you land. The next pair sit on opposite sides of the drop.")
chest(69551, 83453, .523, .137, "Вода под входом", "Entrance pool",
    "Сразу после первого спуска нырни в водоём, куда приземлился.",
    "Dive into the pool where you land after the first drop.")
chest(69549, 83668, .435, .608, "Западный обрыв", "Western drop",
    "На западе проверь южный угол у обрыва.",
    "Follow the western ledge to the south corner beside the drop.")
chest(69550, 83700, .726, .618, "Камень у точки воскрешения", "Checkpoint boulder",
    "На востоке обойди огромный валун возле камня воскрешения.",
    "Go behind the large boulder beside the restoration stone in the east.")
chest(69548, 83685, .485, .693, "Север зала босса", "North end of the boss room",
    "В последнем зале поверни к скале в северном углу.",
    "Check the rock in the north corner of the last chamber.")

chest = delve(caverns, 2310, 40810, 2215, .655, .615, 68743, 40533,
    "В сюжете «{story:40533:68778}» сундуки скрыты в теневой фазе. Закончи вылазку и вернись за ними в обычном мире.",
    "In {story:40533:68778} the chests are hidden while you are phased. Finish the delve and backtrack in the normal realm.")
chest(69536, 83679, .511, .651, "Комната слева", "Left room",
    "Зайди в здание на первой площадке и поверни в маленькую комнату слева.",
    "Enter the building on the first platform and turn into the small room on the left.")
chest(69538, 83660, .274, .264, "За камнями", "Behind the rocks",
    "На северо-западе зайди за крупные камни в углу.",
    "Check behind the cluster of rocks in the northwest corner.")
chest(69539, 83696, .561, .241, "Узкий карниз", "Narrow ledge",
    "На второй площадке обойди здание справа по узкому внешнему карнизу.",
    "Follow the narrow ledge around the right side of the second building.")
chest(69537, 83680, .667, .145, "Куст за ареной", "Bush beyond the arena",
    "Перейди на площадку севернее босса и загляни за куст.",
    "Cross to the platform north of the boss and check behind the bush.")

chest = delve(caverns, 2347, 40814, 2255, .466, .257, 68746, 40536,
    "Для верхней балки пригодится крюк из сюжета «{story:40536:68787}». В сюжете «{story:40536:68788}» закрыт путь к двум тайникам над сокровищницей.",
    "{story:40536:68787} supplies a grapple for the high beam. {story:40536:68788} blocks the two caches above the treasure room.")
chest(69555, 83649, .505, .462, "Правый коридор", "Right corridor",
    "В первом большом зале сверни направо у сокровищницы и проверь угол коридора.",
    "Turn right by the treasure room in the first hall and search the corner.")
chest(69553, 83661, .363, .105, "Балка под потолком", "Ceiling beam",
    "В сюжете «{story:40536:68787}» зацепись крюком за верхнюю балку на севере.",
    "In {story:40536:68787}, grapple onto the high wooden beam at the north end.")
chest(69552, 83681, .46, .461, "Столб над сокровищницей", "Pillar over the treasure room",
    "После босса задержись перед провалом. Спрыгни на столб чуть ниже дороги с запада.",
    "After the boss, stop before the hole. Drop onto the pillar just below the west side of the path.")
chest(69554, 83662, .425, .477, "Нижняя балка", "Lower beam",
    "Со столба спрыгни на деревянную балку западнее и чуть ниже.",
    "From the pillar, jump onto the wooden beam immediately below and to the west.")

chest = delve(caverns, 2299, 40815, 2213, .581, .658, 68744, 40534,
    "В сюжете «{story:40534:68782}» открыты все три пути. В других сюжетах часть проходов может быть перекрыта.",
    "{story:40534:68782} opens all three paths. Other stories can seal off part of the route.")
chest(69558, 83664, .359, .346, "Статуя у лестницы", "Statue by the stairs",
    "До спуска по лестнице обойди статую справа от входа.",
    "Before going downstairs, walk behind the statue to the right of the entrance.")
chest(69556, 83682, .637, .324, "Северная решётка", "Northern grate",
    "Ищи у решётки между северным и северо-восточным залами. В сюжете «{story:40534:68780}» проход закрыт.",
    "Check the grate between the north and northeast rooms. {story:40534:68780} closes this passage.")
chest(69557, 83663, .396, .693, "Южная решётка", "Southern grate",
    "Иди от юго-западного зала к южному. В сюжете «{story:40534:68779}» проход к решётке закрыт.",
    "Follow the corridor from the southwest room to the south room. {story:40534:68779} blocks this grate.")
chest(69559, 83697, .72, .888, "Юго-восточный зал", "Southeastern room",
    "В юго-восточном зале пройди в дальний южный угол.",
    "Go to the far south corner of the southeastern chamber.")

chest = delve(caverns, 2259, 40811, 2255, .555, .749, 68745, 40535,
    "До погружения обойди воду справа ради первого тайника. В основной пещере остальные три спрятаны у кораллов.",
    "Circle the pool on the right before diving for the first time. The remaining three chests are by corals in the main cave.")
chest(69543, 83651, .597, .247, "Кораллы у входа", "Entrance coral",
    "Обойди место погружения и загляни за кораллы в восточном углу.",
    "Walk around the dive point and check behind the coral in the eastern corner.")
chest(69540, 83686, .647, .493, "Верх рифа", "Reef top",
    "При входе в главную пещеру поверни налево. Спрыгни с верхней площадки на риф.",
    "Turn left entering the main cave and drop from the platform onto the reef.")
chest(69541, 83687, .447, .497, "У светящегося здания", "Glowing structure",
    "В центре загляни за кораллы рядом со светящейся постройкой.",
    "In the middle chamber, check behind the coral by the glowing building.")
chest(69542, 83669, .351, .586, "Западный коридор", "Western corridor",
    "В проходе к последнему залу обойди кораллы южнее камня воскрешения.",
    "On the way to the final chamber, circle the coral south of the restoration stone.")

chest = delve(caverns, 2420, 41101, 2346, .352, .522, 103747, 41099,
    "Проверь нижнюю и верхнюю части шлюза. Последний тайник внутри сокровищницы, справа от наград.",
    "Search both levels of the sluice. The last hidden chest is inside the treasure room, right of the rewards.")
chest(102898, 86790, .334, .733, "На уровне воды", "Waterline",
    "Выйдя в основную часть шлюза, поверни налево и спустись на площадку у воды.",
    "Turn left as you enter the main pit and drop to the platform at water level.")
chest(102900, 86789, .776, .395, "Металлическая балка", "Metal beam",
    "На верхнем ярусе сверни вправо и пройди по балке к краю над нижними площадками.",
    "Turn right on the upper level and cross the beam to the lip overlooking the lower platforms.", 2422)
chest(102897, 86787, .61, .639, "Бак у босса", "Tank by the boss",
    "Справа от площадки босса загляни за бак с жидкостью.",
    "Look behind the fluid tank to the right of the boss platform.")
chest(109140, 86788, .768, .75, "Боковая ниша сокровищницы", "Treasure room recess",
    "В сокровищнице пройди направо от обычных сундуков с наградой.",
    "Once in the treasure room, walk to the right of the regular reward chests.")

chest = delve(caverns, 2455, 42679, 2371, .551, .481, 106405, 42771,
    "Ориентируйся по кольцам центрального зала. Для прохода сквозь преграды используй {spell:1246323}.",
    "Use the central rings to orient yourself. Cross the barriers with {spell:1246323}.")
chest(105904, 90839, .439, .647, "Розовая труба", "Pink pipe",
    "С юго-западного края первого кольца спустись к концу розовой трубы, торчащей из стены.",
    "From the southwest edge of the first ring, drop onto the tip of the pink pipe jutting out of the wall.")
chest(105903, 83692, .621, .382, "Площадка под кольцом", "Platform below the ring",
    "Воспользуйся вратами первого яруса. Посмотри вниз с северного края кольца и спустись на площадку.",
    "Take the first-level waygate. Look down from the north edge of the ring and drop to the platform.", 2454)
chest(109146, 92573, .497, .926, "За двойной преградой", "Double barrier",
    "С кольца у камня воскрешения спустись на юг к закрытой двери. Используй {spell:1246323} у проёма слева, затем ещё раз у барьера за поворотом.",
    "From the checkpoint ring, drop south to the shut door. Use {spell:1246323} at the opening on the left, then again at the barrier around the corner.")
chest(105905, 83673, .62, .111, "Лестница в пещере", "Cave stairs",
    "От верхнего кольца направь {spell:1246323} к пещере на северо-западе. Внутри поверни направо и пройди по лестнице.",
    "From the top ring, aim {spell:1246323} towards the northwest cave. Turn right inside and follow the stairs.")

local function challenge(id, entrance, title, englishTitle, hint, englishHint)
    local prefix = ("{achievement:%d} {point:%d}. "):format(id, entrance)
    caverns.sections[#caverns.sections + 1] = {
        key = "challenge:" .. id, title = title, englishTitle = englishTitle,
        text = prefix .. hint, englishText = prefix .. englishHint, completionAchievement = id,
    }
end

challenge(40445, entrances[40803], "Пройди мимо спор", "Dodge the spores",
    "Грибная вылазка 8-го уровня или выше без урона от взрывных спор.",
    "Complete a Tier 8 or higher fungarian delve without taking damage from explosive spores.")
challenge(40453, entrances[40806], "Обойди паутину и яйца", "Avoid webs and eggs",
    "Нерубская вылазка 8-го уровня или выше. Не вызывай засаду на паутине и не получай урон от яиц. Яйца можно разбивать издалека.",
    "Complete a Tier 8 or higher nerubian delve without triggering web ambushes or taking damage from eggs. You can break eggs from range.")
challenge(40454, entrances[40809], "Не попади под прицел", "Stay out of sight",
    "На 8-м уровне или выше избегай фиолетовых кругов разведки. Если артиллерия взяла тебя на прицел, уклонение от снаряда уже не поможет.",
    "On Tier 8 or higher, avoid the purple scouting circles. Once artillery targets you, dodging the shot won't save the attempt.")

caverns.sections[#caverns.sections + 1] = {
    key = "companion", title = "Развитие спутника", englishTitle = "Companion progress",
    text = "{npcID:210759} — 25-й уровень для {achievement:40538} или все диковинки 4-го ранга для {achievement:40635}.",
    englishText = "Raise {npcID:210759} to level 25 for {achievement:40538} or collect all his rank 4 curios for {achievement:40635}.",
    completionAchievement = { 40538, 40635 },
}

local zekvir = point(caverns, 2213, .067, .339, "Вход в логово", "Lair entrance")
local dome = point(caverns, 2346, .527, .094, "Вход под купол", "Dome entrance")
local sanctuary = point(caverns, 2472, .385, .511, "Вход в убежище", "Sanctuary entrance")
caverns.sections[#caverns.sections + 1] = {
    key = "nemesis", title = "Один из трёх противников", englishTitle = "One of three nemeses",
    text = ("Победи одного из трёх противников в его логове на сложности «?» — {npcID:221427} {point:%d}, {npcID:236626} {point:%d} или {npcID:244753} {point:%d}."):format(zekvir, dome, sanctuary),
    englishText = ("Defeat one nemesis on ? difficulty in their lair — {npcID:221427} {point:%d}, {npcID:236626} {point:%d} or {npcID:244753} {point:%d}."):format(zekvir, dome, sanctuary),
    liveProgress = true, completionCriterion = {
        achievement = 40438, assets = { 40103, 41530, 42193, 221427, 225204, 234168, 236626, 244752, 244753 },
    },
}
