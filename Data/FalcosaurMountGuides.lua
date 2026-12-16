local _, atlas = ...

-- Quest order: ATT bab4c3d and the current Retail quest tooltips.
-- https://www.wowhead.com/guide/falcosaur-obtaining-falcosaur-mounts-pets-toys-4788
-- https://www.youtube.com/watch?v=G5mYUZBDUYA
-- https://warcraft.wiki.gg/wiki/Falcosaur_mounts

local commonObjectives = {
    [1] = {
        "Доведи птенца до 25-го уровня в битвах питомцев или используй 1 × {item:122457}.",
        "Raise the hatchling to level 25 through pet battles or use 1 × {item:122457}.",
    },
    [4] = {
        "Выполни 5 локальных заданий в этой зоне с призванным птенцом.",
        "Complete 5 world quests in this zone with the hatchling summoned.",
    },
    [5] = {
        "Выиграй 3 локальные битвы питомцев на {zone:619:Расколотых островах}. Призови птенца перед боем и держи его призванным до зачёта.",
        "Win 3 pet battle world quests on the {zone:619}. Keep the hatchling summoned from the start of each battle until it counts.",
    },
    [6] = {
        "С призванным птенцом выполни 1 локальное задание с редким элитным противником на {zone:619:Расколотых островах}.",
        "Complete 1 rare elite world quest on the {zone:619} with the hatchling summoned.",
    },
    [8] = {
        "Выполни 3 локальных PvP-задания Legion с призванным птенцом.",
        "Complete 3 Legion PvP world quests with the hatchling summoned.",
    },
}

local function point(map, x, y, npc, name, englishName)
    local zone = atlas.sourceUiMaps[map]
    return { map = map, x = x, y = y, npc = npc, boss = name, englishBoss = englishName,
        npcName = name, englishNpcName = englishName, place = zone and zone[1], englishPlace = zone and zone[2] }
end

local fialla = point(627, .526, .344, 96784, "Флалла Сладкоягода", "Fialla Sweetberry")
local silvermoonPhase = point(23, .5382, .0861, 259326, "Зидорми", "Zidormi")
local darnassusPhase = point(62, .4862, .2426, 141489, "Зидорми", "Zidormi")
local undercityPhase = point(18, .6947, .6275, 141488, "Зидорми", "Zidormi")

-- Entrance coordinates: ATT Instances.lua, bab4c3d.
local nighthold = point(680, .441, .597, nil, "Вход в Цитадель Ночи", "Nighthold entrance")
local nightmare = point(641, .563, .369, nil, "Вход в Изумрудный Кошмар", "Emerald Nightmare entrance")

local function questLink(id)
    return ("{quest:%d}"):format(id)
end

local function itemLink(item)
    return ("{item:%d}"):format(item)
end

