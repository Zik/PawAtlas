local _, atlas = ...

local places = {
    [2339] = { "Дорногал", "Dornogal" },
    [2403] = { "Видение Оргриммара", "Vision of Orgrimmar" },
    [2404] = { "Видение Штормграда", "Vision of Stormwind" },
}

local function point(map, x, y, name, englishName, npc)
    return {
        map = map, x = x, y = y, place = places[map][1], englishPlace = places[map][2],
        boss = name, englishBoss = englishName, npc = npc,
        npcName = npc and name, englishNpcName = npc and englishName,
    }
end

local function step(title, englishTitle, text, englishText, completionMount)
    return { title = title, englishTitle = englishTitle, text = text, englishText = englishText, completionMount = completionMount }
end

-- Entry and choice of city:
-- https://news.blizzard.com/en-us/article/24204919/revisit-horrific-visions-for-new-challenges-and-rewards
-- https://news.blizzard.com/en-us/article/24244442/the-warning-content-update-notes
-- https://www.wowhead.com/quest=86706
local camp = point(2339, .347, .688, "Лагерь Соридорми у Артерии", "Soridormi's camp at the Coreway")
local onermu = point(2339, .425, .284, "Ученый Онерму", "Researcher Onermu", 238129)
local masks = {
    [0] = { "Маски Безликих для роевика не требуются.", "The swarmite can appear with no Faceless Masks active." },
    [1] = { "В стартовом зале включи хотя бы одну маску Безликих у её алтаря.", "Activate at least one Faceless Mask at its altar in the starting chamber." },
    [2] = { "В стартовом зале включи хотя бы две маски Безликих у их алтарей.", "Activate at least two Faceless Masks at their altars in the starting chamber." },
}
local function register(id, spell, minimumMasks, points, sections)
    local campIndex, onermuIndex = #points + 1, #points + 2
    points[campIndex], points[onermuIndex] = camp, onermu
    local city = places[points[1].map]
    local queue = id == 2178 and "через портал войди в любой из двух городов" or "через портал войди в «" .. city[1] .. "»"
    local englishQueue = id == 2178 and "use the portal to queue for either city" or "use the portal to queue for the " .. city[2]
    local entrance = step("Как войти в видение", "Enter the vision",
        ("В Дорногале отправляйся в лагерь Соридорми у Артерии {point:%d}. Если портал ещё закрыт, на северо-западе города найди исследователя ({npc:%d}). Возьми у него {quest:86706:В поисках минувших дней} и продолжи цепочку у Соридорми.\n\nВ лагере %s. %s Когда будешь готов, поговори с образом Гневиона в центре зала, чтобы начать."):format(campIndex, onermuIndex, queue, masks[minimumMasks][1]),
        ("Go to Soridormi's camp at the Coreway in Dornogal {point:%d}. If the portal is locked, pick up {quest:86706:Seeking Knowledge of the Past} from {npc:%d} in Foundation Hall and continue the introductory quests with Soridormi.\n\nIn the camp, %s. %s When you are ready, speak to the Image of Wrathion in the center of the chamber to begin."):format(campIndex, onermuIndex, englishQueue, masks[minimumMasks][2]))
    -- The gryphon's food must be packed before entering the instance.
    table.insert(sections, id == 2496 and 2 or 1, entrance)
    atlas.mountGuides[id] = { spell = spell, points = points, sections = sections }
end

-- Each coordinate in navigationPoints[2178] matches a Trash Pile on the revisited city map.
-- https://warcraft-secrets.com/guides/nesting-swarmite
-- https://www.wowhead.com/guide/collections/the-war-within/mounts
local trashPiles = {}
for index, location in ipairs(atlas.navigationPoints[2178]) do
    trashPiles[index] = point(location.map, location.x, location.y, "Мусорная куча", "Trash Pile")
