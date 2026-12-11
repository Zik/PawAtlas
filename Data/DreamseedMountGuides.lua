local _, atlas = ...

-- https://worldofwarcraft.blizzard.com/en-us/news/24017020/
-- https://warcraft.wiki.gg/wiki/Emerald_Bounty
-- https://www.wowhead.com/quest=78821/blooming-dreamseeds
-- https://www.wowhead.com/item=210219/gigantic-dreamy-bounty
-- https://www.wowhead.com/quest=78388/gigantic-dreamseeds
-- https://warcraft.wiki.gg/wiki/Talisa_Whisperbloom
-- https://warcraft.wiki.gg/wiki/Sylvia_Whisperbloom
local function point(map, x, y, name, englishName, npc)
    return { map = map, x = x, y = y, boss = name, englishBoss = englishName,
        npc = npc, npcName = npc and name, englishNpcName = npc and englishName,
        place = map == 2200 and "Изумрудный Сон" or "Равнины Он'ары",
        englishPlace = map == 2200 and "Emerald Dream" or "Ohn'ahran Plains" }
end

local entrance = point(2023, .186, .518, "Вход в Изумрудный Сон", "Entrance to the Emerald Dream")
local soilByCamp = point(2200, .511, .586, "Плодородная почва у Центрального лагеря", "Fertile soil near the Central Encampment")
local soilEast = point(2200, .592, .587, "Плодородная почва к востоку от лагеря", "Fertile soil east of the encampment")
local soilSouth = point(2200, .545, .676, "Плодородная почва к югу от лагеря", "Fertile soil south of the encampment")
local talisa = point(2200, .4977, .6211, "Талиса Шелестоцвет", "Talisa Whisperbloom", 212797)
local sylvia = point(2200, .5975, .1689, "Сильвия Шелестоцвет", "Sylvia Whisperbloom", 211265)

local enterDream = {
    title = "Доберись до Изумрудного Сна", englishTitle = "Reach the Emerald Dream", completionStep = 76318,
    text = "Если портал в Изумрудном анклаве Вальдраккена уже открыт, он приведёт прямо в Центральный лагерь. При первом посещении следуй заданию {quest:76317:Зов Сна} на запад равнин Он’ары {point:1} и продолжи сюжет у входа в {zone:2200:Изумрудный Сон}.",
    englishText = "If you have unlocked the portal in Valdrakken's Emerald Enclave, take it straight to the Central Encampment. On your first visit, follow {quest:76317:Call of the Dream} to the western Ohn'ahran Plains {point:1} and continue the campaign at the entrance to the {zone:2200:Emerald Dream}.",
}

local harvestGigantic = {
    title = "Добыча из огромного семени", englishTitle = "Harvest a Gigantic Dreamseed",
    text = "На событии {quest:78319:Цветочный бум} может выпасть {item:208047:Огромное семя сна}. На 17-м уровне известности со Стражами Сна {npc:6} выдаёт сразу три за задание {quest:78388:Огромные семена Сна}.\n\nПосади своё семя в свободную грядку или вложи его в растение, выращиваемое из такого же огромного семени. Грядки есть у Центрального лагеря {point:2}, к востоку {point:3} и к югу {point:4} от него. Когда растение расцветёт, обыщи сундук. Награда за вложенное семя сразу попадёт в сумку, среди добычи могут быть поводья.",
    englishText = "A {item:208047:Gigantic Dreamseed} can drop from {quest:78319:The Superbloom}. At Renown 17 with the Dream Wardens, {npc:6} gives you three for {quest:78388:Gigantic Dreamseeds}.\n\nPlant yours in empty soil or contribute it to a plant already growing from another Gigantic Dreamseed. Try the patch near the Central Encampment {point:2}, east of it {point:3}, or south of it {point:4}. When the plant blooms, loot the cache. Your seed reward goes straight into your bags and can include mount reins.",
}

