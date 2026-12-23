local _, atlas = ...

-- Solo queues: https://news.blizzard.com/en-gb/article/23731242
-- Tutorial quests: https://www.wowhead.com/quest=51904 and https://www.wowhead.com/quest=51888
-- Island inhabitants: https://warcraft-secrets.com/guides/island-expeditions-rewards
-- Reward eligibility: https://www.wowhead.com/news/island-expedition-rewards-update-in-tides-of-vengeance-rewards-based-on-the-288991
local salvage = atlas.islandSalvage
local points = {
    { map = 1161, x = .668, y = .336, faction = "Alliance", npc = 131290 },
    { map = 1165, x = .446, y = .954, faction = "Horde", npc = 123000 },
}
for _, merchant in ipairs(salvage.merchants) do
    points[merchant.faction == "Alliance" and 3 or 4] = {
        map = merchant.map, x = merchant.x, y = merchant.y, faction = merchant.faction, npc = merchant.npc,
        npcName = merchant.name, englishNpcName = merchant.englishName, place = merchant.place, englishPlace = merchant.englishPlace,
    }
end

local unlock = {
    key = "Unlock Island Expeditions", title = atlas.localizedField("GUIDE_TITLE_UNLOCK_ISLAND_EXPEDITIONS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_UNLOCK_ISLAND_EXPEDITIONS"),
    text = atlas.localizedField("GUIDE_ISLAND_EXPEDITION_UNLOCK_ISLAND_EXPEDITIONS_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_UNLOCK_ISLAND_EXPEDITIONS_TEXT"),
    completionStep = { 51904, 51888 },
}

local sail = {
    key = "Set sail", title = atlas.localizedField("GUIDE_TITLE_SET_SAIL"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SET_SAIL"),
    -- Each island awards its own achievement for a victory on any difficulty.
    completionAchievement = { 12590, 13095, 13099, 13103, 13107, 13111, 13119, 13389, 13396, 13577, 13581 },
    text = atlas.localizedField("GUIDE_ISLAND_EXPEDITION_SET_SAIL_TEXT"),
    englishText = atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_SET_SAIL_TEXT"),
}

-- Both the mount item's Contained in tab and the crate's Contains tab on Wowhead Retail
-- record these drops. Crates are ordered by price so the least expensive options appear first.
-- https://www.wowhead.com/item=173950#contains
-- https://www.wowhead.com/item=163586#contained-in-item
local rewards = {
    { 993, 254811, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_PIRATES"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_PIRATES"), { 173950, 173991 } },
    { 1169, 278979, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_MURLOCS_NAGA_SAUROK"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_MURLOCS_NAGA_SAUROK"), { 173997, 173990, 173996, 173992, 173949, 173993 } },
    { 1175, 279466, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_TWILIGHT_DRAGONS"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_TWILIGHT_DRAGONS"), { 173950, 173989 } },
    { 1176, 279467, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_CRAGHORN_YETI"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_CRAGHORN_YETI"), { 173949, 173950, 173992, 173993 } },
    { 1178, 279469, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_MOGU"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_MOGU"), { 173949, 173993 } },
    { 1209, 288712, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_ELDERHORNS"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_ELDERHORNS"), { 173997, 173990, 173994, 173996, 173949, 173950, 173988, 173989, 173991, 173992, 173993 } },
    { 1211, 288720, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_BATS"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_BATS"), { 173990, 173997, 173950, 173988, 173989, 173992, 173993 } },
    { 1212, 288721, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_STORM_DRAGONS"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_STORM_DRAGONS"), { 173989 } },
    { 1213, 288722, atlas.localizedField("GUIDE_ISLAND_EXPEDITION_NECROMANCERS"), atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_NECROMANCERS"), { 173996, 173988 } },
}

local function crateList(items)
    local lines, previousPrice = {}, nil
    for _, item in ipairs(items) do
        local crate = salvage.containers[item]
        local link = ("{item:%d}"):format(item)
        if crate.amount ~= previousPrice then
            lines[#lines + 1] = ("%d × {currency:%d} — %s"):format(crate.amount, salvage.currency, link)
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
        key = "Expedition reward", title = atlas.localizedField("GUIDE_TITLE_EXPEDITION_REWARD"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_EXPEDITION_REWARD"),
        text = atlas.localizedField("GUIDE_ISLAND_EXPEDITION_EXPEDITION_REWARD_TEXT"):format(inhabitants, reward.item),
        englishText = atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_EXPEDITION_REWARD_TEXT"):format(englishInhabitants, reward.item),
    }
    local cratesStep = {
        key = "Salvage for dubloons", title = atlas.localizedField("GUIDE_TITLE_SALVAGE_DUBLOONS"), englishTitle = atlas.localeText("enUS", "GUIDE_TITLE_SALVAGE_DUBLOONS"),
        text = atlas.localizedField("GUIDE_ISLAND_EXPEDITION_SALVAGE_DUBLOONS_TEXT"):format(crateList(crates)),
        englishText = atlas.localeText("enUS", "GUIDE_ISLAND_EXPEDITION_SALVAGE_DUBLOONS_TEXT"):format(crateList(crates)),
    }
    atlas.mountGuides[mountID] = { spell = spell, points = points, sections = { unlock, sail, expedition, cratesStep } }
end
