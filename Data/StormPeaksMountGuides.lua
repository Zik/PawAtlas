local _, atlas = ...

-- https://warcraft.wiki.gg/wiki/The_Sons_of_Hodir_quest_chain
-- https://www.wowhead.com/quest=13425/the-aberrations-must-die
-- https://warcraft.wiki.gg/wiki/Reins_of_the_White_Polar_Bear
-- https://www.wowhead.com/faction=1119/the-sons-of-hodir
-- https://www.wowhead.com/item=129943/commendation-of-the-sons-of-hodir
local function npcPoint(id, name, englishName, map, x, y, place, englishPlace)
    return { npc = id, npcName = name, englishNpcName = englishName, boss = name, englishBoss = englishName,
        map = map, x = x, y = y, place = place, englishPlace = englishPlace }
end

local gretchen = npcPoint(29473, "Гретхен Искрошип", "Gretchen Fizzlespark", 120, .411, .861, "К3", "K3")
local gretta = npcPoint(29796, "Гретта Судья", "Gretta the Arbiter", 120, .508, .656, "Деревня Бруннхильдар", "Brunnhildar Village")
local thyra = npcPoint(30041, "Тира Квиншал", "Thyra Kvinnshal", 120, .484, .721, "Деревня Бруннхильдар", "Brunnhildar Village")
local thorim = npcPoint(29445, "Торим", "Thorim", 120, .334, .580, "Храм Штормов", "Temple of Storms")
local lillehoff = npcPoint(32540, "Лиллехофф", "Lillehoff", 120, .661, .614, "Дун Ниффелем", "Dun Niffelem")
local auzin = npcPoint(98690, "Аузин", "Auzin", 125, .505, .462, "Даларан, Нордскол", "Dalaran, Northrend")

local rescue = {
    title = "Начни цепочку в К3", englishTitle = "Start the quest line in K3",
    progressQuest = { id = 12843, point = 1 },
    text = "Отправляйся в К3 на юге {zone:120:Грозовой гряды} в Нордсколе. В гостинице тебя ждёт {npc:1}. Возьми {quest:12843}, добудь ключи в деревне Сифрельдар и освободи пятерых гоблинов.",
    englishText = "Go to K3 in the southern {zone:120:Storm Peaks}, Northrend. Speak to {npc:1} in the inn for {quest:12843}. Collect keys in Sifreldar Village and free five captive goblins.",
}

atlas.mountGuides[237] = { spell = 54753, points = { gretchen, gretta, thyra }, sections = {
    rescue,
    { title = "Открой задания Бруннхильдара", englishTitle = "Unlock the Brunnhildar dailies",
        progressQuest = { id = 12886, point = 2 },
        text = "Следуй за Лок'лирой через рудник в Бруннхильдар. По сюжету последовательно пройди {quest:12971}, {quest:12997} и {quest:12886}. Каждый из них открывает своё ежедневное задание.",
        englishText = "Follow Lok'lira through the mine to Brunnhildar. The story takes you through {quest:12971}, {quest:12997} and {quest:12886}. Each unlocks a different daily." },
    { title = "Открой задание на яйца", englishTitle = "Unlock the egg daily",
        progressQuest = { id = 12925, point = 3 },
        text = "В доме на юге деревни тебя ждёт {npc:3}. Выполни {quest:12925}, чтобы Гретта могла предложить четвёртое задание ротации — {quest:13425}.",
        englishText = "Find {npc:3} inside the house in southern Brunnhildar. Complete {quest:12925} to unlock the fourth daily in Gretta's rotation, {quest:13425}." },
    { title = "Открой хильдские трофеи", englishTitle = "Open the Hyldnir Spoils",
        text = "Каждый день {npc:2} у протодраконов предлагает случайное задание. Сдай его и открой {item:44751}. Внутри могут оказаться {item:43962}. Если поводья не выпали, вернись после ежедневного сброса. Они также изредка появляются отдельным лотом на аукционе Черного рынка.",
        englishText = "Each day {npc:2} offers a random daily by the proto-drakes. Turn it in and open the {item:44751} for a chance at the {item:43962}. If they don't drop, return after the daily reset. The reins can also appear as a listing on the Black Market Auction House." },
} }