end
register(2178, 447189, 0, trashPiles, {
    step("Осмотри мусорные кучи", "Search the trash piles",
        "Маски Безликих не требуются. Выбери один город и пройди по его маршруту ниже. В каждом из пяти районов есть мусорная куча. Нажми на неё, чтобы вызвать существо. Если появился {npcID:239581:Гнездящийся роевик}, убей его и забери {item:223265:Гнездящийся роевик}. Роевик появляется редко. Если попалось другое существо, переходи к следующей куче. Когда кучи закончатся, можно начать новый заход.",
        "No Faceless Masks are required. Choose either city and follow its route below. Each of its five districts has a trash pile. Click the pile to disturb the creature inside. If a {npcID:239581:Nesting Swarmite} appears, kill it and loot the {item:223265:Nesting Swarmite}. The swarmite is a rare spawn. If you find another creature, move on to the next pile. Once you have searched all five, you can start a new run."),
    step("Маршрут по Оргриммару", "Orgrimmar route",
        "1. Долина Силы {object:523452:Мусор} {point:2} — у торговой лавки слева от крепости Громмаш.\n2. Волок {object:523458:Мусор} {point:4} — внутри магазина походного снаряжения Готри.\n3. Долина Чести {object:523456:Мусор} {point:5} — между банком и доской приказов.\n4. Долина Мудрости {object:523456:Мусор} {point:3} — среди обломков слева от Сгустившегося ужаса.\n5. Долина Духов {object:523456:Мусор} {point:1} — слева от посольства.",
        "1. Valley of Strength {object:523452:Trash} {point:2} — by the trading post to the left of Grommash Hold.\n2. The Drag {object:523458:Trash} {point:4} — inside Gotri's Traveling Gear.\n3. Valley of Honor {object:523456:Trash} {point:5} — between the bank and the command board.\n4. Valley of Wisdom {object:523456:Trash} {point:3} — in the rubble left of the Coagulated Horror.\n5. Valley of Spirits {object:523456:Trash} {point:1} — to the left of the embassy."),
    step("Маршрут по Штормграду", "Stormwind route",
        "1. Соборная площадь {object:523452:Мусор} {point:7} — у разбитой повозки справа от входа в собор.\n2. Квартал дворфов {object:523456:Мусор} {point:8} — под сухим деревом между аукционом и банком.\n3. Старый город {object:523457:Мусор} {point:10} — посреди дороги справа от Алькс'кова Зараженного.\n4. Торговый квартал {object:523452:Мусор} {point:9} — у разбитой повозки слева от надсмотрщика Ул'рока.\n5. Квартал магов {object:523456:Мусор} {point:6} — слева от входа в квартал, у балкона.",
        "1. Cathedral Square {object:523452:Trash} {point:7} — at the wrecked wagon on the right as you face the cathedral.\n2. Dwarven District {object:523456:Trash} {point:8} — under the dead tree between the bank and the auction house.\n3. Old Town {object:523457:Trash} {point:10} — in the road on Alx'kov the Infested's right.\n4. Trade District {object:523452:Trash} {point:9} — by the broken wagon left of Slavemaster Ul'rok.\n5. Mage Quarter {object:523456:Trash} {point:6} — by the balcony on the left as you enter the district."),
})

