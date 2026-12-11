local _, atlas = ...

-- https://worldofwarcraft.blizzard.com/en-us/news/23507736
-- https://www.wowhead.com/guide/world-events/championing-the-argent-tournament
-- https://www.warcraftmounts.com/expansionfeatures.php
local mariel = { npc = 33817, map = 118, x = .696, y = .228,
    npcName = "Вершительница правосудия Мариэль Чистосердечная", englishNpcName = "Justicar Mariel Trueheart",
    place = "Ледяная Корона", englishPlace = "Icecrown" }
mariel.boss, mariel.englishBoss = mariel.npcName, mariel.englishNpcName
local seal, englishSeal = "{currency:241:Печать чемпиона}", "{currency:241:Champion's Seal}"
local function step(title, englishTitle, text, englishText)
    return { title = title, englishTitle = englishTitle, text = text, englishText = englishText }
end

local function factionLink(side, kind, alliance, horde, name)
    local function link(faction, id) return ("{side:%s} {%s:%d:%s}"):format(faction, kind, id, name) end
    if side == "Alliance" then return link("Alliance", alliance) end
    if side == "Horde" then return link("Horde", horde) end
    return link("Alliance", alliance) .. " / " .. link("Horde", horde)
end

-- Each exercise has an Alliance and a Horde quest. Finishing all three completes the introduction.
local exercises = { Alliance = { 13828, 13835, 13837 }, Horde = { 13829, 13838, 13839 },
    Either = { { 13828, 13829 }, { 13835, 13838 }, { 13837, 13839 } } }
-- A Champion Rises has a separate ID for the first city represented.
local rises = { Alliance = { 13702, 13732, 13733, 13734, 13735 }, Horde = { 13736, 13737, 13738, 13739, 13740 } }
rises.Either = { rises.Alliance, rises.Horde }

local function opening(side)
    local section = step("С чего начать", "Getting started",
        "Лети на северо-восток {zone:118:Ледяной Короны} в Нордсколе. В большом западном шатре тебя ждёт {npc:1}. Возьми "
            .. factionLink(side, "quest", 13667, 13668, "Серебряный Турнир") .. ". Зарегистрируйся в шатре своей фракции. Возьми копьё со стойки (" .. factionLink(side, "object", 194618, 194622, "Подставка для копий") .. "), сядь на турнирного скакуна у стойл и пройди три упражнения на манекенах.",
        "Fly to the tournament grounds in northeastern {zone:118:Icecrown}, Northrend. Find {npc:1} in the large western pavilion and pick up "
            .. factionLink(side, "quest", 13667, 13668, "The Argent Tournament") .. ". Register at your faction pavilion. Take a lance from the " .. factionLink(side, "object", 194618, 194622, "Lance Rack") .. ", mount a tournament steed by the stables and finish the three training exercises on the dummies.")
    section.completionAll = exercises[side or "Either"]
    return section
end
local function training(side)
    local section = step("От претендента до чемпиона", "From Aspirant to Champion",
        "Возьми " .. factionLink(side, "quest", 13672, 13678, "Подготовка к испытанию") .. ". Ежедневные задания в шатре дают печати. Собери 15 × {item:45192:Печать претендента}, сдай их и пройди "
            .. factionLink(side, "quest", 13679, 13680, "Испытание претендента") .. ". Затем представляй свой первый город. По его ежедневным заданиям собери 25 × {item:44987:Печать искателя славы} и победи чемпиона на ристалище. Заверши цепочку у {npc:1}. Теперь можно выбрать следующий город своей фракции и повторить его этап искателя славы.",
        "Take " .. factionLink(side, "quest", 13672, 13678, "Up To The Challenge") .. ". Collect 15 × {item:45192:Aspirant's Seal} from the pavilion dailies, turn them in and complete "
            .. factionLink(side, "quest", 13679, 13680, "The Aspirant's Challenge") .. ". Represent your first city, earn 25 × {item:44987:Valiant's Seal} from its dailies and defeat a champion in the ring. Finish the chain with {npc:1}. You can now represent another city of your faction and repeat its Valiant stage.")
    section.completionStep = rises[side or "Either"]
    return section
end
local earn = step("Как набрать печати чемпиона", "Earning Champion's Seals",
    "После первого чемпионства открой ежедневные задания чемпионов в западном шатре. Принимай задания, в награде которых указана " .. seal .. ". Возвращайся после ежедневного сброса. Эти печати принимают торговцы турнира.",
    "After becoming a champion for the first time, unlock the champion dailies in the western pavilion. Take quests that award " .. englishSeal .. " and return after the daily reset. These seals pay for tournament mounts.")

local function register(id, spell, side, unlock, cost, englishCost, alternatives)
    local route = atlas.journalVendorRoutes[id]
    if not route or route[1] ~= spell then return end
    local merchant = atlas.journalVendorWaypoints[route[2]]
    local points = { mariel }
    for _, location in ipairs(merchant[5]) do
        local npc, map, x, y, name, englishName = unpack(location)
        points[#points + 1] = { npc = npc, map = map, x = x, y = y, npcName = name,
            englishNpcName = englishName, boss = name, englishBoss = englishName,
            place = merchant[3], englishPlace = merchant[4] }
    end
    local seller = "{npc:2}"
    if alternatives then
        local names = {}
        for i = 2, #points do names[#names + 1] = "{npc:" .. i .. "}" end
        seller = table.concat(names, "\n")
    end
    local purchase = step("Где купить", "Where to buy",
        (alternatives and "Выбери открытого интенданта своего города. Цена у всех одна — " .. cost .. ".\n\n" .. seller
            or "Продавец на ристалище — " .. seller .. ". Цена — " .. cost .. "."),
        (alternatives and "Visit an unlocked city quartermaster. Each charges " .. englishCost .. ".\n\n" .. seller
            or "Visit " .. seller .. " at the tournament grounds. The price is " .. englishCost .. "."))
    -- A faction-restricted mount can be granted by its opposite-faction counterpart.
    if not side then purchase.completionMount = id end
    atlas.mountGuides[id] = { spell = spell, points = points, sections = { opening(side), training(side), unlock, earn, purchase } }
