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

local function factionQuest(side, alliance, horde, name)
    local function link(faction, id) return ("{side:%s} {quest:%d:%s}"):format(faction, id, name) end
    if side == "Alliance" then return link("Alliance", alliance) end
    if side == "Horde" then return link("Horde", horde) end
    return link("Alliance", alliance) .. " / " .. link("Horde", horde)
end

local function opening(side)
    return step("С чего начать", "Getting started",
        "Лети на северо-восток {zone:118:Ледяной Короны} в Нордсколе. В большом западном шатре тебя ждёт {npc:1}. Возьми "
            .. factionQuest(side, 13667, 13668, "Серебряный Турнир") .. ". Зарегистрируйся в шатре своей фракции. Возьми копьё со стойки, сядь на турнирного скакуна у стойл и пройди три упражнения на манекенах.",
        "Fly to the tournament grounds in northeastern {zone:118:Icecrown}, Northrend. Find {npc:1} in the large western pavilion and pick up "
            .. factionQuest(side, 13667, 13668, "The Argent Tournament") .. ". Register at your faction pavilion. Take a lance from a rack, mount a tournament steed by the stables and finish the three training exercises on the dummies.")
end
local function training(side)
    return step("От претендента до чемпиона", "From Aspirant to Champion",
        "Возьми " .. factionQuest(side, 13672, 13678, "Подготовка к испытанию") .. ". Ежедневные задания в шатре дают печати. Собери 15 × {item:45192:Печать претендента}, сдай их и пройди "
            .. factionQuest(side, 13679, 13680, "Испытание претендента") .. ". Затем представляй свой первый город. По его ежедневным заданиям собери 25 × {item:44987:Печать искателя славы} и победи чемпиона на ристалище. Заверши цепочку у {npc:1}. Теперь можно выбрать следующий город своей фракции и повторить его этап искателя славы.",
        "Take " .. factionQuest(side, 13672, 13678, "Up To The Challenge") .. ". Collect 15 × {item:45192:Aspirant's Seal} from the pavilion dailies, turn them in and complete "
            .. factionQuest(side, 13679, 13680, "The Aspirant's Challenge") .. ". Represent your first city, earn 25 × {item:44987:Valiant's Seal} from its dailies and defeat a champion in the ring. Finish the chain with {npc:1}. You can now represent another city of your faction and repeat its Valiant stage.")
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
    atlas.mountGuides[id] = { spell = spell, points = points, sections = { opening(side), training(side), unlock, earn, purchase } }
end

-- Each city sells two different mounts once its tournament representative is unlocked.
local cities = {
    { "Alliance", "Штормград", "Stormwind", 294, 63232, 321, 65640 },
    { "Alliance", "Стальгорн", "Ironforge", 296, 63636, 324, 65643 },
    { "Alliance", "Дарнас", "Darnassus", 297, 63637, 319, 65638 },
    { "Alliance", "Гномреган", "Gnomeregan", 298, 63638, 323, 65642 },
    { "Alliance", "Экзодар", "the Exodar", 299, 63639, 318, 65637 },
    { "Horde", "Оргриммар", "Orgrimmar", 300, 63640, 327, 65646 },
    { "Horde", "Сен'джин", "Sen'jin", 295, 63635, 325, 65644 },
    { "Horde", "Громовой Утес", "Thunder Bluff", 301, 63641, 322, 65641 },
    { "Horde", "Луносвет", "Silvermoon City", 302, 63642, 320, 65639 },
    { "Horde", "Подгород", "the Undercity", 303, 63643, 326, 65645 },
}
for _, city in ipairs(cities) do
    local side, name, englishName, first, firstSpell, second, secondSpell = unpack(city)
    local unlock = step("Открой интенданта города", "Unlock the city quartermaster",
        "Для этого маунта нужен город " .. name .. ". Если представляешь другой город, сначала заверши его испытание. Затем выступи за нужный город и стань его чемпионом, чтобы покупать у его интенданта.",
        "Represent " .. englishName .. " to unlock this mount's vendor. If you already represent another city, finish its challenge first. Then champion the required city to shop at its quartermaster.")
    register(first, firstSpell, side, unlock, "100 × " .. seal, "100 × " .. englishSeal)
    register(second, secondSpell, side, unlock, "5 × " .. seal .. " и {gold:500} до скидки за репутацию",
        "5 × " .. englishSeal .. " and {gold:500} before reputation discounts")
end

register(305, 63844, nil, step("Выбери город", "Choose a city",
    "Стань чемпионом любого города своей фракции. Гиппогриф есть у каждого из десяти городских интендантов. Достаточно открыть одного.",
    "Champion any city of your faction. All ten city quartermasters stock the hippogryph. You only need access to one."),
    "150 × " .. seal, "150 × " .. englishSeal, true)

local function pavilion(side, faction, name, englishName, ground, groundSpell, flying, flyingSpell)
    local token = "{faction:" .. faction .. ":"
    local unlock = step("Достигни превознесения", "Reach Exalted",
        "Стань чемпионом города своей фракции и выполняй ежедневные задания турнира на репутацию с фракцией " .. token .. name .. "}. Для покупки нужно превознесение.",
        "Become a city champion and do tournament dailies that award reputation with " .. token .. englishName .. "}. Reach Exalted to purchase this mount.")
    register(ground, groundSpell, side, unlock, "100 × " .. seal, "100 × " .. englishSeal)
    register(flying, flyingSpell, side, unlock, "150 × " .. seal, "150 × " .. englishSeal)
end
pavilion("Alliance", 1094, "Серебряный Союз", "The Silver Covenant", 331, 66090, 329, 66087)
pavilion("Horde", 1124, "Похитители Солнца", "The Sunreavers", 332, 66091, 330, 66088)

local function crusader(paladin)
    return step("Получи звание «Крестоносец»", "Earn the Crusader title",
        "Стань чемпионом всех пяти городов своей фракции. Достигни превознесения у каждого и у фракции {faction:1106:Серебряный Авангард}. Проверь достижение своей стороны — |cffffff00|Hachievement:2817|h[Превозносимый чемпион Альянса]|h|r или |cffffff00|Hachievement:2816|h[Превозносимый чемпион Орды]|h|r."
            .. (paladin and " За этим скакуном приходи паладином." or ""),
        "Champion all five cities of your faction and reach Exalted with each city and {faction:1106:Argent Crusade}. Check your faction's achievement — |cffffff00|Hachievement:2817|h[Exalted Argent Champion of the Alliance]|h|r or |cffffff00|Hachievement:2816|h[Exalted Argent Champion of the Horde]|h|r."
            .. (paladin and " Purchase this charger on a paladin." or ""))
end
register(338, 66906, nil, crusader(true), "100 × " .. seal, "100 × " .. englishSeal)
register(341, 67466, nil, crusader(false), "100 × " .. seal, "100 × " .. englishSeal)