-- Live mask requirement and both notes: https://www.wowhead.com/news/void-scarred-gryphon-mount-requirements-updated-on-live-servers-376964
-- Bowl waypoint on UiMapID 2404: https://warcraft-secrets.com/guides/void-scarred-gryphon
-- Ripped Note variants have the same localized label: 516145/516146 by the well; 516141–516144 at the top.
-- In-game readings 68.13,73.41 and 68.22,73.44:
-- https://www.wowhead.com/npc=237918/claw-marked-bowl#comments
-- https://www.youtube.com/watch?v=eLXeWNB3ec8
register(2496, 1218229, 2, {
    point(2404, .657, .716, "Рваная записка у колодца", "Ripped Note by the well"),
    point(2404, .686, .733, "Рваная записка наверху подъёма", "Ripped Note at the top of the ramp"),
    point(2404, .682, .734, "Поцарапанная миска", "Claw Marked Bowl", 237918),
}, {
    step("Возьми еду для грифона", "Pack food for the gryphon",
        "Перед входом в видение Штормграда купи на аукционе по одной порции каждого из восьми вариантов. В данном заходе понадобится один из них. В каждой паре первым указан сырой вариант, вторым — приготовленный.\n\n"
            .. "Рыба — {item:222741:Свежее филе} / {item:222702:Филе на вертеле}.\n"
            .. "Грибы — {item:222737:Нарезанный микоцвет} / {item:222705:Жареный микоцвет}.\n"
            .. "Мясо со специями — {item:222739:Пряный мясной бульон} / {item:222703:Простая похлебка}.\n"
            .. "Стейк — {item:222738:Порционный стейк} / {item:222704:Полевой стейк без приправ}.\n\n"
            .. "Для появления записок и миски нужны как минимум две активные маски Безликих.",
        "Before entering the Vision of Stormwind, buy one of each of the eight foods at the Auction House. You will need one of them for this run. Each pair lists the raw option first and the cooked option second.\n\n"
            .. "Fish — {item:222741:Fresh Fillet} / {item:222702:Skewered Fillet}.\n"
            .. "Fungus — {item:222737:Chopped Mycobloom} / {item:222705:Roasted Mycobloom}.\n"
            .. "Spiced meat — {item:222739:Spiced Meat Stock} / {item:222703:Simple Stew}.\n"
            .. "Steak — {item:222738:Portioned Steak} / {item:222704:Unseasoned Field Steak}.\n\n"
            .. "At least two Faceless Masks must be active for the notes and bowl to appear."),
    step("Прочитай обе записки", "Read both notes",
        "В Торговом квартале подойди к колодцу перед инквизитором Темнословом. Справа у стены на земле лежит {object:516145:Рваная записка} {point:1}. Нажми на неё, чтобы узнать, нужна ли сырая или приготовленная еда. Затем пройди за инквизитора и поднимись к площадке распорядителя полётов. Наверху лежит {object:516141:Рваная записка} {point:2}. Прочитай, какой продукт нужен. Сопоставь обе подсказки со списком еды.",
        "In the Trade District, approach the well before Inquisitor Darkspeak. Read the {object:516145:Ripped Note} on the ground by the wall to the right {point:1} to learn whether the gryphon wants raw or cooked food. Go past the inquisitor and up the ramp toward the flight master. Read the {object:516141:Ripped Note} at the top {point:2} to learn which food type it wants. Use both clues to pick the matching item from the food list."),
    step("Найди миску и позови грифона", "Find the bowl and call the gryphon",
        "{npc:3} стоит справа от подъёма к распорядителю полётов, рядом с телами грифонов, за инквизитором Темнословом. Положи в неё выбранную еду. Нажми на миску ещё раз и потряси её. Дождись, пока приземлится {npcID:237991:Зараженный Бездной грифон}, победи его и забери {item:235700:Поводья зараженного Бездной грифона}. Если положить неподходящую еду и потрясти миску, появятся крысы и повторить призыв получится в следующем заходе.",
        "The {npc:3} sits on the right side of the ramp to the flight master, near the dead gryphons behind Inquisitor Darkspeak. Place the matching food in the bowl, interact with it again and rattle it. Wait for the {npcID:237991:Void-Scarred Gryphon} to land, defeat it and loot the {item:235700:Reins of the Void-Scarred Gryphon}. Rattling the bowl with the wrong food summons rats and uses up the bowl for this run."),
})

