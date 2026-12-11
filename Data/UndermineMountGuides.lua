local _, atlas = ...

-- https://worldofwarcraft.blizzard.com/en-us/news/24174172
-- https://wago.tools/db2/ParagonReputation
-- https://www.wowhead.com/guide/the-war-within/patch-11-1-cartels-of-undermine-renown-guide
local function step(title, englishTitle, text, englishText, questID, completionMount)
    return { title = title, englishTitle = englishTitle, text = text, englishText = englishText,
        completionFlag = questID and { id = questID }, completionMount = completionMount }
end

local function point(x, y, npc, name, englishName)
    return { map = 2346, x = x, y = y, npc = npc, npcName = npc and name, englishNpcName = npc and englishName,
        boss = name, englishBoss = englishName, place = "Нижняя Шахта", englishPlace = "Undermine" }
end

local function cartelAgent(id)
    local route = atlas.navigationPoints[id][1]
    return point(route.x, route.y, route.npc, route.boss, route.englishBoss)
end

local function vendor(id)
    local route = atlas.journalVendorRoutes[id]
    local location = atlas.journalVendorWaypoints[route[2]][5][1]
    return point(location[3], location[4], location[1], location[5], location[6])
end

local function register(id, spell, points, ...)
    atlas.mountGuides[id] = { spell = spell, points = points, sections = { ... } }
end

local arrival = step("С чего начать", "Getting started",
    "Если ты впервые едешь в {zone:2346:Нижнюю Шахту}, начни в Дорногале с {quest:83137:Взрыв возможностей}. Следуй по кампании через Гулкие глубины до города и выполни {quest:83096:Добро пожаловать в Нижнюю Шахту}.",
    "On your first visit to {zone:2346:Undermine}, start {quest:83137:When Opportunity Explodes} in Dornogal. Follow the campaign through the Ringing Deeps into the city and complete {quest:83096:Welcome to Undermine}.", 83096)
local kaydee = point(.428, .520, 231049, "Кейди Рэкетгруппс", "Kaydee Racketring")

local function contract(faction, name, englishName)
    return step("Выбери картель", "Choose your cartel",
        ("В гостинице «Неконтинентальная» тебя ждёт {npc:1}. Заключи договор с фракцией {faction:%d:%s}. Договор действует до недельного сброса для всего отряда."):format(faction, name),
        ("Speak to {npc:1} in the Incontinental Hotel and sign with the {faction:%d:%s}. Your choice lasts until the weekly reset and applies to your Warband."):format(faction, englishName))
end

local function reputation(factionID)
    local result = step("Заработай репутацию", "Earn cartel reputation",
        "Выполняй локальные задания в городе с наградой в виде репутации выбранного картеля. Возьми еженедельные задания: {quest:85869:Куча доставок!} за поездки и {quest:85879:Переработка и перепродажа} за работу на кучах ХЛАМа. Если ещё не достиг превознесения, выбери тот же картель после сброса.",
        "Complete city world quests that award reputation with your chosen cartel. Pick up the weeklies {quest:85869:Many Jobs, Handle It!} for deliveries and {quest:85879:Reduce, Reuse, Resell} for S.C.R.A.P. jobs. Sign with the same cartel after the reset to keep working towards Exalted.")
    result.completionStanding = { factionID = factionID, rank = 8 }
    return result
end

local paragonQuests = {
    [85806] = { "Превознесение у картеля Трюмных Вод", "Exalted with the Bilgewater Cartel" },
    [85807] = { "Превознесение у картеля Черноводья", "Exalted with the Blackwater Cartel" },
    [85808] = { 'Превознесение у "Мрачных Решал".', "Exalted with Darkfuse Solutions" },
    [85809] = { "Превознесение у картеля Хитрой Шестеренки", "Exalted with the Steamwheedle Cartel" },
    [85810] = { "Превознесение у Торговой компании", "Exalted with Venture Co." },
}

