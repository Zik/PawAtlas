local _, atlas = ...

-- https://warcraft.wiki.gg/wiki/Choosing_the_One
-- https://warcraft.wiki.gg/wiki/Order_of_the_Cloud_Serpent
-- https://www.wowhead.com/guide/reputation/order-of-the-cloud-serpent-guide
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Azure_Cloud_Serpent
local function point(npc, name, englishName, x, y)
    return { map = 371, x = x, y = y, npc = npc, npcName = name, englishNpcName = englishName,
        place = "Нефритовый лес", englishPlace = "The Jade Forest" }
end

local vendor
for _, merchant in ipairs(atlas.questRewardVendors) do
    if merchant.npc == 58414 then vendor = merchant break end
end
local anli = atlas.questGiverWaypoints[30188][1]
local points = {
    point(anli.npc, "Старейшина Анли", "Elder Anli", anli.x, anli.y),
    point(58225, "Инструктор Тун", "Instructor Tong", .653, .316),
    point(58228, "Инструктор Небесный Шип", "Instructor Skythorn", .574, .450),
    point(58420, "Инструктор Режущий Ветер", "Instructor Windblade", .586, .436),
    point(vendor.npc, vendor.name, vendor.englishName, vendor.x, vendor.y),
}

local island = {
    title = "Отправляйся за яйцом", englishTitle = "Find your egg",
    text = "В {zone:371:Нефритовом лесу} найди {npc:1} {point:1} и возьми {quest:30134:Дикость}. На острове к северо-востоку тебя ждёт {npc:2} {point:2}. Выполни три задания: убей восемь сауроков, верни шесть детёнышей в гнёзда и собери шесть яиц.",
    englishText = "In the Arboretum in {zone:371}, pick up {quest:30134:Wild Things} from {npc:1} {point:1}. Fly northeast to {npc:2} on Windward Isle {point:2}. Complete the three quests there by killing eight saurok, returning six hatchlings to their nests, and collecting six serpent eggs.",
    completionFlag = { id = 30138, point = 2 },
}
local training = {
    title = "Выращивай змея до почтения", englishTitle = "Raise your serpent to Revered", completionStanding = { factionID = 1271, rank = 7 },
    text = "Выполняй ежедневные задания {faction:1271:Ордена Облачного Змея}. Для дополнительной репутации ищи {object:214945:Ониксовое яйцо} на скалистых вершинах вокруг острова {point:2}. Отнеси {item:89155:Ониксовое яйцо} к {npc:1} {point:1}, чтобы получить 500 репутации без бонусов. На почтении у {npc:5} {point:5} можно купить {item:93229:Особый знак признания ордена Облачного Змея}, чтобы удвоить дальнейший прирост репутации.",
    englishText = "Complete daily quests for the {faction:1271:Order of the Cloud Serpent}. For extra reputation, look for the {object:214945:Onyx Egg} on the rocky spires around Windward Isle {point:2}. Each {item:89155:Onyx Egg} turned in to {npc:1} {point:1} awards 500 base reputation. At Revered, buy the {item:93229:Grand Commendation of the Order of the Cloud Serpent} from {npc:5} {point:5} to double future reputation gains.",
}
local flight = {
    title = "Пройди обучение полёту", englishTitle = "Complete flight training",
    text = "На почтении возьми у {npc:1} {point:1} задание {quest:30143:Растут, как сорняки}. Тебя ждёт {npc:4} {point:4}. Пролети через шесть облачных колец, пройди маршрут за инструктором и затем коснись десяти гоночных флагов в задании {quest:30187:Обучение полету: правильным курсом}. Продолжай сдавать яйца или выполнять ежедневные задания до превознесения.",
    englishText = "At Revered, take {quest:30143:They Grow Like Weeds} from {npc:1} {point:1} and meet {npc:4} {point:4}. Fly through six cloud rings, follow the instructor on the course, then touch ten race flags for {quest:30187:Flight Training: In Due Course}. Keep turning in eggs or doing daily quests until Exalted.",
    completionFlag = { id = 30187, point = 4 },
}

local function register(mountID, eggID, eggName, englishEggName, journeyID, reinsName, englishReinsName)
    local reward = atlas.questMountRewards[mountID]
    local finale = reward.quests[1]
    local egg = ("{item:%d:%s}"):format(eggID, eggName)
    local englishEgg = ("{item:%d:%s}"):format(eggID, englishEggName)
    local selectEgg = {
        title = "Выбери цвет и вылупи змея", englishTitle = "Choose a color and hatch your egg",
        text = ("В задании {quest:30138:Избранный} у {npc:2} {point:2} выбери %s, чтобы получить этого змея бесплатно. По заданию {quest:%d:Путешествие наездника} отнеси яйцо к {npc:3} {point:3} и дождись вылупления в задании {quest:30142:Это...}. Если уже выбрал другой цвет, этого змея можно купить на превознесении."):format(egg, journeyID),
        englishText = ("For {quest:30138:Choosing the One} at {npc:2} {point:2}, choose the %s to earn this color for free. Take it back to {npc:3} {point:3} on {quest:%d:The Rider's Journey} and watch it hatch during {quest:30142:It's A...}. If you picked another color, you can buy this one at Exalted."):format(englishEgg, journeyID),
        autoKey = "hatched:" .. journeyID, completionAll = { journeyID, 30142 },
    }
    local claim = {
        title = "Получи поводья", englishTitle = "Claim the reins",
        completionMount = mountID,
        text = ("На превознесении вернись к {npc:1} {point:1}. Если ты вырастил змея из яйца %s, выполни {quest:%d:%s}. После церемонии получи {item:%d:%s}.\n\nЕсли вырастил змея другого цвета, {npc:5} {point:5} продаёт эти поводья. Базовая цена — {gold:%d}, со скидкой за превознесение — {gold:2400} за цвет."):format(egg, finale.id, finale.name, finale.item, reinsName, vendor.gold),
        englishText = ("At Exalted, return to {npc:1} {point:1}. If you raised the %s, complete {quest:%d:%s}. After the ceremony, claim the {item:%d:%s}.\n\nIf you raised a different color, buy these reins from {npc:5} {point:5}. Each color costs {gold:%d} before discounts or {gold:2400} with the Exalted discount."):format(englishEgg, finale.id, finale.englishName, finale.item, englishReinsName, vendor.gold),
    }
    atlas.mountGuides[mountID] = { spell = reward.spell, points = points,
        sections = { island, selectEgg, training, flight, claim } }
end

register(448, 78960, "Зеленое яйцо облачного змея", "Green Serpent Egg", 30140,
    "Поводья нефритового облачного змея", "Reins of the Jade Cloud Serpent")
register(464, 78962, "Голубое яйцо облачного змея", "Blue Serpent Egg", 30139,
    "Поводья лазурного облачного змея", "Reins of the Azure Cloud Serpent")
register(465, 78961, "Желтое яйцо облачного змея", "Yellow Serpent Egg", 30141,
    "Поводья золотистого облачного змея", "Reins of the Golden Cloud Serpent")
