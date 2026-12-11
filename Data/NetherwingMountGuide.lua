local _, atlas = ...

-- https://worldofwarcraft.blizzard.com/en-us/news/23523203
-- https://www.wowhead.com/quest=10804/kindness
-- https://www.wowhead.com/quest=10858/karynaku
-- https://www.wowhead.com/quest=10866/zuluhed-the-whacked
-- https://www.wowhead.com/quest=11013/in-service-of-the-illidari
-- https://www.wowhead.com/quest=11050/accepting-all-eggs
-- https://www.wowhead.com/quest=11107/bow-to-the-highlord
-- https://www.wowhead.com/quest=11108/lord-illidan-stormrage
-- https://www.wowhead.com/npc=23489/drake-dealer-hurlunk
-- NPC display data: https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/base/db_world/creature_template_model.sql
local camp, englishCamp = "Лагерь Драконьей Пасти, Запределье", "Dragonmaw Base Camp, Outland"
local shattrath, englishShattrath = "Нижний город, Шаттрат", "Lower City, Shattrath"
local points = {
    { map = 104, x = .606, y = .582, npc = 22113, displayID = 20813, boss = "Морденай", englishBoss = "Mordenai",
        npcName = "Морденай", englishNpcName = "Mordenai",
        place = "Поля Крыльев Пустоты, Запределье", englishPlace = "Netherwing Fields, Outland" },
    { map = 104, x = .662, y = .856, npc = 23139, displayID = 21274, boss = "Властитель Мор'гор", englishBoss = "Overlord Mor'ghor",
        npcName = "Властитель Мор'гор", englishNpcName = "Overlord Mor'ghor",
        place = camp, englishPlace = englishCamp },
    { map = 104, x = .660, y = .864, npc = 23140, displayID = 21275, boss = "Надсмотрщик Варкул Дыхание Дракона", englishBoss = "Taskmaster Varkule Dragonbreath",
        npcName = "Надсмотрщик Варкул Дыхание Дракона", englishNpcName = "Taskmaster Varkule Dragonbreath",
        place = camp, englishPlace = englishCamp },
    { map = 104, x = .660, y = .866, npc = 23141, displayID = 21276, boss = "Язрилл Наемник", englishBoss = "Yarzill the Merc",
        npcName = "Язрилл Наемник", englishNpcName = "Yarzill the Merc",
        place = camp, englishPlace = englishCamp },
    { map = 111, x = .666, y = .168, npc = 23433, displayID = 21504, boss = "Бартамус", englishBoss = "Barthamus",
        npcName = "Бартамус", englishNpcName = "Barthamus",
        place = shattrath, englishPlace = englishShattrath },
    { map = 104, x = .656, y = .860, npc = 23489, displayID = atlas.sourceNpcDisplayIDs[23489],
        boss = "Продавец драконов Харлунк", englishBoss = "Drake Dealer Hurlunk", npcName = "Продавец драконов Харлунк", englishNpcName = "Drake Dealer Hurlunk",
        place = camp, englishPlace = englishCamp },
    { map = 104, x = .619, y = .600, npc = 21657, boss = "Нельтараку", englishBoss = "Neltharaku",
        npcName = "Нельтараку", englishNpcName = "Neltharaku",
        place = "Поля Крыльев Пустоты, Запределье", englishPlace = "Netherwing Fields, Outland" },
    { map = 104, x = .698, y = .614, npc = 22112, boss = "Каринаку", englishBoss = "Karynaku",
        npcName = "Каринаку", englishNpcName = "Karynaku",
        place = "Крепость Драконьей Пасти, Запределье", englishPlace = "Dragonmaw Fortress, Outland" },
    { map = 104, x = .710, y = .626, approximate = true, npc = 11980, displayID = 11996,
        boss = "Зулухед Измученный", englishBoss = "Zuluhed the Whacked",
        npcName = "Зулухед Измученный", englishNpcName = "Zuluhed the Whacked",
        place = "Крепость Драконьей Пасти, Запределье", englishPlace = "Dragonmaw Fortress, Outland" },
}

local progressSections = {}
local function progressQuest(id, point, name, englishName)
    progressSections[#progressSections + 1] = {
        title = name, englishTitle = englishName, progressQuest = { id = id, point = point },
    }
end

