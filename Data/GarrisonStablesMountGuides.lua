local _, atlas = ...

-- https://www.wowhead.com/guide/garrisons/buildings/guide-to-the-garrison-stables
-- https://www.wowhead.com/guide/a-graduality-in-your-garrison-farming-draenor-mounts-and-pets-at-max-level-2760
-- Retail NPC and quest tooltips: https://nether.wowhead.com/tooltip/quest/36983?dataEnv=1&locale=7
local function point(map, x, y, npc, name, englishName)
    local zone = atlas.sourceUiMaps[map]
    return { map = map, x = x, y = y, npc = npc, npcName = name, englishNpcName = englishName,
        boss = name, englishBoss = englishName, place = zone[1], englishPlace = zone[2] }
end

local trainingTargets = {
    { point(539, .628, .390, 87083, "Большой Бивень", "Great-Tusk") },
    { point(525, .728, .698, 87085, "Раккири", "Rakkiri") },
    { point(543, .502, .380, 87084, "Распарыватель", "Riplash") },
    { point(535, .316, .546, 87086, "Гезз'ран", "Gezz'ran") },
    { point(542, .666, .756, 87087, "Клубнепор", "Bulbapore") },
    { point(550, .792, .716, 87147, "Горианский зверобой", "Gorian Beast-Lasher"), "жестокие огры", "Cruel Ogres" },
    { point(550, .686, .206, 87088, "Темнокрылый Рух", "Darkwing Roc") },
    { point(550, .430, .691, 87177, "Муха Страха", "Moth of Wrath") },
    { point(550, .906, .236, 87102, "Громоклич", "Thundercall") },
    { point(550, .532, .776, 87090, "Камнебур", "Ironbore") },
    { point(550, .690, .343, 87165, "Великий охотник Карак", "Karak the Great Hunter"), "орочьи охотники", "Orc Hunters" },
    { point(550, .630, .800, 87170, "Калечащий Коготь", "Maimclaw"), "гарны", "The Garn" },
}

-- Horde and Alliance sometimes have different localized names for the same lesson.
local questNames = {
    [36976] = "Тренировка талбука: жестокие огры",
    [36977] = "Тренировка талбука: Темнокрылый Рух",
    [36978] = "Тренировка талбука: Муха Страха",
    [36979] = "Тренировка талбука: Громоклич",
    [36980] = "Тренировка талбука: Камнебур",
    [36981] = "Тренировка талбука: орочьи охотники",
    [36982] = "Тренировка талбука: гарны",
    [37021] = "Дрессировка элекка: гарн",
    [37027] = "Дрессировка волка: орки-охотники",
    [37028] = "Дрессировка волка: гарн",
    [37063] = "Дрессировка элекка: жестокие огры.",
    [37068] = "Дрессировка элекка: орки-охотники",
    [37069] = "Дрессировка элекка: гарн",
    [37078] = "Дрессировка речного чудища: орки-охотники",
    [37079] = "Дрессировка речного чудища: гарн",
    [37103] = "Дрессировка талбука: орки-охотники",
    [37104] = "Дрессировка талбука: гарн",
    [37110] = "Дрессировка волка: орки-охотники",
    [37111] = "Дрессировка волка: гарн",
}

local keegan = { "Киган Огнебород", "Keegan Firebeard", id = 86973 }
local fanny = { "Фанни Огнебород", "Fanny Firebeard", id = 86974 }
local tormak = { "Тормак Бывалый", "Tormak the Scarred", id = 86979 }
local paluna = { "Ведунья Палуна", "Sage Paluna", id = 87242 }