-- https://warcraft-secrets.com/guides/void-scarred-pack-mother
-- https://warcraft.wiki.gg/wiki/Void-Scarred_Pack_Mother%27s_Harness
-- Wolf saddle, tack and rug are game objects 519487, 519559 and 519562.
register(2498, 1218306, 1, {
    point(2403, .674, .362, "Изношенное волчье седло", "Worn Wolf Saddle"),
    point(2403, .392, .496, "Сумка с волчьей сбруей", "Bag of Wolf Tack"),
    point(2403, .608, .551, "Ковер из шкуры волка", "Wolf Skin Rug"),
}, {
    step("Включи маску и подбери седло", "Activate a mask and pick up the saddle",
        "Перед началом видения Оргриммара включи хотя бы одну маску Безликих. В долине Чести зайди в здание аукциона {point:1}. Справа от аукциониста на полу лежит {object:519487:Изношенное волчье седло}. Подбери его первым.",
        "Activate at least one Faceless Mask before starting the Vision of Orgrimmar. Enter the auction house in the Valley of Honor {point:1}. Pick up the {object:519487:Worn Wolf Saddle} on the floor to the auctioneer's right before collecting the tack."),
    step("Забери сбрую в долине Мудрости", "Collect the tack in the Valley of Wisdom",
        "В том же заходе найди большой шатёр в долине Мудрости. Снаружи, за громилой, лежит {object:519559:Сумка с волчьей сбруей} {point:2}. Подбери её и возвращайся на Волок.",
        "In the same run, find the large hut in the Valley of Wisdom. Pick up the {object:519559:Bag of Wolf Tack} outside the hut, behind the hulk {point:2}. Return to the Drag."),
    step("Сожги ковёр и победи волка", "Burn the rug and defeat the wolf",
        "На Волоке войди в мастерскую кожевника {point:3}. На полу лежит {object:519562:Ковер из шкуры волка}. Нажми на него и сожги. Из ковра появится {npcID:238836:Зараженный Бездной волк}. Победи его и забери {item:235706:Упряжь зараженной Бездной матери стаи}.",
        "Enter the leatherworker's shop in the Drag {point:3}. Click the {object:519562:Wolf Skin Rug} on the floor and burn it to summon the {npcID:238836:Void-Scarred Wolf}. Defeat the wolf and loot the {item:235706:Void-Scarred Pack Mother's Harness}."),
})

-- https://www.wowhead.com/guide/the-war-within/revisited-horrific-visions-rewards
-- https://warcraft.wiki.gg/wiki/Reins_of_the_Void-Scarred_Windrider
-- https://warcraft-secrets.com/guides/void-scarred-windrider
register(2499, 1218307, 2, {
    point(2403, .467, .528, "Подъёмник в долине Мудрости", "Valley of Wisdom elevator"),
    point(2403, .496, .570, "Зараженный Бездной детеныш виверны", "Void-Scarred Cub", 238054),
}, {
    step("Включи две маски и зачисти долину", "Activate two masks and clear the valley",
        "Перед началом видения Оргриммара включи хотя бы две маски Безликих. В долине Мудрости убивай прислужников Н'Зота, пока шкала цели не заполнится на 100%. Затем победи босса долины — {npcID:152874:Вез'окк Беспросветный}. После его гибели исчезнет преграда у подъёмника.",
        "Activate at least two Faceless Masks before starting the Vision of Orgrimmar. In the Valley of Wisdom, kill N'Zoth's minions until the objective reaches 100%. Then defeat the valley boss, {npcID:152874:Vez'okk the Lightless}, to remove the barrier blocking the elevator."),
    step("Поднимись к гнездовью", "Take the elevator to the roost",
        "Сядь на подъёмник в долине Мудрости {point:1} и поднимись на верхний ярус. Наверху найди группу детёнышей виверн {point:2}. Напади на одного из них, чтобы начать бой.",
        "Ride the Valley of Wisdom elevator {point:1} up to the Orgrimmar Skyway. Look for a group of Void-Scarred Cubs {point:2}. Attack one of them to start the encounter."),
    step("Победи виверну-матриарха", "Defeat the Wyvern Matriarch",
        "Отбей волны детёнышей, а затем взрослых виверн. Последней появится {npcID:238145:Зараженная Бездной виверна-матриарх}. Победи её и забери с тела {item:235707:Поводья зараженного Бездной ветрокрыла}.",
        "Defeat the waves of cubs followed by adult wyverns. The {npcID:238145:Void-Scarred Wyvern Matriarch} arrives last. Defeat her and loot the {item:235707:Reins of the Void-Scarred Windrider} from her body.", 2499),
})