local function trove(id, quest, location, englishLocation, name, englishName)
    local box = atlas.lootItems[id]
    return step("Забери и открой клад", "Claim and open the trove",
        ("После превознесения заработай ещё 10 000 репутации этого картеля. Когда появится {quest:%d:%s}, забери награду. %s {npc:2}. Открой {item:%d:%s} в сумке. Внутри может оказаться {mount:%d:%s}. Следующий клад дают ещё за 10 000 репутации."):format(quest, paragonQuests[quest][1], location, box.item, box.name, id, name),
        ("Earn another 10,000 reputation with this cartel after Exalted. When {quest:%d:%s} appears, claim your reward. %s {npc:2}. Open the {item:%d:%s} in your bags for a chance at {mount:%d:%s}. Each additional 10,000 reputation earns another trove."):format(quest, paragonQuests[quest][2], englishLocation, box.item, box.englishName, id, englishName))
end

local function cartelMount(id, spell, faction, name, englishName, quest, location, englishLocation, mountName, englishMountName)
    register(id, spell, { kaydee, cartelAgent(id) }, arrival, contract(faction, name, englishName), reputation(faction),
        trove(id, quest, location, englishLocation, mountName, englishMountName))
end

cartelMount(2274, 466001, 2675, "Картель Черноводья", "Blackwater Cartel", 85807,
    "В порту тебя ждёт", "At the harbormaster’s office, speak to", "Черепогрыз Черноводья", "Blackwater Bonecrusher")
cartelMount(2281, 466014, 2677, "Картель Хитрой Шестеренки", "Steamwheedle Cartel", 85809,
    "Спустись в лабораторию. Внизу тебя ждёт", "Go downstairs in the laboratories and speak to", "Шустрец Хитрой Шестеренки", "Steamwheedle Supplier")
cartelMount(2289, 466022, 2671, "Торговая компания", "Venture Company", 85810,
    "Поднимись по лестнице в здании Торговой компании. Наверху тебя ждёт", "Climb the stairs in the Venture Plaza building to find", "Координатор Торговой компании", "Venture Co-ordinator")
cartelMount(2295, 466024, 2673, "Картель Трюмных Вод", "Bilgewater Cartel", 85806,
    "В мастерской тебя ждёт", "Inside Bilgewater Flats' workshop, speak to", "Торпедник Трюмных Вод", "Bilgewater Bombardier")

local letter = point(.433, .517, nil, "Письмо в гостинице", "Letter in the hotel")
local hatch = point(.297, .411, nil, "Вход в канализацию", "Sewer entrance")
local sitch = cartelAgent(2334)
local darkfuse = step("Открой пятый картель", "Unlock Darkfuse Solutions",
    "Заверши кампанию Нижней Шахты и задание {quest:86204:Освобождение Нижней Шахты: казино в проигрыше}. Галливикса можно победить в сюжетном режиме. В холле гостиницы прочти письмо {point:1} и возьми {quest:86961:Диверсифицированные инвестиции}. Спустись через решётку {point:3}. Внизу тебя ждёт {npc:2}.",
    "Finish the Undermine campaign, including {quest:86204:Liberation of Undermine: The House Loses}. Story Mode counts for Gallywix. Read the letter in the hotel lobby {point:1} to start {quest:86961:Diversified Investments}. Enter the sewer grate {point:3} and speak to {npc:2} below.", 86961)
local research = step("Обменяй исследования", "Trade in Market Research",
    "Работай на активных кучах ХЛАМа и побеждай редких противников в Нижней Шахте. Накопи 100 × {currency:3226:Маркетинговые исследования}. Вернись под землю: {npc:2} обменивает их на {item:235558:Ящик мелочей \"Мрачных Решал\"}. Открой ящик, чтобы получить 500 базовой репутации. Повторяй обмен до нужного ранга.",
    "Work active S.C.R.A.P. heaps and kill rares around Undermine for 100 × {currency:3226:Market Research}. Go back underground and buy a {item:235558:Box of Darkfuse Miscellany} from {npc:2}. Open the box for 500 base reputation. Repeat until you reach the rank you need.")