local function addStablesGuide(mountID, entry)
    local chain = atlas.periodicQuestChains[mountID]
    local alliance, horde = chain.variants.Alliance, chain.variants.Horde
    local points, progress, locations = { entry.target }, {}, {}
    local captureQuests = { alliance.quests[1], horde.quests[1] }
    local finalQuests = { alliance.quests[#alliance.quests], horde.quests[#horde.quests] }
    local count = #alliance.quests - 1
    local firstTarget = #trainingTargets - count + 1

    for i = firstTarget, #trainingTargets do
        local target = trainingTargets[i][1]
        points[#points + 1] = target
        locations[#locations + 1] = ("{zone:%d} · {npc:%d} {point:%d}"):format(target.map, #points, #points)
    end

    local function addProgress(route, captureName, prefix)
        for i, id in ipairs(route.quests) do
            local title, englishTitle = captureName, entry.capture[3]
            if i > 1 then
                local target = trainingTargets[firstTarget + i - 2]
                title = questNames[id] or (prefix .. ": " .. (target[2] or target[1].npcName))
                englishTitle = entry.prefix[3] .. ": " .. (target[3] or target[1].englishNpcName)
            end
            progress[#progress + 1] = { title = title, englishTitle = englishTitle, progressQuest = { id = id } }
        end
    end
    addProgress(alliance, entry.capture[1], entry.prefix[1])
    addProgress(horde, entry.capture[2], entry.prefix[2])

    local function itemLink(item, locale) return ("{item:%d:%s}"):format(item[1], item[locale]) end
    local function captureLink(faction, trainer, locale, id, quest)
        return ("{npcID:%d:%s} · {side:%s} {quest:%d:%s}"):format(trainer.id, trainer[locale], faction, id, quest)
    end
    local trainingLocations = table.concat(locations, "\n")
    local captureLocation = ("{zone:%d} · {npc:1} {point:1}. "):format(entry.target.map)

    atlas.mountGuides[mountID] = { spell = chain.spell, points = points, progressSections = progress, sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionStep = captureQuests,
            text = "В гарнизоне {zone:572:Дренора} 2-го уровня построй стойла 1-го уровня на большом участке. Получи задание на поимку у своего тренера в стойлах. Новые задания на поимку открываются по одному после ежедневного сброса.\n"
                .. captureLink("Alliance", entry.allianceTrainer, 1, alliance.quests[1], entry.capture[1]) .. "\n"
                .. captureLink("Horde", entry.hordeTrainer, 1, horde.quests[1], entry.capture[2]),
            englishText = "Build level 1 Stables on a large plot in your level 2 {zone:572} garrison. Pick up the capture quest from your trainer in the Stables. One new capture quest becomes available per daily reset.\n"
                .. captureLink("Alliance", entry.allianceTrainer, 2, alliance.quests[1], entry.capture[3]) .. "\n"
                .. captureLink("Horde", entry.hordeTrainer, 2, horde.quests[1], entry.capture[3]) },
        { title = "Поимка", englishTitle = "Capture", completionStep = captureQuests,
            text = captureLocation .. "Сядь на наземного маунта, выбери молодое животное и используй "
                .. itemLink(entry.lasso, 2) .. ". Следуй за ним, пока оно не устанет. Если лассо порвётся, поймай животное снова. Сдай задание в стойлах.",
            englishText = captureLocation .. "Ride a ground mount, target the young animal and use the "
                .. itemLink(entry.lasso, 3) .. ". Follow it until it tires. If the rope breaks, lasso it again. Turn in the quest at the Stables." },
        { title = "Тренировки", englishTitle = "Training", completionStep = finalQuests,
            text = ("После поимки пройди %d заданий тренера. После ежедневного сброса возвращайся в стойла за следующей тренировкой. У цели призови обучаемого маунта предметом %s и победи противника верхом именно на нём. Затем сдай задание тренеру.\n%s"):format(
                count, itemLink(entry.whistle, 2), trainingLocations),
            englishText = ("After the capture, complete %d training quests. Return to the Stables after each daily reset for the next lesson. At the target, use the %s to summon your training mount. Stay on it until you defeat the target, then turn in the quest.\n%s"):format(
                count, itemLink(entry.whistle, 3), trainingLocations) },
        { title = "Награда", englishTitle = "Reward", completionStep = finalQuests,
            text = ("Финальное задание доступно с 40-го уровня. Победи гарна в {zone:550:Награнде} {point:%d}, сдай задание в стойлах и забери %s."):format(#points, itemLink(entry.reward, 2)),
            englishText = ("The final quest requires level 40. Defeat the garn in {zone:550} {point:%d}, then return to the Stables for %s."):format(#points, itemLink(entry.reward, 3)) },
    } }
end

addStablesGuide(609, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    capture = { "Поимка копытня", "Поимка копытня", "Capturing a Clefthoof" },
    prefix = { "Тренировка копытня", "Тренировка копытня", "Clefthoof Training" },
    target = point(525, .554, .200, 86847, "Молодой ледяной копытень", "Young Icehoof"),
    lasso = { 118181, "Лассо для ловли копытня", "Clefthoof Lasso" },
    whistle = { 118348, "Свисток для обучаемого ледяного копытня", "Icehoof-In-Training Whistle" },
    reward = { 116656, "Обученный ледяной копытень", "Trained Icehoof" },
})
addStablesGuide(615, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    capture = { "Повязать элекка", "Пленение элекка", "Entangling an Elekk" },
    prefix = { "Тренировка элекка", "Дрессировка элекка", "Elekk Training" },
    target = point(550, .862, .410, 86852, "Молодой лугопотам", "Young Meadowstomper"),
    lasso = { 118286, "Лассо для ловли элекка", "Elekk Lasso" },
    whistle = { 118349, "Свисток для обучаемого лугопотама", "Meadowstomper-In-Training Whistle" },
    reward = { 116662, "Обученный лугопотам", "Trained Meadowstomper" },
})
addStablesGuide(628, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    capture = { "Одолеть вепря", "Против вепря", "Besting a Boar" },
    prefix = { "Тренировка вепря", "Тренировка вепря", "Boar Training" },
    target = point(543, .460, .400, 86850, "Молодой камнеклык", "Young Rocktusk"),
    lasso = { 118185, "Лассо для ловли вепря", "Boar Lasso" },
    whistle = { 118351, "Свисток для обучаемого камнеклыка", "Rocktusk-In-Training Whistle" },
    reward = { 116675, "Обученный камнеклык", "Trained Rocktusk" },
})
addStablesGuide(629, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    capture = { "Ручное чудище", "Ручное чудище", "Requisition a Riverbeast" },
    prefix = { "Тренировка речного чудища", "Дрессировка речного чудища", "Riverbeast Training" },
    target = point(535, .634, .554, 86848, "Молодой грязеплав", "Young Riverwallow"),
    lasso = { 118285, "Лассо для ловли речного чудища", "Riverbeast Lasso" },
    whistle = { 118350, "Свисток для обучаемого грязеплава", "Riverwallow-In-Training Whistle" },
    reward = { 116676, "Обученный грязеплав", "Trained Riverwallow" },
})
addStablesGuide(637, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    capture = { "Укрощение талбука", "Укрощение талбука", "Taming a Talbuk" },
    prefix = { "Дрессировка талбука", "Дрессировка талбука", "Talbuk Training" },
    target = point(539, .508, .298, 86801, "Молодой среброшкурый талбук", "Young Silverpelt"),
    lasso = { 118179, "Лассо для ловли талбука", "Talbuk Lasso" },
    whistle = { 118352, "Свисток для обучаемого среброшкурого талбука", "Silverpelt-In-Training Whistle" },
    reward = { 116774, "Обученный среброшкурый талбук", "Trained Silverpelt" },
})
addStablesGuide(647, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    capture = { "Приручить волка", "Борьба с волком", "Wrangling a Wolf" },
    prefix = { "Дрессировка волка", "Дрессировка волка", "Wolf Training" },
    target = point(550, .590, .610, 86851, "Молодой рычун", "Young Snarler"),
    lasso = { 118182, "Лассо для ловли волка", "Wolf Lasso" },
    whistle = { 118353, "Свисток для обучаемого рычуна", "Snarler-In-Training Whistle" },
    reward = { 116784, "Обученный рычун", "Trained Snarler" },
})