end

-- Each city sells two different mounts once its tournament representative is unlocked.
local cities = {
    { "Alliance", "Штормград", "Stormwind", 294, 63232, 321, 65640, 2781 },
    { "Alliance", "Стальгорн", "Ironforge", 296, 63636, 324, 65643, 2780 },
    { "Alliance", "Дарнас", "Darnassus", 297, 63637, 319, 65638, 2777 },
    { "Alliance", "Гномреган", "Gnomeregan", 298, 63638, 323, 65642, 2779 },
    { "Alliance", "Экзодар", "the Exodar", 299, 63639, 318, 65637, 2778 },
    { "Horde", "Оргриммар", "Orgrimmar", 300, 63640, 327, 65646, 2783 },
    { "Horde", "Сен'джин", "Sen'jin", 295, 63635, 325, 65644, 2784 },
    { "Horde", "Громовой Утес", "Thunder Bluff", 301, 63641, 322, 65641, 2786 },
    { "Horde", "Луносвет", "Silvermoon City", 302, 63642, 320, 65639, 2785 },
    { "Horde", "Подгород", "the Undercity", 303, 63643, 326, 65645, 2787 },
}
for _, city in ipairs(cities) do
    local side, name, englishName, first, firstSpell, second, secondSpell, champion = unpack(city)
    local unlock = step("Открой интенданта города", "Unlock the city quartermaster",
        "Для этого маунта нужен город " .. name .. ". Если представляешь другой город, сначала заверши его испытание. Затем выступи за нужный город и стань его чемпионом, чтобы покупать у его интенданта.",
        "Represent " .. englishName .. " to unlock this mount's vendor. If you already represent another city, finish its challenge first. Then champion the required city to shop at its quartermaster.")
    unlock.completionAchievement = champion
    register(first, firstSpell, side, unlock, "100 × " .. seal, "100 × " .. englishSeal)
    register(second, secondSpell, side, unlock, "5 × " .. seal .. " и {gold:500} до скидки за репутацию",
        "5 × " .. englishSeal .. " and {gold:500} before reputation discounts")
end

local chooseCity = step("Выбери город", "Choose a city",
    "Стань чемпионом любого города своей фракции. Гиппогриф есть у каждого из десяти городских интендантов. Достаточно открыть одного.",
    "Champion any city of your faction. All ten city quartermasters stock the hippogryph. You only need access to one.")
chooseCity.completionStep = rises.Either
register(305, 63844, nil, chooseCity, "150 × " .. seal, "150 × " .. englishSeal, true)

local function pavilion(side, faction, name, englishName, ground, groundSpell, flying, flyingSpell)
    local token = "{faction:" .. faction .. ":"
    local unlock = step("Достигни превознесения", "Reach Exalted",
        "Стань чемпионом города своей фракции и выполняй ежедневные задания турнира на репутацию с фракцией " .. token .. name .. "}. Для покупки нужно превознесение.",
        "Become a city champion and do tournament dailies that award reputation with " .. token .. englishName .. "}. Reach Exalted to purchase this mount.")
    unlock.completionAchievement = side == "Alliance" and 3676 or 3677
    register(ground, groundSpell, side, unlock, "100 × " .. seal, "100 × " .. englishSeal)
    register(flying, flyingSpell, side, unlock, "150 × " .. seal, "150 × " .. englishSeal)
end
pavilion("Alliance", 1094, "Серебряный Союз", "The Silver Covenant", 331, 66090, 329, 66087)
pavilion("Horde", 1124, "Похитители Солнца", "The Sunreavers", 332, 66091, 330, 66088)

local function crusader(paladin)
    local section = step("Получи звание «Крестоносец»", "Earn the Crusader title",
        "Стань чемпионом всех пяти городов своей фракции. Достигни превознесения у каждого и у фракции {faction:1106:Серебряный Авангард}. Проверь достижение своей стороны — |cffffff00|Hachievement:2817|h[Превозносимый чемпион Альянса]|h|r или |cffffff00|Hachievement:2816|h[Превозносимый чемпион Орды]|h|r."
            .. (paladin and " За этим скакуном приходи паладином." or ""),
        "Champion all five cities of your faction and reach Exalted with each city and {faction:1106:Argent Crusade}. Check your faction's achievement — |cffffff00|Hachievement:2817|h[Exalted Argent Champion of the Alliance]|h|r or |cffffff00|Hachievement:2816|h[Exalted Argent Champion of the Horde]|h|r."
            .. (paladin and " Purchase this charger on a paladin." or ""))
    section.completionAchievement = { 2817, 2816 }
    return section
end
register(338, 66906, nil, crusader(true), "100 × " .. seal, "100 × " .. englishSeal)
register(341, 67466, nil, crusader(false), "100 × " .. seal, "100 × " .. englishSeal)