register(2334, 473188, { letter, sitch, hatch }, arrival, darkfuse, research,
    trove(2334, 85808, "Под землёй тебя ждёт", "Return through the grate to", "Бронзовый гоблинский волнокрошшер", "Bronze Goblin Waveshredder"))

-- https://www.wowhead.com/quest=84214
-- https://www.wowhead.com/item=234741
local jobBoard = point(.427, .529, nil, "Объявления у входа в гостиницу", "Gig sheets outside the hotel")
local skedgit = vendor(2283)
local heist = step("Открой торговлю у Счетли", "Unlock Skedgit’s shop",
    "Справа от входа в гостиницу прочти объявление {point:1} и возьми {quest:84214:Работа}. В Хламовнике тебя ждёт {npc:2}. Если доступно {quest:84215:Три друга Счетли}, можно начать сразу с него. Затем выполни {quest:84216:Игра началась}, {quest:84217:Воздушный рейд} и {quest:84218:Побег}.",
    "Read the gig sheets to the right of the hotel entrance {point:1} for {quest:84214:The Job}. Meet {npc:2} in The Heaps. If she already offers {quest:84215:The Crew}, start there. Finish {quest:84216:The Play}, {quest:84217:The Highst} and {quest:84218:The Getaway}.", 84218)
local mechanica = step("Собери детали", "Collect Miscellaneous Mechanica",
    "Нужно 25 × {item:234741:Разная механика} на одного маунта. Детали попадаются у редких противников в Нижней Шахте и в кладах картелей за репутацию сверх превознесения. С 13-го уровня известности у Картелей Нижней Шахты проверяй также переполненные мусорные баки.",
    "Collect 25 × {item:234741:Miscellaneous Mechanica} per mount. Kill Undermine rares and open the individual cartels’ Paragon troves for a chance at parts. At Renown 13 with the Cartels of Undermine, you can also search Overflowing Dumpsters.")

local function heistMount(id, spell)
    local reward = atlas.mountRewardItems[id][1]
    register(id, spell, { jobBoard, skedgit }, arrival, heist, mechanica, step("Купи маунта", "Buy the mount",
        ("В Хламовнике {npc:2} обменяет детали на {item:%d:%s}. Альтернативный путь: найди этого маунта на аукционе по названию."):format(reward.item, reward.name),
        ("Trade your parts to {npc:2} in The Heaps for {item:%d:%s}. Alternatively, look up the mount by name on the Auction House."):format(reward.item, reward.englishName)))
end
heistMount(2283, 466017)
heistMount(2290, 466023)
heistMount(2292, 466025)

local labEntrance = point(.291, .695, nil, "Вход в лабораторию", "Laboratory entrance")
register(2294, 466028, { kaydee, vendor(2294), labEntrance }, arrival,
    contract(2677, "Картель Хитрой Шестеренки", "Steamwheedle Cartel"), reputation(2677),
    step("Купи ветролет", "Buy the flying machine",
        "Достигни превознесения у Хитрой Шестеренки и собери 11375 × {currency:2815:Кристаллы-резонаторы}. Ищи в Каз Алгаре локальные задания с этой наградой. Спустись в лабораторию через вход {point:3}. Внизу {npc:2} продаёт {item:229956:Злой зеленый ветролет}.",
        "Reach Exalted with Steamwheedle and save 11375 × {currency:2815:Resonance Crystals}. Look for Khaz Algar world quests offering crystals. Enter the laboratories at {point:3} and go downstairs to {npc:2}. Buy the {item:229956:Mean Green Flying Machine}.", nil, 2294))

