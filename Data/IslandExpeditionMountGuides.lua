local _, atlas = ...

-- Solo queues: https://news.blizzard.com/en-gb/article/23731242
-- Tutorial quests: https://www.wowhead.com/quest=51904 and https://www.wowhead.com/quest=51888
-- Island inhabitants: https://warcraft-secrets.com/guides/island-expeditions-rewards
-- Reward eligibility: https://www.wowhead.com/news/island-expedition-rewards-update-in-tides-of-vengeance-rewards-based-on-the-288991
local salvage = atlas.islandSalvage
local points = {
    { map = 1161, x = .668, y = .336, faction = "Alliance", npc = 131290,
        npcName = "Флинн Фэйрвинд", englishNpcName = "Flynn Fairwind", place = "Боралус", englishPlace = "Boralus" },
    { map = 1165, x = .446, y = .954, faction = "Horde", npc = 123000,
        npcName = "Капитан Рез'окун", englishNpcName = "Captain Rez'okun", place = "Дазар'алор", englishPlace = "Dazar'alor" },
}
for _, merchant in ipairs(salvage.merchants) do
    points[merchant.faction == "Alliance" and 3 or 4] = {
        map = merchant.map, x = merchant.x, y = merchant.y, faction = merchant.faction, npc = merchant.npc,
        npcName = merchant.name, englishNpcName = merchant.englishName, place = merchant.place, englishPlace = merchant.englishPlace,
    }
end

local unlock = {
    title = "Открой экспедиции", englishTitle = "Unlock Island Expeditions",
    text = "Если у капитана уже есть частная экспедиция, переходи к отплытию. Вводное задание можно найти через военную кампанию Battle for Azeroth.\n\n"
        .. "{side:Alliance} В {zone:1161:Боралусе} продолжи кампанию до {quest:53061:Азеритовое преимущество}. С корабля тебя направят к капитану {npc:1} с заданием {quest:51904:Островная экспедиция}.\n"
        .. "{side:Horde} В порту {zone:1165:Дазар'алора} продолжи кампанию до {quest:53062:Азеритовое преимущество}. С корабля тебя направят к капитану {npc:2} с заданием {quest:51888:Островная экспедиция}.\n\n"
        .. "Поговори с капитаном ещё раз, исследуй неизведанный остров и сдай задание.",
    englishText = "If the captain already offers a private tour, go straight to setting sail. The Battle for Azeroth War Campaign leads to the introductory quest.\n\n"
        .. "{side:Alliance} In {zone:1161:Boralus}, follow the campaign to {quest:53061:The Azerite Advantage}. From your ship you will be sent to {npc:1} for {quest:51904:Island Expedition}.\n"
        .. "{side:Horde} At the docks in {zone:1165:Dazar'alor}, follow the campaign to {quest:53062:The Azerite Advantage}. From your ship you will be sent to {npc:2} for {quest:51888:Island Expedition}.\n\n"
        .. "Speak to the captain again, explore the Uncharted Island and turn in the quest.",
    completionStep = { 51904, 51888 },
}

local sail = {
    title = "Отправься на остров", englishTitle = "Set sail",
    -- Each island awards its own achievement for a victory on any difficulty.
    completionAchievement = { 12590, 13095, 13099, 13103, 13107, 13111, 13119, 13389, 13396, 13577, 13581 },
    text = "На причале рядом с картой экспедиций поговори со своим капитаном.\n"
        .. "{side:Alliance} {npc:1}\n{side:Horde} {npc:2}\n\n"
        .. "Для одиночного захода выбери частную экспедицию и сложность: обычную, героическую или эпохальную. На острове собирай азерит из залежей и сундуков, побеждай противников и опереди вторую команду по запасам азерита.",
    englishText = "Speak to your captain beside the Expedition Map on the docks.\n"
        .. "{side:Alliance} {npc:1}\n{side:Horde} {npc:2}\n\n"
        .. "To sail solo, ask for a private tour and choose Normal, Heroic or Mythic. On the island, mine Azerite, open chests and defeat enemies to reach the Azerite target before the other team.",
}

