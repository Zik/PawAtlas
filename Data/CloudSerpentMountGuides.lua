local _, atlas = ...

-- https://warcraft.wiki.gg/wiki/Choosing_the_One
-- https://warcraft.wiki.gg/wiki/Order_of_the_Cloud_Serpent
-- https://www.wowhead.com/guide/reputation/order-of-the-cloud-serpent-guide
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Azure_Cloud_Serpent
local function point(npc, name, englishName, x, y)
    return { map = 371, x = x, y = y, npc = npc, npcName = name, englishNpcName = englishName }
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
    text = "В {zone:371:Нефритовом лесу} найди {npc:1} {point:1} и возьми {quest:30134}. На острове к северо-востоку тебя ждёт {npc:2} {point:2}. Выполни три задания: убей восемь сауроков, верни шесть детёнышей в гнёзда и собери шесть яиц.",
    englishText = "In the Arboretum in {zone:371}, pick up {quest:30134} from {npc:1} {point:1}. Fly northeast to {npc:2} on Windward Isle {point:2}. Complete the three quests there by killing eight saurok, returning six hatchlings to their nests, and collecting six serpent eggs.",
    completionFlag = { id = 30138, point = 2 },
}
local training = {
    title = "Выращивай змея до почтения", englishTitle = "Raise your serpent to Revered", completionStanding = { factionID = 1271, rank = 7 },
    text = "Выполняй ежедневные задания {faction:1271}. Для дополнительной репутации ищи {object:214945} на скалистых вершинах вокруг острова {point:2}. Отнеси {item:89155} к {npc:1} {point:1}, чтобы получить 500 репутации без бонусов. На почтении у {npc:5} {point:5} можно купить {item:93229}, чтобы удвоить дальнейший прирост репутации.",
    englishText = "Complete daily quests for the {faction:1271}. For extra reputation, look for the {object:214945} on the rocky spires around Windward Isle {point:2}. Each {item:89155} turned in to {npc:1} {point:1} awards 500 base reputation. At Revered, buy the {item:93229} from {npc:5} {point:5} to double future reputation gains.",
}
local flight = {
    title = "Пройди обучение полёту", englishTitle = "Complete flight training",
    text = "На почтении возьми у {npc:1} {point:1} задание {quest:30143}. Тебя ждёт {npc:4} {point:4}. Пролети через шесть облачных колец, пройди маршрут за инструктором и затем коснись десяти гоночных флагов в задании {quest:30187}. Продолжай сдавать яйца или выполнять ежедневные задания до превознесения.",
    englishText = "At Revered, take {quest:30143} from {npc:1} {point:1} and meet {npc:4} {point:4}. Fly through six cloud rings, follow the instructor on the course, then touch ten race flags for {quest:30187}. Keep turning in eggs or doing daily quests until Exalted.",
    completionFlag = { id = 30187, point = 4 },
}

local function register(mountID, eggID, journeyID)
    local reward = atlas.questMountRewards[mountID]
    local finale = reward.quests[1]
    local egg = ("{item:%d}"):format(eggID)
    local selectEgg = {
        title = "Выбери цвет и вылупи змея", englishTitle = "Choose a color and hatch your egg",
        text = ("В задании {quest:30138} у {npc:2} {point:2} выбери %s, чтобы получить этого змея бесплатно. По заданию {quest:%d} отнеси яйцо к {npc:3} {point:3} и дождись вылупления в задании {quest:30142}. Если уже выбрал другой цвет, этого змея можно купить на превознесении."):format(egg, journeyID),
        englishText = ("For {quest:30138} at {npc:2} {point:2}, choose the %s to earn this color for free. Take it back to {npc:3} {point:3} on {quest:%d} and watch it hatch during {quest:30142}. If you picked another color, you can buy this one at Exalted."):format(egg, journeyID),
        autoKey = "hatched:" .. journeyID, completionAll = { journeyID, 30142 },
    }
    local claim = {
        title = "Получи поводья", englishTitle = "Claim the reins",
        completionMount = mountID,
        text = ("На превознесении вернись к {npc:1} {point:1}. Если ты вырастил змея из яйца %s, выполни {quest:%d}. После церемонии получи {item:%d}.\n\nЕсли вырастил змея другого цвета, {npc:5} {point:5} продаёт эти поводья. Базовая цена — {gold:%d}, со скидкой за превознесение — {gold:2400} за цвет."):format(egg, finale.id, finale.item, vendor.gold),
        englishText = ("At Exalted, return to {npc:1} {point:1}. If you raised the %s, complete {quest:%d}. After the ceremony, claim the {item:%d}.\n\nIf you raised a different color, buy these reins from {npc:5} {point:5}. Each color costs {gold:%d} before discounts or {gold:2400} with the Exalted discount."):format(egg, finale.id, finale.item, vendor.gold),
    }
    atlas.mountGuides[mountID] = { spell = reward.spell, points = points,
        sections = { island, selectEgg, training, flight, claim } }
end

register(448, 78960, 30140)
register(464, 78962, 30139)
register(465, 78961, 30141)