-- https://www.wowhead.com/quest=86934
-- https://www.wowhead.com/item=233557
-- https://www.wowhead.com/npc=234621
local renzi = point(.428, .502, 237649, "Рензи Болторез", "Renzi Boltcutter")
local angelo = point(.258, .381, 234776, "Анжело Ржавобак", "Angelo Rustbin")
local scrap = step("Открой раскопки ХЛАМа", "Unlock S.C.R.A.P. jobs",
    "На 2-м уровне известности у Картелей Нижней Шахты зайди в гостиницу. {npc:1} предлагает {quest:86934:Выгодный мусор}. Отправляйся в санитарную службу, пройди {quest:86935:Лучшее учение – это практика} и найди значок мусорного бака на карте города. Он указывает действующую кучу.",
    "At Renown 2 with the Cartels of Undermine, visit {npc:1} in the hotel for {quest:86934:Trash to Profit}. Head to Undermine Sanitation and follow {quest:86935:On-the-Job Training}. Look for the trash-can icon on the city map to find an active heap.", 86935)
local dig = step("Поработай на куче", "Work a scrap heap",
    "У действующей кучи тебя ждёт {npcID:231221:Карло Мехоскряб}. Поговори с ним, чтобы запустить раскопки, или присоединись к уже идущим. Копай в куче и разбирай появившиеся мешки. Устраняй помехи вместе с другими игроками, пока идёт таймер.",
    "Find {npcID:231221:Carlo Greasegrind} at the active heap. Talk to him to start the job or join one in progress. Dig in the heap, search the bags that appear and deal with hazards together before the timer expires.")
register(2288, 466020, { renzi, angelo }, arrival, scrap, dig,
    step("Обменяй банки и открой кучу", "Trade cans for a Sifted Pile",
        "Собирай банки во время раскопок. На нижнем этаже санитарной службы {npc:2} продаёт {item:233557:Куча просеянного хлама}. Цена за одну кучу — 333 × {currency:3218:Пустая банка из-под \"Каджа-Колы\"} или 1 × {currency:3220:Винтажная банка из-под \"Каджа-Колы\"}. Винтажные банки попадаются с 14-го уровня известности. Открой покупку: внутри может быть {mount:2288:Персональный гоблинский сборщик ХЛАМа}.",
        "Collect cans while digging. Downstairs at Undermine Sanitation, {npc:2} sells a {item:233557:Sifted Pile of Scrap} for 333 × {currency:3218:Empty Kaja'Cola Can} or 1 × {currency:3220:Vintage Kaja'Cola Can}. Vintage cans can turn up at Renown 14. Open the pile in your bags for a chance at the {mount:2288:Personalized Goblin S.C.R.A.P.per}."))
register(2291, 466026, { renzi }, arrival, scrap, dig,
    step("Вымани противника из кучи", "Unearth Gallagio Garbage",
        "Вместе с другими игроками набери 500 очков раскопок до конца двухминутного таймера. У кучи может появиться {npcID:234621:Мусор из Галаджио}. Атакуй его и проверь добычу: может выпасть {item:229953:Восстановленный ветролет гоблина-триллиардера}. Если не повезло, участвуй в следующих раскопках.",
        "Work together to reach 500 points before the two-minute timer runs out. {npcID:234621:Gallagio Garbage} can emerge at the heap. Tag it, defeat it and loot it for a chance at the {item:229953:Salvaged Goblin Gazillionaire's Flying Machine}. If you miss out, work another heap."))