progressQuest(10804, 1, "Доброта", "Kindness")
progressQuest(10811, 1, "Поиски Нельтараку", "Seek Out Neltharaku")
progressQuest(10814, 7, "История Нельтараку", "Neltharaku's Tale")
progressQuest(10836, 7, "Переполох в крепости Драконьей Пасти", "Infiltrating Dragonmaw Fortress")
progressQuest(10837, 7, "На Кряж Крыльев Пустоты!", "To Netherwing Ledge!")
progressQuest(10854, 7, "Силы Нельтараку", "The Force of Neltharaku")
progressQuest(10858, 7, "Каринаку", "Karynaku")
progressQuest(10866, 8, "Зулухед Измученный", "Zuluhed the Whacked")
progressQuest(10872, 8, "Зулухед Измученный", "Zuluhed the Whacked")
progressQuest(10870, 8, "Союзник Крыльев Пустоты", "Ally of the Netherwing")
progressQuest(10871, 8, "Союзник Крыльев Пустоты", "Ally of the Netherwing")
progressQuest(11012, 1, "Клятва в верности Крыльям Пустоты", "Blood Oath of the Netherwing")
progressQuest(11013, 1, "В услужении у Иллидари", "In Service of the Illidari")
progressQuest(11014, 2, "Задание десятника", "Enter the Taskmaster")
progressQuest(11053, 3, "Новое назначение", "Rise, Overseer!")
progressQuest(11084, 3, "Стой прямо, капитан!", "Stand Tall, Captain!")
progressQuest(11092, 3, "Приветствую тебя, Командир!", "Hail, Commander!")
progressQuest(11107, 3, "Склонитесь перед верховным господином", "Bow to the Highlord")
progressQuest(11108, 2, "Владыка Иллидан Ярость Бури", "Lord Illidan Stormrage")

