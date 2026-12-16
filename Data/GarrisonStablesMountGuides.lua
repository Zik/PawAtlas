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
    point(539, .628, .390, 87083, "Большой Бивень", "Great-Tusk"),
    point(525, .728, .698, 87085, "Раккири", "Rakkiri"),
    point(543, .502, .380, 87084, "Распарыватель", "Riplash"),
    point(535, .316, .546, 87086, "Гезз'ран", "Gezz'ran"),
    point(542, .666, .756, 87087, "Клубнепор", "Bulbapore"),
    point(550, .792, .716, 87147, "Горианский зверобой", "Gorian Beast-Lasher"),
    point(550, .686, .206, 87088, "Темнокрылый Рух", "Darkwing Roc"),
    point(550, .430, .691, 87177, "Муха Страха", "Moth of Wrath"),
    point(550, .906, .236, 87102, "Громоклич", "Thundercall"),
    point(550, .532, .776, 87090, "Камнебур", "Ironbore"),
    point(550, .690, .343, 87165, "Великий охотник Карак", "Karak the Great Hunter"),
    point(550, .630, .800, 87170, "Калечащий Коготь", "Maimclaw"),
}

local keegan = 86973
local fanny = 86974
local tormak = 86979
local paluna = 87242

local function addStablesGuide(mountID, entry)
    local chain = atlas.periodicQuestChains[mountID]
    local alliance, horde = chain.variants.Alliance, chain.variants.Horde
    local points, locations = { entry.target }, {}
    local captureQuests = { alliance.quests[1], horde.quests[1] }
    local finalQuests = { alliance.quests[#alliance.quests], horde.quests[#horde.quests] }
    local count = #alliance.quests - 1
    local firstTarget = #trainingTargets - count + 1

    for i = firstTarget, #trainingTargets do
        local target = trainingTargets[i]
        points[#points + 1] = target
        locations[#locations + 1] = ("{zone:%d} · {npc:%d} {point:%d}"):format(target.map, #points, #points)
    end

    local function itemLink(item) return ("{item:%d}"):format(item) end
    local function captureLink(faction, npc, questID)
        return ("{npcID:%d} · {side:%s} {quest:%d}"):format(npc, faction, questID)
    end
    local trainingLocations = table.concat(locations, "\n")
    local captureLocation = ("{zone:%d} · {npc:1} {point:1}. "):format(entry.target.map)

    atlas.mountGuides[mountID] = { spell = chain.spell, points = points, sections = {
        { title = "С чего начать", englishTitle = "Getting started", completionStep = captureQuests,
            text = "В гарнизоне {zone:572:Дренора} 2-го уровня построй стойла 1-го уровня на большом участке. Получи задание на поимку у своего тренера в стойлах. Новые задания на поимку открываются по одному после ежедневного сброса.\n"
                .. captureLink("Alliance", entry.allianceTrainer, alliance.quests[1]) .. "\n"
                .. captureLink("Horde", entry.hordeTrainer, horde.quests[1]),
            englishText = "Build level 1 Stables on a large plot in your level 2 {zone:572} garrison. Pick up the capture quest from your trainer in the Stables. One new capture quest becomes available per daily reset.\n"
                .. captureLink("Alliance", entry.allianceTrainer, alliance.quests[1]) .. "\n"
                .. captureLink("Horde", entry.hordeTrainer, horde.quests[1]) },
        { title = "Поимка", englishTitle = "Capture", completionStep = captureQuests,
            text = captureLocation .. "Сядь на наземного маунта, выбери молодое животное и используй "
                .. itemLink(entry.lasso) .. ". Следуй за ним, пока оно не устанет. Если лассо порвётся, поймай животное снова. Сдай задание в стойлах.",
            englishText = captureLocation .. "Ride a ground mount, target the young animal and use the "
                .. itemLink(entry.lasso) .. ". Follow it until it tires. If the rope breaks, lasso it again. Turn in the quest at the Stables." },
        { title = "Тренировки", englishTitle = "Training", completionStep = finalQuests,
            text = ("После поимки пройди %d заданий тренера. После ежедневного сброса возвращайся в стойла за следующей тренировкой. У цели призови обучаемого маунта предметом %s и победи противника верхом именно на нём. Затем сдай задание тренеру.\n%s"):format(
                count, itemLink(entry.whistle), trainingLocations),
            englishText = ("After the capture, complete %d training quests. Return to the Stables after each daily reset for the next lesson. At the target, use the %s to summon your training mount. Stay on it until you defeat the target, then turn in the quest.\n%s"):format(
                count, itemLink(entry.whistle), trainingLocations) },
        { title = "Награда", englishTitle = "Reward", completionStep = finalQuests,
            text = ("Финальное задание доступно с 40-го уровня. Победи гарна в {zone:550:Награнде} {point:%d}, сдай задание в стойлах и забери %s."):format(#points, itemLink(entry.reward)),
            englishText = ("The final quest requires level 40. Defeat the garn in {zone:550} {point:%d}, then return to the Stables for %s."):format(#points, itemLink(entry.reward)) },
    } }
end

addStablesGuide(609, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    target = point(525, .554, .200, 86847, "Молодой ледяной копытень", "Young Icehoof"),
    lasso = 118181,
    whistle = 118348,
    reward = 116656,
})
addStablesGuide(615, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    target = point(550, .862, .410, 86852, "Молодой лугопотам", "Young Meadowstomper"),
    lasso = 118286,
    whistle = 118349,
    reward = 116662,
})
addStablesGuide(628, {
    allianceTrainer = keegan, hordeTrainer = tormak,
    target = point(543, .460, .400, 86850, "Молодой камнеклык", "Young Rocktusk"),
    lasso = 118185,
    whistle = 118351,
    reward = 116675,
})
addStablesGuide(629, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    target = point(535, .634, .554, 86848, "Молодой грязеплав", "Young Riverwallow"),
    lasso = 118285,
    whistle = 118350,
    reward = 116676,
})
addStablesGuide(637, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    target = point(539, .508, .298, 86801, "Молодой среброшкурый талбук", "Young Silverpelt"),
    lasso = 118179,
    whistle = 118352,
    reward = 116774,
})
addStablesGuide(647, {
    allianceTrainer = fanny, hordeTrainer = paluna,
    target = point(550, .590, .610, 86851, "Молодой рычун", "Young Snarler"),
    lasso = 118182,
    whistle = 118353,
    reward = 116784,
})

-- https://www.wowhead.com/achievement=9539/advanced-husbandry
-- https://www.wowhead.com/achievement=9706/the-stable-master
-- Each faction tracks the same six spell assets. The Darkwing Roc is a lesson only.
local stablesRoute = {
    { 9, 174379, "Начни на плато на северо-востоке. Дожидайся возрождения цели, меняя свистки по порядку.",
        "Start on the northeastern plateau. Work through the whistles in order as the target respawns." },
    { 11, 174367, "Лети на юго-запад к Камням Пророчества. Используй второй заряд каждого свистка.",
        "Fly southwest to the Stones of Prophecy. Use the second charge of each whistle." },
    { 6, 174355, "После шести побед вернись в стойла за новым комплектом свистков для южной части маршрута.",
        "After six kills, return to the Stables for fresh whistles for the southern leg of the route." },
    { 12, 174386, "На площадку ведёт подъём с востока {point:7}. Начни второй комплект свистков здесь.",
        "The ramp up to the platform starts to the east {point:7}. Start your second set of whistles here." },
    { 10, 174392, "Спустись на пляж западнее площадки. Используй второй заряд каждого свистка.",
        "Head down to the beach west of the platform. Use the second charge of each whistle." },
    { 8, 174373, "Закончи маршрут на западе. Если где-то осталось 5 из 6, проверь, у какого свистка остался заряд.",
        "Finish in the west. If a target is at 5 out of 6, check which whistle still has a charge." },
}

local function addStablesChallenge(mount, spell, alliance, horde, requirement, englishRequirement, reward, englishReward)
    local sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            text = "Построй стойла на большом участке гарнизона 2-го уровня в {zone:572:Дреноре}. На 40-м уровне или после основания заставы в {zone:550:Награнде} купи у торговца чертежами {item:112002}. Изучи чертёж и закажи улучшение за столом архитектора. Подними с пола в стойлах {item:118469}. С ним можно начать испытание на вепря ещё во время ежедневных тренировок.",
            englishText = "Build Stables on a large plot in your level 2 {zone:572} garrison. At level 40 or after establishing your {zone:550} outpost, buy {item:112002} from the blueprint vendor. Learn it and order the upgrade at the architect's table. Pick up the {item:118469} from the floor of the Stables. You can start the boar challenge during daily training." },
        { title = "Два испытания за 36 боёв", englishTitle = "Two challenges in 36 fights",
            text = "Заверши ежедневные тренировки всех шести животных для {achievement:9526}. В гарнизоне 3-го уровня купи и изучи {item:112003}. Заверши улучшение и подними у входа {item:118470}. Оставь в сумках и его, и {item:118469}, чтобы каждая победа шла в зачёт обоих достижений.",
            englishText = "Finish daily training for all six animals to earn {achievement:9526}. In a level 3 garrison, buy and learn {item:112003}. Finish construction and pick up the {item:118470} by the entrance. Keep it and the {item:118469} in your bags so each kill counts for both achievements." },
        { title = "Шесть свистков", englishTitle = "Six whistles",
            text = "В стойлах 3-го уровня попроси все шесть свистков для дополнительной тренировки.\n{side:Alliance} {npcID:86973}\n{side:Horde} {npcID:86979}\n\n{item:119441}\n{item:119442}\n{item:119443}\n{item:119444}\n{item:119445}\n{item:119446}\n\nУ каждого свистка три заряда. На каждой точке в {zone:550:Награнде} победи цель шесть раз, меняя свисток после каждой победы. Маунты из коллекции не засчитываются. После третьей точки вернись за новым комплектом. Ждать сброса не нужно.",
            englishText = "Ask for all six extra training whistles in your level 3 Stables.\n{side:Alliance} {npcID:86973}\n{side:Horde} {npcID:86979}\n\n{item:119441}\n{item:119442}\n{item:119443}\n{item:119444}\n{item:119445}\n{item:119446}\n\nEach whistle has three charges. At each stop in {zone:550}, kill the target six times, switching whistles after each kill. Journal mounts do not count. Return for a fresh set after the third stop. There is no need to wait for a reset." },
    }
    local points = {}
    for _, target in ipairs(stablesRoute) do
        local location = trainingTargets[target[1]]
        local index = #points + 1
        points[index] = location
        sections[#sections + 1] = {
            title = location.npcName, englishTitle = location.englishNpcName, point = index,
            liveProgress = true, completionCriterion = { Alliance = alliance, Horde = horde, asset = target[2] },
            text = ("{zone:550} · {npc:%d} {point:%d}. %s\nПо одной победе на каждом из шести обучаемых животных. Держи в сумке %s."):format(index, index, target[3], requirement),
            englishText = ("{zone:550} · {npc:%d} {point:%d}. %s\nDefeat this target once on each of the six mounts-in-training with the %s in your bags."):format(index, index, target[4], englishRequirement),
        }
    end
    points[7] = { map = 550, x = .651, y = .800, boss = "Подъём на площадку", englishBoss = "Ramp to the platform" }
    sections[#sections + 1] = { title = "Награда", englishTitle = "Reward", completionMount = mount,
        text = reward, englishText = englishReward }
    atlas.mountGuides[mount] = { spell = spell, points = points, sections = sections }
end

addStablesChallenge(621, 171629, 9539, 9705, "{item:118469}", "{item:118469}",
    "За 36 побед с {item:118469} получишь {mount:621}.\n{side:Alliance} {achievement:9539}\n{side:Horde} {achievement:9705}",
    "Earn the {mount:621} with 36 kills while carrying the {item:118469}.\n{side:Alliance} {achievement:9539}\n{side:Horde} {achievement:9705}")
addStablesChallenge(644, 171838, 9540, 9706, "{item:118470}", "{item:118470}",
    "За 36 побед с {item:118470} получишь {mount:644} и звание «Смотритель стойл».\n{side:Alliance} {achievement:9540}\n{side:Horde} {achievement:9706}",
    "Earn the {mount:644} and the Stable Master title with 36 kills while carrying the {item:118470}.\n{side:Alliance} {achievement:9540}\n{side:Horde} {achievement:9706}")
