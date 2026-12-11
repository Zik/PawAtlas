local _, atlas = ...

-- https://worldofwarcraft.blizzard.com/en-us/news/23731242/updated-november-1-915-content-update-notes
-- https://github.com/ATTWoWAddon/AllTheThings/tree/bab4c3ddab11ddec2143d3c589b29c51c9e0c4a2
-- https://github.com/Breeni/BtWQuestsLegion/tree/bb61bb1a2248e59d150fd7249f48ff7ff5985cb7
local maiev = { map = 646, x = .444, y = .634, npc = 116576, name = "Майев Песнь Теней", englishName = "Maiev Shadowsong" }

-- https://www.wowhead.com/guide/obtaining-legion-class-mounts-4944
-- https://www.warcraftmounts.com/legion72.php
local function specializationColors(text, englishText)
    return "Расцветка меняется вместе со специализацией.\n" .. text,
        "The color changes with your active specialization.\n" .. englishText
end

local function addLegionMountGuide(mountID, quests, walkthrough, englishWalkthrough, colors, englishColors)
    local points, progress, route, englishRoute = {}, {}, {}, {}
    local function addPoint(row)
        if not row.map then return end
        for i, point in ipairs(points) do
            if point.map == row.map and point.x == row.x and point.y == row.y and point.npc == row.npc then return i end
        end
        local zone = atlas.sourceUiMaps[row.map]
        points[#points + 1] = { map = row.map, x = row.x, y = row.y, npc = row.npc, approximate = row.approximate,
            phasedNpcName = row.phasedNpcName,
            boss = row.name or row[2], englishBoss = row.englishName or row[3],
            npcName = row.name, englishNpcName = row.englishName, place = zone and zone[1], englishPlace = zone and zone[2] }
        return #points
    end
    for _, row in ipairs(quests.extraPoints or {}) do addPoint(row) end
    local maievLink = ("{npc:%d}"):format(addPoint(maiev))
    for _, row in ipairs(quests) do
        local id, name, englishName = row[1], row[2], row[3]
        local point = addPoint(row)
        progress[#progress + 1] = { title = name, englishTitle = englishName, progressQuest = { id = id, point = point } }
        -- Old Remix quest IDs still count for characters who used that path.
        if not row.alternative then
            local marker = point and (row.npc and " · {npc:%d}" or " · {point:%d}"):format(point) or ""
            local label = row.faction and ("{side:%s} "):format(row.faction) or ""
            route[#route + 1] = label .. ("{quest:%d:%s}"):format(id, name) .. marker
                .. (row.pickup and " · " .. row.pickup or "")
            englishRoute[#englishRoute + 1] = label
                .. ("{quest:%d:%s}"):format(id, englishName) .. marker
                .. (row.englishPickup and " · " .. row.englishPickup or "")
        end
    end
    local rewardQuests = atlas.questMountRewards[mountID].quests
    local sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionStep = quests[1][1],
            text = "Заверши кампанию оплота своим классом. На {zone:646:Расколотом берегу} тебя ждёт " .. maievLink ..
                ". Возьми {quest:47137:Защитники Армии погибели Легиона}, завербуй последнего соратника своего оплота и сдай задание. Для доступа нужно |cffffff00|Hachievement:11546|h[Проникновение в Гробницу]|h|r. Достаточно получить это достижение один раз на отряд. Когда условия выполнены, начни классовую цепочку на {zone:646:Расколотом берегу}.",
            englishText = "Finish your class hall campaign on this character. Meet " .. maievLink ..
                " on the {zone:646}, take {quest:47137:Champions of Legionfall}, recruit your final order hall champion and turn in the quest. Earn |cffffff00|Hachievement:11546|h[Breaching the Tomb]|h|r once on your account. Once eligible, start the mount questline on the {zone:646}." },
        { title = "Где взять задания", englishTitle = "Where to pick up the quests", completionStep = rewardQuests,
            text = table.concat(route, "\n"), englishText = table.concat(englishRoute, "\n") },
        { title = "Как пройти испытание", englishTitle = "Completing the challenge", completionStep = rewardQuests,
            text = walkthrough, englishText = englishWalkthrough },
        { title = "Расцветки", englishTitle = "Mount colors",
            text = colors or "Одна расцветка для всех специализаций.",
            englishText = englishColors or "One color for all specializations." },
    }
    atlas.mountGuides[mountID] = { spell = atlas.questMountRewards[mountID].spell, points = points,
        sections = sections, progressSections = progress }
end

-- Quest order and names: BtWQuests: Legion (bb61bb1). Questgiver IDs, positions and Remix variant: ATT (bab4c3d).

addLegionMountGuide(860, {
    { 45844, "Проект Антонидаса", "Avocation of Antonidas", map = 646, x = .452, y = .618, npc = 117770, name = "Заклинатель Златонит", englishName = "Invoker Threadgold" },
    { 45845, "Внутренний огонь", "Burning Within", map = 735, x = .563, y = .380, npc = 108247, name = "Верховный маг Кейлек", englishName = "Archmage Kalec" },
    { 45846, "Глубокая заморозка", "Chilled to the Core", map = 735, x = .563, y = .380, npc = 108247, name = "Верховный маг Кейлек", englishName = "Archmage Kalec" },
    { 45847, "Рядом с домом", "Close to Home", map = 735, x = .563, y = .380, npc = 108247, name = "Верховный маг Кейлек", englishName = "Archmage Kalec" },
    { 45354, "Рассеивание энергии", "Dispersion of the Discs", map = 735, x = .563, y = .380, npc = 108247, name = "Верховный маг Кейлек", englishName = "Archmage Kalec" },
    extraPoints = {
        { map = 25, x = .308, y = .308, npc = 125016, name = "Верховный маг Седрик", englishName = "Archmage Cedric" },
        { map = 627, x = .285, y = .483, npc = 90417, name = "Верховный маг Кадгар", englishName = "Archmage Khadgar" },
        { map = 42, x = .484, y = .788, npc = 125018, name = "Верховный маг Альтур", englishName = "Archmage Alturus" },
        { map = 627, x = .558, y = .478, npc = 96786, name = "Верховный маг Селиндра", englishName = "Archmage Celindra" },
        { map = 25, x = .450, y = .270, npc = 121200, name = "Ок'рок Ледяные Пальцы", englishName = "Ok'rok Icetouch", approximate = true },
    },
}, "В {zone:735:Оплоте Хранителя} {npc:8} {point:8} выдаёт сразу три задания на фрагменты диска.\n\nЗа огненным сначала отправляйся в Аметистовую цитадель {zone:627:Даларана}, где ждёт {npc:2} {point:2}. Затем {npc:3} {point:3} у Каражана на {zone:42:Перевале Мертвого Ветра} укажет путь к порталу в его святилище. Ищи портал в дальнем конце подвала.\n\nО ледяном фрагменте расскажет {npc:1} у Даларанского кратера {point:1}. В руинах Альтерака в {zone:25:Предгорьях Хилсбрада} ищи двуглавого огра с диском за спиной. Это {npc:5}, он патрулирует руины в районе {point:5}. Победи его и забери {item:143837:Троедиск льда}.\n\nФрагмент тайной магии хранит {npc:4} {point:4} у Аметистовых врат в {zone:627:Даларане} над {zone:619:Расколотыми островами}. Следуй за ней в соседнюю комнату и забери фрагмент.\n\nВернись к Кейлеку в {zone:735} {point:8}. Отправляйся в Око Вечности и победи трёх элементалей. После испытания получишь маунта в оплоте.",
    "{npc:8} {point:8} offers all three disc fragment quests in the {zone:735}.\n\nFor the fire fragment, visit {npc:2} {point:2} in the Violet Citadel of {zone:627}. Then {npc:3} {point:3} by Karazhan in {zone:42} will direct you to the portal to his sanctum. Find it at the far end of the cellar.\n\nFor the frost fragment, speak to {npc:1} near the Dalaran Crater {point:1}. Look for the two-headed ogre with a disc on his back in the Ruins of Alterac in {zone:25}. That's {npc:5}, who patrols the area around {point:5}. Defeat him and loot the {item:143837:Tri-Disc of Frost}.\n\nFind {npc:4} {point:4} at the Violet Gate in {zone:627} above the {zone:619} for the arcane fragment. Follow her into the next room and pick it up.\n\nReturn to Kalec in the {zone:735} {point:8}. Enter the Eye of Eternity and defeat the three elementals. Collect the mount back in your hall.",
    specializationColors("Тайная магия — фиолетовая\nОгонь — оранжевая\nЛед — голубая",
        "Arcane — purple\nFire — orange\nFrost — blue"))

addLegionMountGuide(861, {
    { 45788, "Вестник ждет", "The Speaker Awaits", map = 646, x = .444, y = .637, npc = 118536, name = "Старший жрец", englishName = "Grand Priest" },
    { 45789, "Затопленное хранилище", "The Sunken Vault", map = 702, x = .480, y = .219, npc = 102709, name = "Бетильда Глубокомолот", englishName = "Betild Deepanvil" },
    extraPoints = {
        { map = 646, x = .444, y = .637, npc = 118537, name = "Старшая жрица", englishName = "Grand Priestess" },
        { map = 630, x = .4426, y = .5123, npc = 117694, name = "Бранн Бронзобород", englishName = "Brann Bronzebeard" },
        { map = 702, x = .4971, y = .2057, npc = 102709, name = "Бетильда Глубокомолот", englishName = "Betild Deepanvil" },
    },
}, "Первое задание на {zone:646:Расколотом берегу} может также выдать {npc:1} {point:1}. В {zone:702:Храме света Пустоты} возьми задание на хранилище. На берегу {zone:630:Азсуны} тебя ждёт {npc:2} {point:2}. Отправляйся на подлодке в хранилище титанов. Активируй устройства у искателей и победи стражей. Снова поговори с проводником, чтобы вернуться в {zone:627}. Затем сдай задание в оплоте, где ждёт {npc:3} {point:3}.",
    "{npc:1} {point:1} can also give the first quest on the {zone:646}. Pick up the vault quest in {zone:702}. Meet {npc:2} {point:2} on the shore in {zone:630} and take the submarine to the titan vault. Activate the devices by the seekers and defeat the guardians. Speak to your guide again to return to {zone:627}, then turn in the quest to {npc:3} {point:3} in the temple.",
    specializationColors("Послушание — серебристая\nСвет — золотая\nТьма — фиолетовая",
        "Discipline — silver\nHoly — gold\nShadow — purple"))

-- https://www.wowhead.com/guide/getting-to-each-class-order-hall
-- https://www.wowhead.com/npc=112318/flamesmith-lanying
-- https://www.wowhead.com/quest=46792/gathering-of-the-storms
addLegionMountGuide(888, {
    { 46791, "На крыльях ветра", "Carried On the Wind", map = 646, x = .446, y = .616, npc = 117888, name = "Ороно", englishName = "Orono" },
    { 46792, "Надвигающийся шторм", "Gathering of the Storms", map = 726, x = .284, y = .450, npc = 106521, name = "Консул Селест", englishName = "Consular Celestos" },
    extraPoints = {
        { map = 627, x = .6721, y = .480, name = "Портал в Водоворот", englishName = "Portal to the Maelstrom" },
    },
}, "Возьми задание на {zone:646:Расколотом берегу}. На площадке Краса в {zone:627:Даларане} над {zone:619:Расколотыми островами} воспользуйся порталом рядом с распорядителем полётов {point:1}. В оплоте в {zone:726:Водовороте} тебя ждёт {npc:4}. Поговори с ним, чтобы попасть на Трон Четырех Ветров. Тебя ждёт {npcID:119830:Громораан}. Поговори с ним, победи трёх владык ветра, затем поднимись вихрем на центральную площадку. Выслушай владыку ветра и прими награду.",
    "Pick up the quest on the {zone:646}. At Krasus' Landing in {zone:627} above the {zone:619}, take the portal by the flight master {point:1}. Speak to {npc:4} in the {zone:726:Maelstrom} order hall to enter the Throne of the Four Winds. Speak to {npcID:119830:Thunderaan}, defeat the three wind lords, then ride a whirlwind to the central platform. Hear him out and accept his gift.",
    specializationColors("Стихии — огненно-красная (огонь)\nСовершенствование — белая (воздух)\nИсцеление — синяя (вода)",
        "Elemental — fiery red (fire)\nEnhancement — white (air)\nRestoration — blue (water)"))

addLegionMountGuide(898, {
    { 46237, "Послание Вестника Крови", "Bloodbringer's Missive", map = 646, x = .439, y = .632, npc = 117622, name = "Элитис Огненная Буря", englishName = "Elithys Firestorm" },
    { 46238, "Строим на совесть", "If You Build It", map = 717, x = .353, y = .385, npc = 119166, name = "Мор'зул Вестник Крови", englishName = "Mor'zul Bloodbringer" },
    { 94850, "Строим на совесть", "If You Build It", alternative = true, map = 717, x = .353, y = .385,
        npc = 119166, name = "Мор'зул Вестник Крови", englishName = "Mor'zul Bloodbringer" },
    { 46239, "Ядро чистой Скверны", "Fel to the Core", map = 717, x = .353, y = .385, npc = 119166, name = "Мор'зул Вестник Крови", englishName = "Mor'zul Bloodbringer" },
    { 46240, "Больше горючего, больше огня", "Give Me Fuel, Give Me Fire", map = 717, x = .353, y = .385, npc = 119166, name = "Мор'зул Вестник Крови", englishName = "Mor'zul Bloodbringer" },
    { 46241, "Приспешники Хел'нурата", "The Minions of Hel'nurath", map = 717, x = .353, y = .385, npc = 119166, name = "Мор'зул Вестник Крови", englishName = "Mor'zul Bloodbringer" },
    { 46242, "Зов повелителя ужаса", "The Dreadlord's Calling",
        pickup = "Появится автоматически после допроса на {zone:646:Расколотом берегу}.",
        englishPickup = "Appears automatically after the interrogation on the {zone:646}." },
    { 46243, "Зоротианский скакун гнева", "The Wrathsteed of Xoroth", map = 717, x = .356, y = .384, npc = 119166, name = "Мор'зул Вестник Крови", englishName = "Mor'zul Bloodbringer" },
    extraPoints = {
        { map = 717, x = .377, y = .310, npc = 101097, name = "Калид", englishName = "Calydus" },
        { map = 646, x = .450, y = .513, npc = 119629, name = "Лорд Хел'нурат", englishName = "Lord Hel'nurath" },
        { map = 646, x = .454, y = .436, npc = 119053, name = "Зоротианский ритуалист", englishName = "Xorothian Cultist" },
        { map = 646, x = .434, y = .468, npc = 119173, name = "Зурива Проклинательница", englishName = "Zuriwa the Hexxer" },
    },
}, "В {zone:717:Разломе Зловещего Шрама} {npc:7} {point:7} даст три задания на материалы. Для портала принеси 5 × {item:123919:Сланец Скверны}, 3 × {item:130175:Шпинель Хаоса} и 1 × {item:127845:Зелье непреклонности}. "
    .. "Пройди сценарий активного вторжения Легиона на {zone:619:Расколотых островах} и забери с последнего босса 1 × {item:144443:Перегруженное ядро Скверны}. В {zone:641:Валь'шаре} собери 50 × {item:144444:Кровь совуха}. "
    .. "На {zone:646:Расколотом берегу} найди цель {npc:3} {point:3}. Примени «Соблазн» суккуба или инкуба и допроси ритуалиста. Затем победи предводительницу по метке {npc:4} {point:4} и забери 1 × {item:144445:Зоротианский камень призыва}. Вернись в оплот к месту проведения ритуала {point:8}. Победи рыцаря Скверны и подчини скакуна.",
    "Pick up the three material quests from {npc:7} {point:7} in {zone:717}. Bring 5 × {item:123919:Felslate}, 3 × {item:130175:Chaotic Spinel} and 1 × {item:127845:Unbending Potion} for the portal. "
    .. "Complete an active Legion Assault scenario on the {zone:619} and loot 1 × {item:144443:Overcharged Fel Core} from the final boss. Collect 50 × {item:144444:Owlbeast Blood} in {zone:641}. "
    .. "On the {zone:646}, find a {npc:3} {point:3}. Use your succubus's or incubus's Seduction and question the cultist. Then defeat {npc:4} {point:4} and loot 1 × {item:144445:Xorothian Calling Stone}. Return to your hall for the ritual on the Summoning Platform {point:8}. Defeat the fel knight and enslave the wrathsteed.",
    "За цепочку — зелёная расцветка. После финала можно получить ещё двух скакунов.\nКрасная — {item:143637:Адские поводья серного скакуна гнева}. В {zone:717:Разломе Зловещего Шрама} {npc:1} продаёт их за 1000 × {currency:1220:Ресурсы оплота класса}.\nФиолетовая — {item:142233:Темные поводья проклятого скакуна гнева}. На {zone:646:Расколотом берегу} победи {npc:2}.",
    "Quest reward — green. After the finale you can collect two more steeds.\nRed — {item:143637:Hellblazing Reins of the Brimstone Wrathsteed}. In {zone:717}, {npc:1} sells them for 1000 × {currency:1220:Order Resources}.\nPurple — {item:142233:Shadowy Reins of the Accursed Wrathsteed}. Defeat {npc:2} on the {zone:646}.")

-- Quest routes and localized names: BtWQuests: Legion (bb61bb1) and Retail quest tooltips.
-- Questgiver and vendor positions: ATT (bab4c3d). Phase switches: Retail NPCs 259326, 141488 and 141489.
-- The fight uses the phased Ban-Lu name on NPC 120814: https://www.wowhead.com/spell=241790/piercing-cry

addLegionMountGuide(864, {
    { 46353, "Мастер... кто?", "Master Who?", map = 646, x = 0.449, y = 0.620, npc = 118214, name = "Йиска", englishName = "Yiska" },
    { 46341, "История Бань Лу", "The Tale of Ban-Lu", map = 709, x = 0.323, y = 0.433, npc = 120758, name = "Мастер Бу", englishName = "Master Bu" },
    { 46342, "Возвращение на Расколотый пик", "Return to the Broken Peak", map = 709, x = 0.323, y = 0.433, npc = 120758, name = "Мастер Бу", englishName = "Master Bu" },
    { 46343, "След Бань Лу", "The Trail of Ban-Lu", map = 379, x = 0.473, y = 0.417, npc = 120722, name = "Мастер Бу", englishName = "Master Bu" },
    { 46344, "Удачка Вонючки", "Smelly's Luckydo", map = 379, x = 0.479, y = 0.490, npc = 120744, name = "Вонючка Высокогорный", englishName = "Smelly Mountaintop" },
    { 46346, "Тень Бань Лу", "The Shadow of Ban-Lu", map = 379, x = 0.479, y = 0.488, npc = 120722, name = "Мастер Бу", englishName = "Master Bu" },
    { 46347, "Где еще остались ша?", "Clean-up on Aisle Sha", map = 379, x = 0.365, y = 0.482, npc = 120722, name = "Мастер Бу", englishName = "Master Bu" },
    { 46348, "Река поможет", "The River to Ban-Lu", map = 379, x = 0.365, y = 0.483, npc = 120722, name = "Мастер Бу", englishName = "Master Bu" },
    { 46349, "Лилии для Рюли", "Lilies for Ryuli", map = 379, x = 0.744, y = 0.887, npc = 120726, name = "Говорящий с водой Рюли", englishName = "Waterspeaker Ryuli" },
    { 46350, "Испытание Бань Лу", "The Trial of Ban-Lu", map = 379, x = 0.739, y = 0.889, npc = 120726, name = "Говорящий с водой Рюли", englishName = "Waterspeaker Ryuli" },
    extraPoints = {
        { map = 371, x = .234, y = .350, npc = 120814, phasedNpcName = true, name = "Бань Лу", englishName = "Ban-Lu" },
        { map = 709, x = .418, y = .252, npc = 121343, name = "Бань Лу", englishName = "Ban-Lu" },
        { map = 379, x = .471, y = .405, name = "Первые следы лап", englishName = "First set of paw prints" },
        { map = 379, x = .461, y = .400, name = "Вторые следы лап", englishName = "Second set of paw prints" },
        { map = 379, x = .463, y = .424, name = "Третьи следы лап", englishName = "Third set of paw prints" },
        { map = 379, x = .467, y = .449, name = "Четвёртые следы лап", englishName = "Fourth set of paw prints" },
        { map = 379, x = .727, y = .389, name = "Северные пруды с лунными лилиями", englishName = "Northern moon lily ponds" },
        { map = 379, x = .734, y = .456, name = "Южные пруды с лунными лилиями", englishName = "Southern moon lily ponds" },
    },
},
    "На {zone:709:Скитающемся острове} тебя ждёт {npc:11} {point:11}. Выслушай историю и вернись к храму Пяти Рассветов. На южной лестнице у фонтана есть портал к Пику Безмятежности в {zone:379:Кунь-Лае} {point:12}. Осмотри четыре цепочки светящихся следов по порядку {point:3}, {point:4}, {point:5} и {point:6}.\n\nЗатем {npc:13} {point:13} попросит собрать с ближайших хозенов 3 × {item:147314:Часть удачки Вонючки}. У монастыря Шадо-Пан {point:15} помоги избавиться от оставшихся ша.\n\nВ юго-восточной части {zone:379:Кунь-Лая} тебя ждёт {npc:17} {point:17}. Собери 6 × {item:147313:Лунная лилия} в прудах у Храма Белого Тигра {point:7} и {point:8}. Отнеси их туда, где взял задание {point:17}.\n\nНа островке у водопада в {zone:371:Нефритовом лесу} тебя ждёт {npc:1}. Победи его. С помощью «Духовного путешествия» вернись на {zone:709:Скитающийся остров}. Сдай задание у пещеры к северо-западу от храма Пяти Рассветов, где ждёт {npc:2} {point:2}.",
    "Meet {npc:11} {point:11} on {zone:709:the Wandering Isle}. Hear his story and return to the Temple of Five Dawns. By a fountain on the southern stairs, take the portal to the Peak of Serenity in {zone:379} {point:12}. Inspect the four sets of glowing paw prints in order {point:3}, {point:4}, {point:5}, and {point:6}.\n\n{npc:13} {point:13} asks you to collect 3 × {item:147314:Part of Smelly's Luckydo} from nearby hozen. Help clear the remaining sha at Shado-Pan Monastery {point:15}.\n\nMeet {npc:17} {point:17} in southeastern {zone:379:Kun-Lai}. Collect 6 × {item:147313:Moon Lily} at the ponds by the Temple of the White Tiger {point:7} and {point:8}. Bring them back to the quest giver {point:17}.\n\nOn the island below the waterfall in {zone:371:the Jade Forest}, find {npc:1} and defeat him. Use Zen Pilgrimage to return to {zone:709:the Wandering Isle} and turn in the quest to {npc:2} {point:2} by the cave northwest of the Temple of Five Dawns.")

addLegionMountGuide(865, {
    { 46336, "Золотой билет", "A Golden Ticket", map = 646, x = 0.438, y = 0.632, npc = 117810, name = "Ними Светлый Оплот", englishName = "Nimi Brightcastle" },
    { 46337, "Дикая ночь", "Night of the Wilds", map = 739, x = 0.429, y = 0.457, npc = 119943, name = "Золотое письмо", englishName = "Golden Letter" },
    extraPoints = {
        { map = 739, x = 0.588, y = 0.318, npc = 100661, name = "Пань Добрые Руки", englishName = "Pan the Kind Hand" },
        { map = 739, x = .4976, y = .3646, npc = 119953, name = "Вестница Одина", englishName = "Herald of Odyn" },
        { map = 739, x = .4424, y = .2147, name = "Пустое седло", englishName = "Empty saddle" },
    },
},
    -- Both records supply the same client name. The campfire spawn is unconfirmed.
    "Чтобы начать {quest:46337:Дикая ночь}, прочти золотое письмо в {zone:739:Приюте Стрелка}. Там {npc:2} {point:2} поможет попасть на {zone:877:Поля вечной охоты}. Одолей духов четырёх зверей, затем духов ястреба и волка и брось вызов звероястребу. В конце {npcIDs:119893,119894:Один} ждёт у костра. Поговори с ним, чтобы вернуться в {zone:739}. Сдай задание у пустого седла снаружи {point:3}.",
    "To start {quest:46337:Night of the Wilds}, read the golden letter at {zone:739}. Ask the {npc:2} {point:2} to take you to the {zone:877:Fields of the Eternal Hunt}. Defeat the four beast spirits, then the hawk and wolf spirits, and challenge the wolfhawk. Speak to {npcIDs:119893,119894:Odyn} at the campfire to return to {zone:739}. Turn in the quest at the empty saddle outside {point:3}.",
    "За цепочку — рыжевато-коричневая расцветка. После финала в {zone:739:Приюте Стрелка} {npc:1} продаёт ещё две по 1000 × {currency:1220:Ресурсы оплота класса}.\nЗелёная — {item:142226:Призыв яростного звероястреба}\nСиняя — {item:142228:Призыв лютого звероястреба}",
    "Quest reward — reddish brown. After the finale, {npc:1} at {zone:739} sells two more colors for 1000 × {currency:1220:Order Resources} each.\nGreen — {item:142226:Trust of a Fierce Wolfhawk}\nBlue — {item:142228:Trust of a Dire Wolfhawk}")

-- ATT quest 46333 lists Illidari Enforcers 118306/118307/118314/118316 at the same marker.
addLegionMountGuide(868, {
    { 46333, "Жизнь на краю", "Livin' on the Ledge", map = 646, x = 0.440, y = 0.627 },
    { 46334, "На крыльях Скверны", "To Fel and Back", map = 720, x = 0.601, y = 0.508, npc = 108784, name = "Верховная мать Злоба", englishName = "Matron Mother Malevolence" },
},
    "На {zone:646:Расколотом берегу} {point:2} ищи значок задания над иллидари. Имя персонажа — {npcIDs:118307,118314:Иллидарский каратель} или {npcIDs:118306,118316:Иллидарская карательница}. Возьми первое задание и вернись на «Молот Скверны». У северных врат иллидари тебя ждёт {npcID:116490:Кайра Легкий Клинок}, которая отправит на Утесы сквернокрылов. Следуй за крыланом с помощью призрачного зрения, спланируй к нему с края утёса и укроти его. Вернись на корабль и сдай задание, где ждёт {npc:3} {point:3}.",
    "On the {zone:646} {point:2}, look for an {npcIDs:118307,118314,118306,118316:Illidari Enforcer} with a quest marker. Take the first quest and return to the Fel Hammer. Speak to {npcID:116490:Kyra Lightblade} by the northern Illidari Gateway for a ride to Felwing Ledge. Track the felbat with Spectral Sight, glide to it from the ledge, and subdue it. Return to the ship and turn in the quest to {npc:3} {point:3}.")

-- Target areas: https://www.wow-pro.com/rogue-artifact-and-class-hall/
addLegionMountGuide(884, {
    { 46103, "Шпионы повелителя ужаса", "Dread Infiltrators", map = 646, x = 0.450, y = 0.640, npc = 119259, name = "Аптекарь Чанн", englishName = "Apothecary Keever" },
    { 46089, "Спрятались на самом виду", "Hiding In Plain Sight", map = 626, x = 0.200, y = 0.214, npc = 98099, name = "Лилиан Восс", englishName = "Lilian Voss", faction = "Alliance" },
    { 46178, "Спрятались на самом виду", "Hiding In Plain Sight", map = 626, x = 0.200, y = 0.214, npc = 98099, name = "Лилиан Восс", englishName = "Lilian Voss", faction = "Horde" },
    extraPoints = {
        { map = 626, x = 0.425, y = 0.822, npc = 121282, name = "Зан Кругореззик", englishName = "Zan Shivsproket" },
        { map = 23, x = 0.5382, y = 0.0861, npc = 259326, name = "Зидорми", englishName = "Zidormi" },
        { map = 18, x = 0.6947, y = 0.6275, npc = 141488, name = "Зидорми", englishName = "Zidormi" },
        { map = 62, x = 0.4862, y = 0.2426, npc = 141489, name = "Зидорми", englishName = "Zidormi" },
        { map = 110, x = .7563, y = .7447, npc = 118510, name = "Терсин Шивенлер", englishName = "Tercin Shivenllher" },
        { map = 90, x = .7271, y = .5528, npc = 118511, name = "Госпожа Матильда", englishName = "Mistress Matilda" },
        { map = 88, x = .5680, y = .5145, npc = 118726, name = "Крокси Несокрушимый", englishName = "Kroksy the Impregnable" },
        { map = 85, x = .5439, y = .7351, npc = 44868, name = "Аукционистка Зифа", englishName = "Auctioneer Xifa" },
        { map = 103, x = .3945, y = .6178, npc = 118892, name = "Ардаан Мрачный", englishName = "Ardaan the Solemn" },
        { map = 89, x = .6838, y = .4563, npc = 118891, name = "Тайлена Сладкая Песнь", englishName = "Taylenne Sweetsong" },
        { map = 87, x = .4284, y = .5011, npc = 118889, name = "Корин Горлодер", englishName = "Corin Twinbellows" },
        { map = 84, x = .6139, y = .7044, npc = 15659, name = "Аукционистка Джаксон", englishName = "Auctioneer Jaxon" },
    },
},
    "В Оплоте Теней выслушай план и устрани четыре цели в столицах противника. Метки показывают места поиска. Некоторые цели патрулируют окрестности.\n"
        .. "{side:Alliance} Цели в столицах противника. В старом {zone:110:Луносвете} — {npc:5} {point:5}, на балконе Квартала Разбойников в старом {zone:90:Подгороде} — {npc:6} {point:6}, на центральном утёсе {zone:88:Громового Утеса} — {npc:7} {point:7}, на аукционе в Аллее Силы в {zone:85:Оргриммаре} — {npc:8} {point:8}. Если видишь новый Луносвет, поговори с {npc:2} на севере {zone:23:Восточных Чумных земель} {point:2}. Для старого {zone:90:Подгорода} поговори с {npc:3} в {zone:18:Тирисфальских лесах} {point:3}.\n"
        .. "{side:Horde} Цели в столицах противника. В Чертоге Света в {zone:103:Экзодаре} — {npc:9} {point:9}, у задних ворот {zone:89:Дарнаса} — {npc:10} {point:10}, в тронном зале {zone:87:Стальгорна} — {npc:11} {point:11}, на аукционе в Торговом квартале {zone:84:Штормграда} — {npc:12} {point:12}. Если {zone:89} разрушен, поговори с {npc:4} на {zone:62:Темных берегах} {point:4}. Вернись в Оплот Теней за наградой.",
    "Hear the plan in the Hall of Shadows and eliminate four targets in enemy capitals. The markers show where to look. Some targets patrol nearby.\n"
        .. "{side:Alliance} Look for {npc:5} {point:5} in old {zone:110:Silvermoon}, {npc:6} {point:6} on the Rogues' Quarter balcony in old {zone:90:Undercity}, {npc:7} {point:7} on the central rise in {zone:88:Thunder Bluff} and {npc:8} {point:8} in the Valley of Strength auction house in {zone:85}. If you see the new Silvermoon, speak to {npc:2} in northern {zone:23} {point:2}. For old {zone:90:Undercity}, speak to {npc:3} in {zone:18} {point:3}.\n"
        .. "{side:Horde} Look for {npc:9} {point:9} in the Vault of Lights in {zone:103:the Exodar}, {npc:10} {point:10} near the back gate in {zone:89}, {npc:11} {point:11} in the High Seat in {zone:87:Ironforge} and {npc:12} {point:12} in the Trade District auction house in {zone:84}. If {zone:89} is destroyed, speak to {npc:4} in {zone:62} {point:4}. Return to the Hall of Shadows for the reward.",
    "За цепочку — сине-чёрная расцветка. После финала в Оплоте Теней {npc:1} продаёт ещё три по 1000 × {currency:1220:Ресурсы оплота класса}.\nКрасная — {item:143490:Кровавые поводья темного предвестника}\nЗелёная — {item:143491:Ядовитые поводья темного предвестника}\nЧёрная — {item:143492:Угольно-черные поводья темного предвестника}",
    "Quest reward — blue-black. After the finale, {npc:1} in the Hall of Shadows sells three more colors for 1000 × {currency:1220:Order Resources} each.\nRed — {item:143490:Bloody Reins of Dark Portent}\nGreen — {item:143491:Mephitic Reins of Dark Portent}\nBlack — {item:143492:Midnight Black Reins of Dark Portent}")

-- Quest order and quest-giver coordinates: All The Things (bab4c3d), Legion Class Halls.
-- Quest names: Retail ruRU/enUS, cross-checked with BtWQuestsLegion (bb61bb1).
-- Dragonblight objectives and Ruby Sanctum codex: https://www.wow-pro.com/death-knight-artifact-and-class-hall/
-- Retail quest POIs: https://thewowdb.com/quest/draconic-secrets-46812/
addLegionMountGuide(866, {
    { 46719, "Послание Амал'тазада", "Amal'thazad's Message", map = 646, x = .440, y = .626,
        npc = 117573, name = "Властелин ужаса Таланор", englishName = "Dread Commander Thalanor" },
    { 46720, "Замерзшие воспоминания", "Frozen Memories", map = 648, x = .581, y = .311,
        npc = 93555, name = "Амал'тазад", englishName = "Amal'thazad" },
    { 46812, "Драконьи секреты", "Draconic Secrets", map = 118, x = .447, y = .044,
        pickup = "Появится автоматически после видения на льдине.",
        englishPickup = "Appears automatically after the vision on the ice floe." },
    { 46813, "Затерянный ледник", "The Lost Glacier",
        pickup = "Появится автоматически после завершения задания в Рубиновом святилище.",
        englishPickup = "Appears automatically after completing the quest in the Ruby Sanctum." },
    extraPoints = {
        { map = 118, x = .447, y = .044, name = "Льдина к северу от Ледяной Короны", englishName = "Ice floe north of Icecrown" },
        { map = 115, x = .603, y = .549, npc = 27938, name = "Тризорму", englishName = "Trizormu" },
        { map = 115, x = .579, y = .542, npc = 26443, name = "Тариолстраз", englishName = "Tariolstrasz" },
        { map = 115, x = .5954, y = .5069, name = "Спуск под храм", englishName = "Descent beneath the temple" },
        { map = 115, x = .6127, y = .5268, name = "Вход в Рубиновое святилище", englishName = "Ruby Sanctum entrance" },
        { map = 860, x = .4788, y = .7728, name = "Кодекс Дракономикус", englishName = "Codex Draconomicus" },
    },
}, "Воспользуйся порталом рядом с наставником в {zone:648:Акерусе}, выслушай Короля-лича и посмотри его видение на льдине к северу от {zone:118:Ледяной Короны} {point:1}. "
    .. "В Храме Драконьего Покоя в {zone:115:Драконьем Погосте} допроси двух драконов. На нижнем этаже внутри храма тебя ждёт {npc:2} {point:2}, снаружи у западного входа — {npc:3} {point:3}. "
    .. "Спустись под храм через разлом к северу от него {point:4}. Внизу войди в левый портал Рубинового святилища {point:5} и прочитай «Кодекс Дракономикус» на столе в южной части святилища {point:6}. "
    .. "Лети обратно к льдине {point:1}, чтобы попасть на {zone:871:Затерянный ледник}. Убивай нежить у костей дракона, примени дополнительную способность и заверши задание у расселины.",
    "Take the portal beside your trainer in {zone:648:Acherus}, hear the Lich King's plan, and witness his vision on the ice floe north of {zone:118} {point:1}. "
    .. "Interrogate two dragons at Wyrmrest Temple in {zone:115}. Find {npc:2} {point:2} inside on the ground floor and {npc:3} {point:3} outside the western entrance. "
    .. "Descend beneath the temple through the fissure to the north {point:4}. Take the left portal into the Ruby Sanctum {point:5} and read the Codex Draconomicus on a table in the south of the sanctum {point:6}. "
    .. "Fly back to the ice floe {point:1} to enter {zone:871:the Lost Glacier}. Slay undead near the dragon's bones, use the extra action button, and turn in the quest at the crack in the ice.",
    specializationColors("Кровь — красная\nЛед — синяя\nНечестивость — зелёная",
        "Blood — red\nFrost — blue\nUnholy — green"))

-- https://www.wowhead.com/npc=93819/valkyr-of-odyn
addLegionMountGuide(867, {
    { 46208, "Божественное приглашение", "A Godly Invitation", map = 646, x = .436, y = .631,
        npc = 119527, name = "Валарьяр-воитель", englishName = "Valarjar Warsinger" },
    { 46207, "Испытание ярости", "The Trial of Rage", map = 695, x = .583, y = .846,
        npc = 96469, name = "Один", englishName = "Odyn" },
    extraPoints = {
        { map = 646, x = .448, y = .614, name = "Прыжок в Небесную Цитадель", englishName = "Jump to Skyhold" },
        { map = 627, x = .752, y = .471, npc = 93819, name = "Валь'кира Одина", englishName = "Val'kyr of Odyn" },
    },
}, "Прими приглашение на {zone:646:Расколотом берегу}. Встань в круг света {point:1} и нажми дополнительную кнопку, чтобы прыгнуть в {zone:695:Небесную Цитадель}. Можно также прыгнуть из {zone:627:Даларана} над {zone:619:Расколотыми островами}, где на площадке Краса тебя ждёт {npc:2} {point:2}. {npc:5} отправит тебя на арену в Чертогах Доблести. Победи четырёх соперников и вернись через портал за наградой.",
    "Accept the invitation on the {zone:646}. Step into the pool of light {point:1} and use the extra action button to jump to {zone:695}. You can also jump from Krasus' Landing in {zone:627} above the {zone:619}, where {npc:2} waits {point:2}. Ask {npc:5} to send you to the Halls of Valor arena. Defeat the four challengers and take the portal back to collect your reward.",
    specializationColors("Оружие — красная\nНеистовство — серая\nЗащита — фиолетовая",
        "Arms — red\nFury — gray\nProtection — purple"))

-- 94847 and 91618 were added for Legion Remix. Retail uses the original material quests.
-- https://www.wowhead.com/quest=46070/preparations-underway
-- https://www.wowhead.com/quest=46083/a-few-things-first
-- https://www.wowhead.com/quest=91618/a-few-things-first
addLegionMountGuide(885, {
    { 46069, "Достойный трофей", "Worthy of the Title", map = 646, x = .438, y = .630,
        npc = 118376, name = "Воительница Цисса Роза Рассвета", englishName = "Champion Cyssa Dawnrose" },
    { 46070, "В процессе приготовлений", "Preparations Underway", map = 24, x = .523, y = .781,
        npc = 90250, name = "Лорд Грейсон Тенелом", englishName = "Lord Grayson Shadowbreaker" },
    { 94847, "В процессе подготовки", "Preparations Underway", alternative = true, map = 24, x = .523, y = .781,
        npc = 90250, name = "Лорд Грейсон Тенелом", englishName = "Lord Grayson Shadowbreaker" },
    { 46071, "Молот Даларана", "The Hammer of Dalaran", map = 24, x = .523, y = .781,
        npc = 90250, name = "Лорд Грейсон Тенелом", englishName = "Lord Grayson Shadowbreaker" },
    { 46083, "Мне кое-что понадобится...", "A Few Things First", map = 627, x = .450, y = .296,
        npc = 92183, name = "Алард Шмид", englishName = "Alard Schmied" },
    { 91618, "Мне кое-что понадобится...", "A Few Things First", alternative = true, map = 627, x = .444, y = .288,
        npc = 92183, name = "Алард Шмид", englishName = "Alard Schmied" },
    { 46074, "Был кожаный – стал легендарным", "Leather to Legendary", map = 627, x = .445, y = .287,
        npc = 92183, name = "Алард Шмид", englishName = "Alard Schmied" },
    { 45770, "Волнение во тьме", "Stirring in the Shadows", map = 24, x = .523, y = .781,
        npc = 90250, name = "Лорд Грейсон Тенелом", englishName = "Lord Grayson Shadowbreaker" },
    extraPoints = {
        { map = 24, x = .514, y = .740, npc = 99976, name = "Командир рыцарей Далфорс", englishName = "Crusader Lord Dalfors" },
        { map = 680, x = .468, y = .658, npc = 109562, name = "Галантерейщица", englishName = "Sundries Merchant" },
        { map = 680, x = .433, y = .787, npc = 105342, name = "Ли'лет Лунарх", englishName = "Ly'leth Lunastre" },
    },
}, "В Обители Света {npc:6} {point:6} попросит 1 × {item:131746:Конский доспех из твердокаменной кожи}. В {zone:627:Даларане} {npc:7} {point:7} попросит 25 × {item:123918:Руда силового камня} и 1 × {item:147768:Сурамарский сапфир}. "
    .. "Чтобы открыть маскировку, выполни {quest:42079:Маскарад}. Задание даёт {npc:3} {point:3} после {quest:41989:Родная кровь}. Подними предел маны хотя бы до 500 и используй маскировку в {zone:680:Сурамаре}. Пока задание на сапфир активно, {npc:2} {point:2} продаёт его за 500 × {currency:1155:Древняя мана}. "
    .. "Забери {item:144294:Латный бард} с наковальни {point:9} и вернись в Обитель Света {point:6}. У служебных ворот Стратхольма начни сценарий. Собери 6 × {item:144064:Святая вода Стратхольма}, освободи трёх паладинов и победи трёх противников. Отдай воду у входа, нажми на благословенный бард и победи босса в склепе Ривендера. За наградой вернись в Обитель Света {point:6}.",
    "In the Sanctum of Light, {npc:6} {point:6} asks for 1 × {item:131746:Stonehide Leather Barding}. In {zone:627}, {npc:7} {point:7} asks for 25 × {item:123918:Leystone Ore} and 1 × {item:147768:Suramarian Sapphire}. "
    .. "Unlock the disguise by completing {quest:42079:Masquerade} from {npc:3} {point:3} after {quest:41989:Blood of My Blood}. Raise your mana cap to at least 500 and use the disguise in {zone:680:Suramar City}. While on the sapphire quest, buy it from {npc:2} {point:2} for 500 × {currency:1155:Ancient Mana}. "
    .. "Pick up the {item:144294:Plated Barding} from the anvil {point:9} and return to the Sanctum of Light {point:6}. Start the scenario at the Stratholme service gate. Collect 6 × {item:144064:Stratholme Holy Water}, rescue three paladins, and defeat three enemies. Hand in the water at the entrance, interact with the blessed barding, and defeat the boss in Rivendare's crypt. Return to the Sanctum of Light {point:6} for your reward.",
    "За цепочку — золотая броня с синей попоной. После финала в Обители Света {npc:1} продаёт ещё три расцветки по 1000 × {currency:1220:Ресурсы оплота класса}.\nКрасно-серебристая — {item:143503:Грубые поводья мстительного скакуна}\nФиолетово-серебристая — {item:143504:Крепкие поводья бдительного скакуна}\nЗолотисто-серебристая — {item:143505:Расписные поводья доблестного скакуна}",
    "Quest reward — gold armor with a blue caparison. After the finale, {npc:1} in the Sanctum of Light sells three more colors for 1000 × {currency:1220:Order Resources} each.\nRed and silver — {item:143503:Harsh Reins of the Vengeful Charger}\nPurple and silver — {item:143504:Stoic Reins of the Vigilant Charger}\nGold and silver — {item:143505:Heraldic Reins of the Valorous Charger}")
