local _, atlas = ...

local function shortGuide(spell, section, points)
    section.title, section.englishTitle = "С чего начать", "Getting started"
    section.liveProgress = true
    return { spell = spell, points = points, sections = { section } }
end

local function pathfinderStart(spell, text, englishText, alliance, horde)
    local function route(first, last, completion)
        return shortGuide(spell, { completionStep = completion,
            text = text:format(first, last), englishText = englishText:format(first, last) })
    end
    local function quest(id) return "{quest:" .. id .. "}" end
    local function both(index)
        return "{side:Alliance} " .. quest(alliance[index]) .. " / {side:Horde} " .. quest(horde[index])
    end
    local guide = route(both(1), both(2), { alliance[2], horde[2] })
    guide.byFaction = {
        Alliance = route(quest(alliance[1]), quest(alliance[2]), alliance[2]),
        Horde = route(quest(horde[1]), quest(horde[2]), horde[2]),
    }
    return guide
end

-- https://www.wowhead.com/guide/midnight/naigtal-val-zones-heroic-world-tier
-- https://worldofwarcraft.blizzard.com/en-us/news/24244888
local function showdown(spell, achievement, text, englishText)
    return shortGuide(spell, { completionAchievement = achievement,
        text = "Начни с {quest:96048} в {zone:2393:Луносвете} {point:1}. Цепочка откроет портал в {zone:2405:Буре Бездны} {point:2}. " .. text,
        englishText = "Start with {quest:96048} in {zone:2393} {point:1}. Follow the quests to open the portal in {zone:2405} {point:2}. " .. englishText,
    }, {
        { map = 2393, x = .476, y = .510, questID = 96048 },
        { map = 2405, x = .514, y = .713, boss = "Портал", englishBoss = "Portal" },
    })
end

-- https://www.wowhead.com/guide/tanaan-jungle
atlas.mountGuides[772] = pathfinderStart(191633,
    "В гарнизоне 3-го уровня возьми %s. Построй верфь и пройди вступление в {zone:534} до задания %s включительно. Оно открывает ежедневные задания на командном столе.",
    "Pick up %s in your level 3 garrison. Build the Shipyard and follow the {zone:534} introduction through %s to unlock the command table dailies.",
    { 38253, 38446 }, { 38567, 38001 })
-- https://warcraft.wiki.gg/wiki/Mechagon_storyline
atlas.mountGuides[1224] = pathfinderStart(290328,
    "Начни путь в {zone:1355} с %s. Открой там локальные задания, затем возьми %s для поездки на {zone:1462:Мехагон}.",
    "Start {zone:1355} with %s. Unlock world quests there, then pick up %s to travel to {zone:1462}.",
    { 56031, 54088 }, { 56030, 55646 })
-- https://www.wowhead.com/achievement=62385/staring-into-the-void
atlas.mountGuides[2829] = shortGuide(1266703, { completionAchievement = 62385,
    text = "В {zone:2405:Буре Бездны} открой исследовательскую консоль {point:1} по заданию {quest:93970}. Изучи последнее улучшение внизу дерева.",
    englishText = "Unlock the Research Console in {zone:2405} {point:1} with {quest:93970}. Research the final upgrade at the bottom of the tree." },
    { { map = 2405, x = .526, y = .728, boss = "Исследовательская консоль", englishBoss = "Research Console" } })
atlas.mountGuides[2988] = showdown(1294648, 62873, "Если сейчас активен {zone:2600}, {zone:2599} откроется после еженедельного сброса.",
    "Enter while {zone:2599} is active. It alternates weekly with {zone:2600}.")
atlas.mountGuides[2990] = showdown(1294663, 62874, "Если сейчас активен {zone:2599}, {zone:2600} откроется после еженедельного сброса.",
    "Enter while {zone:2600} is active. It alternates weekly with {zone:2599}.")
-- https://www.icy-veins.com/wow/aztarec-delve-guide
-- https://warcraft.wiki.gg/wiki/Venomfall_Deeps and https://www.wowhead.com/achievement=62895
atlas.mountGuides[3029] = shortGuide(1297404, { completionAchievement = 63333,
    text = "Для доступа к уровню ?? получи {achievement:62895} — заверши вылазку хотя бы с одной жизнью в запасе. На этом уровне победи босса в одиночку. Вход в логово на {zone:2512:Спиральном острове} {point:1}.",
    englishText = "Unlock Tier ?? by earning {achievement:62895} with at least one revive left. Defeat the boss solo on that tier. The lair entrance is on {zone:2512} {point:1}." },
    { { map = 2512, x = .512, y = .310, boss = "Вход в логово", englishBoss = "Lair entrance" } })
atlas.mountGuides[3033] = showdown(1297427, 63264, "У портала выбери героический режим. Нужны обе зоны — {zone:2599} и {zone:2600}. Они чередуются каждую неделю.",
    "Select Heroic at the portal. You need both {zone:2599} and {zone:2600}. They alternate weekly.")
-- https://worldofwarcraft.blizzard.com/en-us/news/24307306
-- https://www.wowhead.com/guide/midnight/delves/labyrinth-of-kindojan-megadelve-nemesis-rewards
atlas.mountGuides[3144] = shortGuide(1314715, { completionAchievement = 63715,
    text = "Возьми {quest:98831} на {zone:2512:Спиральном острове}. В ходе {quest:98832} зачисти зал обрядов и поговори с проводником. Во 2-м сезоне Midnight за один заход на 11-м уровне пройди все 9 залов и победи босса в одиночку.",
    englishText = "Pick up {quest:98831} on {zone:2512}. During {quest:98832}, clear the Chamber of Rites and speak to the spirit guide. In Midnight Season 2, clear all 9 chambers in one Tier 11 run and defeat the boss solo." })