local rewardLines, englishRewardLines, freeDrakeQuests = {}, {}, {}
for mountID = 186, 191 do
    local reward = atlas.questMountRewards[mountID]
    local quest = reward.quests[1]
    local npc = quest.givers[1]
    local location = atlas.questGiverWaypoints[quest.id][1]
    local names = atlas.questGiverNames[npc]
    local index = #points + 1
    points[index] = { map = location.map, x = location.x, y = location.y, npc = npc,
        displayID = atlas.sourceNpcDisplayIDs[npc], boss = names.name, englishBoss = names.englishName,
        npcName = names.name, englishNpcName = names.englishName,
        place = shattrath, englishPlace = englishShattrath }
    freeDrakeQuests[#freeDrakeQuests + 1] = quest.id
    progressQuest(quest.id, index, quest.name, quest.englishName)
    rewardLines[#rewardLines + 1] = ("{npc:%d} · {quest:%d:%s}"):format(index, quest.id, quest.name)
    englishRewardLines[#englishRewardLines + 1] = ("{npc:%d} · {quest:%d:%s}"):format(index, quest.id, quest.englishName)
end

local sections = {
    { title = "С чего начать", englishTitle = "Getting started", completionStep = 10804,
        text = "Лети на Поля Крыльев Пустоты на юго-востоке {zone:104:долины Призрачной Луны} в {zone:101:Запределье}. {npc:1} ходит среди кристаллов рядом с отмеченной точкой. Возьми у него {quest:10804:Доброта}. Подбирай с камнедеров добычу {item:31372:Туша скалопалого камнедера}. Можно собрать её из 5 × {item:31373:Потроха скалопалого камнедера}. Клади туши на землю под кружащими драконами, чтобы накормить восемь взрослых драконов.",
        englishText = "Fly to the Netherwing Fields in southeastern {zone:104:Shadowmoon Valley}, {zone:101:Outland}. {npc:1} patrols among the crystals near the marker. Pick up {quest:10804:Kindness}. Loot a {item:31372:Rocknail Flayer Carcass} from the flayers or combine 5 × {item:31373:Rocknail Flayer Giblets} to make one. Place carcasses beneath the circling drakes to feed eight mature drakes." },
    { title = "Освободи Каринаку", englishTitle = "Free Karynaku", completionStep = 10870,
        text = "Сдай {quest:10804:Доброта} и возьми {quest:10811:Поиски Нельтараку}. {npc:7} летает высоко над Полями Крыльев Пустоты. Выслушай его историю, выполни его задания и возьми {quest:10858:Каринаку}. Лети на верхнюю площадку крепости Драконьей Пасти. Там ждёт {npc:8}. Возьми у неё {quest:10866:Зулухед Измученный}. Цель задания — {npc:9}. Убей его. Ключ освободит пленницу. По заданию {quest:10870:Союзник Крыльев Пустоты} она отнесёт тебя обратно на поля, где ждёт {npc:1}. Сдай задание, чтобы достичь равнодушия с фракцией {faction:1015:Крылья Пустоты}.",
        englishText = "Turn in {quest:10804:Kindness} and pick up {quest:10811:Seek Out Neltharaku}. {npc:7} flies high over the Netherwing Fields. Listen to his story, do his quests, then pick up {quest:10858:Karynaku}. Fly to {npc:8} on the upper platform of Dragonmaw Fortress. Take {quest:10866:Zuluhed the Whacked}, defeat {npc:9}, and use his key to free her. During {quest:10870:Ally of the Netherwing}, she carries you back to {npc:1}. Turn in the quest to reach Neutral with {faction:1015:Netherwing}." },
    { title = "Открой лагерь Драконьей Пасти", englishTitle = "Unlock Dragonmaw Base Camp", completionStep = 11014,
        text = "{npc:1} примет {quest:11012:Клятва в верности Крыльям Пустоты} и выдаст {quest:11013:В услужении у Иллидари}. Лети на Кряж Крыльев Пустоты. Задание примет {npc:2}. Маскировка при подлёте позволит поговорить с орками лагеря. Возьми у него {quest:11014:Задание десятника}. Его примет {npc:3}.",
        englishText = "Turn in {quest:11012:Blood Oath of the Netherwing} with {npc:1}, then pick up {quest:11013:In Service of the Illidari}. Fly to Netherwing Ledge and turn in the quest to {npc:2}. Your disguise lets you speak to the orcs as you approach the camp. Then take {quest:11014:Enter the Taskmaster} from him and turn it in to {npc:3}." },
    { title = "Достигни превознесения", englishTitle = "Reach Exalted", completionStanding = { factionID = 1015, rank = 8 },
        text = "Выполняй ежедневные задания в лагере и на Кряже Крыльев Пустоты. На дружелюбии, уважении и почтении {npc:3} по очереди выдаёт задания {quest:11053:Новое назначение}, {quest:11084:Стой прямо, капитан!} и {quest:11092:Приветствую тебя, Командир!}. Эти задания принимает {npc:2}.\n\nДля дополнительной репутации выполни {quest:11019:Друг в тылу врага}. Задание предлагает {npc:4}. Первое найденное яйцо {item:32506:Яйцо дракона из стаи Крыльев Пустоты} сдай за {quest:11049:Большая Охота}. Остальные яйца сдавай там же по одному через {quest:11050:Собрать их все!}. На земле на Кряже и в шахтах ищи {object:185915:Яйцо дракона из стаи Крыльев Пустоты}. Яйца также выпадают с местных противников.",
        englishText = "Do the daily quests in the camp and on Netherwing Ledge. At Friendly, Honored, and Revered, take {quest:11053:Rise, Overseer!}, {quest:11084:Stand Tall, Captain!}, and {quest:11092:Hail, Commander!} in order from {npc:3}. Turn them in to {npc:2}.\n\nFor extra reputation, complete {quest:11019:Your Friend On The Inside} with {npc:4}. Turn in your first {item:32506:Netherwing Egg} for {quest:11049:The Great Netherwing Egg Hunt}. Turn in further eggs one at a time through {quest:11050:Accepting All Eggs}. Look for the {object:185915:Netherwing Egg} on the ground on the ledge and in the mines. Local enemies can also drop eggs." },
    { title = "Пройди финал на Кряже", englishTitle = "Finish the Netherwing story", completionStep = 11108,
        text = "На превознесении {npc:3} предложит задание {quest:11107:Склонитесь перед верховным господином}. {npc:2} примет его и выдаст {quest:11108:Владыка Иллидан Ярость Бури}. Выйди следом за ним, дождись конца сцены и перелёта в {zone:111:Шаттрат} на драконе. В Нижнем городе задание примет {npc:5}.",
        englishText = "At Exalted, pick up {quest:11107:Bow to the Highlord} from {npc:3}. Turn it in to {npc:2} and take {quest:11108:Lord Illidan Stormrage}. Follow him outside, stay for the scene, and let the drake carry you to {zone:111:Shattrath}. Turn in the quest to {npc:5} in Lower City." },
    { title = "Первый дракон бесплатно", englishTitle = "Choose your free drake", completionStep = freeDrakeQuests,
        text = "{npc:5} стоит в Нижнем городе. Рядом с ним шесть драконов. Выбери один цвет и выполни задание у самого дракона. В награду получишь поводья выбранного цвета.\n\n"
            .. table.concat(rewardLines, "\n"),
        englishText = "Six drakes stand by {npc:5} in Lower City. Choose one color and complete that drake's quest to receive the matching reins.\n\n"
            .. table.concat(englishRewardLines, "\n") },
    { title = "Купи остальные расцветки", englishTitle = "Buy the remaining colors",
        text = "После получения бесплатного дракона вернись в лагерь Драконьей Пасти на Кряже Крыльев Пустоты. У кузницы {npc:6} продаёт поводья остальных расцветок за {gold:200} за каждую.",
        englishText = "After claiming your free drake, return to Dragonmaw Base Camp on Netherwing Ledge. {npc:6} stands by the forge and sells the remaining colors for {gold:200} each." },
}

for mountID = 186, 191 do
    atlas.mountGuides[mountID] = { spell = atlas.questMountRewards[mountID].spell, points = points,
        sections = sections, progressSections = progressSections }
end