-- Four horseshoes, the forge and the one-mask requirement:
-- https://warcraft-secrets.com/guides/void-forged-stallion
-- https://www.icy-veins.com/wow/news/void-forged-stallion-mount-guide/
-- https://www.wowsaga.com/exclusive-content/step-by-step-guide-how-to-get-the-void-forged-stallions-reins-mount
register(2497, 1218305, 1, {
    point(2404, 0.5605, 0.5546, "Подкова у фонтана", "Horseshoe by the fountain"),
    point(2404, 0.5097, 0.8407, "Подкова под деревом", "Horseshoe under the tree"),
    point(2404, 0.6153, 0.7556, "Подкова у таверны в Торговом квартале", "Horseshoe by the Trade District inn"),
    point(2404, 0.7558, 0.5679, "Подкова у таверны в Старом городе", "Horseshoe by the Old Town tavern"),
    point(2404, 0.6295, 0.3715, "Горн", "Forge", 238549),
}, {
    step("Собери четыре подковы", "Collect four horseshoes",
        "В видении Штормграда включи хотя бы одну маску Безликих. Подбери все четыре подковы за один заход. Каждая добавляет заряд эффекта {spell:1221176:Проклятая подкова}.\n\n1. Соборная площадь {point:1}. {object:517344:Проклятая подкова} — на клумбе к юго-востоку от фонтана.\n2. Квартал магов {point:2}. {object:517349:Проклятая подкова} — у основания дерева возле магазина одежды.\n3. Торговый квартал {point:3}. {object:517348:Проклятая подкова} — у входа в таверну, между ней и банком.\n4. Старый город {point:4}. {object:517350:Проклятая подкова} — на траве справа от входа в таверну «Свинья и свисток».",
        "Activate at least one Faceless Mask for the Stormwind vision. Pick up all four horseshoes in one run. Each adds a stack of {spell:1221176:Cursed Horseshoe}.\n\n1. Cathedral Square {point:1}. {object:517344:Cursed Horseshoe} — in the grassy planter southeast of the fountain.\n2. Mage Quarter {point:2}. {object:517349:Cursed Horseshoe} — at the base of the tree outside the clothier's shop.\n3. Trade District {point:3}. {object:517348:Cursed Horseshoe} — by the inn entrance, between the inn and the bank.\n4. Old Town {point:4}. {object:517350:Cursed Horseshoe} — in the grass to the right of the Pig and Whistle Tavern entrance."),
    step("Переплавь подковы и победи жеребца", "Melt the horseshoes and defeat the stallion",
        "С четырьмя зарядами зайди в кузницу в Квартале дворфов. Нажми на {npc:5} и выбери переплавку подков. Появится {npcID:238079:Кованный в Бездне жеребец}. Победи его, забери {item:235705:Поводья кованного в Бездне жеребца}. При прохождении группой поводья достаются одному игроку за призыв.",
        "With four stacks, enter the blacksmith's shop in the Dwarven District. Interact with the {npc:5} and choose to melt the horseshoes. Defeat the {npcID:238079:Void-Forged Stallion}, loot the {item:235705:Void-Forged Stallion's Reins}. In a group, one player gets the reins per summon."),
})

-- Each puzzle encounter awards one mount to the party per summon.
for id, sourceName in pairs({
    [2496] = "Зараженный Бездной грифон", [2497] = "Кованный в Бездне жеребец",
    [2498] = "Зараженная Бездной мать стаи", [2499] = "Зараженный Бездной ветрокрыл",
}) do
    atlas.acquisitionNotes[id] = {
        spell = atlas.mountGuides[id].spell, route = "loot", finalRewardItem = atlas.mountRewardItems[id][1].item,
        sourceNames = { sourceName, atlas.englishNames[id] },
        text = "После победы выпадает один маунт на всю группу.",
        englishText = "Defeating the summoned enemy awards one mount for the entire party.",
    }
end