local openDunNiffelem = {
    title = "Помоги Ториму", englishTitle = "Help Thorim",
    progressQuest = { id = 12956 },
    text = "Продолжай сюжет через Бруннхильдар до {quest:12886}. В Храме Штормов тебя ждёт {npc:2}. По его заданию {quest:12915} отправляйся к Наковальне Фьорна. Обыскивай железных великанов, пока не найдёшь {item:41556}. Он начинает {quest:12922}. Затем {object:192060} выдаст {quest:12956} и вернись к Ториму.",
    englishText = "Follow the Brunnhildar story through {quest:12886}. Meet {npc:2} at the Temple of Storms and follow {quest:12915} to Fjorn's Anvil. Loot the Stormforged Iron Giants for {item:41556}, which starts {quest:12922}. Pick up {quest:12956} at {object:192060} and return to Thorim.",
}
local alliance = {
    title = "Открой Дун Ниффелем", englishTitle = "Unlock Dun Niffelem",
    progressQuest = { id = 12924, point = 2 },
    text = "Возьми у Торима {quest:12924}. Отправляйся к королю Йоккуму в Дун Ниффелем, выполни поручения для переноса наковальни и сдай задание Ньормельду в поселении. Здесь появятся ежедневные задания для фракции {faction:1119}.",
    englishText = "Take {quest:12924} from Thorim. Visit King Jokkum in Dun Niffelem, follow the quests to bring the anvil back and turn in the quest to Njormeld in the settlement. You can now do dailies here for {faction:1119}.",
}

local function standingStep(rank, title, englishTitle)
    return { title = title, englishTitle = englishTitle,
        completionStanding = { factionID = 1119, rank = rank },
        text = "Выполняй ежедневные задания в Дун Ниффелеме. У восточного входа стоит {npc:3}. Для повторяемого задания {quest:13559} приноси по 10 × {item:42780}. Реликвии можно купить на обычном аукционе. Во время путешествий во времени по Нордсколу {npc:4} у центрального фонтана Даларана также продаёт {item:129943} за 50 × {currency:1166}.",
        englishText = "Do the dailies in Dun Niffelem. For a repeatable turn-in, bring 10 × {item:42780} to {npc:3} by the eastern entrance for {quest:13559}. You can buy the relics on the Auction House. During Wrath Timewalking, {npc:4} by the central fountain in Northrend Dalaran also sells the {item:129943} for 50 × {currency:1166}.",
    }
end

local revered = standingStep(7, "Добейся почтения Сынов Ходира", "Reach Revered with the Sons of Hodir")
local exalted = standingStep(8, "Добейся превознесения Сынов Ходира", "Reach Exalted with the Sons of Hodir")
local mammothPoints = { gretchen, thorim, lillehoff, auzin }
local function mammoth(id, spell, side, standing, price, englishPrice)
    local reins = atlas.mountRewardItems[id][1]
    local buy = { title = "Купи поводья у интенданта", englishTitle = "Buy the reins from the quartermaster",
        text = ("{side:%s} Интендант {npc:3} продаёт {item:%d}. %s"):format(side, reins.item, price),
        englishText = ("{side:%s} Buy the {item:%d} from {npc:3}. %s"):format(side, reins.item, englishPrice) }
    atlas.mountGuides[id] = { spell = spell, points = mammothPoints, sections = { rescue, openDunNiffelem, alliance, standing, buy } }
end

local icePrice = "Базовая цена {gold:1000}. С обычной скидкой за репутацию поводья стоят {gold:850} при почтении и {gold:800} при превознесении."
local englishIcePrice = "The base price is {gold:1000}. The standard reputation discount brings it down to {gold:850} at Revered or {gold:800} at Exalted."
local grandPrice = "Базовая цена {gold:10000}. При необходимом превознесении поводья стоят {gold:8000}."
local englishGrandPrice = "The base price is {gold:10000}. With the required Exalted discount, the reins cost {gold:8000}."
mammoth(258, 59797, "Horde", revered, icePrice, englishIcePrice)
mammoth(259, 59799, "Alliance", revered, icePrice, englishIcePrice)
mammoth(288, 61469, "Horde", exalted, grandPrice, englishGrandPrice)
mammoth(289, 61470, "Alliance", exalted, grandPrice, englishGrandPrice)

local function spawnPoint(map, x, y, boss, englishBoss, place, englishPlace)
    return { map = map, x = x, y = y, boss = boss, englishBoss = englishBoss, place = place, englishPlace = englishPlace }
end

local function drakeLoot(id, npc)
    local reins = atlas.mountRewardItems[id][1]
    return { title = "Забери поводья", englishTitle = "Loot the reins", completionMount = id,
        text = ("Если {npcID:%d} сам напал при сближении, это ещё не даёт права на добычу. Первый удар закрепляет добычу за игроком и теми участниками его группы, которые уже рядом. Даже заклинание без урона считается.\n{item:%d} можно получить в одиночку или в группе до пяти человек. В рейде и на пробном персонаже добыча недоступна."):format(npc, reins.item),
        englishText = ("If {npcID:%d} attacks as you approach, that alone does not secure the tag. The first hit or spell, even one that deals no damage, tags the drake for the player and their nearby party members. Only one person needs to attack.\nYou can loot the {item:%d} solo or in a party of up to five. Raid groups and Class Trial characters are ineligible."):format(npc, reins.item) }