-- Both the mount item's Contained in tab and the crate's Contains tab on Wowhead Retail
-- record these drops. Crates are ordered by price so the least expensive options appear first.
-- https://www.wowhead.com/item=173950#contains
-- https://www.wowhead.com/item=163586#contained-in-item
local rewards = {
    { 993, 254811, "пираты", "pirates", { 173950, 173991 } },
    { 1169, 278979, "мурлоки, наги или сауроки", "murlocs, naga or saurok", { 173997, 173990, 173996, 173992, 173949, 173993 } },
    { 1175, 279466, "сумеречные драконы", "twilight dragons", { 173950, 173989 } },
    { 1176, 279467, "скальные йети", "craghorn yeti", { 173949, 173950, 173992, 173993 } },
    { 1178, 279469, "могу", "mogu", { 173949, 173993 } },
    { 1209, 288712, "старороги", "elderhorns", { 173997, 173990, 173994, 173996, 173949, 173950, 173988, 173989, 173991, 173992, 173993 } },
    { 1211, 288720, "летучие мыши", "bats", { 173990, 173997, 173950, 173988, 173989, 173992, 173993 } },
    { 1212, 288721, "грозовые драконы", "storm dragons", { 173989 } },
    { 1213, 288722, "некроманты", "necromancers", { 173996, 173988 } },
}

local function crateList(items, english)
    local lines, previousPrice = {}, nil
    for _, item in ipairs(items) do
        local crate = salvage.containers[item]
        local link = ("{item:%d:%s}"):format(item, english and crate.englishName or crate.name)
        if crate.amount ~= previousPrice then
            local currency = english and salvage.englishCurrencyName or salvage.currencyName
            lines[#lines + 1] = ("%d × {currency:%d:%s} — %s"):format(crate.amount, salvage.currency, currency, link)
            previousPrice = crate.amount
        else
            lines[#lines] = lines[#lines] .. ", " .. link
        end
    end
    return table.concat(lines, "\n\n")
end

for _, data in ipairs(rewards) do
    local mountID, spell, inhabitants, englishInhabitants, crates = unpack(data)
    local reward = atlas.attemptStages[mountID].reward
    local expedition = {
        title = "Награда за экспедицию", englishTitle = "Expedition reward",
        text = ("Нужные обитатели острова — %s. Если они появились во время захода, {item:%d:%s} может попасть в итоговую награду. Достаточно их присутствия на острове. Продолжай собирать азерит до конца экспедиции."):format(inhabitants, reward.item, reward.name),
        englishText = ("Look for an island inhabited or invaded by %s. Their presence during the run makes {item:%d:%s} a possible end-of-expedition reward. Keep collecting Azerite until the expedition ends."):format(englishInhabitants, reward.item, reward.englishName),
    }
    local cratesStep = {
        title = "Ящики за дублоны", englishTitle = "Salvage for dubloons",
        text = "Сохраняй дублоны из экспедиций. Торговцы утилем стоят у причала.\n"
            .. "{side:Alliance} {npc:3}\n{side:Horde} {npc:4}\n\n"
            .. "Этого маунта находили в следующих ящиках:\n"
            .. crateList(crates, false)
            .. "\n\nОткрой купленный ящик в сумке. Если этих ящиков нет у торговца, загляни после недельного сброса.",
        englishText = "Save the dubloons you earn on expeditions. The salvage vendors are at the docks.\n"
            .. "{side:Alliance} {npc:3}\n{side:Horde} {npc:4}\n\n"
            .. "This mount has been found in the following crates:\n"
            .. crateList(crates, true)
            .. "\n\nOpen the crate in your bags. If the vendor has none of these crates in stock, check again after the weekly reset.",
    }
    atlas.mountGuides[mountID] = { spell = spell, points = points, sections = { unlock, sail, expedition, cratesStep } }
end
