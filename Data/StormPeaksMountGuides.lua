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
    progressQuest = { id = 12843, name = "Они забрали наших мужчин!", englishName = "They Took Our Men!", point = 1 },
    text = "Отправляйся в К3 на юге {zone:120:Грозовой гряды} в Нордсколе. В гостинице тебя ждёт {npc:1}. Возьми {quest:12843:Они забрали наших мужчин!}, добудь ключи в деревне Сифрельдар и освободи пятерых гоблинов.",
    englishText = "Go to K3 in the southern {zone:120:Storm Peaks}, Northrend. Speak to {npc:1} in the inn for {quest:12843:They Took Our Men!}. Collect keys in Sifreldar Village and free five captive goblins.",
}

atlas.mountGuides[237] = { spell = 54753, points = { gretchen, gretta, thyra }, sections = {
    rescue,
    { title = "Открой задания Бруннхильдара", englishTitle = "Unlock the Brunnhildar dailies",
        progressQuest = { id = 12886, name = "Драконобойца", englishName = "The Drakkensryd", point = 2 },
        text = "Следуй за Лок'лирой через рудник в Бруннхильдар. По сюжету последовательно пройди {quest:12971:Вызов принят}, {quest:12997:В Яму!} и {quest:12886:Драконобойца}. Каждый из них открывает своё ежедневное задание.",
        englishText = "Follow Lok'lira through the mine to Brunnhildar. The story takes you through {quest:12971:Taking on All Challengers}, {quest:12997:Into the Pit} and {quest:12886:The Drakkensryd}. Each unlocks a different daily." },
    { title = "Открой задание на яйца", englishTitle = "Unlock the egg daily",
        progressQuest = { id = 12925, name = "Верность традициям", englishName = "Aberrations", point = 3 },
        text = "В доме на юге деревни тебя ждёт {npc:3}. Выполни {quest:12925:Верность традициям}, чтобы Гретта могла предложить четвёртое задание ротации — {quest:13425:Смерть гнусным тварям!}.",
        englishText = "Find {npc:3} inside the house in southern Brunnhildar. Complete {quest:12925:Aberrations} to unlock the fourth daily in Gretta's rotation, {quest:13425:The Aberrations Must Die}." },
    { title = "Открой хильдские трофеи", englishTitle = "Open the Hyldnir Spoils",
        text = "Каждый день {npc:2} у протодраконов предлагает случайное задание. Сдай его и открой {item:44751:Хильдские трофеи}. Внутри могут оказаться {item:43962:Поводья белого северного медведя}. Если поводья не выпали, вернись после ежедневного сброса. Они также изредка появляются отдельным лотом на аукционе Черного рынка.",
        englishText = "Each day {npc:2} offers a random daily by the proto-drakes. Turn it in and open the {item:44751:Hyldnir Spoils} for a chance at the {item:43962:Reins of the White Polar Bear}. If they don't drop, return after the daily reset. The reins can also appear as a listing on the Black Market Auction House." },
} }

local openDunNiffelem = {
    title = "Помоги Ториму", englishTitle = "Help Thorim",
    progressQuest = { id = 12956, name = "Лучик надежды", englishName = "A Spark of Hope" },
    text = "Продолжай сюжет через Бруннхильдар до {quest:12886:Драконобойца}. В Храме Штормов тебя ждёт {npc:2}. По его заданию {quest:12915:Возобновление старых связей} отправляйся к Наковальне Фьорна. Обыскивай железных великанов, пока не найдёшь {item:41556:Покрытый шлаком металл}. Он начинает {quest:12922:Очищающее пламя}. Затем {object:192060:Наковальня Фьорна} выдаст {quest:12956:Лучик надежды} и вернись к Ториму.",
    englishText = "Follow the Brunnhildar story through {quest:12886:The Drakkensryd}. Meet {npc:2} at the Temple of Storms and follow {quest:12915:Mending Fences} to Fjorn's Anvil. Loot the Stormforged Iron Giants for {item:41556:Slag Covered Metal}, which starts {quest:12922:The Refiner's Fire}. Pick up {quest:12956:A Spark of Hope} at {object:192060:Fjorn's Anvil} and return to Thorim.",
}
local alliance = {
    title = "Открой Дун Ниффелем", englishTitle = "Unlock Dun Niffelem",
    progressQuest = { id = 12924, name = "Возобновление союза", englishName = "Forging an Alliance", point = 2 },
    text = "Возьми у Торима {quest:12924:Возобновление союза}. Отправляйся к королю Йоккуму в Дун Ниффелем, выполни поручения для переноса наковальни и сдай задание Ньормельду в поселении. Здесь появятся ежедневные задания для фракции {faction:1119:Сыны Ходира}.",
    englishText = "Take {quest:12924:Forging an Alliance} from Thorim. Visit King Jokkum in Dun Niffelem, follow the quests to bring the anvil back and turn in the quest to Njormeld in the settlement. You can now do dailies here for {faction:1119:The Sons of Hodir}.",
}

local function standingStep(rank, title, englishTitle)
    return { title = title, englishTitle = englishTitle,
        completionStanding = { factionID = 1119, rank = rank },
        text = "Выполняй ежедневные задания в Дун Ниффелеме. У восточного входа стоит {npc:3}. Для повторяемого задания {quest:13559:Подношение Ходиру} приноси по 10 × {item:42780:Реликвия Ульдуара}. Реликвии можно купить на обычном аукционе. Во время путешествий во времени по Нордсколу {npc:4} у центрального фонтана Даларана также продаёт {item:129943:Знак признания Сынов Ходира} за 50 × {currency:1166:Искаженный временем знак}.",
        englishText = "Do the dailies in Dun Niffelem. For a repeatable turn-in, bring 10 × {item:42780:Relic of Ulduar} to {npc:3} by the eastern entrance for {quest:13559:Hodir's Tribute}. You can buy the relics on the Auction House. During Wrath Timewalking, {npc:4} by the central fountain in Northrend Dalaran also sells the {item:129943:Commendation of the Sons of Hodir} for 50 × {currency:1166:Timewarped Badge}.",
    }
end

local revered = standingStep(7, "Добейся почтения Сынов Ходира", "Reach Revered with the Sons of Hodir")
local exalted = standingStep(8, "Добейся превознесения Сынов Ходира", "Reach Exalted with the Sons of Hodir")
local mammothPoints = { gretchen, thorim, lillehoff, auzin }
local function mammoth(id, spell, side, standing, price, englishPrice)
    local reins = atlas.mountRewardItems[id][1]
    local buy = { title = "Купи поводья у интенданта", englishTitle = "Buy the reins from the quartermaster",
        text = ("{side:%s} Интендант {npc:3} продаёт {item:%d:%s}. %s"):format(side, reins.item, reins.name, price),
        englishText = ("{side:%s} Buy the {item:%d:%s} from {npc:3}. %s"):format(side, reins.item, reins.englishName, englishPrice) }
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