-- https://www.wowhead.com/item=229955
-- https://github.com/ThingEngineering/wowthing-data/blob/befe8b4a548a8ba94b9100609b1c155154b1d2db/db/10-the-war-within/undermine/rares/darkfuse_precipitant.yml
local station = point(.406, .918, 231329, "Очистительная станция X-1119", "De-Pollution Station X1119")
register(2293, 466027, { letter, sitch, hatch, station, cartelAgent(2293) }, arrival,
    step("Присоединись к вызову", "Join another player’s summon",
        "Самый короткий путь — прийти на юг Нижней Шахты к станции {point:4}, когда другой игрок запускает событие. Можно участвовать без своей канистры и репутации. Помоги завершить событие и переходи к последнему шагу. Чтобы вызвать противника самому, сначала открой пятый картель.",
        "For the shortest route, join another player’s event at the pylon in southern Undermine {point:4}. You can take part without a canister or cartel reputation. Help finish the event and go to the last step. To start it yourself, first unlock Darkfuse Solutions."),
    darkfuse, research,
    step("Запусти событие сам", "Start your own event",
        "Для своего вызова нужны дружелюбие у пятого картеля и 6-й уровень известности у Картелей Нижней Шахты. Под землёй {npc:2} продаёт {item:229823:Канистра средства \"Мрачных Решал\"} за 100 × {currency:2815:Кристаллы-резонаторы}. Найди устройство {npc:4}, вставь канистру и выполни цели события.",
        "To start the event yourself, reach Friendly with Darkfuse Solutions and Renown 6 with the Cartels of Undermine. Buy a {item:229823:Canister of Darkfuse Solution} from {npc:2} for 100 × {currency:2815:Resonance Crystals}. Insert the canister at {npc:4} and complete the event objectives."),
    step("Победи редкого противника", "Defeat the rare",
        "В конце события появится {npc:5}. Прими участие в бою и проверь добычу. У этого персонажа есть один шанс в неделю получить {item:229955:Шпионолет Мрачных Минеров}.",
        "At the end of the event, defeat {npc:5} and loot it for a chance at the {item:229955:Darkfuse Spy-Eye}. Each character can loot the rare once per week."))

-- https://www.wowhead.com/guide/the-war-within/patch-11-1-d-r-i-v-e-guide
local gas = point(.426, .512, 225531, "Газ Сажеточкинс", "Gas Grimeshank")
local nanny = point(.374, .488, 227210, "Тетушка Талулла", "Nanny Talullah")
local smaks = point(.436, .508, 231409, "Смакс Накипьсниммс", "Smaks Topskimmer")
register(2303, 466021, { gas, nanny, smaks }, arrival,
    step("Получи машину", "Unlock the G-99 Breakneck",
        "В гостинице тебя ждёт {npc:1}. Возьми {quest:87581:Довольно ходить пешком}. На третьем этаже гаража тебя ждёт {npc:2}. Пройди обучение {quest:86618:Права не нужны}, чтобы вызывать {spell:460013:Стремглав G-99} в городе.",
        "Talk to {npc:1} in the hotel for {quest:87581:No More Walkin' Here}. Find {npc:2} on the third floor of the garage. Complete {quest:86618:License Not Required} to summon the {spell:460013:G-99 Breakneck} in the city.", 86618),
    step("Открой дополнительные награды", "Unlock bonus rewards",
        "Подними известность у Картелей Нижней Шахты до 8-го уровня. Вернись в гостиницу: {npc:3} поможет открыть дополнительные награды за серии доставок.",
        "Reach Renown 8 with the Cartels of Undermine. Return to {npc:3} at the hotel to unlock bonus rewards for Shipping and Handling streaks."),
    step("Заверши серию доставок", "Finish a delivery streak",
        "Сядь в машину и нажми {spell:455055:Начало работы} на её панели. Езжай по метке каждого заказа и выполняй задание на месте. Закончи серию из 10 заказов подряд. Среди наград за серию может быть {item:229947:Фиолетовый гоблинский крошшер}. Если он не достался, начни следующую серию.",
        "Get in the car and press {spell:455055:Start Job} on its action bar. Follow each job marker and complete the task at the destination. Finish a streak of 10 consecutive jobs for a chance at the {item:229947:Violet Goblin Shredder}. Start another streak if it doesn’t drop."))