local earnSeedbloom = {
    title = "Получи проросшее семя для покупки", englishTitle = "Earn a Seedbloom for the purchase",
    text = "С 70-го уровня в Центральном лагере {npc:5} предлагает еженедельное задание {quest:78821:Цветение во Сне}. Посади три семени Сна и вернись за наградой {item:211376:Проросшее семя}. Если задания ещё нет, начни с истории о семенах. На севере тебя ждёт {npc:6}. Отнеси ей {quest:78172:Таинственные семена} и пройди цепочку до задания {quest:78206:Изумрудный дар}.",
    englishText = "From level 70, {npc:5} in the Central Encampment offers the weekly quest {quest:78821:Blooming Dreamseeds}. Plant three Dreamseeds, then return for your {item:211376:Seedbloom}. If the quest is missing, start with the Dreamseed introduction. Deliver the {quest:78172:Mysterious Seeds} to {npc:6} and follow her quest line through {quest:78206:Emerald Bounty}.",
}

local vendorPoints = { entrance, soilByCamp, soilEast, soilSouth, talisa, sylvia }
for _, id in ipairs({ 1808, 1810, 1816, 1817, 1833, 1835 }) do
    local reward = atlas.mountRewardItems[id][1]
    local requirement = atlas.vendorRenownRequirements[id]
    local purchase = {
        title = "Купи выбранные поводья", englishTitle = "Buy these specific reins",
        text = ("На %d-м уровне известности с фракцией {faction:2574:Стражи Сна} в продаже появятся {item:%d:%s}. Цена — 1 × {item:211376:Проросшее семя}. Поводья продают {npc:5} в Центральном лагере и {npc:6} на севере Изумрудного Сна."):format(requirement.level, reward.item, reward.name),
        englishText = ("At Renown %d with the {faction:2574:Dream Wardens}, you can buy the {item:%d:%s} for 1 × {item:211376:Seedbloom}. Visit {npc:5} in the Central Encampment or {npc:6} in the northern Emerald Dream."):format(requirement.level, reward.item, reward.englishName),
    }
    atlas.mountGuides[id] = { spell = requirement.spell, points = vendorPoints,
        sections = { enterDream, harvestGigantic, earnSeedbloom, purchase } }
end

-- https://www.wowhead.com/item=210059/reins-of-the-winter-night-dreamsaber
atlas.mountGuides[1815] = { spell = 424476, points = { entrance, soilByCamp, soilEast, soilSouth }, sections = {
    enterDream,
    { title = "Найди растущее семя", englishTitle = "Find a growing Dreamseed", completionStep = 78206,
        text = "Для зимнего саблезуба подходит семя любого размера. Загляни на грядку у Центрального лагеря {point:2}, восточнее {point:3} или южнее {point:4}. Если растение уже растёт, присоединись. Если грядка свободна, посади любое семя Сна.",
        englishText = "Any Dreamseed size works for the Winter Night Dreamsaber. Check the soil by the Central Encampment {point:2}, to the east {point:3}, or to the south {point:4}. Join a growing plant or start one yourself by planting any Dreamseed in an empty patch." },
    { title = "Полей растение и забери награду", englishTitle = "Nurture the plant and loot the cache",
        text = "Собери валюту {currency:2650:Изумрудная росинка} во время события {quest:78319:Цветочный бум} или рядом с растущими семенами. Внеси росинки в растение. За общую шкалу полива в 100% полагается {item:210226:Большой изумрудный цветок}. Шанс на {item:210059:Поводья зимнего саблезуба из Сна} есть и при малом или среднем цветке. Когда растение расцветёт, обыщи сундук — добыча за полив сразу попадёт в сумку.",
        englishText = "Gather {currency:2650:Emerald Dewdrop} during {quest:78319:The Superbloom} or near growing Dreamseeds. Contribute dewdrops to the plant. Filling the shared meter to 100% earns a {item:210226:Large Emerald Bloom}. Small and medium blooms can also yield the {item:210059:Reins of the Winter Night Dreamsaber}. Once the plant flowers, loot the cache to receive your rewards directly." },
} }
