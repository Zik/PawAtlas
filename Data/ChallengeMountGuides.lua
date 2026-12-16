local _, atlas = ...

local function point(map, x, y, name, englishName, npc)
    local place = atlas.sourceUiMaps[map]
    return { map = map, x = x / 100, y = y / 100, place = place[1], englishPlace = place[2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName }
end

local function step(achievement, title, englishTitle, text, englishText)
    return { title = title, englishTitle = englishTitle, text = text, englishText = englishText,
        completionAchievement = achievement, liveProgress = achievement and true or nil }
end

-- https://www.wowhead.com/achievement=15035 (four, not all nine)
-- https://www.icy-veins.com/wow/on-the-offensive-achievement-guide-for-multiple-shadowlands-mounts
-- https://www.wowhead.com/npc=179321/duchess-mynx
local function assault(id, spell)
    local points = { point(1961, 63.5, 23.3, "Герцогиня Минкс", "Duchess Mynx", 179321) }
    local function locations(name, english, coords)
        local tags = {}
        for _, xy in ipairs(coords) do
            points[#points + 1] = point(1543, xy[1], xy[2], name, english)
            tags[#tags + 1] = "{point:" .. #points .. "}"
        end
        return table.concat(tags, " ")
    end
    local parasol = locations("Зонтик", "Parasol", { {31.9,42.5}, {35.2,43.5}, {39.8,40.7} })
    local wall = locations("Тайник на укреплениях", "Rampart cache", {
        {27.7,61.6}, {30,65}, {30.3,55.8}, {32.8,65}, {33.5,70.4}, {33.8,57.4}, {34,61.6} })
    local rift = locations("Тайник в разломе", "Rift cache", {
        {20,47}, {25,49}, {29,42}, {26,37}, {23,35}, {25,27}, {19,33}, {20,29}, {24,36}, {22,46} })
    atlas.mountGuides[id] = { spell = spell, points = points, sections = {
        step(15000, "Четыре штурма", "Four assaults",
            "Для {achievement:15035} достаточно 4 из 9 достижений. У {npc:1} {point:1} также требуется {achievement:15059}.\nДля {achievement:15000} заверши по штурму каждого ковенанта в Утробе. Штурмы сменяются дважды в неделю, задания могут отличаться.",
            "{achievement:15035} requires any 4 of 9 achievements. {npc:1} {point:1} also requires {achievement:15059}.\nFor {achievement:15000}, finish one Maw assault per covenant. Assaults rotate twice a week and quests can vary."),
        step(15041, "Танец у кузниц", "Dance at the forges",
            "{covenant:1} · {achievement:15041}\nВо время {quest:63846} возьми {spell:351295} и с раскрытым зонтиком введи /dance у пяти разных кузниц в Котле Зоваала.\n" .. parasol,
            "{covenant:1} · {achievement:15041}\nDuring {quest:63846}, get {spell:351295}. With the parasol up, use /dance at five different forges in Zovaal's Cauldron.\n" .. parasol),
        step(15043, "Предметы из портала", "Objects from the portal",
            "{covenant:2} · {achievement:15043}\nВо время {quest:63836} между волнами врагов разбивай филактерии у портала и забирай силы анимы. Убийства идут только в зачёт задания.",
            "{covenant:2} · {achievement:15043}\nDuring {quest:63836}, smash phylacteries and take anima powers at the portal between waves. Kills count only toward the quest."),
        step(15039, "Тайники на стенах", "Rampart caches",
            "{covenant:4} · {achievement:15039}\nОткрой 10 тайников в Цитадели Вечных Мук. После {quest:63545} и {quest:63772} воспользуйся центурионом, чтобы подняться на стены и башни. Если задания нет, ищи крюки на стенах. Тайники обновляются ежедневно.\n" .. wall,
            "{covenant:4} · {achievement:15039}\nOpen 10 caches in Perdition Hold. After {quest:63545} and {quest:63772}, use the centurion to reach the walls and towers. If the quest is absent, look for grappling hooks. Caches reset daily.\n" .. wall),
        step(15001, "Тайники в разломе", "Rift caches",
            "{covenant:3} · {achievement:15001}\nВо время {quest:63951} используй {item:187012} и открой 10 тайников в разломе. Каждый день доступна лишь часть тайников.\n" .. rift,
            "{covenant:3} · {achievement:15001}\nUse {item:187012} during {quest:63951} and open 10 Rift caches. Only some are available each day.\n" .. rift),
    } }
end
assault(1491, 353873)
assault(1497, 353885)
assault(1436, 343550)
assault(1486, 353858)

-- https://www.wowhead.com/guide/the-war-within/revisited-horrific-visions-masks-strategy
-- Revisited mask quest starters differ from the original BfA items.
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/ExpansionFeatures.lua
local function questStep(quests, ...)
    local section = step(nil, ...)
    section.completionStep = quests
    return section
end

local function visions()
    return {
        point(2339, 34.7, 68.8, "Лагерь Соридорми", "Soridormi's camp"),
        point(2339, 42.5, 28.4, "Ученый Онерму", "Researcher Onermu", 238129),
    }
end

local eight = visions()
eight[3] = point(2404, 71, 70, "Канал у Старого города", "Old Town canal")
eight[4] = point(2404, 55.8, 75.2, "Дробитель", "Hogger", 241698)
eight[5] = point(2403, 54.7, 79, "Гамон", "Gamon", 241702)
atlas.mountGuides[2500] = { spell = 1218314, points = eight, sections = {
    questStep(86155, "Первая маска", "Your first mask",
        "Начни {quest:86706} у {npc:2} {point:2} в Дорногале. Портал в лагере {point:1}. За один заход зачисти четыре района и победи финального босса. Забери {item:232921} и сдай {quest:86155} у алтаря. Для остальных масок активируй хотя бы одну.",
        "Start {quest:86706} with {npc:2} {point:2} in Dornogal. Enter the portal {point:1}. Clear four districts and the final boss in one run. Loot {item:232921} and turn in {quest:86155} at the altar. Keep at least one mask active to unlock the rest."),
    { title = "Четыре маски районов", englishTitle = "Four district masks",
        completionAll = {86151, 86152, 86153, 86154},
        text = "С активной маской выполни задачи районов. В конце забега забери маски из сундуков и отнеси на алтари.\n{zone:2403} — Аллея Мудрости {item:232917}, Аллея Чести {item:232918}.\n{zone:2404} — Старый город {item:232920}, Квартал магов {item:232919}.",
        englishText = "With a mask active, complete the district objectives. Loot the masks from the end chests and return them to the altars.\n{zone:2403} — Valley of Wisdom {item:232917}, Valley of Honor {item:232918}.\n{zone:2404} — Old Town {item:232920}, Mage Quarter {item:232919}." },
    questStep(88903, "Канал Штормграда", "Stormwind canal",
        "С активной маской убей заклинателей в канале между Торговым кварталом и Старым городом {point:3}, забери {item:238260} и сдай {quest:88903}.",
        "With a mask active, kill the casters in the canal between the Trade District and Old Town {point:3}, loot {item:238260} and turn in {quest:88903}."),
    questStep(88652, "Осколки из двух городов", "Shards from both cities",
        "В обоих городах нужна активная маска. В Штормграде нажми на объявление о розыске справа у входа в Квартал магов {point:4}. С {npc:4} забери {item:239157}.\nВ Оргриммаре нажми на топор на столе справа на первом этаже таверны «Разбитый клык» {point:5}. С {npc:5} забери {item:239158}.\nСоедини осколки в {item:237434} и сдай {quest:88652}.",
        "Keep a mask active in both cities. In Stormwind, click the wanted poster on the right at the Mage Quarter entrance {point:4}. Loot {item:239157} from {npc:4}.\nIn Orgrimmar, click the axe on the right-hand table downstairs in the Broken Tusk {point:5}. Loot {item:239158} from {npc:5}.\nCombine the shards into {item:237434} and turn in {quest:88652}."),
    questStep(86801, "Полная зачистка", "Leave no enemy alive",
        "Для {item:235414} с активной маской за один заход выполни все пять задач и убей всех врагов. До финального боя проверь дома, переулки и каналы. Сдай {quest:86801}.",
        "For {item:235414}, finish all five objectives and kill every enemy in one run with a mask active. Check buildings, alleys and canals before the final fight. Turn in {quest:86801}."),
    step(41964, "Штормград с восемью масками", "Eight-mask Stormwind",
        "Для {achievement:41964} за один заход зачисти Торговый квартал, Старый город, Квартал магов и Квартал дворфов, затем победи Аллерию.",
        "For {achievement:41964}, clear the Trade District, Old Town, Mage Quarter and Dwarven District, then defeat Alleria in the same run."),
    step(41965, "Оргриммар с восемью масками", "Eight-mask Orgrimmar",
        "Для {achievement:41965} за один заход зачисти Волок, Аллею Чести, Аллею Мудрости и Аллею Духов, затем победи Тралла.",
        "For {achievement:41965}, clear the Drag, Valley of Honor, Valley of Wisdom and Valley of Spirits, then defeat Thrall in the same run."),
} }

-- https://www.wowhead.com/achievement=41929 and https://www.wowhead.com/achievement=13994
local routes = visions()
routes[3] = point(2339, 35.2, 68.6, "Аугерму", "Augermu", 238136)
atlas.mountGuides[1282] = { spell = 305182, points = routes, sections = {
    step(41929, "Путь через Дорногал", "Dornogal route",
        "Выбери один путь. Прогресс не суммируется.\nДля {achievement:41929} открой портал {point:1} по цепочке с {quest:86706} у {npc:2} {point:2}. Для {achievement:41725} полностью улучши песочные часы, меняя {currency:3149} на {item:235274} у {npc:3} {point:3}.\nС любыми пятью масками пройди оба видения, каждое целиком за один заход — {achievement:41855} и {achievement:41879}.",
        "Choose one route. Progress is separate.\nFor {achievement:41929}, unlock the portal {point:1} via the {quest:86706} chain from {npc:2} {point:2}. Trade {currency:3149} for {item:235274} at {npc:3} {point:3} to fully upgrade the Hourglass for {achievement:41725}.\nWith any five masks, clear each vision in one run for {achievement:41855} and {achievement:41879}."),
    step(13994, "Путь через Зал Сердца", "Chamber of Heart route",
        "Для {achievement:13994} в {zone:1473} улучши {item:169223} до 15-го ранга для {achievement:14060} и заверши исследования архива для {achievement:14061}.\nС пятью масками пройди оба исходных видения, каждое целиком за один заход — {achievement:14066} и {achievement:14067}.",
        "For {achievement:13994}, go to the {zone:1473}. Upgrade {item:169223} to rank 15 for {achievement:14060} and finish all archive research for {achievement:14061}.\nWith five masks, clear each original vision in one run for {achievement:14066} and {achievement:14067}."),
} }

-- https://www.wowhead.com/guide/garrisons/shipyard
-- https://www.wowhead.com/mission=615/its-a-boat-its-a-plane-its-just-a-riverbeast
atlas.mountGuides[631] = { spell = 171826, points = {
    point(539, 28.2, 11.6, "Меррек Вондер", "Merreck Vonder", 93822),
    point(525, 42.1, 71, "Ролош Преследователь Волн", "Rolosh Wavechaser", 94789),
}, sections = {
    questStep({38253, 38567, 40418, 40417}, "Военный совет", "War council",
        "В ратуше гарнизона 3-го уровня начни цепочку вторжения в Танаанские джунгли.\n{side:Alliance} {quest:38253} или {quest:40418}\n{side:Horde} {quest:38567} или {quest:40417}",
        "Start the Tanaan invasion campaign at your level 3 Garrison town hall.\n{side:Alliance} {quest:38253} or {quest:40418}\n{side:Horde} {quest:38567} or {quest:40417}"),
    questStep({39067, 39245}, "Расширение флота", "Expand your fleet",
        "После обучения на верфи прорви первую блокаду. Для верфи 2-го уровня выполни 15 морских заданий и подготовь 1 000 × {currency:824} и {gold:1000}.\n{side:Alliance} {npc:1} {point:1} — {quest:39067}\n{side:Horde} {npc:2} {point:2} — {quest:39245}\n\nЗадание с {item:116769} появляется на морской карте случайно. Если район перекрыт, сними блокаду.",
        "Finish the Shipyard tutorial and break the first blockade. For a level 2 Shipyard, complete 15 naval missions and bring 1,000 × {currency:824} and {gold:1000}.\n{side:Alliance} {npc:1} {point:1} — {quest:39067}\n{side:Horde} {npc:2} {point:2} — {quest:39245}\n\nThe mission awarding {item:116769} appears at random on the naval map. Clear any blockade covering the area."),
} }

-- https://www.icy-veins.com/wow/news/the-breakers-song-guide/
-- https://trueendgame.com/breakers-song/
-- https://www.wowhead.com/achievement=41046/clean-up-on-isle-siren
atlas.mountGuides[2332] = { spell = 472752, points = {
    point(2339, 41.8, 26.1, "Заря", "Dawn", 232132),
    point(2339, 72.5, 5.3, "Дирижабль", "Zeppelin"),
    point(2369, 69.3, 42.9, "Карта раскопок", "Command map"),
    point(2369, 34.2, 65, "Вход к Нератору", "Nerathor cave entrance"),
    point(2369, 63.4, 76.9, "Вход к Могильному слякочу", "Gravesludge cave entrance"),
    point(2369, 45.3, 57.7, "Вход к Сталагнароку", "Stalagnarok cave entrance"),
    point(2369, 69.2, 49.2, "Сюзи Крутоболтикс", "Suzie Boltwrench", 227815),
    point(2369, 43.9, 23, "Вход в Забытое хранилище", "Forgotten Vault entrance"),
    point(2369, 63.8, 87.2, nil, nil, 230137),
    point(2369, 32.4, 74.1, nil, nil, 227545),
    point(2369, 62.2, 90.9, nil, nil, 229852),
    point(2369, 56.6, 84.6, nil, nil, 229853),
    point(2369, 60.5, 89, nil, nil, 228580),
    point(2369, 66.4, 85.5, nil, nil, 228583),
    point(2369, 65.8, 42, "Торговец цитринами", "Citrine vendor"),
}, sections = {
    step(41045, "Экспедиция из Дорногала", "Expedition from Dornogal",
        "В {zone:2339:Дорногале} возьми {quest:84719} у {npc:1} {point:1}. Дирижабль на остров — у восточной башни {point:2}. Пройди цепочку {achievement:41045} до {quest:84726}, чтобы открыть поиск тайников.",
        "In {zone:2339}, take {quest:84719} from {npc:1} {point:1}. Board the zeppelin by the eastern tower {point:2}. Follow {achievement:41045} through {quest:84726} to unlock treasure hunting."),
    { title = "Вторжения и редкие цели", englishTitle = "Invasions and rare targets",
        completionAllAchievements = {41042, 41046}, liveProgress = true,
        text = "Вторжения сменяются каждую неделю. Выполняй задания для {achievement:41042}, включая элитное локальное, и убивай редких противников для {achievement:41046}.\nВрайкулы — {npc:9} и {npc:10}.\nНаги — {npc:11} и {npc:12}.\nПираты — {npc:13} и {npc:14}.\n\nПеснь Осколков и Ганнлод — в хранилище. Вход через поющую табличку {point:8}. Ещё три цели открываются на раскопках.",
        englishText = "Invasions rotate weekly. Complete the quests for {achievement:41042}, including the elite world quest, and hunt each week's rares for {achievement:41046}.\nVrykul — {npc:9} and {npc:10}.\nNaga — {npc:11} and {npc:12}.\nPirates — {npc:13} and {npc:14}.\n\nUse the singing tablet {point:8} to enter the vault for Shardsong and Gunnlod. Excavations unlock three more targets." },
    step(41043, "Взносы в раскопки", "Fund the excavations",
        "Для {achievement:41043} лично внеси {currency:3090} в каждый из трёх проектов на карте {point:3}. Когда сбор завершится, иди к нужному входу.\nНератор {point:4}\nМогильный слякоч {point:5}\nСталагнарок {point:6}",
        "For {achievement:41043}, personally contribute {currency:3090} to all three projects on the map {point:3}. Once funded, head to the corresponding entrance.\nNerathor {point:4}\nGravesludge {point:5}\nStalagnarok {point:6}"),
    step(41131, "Поиск по ветру", "Follow the wind",
        "После {quest:84726} следуй за порывами ветра от персонажа. У тайника используй {spell:472051} и открой его. Для {achievement:41131} нужно 10 тайников в обычной фазе или в шторме. После элитного локального задания фазу меняет {npc:7} {point:7}.",
        "After {quest:84726}, follow the gusts from your character. Use {spell:472051} near a cache and loot it. Open 10 for {achievement:41131} in either phase. After the elite world quest, talk to {npc:7} {point:7} to switch between calm and storm."),
    step(41050, "Двенадцать цитринов", "Twelve citrines",
        "Собери для {item:228411} цитрины из {achievement:41050}. Повторные победы на тех же раскопках дают другие камни. Цитрины за элитные задания вторжений ищи и у торговца {point:15}.",
        "Collect the citrines for {item:228411} listed in {achievement:41050}. Repeat each excavation for different gems. The vendor {point:15} also offers citrines from elite invasion quests."),
} }

-- https://www.icy-veins.com/wow/torghast-score-system-guide
local function flawless(id, spell, layer, meta, reward)
    local score = step(meta, "Как набрать 200 очков", "How to reach 200 points",
        ("Для {achievement:%d} набери минимум 200 очков (5 самоцветов) за один заход в каждую из шести секций Торгаста на %d-м уровне.\nЗачистка на 100%% даёт 100 очков. Не пропускай пленённые души и урны. Остальные очки дают за скорость, действия под усилением и бонусные цели. Награда — {item:%d}."):format(meta, layer, reward),
        ("For {achievement:%d}, earn at least 200 points (5 gems) in a single run of each of the six Torghast wings on layer %d.\n100%% completion gives 100 points. Free trapped souls and break urns along the way. Speed, actions during Empowerment and bonus objectives make up the rest. Reward: {item:%d}."):format(meta, layer, reward))
    atlas.mountGuides[id] = { spell = spell, sections = { score } }
end
flawless(1416, 339956, 12, 15089, 186655)
flawless(1564, 363297, 16, 15322, 188736)

-- https://wago.tools/db2/Criteria?build=12.1.7.71240
-- https://github.com/ATTWoWAddon/AllTheThings/blob/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2/db/Standard/Categories/Zones.lua
-- The client identifies each criterion by a hidden quest (type 27).
-- The world object is a different ID, used only for the link and label.
local function treasures(guide, achievement)
    local sections, points = guide.sections, guide.points
    return function(criterion, quest, object, map, x, y, ru, en, hint, englishHint)
        local index = #points + 1
        points[index] = point(map, x, y, ru, en)
        atlas.referenceNames.object[object] = { ru, en }
        local link = ("{object:%d} {point:%d}. "):format(object, index)
        sections[#sections + 1] = {
            key = "treasure:" .. object, title = ru, englishTitle = en, point = index,
            hint = hint, englishHint = englishHint, text = link .. hint, englishText = link .. englishHint,
            liveProgress = true, completionCriterion = { achievement = achievement, id = criterion, asset = quest },
        }
    end
end

-- https://www.wowhead.com/achievement=15099/treasures-of-korthia
-- https://www.icy-veins.com/wow/breaking-the-chains-achievement-guide-how-to-get-the-hand-of-salaranga-mount
local korthia = {
    spell = 354355, sections = {}, points = {},
    collection = {
        key = "collection:intro", title = "Тайники", englishTitle = "Treasures",
        introText = "Для {achievement:15064} нужны девять достижений. Из десяти тайников для {achievement:15099} восемь в Кортии и два в Утробе.",
        englishIntroText = "{achievement:15064} requires nine achievements. Find eight treasures in Korthia and two in the Maw for {achievement:15099}.",
        groups = {
            { key = "collection:cliffs", first = 1, last = 4, title = "Скалы и пещера", englishTitle = "Cliffs and cave" },
            { key = "collection:access", first = 5, last = 8, title = "Особые условия", englishTitle = "Special access" },
            { key = "collection:maw", first = 9, last = 10, title = "Утроба", englishTitle = "The Maw" },
        },
    },
}
atlas.mountGuides[1504] = korthia
local treasure = treasures(korthia, 15099)
treasure(52236, 64222, 369148, 1961, 38.3, 42.8, "Блестящий материал для гнезда", "Glittering Nest Material",
    "Спустись с верхнего края утёса на уступ с гнездом.",
    "Drop from the cliff above onto the ledge with the nest.")
treasure(52238, 64238, 369172, 1961, 52.9, 14.7, "Потерянный памятный предмет", "Lost Memento",
    "Осмотри основание колонны. Маленький предмет лежит на земле вплотную к камню.",
    "Look on the ground right against the base of the pillar.")
treasure(52241, 64244, 369194, 1961, 29.5, 53.5, "Наполненное анимой яйцо", "Anima Laden Egg",
    "Яйцо лежит на ветке. Спрыгни на неё со скалы к югу от дерева.",
    "Jump onto the branch from the cliff immediately south of the tree.")
treasure(52245, 64264, 369225, 1961, 40.1, 59, "Зараженная сумка", "Infested Vestige",
    "Вход в пещеру восточнее тайника. Пройди в самый дальний зал.",
    "Enter the cave east of the marker and go to the back chamber.")
treasure(52237, 64234, 369149, 1961, 68.9, 29.9, "Забытое перо", "Forgotten Feather",
    "С восточного обрыва используй {item:109076} и планируй на остров к перу.",
    "Use {item:109076} from the eastern cliff to glide to the island.")
treasure(52240, 64241, 369183, 1961, 47.5, 29.2, "Упавшее гнездо", "Dislodged Nest",
    "Найди светящегося мотылька к западу от дерева. Подмани им медведя и направь зверя прямо на ствол, чтобы сбить гнездо.",
    "Pick up a glowing moth west of the tree. Lure a bear and steer it into the trunk to knock the nest down.")
treasure(52242, 64252, 369204, 1961, 50.47, 84.38, "Затерявшаяся реликвия", "Displaced Relic",
    "К юго-востоку от начала пути перепрыгивай по парящим обломкам до последней платформы.",
    "Jump southeast from the start of the path across the floating rubble to the last platform.")
treasure(52246, 64268, 369232, 1961, 45.3, 67.1, "Коробка для подношений", "Offering Box",
    "Заберись снаружи на соседнюю постройку за {item:187033}. Вернись к коробке у подножия.",
    "Climb the outside of the nearby building to find {item:187033}, then return to the box below.")
treasure(52243, 64256, 369216, 1543, 66.07, 48.31, "Сундук Верных Хелии", "Helsworn Chest",
    "В Дезмотероне зайди в камеру с карателем. Дверь открывается без ключа.",
    "Enter the cell with the Punisher in Desmotaeron. No key is required.")
treasure(52244, 64261, 369224, 1543, 66.5, 62.2, "Украшенное каменьями сердце Изекииля", "Jeweled Heart of Ezekiel",
    "Проверь маленькую пещеру в Дезмотероне. Сердце находится внутри, а не на крыше пещеры.",
    "Enter the small cave in Desmotaeron and look inside, below the ledge.")

korthia.points[11] = point(1961, 42.72, 59.59, "Вход к зараженной сумке", "Infested Vestige cave")
korthia.points[12] = point(1961, 63.8, 28.9, "Прыжок к перу", "Glide to the feather")
korthia.points[13] = point(1961, 44.11, 30.9, "Мотылёк", "Moth")
korthia.points[14] = point(1961, 47.4, 78.3, "Начало пути по обломкам", "Start of the debris path")
korthia.points[15] = point(1961, 43.55, 67.7, "Ключ", "Key")
korthia.points[16] = point(1961, 62.73, 22.56, "Архивариус Ро-Сюир", "Archivist Roh-Suir", 178257)
korthia.sections[11] = step(15099, "Подходы к тайникам", "Access points",
    "Вход к сумке {point:11}. Старт с {item:109076} к перу {point:12}. Мотылёк для гнезда {point:13}. Начало пути по обломкам {point:14}. Ключ {item:187033} для коробки {point:15}.",
    "Cave entrance {point:11}. Use {item:109076} for the feather here {point:12}. Moth for the nest {point:13}. Start of the debris path {point:14}. Pick up {item:187033} for the box here {point:15}.")
korthia.sections[12] = step(15069, "Архив", "Codex",
    "Для {achievement:15066} и {achievement:15069} сдавай находки у {npc:16} {point:16}. На втором уровне доступны ключи к четырём сундукам, на третьем — {item:186718} для телепортов, на четвёртом — {item:186731} для разлома. Доведи исследования до шестого уровня.",
    "Deliver finds to {npc:16} {point:16} for {achievement:15066} and {achievement:15069}. Tier 2 unlocks the four chest keys, tier 3 offers {item:186718} for teleporters and tier 4 offers {item:186731} for the Rift. Reach tier 6.")
korthia.sections[13] = step(15035, "Штурмы", "Assaults",
    "Вариант для {achievement:15035} — штурмы всех ковенантов для {achievement:15000} и ещё три достижения.\n{covenant:1} · {achievement:15041}\n{covenant:2} · {achievement:15043}\n{covenant:4} · {achievement:15039}\nШтурмы дают репутацию для {achievement:15059}.",
    "One way to earn {achievement:15035} is to finish all four assaults for {achievement:15000} and earn these three achievements.\n{covenant:1} · {achievement:15041}\n{covenant:2} · {achievement:15043}\n{covenant:4} · {achievement:15039}\nAssaults grant reputation toward {achievement:15059}.")
korthia.sections[14] = step(15054, "События", "Events",
    "Во время кампании {achievement:14961} открывай области для {achievement:15053}. В {achievement:15107} входят цели из обеих зон. Для {achievement:15054} побеждай разных финальных командиров на событии мучителей в Утробе.",
    "Explore for {achievement:15053} during the {achievement:14961} campaign. {achievement:15107} covers both zones. For {achievement:15054}, defeat different final commanders during the Tormentors event in the Maw.")

-- https://www.wowhead.com/guide/rare-spawn-treasure-locations-loot-zereth-mortis
-- https://www.wowhead.com/achievement=15331/treasures-of-zereth-mortis
-- Cave entrances use outdoor coordinates, not coordinates on interior maps.
local zereth = {
    spell = 359381, points = {}, sections = {},
    collection = {
        key = "collection:intro", title = "Тайники", englishTitle = "Treasures",
        introText = "Для {achievement:15336} нужны семь достижений. Начни исследования во время {achievement:15259}. Для {achievement:15331} собери 27 сокровищ. У сложных пещер отмечены входы.",
        englishIntroText = "{achievement:15336} requires seven achievements. Start research during {achievement:15259}. Collect 27 treasures for {achievement:15331}. Complex caves have entrance markers.",
        groups = {
            { key = "collection:heights", first = 1, last = 13, title = "Открытая местность", englishTitle = "Outdoor finds" },
            { key = "collection:puzzles", first = 14, last = 21, title = "Ключи и головоломки", englishTitle = "Keys and puzzles" },
            { key = "collection:research", first = 22, last = 27, title = "Исследования и механизмы", englishTitle = "Research and machinery" },
        },
    },
}
atlas.mountGuides[1551] = zereth
treasure = treasures(zereth, 15331)
treasure(52965, 64667, 370140, 1970, 38.2, 37.2, "Поврежденный тайник Джиро", "Damaged Jiro Stash",
    "Поднимись по наклонному обломку колонны на её верхушку.",
    "Climb the tilted section of the broken pillar to the top.")
treasure(52967, 65178, 373561, 1970, 67, 69.4, "Забытое протохранилище", "Forgotten Proto-Vault",
    "Сундук на вершине горы. Без полёта поднимись на лягушке во время {quest:65089}.",
    "Land on the peak, or use the frog during {quest:65089} to jump up.")
treasure(52969, 65441, 375272, 1970, 60.6, 30.8, "Тайник Верных Утробе", "Mawsworn Cache",
    "Найди две клетки среди Верных Утробе. Сундук стоит между ними.",
    "Check between the two cages guarded by Mawsworn.")
treasure(52970, 65447, 375281, 1970, 37.9, 65.2, "Украденная реликвия", "Stolen Relic",
    "Приземлись на верхушку большой сферы над руинами.",
    "Land on top of the large sphere above the ruins.")
treasure(53016, 65487, 375376, 1970, 51.6, 9.9, "Хранилище Павших", "Fallen Vault",
    "На восточном краю острова спустись на уступ на один ярус ниже. Обратно ведёт телепорт.",
    "Drop one level on the east edge of the isle. Use the nearby teleporter to get back up.")
treasure(53017, 65480, 375369, 1970, 39, 73.2, "Изгрызенная сумка", "Gnawed Valise",
    "Сумка на сломанной колонне напротив входа. На неё можно спланировать с крыши входа.",
    "Look on the broken pillar facing the entrance. You can glide from the top of the doorway.")
treasure(53052, 65503, 375405, 1970, 49.8, 87.3, "Украденный артефакт", "Filched Artifact",
    "Заберись на самую высокую сферу. Без полёта прыгай по маленьким сферам вокруг неё.",
    "Reach the top of the largest orb. Without flying, jump up the smaller orbs around it.")
treasure(53056, 65536, 375422, 1970, 35.2, 44.1, "Перезревший протофрукт", "Overgrown Protofruit",
    "Проверь верх водопада под большой сферой у входа в пещеру Изгнанника.",
    "Look above the waterfall under the large sphere near Exile's Hollow.")
treasure(53062, 65537, 375423, 1970, 34.8, 56.1, "Подношение Предвечным", "Offering to the First Ones",
    "Поднимись на колонну по соседним обломкам и осмотри площадку сверху.",
    "Jump up the broken stones beside the pillar and search its top.")
treasure(53063, 65540, 375478, 1970, 46.6, 31, "Экстрактор протоминералов", "Protomineral Extractor",
    "На сломанной колонне под точкой переноса. С площадки Секундуса спланируй вниз.",
    "Look on the broken column below the teleport destination. Glide down from Secundus Locus.")
treasure(53064, 65542, 375481, 1970, 60.8, 42.9, "Украденная диковинка", "Pilfered Curio",
    "Осмотри самый верх высокой скалы. У основания скалы прохода нет.",
    "Land at the very top of the tall cliff. There is no passage at the base.")
treasure(53065, 65543, 375483, 1970, 34, 67.6, "Украденный свиток", "Stolen Scroll",
    "Свиток лежит над входом в пещеру в Приюте. Заберись на арку сбоку по скалам.",
    "Climb along the cliffs to the top of the cave entrance in Haven.")
treasure(53067, 65546, 375485, 1970, 52.8, 71.4, "Сборщик протофлоры", "Protoflora Harvester",
    "Ищи гнездо на огромной сфере. На него можно спланировать с соседней горы.",
    "Look for the nest on the giant sphere. Glide from the nearby mountain.")
treasure(52887, 65173, 373543, 1970, 58.9, 77, "Хранилище библиотеки", "Library Vault",
    "Внутри пещеры прочитай четыре таблички, чтобы получить {spell:362062}. Вернись к хранилищу.",
    "Read the four tablets inside the cave for {spell:362062}, then return to the vault.")
treasure(52964, 64545, 369757, 1970, 58.8, 73.1, "Погруженный сундук", "Submerged Chest",
    "На южном берегу подбери {object:375766}. Отнеси её к {object:375765} над сундуком и дождись, пока насос его поднимет.",
    "Bring {object:375766} from the south bank to {object:375765} above the chest. Wait for the pump to lift it.")
treasure(52966, 65175, 373548, 1970, 58.02, 44.55, "Архив образцов", "Template Archive",
    "В пещере сверни в правый зал. Толкни шар у дальней стены, чтобы освободить проход в следующую комнату.",
    "Enter the right-hand room in the cave. Push the orb by the far wall to clear the way into the next room.")
treasure(52968, 65270, 374976, 1970, 52.7, 63, "Симфоническое хранилище", "Symphonic Vault",
    "Послушай сломанного автома. Встань спиной к выходу и нажми панели по порядку. Правая верхняя, левая нижняя, правая нижняя, левая верхняя.",
    "Listen to the broken automa. With your back to the entrance, press upper right, lower left, lower right, then upper left.")
treasure(53018, 65465, 375354, 1970, 60, 18, "Тайник Господства", "Domination Cache",
    "В Бесконечных песках убивай инквизиторов Верных Утробе, пока не выпадет {item:189704}.",
    "Kill Mawsworn Inquisitors in the Endless Sands for {item:189704}.")
treasure(53054, 65489, 375382, 1970, 56.8, 64.2, "Раздавленный ящик с припасами", "Crushed Supply Crate",
    "На колонне над завалом возьми {item:189767}. У {npcID:185151} обменяй инструмент на {item:189768} и разбей камни над ящиком.",
    "Pick up {item:189767} on the pillar above the rubble. Trade it to {npcID:185151} for {item:189768} and smash the rocks.")
treasure(53060, 65522, 375411, 1970, 53.6, 72.2, "Неуместный яйцеобразный объект", "Mistaken Ovoid",
    "Принеси в гнездо внутри пещеры 5 × {item:190239} из разных частей зоны. Курица отойдёт от тайника.",
    "Bring 5 × {item:190239} from around the zone to the nest in the cave. The hen will move aside.")
treasure(53066, 65545, 375484, 1970, 37.2, 78.2, "Благодарственный дар", "Grateful Boon",
    "Прилети на уступ и погладь всех встревоженных животных. Когда успокоишь последнее, появится тайник.",
    "Fly up to the ledge and pet every agitated animal. The treasure appears after you calm the last one.")
treasure(53053, 65520, 375408, 1970, 61.2, 37.2, "Запасы архитектора", "Architect's Reserve",
    "После {quest:65420} вернись за {quest:65426} и закончи цепочку до {quest:65427}. При первом посещении без статуса архитектора сундук закрыт.",
    "After {quest:65420}, return for {quest:65426} and finish through {quest:65427}. The chest stays locked until you become an architect.")
treasure(53061, 65523, 375413, 1970, 34.8, 69.9, "Затонувшие припасы брокеров", "Drowned Broker Supplies",
    "Исследуй понимание деалийского. Попроси Покопока занять пустого аурелида неподалёку и подойди к воде, чтобы он достал припасы.",
    "Research Dealic Understanding. Have Pocopoc take over the nearby coreless aurelid, then approach the water so it retrieves the supplies.")
treasure(53069, 65566, 375493, 1970, 63.61, 73.69, "Созревшая протогруша", "Ripened Protopear",
    "После исследования сопранийского пройди цепочку от {quest:64641}. В литейной пять раз отнеси {spell:367180} к груше в конце коридора.",
    "Research Sopranian Understanding and follow the chain from {quest:64641}. Inside the Foundry, bring {spell:367180} to the pear at the end of the corridor five times.")
treasure(53068, 65565, 375492, 1970, 77.49, 58.23, "Синтаксическое хранилище", "Syntactic Vault",
    "Коснись шести рун на острове. Для открытия нужны 6 зарядов {spell:367499}. Последняя руна внутри пещеры.",
    "Touch all six runes on the island to collect six stacks of {spell:367499}. The final rune is inside the cave.")
treasure(53070, 65572, 375495, 1970, 49.6, 77.8, "Колыхающаяся листва", "Undulating Foliage",
    "Разрушь {object:375527} и нажми на {object:373501}. Открой четыре замка телепорта и поднимись через северную комнату на верхний ярус.",
    "Destroy {object:375527} and use {object:373501}. Release all four teleporter locks and take the northern teleporter upstairs.")
treasure(53071, 65573, 375496, 1970, 47.5, 95.2, "Груда фруктов Прародителей", "Bushel of Progenitor Produce",
    "Убивай {npcID:182368} после попадания молнии. Собери 5 зарядов {spell:360945} и открой дверь к фруктам.",
    "Kill {npcID:182368} after lightning strikes them. Collect five stacks of {spell:360945} to open the door to the fruit.")

zereth.points[28] = point(1970, 33.8, 49.5, "Шифровальная консоль", "Cypher Console", 181397)
zereth.points[29] = point(1970, 61.4, 51.5, "Старейшина Амир", "Elder Amir", 180630)
zereth.points[30] = point(1970, 63.2, 26, "Редкие противники среди дюн", "Dune Dominance rares")
zereth.points[31] = point(1970, 78.06, 53.39, "Под платформой", "Under the platform")
zereth.points[32] = point(1970, 76.92, 46.67, "Северная руна", "Northern rune")
zereth.points[33] = point(1970, 81.26, 50.45, "За северной стеной", "Behind the northern wall")
zereth.points[34] = point(1970, 80.93, 56.26, "За южной стеной", "Behind the southern wall")
zereth.points[35] = point(1970, 77.05, 60.32, "Южная руна", "Southern rune")
zereth.points[36] = point(1970, 76.31, 59.59, "Пещера с шестой руной", "Sixth rune cave")
zereth.sections[28] = step(15402, "Исследования", "Research",
    "Для {achievement:15402} изучи все ветви у {npc:28} {point:28}. Начни с деалийского для затонувших припасов и сопранийского для кузницы и груши. Репутацию для {achievement:15220} дают локальные задания и еженедельное поручение в Приюте.",
    "For {achievement:15402}, research every branch at the {npc:28} {point:28}. Prioritize Dealic for the drowned supplies and Sopranian for the forge and pear. World quests and the Haven weekly grant reputation toward {achievement:15220}.")
zereth.sections[29] = step(15407, "Протосинтез", "Synthesis",
    "Возьми {quest:64829} у {npc:29} {point:29}. На следующий день после {quest:65420} возьми {quest:65426}, затем заверши {quest:65427}. Для {achievement:15407} создай пять разных существ. Питомцы тоже подходят.",
    "Start {quest:64829} with {npc:29} {point:29}. Pick up {quest:65426} the day after {quest:65420}, then finish {quest:65427}. Craft five different creatures for {achievement:15407}. Pets count too.")
zereth.sections[30] = step(15392, "Дюны", "Dunes",
    "Три цели для {achievement:15392} сменяют друг друга на одной площадке {point:30}. У {achievement:15391} отдельный список редких противников.",
    "The three targets for {achievement:15392} take turns spawning here {point:30}. {achievement:15391} has a separate list of rares.")
zereth.sections[31] = step(15331, "Руны и замки", "Runes and locks",
    "Шесть рун для {spell:367499} на острове Гробницы. Последняя — в пещере.\n{point:31} {point:32} {point:33} {point:34} {point:35} {point:36}\n\nДля колыхающейся листвы ищи первый замок снаружи за панелью входа, второй между дверями восточного зала, третий в центре западного и четвёртый в конце южного зала.",
    "Six runes for {spell:367499} on the Sepulcher isle. The last is inside the cave.\n{point:31} {point:32} {point:33} {point:34} {point:35} {point:36}\n\nFor Undulating Foliage, find the first lock outside behind the entrance panel, the second between the east room doors, the third in the middle of the west room and the last at the far end of the south room.")