end

-- https://www.wowhead.com/guide/time-lost-proto-drake-mount
-- https://warcraft-secrets.com/guides/time-lost-proto-drake
-- https://warcraft-secrets.com/wp-content/uploads/TLPD-Flight-Routes.jpg
atlas.mountGuides[265] = { spell = 60002,
    points = {
        spawnPoint(120, .315, .700, "Замёрзшее озеро", "Frozen Lake", "Грозовая гряда", "The Storm Peaks"),
        spawnPoint(120, .511, .712, "Деревня Бруннхильдар", "Brunnhildar Village", "Грозовая гряда", "The Storm Peaks"),
        spawnPoint(120, .350, .765, "Водопад", "Waterfall", "Грозовая гряда", "The Storm Peaks"),
        spawnPoint(120, .523, .350, "Ущелье Ульдуара", "Ulduar Ravine", "Грозовая гряда", "The Storm Peaks"),
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            text = "Лети на {zone:120:Грозовую гряду} в Нордсколе. Твоя цель — {npcID:32491}. Гораздо чаще вместо него появляется {npcID:32630}. Она летает по тем же маршрутам.\nПосле исчезновения тела любого из драконов до следующего появления обычно проходит 2–8 часов.",
            englishText = "Fly to {zone:120:the Storm Peaks} in Northrend to look for the {npcID:32491}. More often, {npcID:32630} spawns in its place. She follows the same flight paths.\nThe next spawn is usually 2–8 hours after either dragon's corpse disappears." },
        { title = "Четыре точки и маршруты полёта", englishTitle = "Four spawn points and flight paths",
            text = "От каждой точки дракон летит по своему кругу. Направление может меняться.\nЗамёрзшее озеро {point:1} — вокруг Храма Штормов.\nДеревня Бруннхильдар {point:2} — через К3 и обратно.\nВодопад {point:3} — вокруг Ледяной крепости.\nУщелье Ульдуара {point:4} — через Снежные равнины и Террасу Творцов.",
            englishText = "Each spawn has its own loop. The dragon can fly in either direction.\nFrozen Lake {point:1} — around the Temple of Storms.\nBrunnhildar Village {point:2} — down to K3 and back.\nWaterfall {point:3} — around Frosthold.\nUlduar Ravine {point:4} — across Snowdrift Plains and the Terrace of the Makers." },
        drakeLoot(265, 32491),
    },
}

-- https://www.wowhead.com/guide/aeonaxx-mount
-- https://warcraft-secrets.com/guides/phosphorescent-stone-drake
atlas.mountGuides[393] = { spell = 88718,
    points = {
        spawnPoint(207, .420, .436, "Северо-запад", "Northwest", "Подземье", "Deepholm"),
        spawnPoint(207, .430, .508, "Запад", "West", "Подземье", "Deepholm"),
        spawnPoint(207, .491, .556, "Центр", "Center", "Подземье", "Deepholm"),
        spawnPoint(207, .505, .635, "Юг", "South", "Подземье", "Deepholm"),
        spawnPoint(207, .537, .397, "Северо-восток", "Northeast", "Подземье", "Deepholm"),
        spawnPoint(207, .550, .541, "Восток", "East", "Подземье", "Deepholm"),
    },
    sections = {
        { title = "С чего начать", englishTitle = "Getting started",
            text = "Лети к Храму Земли в {zone:207}. Здесь появляется либо {npcID:50062}, либо летучая мышь {npcID:3868}. Мышь встречается чаще и исчезает примерно через 15 секунд.\nПосле исчезновения мыши или тела дракона до следующего появления обычно проходит 2–8 часов.",
            englishText = "Fly to the Temple of Earth in {zone:207}. Either {npcID:50062} or a bat called {npcID:3868} can spawn here. The bat is more common and disappears after about 15 seconds.\nThe next spawn is usually 2–8 hours after the bat or the drake's corpse disappears." },
        { title = "Шесть точек появления", englishTitle = "Six spawn points",
            text = "Дракон кружит рядом с местом появления. Ищи его ниже кольца парящих камней, обычно на высоте входа в подземелье {journal:67}.\nСеверо-запад {point:1}\nЗапад {point:2}\nЦентр {point:3}\nЮг {point:4}\nСеверо-восток {point:5}\nВосток {point:6}",
            englishText = "The drake circles close to its spawn point. Look below the ring of floating rocks, usually around the height of the entrance to {journal:67}.\nNorthwest {point:1}\nWest {point:2}\nCenter {point:3}\nSouth {point:4}\nNortheast {point:5}\nEast {point:6}" },
        drakeLoot(393, 50062),
    },
}