local function addFalcosaurGuide(mountID, data)
    local chain = atlas.periodicQuestChains[mountID]
    local reward = atlas.questMountRewards[mountID].quests[1]
    chain.account, reward.account = true, true

    local progressSections = {}
    local route, englishRoute = { {}, {}, {} }, { {}, {}, {} }
    local function addStep(id, objective, part, faction)
        progressSections[#progressSections + 1] = { progressQuest = { id = id, account = true } }
        if objective then
            local lines, englishLines = route[part], englishRoute[part]
            local prefix = (faction and ("{side:%s} "):format(faction) or "") .. questLink(id) .. " — "
            lines[#lines + 1] = prefix .. objective[1]
            englishLines[#englishLines + 1] = prefix .. objective[2]
        end
    end

    for index, step in ipairs(chain.quests) do
        local part = index <= 5 and 1 or index <= 10 and 2 or 3
        if type(step) == "table" then
            addStep(step[1], data.alliance, part, "Alliance")
            addStep(step[2], data.horde, part, "Horde")
        elseif step == reward.id then
            addStep(step)
        elseif index == 9 then
            addStep(step, {
                "С активным заданием купи 1 × " .. itemLink(data.gift) ..
                    " в {zone:627:Даларане} над {zone:619:Расколотыми островами}. Продавец — {npc:4} {point:4}.",
                "While on the quest, buy 1 × " .. itemLink(data.gift) ..
                    " in {zone:627} above the {zone:619}. See {npc:4} {point:4}.",
            }, part)
        else
            addStep(step, data.objectives[index] or commonObjectives[index], part)
        end
    end

    local worldQuest = questLink(data.worldQuest)
    local zoneMap = data.points[2].map
    local sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionPet = data.hatchling.speciesID,
            text = "Если локальные задания Legion ещё закрыты, выполни {quest:43341}. Обучись битвам питомцев. Возьми с собой 1 × " .. itemLink(data.food) ..
                ". Продавец — {npc:1} {point:1}. Когда в " .. ("{zone:%d:%s}"):format(zoneMap, data.zone) .. " появится " .. worldQuest ..
                ", убей матриарха. Цель — {npc:2} {point:2}. После победы тебя ждёт {npc:3} {point:3}. Покорми птенца через диалог." ..
                (data.approach and (" " .. data.approach[1]) or ""),
            englishText = "If Legion world quests are locked, complete {quest:43341}. Learn pet battling. Bring 1 × " .. itemLink(data.food) ..
                ". See {npc:1} {point:1} to buy it. When " .. worldQuest ..
                " is active in " .. ("{zone:%d}"):format(zoneMap) .. ", defeat the elite {npc:2} {point:2}. Then feed {npc:3} {point:3} through its dialogue." ..
                (data.approach and (" " .. data.approach[2]) or ""),
        },
        { title = "Первые задания птенца", englishTitle = "The hatchling's first quests", completionStep = chain.quests[5], account = true,
            text = "Призови питомца из журнала. Задания выдаёт " .. ("{npcID:%d}"):format(data.hatchling.id) ..
                ". Если птенец устал, снова призови его после ежедневного сброса. В уроках охоты побеждай диких питомцев, включая птенца в команду.\n\n" ..
                table.concat(route[1], "\n\n"),
            englishText = "Summon the pet from the journal. " .. ("{npcID:%d}"):format(data.hatchling.id) ..
                " offers the quests. If the hatchling needs rest, summon it again after the daily reset. For hunting lessons, defeat wild battle pets with the hatchling on your team.\n\n" ..
                table.concat(englishRoute[1], "\n\n"),
        },
        { title = "Локальные задания, подарок и уроки охоты", englishTitle = "World quests, a gift, and hunting lessons", completionStep = chain.quests[10], account = true,
            text = table.concat(route[2], "\n\n"), englishText = table.concat(englishRoute[2], "\n\n"),
        },
        { title = "Подземелье, рейд и командные бои", englishTitle = "Dungeon, raid, and team battles", completionStep = chain.quests[#chain.quests - 1], account = true,
            text = table.concat(route[3], "\n\n"), englishText = table.concat(englishRoute[3], "\n\n"),
        },
        { title = "Воссоединение", englishTitle = "Reunion", completionStep = reward.id, account = true,
            text = "Возьми " .. questLink(reward.id) .. ". С призванным птенцом вернись в " .. data.finish[1] ..
                " {point:5}. Когда появится {npc:5}, выбери в диалоге перевязку. Если NPC исчезнет, заверши задание кнопкой в журнале. Награда — " ..
                itemLink(data.mount) .. ".",
            englishText = "Accept " .. questLink(reward.id) .. ". With the hatchling summoned, return to " .. data.finish[2] ..
                " {point:5}. When {npc:5} appears, select the dialogue option to bandage her. If the NPC disappears, complete the quest from your quest log. You'll receive " ..
                itemLink(data.mount) .. ".",
        },
    }
    atlas.mountGuides[mountID] = { spell = chain.spell, sections = sections, points = data.points,
        progressSections = progressSections }
end

addFalcosaurGuide(793, {
    zone = "Азсуне",
    worldQuest = 44894,
    hatchling = { id = 115787, speciesID = 1977 },
    food = 128843,
    gift = 142498,
    mount = 137577,
    finish = { "Дельту Аллуванона в {zone:630:Азсуне}", "Alluvanon's Delta in {zone:630}" },
    points = {
        point(630, .4733, .4132, 109372, "Налисса Печаль Зари", "Nalysse Dawnsorrow"),
        point(630, .3557, .0566, 115674, "Кровогляд-матриарх", "Bloodgazer Matriarch"),
        point(630, .355, .075, 115741, "Осиротевший кровогляд", "Orphaned Bloodgazer"),
        point(627, .576, .526, 96780, "Эрит Примула", "Aerith Primrose"),
        point(630, .355, .075, 116139, "Раненый кровогляд-матриарх", "Injured Bloodgazer Matriarch"),
        silvermoonPhase,
        point(103, .594, .197, nil, "Таверна Экзодара", "Exodar inn"),
        point(110, .796, .586, nil, "Таверна старого Луносвета", "Old Silvermoon City Inn"),
        point(630, .612, .411, nil, "Вход в Око Азшары", "Eye of Azshara entrance"),
        nighthold,
    },
    alliance = { "Зайди с птенцом в таверну {zone:103:Экзодара} {point:7}.", "Take the hatchling into the inn in {zone:103:the Exodar} {point:7}." },
    horde = {
        "Зайди с птенцом в таверну старого {zone:110:Луносвета} возле Королевской биржи {point:8}. Переключить фазу поможет {npc:6} {point:6} на севере {zone:23:Восточных Чумных земель}.",
        "Take the hatchling into the inn by the Royal Exchange in old {zone:110} {point:8}. Ask {npc:6} {point:6} in northern {zone:23} to switch phases.",
    },
    objectives = {
        [3] = { "Победи 3 ученых манадемонов в {zone:630:Азсуне}.", "Defeat 3 Erudite Manafiends in {zone:630}." },
        [7] = { "Победи 3 оперившихся королевских орлов в {zone:630:Азсуне}.", "Defeat 3 Fledgling Kingfeathers in {zone:630}." },
        [10] = { "Победи 3 молодых крабов-ползунов в {zone:630:Азсуне}. Возьми в команду птенца и двух летающих питомцев.",
            "Defeat 3 Juvenile Scuttlebacks in {zone:630} with the hatchling and 2 Flying pets on the team." },
        [11] = { "Войди в Око Азшары в {zone:630:Азсуне} {point:9}. Твоя цель — {npcID:91808}. Победи его с призванным птенцом.",
            "Enter the Eye of Azshara dungeon in {zone:630} {point:9}. Defeat {npcID:91808} with the hatchling summoned." },
        [12] = { "Победи 3 пауков Скверны в {zone:630:Азсуне}. Возьми птенца и двух питомцев-зверьков.",
            "Defeat 3 Felspiders in {zone:630} with the hatchling and 2 Critter pets on the team." },
        [13] = { "Войди в Цитадель Ночи через подземный проход в {zone:680:Сурамаре} {point:10}. Твоя цель — {npcID:102263}. Победи его с призванным птенцом.",
            "Take the underground passage to the Nighthold in {zone:680} {point:10}. Defeat {npcID:102263} with the hatchling summoned." },
        [14] = { "Выиграй 3 локальные битвы питомцев. Призови птенца и возьми его в команду с двумя питомцами-животными.",
            "Win 3 pet battle world quests. Summon the hatchling and use it on the team with 2 Beast pets." },
    },
})

addFalcosaurGuide(794, {
    zone = "Штормхейме",
    worldQuest = 44893,
    hatchling = { id = 115785, speciesID = 1975 },
    food = 128763,
    gift = 142499,
    mount = 137579,
    finish = { "район Скалы Чаек в {zone:634:Штормхейме}", "Gull Rock in {zone:634}" },
    points = {
        fialla,
        point(634, .790, .760, 115671, "Злобоклюв-матриарх", "Direbeak Matriarch"),
        point(634, .7979, .6959, 115742, "Осиротевший злобоклюв", "Orphaned Direbeak"),
        point(627, .4402, .4647, 96484, "Заводной помощник", "Clockwork Assistant"),
        point(634, .7978, .6963, 116140, "Раненый злобоклюв-матриарх", "Injured Direbeak Matriarch"),
        point(87, .186, .514, nil, "Таверна «Горючий камень»", "Stonefire Tavern"),
        point(88, .458, .644, nil, "Таверна Громового Утеса", "Thunder Bluff inn"),
        point(634, .704, .694, nil, "Вход в Чертоги Доблести", "Halls of Valor entrance"),
        nighthold,
    },
    approach = { "К птенцу и раненому матриарху спускайся на уступ сверху.",
        "Drop onto the ledge from above to reach the hatchling and the injured matriarch." },
    alliance = { "Зайди с птенцом в таверну «Горючий камень» в {zone:87:Стальгорне} {point:6}.",
        "Take the hatchling into the Stonefire Tavern in {zone:87} {point:6}." },
    horde = { "Зайди с птенцом в таверну на {zone:88:Громовом Утесе} {point:7}.", "Take the hatchling into the inn in {zone:88} {point:7}." },
    objectives = {
        [3] = { "Победи 3 розовых тайпанов в {zone:634:Штормхейме}.", "Defeat 3 Rose Taipans in {zone:634}." },
        [7] = { "Победи 3 крохотные тени в {zone:634:Штормхейме}.", "Defeat 3 Tiny Apparitions in {zone:634}." },
        [10] = { "Победи 3 золотых орлят в {zone:634:Штормхейме}. Возьми в команду птенца и двух летающих питомцев.",
            "Defeat 3 Golden Eaglets in {zone:634} with the hatchling and 2 Flying pets on the team." },
        [11] = { "Войди в Чертоги Доблести в {zone:634:Штормхейме} {point:8}. Твоя цель — {npcID:99868}. Победи его с призванным птенцом.",
            "Enter the Halls of Valor in {zone:634} {point:8}. Defeat {npcID:99868} with the hatchling summoned." },
        [12] = { "Победи 3 грозовых бобров в {zone:634:Штормхейме}. Возьми птенца и двух механических питомцев.",
            "Defeat 3 Stormstruck Beavers in {zone:634} with the hatchling and 2 Mechanical pets on the team." },
        [13] = { "Войди в Цитадель Ночи через подземный проход в {zone:680:Сурамаре} {point:9}. Твоя цель — {npcID:101002}. Победи его с призванным птенцом.",
            "Take the underground passage to the Nighthold in {zone:680} {point:9}. Defeat {npcID:101002} with the hatchling summoned." },
        [14] = { "Выиграй 3 локальные битвы питомцев. Призови птенца и возьми его в команду с двумя питомцами-гуманоидами.",
            "Win 3 pet battle world quests. Summon the hatchling and use it on the team with 2 Humanoid pets." },
    },
})

addFalcosaurGuide(795, {
    zone = "Крутогорье",
    worldQuest = 44892,
    hatchling = { id = 115784, speciesID = 1974 },
    food = 128839,
    gift = 142501,
    mount = 137578,
    finish = { "район Туманного берега в {zone:650}", "the Misty Coast in {zone:650}" },
    points = {
        point(650, .298, .400, 108504, "Мариус Проклятие Скверны", "Marius Felbane"),
        point(650, .3513, .2193, 115673, "Снегоспин-матриарх", "Snowfeather Matriarch"),
        point(650, .3247, .2823, 115737, "Осиротевший снегоспин", "Orphaned Snowfeather"),
        point(627, .524, .689, 96999, "Сюзана Аверой", "Susana Averoy"),
        point(650, .3247, .2823, 116131, "Раненый снегоспин-матриарх", "Injured Snowfeather Matriarch"),
        point(84, .606, .750, nil, "Позолоченная роза", "Gilded Rose"),
        point(85, .536, .788, nil, "Сломанный клык", "Broken Tusk"),
        point(650, .495, .685, nil, "Вход в Логово Нелтариона", "Neltharion's Lair entrance"),
        nightmare,
    },
    approach = { "Ищи птенца на скалистом уступе к югу от гнёзд.",
        "The orphan waits on a rocky ledge south of the nests." },
    alliance = { "Зайди с птенцом в «Позолоченную розу» в {zone:84:Штормграде} {point:6}.",
        "Take the hatchling into the Gilded Rose in {zone:84} {point:6}." },
    horde = { "Зайди с птенцом в «Сломанный клык» в {zone:85:Оргриммаре} {point:7}.",
        "Take the hatchling into the Broken Tusk in {zone:85} {point:7}." },
    objectives = {
        [3] = { "Победи 3 северных ястребиных сов в {zone:650}.", "Defeat 3 Northern Hawk Owls in {zone:650}." },
        [7] = { "Победи 3 шипохвостых бобров в {zone:650}.", "Defeat 3 Spiketail Beavers in {zone:650}." },
        [10] = { "Победи 3 грязнопанцирных улиток в {zone:650}. Возьми в команду птенца и двух летающих питомцев.",
            "Defeat 3 Mudshell Conches in {zone:650} with the hatchling and 2 Flying pets on the team." },
        [11] = { "Войди в {zone:731} в {zone:650} {point:8}. Твоя цель — {npcID:91005}. Победи босса с призванным птенцом.",
            "Enter {zone:731} in {zone:650} {point:8}. Defeat {npcID:91005} with the hatchling summoned." },
        [12] = { "Победи 3 коралловых крабов в {zone:650}. Возьми птенца и двух питомцев-элементалей.",
            "Defeat 3 Coralback Fiddlers in {zone:650} with the hatchling and 2 Elemental pets on the team." },
        [13] = { "Войди в Изумрудный Кошмар у корней мирового древа в {zone:641:Валь'шаре} {point:9}. Твоя цель — {npcID:100497}. Победи его с призванным птенцом.",
            "Enter the Emerald Nightmare at the roots of the world tree in {zone:641} {point:9}. Defeat {npcID:100497} with the hatchling summoned." },
        [14] = { "Выиграй 3 локальные битвы питомцев. Призови птенца и возьми его в команду с двумя питомцами-нежитью.",
            "Win 3 pet battle world quests. Summon the hatchling and use it on the team with 2 Undead pets." },
    },
})

addFalcosaurGuide(796, {
    zone = "Валь'шаре",
    worldQuest = 44895,
    hatchling = { id = 115786, speciesID = 1976 },
    food = 128837,
    gift = 142500,
    mount = 137580,
    finish = { "район Зеленых утесов в {zone:641:Валь'шаре}", "the Verdant Cliffs in {zone:641}" },
    points = {
        fialla,
        point(641, .4801, .0975, 115672, "Острокоготь-матриарх", "Sharptalon Matriarch"),
        point(641, .4707, .1051, 115740, "Осиротевший острокоготь", "Orphaned Sharptalon"),
        point(627, .486, .382, 112007, "Мэл Линчен", "Mel Lynchen"),
        point(641, .471, .105, 116141, "Раненый острокоготь-матриарх", "Injured Sharptalon Matriarch"),
        darnassusPhase,
        undercityPhase,
        point(89, .624, .328, nil, "Таверна Дарнаса", "Darnassus inn"),
        point(90, .678, .386, nil, "Таверна Подгорода", "Undercity inn"),
        point(641, .590, .313, nil, "Вход в Чащу Темного Сердца", "Darkheart Thicket entrance"),
        nightmare,
    },
    alliance = {
        "Зайди с птенцом в таверну {zone:89:Дарнаса} {point:8}. Если город разрушен, найди {npc:6} {point:6} на {zone:62:Темных берегах} и попроси вернуть прежнюю фазу.",
        "Take the hatchling into the inn in {zone:89} {point:8}. If the city is destroyed, ask {npc:6} {point:6} in {zone:62} to return you to the old phase.",
    },
    horde = {
        "Зайди с птенцом в таверну {zone:90:Подгорода} {point:9}. Если город закрыт, найди {npc:7} {point:7} в {zone:18:Тирисфальских лесах} и попроси вернуть прежнюю фазу.",
        "Take the hatchling into the inn in {zone:90} {point:9}. If the city is inaccessible, ask {npc:7} {point:7} in {zone:18} to return you to the old phase.",
    },
    objectives = {
        [3] = { "Победи 3 весенних долгоногов в {zone:641:Валь'шаре}.", "Defeat 3 Spring Striders in {zone:641}." },
        [7] = { "Победи 3 жуткие личинки в {zone:641:Валь'шаре}.", "Defeat 3 Terror Larvae in {zone:641}." },
        [10] = { "Победи 3 рыжих кольцехвостых енотов в {zone:641:Валь'шаре}. Возьми в команду птенца и двух летающих питомцев.",
            "Defeat 3 Auburn Ringtails in {zone:641} with the hatchling and 2 Flying pets on the team." },
        [11] = { "Войди в {zone:733:Чащу Темного Сердца} в {zone:641:Валь'шаре} {point:10}. Твоя цель — {npcID:99200}. Победи его с призванным птенцом.",
            "Enter {zone:733} in {zone:641} {point:10}. Defeat {npcID:99200} with the hatchling summoned." },
        [12] = { "Победи 3 долинных порхунов в {zone:641:Валь'шаре}. Возьми птенца и двух водных питомцев.",
            "Defeat 3 Vale Flitters in {zone:641} with the hatchling and 2 Aquatic pets on the team." },
        [13] = { "Войди в Изумрудный Кошмар у корней мирового древа в {zone:641:Валь'шаре} {point:11}. Твоя цель — {npcID:103769}. Победи его с призванным птенцом.",
            "Enter the Emerald Nightmare at the roots of the world tree in {zone:641} {point:11}. Defeat {npcID:103769} with the hatchling summoned." },
        [14] = { "Выиграй 3 локальные битвы питомцев. Призови птенца и возьми его в команду с двумя магическими питомцами.",
            "Win 3 pet battle world quests. Summon the hatchling and use it on the team with 2 Magic pets." },
    },
})