-- Masked reagent routes and crafting orders:
-- https://warcraft-secrets.com/guides/void-crystal-panther
-- https://www.method.gg/guides/mounts/void-crystal-panther
-- https://warcraft.wiki.gg/wiki/Design%3A_Void-Crystal_Panther
-- https://www.wowhead.com/item=238922/design-void-crystal-panther
register(2502, 1218317, 1, {
    point(2403, 0.724, 0.348, "Громила Кич", "Big Keech", 241024),
    point(2403, 0.450, 0.528, "Слиток на алтаре", "Bar on the altar"),
    point(2404, 0.638, 0.372, "Слиток в кузнице", "Bar at the forge"),
    point(2339, 0.580, 0.565, "Клерк Греталь", "Clerk Gretal", 215258),
}, {
    step("Начни со сферы в Оргриммаре", "Start with the orb in Orgrimmar",
        "Включи хотя бы одну маску Безликих. В Долине Чести зайди в ювелирную лавку {point:1}. Внутри ждёт {npc:1}. Победи его и забери 1 × {item:238924:Скованная Бездной таинственная сфера}. Оставь её в сумке, чтобы собирать остальные материалы. Сферу может получить персонаж с любой профессией.",
        "Activate at least one Faceless Mask. Enter the jewelcrafting shop in the Valley of Honor {point:1}. Defeat {npc:1} and loot 1 × {item:238924:Void-Bound Orb of Mystery}. Keep it in your bags to collect the remaining materials. Any character can collect the orb."),
    step("Возьми самоцветы из сундука Валиры", "Get the gems from Valeera's chest",
        "В видении Штормграда с хотя бы одной маской заверши цель Старого города. Помоги Валире добраться до босса и победи его ({npcID:233684:Владыка Матиас Шоу}). После завершения видения открой {object:499029:Зараженный сундук} Валиры и забери 1 × {item:239105:Необычные самоцветы}.",
        "With at least one mask active in the Stormwind vision, complete the Old Town objective. Help Valeera reach {npcID:233684:Overlord Mathias Shaw} and defeat him. Open Valeera's {object:499029:Corrupted Chest} at the end of the run for 1 × {item:239105:Unusual Gems}."),
    step("Собери двадцать ониксов", "Collect twenty onyx",
        "В любом из двух городов проходи видения с хотя бы одной маской. Зачищай дополнительные кварталы и открывай их наградные сундуки в конце захода. Повторяй, пока не соберёшь 20 × {item:239106:Насыщенный Тьмой оникс}.",
        "Run either vision with at least one mask. Clear the side districts and open their reward chests at the end of the run. Repeat until you have 20 × {item:239106:Shadow-Infused Onyx}."),
    step("Подбери четыре слитка", "Pick up four bars",
        "С хотя бы одной маской ищи {object:527842:Странный металлический брус}. В Оргриммаре он лежит на алтаре Древних богов в Долине Мудрости {point:2}, в Штормграде — в кузнице Квартала дворфов {point:3}. Забирай слиток в каждом заходе, пока не соберёшь 4 × {item:239107:Насыщенный черной кровью слиток}.",
        "With at least one mask active, look for a {object:527842:Strange Metal Bar}. In Orgrimmar it sits on the Old God altar in the Valley of Wisdom {point:2}. In Stormwind it is at the blacksmith's forge in the Dwarven District {point:3}. Pick it up on repeat runs until you have 4 × {item:239107:Black Blood Infused Bar}."),
    step("Изготовь или закажи пантеру", "Craft or commission the panther",
        "Если у тебя есть ювелирное дело, победи Кича с хотя бы одной маской. У него может выпасть {item:238922:Эскиз: пантера из кристалла Бездны}. Для изучения нужно 30 очков ювелирного дела Каз Алгара. Изготовь маунта сам или передай все четыре вида материалов через ремесленный заказ в Дорногале. Заказы принимает {npc:4} {point:4}. Для заказа подойдёт любая профессия. Готовая {item:235712:Пантера из кристалла Бездны} привязана к отряду.",
        "With at least one mask active, Big Keech can drop {item:238922:Design: Void-Crystal Panther} for jewelcrafters. Learning it requires 30 Khaz Algar Jewelcrafting. Craft the mount yourself or supply all four reagents in a crafting order at {npc:4} in Dornogal {point:4}. Any character can place the order. The finished {item:235712:Void-Crystal Panther} is Warbound.", 2502),
})
